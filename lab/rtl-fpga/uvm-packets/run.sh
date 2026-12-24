#!/bin/bash
# One run. Usage: bash run.sh OUT_DIR NAME HEX AGENTS SEED [more plusargs]      (OUT_DIR built by build.sh; log in OUT_DIR/runs/NAME.log)
# Prints one line like uvm-reference-bench/run.sh: verdict, last cycle, errors by name, seconds, replay and packet counters.
set -uo pipefail
D=$1; NAME=$2; HEX=$3; N=$4; SEED=$5; shift 5
mkdir -p "$D/runs"; LOG=$D/runs/$NAME.log
timeout "${LIMIT:-3600}" "$D/obj/Vtb" +PROGRAM="$HEX" +AGENTS="$N" +verilator+seed+"$SEED" +UVM_NO_RELNOTES "$@" > "$LOG" 2>&1
RC=$?
E=$(awk '/^UVM_ERROR :/{print $3}' "$LOG"); F=$(awk '/^UVM_FATAL :/{print $3}' "$LOG")
END=$(grep -oE '\[END\] .*' "$LOG" | head -1 | sed 's/^\[END\] *//')
IDS=$(grep -E '^UVM_(ERROR|FATAL) .*@' "$LOG" | grep -oE '\[[A-Z]+\]' | sort | uniq -c | awk '{printf "%s %s ", $2, $1}')
V=FAIL; [ "$RC" = 0 ] && [ "$E" = 0 ] && [ "$F" = 0 ] && [[ "$END" == "test finished"* ]] && V=PASS
echo "$V | $NAME | agents $N | seed $SEED | ${END:-no end} | errors ${E:-?} fatal ${F:-?} | ${IDS:-}| $(grep -hoE '^(PACKETS|REPLAY|TIME|FAULT) .*|walltime [0-9.]+ s' "$LOG" | paste -sd'|') | exit $RC"
[ $V = PASS ]
