# Sintesi di prova, giro 4: gstack `review` completa, `--all-specialists` (23/12/2026)

**Esito: PULITO** (0 CRITICI, 0 ALTI, 0 MEDI), 3 BASSI. Istanza di Claude nuova, specialisti fatti uno per uno, `e4584ddb..20cfc500`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: prove ridotte del core e della CL, rapporti, regola, comandi AWS, 4 casi della macchina finta, un pezzo di Yosys; 14 guasti suoi nel core (7 presi, 5 innocui secondo la sua analisi, 2 nei sospetti) e 10 nei rapporti (8 presi, 2 senza effetto).
- NON verificato: Vivado e AWS veri; le liste intere. Dei testi più lunghi della skill (specialisti da metà "maintainability", alcune parti di `full-workflow.md`) ha seguito i temi, non il testo intero: lo ha dichiarato lui.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| B1 | in `RISULTATI-core-v4.md` una frase sulla corsa dei guasti non è più vera | corretta |
| B2 | il costo della decisione è detto solo nel caso migliore: con gli `XSEND` sparsi 387 contro 381 | scritti tutti e due |
| B3 | un commento di `fnx4_per_cl.sv` dice DT solo per la raccolta | corretto |

Sospetto che resta: togliere la regola "in scolo si buttano i lotti non di stato" non si vede con la sua lista ridotta.
