# Traduzione, giro 2: piano e codice (24/12/2026)

**Esito: PULITO per tutti e due.** Voti critici / alti / medi / bassi: `plan-eng-review` 0 / 0 / 0 / 4, `review` 0 / 0 / 2 / 3. Due istanze di Claude nuove, solo file e domanda; voti e prove sono i loro, la colonna "Dopo" è di chi ha corretto.
Skill gstack 1.114.1.0 (commit 225af30). I programmi `gstack-*` non sono installati e non sono girati; Codex non c'è. **Nessun difetto nel codice tradotto:** i rilievi sono nei documenti e nello strumento di confronto.

**Ordine diverso da quello chiesto:** la skill `plan-eng-review` intera è arrivata a codice già scritto. Prima del codice c'era stato solo il revisore esterno del piano (`10`). Non ha trovato niente che cambi il codice.

## Piano (`plan-eng-review`)
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| B1 | l'autoprova di `compare.py` rimetteva i nomi vecchi solo nei file C++ e SystemVerilog, non nei Python | fatta anche sui Python: 981 nomi rimessi, 0 non visti, 11 non provabili (la stessa parola è anche un'altra cosa nel file: li ferma il compilatore o Python). Il piano lo dice |
| B2 | nella tabella "Quando è riuscito" mancavano i banchi svegli e il guasto nel modulo per la shell | aggiunti, con gli esiti |
| B3 | `CONSEGNA.md` e `NOMI-inglese.md` dicevano ancora "non applicato" | riscritti |
| B4 | altri 5 documenti dell'archivio nominano lo scambio | detto nel piano; restano com'erano |

## Codice e documenti (`review`, con la lettura trasversale)
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | l'area in `RISULTATI-scambio.md` non era quella del file: LUT di logica 21.910, non 21.815 | numeri nuovi e causa principale, provata: [prove/yosys-nomi.txt](09-traduzione/prove/yosys-nomi.txt) |
| M2 | come B3 qui sopra | riscritti |
| B1 | `compare.py` non guardava il corpo della funzione aggiunta `seed_name`: con `return family;` diceva 0 problemi | la confronta con il testo rivisto; il caso è in `compare_tries.py`: 26 visti su 26 |
| B2 | `exchange-shell/PIANO.md` e `PROGETTO-scambio.md` citavano ancora `FNXS_CARTELLA`, `niente`, `acceso`, `fermo`, `attivo` | corretti |
| B3 | righe del banco: 1.920, non 1.912 | corretto |

**Fatto da lui:** codice vecchio contro nuovo a valori fissi, 29 corse e i 43 casi diretti: numeri identici. I generatori ridanno i file byte per byte.

## Giro 3: rilettura delle correzioni (revisore esterno nuovo)
**Esito: PULITO, 0 / 0 / 1 / 3.** Nessun difetto nel codice. Ha rilanciato `compare.py` (0 problemi) e `compare_tries.py` (26 su 26) e controllato le 575 coppie di `NOMI-inglese.md` contro il codice: tutte vere.

| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | `RISULTATI-scambio.md` §2 aveva ancora i lotti (31.036) e le riletture (75.445) dei core veri di prima; il file nuovo dà 31.028 e 75.792 | corretti |
| B1 | l'ordine dei due blocchi spiega la porta in più ma non tutte le 95 LUT: rimesso l'ordine, l'inglese dà 21.851, non 21.815 | scritto così |
| B2 | `valori-fissi-italiano.txt` unisce due corse e non lo diceva | detto in testa al file |
| B3 | in `NOMI-inglese.md` alcuni nomi hanno due traduzioni secondo il file | detto |

**Trovato da Claude dopo il giro 3.** Il paragrafo di M1 dava la colpa dei numeri diversi dei core veri ai valori di partenza di Verilator: era un'ipotesi scritta come causa. Una prova l'ha smentita: codice italiano e inglese con lo stesso core danno gli stessi numeri, e il codice inglese con il core di a4461ab7 ridà quelli del 23/12
(`09-traduzione/prove/core-di-prima.txt`). La causa è il core v4 cambiato dopo quella corsa. Corretti `RISULTATI-scambio.md` §2 e `CONSEGNA.md`.

## Giro 4: documenti finali (revisore esterno nuovo)
**Esito: PULITO, 0 / 0 / 0 / 1.** Ha rifatto il confronto con il comando di `CONSEGNA.md` (0 problemi) e controllato i 137 e i 91 guasti uno per uno e le somme del §2: tutto torna. Il basso: "cambiano di poco" non valeva per le riletture del gruppo `starts` (+17 %). Corretto con i numeri.
