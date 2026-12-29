#!/bin/bash
# One program of lr10 (or of another chip) for 8 FPGAs with 5 stages, checked against the chip. Usage: bash cycles.sh CHIP_DIR AGENTS SEED lane|none OUT.csv [trim|dead|kept]
#   CHIP_DIR   chip.fnx, from chip.sh or lr10-program/convert.sh
#   trim (if nothing is said): without the state that neither the outputs nor UVM need (trim.py), itself compared with the whole chip (same_circuit.py)
#   dead: without the state that no output needs, as in the programs already measured     kept: with all of it
#   TORUS (18x17 with the lane, 18x18 without), CYCLES of the check (30), KEEP=1 keeps the program, EXCHANGE (1919): another one is another column of numbers, in another OUT.csv
# Adds "agents,kind,seed,cycles,state,early_reads,computation,exchange_tolerated,seconds,exchange_bound,guaranteed" to OUT.csv only if the program is equal to the chip.
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); M=$HERE/../multi-fpga; C=$(cd "$1" && pwd); agents=$2 seed=$3 kind=$4 OUT=$5 state=${6:-trim} X=${EXCHANGE:-1919}
case $kind-$state in lane-trim|none-trim|lane-kept|lane-dead|none-kept|none-dead) ;; *) echo "lane or none; trim, dead or kept"; exit 2;; esac
export FNX_STRUMENTI=${FNX_STRUMENTI:-/home/claude/strumenti}; source "$FNX_STRUMENTI/ambiente.sh"; PY="$FNX_STRUMENTI/venv-o8/bin/python -B"
[ "$kind" = lane ] && torus=${TORUS:-18x17} extra=--lane || { torus=${TORUS:-18x18} extra=; }
[ "$state" = dead ] && keep= without=--without-dead-state || { keep=--keep-dead-state without=; }
chip=$C/chip.fnx
if [ "$state" = trim ]; then
  chip=$C/trim.fnx; [ -s "$chip" ] || $PY "$HERE/trim.py" "$C/chip.fnx" "$chip"
  now=$(cat "$C/chip.fnx" "$chip" "$chip.removed.txt" "$HERE/same_circuit.py" | sha256sum)
  grep -qsF "$now" "$C/same.txt" || { $PY "$HERE/same_circuit.py" "$C/chip.fnx" "$chip"; echo "$now" > "$C/same.txt"; }                     # trim.fnx is this chip, for every state
fi
run=$C/run-${CYCLES:-30}-$(cat "$chip" "$HERE/run_early.py" "$HERE/reach.py" | sha256sum | cut -c1-12).pkl
[ -s "$C/split-$state.json" ] || $PY "$HERE/split_all.py" 1 "$chip" "$C/split-$state.json" $without
name=$C/$state-$kind-$seed; [ "$X" = 1919 ] || name=$name-$X
rm -f "$name.check"
$PY "$M/compile_multi.py" "$chip" --fpgas 8 --torus "$torus" --memories-every 4 --seeds "$seed" --exchange "$X" --transport 2032 --levels 3 --L 5 $extra $keep \
  --partition "$C/split-$state.json" --work "$C/work-$state" --processes "${PROCESSES:-2}" --out "$name" > "$name.log" 2>&1 || { tail -5 "$name.log" | cut -c1-600; exit 1; }
$PY "$HERE/run_early.py" "$chip" "$name" --work "$C/work-$state" --cycles "${CYCLES:-30}" --keep "$run" | cut -c1-400 | tee "$name.check"
grep -q '^EQUAL' "$name.check"
python3 -I - "$name.report.json" "$agents,$kind,$seed" "$state" <<'END' | tee -a "$OUT"
import json, sys
r = json.load(open(sys.argv[1]))
print(sys.argv[2], r['cycles'], sys.argv[3], r['early_reads'], max(r['computation'].values()), r['exchange_tolerated'], round(r['seconds']), r['exchange_bound'], 'yes' if r['guaranteed'] else 'no', sep=',')
END
[ -n "${KEEP:-}" ] || rm -f "$name".fnx*
