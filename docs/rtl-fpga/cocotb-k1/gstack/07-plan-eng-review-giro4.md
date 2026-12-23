# K1, piano: gstack `plan-eng-review`, giro 4 (23/12/2026)

Bersaglio: `docs/rtl-fpga/cocotb-k1/PIANO.md` (righe citate come r. N). Revisore nuovo, sessione non interattiva.
**Esito: PULITO (solo rilievi bassi). 0 CRITICI, 0 ALTI, 0 MEDI, 3 BASSI.** I rilievi del giro 3 sono corretti. Il metodo generato
funziona; mancano poche righe, da mettere prima del codice: senza, lo script si ferma alla prima corsa con tutto sano.
Non serve un giro 5 (r. 134). Scelte: "deciso da Claude, da rivedere".

## Cosa ha verificato / cosa NON ha verificato
- **`genera_controprove.py`**: le controprove di r. 104-118 fatte alla lettera, 244 in tutto, sugli esiti veri del giro 1. I giudizi li ho scritti io dal piano; `reg_pc` e il valore letto in Q9 sono segnaposto. Mancano Q4, Q6 e Q14.
- **Due corse corte** (3.000 cicli, chip) per C2: `test_c2.py`. Tutto in `/tmp/rev-k1-piano4-gstack/`.
- **NON verificato:** il codice di K1 e un guscio dopo G3 (non esistono); le corse intere non le ho rifatte.
- **La voce esterna della skill non è disponibile:** Codex non è installato. Non fatti: avvio della skill, telemetria, onboarding, registro delle revisioni, righe `REALITY`, file separato con il piano di prova.

## I rilievi del giro 3 sono corretti?
| Rilievo | Corretto? | Prova |
| --- | --- | --- |
| Un giudizio che dimentica un valore non si vedeva (gstack M1, esterno 1) | sì per gli esiti, restano fuori 3 controlli (B2) | firmware, `tutto`, `altre`, nomi e Vcycle: in Q1-Q3, Q5, Q5b, Q7, Q12 e Q13 ogni campo cambiato dà "non torna" |
| Vcycle e C4 a un altro commit (B1, esterno 2) | sì | numeri esatti, "almeno" tolto, messaggio chiaro (r. 42-44) |
| C3 dopo G3 (B1, esterno 3) | sì | 5 uscite una alla volta, nei due versi: fallisce sempre |
| Q5b, Q7, Q12 senza numero o senza posto (B2, esterno basso 1) | sì | 621.533, 1.000.001, "sul chip" (r. 70, 72, 76) |

## Rilievi
**B1. BASSO (fiducia 10/10). Con tutto sano, alcune controprove rispondono "torna" e lo script esce con 1.** R. 108-109: per "ogni
campo dell'esito [...] deve rispondere «non torna»". Ma in 4 prove il piano stesso accetta il campo cambiato:
- **Q8** (r. 73, "almeno una"): cambiata `altre`, `tutto` resta diversa, quindi torna. A un altro commit succede anche con `tutto`.
- **Q11 oggi** (r. 79): con le 5 `mem_la_*` in `OMIT` il guscio si confronta con 0; i 5 valori del chip non li guarda nessuno.
- **Q10** (r. 75): il valore di `reg_pc` sul chip; il guscio dà un errore, quindi non si confronta.
- **Q9 sul guscio**: la riga dei Vcycle non c'è, perché il guscio si ferma prima (log del giro 1), e il piano non dice che cosa volere.
- Simile: r. 93 vuole 621.533 "dove la tabella non ne dice un altro", ma Q15 ne fa 25 (log del giro 1) e non ha un numero.
- **Perché BASSO:** si vede alla prima corsa e non dà un falso sì. **Attenzione:** mettere `tutto` e `altre` di Q8 fra i campi "che non si giudicano" toglierebbe la controprova.
- **Rimedio:** in Q8 la controprova è una sola: dare tutte e due le impronte del chip, deve fallire (provato). Q9 vuole "nessuna riga", Q15 25. I valori del chip in Q10 e Q11 vanno nella lista dei non giudicati **solo quando** il guscio dà l'errore o l'uscita è in `OMIT`: dopo G3 tornano giudicati da soli (provato, Q11 con `OMIT` vuota: nessun falso errore).

**B2. BASSO (10/10). Tre controlli non sono nell'esito, quindi nessuna controprova li tocca.** R. 104-105 elenca i campi dell'esito:
non ci sono gli scambi e l'impronta del `.fnxm` di Q3 (r. 67), né il testo del log che serve a Q9 (r. 74).
- **Prova Q3:** gli esiti a 1 e a 2 FPGA sono identici. Un giudizio di Q3 che dimentica i due controlli "torna" con davanti il guscio a 1 FPGA, e le controprove non lo dicono.
- **Prova Q9:** in `results.xml` c'è solo "SimFailure Simulator shut down prematurely"; la frase del guscio sta nel log.
- **Perché BASSO:** la tabella li chiede già, serve anche uno sbaglio nel codice. Resta però il tipo di problema del giro 3.
- **Rimedio:** mettere nell'esito tutto ciò che un giudizio legge: scambi (controprova: 0, perché 92 al posto di 91 torna), impronte trovate nell'eseguibile (controprova: quella di 1 FPGA), frase del guscio nel log.

**B3. BASSO (10/10). C2, "e solo quella", può dare un falso errore.** R. 117, parole nuove di questo giro: cambiato un bit "deve
cambiare l'impronta che la contiene, e solo quella".
- **Prova:** `mem_valid` cambiato al ciclo 1.501 prima che lo veda il banco: cambia `tutto` **e** l'impronta del firmware, che contiene anche lei `trap`, `mem_valid`, indirizzo e dati (`banco.py`, `passo` e `accesso`).
- **Rimedio:** il bit si cambia solo nella copia che va nelle 7 impronte (`tutto`, `altre`, 5 `mem_la_*`), dopo che il banco ha avuto il valore vero; l'impronta del firmware non si conta. Scrivere che C2 gira sul chip.

## Le quattro sezioni della skill
**Portata:** accettata (5 file). **Architettura, prestazioni:** nessun problema. **Codice e prove:** B1-B3. **Guasto silenzioso:** solo
B2, se il codice dimentica quei controlli. **Fuori da K1:** G3, K2, segnali interni, causa di Q15. Lavoro in fila, niente da dividere.
- [ ] T1 (B1, B3): eccezioni con la loro condizione, C2 dopo il banco. [ ] T2 (B2): scambi, impronte e log nell'esito.

## GSTACK REVIEW REPORT
| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 4 | CLEAR (non registrata) | 3 bassi; 0 critical gaps |
| Outside Review | Codex | Independent 2nd opinion | 0 | unavailable | – |

- **OUTSIDE COVERAGE:** Codex non disponibile. **VERDICT:** ENG CLEARED, con B1-B3 da scrivere nel piano prima del codice.

NO UNRESOLVED DECISIONS
