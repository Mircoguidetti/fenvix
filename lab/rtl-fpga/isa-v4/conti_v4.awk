# Secondo modo dei conti di conti_v4.py: in cicli invece che in microsecondi.
BEGIN {
  f = 250; n = split("4450 5040", v, " "); split("3.56 7.51", t, " ")
  # colonna più pesante della matrice dopo A2: si sommano le righe e si prende il massimo
  m[0] = "0 432 261 356 261 261 270 261"; m[1] = "353 0 252 292 252 252 260 252"; m[2] = "292 292 0 332 292 292 300 292"
  m[3] = "624 619 619 0 623 619 625 619"; m[4] = "272 272 272 317 0 416 332 272"; m[5] = "265 265 265 305 313 0 273 265"
  m[6] = "451 451 451 491 465 451 0 451"; m[7] = "335 335 335 376 335 335 344 0"
  for (i = 0; i < 8; i++) { split(m[i], r, " "); for (j = 1; j <= 8; j++) somma[j] += r[j] }
  for (j = 1; j <= 8; j++) if (somma[j] > peso) peso = somma[j]
  w = peso / 96
  printf "parole verso la FPGA più carica: %d; XRCV per core per Vcycle, almeno: %.1f\n", peso, w
  printf "XRCV sul periodo: %.2f-%.2f %%\n", w / v[2] * 100, w / v[1] * 100
  for (i = 1; i <= n; i++) for (j = 1; j <= 2; j++) {
    c = t[j] * f; x = int(c + 0.5)
    printf "VCPL %d t_x %s: periodo %.2f us, X %d cicli; ", v[i], t[j], v[i] / f, x
    printf "in coda %.1f kHz, nascosto %.1f kHz, rapporto %.2f; ", f * 1000 / (v[i] + c), f * 1000 / v[i], 1 + c / v[i]
    printf "ultimo XSEND di stato: voli 1 al %.0f %% del periodo, voli 2 al %.0f %%; ", 100 - 100 * (14 + x) / v[i], 200 - 100 * (14 + x) / v[i]
    printf "corsa da 1 Vcycle con voli 2: %.2f volte il tempo della v2\n", 2 * v[i] / (v[i] + c)
  }
  e = 0.8064 * 1.22 / 1.0855
  for (h = 11; h <= 16; h += 5) printf "una sintesi da %d h: %.2f euro; 30 sintesi: %.2f euro\n", h, h * e, h * 30 * e
}
