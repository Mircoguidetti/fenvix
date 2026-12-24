# Way 2 of campaign.py: the binomial sum goes term by term and p is scanned, the rest is summed chip by chip. Use: awk -f campaign.awk
function bound(bad, n,  p, t, s, k) {
  for (p = 0.00001; p < 1; p += 0.00001) {
    t = exp(n * log(1 - p)); s = t
    for (k = 1; k <= bad; k++) { t *= (n - k + 1) / k * p / (1 - p); s += t }
    if (s < 0.05) return 100 * p
  }
}
function one(n, q,  t) { t = exp(n * log(1 - q)); return 100 * t * (1 + n * q / (1 - q)) }
function money(small, big,  i, d) {
  for (i = 0; i < small; i++) d += (1.985 + 24 / 730) / 6
  for (i = 0; i < big; i++) d += 15.84 / 3
  return d * 1.22 / 1.0855
}
BEGIN {
  printf "bound,0 of 60,%.1f%%\nbound,1 of 60,%.1f%%\nbound,0 of 12,%.1f%%\nbound,0 of 100,%.1f%%\nbound,0 of 300,%.1f%%\n", bound(0, 60), bound(1, 60), bound(0, 12), bound(0, 100), bound(0, 300)
  printf "bound,0 of 60 at the second exam,%.1f%%\n", 100 * (1 - exp(log(1 - sqrt(0.95)) / 60))
  printf "bound,0 of 8 large at the second exam,%.1f%%,with the split %.1f%%\n", bound(0, 8), 100 * (1 - exp(log(1 - sqrt(0.95)) / 8))
  c = 1; for (k = 25; k > 12; k--) { tail += c / 3 ^ k * (2 / 3) ^ (25 - k); c *= k / (26 - k) }
  printf "alarm,more than 12 stops of 25 if the true share is 1 in 3,%.0f%%\n", 100 * tail
  m = split("1 2 3 5 10", r, " "); for (i = 1; i <= m; i++) printf "pass,%d%% stop,gate of 50 %.0f%%,exam of 60 %.0f%%\n", r[i], one(50, r[i] / 100), one(60, r[i] / 100)
  printf "fix,plan,%.0f chips stop,2 large,%.0f days\n", 8 + 9 + 1, 16 * 0.5 + 2 * 2
  printf "fix,trouble,%.0f chips stop,4 large,%.0f days\n", 8 + 22.5 + 10, 36.5 * 0.5 + 4 * 2
  printf "prepare,first 25 %.1f days,other 125 %.1f days with 2 threads,exam and reserve %.1f days with 2 threads\n", (45 + 540 + 720) / 480, (17 * 15 + 104 * 30 + 4 * 180) / 960, (100 * 30 + 20 * 180) / 960
  e = money(142 + 48 + 22, 8 + 12 + 8); s = money(52 + 22, 16)
  printf "fpga,%.0f euro,with second exam %.0f,cap %.0f\n", e, e + s, (e + s) * 1.6
}
