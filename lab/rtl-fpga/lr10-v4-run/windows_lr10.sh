#!/bin/bash
# P3b and P5 on lr10: the run of run_lr10.sh made here again as far as CYCLE (its marks have to be those of the whole run: compare_logs.py --first), then a window from there.
# Usage: bash windows_lr10.sh lane|none CYCLE...      after build_lr10.sh      CYCLE: multiples of 100, at least 20000
#   N: cycles of the windows with delays (30: about an hour each in Python). PARALLEL: windows together (2: each one takes 7.5 GB).
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); source "$HERE/env.sh"; kind=$1; shift; o=$W/lr10/$kind.all; last=${!#}
LIMIT_CYCLES=$((last + 100)) bash "$HERE/run_lr10.sh" "$kind" 4; date -u
CHIP=$W/10x10/chip.fnx bash "$HERE/windows.sh" "$W/lr10/$kind" "$o" "${N:-30}" "${PARALLEL:-2}" "$@"
echo "EVERY WINDOW OF lr10 IS RIGHT: $kind, from $*"
