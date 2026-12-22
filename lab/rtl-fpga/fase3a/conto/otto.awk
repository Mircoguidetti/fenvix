# Secondo modo di otto.py (scritto da capo, stessi ingressi): t_x con 8 FPGA dal viaggio misurato su 1 FPGA.
# Uso: awk [-v dati=...] [-v matrice=USCITA_DI_a2/misura.py] -f conto/otto.awk risultati/taratura.txt righe.txt
# Con -v matrice=: byte dalla matrice 8 x 8 di quella compilazione (blocchi da 64 B per coppia; scrittore = la riga
# più pesante, lettore alto = la colonna più pesante, lettore basso = la media delle 8 colonne) e margini con i suoi
# due VCPL (con e senza spostamento), al posto dei numeri della fase 2; con -v vcpl_da=ALTRO i VCPL di un'altra uscita. Scritto da capo, non copiato da otto.py.
# Conto in ns. Byte per ciclo dalla fase 2 (RIPORTATO): scrittore 7 x 5120 B; lettore fra 34865 x 2 / 8 B e 7 x 5120 B.
# k 1,0-1,5 e altro socket 0-404 ns (2 x 202 ns, Milan): STIMATO. Stampa le righe dei t_x e, con -v dati=, i margini, per il confronto.
# Si usano solo le chiamate di misura finite con errori=0: le righe di una chiamata si tengono da parte e si passano
# al conto solo alla sua FNX|FINE_MISURA|errori=0 (se due chiamate buone danno la stessa misura, vale l'ultima).
FNR == NR && NF == 3 && $1 == "1" { b1 = $3; next }
FNR == NR { next }
{
  i = index($0, "FNX|"); if (i == 0) next
  riga = substr($0, i); sub(/\r?$/, "", riga)
  if (riga ~ /^FNX\|INIZIO_MISURA\|/) { nb = 0; dentro = 1; next }
  if (riga ~ /^FNX\|FINE_MISURA\|/) { if (dentro && riga ~ /\|errori=0$/) { nuovo4 = 1; for (q = 1; q <= nb; q++) conta(buf[q]) }; dentro = 0; next }
  if (dentro) buf[++nb] = riga
}
function conta(riga,    n, c, j, kv, v) {
  n = split(riga, c, "|")
  for (j = 3; j <= n; j++) { split(c[j], kv, "="); v[kv[1]] = kv[2] }
  if (c[2] == "M1" && c[3] == "beat=1") { m1 = v["p50"]; q1 = v["p99"] }
  if (c[2] == "M2" && c[3] == "beat=1") { m2 = v["p50"]; q2 = v["p99"] }
  if (c[2] == "M3" && v["in_volo"] == "32" && v["indirizzo"] == "cresce") br = v["GB/s"]
  # M4: il più lento dei due indirizzi dentro l'ultima chiamata buona che ha M4 (come otto.py)
  if (c[2] == "M4" && v["in_volo"] == "1") { if (nuovo4 || v["GB/s"] + 0 < bw + 0) bw = v["GB/s"]; nuovo4 = 0 }
  if (c[2] == "M5" && c[3] == "scheda_scrive_host_vede") m5 = v["p50"]
  if (c[2] == "M6" && c[3] == "bar4_scrivi4K_rileggi") t4k = v["p50"]
  if (c[2] == "M8") m8 = v["ns_per_barriera"]
  if (c[2] == "M7" && c[3] == "h2c") { x64 = v["64B_p50_ns"]; x64k = v["65536B_p50_ns"] }
}
END {
  if (m1 == "" || m2 == "" || br == "" || bw == "" || b1 == "") { print "MANCA: M1, M2, M3, M4 o la taratura"; exit 2 }
  W = 35840; RLO = 34865 * 2 / 8; RHI = 35840
  if (vcpl_da != "" && matrice == "") { print "MANCA: -v vcpl_da= vuole -v matrice="; exit 2 }
  if (matrice != "") {
    while ((getline r < matrice) > 0) {
      sub(/^[ \t]+/, "", r); nc = split(r, d, /[ \t]+/)
      if (d[1] ~ /^(coppie_da_[0-7]|vcpl|vcpl_senza_sposta)$/ && vm[d[1]]++) { print "MANCA: la riga " d[1] " c'è due volte in " matrice; exit 2 }
      if (d[1] ~ /^coppie_da_[0-7]$/ && nc == 9) { o = substr(d[1], 11) + 0; nr++
        for (q = 2; q <= 9; q++) if (d[q] !~ /^[0-9]+$/) { print "MANCA: numero non valido in " matrice; exit 2 }
        for (q = 0; q < 8; q++) { by = d[q + 2] * 2; bl = (by % 64 == 0) ? by : (int(by / 64) + 1) * 64; rs[o] += bl; cs[q] += bl; tot += bl } }
      if (d[1] == "vcpl") mv1 = d[2]
      if (d[1] == "vcpl_senza_sposta") mv2 = d[2]
    }
    close(matrice)
    if (vcpl_da != "") { mv1 = ""; mv2 = ""; na = 0
      while ((getline r < vcpl_da) > 0) { sub(/^[ \t]+/, "", r); nc = split(r, d, /[ \t]+/)
        if (d[1] ~ /^(coppie_da_[0-7]|vcpl|vcpl_senza_sposta)$/ && va[d[1]]++) { print "MANCA: la riga " d[1] " c'è due volte in " vcpl_da; exit 2 }
        if (d[1] ~ /^coppie_da_[0-7]$/ && nc == 9) na++
        if (d[1] == "vcpl") mv1 = d[2]; if (d[1] == "vcpl_senza_sposta") mv2 = d[2] }
      close(vcpl_da)
      if (na != 8 || mv1 !~ /^[1-9][0-9]*$/ || mv2 !~ /^[1-9][0-9]*$/) { print "MANCA: 8 righe coppie_da_ e i due VCPL in " vcpl_da; exit 2 } }
    if (nr != 8 || mv1 !~ /^[1-9][0-9]*$/ || mv2 !~ /^[1-9][0-9]*$/) { print "MANCA: 8 righe coppie_da_ e i due VCPL in " matrice; exit 2 }
    W = 0; RHI = 0
    for (q = 0; q < 8; q++) { if (rs[q] > W) W = rs[q]; if (cs[q] > RHI) RHI = cs[q] }
    RLO = tot / 8
  }
  lr = 4 * m1; lw = 4 * (m2 - m1 - b1); if (lw < 0) lw = 0   # come otto.py: L_w sotto zero -> 0
  basso = (lw + W / bw) + lr + (lr + RLO / br)
  alto = 1.5 * ((lw + W / bw) + 2 * lr + (lr + RHI / br)) + 404
  printf "PCIM diretto: t_x(8) fra %.2f e %.2f µs\n", basso / 1000, alto / 1000
  if (q1 != "" && q2 != "") { qr = 4 * q1; qw = 4 * (q2 - q1 - b1); if (qw < 0) qw = 0
    printf "PCIM diretto con i p99 di M1 e M2: caso pesante %.2f µs\n", (1.5 * ((qw + W / bw) + 2 * qr + (qr + RHI / br)) + 404) / 1000 }
  nm = 1; nome[1] = "PCIM diretto"; tlo[1] = basso; thi[1] = alto
  if (m5 != "" && m8 != "") {
    su = m5 + W / bw
    for (giro = 1; giro <= 3; giro++) {   # barriera attiva 1 e 2 µs: STIMATO, non misurata sulla F2 (come otto.py)
      barr = (giro == 1) ? m8 : 1000 * (giro - 1); nota = (giro == 1) ? "" : sprintf(", barriera attiva %d µs", giro - 1)
      if (t4k != "") { b = 4096 / t4k; lo = su + RLO / b + barr; hi = su + RHI / b + barr + 404
        printf "con l'host (BAR4, %.2f GB/s%s): t_x(8) fra %.2f e %.2f µs\n", b, nota, lo / 1000, hi / 1000
        nm++; nome[nm] = "con l'host BAR4" nota; tlo[nm] = lo; thi[nm] = hi }
      if (x64k != "") { b = 65536 / x64k; lo = su + x64 + RLO / b + barr; hi = su + x64 + RHI / b + barr + 404
        printf "con l'host (XDMA, %.2f GB/s%s): t_x(8) fra %.2f e %.2f µs\n", b, nota, lo / 1000, hi / 1000
        nm++; nome[nm] = "con l'host XDMA" nota; tlo[nm] = lo; thi[nm] = hi }
    }
  }
  # Margini (solo con -v dati=.../fase2/numeri/dati.txt): clock x (ciclo - t_x) / VCPL, letti da capo dal file della
  # fase 2 (obiettivo_hz RIPORTATO, VCPL MISURATO); clock 250 e 375 MHz: le due ipotesi della fase 2.
  if (dati != "") {
    while ((getline r < dati) > 0) {
      nc = split(r, d, /[ \t]+/)
      if (d[1] == "obiettivo_hz") per = 1e6 / d[2]
      if (d[1] == "lr10_x86") lx = d[2]
      if (d[1] == "chip" && (d[2] == "64core-F8-k80" || d[2] == "64core-F8-k96")) { nch++; cn[nch] = d[2]; cv[nch] = d[4]; cx = d[5] }
    }
    close(dati)
    if (per == "" || nch != 2 || lx == "") { print "MANCA: obiettivo, lr10_x86 o VCPL in " dati; exit 2 }
    if (matrice != "") { bda = vcpl_da; sub(/.*\//, "", bda)
                         chi = (vcpl_da != "") ? "byte di questa compilazione, VCPL di " bda : "questa compilazione"
                         nch = 2; cn[1] = chi ", con lo spostamento"; cv[1] = mv1
                         cn[2] = chi ", senza spostamento"; cv[2] = mv2 }
    for (q = 1; q <= nch; q++) for (j = 1; j <= nm; j++) {
      riga = sprintf("  %s (VCPL %s), %s:", cn[q], cv[q], nome[j])
      for (f = 250; f <= 375; f += 125)
        riga = riga sprintf("%s %d MHz %.2f-%.2f", (f == 250 ? "" : ","), f, f * (per - thi[j] / 1000) / cv[q], f * (per - tlo[j] / 1000) / cv[q])
      print riga
    }
    # lr10 (R5): byte del 64 core in proporzione alle istruzioni x86 per ciclo; t_x = a + f x b, come otto.py
    f = lx / cx; al = lw + 2 * lr; bl = W / bw + RLO / br; ah = 1.5 * (lw + 3 * lr) + 404; bh = 1.5 * (W / bw + RHI / br)
    tl = al + f * bl; th = ah + f * bh
    printf "lr10, byte del 64 core x %.2f (R5, STIMATO): PCIM diretto t_x(8) fra %.2f e %.2f µs\n", f, tl / 1000, th / 1000
    printf "lr10 caso pesante con il lettore medio invece del massimo: %.2f µs\n", (ah + f * 1.5 * (W / bw + RLO / br)) / 1000
    pr = log(34865 / 3291) / log(1470854 / 32565); f2 = exp(pr * log(f))   # crescita della fase 2 (FRA-FPGA.md), come otto.py
    printf "lr10, byte del 64 core x %.2f (crescita della fase 2, esponente %.2f, STIMATO): PCIM diretto t_x(8) fra %.2f e %.2f µs\n", f2, pr, (al + f2 * bl) / 1000, (ah + f2 * bh) / 1000
    for (q = 1; q <= nch; q++) {
      riga = sprintf("lr10 %s (VCPL %s), PCIM diretto:", cn[q], cv[q]); rf = sprintf("lr10 %s, fattore massimo dei byte per margine 1 (caso leggero e pesante):", cn[q])
      for (fq = 250; fq <= 375; fq += 125) {
        riga = riga sprintf("%s %d MHz %.2f-%.2f", (fq == 250 ? "" : ","), fq, fq * (per - th / 1000) / cv[q], fq * (per - tl / 1000) / cv[q])
        tm = (per - cv[q] / fq) * 1000
        rf = rf sprintf("%s %d MHz %.2f e %.2f", (fq == 250 ? "" : ","), fq, (tm - al) / bl, (tm - ah) / bh)
      }
      print riga; print rf
    }
  }
}
