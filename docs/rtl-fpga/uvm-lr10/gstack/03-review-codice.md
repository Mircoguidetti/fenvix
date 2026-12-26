# Codice, giro 1: gstack `review`, tutti gli specialisti (commit 5a2a43749)
Riassunto fedele. **Esito: PULITO.** 0 critici, 0 alti, 2 medi, 1 basso. Saltati: telemetria, Codex, Greptile, web, salvataggi; nessuna simulazione vera; specialisti letti in parte.
1. **MEDIO.** `six.sh` riusava un programma anche se il controllo contro il chip l'aveva bocciato: provato con un compilatore finto. Corretto: serve la riga EQUAL.
2. **MEDIO.** `cycles.sh` non passava `--transport 2032`, quindi non diceva che i cicli valgono solo se lo scambio dura 1.919. Corretto: due colonne in più e una riga nei limiti.
3. **BASSO.** Una parola di stato sbagliata toglieva lo stato morto e dava lo stesso un 4×. Corretto: solo `kept` e `dead`, e i conti usano solo `kept`.
