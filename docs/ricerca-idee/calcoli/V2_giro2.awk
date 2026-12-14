# V2 giro 2 - secondo modo (awk). Uso: awk -f V2_giro2.awk
# DIVERSO da V2_giro2.py nel procedimento e in parte nei dati:
#  (1) mercato scan/studi contato dal NUMERO di hub che devono nascere (obiettivo 500 hub nel 2030, RE001 r.345-349;
#      8 GTO firmati, V2042 r.79; "de meeste" hub useranno l'EHUB, RE001 r.387-389), non dalla quota del fondo;
#  (2) valore del GTO per azienda con i kW per azienda presi da una fonte DIVERSA da Bergeijk: la coda nazionale
#      (9.131 MW su 14.044 richieste di prelievo, V2008 r.56-63), invece dei 2,8 MW / 14 allacci di R5011.
# Dati in comune col .py: importi del sussidio (RE001), 10.000 EUR di parte tecnica (V4004, unica fonte), tariffa Liander.
BEGIN {
  mancano = 500 - 8; giri = 4                  # IPOTESI: 4 aperture annuali fino al 2030 (RE001 r.842-843: "over meerdere jaren opengesteld")
  split("0.5 1.0", viaEhub, " "); split("0.5 1.0", conv, " ")   # IPOTESI: quota hub via EHUB; quota scan che diventa studio
  for (i = 1; i <= 2; i++) {
    studi = int(mancano / giri * viaEhub[i] + 0.5)
    for (j = 1; j <= 2; j++) {
      scan = int(studi / conv[j] + 0.5)
      printf "1bis via EHUB %d%%, scan->studio %d%%: %d studi e %d scan per giro; scan %.2f-%.2f M EUR; parte tecnica (studi x 10.000) %.2f M; sussidio usato %.1f-%.1f M su 9,6\n", \
        viaEhub[i]*100, conv[j]*100, studi, scan, scan*5000/1e6, scan*8500/1e6, studi*10000/1e6, \
        (studi*25000)/1e6, (studi*42000 + scan*8500)/1e6
    }
  }
  # (2) kW per azienda da fonte diversa
  kw_az = 9131000 / 14044; pc = 0; for (m = 1; m <= 12; m++) pc += 2.29
  az = 3800 / 480
  printf "2bis kW per richiesta in coda (V2008): %.0f kW; hub medio %.1f aziende = %.0f kW\n", kw_az, az, az * kw_az
  split("0.10 0.40", t, " ")
  for (k = 1; k <= 2; k++) printf "2bis taglio %d%%, solo kWcontract: %.0f kW ceduti, %.0f EUR/anno per l'hub, %.0f per azienda (Bergeijk nel .py: %.0f)\n", t[k]*100, az*kw_az*t[k], az*kw_az*t[k]*pc, kw_az*t[k]*pc, 200*t[k]*pc
}
