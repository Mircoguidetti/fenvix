# Revisore esterno sul codice, giro 2 (25/12/2026)

Un'altra istanza di Claude, nuova: solo i file e la domanda "prova a far mentire questi programmi". Commit 2a25014a. **Esito: PULITO, 0 critici, 0 alti, 7 medi, 3 bassi.** Tutti corretti.

| Voto | Rilievo | Correzione |
| --- | --- | --- |
| MEDIO | un'uscita scritta due volte al posto di un'altra non si nota (nel 3x3 vero i 43 nomi sono tutti diversi) | ci si ferma |
| MEDIO | i valori dei registri all'accensione non erano confrontati | confrontati prima del primo stato, copie comprese |
| MEDIO | `check_lr10.sh` al secondo lancio salta le impronte | come sopra, giro gstack |
| MEDIO | la prova contraria con zero guasti visti passa | come sopra |
| MEDIO | `merge.py` accetta il primo pezzo senza l'elenco dei guasti | confronta gli elenchi interi |
| MEDIO | `test_solvers.sh` passa anche se `verdicts.py` si rompe | vuole la frase giusta |
| MEDIO | errore "borrow" mai provato | come sopra |
| BASSO | secondo risolutore: i bit di memoria oltre la larghezza erano liberi, quindi qualche "cambia" era falso (13 casi inventati) | aggiunta la regola; sui 511 guasti veri nessuna risposta cambia |
| BASSO | primo risolutore: si rompe su un'istruzione che non arriva a nessun risultato | risponde "non cambia niente" |
| BASSO | `motore.cpp` e `stimulus.h` fuori dall'elenco di ciò che fa ricompilare | aggiunti |

Provato senza trovare errori: 662 programmi piccoli inventati, **2.249 guasti con effetto e 8.004 senza, nessun falso "non cambia niente"** nei due risolutori; `cone.h` su 3.548 guasti; `chip.h` contro l'interprete su 4.886 chip inventati; i due conti su 150 casi.
