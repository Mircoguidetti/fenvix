# Secondo metodo, indipendente: ricostruisce i totali per 1.000 chiamate pubblicati da Retell (I3025)
# e ricava il valore di un trasferimento evitato dalla DIFFERENZA tra due scenari (40% vs 20% trasferiti).
# Totali scritti sulla pagina: $2,478 (40%) e $1,434 (20%). Qui li ricalcolo dai componenti e li confronto.
BEGIN {
  ai_call = 3 * 0.13                       # 3 minuti AI a $0.13 per ogni chiamata
  lab_call = 10 * (21.53/0.70/60)          # 6 min / 0.60 occupazione = 10 minuti pagati
  tel_tr = 6 * 0.015                        # telefonia che continua dopo il trasferimento
  for (tr = 40; tr >= 20; tr -= 20) {
    n = 1000 * tr / 100
    tot = 1000*ai_call + n*tel_tr + n*lab_call
    printf "trasferiti %d%%: totale $%.0f per 1000 chiamate (Retell scrive %s)\n", tr, tot, (tr==40?"$2,478":"$1,434")
    t[tr] = tot
  }
  per_tr = (t[40]-t[20]) / (1000*0.20)
  printf "valore di un trasferimento evitato (stessi minuti AI): $%.2f\n", per_tr
  printf "con 3 minuti AI in piu' per chiudere la chiamata (ipotesi del metodo 1): $%.2f\n", per_tr - 3*0.13
  # cliente medio Retell (25.000 chiamate/mese), -5 punti, quota 20%
  ev = 25000*0.05; printf "cliente medio, -5 punti: %d evitati, risparmio $%.0f/mese, quota 20%% $%.0f/mese\n", ev, ev*(per_tr-0.39), ev*(per_tr-0.39)*0.2
}
