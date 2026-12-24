# Way 2 of campaign.py: the binomial sum goes term by term and p is scanned, the rest is summed chip by chip. Use: awk -f campaign.awk
function bound(bad, n,  p, t, s, k) {
  for (p = 0.00001; p < 1; p += 0.00001) {
    t = exp(n * log(1 - p)); s = t
    for (k = 1; k <= bad; k++) { t *= (n - k + 1) / k * p / (1 - p); s += t }
    if (s < 0.05) return 100 * p
  }
}
function pass(q,  t) { t = exp(100 * log(1 - q)); return 100 * t * (1 + 100 * q / (1 - q) + 4950 * (q / (1 - q)) ^ 2) }
function fpga(n,  i, d) {
  for (i = 1; i <= n * 19; i++) d += (1.985 + 24 / 730) / 6 / 20
  for (i = 1; i <= n; i++) d += 15.84 / 3 / 20
  return d * 1.22 / 1.0855
}
BEGIN {
  printf "bound,0 of 100,%.2f%%\nbound,2 of 100,%.2f%%\nbound,0 of 200,%.2f%%\nbound,2 of 200,%.2f%%\nbound,0 of 300,%.2f%%\n", bound(0, 100), bound(2, 100), bound(0, 200), bound(2, 200), bound(0, 300)
  m = split("1 2 3 5 10", r, " "); for (i = 1; i <= m; i++) printf "pass,%d%% stop,%.0f%%\n", r[i], pass(r[i] / 100)
  a = 8 + 11.25 + 8 + 2; b = 8 + 22.5 + 20 + 10
  printf "fix,plan,%.0f chips stop,%.0f days at half a day each\nfix,trouble,%.0f chips stop,%.0f days at half a day each\n", a, a / 2, b, b / 2
  printf "prepare,275 chips,%.1f days,200 chips,%.1f days\n", 275 / 32, 200 / 32
  printf "fpga,%.0f euro,with second exam %.0f,cap %.0f\n", fpga(450), fpga(600), fpga(600) * 1.6
}
