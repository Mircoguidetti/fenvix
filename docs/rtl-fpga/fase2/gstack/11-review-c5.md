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

## Giro 2 (passata completa sul diff `8c2df36..d27e8e5`, specialisti e revisore esterno nuovi)
Pre-Landing Review: **0 CRITICAL**, 3 BASSI (INFORMATIONAL). Revisore esterno: **PULITO**, 0 CRITICI, 0 ALTI, 0 MEDI,
1 BASSO. Rifatti da loro: le tre prove e i 64 guasti; 1.600 circuiti a caso compilati con la LUT (2.080 coni fusi), tutti
uguali all'interprete; M-GEN grande (k = 64, VCPL 1.847), uguale al file; ogni numero di "C5 fatto"; tutte le
correzioni del giro 1 provate con un guasto.

| # | Fonte | Rilievo | Azione |
|---|---|---|---|
| 1 | specialisti (BASSO) | guasto "classi contate come coni più istruzioni" non preso: il caso del giro 1 (3 contro 2) dà pari | caso nuovo: un cono che toglie 4 istruzioni contro tre coni che ne tolgono 1 (5 contro 6 con il guasto); il primo tentativo non prendeva il guasto perché il cono si fermava a 5 foglie (il limite scritto in "C5 fatto"), ora la prova controlla anche i coni trovati (2, 2, 2, 5); guasto aggiunto: preso |
| 2 | specialisti (BASSO) | `mgen.py`: il cammino stampato senza la LUT (`Wc = W`) non era preso | `prova_mgen` controlla che il cammino stampato sia quello del programma (bilanciato, con o senza LUT) e che con la LUT sia più corto; guasto aggiunto: preso |
| 3 | esterno e specialisti (BASSO) | "coni di 1 foglia" scritto, ma nessuna prova lo aveva | caso `una` in `prova_lut_diretta`: `NOT(NOT a) | a` diventa una LUT con i quattro posti uguali, compilata e uguale all'interprete |

Dopo le correzioni (MISURATO, `risultati/compilatore.txt`): 17 prove, **66 guasti presi**. `lut.py` non è cambiato
in questo giro (solo prove), quindi i casi della fase 1 del giro 1 valgono ancora. Le correzioni vanno a un revisore
nuovo (giro 3).

## Giro 3 (passata completa sul diff `8c2df36..f0868f6`, specialisti e revisore esterno nuovi)
Pre-Landing Review: **0 CRITICAL**, 3 BASSI (INFORMATIONAL). Revisore esterno: **PULITO**, 0 CRITICI, 0 ALTI, 0 MEDI,
1 BASSO. Rifatti da loro: le tre prove (17, 66, 275), M-GEN piccolo (uguale al file); 12.000 FNX-W a caso con un
valutatore della LUT scritto da `isa.csv` (circa 13.800 coni, 0 differenze); 20.300 circuiti a caso compilati con la
LUT (19.472 coni fusi), tutti uguali all'interprete; ogni numero di "C5 fatto"; le correzioni del giro 2 con i loro guasti.

| # | Fonte | Rilievo | Azione |
|---|---|---|---|
| 1 | esterno (BASSO) | un cono senza foglie (XOR di sole costanti 0xFFFF, FNX-W scritto a mano) fa `IndexError`; dal flusso vero non si arriva (L13 piega le costanti, provato dai due revisori) | un cono senza foglie non si fonde; prova con l'FNX-W a mano; guasto aggiunto |
| 2 | specialisti (BASSO) | la prova "fondi non cambia l'FNX-W di chi chiama" non guardava `W.origine` (guasto `W2.origine = W.origine` non preso) | la prova confronta anche `W.origine`; guasto aggiunto |
| 3 | specialisti (BASSO) | `voci = 0` non provato | aggiunto alla lista dei casi che si fermano; guasto aggiunto |
| 4 | specialisti (BASSO) | `analisi/misura_bilancia_k.py` chiama `mgen` che ora ha la LUT di serie: non rifarebbe i numeri "C0 + C5a" | lo script passa `--senza-lut` |

Dopo le correzioni (MISURATO, `risultati/compilatore.txt`): 17 prove, **69 guasti presi**, fase 1 35 casi e 275
compilazioni uguali (136 con la LUT, 510 coni fusi). Le correzioni vanno a un revisore nuovo (giro 4).

## Giro 4 (passata completa sul diff `8c2df36..60475c6`, specialisti e revisore esterno nuovi)
Pre-Landing Review: **0 CRITICAL**, 2 BASSI (INFORMATIONAL). Revisore esterno: **PULITO**, 0 rilievi. Rifatti da loro:
le tre prove (17, 69, 275), M-GEN grande (uguale al file), 9.400 compilazioni a caso con voci 1, 2, 3 e 32 (10.281
coni fusi, nessuna differenza), ogni numero di "C5 fatto", le correzioni del giro 3 con i loro guasti; 32 guasti a mano
(23 presi, 6 equivalenti, 3 senza effetto su un chiamante vero, più i 2 qui sotto).

| # | Fonte | Rilievo | Azione |
|---|---|---|---|
| 1 | specialisti (BASSO) | l'unione dei 24 ordini delle foglie in una classe non era provata: senza, Rocket piccolo avrebbe 62 classi e 2.555 istruzioni tolte invece di 52 e 2.621, e le prove restavano verdi | caso nuovo in `prova_lut_32_classi`: (x & y) \| z scritto in due modi (due tavole, una classe) contro un'altra classe, con una voce (6 tolte contro 5); guasto "ordini delle foglie non uniti" aggiunto: preso |
| 2 | specialisti (BASSO) | `analisi/misura_bilancia_k.py` si fermava con un errore: `mgen` bilanciava sopra il bilanciamento dello script | lo script passa anche `--senza-bilancia`; rifatto su Rocket piccolo a k = 8: VCPL 2.827, come in `COMPILATORE.md` |

Dopo le correzioni (MISURATO, `risultati/compilatore.txt`): 17 prove, **70 guasti presi**; `lut.py` non è cambiato in
questo giro (solo prove e lo script di misura), quindi i casi della fase 1 del giro 3 valgono ancora. Le correzioni
vanno a un revisore nuovo (giro 5).

## Giro 5 (passata completa sul diff `8c2df36..cc6d45d`, specialisti e revisore esterno nuovi)
Pre-Landing Review: **0 rilievi** ("No issues found"). Revisore esterno: **PULITO**, 0 rilievi. Rifatti da loro: le
tre prove (17, 70, fase 1 identica riga per riga al file), M-GEN piccolo e `misura_bilancia_k.py` (2.827), uguali ai
file; `fondi` su Rocket piccolo e grande contro un valutatore della LUT scritto dall'ISA (12.864 e 35.968 controlli, 0
differenze); 3.000 programmi a caso (24.000 confronti, 0 differenze); 25 guasti a mano (12 presi, 9 equivalenti, 2
senza effetto su un risultato, 2 senza effetto). Osservazione non contata: le voci non usate della tabella non hanno
una prova che valgano 0 (nessuna LUT le legge, l'esecuzione non cambia).

**Esito: chiuso al giro 5, PULITO.** Giri: 5. Rilievi per giro (CRITICO/ALTO/MEDIO/BASSO): giro 1 0/0/1/5, giro 2
0/0/0/3, giro 3 0/0/0/4, giro 4 0/0/0/2, giro 5 0/0/0/0. Tutti i rilievi corretti, ognuno con una prova e un guasto
preso dove era una prova mancante.
