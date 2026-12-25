# Way 2 of uvm55.py: microseconds for one cycle of lr10, not shares; the engine is found by bisection. Use: awk -f uvm55.awk
# the chip alone takes C us; the bench takes C * b / (1-b)
function ver(b, r) { return C * b / (1 - b) / r + C }
function us(k, b, r, v) { return C * b / (1 - b) / r + C / k + v }
function need(s, b, v,   lo, hi, m, i) {
  if (ver(b, 4) / us(1e9, b, 4, v) < s) return "impossible"
  lo = 1; hi = 1e6
  for (i = 0; i < 100; i++) { m = (lo + hi) / 2; if (ver(b, 4) / us(m, b, 4, v) < s) lo = m; else hi = m }
  return sprintf("%.2f", hi)
}
BEGIN {
  C = 1000 / 19.96; n = split("3 5.5 7.8 10.5", k, " ")
  for (i = 1; i <= n; i++) for (b = 0.2; b < 0.6; b += 0.3)
    printf "engine %sx, bench %.0f %%: %.2f-%.2fx without packets, %.2f-%.2fx with packets\n", k[i], 100 * b, ver(b, 1) / us(k[i], b, 1, 10), ver(b, 1) / us(k[i], b, 1, 0), ver(b, 4) / us(k[i], b, 4, 2.5), ver(b, 4) / us(k[i], b, 4, 0)
  for (j = 1; j <= 2; j++) { s = j == 1 ? 2.45 : 5.5; for (b = 0.2; b < 0.6; b += 0.3) printf "to give %sx with packets, bench %.0f %%: engine %s (no trip), %s (2.5 us)\n", s, 100 * b, need(s, b, 0), need(s, b, 2.5) }
}
