#!/bin/bash
# The numbers of cost_lr10.py made again with awk and sort, no code in common; exit 1 if they are not the same
# (a value that ends exactly in 5 can be rounded in two ways: then it says DIFFERENT for one unit of the last figure, and the numbers are good). Usage: bash cost_lr10.sh CYCLES_CSV
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); R=$HERE/..; IN=$(mktemp); trap 'rm -f "$IN"' EXIT; awk -F, 'NR == 1 || $5 == ($1 > 0 ? "trim" : "dead")' "$1" > "$IN"
mid() { sort -g | awk '{a[NR] = $1} END {print NR % 2 ? a[(NR + 1) / 2] : (a[NR / 2] + a[NR / 2 + 1]) / 2, a[1], a[NR]}'; }
over() { awk -F, -v n="$1" -v b="$2" -v z="$3" 'NR > 1 && $3 == n {t[$1, $4] = $6 / $7; h[$1, $4] = $9 ? $8 / $9 : 0; r[$1]} END {for (i in r) print (t[i, b] - (b == "logic" ? h[i, b] : 0) - t[i, z]) / 1000}' "$R/uvm-packets/results/measure.csv" | mid; }
L=$R/uvm-light-stops/results/light.csv P=$R/uvm-ring-sum/results/pair.csv
mine() {
  for n in 1 8 22; do
    read -r t tl _ <<< "$(over $n today baseS)"; read -r f fl _ <<< "$(over $n fixed baseS)"; read -r l _ <<< "$(over $n logic base)"
    read -r u _ uh <<< "$(awk -F, -v n=$n 'NR > 1 && $2 == n {printf "%.9f\n", $12 / $3 / 1000}' "$R/uvm-attach/results/measure.csv" | mid)"
    read -r o _ <<< "$(awk -F, -v n=$n 'NR > 1 && $2 == n && $3 == 0 {printf "%.9f\n", $10 / $4 / 1000}' "$P" | mid)"
    read -r d _ dh <<< "$(awk -F, -v n=$n 'NR > 1 && $2 == n {c[$1] += ($3 ? 1 : -1) * $10 / $4 / 1000} END {for (i in c) printf "%.9f\n", c[i]}' "$P" | mid)"
    read -r g _ gh <<< "$(awk -F, -v n=$n 'NR > 1 && $2 == n {c[$1, $3] = $10 / $4; r[$1]} END {for (i in r) printf "%.12f\n", c[i, "new"] / c[i, "old"]}' "$L" | mid)"
    road=$(awk -F, -v n=$n 'NR > 1 && $2 == n && $3 == "new" {printf "%.12f\n", (($6 + $5) * 10 + $7 / 1600 + $8 / 1900) / $4; exit}' "$L")
    for kind in lane none; do
      [ "$(grep -c "^$n,$kind,[123]," "$IN")" = 3 ] || continue
      read -r c _ <<< "$(grep "^$n,$kind,[123]," "$IN" | cut -d, -f4 | mid)"
      for x in "1 1 old" "$g $gh new"; do read -r gm gw name <<< "$x"
        awk -v n=$n -v kind=$kind -v c="$c" -v t="$t" -v tl="$tl" -v f="$f" -v fl="$fl" -v l="$l" -v u="$u" -v uh="$uh" -v o="$o" -v d="$d" -v dh="$dh" -v road="$road" -v gm="$gm" -v gw="$gw" -v name="$name" '
          function less(a, b) {return a < b ? a : b}  function pos(a) {return a > 0 ? a : 0}
          function show(what, b, v, e, k,   m, i, s) {
            v *= k; e *= k; s = sprintf("%d %s %s %s", n, kind, what, name); split("229.9 250", m, " ")
            for (i = 1; i <= 2; i++) s = s sprintf(" %.3f-%.3f", (V + less(b, v)) / (c / m[i] + v + e + road), (V + less(b, pos(l) + v)) / (c / m[i] + v + e + road))
            printf "%s %.1f\n", s, c / ((V + less(b, v)) / 4 - v - e - road) }
          BEGIN {V = 1000 / 19.96; X = 1.768; q = u / o; if (q < 1) q = 1
            show("middle", less(t, f), u * X, d * X * q, gm); show("worst", pos(less(tl, fl)), uh * X, pos(dh * X * q), gw)}'
      done
    done
  done | sort; }
a=$(mine); b=$(python3 -I "$HERE/cost_lr10.py" "$IN" | awk '/ agents .*median/ {n = $1; k = $3; sub(/:/, "", k)} /^  (middle|worst)/ {gsub(/[:;]/, ""); print n, k, $1, $2, $5, $8, $11}' | sort)
[ -n "$a" ] && [ "$a" = "$b" ] && echo "SAME: $(wc -l <<< "$a") cases in cost_lr10.py and in cost_lr10.sh" || { diff <(echo "$a") <(echo "$b") | head; exit 1; }
