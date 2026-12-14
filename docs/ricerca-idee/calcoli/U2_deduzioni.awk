# Secondo modo: si parte dal recupero per unita' di deduzione e si scala sulle vendite.
# perso_per_dollaro_vendite = q_ded * q_ing * (1-q_rec); poi * 100 M$ e * fee.
BEGIN {
  split("0.02 0.02 0.03 0.10", qd, " "); split("0.04 0.30 0.10 0.04", qi, " "); split("0.70 0.70 0.50 0.70", qr, " ")
  split("CRF_mediana CRF_alto Venditori_prudente CRF_salute_bellezza", nm, " ")
  for (i = 1; i <= 4; i++) {
    p = qd[i] * qi[i] * (1 - qr[i])
    printf "%-22s perso = %.4f%% delle vendite -> %7.0f $ su 100M$, fee25%% %7.0f $\n", nm[i], p*100, p*1e8, p*1e8*0.25
  }
}
