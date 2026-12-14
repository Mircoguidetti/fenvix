# V1 correzioni - secondo modo (awk). Uso: awk -f V1_correzioni.awk
# Metodi diversi da V1_correzioni.py: A per esito (approvate + respinte), B col rapporto misurato in Slovenia e con
# una distribuzione per fasce, C e D per ricerca euro per euro. Dati: stessa fonte V1006 (non dati indipendenti).
BEGIN {
  # A) valore trattato = approvate x media approvata + respinte x media respinta [V1006 r.6416-6417, r.6535-6536, r.6542-6543]
  appr = 629000 * 7000; resp = (669000 - 629000) * 7700
  printf "A bis trattato per esito: %.2f + %.2f = %.2f mld EUR (metodo scheda: %.2f)\n", appr/1e9, resp/1e9, (appr+resp)/1e9, 670157*4900/1e9
  # controllo: interrogate 9%% x media interrogata 23.400 [r.818-821] contro 1,4 mld dichiarati [r.5889-5890]
  printf "A ter interrogate: 0,09 x 669.000 x 23.400 = %.2f mld EUR (fonte: ~1,4 mld)\n", 0.09*669000*23400/1e9
  # B1) rapporto Slovenia: valore medio domanda piccola / media generale = (9/57) [r.4321-4324]; tetto alto
  r = 9/57
  printf "B1 rapporto Slovenia %.3f: coda = quota numero x %.3f -> 50%%: %.1f%%, 67%%: %.1f%% del valore (stima ALTA: Slovenia e' il caso meno concentrato)\n", r, r, 50*r, 67*r
  # B2) fasce da 50 EUR (minimo di legge annuale, V1002) a 1000, peso che scende del 20%% a fascia (IPOTESI)
  w = 1; for (v = 75; v < 1000; v += 50) { sw += w; sv += w*v; w *= 0.8 }
  m = sv/sw
  printf "B2 media domanda piccola (fasce, IPOTESI) = %.0f EUR; coda 50-67%% = %.0f-%.0f M EUR = %.1f-%.1f%% di 4,49 mld\n", m, 670157*0.5*m/1e6, 670157*0.67*m/1e6, 670157*0.5*m/4.49e7, 670157*0.67*m/4.49e7
  # C) pareggio euro per euro (costo 10 + quota richieste x costo risposta)
  split("0.09 0.70", q, " "); split("10 40", c, " ")
  for (i = 1; i <= 2; i++) for (j = 1; j <= 2; j++) for (v = 1; v <= 1000; v++) if (0.2*v >= 10 + q[i]*c[j]) { printf "C quota %s, risposta %s EUR: pareggio %d EUR\n", q[i], c[j], v; break }
  # D) da quale importo il cliente incassa di piu' con noi (20%%) che con l'agenzia
  split("0.05 0.10 0.25 0.35 0.50", p, " "); split("0 0 0 230 230", mn, " ")
  for (k = 1; k <= 5; k++) { trovato = 0
    for (v = 50; v <= 100000; v++) { fa = p[k]*v; if (fa < mn[k]) fa = mn[k]; na = v - fa; if (na < 0) na = 0
      if (0.8*v > na) { printf "D agenzia %s%% min %s: noi meglio da %d EUR", p[k]*100, mn[k], v; trovato = 1
        for (u = v; u <= 100000; u++) { fa = p[k]*u; if (fa < mn[k]) fa = mn[k]; if (0.8*u <= u - fa) { printf " fino a %d EUR", u-1; break } }
        print ""; break } }
    if (!trovato) printf "D agenzia %s%% min %s: noi MAI meglio\n", p[k]*100, mn[k] }
}
