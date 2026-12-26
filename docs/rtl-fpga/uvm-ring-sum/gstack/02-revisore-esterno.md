# Piano, giro 1: revisore esterno nuovo (commit af0622c2; solo file e domanda)
**Questo foglio è un riassunto.** Il testo intero del revisore non è stato salvato in tempo e non si può più recuperare; esito e rilievi sono quelli dati da lui.

**Esito: NON pulito.** Critici 0, alti 1, medi 1, bassi 1.
- **Alto.** Un gruppo di 13 bit sbagliati vicini, a cavallo fra la parola e la sua maschera, poteva passare, mentre il piano diceva che si vede sempre. Causa: i pezzi entravano nella somma in ordine diverso da come stanno in memoria. Corretto: ogni testata e ogni parola con la sua maschera entra dal bit più alto al più basso. `check_sum.py` rifà la prova.
- **Medio.** Lo stesso falso allarme con la tabella piena trovato da gstack.
- **Basso.** Testo sui limiti.
