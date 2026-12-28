**Esito: PULITO. 0 critici, 0 alti, 0 medi, 1 basso.**

# Revisore esterno sui risultati, giro 4 (27/12/2026, commit `e6c6741c`)

**Quello che dice `RISULTATI.md` è vero e provato dai file di oggi, tranne un orario.** Anche lo stato degli altri lavori (§6) è giusto. La riga "Risultati, 4 | in corso" non è contata. I rapporti vecchi in `gstack/` li ho letti dopo essermi fatto la mia idea; `08-review-risultati.md`, di questo stesso giro, non l'ho letto.

## BASSO
**B1. §4: "Le prove della tabella sono del 26/12 mattina". Per la riga del chip a 6 core è falso: è pomeriggio.**
- La tabella dice 83.479 cicli con 3 serie di ritardi. Questo numero sta solo in `results/run2-six-host.txt`: lì la riga prima della prova è `Sat Dec 26 12:56:49 UTC 2026`, e l'ultima serie finisce 1.147 secondi dopo, circa alle 13:16 UTC.
- La corsa della mattina (`run1-six-host.txt`, dalle 08:53 UTC) si ferma a 83.400 cicli: `EQUAL: outputs at every one of 83400 cycles`.
- lr10 invece è davvero della mattina: finisce alle 10:03 UTC (`words-1-first-none.txt`).
- Basso: la conclusione resta vera, perché il programma host è cambiato alle 20:35 UTC (`1bcffa8f`), dopo tutte e due.
- **Correzione:** "sono del 26/12, prima delle 14 UTC".

## Rifatto da me, con il codice di oggi
`run_v4.cpp` ricompilato, 2 thread, fuori dal repository.

| Prova | Esito |
| --- | --- |
| lr10 senza corsia, lo stesso programma della corsa intera (`aeac6b71…`), dal reset per 20.300 cicli | `EQUAL at every cycle: the first 20000`; le impronte dei registri dei primi due blocchi da 10.000 sono quelle dei log (`296eef96…`, `ba3b49a2…`) |
| 6 core intero, con e senza corsia | 83.479 cicli, traccia identica byte per byte a quella di Verilator; impronte dei registri uguali fra i due programmi e a quelle nei log (`47e6bf39…`) |
| 30 chip a caso mai usati (semi 12000-12029) | 51 programmi, 0 sbagliati, 9 rifiutati dal compilatore |

## Ricalcolato dai log
| Che cosa | Esito |
| --- | --- |
| §1 | nei due log 491.400 cicli uguali, impronta `82d9bfda…` e memoria `bdb5fa17…` come in `expected.txt`; fine a 491.634. Tempi: 6.417 s e 5.269 s, cioè 1 ora e 47 e 1 ora e 28, 77 e 93 cicli al secondo |
| §1, i due programmi | `compare_logs.py`: 51 righe uguali. Uguali anche le 10 finestre e la prima corsa, con `--first` |
| §2 | 1.824 programmi + 176 rifiutati = 2.000. I 300 chip (1000-1299) e i 1.000 (2000-2999) sono diversi: 1.300 in tutto |
| §3 | 0 pause al limite, almeno una con un ciclo in più, valori sempre uguali; 68.395 − 68.360 = 35; da 1 a 14 pause per FPGA; 15.005 e 19.741 registri, 546 e 670 memorie |
| §4, oggi | 12.000 cicli del 6 core e 2.000 di lr10: come nei due log `run5-host-today-*` |
| §5 | istruzioni: 10 + 15 = 25 viste, 3 + 9 = 12 dai soli bus, 15 + 10 = 25 senza effetto. Bit: 10 su 10, 3 dai bus. lr10: 3 su 3 in tutti e due i programmi |
| Limiti dichiarati | 108.786 − 89.383 = 19.403 registri dopo il ciclo 80.000; finestre nel primo 12%; 27 blocchi dei bus su 50 uguali a quello prima; da 2,4 a 3,75 minuti per ciclo con i ritardi |

## §6 e gli altri lavori, sui file di origine
| Frase | Dove ho guardato | Esito |
| --- | --- | --- |
| 200 programmi con 2-4 FPGA, 200 con 1-8, mai 5 o 7 | `multi-fpga/tests.py` righe 171 e 627, `lane-circuit/compiled5.py` righe 34-39 | vero |
| circuito confrontato a ogni ciclo con il modello C++ | `core-v4/banco/rtl4.py`, `compiled5.py` | vero |
| lr10 da 2.064 cicli con la corsia nel programma host, 10.000 cicli, contro l'esecutore del compilatore | `host-lane/RISULTATI.md`, prova 6 | vero |
| 0 pause a ingressi fermi dopo il primo ciclo; pause con ingressi nuovi; scambio di 2.240 | `lane-circuit/results/lr10-chip.txt` | vero |
| 753 casi | `results/golden.txt`; il compilatore vecchio non cambia dal 25/12 | vero |
| 87 guasti | contati in `multi-fpga/faults.py`: 87 | vero |
| nessun cambiamento a macchina per `multi-fpga/` | `coverage_check.py` non la nomina, e la cartella non ha una prova sua | vero |
| manca la `review` di gstack sul codice di `multi-fpga/` | la cartella `gstack/` e il §7 del suo `PIANO.md` | vero |
| `PASSAGGIO.md` e `CONSEGNA.md` fermi | "A3 non parte da solo", "quando Mirco riapre" | vero |
| `words-1` tenuta; 2.142 cicli per lo scambio da 2.700 | `more-splits/RISULTATI.md` | vero |

Nel §7 i conti dei giri chiusi sono quelli scritti nei rapporti.

## Che cosa non ho rifatto
- Le corse intere di lr10, le finestre con i ritardi, i guasti, `golden.py`, il programma host: valgono i log.
- "0 sbagliati" e "171 con la corsia" di `lane-circuit`, e "87 visti su 87" di `multi-fpga`: nel repository c'è il foglio e il codice della prova, non il log della corsa. Li ho letti, non ricontati.
