#!/bin/bash
# check_sum.py and sum_test, all the modes. Usage: bash sum_all.sh SUM_TEST OUT_FILE CYCLES FAULTS SEEDS       (runs at the same time: PAR)
# In OUT_FILE one line for each run and, at the end, the faults of all the runs added up. Exit 0 only if every run is good.
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); T=$1; OUT=$2; export T C=$3 N=$4 W; W=$(mktemp -d)
{ python3 -I "$HERE/check_sum.py"; python3 -I "$HERE/check_sum.py" | grep VECTOR | "$T" vector; } > "$OUT"
for m in 0 1 2 3; do for ((s = 1; s <= $5; s++)); do echo "$m $s"; done; done | xargs -P "${PAR:-4}" -L1 bash -c '"$T" "$1" "$2" "$C" "$N" > "$W/$1.$2" 2>&1 || true' _
cat "$W"/?.* | grep -v '^  FAULT' | grep -v '^RINGS' >> "$OUT"
cat "$W"/?.* | awk -F' [|] ' '/^  FAULT/ {if (!($1 in n)) o[++k] = $1; n[$1]; for (i = 2; i <= NF; i++) {match($i, /[0-9]+$/); w[i] = substr($i, 1, RSTART - 1); v[$1, i] += substr($i, RSTART)}; m = NF}
  END {for (j = 1; j <= k; j++) {printf "%s", o[j]; for (i = 2; i <= m; i++) printf " | %s%d", w[i], v[o[j], i]; print ""}}' >> "$OUT"
# the stories of mode 4: the fixed ones and 2,000 at random, each with a few faults
seq 1 2002 | xargs -P "${PAR:-4}" -n25 bash -c 'for s; do "$T" 4 "$s" 3000 40 > "$W/story.$s" 2>&1 || true; done' _
# and 40 with an error 11 and then good traffic, where only the pointers of some stops before are put in: all of them must be seen
seq 3001 3040 | xargs -P "${PAR:-4}" -L1 bash -c '"$T" 4 "$1" 20000 300 > "$W/story.$1" 2>&1 || true' _
told=$(cat "$W"/story.* | grep -c '^GOOD' || true); given=$(cat "$W"/story.* | grep -oE '[0-9]+ buses given up' | awk '{n += $1} END {print n + 0}')
echo "stories: $told good of 2042; $given buses given up because the chip covered a place that was still to be read" >> "$OUT"; cat "$W"/story.* | grep -E '^BAD|^BIT|FALSE ALARM|MISSED [1-9]' | head -20 >> "$OUT" || true
old=$(cat "$W"/story.30?? | grep 'stops before' | awk -F'tried |seen ' '{t += $2; s += $3} END {print t + 0, s + 0}'); echo "old pointers after an error 11: ${old% *} tried, ${old#* } seen" >> "$OUT"
# every kind of fault and every rare case must have come up, or the runs prove nothing about it
few=$(awk '/^  FAULT/ {kinds++; split($0, x, " [|] "); sub(/tried /, "", x[2]); if (x[2] + 0 < 20) print "few faults:" x[1]}
  /^GOOD/ {for (i = 1; i < NF; i++) {if ($(i+1) == "messages") l += $i; if ($(i+1) == "of" && $(i+2) == "a" && $(i+3) == "bus") p += $i; if ($(i+1) == "answers") n += $i; if ($(i+1) == "stops" && $(i+4) == "full") f += $i; if ($i == "buses" && $(i+1) ~ /^[89a-f]..,/) c++}}
  END {if (kinds != 18) print "kinds of fault tried:", kinds + 0; if (!(l * p * n * f * c)) print "a rare case never came up: long", l, "long on a bus", p, "answer in the same cycle", n, "full ring", f, "error 11, no place left", c}' "$OUT"); [ -z "$few" ] || echo "$few"
good=$(grep -c '^GOOD' "$OUT"); echo "good runs: $good of $((4 * $5))"; [ "$good" = $((4 * $5)) ] && ! grep -qE '^(BAD|DIFFERENT)' "$OUT" && [ -z "$few" ] && [ "$told" = 2042 ] && [ "$given" -ge 40 ] && [ "${old% *}" -ge 5000 ] && [ "${old% *}" = "${old#* }" ]
