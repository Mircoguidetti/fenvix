#!/bin/bash
# UVM with the tape in place of the engine (tape.cpp), or with the tape recorder between them.
# Usage: bash tape.sh record TAPE_BIN CHIP_DIR BIN_DIR UVM_DIR NAME HEX AGENTS TAPE_FILE STIM [plusargs]     a run with the real engine, written on the tape
#        bash tape.sh play   TAPE_BIN WAIT_US  -      UVM_DIR NAME HEX AGENTS TAPE_FILE STIM [plusargs]     the same questions, byte for byte; UVM alone on processor UVM_ON (3), the tape on 0
# Prints what the tape says, the counters of the link and the exits. VTB: a command to put before the UVM program (callgrind). The log stays in UVM_DIR/runs/NAME.log
set -uo pipefail
WHAT=$1; T=$2; C=$3; B=$4; U=$5; NAME=$6; HEX=$7; N=$8; F=$9; STIM=${10}; shift 10; mkdir -p "$U/runs"; LOG=$U/runs/$NAME.log; S=/tmp/fnx-tape-$$; EC=-
if [ "$WHAT" = record ]; then
  "$B/attach_engine" --program "$C/prog.fnxm" --native "$C/native.so" --socket "$S.e" --threads "${THREADS:-3}" --wait-ms 600000 ${ENGINE:-} > "$U/runs/$NAME.engine" 2>&1 & E=$!
  "$T" record "$F" "$S" "$S.e" > "$S.log" 2>&1 & P=$!
else taskset -c 0 "$T" $([ -n "${TURNED:-}" ] && echo "turned $F $S $TURNED" || echo "play $F $S $C") > "$S.log" 2>&1 & P=$!; fi
# shellcheck disable=SC2086
taskset -c "${UVM_ON:-3}" ${VTB:-} "$U/obj/Vtb" +SOCKET="$S" +PROGRAM="$HEX" +AGENTS="$N" +verilator+seed+1 +UVM_NO_RELNOTES +STIM="$STIM" "$@" > "$LOG" 2>&1
RC=$?; wait $P; PC=$?; [ "$WHAT" != record ] || { wait $E; EC=$?; }
echo "$NAME | agents $N | $(cat "$S.log") | $(grep -hE '^ATTACH' "$LOG") | errors $(awk '/^UVM_ERROR :/{print $3}' "$LOG") | exit $RC, tape $PC, engine $EC"; rm -f "$S.log"
[ "$RC$PC" = 00 ] && [[ "$EC" = [0-] ]]
