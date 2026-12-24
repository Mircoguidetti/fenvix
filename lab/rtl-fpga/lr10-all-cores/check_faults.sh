#!/bin/bash
# Faults in the compiled 3x3: N instructions picked by lr10-program/faults.py with SEED, tried with one program; or, with the word
# "states", the same faulty programs from random states (run_states).
# Series of states (states.py): random and low, 60 cycles, random registers every 10; many, 300 cycles, random registers at every one.
# Usage: bash check_faults.sh program NAME N SEED [JOBS]     after check_3x3.sh NAME            -> W/faults/NAME-SEED.txt
#        bash check_faults.sh states NAME N SEED [JOBS]      after the line above, same N, SEED -> W/faults/states-SEED.txt
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); W=${W:-/tmp/lr10p}; name=$2; n=$3; seed=$4; jobs=${5:-4}; out=$W/faults/$name-$seed
export RUN_MODEL=$W/run_model REFERENCE=$W/3x3/$name.reference; mkdir -p "$W/faults"
if [ "$1" = program ]; then
  cycles=$(($(wc -l < "$REFERENCE") - 1))
  python3 -I "$HERE/../lr10-program/faults.py" "$HERE/run_early.sh" "$W/3x3/all.fnxm" "$W/3x3/$name.hex" "$REFERENCE" "$W/3x3/$name.bus" "$out" \
    --instructions "$n" --seed "$seed" --jobs "$jobs" --cycles $((cycles + 500)) > "$out.txt" && code=0 || code=$?
  tail -1 "$out.txt"; exit $code
fi
one() { # number of the instruction: what the two series of states say
  for s in random low many; do
    said=$("$W/run_states" "$1/instruction-$2.fnxm" "$W/3x3/states-$s.bin") && code=0 || code=$?
    case $code in 0) echo "$2 $s NOT SEEN";; 1) echo "$2 $s SEEN: ${said:0:200}";; *) echo "$2 $s NO COMPARISON: $said";; esac
  done; }
export -f one; export W
for s in random low many; do "$W/run_states" "$W/3x3/all.fnxm" "$W/3x3/states-$s.bin"; done      # without faults it must be equal
seq 0 $((n - 1)) | xargs -P "$jobs" -I{} bash -c 'one "$0" {}' "$out" | sort -n > "$W/faults/states-$seed.txt"
if grep "NO COMPARISON" "$W/faults/states-$seed.txt"; then exit 1; fi      # never counted as not seen
[ "$(wc -l < "$W/faults/states-$seed.txt")" = $((3 * n)) ]
echo "$(grep " SEEN: " "$W/faults/states-$seed.txt" | cut -d" " -f1 | sort -u | wc -l) of $n seen from random states"
