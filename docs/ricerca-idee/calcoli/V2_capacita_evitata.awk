# Verifica indipendente di V2_capacita_evitata.py: altro metodo (somme mese per mese, differenze invece di percentuali,
# controllo mercato dal basso con ciclo per iniziativa). Uso: awk -f V2_capacita_evitata.awk
BEGIN {
  # A) somma 12 mesi una per una (MS 136-2000 kW, Liander [V2028])
  for (m = 1; m <= 12; m++) { a += 2.29; b += 3.57 }
  printf "A) MS: contratto %.2f + picco %.2f = %.2f EUR/kW/anno\n", a, b, a + b
  for (m = 1; m <= 12; m++) { c += 3.74 + 3.57; d += 3.99 + 6.24 }
  printf "A) MS/LS %.2f  TS/MS %.2f\n", c, d
  # B) costo pieno meno costo dimezzato, 1000 kW
  pieno = 1000 * (a + b); variab = pieno / 2
  printf "B) pieno %.0f - variabile %.0f = %.0f EUR/anno\n", pieno, variab, pieno - variab
  # C) limite collettivo come kW assegnati, liberati = somma - assegnati
  for (i = 1; i <= 10; i++) somma += 500
  split("3000 4000", lim, " ")
  for (j = 1; j <= 2; j++) printf "C) somma %d, limite %d kW: liberati %d, valore %.0f EUR/anno\n", somma, lim[j], somma - lim[j], (somma - lim[j]) * (a + b)
  # D) BKZ pieno meno BKZ ridotto (30% resta da pagare)
  split("108 154", bkz, " ")
  for (j = 1; j <= 2; j++) printf "D) BKZ %d: pieno %d, flessibile %d, risparmio %d EUR\n", bkz[j], bkz[j]*1000, bkz[j]*1000*0.3, bkz[j]*1000 - bkz[j]*1000*0.3
  # E) ciclo su 480 iniziative, costo minimo e massimo per iniziativa
  for (k = 1; k <= 480; k++) { tlo += 5000 + 25000 * 10 / 7; thi += 8500 + 42000 * 10 / 7 }
  printf "E) mercato studi: %.1f - %.1f M EUR\n", tlo / 1e6, thi / 1e6
  # E bis) quante volte il sussidio massimo/minimo entra in 9,6 M (sottrazioni ripetute)
  r = 9600000; n = 0; while (r >= 50500) { r -= 50500; n++ }; r2 = 9600000; n2 = 0; while (r2 >= 30000) { r2 -= 30000; n2++ }
  printf "E) hub finanziabili: %d - %d\n", n, n2
  # F) depositi da 3,6 MW contenuti in 100 e 240 MW
  printf "F) PG&E %d (resto %.1f MW), ComEd %d\n", int(100/3.6), 100 - int(100/3.6)*3.6, int(240/3.6)
}
