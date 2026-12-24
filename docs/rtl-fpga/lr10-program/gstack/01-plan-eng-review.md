# plan-eng-review: `../PIANO.md` (24/12/2026)

gstack 1.114.1.0, commit 225af30, skill `plan-eng-review`. Gli script di gstack e Codex non sono installati: controlli fatti a mano; la seconda voce è un'altra istanza di Claude che vede solo i file e la domanda. Scelte: "deciso da Claude, da rivedere".

## Scope
Ambito fissato dal lavoro 1 di `LAVORI-24-12.md`: accettato, nessuna riduzione. Si riusano senza cambiarli convertitore, compilatore v4, modello C++ e script di A4.

## Architecture
Due forme confrontate per far entrare il programma:
| Forma | Pro | Contro |
| --- | --- | --- |
| A. Porta di carico durante il reset | va anche sulla FPGA vera, stesso Verilog nei due lati, nessun contratto cambia | qualche centinaio di cicli in più, chip con 3 ingressi in più |
| B. Scrivere la memoria del modello prima del via | nessun ciclo in più | l'host nella ISA scrive solo registri: sulla FPGA vera non c'è |

Scelta A.
```
mt-mm_N.hex -> run_model (motore.cpp) ----> uscite per ciclo -\
            -> run_verilator (FnxTop.sv) -> uscite per ciclo --> compare.py
FnxTop.sv -> FNX-IR -> compilatore v4 -> programma per 8 FPGA -> run_model
```
- [CRITICAL] (9/10) PIANO §2.2: il reset sincrono al posto di asincrono e il carico cambiano la partenza; senza un confronto con il Verilog originale si proverebbe un chip diverso. Chiuso con R2.
- [INFORMATIONAL] (8/10) PIANO §2.5: lo stato iniziale di Verilator va fissato a 0. Aggiunto.
- [INFORMATIONAL] (8/10) PIANO §2.4: uno stato ripreso con un altro programma darebbe un risultato falso. Aggiunta l'impronta.

## Code quality
- [INFORMATIONAL] (8/10) le modifiche al Verilog sono sostituzioni di testo: ognuna si ferma se il testo atteso non c'è una volta sola. Già nel piano.

## Tests
- [CRITICAL] (9/10) `compare.py` deve fallire su file corti, `test_done` mai arrivato e uscite ferme, se no è verde senza provare niente. Aggiunto.
- [INFORMATIONAL] (8/10) un guasto su una voce mai letta non si vede: si sceglie una voce letta. Aggiunto.
- Un motore riscritto per andare più in fretta va confrontato con `motore.cpp`: già nel §3.

## Performance
La velocità del modello su lr10 senza Python non è misurata: §4 la misura prima di fissare N. Uscite: circa 64 byte per ciclo, 29 MB per 451.524 cicli.

## NOT in scope
Vedi `../PIANO.md` §6.

## What already exists
`lr10-fnxir/` (conversione), `compilatore-v4/` (compilatore), `fase3/modello/` (modello e `corri.cpp`), `n4-memoria/a4/` (Verilator su lr10), `fase1/banco/` (stato di Verilator per nome).

## Failure modes
| Guasto | Come si vede |
| --- | --- |
| ChipTop non si converte | il convertitore si ferma; seconda strada nel §2.2 |
| la memoria da 64 KiB non sta | il compilatore si ferma con il motivo |
| il programma finisce a un ciclo diverso | R2 |
| la corsa lunga viene fermata | stato salvato e ripreso |

## Outside voice
`02-revisore-esterno.md`.

## GSTACK REVIEW REPORT
| Review | Runs | Status | Findings |
| --- | --- | --- | --- |
| Eng Review | 1 | CLEAR | 2 critical e 4 informational, tutti nel piano |
| CEO, Design, DX Review | 0 | non servono qui | nessun cambio di prodotto o di pagine |

**VERDICT:** ENG CLEARED, dopo il revisore esterno si può scrivere il codice.

NO UNRESOLVED DECISIONS
