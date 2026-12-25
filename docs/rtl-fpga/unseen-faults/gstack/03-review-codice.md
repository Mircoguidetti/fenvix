# gstack `review` sul codice, giro 2 (25/12/2026)

Skill gstack `review` 1.114.1.0, versione intera con tutti gli specialisti, fatta da un'istanza di Claude nuova sul commit 2a25014a. **Esito: NON PULITO, 0 critici, 2 alti, 2 medi, 3 bassi.** Nessun falso "uguale" di `hard_states` e nessun falso "non cambia niente" dei risolutori. Tutti corretti.

| Voto | Rilievo | Prova | Correzione |
| --- | --- | --- | --- |
| ALTO | il secondo conto (`verdicts.awk`) e `test_solvers.sh` non riconoscono "SEEN," con la virgola | 176 visti per `verdicts.py`, 0 per `verdicts.awk` | accettano le due forme; prova nuova su 100 elenchi inventati |
| ALTO | la prova contraria di `check_lr10.sh` non può fallire | 0 guasti visti su 20, uscita 0 | minimo 10 su 20 in ogni pezzo, scritto prima di guardare i risultati di lr10 |
| MEDIO | l'errore "borrow" di `test_hard_states.sh` è costruito ma mai provato, e con i guasti usati non si vede | stessi 136 visti su 199 | provato su 40 sottrazioni di cui qualcuno legge il riporto: ora si vede |
| MEDIO | `old_tests.sh`: due lavori usano lo stesso file | un guasto senza effetto risulta visto 1 volta su 3 | un file per lavoro |
| BASSO | un lr10 con impronta sbagliata è accettato alla seconda volta | uscita 1, poi 0 | impronte controllate sempre |
| BASSO | `merge.py` non sa di quale programma sono i pezzi | pezzi di due programmi: "EQUAL" | ogni pezzo porta l'impronta di programma e chip |
| BASSO | se cambia `motore.cpp` non si ricompila | con un `#error` dice ancora EQUAL | aggiunto all'elenco |

Provato senza trovare errori: 31.500 casi su 21 operazioni per il secondo risolutore, 520 per il primo, nessun errore di memoria (ASan, UBSan), nomi mai doppi nei due chip.
