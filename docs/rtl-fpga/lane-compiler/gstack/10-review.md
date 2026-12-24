Esito: PULITO. 0 / 0 / 0 / 3

# gstack review completa, giro 8 del codice, su `lab/rtl-fpga/lane-compiler/` (24/12/2026)

Voti: critici / alti / medi / bassi. "Pulito" secondo la regola del progetto: zero critici e zero alti.
Skill `review` con tutti gli specialisti, applicati da me uno dopo l'altro (compito: nessun altro agente). Gli script di gstack non sono stati usati: niente telemetria, niente registro, niente `gstack-gate-diff`.
Rivisto `diff -r /tmp/fz-r7 /tmp/fz-r8` (5 file). Eseguita la cartella viva, uguale a `/tmp/fz-r8` all'inizio e alla fine (`diff -rq` vuoto). Prove mie in `/tmp/rv8a/`, un processo alla volta. MISURATO = programma eseguito; LETTO = solo file e riga.

**Risposta alle domande**
- **Scrive o costruisce un programma che calcola una cosa diversa dal chip?** Non ho trovato nessun caso. Nessun `CheckFailed` in 209 chip a caso, compresi i 105 su cui il giro 7 ne aveva visti 25.
- **I controlli dicono giusto un programma sbagliato?** Non ho trovato nessun caso: 1.826 guasti, 0 accettati sbagliati.
- **Rifiuta un chip normale che potrebbe compilare, oltre ai limiti dichiarati?** Non ne ho trovati. Un caso sta dentro un limite dichiarato, ma prima usciva (rilievo 2).
- **Il rapporto o `RISULTATI.md` dicono qualcosa di falso?** Non ho trovato frasi false nella parte già scritta. Un limite è detto in modo troppo vago (rilievo 2), un commento nel codice è vecchio (rilievo 3).
- **Una prova può passare senza provare niente?** Non ne ho trovate fra quelle cambiate: i guasti nuovi sul posto degli ingressi li vede `test_home_of_an_input_word`.

Non trovare un caso non prova che non ci sia: vale per le forme e le quantità qui sotto.

## Cosa ho verificato (MISURATO, salvo dove è scritto LETTO)
- **LETTO:** tutte le differenze; per intero `graph.py`, `compile_lane.py`, `verify_program.py`, `emit_v5.py`, `lane_registers.py`; P9 in `proofs.py`, metà di `mutations.py`, i test cambiati; piano, bozza e i due rapporti del giro 7. Di `CORSIA-v4.md` e `ISA-v4.md` solo le righe su cassetta, `XRCV` e ingressi.
- **`tests.py`:** 46 su 46. **`sources.py check`:** 71 file uguali.
- **Chip a caso di sette forme** (`diff.py`, semi 0-103: somme di controllo, banchi di registri, pipeline, scelte, somme larghe, stato in uscita; tori da 1 × 1 a 8 × 8; il 60% circa manda fuori anche il bus): 104 su 104 compilati, eseguiti 3 cicli contro l'interprete e uguali. Quelli piccoli, uno su cinque, anche nella macchina di riferimento.
- **I 105 chip del rilievo 1 del giro 7** (`tight.py`, 257-900 parole, 2-6 lettori sparsi): 105 su 105 escono giusti, 33 con parole mandate da un altro core (9.910 invii).
- **`homes` da sola** (`direct.py`): 611.647 casi a caso, 350.813 con tutti i posti occupati. Ogni parola ha una casa, nessun core ne ha più dei posti, il lavoro contato torna.
- **Programmi rovinati** su 15 chip con ingressi condivisi, 7 con la corsia (`spoil.py`): 1.826 guasti, 28 accettati, tutti con i risultati giusti.
- **P9:** 48 casi nuovi (24 di tutte le forme dal seme 800.000, 24 della sola forma `shared` dal 810.000): 0 falliti, 13 rifiuti con il motivo.
- **Giro 7 contro giro 8** sugli stessi chip: rilievi 1 e 2.

## Cosa NON ho verificato
- P1, P2, P3, P5, P6, P7, P8 e P9 intera: non rilanciate. P4: non la giudico.
- PicoRV32 e Rocket: non ricompilati da me, e i numeri della tabella 1 non li ho controllati. Ho visto solo che nei due chip nessuna parola di ingresso va dritta in uscita (`rk.py`): il rilievo 1 non li tocca.
- lr10, più di una FPGA, sintesi, circuito vero, i segnaposto fra @.
- `schedule.cpp`, `search.py`, `schedule.py`: non cambiati, non riletti.

## Rilievi

### 1. BASSO. Una parola di ingresso letta e anche mandata in uscita arriva spesso due volte: il programma è fino al 9% più lungo (MISURATO)
- **Dove:** `graph.py:34`, `homes`: `free = [...] if not sent[x] else ()`. Se la parola va anche in uscita, la casa si sceglie fra **tutti** i core, non fra quelli che la leggono. Allora servono due `XRCV`, uno nella casa e uno in chi legge, e il secondo non entra nel conto del lavoro.
- **Prova** (`alt.py`, senza corsia, stessi chip e semi; "provato" = la riga senza `if not sent[x] else ()`):

| Chip di `diff.py` | Giro 7 | Oggi | Provato |
| --- | --- | --- | --- |
| 44, banco 300 parole, 3 × 1 | 655 | 675 | 621 |
| 29, banco 500, 1 × 2 | 1.527 | 1.584 | 1.522 |
| 11, stato in uscita, 3 × 3 | 762 | 795 | 792 |
| 22, stato in uscita, 4 × 4 | 505 | 520 | 492 |
| 50, pipeline 300, 2 × 2 | 560 | 574 | 538 |
| 16, scelta fra 460, 3 × 1 | 536 | 540 | 510 |

- Su 22 chip senza corsia "provato" non è mai più lungo di oggi, ed è più corto in 14. Con la corsia, su 14 chip: 4 più corti, 9 uguali, 1 più lungo di 3 cicli. Sui 105 chip del giro 7 escono tutti e giusti anche così.
- **Effetto:** solo programmi più lunghi, mai sbagliati. Nel confronto con e senza corsia, su chip così, la corsia sembra un po' più utile di quello che è.
- **Correzione:** `free = [c for c in readers if room[c]]` per tutte le parole. Vanno poi cambiati i due casi con `sent` di `test_home_of_an_input_word`, la descrizione di `homes`, la regola di P4 "2. an input word stays in a core that reads it" e la frase di `PIANO.md` §3 punto 2.

### 2. BASSO. Il limite dei registri comincia a circa 512 parole lette da un core, e un chip che prima usciva adesso si rifiuta (MISURATO)
- **Dove:** `RISULTATI.md`, "Registri dei core normali": "molte centinaia di parole di ingresso... (visto con 1.187 parole lette da 20 posti)". L'esempio fa pensare a un limite più lontano.
- **Prova** (`grid.py`, senza corsia): 8 banchi di 600 registri che leggono lo stesso bus, su 3 × 3. Oggi `registers: core 2 needs (1038, 261, 0)`: 256 parole nella cassetta e 261 mandate da altri, quindi 517, con 256 registri di rete. Si rifiuta con i semi 1, 2 e 3. Il codice del giro 7 lo compilava: 3.000 cicli con il seme 1, 2.939 con i tre semi.
- **Quanto pesa:** sugli altri 14 chip della stessa griglia i due codici compilano e rifiutano gli stessi, e oggi sono uguali o più corti (fino a 2.235 → 1.779). Perché nel giro 7 uscisse non l'ho misurato (credo: parole mandate più piano). È basso perché il limite è dichiarato e il motivo scritto è vero.
- **Correzione:** nella bozza: "un core che da solo legge più di circa 500 parole di ingresso può essere rifiutato (256 posti e 256 registri di rete; visto con 517)".

### 3. BASSO. La descrizione in testa a `graph.py` dice ancora la regola vecchia (LETTO)
- **Dove:** `graph.py:4`: "one `XRCV` for each input word in each core that reads it". Adesso un core senza posto non ha l'`XRCV`, e la casa può essere un core che non legge la parola (rilievo 1). La stessa frase è in `PIANO.md`, riga di P2, "In ogni piano finale": lì vale solo perché i circuiti di P2 sono piccoli.
- **Correzione:** "one `XRCV` for each input word in its home core, and one in each other core that reads it and has a place".

## Rilievi del giro 7, uno per uno
| Rilievo | Stato |
| --- | --- |
| `09` 1: ingresso in uscita che perde il registro | **Risolto** (MISURATO): 105 su 105; il chip con il seme 100 di `bug.py` esce, 4.914 cicli. P9 `_shared` e il test hanno il bus in uscita |
| `09` 2: test che passa con il guasto | **Risolto** (MISURATO), con un test nuovo: con il guasto `test_home_of_an_input_word` non passa (`fault.py`). `test_input_words_that_many_cores_read` da solo passa ancora con quel guasto |
| `09` 3: P4 | **In corso,** non giudicato |
| `09` 4: motivo sbagliato a 10.880 bit | **Risolto:** la frase non c'è più, e il confine è detto "non cercato" |
| `09` 5: "costa minuti" | **Risolto** nella bozza e nel commento di `shortest_that_fit` |
| `09` 6: inoltro dal core più basso | **Risolto** (MISURATO, `via.py`): parte dalla casa. 1.000 parole e 4 banchi 2.093 → 1.479 cicli; 300 e 8 banchi 1.780 → 1.711. Il terzo chip, 600 e 8 banchi, è il rilievo 2 |
| `09` 7: copie di P4 senza limite | **Risolto** (LETTO): `limits` mette `RLIMIT_CPU` a due volte il limite, quindi non scatta prima del padre |
| `09b` B1: uscite che non dipendono dallo stato | **Dichiarato** fra i limiti, con il rimedio |

## Piano contro codice
| Punto | Stato |
| --- | --- |
| §3 passi 0-9 | FATTO; il punto 2 dice quello che fa il codice |
| §4 P4 | in corso, non giudicata |
| §4 P9 | FATTO, nove forme, con il bus anche in uscita |
| §4, gli altri | FATTO nel codice; numeri finali non ancora scritti |
| §7, riga 9 | vera: corretti, e B1 è fra i limiti |
| Fuori dal piano | niente |

## Specialisti
| Specialista | Esito |
| --- | --- |
| api-contract | niente: opzioni, file e campi del rapporto uguali. Cambia il testo di un rifiuto, ed è vero |
| cross-cutting | niente di grave: `min` in `homes` non resta mai senza scelta, perché il conto dei posti si fa prima |
| data-migration | non applicabile |
| maintainability | rilievo 3 |
| performance | rilievo 1 |
| reliability | rilievo 2 |
| security | niente: nessun comando o percorso nuovo preso da fuori |
| simplification | niente: il codice nuovo è più corto del vecchio. La correzione del rilievo 1 toglie ancora un caso |
| state-machines | non applicabile |
| targeted | "gate": letti a mano i test cambiati, vedi sotto. Soldi, accessi, segreti: niente |
| testing | niente: `homes` ha una prova a mano sua |
| testing-reliability | niente |

## Pre-Landing Review
PR type: application

Pre-Landing Review: 3 issues (0 critical, 3 informational)

- [INFORMATIONAL] (10/10) `graph.py:34` - parola letta e in uscita: due arrivi, programma fino al 9% più lungo
- [INFORMATIONAL] (10/10) `RISULTATI.md`, "Registri dei core normali" - il limite comincia a circa 512 parole; un chip in meno rispetto al giro 7
- [INFORMATIONAL] (10/10) `graph.py:4` - descrizione della regola vecchia

**AUTO-FIXED:** niente, revisione in sola lettura.
**NEEDS INPUT:** niente.
**Gate edits:** `gstack-gate-diff` non usato, letto a mano. Tre punti: un messaggio atteso cambiato perché il conto si fa prima, con numeri più precisi; `test_input_words_that_many_cores_read` ha condizioni in più, non in meno; quattro regole di P4 riscritte sul codice nuovo. Nessuno nasconde un errore che ho trovato.
**Voce esterna:** non lanciata da qui (compito: nessun altro agente).
**VERDICT:** pulito, zero critici e zero alti. I tre rilievi non bloccano.
