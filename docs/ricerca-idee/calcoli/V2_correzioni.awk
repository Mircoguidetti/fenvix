# V2 correzioni - secondo modo (awk). Uso: awk -f V2_correzioni.awk
# Diverso da V2_correzioni.py in due punti:
#  (1) valore del GTO dal CASO OSSERVATO di Bergeijk (2,8 MW; Enexis chiede 30-34%, il gruppo accetta ~10%; R5011
#      r.303, r.311), tariffa sommata mese per mese, invece dell'hub medio 7,9 x 200 kW;
#  (2) mercato: simulazione domanda per domanda in ordine di arrivo (come fa RVO, V2039 r.36) con un mix di tipi
#      (IPOTESI) finche' il fondo finisce; parte tecnica = numero di studi x 10.000 EUR (importo assoluto Brabant,
#      V4004 r.346-347), non una percentuale.
# NOTA giro 2 (G2-V2-4, accettato): (1) NON e' indipendente per il valore per azienda: i kW per azienda del .py
# vengono da Bergeijk stessa, quindi 550 EUR/allaccio esce uguale per costruzione; e 2,8 MW e' un esempio
# ("Stel dat", R5011 r.311). Secondo modo con fonte diversa (coda V2008): V2_giro2.awk, righe 2bis.
# Dati in comune col .py: tariffa Liander, limiti del sussidio, fondo 9,6 M. Quindi: metodo diverso, dati in parte uguali.
BEGIN {
  for (m = 1; m <= 12; m++) { pc += 2.29; pt += 2.29 + 3.57 }
  split("0.10 0.30 0.34", t, " ")
  for (i = 1; i <= 3; i++) printf "1bis Bergeijk 2800 kW, ceduto %d%%: %d kW -> %.0f-%.0f EUR/anno (gruppo di 14 allacci: %.0f-%.0f per allaccio)\n", t[i]*100, 2800*t[i], 2800*t[i]*pc, 2800*t[i]*pt, 2800*t[i]*pc/14, 2800*t[i]*pt/14
  # (2) simulazione: generatore pseudo-casuale fisso (Park-Miller), mix IPOTESI: 40% solo scan, 45% studio nuovo, 15% ampliamento
  split("0.40 0.45 0.15", mixs, " ")
  for (run = 1; run <= 3; run++) {
    seed = run * 7919; fondo = 9600000; spesa = 0; nscan = 0; nnuovo = 0; nampl = 0
    while (1) {
      seed = (seed * 16807) % 2147483647; u = seed / 2147483647
      seed = (seed * 16807) % 2147483647; u2 = seed / 2147483647
      if (u < mixs[1]) { s = (u2 < 0.5) ? 5000 : 8500; c = s; tipo = 1 }
      else if (u < mixs[1] + mixs[2]) { s = 25000 + u2 * 17000; c = s / 0.7; tipo = 2 }
      else { s = 25000 + u2 * 7000; c = s / 0.4; tipo = 3 }
      if (s > fondo) break
      fondo -= s; spesa += c
      if (tipo == 1) nscan++; else if (tipo == 2) nnuovo++; else nampl++
    }
    printf "3bis run %d: %d scan, %d studi nuovi, %d ampliamenti; spesa totale %.1f M EUR; parte tecnica (studi x 10.000) %.1f M EUR\n", run, nscan, nnuovo, nampl, spesa/1e6, (nnuovo+nampl)*10000/1e6
  }
}
