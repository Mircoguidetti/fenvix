# Giro 3 sul codice: gstack `review` e revisore esterno, `56415cf7..411a3e70` (25/12/2026)
gstack è clonato e non installato: `review` completa in modo degradato, con lo specialista che questa versione ha (`cross-cutting.md`). Il revisore esterno è un'altra istanza di Claude, nuova, con solo i file e la domanda. Riassunto dei due rapporti.

**gstack: PULITO, 0 CRITICO, 0 ALTO, 3 MEDIO, 4 BASSO. Revisore esterno: PULITO, 0 CRITICO, 0 ALTO, 2 MEDIO, 5 BASSO.** Nessun rilievo cambia un risultato già salvato. Tutti corretti nel commit che aggiunge questo file.

| Voto | Chi | Rilievo provato | Correzione |
| --- | --- | --- | --- |
| MEDIO | tutti e due | `collect_faults.py` toglieva una corsa interrotta anche se era già diversa prima dell'interruzione | si toglie solo se fino a lì era uguale, e si nomina sempre. Le due corse interrotte vere erano uguali |
| MEDIO | tutti e due | `defects.sh` riusava una costruzione già presente senza guardare di quale guscio era | ora si ferma se una delle quattro è di un altro guscio. Quelle vere sono tutte del guscio buono |
| MEDIO (esterno: BASSO) | tutti e due | la prova 6 poteva bocciare tempi giusti, per l'arrotondamento | un decimale in più, e il test usa numeri veri |
| BASSO | esterno | la prova 6 guardava se la macchina è libera solo all'inizio | `timing.py` scrive quanti processori hanno usato gli altri durante la misura, e si controlla |
| BASSO | tutti e due | l'impronta dei sorgenti del chip era scritta e non controllata | stesso nome, stessi sorgenti in tutti i file; nomi diversi, sorgenti diversi; un solo programma per banco |
| BASSO | gstack | dopo una corsa fermata e rifatta restavano due righe di verdetto | si toglie la riga solo se la corsa è stata fermata da fuori (uscita 124, 137, 143); un guscio caduto da solo resta |
| BASSO | gstack | `collect_faults.py` scriveva `ALL THE SAME` anche con corse mancanti, e usciva con 0 | ora ne pretende 32 |
| BASSO | gstack | `guard` scriveva l'errore dentro il file prodotto | ora sull'uscita degli errori |
| BASSO | esterno | `PASS 1a` non diceva che il confronto con le righe salvate è nella 3 | lo dice |
| BASSO | esterno | `runs.sh` non rifaceva una corsa uccisa da fuori | la rifà |

Rifatti con esito identico: 1a, 4a, 4b, i due file della prova 2, le impronte dei 4 chip, di tutti i programmi e dei due gusci. gstack ha anche provato 2.288 modifiche automatiche ai risultati giusti: passavano solo tempi, memoria, conteggi e le impronte dei chip (corretto sopra).

Dopo le correzioni: `check_results_test.py` 1 giusto e 63 sbagliati, tutti trovati (5 nuovi: altri sulla macchina durante i tempi, un altro chip nei tempi, un altro programma dello stesso chip, una copia confrontata con sé stessa, un altro chip negli ingressi a caso).
