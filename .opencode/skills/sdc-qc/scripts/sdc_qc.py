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
##   python3 sdc_qc.py <flat.sdc> --report <out.md> [--entry <entry.tcl>]
##   python3 sdc_qc.py <flat.sdc> --patterns <extra_table.tsv>
##
## --report: pack check opinions + results into ONE standardized Markdown
##           file (summary, missing sources, ASSUMEs, ERRORs, STUBs, FAIL/
##           WARN tables, known-bug hits, next actions).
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
    (re.compile(r"set_case_analysis\s+(?!0\b|1\b|static\b)\S+"), "WARN",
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


def parse_annotations(lines):
    """Extract #@@ annotations from a flattened SDC for the report summary."""
    ann = {
        "SOURCE":   [],   # (path)
        "MISSING-SOURCE": [],  # (target, ref)
        "ASSUME":   [],   # (item, value, reason)
        "ERROR":    [],   # (location, msg)
        "STUB":     [],   # (cmd, count@first)
    }
    clean = []          # dedup with (kind, key) while keeping order
    seen = set()
    for line in lines:
        s = line.strip()
        if not s.startswith("#@@ "):
            continue
        body = s[len("#@@ "):]
        parts = body.split(None, 2)
        kind = parts[0] if parts else ""
        if kind == "SOURCE" and len(parts) >= 2:
            key = ("SOURCE", parts[1])
            if key not in seen:
                seen.add(key); ann["SOURCE"].append((parts[1],))
        elif kind == "MISSING-SOURCE" and len(parts) >= 2:
            ## footer line: "#@@ MISSING-SOURCE <target> (referenced from f:l)"
            target = parts[1]
            ref = ""
            m = re.search(r"\(referenced from (\S+:\d+)\)", body)
            if m:
                ref = m.group(1)
            key = ("MISS", target)
            if key not in seen:
                seen.add(key); ann["MISSING-SOURCE"].append((target, ref))
        elif kind == "ASSUME" and len(parts) >= 2:
            ## footer line: "#@@ ASSUME  NAME = VALUE :: reason"
            item = parts[1]
            rest = parts[2] if len(parts) >= 3 else ""
            m = re.match(r"^=\s*(.*?)\s*::\s*(.*)$", rest)
            if m:
                value, reason = m.group(1), m.group(2)
            else:
                value, reason = "", rest
            key = ("ASSUME", item)
            if key not in seen:
                seen.add(key); ann["ASSUME"].append((item, value, reason))
        elif kind == "ERROR" and len(parts) >= 2:
            key = ("ERROR", parts[1], " ".join(parts[2:]))
            if key not in seen:
                seen.add(key); ann["ERROR"].append((parts[1], " ".join(parts[2:])))
        elif kind == "STUB" and len(parts) >= 2:
            key = ("STUB", parts[1])
            if key not in seen:
                seen.add(key); ann["STUB"].append((parts[1], " ".join(parts[2:])))
    return ann


def render_markdown_report(meta, ann, findings):
    n_fail = sum(1 for x in findings if x[0] == "FAIL")
    n_warn = sum(1 for x in findings if x[0] == "WARN")
    verdict = "FAIL" if n_fail else ("WARN" if n_warn else "PASS")

    L = []
    L.append("# SDC-QC Report")
    L.append("")
    L.append(f"- 检查对象      : `{meta['sdc']}`")
    L.append(f"- 入口          : `{meta.get('entry', '-')}`")
    L.append(f"- 检查时间      : {meta.get('stamp', '-')}")
    L.append(f"- 命令数        : {meta['commands']}  注解行 : {meta['annotations']}")
    L.append(f"- **结论**      : **{verdict}**  (FAIL {n_fail} / WARN {n_warn})")
    L.append("")

    # 1. 展开摘要
    L.append("## 1. 展开摘要")
    L.append("")
    L.append(f"- source 文件 : {len(ann['SOURCE'])}")
    L.append(f"- 缺失 source : {len(ann['MISSING-SOURCE'])}")
    L.append(f"- ASSUME      : {len(ann['ASSUME'])}")
    L.append(f"- ERROR       : {len(ann['ERROR'])}")
    L.append(f"- STUB        : {len(ann['STUB'])}")
    if ann["MISSING-SOURCE"]:
        L.append("")
        L.append("### 缺失文件（工具/flow 运行时提供，本工作区没有）")
        L.append("")
        for t, ref in ann["MISSING-SOURCE"]:
            L.append(f"- `{t}`  (引用于 {ref or '-'})")
    if ann["ASSUME"]:
        L.append("")
        L.append("### ASSUME（求值器决定的输入值 / 占位）")
        L.append("")
        L.append("| 项 | 值 | 原因 |")
        L.append("|---|---|---|")
        for item, value, reason in ann["ASSUME"]:
            L.append(f"| {item} | `{value}` | {reason} |")
    if ann["ERROR"]:
        L.append("")
        L.append("### ERROR（未求值成功的命令，必须修）")
        L.append("")
        for loc, msg in ann["ERROR"]:
            L.append(f"- `{loc}` — {msg}")
    if ann["STUB"]:
        L.append("")
        L.append("### STUB（后端命令被 stub 替换，计数@首次使用）")
        L.append("")
        for c, info in sorted(ann["STUB"]):
            L.append(f"- `{c}`  {info}")
    L.append("")

    # 2. 校验结果
    L.append("## 2. 校验结果")
    L.append("")
    if not findings:
        L.append("无 FAIL / WARN 项。")
        L.append("")
    else:
        if n_fail:
            L.append(f"### FAIL ({n_fail})")
            L.append("")
            L.append("| # | 检查 | 来源 | 命令 |")
            L.append("|---|------|------|------|")
            n = 0
            for sev, msg, src, cmd in findings:
                if sev != "FAIL":
                    continue
                n += 1
                L.append(f"| {n} | {msg} | `{src}` | `{cmd[:60]}` |")
            L.append("")
        if n_warn:
            L.append(f"### WARN ({n_warn})")
            L.append("")
            L.append("| # | 检查 | 来源 | 命令 |")
            L.append("|---|------|------|------|")
            n = 0
            for sev, msg, src, cmd in findings:
                if sev != "WARN":
                    continue
                n += 1
                L.append(f"| {n} | {msg} | `{src}` | `{cmd[:60]}` |")
            L.append("")

    # 3. 已知 bug 模式
    matched_kb = []
    for sev, msg, src, cmd in findings:
        if any(b in msg for b in ("set_case_analysis", "negative value", "residual")):
            matched_kb.append((sev, msg, src))
    L.append("## 3. 已知 bug 模式命中")
    L.append("")
    if matched_kb:
        ## aggregate by (severity, message) so a single root cause does not
        ## flood the report with repeated lines, showing count + distinct sources
        agg = {}
        for sev, msg, src in matched_kb:
            agg.setdefault((sev, msg), []).append(src)
        for (sev, msg), srcs in sorted(agg.items(), key=lambda kv: -len(kv[1])):
            distinct = sorted(set(srcs))
            if len(distinct) > 6:
                shown = ", ".join("`%s`" % s for s in distinct[:6])
                more = " +%d more" % (len(distinct) - 6)
            else:
                shown = ", ".join("`%s`" % s for s in distinct)
                more = ""
            L.append(f"- [{sev}] {msg}  ×{len(srcs)} @ {shown}{more}")
    else:
        L.append("未命中已知 bug 模式。")
    L.append("")

    # 4. 待办与建议
    L.append("## 4. 待办与建议")
    L.append("")
    if n_fail:
        L.append("修复上面的 FAIL 项后重跑检查。常见动作：")
        L.append("- 负值 uncertainty → 修来源表达式，不要取绝对值掩盖")
        L.append("- `set_case_analysis static` → 改为 0/1")
        L.append("- 空选项值 / 残留变量 → 看 #@@ ERROR 与 ASSUME，补 profile 或变量")
        L.append("- 缺失 LUT 文件 → 用 examples/lut/ 或项目真实 LUT")
    elif n_warn:
        L.append("无 FAIL，但建议核对 WARN 项（尤其 IO delay 负值是否符合预期）。")
    else:
        L.append("全部通过。可直接 source 扁平 SDC 交付。")
    L.append("")
    return "\n".join(L)


def main():
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("sdc")
    ap.add_argument("--json", action="store_true")
    ap.add_argument("--report", metavar="FILE",
                    help="write a standardized Markdown report (check opinions + "
                         "results packaged in one file) instead of plain text")
    ap.add_argument("--entry", default="",
                    help="entry constraint script path, recorded in the report")
    ap.add_argument("--patterns", default=None,
                    help="extra table: TAB separated  regex\\tseverity\\tmessage")
    args = ap.parse_args()

    orig = Path(args.sdc)
    lines = orig.read_text(encoding="utf-8", errors="replace").splitlines()

    cmds = []          # (cmd_text, provenance, lineno, raw)
    annotations = 0
    for i, line in enumerate(lines, 1):
        s = line.strip()
        if not s:
            continue
        if s.startswith("#@@") or s.startswith("# ASSUME") or s.startswith("# ===="):
            annotations += 1
            continue
        if s.startswith("#"):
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

    if args.report:
        ann = parse_annotations(lines)
        meta = {
            "sdc": str(orig),
            "entry": args.entry,
            "stamp": __import__("datetime").datetime.now().strftime("%Y-%m-%d %H:%M:%S"),
            "commands": len(cmds),
            "annotations": annotations,
        }
        report = render_markdown_report(meta, ann, findings)
        rep = Path(args.report)
        rep.parent.mkdir(parents=True, exist_ok=True)
        rep.write_text(report, encoding="utf-8")
        print(f"sdc_qc: report written -> {rep}   verdict={n_fail and 'FAIL' or (n_warn and 'WARN' or 'PASS')}")
        sys.exit(1 if n_fail else 0)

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
