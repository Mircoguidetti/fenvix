# G0, secondo modo di analisi.py: stessi conti con le MEDIANE (non le medie) e frequenze in kHz come velocita.awk.
# Uso: awk -F, -f analisi.awk misure.csv
NR > 1 {
  if ($5 != "OK" || $4 != 621533 || $6 != "68aff4b0567ced7e") { print "corsa non valida: " $0; errore = 1; exit 1 }
  imp[$6] = 1
  n[$1]++; x[$1, n[$1]] = $3 / $4 * 1e6
}
function mediana(v,   i, j, k, a, tmp) {
  k = n[v]; for (i = 1; i <= k; i++) a[i] = x[v, i]
  for (i = 1; i <= k; i++) for (j = i + 1; j <= k; j++) if (a[j] < a[i]) { tmp = a[i]; a[i] = a[j]; a[j] = tmp }
  return (k % 2) ? a[(k + 1) / 2] : (a[k / 2] + a[k / 2 + 1]) / 2
}
END {
  if (errore) exit 1
  k = 0; for (i in imp) k++
  if (k != 1) { print "impronte diverse fra le corse"; exit 1 }
  print NR - 1 " corse valide, impronta unica 68aff4b0567ced7e"
  split("rtl-base gus-base solo rtl-uvm17 gus-uvm17 rtl-uvm20 gus-uvm20", serve, " ")
  for (i = 1; i <= 7; i++) if (!(serve[i] in n)) { print "manca la variante " serve[i]; exit 1 }
  for (v in n) m[v] = mediana(v)
  fver = 9.27; fnoi = 27.8                       # kHz
  g = m["gus-base"] - m["solo"]
  printf "mediane us/ciclo:"; for (v in m) printf " %s=%.3f", v, m[v]; print ""
  printf "G = %.3f us/ciclo\n", g
  split("uvm17 uvm20", us, " ")
  for (i = 1; i <= 2; i++) {
    u = us[i]
    b[1] = m["rtl-" u] - m["rtl-base"]; b[2] = m["gus-" u] - m["gus-base"]
    for (j = 1; j <= 2; j++) {
      B = b[j]
      # tempo per ciclo in us: 1000/f; velocità = (1000/fver + B) / (1000/fnoi + B + rt)
      printf "%s modo %d: B %.3f us, quota %.1f%%, RT 0/2/10: %.2f / %.2f / %.2f, con G: %.2f / %.2f / %.2f\n", u, j, B, \
        100 * B / (1000 / fver + B), (1000/fver + B) / (1000/fnoi + B), (1000/fver + B) / (1000/fnoi + B + 2), \
        (1000/fver + B) / (1000/fnoi + B + 10), (1000/fver + B) / (1000/fnoi + B + g), \
        (1000/fver + B) / (1000/fnoi + B + g + 2), (1000/fver + B) / (1000/fnoi + B + g + 10)
    }
  }
  # altri conti della relazione, rifatti qui con le mediane (secondo modo di analisi.py)
  tv = 1000 / fver; tn = 1000 / fnoi; bmin = 1e9; bmax = -1e9; vmin = 1e9; vmax = -1e9; mmin = 1e9; mmax = -1e9
  for (i = 1; i <= 2; i++) {
    u = us[i]; b1 = m["rtl-" u] - m["rtl-base"]; b2 = m["gus-" u] - m["gus-base"]
    printf "%s: modo 2 meno modo 1 = %.2f us; banco semplice dentro B, RT 0: %.2f\n", u, b2 - b1, (tv + m["rtl-" u]) / (tn + m["rtl-" u])
    split(b1 " " b2, bb, " ")
    for (j = 1; j <= 2; j++) {
      B = bb[j]; if (B < bmin) bmin = B; if (B > bmax) bmax = B
      split("0 " g, gg, " "); split("0 2 10", rr, " ")
      for (qa = 1; qa <= 2; qa++) for (qb = 1; qb <= 3; qb++) {
        vv = (tv + B) / (tn + B + gg[qa] + rr[qb]); if (vv < vmin) vmin = vv; if (vv > vmax) vmax = vv
        ww = (tv + b1) / (tn + b2 + gg[qa] + rr[qb]); if (ww < mmin) mmin = ww; if (ww > mmax) mmax = ww
      }
    }
  }
  printf "B da %.2f a %.2f us; velocità da %.2f a %.2f; perdita rispetto a 3x %.0f%%-%.0f%%; modi mischiati %.2f-%.2f\n", \
    bmin, bmax, vmin, vmax, 100 * (1 - vmax / 3), 100 * (1 - vmin / 3), mmin, mmax
  printf "quota 20%%: %.2f-%.2f volte questo banco; 50%%: %.2f-%.2f volte; banco +30%% (%.2f us), RT 0: %.2f\n", \
    0.25 * tv / bmax, 0.25 * tv / bmin, tv / bmax, tv / bmin, 1.3 * bmax, (tv + 1.3 * bmax) / (tn + 1.3 * bmax)
  printf "modello C++ da solo contro Verilator semplice: %.1f volte\n", m["solo"] / m["rtl-base"]
}
