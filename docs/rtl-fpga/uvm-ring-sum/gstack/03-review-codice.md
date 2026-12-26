# Codice, giro 1: gstack `review` completa, tutti gli specialisti (commit 4599f7d3)
**Questo foglio è un riassunto.** Il testo intero del revisore non è stato salvato in tempo e non si può più recuperare; esito e rilievi sono quelli dati da lui.

**Esito: PULITO.** Critici 0, alti 0, medi 2, bassi 4. Tutti sulle prove, nessuno sulla somma.
- **Medio.** `attach_engine.cpp` includeva il modello del motore dall'albero di lavoro e non dal commit fisso. I due file erano identici. Corretto, e `build.sh` lo controlla.
- **Medio.** Uno sbaglio messo apposta (tabella piena) si trovava solo con certi semi. Corretto: più semi, e corse da 300.000 cicli (`sum_mutants.sh`).
- **Bassi:** una corsa di zero cicli dava esito buono; i casi rari non avevano un minimo; uno sbaglio contava come trovato anche se il programma non partiva; un testo del piano.
