# Risultati, giro 3: gstack `review` completa, tutti gli specialisti (commit 9dd662cf)
Riassunto fedele del rapporto. **Esito: PULITO.** 0 critici, 0 alti, 2 medi, 4 bassi. Nessuno cambia il 21% o il 4×. Gli specialisti li ha applicati lui, uno alla volta: non poteva lanciare altri agenti.
1. **MEDIO.** Il lettore nuovo è stato scritto prima della misura di dove va il tempo, e non era detto. Corretto: scritto nel §1.
2. **MEDIO.** Con i contatori accesi il totale del lettore nuovo sale del 5,7% senza attese, più del disturbo, e non era detto. Corretto: scritto nel §1.
3. **BASSO.** "Memoria fredda" data come causa certa. Prova sua, solo UVM, 22 agenti: 60,1 ms senza attese, 104,7 con, 79,1 con le attese e il processore tenuto occupato. Corretto.
4. **BASSO.** Le attese del nastro sono 30 ms, quelle vere circa 2 s. Prova sua con 300 ms: 176,1 e 162,7 ms, come con 30. Corretto.
5. **BASSO.** "Circa 4" µs per operazione è totale meno UVM; dalla somma delle voci viene 4,87. Corretto.
6. **BASSO.** Partenza data in istruzioni e non in durata. Scritto.

**Rifatto da lui:** guadagni e conto del 4×, 156 mediane delle voci, gli 8 nastri, `callgrind`, impronte.
**Non guardato:** corse con il motore vero, guasti del collegamento, `sum_test`, sbagli messi apposta e chip non rilanciati: confrontati solo i file.
