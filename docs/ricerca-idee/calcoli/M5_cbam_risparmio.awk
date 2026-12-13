# Secondo modo: awk, formula riscritta come (certificati netti) = emissioni_lorde - quota_gratuita,
# con quota_gratuita = benchmark * fattore. Stessi dati e ipotesi del .py.
BEGIN {
  P = 82.32
  split("2026 2027 2030", A, " "); split("1.10 1.20 1.30", M, " "); split("0.975 0.95 0.515", F, " ")
  print "ACCIAIO"
  for (i = 1; i <= 3; i++) {
    lordo = 2.310 * M[i]; gratis = 1.364 * F[i]; netto_d = lordo - gratis
    n3 = 0.3 - 0.103 * F[i]; n5 = 0.5 - 0.103 * F[i]
    printf "%s default=%.2f risparmio(e=0.3)=%.2f risparmio(e=0.5)=%.2f\n", A[i], netto_d*P, (netto_d-n3)*P, (netto_d-n5)*P
  }
  print "CLINKER"
  for (i = 1; i <= 3; i++) {
    netto_d = 1.410 * M[i] - 0.666 * F[i]; netto_a = 0.88 - 0.666 * F[i]
    printf "%s default=%.2f risparmio=%.2f\n", A[i], netto_d*P, (netto_d-netto_a)*P
  }
  # cliente 2027: i due benchmark sono diversi (1,364 sul predefinito, 0,103 sul percorso EAF), quindi non si annullano
  s = ((2.310*1.20 - 1.364*0.95) - (0.5 - 0.103*0.95)) * P
  printf "CLIENTE 2027 risparmio/t=%.2f 5000t=%.0f 15000t=%.0f\n", s, s*5000, s*15000
  printf "POOL min=%.1f MEUR max=%.1f MEUR\n", 23.02*0.10*40, 23.02*0.30*90
}
