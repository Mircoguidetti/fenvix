# N1 - secondo modo, indipendente dal Python: il valore predefinito CON maggiorazione si prende
# direttamente dalle colonne della tabella del Reg. es. 2025/2621 (Turchia 7214 20 00: 2,541 / 2,772 / 3,003
# per 2026 / 2027 / 2028+) invece di moltiplicare 2,310 per (1+maggiorazione); i benchmark si sommano a mano.
# Ipotesi uguali al Python: e = emissioni dirette effettive; m = 1; P = 82,32; CSCF = 1.
BEGIN {
  P = 82.32
  tab[2026] = 2.541; tab[2027] = 2.772; tab[2030] = 3.003
  f[2026] = 0.975; f[2027] = 0.95; f[2030] = 0.515
  bmB = 1.364; bmA = 0.038 + 0.065
  split("2026 2027 2030", Y, " ")
  print "1) predefinito dalla tabella, EUR/t"
  for (i = 1; i <= 3; i++) { y = Y[i]; c = tab[y] - f[y]*bmB; printf "  %d: %.4f cert/t = %.2f EUR/t\n", y, c, c*P }
  print "2) risparmio per t, m=1"
  for (i = 1; i <= 3; i++) { y = Y[i]
    for (e = 0.10; e <= 0.501; e += 0.20) {
      a = e - f[y]*bmA; if (a < 0) a = 0
      printf "  %d e=%.2f: effettivo %.2f, risparmio %.2f EUR/t\n", y, e, a*P, (tab[y] - f[y]*bmB - a)*P }
  }
  print "3) clinker 'altri paesi' dalla tabella (1,551 / 1,692), BM 0,666, e=0,88"
  cl[2026] = 1.551; cl[2027] = 1.692
  for (y = 2026; y <= 2027; y++) { d = (cl[y] - f[y]*0.666)*P; a = (0.88 - f[y]*0.666)*P; printf "  %d: predefinito %.2f, effettivo %.2f, risparmio %.2f\n", y, d, a, d-a }
  print "4) altri paesi 2027 (colonna 2027 della tabella: Ucraina 2,877; Cina 3,803; India 5,124)"
  split("Ucraina:2.877 Cina:3.803 India:5.124", C, " ")
  for (i = 1; i <= 3; i++) { split(C[i], kv, ":"); printf "  %s: %.2f EUR/t\n", kv[1], (kv[2] - 0.95*bmB)*P }
  print "5) cliente 5.000 t, 2027, e=0,30"
  s = (tab[2027] - 0.95*bmB - (0.30 - 0.95*bmA)) * P * 5000
  for (q = 0; q <= 0.81; q += 0.4) { if (q > 0.35 && q < 0.45) q = 0.5; inc = s*(1-q); printf "  arriva comunque %.0f%%: nostro %.0f EUR; 15%% %.0f; 20%% %.0f\n", q*100, inc, 0.15*inc, 0.20*inc; if (q == 0.5) q = 0.4 }
}
