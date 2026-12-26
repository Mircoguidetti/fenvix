#!/bin/bash
# The numbers of light4.py made again with awk and sort, no code in common; exit 1 if they are not the same
# (a value that ends exactly in 5 can be rounded in two ways: then it says DIFFERENT for one unit of the last figure, and the numbers are good). Usage: bash light4.sh PAIR_CSV LIGHT_CSV CONVERT_TXT RATIO
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); source "$HERE/../uvm-ring-sum/base.sh"; P=$1; L=$2; C=$3; X=$4; M=$BASE/uvm-packets/results
mid() { sort -g | awk '{a[NR] = $1} END {print NR % 2 ? a[(NR + 1) / 2] : (a[NR / 2] + a[NR / 2 + 1]) / 2, a[1], a[NR]}'; }
over() { awk -F, -v n="$1" -v b="$2" -v z="$3" 'NR > 1 && $3 == n {t[$1, $4] = $6 / $7; h[$1, $4] = $9 ? $8 / $9 : 0; r[$1]} END {for (i in r) print (t[i, b] - (b == "logic" ? h[i, b] : 0) - t[i, z]) / 1000}' "$M/measure.csv" | mid; }
mine() { for n in $(cut -d, -f2 "$L" | grep -E '^[0-9]+$' | sort -nu); do
  read -r t tl _ <<< "$(over "$n" today baseS)"; read -r f fl _ <<< "$(over "$n" fixed baseS)"; read -r l _ <<< "$(over "$n" logic base)"
  read -r u _ uh <<< "$(awk -F, -v n="$n" 'NR > 1 && $2 == n {printf "%.9f\n", $12 / $3 / 1000}' "$BASE/uvm-attach/results/measure.csv" | mid)"
  read -r o _ <<< "$(awk -F, -v n="$n" 'NR > 1 && $2 == n && $3 == 0 {printf "%.9f\n", $10 / $4 / 1000}' "$P" | mid)"
  read -r d _ dh <<< "$(awk -F, -v n="$n" 'NR > 1 && $2 == n {c[$1] += ($3 ? 1 : -1) * $10 / $4 / 1000} END {for (i in c) printf "%.9f\n", c[i]}' "$P" | mid)"
  read -r g _ gh <<< "$(awk -F, -v n="$n" 'NR > 1 && $2 == n {c[$1, $3] = $10 / $4; r[$1]} END {for (i in r) printf "%.12f\n", c[i, "new"] / c[i, "old"]}' "$L" | mid)"
  w=$(awk -v k="tiles $((n > 2 ? n - 2 : 0)):" 'index($0, k) == 1 {print $3; exit}' "$C")
  for x in "1 1 old" "$g $gh new"; do read -r gm gw name <<< "$x"
  awk -F, -v n="$n" -v x="$X" -v t="$t" -v tl="$tl" -v f="$f" -v fl="$fl" -v l="$l" -v u="$u" -v uh="$uh" -v o="$o" -v d="$d" -v dh="$dh" -v w="$w" -v gm="$gm" -v gw="$gw" -v name="$name" '
    function less(a, b) {return a < b ? a : b}  function pos(a) {return a > 0 ? a : 0}
    function show(what, b, v, e, k) {v *= k; e *= k; printf "%d %s %s %.3f-%.3f %.3f %.3f\n", n, what, name, (V + less(b, v)) / (V / 5.5 * s + v + e + road), (V + less(b, pos(l) + v)) / (V / 5.5 + v + e + road),
      V * s / ((V + less(b, v)) / 4 - v - e - road), (V + less(b, v)) / 4 - V / 5.5 * s - v - e - road}
    $2 == n && $3 == "new" && !road {road = (($6 + $5) * 10 + $7 / 1600 + $8 / 1900) / $4}
    END {V = 1000 / 19.96; s = (1 + w / 2416819) * 1.15; q = u / o; if (q < 1) q = 1
      show("middle", less(t, f), u * x, d * x * q, gm); show("worst", pos(less(tl, fl)), uh * x, pos(dh * x * q), gw)}' "$L"; done; done | sort; }
a=$(mine); b=$(python3 -I "$HERE/light4.py" "$@" | awk '/ agents,/ {n = $1} /engine 5.5x/ {gsub(/[,:]/, ""); split($0, h, " [|] lighter "); split(h[1], p, "uvm-ring-sum "); for (s = 0; s < 2; s++) {split(s ? h[2] : p[2], w, " "); sub(/x$/, "", w[3]); print n, $1, s ? "new" : "old", w[1], w[3], w[5]}}' | sort)
[ -n "$a" ] && [ "$a" = "$b" ] && echo "SAME: $(wc -l <<< "$a") cases in light4.py and in light4.sh" || { diff <(echo "$a") <(echo "$b") | head; exit 1; }
