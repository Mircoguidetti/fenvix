# 17 — plan-eng-review sul progetto N5, giro 3 (`PROGETTO-n5.md` dopo le correzioni del giro 2)

- **Skill:** gstack `plan-eng-review` (commit gstack `c2a5f2a`, letta da `/tmp/gstack/plan-eng-review/`: `SKILL.md`,
  `sections/preamble.md`, `sections/review-sections.md` letta tutta (1.788 righe), `sections/checklist.md`,
  `manifest.json`). Fatta a mano da un'istanza di Claude (revisore), 18/12/2026. Gli script `gstack-*` non ci sono
  (`~/.claude/skills/gstack` non esiste): dove la skill li chiama ho scritto "script assente" e ho fatto il passo a mano.
- **Bersaglio (fisso):** `docs/rtl-fpga/n5-clock/PROGETTO-n5.md`, sha256 `503755dc…4524c628`, commit `9d2a25d`
  (correzioni del giro 2: `git diff 304562b 9d2a25d`).
- **Contesto letto:** rapporti 15 e 16; `PROVA-DIVISORE.md` (inizio); `controllo-piano/CONTROLLO.md` r. 265-301;
  `contratti/FNX-IR.md` (§1-§2, note, limiti); `lab/rtl-fpga/fase1/banco/` (`verilator.py`, `confronto.py`,
  `vlib.cpp`); `lab/rtl-fpga/fase1/fnxir/converti.py` (S8c-bis, `main`); `test/test_banco.py`.
- **Prove:** solo in `/tmp/er17/` (`d9/`, `p1/`, `t0/`, `cg/`, `x/`, `somma/`). Strumenti: `source
  /home/claude/strumenti/ambiente.sh` (Verilator 5.054, CIRCT firtool-1.165.0). Le due copie di Verilator sono
  compilate **con le opzioni del banco** (`--vpi --public-flat-rw`; copia 0 `--x-initial 0 --x-assign 0`, randReset 0;
  copia 1 `--x-initial unique --x-assign 1`, randReset 1, come `verilator.py` r. 71 e `test_banco.py` r. 69-70).
- Nessun file del repo è cambiato tranne questo rapporto. Niente commit.
- Ai punti di approvazione ho scelto la raccomandazione: ogni scelta è segnata **"deciso dal revisore, da rivedere"**.

## Esito in breve

**PULITO: 0 critici, 0 alti provati; 2 medi, 2 bassi.**

Cosa regge (provato):
- **Calendario con 0 ≤ FASE < PERIODO/2 e clock a 0 prima del tick 0:** controllo esaustivo (periodi pari 2..128,
  2.080 coppie periodo/fase, due modi): livello 0 a t = -1, primo fronte = salita al tick FASE, calendario periodico
  dal tick 0, 0 errori. Contro Verilator con le opzioni del banco, modello D3 + D6 + D11 confrontato **in modo stretto
  con la copia 0 a ogni tick**: **0 fermate in 90 corse** (10 calendari con fasi fino a PERIODO/2 - 1, 3 semi, 3 lunghezze
  del reset iniziale, impulsi di reset ai tick attivi).
- **"Reset a 0 prima del tick 0" e controllo del guscio:** con `rst_n` = 1 prima del primo `eval` e 0 al tick 0 il
  modello sbaglia al tick 0 (3 semi su 3); con `rst_n` = 0 prima del tick 0, 0 differenze (3 su 3). Con tutto a 0 prima
  del primo `eval` Verilator non vede fronti **con qualsiasi opzione** (provate 3 compilazioni): la condizione è giusta e
  basta, e il controllo del guscio la fa rispettare.
- **D12 fuori dalla v1:** il convertitore di oggi si ferma con un messaggio su `seq.clock_gate` (FIRRTL) e su `assign gclk
  = clk & en` (Verilog). La v1 non dà risultati sbagliati sulle porte di clock con abilitazione.
- **Banco D9, guasti al primo tick attivo e dopo:** i guasti "reset senza fronte", "fronte perso", "fase sbagliata" al
  primo tick attivo e un registro sbagliato dal tick attivo 40 si vedono **se "tick 0" vuol dire "primo tick attivo"**.

Cosa non regge del tutto (MEDIO, si correggono dentro T4/T5 senza cambiare l'architettura):
- **M1:** se "il tick 0" di D9 si legge come tick base 0 (come nel resto del piano), quando nessun clock ha un fronte al
  tick 0 (tutte le fasi ≥ 1, ammesse) il primo confronto ha già la maschera P1 e il guasto "reset senza fronte" **non si
  vede** (3 calendari su 3).
- **M2:** dopo il primo tick attivo la maschera P1 copre i registri con reset finché non arriva un fronte vero del loro
  dominio: proprio la finestra dove lavora D6. Un errore di D6 in quella finestra (guasto messo apposta: registro `e`
  aggiornato con R invece di `e_ora`) **non si vede** sul chip `c3`; sul chip `c` si vede solo per un bit fortunato. Il
  rimedio R2(a) del giro 2 (confronto diretto con la copia 0 sui chip senza X) è stato ridotto al solo tick 0.

## Cosa ho verificato / cosa NON ho verificato

**Verificato (programma, oggi, in `/tmp/er17/`):** calendario esaustivo; 90 corse strette contro la copia 0; i fronti
falsi della copia 1 al primo `eval`; M1 (c3, 3 calendari, 2 letture); M2 (guasto `e_da_R` su c3 e su c, 3 letture);
la condizione del reset prima del tick 0 (3 + 3 corse); il primo `eval` con 3 compilazioni diverse (B1); il convertitore
fermo su `seq.clock_gate` e su `clk & en`; il totale delle stime (programma, due modi); un caso con `'bx` al tick 0
(nessuna fermata falsa: CIRCT dà 0 come la copia 0).

**NON verificato:**
- Come sarà scritto davvero il banco D9 (non esiste): le prove usano un banco a mano in C++ e Python che segue il testo
  di D9, non `confronta()`; la regola "copia 1 dal tick 1" con `confronta()` non cambiato è fattibile con un involucro
  sulla copia 1 (lettura del codice, `confronto.py` r. 147-191), non l'ho provata.
- Se `dpretet/async_fifo` passa il confronto stretto con la copia 0: non provato con Verilator (il piano non sa ancora se il FIFO passa
  il convertitore dopo il reset, PROGETTO r. 26). Letto il codice (`/tmp/pub/async_fifo/rtl/*.v`): nessun `'bx`; i registri hanno
  tutti reset asincrono; l'unica sorgente di X è la memoria `mem` senza reset (`fifomem.v` r. 26), che parte da 0 nella
  copia 0 (`--x-initial 0`) e in FNX-IR (`FNX-IR.md` r. 28). Quindi il rimedio R2 si può usare anche lì (lettura).
- Altri valori `'bx` dove CIRCT sceglie un valore diverso da 0: provato un solo caso.
- La ricerca sul web (Search check): non fatta perché non serve (Aside assente; tutti i rilievi sono su misure fatte qui).

## Passi della skill fatti (in ordine)

| Passo della skill | Fatto | Note |
|---|---|---|
| Scope gate | Sì | bersaglio nominato dal chiamante (eccezione 2): niente menu |
| Preamble `gstack-skill-start` | Script assente | modo degradato: sessione lanciata da un altro agente; niente telemetria |
| Shared preamble `e9d45b034bd7` | Letto | |
| Brain Context | Script assente | nessun digest |
| Aside / ricerca web | Aside assente | nessuna ricerca: "Search unavailable — proceeding with in-distribution knowledge only." Nessun rilievo dipende dal web |
| Design Doc Check | Script assente | "No design doc found" |
| Prerequisite Skill Offer (`/office-hours`) | Saltato | sessione lanciata da un agente (la skill lo salta) |
| Review record e write policy | Sì | file del rapporto = questo file (chiesto dal chiamante) |
| Prior Learnings | Script assente | domanda cross-project: B (solo progetto), deciso dal revisore, da rivedere; non salvata. Applicato a mano il "learning" proposto nel rapporto 15 (`verilator-primo-eval`): confermato e precisato (B1) |
| Retrospective learning (`git log`) | Sì | 3 commit sul piano (`eb8d595`, `304562b`, `9d2a25d`), nessun revert. Area che si ripete per il terzo giro: il tick 0 nel banco |
| Confidence Calibration + Pre-emit gate | Sì | ogni rilievo con riga citata e prova |
| Scope Challenge A (reality rows a mano) | Sì | `gstack-plan-reality` script assente |
| Scope Challenge B (complessità) | Sì | scatta (≥ 8 file, ≥ 2 classi nuove) |
| Scope Challenge C | Sì | |
| Sezioni 1-4 | Sì | |
| Outside Voice | Non disponibile | `gstack-config` assente; Codex non installato (`which codex`: niente); nessuno strumento Agent/Plan in questa sessione |
| TODOS.md | Sì | il file non esiste; proposte non salvate |
| Approval readiness, Required outputs, rapporto finale | Sì | |
| Review Log, dashboard, `gstack-review-read` | Script assente | campi scritti sotto come **non salvati** (Report-back) |
| Learning hooks | Script assente | proposti sotto, non salvati |
| EXIT PLAN MODE GATE | Controlli 1-4 sul file; 5 non soddisfatto (script assente) | non in plan mode: niente ExitPlanMode |

## Scope Challenge

### A. Valutazione

**Cosa esiste già:** convertitore v0 (si ferma oggi su clock generati e porte di clock con abilitazione, provato),
interprete v0, banco `confronta()` con P1 (maschera ricalcolata a ogni ciclo dai valori delle due copie,
`confronto.py` r. 151 e 187), compilatore della fase 2 che legge solo v0. Nessun codice N5 nel repo (solo
`lab/rtl-fpga/n5-clock/prova-divisore`).

**Minimo che serve:** le correzioni del giro 2 sono piccole e giuste (fase < P/2, guscio fermo, D12 fuori). Manca solo
una regola di confronto del banco che copra tutta la finestra del tick 0 (M1, M2).

**Complessità (STIMATO dal testo):** circa 11 file nuovi o cambiati (`fnxir2/` con `Fnx2`, `Convertitore2`,
`Interprete2`, `abbassa.py`, `calendario.py`, banco a più clock, `tick_da_fronti`; contratto v2; `converti.py` per D7;
test), 4 classi nuove. Il cancello B scatta.

**Search check:** nessun modello nuovo di architettura in questo giro. Tecnica [Layer 1].

**TODOS:** `TODOS.md` non esiste. **Distribuzione:** nessun artefatto da pubblicare.

**Reality rows (a mano, script assente).** Premesse nuove o cambiate del giro 3 (8 premesse, unverified=1):

| Premessa del piano | Stato | Prova |
|---|---|---|
| D2: con FASE < P/2 la formula dà 0 a t = -1, calendario periodico, primo fronte = salita (r. 43-44) | VERO | esaustivo, 2.080 casi, 0 errori |
| D2: "in Verilator un clock messo a 1 prima del primo `eval` dà comunque una salita" (r. 41-42) | VERO solo con `--public-flat-rw` | B1: senza, nessun fronte |
| D6: con clock e reset a 0 prima del tick 0 lo schema è giusto (r. 86-87) | VERO | 90 corse strette, 0 fermate |
| D6: reset a 1 prima del tick 0 → lo schema sbaglia (r. 87-88) | VERO | 3 semi su 3, differenza al tick 0 |
| D9: copia 1 con fronti falsi al primo `eval` (r. 106-107) | VERO | `S -1 3 5 7 254 255 255 11` nella copia 1 |
| D9: tick 0 stretto con la copia 0 + guasti al tick 0 → il banco vede gli errori del tick 0 (r. 108-114) | IN PARTE | M1, M2 |
| D12: oggi il convertitore si ferma (r. 127) | VERO | `g1.fir` e `v1.v`: "clock generato: non supportato in v0" |
| 4 aziende IA su 13 con più clock | RIPORTATO | `aziende-ai/ANALISI.md` r. 469; dato di fondo non verificabile da qui |

```
REALITY: premise-table finding 8 premesse, 1 vera solo in parte (D9), 1 imprecisa (D2), 1 riportata (unverified=1) docs/rtl-fpga/n5-clock/PROGETTO-n5.md:108
REALITY: already-done pass nessun codice N5 nel repo oltre prova-divisore; git log 9d2a25d lab/rtl-fpga/n5-clock/
REALITY: surface-check pass confronta() ricalcola la maschera a ogni ciclo dalle due copie, nessun parametro per il ciclo 0 (si fa con un involucro) lab/rtl-fpga/fase1/banco/confronto.py:151
REALITY: binding-decisions finding le porte di clock con abilitazione erano nel compito approvato e escono dalla v1 senza un sì di Mirco scritto docs/rtl-fpga/controllo-piano/CONTROLLO.md:274
REALITY: numbers pass totale 9,5-12,25 g rifatto in due modi docs/rtl-fpga/n5-clock/PROGETTO-n5.md:146
REALITY: deferred-asks finding il rimedio R2(a) del giro 2 (confronto diretto con la copia 0) è stato ridotto al solo tick 0 docs/rtl-fpga/n5-clock/gstack/15-plan-eng-review-progetto-giro2.md:282
REALITY: pr-count pass nessuna PR prevista docs/rtl-fpga/n5-clock/PROGETTO-n5.md:4
```
`PLAN_REALITY`: script assente; controllo a mano: 7/7 righe del livello 1 presenti.

### B. Complessità (cancello scattato)

- Tagli proposti: nessuno (nessun danno concreto che li giustifichi).
- Domanda di struttura (`plan-eng-review-structure`): A) **Original arrangement** (Fnx2, Convertitore2, Interprete2,
  abbassa, calendario, banco: 6 moduli, 4 classi) — B) Smaller arrangement (calendario dentro abbassa: 5 moduli, ma
  Interprete2, banco e guscio dovrebbero importare abbassa). Raccomandazione A: il calendario ha 4 chiamanti.
  Pending remedies non decisi qui: R1-R4.
- **Scope record:** feature answers: nessun taglio; structure: A (deciso dal revisore, da rivedere); accepted scope:
  piano com'è; pending remedies: R1-R4 (decise sotto).

### C. Rilievi della Scope Challenge

Premesse non vere del tutto: D9 (M1, M2), D2 (B1); scelta vincolante: D12 (B2). Esito: **scope accepted as-is**
(MODE: FULL_REVIEW).

## Rilievi con voto e prova

Formato della skill: `[GRAVITÀ] (confidenza) file:riga — descrizione`. Voto del progetto: CRITICO/ALTO/MEDIO/BASSO.

### M1 — MEDIO — "il tick 0" di D9 letto come tick base: con nessun fronte al tick 0 il guasto del tick 0 non si vede

`[INFORMATIONAL] (confidenza: 9/10) docs/rtl-fpga/n5-clock/PROGETTO-n5.md:108-109 — "quindi il tick 0 si confronta in
modo stretto solo con la copia 0 (nessuna maschera P1 al tick 0), e la copia 1 entra nella maschera dal tick 1"`.

Nel piano "tick" è il tick base (D2 r. 39-40, D9 r. 111 "A ogni tick base reale"). Ma il banco confronta solo ai tick
**attivi** (un ciclo di `confronta()` = un tick attivo; Interprete2 "a ogni tick attivo", D8 r. 98). Con
0 ≤ FASE < P/2 un calendario può non avere fronti al tick 0: basta FASE ≥ 1 per tutti i clock (es. un solo clock
`--clock clk=4@1`). Allora al tick base 0 non c'è nessun confronto, e il primo confronto (tick 1) ha già la maschera.
La copia 1 ha preso il reset al primo `eval` (fronte falso), quindi un modello che resetta subito è uguale alla copia 1
proprio sui bit diversi dalla copia 0: tutti mascherati.

Prova (MISURATA, `/tmp/er17/p1/c3b.py`, chip `c3.v`: `a` con reset attivo basso su `clka`, `b` con valore iniziale su
`clkb`, `o = a`; `rst_n` = 0 dall'avvio fino al tick 9; 2.000 tick; due copie con le opzioni del banco):

| Calendario (Pa Fa Pb Fb) | Primo tick attivo | Guasto "reset senza fronte", lettura "tick base 0" | Lettura "primo tick attivo" | Guasto dal tick attivo 40, tutte e due le letture |
|---|---|---|---|---|
| 8 3 2 0 | 0 | FERMO al tick 0 | FERMO al tick 0 | FERMO al tick 64 |
| 8 3 4 1 | 1 | **NON FERMO** | FERMO al tick 1 (`o`: modello 0x3, copia 0 0x0, copia 1 0x3) | FERMO al tick 107 |
| 8 2 6 1 | 1 | **NON FERMO** | FERMO al tick 1 | FERMO al tick 138 |
| 4 1 4 1 | 1 | **NON FERMO** | FERMO al tick 1 | FERMO al tick 161 |

Senza guasto: 0 fermate in tutte le 8 corse. Sul chip `c` (più registri) lo stesso guasto si ferma anche con la lettura
"tick base 0", ma solo per il bit 2 dell'uscita `o1` (copia 0 0x0, copia 1 0xfb: bit 2 uguale nelle due copie): bit
fortunato, come nel rilievo A2 del giro 2.

Perché MEDIO e non ALTO: tocca solo le prove (nessun risultato sbagliato nel prodotto), solo i calendari senza fronte al
tick 0, e solo se si legge "tick 0" alla lettera; il rimedio è una parola. Rimedio (R1): in D9 scrivere "il **primo tick
attivo** (ciclo 0 del confronto) si confronta in modo stretto solo con la copia 0; la copia 1 entra nella maschera dal
secondo tick attivo", e mettere fra i guasti al tick 0 un calendario senza fronte al tick 0 (es. `8 3 4 1`).

### M2 — MEDIO — la maschera P1 copre la finestra del tick 0 fino al primo fronte vero: un errore di D6 lì non si vede

`[INFORMATIONAL] (confidenza: 9/10) docs/rtl-fpga/n5-clock/PROGETTO-n5.md:109-111 — "Limite scritto: i registri toccati
da un fronte falso della copia 1 restano mascherati finché un fronte vero li riallinea (per un reset attivo basso: il
primo fronte del suo dominio con il reset attivo)"`; `:113-114` — "Guasti messi apposta al tick 0 (...) per provare
che il banco li vede".

Il limite è scritto, ma la finestra mascherata (dal secondo tick attivo al primo fronte del dominio del reset) è
**proprio** quella dove lo schema D6 decide se un reset partito senza fronte vale o no. Un errore di D6 che si mostra in
quella finestra passa le prove T5/T6 e dà nel prodotto uscite diverse da Verilator.

Prova (MISURATA): guasto messo apposta `e_da_R` (il registro `e` di D6 aggiornato con `R` invece di `e_ora`: errore
plausibile scrivendo la formula; resetta senza fronte dal secondo tick attivo).

| Chip, calendario | Lettura "tick base 0" | Lettura "primo tick attivo" | Stretto con la copia 0 a ogni tick |
|---|---|---|---|
| `c3`, 8 3 4 1 (`c3b.py`) | **NON FERMO** | **NON FERMO** | FERMO al tick 3 (`o`: modello 0x3, copia 0 0x0, copia 1 0x3) |
| `c3`, 8 3 2 0 | FERMO al tick 2 solo su `b` (maschera 0xf9: bit fortunato) | come a sinistra | FERMO al tick 2 su `o` |
| `c`, 5 calendari (`banco_d9.py`) | FERMO al tick 2-3, bit 2 di `o1` (copia 0 0x0/0x3, copia 1 0x3/0xfb) | come a sinistra | FERMO allo stesso tick |

Quindi vederlo dipende dal chip scelto, come diceva il rilievo A2 del giro 2. Il giro 2 aveva accettato il rimedio R2(a):
"il comportamento del tick 0 (...) si prova con un confronto **diretto** contro la copia 0 (senza maschera P1) su chip
senza X" (`15-plan-eng-review-progetto-giro2.md` r. 281-283); il piano l'ha ridotto al solo tick 0.

Il confronto stretto con la copia 0 a ogni tick si può fare sui chip di N5: sul chip `c` (4 registri con reset, 3 senza
reset né valore iniziale, salita e discesa di due clock) **0 fermate in 90 corse** senza guasti (`banco_d9.py ...
nessuno stretto0`), perché la copia 0 (`--x-initial 0`) e FNX-IR (INIZIALE 0, `FNX-IR.md` r. 28) partono uguali.

Perché MEDIO e non ALTO: il limite è dichiarato nel piano, riguarda le prove e non il prodotto direttamente, e il
rimedio è piccolo. Rimedio (R2): nei chip di prova di T5/T6 senza X (chip nostro), confronto stretto con la sola copia
0 **a ogni tick**; la maschera P1 dal secondo tick attivo solo dove il chip ha valori X che CIRCT risolve in modo
diverso da `--x-initial 0` (`dpretet/async_fifo` non ne ha, per lettura del codice: vedi "NON verificato"), con il
limite scritto. Mettere `e_da_R` (o un guasto simile della finestra) fra i guasti messi apposta,
su un chip come `c3`. Costo: meno di 0,25 g dentro T4 (STIMATO).

### B1 — BASSO — il fronte al primo `eval` dipende dalle opzioni di Verilator: la frase di D2 vale solo con `--public-flat-rw`

`docs/rtl-fpga/n5-clock/PROGETTO-n5.md:41-42` — "in Verilator un clock messo a 1 prima del primo `eval` dà comunque una
salita (MISURATO dai revisori del giro 2 ...)".

Prova (MISURATA, `/tmp/er17/t0/`, chip con `r <= r + 1` su `posedge clk` e `a` con `negedge rst_n`, V = 0x5A; valori
messi prima del primo `eval`):

| Compilazione | clk=1, rst_n=1 | clk=1, rst_n=0 | clk=0, rst_n=0 |
|---|---|---|---|
| nessuna opzione | r=0, a=00 (nessun fronte) | r=0, a=00 | r=0, a=00 |
| `--x-initial 0 --x-assign 0` | r=0, a=00 (nessun fronte) | r=0, a=00 | r=0, a=00 |
| opzioni del banco (`--vpi --public-flat-rw --x-initial 0 --x-assign 0`) | **r=1, a=33** (salita) | **r=1, a=5a** | r=0, a=00 |

Il revisore esterno del giro 2 lo aveva già scritto (`16-revisore-esterno-progetto-giro2.md`, rilievo 1, tabella). La
decisione del piano non cambia: con tutto a 0 prima del tick 0 nessuna compilazione vede fronti (ultima colonna), quindi
la regola "clock e reset a 0 prima del tick 0" è giusta **qualunque siano le opzioni** del cliente. Ma la frase, così
com'è, è vera solo per il banco, e nel prodotto (Verilator del cliente senza `--public-flat-rw`) un clock alto prima del
tick 0 **non** dà la salita. Rimedio (R3): "con le opzioni del banco (`--public-flat-rw`, `verilator.py` r. 71) un clock
a 1 prima del primo `eval` dà una salita; senza, no. Con tutto a 0 non c'è fronte in nessun caso: per questo la regola".

### B2 — BASSO — D12 toglie dalla v1 una parte del compito approvato da Mirco, senza il suo sì scritto

`docs/rtl-fpga/controllo-piano/CONTROLLO.md:274` — "clock con rapporto intero che arrivano da fuori (porte del chip, o
porte di clock con abilitazione) diventano un solo clock base"; `PROGETTO-n5.md:122-129` — "D12. Porte di clock con
abilitazione (fuori dalla v1, cambiato dopo il giro 2)".

La parte tecnica di D12 regge: firtool non scrive la cella (giro 2, due revisori) e il convertitore di oggi si ferma
(provato: `converti.py firrtl g1.fir` → "ERRORE: registro alla riga 10: il clock non è un ingresso del modulo (clock
generato: non supportato in v0)", uscita 2; lo stesso per `assign gclk = clk & en`). Ma il compito che Mirco ha
approvato (CONTROLLO.md r. 274, "sì" del 18/12 09:26, PROGETTO r. 3) comprende le porte di clock con abilitazione. Il
giro 2 aveva raccomandato di tenerle con un controllo della cella (R4 = A, "deciso dal revisore, da rivedere"); il piano
ha preso l'altra strada (B) e non dice che serve il sì di Mirco. CLAUDE.md, "Autorizzazione": nessun cambio di un passo
approvato senza un sì esplicito. Rimedio (R4): in D12 scrivere "da approvare da Mirco", con il costo (0,5 g in una v2,
STIMATO) e cosa si perde (chip con porte di clock fatte come cella: si fermano con un messaggio).

## Rilievi del giro 2 ricontrollati

| Rilievo del giro 2 | Correzione nel piano | Regge? | Prova di oggi |
|---|---|---|---|
| A1 (15) / 1 (16): fase ≥ P/2 dà una salita in più | 0 ≤ FASE < P/2, clock a 0 prima del tick 0, errore per le altre fasi (r. 38-45) | **Sì** | esaustivo 2.080 casi; 90 corse strette con la copia 0, 0 fermate |
| A2 (15) / 1 (16): la copia P1 ha fronti falsi al primo `eval` | tick 0 stretto solo con la copia 0, copia 1 dal tick 1 (r. 105-111) | **In parte** | M1 (lettura del tick 0), M2 (finestra dopo il tick 0) |
| M1 (15) / 3 (16): reset a 1 prima del tick 0 | condizione scritta, guscio fermo (r. 86-88, 116-118) | **Sì** | `RN0=1`: differenza al tick 0 in 3 semi su 3; `RN0=0`: 0; tutto a 0 = nessun fronte in 3 compilazioni |
| M2 (15) / 2 (16): cella del clock gate non scritta da firtool | D12 fuori dalla v1, fermata (r. 122-129) | **Sì** (tecnica); vedi B2 (approvazione) | convertitore fermo su `g1.fir` e `v1.v` |
| B1 (15): somma delle stime | 9,5-12,25 g (r. 146) | **Sì** | programma, due modi: 9,5-12,25 |
| B2 (15): regola del tick 0 non data a Interprete2 | D8 r. 99-100 | **Sì** | lettura |
| B3 (15) / 4 (16): `__init__` fa già un `eval` | D9 r. 104 | **Sì** | `verilator.py` r. 110-111 |

## Decision ledger

Tutte le risposte = raccomandazione, **deciso dal revisore, da rivedere** (autorizzato dal chiamante). Sono correzioni
di testo e di prove dentro un piano già concordato, a costo 0 €.

### R1: quale "tick 0" è stretto nel banco (M1)
Finding: M1, MEDIO, 9/10, PROGETTO-n5.md:108-109, revisore.
Plan baseline: "il tick 0 si confronta in modo stretto solo con la copia 0, la copia 1 dal tick 1" (correzione del giro 2).
Runtime evidence: c3b.py, 3 calendari senza fronte al tick 0: guasto non visto con la lettura "tick base 0", visto con "primo tick attivo".
Comparison grid:

| Scelta | Oggi | A | B |
|---|---|---|---|
| Tick stretto con la sola copia 0 | "tick 0" (ambiguo) | primo tick attivo (ciclo 0) | lasciare |
| Guasti al tick 0 | calendario non detto | anche un calendario senza fronte al tick 0 | come oggi |
| R2 (finestra) | in sospeso | in sospeso | in sospeso |
| Lavoro | — | testo, meno di 0,05 g | 0 |

Question D1: "Il tick 0" di D9 può voler dire tick base 0; con fasi ≥ 1 il guasto del tick 0 non si vede. Raccomandazione:
A perché costa una parola e chiude il caso. ✅ banco giusto con ogni calendario ❌ nessuno.
Header: Tick stretto del banco
Options:
A) Primo tick attivo (recommended) — D9 dice "primo tick attivo (ciclo 0)"; guasti anche su un calendario senza fronte al tick 0.
B) Lasciare — chi scrive il banco può leggere "tick base 0" e perdere il guasto.
State: approved
Actual answer: A, deciso dal revisore, da rivedere
Accepted scope: colonna A (testo di D9 e un calendario in più fra i guasti di T4).
History: —

### R2: finestra del tick 0 confrontata con la copia 0 (M2)
Finding: M2, MEDIO, 9/10, PROGETTO-n5.md:109-114, revisore. Runtime evidence: `e_da_R` non visto su c3 8 3 4 1; 90 corse strette senza guasti, 0 fermate.
Comparison grid: | Confronto | oggi: stretto solo al primo tick, poi P1 | A: stretto con la copia 0 a ogni tick sui chip di prova senza X; P1 solo dove ci sono X, con il limite scritto; guasto della finestra su un chip come c3 | B: lasciare il limite scritto | R1: A (fissato) |
Question D2: Raccomandazione A perché è il rimedio R2(a) già accettato al giro 2 e regge sui chip di N5 (90 corse, 0 fermate).
Header: Finestra del tick 0. Options: A) Copia 0 a ogni tick (recommended) — meno di 0,25 g in T4. B) Lasciare — errori di D6 nella finestra non visti, secondo il chip.
State: approved. Actual answer: A, deciso dal revisore, da rivedere. Accepted scope: colonna A. History: —

### R3: frase sul primo `eval` (B1)
Question D3: Raccomandazione A. Options: A) scrivere che la salita c'è solo con `--public-flat-rw` e che con tutto a 0 non c'è fronte in nessun caso (recommended). B) lasciare.
State: approved. Actual answer: A, deciso dal revisore, da rivedere. Accepted scope: testo di D2. History: —

### R4: approvazione di D12 (B2)
Question D4: Raccomandazione A. Options: A) D12 segnata "da approvare da Mirco", con costo e copertura persa (recommended). B) lasciare com'è.
State: approved. Actual answer: A, deciso dal revisore, da rivedere. Accepted scope: testo di D12 e domanda a Mirco (la fa il thread N5, non il revisore). History: —

Approval readiness: PASS (R1-R4, risposte: raccomandazione, deciso dal revisore, da rivedere).

## Sezione 1 — Architettura

Rilievi: M2 (regola del banco), B2 (scelta vincolante). Dispositions: accepted (R2, R4).

**Primo `eval` e finestra del tick 0 (misurato):**
```
            tick -1 (1° eval)     tick 0 .. primo tick attivo .. primo fronte del dominio del reset .. poi
copia 0:    tutto a 0, nessun     reset attivo basso NON preso       preso al fronte (come il modello D6)
            fronte (ogni opzione)
copia 1:    porte da 1 a 0:       reset GIÀ preso (falso)            preso
            discese false
maschera P1: bit diversi fra le copie = proprio i bit di V del reset
regola D9 del piano:  [stretto]  [-------- mascherato (M2) --------] [stretto]
rimedio R1+R2:        [stretto ------------------------------------------- stretto]  (chip senza X)
```

**Flusso:** invariato dal rapporto 13, con `calendario.py` usato da `abbassa.py`, Interprete2, banco e guscio.

**Due forme:** come nei giri 1 e 2 (scelta A). **8 segnali:** nessun segnale nuovo; 2 (informazione in più posti)
resta risolto da `calendario.py`.

## Sezione 2 — Qualità del codice

Rilievi: M1 (testo ambiguo), B1 (frase imprecisa). Dispositions: accepted (R1, R3).

## Sezione 3 — Test

Framework: script Python con `__main__` (`lab/rtl-fpga/fase1/test/`). CLAUDE.md non ha una sezione "Testing".

```
CODE PATHS                                                   USER FLOWS
[+] calendario.py (D11)                                      [+] --clock NOME=P@F
  ├── [★★★ PROVATO a mano] F < P/2: 0 a t=-1, salita prima   ├── [★★ PIANO] F ≥ P/2 -> errore (T6, r. 149)
  └── [★★ PIANO] fasi fino a P/2-1 (T6)                      └── [★★ PIANO] più clock senza --clock -> errore
[+] D6 tick 0 (Rp, e)                                        [+] Banco a più clock (D9)
  ├── [★★ PIANO] reset partito a 0 (T6)                      ├── [★★ PIANO] guasti al tick 0 (r. 113)
  ├── [GAP] finestra fino al primo fronte, stretta (R2)      ├── [GAP] calendario senza fronte al tick 0 (R1)
  └── [GAP] guasto della finestra (e_da_R) su chip tipo c3   └── [GAP] guasto della finestra (R2)
[+] Guscio (D10)                                             [+] D12
  └── [★★ PIANO] clock o reset non 0 prima del tick 0        └── [★★ ESISTE] fermata del convertitore (provata oggi)
COVERAGE (proposte): 8/11 strade con un test nel piano o provato  |  GAPS: 3
```
Legend: ★★★ comportamento + bordi + errori | ★★ caso felice | ★ prova di esistenza.

**REGRESSION RULE:** D7 cambia `converti.py`: copertura già nel piano (T8), come nei giri 1 e 2.

**Test da aggiungere (schede):**
- Calendario senza fronte al tick 0 fra i guasti — Value: protects=il guasto del tick 0 si vede con ogni calendario;
  fails_when=il banco usa il tick base 0; why_new=M1; seam=none; no_claim=none beyond protects.
- Finestra stretta con la copia 0 + guasto `e_da_R` su chip tipo c3 — Value: protects=D6 giusto dal primo tick attivo
  al primo fronte del dominio; fails_when=la maschera P1 copre la finestra; why_new=M2; seam=none; no_claim=solo chip
  senza X.
Tests made obsolete: nessuno.

**Test Plan Artifact (non salvato in `$GSTACK_STATE_ROOT`: script assente e altri file vietati):**
```
# Test Plan
Generated by /plan-eng-review on 2026-12-18
Branch: non letto (solo git log e diff)
Branch-Source: unverified
Repo: local-only (origin non letto)
## Affected Pages/Routes
- nessuna pagina: strumenti a riga di comando in lab/rtl-fpga/n5-clock/
## Key Interactions to Verify
- --clock con F < P/2 accettato, F ≥ P/2 fermato
## Edge Cases
- calendario senza fronte al tick 0 (es. 8@3 e 4@1); reset attivo basso tenuto a 0 oltre il primo tick attivo
  Value: (schede sopra)
## Critical Paths
- finestra del tick 0 confrontata in modo stretto con la copia 0 sui chip senza X
  Value: protects=D6 al tick 0 e dopo; fails_when=Rp/e sbagliati; why_new=M2; seam=none; no_claim=solo chip senza X
## Tests to Retire
- none
## Pending Decisions
- none
```
Dispositions: accepted (R1, R2).

## Sezione 4 — Prestazioni

Nessun rilievo provato. Le correzioni del giro 2 non aggiungono logica al `.fnx` (il controllo delle fasi è nel
convertitore, quello dei valori prima del tick 0 nel guscio). D6 resta 2 registri `interno` e circa 4 operazioni per
reset attivo basso (STIMATO dal testo), da contare in T7.

## Outside Voice

"Running the outside voice automatically (standard step)." Preflight a mano: `gstack-config` assente → il blocco stampa
`CODEX_MODE: disabled` (per lo script mancante, non per scelta dell'utente); Codex non installato; il ripiego nativo
(agente `Plan` in background con `TaskStop`) non c'è in questa sessione.
**Outside voice unavailable: script gstack assenti, Codex non installato, agente Plan non offerto. Fix: installare
gstack e Codex, o lanciare il revisore esterno di CLAUDE.md. Continuing to planning decisions and Approval readiness.
(OUTSIDE_VOICE_UNAVAILABLE)** Cross-model tension: saltata. Questo rapporto **non** sostituisce il revisore esterno.

## Consigli senza voto (senza prova di un errore)

- **C1.** Scrivere in D9 **come** si fa "copia 1 dal secondo tick attivo" senza cambiare `confronto.py` (D1): per
  esempio un involucro sulla copia 1 che al ciclo 0 restituisce uscite e stato della copia 0 (`confronta()` ricalcola la
  maschera a ogni ciclo, r. 151 e 187). Senza, chi scrive il banco può cambiare `confronto.py` contro D1.
- **C2.** Il messaggio di fermata di oggi su `seq.clock_gate` dice "clock generato": per D5 ("messaggio") è meglio un
  messaggio che nomini la porta di clock con abilitazione e il limite della v1.
- **C3.** La spiegazione della riga del totale (r. 146) dà 9,5-13,25 g se si somma ("piano 8,5-11,5 + 0,5-1 + 0,5 +
  0-0,25"); il totale giusto 9,5-12,25 vuol dire che l'uscita delle porte di clock vale circa -1 g al massimo: scriverlo
  con il numero (calcolo: `/tmp/er17/somma/somma.py`).
- **C4.** "NON verificato" (r. 27) dice ancora "il comportamento al ciclo 0 del reset attivo basso (si misura in T5)":
  oggi è provato da tre revisori in tre giri; allineare (era il consiglio C4 del giro 2).
- **C5.** D11 non ha un titolo suo (sta dentro D2) (consiglio C5 del giro 2, non fatto).
- **C6.** La condizione "reset a 0 prima del tick 0" ferma nel guscio i banchi che mettono `rst_n = 1` e poi lo
  abbassano (forma comune). Non è un errore (messaggio, mai risultato sbagliato), ma è una copertura persa da misurare
  sui banchi dei clienti quando ci saranno.

## NOT in scope

- Clock generati dentro il chip, reset da registro, `seq.clock_mux`: fermati (come nei giri 1 e 2).
- Clock con FASE ≥ PERIODO/2: fermati (D2).
- Porte di clock con abilitazione (logica e cella): fermate nella v1 (D12), da approvare da Mirco (R4).
- Abilitazione nel motore (ISA): solo se T7 dà un costo alto.

## What already exists

- `confronta()` e `ModelloVerilator`: riusati da fuori, da riscrivere `__init__`, `valuta()`, `fronte()`; la maschera
  P1 si ricalcola a ogni ciclo (si può dare il ciclo 0 alla sola copia 0 con un involucro, C1).
- Interprete v0: terzo giudice. S8c-bis: base di D6. Compilatore della fase 2: non cambia.
- Prove di questo giro in `/tmp/er17/` (non nel repo): `d9/banco_d9.py`, `d9/calendario_esaustivo.py`, `p1/c3b.py`,
  `t0/`, `cg/`, `x/prova_x.py`, `somma/somma.py`.

## Failure modes

| Strada nuova | Guasto realistico | Test | Gestione | Utente vede |
|---|---|---|---|---|
| calendario | F ≥ P/2 | piano (T6) | errore con messaggio | chiaro |
| guscio | clock o reset a 1 prima del tick 0 | piano | fermata | chiaro |
| banco D9 | errore del tick 0 su un calendario senza fronte al tick 0 (M1) | GAP | nessuna | **silenzioso** nelle prove → critical gap (termine gstack) finché R1 non è fatto |
| banco D9 / D6 | errore di D6 nella finestra dopo il primo tick attivo (M2) | GAP | nessuna | **silenzioso** nelle prove → critical gap (termine gstack) finché R2 non è fatto |
| D12 | porta di clock con abilitazione | esiste | fermata del convertitore | messaggio (generico, C2) |

Critical gaps (termine gstack: senza test, senza gestione, silenziosi): 2. Nel voto del progetto sono i due MEDI: tutti e
due nelle prove, nessuno nel prodotto finché le prove sono giuste.

## Worktree parallelization strategy

Come nei giri 1 e 2: Lane A: T9 (`fase1/fnxir/`). Lane B: T1 → T2 → T3 → T4 → T5 → T6 → T10. Poi T7, T8.
Conflict flag: unire A prima di T6 (Convertitore2 usa metodi di `converti.py` che T9 cambia).

## Implementation Tasks

- [ ] **T1 (P2, umano: ~15min / CC: ~2min)** — D9 — "primo tick attivo" al posto di "tick 0"; calendario senza fronte al tick 0 fra i guasti
  - Surfaced by: M1 (r. 108-109)
  - Verify: rifare `c3b.py 8 3 4 1 9 7 2000 reset_subito` nel banco vero → deve fermarsi al tick 1
- [ ] **T2 (P2, umano: ~3h / CC: ~20min)** — banco D9 — confronto stretto con la copia 0 a ogni tick sui chip senza X; guasto della finestra su chip tipo c3
  - Surfaced by: M2 (r. 109-114)
  - Verify: `c3b.py 8 3 4 1 9 7 2000 e_da_R` rifatto nel banco vero → deve fermarsi al tick 3; senza guasto 0 fermate
- [ ] **T3 (P3, umano: ~15min / CC: ~2min)** — piano — frase sul primo `eval` (B1); D12 "da approvare da Mirco" (B2)
  - Surfaced by: B1 (r. 41-42), B2 (r. 122-129)
_No new tasks from Sezione 4._
Ipotesi dei rapporti umano/CC: test ~10x, testo ~10x. JSONL per `/autoplan`: non scritto (altri file vietati).

## TODOS.md (proposte, non salvate: il file non esiste)

- C2 (messaggio specifico per la porta di clock con abilitazione): What: messaggio in Convertitore2; Why: D5 chiede un
  messaggio chiaro; Cons: poco; Depends on: T2. Scelta: A) aggiungere, deciso dal revisore, da rivedere.

## Unresolved decisions

Nessuna scelta senza risposta: R1-R4 decise dal revisore (raccomandazione), **da rivedere** dal thread N5 e da Mirco
(R4 in particolare è una domanda per Mirco).

## Completion summary

- Step 0: Scope Challenge — scope accepted as-is
- Reality rows: 7/7 righe del livello 1 scritte a mano (`PLAN_REALITY`: script assente), 1 premessa non verificata
- Architecture Review: 2 issues found (M2, B2)
- Code Quality Review: 2 issues found (M1, B1)
- Test Review: diagram produced, 3 gaps identified
- Performance Review: 0 issues found
- NOT in scope: written
- What already exists: written
- TODOS.md updates: 1 item proposed (non salvato)
- Failure modes: 2 critical gaps flagged (termine gstack; nel voto del progetto: 2 medi)
- Unresolved decisions: 0 in this review (4 decise dal revisore, da rivedere)
- Outside voice: unavailable (script gstack assenti, Codex non installato, agente Plan non offerto)
- Parallelization: 2 lanes, 2 parallel / 1 sequential
- Lake Score: 2/2 (le risposte con punteggio hanno preso l'opzione completa)

**Review Log (NON salvato: script `gstack-review-log` assente, e il chiamante vieta altri file).**
`{"skill":"plan-eng-review","timestamp":"2026-12-18T15:00:00Z","status":"issues_open","unresolved":0,"critical_gaps":2,"issues_found":7,"mode":"FULL_REVIEW","commit":"9d2a25d"}`
(issues_found = 2 architettura + 2 qualità + 0 prestazioni + 3 buchi dei test). Outcome: **Report-back** per il log.

**Learnings proposti (non salvati):**
- `pitfall` `verilator-primo-eval-opzioni`: in Verilator 5.054 il primo `eval` vede un fronte per una porta messa a un
  valore diverso da quello di partenza **solo con `--public-flat-rw`** (opzione del banco); senza, nessun fronte. Con
  tutte le porte di clock e di reset a 0 non c'è fronte con nessuna opzione (osservato, `/tmp/er17/t0`, confidenza 9).
- `pitfall` `p1-finestra-tick0`: la maschera P1 copre i registri con reset dal primo `eval` della copia 1 fino al primo
  fronte vero del dominio: un errore in quella finestra si vede solo per bit fortunati; sui chip senza X confrontare con
  la sola copia 0 (osservato, `/tmp/er17/p1`, confidenza 8).

**Next steps:** `/plan-design-review` e `/plan-ceo-review` non servono. "All relevant reviews complete." Prossimo:
correggere R1-R4 nel piano (testo), chiedere a Mirco R4, far rileggere da un revisore esterno nuovo (CLAUDE.md); poi T1.

## Suppressed findings (appendice, confidenza 3-4)

- Al tick 0 senza maschera, un valore `'bx` per cui CIRCT sceglie un valore diverso da 0 darebbe una fermata falsa
  (direzione prudente). Provato un solo caso (`/tmp/er17/x/xs.v`: `case` con `default: 'x` e `s ? a : 'x`): CIRCT dà 0
  come la copia 0, nessuna fermata. Non so se esistono casi diversi.

## Comandi delle prove (in `/tmp/er17/`, ambiente `source /home/claude/strumenti/ambiente.sh`)

```
# compilazione delle due copie con le opzioni del banco (chip c.v = copia di /tmp/er15/d6/c.v; c3.v = /tmp/er15/p1/c3.v)
cd /tmp/er17/d9
O="--cc --build -j 4 --vpi --public-flat-rw --no-timing -Wno-fatal -Wno-lint -Wno-style --top-module c --exe tb.cpp c.v"
verilator $O --x-initial 0 --x-assign 0 --Mdir obj0 -o Vc; verilator $O --x-initial unique --x-assign 1 --Mdir obj1 -o Vc
printf -- "-1 0 0 0 0 0 0\n" | ./obj1/Vc 1        # "P 1 1 1 255 255" / "S -1 3 5 7 254 255 255 11" (fronti falsi copia 1)
python3 calendario_esaustivo.py                  # "casi=2080 errori=0" e "secondo modo ... errori=0"
python3 banco_d9.py 8 3 6 2 7 1500 5 nessuno stretto0   # 90 corse (10 calendari x 3 semi x lungo0 0/5/16): NON FERMO
RN0=1 python3 banco_d9.py 4 0 8 0 7 2000 16 nessuno stretto0   # "FERMO al tick 0 ... modello 0x0 copia0 0x4"
RN0=0 python3 banco_d9.py 4 0 8 0 7 2000 16 nessuno stretto0   # "NON FERMO"
python3 banco_d9.py 8 3 4 1 7 2000 16 e_da_R k0  # chip c: "FERMO al tick 3 ... uscite[0] modello 0x4 copia0 0x0 copia1 0x3"
cd /tmp/er17/p1
python3 c3b.py 8 3 4 1 9 7 2000 reset_subito base   # M1: "NON FERMO"
python3 c3b.py 8 3 4 1 9 7 2000 reset_subito k0     # "FERMO al tick 1 (attivo n. 0) o: modello 0x3 copia0 0x0 copia1 0x3"
python3 c3b.py 8 3 4 1 9 7 2000 e_da_R k0           # M2: "NON FERMO"
python3 c3b.py 8 3 4 1 9 7 2000 e_da_R tutto0       # "FERMO al tick 3 (attivo n. 1) o: modello 0x3 copia0 0x0 copia1 0x3"
python3 c3b.py 8 3 4 1 9 7 2000 dopo base           # "FERMO al tick 107 (attivo n. 40) a: modello 0x96 copia0 0x97"
# B1: primo eval con tre compilazioni
cd /tmp/er17/t0 && for o in nessuna x0 banco; do ./$o/b 0 1 1; ./$o/b 0 0 0; done
# D12: convertitore di oggi
cd /tmp/er17/cg && python3 -I .../fase1/fnxir/converti.py firrtl g1.fir -o g1.fnx      # rc=2, "clock generato"
python3 -I .../fase1/fnxir/converti.py verilog v1.v --top v1 -o v1.fnx                 # rc=2, "clock generato"
# somma delle stime
python3 /tmp/er17/somma/somma.py                 # "modo 1: 9.5 - 12.25  modo 2: 9.5 - 12.25"
```

Nota: la skill vuole una copia invariata del piano all'inizio del rapporto; qui non è copiato (resta in
`PROGETTO-n5.md`, sha256 sopra) per non raddoppiare il file: deviazione dichiarata, come nei giri 1 e 2.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | codex (non installato), ripiego nativo non offerto | Independent 2nd opinion | 0 | unavailable | — |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 3 (non salvati nel log) | ISSUES OPEN | 7 issues, 2 critical gaps (provati: 0 critici, 0 alti, 2 medi, 2 bassi) |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (script gstack assenti, Codex non installato, agente Plan non
  offerto); nessun rilievo esterno. Il revisore esterno di CLAUDE.md va lanciato a parte.
- **VERDICT:** nessuna review CLEAR nel senso di gstack (2 medi aperti) — eng review required. Esito per il progetto:
  **pulito** (0 critici, 0 alti provati). Decisioni R1-R4 prese dal revisore, da rivedere; R4 va chiesta a Mirco.

NO UNRESOLVED DECISIONS
