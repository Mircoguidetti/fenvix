# Secondo modo dei conti di conti_d4.py, scritto da capo: tutto in microsecondi, non in cicli, e il lotto più lento
# cercato dal vincolo di ISA-v4.md §5.4 invece che con la formula del periodo. Uso: awk -f conti_d4.awk
function max(a, b) { return a > b ? a : b }
function min(a, b) { return a < b ? a : b }
# durata di un Vcycle della v2, in µs
function oggi(v, f, tx, s) { return (v + 4) / f + tx + s / f }
# durata nella v4: il periodo più corto P (in cicli) con P >= v + 28 e fine(quota) + 14 + X <= P, cercato per dimezzamento
function lotti(v, f, tx, s, q,   x, a, b, m, k) {
  x = tx + (s + 17) / f; a = 0; b = 1000
  for (k = 0; k < 80; k++) { m = (a + b) / 2; if (m * f >= v + 28 && q * v / f + 14 / f + x <= m) b = m; else a = m }
  return b
}
function fuori(v, f) { return (v + 28) / f }
BEGIN {
  V[1] = 4450; V[2] = 5040; T[1] = 3.56; T[2] = 7.51; Z[1] = 5.99; Z[2] = 11.25; D[1] = 1.05; D[2] = 1.61
  S[1] = 380; S[2] = 787; N[1] = "leggero"; N[2] = "pesante"; F = 250
  print "1. X e quota: il lotto più lento deve partire entro (VCPL - L - X) / VCPL"
  for (i = 1; i <= 2; i++) for (j = 1; j <= 2; j++) {
    x = T[j] + (S[j] + 17) / F
    printf "VCPL %d caso %s: X %.0f cicli, quota %.0f %%\n", V[i], N[j], x * F, 100 - 100 * (x * F + 14) / V[i] }
  print "2. Rocket 64 core, 250 MHz: kHz del core di oggi, della v4 con lo scambio tutto nascosto, rapporto"
  for (i = 1; i <= 2; i++) for (j = 1; j <= 2; j++) {
    a = oggi(V[i], F, T[j], S[j]); b = fuori(V[i], F)
    printf "VCPL %d caso %s: %.1f %.1f rapporto %.2f; senza contare due volte le righe %.2f; la v4 pareggia con un clock di %.0f MHz\n",
      V[i], N[j], 1000 / a, 1000 / b, a / b, (a - D[j]) / b, (V[i] + 28) / a }
  lo = 99; hi = 0
  for (i = 1; i <= 2; i++) for (j = 1; j <= 2; j++) { r = 2 * fuori(V[i], F) / oggi(V[i], F, T[j], S[j]); lo = min(lo, r); hi = max(hi, r) }
  printf "corse da un Vcycle con V = 2: da %.2f a %.2f volte il tempo della v2\n", lo, hi
  print "3. Quanto resta del guadagno se le operazioni per le altre FPGA finiscono più tardi (64 core, 250 MHz)"
  for (q = 40; q <= 100; q += 20) { lo = 99; hi = 0
    for (i = 1; i <= 2; i++) for (j = 1; j <= 2; j++) {
      r = oggi(V[i], F, T[j], S[j]) / lotti(V[i], F, T[j], S[j], q / 100); lo = min(lo, r); hi = max(hi, r) }
    printf "quota %d %%: da %.2f a %.2f\n", q, lo, hi }
  print "4. Clock diversi (64 core, tutto nascosto, tutti e due i core allo stesso clock)"
  n = split("125 200 250 300 375", C, " ")
  for (c = 1; c <= n; c++) { lo = 99; hi = 0
    for (i = 1; i <= 2; i++) for (j = 1; j <= 2; j++) { r = oggi(V[i], C[c], T[j], S[j]) / fuori(V[i], C[c]); lo = min(lo, r); hi = max(hi, r) }
    printf "%d MHz: da %.2f a %.2f\n", C[c], lo, hi }
  print "5. lr10, margine sull'obiettivo di 27,81 kHz (sopra 1 ci arriva), 250 MHz"
  G = 1000 / 27.81
  for (i = 1; i <= 2; i++) for (j = 1; j <= 2; j++) { s = 3.32 * S[j]
    printf "VCPL %d caso %s: X %.0f; oggi %.2f; v4 con quota 40 %% %.2f, 60 %% %.2f, 80 %% %.2f; tutto nascosto %.2f\n", V[i], N[j],
      Z[j] * F + s + 17, G / oggi(V[i], F, Z[j], s), G / lotti(V[i], F, Z[j], s, .4), G / lotti(V[i], F, Z[j], s, .6),
      G / lotti(V[i], F, Z[j], s, .8), G / fuori(V[i], F) }
  print "6. Giorni da senior che mancano per 8 FPGA (STIMATI) e soldi delle sintesi"
  n = split("scambio fra FPGA nella CL (PCIM):5:5;scambio veloce nel core di oggi:5:0;attacco del core alla shell:0:2;tabelle dei lotti nel compilatore:1:0;compilatore v4:0:10;programma host:11.5:14.5;comandi AWS:0.5:1", W, ";")
  for (k = 1; k <= n; k++) { split(W[k], w, ":"); printf "%s: oggi %g, v4 %g\n", w[1], w[2], w[3]; A += w[2]; B += w[3] }
  printf "totale: oggi %g, v4 %g\n", A, B
  for (h = 6; h <= 16; h += 5) { e = 0.8064 * 1.22 / 1.0855 * h
    printf "una sintesi da %d h: %.2f euro; 30: %.0f euro; 20 della fase 4: %.0f euro\n", h, e, 30 * e, 20 * e }
}
