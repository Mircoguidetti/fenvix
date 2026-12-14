# T3 idea 3 (Oracle Java): secondo calcolo, in awk. Uso: awk -f T3_oracle_java.awk
# Prima mancava lo script (c'era solo l'uscita): rilievo M1. Riscritto e rilanciato; l'uscita coincide con il file
# T3_oracle_java_awk.out salvato prima.
# Cosa conta: canone annuo Oracle Java SE Universal Subscription (listino 1/3/2023 [T3015]) = dipendenti x prezzo
# mensile della fascia x 12, e il 25% del primo anno. Modo diverso dal Python: le fasce sono lette da una tabella
# scorsa dall'alto (prima fascia il cui minimo e' <= N), non cercate per intervallo; e c'e' il controllo
# indipendente con l'esempio stampato sul listino (28.000 x 6,75 x 12 = 2.268.000 $ [T3015 righe 47-48]).
# ATTENZIONE: e' un controllo dell'aritmetica e della lettura del listino, non un metodo con un ingresso diverso:
# per Oracle Java l'unico ingresso pubblico letto e' il listino stesso (il listino PMI, T3016, e' bloccato).
BEGIN {
  n = split("40000 5.25 30000 5.70 20000 6.75 10000 8.25 3000 10.50 1000 12.00 1 15.00", t, " ")
  split("500 1000 3000 10000 28000 45000", d, " ")
  for (i = 1; i <= 6; i++) {
    N = d[i]
    for (j = 1; j < n; j += 2) if (N >= t[j]) { pr = t[j+1]; break }
    c = N * pr * 12
    printf "%d: %d $/anno, 25%%=%d\n", N, c, c * 0.25
  }
  if (28000 * 6.75 * 12 != 2268000) print "ERRORE: non torna l'esempio del listino"
}
