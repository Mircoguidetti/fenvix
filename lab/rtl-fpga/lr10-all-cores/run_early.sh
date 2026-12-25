#!/bin/bash
# Stands in for run_model when lr10-program/faults.py runs a faulty program: same arguments, but the run is made in pieces and stops after
# the piece in which the outputs differ from REFERENCE (exit 3, as a run that is not finished). faults.py then finds the same first
# difference in the shorter trace. A run that never differs is whole, and its trace, state and exit code are those of run_model.
# Environment: RUN_MODEL, REFERENCE (trace of run_verilator).    Usage: run_early.sh PROGRAM WORDS --cycles N ... --trace T --state S ...
set -uo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); args=("$@"); limit=0; trace=""
for ((i = 2; i < $#; i += 2)); do case ${args[i]} in --cycles) limit=${args[i + 1]};; --trace) trace=${args[i + 1]};; esac; done
save=$trace.saved; resume=()
trap 'rm -f "$save" "$save.new"' EXIT
for at in 3000 12000 40000 "$limit"; do
  [ "$at" -lt "$limit" ] || at=$limit
  "$RUN_MODEL" "$@" --cycles "$at" --save "$save.new" ${resume[@]+"${resume[@]}"}; code=$?
  [ $code = 3 ] && [ "$at" -lt "$limit" ] || exit $code
  said=$(python3 -I "$HERE/../lr10-program/compare.py" "$trace" "$REFERENCE" --partial "$at" 2>&1); differs=$?
  [ $differs = 0 ] || [[ $said == "DIFFERENT: cycle "* ]] || { echo "TROUBLE: $said"; exit 4; }
  [ $differs = 0 ] || exit 3
  mv "$save.new" "$save"; resume=(--resume "$save")
done
