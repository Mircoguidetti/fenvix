# Secondo modo (awk): stessi dati e ipotesi di N2_bess_valore.py, conti scritti in altro ordine.
# (1) sistemi >=100 kWh = totale - somma delle fasce sotto 100 kWh (sottrazione invece di somma);
# (2A) ricavo in piu' come differenza tra ricavo migliorato e ricavo base;
# (2B) come valore del ciclo giornaliero perfetto: TB4/365 al giorno, x punti, x 365;
# (3)-(4) stessi prodotti, calcolati per MWh e poi riportati a GW.
BEGIN {
  tot_n = 884404; tot_mwh = 17920
  sotto_n = 49283 + 322662 + 335375 + 109803 + 35048 + 28755 + 2785
  sotto_mwh = 219 + 2683 + 4121 + 1883 + 774 + 935 + 192
  printf "(1) sistemi >=100 kWh = %d (MWh %d)\n", tot_n - sotto_n, tot_mwh - sotto_mwh
  printf "    tra 100 kWh e 1 MWh = %d sistemi (MWh %d)\n", tot_n - sotto_n - 65, tot_mwh - sotto_mwh - 7011
  printf "    media C&I ANIE = %.1f kWh\n", 2004000 / 67216

  split("95500 108000 149000", R, " "); split("0.02 0.05 0.10", U, " ")
  for (i = 1; i <= 3; i++) {
    line = ""
    for (j = 1; j <= 3; j++) line = line sprintf(" u=%s -> %.0f", U[j], R[i]*(1+U[j]) - R[i])
    printf "(2A) ricavo %d:%s\n", R[i], line
  }
  giorno = 110000 / 365
  split("2 5 10", D, " ")
  for (j = 1; j <= 3; j++) printf "(2B) dc=%d -> %.0f\n", D[j], giorno * D[j] / 100 * 365
  printf "(2B) MB Nord 5-10%%: %.0f-%.0f ; Sardegna: %.0f-%.0f\n", 6000*0.05, 6000*0.1, 55000*0.05, 55000*0.1

  for (j = 1; j <= 3; j++) printf "(3) noi 30%% di u=%s: %.0f\n", U[j], 108000*U[j]*0.3
  printf "(3) commissione 3%%: %.0f ; 10%%: %.0f\n", 108000*0.03, 108000*0.10

  split("0.285 3.0 6.75", G, " ")
  for (k = 1; k <= 3; k++) {
    mw = G[k] * 1000
    printf "(4) %.3f GW: 3%%=%.1f 10%%=%.1f noi=%.1f MEUR\n", G[k], mw*3240/1e6, mw*10800/1e6, mw*1620/1e6
  }
  ci = tot_mwh - sotto_mwh - 7011
  arb = ci * 48 * 0.85 * 250
  printf "(4) C&I tetto lordo %.0f EUR/anno; noi %.0f EUR/anno\n", arb, arb * 0.03
}
