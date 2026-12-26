#!/bin/bash
# P3: the whole lr10, all 97 cores at work, from reset to the end of the test, against the published chip in Verilator, which ran on another machine and left only
# fingerprints (lr10-all-cores/results/expected.txt): both buses at every cycle, then the 64 KiB memory. In pieces: started again, it goes on from the last one, and the
# blocks of 10,000 cycles that are whole are compared after each piece. Exit code 0: right; anything else: not.
# Usage: bash run_lr10.sh lane|none [THREADS]      after build_lr10.sh      -> W/lr10/KIND.all.*
#   STEP: cycles of a piece (20000). LIMIT_CYCLES: a trial that stops there, compared as far as the last whole block. MINUTES: no new piece after so many; then it is not finished.
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); source "$HERE/env.sh"; P=$LAB/lr10-program A=$LAB/lr10-all-cores; kind=$1; expected=${EXPECTED:-$A/results/expected.txt}; o=$W/lr10/$kind.all
python3 -I "$A/bus_fingerprint.py" --check "$expected"
read -r _ cores laps reps < <(grep '^size ' "$expected"); python3 -I "$A/make_program.py" "$o.hex" "$cores" "$laps" "$reps"
[ "$(sha256sum < "$o.hex" | cut -d' ' -f1)" = "$(sed -n 's/^words //p' "$expected")" ] || { echo "not the expected program"; exit 1; }
of=$(sha256sum "$W/lr10/$kind.run" "$o.hex" "$W/run_v4" | cut -d' ' -f1 | tr '\n' ' ')
if [ -f "$o.of" ] && [ "$(cat "$o.of")" != "$of" ]; then echo "$o.* are of another program or engine: take them away first"; exit 1; fi
[ -f "$o.of" ] || rm -f "$o.at"; echo "$of" > "$o.of"; echo "RUN OF $kind $of"
limit=${LIMIT_CYCLES:-$(($(sed -n 's/^cycles //p' "$expected") + 5000))}; at=0 resume=()
[ "$limit" -le $(($(sed -n 's/^cycles //p' "$expected") + 5000)) ] || { echo "LIMIT_CYCLES past the end of the test: leave it out"; exit 1; }
[ ! -f "$o.at" ] || { at=$(cat "$o.at"); resume=(--resume "$o.saved.$at"); echo "goes on from cycle $at"; head -n $((at + 1)) "$o.txt" > "$o.cut"; mv "$o.cut" "$o.txt"; head -n "$at" "$o.marks" > "$o.cut"; mv "$o.cut" "$o.marks"; }
[ "$at" -lt "$limit" ] || [ -n "${LIMIT_CYCLES:-}" ] || { echo "already at cycle $at, without the end of the test"; exit 1; }
code=3
while [ $code = 3 ] && [ "$at" -lt "$limit" ]; do
  [ $((SECONDS / 60)) -lt "${MINUTES:-100000}" ] || { echo "NOT FINISHED: stopped at cycle $at after $((SECONDS / 60)) minutes"; [ "$at" = 0 ] || python3 -I "$HERE/mark_blocks.py" "$o.marks"; exit 1; }
  next=$((at + ${STEP:-20000})); [ $next -le "$limit" ] || next=$limit
  "$W/run_v4" "$W/lr10/$kind.run" "$o.hex" --cycles $next --threads "${2:-4}" --trace "$o.txt" --marks "$o.marks" --state "$o.state" --save "$o.new" ${resume[@]+"${resume[@]}"} \
    | tee -a "$o.log" | cut -c1-300 && code=0 || code=$?
  [ $code = 0 ] || [ $code = 3 ] || exit $code
  [ $code = 3 ] || break                                             # the end: the last saved machine stays, so that the same command makes the last piece and every comparison again
  [ $next -lt 20000 ] || python3 -I "$HERE/first_blocks.py" "$o.txt" "$expected"
  mv "$o.new" "$o.saved.$next"; echo $next > "$o.at"; [ "$at" = 0 ] || rm -f "$o.saved.$at"; at=$next; resume=(--resume "$o.saved.$at")
done
if [ $code = 3 ] && [ "$at" -lt "$(sed -n 's/^cycles //p' "$expected")" ] && [ -n "${LIMIT_CYCLES:-}" ]; then
  python3 -I "$HERE/first_blocks.py" "$o.txt" "$expected"; python3 -I "$HERE/mark_blocks.py" "$o.marks"; echo "A TRIAL: only the first $limit cycles"; exit 0
fi
python3 -I "$A/bus_fingerprint.py" "$o.txt" --expect "$expected"     # says DIFFERENT too if the test never ends
{ echo "== mt-mm_all"; sed -n 's/^prints /N4A4 /p' "$expected"; } > "$o.count"      # the form that check_memory.py reads
python3 -I "$P/check_memory.py" "$W/lr10/$kind" "$o.state" "$o.count" all "$o.hex"
python3 -I "$HERE/mark_blocks.py" "$o.marks"
echo "THE WHOLE RUN IS RIGHT"
