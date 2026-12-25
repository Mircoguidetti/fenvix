#!/bin/bash
# Today's bench in Verilator, then UVM attached to the engine with the same stalls and delays: the two must tell the same story (compare.py of uvm-packets).
# Usage: bash check.sh CHIP_DIR BIN_DIR UVM_DIR BOTH_DIR HEX OUT_FILE [plusargs]  < lines "AGENTS SEED FAULT [plusargs of this run]"      FAULT -: the chip without faults
#   CHIP_DIR  made by chip.sh, native.sh, shadow.sh      BIN_DIR, UVM_DIR  build.sh engine, uvm      BOTH_DIR  uvm-packets/build.sh both
#   SHADOW=1  Verilator beside the engine at every cycle     THREADS  of each engine     PAR  runs at the same time     REUSE=1  today's run is not repeated if it is there; with +STOP_EVERY it must be there: more stops change nothing in it
#   WORK  where stalls and operations stay (never in the repository)
# Exit 0 only if every pair is the same, the engine and UVM ended by themselves and, without a fault, both runs passed.
set -uo pipefail
export HERE=$(cd "$(dirname "$0")" && pwd) CHIP=$1 BIN=$2 UVM=$3 BOTH=$4 HEX=$5; OUT=$6; shift 6; export MORE="$*" WORK=${WORK:-$UVM/ops}
mkdir -p "$WORK"
one() {
  n=$1; s=$2; f=$3; shift 3; X="$MORE $*"; name=a${n}_s${s}_f${f/-/good}$(tr -dc 'A-Za-z0-9-' <<< "$*"); T=$WORK/$name; F=; E=; t=a${n}_s${s}_f${f/-/good}$(tr ' ' '\n' <<< "$*" | grep -v STOP_EVERY | tr -dc 'A-Za-z0-9-'); O=$WORK/$t
  if [ "$f" != - ]; then F="+FAULT=$f"; [ "$f" = 0 ] || X="+MAX_CYCLES=300000 +QUIT=1000000 $X"; fi
  [ -z "${SHADOW:-}" ] || E="--shadow $CHIP/shadow.so"
  # shellcheck disable=SC2086
  if [ "$t" != "$name" ] && ! grep -qs 'exit 0$' "$O.line"; then echo "agents $n seed $s fault $f $* | NOT VALID, first the run without STOP_EVERY"; return; fi
  if [ -n "${REUSE:-}" ] && grep -qs 'exit 0$' "$O.line" || [ "$t" != "$name" ]; then :; else bash "$HERE/../uvm-packets/run.sh" "$BOTH" "today_$t" "$HEX" "$n" "$s" +PACKETS=0 +STIMLOG="$O" +OPS="$O.0.ops" $F $X > "$O.line"; fi
  a=$(cat "$O.line"); cat "$O.ready" "$O.delay" > "$T.stim"
  # shellcheck disable=SC2086
  b=$(ENGINE="$E" bash "$HERE/run.sh" "$CHIP" "$BIN" "$UVM" "$name" "$HEX" "$n" "$s" +STIM="$T.stim" +OPS="$T.1.ops" $F $X)
  r=$(python3 -I "$HERE/../uvm-packets/compare.py" "$BOTH/runs/today_$t.log" "$UVM/runs/$name.log" "$O.0.ops" "$T.1.ops" 2>&1 | tr '\n' ';' | cut -c1-600)
  [[ "$a" == *"exit 0" && "$b" == *"exit 0, engine 0" ]] || r="NOT VALID, a run did not end by itself: $r"
  [ "$f" != - ] && [ "$f" != 0 ] || [[ "$a" == PASS* && "$b" == PASS* ]] || r="NOT VALID, a run without faults has errors: $r"
  printf 'agents %s seed %s fault %s %s | %s\n    today:    %s\n    attached: %s\n' "$n" "$s" "$f" "$*" "$r" "$a" "$b"
}
export -f one
LIST=$(cat); want=$(grep -c . <<< "$LIST")
[ "$(sort <<< "$LIST" | uniq -d | wc -l)" = 0 ] || { echo "the same run twice"; exit 2; }
xargs -P "${PAR:-2}" -L1 bash -c 'one "$@"' _ <<< "$LIST" > "$OUT"
same=$(grep -c '| SAME' "$OUT")
echo "same: $same of $want"
[ "$want" -gt 0 ] && [ "$same" = "$want" ]
