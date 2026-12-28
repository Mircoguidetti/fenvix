# gstack `review` completa, giro 2, sulle modifiche: 28/12/2026

Skill `review` con `--all-specialists`, sul commit `15ac520b` contro `cb017864`. **Esito: 2 critici, più rilievi medi. Corretti tutti nel commit `1a11bbbc`.** Nessun programma sbagliato.

| Voto | Rilievo | Che cosa ho fatto |
| --- | --- | --- |
| CRITICO | se il compilatore rifiuta un chip prima di aprire altri processi, invece del motivo esce un errore di Python (`cf.process`, `AttributeError`) | corretto; una prova fa partire quel rifiuto in un processo a parte |
| CRITICO | i nomi nuovi dei file nella cartella di lavoro rompevano `rich-instructions/same_values.py`, che legge `part{p}.pkl` | i nomi sono tornati quelli di prima; il controllo si fa sul contenuto |
| MEDIO | una FPGA che entra veniva finita di nuovo a ogni rifiuto dell'altra | finita una volta sola |
| MEDIO | `faults.py`, `tests.py` e `coverage_check.py` dicevano "tutto bene" anche senza niente da provare | una selezione vuota è un errore |
| MEDIO | un chip che non entra teneva in memoria tutte le disposizioni già provate | la memoria si libera |

Il codice corretto è stato riletto da due specialisti nuovi. Difetti che attraversano più file: nessun rilievo. Casi al limite: nessun rilievo, con circa 3.600 chip compilati, 251 passati da un rimedio, tutti con i valori giusti.
