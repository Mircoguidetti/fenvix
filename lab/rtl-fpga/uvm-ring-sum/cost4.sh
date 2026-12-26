#!/bin/bash
# The numbers of cost4.py made again with awk and sort, no code in common; exit 1 if they are not the same. Usage: BASE=... bash cost4.sh PAIR_CSV CONVERT_TXT RATIO
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); source "$HERE/base.sh"; P=$1; NEW=$2; X=$3; M=$BASE/uvm-packets/results
mid() { sort -g | awk '{a[NR] = $1} END {print NR % 2 ? a[(NR + 1) / 2] : (a[NR / 2] + a[NR / 2 + 1]) / 2, a[1], a[NR]}'; }
over() { awk -F, -v n="$1" -v b="$2" -v z="$3" 'NR > 1 && $3 == n {t[$1, $4] = $6 / $7; h[$1, $4] = $9 ? $8 / $9 : 0; r[$1]} END {for (i in r) print (t[i, b] - (b == "logic" ? h[i, b] : 0) - t[i, z]) / 1000}' "$M/measure.csv" | mid; }
ops() { awk -v k="tiles $2:" 'index($0, k) == 1 {print $3; exit}' "$1"; }
mine() { for n in $(cut -d, -f2 "$P" | grep -E '^[0-9]+$' | sort -nu); do
  read -r t tl _ <<< "$(over "$n" today baseS)"; read -r f fl _ <<< "$(over "$n" fixed baseS)"; read -r l _ <<< "$(over "$n" logic base)"; k=$((n > 2 ? n - 2 : 0))
  read -r u _ uh <<< "$(awk -F, -v n="$n" 'NR > 1 && $2 == n {printf "%.9f\n", $12 / $3 / 1000}' "$BASE/uvm-attach/results/measure.csv" | mid)"
  read -r o _ <<< "$(awk -F, -v n="$n" 'NR > 1 && $2 == n && $3 == 0 {printf "%.9f\n", $10 / $4 / 1000}' "$P" | mid)"
  read -r d _ dh <<< "$(awk -F, -v n="$n" 'NR > 1 && $2 == n {c[$1] += ($3 ? 1 : -1) * $10 / $4 / 1000} END {for (i in c) printf "%.9f\n", c[i]}' "$P" | mid)"
  for s in 0 1; do awk -F, -v n="$n" -v s=$s -v x="$X" -v t="$t" -v tl="$tl" -v f="$f" -v fl="$fl" -v l="$l" -v u="$u" -v uh="$uh" -v o="$o" -v d="$d" -v dh="$dh" -v w="$( [ $s = 0 ] && ops "$M/convert.txt" $k || ops "$NEW" $k)" '
    function less(a, b) {return a < b ? a : b}  function pos(a) {return a > 0 ? a : 0}
    function show(name, b, v, e) {printf "%d %s %d %.3f-%.3f %.3f %.3f\n", n, name, s, (V + less(b, v)) / (V / 5.5 * g + v + e + road), (V + less(b, pos(l) + v)) / (V / 5.5 + v + e + road), V * g / ((V + less(b, v)) / 4 - v - e - road),
      (V + less(b, v)) / 4 - V / 5.5 * g - v - e - road}
    $2 == n && $3 == s && !road {road = (($6 + $5) * 10 + $7 / 1600 + $8 / 1900) / $4}
    END {V = 1000 / 19.96; g = (1 + w / 2416819) * 1.15; q = u / o; if (q < 1) q = 1
      show("middle", less(t, f), u * x, s * d * x * q); show("worst", pos(less(tl, fl)), uh * x, s * pos(dh * x * q))}' "$P"; done; done | sort; }
a=$(mine); b=$(python3 -I "$HERE/cost4.py" "$@" | awk '/ agents,/ {n = $1} /engine 5.5x/ {gsub(/[,:]/, ""); split($0, h, " [|] with "); split(h[1], p, "without the sums "); for (s = 0; s < 2; s++) {split(s ? h[2] : p[2], w, " "); sub(/x$/, "", w[3]); print n, $1, s, w[1], w[3], w[5]}}' | sort)
[ -n "$a" ] && [ "$a" = "$b" ] && echo "SAME: $(wc -l <<< "$a") cases in cost4.py and in cost4.sh" || { diff <(echo "$a") <(echo "$b") | head; exit 1; }
