#!/bin/bash
# The same numbers as analyze.py worked out a second time, from the CSV and the formula alone (awk, no shared code): medians and ranges of
# the costs, noise (its own random draws), middle and worst case with the grouped read. Usage: bash analyze.sh MEASURE_CSV CONVERT_TXT MEASURE_UVM_CSV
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
  function least(a, n,   i, x) { x = a[1]; for (i = 2; i <= n; i++) if (a[i] < x) x = a[i]; return x }
  function most(a, n,   i, x) { x = a[1]; for (i = 2; i <= n; i++) if (a[i] > x) x = a[i]; return x }
  function dice() { seed = seed * 16807 % 2147483647; return seed / 2147483647 }      # the rand() of mawk changes at every run
  function pick(   i, w) { for (i = 1; i <= 10; i++) w[i] = pool[int(dice() * 2 * m) + 1]; return median(w, 10) }
  function gain(e, bench, l, u, k) { return (107.87 + low(bench, l + u)) / (107.87 / e * k + u + tr) }
  END { seed = 2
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
      tl = least(td, m); fl = least(fx, m); am = most(a, m); bench = low(tl, fl)
      printf "\n  ranges: today %.3f-%.3f fixed %.3f-%.3f L %.3f-%.3f Ua %.3f-%.3f Ub %.3f-%.3f alone %.3f-%.3f", tl, most(td, m), fl, most(fx, m), least(l, m), most(l, m), least(a, m), am, least(b, m), most(b, m), least(q, cnt[n]), most(q, cnt[n])
      for (r = 1; r <= m; r++) { pool[r] = g(n, r - 1, "logic"); pool[m + r] = g(n, r - 1, "logicB") }
      for (r = 1; r <= 2000; r++) { x = pick() - pick(); d[r] = x < 0 ? -x : x }
      # 95th percentile without sorting: the value that has 1900 of the 2000 at or under it
      lo = 0; hi = most(d, 2000)
      for (z2 = 0; z2 < 40; z2++) { x = (lo + hi) / 2; y = 0; for (r = 1; r <= 2000; r++) y += d[r] <= x; if (y >= 1900) hi = x; else lo = x }
      W = am > B + hi ? am : B + hi
      printf "\n  noise %.3f; worst", hi
      for (e = 3; e <= 5.5; e += 2.5) printf " | engine %.1fx: %.2f-%.2f", e, gain(e, bench, 0, W, gr * 1.15), gain(e, bench, L, W, 1)
      for (e = 3; e <= 5.5; e += 2.5) printf " | only (a) %.1fx: %.2f-%.2f", e, gain(e, bench, 0, am, gr * 1.15), gain(e, bench, L, am, 1)
      x = most(q, cnt[n]); for (e = 3; e <= 5.5; e += 2.5) printf " | alone %.1fx: %.2f-%.2f", e, gain(e, bench, 0, x, gr * 1.15), gain(e, bench, L, x, 1)
      # 4x, the condition for the launch: middle and worst, and the largest U whose low number is 4 (solved from the formula: chip + U = 4 (chip / e k + U + tr))
      split("3 5.5 7.8 10.5", en, " "); low4 = low(T, F)
      for (z2 = 1; z2 <= 4; z2++) { e = en[z2]; x = (107.87 - 4 * (107.87 / e * gr * 1.15 + tr)) / 3
        if (x > low4) x = (107.87 + low4) / 4 - 107.87 / e * gr * 1.15 - tr      # above the cost of the bench Verilator keeps the bench
        printf "\n  4x, engine %.1fx: rule %.2f-%.2f / %.2f-%.2f; only (a) %.2f-%.2f / %.2f-%.2f; alone %.2f-%.2f / %.2f-%.2f; UVM up to %.2f", e,
          gain(e, low4, 0, U, gr * 1.15), gain(e, low4, L, U, 1), gain(e, bench, 0, W, gr * 1.15), gain(e, bench, L, W, 1),
          gain(e, low4, 0, A, gr * 1.15), gain(e, low4, L, A, 1), gain(e, bench, 0, am, gr * 1.15), gain(e, bench, L, am, 1),
          gain(e, low4, 0, Q, gr * 1.15), gain(e, low4, L, Q, 1), gain(e, bench, 0, most(q, cnt[n]), gr * 1.15), gain(e, bench, L, most(q, cnt[n]), 1), x }
      print "" } }' "$2" "$1" "$3"
