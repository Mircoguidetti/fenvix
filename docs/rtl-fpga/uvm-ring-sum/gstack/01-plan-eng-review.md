# Piano, giro 1: gstack `plan-eng-review` (commit af0622c2)
**Questo foglio è un riassunto.** Il testo intero del revisore non è stato salvato in tempo e non si può più recuperare; esito e rilievi sono quelli dati da lui.

**Esito: PULITO.** Critici 0, alti 0, medi 3, bassi 1.
- **Medio, costo.** La regola scritta metteva il costo della somma anche dalla parte di Verilator. Lo paghiamo solo noi. Corretto prima di misurare.
- **Medio, falso allarme.** Con la tabella di un bus piena (errore `CAPACITY`) una richiesta nuova copre una vecchia ancora da leggere, e la somma non torna senza che il collegamento abbia colpa. Corretto: da lì quel bus non si controlla più e lo si scrive nel log.
- **Medio, parola "sempre".** Alcune garanzie valgono solo se le parole da leggere restano le stesse. Testo ristretto.
- **Basso.** Le parole dei messaggi vietati lunghi più di 8 mancavano fra i limiti. Aggiunte.
