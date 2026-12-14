# Secondo modo per REV_V_verifica: somme azienda per azienda e mese per mese, ricerca del pareggio euro per euro,
# mercato studi dal budget diviso per la quota di sussidio (70%) invece che per hub. Uso: awk -f REV_V_verifica.awk
BEGIN {
  # V2a: hub costruito azienda per azienda (8 aziende da 200 kW ~ 7,9 x 200), tariffa sommata mese per mese
  for (i = 1; i <= 8; i++) tot += 200
  for (m = 1; m <= 12; m++) { pc += 2.29; pv += 2.29 + 3.57 }
  printf "V2a hub 8 x 200 = %d kW; ceduto 20%%: %d kW -> %.0f (kWcontract) / %.0f (metodo V2) EUR/anno\n", tot, tot*0.2, tot*0.2*pc, tot*0.2*pv
  printf "V2a ceduto 40%%: %d kW -> %.0f / %.0f EUR/anno; V2 hub 10x500: %.0f-%.0f\n", tot*0.4, tot*0.4*pc, tot*0.4*pv, 1000*pv, 2000*pv
  # V2b: se tutto il budget va a studi rimborsati al 70%, spesa = budget / 0,7 (scan a contributo fisso trascurati)
  printf "V2b spesa studi finanziabile ~ 9,6 / 0,7 = %.1f M EUR\n", 9.6/0.7
  # V1a: approvato come limite inferiore del presentato
  printf "V1a A1 = %.2f mld < approvato 4,2 mld: differenza %.2f mld\n", 670157*4900/1e9, 4.2-670157*4900/1e9
  # V1b: coda per fasce di 100 EUR, distribuzione uniforme 50-1000 (IPOTESI), 50%% delle domande
  n = 670157*0.5; for (v = 100; v <= 1000; v += 100) s += v - 50; medio = s/10
  printf "V1b coda (uniforme 50-1000, media %.0f): %.0f M EUR, fee 20%% %.0f M EUR\n", medio, n*medio/1e6, 0.2*n*medio/1e6
  # V1c: pareggio euro per euro con costo richieste informazioni
  split("10 40", c, " ")
  for (j = 1; j <= 2; j++) for (v = 1; v <= 1000; v++) if (0.2*v >= 10 + 0.7*c[j]) { printf "V1c costo RFI %d: pareggio %d EUR\n", c[j], v; break }
}
BEGIN { split("10 40", d, " "); for (j = 1; j <= 2; j++) for (v = 1; v <= 1000; v++) if (0.2*v >= 10 + 0.09*d[j]) { printf "V1c (9%%) costo RFI %d: pareggio %d EUR\n", d[j], v; break } }
