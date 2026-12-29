#!/bin/bash
# P3b and P5 on lr10: the run of run_lr10.sh made here again as far as CYCLE (its marks have to be those of the whole run: compare_logs.py --first), then a window from there.
# Usage: bash windows_lr10.sh lane|none CYCLE...      after build_lr10.sh      CYCLE: multiples of 10000, so that the marks up to there are whole blocks.
#   The run up to there is made twice, by run_lr10.sh and by windows.sh, about 20 minutes each time for 60000: on a GitHub machine no further than that
#   N: cycles of the windows with delays (30: about an hour each in Python). PARALLEL: windows together (2 with the lane, 7.4 GB each; without it 7.6, and two of them do not fit in 16 GB).
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); source "$HERE/env.sh"; kind=$1; shift; o=$W/lr10/$kind.all; last=${!#}
for c in "$@"; do [ $((c % 10000)) = 0 ] && [ "$c" -gt 0 ] || { echo "not a multiple of 10000: $c"; exit 1; }; done
[ -z "${GITHUB_ACTIONS:-}" ] || [ "$last" -le 60000 ] || { echo "too far for a job of 6 hours: $last"; exit 1; }
LIMIT_CYCLES=$((last + 100)) bash "$HERE/run_lr10.sh" "$kind" 4; date -u
CHIP=$W/10x10/chip.fnx bash "$HERE/windows.sh" "$W/lr10/$kind" "$o" "${N:-30}" "${PARALLEL:-$([ "$kind" = lane ] && echo 2 || echo 1)}" "$@"
echo "RIGHT on lr10, $kind, from $*: the interpreter and the transports ${CASES:-longest over random}"
