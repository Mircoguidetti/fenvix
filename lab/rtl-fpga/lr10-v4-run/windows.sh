#!/bin/bash
# P5, and P3b with CHIP: some windows of a run that has been made already, from the state that it had there. The states are made again with run_v4: the marks up to there have
# to be those of the whole run. Usage: [CHIP=chip.fnx] bash windows.sh PROGRAM RUN N PARALLEL CYCLE...
#   PROGRAM: the files of the compiler and PROGRAM.run. RUN: RUN.txt and RUN.marks of the whole run, WORDS its program (RUN.hex if not given). N: cycles of each window.
#   PARALLEL: windows together. CYCLE: where each window begins, in order, after the reset. CASES: some of longest, over, random.
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); source "$HERE/env.sh"; program=$1 run=$2 n=$3 parallel=$4; shift 4; words=${WORDS:-$run.hex}; t=$program.windows
rm -rf "$t"; mkdir "$t"; resume=()
advance() { "$W/run_v4" "$program.run" "$words" --cycles "$1" --threads 4 --trace "$t/trace" --marks "$t/marks" --state "$t/state.$1" --save "$t/new" ${resume[@]+"${resume[@]}"} > "$t/log" || [ $? = 3 ] || { cat "$t/log"; exit 1; }
  mv "$t/new" "$t/saved"; resume=(--resume "$t/saved"); }
for at in "$@"; do advance "$at"; for k in $(printf '%s\n' "$n" ${CHIP:+50} | sort -nu); do advance $((at + k)); done; done
lines=$(wc -l < "$t/marks"); head -n "$lines" "$run.marks" | cmp - "$t/marks"; head -n $((lines + 1)) "$run.txt" | cmp - "$t/trace"; echo "the states are those of the whole run: the same marks and trace for $lines cycles"
{
  for at in "$@"; do
    [ -z "${CHIP:-}" ] || echo "$HERE/chip_window.py $CHIP $program $words $t/state.$at $run.txt $run.marks $t/state.$((at + 50)) --at $at --cycles 50"
    for x in ${CASES:-longest over random}; do echo "$HERE/delays.py $program $t/state.$at $run.txt $t/state.$((at + n)) --at $at --cycles $n --transport $x --seed $at"; done
  done
} | xargs -P "$parallel" -I{} bash -c "$PY {} || { echo 'WRONG: {}'; exit 1; }"
echo "every window is right"
