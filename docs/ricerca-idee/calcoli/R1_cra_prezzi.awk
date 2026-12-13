# R1 (giro 13): secondo modo di R1_cra_prezzi.py, scritto da capo in awk.
# Differenza di metodo: il modo A qui somma ora per ora (un ciclo per ogni merge e ogni backport) invece di
# moltiplicare; il modo B converte i dollari passando dai centesimi; M3 si ricava dal canone mensile.
# Fonti e ipotesi: vedi la testa di R1_cra_prezzi.py (R1064, M4044, R1065, R1032, M4069, R1004, O3, R1013).
BEGIN {
  fx = 1.0820
  printf "== Modo B (EUR/ramo/anno) ==\n"
  b[1] = 7500000/3; b[2] = 15000000/3; b[3] = 9000000; b[4] = 1000000   # centesimi di dollaro
  n[1] = "Timesys per scheda"; n[2] = "fai-da-te 3 schede, per scheda"; n[3] = "fai-da-te 1 scheda"; n[4] = "CIP+LF Silver"
  for (i = 1; i <= 4; i++) printf "  %10.0f  %s\n", b[i]/100/fx, n[i]
  r[1] = 90; r[2] = 112.5; r[3] = 2400/fx/8
  split("12 12 61", m, " "); split("4 8 16", hm, " "); split("22 50 115", bk, " "); split("4 8 16", hb, " ")
  printf "== Modo A (somma ora per ora) ==\n"
  for (s = 1; s <= 3; s++) for (k = 1; k <= 3; k++) {
    tot = 0; ore = 0
    for (j = 1; j <= m[s]; j++) for (h = 1; h <= hm[s]; h++) { tot += r[k]; ore++ }
    for (j = 1; j <= bk[s]; j++) for (h = 1; h <= hb[s]; h++) { tot += r[k]; ore++ }
    printf "  scenario %d tariffa %d: %5d ore %10.0f EUR\n", s, k, ore, tot }
  alt = 7500000/3/100/fx; diy = 15000000/3/100/fx
  printf "== Modelli ==\n  M1 canone 50%% Timesys: %.0f\n", alt/2
  # M3 dal canone mensile: valore mensile = (base - revisione)/12, a noi 30% per 12 mesi
  split("12 122", rv, " ")
  for (q = 1; q <= 2; q++) { mens = (alt - rv[q]*90)/12; s3 = 0; for (mm = 1; mm <= 12; mm++) s3 += 0.3*mens
    printf "  M3 base Timesys, revisione %d h: %.0f\n", rv[q], s3 }
  for (q = 1; q <= 2; q++) { mens = (diy - rv[q]*90)/12; s3 = 0; for (mm = 1; mm <= 12; mm++) s3 += 0.3*mens
    printf "  M3 base fai-da-te, revisione %d h: %.0f\n", rv[q], s3 }
  split("500 2000 10000", dv, " "); p = 0.3*(alt - 12*90)
  for (q = 1; q <= 3; q++) printf "  M2 pareggio con %d dispositivi: %.2f EUR/disp/anno\n", dv[q], p/dv[q]
  printf "  Torizon 0,30 $/mese = %.2f EUR/anno\n", 0.30*12/fx
  printf "== Pilot ==\n  3600 / 10800 EUR; trimestre Timesys %.0f\n", alt/4
  printf "== N clienti ==\n"; split("1 5 20", nn, " "); for (q = 1; q <= 3; q++) printf "  N=%d: %.0f\n", nn[q], nn[q]*p
}
