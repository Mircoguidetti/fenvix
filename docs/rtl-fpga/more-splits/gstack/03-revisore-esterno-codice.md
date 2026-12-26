# Revisore esterno sul codice (26/12, 15:15 UTC, prima dei risultati della conferma)
Un'altra istanza di Claude, con solo i file e le domande. Giro 1: 0 critici, 0 alti, 3 medi, 2 bassi. Verdetto: **pulito**.

| Voto | Rilievo provato | Che cosa si è fatto |
| --- | --- | --- |
| MEDIO | `table.py` dava un verdetto anche se il lavoro di controllo (regola 2) mancava | ora si ferma e lo dice |
| MEDIO | `table.py` non diceva che una divisione con un seme mancante restava fuori dalla scelta | ora stampa quali semi mancano |
| BASSO | il verdetto usciva prima del controllo allo scambio 2.700 | il controllo si fa per primo, ai due scambi |
| MEDIO | `CANDIDATE.md` diceva 2.133-2.146 cicli: c'era anche un 2.107 (e la FPGA lenta fa 2.059-2.099) | corretto |
| BASSO | numeri di `CANDIDATE.md` di una versione vecchia di `choice-2.txt` | scritto a quale commit valgono |

**Rifatto da lui dai log, con un suo programma:** stessi cicli, stesse mediane e stessi guadagni di `table.py`. **Le 27 divisioni:** ogni registro, memoria e uscita c'è una volta sola, le 8 FPGA sono tutte usate; GitHub rifà le divisioni `time` e `time2` con la stessa impronta.
**Non controllato da lui:** `even-1-0.03` non è stata rifatta (37 minuti).
