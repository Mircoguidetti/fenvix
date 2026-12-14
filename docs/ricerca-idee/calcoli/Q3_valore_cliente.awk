# Q3 - secondo modo indipendente per Q3_valore_cliente.py.
# Stessi dati, ordine di calcolo diverso: prima la quota per noi in "punti base" dell'incasso,
# poi moltiplicata per l'incasso. Vedi il .py per cosa si conta e le fonti.
BEGIN {
  # A) carte: quota in punti base (1 pb = 0,01%) = f(%) * e * q * 100
  split("1.57 0.5 1.0", F, " "); split("USA UE_ipotesi UE_ipotesi", Z, " ")
  split("50 200 1000", T, " ")             # milioni
  split("0.02 0.05 0.10", E, " "); split("0.25 0.50", Q, " ")
  print "A) carte: quota per noi (valuta locale/anno)"
  for (i=1;i<=3;i++) for (j=1;j<=3;j++) {
    line = sprintf("%s f=%s%% T=%dM:", Z[i], F[i], T[j])
    for (k=1;k<=3;k++) for (m=1;m<=2;m++) {
      pb = F[i] * E[k] * Q[m] * 100           # punti base dell'incasso
      line = line sprintf(" e%d%%q%d%%=%.0f", E[k]*100, Q[m]*100, T[j]*1e6 * pb / 10000)
    }
    print line
  }
  print "A-bis) USA 1% e 2% di 187,20 mld:", 187.20e9/100, 187.20e9*2/100, "a noi 25%:", 187.20e9/400, 187.20e9*2/400
  # B) ospedali: recupero in USD = NPR * r ; quote
  print "B) ospedali USA"
  split("500 2000", N, " "); split("0.25 0.5 1.25", R, " ")
  for (i=1;i<=2;i++) for (j=1;j<=3;j++) {
    rec = N[i] * 1e6 * R[j] / 100
    printf "  NPR=%dM r=%s%% recuperato=%.0f q20=%.0f q30=%.0f\n", N[i], R[j], rec, rec/5, rec*3/10
  }
  # C) AP
  print "C) recupero AP"
  split("1 5 10", S, " ")
  for (i=1;i<=3;i++) { rec = S[i]*1e9/1000; printf "  spesa=%dmld recuperato=%.0f q20=%.0f q30=%.0f\n", S[i], rec, rec/5, rec*3/10 }
}
