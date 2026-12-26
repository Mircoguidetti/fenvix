# Risultati, giro 3: revisore esterno nuovo (commit 9dd662cf; solo file e domanda)
Riassunto fedele del rapporto. **Esito: PULITO.** 0 critici, 0 alti, 0 medi, 2 bassi.
1. **BASSO.** "Circa 4" µs per operazione contro 4,87 dalla tabella. Corretto.
2. **BASSO.** Tre punti del piano fatti in altro modo e non detti: prima e ultima fermata a parte, totale con contatori accesi e spenti, durata della partenza. Corretto: scritti tutti e tre.

**Rifatto da lui:** guadagni (13,21, 18,27 e 21,05%), conto del 4× con i due programmi, 156 mediane, nastri del chip a 22 core, `callgrind`; un ciclo che usa solo i registri rallenta del 3% dopo le attese. Letto tutto il confronto fra vecchio e nuovo lettore: nessun controllo tolto.
**Non guardato:** corse con il motore vero e chip non rilanciati; numeri presi da altre cartelle.
