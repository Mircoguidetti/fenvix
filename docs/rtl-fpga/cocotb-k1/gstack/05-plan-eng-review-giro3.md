# K1, piano: gstack `plan-eng-review`, giro 3 (23/12/2026)

Bersaglio: `docs/rtl-fpga/cocotb-k1/PIANO.md` (righe citate come r. N). Revisore nuovo, sessione non interattiva.
**Esito: NON PULITO. 0 CRITICI, 0 ALTI, 1 MEDIO, 2 BASSI.** I rilievi del giro 2 sono corretti. Il metodo delle controprove è
giusto, ma così com'è scritto non controlla la cosa più importante. Basta una riga in più. Scelte: "deciso da Claude, da rivedere".

## Cosa ha verificato / cosa NON ha verificato

- **Due corse corte mie** (3.000 cicli, 18 uscite: chip, e guscio del giro 2 con le `mem_la_*` sbagliate) e un programma, `controprove.py`, che ridà le controprove agli esiti veri del giro 1. Tutto in `/tmp/rev-k1-piano3-gstack/`.
- **NON verificato:** il codice di K1 e le sue controprove (non esistono: i giudizi del mio programma li ho scritti io seguendo il piano); il rilancio dopo G3 (non esiste). Non ho rifatto le corse intere dei giri 1 e 2.
- **La voce esterna della skill non è disponibile:** Codex non è installato. Non fatti: telemetria, onboarding, registro delle revisioni, righe `REALITY`, file separato con il piano di prova.

## I rilievi del giro 2 sono corretti?

| Rilievo | Corretto? | Prova |
| --- | --- | --- |
| Q11 accettava le `mem_la_*` sbagliate dopo G3 | sì | con l'impronta a ogni ciclo tutte e 5 vengono diverse dal chip, anche `mem_la_read` in ritardo, che con il vecchio conto dava lo stesso 142.618. Con `SENZA` vuota lo 0 non è più accettato |
| Q14 passava con il chip davanti | sì | r. 91-92: 621.533 Vcycle anche per Q14 |
| Vcycle legati al commit | sì nella tabella, no in C4 | vedi B1 |
| Scrittura sulle `mem_la_*`, `tutto` del secondo test, regola di Q15, da dove viene cocotb | sì | r. 80-82, 76, 87-89, 117 |

## Rilievi

**M1. MEDIO (fiducia 10/10). Nessuna controprova si accorge di un giudizio che dimentica i valori.** R. 100-101: "ogni giudizio è una funzione [...] deve dire «non torna» ogni volta".
- **Perché:** C1 e C4 fanno fallire le prove per la riga dei Vcycle, C5 per il nome del test. C2 guarda come si calcola l'impronta, non chi la giudica. C3 riguarda solo Q11. Nessuna cambia firmware, `tutto` o `altre`.
- **Prova:** ho dato C1, C4 e C5 a Q2, Q5 e Q13 con gli esiti veri. Un giudizio che dimentica `altre`, uno che dimentica `tutto` del secondo test di Q13, e perfino uno che non guarda **nessun** valore (solo nomi e Vcycle): per tutti lo script dice che va tutto bene. Il guscio rotto `FNXG_ROTTO`, dato a Q2 con un giudizio senza `tutto`, "torna".
- **Lo stesso per i fallimenti attesi:** r. 95 vuole il messaggio giusto, ma nessuna controprova dà a Q7, Q9, Q10 o Q12 un fallimento con un messaggio diverso.
- **Rimedio (consigliato): C6, un campo sbagliato alla volta.** Per ogni prova si cambia un solo valore atteso (i 6 del firmware, `tutto`, `altre`, vecchie e nuove di Q14, ognuna delle 5 di Q11, il messaggio dei fallimenti attesi; in Q13 per tutti e due i test): ogni volta "non torna". È un ciclo solo, senza corse nuove. Provato per firmware, `tutto` e `altre`: trova i buchi, e con il giudizio completo non dà falsi errori.

**B1. BASSO (10/10). A un altro commit C4 può fermare lo script con un guscio sano.** R. 41-42: Q2 "almeno 621.533"; r. 109: "un Vcycle in meno: ogni prova [...] deve fallire".
- **Prova:** se G3 porta Q2 a 700.000, uno in meno fa 699.999, che è ancora "almeno 621.533": Q2 torna, C4 dice errore. Non provato che G3 cambi il conto. Anche C3 dice "gli esiti di oggi": dopo G3 quelli veri sono giusti e Q11 passerebbe.
- **Rimedio:** in C4 dare a Q2 621.532, e alle altre il loro atteso meno uno. In C3 mettere a 0 le `mem_la_*` apposta. Scrivere che a un altro commit Q3, Q4, Q6, Q8, Q10, Q11 e Q14 vogliono lo stesso numero di Q2 (con G3 è da ricontrollare: il conto potrebbe dipendere da quando il test scrive gli ingressi).

**B2. BASSO (9/10). "Il numero giusto" di Vcycle non è scritto per tutte, e su Q5b C4 si contraddice già oggi.** R. 69: Q5b "deve
fallire, e solo per il numero di Vcycle"; r. 92: "con il numero giusto".
- **Prova:** Q5b vera ha 621.533. Con 621.532 (C4) fallisce ancora solo per i Vcycle, quindi Q5b torna e C4 dà un falso errore.
- Q7 fa 1.000.001 Vcycle (log del giro 1), non scritto. Q12 non dice dove gira: sul guscio, senza test, la riga dei Vcycle non esce (log del giro 1, `g1-niente`) e C1 non vedrebbe differenze.
- **Rimedio:** Q5b vuole esattamente i Vcycle di Q2 (621.533); Q7 1.000.001; Q12 sul chip, come in K0.

## Le controprove prendono quello che dicono?

C1, C4 e C5: sì per riga dei Vcycle e nomi, no per i valori (M1). C2: sì, provata a tavolino su tutte e 18 le uscite (primo e ultimo
bit, tre cicli): l'impronta cambia sempre. C3: sì oggi. Gusci rotti veri: sì, con gli esiti del giro 1.

**Le quattro sezioni della skill.** Portata: accettata (5 file). Architettura e prestazioni: nessun problema. Codice e prove: M1,
B1, B2. Guasto silenzioso: M1. Fuori da K1: G3, K2, segnali interni, causa di Q15. Lavoro in fila, niente da dividere.
- [ ] T1 (M1): aggiungere C6. [ ] T2 (B1, B2): numeri di Vcycle per prova, C3 e C4 validi a ogni commit, Q12 sul chip.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 3 | ISSUES OPEN (non registrata) | 3: 1 medio, 2 bassi; 1 critical gap (M1) |
| Outside Review | Codex | Independent 2nd opinion | 0 | unavailable | – |

- **OUTSIDE COVERAGE:** Codex non disponibile. **VERDICT:** NOT CLEARED, eng review required: correggere M1; B1 e B2 insieme.

NO UNRESOLVED DECISIONS
