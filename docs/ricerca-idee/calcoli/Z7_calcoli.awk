# Secondo modo (awk): stessi dati, calcolo scritto diversamente (somme a mano, rapporti invertiti)
BEGIN {
  s24 = 1876.6 + 102.4 + 0.4 + 3748.1 + 0 + 108.4 + 223.7
  s25 = 1699.2 + 46.4 + 0.4 + 343.7 + 1377.8 + 125.4 + 233.2
  printf "(1) 2024: %.1f M EUR (%.1f%% di 22677.0); 2025: %.1f M EUR (%.1f%% di 20881.3)\n", s24, s24/22677.0*100, s25, s25/20881.3*100
  printf "(2) giovani %.0f EUR/benef.; Sud PMI %.0f EUR/lav.\n", 1700000/392, 1377800/1150
  tot_potenziale = 1699.2/0.63; manc = tot_potenziale - 1699.2
  printf "(3) potenziale %.0f - usato 1699 = non usato %.0f M EUR/anno (tetto alto); Donne %.1f%%\n", tot_potenziale, manc, 7874*100/35700
  split("5 10 25", q, " ")
  for (i=1;i<=3;i++) { r = manc*q[i]/100; printf "(4) %d%%: recuperato %.0f M, fee %.1f M; per iscritto CdL %.0f EUR\n", q[i], r, r/5, r/5*1e6/26308 }
  printf "(5) volume CdL %.2f mld EUR\n", 26308*123621/1e9
  printf "(6) %d %d %d %d %d; arretrati 6 mesi %d\n", 24*500, 12*500, 24*650, 24*650, 24*800, 500*6
  n = 7 + 12; printf "(7) %d atti in 30 mesi: uno ogni %.1f mesi\n", n, 30/n
}
