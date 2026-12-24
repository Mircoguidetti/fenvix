#!/bin/bash
# A long run of the model in pieces, so that it can be stopped and taken up again: every STEP cycles the whole machine is saved.
# Started again with the same arguments it goes on from the last save (lines of the trace after the save are dropped; the save itself says its cycle).
# Usage: bash run_long.sh PROGRAM.fnxm WORDS.hex OUT STEP LIMIT [THREADS]     -> OUT.txt (trace), OUT.state (at the end), OUT.log
# OUT belongs to one program and one set of words: with others the script stops and touches nothing.
# FULL_EVERY: cycles between two full checks of Macchina::fine() (default 100).
# One at a time on the same OUT; a finished run is not done again.
# Exit 0: test_done came. 3: LIMIT cycles without it. Other: the model stopped, the message is in OUT.log.
set -uo pipefail
RUN=${RUN_MODEL:-/tmp/lr10p/run_model}; program=$1; words=$2; out=$3; step=$4; limit=$5; threads=${6:-4}
at=0; resume=()
exec 9> "$out.lock"; flock -n 9 || { echo "$out is already running"; exit 1; }
sum=$(cat "$program" "$words" | sha256sum | cut -d" " -f1) || exit 2
if [ -f "$out.sum" ]; then [ "$(cat "$out.sum")" = "$sum" ] || { echo "$out belongs to another program"; exit 1; }
elif [ -f "$out.saved" ]; then echo "$out.saved without $out.sum: unknown program, nothing touched"; exit 1
else echo "$sum" > "$out.sum"; fi
[ ! -f "$out.finished" ] || { echo "$out is already finished"; exit 0; }
if [ -f "$out.saved" ]; then
  at=$(od -An -t d8 -j 16 -N 8 "$out.saved" | tr -d " "); resume=(--resume "$out.saved")
  head -n $((at + 1)) "$out.txt" > "$out.tmp" && [ "$(wc -l < "$out.tmp")" = $((at + 1)) ] || { echo "the trace is shorter than the save"; exit 1; }
  mv "$out.tmp" "$out.txt"; echo "taken up at cycle $at" >> "$out.log"
else rm -f "$out.txt" "$out.log"; fi
while [ "$at" -lt "$limit" ]; do
  at=$((at + step)); [ "$at" -le "$limit" ] || at=$limit
  "$RUN" "$program" "$words" --cycles "$at" --threads "$threads" --trace "$out.txt" --state "$out.state" --save "$out.new" --full-every "${FULL_EVERY:-100}" \
    ${resume[@]+"${resume[@]}"} >> "$out.log" 2>&1; code=$?
  [ $code != 0 ] || touch "$out.finished"
  [ $code = 3 ] || exit $code
  mv "$out.new" "$out.saved"; resume=(--resume "$out.saved")
done
exit 3
