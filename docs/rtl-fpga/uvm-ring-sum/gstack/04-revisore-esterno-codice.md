# Codice, giro 1: revisore esterno nuovo (commit 4599f7d3; solo file e domanda)
**Questo foglio è un riassunto.** Il testo intero del revisore non è stato salvato in tempo e non si può più recuperare; esito e rilievi sono quelli dati da lui.

**Esito: PULITO.** Critici 0, alti 0, medi 3, bassi 3.
I due revisori hanno scritto prove loro: insieme circa 38 milioni di cicli a caso senza un falso allarme prima di `CAPACITY`.
- **Medi:** mancava il guasto "un anello intero, somma compresa, al posto di un altro"; un guasto della somma non visto non contava come perso; una parola non sommata poteva essere scusata anche con la testata cambiata.
- **Bassi:** mancava un confronto fisso per i bus, un gruppo di 5 bit che la somma non vede mai, e un valore di partenza nella logica delle prove.
Tutti corretti.
