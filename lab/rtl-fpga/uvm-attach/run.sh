#!/bin/bash
# One run with the two programs. Usage: bash run.sh CHIP_DIR BIN_DIR UVM_DIR NAME HEX AGENTS SEED [plusargs]    (logs in UVM_DIR/runs/NAME.log and NAME.engine)
#   ENGINE="options of attach_engine"   THREADS (2)   UVM_ON, ENGINE_ON  processors, as in taskset   UVM_END  options of timeout for UVM, to kill it halfway
# Prints one line like uvm-packets/run.sh, with the counters of the link and of the engine.
set -uo pipefail
C=$1; B=$2; U=$3; NAME=$4; HEX=$5; N=$6; SEED=$7; shift 7
mkdir -p "$U/runs"; LOG=$U/runs/$NAME.log; ELOG=$U/runs/$NAME.engine; SOCK=/tmp/fnx-attach-$$; LAST=${LIMIT:-3600}
# shellcheck disable=SC2086
timeout "$LAST" ${ENGINE_ON:+taskset -c $ENGINE_ON} "$B/attach_engine" --program "$C/prog.fnxm" --native "$C/native.so" --socket "$SOCK" --threads "${THREADS:-2}" ${ENGINE:-} > "$ELOG" 2>&1 &
P=$!
# shellcheck disable=SC2086
timeout ${UVM_END:-$LAST} ${UVM_ON:+taskset -c $UVM_ON} "$U/obj/Vtb" +SOCKET="$SOCK" +PROGRAM="$HEX" +AGENTS="$N" +verilator+seed+"$SEED" +UVM_NO_RELNOTES "$@" > "$LOG" 2>&1
RC=$?; wait $P; EC=$?
E=$(awk '/^UVM_ERROR :/{print $3}' "$LOG"); F=$(awk '/^UVM_FATAL :/{print $3}' "$LOG")
END=$(grep -oE '\[END\] .*' "$LOG" | head -1 | sed 's/^\[END\] *//')
IDS=$(grep -E '^UVM_(ERROR|FATAL) .*@' "$LOG" | grep -oE '\[[A-Z]+\]' | sort | uniq -c | awk '{printf "%s %s ", $2, $1}')
V=FAIL; [ "$RC" = 0 ] && [ "$EC" = 0 ] && [ "$E" = 0 ] && [ "$F" = 0 ] && [[ "$END" == "test finished"* ]] && V=PASS
echo "$V | $NAME | agents $N | seed $SEED | ${END:-no end} | errors ${E:-?} fatal ${F:-?} | ${IDS:-}| $(grep -hE '^(ATTACH|REASONS|ENGINE |SAME|TWIN|FAULT)|^LINK CLOSED' "$LOG" "$ELOG" | cut -c1-400 | paste -sd'|') | exit $RC, engine $EC"
[ $V = PASS ]
