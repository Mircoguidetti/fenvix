**Esito: pulito. 0 critici, 0 alti, 0 medi, 1 basso.**

# gstack `review` sui risultati di `lr10-v4-run`, quarto giro (27/12/2026, commit `e6c6741c`)

I rilievi di `07` e `07b` sono tutti corretti. Ogni riga del §6 è vera, riletta sui file degli altri lavori. Resta una data sbagliata nel §4, senza effetti.

**Come:** gstack `review` (`SKILL.md`, sezioni, `cross-cutting.md`, l'unica lista degli specialisti), a mano, su `RISULTATI.md`, i log e `git diff 6e4856be..HEAD`. Saltati, come chiesto: avvio, telemetria, rete, domande, altri agenti, seconda voce, registro. Le corse non sono state rifatte: valgono i log. La riga "Risultati, 4 | in corso" non è contata.

## BASSO
**B1. §4, "Le prove della tabella sono del 26/12 mattina": vero per lr10, non per il 6 core.**
- La riga del 6 core dice "tutti: 83.479, con 3 serie di ritardi". Quei cicli sono solo in `run2-six-host.txt`: `EQUAL: outputs at every one of 83479 cycles`, 3 volte. L'ora stampata subito prima delle 3 corse è `Sat Dec 26 12:56:49 UTC 2026`, e durano 19 minuti: primo pomeriggio.
- La corsa della mattina (`run1-six-host.txt`, `08:53:01 UTC`) si ferma a 83.400 cicli.
- lr10 è giusto: `words-1-first-none.txt`, dalle 09:23 alle 10:03 UTC.
- Basso: il codice è cambiato dalle 20:35 UTC (commit `1bcffa8f`), quindi "prima del cambio" resta vero per tutte e due.
- **Correzione:** "sono del 26/12, prima di sera".

## I rilievi del giro 3
| Rilievo | Oggi |
| --- | --- |
| `07` B1 (pause sul circuito) | corretto e vero: con ingressi fermi 1 pausa in una corsa da 1 ciclo e 1 in una da 10; con ingressi nuovi 9 pause in 3 cicli (`lane-circuit/results/lr10-chip.txt`) |
| `07` B2 e `07b` B1 (5 e 7 FPGA) | corretto e vero: `multi-fpga/tests.py:171` e `:627`, `compiled5.py:36-39`, `check_random.py:171`: nessuna lista ha 5 o 7 |
| `07`, "non contato" (uguale a che cosa) | corretto e vero: `host-lane/lr10.py` confronta con `multi-fpga/fast_multi.py`, "the executor of the compiler" |
| `07b` A1 (`review` di gstack su `multi-fpga`) | corretto e vero, vedi sotto |
| `07b` M1 (che cosa è cambiato, e quando) | corretto: modello, caricatore e programma host, la sera. Resta la parola "mattina" (B1) |

## §6, riga per riga, sui file di origine
| Riga | Esito |
| --- | --- |
| Ogni ciclo uguale all'interprete | vera. `../../multi-fpga/RISULTATI.md` §4: 2.000 circuiti su 1-8 FPGA e 200 sul circuito; nel codice quei 200 hanno 2, 3 o 4 FPGA. `../../lane-circuit/RISULTATI.md` T3: 200 programmi, 171 con la corsia, 1-8 FPGA. Il codice confronta circuito e modello a ogni ciclo, e i valori con l'interprete |
| Caricatore e limiti | vera. Senza corsia: i log del §4 dicono "accepted by the loader in Python" e "loaded by the host program". Con la corsia: `../../host-lane/RISULTATI.md`, lr10 da 2.064. Il programma da 2.046 in `host-lane` e `host-v4` non c'è |
| Periodo | vera. Sul circuito 2.152 cicli per ciclo, quelli del compilatore. Le due prove a caso chiedono zero pause dopo il primo ciclo con ingressi fermi |
| Senza le opzioni nuove | vera: `golden.txt`, 753 uguali. "Oggi" è il 26/12 (commit `7b639638`); il compilatore vecchio non cambia dal 25/12, quindi vale ancora |
| Prove, guasti, cambiamenti a macchina | vera: 87 guasti nella lista di `multi-fpga/faults.py`, 87 visti nel foglio. `multi-fpga` compare 0 volte in `coverage_check.py` e in `mutants.txt`, e quella cartella non ha una prova sua |
| Revisioni | vera: in `multi-fpga/gstack/` i 3 rapporti di gstack sono 2 `plan-eng-review` e 1 `plan-ceo-review`; gli altri 8 sono di revisori esterni. Cercato in tutte le cartelle `gstack/` di `docs/rtl-fpga`: nessuna `review` di quel codice |
| Risultati, `CONSEGNA.md`, foglio | vera: `PASSAGGIO.md` "A3 non parte da solo: aspetta il via di Mirco"; `non-finito/CONSEGNA.md` "quando Mirco riapre". Ultimo cambio il 25/12 |
| "Restano tre cose" | vera: sono le tre righe non chiuse |

## Ricontrollato e giusto
- **Frasi nuove del §4:** `run5-host-today-none.txt` 12.000 cicli e `run5-host-today-lr10-none.txt` 2.000 cicli, tutti e due `EQUAL`, con registri e memorie. Dal commit della prima corsa a oggi in `lab/` sono cambiati solo log: è il codice di oggi.
- **Corse intere:** 491.400 cicli uguali in tutti e due i log, stessa impronta, fine a 491.634, memoria uguale. `compare_logs.py` rilanciato: 51 righe uguali.
- **§3:** 0 pause al limite, almeno una con un ciclo in più, valori sempre uguali; 68.395 − 68.360 = 35.
- **§7:** i conti sono quelli scritti nei 14 rapporti. I tre alti dei risultati sono `05b` A1, `06` A1 (lo stesso di `06b` A1) e `07b` A1: "due dette mancanti e una detta fatta" è giusto.

**Gate edits:** nessuno. Il diff cambia un foglio, due rapporti e un log; `gstack-gate-diff` non elenca niente (`listed=0`). Nessun segreto e nessun pezzo di Verilog nel diff.
