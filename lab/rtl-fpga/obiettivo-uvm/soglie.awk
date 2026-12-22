# Secondo modo di soglie.py: S minima e durata per bisezione sul costo, R per bisezione sulla velocita'.
# uso: awk -f soglie.awk dati.txt
{ sub(/#.*/, "") } NF { d[$1] = $2 }
function smin(p, w,   lo, hi, m, i) {
  lo = 0; hi = 1000
  for (i = 0; i < 200; i++) { m = (lo + hi) / 2
    if (m * d["CPU"] + m * w * d["ING"] < d["F2"] + p + w * d["ING"]) lo = m; else hi = m }
  return lo }
function ore(s, cn,   lo, hi, m, i, a, noi, ver) {      # m = ore di corsa in Verilator
  a = d["W"] * d["ING"]; lo = 0; hi = 1e6
  for (i = 0; i < 200; i++) { m = (lo + hi) / 2
    noi = cn / 3600 * (d["CPU"] + a) + m / s * (d["F2"] + d["PREZZO"] + a)
    ver = (d["CV"] / 3600 + m) * (d["CPU"] + a)
    if (noi > ver) lo = m; else hi = m }
  return lo }
function lav(da, a,   g, x, y, s) {                    # ore di lavoro fra da e a, giorno per giorno
  s = 0
  for (g = int(da / 24); g * 24 < a; g++) if (g % 7 < 5) {
    x = g * 24 + 9; if (da > x) x = da
    y = g * 24 + 17; if (a < y) y = a
    if (y > x) s += y - x }
  return s }
function spesa(l, comp, corsa, tar) { return comp / 3600 * d["CPU"] + corsa * tar + d["W"] * d["ING"] * lav(l, l + comp / 3600 + corsa) }
function fascia(h, cn, f, sv,   x, a, b, m) {          # prima e ultima durata che conviene a velocita' sv
  a = 0
  for (x = 1; x <= 1680; x++) { m = x / 10
    if (spesa(h, f * d["CV"], m, d["CPU"]) > spesa(h, f * cn, m / sv, d["F2"] + d["PREZZO"])) { if (!a) a = x; b = x } }
  return a ? sprintf("%.1f-%.1f", a / 10, b / 10) : "nessuna" }
function vant(solo9, m, s, p, cn, f,   g, h, z, n) {
  if (solo9) return spesa(9, f * d["CV"], m, d["CPU"]) - spesa(9, f * cn, m / s, d["F2"] + p)
  for (g = 0; g < 5; g++) for (h = 9; h < 17; h++) { n++; z += spesa(g * 24 + h, f * d["CV"], m, d["CPU"]) - spesa(g * 24 + h, f * cn, m / s, d["F2"] + p) }
  return z / n }
function pmed(m, s, cn,   lo, hi, x, i) {               # prezzo massimo per bisezione
  lo = -1000; hi = 1000
  for (i = 0; i < 100; i++) { x = (lo + hi) / 2; if (vant(0, m, s, x, cn, 1) > 0) lo = x; else hi = x }
  return lo }
function scal(solo9, m, cn, f,   lo, hi, x, i) {        # S minima al prezzo medio per bisezione
  lo = 1; hi = 99
  for (i = 0; i < 100; i++) { x = (lo + hi) / 2; if (vant(solo9, m, x, d["PREZZO"], cn, f) < 0) lo = x; else hi = x }
  return hi }
function kmin(s, v,   lo, hi, m, i) {                   # b = 0,5; con R infinito il risultato non dipende da b
  lo = 0.1; hi = 1000
  for (i = 0; i < 200; i++) { m = (lo + hi) / 2; if (vel("b", 0.5, 1e15, m, v * 0.5 / d["TVER"]) < s) lo = m; else hi = m }
  return lo }
function vel(caso, b, r, k, v) { return ((caso == "a") ? 1 : b / r + 1 - b) / (b / r + (1 - b) / k + v) }
function kr4(s, b, v,   lo, hi, m, i) {                 # motore minimo con R = 4 per bisezione
  if (vel("b", b, 4, 1e12, v) < s) return "impossibile"
  lo = 0.1; hi = 1000
  for (i = 0; i < 200; i++) { m = (lo + hi) / 2; if (vel("b", b, 4, m, v) < s) lo = m; else hi = m }
  return sprintf("%.2f", lo) }
function pari(s, cn, f,   lo, hi, m, i) {               # durata a cui i due tempi totali sono uguali, per bisezione
  lo = 0; hi = 1e4
  for (i = 0; i < 100; i++) { m = (lo + hi) / 2; if (cn * f / 3600 + m / s > d["CV"] * f / 3600 + m) lo = m; else hi = m }
  return lo }
function cerca(caso, s, b, k, v,   lo, hi, m, i) {
  if (vel(caso, b, 1, k, v) >= s) return "gia oggi"
  if (vel(caso, b, 1e12, k, v) < s) return "impossibile"
  lo = 1; hi = 1e12
  for (i = 0; i < 300; i++) { m = (lo + hi) / 2; if (vel(caso, b, m, k, v) < s) lo = m; else hi = m }
  return sprintf("%.2f", lo) }
function quota(s, k,   lo, hi, m, i) {                  # b minima con pacchetti perfetti, banco di oggi in Verilator
  lo = 0; hi = 0.999999
  for (i = 0; i < 200; i++) { m = (lo + hi) / 2; if (vel("a", m, 1e15, k, 0) < s) lo = m; else hi = m }
  return lo }
END {
  n[1] = "macchine e attesa, prezzo 0"; s[1] = smin(0, d["W"])
  n[2] = "macchine, attesa e prezzo medio"; s[2] = smin(d["PREZZO"], d["W"])
  n[3] = "solo macchine, prezzo 0"; s[3] = smin(0, 0)
  n[4] = "solo macchine, prezzo medio"; s[4] = smin(d["PREZZO"], 0)
  for (i = 1; i <= 4; i++) printf "S minima, %s: %.3f\n", n[i], s[i]
  nn[1] = "64 core, 1 corsa"; f1[1] = 1; f2[1] = 1
  nn[2] = "lr10, 1 corsa"; f1[2] = d["FL1"]; f2[2] = d["FL2"]
  nn[3] = "lr10, 3 corse"; f1[3] = d["FL1"] / 3; f2[3] = d["FL2"] / 3
  for (x = 4; x <= 8; x += 4) for (i = 1; i <= 3; i++)
    printf "test di %d ore, %s per compilazione, prezzo medio: S minima lancio alle 9 %.1f-%.1f, media dei lanci %.1f-%.1f\n", x, nn[i], scal(1, x, d["CN1"], f1[i]), scal(1, x, d["CN2"], f2[i]), scal(0, x, d["CN1"], f1[i]), scal(0, x, d["CN2"], f2[i])
  printf "compilazione di lr10: %.1f-%.1f ore\n", d["CN1"] * d["FL1"] / 3600, d["CN2"] * d["FL2"] / 3600
  c[1] = d["CN1"]; c[2] = d["CN2"]; e[1] = 2.54; e[2] = 3
  for (i = 1; i <= 2; i++) for (j = 1; j <= 2; j++) { pr = -1; ul = -1; bu = 0
    for (x = 1; x <= 1680; x++) if (vant(1, x / 10, e[i], d["PREZZO"], c[j], 1) > 0) { if (pr < 0) pr = x; else if (x - ul > 1) bu++; ul = x }
    printf "lancio lunedi alle 9, S %.2f, compilazione %.0f s, prezzo medio: conviene da %.1f a %.1f ore di Verilator, interruzioni %d\n", e[i], c[j], pr / 10, ul / 10, bu }
  for (x = 9; x <= 11; x += 2) for (i = 1; i <= 3; i++) printf "S 2.54, lancio lunedi alle %d, %s per compilazione: conviene per ore di Verilator %s / %s\n", x, nn[i], fascia(x, d["CN1"], f1[i], 2.54), fascia(x, d["CN2"], f2[i], 2.54)
  nd = split("4 8 16.5 24 53 86.5 151", o, " ")
  for (i = 1; i <= nd; i++) printf "test di %.1f ore, media dei lanci, prezzo medio: S minima %.1f-%.1f\ntest di %.1f ore, media dei lanci, compilazione %.0f s: prezzo massimo a S 2.06 / 2.54 / 3.00: %.1f / %.1f / %.1f $/h\n", o[i], scal(0, o[i], d["CN1"], 1), scal(0, o[i], d["CN2"], 1), o[i], d["CN1"], pmed(o[i], 2.06, d["CN1"]), pmed(o[i], 2.54, d["CN1"]), pmed(o[i], 3, d["CN1"])
  for (x = 2.5; x <= 3; x += 0.5) printf "durata minima del test a S %.1f, compilazione compresa: %.1f-%.1f ore di Verilator\n", x, ore(x, d["CN1"]), ore(x, d["CN2"])
  printf "quota del banco sopra cui S %.3f si puo raggiungere contro il banco di oggi, k 3: %.3f\n", s[3], quota(s[3], d["K"])
  kk[1] = d["K"]; vv[1] = 0; vv[2] = d["RT"] / d["NT"]; vv[3] = d["RT"]
  split("0.2 0.5 0.9", q, " ")
  for (z = 1; z <= 1; z++) for (j = 1; j <= 3; j++) { b = q[j]; k = kk[z]
    printf "k %.2f, banco %.0f%%: a segnali S %.2f, tetto con motore infinito %.2f\n", k, b * 100, vel("a", b, 1, k, 0), vel("a", b, 1, 1e12, 0)
    for (y = 1; y <= 3; y++) for (i = 2; i <= 3; i++) { u = vv[y] * (1 - b) / d["TVER"]
      printf "  viaggio %.1f us per ciclo, S %.3f: R contro il banco di oggi %s; contro gli stessi pacchetti %s\n", vv[y], s[i], cerca("a", s[i], b, k, u), cerca("b", s[i], b, k, u) } }
  for (y = 1; y <= 3; y++) printf "viaggio %.1f us per ciclo: motore minimo per S %.3f contro gli stessi pacchetti %.3f\n", vv[y], s[2], kmin(s[2], vv[y])
  for (y = 1; y <= 3; y++) printf "viaggio %.1f us per ciclo: motore minimo per S %.3f contro gli stessi pacchetti %.3f\n", vv[y], 2.45, kmin(2.45, vv[y])
  s[2] = 2.45; q[3] = 0.6
  kk[1] = 2.6; kk[2] = 3
  for (z = 1; z <= 2; z++) for (j = 1; j <= 3; j++) { b = q[j]; k = kk[z]; h = ""; g2 = ""
    for (y = 1; y <= 3; y++) { u = vv[y] * (1 - b) / d["TVER"]; h = h (y > 1 ? " / " : "") sprintf("%.2f", vel("b", b, 4, k, u)); g2 = g2 (y > 1 ? " / " : "") cerca("b", s[2], b, k, u) }
    printf "k %.1f, banco %.0f%%, viaggio 0 / %.1f / %.1f: S a R 4 contro gli stessi pacchetti %s; R per S %.3f %s\n", k, b * 100, vv[2], vv[3], h, s[2], g2 }
  for (j = 1; j <= 2; j++) { b = q[j]
    printf "banco %.0f%%, viaggio 0 / %.1f us: motore minimo per S 2.450 con R 4 contro gli stessi pacchetti %s / %s\n", b * 100, vv[2], kr4(2.45, b, 0), kr4(2.45, b, vv[2] * (1 - b) / d["TVER"]) }
  y = split("2.54 2.06", e2, " ")
  for (i = 1; i <= y; i++) printf "lr10, 1 corsa, S %.2f: compilazione compresa siamo in pari nel tempo a %.1f / %.1f ore di Verilator\n", e2[i], pari(e2[i], d["CN1"], d["FL1"]), pari(e2[i], d["CN2"], d["FL2"])
  x = 8 * 3600 * d["V64"] * 1000                         # cicli del test
  printf "simulatore a pagamento a 1 core sul test da 8 ore di lr10, q1 %.2f / %.2f / %.2f: %.1f / %.1f / %.1f ore, solo chip\n", d["Q1C"], d["Q1A"], d["Q1B"], x / (d["V1"] * 1000 * d["Q1C"]) / 3600, x / (d["V1"] * 1000 * d["Q1A"]) / 3600, x / (d["V1"] * 1000 * d["Q1B"]) / 3600
  printf "S 2.68, lancio lunedi alle 9, lr10, 1 corsa, compilazione %.0f s: conviene per ore di Verilator %s\n", d["CN1"] * d["FL1"], fascia(9, d["CN1"], d["FL1"], 2.68)
  printf "S 2.68, lancio lunedi alle 9, lr10, 1 corsa, compilazione %.0f s: conviene per ore di Verilator %s\n", d["CN2"] * d["FL2"], fascia(9, d["CN2"], d["FL2"], 2.68)
  for (x = 4; x <= 8; x += 4) printf "test di %d ore, media dei lanci, compilazione %.0f s: prezzo massimo a S 2.54 / 3.00: %.1f / %.1f $/h\n", x, d["CN2"], pmed(x, 2.54, d["CN2"]), pmed(x, 3, d["CN2"])
  mi = 1e9; ma = -1e9
  for (x = 24; x <= 151; x += 0.5) for (j = 1; j <= 2; j++) { y = scal(0, x, c[j], 1); if (y < mi) mi = y; if (y > ma) ma = y }
  printf "test da 24 a 151 ore, ogni mezz ora, media dei lanci, prezzo medio: S minima %.1f-%.1f\n", mi, ma
  for (j = 1; j <= 2; j++) { mi = 1e9; ma = -1e9
    for (x = 24; x <= 151; x += 0.5) { y = pmed(x, e[j], d["CN1"]); if (y < mi) mi = y; if (y > ma) ma = y }
    printf "test da 24 a 151 ore, ogni mezz ora, media dei lanci, compilazione %.0f s: prezzo massimo a S %.2f da %.1f a %.1f $/h\n", d["CN1"], e[j], mi, ma } }
