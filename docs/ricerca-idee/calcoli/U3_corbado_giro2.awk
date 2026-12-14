# Secondo modo per U3_corbado_giro2.py: risparmio per SINGOLO login spostato (in millesimi di cent, interi),
# per numero di login spostati in un anno contati mese per mese. Stessi dati [U3018, U3019, U5023, U3015].
BEGIN {
  carr = (35 + 45 + 50 + 50 + 42) / 5          # decimi di millesimo di $
  b = 83 + carr; a2 = 500 + 83 + carr
  printf "B %.4f A2 %.4f A2/B %.2f\n", b/10000, a2/10000, a2/b
  split("1000000 10000000", v, " ")
  n = split("0.29 0.7175 0.50 0.85 0.29", pt, " ")
  for (i = 1; i <= 2; i++) for (k = 1; k <= n; k++) {
    spost = 0; for (m = 1; m <= 12; m++) spost += v[i] * pt[k]     # login spostati nell'anno
    printf "OTP/mese %d punti %.2f -> %.0f $/anno (nostro 20%%)\n", v[i], pt[k]*100, spost * b / 10000 * 0.2
  }
}
