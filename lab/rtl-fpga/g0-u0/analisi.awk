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
}
