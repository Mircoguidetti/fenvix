# K0: gli stessi conti di analisi.py rifatti con le mediane e, per lr10, con le frequenze (kHz) invece dei tempi.
# Le mediane sono di tutte le corse di una variante: non ripetizione per ripetizione come in analisi.py.
# Uso: awk -f analisi.awk misure.csv
BEGIN { FS = ","; C = 621533 }
FNR > 1 { n[$1]++; t[$1, n[$1]] = $3 }
function med(v,   i, j, x, a, k) {
  k = n[v]
  if (k != (v ~ /^gus|ts0$/ ? 3 : 5)) { print "serie incompleta: " v " " k + 0 " corse"; fermo = 1; exit 1 }
  for (i = 1; i <= k; i++) a[i] = t[v, i] + 0
  for (i = 2; i <= k; i++) { x = a[i]; for (j = i - 1; j > 0 && a[j] > x; j--) a[j + 1] = a[j]; a[j + 1] = x }
  return k % 2 ? a[(k + 1) / 2] : (a[k / 2] + a[k / 2 + 1]) / 2
}
function riga(nome, s) { printf "%-36s %7.2f us/ciclo\n", nome, s / C * 1e6 }
function lr10(nome, s,   kc) {   # kc = frequenza del solo banco; 1/f totale = somma degli 1/f
  kc = C / s / 1000
  printf "%-36s %.2f / %.2f / %.2f\n", nome, vel(kc, 0), vel(kc, 2), vel(kc, 10)
}
function vel(kc, rt) { return (1 / (1 / 27.8 + 1 / kc + rt / 1000)) / (1 / (1 / 9.27 + 1 / kc)) }
END {
  if (fermo) exit 1
  avvio = med("rtl-vuoto"); base = med("rtl-base")
  m1 = med("rtl-banco") - avvio - base; d = med("rtl-discesa") - avvio - base
  ts0 = med("rtl-banco_ts0") - avvio - base; sc = med("rtl-solo_clock") - avvio
  m2 = med("gus-banco") - avvio - med("gus-base")
  riga("cocotb, banco (modo 1)", m1); riga("cocotb, banco_discesa", d); riga("cocotb, banco, variabile a 0", ts0)
  riga("cocotb, solo clock", sc); riga("nostro Python da solo", med("puro")); riga("modo 1 meno nostro Python", m1 - med("puro"))
  riga("davanti al guscio (modo 2)", m2); riga("modo 2 meno modo 1", m2 - m1)
  riga("opzioni di cocotb", base - med("rtl-senza"))
  print "lr10, viaggio 0 / 2 / 10 us (STIMATO)"
  lr10("cocotb, solo clock", sc); lr10("cocotb, banco_discesa", d); lr10("cocotb, banco (modo 1)", m1)
  lr10("cocotb, banco, variabile a 0", ts0)
}
