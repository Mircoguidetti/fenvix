Esito: PULITO. 0 / 0 / 2 / 1

("Pulito": zero critici e zero alti. Ordine dei voti: critici / alti / medi / bassi.)

# Revisore esterno, giro 6 del codice, 24/12/2026

## Risposta alla domanda
1. **Può scrivere un programma che calcola una cosa diversa dal chip?** Non ho trovato nessun caso.
2. **I controlli possono accettare un programma sbagliato?** Non ho trovato nessun caso.
3. **Rifiuta un chip che potrebbe compilare?** **Sì** (M1): quando le stesse parole di ingresso sono lette da più core, le copie riempiono le cassette. Con una correzione piccola, provata, gli stessi chip escono giusti.
4. **Il rapporto dice cose false?** **Sì, un numero** (M2): `lane_instructions` non conta tutte le istruzioni della corsia, e in `RISULTATI.md` sta in un rapporto con un totale che invece le conta tutte. Cicli, seme, `isa` e `why_none` erano sempre giusti.

## Che cosa ho verificato
Script miei in `/tmp/rv6b`, un processo alla volta. Generatore e confronto miei (interprete del FNX-IR nel modo "tabella"). `07b` l'ho aperto solo dopo i miei rilievi. Dove non è scritto altro, la ricerca usa opzioni ridotte (`rounds=3, steps=6`), per fare più casi.

| Prova (MISURATO) | Quanto | Risultato |
| --- | --- | --- |
| Chip a caso (`fz.py`): 0-4 memorie con più porte, costanti lette e in uscita, la stessa parola in tante uscite, stato e ingressi in uscita; tori da 1x1 a 8x8, 1-3 semi, con e senza corsia. Macchina di riferimento **e** `fast_run.py` | 600 programmi, 6 cicli: uscite, registri, memorie | 0 diversi; 20 rifiuti, tutti "nessuna uscita dipende dallo stato" |
| Chip con 100-900 parole di ingresso, riempiti anche fino all'ultimo posto (`wide.py`), tutte e due le macchine | 94 programmi, 4 cicli | 0 diversi; 3 rifiuti, tutti M1 |
| Somme larghe che leggono 200-350 parole di ingresso (`relay.py`), tutte e due le macchine | 76 programmi, 24 con parole inoltrate da un altro core (da 1 a 94) | 0 diversi, 0 rifiuti |
| Opzioni vere (`rep.py`): lo stesso chip con più semi, poi solo il seme vincente con e senza `--no-lane` | 75 chip | 0 diversi; i due VCPL del rapporto sono uguali nei tre giri |
| Rapporto contro documento e parole: `vcpl`, `isa`, `instructions`, minimo fra le due strade e fra i semi, `why_none` solo quando manca un lato | 740 dei 770 programmi delle prime tre righe (in 30, senza corsia, un mio controllo sbagliato si è fermato prima della fine) | sempre vero |
| Programmi rovinati (`mut.py`): cicli, campi, istruzioni scambiate o tolte, numeri del documento | 3.542 guasti; 468 accettati ed eseguiti 4 cicli | 0 sbagliati. Escluso il campo `F`: messo a 2 viene accettato, il compilatore non lo scrive mai |
| Forme scelte a mano (`shapes.py`, `last.py`): 240 ingressi letti dalla corsia e anche in uscita, 700 parole dritte, solo costanti, senza stato, la stessa parola in 100-5.000 uscite | 20 programmi | 0 diversi; 2 rifiuti (B1) |
| PicoRV32, solo compilato, seme 1, 8x8 | 1 | 708 e 187 cicli, come in `RISULTATI.md` |
| `sources.py check` | 71 file | tutti uguali |

**LETTO:** `graph.py`, `compile_lane.py`, `verify_program.py`, `emit_v5.py`, `search.py`, `lane_registers.py`, `schedule.py`, quasi tutto `fast_run.py` e `schedule.cpp`, P2 e P9 in `proofs.py`; `modello_v5.py`, `carica4.py`, `calendario.py`; `README.md`, `RISULTATI.md`.

## Che cosa NON ho verificato
- `CORSIA-v4.md`, `ISA-v4.md` e `PIANO.md`: non li ho letti per intero (del piano solo alcune righe). Il contratto l'ho visto attraverso i modelli.
- `tests.py`, `mutations.py` e P1-P9: non li ho rilanciati e non ne giudico l'esito.
- Rocket, il firmware del PicoRV32, Verilator: non rifatti.
- La macchina di riferimento sui chip molto grandi: lì solo `fast_run.py`.

## Rilievi

### M1. MEDIO. Le parole di ingresso lette da più core riempiono le cassette, e il chip viene rifiutato anche se ci sta
**Dove:** `graph.py`, `receive` dentro `_add_inputs_and_outputs`. Ogni core che legge una parola se la mette nella propria cassetta finché ha posto, senza guardare se resta posto per le parole che nessuno ha ancora ricevuto. Quando le cassette sono piene di copie, la prima parola nuova ferma tutto.
**Prova:** `compile_lane.py /tmp/rv6b/canali.fnx --torus 2x1 --seeds 1 2 3`: 300 canali da 16 bit, letti da 2 banchi di accumulatori. Uscita 1, con tutti e tre i semi: `no core has room for one more input word: each has 256 places`. Il chip ha 302 parole di ingresso e la macchina 512 posti.

| Chip | Toro | Posti usati davvero | Oggi | Con la correzione |
| --- | --- | --- | --- | --- |
| 300 parole, 2 lettori | 2x1 | 59% | rifiutato | esce, 1.356 cicli (senza corsia) |
| 600 parole, 3 lettori | 2x2 | 59% | rifiutato | esce, 2.249 (senza corsia) |
| 300 parole lette da 16 registri | 4x4 | 7% | rifiutato | esce, 1.243 |
| 300 parole lette da 64 registri | 8x8 | **2%** | rifiutato | esce, 4.229 |

Rifiutati anche 1.500 parole con 2 lettori su 3x3 e 2.000 parole con 4 lettori su 4x4 (con la correzione non li ho provati). 900 parole con 3 lettori su 2x2 si rifiuta anche con la correzione, per i registri.
P9 non lo vede: nessuna delle sue otto forme ha tante parole di ingresso lette da più core. L'ultima riga della tabella è sotto il terzo che P9 usa per dire "rifiuto senza motivo".
`RISULTATI.md` dichiara "al più 8.160 parole in entrata": con parole lette da più core il limite vero è molto più basso.
**Correzione provata** (`patched.py`, `p2.py`, 5 righe): una parola già ricevuta altrove entra in una seconda cassetta solo se i posti liberi sono più delle parole che nessuno ha ancora ricevuto; se no arriva con un `SEND`, strada che c'è già. I programmi corretti passano tutti i controlli e sono uguali all'interprete. Aggiungere a P9 una forma con parole lette da più core.

### M2. MEDIO. `lane_instructions` conta meno istruzioni di quelle che la corsia esegue, e in `RISULTATI.md` si divide per un totale che le conta tutte
**Dove:** `compile_lane.py`, `compile_chip`: `lane_instructions=len(p.candidate.instructions)` conta solo le istruzioni del chip. `instructions` viene da `verify_program.py` e conta tutte le parole del programma, anche `SEND`, `XSEND` e scritture dello stato.
**Prova** (`piconum.py`, sul PicoRV32 in `/tmp/work9`; ricompilato, il rapporto è lo stesso): il rapporto dice `lane_instructions` 836 e `instructions` 2.972. Nel programma i posti della corsia hanno **1.250** istruzioni, di cui 346 `SEND` e 4 `XSEND`. `RISULTATI.md` §1 scrive "Istruzioni nella corsia / in tutto: 836 / 2.972", cioè 28%; con lo stesso metro sono 1.250 / 2.972, 42%. La riga del Rocket (2.564 / 19.340) è fatta allo stesso modo; il numero giusto non l'ho misurato.
Nei miei chip a caso, anche senza contare `SEND` e `XSEND`, i due conti erano diversi in 424 programmi su 600.
**Correzione:** contare in `verify_program.py` anche le istruzioni con core = corsia e scrivere quel numero, oppure chiamare il campo `chip_instructions_in_lane` e dirlo nella tabella. Poi correggere la riga in `RISULTATI.md`.

### B1. BASSO. La stessa parola in tante uscite parte tutta da un core solo
**Dove:** `graph.py`, `_place_free_outputs`: sceglie un core per ogni parola diversa, non per ogni copia. Una parola calcolata resta nel core che la fa.
**Prova** (8x8): 1 ingresso in 1.000 uscite, 1.027 cicli, con 1.000 `XSEND` in un core. 50 ingressi in 20 uscite l'uno, stesso numero di uscite: 126 cicli. Con 100 uscite: 127 cicli. Con 5.000 uscite uguali (costante o valore calcolato, 4x4) il chip si rifiuta: `a program of 5000 words, more than the 4096 of a core`, mentre `RISULTATI.md` dichiara 8.160 parole in uscita.
**Correzione:** per ingressi e costanti dividere le copie fra più core (un `XRCV` o una costante in più per core). Se non si fa, scriverlo fra i limiti.

## I rilievi del giro 5 (`07b`)
| Rilievo | Stato |
| --- | --- |
| M1: un core che legge più di 256 parole | **Risolto** (MISURATO): i chip `memone` rifatti da me escono, 575 e 541 cicli; 24 miei programmi con inoltro sono giusti. Resta il caso delle parole lette da più core: M1 qui sopra |
| M2: tutte le copie di un ingresso partono dal core che lo legge | **Risolto** (MISURATO): `addcast` da 512 bit su 2x2 `--no-lane` esce, 1.150 cicli; bus da 64 bit in 64 uscite, 91 cicli senza corsia (erano 295). Resta la parola singola: B1 qui sopra |
| B1: `why_none` sbagliato | **Risolto** (LETTO e MISURATO): adesso si scrive solo quando da quel lato nessun programma è passato |
| B2: messaggio senza consiglio | Il testo è cambiato e il caso di allora esce. Il messaggio di adesso, nel caso M1 qui sopra, fa credere che il chip non ci stia |
