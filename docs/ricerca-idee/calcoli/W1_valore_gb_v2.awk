# W1 giro 2 - SECONDO MODO per W1_valore_gb_v2.py: altri dati e altri conti, non la stessa divisione riscritta.
# A) acquisto: catena TrendForce partendo da Counterpoint fine 2025 (1,50 $/Gbit = 12 $/GB [W1012:85,106]) invece del
#    benchmark Samsung 1.240 $ [W1010]. Manca la variazione 1Q26 (nessuna fonte salvata): il risultato e' un LIMITE BASSO.
#    2Q26 +58..63% [U1002:126], 3Q26 server +13..18% [U1001:127], 4Q26 +10..15% [W1001:126].
# B) Hetzner: pacchetti di upgrade (64->192 GB DDR5 ECC 375 $, 128->192 GB 222 $) e NVMe non-datacenter (2 TB 64 $)
#    invece dei passi "Reg. ECC" e degli NVMe Datacenter usati in Python [W4016].
# C) AWS: minimi quadrati su 4 istanze (m6i, m6id, r6i, r6id) con due variabili (GiB e GB NVMe) invece della
#    differenza a coppie [W4012-W4015]; piu' la vecchia regressione c7i/m7i/r7i [W1023-W1025].
function solve3(   i, j, k, f, t) {   # eliminazione di Gauss su M[1..3][1..4]
  for (i = 1; i <= 3; i++) {
    for (k = i + 1; k <= 3; k++) { f = M[k,i] / M[i,i]; for (j = i; j <= 4; j++) M[k,j] -= f * M[i,j] }
  }
  for (i = 3; i >= 1; i--) { t = M[i,4]; for (j = i + 1; j <= 3; j++) t -= M[i,j] * X[j]; X[i] = t / M[i,i] }
}
BEGIN {
  lo = 12 * 1.58 * 1.13 * 1.10; hi = 12 * 1.63 * 1.18 * 1.15
  printf "A) Counterpoint 12 $/GB x 2Q x 3Q x 4Q (senza 1Q26): %.2f - %.2f $/GB (limite basso)\n", lo, hi
  printf "   meno NVMe 0,504..0,753 $/GB [W4021, W4020], k=1..2: %.2f - %.2f $/GB\n", lo - 2*0.753, hi - 0.504

  printf "B) Hetzner 64->192 GB DDR5 ECC: %.3f $/GB-mese; 128->192: %.3f; NVMe 2 TB: %.4f $/GB-mese\n", 375/128, 222/64, 64/2048
  printf "   netto (k=1..2): %.3f - %.3f $/GB-mese = %.1f - %.1f $/GB-anno\n", 375/128 - 2*64/2048, 222/64 - 64/2048, (375/128 - 2*64/2048)*12, (222/64 - 64/2048)*12

  # C) prezzo = a + b*GiB + c*NVMe, minimi quadrati su 4 istanze
  split("16 16 32 32", g, " "); split("0 237 0 237", d, " ")
  for (col = 1; col <= 2; col++) {
    if (col == 1) { split("0.192 0.2373 0.252 0.3024", y, " "); nome = "on-demand" }
    else          { split("0.087 0.103 0.114 0.131", y, " ");    nome = "riservata 3 anni" }
    for (i = 1; i <= 3; i++) for (j = 1; j <= 4; j++) M[i,j] = 0
    for (n = 1; n <= 4; n++) {
      v[1] = 1; v[2] = g[n]; v[3] = d[n]
      for (i = 1; i <= 3; i++) { for (j = 1; j <= 3; j++) M[i,j] += v[i]*v[j]; M[i,4] += v[i]*y[n] }
    }
    solve3()
    printf "C) %s: RAM %.2f $/GiB-mese, NVMe locale %.3f $/GB-mese, rapporto %.0f : 1\n", nome, X[2]*730, X[3]*730, X[2]/X[3]
  }
  x[1]=8; x[2]=16; x[3]=32; split("0.1785 0.2016 0.2646", yy, " ")
  for (i=1;i<=3;i++){sx+=x[i]; sy+=yy[i]; sxx+=x[i]*x[i]; sxy+=x[i]*yy[i]}
  b = (3*sxy - sx*sy) / (3*sxx - sx*sx)
  printf "C) regressione c7i/m7i/r7i on-demand: %.2f $/GiB-mese = %.1f $/GiB-anno\n", b*730, b*8760
  printf "C) EMR Serverless memoria: %.1f $/GB-anno [W4023:282]\n", 0.0057785*8760
}
END {}
BEGIN {
  # Hetzner AX102: aumento medio al mese, attivazione spalmata sui mesi (altro ordine dei conti)
  for (m = 12; m <= 36; m += 24) printf "AX102 %d mesi: (259+129/%d)/(104+269/%d) = +%.0f%%\n", m, m, m, ((259+129/m)/(104+269/m)-1)*100
}
