#!/bin/bash
# The same numbers as analyze.py worked out a second time, from the CSV and the formula alone (awk, no shared code): medians of the costs,
# and the middle case for us with the grouped read. Usage: bash analyze.sh MEASURE_CSV CONVERT_TXT MEASURE_UVM_CSV
awk -F, -v ops_lr10=2416819 '
  FILENAME == ARGV[3] { if (FNR > 1) { cnt[$2]++; one[$2 SUBSEP cnt[$2]] = $3 / $4 / 1000 } next }
  FNR == NR { if ($0 ~ /^tiles/) { split($0, w, /[ :]+/); ops[w[2]] = w[3] } next }
  FNR > 1 { k = $3 SUBSEP $1 SUBSEP $4; t[k] = $6 / $7 / 1000; if ($8 != "") { h[k] = $8 / $9 / 1000; }
            if (!($3 in reps) || $1 + 1 > reps[$3]) reps[$3] = $1 + 1; if ($4 == "packets") { ps[$3] = $10 / $9; pu[$3] = $13 / $9; pd[$3] = $14 / $9 } }
  function median(a, n,   i, j, x) {
    for (i = 2; i <= n; i++) { x = a[i]; for (j = i - 1; j > 0 && a[j] > x; j--) a[j+1] = a[j]; a[j+1] = x }
    return n % 2 ? a[(n+1)/2] : (a[n/2] + a[n/2+1]) / 2
  }
  function g(n, r, b) { return t[n SUBSEP r SUBSEP b] }
  function low(x, y) { return x < y ? x : y }
  END {
    split("1 4 8 14 22", want, " ")
    for (z = 1; z <= 5; z++) { n = want[z]; if (!(n in reps)) continue; m = reps[n]
      for (r = 0; r < m; r++) { i = r + 1; H = h[n SUBSEP r SUBSEP "logic"]
        td[i] = g(n, r, "today") - g(n, r, "baseS"); fx[i] = g(n, r, "fixed") - g(n, r, "baseS"); l[i] = g(n, r, "logic") - H - g(n, r, "base")
        a[i] = h[n SUBSEP r SUBSEP "packets"]; b[i] = g(n, r, "packets") - g(n, r, "logic") + H }
      T = median(td, m); F = median(fx, m); L = median(l, m); A = median(a, m); B = median(b, m); U = A > B ? A : B
      if (L < 0) L = 0
      for (r = 1; r <= cnt[n]; r++) q[r] = one[n SUBSEP r]
      Q = median(q, cnt[n])
      printf "agents %d: today %.3f fixed %.3f L %.3f Ua %.3f Ub %.3f alone %.3f", n, T, F, L, A, B, Q
      tr = 10 * ps[n] + pu[n] / 1600 + pd[n] / 1900; bench = low(T, F); gr = 1 + ops[n > 2 ? n - 2 : 0] / ops_lr10
      for (e = 3; e <= 5.5; e += 2.5) printf " | engine %.1fx: %.2f-%.2f", e, (107.87 + low(bench, U)) / (107.87 / e * gr * 1.15 + U + tr), (107.87 + low(bench, L + U)) / (107.87 / e + U + tr)
      for (e = 3; e <= 5.5; e += 2.5) printf " | only (a) %.1fx: %.2f-%.2f", e, (107.87 + low(bench, A)) / (107.87 / e * gr * 1.15 + A + tr), (107.87 + low(bench, L + A)) / (107.87 / e + A + tr)
      for (e = 3; e <= 5.5; e += 2.5) printf " | alone %.1fx: %.2f-%.2f", e, (107.87 + low(bench, Q)) / (107.87 / e * gr * 1.15 + Q + tr), (107.87 + low(bench, L + Q)) / (107.87 / e + Q + tr)
      print "" } }' "$2" "$1" "$3"
