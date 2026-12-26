#!/bin/bash
# check_sum.py and sum_test, all the modes. Usage: bash sum_all.sh SUM_TEST OUT_FILE CYCLES FAULTS SEEDS       (runs at the same time: PAR)
# In OUT_FILE one line for each run and, at the end, the faults of all the runs added up. Exit 0 only if every run is good.
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); T=$1; OUT=$2; export T C=$3 N=$4 W; W=$(mktemp -d)
{ python3 -I "$HERE/check_sum.py"; python3 -I "$HERE/check_sum.py" | grep VECTOR | "$T" vector; } > "$OUT"
{ echo "4 1"; for m in 0 1 2 3; do for ((s = 1; s <= $5; s++)); do echo "$m $s"; done; done; } | xargs -P "${PAR:-4}" -L1 bash -c 'if [ "$1" = 4 ]; then C=3000; N=0; fi; "$T" "$1" "$2" "$C" "$N" > "$W/$1.$2" 2>&1 || true' _
cat "$W"/?.* | grep -v '^  FAULT' | grep -v '^RINGS' >> "$OUT"
cat "$W"/?.* | awk -F' [|] ' '/^  FAULT/ {if (!($1 in n)) o[++k] = $1; n[$1]; for (i = 2; i <= NF; i++) {match($i, /[0-9]+$/); w[i] = substr($i, 1, RSTART - 1); v[$1, i] += substr($i, RSTART)}; m = NF}
  END {for (j = 1; j <= k; j++) {printf "%s", o[j]; for (i = 2; i <= m; i++) printf " | %s%d", w[i], v[o[j], i]; print ""}}' >> "$OUT"
# every kind of fault and every rare case must have come up, or the runs prove nothing about it
few=$(awk '/^  FAULT/ {split($0, x, " [|] "); sub(/tried /, "", x[2]); if (x[2] < 20) print "few faults:" x[1]}
  /^GOOD/ {for (i = 1; i < NF; i++) {if ($(i+1) == "messages") l += $i; if ($(i+1) == "of" && $(i+2) == "a" && $(i+3) == "bus") p += $i; if ($(i+1) == "answers") n += $i; if ($(i+1) == "stops" && $(i+4) == "full") f += $i; if ($(i+1) == "stops" && $(i+3) == "a" && $(i+4) == "bus" && $(i+5) == "not") c += $i}}
  END {if (!(l * p * n * f * c)) print "a rare case never came up: long", l, "long on a bus", p, "answer in the same cycle", n, "full ring", f, "a bus without places", c}' "$OUT"); [ -z "$few" ] || echo "$few"
good=$(grep -c '^GOOD' "$OUT"); echo "good runs: $good of $((4 * $5 + 1))"; [ "$good" = $((4 * $5 + 1)) ] && ! grep -qE '^(BAD|DIFFERENT)' "$OUT" && [ -z "$few" ]
