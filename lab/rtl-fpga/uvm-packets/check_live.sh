#!/bin/bash
# Checks 3 and 4 on the running chip: today's bench, then the packets with the same stalls and delays, and the two must tell the same story.
# Usage: bash check_live.sh BOTH_DIR HEX "AGENTS..." "SEEDS..." "FAULTS..." OUT_FILE [plusargs]     (BOTH_DIR: build.sh both; faults: 0 = none)
# Exit 0 only if every pair is SAME and, without a fault, both runs passed. KEEP=DIR keeps the recordings of the runs without faults for the replays (outputs of the chip: never in the repository).
set -uo pipefail
export HERE=$(cd "$(dirname "$0")" && pwd) D=$1 HEX=$2; OUT=$6; AG=$3; SE=$4; FA=$5; shift 6; export MORE="$*"
one() {
  n=$1; s=$2; f=$3; name=a${n}_s${s}_f$f; TMP=$(mktemp -d); X="$MORE"; R=
  [ "$f" = 0 ] || X="$X +FAULT=$f +MAX_CYCLES=300000 +QUIT=1000000"
  [ -z "${KEEP:-}" ] || [ "$f" != 0 ] || R="+RECORD=$KEEP/$name.bin"
  # shellcheck disable=SC2086
  a=$(bash "$HERE/run.sh" "$D" "today_$name" "$HEX" "$n" "$s" +PACKETS=0 +STIMLOG="$TMP/s" +OPS="$TMP/0.ops" $R $X)
  cat "$TMP/s.ready" "$TMP/s.delay" > "$TMP/s.stim"
  [ -z "$R" ] || cp "$TMP/s.stim" "$KEEP/$name.stim"
  # shellcheck disable=SC2086
  b=$(bash "$HERE/run.sh" "$D" "packets_$name" "$HEX" "$n" "$s" +PACKETS=1 +STIM="$TMP/s.stim" +OPS="$TMP/1.ops" $X)
  r=$(python3 -I "$HERE/compare.py" "$D/runs/today_$name.log" "$D/runs/packets_$name.log" "$TMP/0.ops" "$TMP/1.ops" 2>&1 | tr '\n' ';' | cut -c1-600)
  for x in "$a" "$b"; do
    [[ "$x" == *"exit 0" ]] || r="NOT VALID, a run did not end by itself: $r"
    [ "$f" != 0 ] || [[ "$x" == PASS* ]] || r="NOT VALID, a run without faults has errors: $r"
  done
  printf 'agents %s seed %s fault %s | %s\n    today:   %s\n    packets: %s\n' "$n" "$s" "$f" "$r" "$a" "$b"
  rm -f "$TMP"/*; rmdir "$TMP"
}
export -f one
for n in $AG; do for s in $SE; do for f in $FA; do echo "$n $s $f"; done; done; done | xargs -P "${PAR:-4}" -L1 bash -c 'one "$@"' _ > "$OUT"
same=$(grep -c '| SAME' "$OUT"); all=$(grep -c '^agents' "$OUT"); want=$(($(wc -w <<< "$AG") * $(wc -w <<< "$SE") * $(wc -w <<< "$FA")))
echo "same: $same  not same: $((all - same))  of $want"
[ "$want" -gt 0 ] && [ "$same" = "$want" ]
