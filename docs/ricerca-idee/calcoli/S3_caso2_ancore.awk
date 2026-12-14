# S3 (giro 5, rilievi G4-M3 e G4-M4) - METODO 2, indipendente da S3_caso2_ancore.py.
# Uso (dalla cartella calcoli): awk -f S3_caso2_ancore.awk S3_pareggio_D_awk.out > S3_caso2_ancore_awk.out
# Cosa si conta: come il metodo 1 (GB vendibili in piu', 100 server x 512 GB; tetto 17,97 euro/GB/anno, a noi 25%).
# Differenze dal metodo 1: PARTE 1 legge l'uscita del METODO 2 del giro 4 (S3_pareggio_D_awk.out, blocchi), non
#   quella del metodo 1; PARTE 2 e 3 usano blocchi discreti (M = 20.000, frequenza i^-1) spostati UNO ALLA VOLTA
#   finche' il rallentamento resta sotto il budget fissato al disco D0 con K = 30%; nessuna formula chiusa;
#   PARTE 3 cerca la D con una scansione a passi di 1 us.
function sposta(d0, d, tetto,    bud, ln, c, m, i) {   # quota K' di blocchi spostabili su NVMe
  bud = 0; for (i = M - KK + 1; i <= M; i++) bud += (SN + d0) * R[i]
  ln = SN + d; c = 0; m = 0
  while (m < M - 1) { if (c + ln * R[M - m] > bud) break; if (tetto > 0 && (m + 1) / M > tetto + 1e-12) break
    c += ln * R[M - m]; m++ }
  return m / M
}
/TABELLA 3/ { t3 = 1 }
t3 && /D= *[0-9]+ us/ { match($0, /D= *[0-9]+/); d = substr($0, RSTART + 2, RLENGTH - 2) + 0 }
t3 && /^ +VPS/ {
  a = $0; sub(/.*\(A\)= */, "", a); a = a + 0
  p = $0; sub(/.*X=10\.9: */, "", p); p = p + 0
  nome = $0; sub(/ +\(A\)=.*/, "", nome); sub(/^ +/, "", nome)
  printf "  D=%3d  %-36s (A)=%6d  pool=%5d  (A)/pool = %s\n", d, nome, a, p, (p > 0 ? sprintf("%6.1f", a / p) : "   inf")
  if (p > 0) { if (d == 25 || d == 80) { if (!n1 || a / p < lo1) lo1 = a / p; if (!n1 || a / p > hi1) hi1 = a / p; n1 = 1 }
               if (d == 120) { if (!n2 || a / p < lo2) lo2 = a / p; if (!n2 || a / p > hi2) hi2 = a / p; n2 = 1 } }
}
END {
  printf "  caso 2, VPS, D 25-80: da %.1f a %.1f volte\n  caso 2, VPS, D = 120: da %.1f a %.1f volte\n\n", lo1, hi1, lo2, hi2
  M = 20000; SN = 18.2; P = 0.90; NC = 51200; PR = 5.99 / 4 * 12
  for (i = 1; i <= M; i++) R[i] = 1 / i
  KK = int(0.30 * M + 0.5)
  nd = split("6 25 60 80 120", DS, " ")
  print "PARTE 2 (metodo 2, blocchi): (A) VPS medio in GB [a noi euro/anno]"
  split("caso 2, ancora D0 = 25|caso 2, ancora D0 = 80|caso 2, ancora D0 = 25, tetto K' 35%|caso 2, ancora D0 = 80, tetto K' 35%", NOME, "|")
  split("25 80 25 80", A0, " "); split("0 0 0.35 0.35", TT, " ")
  printf "%-44s", "caso 1 (K = 30% per ogni D)"
  for (j = 1; j <= nd; j++) { a = P * NC * (KK / M) / (1 - KK / M); printf "  D=%3d: %7.0f [%7.0f]", DS[j], a, a * PR * 0.25 }
  printf "\n"
  for (r = 1; r <= 4; r++) {
    printf "%-44s", NOME[r]
    for (j = 1; j <= nd; j++) { k = sposta(A0[r], DS[j], TT[r]); KP[r, j] = k; a = P * NC * k / (1 - k)
      printf "  D=%3d: %7.0f [%7.0f]", DS[j], a, a * PR * 0.25 }
    printf "\n"
  }
  print "K' nelle stesse righe:"
  for (r = 1; r <= 4; r++) { printf "%-44s", NOME[r]; for (j = 1; j <= nd; j++) printf "  D=%3d: %5.1f%%", DS[j], 100 * KP[r, j]; printf "\n" }
  print ""
  print "PARTE 3 (scansione a passi di 1 us): D massima con K' >= 10%"
  for (r = 1; r <= 2; r++) {
    for (d = 100; d <= 400; d++) if (sposta(A0[r], d, 0) < 0.10) break
    printf "  ancora D0 = %d: K' >= 10%% solo se D <= %d us; K'(D = 470) = %.1f%%; K'(D = 9300) = %.2f%%\n", A0[r], d - 1, 100 * sposta(A0[r], 470, 0), 100 * sposta(A0[r], 9300, 0)
  }
  print ""
  print "PARTE 4 (metodo 2): (A) VPS medio con K misurato da Meta, contato in blocchi interi su M = 20.000"
  split("0.04 0.07 0.10 0.12 0.19 0.30", KM, " ")
  for (j = 1; j <= 6; j++) { b = int(KM[j] * M + 0.5); a = 0
    for (s = 1; s <= 100; s++) a += 512 * P * b / (M - b)    # server per server
    printf "  K = %4.0f%%: %7.0f GB [%7.0f]\n", 100 * KM[j], a, a * PR * 0.25 }
}
