#!/bin/bash
# One run of the bench. Usage: bash run.sh DIR HEX AGENTS SEED [more plusargs]
# Prints one line: verdict, agents, seed, options, last cycle, counts by severity and of errors by message id, seconds, memory.
# Verdict: PASS = test finished, UVM_ERROR 0 and UVM_FATAL 0; FAIL = anything else, a crash or a missing report included.
set -uo pipefail
D=$1; HEX=$2; N=$3; SEED=$4; shift 4
mkdir -p "$D/logs"
TAG=$(echo "$(basename "$HEX" .hex) $N $SEED $*" | tr -c 'A-Za-z0-9\n' _)
LOG=$D/logs/$TAG.log
timeout "${LIMIT:-3600}" "$D/obj/Vtb" +PROGRAM="$HEX" +AGENTS="$N" +verilator+seed+"$SEED" +UVM_NO_RELNOTES "$@" > "$LOG" 2>&1
RC=$?
E=$(awk '/^UVM_ERROR :/{print $3}' "$LOG"); F=$(awk '/^UVM_FATAL :/{print $3}' "$LOG"); W=$(awk '/^UVM_WARNING :/{print $3}' "$LOG")
END=$(grep -oE '\[END\] .*' "$LOG" | head -1 | cut -c7-)
IDS=$(grep -E '^UVM_(ERROR|FATAL) .*@' "$LOG" | grep -oE '\[(PROTOCOL|COHERENCE|DATA|RESULT|TRAFFIC|TIMEOUT|CFG)\]' | sort | uniq -c | awk '{printf "%s %s ", $2, $1}')
FAULT=$(grep -oE '^FAULT .*' "$LOG" | head -1)
V=FAIL; [ "$RC" = 0 ] && [ "$E" = 0 ] && [ "$F" = 0 ] && [[ "$END" == "test finished"* ]] && V=PASS
echo "$V | agents $N | seed $SEED | ${*:-defaults} | ${END:-no end} | errors ${E:-?} fatal ${F:-?} warnings ${W:-?} | ${IDS:-}| ${FAULT:+$FAULT | }$(grep -oE 'walltime [0-9.]+ s|allocated [0-9]+ MB' "$LOG" | paste -sd' ') | exit $RC"
[ $V = PASS ]
