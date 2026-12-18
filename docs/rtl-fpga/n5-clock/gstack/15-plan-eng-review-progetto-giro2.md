# 15 — plan-eng-review sul progetto N5, giro 2 (`PROGETTO-n5.md` dopo le correzioni del giro 1)

- **Skill:** gstack `plan-eng-review` (commit gstack `c2a5f2a`, letta da `/tmp/gstack/plan-eng-review/`: `SKILL.md`,
  `sections/preamble.md`, `sections/review-sections.md` letta tutta, 1.788 righe, `sections/checklist.md`,
  `manifest.json`). Fatta a mano da un'istanza di Claude (revisore), 18/12/2026. Gli script `gstack-*` non ci sono:
  dove la skill li chiama ho scritto "script assente" e ho fatto il passo a mano.
- **Bersaglio (fisso):** `docs/rtl-fpga/n5-clock/PROGETTO-n5.md`, sha256 `7ca6e429…dc31b9`, commit `304562b`
  (correzioni del giro 1: `git diff eb8d595 304562b`).
- **Contesto letto:** rapporti 13 e 14; `PROVA-DIVISORE.md`; `controllo-piano/CONTROLLO.md` r. 265-301;
  `contratti/FNX-IR.md`; `lab/rtl-fpga/fase1/fnxir/` (`converti.py`, `fnx.py`); `lab/rtl-fpga/fase1/banco/`
  (`verilator.py`, `confronto.py`, `vlib.cpp`).
- **Prove:** solo in `/tmp/er15/` (`d6/`, `p1/`, `cg/`). Strumenti: `source /home/claude/strumenti/ambiente.sh`
  (Verilator 5.054, CIRCT firtool-1.165.0). Nessun file del repo è cambiato tranne questo rapporto. Niente commit.
- Ai punti di approvazione ho scelto la raccomandazione: ogni scelta è segnata **"deciso dal revisore, da rivedere"**.

## Esito in breve

**NON pulito: 0 critici, 2 alti, 2 medi, 3 bassi provati.**

Cosa regge (provato):
- Lo **schema del tick 0 di D6** (`e_ora = R and (not Rp or e)`, lettura `mux(e_ora, V, q)`,
  `next = mux(e_ora, V, mux(en_D, mux(R, V, d), q))`) dà **0 differenze contro Verilator in 85 corse** (chip con due
  clock, salita e discesa, 4 registri con reset attivo basso da porta di cui 2 sui fronti di discesa, uno con valore
  iniziale, `rst_n` a 0 dall'avvio, impulsi a caso solo ai tick attivi, probabilità di cambio 0,15/0,5/0,9, rapporti
  1:2, 2:3, 1:1, fasi diverse), **se** tutti i clock hanno fase < PERIODO/2 e `rst_n` vale 0 prima del primo `eval`.
- **D12** (porta di clock con abilitazione = dominio di `clk` con abilitazione letta a inizio tick) dà **0 differenze in
  15 corse** contro Verilator con una cella a latch.
- I rilievi del giro 1 che ho rifatto sono veri (sotto, "Rilievi del giro 1 ricontrollati").

Cosa non regge:
- **A1 (ALTO):** la regola del calendario D11 per i clock con livello 1 al tick -1 (fase ≥ PERIODO/2) **non** è come
  Verilator: mettere il clock a 1 prima del primo `eval` dà una salita in Verilator al primo `eval`. Il rilievo 2 del
  revisore esterno del giro 1 non è chiuso.
- **A2 (ALTO):** mettere livelli e ingressi prima del primo `eval` "in tutte e due le copie" (D9) non rende uguali le
  due copie della regola P1: la seconda copia parte con le porte a 1, quindi vede discese al primo `eval` (reset
  asincrono e registri di discesa). Il banco P1 resta cieco proprio all'errore del tick 0 che D6 corregge.

## Cosa ho verificato / cosa NON ho verificato

**Verificato (programma, oggi):** D6 (85 corse, 0 differenze nei casi validi); A1 (25 corse con differenze, tutte e
sole quelle con una fase ≥ PERIODO/2); A2 (seconda copia al primo `eval`; banco P1 che non si ferma in 3 semi su 3);
M1 (6.000 differenze su 4.000 tick); M2 (firtool non scrive la cella; cella a latch 0 differenze, cella AND
3.930-4.497 differenze); B1 (somma delle stime in due modi); B3 (`verilator.py` r. 110-111).

**NON verificato:**
- La cella `EICG_wrapper` vera di rocket-chip/Chisel: la cella a latch della prova l'ho scritta io nella forma usuale
  degli ICG, non l'ho confrontata con la fonte.
- I clock con abilitazione su registri di discesa (`clock_inv` di un `gclk`): non provati (consiglio C3).
- La ricerca sul web (passo "Search check", 1 ricerca): solo indizi (esiste un test `t_initial_edge` nei sorgenti di
  Verilator, [sources.debian.org](https://sources.debian.org/src/verilator/5.032-1/test_regress/t/t_initial_edge.v),
  e una vecchia segnalazione [veripool 678](https://www.veripool.org/issues/678-Verilator-Missing-initial-positive-edge-when-using-x-initial-edge.atom));
  nessun rilievo si basa sulla ricerca, tutti sulle misure.

## Passi della skill fatti (in ordine)

| Passo della skill | Fatto | Note |
|---|---|---|
| Scope gate | Sì | bersaglio nominato dal chiamante (eccezione 2): niente menu |
| Preamble `gstack-skill-start` | Script assente | modo degradato: sessione lanciata da un altro agente; niente telemetria |
| Shared preamble `e9d45b034bd7` | Letto | |
| Brain Context | Script assente | nessun digest |
| Aside / ricerca web | Aside assente | WebSearch, 1 ricerca, solo indizi |
| Design Doc Check | Script assente | "No design doc found" |
| Prerequisite Skill Offer (`/office-hours`) | Saltato | la skill lo salta per sessioni lanciate da un agente |
| Review record e write policy | Sì | file del rapporto = questo file (chiesto dal chiamante) |
| Prior Learnings | Script assente | domanda cross-project: B (solo progetto), deciso dal revisore, da rivedere; non salvata |
| Retrospective learning (`git log`) | Sì | `304562b` corregge `eb8d595`; nessun revert. Area che si ripete: il tick 0 (giro 1: 1 alto + 2 alti esterni; giro 2: 2 alti) |
| Confidence Calibration + Pre-emit gate | Sì | ogni rilievo con riga citata e prova |
| Scope Challenge A (reality rows a mano) | Sì | `gstack-plan-reality` script assente |
| Scope Challenge B (complessità) | Sì | scatta (≥ 8 file, ≥ 2 classi nuove) |
| Scope Challenge C | Sì | |
| Sezioni 1-4 | Sì | |
| Outside Voice | Non disponibile | `gstack-config` assente; Codex non installato; nessuno strumento Agent/Plan in questa sessione |
| TODOS.md | Sì | il file non esiste; proposte non salvate |
| Approval readiness, Required outputs, rapporto finale | Sì | |
| Review Log, dashboard, `gstack-review-read` | Script assente | campi scritti sotto come **non salvati** (Report-back) |
| Learning hooks | Script assente | proposti sotto, non salvati |
| EXIT PLAN MODE GATE | Controlli 1-4 sul file; 5 non soddisfatto (script assente) | non in plan mode: niente ExitPlanMode |

## Scope Challenge

### A. Valutazione

**Cosa esiste già:** come nel giro 1 (convertitore v0, interprete v0, banco `confronta()` con P1, compilatore della
fase 2 che legge solo v0). Novità del giro 2: `calendario.py` unico (D3), schema del tick 0 (D6), D12.

**Minimo che serve:** invariato. Le correzioni del giro 1 aggiungono 2 registri `interno` per reset attivo basso (D6),
una funzione calendario e T5b. Un registro su due di D6 non serve (consiglio C1).

**Complessità (STIMATO dal testo):** circa 11 file nuovi o cambiati (`fnxir2/` con `Fnx2`, `Convertitore2`,
`Interprete2`, `abbassa.py`, `calendario.py`, banco a più clock, `tick_da_fronti`; contratto v2; `converti.py` per
D7; test), 4 classi nuove. Il cancello B scatta.

**Search check:** vedi sopra (indizi, nessuna fonte usata). Tecnica [Layer 1].

**TODOS:** `TODOS.md` non esiste. **Distribuzione:** nessun artefatto da pubblicare.

**Reality rows (a mano, script assente).** Tabella delle premesse nuove o cambiate del giro 2 (8 premesse,
unverified=1):

| Premessa del piano | Stato | Prova |
|---|---|---|
| D11: con i livelli del tick -1 messi prima del primo `eval` il tick 0 ha un fronte solo se c'è un passaggio, "come in Verilator" (r. 41-42) | FALSO per livello 1 | A1: salita al primo `eval` |
| D9: livelli e ingressi prima del primo `eval` in tutte e due le copie tolgono la differenza fra le copie (r. 97-101) | FALSO | A2 |
| D6: lo schema del tick 0 è giusto contro Verilator | VERO (fase < P/2, porte a 0 prima del tick 0) | 85 corse, 0 differenze |
| D6: "provata dal revisore con 0 differenze" (r. 77) | IMPRECISO | il revisore del giro 1 ha provato un'altra formula (`colpo = R and not R_vecchio`); questa formula la provo io qui |
| D12: "Verilog della cella fatto da firtool" (r. 114) | FALSO | M2: 0 righe `module EICG_wrapper` |
| D12: il modello "abilitazione letta a inizio tick" regge | VERO con una cella a latch | 15 corse, 0 differenze |
| Totale 10-12,75 g (r. 132) | FALSO | somma 9,75-12,5 g (B1) |
| 4 aziende IA su 13 con più clock | RIPORTATO | `aziende-ai/ANALISI.md` r. 469; dato di fondo non verificabile da qui |

```
REALITY: premise-table finding 8 premesse, 4 false o imprecise, 1 riportata (unverified=1) docs/rtl-fpga/n5-clock/PROGETTO-n5.md:41
REALITY: already-done pass nessun codice N5 nel repo (solo prova-divisore); git log 304562b lab/rtl-fpga/n5-clock/
REALITY: surface-check finding ModelloVerilator.__init__ fa già il primo eval con il solo clock 0 a 0 lab/rtl-fpga/fase1/banco/verilator.py:110
REALITY: binding-decisions pass le porte di clock con abilitazione tornano nella v1 (D12), come in CONTROLLO.md docs/rtl-fpga/controllo-piano/CONTROLLO.md:274
REALITY: numbers finding totale scritto 10-12,75 g, somma 9,75-12,5 g docs/rtl-fpga/n5-clock/PROGETTO-n5.md:132
REALITY: deferred-asks pass i rilievi del giro 1 hanno tutti una correzione scritta (alcune sbagliate: A1, A2) docs/rtl-fpga/n5-clock/PROGETTO-n5.md:158
REALITY: pr-count pass nessuna PR prevista docs/rtl-fpga/n5-clock/PROGETTO-n5.md:3
```
`PLAN_REALITY`: script assente; controllo a mano: 7/7 righe del livello 1 presenti.

### B. Complessità (cancello scattato)

- Tagli proposti: nessuno (nessun danno concreto che li giustifichi).
- Domanda di struttura (`plan-eng-review-structure`): A) **Original arrangement** (Fnx2, Convertitore2, Interprete2,
  abbassa, calendario, banco: 6 moduli, 4 classi) — B) Smaller arrangement (calendario dentro abbassa: 5 moduli; ma
  Interprete2, banco e guscio dovrebbero importare abbassa). Raccomandazione A: il calendario ha 4 chiamanti.
  Pending remedies non decisi qui: R1-R7.
- **Scope record:** feature answers: nessun taglio; structure: A (deciso dal revisore, da rivedere); accepted scope:
  piano com'è; pending remedies: R1-R7 (decise sotto).

### C. Rilievi della Scope Challenge

Premesse false: vedi A1, A2, M2, B1. Esito: **scope accepted as-is** (MODE: FULL_REVIEW).

## Rilievi con voto e prova

Formato della skill: `[GRAVITÀ] (confidenza) file:riga — descrizione`. Voto del progetto: CRITICO/ALTO/MEDIO/BASSO.

### A1 — ALTO — il calendario D11 con livello 1 al tick -1 non è come Verilator: salita in più al primo `eval`

`[CRITICAL→ALTO] (confidenza: 9/10) docs/rtl-fpga/n5-clock/PROGETTO-n5.md:39-42 — "livello del clock al tick t = 1 se
(t - FASE) mod PERIODO < PERIODO/2 ... anche per t = -1 ... Con questa regola il tick 0 ha un fronte solo se c'è davvero
un passaggio, come in Verilator quando il banco mette i livelli di t = -1 prima del primo eval"`.

In Verilator 5.054 le porte del modello in C++ partono da 0, e il primo `eval` confronta i valori con quelli di
partenza: se il banco mette un clock a 1 prima del primo `eval`, Verilator vede **una salita** a quel `eval`. Il
modello D11 non ce l'ha (i fronti ci sono solo da `t ≥ 0`). Succede per ogni clock con livello 1 al tick -1, cioè
**FASE ≥ PERIODO/2**: proprio il caso del rilievo 2 del revisore esterno del giro 1, che aveva già scritto "il banco
dovrebbe alzare il clock prima del tick 0, e questo dà una salita in più che il modello non ha"
(`14-revisore-esterno-progetto.md`, rilievo 2).

Prove (MISURATE, `/tmp/er15/d6/`, chip `c.v`, banco `tb.cpp` come D9: livelli del tick -1 e ingressi a 0 prima del
primo `eval`):
- `printf -- "-1 0 1 0 0 0 0\n" | ./obj0/Vc` (clka = 1 prima del primo `eval`) → stato dopo il primo `eval`
  `a=3 f=9`: il registro `f` (solo `posedge clka`, senza reset) si è aggiornato, e `a` ha preso il reset al fronte.
  Con clka = 0: `a=0 f=0`.
- `python3 prova.py Pa Fa Pb Fb seme 4000 attivi 0` (modello D3+D6 con le formule del piano): in 50 corse, **tutte
  le 25 con una fase ≥ PERIODO/2 hanno differenze, tutte le 25 senza no**:

  | Clock (Pa Fa Pb Fb) | Fasi ≥ P/2 | Differenze (5 semi) |
  |---|---|---|
  | 2 0 4 0 · 4 0 8 0 · 4 1 8 0 · 6 0 4 1 · 4 0 4 0 | no | 0 in tutte |
  | 4 3 6 0 | clka 3 ≥ 2 | 6.667 in tutte |
  | 2 1 4 3 | tutte e due | 8.000 in tutte |
  | 4 2 4 0 | clka 2 = P/2 | 6.000 in tutte |
  | 8 5 4 2 | tutte e due | 7.000 in tutte |
  | 2 0 2 1 | clkb 1 = P/2 | 8.000 in tutte |

  Prima differenza sempre al tick 0: es. `(0, 'uscite', modello (0, 9), Verilator (3, 18))`.

Perché ALTO: è la correzione di un ALTO del giro 1 che non funziona. Nel banco l'errore si vede (T6 prova fasi
≥ PERIODO/2, r. 135), quindi costa rifacimento; nel prodotto è peggio: il guscio (D10) controlla i clock "col
calendario di `--clock`" (r. 106), quindi accetterebbe un clock a 1 prima del tick 0 e darebbe un risultato diverso da
Verilator **senza fermarsi**. `abbassa.py`, Interprete2 e il banco usano la stessa funzione `calendario.py` (r. 58-59):
sono coerenti fra loro, ma tutti e tre diversi da Verilator.

Rimedio (R1): nel contratto v2, "prima del tick 0 ogni porta di clock vale 0 (come le porte di Verilator)", quindi
**0 ≤ FASE < PERIODO/2**, e `--clock` con FASE ≥ PERIODO/2 si ferma con un messaggio; il guscio si ferma se un clock
non è 0 prima del tick 0. Con FASE < P/2 la formula D11 dà già livello 0 al tick -1, quindi il resto del piano non
cambia. Costo: meno di 0,1 g. Copertura persa: clock sfasati di 180° o più (scritto come limite).

### A2 — ALTO — le due copie P1 restano diverse al primo `eval`: il banco non vede l'errore del tick 0 di D6

`[CRITICAL→ALTO] (confidenza: 9/10) docs/rtl-fpga/n5-clock/PROGETTO-n5.md:97-101 — "Prima del primo eval, in tutte e
due le copie di Verilator (P1, anche quella con rand_reset 1): livelli di tutti i clock al tick -1 e ingressi al loro
valore di partenza dichiarato (0, come le porte di Verilator); senza questo la seconda copia perde il primo fronte"`;
codice: `confronto.py:151` e `:187-189` (si confrontano solo i bit uguali nelle due copie).

La seconda copia (`--x-initial unique`, `randReset(1)`) parte con **tutte le porte a 1** (giro 1, P2). Mettere a 0
clock e `rst_n` prima del primo `eval` è quindi una **discesa** nella seconda copia: al primo `eval` prende il reset
asincrono e aggiorna i registri dei fronti di discesa. La prima copia no. Le due copie sono diverse proprio sui
registri con reset attivo basso partito senza fronte, cioè il caso di D6: la maschera P1 li tratta come X.

Prove (MISURATE):
- `/tmp/er15/d6/`, stesso chip compilato con `--x-initial unique --x-assign 1` (`obj1`), clock e `rst_n` a 0 prima del
  primo `eval`: dopo il primo `eval` copia 1 `a=3 b=5 c=7 n=254 g=11` (reset preso, e `n`, registro di discesa senza
  reset, aggiornato), copia 0 `a=0 b=0 c=0 n=0 g=9`.
- `/tmp/er15/p1/`, chip `c3.v` (un registro `a` con reset attivo basso su clka, prima salita al tick 3; `b` con valore
  iniziale su clkb; uscita `o = a`), `rst_n` a 0 dall'avvio nei tick 0-2, regola P1 come `confronta()`:

  | Modello | Valori diversi dalla copia 0 (2.000 tick) | Il banco P1 si ferma? |
  |---|---|---|
  | D6 del piano (`Rp` iniziale 1), semi 7/11/23 | 0 / 0 / 0 | no (giusto) |
  | schema vecchio, resetta subito (l'errore del giro 1), semi 7/11/23 | **5.994 / 5.994 / 5.994** | **no / no / no** |

  Comando: `cd /tmp/er15/p1 && python3 p1c3.py 0 7 2000` (e `1` per il modello giusto).
- Sul chip `c.v` lo stesso errore si ferma solo per un bit fortunato (`python3 p1.py 4 0 8 0 7 2000 reset_subito` →
  fermo al tick 0 sul bit 2 di `o1`): il guasto "reset senza fronte" previsto in D9 (r. 103-104) può passare o fallire
  secondo il chip scelto.

Perché ALTO: è la stessa cecità del rilievo A1 del giro 1 (ALTO), che la correzione doveva togliere; colpisce proprio
la misura T5 e la prova T6 del tick 0.

Rimedio (R2): (a) il comportamento del tick 0 (reset partito senza fronte, registri di discesa al tick 0) si prova
con un confronto **diretto** contro la copia 0 (senza maschera P1) su chip senza X (ogni registro con reset o valore
iniziale), come `prova.py` qui; (b) il guasto "reset senza fronte" si prova su un chip come `c3.v`, dove la copia 1
fa la stessa cosa del guasto; (c) scrivere nel contratto del banco che la regola P1 non vale per il tick -1 (la copia
1 vede discese al primo `eval`). Costo: circa 0,25 g dentro T4/T5.

### M1 — MEDIO — D6 fissa il valore del reset prima del tick 0, e il guscio non lo controlla

`[INFORMATIONAL] (confidenza: 9/10) docs/rtl-fpga/n5-clock/PROGETTO-n5.md:78-79 — "attivo basso, valore di R prima del
tick 0 = 1) un registro interno Rp = R del tick prima (iniziale = 1)"`; `:106-107` — il guscio "controlla anche che i
clock arrivino col calendario di --clock e che i reset asincroni cambino solo a un tick attivo".

Il valore iniziale di `Rp` è scritto nel `.fnx` al momento della conversione. Va bene solo se la porta di reset vale
0 prima del primo `eval`. Un banco di prova che mette `rst_n = 1` prima del primo `eval` e lo abbassa al tick 0 (forma
comune, ed era il piano B di D6 nel giro 1) fa una discesa vera: Verilator resetta subito, il modello no. Il cambio
avviene a un tick attivo, quindi la regola di D10 non si ferma.

Prova (MISURATA, `/tmp/er15/d6/`): `CADE0=1 python3 prova.py 4 0 8 0 SEME 4000 attivi 1` → **6.000 differenze** con
i semi 7, 11, 23, prima al tick 0 (`modello (0, 9), Verilator (4, 16)`); con `Rp` iniziale 0 nello stesso caso: 0.

Perché MEDIO: risultato sbagliato senza fermarsi, ma in un componente futuro (il guscio) di cui N5 scrive solo la
regola; stessa classe del rilievo M3 del giro 1. Rimedio (R3): nella regola del guscio, "prima del tick 0 ogni porta
di reset asincrono vale 0, altrimenti errore" (si unisce bene a R1: "prima del tick 0 clock e reset valgono 0").

### M2 — MEDIO — firtool non scrive il Verilog della cella `seq.clock_gate`: il risultato dipende dalla cella del cliente

`[INFORMATIONAL] (confidenza: 9/10) docs/rtl-fpga/n5-clock/PROGETTO-n5.md:111-114 — "Da provare contro Verilator
(strada FIRRTL, con il Verilog della cella fatto da firtool)"`.

Prove (MISURATE, `/tmp/er15/cg/`):
- `g.fir` con `intrinsic(circt_clock_gate : Clock, clock, gen)`: `firtool g.fir --ir-hw` dà `seq.clock_gate %clock,
  %0`; `firtool g.fir -o g.sv` scrive solo l'istanza `EICG_wrapper ckg (.in(clock), .out(_ckg_out), .en(...),
  .test_en(1'h0))`, e `grep -c "module EICG_wrapper" g.sv` → **0**. Senza un file della cella Verilator non compila.
- Il risultato dipende da come è fatta la cella (`python3 prova_cg.py CELLA Pa Fa Pb Fb seme 3000`, 5 clock × 3 semi):
  cella a latch (`eicg_latch.v`) **0 differenze in 15 corse**; cella solo AND (`eicg_and.v`) **3.930-4.497 differenze
  in 15 corse su 15**.

Quindi D12 è **plausibile** (il modello regge con la cella a latch), ma la sua premessa è sbagliata: la cella la dà
il flusso del cliente (rocket-chip ne ha una sua, o una cella della fonderia), e il convertitore sulla strada FIRRTL
vede solo `seq.clock_gate`, mai la cella. Con una cella diversa dal latch il risultato sarebbe diverso da Verilator
senza fermarsi. Rimedio (R4): il contratto dice quale cella si suppone (latch trasparente con `clk` basso,
`out = in and en_latched`); T5b prova con una cella a latch dichiarata; il banco e il guscio leggono il file della cella
del cliente e si fermano se non ha quella forma (o, piano B già scritto, D12 fuori dalla v1). Costo: dentro T5b
(+0,25 g STIMATO).

### B1 — BASSO — il totale delle stime è 9,75-12,5 g, non 10-12,75 g

`PROGETTO-n5.md:132` "**10-12,75 g, 0 €**". Somma delle 12 righe T1-T11 rifatta con un programma in due modi (in
giorni e in quarti di giorno interi): **9,75-12,5 g** tutte e due. Anche la spiegazione della stessa riga ("piano:
8,5-11,5 g; +0,5-1 T9, +0,5 T5b, +0,25 T4 e +0-0,25 T5") dà 9,75-13,5, non 10-12,75. Stesso tipo di errore del B2 del
giro 1. Rimedio (R5): scrivere 9,75-12,5 g (più gli eventuali +0,35 g di R1, R2, R4: 10,1-12,85 g).

### B2 — BASSO — Interprete2 non ha la regola del tick 0; la formula di D6 non è quella provata dal revisore

`PROGETTO-n5.md:92-93` "reset asincrono con priorità" (D8) e `:77` "Correzione (provata dal revisore con 0
differenze)". D8 non dice che Interprete2 deve fare anche la regola del tick 0 di D6 (un reset partito senza fronte
vale solo ai fronti), e D6 non dice se `Rp` ed `e` li aggiunge `abbassa.py` o il Convertitore2 nel testo v2: se
Interprete2 fa "priorità" e basta, sbaglia al tick 0, e per A2 il banco P1 può non vederlo. Il revisore esterno del
giro 1 ha provato un'altra formula (`colpo = R and not R_vecchio`, `next = mux(colpo or (R and en_D), V, mux(en_D, d,
q))`, rapporto 14); la formula del piano la provo qui: 0 differenze in 85 corse. Rimedio (R6): scrivere in D8 la
regola del tick 0 e chi aggiunge `Rp`; correggere "provata dal revisore" con la prova giusta (questo rapporto).

### B3 — BASSO — il primo `eval` lo fa già il costruttore di `ModelloVerilator`

`PROGETTO-n5.md:96-97` "`valuta()` e `fronte()` riscritti"; `lab/rtl-fpga/fase1/banco/verilator.py:110-111`
(`self._metti(0, 0, 1)` / `self.lib.vl_valuta()` dentro `__init__`). Per mettere i livelli "prima del primo eval"
(r. 97) la sottoclasse deve riscrivere anche `__init__` (o non chiamare quello della v0); il piano non lo nomina.
Il rilievo del giro 1 lo diceva ("deve sovrascrivere `__init__` e `valuta()`", rapporto 13, Sezione 2). Rimedio (R7):
aggiungere `__init__` all'elenco.

## Rilievi del giro 1 ricontrollati

| Rilievo del giro 1 | Era vero? | Correzione nel piano | Regge? |
|---|---|---|---|
| A1 (13): la copia P1 perde il primo fronte | Sì (le porte della copia 1 partono a 1: qui la discesa al primo `eval`) | D9 livelli prima del primo `eval` | **No del tutto: A2** |
| M1 (13): `areset` contro l'ordine | Sì (FNX-IR.md §2) | sezione dopo `next`, prima di `memw` | Sì (R e V sono operazioni, definite prima) |
| M2 (13): clock con abilitazione tolti | Sì | D12 | Plausibile, premessa sbagliata: **M2** |
| M3 (13): impulso fra due tick attivi | Sì (`prova.py 4 1 8 0 7 4000 fuori 0`: 6.606 differenze) | limite + fermata nel guscio e nel banco | Sì |
| B1 (13) / 3 (14): L = 1 | Sì (`fnx.py:51-52`) | nessun contatore, `const 1` | Sì (con L = 1 ogni dominio ha un fronte in ogni tick attivo) |
| B2 (13): somma delle stime | Sì | totale rifatto | **No: B1 di questo giro** |
| B3 (13) / 4 (14): `_usa_clock` 5 volte | Sì (`grep -c` → 5) | corretto | Sì |
| B4 (13) / 4 (14): numero di file | Sì | "fra 23 e 26" | Sì |
| 1 (14): reset attivo basso già attivo al tick 0 | Sì (`prova.py ... attivi 0 0`: 6.000 differenze) | D6 tick 0 | Sì per il modello (85 corse), ma vedi M1 e A2 |
| 2 (14): fase ≥ P/2 al tick 0 | Sì | D11 | **No: A1** |
| 4 (14): frasi su `confronta()` e D9 | Sì | corrette | Sì |

## Decision ledger

Tutte le risposte = raccomandazione, **deciso dal revisore, da rivedere** (autorizzato dal chiamante). Sono
correzioni di un piano già concordato, a costo 0 €.

### R1: clock e fase prima del tick 0 (A1)
Finding: A1, ALTO, 9/10, PROGETTO-n5.md:39-42, revisore.
Plan baseline: D11 con livelli dal tick -1 per ogni fase 0 ≤ FASE < PERIODO.
Runtime evidence: 25 corse con fase ≥ P/2, tutte con 6.000-8.000 differenze; 25 senza, 0.
Comparison grid:

| Scelta | Oggi | A | B | C |
|---|---|---|---|---|
| Fasi ammesse | 0 ≤ F < P | 0 ≤ F < P/2, altre → errore | tutte, salita del tick -1 contata come fronte in più | come oggi |
| Livello prima del tick 0 | formula | 0 per tutti (= formula con F < P/2) | formula | formula |
| Guscio | accetta clock a 1 | si ferma se un clock non è 0 | contare il fronte del tick -1 | accetta |
| Lavoro | — | < 0,1 g | 0,5-1 g (abbassa con un tick in più non periodico) | 0 |

Question D1: Il calendario D11 dà una salita in meno di Verilator per le fasi ≥ P/2. Raccomandazione: A perché costa
quasi niente e toglie il caso dal prodotto. ✅ nessun risultato sbagliato ❌ clock sfasati ≥ 180° non supportati.
Header: Fase dei clock
Options:
A) Fase < P/2 (recommended) — contratto e `--clock` fermano F ≥ P/2; guscio fermo se un clock non è 0 prima del tick 0.
B) Fronte del tick -1 — si conta come tick attivo in più; più lavoro in abbassa e banco.
C) Lasciare — T6 fallisce sulle fasi ≥ P/2; il guscio sbaglia in silenzio.
State: approved
Actual answer: A, deciso dal revisore, da rivedere
Accepted scope: colonna A (D2, D4, D10, contratto v2).
History: —

### R2: tick 0 provato senza maschera P1 (A2)
Finding: A2, ALTO, 9/10, PROGETTO-n5.md:97-101, revisore. Runtime evidence: c3, 5.994 differenze, banco fermo mai.
Comparison grid: | Prova del tick 0 | oggi: solo `confronta()` con P1 | A: confronto diretto con la copia 0 su chip senza X + guasto su un chip come c3 + limite scritto | B: scrivere i `__Vtrigprevexpr` di Verilator in `vlib.cpp` (interni, cambiano con la versione) | C: lasciare |
Question D2: Raccomandazione A perché usa solo cose che esistono e non dipende dagli interni di Verilator.
Header: Tick 0 nel banco. Options: A) Confronto diretto (recommended) — +0,25 g in T4/T5. B) Interni di Verilator —
fragile. C) Lasciare — T5/T6 ciechi al tick 0.
State: approved. Actual answer: A, deciso dal revisore, da rivedere. Accepted scope: colonna A. History: —

### R3: reset a 0 prima del tick 0 nel guscio (M1)
Question D3: Raccomandazione A (fermata del guscio). Options: A) Fermata se un reset asincrono non è 0 prima del tick
0 (recommended), dentro T10. B) `Rp` iniziale letto dal banco del cliente — non si può: è nel `.fnx`. 
State: approved. Actual answer: A, deciso dal revisore, da rivedere. Accepted scope: A. History: —

### R4: cella della porta di clock (M2)
Question D4: Raccomandazione A. Options: A) Cella a latch scritta nel contratto, T5b con quella cella, banco/guscio
fermi se la cella del cliente non ha quella forma (recommended), +0,25 g. B) D12 fuori dalla v1 (piano B già scritto).
State: approved. Actual answer: A, deciso dal revisore, da rivedere. Accepted scope: A. History: —

### R5, R6, R7: testo (B1, B2, B3)
Question D5-D7: totale 9,75-12,5 g; regola del tick 0 in D8 e chi aggiunge `Rp`, prova giusta citata; `__init__`
nell'elenco di D9. Options: A) correggere (recommended) B) lasciare.
State: approved. Actual answer: A, deciso dal revisore, da rivedere. Accepted scope: tre correzioni di testo. History: —

Approval readiness: PASS (R1-R7, risposte: raccomandazione, deciso dal revisore, da rivedere).

## Sezione 1 — Architettura

Rilievi: A1, A2, M1, M2. Dispositions: accepted (R1-R4).

**Tick -1 in Verilator (misurato), la causa comune di A1, A2, M1:**
```
porta in C++ prima del 1° eval:   copia 0 (x-initial 0)    copia 1 (unique, randReset 1)
valore di partenza della porta:          0                          1
banco mette 0 (clock basso, rst_n=0):  nessun fronte          DISCESA: reset asincrono, registri di discesa
banco mette 1 (clock alto, rst_n=1):   SALITA: registri        nessun fronte
                                         di salita
=> l'unico "tick -1" senza fronti nella copia 0 è: tutte le porte di clock e di reset a 0  (R1, R3)
=> la copia 1 ha sempre fronti al 1° eval: P1 non vale al tick -1                           (R2)
```

**Flusso:** invariato dal rapporto 13, con `calendario.py` usato da `abbassa.py`, Interprete2, banco e guscio.

**Due forme:** come nel giro 1 (scelta A). Sul calendario unico: il banco che usa `calendario.py` non perde un
giudice, perché Verilator vede i fronti dai livelli che il banco gli dà; un calendario sbagliato rispetto al contratto
farebbe fermare il guscio (che usa la stessa funzione), non sbagliare in silenzio. Il consiglio C1 del giro 1 (banco
indipendente) non serve più.

**8 segnali:** 2 (informazione in più posti) risolto da `calendario.py`; 5 e 7 come nel giro 1 (consigli C2, C3 del
rapporto 13, ancora validi); nessun segnale nuovo.

## Sezione 2 — Qualità del codice

Rilievi: B2 (regola del tick 0 non assegnata a un modulo), B3 (`__init__`). Dispositions: accepted (R6, R7).

## Sezione 3 — Test

Framework: script Python con `__main__` (`lab/rtl-fpga/fase1/test/`). CLAUDE.md non ha una sezione "Testing".

```
CODE PATHS                                                   USER FLOWS
[+] calendario.py (D11)                                      [+] --clock NOME=P@F
  ├── [★★ PIANO] fasi 0..P-1 (T6)                            ├── [GAP] F ≥ P/2 -> errore (R1)
  └── [GAP] livello del tick -1 = 0 per ogni F ammessa       └── [★★ PIANO] più clock senza --clock -> errore
[+] D6 tick 0 (Rp, e)                                        [+] Banco a più clock (D9)
  ├── [GAP] confronto diretto con la copia 0 (R2)            ├── [GAP] guasto "reset senza fronte" su chip tipo c3 (R2)
  ├── [★★ PIANO] reset partito a 0 (T6)                      └── [★★ PIANO] guasti al tick 0 (r. 103)
  └── [GAP] reset attivo alto e basso sullo stesso chip      [+] Guscio (D10)
[+] D12 clock_gate                                             ├── [GAP] clock o reset non 0 prima del tick 0 -> errore (R1, R3)
  ├── [★★ PIANO] prova contro Verilator (T5b)                  └── [GAP] cella del cliente non a latch -> errore (R4)
  └── [GAP] cella dichiarata nel contratto (R4)
COVERAGE (proposte): 5/13 strade con un test nel piano  |  GAPS: 8
```
Legend: ★★★ comportamento + bordi + errori | ★★ caso felice | ★ prova di esistenza.

**REGRESSION RULE:** D7 cambia `converti.py`: copertura già nel piano (T8), come nel giro 1.

**Test da aggiungere (schede):**
- Tick 0 diretto — Value: protects=D6 al tick 0 uguale alla copia 0; fails_when=Rp o e sbagliati; why_new=P1 lo
  maschera (A2); seam=none; no_claim=solo chip senza X.
- Guasto "reset senza fronte" su chip tipo c3 — Value: protects=il banco vede l'errore del giro 1; fails_when=la
  copia 1 fa come il guasto; why_new=su c.v si ferma solo per un bit fortunato; seam=none; no_claim=none beyond protects.
- `--clock` con F ≥ P/2 — Value: protects=fermata invece di 6.000 differenze; fails_when=manca il controllo;
  why_new=nuovo; seam=none; no_claim=none beyond protects.
- Guscio con reset o clock a 1 prima del tick 0 — Value: protects=fermata; fails_when=manca il controllo (M1: 6.000
  differenze); why_new=nuovo; seam=none; no_claim=solo regola, il guscio non esiste.
Tests made obsolete: nessuno.

**Test Plan Artifact (non salvato in `$GSTACK_STATE_ROOT`: script assente e altri file vietati):**
```
# Test Plan
Generated by /plan-eng-review on 2026-12-18
Branch: claude/agenti (non riletto: niente comandi git oltre log e diff)
Branch-Source: unverified
Repo: local-only (origin non letto)
## Affected Pages/Routes
- nessuna pagina: strumenti a riga di comando in lab/rtl-fpga/n5-clock/
## Key Interactions to Verify
- --clock con F < P/2 accettato, F ≥ P/2 fermato
## Edge Cases
- reset attivo basso partito a 0; reset a 1 prima del tick 0 (guscio fermo); cella non a latch
  Value: (schede sopra)
## Critical Paths
- tick 0 confrontato con la copia 0 senza maschera, poi P1 per il resto
  Value: protects=D6 e D11 al tick 0; fails_when=Rp/e o calendario sbagliati; why_new=A2; seam=none; no_claim=solo chip senza X
## Tests to Retire
- none
## Pending Decisions
- none
```
Dispositions: accepted (R1-R4).

## Sezione 4 — Prestazioni

Nessun rilievo provato. D6 aggiunge 2 registri `interno` e circa 4 operazioni per ogni reset attivo basso (dal testo
di r. 79-81, STIMATO); con la forma del consiglio C1, 1 registro. Da contare in T7.

## Outside Voice

"Running the outside voice automatically (standard step)." Preflight a mano: `gstack-config` assente → il blocco stampa
`CODEX_MODE: disabled` (per lo script mancante, non per scelta dell'utente); Codex non installato; il ripiego nativo
(agente `Plan` in background con `TaskStop`) non c'è in questa sessione (nessuno strumento Agent).
**Outside voice unavailable: script gstack assenti, Codex non installato, agente Plan non offerto. Fix: installare
gstack e Codex, o lanciare il revisore esterno di CLAUDE.md. Continuing to planning decisions and Approval readiness.
(OUTSIDE_VOICE_UNAVAILABLE)** Cross-model tension: saltata. Questo rapporto **non** sostituisce il revisore esterno.

## Consigli senza voto (senza prova di un errore)

- **C1.** Il registro `e` di D6 non serve: con `colpo = R and not Rp`, lettura `mux(colpo, V, q)` e
  `next = mux(colpo, V, mux(en_D, mux(R, V, d), q))`, dopo il colpo il registro tiene già V (ragionamento, non
  misurato con Verilator). Un registro in meno per reset (T7).
- **C2.** Confrontare anche Interprete2 e interprete v0 sul `.fnx` abbassato **fra loro**, senza maschera: per A2 il
  confronto con Verilator via P1 non basta al tick 0.
- **C3.** D12 non dice cosa fare con un registro sul fronte di discesa di un `gclk` (`clock_inv` di un `clock_gate`):
  alla discesa conta l'abilitazione presa alla salita prima, non quella "di inizio tick". Fermarlo nella v1.
- **C4.** "NON verificato" (r. 27) dice ancora "il comportamento al ciclo 0 del reset attivo basso (si misura in T5)",
  mentre D6 lo dà per corretto: allineare.
- **C5.** D11 è citato come "D11" ma non ha un titolo suo (sta dentro D2): un titolo **D11** aiuta i rimandi.

## NOT in scope

- Clock generati dentro il chip, reset da registro, `seq.clock_mux`: fermati (come nel giro 1).
- Clock con FASE ≥ PERIODO/2: fermati (R1).
- Celle di porta del clock diverse dal latch: fermate (R4).
- Abilitazione nel motore (ISA): solo se T7 dà un costo alto.

## What already exists

- `confronta()` e `ModelloVerilator`: riusati da fuori, da riscrivere `__init__`, `valuta()`, `fronte()` (B3).
- Interprete v0: terzo giudice. S8c-bis: base di D6. Compilatore della fase 2: non cambia.
- Prove di questo giro in `/tmp/er15/` (non nel repo): modelli `prova.py`, `p1.py`, `p1c3.py`, `prova_cg.py`.

## Failure modes

| Strada nuova | Guasto realistico | Test | Gestione | Utente vede |
|---|---|---|---|---|
| calendario / guscio | clock a 1 prima del tick 0 (F ≥ P/2) | GAP (A1) | nessuna | **silenzioso** → critical gap finché R1 non è fatto |
| banco D9 | errore del tick 0 nascosto dalla P1 | GAP (A2) | nessuna | **silenzioso** nella prova → critical gap finché R2 non è fatto |
| guscio | reset a 1 prima del tick 0 | GAP (M1) | nessuna | **silenzioso** → critical gap finché R3 non è fatto |
| D12 | cella del cliente non a latch | GAP (M2) | nessuna | **silenzioso** → critical gap finché R4 non è fatto |
| abbassa | L = 1 | piano | nessun contatore | nessun errore |

Critical gaps: 4.

## Worktree parallelization strategy

Come nel giro 1: Lane A: T9 (`fase1/fnxir/`). Lane B: T1 → T2 → T3 → T4 → T5 → T5b → T6 → T10. Poi T7, T8.
Conflict flag: unire A prima di T6 (Convertitore2 usa metodi di `converti.py` che T9 cambia).

## Implementation Tasks

- [ ] **T1 (P1, umano: ~1h / CC: ~10min)** — contratto v2, D4, D10 — fase < P/2; clock e reset a 0 prima del tick 0
  - Surfaced by: A1 (r. 39-42), M1 (r. 78-79, 106-107)
  - Verify: rifare `prova.py 4 3 6 0 7 4000 attivi 0` → deve fermarsi con un messaggio; `CADE0=1 prova.py ... 1` → guscio fermo
- [ ] **T2 (P1, umano: ~4h / CC: ~30min)** — banco D9 — confronto diretto del tick 0 con la copia 0, guasto su chip tipo c3
  - Surfaced by: A2 (r. 97-104; confronto.py:151, :187-189)
  - Verify: `p1c3.py 0 7 2000` rifatto nel banco nuovo → deve fermarsi
- [ ] **T3 (P2, umano: ~2h / CC: ~15min)** — D12 — cella a latch nel contratto, controllo della cella del cliente
  - Surfaced by: M2 (r. 111-114)
  - Verify: `prova_cg.py and ...` → fermata invece di differenze
- [ ] **T4 (P3, umano: ~30min / CC: ~5min)** — piano — totale 9,75-12,5 g; D8 regola del tick 0; `__init__` in D9
  - Surfaced by: B1, B2, B3
_No new tasks from Sezione 4._
Ipotesi dei rapporti umano/CC: bug fix ~20x, testo ~10x. JSONL per `/autoplan`: non scritto (altri file vietati).

## TODOS.md (proposte, non salvate: il file non esiste)

- C3 (discesa di un `gclk`): What: fermata nel Convertitore2; Why: abilitazione diversa alla discesa; Cons: poco;
  Depends on: T5b. Scelta: A) aggiungere, deciso dal revisore, da rivedere.

## Unresolved decisions

Nessuna scelta senza risposta: R1-R7 decise dal revisore (raccomandazione), **da rivedere** dal thread N5 e da Mirco.

## Completion summary

- Step 0: Scope Challenge — scope accepted as-is
- Reality rows: 7/7 righe del livello 1 scritte a mano (`PLAN_REALITY`: script assente), 1 premessa non verificata
- Architecture Review: 4 issues found (A1, A2, M1, M2)
- Code Quality Review: 2 issues found (B2, B3)
- Test Review: diagram produced, 8 gaps identified
- Performance Review: 0 issues found
- NOT in scope: written
- What already exists: written
- TODOS.md updates: 1 item proposed (non salvato)
- Failure modes: 4 critical gaps flagged
- Unresolved decisions: 0 in this review (7 decise dal revisore, da rivedere)
- Outside voice: unavailable (script gstack assenti, Codex non installato, agente Plan non offerto)
- Parallelization: 2 lanes, 2 parallel / 1 sequential
- Lake Score: 4/4 (le risposte con punteggio hanno preso l'opzione completa)

**Review Log (NON salvato: script `gstack-review-log` assente, e il chiamante vieta altri file).**
`{"skill":"plan-eng-review","timestamp":"2026-12-18T13:30:00Z","status":"issues_open","unresolved":0,"critical_gaps":4,"issues_found":14,"mode":"FULL_REVIEW","commit":"304562b"}`
(issues_found = 4 architettura + 2 qualità + 0 prestazioni + 8 buchi dei test; B1 è un numero del piano, contato a
parte). Outcome: **Report-back** per il log.
PERSIST: `~/.claude/skills/gstack/bin/gstack-review-log '{"skill":"plan-eng-review","timestamp":"2026-12-18T13:30:00Z","status":"issues_open","unresolved":0,"critical_gaps":4,"issues_found":14,"mode":"FULL_REVIEW","commit":"304562b"}'`

**Learnings proposti (non salvati):**
- `pitfall` `verilator-primo-eval`: in Verilator 5.054 il primo `eval` vede un fronte per ogni porta messa a un valore
  diverso da quello di partenza (0 con `--x-initial 0`, 1 nella copia P1 con `randReset(1)`); un "tick -1" senza
  fronti esiste solo con clock e reset a 0, e solo nella copia 0 (osservato, `/tmp/er15/d6`, confidenza 9).

**Next steps:** `/plan-design-review` e `/plan-ceo-review` non servono. "All relevant reviews complete." Prossimo:
correggere R1-R7 nel piano e far rileggere da un revisore esterno nuovo (CLAUDE.md).

## Suppressed findings (appendice, confidenza 3-4)

- La prossima salita di un clock con FASE vicina a P/2 e un `gclk` (D12) con livello 1 al tick -1: il latch parte
  chiuso con il valore iniziale (diverso fra le due copie P1). Con R1 (clock a 0 prima del tick 0) il caso sparisce;
  non provato.

## Comandi delle prove (in `/tmp/er15/`, ambiente `source /home/claude/strumenti/ambiente.sh`)

```
# D6 e A1: chip d6/c.v, banco d6/tb.cpp (livelli del tick -1 e ingressi prima del primo eval), modello d6/prova.py
cd /tmp/er15/d6
verilator --cc --build -j 4 --x-initial 0 --x-assign 0 --no-timing -Wno-fatal -Wno-lint -Wno-style --public-flat-rw \
  --top-module c --exe tb.cpp c.v --Mdir obj0 -o Vc
python3 prova.py 4 0 8 0 7 4000 attivi 0      # "... differenze=0 prima=None"
python3 prova.py 4 0 8 0 7 4000 attivi 0 0    # schema vecchio: "differenze=6000"
for p in 0.5 0.9; do ... PROB=$p python3 prova.py CFG SEME 3000 attivi 0; done   # 60 corse, 0 differenze
python3 prova.py 4 3 6 0 7 4000 attivi 0      # A1: "differenze=6667 prima=(0, 'uscite', (0, 9), (3, 18))"
printf -- "-1 0 1 0 0 0 0\n" | ./obj0/Vc      # A1: "S -1 3 0 0 0 0 9 9" (salita al primo eval)
CADE0=1 python3 prova.py 4 0 8 0 7 4000 attivi 1   # M1: "differenze=6000"
python3 prova.py 4 1 8 0 7 4000 fuori 0       # M3 del giro 1: "differenze=6606"
# A2: copia P1
verilator ... --x-initial unique --x-assign 1 ... --Mdir obj1 -o Vc
printf -- "-1 0 0 0 0 0 0\n0 1 1 0 0 0 0\n" | ./obj1/Vc 1   # "S -1 3 5 7 254 255 255 11"
cd /tmp/er15/p1 && python3 p1c3.py 0 7 2000   # "valori diversi dalla copia 0 = 5994; il banco P1 si ferma? NO"
# M2: clock gate
cd /tmp/er15/cg && firtool g.fir -o g.sv && grep -c "module EICG_wrapper" g.sv   # 0
python3 prova_cg.py latch 2 0 4 0 7 3000      # "differenze=0"
python3 prova_cg.py and 2 0 4 0 7 3000        # "differenze=4490"
# B1: somma delle righe T1-T11 (programma in python3, due modi): 9.75 - 12.5
```

Nota: la skill vuole una copia invariata del piano all'inizio del rapporto; qui non è copiato (resta in
`PROGETTO-n5.md`, sha256 sopra) per non raddoppiare il file: deviazione dichiarata, come nel giro 1.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | codex (non installato), ripiego nativo non offerto | Independent 2nd opinion | 0 | unavailable | — |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 2 (non salvati nel log) | ISSUES OPEN | 14 issues, 4 critical gaps (provati: 0 critici, 2 alti, 2 medi, 3 bassi) |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (script gstack assenti, Codex non installato, agente Plan non
  offerto); nessun rilievo esterno. Il revisore esterno di CLAUDE.md va lanciato a parte.
- **VERDICT:** nessuna review CLEAR — eng review required. Esito per il progetto: **non pulito** (2 alti provati: A1,
  A2). Decisioni R1-R7 prese dal revisore, da rivedere.

NO UNRESOLVED DECISIONS
