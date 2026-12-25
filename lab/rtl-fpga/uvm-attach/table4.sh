#!/bin/bash
# The numbers of table4.py made again without its code or uvm_verdict.py: awk and sort only, formula written again from OBIETTIVO.md, section 2.
# Usage: bash table4.sh MEASURE_CSV RATIO      One line for each case: agents | uvm | Verilator | engine | middle low-high | worst low-high
set -euo pipefail
UP=$(cd "$(dirname "$0")/../uvm-packets/results" && pwd); M=$1; X=$(awk -v r="$2" 'BEGIN{print (r > 1 ? r : 1)}')
middle() { sort -g | awk '{a[NR] = $1} END {print NR % 2 ? a[(NR + 1) / 2] : (a[NR / 2] + a[NR / 2 + 1]) / 2, a[1], a[NR]}'; }     # median, lowest, highest
over() {    # AGENTS BENCH: time over the replay of the same repetition and recording; for the logic the work at the stops does not count
  awk -F, -v n="$1" -v b="$2" -v z="$3" 'NR > 1 && $3 == n {t[$1, $4] = $6 / $7; h[$1, $4] = $9 ? $8 / $9 : 0; r[$1]}
    END {for (i in r) if ((i, b) in t && (i, z) in t) print (t[i, b] - (b == "logic" ? h[i, b] : 0) - t[i, z]) / 1000}' "$UP/measure.csv" | middle
}
for n in $(cut -d, -f2 "$M" | grep -E '^[0-9]+$' | sort -nu); do
  read -r t tl _ <<< "$(over "$n" today baseS)"; read -r f fl _ <<< "$(over "$n" fixed baseS)"; read -r l _ <<< "$(over "$n" logic base)"
  ops=$(awk -v k="tiles $((n > 2 ? n - 2 : 0)):" 'index($0, k) == 1 {print $3; exit}' "$UP/convert.txt")
  for col in 12 10; do
    read -r u _ uh <<< "$(awk -F, -v n="$n" -v c="$col" 'NR > 1 && $2 == n {printf "%.9f\n", $c / $3 / 1000}' "$M" | middle)"
    awk -F, -v n="$n" -v c="$col" -v u="$u" -v uh="$uh" -v x="$X" -v t="$t" -v tl="$tl" -v f="$f" -v fl="$fl" -v l="$l" -v ops="$ops" '
      function less(a, b) {return a < b ? a : b}
      function low(b, v)  {return (V + less(b, v)) / (V / k * (1 + ops / 2416819) * 1.15 + v + road)}
      function high(b, v) {return (V + less(b, l + v)) / (V / k + v + road)}
      NR > 1 && $2 == n && !road {road = (($5 + $4) * 10 + $6 / 1600 + $7 / 1900) / $3}
      END {if (l < 0) l = 0; if (tl < 0) tl = 0; if (fl < 0) fl = 0; u *= x; uh *= x
        for (i = 1; i <= 2; i++) for (j = 1; j <= 5; j++) {V = i == 1 ? 107.87 : 1000 / 19.96; k = j == 1 ? 2.8 : j == 2 ? 3 : j == 3 ? 3.37 : j == 4 ? 4.8 : 5.5
          if (i == 1 && j < 5) continue       # estimates of today are against 19.96
          printf "%d | %s %.3f | %s | %s | %.2f-%.2f | %.2f-%.2f\n", n, c == 12 ? "cpu" : "work", u, i == 1 ? "9.27" : "19.96", k, low(less(t, f), u), high(less(t, f), u), low(less(tl, fl), uh), high(less(tl, fl), uh)
          if (k == 5.5 && c == 12) {b = less(t, f); T = V / k * (1 + ops / 2416819) * 1.15 + road; most = (V + b) / 4 - T; if (most < b) most = (V - 4 * T) / 3
            printf "%d | UVM can cost up to %.2f | %s | 5.5\n", n, most < 0 ? 0 : most, i == 1 ? "9.27" : "19.96"
            left = (V + less(b, u)) / 4 - u - road; need = left > 0 ? V * (1 + ops / 2416819) * 1.15 / left : 0
            printf "%d | engine needed %s | %s | 4\n", n, (left > 0 && need < 999 ? sprintf("%.2f", need) : "none"), i == 1 ? "9.27" : "19.96"}}}' "$M"
  done
done
