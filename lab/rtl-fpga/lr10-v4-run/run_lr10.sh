#!/bin/bash
# P3: the whole lr10, all 97 cores at work, from reset to the end of the test, against the published chip in Verilator, which ran on another machine and left only
# fingerprints (lr10-all-cores/results/expected.txt): both buses at every cycle, then the 64 KiB memory. In pieces: started again, it goes on from the last one.
# Usage: bash run_lr10.sh lane|none [THREADS]      after build_lr10.sh      -> W/lr10/KIND.all.*
#   STEP: cycles of a piece (20000). LIMIT_CYCLES: stops there, with a comparison of the blocks of 10,000 cycles that are whole.
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); source "$HERE/env.sh"; P=$LAB/lr10-program A=$LAB/lr10-all-cores; kind=$1; expected=$A/results/expected.txt; o=$W/lr10/$kind.all
python3 -I "$A/bus_fingerprint.py" --check "$expected"
read -r _ cores laps reps < <(grep '^size ' "$expected"); python3 -I "$A/make_program.py" "$o.hex" "$cores" "$laps" "$reps"
[ "$(sha256sum < "$o.hex" | cut -d' ' -f1)" = "$(sed -n 's/^words //p' "$expected")" ] || { echo "not the expected program"; exit 1; }
limit=${LIMIT_CYCLES:-$(($(sed -n 's/^cycles //p' "$expected") + 5000))}; at=0 resume=()
[ ! -f "$o.at" ] || { at=$(cat "$o.at"); resume=(--resume "$o.saved.$at"); echo "goes on from cycle $at"; head -n $((at + 1)) "$o.txt" > "$o.cut"; mv "$o.cut" "$o.txt"; head -n "$at" "$o.marks" > "$o.cut"; mv "$o.cut" "$o.marks"; }
code=3
while [ $code = 3 ] && [ "$at" -lt "$limit" ]; do
  next=$((at + ${STEP:-20000})); [ $next -le "$limit" ] || next=$limit
  "$W/run_v4" "$W/lr10/$kind.run" "$o.hex" --cycles $next --threads "${2:-4}" --trace "$o.txt" --marks "$o.marks" --state "$o.state" --save "$o.new" ${resume[@]+"${resume[@]}"} \
    | tee -a "$o.log" | cut -c1-300 && code=0 || code=$?
  [ $code = 0 ] || [ $code = 3 ] || exit $code
  mv "$o.new" "$o.saved.$next"; echo $next > "$o.at"; [ "$at" = 0 ] || rm -f "$o.saved.$at"; at=$next; resume=(--resume "$o.saved.$at")
done
if [ $code = 3 ]; then                                               # not the end of the test: only the whole blocks
  python3 -I "$HERE/first_blocks.py" "$o.txt" "$expected"; exit
fi
python3 -I "$A/bus_fingerprint.py" "$o.txt" --expect "$expected"
{ echo "== mt-mm_all"; sed -n 's/^prints /N4A4 /p' "$expected"; } > "$o.count"      # the form that check_memory.py reads
python3 -I "$P/check_memory.py" "$W/lr10/$kind" "$o.state" "$o.count" all "$o.hex"
python3 -I "$HERE/mark_blocks.py" "$o.marks"
