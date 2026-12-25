#!/bin/bash
# hard_states in JOBS pieces at the same time, then one answer. This is the only command needed for a compiled chip.
# Usage: bash hard_states.sh OUT PROGRAM.fnxm CHIP.fnx STATES JOBS [--first I] [other options of hard_states: --seed, --style, --removed, --faults ...]
#   3x3:  bash hard_states.sh /tmp/lr10p/hard/3x3 $W/3x3/all.fnxm $W/3x3/all.lavoro/chip.fnx 20000 4
#   lr10: bash hard_states.sh /tmp/lr10p/hard/lr10 $W/10x10/prog.fnxm $W/10x10/chip.fnx 20000 4 --removed $W/10x10/prog.tolti.txt
# The states are those of style paths:1000 and seed 1 if nothing else is said. Exit 0 only if every piece was compared to the end and is equal.
# With --faults: OUT.txt has one line per fault, seen if a piece sees it. The logs of the pieces: OUT.1.log, OUT.2.log ...
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); W=${W:-/tmp/lr10p}
[ $# -ge 5 ] || { sed -n 2,8p "$0"; exit 2; }
out=$1; program=$2; chip=$3; states=$4; jobs=$5; shift 5
first=0; [ "${1:-}" != --first ] || { first=$2; shift 2; }
mkdir -p "$(dirname "$out")"; run=$W/hard_states
new=0; for f in hard_states.cpp chip.h cone.h states.h ../lr10-program/run_model.cpp ../lr10-program/stimulus.h ../fase3/modello/motore.cpp; do [ "$run" -nt "$HERE/$f" ] || new=1; done
[ $new = 0 ] || g++ -std=c++17 -O3 -march=native -Wall -Wno-unused-function -Wno-subobject-linkage -pthread "$HERE/hard_states.cpp" -o "$run"
rm -f "$out".[0-9]*.log "$out.txt"
[[ " $* " == *" --style "* ]] || set -- --style paths:1000 "$@"
pids=(); logs=()
for ((j = 0; j < jobs; j++)); do
  from=$((first + states * j / jobs)); to=$((first + states * (j + 1) / jobs)); [ $to -gt $from ] || continue
  "$run" "$program" "$chip" "$@" --first $from --states $((to - from)) > "$out.$((j + 1)).log" 2>&1 & pids+=($!); logs+=("$out.$((j + 1)).log")
done
bad=0; for p in "${pids[@]}"; do wait "$p" || bad=$?; done
[ $bad = 0 ] || { grep -hE "^(DIFFERENT|TROUBLE)" "${logs[@]}" || tail -qn 2 "${logs[@]}"; echo "NOT EQUAL, or not compared: see $out.*.log"; exit 1; }
python3 -I "$HERE/merge.py" "$first" "$states" "${logs[@]}" | tee "$out.txt"
