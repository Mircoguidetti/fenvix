# Second way for vcs_public.py: awk -F';' -f vcs_public.awk vcs_public.csv
function median(x, n,   i, j, t) {
  for (i = 1; i <= n; i++) for (j = i + 1; j <= n; j++) if (x[j] < x[i]) { t = x[i]; x[i] = x[j]; x[j] = t }
  return (x[int((n + 1) / 2)] + x[int(n / 2) + 1]) / 2 }
function block(name, m,   i, r) {
  for (i = 1; i < 4; i++) { r = m / o[i] / 1000
    printf "%s, ours %d kHz: gain with a bench of 20%% %.1f and %.1f, 50%% %.1f and %.1f\n", name, o[i], 1 / (.2 + r), .85 / (.05 + r), 1 / (.5 + r), .625 / (.125 + r) }
  printf "%s: engine needed for 5 times with packets and a bench of 20%%: %.1f kHz\n", name, m / .12 / 1000 }
NR > 1 { q = $3 * 1e5 / $2 / 3600; v[++n] = q; if ($1 ~ /^rom_/) a[++na] = q; else b[++nb] = q }
END { split("5 20 64", o, " "); m = median(v, n)
  printf "%d tests, VCS %.0f-%.0f main clock cycles/s, median %.0f\n", n, v[1], v[n], m
  printf "%d ROM boot tests: median %.0f; %d others: median %.0f\n", na, median(a, na), nb, median(b, nb)
  block("all", m); block("others", median(b, nb)); block("fastest", v[n]) }
