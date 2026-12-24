#!/bin/bash
# Check 4, protocol: every corrupted recording is replayed with today's bench and with others, and all must say the same things.
# Usage: bash corrupt.sh TODAY_DIR "OTHER_DIRS..." PATCH_DIR RECORDING_PREFIX HEX AGENTS OUT_FILE      (dirs built by build.sh; PATCH_DIR by corrupt.py)
# One line for each patch: OK or BAD, SAME or the first difference for each bench, and the messages of today's bench by kind. The lists of operations and the
# answers to the chip are compared too, then removed. PAR runs at the same time; ONLY=REGEX chooses some patches.
set -uo pipefail
export HERE=$(cd "$(dirname "$0")" && pwd) T=$1 O=$2 P=$3 REC=$4 HEX=$5 N=$6; OUT=$7
[ -n "${O// }" ] || { echo "no bench to compare with today's"; exit 1; }
export MAX=$(( $(python3 -I -c "import os, struct, sys; f = open(sys.argv[1], 'rb'); m, o, i, _ = struct.unpack('<4I', f.read(16)); print((os.path.getsize(sys.argv[1]) - 16) // 4 // (o + i))" "$REC.bin") + 4000 ))
one() {
  IFS='|' read -r name plus why <<< "$1"
  [ -f "$P/$name.patch" ] || { echo "$name | NOT RUN | | $why |"; return; }
  TMP=$(mktemp -d); i=0; a=$T/runs/patch_$name.log; r=; v=OK
  for d in $T $O; do
    t=; [ $i != 0 ] || t=+UVM_TESTNAME=logged_test                        # the top of today's bench asks for bench_test
    # shellcheck disable=SC2086
    LIMIT=300 bash "$HERE/run.sh" "$d" "patch_$name" "$HEX" "$N" 1 $t +REPLAY="$REC.bin" +STIM="$REC.stim" +PATCH="$P/$name.patch" \
      +QUIT=1000000 +MAX_CYCLES="$MAX" +OPS="$TMP/$i.ops" +INLOG="$TMP/$i.in" $plus > "$TMP/$i.txt"
    grep -q 'exit 0$' "$TMP/$i.txt" || { r="$r CRASH $(basename "$d") "; v=BAD; }
    if [ $i != 0 ]; then
      python3 -I "$HERE/compare.py" "$a" "$d/runs/patch_$name.log" "$TMP/0.ops" "$TMP/$i.ops" "$TMP/0.in" "$TMP/$i.in" > "$TMP/said" 2>&1 || v=BAD
      grep -q '^SAME' "$TMP/said" || v=BAD
      r="$r$(basename "$d") $(tr '\n' ';' < "$TMP/said" | cut -c1-600) "
    fi
    i=$((i + 1))
  done
  kinds=$(grep -E '^UVM_(ERROR|FATAL) .*@' "$a" | sed -E 's/.*@ [0-9]+: [^ ]+ //; s/, cycle [0-9]+//; s/core [0-9]+/core N/; s/[0-9a-f]{8,}/H/g; s/(from|to|since) cycle [0-9]+/\1 C/g; s/ to [0-9]+/ to C/; s/\b[0-9]+\b/n/g' | sort | uniq -c | sort -rn | awk '{$1=$1; print}' | head -12 | paste -sd';')
  echo "$name | $v | $r | $why $plus | $kinds"
  rm -f "$TMP"/*; rmdir "$TMP"
}
export -f one
grep -E "${ONLY:-.}" "$P/list.txt" | tr '\n' '\0' | xargs -0 -P "${PAR:-4}" -I{} bash -c 'one "$1"' _ {} | sort > "$OUT"
echo "same: $(grep -c '^[^|]* | OK |' "$OUT")  not same: $(grep -c '^[^|]* | BAD |' "$OUT")  not run: $(grep -c '^[^|]* | NOT RUN |' "$OUT")  of $(grep -cE "${ONLY:-.}" "$P/list.txt")"
