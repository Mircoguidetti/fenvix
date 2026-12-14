# Revisione U2 giro 2: stessi controlli del .py con un altro procedimento (milioni di $, ciclo sui casi).
BEGIN {
  r = 420840; m = 3414511; tetto = 7491.73; q18 = 1250.507327 / 41300
  split("105000 75500", B, " "); split("con232 senza232", N, " ")
  for (i = 1; i <= 2; i++) {
    full = r * 0.99 * B[i] / m; ch = B[i] * q18
    a2 = B[i] * 4 / 41.3
    printf "%s: M1 %.0f-%.0f M$; M2 %.0f-%.0f M$; tetto k=0.5 %+.0f, k=1 %+.0f; k pareggio %.3f\n", \
      N[i], B[i]*3/41.3, a2, full/2 - ch, full - ch, full/2 - tetto, full - tetto, tetto/full
  }
  printf "D: %.0f $ (138$ x tutte le fatture)\n", (5000000/1500) * (47000/340)
}
END { g = 545; a = 35000 * 365 / g; printf "V2: %.0f pratiche/anno; a 9,95$: %.0f $; a 1000$: %.0f $\n", a, a*9.95, a*1000 }
