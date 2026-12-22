# Secondo modo dei conti di conti_d4.py, scritto da capo in microsecondi. Le strade A e B si seguono evento per evento; per la
# v4 si cerca per dimezzamento il periodo più corto che rispetta ISA-v4.md §5.4 (s + L + X <= periodo + scadenza), con la scadenza
# mai più vicina all'invio di 58 istruzioni da 14 cicli (57 in sovrapposizione/RISULTATO.md, più la XRCV). Con V = 2 (volo) vale solo questo limite.
# Uso: awk -f conti_d4.awk
function max(a, b) { return a > b ? a : b }
function min(a, b) { return a < b ? a : b }
function strada_a(v, f, tx, s,   ora) { ora = v / f; ora += 4 / f; ora += tx; return ora + s / f }
function strada_b(v, f, tx, s, q, passi,   fermo, consegnato, ultimo) {
  fermo = v / f; consegnato = fermo + (passi + 28) / f; if (q * v < 77 * 14) q = 77 * 14 / v; ultimo = (q * v + 14 + s) / f + tx
  return min(strada_a(v, f, tx, s), (consegnato > ultimo ? consegnato : ultimo) + 4 / f) }
function strada_c(v, f, x, q, d, cresce, volo,   lo, hi, m, k, s, r) {
  if (v in VQ) v = VQ[v]                                        # il VCPL di oggi diventa quello della v4 (vuota con -v misure)
  s = q * v * cresce; r = d * v * cresce; if (volo == 2) { s = v; r = v }; if (s - r < CAT * 14) r = s - CAT * 14
  lo = 0; hi = 1000
  for (k = 0; k < 80; k++) { m = (lo + hi) / 2
    if (m * f >= v * cresce && s / f + 14 / f + x <= m + r / f) hi = m; else lo = m }
  return hi }
function minimo_b(v, t, tx, s, q, passi,   lo, hi, m, k) {
  lo = 1; hi = 5000
  for (k = 0; k < 80; k++) { m = (lo + hi) / 2; if (strada_b(v, m, tx, s, q, passi) <= t) hi = m; else lo = m }
  return hi }
function apri() { LO = 1e9; HI = -1e9 }
function vedi(r) { LO = min(LO, r); HI = max(HI, r) }
function tronca(x) { return sprintf("%.2f", int(x * 100 + 1e-9) / 100) }
function campo(n) { return sprintf("%." n "f-%." n "f", LO, HI) }
# clock della v4 che pareggia un tempo t: cercato per dimezzamento
function pareggio(v, t, tx, s, q, d, volo, cresce,   lo, hi, m, k) {
  lo = 1; hi = 5000
  for (k = 0; k < 80; k++) { m = (lo + hi) / 2; if (strada_c(v, m, tx + (s + 17) / m, q, d, cresce ? cresce : 1, volo) <= t) hi = m; else lo = m }
  return hi }
function rapporti(q,   i, j, w, b, x, r, y) {
  r = ""
  for (w = 1; w <= 9; w++) { apri()
    for (i = 1; i <= 2; i++) for (j = 1; j <= 2; j++) {
      y = strada_a(V[i], F, T[j], S[j]); b = strada_b(V[i], F, T[j], S[j], q, 336); x = T[j] + (S[j] + 17) / F
      if (w == 1) vedi(y / b)
      if (w == 2) vedi(y / strada_c(V[i], F, x, q, 0, 1))
      if (w == 3) vedi(b / strada_c(V[i], F, x, q, 0, 1))
      if (w == 4) vedi(b / strada_c(V[i], F, x, q, .2, 1))
      if (w == 5) vedi(b / strada_c(V[i], F, x, q, .4, 1))
      if (w == 6) vedi(b / strada_c(V[i], F, T[j] + K[j] / F, q, 0, 1))
      if (w == 7) vedi(b / strada_c(V[i], F, x, q, 0, 1.1))
      if (w == 8) vedi(b / strada_c(V[i], F, x, q, .2, 1.1))
      if (w == 9) vedi(b / strada_c(V[i], F, T[j] + K[j] / F, q, 0, 1.1)) }
    r = r (w > 1 ? "; " : "") R[w] " " campo(2) }
  return r }
function lr(titolo, v1, v2, t1, t2,   j, t, q, r, w, i, vv, s, p) {
  vv[1] = v1; vv[2] = v2; t[1] = t1; t[2] = t2
  for (j = 1; j <= 2; j++) { s = 3.32 * S[j]; apri()
    for (i = 1; i <= 2; i++) vedi(1000 / 27.81 / strada_a(vv[i], F, t[j], s))
    r = "A " campo(2)
    for (q = 40; q <= 100; q += 20) for (w = 1; w <= 3; w++) { apri()
      for (i = 1; i <= 2; i++) {
        p = w == 1 ? strada_b(vv[i], F, t[j], s, q / 100, 336 * 3.32) : strada_c(vv[i], F, t[j] + (s + 17) / F, q / 100, w == 3 ? .2 : 0, 1)
        vedi(1000 / 27.81 / p) }
      r = r "; " (w == 1 ? "B" : w == 2 ? "C" : "C d 20") " q " q " " campo(2) }
    print titolo ", " N[j] ": " r } }
function m_(t) { return 1000 / 27.81 / t }          # margine di un periodo in microsecondi
function oggi(   k, s, r, q, i, nome, d) {
  print "4b. lr10, 320 core, pesante, se A2 non toglie niente ma VCPL resta quello di A2 (scambio della matrice di oggi)"
  split("macchina di oggi|16 parole per passo invece di 8 (metà dei cicli)|ogni valore raccolto una volta sola|tutte e due", nome, "|")
  for (k = 1; k <= 4; k++) { s = 3.32 * (k < 3 ? 3167 : 940 + 319) / (k % 2 ? 1 : 2)
    apri(); for (i = 1; i <= 2; i++) vedi(m_(strada_a(V[i], F, 22.25, s))); r = "A " campo(2)
    for (q = 20; q <= 60; q += 20) { apri(); for (i = 1; i <= 2; i++) vedi(m_(strada_b(V[i], F, 22.25, s, q / 100, 598 * 3.32 / (k % 2 ? 1 : 2)))); r = r "; B q " q " " campo(2) }
    for (d = 0; d <= 20; d += 20) for (q = 40; q <= 60; q += 20) { apri(); for (i = 1; i <= 2; i++) vedi(m_(strada_c(V[i], F, 22.25 + (s + 17) / F, q / 100, d / 100, 1))); r = r "; C d " d " q " q " " campo(2) }
    apri(); for (i = 1; i <= 2; i++) vedi(m_(strada_c(V[i], F, 22.25 + (s + 17) / F, 0, 0, 1, 2)))
    printf "%s: X %.0f; %s; C al massimo %s\n", nome[k], 22.25 * F + s + 17, r, campo(2) } }
function erre(q, d, g, cat,   i, m) { CAT = cat; m = 1e9
  for (i = 1; i <= 4; i++) m = min(m, strada_b(V[i], F, 11.25, 787 * 3.32, q / 100, 336 * 3.32) / strada_c(V[i], F, 11.25 + (787 * 3.32 + 17) / F, q / 100, d / 100, 1 + g / 100))
  CAT = 58; return m }
function lunga(   g, q, d, cala, uguale, zero) { uguale = zero = 9
  for (g = 0; g <= 10; g += 5) for (q = 40; q <= 100; q += 20) for (d = 0; d <= 40; d += 20) {
    cala = max(cala, erre(q, d, g, 58) - erre(q, d, g, 78)); if (!d) zero = min(zero, erre(q, d, g, 58)); if (d && !g) uguale = min(uguale, erre(q, d, g, 78)) }
  printf "con il tratto lungo della catena (1078 cicli) R scende al massimo di %.2f; con il VCPL misurato e d almeno 20 %% il più basso è %.2f; il più basso di tutti a d 0, VCPL +10 %%: %.3f\n", cala, uguale, zero }
function regola_(   g, q, d, i, r, m, x) {
  print "4c. La regola: R = C/B su lr10, 266 e 320 core, pesante, A2 toglie, il più basso fra i quattro VCPL"
  x = 11.25 + (787 * 3.32 + 17) / F
  for (g = 0; g <= 10; g += 5) { r = ""
    for (q = 40; q <= 100; q += 20) for (d = 0; d <= 40; d += 20) { m = 1e9
      for (i = 1; i <= 4; i++) m = min(m, strada_b(V[i], F, 11.25, 787 * 3.32, q / 100, 336 * 3.32) / strada_c(V[i], F, x, q / 100, d / 100, 1 + g / 100))
      r = r (r ? "; " : "") sprintf("q %d d %d %.2f", q, d, m) }
    print "VCPL +" g " %: " r }
  r = ""
  for (q = 40; q <= 100; q += 20) for (d = 0; d <= 20; d += 20) { m = 1e9
    for (i = 1; i <= 4; i++) m = min(m, strada_b(V[i], F, 11.25, 787 * 3.32, q / 100, 336 * 3.32) / strada_c(V[i], F, 11.25 + 1228 * 3.32 / F, q / 100, d / 100, 1))
    r = r (r ? "; " : "") sprintf("q %d d %d %.2f", q, d, m) }
  print "VCPL +0 %, compilato con l'X prudente del caricatore: " r
  apri(); for (i = 1; i <= 4; i++) vedi(strada_a(V[i], F, 11.25, 787 * 3.32) / strada_c(V[i], F, x, 0, 0, 1)); print "C/A al massimo, stesso caso: " campo(2)
  lunga(); apri(); for (i = 1; i <= 4; i++) vedi(m_(strada_c(V[i], F, x, 0, 0, 1, 2))); r = campo(2)
  apri(); for (i = 1; i <= 4; i++) vedi(m_(strada_b(V[i], F, 11.25, 787 * 3.32, .2, 336 * 3.32)))
  print "C con V = 2, stesso caso, margine: " r "; B se manda tutto entro il 20 % del calcolo: " campo(2) }
BEGIN {
  CAT = 58; V[1] = 4450; V[2] = 5040; V[3] = 4980; V[4] = 5763; T[1] = 3.56; T[2] = 7.51; S[1] = 380; S[2] = 787; K[1] = 692; K[2] = 1228
  N[1] = "leggero"; N[2] = "pesante"; F = 250
  if (misure) { if (split(misure, u, " ") != 6) { print "servono 6 numeri"; exit 1 }
    for (i = 1; i <= 6; i++) if (u[i] !~ /^-?[0-9]+([.][0-9]+)?$/) { print "non è un numero: " u[i]; exit 1 }
    if (u[1] < 50 || u[1] > 500 || u[2] < 50 || u[2] > 500 || u[3] < 1000 || u[3] > 20000 || u[4] < 1 || u[4] > 100 || u[5] < 1000 || u[5] > 20000 || u[6] < -100 || u[6] > 100) {
      print "fuori intervallo"; exit 1 }
    xx = 11.25 + (787 * 3.32 + 17) / u[1]
    pb = strada_b(u[3], u[2], 11.25, 787 * 3.32, u[4] / 100, 336 * 3.32); pc = strada_c(u[5], u[1], xx, u[6] / 100, 0, 1); r = pb / pc
    mb = m_(pb); mc = m_(pc); m2 = m_(strada_c(u[5], u[1], xx, 0, 0, 1, 2))
    printf "lr10, pesante: R %.3f; margine: B %s, v4 %s, v4 con due cicli in volo %s. Scelta: ", int(r * 1000) / 1000, tronca(mb), tronca(mc), tronca(m2)
    if (r < .95 && mb >= 1) print "B"
    if (r < .95 && mb < 1) print "decide Mirco: R dice B, ma B non arriva all'obiettivo" (m2 >= 1 ? "; la v4 con due cicli in volo sì (14 giorni in più)" : "")
    if (r >= .95 && mc >= 1) print "v4"
    if (r >= .95 && mc < 1 && m2 < 1) print "decide Mirco: R dice v4, ma non arriva all'obiettivo" (mb >= 1 ? "; B sì" : "")
    if (r >= .95 && mc < 1 && m2 >= 1 && mb >= 1) print "decide Mirco: B arriva all'obiettivo, la v4 solo con due cicli in volo (14 giorni in più)"
    if (r >= .95 && mc < 1 && m2 >= 1 && mb < 1) print "v4, con due cicli in volo (14 giorni in più)"
    exit }
  VQ[4450] = 4642; VQ[5040] = 5225; VQ[4980] = 5149; VQ[5763] = 5955     # xrcv.txt
  split("B/A|C/A|C/B|C/B d 20|C/B d 40|C/B X caricatore|C/B VCPL +10|C/B d 20 VCPL +10|C/B X caricatore VCPL +10", R, "|")
  print "1. X (cicli) e punto del calcolo entro cui deve partire l'ultimo valore perché la v4 nasconda tutto, con d = 0"
  for (j = 1; j <= 2; j++) for (w = 1; w <= 2; w++) { x = T[j] + (w == 1 ? S[j] + 17 : K[j]) / F
    printf "%s, X %s: %.0f; VCPL %d: %.0f %%; VCPL %d: %.0f %%\n", N[j], w == 1 ? "misurato" : "del caricatore", x * F,
      VQ[V[1]], 100 - 100 * (x * F + 14) / VQ[V[1]], VQ[V[2]], 100 - 100 * (x * F + 14) / VQ[V[2]] }
  print "2. Rocket 64 core, 250 MHz: kHz"
  for (j = 1; j <= 2; j++) for (i = 1; i <= 2; i++)
    printf "%s, VCPL %d: A %.1f; B al massimo %.1f; C al massimo %.1f\n", N[j], V[i], 1000 / strada_a(V[i], F, T[j], S[j]),
      1000 / strada_b(V[i], F, T[j], S[j], 0, 336), 1000 / strada_c(V[i], F, T[j] + (S[j] + 17) / F, 0, 0, 1)
  apri(); Y[1] = 1.05; Y[2] = 1.61
  for (i = 1; i <= 2; i++) for (j = 1; j <= 2; j++) vedi((strada_a(V[i], F, T[j], S[j]) - Y[j]) * F / VQ[V[i]])
  printf "C/A al massimo, senza contare due volte le righe (%.0f-%.0f cicli): %s\n", Y[1] * F, Y[2] * F, campo(2)
  apri(); m = 0
  for (i = 1; i <= 2; i++) for (j = 1; j <= 2; j++) { vedi(2 * VQ[V[i]] / F / strada_a(V[i], F, T[j], S[j])); m = max(m, 1 + (T[j] * F + S[j] + 17) / VQ[V[i]]) }
  printf "un Vcycle alla volta con V = 2, contro A: tempo %s volte; una fermata calcolata tardi: fino a %.1f volte\n", campo(2), m
  print "3. Rocket 64 core, 250 MHz: rapporti di velocità"
  for (q = 40; q <= 100; q += 20) print "q " q " %: " rapporti(q / 100)
  print "4. lr10, margine sull'obiettivo di 27,81 kHz (sopra 1 ci arriva), 250 MHz"
  lr("A2 toglie, 320 core", 4450, 5040, 5.99, 11.25)
  lr("A2 toglie, 266 core", 4980, 5763, 5.99, 11.25)
  oggi(); regola_()
  print "5. Clock della v4, in % di quello del core di oggi (250 MHz), che dà R = 0.95"
  for (g = 0; g <= 10; g += 5) { r = ""
    for (q = 40; q <= 100; q += 20) for (d = 0; d <= 20; d += 20) { m = 0
      for (i = 1; i <= 4; i++) m = max(m, pareggio(V[i], strada_b(V[i], F, 11.25, 787 * 3.32, q / 100, 336 * 3.32) / .95, 11.25, 787 * 3.32, q / 100, d / 100, 1, 1 + g / 100))
      r = r (r ? "; " : "") sprintf("q %d d %d %.0f %%", q, d, 100 * m / F) }
    print "VCPL +" g " %: " r }
  print "5b. Clock minimo (MHz) per arrivare all'obiettivo su lr10, 266 e 320 core, pesante, A2 toglie"
  for (q = 40; q <= 100; q += 20) { r = ""
    for (w = 0; w <= 2; w++) { apri()
      for (i = 1; i <= 4; i++) vedi(w ? pareggio(V[i], 1000 / 27.81, 11.25, 787 * 3.32, q / 100, w == 2 ? .2 : 0, 1) : minimo_b(V[i], 1000 / 27.81, 11.25, 787 * 3.32, q / 100, 336 * 3.32))
      r = r (w ? "; " : "") (w == 2 ? "C d 20" : w ? "C d 0" : "B") " " campo(0) }
    print "q " q ": " r }
  apri(); for (i = 1; i <= 4; i++) vedi(pareggio(V[i], 1000 / 27.81, 11.25, 787 * 3.32, 0, 0, 2))
  print "C con V = 2: " campo(0)
  print "6. Rapporto C/B se tutti e due i core hanno un altro clock (64 core)"
  n = split("125 200 250 300 375", C, " "); split("40 60 60 80", Q, " "); split("0 0 20 20", D, " ")
  for (c = 1; c <= n; c++) { r = ""
    for (w = 1; w <= 4; w++) { apri()
      for (i = 1; i <= 2; i++) for (j = 1; j <= 2; j++)
        vedi(strada_b(V[i], C[c], T[j], S[j], Q[w] / 100, 336) / strada_c(V[i], C[c], T[j] + (S[j] + 17) / C[c], Q[w] / 100, D[w] / 100, 1))
      r = r (w > 1 ? "; " : "") "q " Q[w] " d " D[w] " " campo(2) }
    print C[c] " MHz: " r }
  print "BRAM36 di un core per FPGA grandi, memoria dati nelle URAM (N4-MEMORIA.md: 4 per core), su 2016"
  split("266 320", C, " ")
  for (k = 1; k <= 2; k++) printf "%d core: oggi con il buffer XSEND nelle BRAM %d; B, buffer da 512 e tabelle dello scambio %d; v4 %d\n", C[k], C[k] * (4 + 4), C[k] * 4.5 + 88, 88 + C[k] * (4 + .5 + .5)
  print "7. Giorni da senior che mancano per 8 FPGA (STIMATI) e soldi delle sintesi"
  n = split("misura di q, d e VCPL:0:1.5:1.5;scambio fra FPGA nella CL (PCIM):5:5:5;scambio veloce nel core di oggi:5:5:0;attacco del core alla shell:0:0:2;compilatore per 8 FPGA:3:6:10;programma host:11.5:11.5:14.5;comandi AWS:0.5:0.5:1;programma e memoria nelle URAM, per lr10:1:1:1", W, ";")
  for (k = 1; k <= n; k++) { split(W[k], w_, ":"); printf "%s: A %g, B %g, C %g\n", w_[1], w_[2], w_[3], w_[4]; ta += w_[2]; tb += w_[3]; tc += w_[4] }
  printf "totale: A %g, B %g, C %g\n", ta, tb, tc
  for (h = 6; h <= 16; h += 5) { e = 0.8064 * 1.22 / 1.0855 * h
    printf "una sintesi da %d h: %.2f euro; 30: %.0f euro; 20 della fase 4: %.0f euro\n", h, e, 30 * e, 20 * e }
}
