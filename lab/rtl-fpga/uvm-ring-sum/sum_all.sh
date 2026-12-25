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
good=$(grep -c '^GOOD' "$OUT"); echo "good runs: $good of $((4 * $5))"; [ "$good" = $((4 * $5)) ] && ! grep -qE '^(BAD|DIFFERENT)' "$OUT"
