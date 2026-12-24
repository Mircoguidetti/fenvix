#!/bin/bash
# lr10, published chip in Verilator, one thread: picks laps and repetitions with the rule of PIANO.md (section 1), then runs the program that
# all the other checks use. The rule: the fewest repetitions, among 64, 128, 256, 512 and 1024, with which every core finishes at least 0.25
# useful instructions per cycle; 3 laps if they end within 300,000 cycles, if not 2. Then a program that expects a wrong result from the last core.
# Usage: bash choose_size.sh OUT     OUT/obj/VMain: built by lr10-program/count_cycles.sh. Prints the lines of expected.txt, marked "EXPECTED ".
set -uo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); out=$1; cores=${CORES:-97}
trial() { # laps, repetitions
  local t=$out/try-$1-$2
  python3 -I "$HERE/make_program.py" "$t.hex" "$cores" "$1" "$2" --report && bash "$HERE/run_published.sh" "$out" "$t.hex" "$t.bus" && \
    python3 -I "$HERE/read_report.py" "$t.bus" "$cores"; echo "exit $?"; }
chosen=""
for laps in 3 2; do
  for group in "64 128 256 512" 1024; do          # four at a time: one thread each
    for m in $group; do trial $laps "$m" > "$out/try-$laps-$m.log" 2>&1 & done; wait
    for m in $group; do echo "== $laps laps, $m repetitions"; cat "$out/try-$laps-$m.log"; done
    for m in $group; do
      [ -z "$chosen" ] && [ "$(tail -1 "$out/try-$laps-$m.log")" = "exit 0" ] && chosen="$laps $m"
    done
    [ -z "$chosen" ] || break
  done
  end=$(sed -n 's/.*first mmio write at cycle \([0-9]*\);.*/\1/p' "$out/try-${chosen/ /-}.log" 2>/dev/null)
  [ -n "$chosen" ] || { echo "with $laps laps no size keeps the cores busy enough"; [ $laps = 2 ] && exit 1; continue; }
  [ $laps = 2 ] || [ "$end" -le 300000 ] || { echo "$chosen ends at cycle $end: too long, 2 laps"; chosen=""; continue; }
  break
done
read -r laps m <<< "$chosen"; t=$out/program
echo "chosen: $laps laps, $m repetitions"
python3 -I "$HERE/make_program.py" "$t.hex" "$cores" "$laps" "$m" || exit 1
python3 -I "$HERE/make_program.py" "$t-wrong.hex" "$cores" "$laps" "$m" --wrong $((cores - 1)) || exit 1
bash "$HERE/run_published.sh" "$out" "$t.hex" "$t.bus" > "$t.log" 2>&1 & a=$!
bash "$HERE/run_published.sh" "$out" "$t-wrong.hex" "$t-wrong.bus" > "$t-wrong.log" 2>&1 & b=$!
wait $a && wrong=0 || wrong=1
wait $b && { echo "WRONG EXPECTED RESULT NOT SEEN"; wrong=1; }
echo "== the program"; cat "$t.log"; echo "== one expected result wrong (core $((cores - 1)))"; cat "$t-wrong.log"
grep -q "Test failed" "$t-wrong.log" || { echo "the wrong program did not end with Test failed"; wrong=1; }
{ echo "size $cores $laps $m"; echo "words $(sha256sum < "$t.hex" | cut -d' ' -f1)"
  sed -n 's/^@ *\([0-9]*\): Test passed.*/cycles \1/p; s/^N4A4 /prints /p' "$t.log"; python3 -I "$HERE/bus_fingerprint.py" "$t.bus" || wrong=1; } | sed 's/^/EXPECTED /'
exit $wrong
