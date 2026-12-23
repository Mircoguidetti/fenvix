# Secondo modo di lr10_vero.py, scritto da capo: eventi in microsecondi, e i dati riletti dai file degli altri lavori. Il clock minimo si trova con
# la formula, non per tentativi. Uso, da questa cartella: awk -f lr10_vero.awk
function max(x, y) { return x > y ? x : y }
function min(x, y) { return x < y ? x : y }
function campo(n,   i, l, h) { l = 1e9; h = -1e9; for (i = 1; i <= K; i++) { l = min(l, W[i]); h = max(h, W[i]) } return sprintf("%." n "f-%." n "f", l, h) }
function ta(v, f, t) { return (v + 4 + dentro) / f + t }
function tb(v, f, t, q,   fermo, ultimo) { fermo = (v + passi + 28 + 4) / f; ultimo = (max(q * v, fila) + 14 + dentro + 4) / f + t; return min(ta(v, f, t), max(fermo, ultimo)) }
function tc(v, f, t, q, d) { v *= allunga; return max(v / f, (max((q - d) * v, fila + 14) + 14 + dentro) / f + t) }
# clock minimo: ogni termine è cicli / (tempo - trasporto)
function ca(v) { return (v + 4 + dentro) / (T3 - tx[2]) }
function cb(v, q) { return min(ca(v), max((v + passi + 32) / T3, (max(q * v, fila) + 18 + dentro) / (T3 - tx[2]))) }
function cc(v, q, d) { v *= allunga; return max(v / T3, (max((q - d) * v, fila + 14) + 14 + dentro) / (T3 - tx[2])) }
function riga(t, q,   s, i, r) { r = ""
  for (s = 1; s <= 4; s++) { for (i = 1; i <= 2; i++) W[i] = 1e6 / 9270 / (s == 1 ? ta(vc[i], 250, t) : s == 2 ? tb(vc[i], 250, t, q) : tc(vc[i], 250, t, q, s == 3 ? 0 : .2)); K = 2
    r = r (s > 1 ? "; " : "") N[s] " " campo(1) } return r }
BEGIN {
  dentro = passi = 0
  while ((getline r < "lr10_scambio.txt") > 0) { if (match(r, /senza trasporto [0-9]+/)) dentro = max(dentro, substr(r, RSTART + 16, RLENGTH - 16) + 0); if (match(r, /di consegna [0-9]+/)) passi = max(passi, substr(r, RSTART + 12, RLENGTH - 12) + 0) }
  R = "../../../../lab/rtl-fpga/lr10-fnxir/risultati/"
  split("compila-10x10-senza-morti-k266.txt compila-10x10-senza-morti-s2-k266.txt", f, " ")
  for (i = 1; i <= 2; i++) while ((getline r < (R f[i])) > 0) { split(r, u, " "); if (u[1] == "vcpl") vc[i] = u[2] }
  while ((getline r < (R "otto-senza-morti-k266-coppie.txt")) > 0) { split(r, u, " "); if (u[1] == "TX_NS") { tx[1] = sprintf("%.2f", u[2] / 1000); tx[2] = sprintf("%.2f", u[3] / 1000) } }
  # il programma della v4 contro quello di B, dai sei casi di dati.txt
  while ((getline r < "dati.txt") > 0) if (r !~ /^#/) { split(r, u, " "); allunga = max(allunga, u[10] / u[3]); if (u[1] == 96) pas[++np] = u[4] }
  allunga = sprintf("%.3f", allunga); fila = 99 * 14; T3 = 1e6 / (3 * 9270); split("A|B|v4 d 0|v4 d 20", N, "|"); split("leggero pesante", M, " ")
  print "1. lr10 vero, 266 core per FPGA, 250 MHz: quante volte il miglior Verilator"
  for (j = 1; j <= 2; j++) for (q = 40; q <= 100; q += 20) print M[j] ", q " q " %: " riga(tx[j], q / 100)
  for (d = 0; d <= 40; d += 20) { K = 0
    for (i = 1; i <= 2; i++) for (j = 1; j <= 2; j++) for (q = 40; q <= 100; q += 20) W[++K] = tb(vc[i], 250, tx[j], q / 100) / tc(vc[i], 250, tx[j], q / 100, d / 100)
    pari = pari (d ? "; " : "") "d " d " % " campo(2) }
  print "   v4 contro B a pari clock: " pari
  print "2. Clock che serve per arrivare a 3 volte, caso pesante, divisione peggiore (MHz)"
  for (q = 40; q <= 100; q += 20) printf "q %d %%: A %.0f; B %.0f; v4 d 0 %.0f; v4 d 20 %.0f\n", q, max(ca(vc[1]), ca(vc[2])), max(cb(vc[1], q / 100), cb(vc[2], q / 100)), max(cc(vc[1], q / 100, 0), cc(vc[2], q / 100, 0)), max(cc(vc[1], q / 100, .2), cc(vc[2], q / 100, .2))
  salva = allunga; allunga = 1.07; printf "q 100 %%, v4 d 0, programma più lungo del 7 %%: %.0f\n", max(cc(vc[1], 1, 0), cc(vc[2], 1, 0)); allunga = salva
  print "3. Rocket a 64 core: cicli per ogni ciclo del chip (a0, a1, a2) e quante volte va più veloce la v4 a pari clock"
  # i numeri di quota-scambio, dalla sua carta: la colonna "Con il rimedio" di §1 e la tabella di §4
  Q = "../../quota-scambio/RISULTATI.md"
  while ((getline r < Q) > 0) { gsub(/[*.]/, "", r); split(r, u, "|"); for (i = 1; i <= 8; i++) gsub(/^ +| +$/, "", u[i])
    if (u[2] ~ /^a[012]$/ && r ~ /×/ && u[8] ~ /×/) { x = u[3] ~ /^lento/ ? 1 : 2; if (!((x, u[2]) in v4)) v4[x, u[2]] = u[7] + 0 }
    if (u[2] ~ /^X = (2666|1700)$/) { x = u[2] ~ /2666/ ? 1 : 2; for (i = 0; i <= 2; i++) b[x, "a" i] = u[3 + i] + 0 }
    if (match(r, /senza: [0-9]+ \/ [0-9]+ \/ [0-9]+/)) split(substr(r, RSTART + 7, RLENGTH - 7), calc, " / ") }
  # B, FPGA per FPGA: ognuna riparte quando ha consegnato, da ferma, e non prima che siano arrivati i suoi valori (il periodo del calendario)
  for (i = 0; i <= 2; i++) { F = "../../../../lab/rtl-fpga/quota-scambio/risultati/core-di-oggi-a" i ".txt"
    while ((getline r < F) > 0) if (r ~ /^X /) { x = r ~ /^X 2666/ ? 1 : 2; split(r, u, /calcolo per FPGA \[|\]; registri/); n = split(u[2], g8, ", ")
      split(r, u, " "); giro[x, i] = u[4] + 4; for (j = 1; j <= n; j++) giro[x, i] = max(giro[x, i], g8[j] + pas[i + 1] + 32); if (u[4] != b[x, "a" i]) print "la carta di quota-scambio e la sua uscita non dicono lo stesso" } }
  split("lento veloce", M, " "); X[1] = 2666; X[2] = 1700; K = 3
  for (x = 1; x <= 2; x++) { sa = sb = sc = ""
    for (i = 0; i <= 2; i++) { A = calc[i + 1] + 4 + X[x]; B = giro[x, i]; C = v4[x, "a" i]; sa = sa " " A; sb = sb " " B; sc = sc " " C; W[i + 1] = A / C; G[i + 1] = B / C }
    g = campo(2); for (i = 1; i <= 3; i++) W[i] = G[i]
    print M[x] ": A" sa "; B" sb "; v4" sc "; v4 contro A " g "; v4 contro B " campo(2) }
  print "4. Gli altri numeri della carta su lr10, 266 core"
  h[1] = 1e9
  for (i = 1; i <= 2; i++) { F = R (i == 1 ? "otto-senza-morti-k266-coppie.txt" : "otto-senza-morti-s2-k266-coppie.txt"); close(F)
    while ((getline r < F) > 0) if (r ~ /BAR4/ && match(r, /fra [0-9.]+ e [0-9.]+/)) { split(substr(r, RSTART, RLENGTH), u, " ")
      if (r !~ /barriera/) { h[1] = min(h[1], u[2]); h[2] = max(h[2], u[4]) } else { W[++nb] = 3 * T3 / ta(vc[i], 250, u[2]); W[++nb] = 3 * T3 / ta(vc[i], 250, u[4]) } } }
  K = nb; barriera = campo(1)
  for (i = 0; i < 4; i++) W[i + 1] = 3 * T3 / ta(vc[1 + i % 2], 250, h[1 + int(i / 2)]); K = 4
  s = "scambio fatto dall'host, 250 MHz: A " campo(1) "; ultimo invio che basta per 3 volte (%):"
  # a rovescio: quanti cicli restano prima dell'ultimo invio, se il giro deve durare T3
  g = T3 * 250 - h[2] * 250 - dentro - 14; w = max(vc[1], vc[2])
  s = s sprintf(" B %d; v4 d 0 %d; v4 d 20 %d", (g - 4) / w * 100, g / (w * allunga) * 100, g / (w * allunga) * 100 + 20); print s
  print "host con la barriera attiva: A " barriera
  for (z = 0; z <= 1; z++) { allunga = z ? 1.07 : salva; p1 = p2 = 9
    for (i = 1; i <= 2; i++) for (j = 1; j <= 2; j++) for (q = 20; q <= 100; q++) { B = tb(vc[i], 250, tx[j], q / 100); p1 = min(p1, B / tc(vc[i], 250, tx[j], q / 100, 0)); p2 = min(p2, B / tc(vc[i], 237.5, tx[j], q / 100, 0)) }
    printf "v4 contro B nel caso peggiore, programma x %s: a pari clock %.2f, con il 95 %% del clock %.2f\n", allunga, p1, p2 }
  allunga = salva; s = ""
  for (d = 20; d <= 40; d += 20) { p1 = 0; for (i = 1; i <= 2; i++) for (j = 1; j <= 2; j++) for (q = 20; q <= 100; q++) p1 = max(p1, tb(vc[i], 250, tx[j], q / 100) / tc(vc[i], 250, tx[j], q / 100, d / 100)); s = s (s ? "; " : "") "d " d " % " sprintf("%.2f", p1) }
  print "v4 contro B nel caso migliore: " s
  K = 2; fila = 1850; for (i = 1; i <= 2; i++) W[i] = 3 * T3 / tb(vc[i], 250, tx[2], .4); s = campo(1); for (i = 1; i <= 2; i++) W[i] = 3 * T3 / tc(vc[i], 250, tx[2], .4, 0)
  print "fila di 1.850 cicli, pesante, q 40 %: B " s "; v4 " campo(1)
}
