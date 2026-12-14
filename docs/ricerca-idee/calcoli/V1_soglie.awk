# Secondo metodo indipendente (awk) per i calcoli V1.
# A1: totale IVA estera ricavato dalla quota degli agenti (2,3% del valore, 4,4% del numero) [V1006]
# B1: EU261 ricavato dai valori per passeggero x passeggeri 2025 [V1005]
# A3/A5: soglie trovate per ricerca euro per euro, non con la formula.
BEGIN {
  tot_valore = 71.7e6 / 0.023; tot_num = 30000 / 0.044
  printf "A1bis totale valore domande da quota agenti: %.2f mld euro; numero domande: %d\n", tot_valore/1e9, tot_num
  pax = 970e6
  printf "B1bis non pagato EU261 = (4,50 - 2,48) euro x 970 mln pax = %.2f mld euro\n", (4.50-2.48)*pax/1e9
  fee_min = 200*1.15
  for (v = 1; v <= 2000; v++) { fee = (0.5*v > fee_min) ? 0.5*v : fee_min; if (v - fee > 0) { print "A3bis primo importo con incasso >0 per il cliente (agenzia): " v " euro"; break } }
  for (v = 1; v <= 2000; v++) { if (0.2*v - 10 >= 0) { print "A5bis primo importo in pareggio per agente 20% costo 10: " v " euro"; break } }
  arera_tot = 15506 + 8242
  printf "C1bis ARERA procedure concluse = %d (fonte: 23.748)\n", arera_tot
}
