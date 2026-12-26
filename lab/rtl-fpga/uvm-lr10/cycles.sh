#!/bin/bash
# One program of lr10 (or of another chip) for 8 FPGAs with 5 stages, checked against the chip. Usage: bash cycles.sh CHIP_DIR AGENTS SEED lane|none OUT.csv [dead]
#   CHIP_DIR   chip.fnx, from chip.sh or lr10-program/convert.sh     dead: the state that no output needs is taken away, as in the programs already measured
#   TORUS (18x17 with the lane, 18x18 without), CYCLES of the check (30), KEEP=1 keeps the program, EXCHANGE (1919): another one is another column of numbers, in another OUT.csv
# Adds "agents,kind,seed,cycles,state,early_reads,computation,exchange_tolerated,seconds,exchange_bound,guaranteed" to OUT.csv only if the program is equal to the chip.
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); M=$HERE/../multi-fpga; C=$(cd "$1" && pwd); agents=$2 seed=$3 kind=$4 OUT=$5 state=${6:-kept} X=${EXCHANGE:-1919}
case $kind-$state in lane-kept|lane-dead|none-kept|none-dead) ;; *) echo "lane or none, kept or dead"; exit 2;; esac
export FNX_STRUMENTI=${FNX_STRUMENTI:-/home/claude/strumenti}; source "$FNX_STRUMENTI/ambiente.sh"; PY="$FNX_STRUMENTI/venv-o8/bin/python -B"
[ "$kind" = lane ] && torus=${TORUS:-18x17} extra=--lane || { torus=${TORUS:-18x18} extra=; }
[ "$state" = kept ] && keep=--keep-dead-state without= || { keep= without=--without-dead-state; }
[ -s "$C/split-$state.json" ] || $PY "$HERE/split_all.py" 1 "$C/chip.fnx" "$C/split-$state.json" $without
name=$C/$state-$kind-$seed; [ "$X" = 1919 ] || name=$name-$X
rm -f "$name.check"
$PY "$M/compile_multi.py" "$C/chip.fnx" --fpgas 8 --torus "$torus" --memories-every 4 --seeds "$seed" --exchange "$X" --transport 2032 --levels 3 --L 5 $extra $keep \
  --partition "$C/split-$state.json" --work "$C/work-$state" --processes "${PROCESSES:-2}" --out "$name" > "$name.log" 2>&1 || { tail -5 "$name.log" | cut -c1-600; exit 1; }
$PY "$HERE/run_early.py" "$C/chip.fnx" "$name" --work "$C/work-$state" --cycles "${CYCLES:-30}" --keep "$C/run-${CYCLES:-30}.pkl" | cut -c1-400 | tee "$name.check"
grep -q '^EQUAL' "$name.check"
python3 -I - "$name.report.json" "$agents,$kind,$seed" "$state" <<'END' | tee -a "$OUT"
import json, sys
r = json.load(open(sys.argv[1]))
print(sys.argv[2], r['cycles'], sys.argv[3], r['early_reads'], max(r['computation'].values()), r['exchange_tolerated'], round(r['seconds']), r['exchange_bound'], 'yes' if r['guaranteed'] else 'no', sep=',')
END
[ -n "${KEEP:-}" ] || rm -f "$name".fnx*
