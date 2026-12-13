# Secondo modo: in migliaia di EUR e punti base, ciclo diverso (prima la quota non usata).
BEGIN {
  n = split("105 65 47 47 98 4 2 32 111 70", c, " "); s = 0; for (i = 1; i <= n; i++) s += c[i];
  printf "somma UK = %d\n", s;
  printf "dazio medio = %.3f%%\n", 30700/2910000*100;
  split("2000 10000 30000", V, " "); split("250 350 1200", M, " "); split("500 1200 3000", Q, " ");
  for (k = 1; k <= 3; k++) for (i = 1; i <= 3; i++) for (j = 1; j <= 3; j++) {
    perso = V[i] * M[j] / 10000 * Q[k] / 10000;
    printf "%d %.1f %.0f perso=%.1f rec3=%.1f noi3=%.1f noi1=%.1f\n", V[i]/1000, M[j]/100, Q[k]/100, perso, 3*perso, 0.75*perso, 0.25*perso;
  }
}
