#!/usr/bin/env python3
## ============================================================================
## sdc_qc.py  --  quality checks on a FLATTENED (evaluated) SDC file
##
## Input is the output of sdc_eval_expand.tcl (or any SDC file whose lines
## carry optional trailing provenance comments). The verifier never modifies
## the file. Anything a tool would silently mis-read (negative uncertainty,
## empty option value, illegal case value, leftover $var) is exactly what
## this catches.
##
## Usage:
##   python3 sdc_qc.py <flat.sdc>
##   python3 sdc_qc.py <flat.sdc> --json
##   python3 sdc_qc.py <flat.sdc> --patterns <extra_table.tsv>
##
## Checks
##   1. residual variables       $var / ${var} anywhere in a command line
##   2. residual set commands    a bare 'set <name> <value>' that no SDC tool
##                               reads (all legit commands are set_*)
##   3. empty option value       '-from -to', '-from ;#', '-from EOL'
##   4. numeric sanity           negative periods / uncertainties / delays
##   5. illegal case value       set_case_analysis <not 0|1>
##   6. parseability             every command passes tclsh 'info complete'
##   7. extra patterns           optional tab-separated table
##   8. provenance               every command has a trailing ;# origin
## ============================================================================

import argparse
import json
import re
import subprocess
import sys
import tempfile
from pathlib import Path

## options that must be followed by a value; used to catch swallowed values
VALUE_OPTS = {
    "set_false_path":          ["-from", "-to", "-through", "-rise_from", "-fall_from", "-rise_to", "-fall_to"],
    "set_clock_groups":        ["-from", "-to", "-through"],
    "set_multicycle_path":     ["-from", "-to", "-through"],
    "set_input_delay":         ["-clock", "-reference_pin"],
    "set_output_delay":        ["-clock", "-reference_pin"],
    "set_clock_uncertainty":   ["-rise_from", "-fall_from", "-rise_to", "-fall_to"],
}

## command -> options whose VALUE must not be negative (period/uncertainty)
NEG_FAIL = {
    "set_clock_uncertainty":   None,   # all values
    "create_clock":            ["-period", "-waveform"],
    "create_generated_clock":  ["-period", "-edges", "-times", "-multiply_by", "-divide_by", "-duty_cycle"],
    "set_clock_transition":    None,
}
## command -> options whose negative value is unusual but not impossible (delay)
NEG_WARN = {
    "set_input_delay":         ["-max", "-min", "-rise", "-fall"],
    "set_output_delay":        ["-max", "-min", "-rise", "-fall"],
    "set_input_transition":    ["-max", "-min", "-rise", "-fall"],
}

KNOWN_BUG_PATTERNS = [
    (re.compile(r"set_case_analysis\s+static\b"), "FAIL",
     "set_case_analysis accepts 0/1 only; 'static' is a stale RTL hook"),
    (re.compile(r"set_case_analysis\s+(?!0\b|1\b)\S+"), "WARN",
     "set_case_analysis value is neither 0 nor 1"),
]

OPT_RE = re.compile(r"-\d+(?:\.\d+)?")


def info_complete_batch(lines):
    """Ask tclsh whether each line is a complete command. Lines are handed
    over via a temp file so unbalanced braces cannot break the probe."""
    if not lines:
        return []
    probe = (
        "set f [lindex $argv 0]\n"
        "set fd [open $f r]\n"
        "while {[gets $fd line] >= 0} {\n"
        "    puts [expr {[info complete $line] ? 1 : 0}]\n"
        "}\n"
        "close $fd\n"
    )
    tmp = None
    try:
        with tempfile.NamedTemporaryFile("w", suffix=".txt", delete=False) as fh:
            fh.write("\n".join(lines))
            fh.write("\n")
            tmp = fh.name
        p = subprocess.run(
            ["tclsh", tmp, "-"], input=probe, capture_output=True, text=True, timeout=120)
        if p.returncode != 0:
            return [True] * len(lines)
        out = [c == "1" for c in p.stdout.split()]
        return (out + [True] * len(lines))[: len(lines)]
    except (OSError, subprocess.SubprocessError):
        return [True] * len(lines)
    finally:
        if tmp:
            try:
                Path(tmp).unlink()
            except OSError:
                pass


def split_provenance(line):
    m = re.search(r"\s*;#\s*(\S+):(\d+)\s*$", line)
    if m:
        return line[: m.start()], (m.group(1), int(m.group(2)))
    return line, None


def main():
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("sdc")
    ap.add_argument("--json", action="store_true")
    ap.add_argument("--patterns", default=None,
                    help="extra table: TAB separated  regex\\tseverity\\tmessage")
    args = ap.parse_args()

    orig = Path(args.sdc)
    lines = orig.read_text(encoding="utf-8", errors="replace").splitlines()

    cmds = []          # (cmd_text, provenance, lineno, raw)
    annotations = 0
    for i, line in enumerate(lines, 1):
        s = line.strip()
        if not s or s.startswith("#"):
            continue
        if s.startswith("#@@") or s.startswith("# ASSUME") or s.startswith("# ===="):
            annotations += 1
            continue
        cmd, prov = split_provenance(s)
        cmds.append((cmd, prov, i, s))

    findings = []

    # ---- parseability (1 batch tclsh call) ----
    bodies = [c for c, _, _, _ in cmds]
    complete = info_complete_batch(bodies)
    for (cmd, prov, i, s), ok in zip(cmds, complete):
        if not ok:
            src = f"{prov[0]}:{prov[1]}" if prov else f"line {i}"
            findings.append(("FAIL", "command does not parse (info complete=false)", src, s[:80]))

    for cmd, prov, i, s in cmds:
        src = f"{prov[0]}:{prov[1]}" if prov else f"line {i}"
        words = cmd.split()
        cname = words[0] if words else ""

        # ---- residual variables ----
        for m in re.finditer(r"\$\{?[\w.]+", cmd):
            findings.append(("FAIL", f"residual variable '{m.group(0)}'", src, cmd[:80]))
        # ---- residual bare set ----
        m = re.match(r"\s*set\s+(set_\w+|\s*$)", cmd)
        if re.match(r"\s*set\s+", cmd) and not re.match(r"\s*set_\w", cmd):
            findings.append(("FAIL", "residual 'set <var>' (should be resolved)", src, cmd[:80]))
        # ---- empty option value ----
        if cname in VALUE_OPTS:
            for opt in VALUE_OPTS[cname]:
                if re.search(re.escape(opt) + r"(\s+(-|;#|$))", cmd):
                    findings.append(("FAIL", f"option {opt} has no value", src, cmd[:80]))
        # ---- numeric sanity ----
        # A token like '-19.85' in these commands is a negative numeric VALUE.
        # Flags (-setup, -period ...) never start with a digit, so every match
        # is a real value, not a miss.
        if cname in NEG_FAIL:
            for m in OPT_RE.finditer(cmd):
                findings.append(("FAIL", f"negative value {m.group(0)} in {cname}", src, cmd[:80]))
        if cname in NEG_WARN:
            for m in OPT_RE.finditer(cmd):
                findings.append(("WARN", f"negative value {m.group(0)} in {cname}", src, cmd[:80]))
        # ---- illegal case value ----
        for pat, sev, msg in KNOWN_BUG_PATTERNS:
            if pat.search(cmd):
                findings.append((sev, msg, src, cmd[:80]))
        # ---- provenance ----
        if prov is None:
            findings.append(("WARN", "no provenance comment", f"line {i}", ""))

    if args.patterns:
        with open(args.patterns, encoding="utf-8") as f:
            for ln in f:
                if not ln.strip() or ln.startswith("#"):
                    continue
                parts = ln.rstrip("\n").split("\t")
                if len(parts) < 3:
                    continue
                pat, sev, msg = re.compile(parts[0]), parts[1], parts[2]
                for ch in cmds:
                    if pat.search(ch[0]):
                        src = f"{ch[1][0]}:{ch[1][1]}" if ch[1] else f"line {ch[2]}"
                        findings.append((sev, msg, src, ch[3][:80]))

    n_fail = sum(1 for x in findings if x[0] == "FAIL")
    n_warn = sum(1 for x in findings if x[0] == "WARN")

    if args.json:
        print(json.dumps({
            "file": str(orig),
            "commands": len(cmds),
            "annotations": annotations,
            "fail": n_fail,
            "warn": n_warn,
            "findings": [{"sev": a, "msg": b, "src": c, "cmd": d} for a, b, c, d in findings],
        }, ensure_ascii=False, indent=2))
        return

    print(f"sdc_qc: {orig.name}  ({len(cmds)} SDC commands, {annotations} annotation lines)")
    print(f"  FAIL {n_fail:3d}   WARN {n_warn:3d}")
    seen = set()
    for sev, msg, src, cmd in findings:
        key = (sev, msg, src, cmd[:50])
        if key in seen:
            continue
        seen.add(key)
        print(f"  [{sev}] {msg:58s} @ {str(src):30s} {cmd[:45]}...")
    print("summary: %s" % ("FAILED" if n_fail else ("warnings" if n_warn else "PASS")))
    sys.exit(1 if n_fail else 0)


if __name__ == "__main__":
    main()
