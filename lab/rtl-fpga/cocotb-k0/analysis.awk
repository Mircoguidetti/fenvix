# K0: the same sums as analysis.py redone with the medians and, for lr10, with the frequencies (kHz) instead of the times.
# The medians are over all the runs of a variant: not repetition by repetition as in analysis.py.
# Usage: awk -f analysis.awk measures.csv
BEGIN { FS = ","; C = 621533 }
FNR > 1 { n[$1]++; t[$1, n[$1]] = $3 }
function med(v,   i, j, x, a, k) {
  k = n[v]
  if (k != (v ~ /^shell|ts0$/ ? 3 : 5)) { print "incomplete series: " v " " k + 0 " runs"; stop = 1; exit 1 }
  for (i = 1; i <= k; i++) a[i] = t[v, i] + 0
  for (i = 2; i <= k; i++) { x = a[i]; for (j = i - 1; j > 0 && a[j] > x; j--) a[j + 1] = a[j]; a[j + 1] = x }
  return k % 2 ? a[(k + 1) / 2] : (a[k / 2] + a[k / 2 + 1]) / 2
}
function row(name, s) { printf "%-36s %7.2f us/cycle\n", name, s / C * 1e6 }
function lr10(name, s,   kc) {   # kc = frequency of the bench alone; 1/f total = sum of the 1/f
  kc = C / s / 1000
  printf "%-36s %.2f / %.2f / %.2f\n", name, speed(kc, 0), speed(kc, 2), speed(kc, 10)
}
function speed(kc, rt) { return (1 / (1 / 27.8 + 1 / kc + rt / 1000)) / (1 / (1 / 9.27 + 1 / kc)) }
END {
  if (stop) exit 1
  startup = med("rtl-empty"); base = med("rtl-base")
  m1 = med("rtl-bench") - startup - base; d = med("rtl-falling") - startup - base
  ts0 = med("rtl-bench_ts0") - startup - base; co = med("rtl-clock_only") - startup
  m2 = med("shell-bench") - startup - med("shell-base")
  row("cocotb, bench (mode 1)", m1); row("cocotb, bench_falling", d); row("cocotb, bench, variable at 0", ts0)
  row("cocotb, clock only", co); row("our Python alone", med("pure")); row("mode 1 minus our Python", m1 - med("pure"))
  row("in front of the shell (mode 2)", m2); row("mode 2 minus mode 1", m2 - m1)
  row("options of cocotb", base - med("rtl-plain"))
  print "lr10, round trip 0 / 2 / 10 us (ESTIMATED)"
  lr10("cocotb, clock only", co); lr10("cocotb, bench_falling", d); lr10("cocotb, bench (mode 1)", m1)
  lr10("cocotb, bench, variable at 0", ts0)
}
