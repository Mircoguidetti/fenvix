#!/bin/bash
# The fast engine of run_model.cpp against Macchina::vcycle() on lr10: from a saved machine, the same K cycles with both; the whole
# state (all registers, outputs and memories) must be the same at the end. Without SAVED it starts from reset.
# Usage: bash check_engine.sh PROGRAM.fnxm WORDS.hex K OUT [SAVED]
set -euo pipefail
RUN=${RUN_MODEL:-/tmp/lr10p/run_model}; at=0; resume=()
[ $# -lt 5 ] || { at=$(od -An -t d8 -j 16 -N 8 "$5" | tr -d " "); resume=(--resume "$5"); }
for engine in reference fast; do
  rm -f "$4.$engine.state"
  "$RUN" "$1" "$2" --cycles $((at + $3)) --engine $engine --threads 2 --full-every 1000000 --state "$4.$engine.state" ${resume[@]+"${resume[@]}"} | tail -1 || true
done
cmp "$4.reference.state" "$4.fast.state"
echo "SAME state after cycles $at to $((at + $3 - 1)): $(stat -c %s "$4.fast.state") bytes, $(sha256sum "$4.fast.state" | cut -c1-16)"
