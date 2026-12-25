# Rilettura delle correzioni al codice, giro 3 (25/12/2026)

Un'altra istanza di Claude, nuova: solo i file cambiati e la domanda. Commit e5fdc183. **Esito: PULITO, 0 critici, 0 alti, 1 medio, 4 bassi.** Tutti corretti nel commit 115e3658.

| Voto | Rilievo | Correzione |
| --- | --- | --- |
| MEDIO | `merge.py` unisce pezzi con elenchi di guasti diversi ma con gli stessi nomi | la riga `files:` porta anche l'impronta dell'elenco, e deve essere uguale in tutti i pezzi |
| BASSO | `old_tests.sh`: se la copia guasta non si scrive, si prova quella di un altro guasto | ci si ferma |
| BASSO | `old_tests.sh`: un file del programma malformato contava come "visto" | ci si ferma |
| BASSO | `reach.sh`: un risultato vecchio restava se la prova nuova si fermava; una corsa a metà si poteva leggere come intera | il vecchio si toglie prima; le corse non finite non contano |
| BASSO | `test_hard_states.sh`: le prove di `merge.py` guardavano solo che si fermasse, non perché | ognuna vuole la sua frase; ha trovato subito un messaggio sbagliato (un pezzo mancante in fondo diceva "non sono della stessa corsa"), corretto |

Le prove su `hard_states` sono state rifatte tutte dopo queste correzioni (`results/test-hard-states.txt`).
