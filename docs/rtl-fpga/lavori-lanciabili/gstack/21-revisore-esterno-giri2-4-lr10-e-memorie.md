# Revisori esterni, dal giro 2 in poi: lr10 con 97 core e innesto delle memorie (25/12/2026)

Ogni volta un'altra istanza di Claude, nuova, con solo i file e la domanda. Documento 1 = `../CONTROLLO-25-12-lr10-97-core.md`, documento 2 = `../CONTROLLO-25-12-memorie.md`.

## Primo di questi (documento 1: 0 / 0 / 1 / 3; documento 2: 0 / 1 / 1 / 1)
| Grado | Problema | Correzione |
| --- | --- | --- |
| **Alto** | doc. 2: `same.py` sul ramo comune passa anche con il compilatore rotto apposta ("9 stopped with the same message, 0 different"), perché il traduttore lì si chiama in un altro modo. Con il traduttore del commit 30076969 lo stesso errore dà 14 differenze | prova 2 riscritta: traduttore giusto nei due alberi, confronto con il ramo comune prima dell'innesto, "uguali" più di zero, guasto apposta |
| Medio | doc. 2: `stops.py --graft 3` vuole la cartella lasciata da `stops.py` intero | scritti i comandi |
| Medio | doc. 1: diceva che le memorie grandi aspettano, il documento 2 le fa partire | corretto |
| Bassi | macchine di GitHub oltre le 20; `machine.txt` che resta dopo un lancio fallito; `V4=` già pieno; prova con le memorie a zero non salvata | corretti; `faults_probe.py --zero`, 18 su 18 |

## Secondo (documento 1: 0 / 0 / 0 / 2, pulito; documento 2: 0 / 1 / 0 / 4)
| Grado | Problema | Correzione |
| --- | --- | --- |
| **Alto** | doc. 2: il cancello A passava con la modifica 2 riportata male. Tre errori messi nel compilatore: `rom_values.py` e `stops.py --graft 3` non ne vedono nessuno, `prove_circuits.py` tutti e tre (9, 2 e 5 sbagliati) | prova 0, con i tre guasti. In una copia con il traduttore di 30076969 e la modifica 7: 40 circuiti, 0 sbagliati, 26 secondi (provato dal revisore) |
| Bassi | dove va il traduttore; cartella delle prove del cancello B; `numpy` e `make`; file di GitHub Actions non nominati; due cartelle per la prova di `compile.sh` | corretti |

Confermato dal revisore: la correzione di `same.py` (4 uguali per il v4 con 1 FPGA, con 2 e per la corsia, 0 diversi) e `stops.py --graft 3` (61 casi, 0 errori).

**Metodo cambiato:** tre giri di fila hanno trovato lo stesso tipo di errore, una prova che passa con l'innesto rotto. Adesso i guasti da vedere sono scritti nel documento, e senza averli visti il cancello non si apre.

## Terzo, solo il documento 2 (0 / 1 / 3 / 2)
| Grado | Problema | Correzione |
| --- | --- | --- |
| **Alto** | all'innesto C la prova 0 rimetteva il traduttore vecchio, e la modifica 7 riportata non la provava nessuno | a C gira sull'albero vero, con i due guasti del traduttore |
| Medio | la prova 0 non passa dalle due strade nuove del compilatore (scambio acceso, seconda divisione) | circuiti in più |
| Medio | `graft_check.sh` saltava in silenzio i passi non raggiunti | finisce con errore; le modifiche riportate stanno in `ported/` |
| Medio | un `git pull` dopo ore di prove può portare cambi mai provati | si rifanno le prove 0, 2 e 4 |
| Bassi | la regola 4 citata senza dire da dove viene; unione con `host-v4` fallita e ignorata | corretti |

## Quarto, solo le correzioni del documento 2 (0 / 0 / 2 / 0, pulito)
| Grado | Problema | Correzione |
| --- | --- | --- |
| Medio | `graft_check.sh` ripartiva sempre dalla modifica 1: ai cancelli B e C non poteva passare | `APPLY` e `STEPS`, con i valori scritti per ogni cancello |
| Medio | un commit non scaricato contava come "joins" | si ferma subito e lo dice |

Le due correzioni sono provate: passo 3 con le modifiche di oggi, una modifica che manca, un commit che manca, e il cancello B su un ramo comune che ha già 1, 2 e 3.
