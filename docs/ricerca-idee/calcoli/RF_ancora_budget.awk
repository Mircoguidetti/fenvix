# Revisione S giro 4 (rilievo G4-M4) - METODO 2, indipendente: blocchi discreti (M = 20.000, frequenza i^-1),
# si spostano su NVMe i blocchi piu' freddi UNO ALLA VOLTA finche' il rallentamento resta sotto il budget fissato
# al disco D0 con K = 30%. Nessuna formula chiusa. Uso: awk -f RF_ancora_budget.awk < /dev/null
BEGIN {
  M = 20000; SN = 18.2; P = 0.90; NC = 51200; PR = 5.99 / 4 * 12
  for (i = 1; i <= M; i++) R[i] = 1 / i
  kk = int(0.30 * M + 0.5); n = split("6 25 60 80 120", DS, " "); split("25 60 80 90", D0, " ")
  print "METODO 2 (blocchi). (A) VPS medio in GB [a noi euro/anno], righe = ancora D0, colonne = D"
  for (r = 1; r <= 4; r++) {
    bud = 0; for (i = M - kk + 1; i <= M; i++) bud += (SN + D0[r]) * R[i]
    printf "%6d ", D0[r]
    for (j = 1; j <= n; j++) {
      ln = SN + DS[j]; c = 0; m = 0
      while (m < M - 1) { if (c + ln * R[M - m] > bud) break; c += ln * R[M - m]; m++ }
      k = m / M; a = P * NC * k / (1 - k)
      printf "  D=%3d: %7.0f [%7.0f]", DS[j], a, a * PR * 0.25
    }
    printf "\n"
  }
}
