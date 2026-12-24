#!/bin/bash
# Check 4, protocol: every corrupted recording is replayed with today's bench and with another one, and the two must say the same things.
# Usage: bash corrupt.sh TODAY_DIR OTHER_DIR PATCH_DIR RECORDING_PREFIX HEX AGENTS OUT_FILE      (dirs built by build.sh; PATCH_DIR by corrupt.py)
# One line for each patch: SAME or the first difference, and the messages of today's bench by kind. The lists of operations and the
# answers to the chip are compared too, then removed. PAR runs at the same time.
set -uo pipefail
export HERE=$(cd "$(dirname "$0")" && pwd) T=$1 O=$2 P=$3 REC=$4 HEX=$5 N=$6; OUT=$7
one() {
  IFS='|' read -r name plus why <<< "$1"
  [ -f "$P/$name.patch" ] || { echo "$name | NOT RUN | $why"; return; }
  TMP=$(mktemp -d); i=0
  for d in "$T" "$O"; do
    # shellcheck disable=SC2086
    LIMIT=300 bash "$HERE/run.sh" "$d" "patch_$name" "$HEX" "$N" 1 +UVM_TESTNAME=logged_test +REPLAY="$REC.bin" +STIM="$REC.stim" +PATCH="$P/$name.patch" \
      +QUIT=1000000 +MAX_CYCLES=175000 +OPS="$TMP/$i.ops" +INLOG="$TMP/$i.in" $plus > "$TMP/$i.txt"
    grep -q 'exit 0$' "$TMP/$i.txt" || echo "crash $i" >> "$TMP/bad"
    i=$((i + 1))
  done
  a=$T/runs/patch_$name.log; b=$O/runs/patch_$name.log
  r=$(python3 -I "$HERE/compare.py" "$a" "$b" "$TMP/0.ops" "$TMP/1.ops" "$TMP/0.in" "$TMP/1.in" | tr '\n' ';' | cut -c1-600)
  kinds=$(grep -E '^UVM_(ERROR|FATAL) .*@' "$a" | sed -E 's/.*@ [0-9]+: [^ ]+ //; s/, cycle [0-9]+//; s/core [0-9]+/core N/; s/[0-9a-f]{8}/H/g; s/(from|to|since) cycle [0-9]+/\1 C/g; s/ to [0-9]+/ to C/; s/\b[0-9]+\b/n/g' | sort | uniq -c | sort -rn | awk '{$1=$1; print}' | head -12 | paste -sd';')
  echo "$name | $r | $why $plus | $(cat "$TMP/bad" 2>/dev/null | tr '\n' ' ')$kinds"
  rm -f "$TMP"/*; rmdir "$TMP"
}
export -f one
tr '\n' '\0' < "$P/list.txt" | xargs -0 -P "${PAR:-4}" -I{} bash -c 'one "$1"' _ {} | sort > "$OUT"
echo "same: $(grep -c '| SAME' "$OUT")  different: $(grep -c DIFFER "$OUT")  not run: $(grep -c 'NOT RUN' "$OUT")  of $(grep -c . "$OUT")"
