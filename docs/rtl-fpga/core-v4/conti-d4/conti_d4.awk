# Secondo modo dei conti di conti_d4.py, scritto da capo in microsecondi. Le strade A e B si seguono evento per evento; per la
# v4 si cerca per dimezzamento il periodo più corto che rispetta ISA-v4.md §5.4 (s + L + X <= periodo + scadenza), con la scadenza
# mai più vicina all'invio di 58 istruzioni da 14 cicli (57 in sovrapposizione/RISULTATO.md, più la XRCV). Con V = 2 (volo) vale solo questo limite.
# Uso, dalla cartella di dati.txt: awk -f conti_d4.awk
function max(a, b) { return a > b ? a : b }
function min(a, b) { return a < b ? a : b }
function strada_a(v, f, tx, s,   ora) { ora = v / f; ora += 4 / f; ora += tx; return ora + s / f }
function strada_b(v, f, tx, s, passi, q,   fermo, consegnato, ultimo) {
  fermo = v / f; consegnato = fermo + (passi + 28) / f; if (q * v < 77 * 14) q = 77 * 14 / v; ultimo = (q * v + 14 + s) / f + tx
  return min(strada_a(v, f, tx, s), (consegnato > ultimo ? consegnato : ultimo) + 4 / f) }
# w = VCPL della v4, x = scambio intero in microsecondi
function strada_c(w, f, x, q, d, volo,   lo, hi, m, k, s, r) {
  s = q * w; r = d * w; if (volo == 2) { s = w; r = w }; if (s - r < CAT * 14) r = s - CAT * 14
  lo = 0; hi = 1000
  for (k = 0; k < 80; k++) { m = (lo + hi) / 2
    if (m * f >= w && s / f + 14 / f + x <= m + r / f) hi = m; else lo = m }
  return hi }
# scambio del programma i quando l'ultimo valore parte a q; z = 3.32 per lr10, dove lo scambio ha SL cicli in più e la consegna 2,85 volte i passi
function consegna(i, z) { return PB[i] * (z > 1 ? 2.85 : 1) }
function sB(i, z, q) { return SB[i, int(q * 100 + .5)] + (z > 1 ? SL : 0) }
function s4(i, z, q) { return SQ[i, int(q * 100 + .5)] + (z > 1 ? SL : 0) }
# strada B con due scambi: `s` se manda mentre calcola, `t` se manda tutto alla fine
function doppia(v, f, tx, s, t, passi, q) { return min(strada_a(v, f, tx, t), strada_b(v, f, tx, s, passi, q)) }
function minimo_b(i, t, tx, z, q,   lo, hi, m, k) {
  lo = 1; hi = 5000
  for (k = 0; k < 80; k++) { m = (lo + hi) / 2; if (doppia(VB[i], m, tx, sB(i, z, q), sB(i, z, 1), consegna(i, z), q) <= t) hi = m; else lo = m }
  return hi }
# clock della v4 che pareggia un tempo t
function pareggio(i, t, tx, z, q, d, volo, g,   lo, hi, m, k) {
  lo = 1; hi = 5000
  for (k = 0; k < 80; k++) { m = (lo + hi) / 2; if (strada_c(VQ[i] * g, m, tx + (s4(i, z, volo == 2 ? 1 : q) + 17) / m, q, d, volo) <= t) hi = m; else lo = m }
  return hi }
# le tre strade del programma i, a F, con z volte i valori; g = quanto si allunga la v4; car = con il conto del caricatore
function pA(i, tx, z) { return strada_a(VB[i], F, tx, sB(i, z, 1)) }
function pB(i, tx, z, q) { return doppia(VB[i], F, tx, sB(i, z, q), sB(i, z, 1), consegna(i, z), q) }
function pC(i, tx, z, q, d, g, car, volo) { return strada_c(VQ[i] * (g ? g : 1), F, tx + (car ? KQ[i, int(q * 100 + .5)] + (z > 1 ? SL : 0) : s4(i, z, volo == 2 ? 1 : q) + 17) / F, q, d, volo) }
# il q migliore, con d al 40 % per la v4
function maxB(i, tx, z,   q, m) { m = 1e9; for (q = 20; q <= 100; q += 20) m = min(m, pB(i, tx, z, q / 100)); return m }
function maxC(i, tx, z,   q, m) { m = 1e9; for (q = 20; q <= 100; q += 20) m = min(m, pC(i, tx, z, q / 100, .4)); return m }
function apri() { LO = 1e9; HI = -1e9 }
function vedi(r) { LO = min(LO, r); HI = max(HI, r) }
function tronca(x) { return sprintf("%.3f", int(x * 1000) / 1000) }
function campo(n) { return sprintf("%." n "f-%." n "f", LO, HI) }
function m_(t) { return 1000 / 27.81 / t }          # margine di un periodo in microsecondi
function rapporti(q,   i, j, w, u, r) {
  r = ""
  for (w = 1; w <= 9; w++) { apri()
    for (i = 1; i <= 3; i++) for (j = 1; j <= 2; j++) {
      u = w < 3 ? pA(i, T[j], 1) : pB(i, T[j], 1, q)
      if (w == 1) vedi(u / pB(i, T[j], 1, q))
      else vedi(u / pC(i, T[j], 1, q, (w == 4 || w == 8) ? .2 : w == 5 ? .4 : 0, w > 6 ? 1.1 : 1, w == 6 || w == 9)) }
    r = r (w > 1 ? "; " : "") R[w] " " campo(2) }
  return r }
function lr(core, i1,   j, q, r, d, i) {
  for (j = 1; j <= 2; j++) { apri()
    for (i = i1; i <= i1 + 2; i++) vedi(m_(pA(i, TL[j], 3.32)))
    r = "A " campo(2)
    for (q = 40; q <= 100; q += 20) {
      apri(); for (i = i1; i <= i1 + 2; i++) vedi(m_(pB(i, TL[j], 3.32, q / 100))); r = r "; B q " q " " campo(2)
      for (d = 0; d <= 40; d += 20) { apri(); for (i = i1; i <= i1 + 2; i++) vedi(m_(pC(i, TL[j], 3.32, q / 100, d / 100))); r = r "; C d " d " q " q " " campo(2) } }
    print core " core, " N[j] ": " r } }
function oggi(   k, s, p, r, q, i, nome, d, x) {
  print "4b. lr10, 320 core, pesante, se A2 non toglie niente ma VCPL resta quello di A2 (scambio della matrice di oggi)"
  split("macchina di oggi|16 parole per passo invece di 8 (metà dei cicli)|ogni valore raccolto una volta sola|tutte e due", nome, "|")
  for (k = 1; k <= 4; k++) { s = 3.32 * (k < 3 ? 3167 : 940 + 319) / (k % 2 ? 1 : 2); p = 598 * 3.32 / (k % 2 ? 1 : 2); x = 22.25 + (s + 17) / F
    apri(); for (i = 1; i <= 3; i++) vedi(m_(strada_a(VB[i], F, 22.25, s))); r = "A " campo(2)
    for (q = 20; q <= 60; q += 20) { apri(); for (i = 1; i <= 3; i++) vedi(m_(strada_b(VB[i], F, 22.25, s, p, q / 100))); r = r "; B q " q " " campo(2) }
    for (d = 0; d <= 20; d += 20) for (q = 40; q <= 60; q += 20) { apri(); for (i = 1; i <= 3; i++) vedi(m_(strada_c(VQ[i], F, x, q / 100, d / 100))); r = r "; C d " d " q " q " " campo(2) }
    apri(); for (i = 1; i <= 3; i++) vedi(m_(strada_c(VQ[i], F, x, 0, 0, 2)))
    print nome[k] ": " r "; C con V = 2 " campo(2) } }
function erre(q, d, g, cat, car,   i, m) { CAT = cat; m = 1e9
  for (i = 1; i <= 6; i++) m = min(m, pB(i, 11.25, 3.32, q / 100) / pC(i, 11.25, 3.32, q / 100, d / 100, 1 + g / 100, car))
  CAT = 58; return m }
function regola_(   g, q, d, i, r, cala, uguale) {
  print "4c. La regola: R = C/B su lr10, 266 e 320 core, pesante, A2 toglie, il più basso fra i sei programmi"
  cala = 0; uguale = 9
  for (g = 0; g <= 10; g += 5) { r = ""
    for (q = 40; q <= 100; q += 20) for (d = 0; d <= 40; d += 20) { r = r (r ? "; " : "") sprintf("q %d d %d %.2f", q, d, erre(q, d, g, 58, 0))
      cala = max(cala, erre(q, d, g, 58, 0) - erre(q, d, g, 78, 0)); if (d && !g) uguale = min(uguale, erre(q, d, g, 78, 0)) }
    print "+" g " %: " r }
  r = ""; for (q = 40; q <= 100; q += 20) for (d = 0; d <= 20; d += 20) r = r (r ? "; " : "") sprintf("q %d d %d %.2f", q, d, erre(q, d, 0, 58, 1))
  print "+0 %, compilato con l'X prudente del caricatore: " r
  apri(); for (i = 1; i <= 6; i++) vedi(pA(i, 11.25, 3.32) / maxC(i, 11.25, 3.32)); print "C/A al massimo, stesso caso: " campo(2)
  printf "con il tratto lungo della catena (1078 cicli) R scende al massimo di %.2f; a +0 %% e d almeno 20 %% il più basso è %.2f\n", cala, uguale
  apri(); for (i = 1; i <= 6; i++) vedi(m_(pC(i, 11.25, 3.32, 0, 0, 1, 0, 2))); r = campo(2)
  apri(); for (i = 1; i <= 6; i++) vedi(m_(pB(i, 11.25, 3.32, .2)))
  print "C con V = 2, stesso caso, margine: " r "; B se manda tutto entro il 20 % del calcolo: " campo(2) }
BEGIN {
  CAT = 58; SL = 1699; T[1] = 3.56; T[2] = 7.51; TL[1] = 5.99; TL[2] = 11.25; N[1] = "leggero"; N[2] = "pesante"; F = 250
  if (misure != "") { n = split(misure, u, " "); if (n != 9 && n != 11 && n != 12) { print "servono 9, 11 o 12 numeri"; exit 1 }
    if (n == 9) u[10] = u[11] = SL
    if (n == 12 && (u[10] != 0 || u[11] != 0)) { print "con il trasporto le crescite sono 0 e 0"; exit 1 }
    if (n < 12) u[12] = 11.25          # il dodicesimo: trasporto di lr10 vero, e allora i passi non si moltiplicano
    split("50 50 1000 1 100 100 1000 -100 100 0 0 1", bassi, " "); split("500 500 20000 100 20000 10000 20000 100 20000 5000 5000 100", alti, " ")
    for (i = 1; i <= 12; i++) { if (u[i] !~ /^-?[0-9]+([.][0-9]+)?$/) { print "non è un numero: " u[i]; exit 1 }
      if (u[i] + 0 < bassi[i] + 0 || u[i] + 0 > alti[i] + 0) { print "fuori intervallo: " u[i]; exit 1 } }
    xx = u[12] + (u[9] + u[11] + 17) / u[1]
    pb = strada_b(u[3], u[2], u[12], u[5] + u[10], u[6] * (n == 12 ? 1 : 2.85), u[4] / 100); pc = strada_c(u[7], u[1], xx, u[8] / 100, 0); r = pb / pc + 1e-9
    mb = m_(pb) + 1e-9; mc = m_(pc) + 1e-9; m2 = m_(strada_c(u[7], u[1], xx, 0, 0, 2)) + 1e-9
    printf "lr10, pesante: R %s; margine: B %s, v4 %s, v4 con due cicli in volo %s. Scelta: ", tronca(r), tronca(mb), tronca(mc), tronca(m2)
    if (r < .95 && mb >= 1) print "B"
    if (r < .95 && mb < 1) print "decide Mirco: R dice B, ma B non arriva all'obiettivo" (m2 >= 1 ? "; la v4 con due cicli in volo sì (14 giorni in più)" : "")
    if (r >= .95 && mc >= 1) print "v4"
    if (r >= .95 && mc < 1 && m2 < 1) print "decide Mirco: R dice v4, ma non arriva all'obiettivo" (mb >= 1 ? "; B sì" : "")
    if (r >= .95 && mc < 1 && m2 >= 1 && mb >= 1) print "decide Mirco: B arriva all'obiettivo, la v4 solo con due cicli in volo (14 giorni in più)"
    if (r >= .95 && mc < 1 && m2 >= 1 && mb < 1) print "v4, con due cicli in volo (14 giorni in più)"
    exit }
  while ((getline riga < "dati.txt") > 0) if (riga !~ /^#/) { split(riga, u, " "); i = u[1] == 96 ? ++n96 : 3 + ++n80
    VB[i] = u[3]; PB[i] = u[4]; VQ[i] = u[10]; for (q = 1; q <= 5; q++) { SB[i, q * 20] = u[4 + q]; SQ[i, q * 20] = u[10 + q]; KQ[i, q * 20] = u[15 + q] } }
  if (n96 != 3 || n80 != 3) { print "dati.txt: servono tre programmi a 96 core e tre a 80"; exit 1 }
  split("B/A|C/A|C/B|C/B d 20|C/B d 40|C/B X caricatore|C/B +10|C/B d 20 +10|C/B X caricatore +10", R, "|")
  print "1. X (cicli) e punto del calcolo entro cui deve partire l'ultimo valore perché la v4 nasconda tutto, con d = 0 (scambio di quando partono entro il 40 %, il più lungo)"
  for (j = 1; j <= 2; j++) for (w = 1; w <= 2; w++) { r = ""
    for (i = 1; i <= 3; i++) { x = T[j] + (w == 1 ? SQ[i, 40] + 17 : KQ[i, 40]) / F; r = r sprintf("%sVCPL %d: %.0f, %.0f %%", i > 1 ? "; " : "", VQ[i], x * F + 1e-6, 100 - 100 * (x * F + 14) / VQ[i]) }
    print N[j] ", X " (w == 1 ? "misurato" : "del caricatore") ": " r }
  print "2. Rocket 64 core, 250 MHz: kHz"
  for (j = 1; j <= 2; j++) for (i = 1; i <= 3; i++)
    printf "%s, VCPL %d e %d: A %.1f; B al massimo %.1f; C al massimo %.1f\n", N[j], VB[i], VQ[i], 1000 / pA(i, T[j], 1), 1000 / maxB(i, T[j], 1), 1000 / maxC(i, T[j], 1)
  apri(); for (i = 1; i <= 3; i++) for (j = 1; j <= 2; j++) vedi(pA(i, T[j], 1) / maxC(i, T[j], 1)); print "C/A al massimo: " campo(2)
  apri(); Y[1] = 1.05; Y[2] = 1.61
  for (i = 1; i <= 3; i++) for (j = 1; j <= 2; j++) vedi((pA(i, T[j], 1) - Y[j]) * F / VQ[i])
  printf "C/A al massimo, senza contare due volte le righe (%.0f-%.0f cicli): %s\n", Y[1] * F, Y[2] * F, campo(2)
  apri(); m = 0
  for (i = 1; i <= 3; i++) for (j = 1; j <= 2; j++) { vedi(2 * VQ[i] / F / pA(i, T[j], 1)); m = max(m, 1 + (T[j] * F + SQ[i, 40] + 17) / VQ[i]) }
  printf "un Vcycle alla volta con V = 2, contro A: tempo %s volte; una fermata calcolata tardi: fino a %.1f volte\n", campo(2), m
  print "3. Rocket 64 core, 250 MHz: rapporti di velocità"
  for (q = 40; q <= 100; q += 20) print "q " q " %: " rapporti(q / 100)
  print "4. lr10, margine sull'obiettivo di 27,81 kHz (sopra 1 ci arriva), 250 MHz, A2 toglie"
  lr(320, 1); lr(266, 4); oggi(); regola_()
  print "5. Clock della v4, in % di quello del core di oggi (250 MHz), che dà R = 0.95"
  for (g = 0; g <= 10; g += 5) { r = ""
    for (q = 40; q <= 100; q += 20) for (d = 0; d <= 20; d += 20) { m = 0
      for (i = 1; i <= 6; i++) m = max(m, pareggio(i, pB(i, 11.25, 3.32, q / 100) / .95, 11.25, 3.32, q / 100, d / 100, 1, 1 + g / 100))
      r = r (r ? "; " : "") sprintf("q %d d %d %.0f %%", q, d, 100 * m / F) }
    print "+" g " %: " r }
  print "5b. Clock minimo (MHz) per arrivare all'obiettivo su lr10, 266 e 320 core, pesante, A2 toglie"
  for (q = 40; q <= 100; q += 20) { r = ""
    for (w = 0; w <= 2; w++) { apri()
      for (i = 1; i <= 6; i++) vedi(w ? pareggio(i, 1000 / 27.81, 11.25, 3.32, q / 100, w == 2 ? .2 : 0, 1, 1) : minimo_b(i, 1000 / 27.81, 11.25, 3.32, q / 100))
      r = r (w ? "; " : "") (w == 2 ? "C d 20" : w ? "C d 0" : "B") " " campo(0) }
    print "q " q ": " r }
  apri(); for (i = 1; i <= 6; i++) vedi(pareggio(i, 1000 / 27.81, 11.25, 3.32, 0, 0, 2, 1))
  print "C con V = 2: " campo(0)
  print "6. BRAM36 di un core per FPGA grandi, memoria dati nelle URAM (N4-MEMORIA.md: 4 per core), su 2016"
  split("266 320", C, " ")
  for (k = 1; k <= 2; k++) printf "%d core: oggi con il buffer XSEND nelle BRAM %d; B, buffer da 512 e tabelle dello scambio %d; v4 %d\n", C[k], C[k] * (4 + 4), C[k] * 4.5 + 88, 88 + C[k] * (4 + .5 + .5)
  printf "LUT in più con il banco della rete da 512 registri invece di 256 (n4-memoria/BANCO-DIVISO.md: 1.076 per core invece di 540): 266 core %d; 320 core %d\n", 266 * 1076 - 266 * 540, 320 * 1076 - 320 * 540
  print "7. Giorni da senior che mancano per 8 FPGA (STIMATI) e soldi delle sintesi"
  n = split("misura di q, d, VCPL e scambio:0:1.5:1.5;scambio fra FPGA nella CL (PCIM):5:5:5;scambio veloce nel core di oggi:5:5:0;attacco del core alla shell:0:0:2;compilatore per 8 FPGA:3:6:10;programma host:11.5:11.5:14.5;comandi AWS:0.5:0.5:1;programma e memoria nelle URAM, per lr10:1:1:1", W, ";")
  for (k = 1; k <= n; k++) { split(W[k], w_, ":"); printf "%s: A %g, B %g, C %g\n", w_[1], w_[2], w_[3], w_[4]; ta += w_[2]; tb += w_[3]; tc += w_[4] }
  printf "totale: A %g, B %g, C %g\n", ta, tb, tc
  for (h = 6; h <= 16; h += 5) { e = 0.8064 * 1.22 / 1.0855 * h
    printf "una sintesi da %d h: %.2f euro; 30: %.0f euro; 20 della fase 4: %.0f euro\n", h, e, 30 * e, 20 * e }
}
