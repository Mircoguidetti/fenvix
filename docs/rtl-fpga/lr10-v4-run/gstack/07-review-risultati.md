**Esito: pulito. 0 critici, 0 alti, 0 medi, 2 bassi.**

# gstack `review` sui risultati di `lr10-v4-run`, terzo giro (27/12/2026, commit `6e4856be`)

I rilievi di `06` e `06b` sono tutti corretti, uno (B4) solo in parte. Nessuna frase dà più per mancante una prova che un altro lavoro ha finito. Il risultato principale è confermato dai log.

**Come:** gstack `review` (`SKILL.md`, sezioni, `cross-cutting.md`, l'unica lista degli specialisti), a mano e in sola lettura, su `RISULTATI.md`, i log e `git diff 1a99ee83..HEAD`. Saltati: avvio, telemetria, domande, altri agenti, seconda voce, registro. Le corse non sono state rifatte: valgono i log. Un `git fetch --dry-run` ha contattato GitHub per errore: nessun ramo è cambiato.

## BASSO
**B1. §6, riga del periodo: "0 pause finché lo scambio sta nel limite, ... e sul circuito, dove però il primo ciclo di ogni partenza può averne". Sul circuito è vero solo a ingressi fermi.** È il resto di `06` B4.
- Controesempio, `lane-circuit/results/lr10-chip.txt`, 3 cicli di lr10 con ingressi nuovi a ogni ciclo: `Vcycles 1-3: ... 9569 cycles of the board, pauses 9 in 6693 cycles, the longest exchange 2240`. Il programma tollera 2.600, quindi lo scambio sta nel limite.
- Conto: a ingressi fermi 3 cicli ne costerebbero 3.838 + 2 × 2.152 = 8.142. Qui sono 9.569, cioè 1.427 in più: le pause non stanno solo nel primo ciclo.
- `../lane-circuit/RISULTATI.md` §1 lo dice: "Con ingressi nuovi a ogni ciclo ... ci sono pause". Il §3 di questo foglio dice "ingressi fermi", ma solo per i modelli.
- Basso perché lr10 qui lavora a ingressi fermi dopo il reset.
- **Correzione:** "e sul circuito, **a ingressi fermi**, dopo il primo ciclo di ogni partenza. Con ingressi nuovi a ogni ciclo le pause ci sono".

**B2. §6, prima riga: "Python: 1-8 FPGA ... Sul circuito e sul modello C++ i numeri provati sono 1, 2, 3, 4, 6 e 8: 5 e 7 no". Fa capire che in Python 5 e 7 sono provati. Non lo sono.**
- `lab/rtl-fpga/multi-fpga/tests.py:171`, la prova citata: `r.choice([1, 2, 2, 3, 4, 4, 6, 8])`. Rifatta la scelta per i 2.000 semi: 1, 2, 3, 4, 6 e 8 FPGA, mai 5 o 7.
- Le altre prove di quel file usano 2, 3 e 4 (riga 303), 2 e 3 (riga 853), 1, 4 e 8 (righe 440-445).
- Basso: 8 FPGA, il caso di lr10, è provato.
- **Correzione:** "In nessuno dei tre sono provate 5 e 7 FPGA".

## I rilievi del giro 2
| Rilievo | Oggi |
| --- | --- |
| `06` A1 e `06b` A1 (programma host con la corsia) | corretto nei due punti, e vero: `../host-lane/RISULTATI.md` prova 6, lr10 da 2.064 cicli, 10.000 cicli dal reset |
| `06` B1 (manca il log del 6 core) | corretto: `run5-host-today-none.txt`, 12.000 cicli uguali. Dopo quel commit il codice non è cambiato |
| `06` B2 (manca il log dei 300 chip) | corretto: `run5-random-1000-1299.txt`, `300 circuits, 0 wrong`; il chip 1233 è fra quelli |
| `06` B3 e `06b` B1 (minuti per ciclo) | corretto: nei 12 casi dei log da 2,4 a 3,75 minuti |
| `06` B4 (pause sul circuito) | corretto in parte: B1 qui |
| `06` B5 (date) | corretto |

## Ogni "manca", "non provato", "non fatto", contro i file di oggi
| Frase | Esito |
| --- | --- |
| Niente FPGA vera; 2.240 cicli visti sul circuito | vero |
| I programmi per 2.700 cicli non hanno fatto la corsa intera | vero: in `../more-splits/` e `../multi-fpga/` sono confrontati per 30 cicli, alcuni gemelli per 100 |
| Qui la corsia non è passata dal programma host; quello da 2.046 non ci è ancora passato | vero: `../host-lane/` ha provato solo quello da 2.064 |
| Il circuito della corsia qui non è provato; 12 cicli di lr10 di là | vero |
| Nessuna prova dei cambiamenti a macchina per `multi-fpga/` | vero: `grep -c multi-fpga` dà 0 in `coverage_check.py` e in `mutants.txt`, e quella cartella non ne ha di suoi. I 173 cambi riga per riga di `../host-lane/` sono sul nucleo del programma host |
| `PASSAGGIO.md` e `CONSEGNA.md` non aggiornati | vero: uno dice "A3 non parte da solo", l'altro "quando Mirco riapre"; ultimo cambio il 25/12 |
| 5 e 7 FPGA non provate | vero, ma vale anche per Python: B2 |
| 12.634 registri e memorie tolti; 19 segnali su 40; finestre nel primo 12% | vero |

`../lane-circuit/RISULTATI.md` §6 dice ancora che il programma host non accetta la corsia. È una frase vecchia di un altro foglio: qui non conta.

## Ricalcolato e giusto
- **Corse intere:** 491.400 cicli uguali in tutti e due i log, fine a 491.634, memoria uguale; 6.417 e 5.269 secondi, 77 e 93 cicli al secondo.
- **`compare_logs.py`:** 51 righe uguali fra i due programmi; uguali anche le 10 finestre e la prima corsa, con `--first`.
- **§3:** 0 pause al limite, almeno una con un ciclo in più, valori sempre uguali; 68.395 − 68.360 = 35.
- **§5:** 10 + 15 = 25 istruzioni viste, 3 + 9 = 12 dai soli bus; bit 10 su 10, 3 dai bus.
- **§7:** i conti sono quelli scritti nei rapporti.
- **`golden.txt`:** il compilatore vecchio non è cambiato dal 25/12, quindi i 753 casi valgono ancora.

**Non contato:** "10.000 cicli dal reset, tutto uguale" non dice a che cosa. Di là il confronto è con `fast_multi.py`, l'esecutore del compilatore, non con Verilator: due parole in più lo chiarirebbero.

**Gate edits:** nessuno. Il diff cambia solo fogli e due log nuovi; `gstack-gate-diff` non elenca niente. Nessun segreto e nessun pezzo di Verilog nel diff.
