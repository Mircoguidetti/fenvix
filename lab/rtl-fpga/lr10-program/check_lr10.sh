#!/bin/bash
# The finished run of mt-mm_N on the whole lr10 (run_long.sh, OUT = W/10x10/mN) against the published chip: both buses at every
# cycle, then the 64 KiB memory at the end. Usage: bash check_lr10.sh N COUNT.log      COUNT.log: output of count_cycles.sh for mt-mm_N
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); DEMO=${DEMO:-/home/claude/ext/demo}; W=${W:-/tmp/lr10p}; t=$W/10x10/m$1
grep -v '^loaded' "$t.log" | awk '/ cycles in / {c += $1; s += $4; last = $0; next} {print} END {printf "model: %d cycles in %.0f s, %.1f per second\nlast piece: %s\n", c, s, c / s, last}'
python3 -I "$HERE/compare.py" "$t.txt" "$W/original-10x10/bus-$1.txt" --original
python3 -I "$HERE/check_memory.py" "$W/10x10/prog" "$t.state" "$2" "$1" "$DEMO/workloads/src/chipyard-common/bench/mt-mm/mt-mm_$1.hex"
