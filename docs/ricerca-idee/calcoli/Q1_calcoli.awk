# Secondo modo per Q1_calcoli.py: stessi dati, formule scritte in modo diverso
# (risparmio come (s-1)/s; conteggi via somma cumulata; MIPS x costo in centesimi interi).
BEGIN {
  # A1: (s-1)/s invece di 1-1/s
  n = split("1.57 1.63", s, " ")
  for (i = 1; i <= n; i++) printf "A1. speedup %.2f -> risparmio %.1f%%\n", s[i], 100*(s[i]-1)/s[i]
  # A2: soglia come rapporto in millesimi di dollaro
  printf "A2. soglia speedup = %.3f\n", 89/60
  # A4: copertura x spesa x (s-1)/s, poi quota 1/4
  split("0.5 0.9", c, " ")
  for (j = 1; j <= 2; j++) for (i = 1; i <= n; i++) {
    r = 1000000 * c[j] * (s[i]-1)/s[i]
    printf "A4. cop %.1f speed %.2f risparmio %.0f a noi %.0f\n", c[j], s[i], r, r/4
  }
  # B1
  printf "B1. soglia carichi = %d\n", 750000/300
  # B2: somma cumulata
  split("10 9 5 6", f, " "); t = 0; for (i = 1; i <= 4; i++) t += f[i]
  printf "B2. totale %d, perfetti %.0f%%, non perfetti %.0f%%\n", t, 100*f[1]/t, 100*(t-f[1])/t
  # C1-C3 in centesimi interi
  prima = 254000 * 8800 / 100; dopo = 153595 * 8900 / 100; mlc = 102377 * 8900 / 100
  printf "C1. prima %.0f dopo %.0f risparmio %.0f\n", prima, dopo, prima-dopo
  printf "C2. MLC %.0f quota %.1f%%\n", mlc, 100*mlc/dopo
  printf "C3. 1%% MLC = %.0f\n", mlc/100
}
