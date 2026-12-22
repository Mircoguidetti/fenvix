# Secondo modo dei conti di conti_d4.py, scritto da capo in microsecondi. Le strade A e B si seguono evento per evento; per la
# v4 si cerca per dimezzamento il periodo più corto che rispetta ISA-v4.md §5.4 (s + L + X <= periodo + scadenza).
# Uso: awk -f conti_d4.awk
function max(a, b) { return a > b ? a : b }
function min(a, b) { return a < b ? a : b }
function strada_a(v, f, tx, s,   ora) { ora = v / f; ora += 4 / f; ora += tx; return ora + s / f }
function strada_b(v, f, tx, s, q, passi,   fermo, consegnato, ultimo) {
  fermo = (v + 4) / f; consegnato = fermo + (passi + 28) / f; ultimo = (q * v + 14 + s) / f + tx
  return min(strada_a(v, f, tx, s), consegnato > ultimo ? consegnato : ultimo) }
function strada_c(v, f, x, q, d, cresce,   lo, hi, m, k) {
  lo = 0; hi = 1000
  for (k = 0; k < 80; k++) { m = (lo + hi) / 2
    if (m * f >= v * cresce + 28 && q * v * cresce / f + 14 / f + x <= m + d * v * cresce / f) hi = m; else lo = m }
  return hi }
function apri() { LO = 1e9; HI = -1e9 }
function vedi(r) { LO = min(LO, r); HI = max(HI, r) }
function campo(n) { return sprintf("%." n "f-%." n "f", LO, HI) }
# clock della v4 che pareggia un tempo t: cercato per dimezzamento
function pareggio(v, t, tx, s, q, d,   lo, hi, m, k) {
  lo = 1; hi = 5000
  for (k = 0; k < 80; k++) { m = (lo + hi) / 2; if (strada_c(v, m, tx + (s + 17) / m, q, d, 1) <= t) hi = m; else lo = m }
  return hi }
function rapporti(q,   i, j, w, b, x, r, y) {
  r = ""
  for (w = 1; w <= 8; w++) { apri()
    for (i = 1; i <= 2; i++) for (j = 1; j <= 2; j++) {
      y = strada_a(V[i], F, T[j], S[j]); b = strada_b(V[i], F, T[j], S[j], q, 336); x = T[j] + (S[j] + 17) / F
      if (w == 1) vedi(y / b)
      if (w == 2) vedi(y / strada_c(V[i], F, x, q, 0, 1))
      if (w == 3) vedi(b / strada_c(V[i], F, x, q, 0, 1))
      if (w == 4) vedi(b / strada_c(V[i], F, x, q, .2, 1))
      if (w == 5) vedi(b / strada_c(V[i], F, x, q, .4, 1))
      if (w == 6) vedi(b / strada_c(V[i], F, T[j] + K[j] / F, q, 0, 1))
      if (w == 7) vedi(b / strada_c(V[i], F, x, q, 0, 1.1))
      if (w == 8) vedi(b / strada_c(V[i], F, x, q, .2, 1.1)) }
    r = r (w > 1 ? "; " : "") R[w] " " campo(2) }
  return r }
function lr(titolo, v1, v2, t1, t2,   j, t, q, r, w, i, vv, s, p) {
  vv[1] = v1; vv[2] = v2; t[1] = t1; t[2] = t2
  for (j = 1; j <= 2; j++) { s = 3.32 * S[j]; apri()
    for (i = 1; i <= 2; i++) vedi(1000 / 27.81 / strada_a(vv[i], F, t[j], s))
    r = "A " campo(2)
    for (q = 40; q <= 80; q += 20) for (w = 1; w <= 3; w++) { apri()
      for (i = 1; i <= 2; i++) {
        p = w == 1 ? strada_b(vv[i], F, t[j], s, q / 100, 336 * 3.32) : strada_c(vv[i], F, t[j] + (s + 17) / F, q / 100, w == 3 ? .2 : 0, 1)
        vedi(1000 / 27.81 / p) }
      r = r "; " (w == 1 ? "B" : w == 2 ? "C" : "C d 20") " q " q " " campo(2) }
    print titolo ", " N[j] ": " r } }
BEGIN {
  V[1] = 4450; V[2] = 5040; T[1] = 3.56; T[2] = 7.51; S[1] = 380; S[2] = 787; K[1] = 692; K[2] = 1228
  N[1] = "leggero"; N[2] = "pesante"; F = 250
  split("B/A|C/A|C/B|C/B d 20|C/B d 40|C/B X caricatore|C/B VCPL +10|C/B d 20 VCPL +10", R, "|")
  print "1. X (cicli) e punto del calcolo entro cui deve partire l'ultimo valore perché la v4 nasconda tutto, con d = 0"
  for (j = 1; j <= 2; j++) for (w = 1; w <= 2; w++) { x = T[j] + (w == 1 ? S[j] + 17 : K[j]) / F
    printf "%s, X %s: %.0f; VCPL %d: %.0f %%; VCPL %d: %.0f %%\n", N[j], w == 1 ? "misurato" : "del caricatore", x * F,
      V[1], 100 - 100 * (x * F + 14) / V[1], V[2], 100 - 100 * (x * F + 14) / V[2] }
  print "2. Rocket 64 core, 250 MHz: kHz"
  for (j = 1; j <= 2; j++) for (i = 1; i <= 2; i++)
    printf "%s, VCPL %d: A %.1f; B al massimo %.1f; C al massimo %.1f\n", N[j], V[i], 1000 / strada_a(V[i], F, T[j], S[j]),
      1000 / strada_b(V[i], F, T[j], S[j], 0, 336), 1000 / strada_c(V[i], F, T[j] + (S[j] + 17) / F, 0, 0, 1)
  apri(); Y[1] = 1.05; Y[2] = 1.61
  for (i = 1; i <= 2; i++) for (j = 1; j <= 2; j++) vedi((strada_a(V[i], F, T[j], S[j]) - Y[j]) * F / (V[i] + 28))
  printf "C/A al massimo, senza contare due volte le righe (%.0f-%.0f cicli): %s\n", Y[1] * F, Y[2] * F, campo(2)
  print "3. Rocket 64 core, 250 MHz: rapporti di velocità"
  for (q = 40; q <= 100; q += 20) print "q " q " %: " rapporti(q / 100)
  print "4. lr10, margine sull'obiettivo di 27,81 kHz (sopra 1 ci arriva), 250 MHz"
  lr("A2 toglie, 320 core", 4450, 5040, 5.99, 11.25)
  lr("A2 toglie, 266 core", 4980, 5763, 5.99, 11.25)
  lr("A2 non toglie, 320 core", 4450, 5040, 13.19, 22.25)
  print "5. Clock della v4 (MHz) sotto cui la strada B a 250 MHz va di più (64 core)"
  for (q = 40; q <= 100; q += 20) for (d = 0; d <= 20; d += 20) { apri()
    for (i = 1; i <= 2; i++) for (j = 1; j <= 2; j++) vedi(pareggio(V[i], strada_b(V[i], F, T[j], S[j], q / 100, 336), T[j], S[j], q / 100, d / 100))
    print "q " q " %, d " d " %: " campo(0) }
  print "6. Rapporto C/B se tutti e due i core hanno un altro clock (64 core)"
  n = split("125 200 250 300 375", C, " "); split("40 60 60 80", Q, " "); split("0 0 20 20", D, " ")
  for (c = 1; c <= n; c++) { r = ""
    for (w = 1; w <= 4; w++) { apri()
      for (i = 1; i <= 2; i++) for (j = 1; j <= 2; j++)
        vedi(strada_b(V[i], C[c], T[j], S[j], Q[w] / 100, 336) / strada_c(V[i], C[c], T[j] + (S[j] + 17) / C[c], Q[w] / 100, D[w] / 100, 1))
      r = r (w > 1 ? "; " : "") "q " Q[w] " d " D[w] " " campo(2) }
    print C[c] " MHz: " r }
  print "7. Giorni da senior che mancano per 8 FPGA (STIMATI) e soldi delle sintesi"
  n = split("misura di q, d e VCPL:0:1.5:1.5;scambio fra FPGA nella CL (PCIM):5:5:5;scambio veloce nel core di oggi:5:5:0;attacco del core alla shell:0:0:2;compilatore per 8 FPGA:3:6:10;programma host:11.5:11.5:14.5;comandi AWS:0.5:0.5:1", W, ";")
  for (k = 1; k <= n; k++) { split(W[k], w_, ":"); printf "%s: A %g, B %g, C %g\n", w_[1], w_[2], w_[3], w_[4]; ta += w_[2]; tb += w_[3]; tc += w_[4] }
  printf "totale: A %g, B %g, C %g\n", ta, tb, tc
  for (h = 6; h <= 16; h += 5) { e = 0.8064 * 1.22 / 1.0855 * h
    printf "una sintesi da %d h: %.2f euro; 30: %.0f euro; 20 della fase 4: %.0f euro\n", h, e, 30 * e, 20 * e }
}
