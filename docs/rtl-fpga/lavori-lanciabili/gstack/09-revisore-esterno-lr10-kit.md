# Revisore esterno: controllo dopo lr10 e il kit di Verilator (24/12/2026)

Ogni giro è un'altra istanza di Claude, nuova, che ha avuto solo file e domanda, in sola lettura.

## Giro 1: 0 critici, 0 alti, 5 medi, 5 bassi. PULITO
| # | Rilievo | Correzione |
| --- | --- | --- |
| M1 | con un giro solo un dato privato perso non si vede; i tempi erano su un giro | almeno 2 giri nelle prove 1, 3 e 4; tempi riscritti |
| M2 | il lavoro non è nella tabella di marcia e i suoi ingressi non sono sul ramo: due eccezioni non dette | dichiarate, con la regola 3 di Mirco |
| M3 | la regola 4 su GitHub Actions non è scritta nel repository, e `CLAUDE.md` dice il contrario | il suo contenuto è nel testo di incarico |
| M4 | la soglia del 10% sta dentro il rumore; mancava il limite dei 4 thread | coppie, macchina libera, soglia oltre lo scarto fra corse uguali; limite scritto |
| M5 | `faults.py` e `esegui_grande.py` leggono file diversi | trappola aggiunta |
| B1 | l'avvio a mano di GitHub Actions non funziona da questo ramo | file che fa partire la corsa |
| B2 | altri script accettano solo `mt-mm` | trappola aggiunta |
| B3 | mancava `--ogni 10` | aggiunto |
| B4 | "gruppo" usato in due sensi | "etichetta" e "riga della cache" |
| B5 | `check_paths.py` saltava percorsi di cartelle che ormai esistono | salta solo quelle che mancano |

**Verificato e giusto:** programma da 548 byte, corsa UVM con 97 core, numeri della consegna di lr10, indirizzi con 64 KiB, comportamento di `compare.py`, dipendenze di L1, V1, Q2 ed E2, nessun conflitto di file. Nella tabella non ha trovato altri lavori gratis sbloccati.

## Giro 2: 0 critici, 0 alti, 2 medi, 7 bassi. PULITO
| # | Rilievo | Correzione |
| --- | --- | --- |
| M1 | `traffic.S` finisce con `sw`: il confronto a 64 bit si fermerebbe anche su un chip giusto | trappola aggiunta: `sd` |
| M2 | dividere le prove su più macchine può rendere pubblico il programma compilato | vietato nel documento e nel testo di incarico |
| B1 | "riga della cache" sbagliato (errore della correzione B4 del giro 1) | "gruppo (set)" |
| B2 | anche `check_memory.py` è legato a `mt-mm` | aggiunto |
| B3 | su GitHub Actions mancano i commit fissati | `fetch-depth: 0` |
| B4 | elenco "Legge" incompleto | aggiunti `SimRAMLoadHex.sv` e `traffic_model.svh` |
| B5 | "come fa il banco UVM" non era esatto | precisato |
| B6 | nel testo di incarico mancava la regola 3 | aggiunta |
| B7 | `check_paths.py` saltava percorsi senza dirlo | ora li stampa |

**Verificato e giusto:** cartelle nuove assenti, corsa UVM, numeri di lr10, trappole, tempi, attese contro `works.csv`, correzioni del giro 1.
