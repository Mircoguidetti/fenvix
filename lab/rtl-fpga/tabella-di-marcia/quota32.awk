# Way 2 of quota32.py: sums hour by hour in dollars, converts at the end. Use: awk -f quota32.awk
function eur(h,  d, i) { d = 0; for (i = 0; i < h * 100; i++) d += (1.98 + 24 / 730 + 0.005) / 100; return d * 1.22 / 1.0855 }
BEGIN {
  printf "hour,%.3f\n", eur(1)
  printf "short_run,1h,%.2f,cap 2.25h,%.2f\n", eur(1), eur(2.25)
  printf "small_engine,20h,%.2f,cap 30h,%.2f\n", eur(20), eur(30)
  printf "total_with_synthesis,%.0f-%.0f,cap,%.0f\n", eur(21) + 9, eur(21) + 20, eur(32.25) + 20
}
