#!/bin/bash
## ============================================================================
## sdc_qc_run.sh  --  one-shot standardized SDC-QC run
##
## Runs the full pipeline on a constraint entry in ONE command and packages
## the check opinions + results into a single standardized Markdown report:
##
##   1. sdc_eval_expand.tcl   -> <stem>.evaluated.sdc   (flatten + provenance)
##   2. sdc_qc.py --report    -> <stem>.qc.md           (opinions + results)
##
## Output naming is fixed:
##   <out_dir>/<stem>.evaluated.sdc
##   <out_dir>/<stem>.qc.md
##
## Usage:
##   bash sdc_qc_run.sh -entry <entry.tcl> -profile <p.tcl> [-outdir DIR] \
##                      [-design NAME] [-var N=V]... [-strict]
##
##   -entry     constraint entry script (required)
##   -profile   project profile (required; see sdc_profile.example.tcl)
##   -outdir    where artifacts go (default: <entry dir>/qc)
##   -design    DESIGN_NAME override
##   -var       extra NAME=VALUE override, repeatable
##   -strict    exit 1 on any unresolved command during expansion
##   -keep      keep the intermediate .evaluated.sdc (default: kept anyway)
##
## Exit code: 0 = report PASS, 1 = FAIL (findings or expansion errors).
## ============================================================================
set -euo pipefail

SDCE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/sdc_eval_expand.tcl"
SDCQ="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/sdc_qc.py"

ENTRY=""
PROFILE=""
OUTDIR=""
DESIGN=""
VARARGS=()
STRICT=""
while [ $# -gt 0 ]; do
    case "$1" in
        -entry)   ENTRY="$2"; shift 2;;
        -profile) PROFILE="$2"; shift 2;;
        -outdir)  OUTDIR="$2"; shift 2;;
        -design)  DESIGN="$2"; shift 2;;
        -var)     VARARGS+=("-var" "$2"); shift 2;;
        -strict)  STRICT="-strict"; shift;;
        *) echo "sdc_qc_run: unknown option: $1" >&2; exit 2;;
    esac
done

if [ -z "$ENTRY" ] || [ -z "$PROFILE" ]; then
    echo "usage: sdc_qc_run.sh -entry <entry.tcl> -profile <p.tcl> [-outdir DIR] [-design N] [-var N=V]... [-strict]" >&2
    exit 2
fi

ENTRY="$(realpath "$ENTRY")"
PROFILE="$(realpath "$PROFILE")"
STEM="$(basename "$(echo "$ENTRY" | sed 's/\.[^.]*$//')")"
if [ -z "$OUTDIR" ]; then
    OUTDIR="$(dirname "$ENTRY")/qc"
fi
mkdir -p "$OUTDIR"
OUT_SDC="$OUTDIR/${STEM}.evaluated.sdc"
REPORT="$OUTDIR/${STEM}.qc.md"

ARGS=( -entry "$ENTRY" -profile "$PROFILE" -out "$OUT_SDC" )
[ -n "$DESIGN" ] && ARGS+=( -design "$DESIGN" )
[ -n "$STRICT" ] && ARGS+=( "$STRICT" )
for v in "${VARARGS[@]}"; do ARGS+=("$v"); done

echo "==> [1/2] expanding   : $OUT_SDC"
tclsh "$SDCE" "${ARGS[@]}"

echo "==> [2/2] verifying    : $REPORT"
python3 "$SDCQ" "$OUT_SDC" --report "$REPORT" --entry "$ENTRY"

echo "==> report: $REPORT"
exit $?
