#!/bin/bash
# The fast engine of run_model.cpp against Macchina::vcycle() on lr10: from a saved machine, the same K cycles with both; the whole
# state (all registers, outputs and memories) must be the same at the end. Without SAVED it starts from reset.
# Usage: bash check_engine.sh PROGRAM.fnxm WORDS.hex K OUT [SAVED]
set -euo pipefail
RUN=${RUN_MODEL:-/tmp/lr10p/run_model}; at=0; resume=()
[ $# -lt 5 ] || { at=$(od -An -t d8 -j 16 -N 8 "$5" | tr -d " "); resume=(--resume "$5"); }
for engine in reference fast; do
  rm -f "$4.$engine.state"
  "$RUN" "$1" "$2" --cycles $((at + $3)) --engine $engine --threads 2 --full-every 1000000 --state "$4.$engine.state" \
    ${resume[@]+"${resume[@]}"} > "$4.$engine.log" && code=0 || code=$?
  [ $code = 0 ] || [ $code = 3 ] || { tail -1 "$4.$engine.log"; exit 1; }
  tail -1 "$4.$engine.log"
done
done_=$(awk '/ cycles in / {print $1}' "$4.reference.log")          # fewer than K if the program ends before
[ "$done_" = "$(awk '/ cycles in / {print $1}' "$4.fast.log")" ] || { echo "not the same number of cycles"; exit 1; }
cmp "$4.reference.state" "$4.fast.state"
echo "SAME state after cycles $at to $((at + done_ - 1)): $(stat -c %s "$4.fast.state") bytes, $(sha256sum "$4.fast.state" | cut -c1-16)"
