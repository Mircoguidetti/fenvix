#!/bin/bash
# The checks that are not a table of runs. Usage: bash other_checks.sh CHIP_DIR FAULTY_CHIP_DIR BIN_DIR UVM_DIR BOTH_DIR HEX STIM OUT_FILE       (STIM: 8 agents, a run of check.sh)
#   twin    2,000 cycles with traffic: the native program and Macchina::vcycle() of the engine model, from the same state, give the same state
#   flip    one bit changed in the engine: the comparison with Verilator must stop (exit 3)
#   quit    fault 2 with 8 agents and the limit of 50 errors: UVM ends the run by itself at the 50th, as today's bench; the engine does not take it as a broken link
set -uo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); C=$1; F=$2; B=$3; U=$4; BOTH=$5; HEX=$6; STIM=$7; OUT=$8; bad=0
say() { echo "$1: $2 | $3" | tee -a "$OUT"; [ "$1" = OK ] || bad=1; }
: > "$OUT"
l=$(THREADS=2 ENGINE="--twin 20000:2000" bash "$HERE/run.sh" "$C" "$B" "$U" twin "$HEX" 8 1 +STIM="$STIM" +MAX_CYCLES=23000)
[[ "$l" == *"TWIN cycles 2000"*"exit 0, engine 0" ]] && say OK twin "2000 cycles from 20000" || say BAD twin "$l"
l=$(THREADS=2 ENGINE="--shadow $C/shadow.so --flip 4000" bash "$HERE/run.sh" "$C" "$B" "$U" flip "$HEX" 8 1 +STIM="$STIM" +MAX_CYCLES=6000)
reg=$(sed -nE 's/^ENGINE: flipped bit 0 of (.*) at cycle 4000$/\1/p' "$U/runs/flip.engine")
[[ "$l" == *"exit 5, engine 3" ]] && [ -n "$reg" ] && grep -E '^ENGINE DIFFERENT' "$U/runs/flip.engine" | grep -F "$reg" | grep -q 'cycle 4000$' && say OK flip "the register changed at cycle 4000 is the one that differs, at cycle 4000" || say BAD flip "$l"
T=$U/ops/quit; mkdir -p "$U/ops"
a=$(bash "$HERE/../uvm-packets/run.sh" "$BOTH" today_quit "$HEX" 8 1 +PACKETS=0 +FAULT=2 +MAX_CYCLES=300000 +STIMLOG="$T" +OPS="$T.0.ops"); cat "$T.ready" "$T.delay" > "$T.stim"
b=$(THREADS=2 bash "$HERE/run.sh" "$F" "$B" "$U" quit "$HEX" 8 1 +FAULT=2 +MAX_CYCLES=300000 +STIM="$T.stim" +OPS="$T.1.ops")
r=$(python3 -I "$HERE/../uvm-packets/compare.py" "$BOTH/runs/today_quit.log" "$U/runs/quit.log" "$T.0.ops" "$T.1.ops" 2>&1 | grep -v 'NOT COMPLETE')       # no END in either: UVM stopped before writing it
m() { grep -E '^UVM_ERROR .*@' "$1" | sed -E 's/.*@ [0-9]+: //' | sha256sum | cut -c1-16; }
[[ "$a" == *"errors 50 "*"exit 0" && "$b" == *"errors 50 "*"exit 0, engine 0" && "$r" != *DIFFER* && -s "$T.0.ops" ]] && cmp -s "$T.0.ops" "$T.1.ops" && [[ "$(m "$BOTH/runs/today_quit.log")" = "$(m "$U/runs/quit.log")" ]] \
  && say OK quit "50 errors, same messages and $(wc -l < "$T.0.ops") operations, sha256 of the messages $(m "$U/runs/quit.log")" || say BAD quit "$r | $a | $b"
exit $bad
