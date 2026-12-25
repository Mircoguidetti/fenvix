# Way 2 of clock55.py, new programs only: works in kHz instead of us. Use: awk -f clock55.awk <log batches-measure.txt>
/^## lr10/ { on = 1 }
on && /row cost 0.0000, K 1: period/ {
  split($0, a, "period "); split(a[2], b, " ")
  for (i = 1; i <= 3; i += 2) for (w = 1; w < 1.1; w += 0.07) printf "%.0f cycles x %.2f: %.1fx at 250, %.1fx at 140, %.0f MHz\n", b[i], w, 250000 / (b[i] * w) / 19.96, 140000 / (b[i] * w) / 19.96, 5.5 * 19.96 * b[i] * w / 1000
}
