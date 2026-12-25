#!/bin/bash
# lr10, published chip in Verilator, one thread: picks laps and repetitions with the rule of PIANO.md (section 1), then runs the program that
# all the other checks use. The rule: the fewest repetitions, among 1024, 1280, 1536 and 2048 (REPS), with which every core finishes at least 0.25
# useful instructions per cycle in 2 laps; then 3 laps, if they still do and end within 300,000 cycles (not tried if 2 laps are longer).
# On lr10 the run with 128 repetitions broke off before its report; estimated 0.09-0.10, and 0.21-0.22 with 512: smaller sizes are not tried.
# Then a program that expects a wrong
# result from the last core. A run that does not end well stops everything: it is not a program that is too small.
# Usage: bash choose_size.sh OUT     OUT/obj/VMain: built by lr10-program/count_cycles.sh. Writes OUT/expected.txt and prints it.
set -uo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); out=$1; cores=${CORES:-97}; read -ra sizes <<< "${REPS:-1024 1280 1536 2048}"
trial() { # laps, repetitions -> exit 0 busy enough, 3 not enough, 1 anything else
  local t=$out/try-$1-$2 said
  python3 -I "$HERE/make_program.py" "$t.hex" "$cores" "$1" "$2" --report && bash "$HERE/run_published.sh" "$out" "$t.hex" "$t.bus" || return 1
  said=$(python3 -I "$HERE/read_report.py" "$t.bus" "$cores" 2>&1) && { echo "$said"; return 0; }
  echo "$said"; [[ $said == *$'\n'"BELOW "* ]] && return 3; return 1; }
set -m      # every trial is a process group of its own, so that those no longer needed can be ended whole
m=""; declare -A pid
end_trials() { local r; for r in "${!pid[@]}"; do kill -- -"${pid[$r]}" 2>/dev/null; done; }
stop() { echo "STOP: $*"; end_trials; exit 1; }
for r in "${sizes[@]}"; do trial 2 $r > "$out/try-2-$r.log" 2>&1 & pid[$r]=$!; done      # one thread each
for r in "${sizes[@]}"; do
  wait "${pid[$r]}"; code=$?; echo "== 2 laps, $r repetitions: $code"; cat "$out/try-2-$r.log"
  [ $code = 0 ] && { m=$r; break; }
  [ $code = 3 ] || stop "this run did not end well"
done
[ -n "$m" ] || stop "no size keeps the cores busy enough"
end_trials
end() { sed -n 's/.*first mmio write at cycle \([0-9]*\);.*/\1/p' "$out/try-$1-$m.log"; }
laps=2
if [ "$(end 2)" -le 300000 ]; then
  trial 3 "$m" > "$out/try-3-$m.log" 2>&1; code=$?; echo "== 3 laps, $m repetitions: $code"; cat "$out/try-3-$m.log"
  [ $code = 0 ] || [ $code = 3 ] || stop "this run did not end well"
  [ $code = 0 ] && [ "$(end 3)" -le 300000 ] && laps=3
fi
echo "chosen: $laps laps, $m repetitions"; t=$out/program
python3 -I "$HERE/make_program.py" "$t.hex" "$cores" "$laps" "$m" || exit 1
python3 -I "$HERE/make_program.py" "$t-wrong.hex" "$cores" "$laps" "$m" --wrong $((cores - 1)) || exit 1
bash "$HERE/run_published.sh" "$out" "$t.hex" "$t.bus" > "$t.log" 2>&1 & a=$!
bash "$HERE/run_published.sh" "$out" "$t-wrong.hex" "$t-wrong.bus" > "$t-wrong.log" 2>&1 & b=$!
wait $a; good=$?; wait $b; wrong=$?
echo "== the program"; cat "$t.log"; echo "== one expected result wrong (core $((cores - 1)))"; cat "$t-wrong.log"
[ $good = 0 ] || stop "the program did not end well"
[ $wrong != 0 ] && grep -q "Test failed with toHost *$((cores + 1))$" "$t-wrong.log" || stop "the wrong result was not reported as core $((cores - 1))"
python3 -I "$HERE/bus_fingerprint.py" "$t.bus" > "$t.prints" || stop "no fingerprints: $(cat "$t.prints")"
{ echo "size $cores $laps $m"; echo "words $(sha256sum < "$t.hex" | cut -d' ' -f1)"
  sed -n 's/^@ *\([0-9]*\): Test passed.*/cycles \1/p; s/^N4A4 /prints /p' "$t.log"; cat "$t.prints"; } > "$out/expected.txt"
python3 -I "$HERE/bus_fingerprint.py" --check "$out/expected.txt" || stop "expected.txt is not whole"
sed 's/^/EXPECTED /' "$out/expected.txt"
