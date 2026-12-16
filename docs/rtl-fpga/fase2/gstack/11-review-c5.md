# gstack review (full, --all-specialists): C5, coni fusi in LUT

- Skill: gstack `review` 1.111.7.0, "full review" con `--all-specialists`, 16/12/2026 (log
  `a8e96176-dcd9-4d97-a6c4-2ba893c0f599`). Diff `8c2df36..bc12cc7`: `compilatore/lut.py` (nuovo), `compila.py`
  (`lut=True` di serie, tabella nei core), `mgen.py` (`--senza-lut`), prove, guasti, risultati, `COMPILATORE.md`.
- Specialisti in due agenti: A (checklist, testing, testing-reliability, reliability, state-machines, targeted,
  security), B (checklist, maintainability, performance, api-contract, simplification, cross-cutting, data-migration).
  Codex non installato: revisore esterno = istanza nuova di Claude (solo file e domanda).
- Approvazioni dentro la skill: *deciso da Claude, da rivedere*; nessuna rientra nei casi 1-5.

## Giro 1
Pre-Landing Review: **0 CRITICAL** (A: 2 BASSI, 1 INFORMATIONAL; B: 1 MEDIO, 3 BASSI). Revisore esterno: **PULITO**,
0 rilievi. Rifatti da loro: 3 × 3.000 FNX-W a caso con un valutatore della LUT scritto dall'ISA (`isa.csv`), nessuna
differenza (5.684, 5.611, 5.718 coni fusi); 3.000 circuiti con 32, 2 e 1 voci (A), nessuna differenza; le tre prove
(17, 58, 275) e M-GEN piccolo (k = 32, VCPL 1.531), uguali ai file; ogni percentuale di "C5 fatto" ricalcolata;
`fondi` costa 0,29 s (piccolo) e 0,78 s (grande).

| # | Fonte | Rilievo | Azione |
|---|---|---|---|
| 1 | B (MEDIO) | la sezione in cima di `COMPILATORE.md` diceva ancora 15 prove, 48 guasti e "1.616 a k = 128, il k che sceglie la regola" | aggiornata: 17 prove, 64 guasti; oggi k = 32 e 1.531 (grande k = 64 e 1.847) |
| 2 | A (BASSO) | guasto "classi scelte per numero di coni" non preso (controesempio: 3 istruzioni tolte contro 2 con una voce) | caso aggiunto a `prova_lut_diretta` con `voci=1`; guasto aggiunto: preso |
| 3 | A (BASSO) | riporto controllato solo per `ADDC`: guasti su `SUBB` e `GETC` non presi | `Wr` provato anche con `SUBB` e `GETC`; due guasti aggiunti: presi |
| 4 | B (BASSO) | `fondi` fatto due volte riscrive la tabella e cambia le LUT vecchie senza errore | `fondi` si ferma (`ValueError`) se l'FNX-W ha già una tabella o una `LUT`; prova e guasto: preso |
| 5 | B (BASSO) | `voci` > 32 dà una tabella più lunga, che il modello rifiuta | `voci` fra 1 e 32, altrimenti `ValueError`; prova |
| 6 | B (BASSO) | guasti "origine dei valori tolti tenuta" e "origine non rifatta" non presi | `_controlla_origine` in `prova_lut_diretta` e `prova_lut_32_classi`; due guasti aggiunti: presi |
| 7 | A (INFORMATIONAL) | un cono si ferma al primo figlio che porta a 5 foglie, anche se dopo tornerebbe a 4 (esempio: 2 istruzioni tolte invece di 6) | è la regola del piano: scritto in "C5 fatto" come limite e voce B, non misurato su Rocket |
| 8 | B (osservazione) | "−30% delle parole" confronta k diversi; istruzioni tolte 14,0% e 14,7% contro il 16% del piano; "da k = 8" non vale per il grande | testo corretto in "C5 fatto" |
| 9 | esterno (osservazione) | "+2,5%" nella frase che dice "toglie" | testo corretto |

Dopo le correzioni (MISURATO, `risultati/compilatore.txt`): 17 prove, **64 guasti presi**, fase 1 35 casi e 275
compilazioni uguali (136 con la LUT, 510 coni fusi). Le correzioni vanno a un revisore nuovo (giro 2).
