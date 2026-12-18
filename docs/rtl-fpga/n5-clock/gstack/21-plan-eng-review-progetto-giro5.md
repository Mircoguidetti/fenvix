# 21 — plan-eng-review sul progetto N5, giro 5 (`PROGETTO-n5.md` dopo le correzioni del giro 4)

- **Skill:** gstack `plan-eng-review` (commit gstack `c2a5f2a`, letta da `/tmp/gstack/plan-eng-review/`: `SKILL.md`,
  `sections/preamble.md`, `sections/review-sections.md` letta tutta (1.788 righe), `sections/checklist.md`,
  `manifest.json`). Fatta a mano da un'istanza di Claude (revisore), 18/12/2026. Gli script `gstack-*` non ci sono
  (`~/.claude/skills/gstack` non esiste): dove la skill li chiama ho scritto "script assente" e ho fatto il passo a mano.
- **Bersaglio (fisso):** `docs/rtl-fpga/n5-clock/PROGETTO-n5.md`, sha256 `56a2f76c…56034a85b78`, commit `048c4f7`
  (HEAD, ramo `claude/agenti`); correzioni del giro 4 = `git diff 4b92590 048c4f7 -- PROGETTO-n5.md`.
- **Contesto letto:** rapporti 19 e 20 (tutti); `contratti/FNX-IR.md` (§2, riga `reg ... INIZIALE [interno]`);
  `fase1/banco/verilator.py` (tutto) e `confronta()` di `fase1/banco/confronto.py`; `controllo-piano/CONTROLLO.md`
  r. 265-301; `PIANO-v4.md` r. 70-74 e 440-475; `testbench-clienti/STIMA.md` r. 145-170.
- **Prove:** solo in `/tmp/er21/` (chip e banchi nuovi, scritti da me, diversi da quelli dei giri 3-4). Strumenti:
  `source /home/claude/strumenti/ambiente.sh` (Verilator 5.054).
- Nessun file del repo è cambiato tranne questo rapporto. Niente commit.
- Ai punti di approvazione ho scelto la raccomandazione: ogni scelta è segnata **"deciso dal revisore, da rivedere"**.

## Esito in breve

**NON PULITO: 0 critici, 1 alto provato, 0 medi, 1 basso.**

Cosa regge (provato oggi):
- **D6 senza il registro `e`** (`e_ora = R and not Rp`, `Rp` con `next = R`, iniziale 1): **0 differenze contro
  Verilator in 330 corse** su un chip nuovo con 3 clock, due reset attivi bassi, uno attivo alto, salita e discesa,
  registro con valore iniziale e reset, memoria fra domini. Rifatto in un secondo modo (forma D3 con `fnx_tick`):
  0 differenze in 120 corse. Lo schema vecchio con `e` dà lo stesso risultato (0 su 120). Tutti i guasti di `Rp` che ho
  messo apposta si vedono. La correzione è giusta.
- **D9, fronti dello stesso tick nello stesso `eval` e ingressi in un `eval` a parte:** il mio banco segue alla lettera
  questo testo: 0 fermate false in 330 corse (confronto stretto a ogni tick attivo, uscite e stato).
- **Stime:** totale 9,75-12,75 g giusto, rifatto in due modi (`/tmp/er21/calcoli/stime.py`).
- **D10 è onesto:** non scrive più regole a tavolino e dice che ogni forma non provata diventa una fermata.

Cosa non regge (ALTO):
- **A1: D10/T10 non è completo.** Le forme sono descritte e misurate con l'`eval` del banco C++ D9, ma il guscio è un
  modulo SystemVerilog dentro un banco UVM o cocotb (`PIANO-v4.md` r. 444). Misurato oggi: (1) due banchi con le
  **stesse porte allo stesso `eval`** danno risultati **opposti** in Verilator (ingresso nuovo dal C++ prima
  dell'`eval`: `p` = valore nuovo; ingresso con `<=` da un banco SV: `p` = valore vecchio); (2) un clock diviso nel
  banco con `<=` dà un risultato sbagliato **dentro un solo `eval`** con il calendario giusto: è fuori dalle forme
  (a)-(e) e passerebbe senza fermata. Il rimedio del revisore esterno del giro 4 ("provare anche con un banco
  SystemVerilog con driver `<=`", rapporto 20 r. 69) è stato tolto.

## Cosa ho verificato / cosa NON ho verificato

**Verificato (programma, oggi, `/tmp/er21/`):** D6 senza `e` contro Verilator in due modi (`d6/modello.py`,
`d6/alta.py`, `d6/abbassato.py`); 7 guasti messi apposta in D6; banchi SV e C++ per D10 (`d10/`), con un `main` C++ che
conta gli `eval`; somma delle stime in due modi.

**NON verificato:**
- Il codice di N5 non esiste: le prove usano un banco a mano che segue D9 e un modello a mano che segue D3, D6, D8, D11.
- cocotb: non installato (come nel giro 4). Non so come scrive le porte cocotb rispetto al fronte: non l'ho verificato.
- Clocking block di UVM: non provato oggi (il driver con `<=` del rapporto 20 è la forma che lo rappresenta).
- Che la domanda a Mirco su D12 sia stata fatta: non verificabile dal repo.
- Ricerca sul web: non fatta (Aside e Codex assenti); nessun rilievo dipende dal web.

## Passi della skill fatti (in ordine)

| Passo della skill | Fatto | Note |
|---|---|---|
| Scope gate | Sì | bersaglio nominato dal chiamante (eccezione 2): niente menu |
| Preamble `gstack-skill-start` | Script assente | modo degradato; sessione lanciata da un altro agente; niente telemetria |
| Shared preamble `e9d45b034bd7` | Letto | |
| Brain Context | Script assente | nessun digest |
| Aside / ricerca web | Aside assente | "Search unavailable — proceeding with in-distribution knowledge only." |
| Design Doc Check | Script assente | "No design doc found" |
| Prerequisite Skill Offer (`/office-hours`) | Saltato | sessione lanciata da un agente (la skill lo salta) |
| Review record e write policy | Sì | file del rapporto = questo file (chiesto dal chiamante) |
| Prior Learnings | Script assente | domanda cross-project: B (solo progetto), deciso dal revisore, da rivedere; non salvata. Applicati a mano i learnings proposti nel rapporto 19: `reset-attivato-con-il-fronte` e `guasti-finestra-reset` (confermato: vedi guasto `rp_fermo0`) |
| Retrospective learning (`git log`) | Sì | 5 commit sul piano (`eb8d595`, `304562b`, `9d2a25d`, `60beee2`, `048c4f7`), nessun revert. Area che si ripete: regola del guscio D10 (giri 3, 4 e ora 5) |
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

**Cosa esiste già:** convertitore v0, interprete v0, banco `confronta()` con P1, compilatore della fase 2. Nessun codice
N5 nel repo oltre `lab/rtl-fpga/n5-clock/prova-divisore`. Il guscio non esiste (fase 5).

**Minimo che serve:** D6 e D9 sono giusti. Serve solo completare T10 (A1): banchi SystemVerilog nella misura, due forme
in più, regola del guscio scritta per un modulo SV e non per l'`eval`. Nessun cambio di architettura.

**Complessità (STIMATO dal testo, come nei giri 3-4):** circa 11 file nuovi o cambiati, 4 classi nuove. Il cancello B
scatta.

**Search check:** nessun modello nuovo di architettura. [Layer 1]. **TODOS:** `TODOS.md` non esiste.
**Distribuzione:** nessun artefatto da pubblicare.

**Reality rows (a mano, script assente).** Premesse nuove o cambiate del giro 4 (7 premesse, unverified=1):

| Premessa del piano | Stato | Prova |
|---|---|---|
| D6: senza `e` lo schema dà lo stesso risultato (r. 83-87) | VERO | 330 + 120 corse, 0 differenze |
| D9: fronti dello stesso tick nello stesso `eval`, ingressi in un `eval` a parte (r. 122-125) | VERO per il banco D9 | 330 corse, 0 fermate false |
| D9: "il giro 4 li ha visti tutti" anche per "`Rp` aggiornato male" (r. 118-121) | FALSO come citazione (vero oggi) | B1 |
| D10: le forme (a)-(e) misurate con il banco D9 bastano per il guscio (r. 132-137) | FALSO | A1: (b) e (f) uguali alle porte, opposte in Verilator; clock diviso nel banco fuori elenco |
| D10: "il guscio guarda ogni `eval`" (r. 138) | FALSO per il guscio del piano | `PIANO-v4.md` r. 444: modulo SV con DPI, non un osservatore di `eval` |
| Totale 9,75-12,75 g (r. 168) | VERO | `stime.py`, due modi |
| 4 aziende IA su 13 con più clock | RIPORTATO | `aziende-ai/ANALISI.md` r. 469; non verificabile da qui |

```
REALITY: premise-table finding 7 premesse, 2 false (D10), 1 citazione sbagliata (D9), 1 riportata (unverified=1) docs/rtl-fpga/n5-clock/PROGETTO-n5.md:132
REALITY: already-done pass nessun codice N5 nel repo oltre prova-divisore; git log 048c4f7 lab/rtl-fpga/n5-clock/
REALITY: surface-check finding il banco D9 scrive le porte da ctypes e chiama eval: non può fare un <= di un banco SV lab/rtl-fpga/fase1/banco/verilator.py:119
REALITY: binding-decisions pass D12 aspetta il sì di Mirco (r. 147-149); non verificabile dal repo docs/rtl-fpga/n5-clock/PROGETTO-n5.md:147
REALITY: numbers pass totale 9,75-12,75 g rifatto in due modi (/tmp/er21/calcoli/stime.py) docs/rtl-fpga/n5-clock/PROGETTO-n5.md:168
REALITY: deferred-asks finding il rimedio del rapporto 20 chiedeva un banco SystemVerilog con driver <=; il piano misura solo con il banco D9 docs/rtl-fpga/n5-clock/gstack/20-revisore-esterno-progetto-giro4.md:69
REALITY: pr-count pass nessuna PR prevista docs/rtl-fpga/n5-clock/PROGETTO-n5.md:4
```
`PLAN_REALITY`: script assente; controllo a mano: 7/7 righe del livello 1 presenti.

### B. Complessità (cancello scattato)

- Tagli proposti: nessuno (nessun danno concreto che li giustifichi).
- Domanda di struttura (`plan-eng-review-structure`): A) **Original arrangement** (Fnx2, Convertitore2, Interprete2,
  abbassa, calendario, banco: 6 moduli, 4 classi) — B) Smaller arrangement (calendario dentro abbassa: 5 moduli).
  Raccomandazione A: il calendario ha 4 chiamanti (D3 r. 60-61). Pending remedies non decisi qui: R1-R2.
- **Scope record:** feature answers: nessun taglio; structure: A (deciso dal revisore, da rivedere); accepted scope:
  piano com'è; pending remedies: R1-R2 (decise sotto).

### C. Rilievi della Scope Challenge

Premesse false: D10 (A1); citazione sbagliata: D9 (B1). Esito: **scope accepted as-is** (MODE: FULL_REVIEW).

## Controllo dei rilievi del giro 4

| Rilievo del giro 4 | Correzione nel piano | Regge? | Prova di oggi |
|---|---|---|---|
| 19-A1 ALTO: regola "reset solo con un fronte" rovesciata | D10 non scrive regole: T10 le misura, forma (c) | **Sì** per il banco C++ | il dato 66/66 è citato giusto (r. 131) |
| 19-M1 MEDIO: clock dello stesso tick in `eval` diversi | D9 "stesso `eval`" (r. 124); D10 forma (e) | **In parte**: giusto per il banco D9; nel guscio SV un clock diviso dal banco sbaglia **in un solo `eval`** | A1, prova 2 |
| 19-B1 BASSO: elenco della copia 1 non solo X | r. 114-117 | **Sì** (testo). Il limite del piano B chiesto da R3 del giro 4 non è scritto (consiglio C6) | lettura |
| 19-B2 BASSO: testo vecchio "tick 0" in D9 e T4 | un elenco solo, T4 nuova | **Sì** | lettura r. 118-125, 160 |
| 20-ALTO: banchi UVM con `<=` sul fronte | forme (b), (c), (d) da misurare "con il banco D9" | **No**: il banco D9 non può fare un `<=`, e alle porte (b) è uguale a una forma C++ che dà il risultato opposto | A1, prova 1 |
| 20-BASSO: il registro `e` non serve | `e` tolto (r. 83-87), `Rp` nei guasti, in D8 e in T5 | **Sì** | 330 + 120 corse, 0 differenze |

## Prova di D6 senza `e` (MISURATO)

Chip `/tmp/er21/d6/c.v` (nuovo): clock `ca`, `cb`, `cc`; `r1` (salita `ca`) e `r2` (discesa `cb`) con reset attivo
basso `rst_n`; `r3` (salita `cc`) e `r5` (salita `ca`, valore iniziale 0xC3) con reset attivo basso `rst2_n`; `r6` con
reset attivo alto `rst_h`; `r4` senza reset su salita `cb` che legge `r1` e `r3`; memoria scritta su `ca` e letta da
`r7` su `cc`. Banco C++ `tb.cpp` come D9: `--vpi --public-flat-rw --x-initial 0 --x-assign 0`, randReset 0, primo
`eval` con tutto a 0 (reset attivi bassi già attivi), poi a ogni tick attivo un `eval` con gli ingressi nuovi e i
clock del tick prima (uscite lette qui), poi un `eval` con i livelli di tutti i clock del tick (stato letto qui); ai
tick non attivi solo l'`eval` dei livelli. Confronto stretto di tutto a ogni tick attivo.
Modello a mano (`modello.py`) con le formule del piano alla lettera: calendario D11; `e_ora = R and not Rp`; lettura
`mux(e_ora, V, q)`; `next = mux(e_ora, V, mux(en_D, mux(R, V, d), q))`; `Rp` = R a ogni tick attivo, iniziale 1;
reset attivo alto `e_ora = R`. 10 calendari (rapporti 1:1:1, 1:2:3, 2:1:3, 2:3:4, 3:2:1, ..., fasi da 0 a 5, primo
tick attivo anche ≠ 0), 3 semi, reset tenuto attivo dall'avvio per 0, 1, 5, 16 tick attivi, poi impulsi a caso.

| Variante del modello | Corse con differenze | Note |
|---|---|---|
| **piano (senza `e`)** | **0 / 120** | anche 0 / 90 con impulsi frequenti (p = 0,4) e 0 / 90 rari (p = 0,03) |
| **secondo modo: forma D3 con `fnx_tick`** (`abbassato.py`, L = 2-30) | **0 / 120** | |
| schema vecchio con `e` | 0 / 120 | uguale: `e` non serve |
| guasto: `Rp` fermo a 0 (reset senza fronte) | 60 / 120 | visto solo con il reset attivo per 5 o 16 tick dall'avvio (con 0-1: guasto senza effetto, come nel giro 4) |
| guasto: `Rp` fermo a 1 | 120 / 120 | |
| guasto: `Rp` aggiornato solo ai fronti di `ca` | 117 / 120 | |
| guasto: `Rp` iniziale 0 | 90 / 120 | non visto con reset attivo 0 tick dall'avvio (giusto: nessun effetto) |
| guasto: `Rp` = R di due tick prima | 120 / 120 | |
| guasto: `next` senza il `mux(R, V, d)` interno | 120 / 120 | senza `e` questo mux tiene V finché R è alto: ora conta a ogni reset, non solo al tick 0 |

```
cd /tmp/er21/d6 && python3 modello.py piano   # variante piano: corse 120, corse con differenze 0, confronti diversi 0
python3 abbassato.py                           # forma D3 (fnx_tick), D6 senza e: corse 120, con differenze 0
```

**Esito su D6: corretto.** La frase "dopo il tick del fronte `q` vale già V e resta V finché R è alto" (r. 85-86) è
giusta e misurata.

## Prova su D10 (MISURATO)

Chip `/tmp/er21/d10/m.v`: `p <= d` su salita `clka` (senza reset); `ra <= ra + 1` su `clka`; `rb <= ra` su salita
`clkb`.

**Prova 1 — stesse porte, risultato opposto.**
```
f: (banco C++, d e clka cambiati prima dello stesso eval)  dopo il fronte 1 porte clka=1 d=10 -> p=10
b: (banco SV, always @(posedge clka) d <= 10*i)            fine del passo t=5 porte clka=1 d=10 -> p=0
f: ... fronte 2: clka=1 d=20 -> p=20          b: ... t=15: clka=1 d=20 -> p=10
```
In tutti e due i casi, alla fine del passo, le porte sono `clka` 0→1 e `d` vecchio→nuovo. Verilator dà `p` = nuovo
nel primo e `p` = vecchio nel secondo. Quindi nessuna funzione che guarda solo le porte di ogni `eval`
(`tick_da_fronti()` "provata nel banco", r. 139-140) può essere giusta per tutte e due: qualsiasi regola sbaglia
una delle due. La forma C++ (f) non è nell'elenco (a)-(e); la forma (b) non si può fare con il banco D9, che scrive le
porte da ctypes e poi chiama `eval` (`verilator.py` r. 119-141).

**Prova 2 — clock diviso nel banco, un solo `eval`, calendario giusto, risultato sbagliato.**
```
nba   (always @(posedge clka) clkb <= ~clkb)            t=5 clka=1 clkb=1 ra=1 rb=1   t=25 ... ra=3 rb=3
bloc  (always @(posedge clka) clkb = ~clkb)             t=5 clka=1 clkb=1 ra=1 rb=0   t=25 ... ra=3 rb=2
indip (due generatori con ritardo, stessi istanti)      t=5 clka=1 clkb=1 ra=1 rb=0   t=25 ... ra=3 rb=2
```
Il modello FNX-IR (tutti leggono i valori di inizio tick) dà `rb` = 0, 2, 4, ...: uguale a `bloc` e `indip`,
**diverso** da `nba` (rb = 1, 3, 5, ...). Con un `main` C++ che chiama `eval` una volta per passo
(`main_eval.cpp`): `eval n.2 tempo=5 clka=1 clkb=1 ra=1 rb=1`: i due fronti stanno nello **stesso `eval`**, con il
calendario 1:2 giusto. Quindi la forma (e) ("fronti in due `eval` diversi") non la prende, il controllo del calendario
la passa, e nessuna delle forme (a)-(e) la descrive: con il testo di oggi il guscio darebbe un risultato sbagliato senza
messaggio, contro D5 ("messaggio, mai risultato sbagliato").

## Rilievi con voto e prova

Formato della skill: `[GRAVITÀ] (confidenza) file:riga — descrizione`. Voto del progetto: CRITICO/ALTO/MEDIO/BASSO.

### A1 — ALTO — D10/T10: forme e misura pensate per l'`eval` del banco C++, ma il guscio è un modulo SystemVerilog

`[CRITICAL] (confidenza: 9/10) docs/rtl-fpga/n5-clock/PROGETTO-n5.md:132-140 — "**T10 le misura** con il banco D9
contro Verilator, una per ogni forma di banco: (a) ... (e) fronti di due clock dello stesso tick in due `eval`
diversi. Ogni forma diventa una regola provata (0 differenze su più semi) oppure una **fermata con errore** del guscio.
Il guscio guarda ogni `eval` ..."`; `docs/rtl-fpga/PIANO-v4.md:444-445 — "Il guscio è un modulo SystemVerilog generato
da noi con le stesse porte del chip: a ogni fronte di clock passa gli ingressi al motore e prende le uscite via
DPI-C"`; `lab/rtl-fpga/fase1/banco/verilator.py:119-141` (`imposta` scrive le porte, `valuta`/`fronte` chiamano
`vl_valuta`).

Il piano è onesto (niente regole a tavolino, fermata per le forme non provate), ma non completo:
1. **La misura non può produrre le forme dei banchi UVM.** Il banco D9 è un driver C++/Python sopra `eval`: non può
   fare un `<=` di un processo SystemVerilog. La forma (b), e (c) e (d) quando il cambio viene da `<=`, si possono solo
   imitare. L'imitazione più naturale ("cambio l'ingresso nello stesso `eval` del fronte") è la forma C++ (f), che dà
   il risultato **opposto** (prova 1). Una misura fatta così "prova" la regola sbagliata del giro 3, quella che il
   rapporto 20 ha mostrato sbagliata fino a 18.672 tick su 20.000.
2. **L'osservatore "ogni `eval`" non basta.** (b) e (f) danno le stesse porte allo stesso `eval` con risultati opposti
   (prova 1); il clock diviso nel banco con `<=` sta in un solo `eval` con il calendario giusto e sbaglia (prova 2).
   Il guscio del piano (modulo SV con DPI) non vede `eval`: vede eventi e regioni di SystemVerilog. La regola va
   scritta in quei termini (cosa legge il guscio nel suo `always @(posedge ...)`, e cosa fa se un fronte arriva nello
   stesso istante dopo che ha già passato il tick al motore).
3. **Elenco incompleto e nessuna regola per le forme fuori elenco.** Mancano almeno (f) ingressi o reset cambiati dal
   C++ prima dello stesso `eval` del fronte (la forma più comune dei `main` C++ di Verilator; il giro 4 l'ha misurata:
   0/66 senza reset, 66/66 con un reset attivato) e (g) clock diviso o generato nel banco (prova 2). Il piano dice
   "ogni forma diventa una regola o una fermata" solo per le forme elencate: una forma non elencata non si ferma.

Perché ALTO e non CRITICO: il guscio non esiste e N5 non lo spedisce; ma l'uscita di T10 sono "regole nel contratto
v2" e `tick_da_fronti()` (r. 139-140), e oggi il metodo porta a una regola sbagliata senza messaggio o a non vedere
una forma che sbaglia. È lo stesso tipo di rilievo dei giri 3 e 4 (votati ALTO). Rimedio (R1) sotto.

### B1 — BASSO — D9: "il giro 4 li ha visti tutti" vale anche per "`Rp` aggiornato male", che il giro 4 non ha provato

`docs/rtl-fpga/n5-clock/PROGETTO-n5.md:118-121 — "`Rp` aggiornato male in D6, fase sbagliata, ... (il giro 4 li ha
visti tutti con il confronto stretto, 132 corse senza fermate false, RIPORTATO)"`;
`gstack/19-plan-eng-review-progetto-giro4.md:150 — "`e` aggiornato con `R` invece di `e_ora` | 66 / 132"`.

Il giro 4 ha messo guasti su `e`, non su `Rp`. Il fatto oggi è vero (misurato qui: 4 guasti di `Rp` visti in 60-120 corse
su 120), ma la citazione non lo era. Inoltre, come per `e`, "reset senza fronte" si vede solo con il reset attivo per
almeno 2 tick attivi dall'avvio (60/120: solo `lungo0` 5 e 16): T4 non lo scrive. Solo testo: nessun risultato sbagliato.
Rimedio (R2): citare questo rapporto per `Rp` e scrivere in T4 la condizione sullo stimolo.

## Decision ledger

Tutte le risposte = raccomandazione, **deciso dal revisore, da rivedere** (autorizzato dal chiamante). Sono correzioni
di testo e di prove dentro un piano già concordato, a costo 0 €.

### R1: misura e regola del guscio (A1)
Finding: A1, ALTO, 9/10, PROGETTO-n5.md:132-140, revisore.
Plan baseline: T10 misura le forme (a)-(e) con il banco D9; "il guscio guarda ogni `eval`" (correzione del giro 4).
Runtime evidence: prova 1 (`p` = 10 contro 0 con le stesse porte); prova 2 (`rb` = 1 contro 0 in un solo `eval`);
`verilator.py` r. 119-141 (il banco non fa `<=`).
Comparison grid:

| Scelta | Oggi | A | B |
|---|---|---|---|
| Banchi usati in T10 | solo banco D9 (C++/Python) | banco D9 **più** banchi SV con `verilator --binary --timing` (già usato nel giro 4): driver `<=`, clock diviso nel banco con `<=` e con `=`, generatori indipendenti | solo banco D9 |
| Forme | (a)-(e) | (a)-(e) più (f) C++ nello stesso `eval` e (g) clock generato o diviso nel banco | (a)-(e) |
| Dove si scrive la regola | "ogni `eval`" | eventi del modulo SV (cosa legge il guscio nel suo `always`; un fronte nello stesso istante dopo il tick già passato → fermata) | "ogni `eval`" |
| Forme fuori tabella | nessuna regola | limite scritto nel contratto: fuori tabella = non supportato | nessuna regola |
| R2 (citazione `Rp`) | in sospeso | in sospeso | in sospeso |
| Lavoro | T10 0,75-1 g | +0,25-0,5 g in T10 (STIMATO: 3-4 banchi SV piccoli) | 0 |

Question D1: T10 misura le forme del guscio solo con il banco C++ D9 e le descrive per `eval`; misurato: due forme con le
stesse porte danno risultati opposti, e un clock diviso nel banco sbaglia in un solo `eval`. Raccomandazione: A perché è
l'unica che misura le forme dei banchi UVM per cui esiste il guscio, e chiude le forme non elencate con un limite
scritto. ✅ nessun risultato sbagliato nelle forme note, misura vera dei banchi SV ❌ +0,25-0,5 g.
Header: Misura del guscio
Options:
A) Banchi SV e forme f, g (recommended) — T10 con banchi SV oltre al banco D9, forme (f) e (g), regola per il modulo SV, forme fuori tabella = non supportate; +0,25-0,5 g.
B) Lasciare — misura solo con il banco D9; (b) non si può fare, (f) e (g) restano fuori.
State: approved
Actual answer: A, deciso dal revisore, da rivedere
Accepted scope: colonna A (testo di D10 e di T10, stima di T10 1-1,5 g).
History: —

### R2: citazione dei guasti di `Rp` e stimolo di T4 (B1)
Question D2: Raccomandazione A. Options: A) "guasti di `e` provati nel giro 4, di `Rp` nel giro 5 (rapporto 21)"; in T4
"reset tenuto attivo per almeno 2 tick attivi dall'avvio in una parte delle corse" (recommended). B) lasciare.
State: approved. Actual answer: A, deciso dal revisore, da rivedere. Accepted scope: testo di D9 r. 118-121 e T4. History: —

Approval readiness: PASS (R1-R2, risposte: raccomandazione, deciso dal revisore, da rivedere).

## Sezione 1 — Architettura

Rilievi: A1. Dispositions: accepted (R1).

```
banco C++ (D9, forma f):  porte: d=nuovo, clk 0->1  -> eval  -> il chip legge d nuovo
banco SV (UVM, forma b):  @(posedge clk) d <= nuovo  -> stesso eval/istante -> il chip legge d vecchio
                          fine dell'istante: porte uguali a (f)  => una regola per "eval" sbaglia una delle due
banco SV, clock diviso:   @(posedge clka) clkb <= ~clkb -> clkb sale nella regione NBA dello stesso eval
                          -> rb legge ra già aggiornato; calendario giusto, un solo eval => (a)-(e) non lo vedono
guscio del piano:         modulo SV con DPI (PIANO-v4 r. 444): vede eventi SV, non eval
```

**Flusso:** invariato dal rapporto 13. **Due forme:** come nei giri 1-4 (scelta A). **8 segnali:** nessuno nuovo; il
segnale 2 (informazione in più posti) resta risolto da `calendario.py`.

## Sezione 2 — Qualità del codice

Rilievi: B1 (citazione). Dispositions: accepted (R2).

## Sezione 3 — Test

Framework: script Python con `__main__` (`lab/rtl-fpga/fase1/test/`). CLAUDE.md non ha una sezione "Testing".

```
CODE PATHS                                                   USER FLOWS
[+] D6 senza e (abbassa / Interprete2)                       [+] Guscio (D10) / tick_da_fronti()
  ├── [★★★ PROVATO a mano] 0 differenze (330 + 120 corse)     ├── [★★ PIANO] (a)-(e) con il banco D9
  └── [★★★ PROVATO a mano] 7 guasti, 6 sempre o quasi visti   ├── [GAP] (b) con un banco SV con <= (R1)
[+] Banco D9 (fronti nello stesso eval)                      ├── [GAP] (f) C++ nello stesso eval (R1)
  └── [★★★ PROVATO a mano] 0 fermate false (330 corse)        └── [GAP] (g) clock diviso nel banco -> fermata (R1)
COVERAGE (proposte): 4/7 strade con un test nel piano o provato  |  GAPS: 3
```
Legend: ★★★ comportamento + bordi + errori | ★★ caso felice | ★ prova di esistenza.

**REGRESSION RULE:** D7 cambia `converti.py`: copertura già nel piano (T8), come nei giri 1-4.

**Test da aggiungere (schede):**
- Banco SV con driver `<=` — Value: protects=regola del guscio giusta per UVM; fails_when=la regola usa i valori
  dell'`eval` del fronte; why_new=il banco D9 non può fare `<=`; seam=none; no_claim=cocotb non provato.
- Forma C++ (f) — Value: protects=regola giusta per i `main` C++; fails_when=la regola usa i valori vecchi;
  why_new=(f) non è in (a)-(e); seam=none; no_claim=none beyond protects.
- Clock diviso nel banco con `<=` — Value: protects=nessun risultato sbagliato in silenzio; fails_when=il guscio
  accetta due fronti dello stesso istante in regioni diverse; why_new=prova 2, fuori da (a)-(e); seam=none;
  no_claim=solo chip di prova.
- Guasto `next` senza `mux(R, V, d)` fra i guasti di T4 (consiglio C2).
Tests made obsolete: nessuno.

**Test Plan Artifact (non salvato in `$GSTACK_STATE_ROOT`: script assente e altri file vietati):**
```
# Test Plan
Generated by /plan-eng-review on 2026-12-18
Branch: claude/agenti
Branch-Source: git-raw
Repo: local-only (origin non letto)
## Affected Pages/Routes
- nessuna pagina: strumenti a riga di comando in lab/rtl-fpga/n5-clock/
## Key Interactions to Verify
- tick_da_fronti() / regola del guscio sulle forme (a)-(g), con banco D9 e banchi SV (verilator --binary --timing)
## Edge Cases
- reset attivo basso tenuto a 0 per 5 e 16 tick attivi dall'avvio (guasti di Rp)
  Value: protects=D6 nella finestra; fails_when=Rp sbagliato; why_new=giri 4-5; seam=none; no_claim=solo chip di prova
## Critical Paths
- guscio: clock diviso nel banco con <= -> fermata
  Value: protects=nessun risultato sbagliato; fails_when=controllo solo per eval; why_new=A1; seam=none; no_claim=guscio non esiste
## Tests to Retire
- none
## Pending Decisions
- none
```
Dispositions: accepted (R1, R2).

## Sezione 4 — Prestazioni

Nessun rilievo provato. Togliere `e` toglie un registro e porte per ogni reset attivo basso (meno istruzioni in T7). I
controlli di R1 stanno nel guscio, fuori dal motore.

## Outside Voice

"Running the outside voice automatically (standard step)." Preflight a mano: `gstack-config` assente → il blocco stampa
`CODEX_MODE: disabled` (per lo script mancante, non per scelta dell'utente); Codex non installato; il ripiego nativo
(agente `Plan` in background con `TaskStop`) non c'è in questa sessione.
**Outside voice unavailable: script gstack assenti, Codex non installato, agente Plan non offerto. Fix: installare
gstack e Codex, o lanciare il revisore esterno di CLAUDE.md. Continuing to planning decisions and Approval readiness.
(OUTSIDE_VOICE_UNAVAILABLE)** Cross-model tension: saltata. Questo rapporto **non** sostituisce il revisore esterno.

## Consigli senza voto (senza prova di un errore)

- **C1.** D8: scrivere che lo stato `Rp` di Interprete2 si aggiorna a **ogni tick attivo**, non solo ai fronti di un
  dominio (in D6 è chiaro dal `next = R` senza abilitazione; in D8 no). Il guasto "solo ai fronti" si vede (117/120),
  ma costa una fermata da capire.
- **C2.** T4: aggiungere ai guasti "`next` senza il `mux(R, V, d)` interno": senza `e` è il pezzo che tiene V finché R è
  alto (guasto visto 120/120).
- **C3.** Riga "Motivo" del totale (r. 168): 8,5 + 0,5 + 0,5 + 0 + 0,25 = 9,75, ma 11,5 + 1 + 0,5 + 0,25 + 0,5 = 13,75
  contro 12,75 scritto: il giorno di differenza è l'uscita delle porte di clock con abilitazione, senza numero.
  Scriverlo (es. "-1 g D12"). Il totale della tabella è giusto (due modi).
- **C4.** D10: "clock e reset valgono 0 prima del tick 0" va detto per un banco SV (valori iniziali delle variabili del
  banco, `initial` a tempo 0), non solo per un banco C++.
- **C5.** Consigli dei giri precedenti ancora aperti: C1 del giro 4 (come fare lo stretto con la copia 0 senza cambiare
  `confronta()`, che chiama `fronte()` su `vl0` e `vl1`, `confronto.py` r. 160-161); C2 (le "90 corse" sono su chip dei
  revisori: ora anche il mio, 330 corse); C3 ("registri a 0" o al valore iniziale: qui `r5` = 0xC3 in tutti e due);
  C4 (r. 27: il ciclo 0 del reset attivo basso è provato da cinque revisori).
- **C6.** R3 del giro 4 chiedeva anche il limite del piano B (una maschera P1 "solo sui nomi senza reset asincrono"
  copre anche registri senza reset che leggono registri con reset, e le uscite: `acc`, `o1`, `o3` nel giro 4,
  RIPORTATO): non è scritto (r. 117-118). Non l'ho rimisurato.

## NOT in scope

- Clock generati dentro il chip, reset da registro, `seq.clock_mux`: fermati (come nei giri 1-4).
- Clock con FASE ≥ PERIODO/2: fermati (D2).
- Porte di clock con abilitazione: fermate nella v1 (D12), decisione di Mirco.
- Il guscio vero: fase 5. N5 scrive le regole misurate e `tick_da_fronti()` (D10).
- cocotb: non installato; la sua forma resta da misurare quando lo è (fase 5b).

## What already exists

- `confronta()` e `ModelloVerilator`: riusati da fuori (D1, D9).
- Interprete v0: terzo giudice. S8c-bis: base di D6. Compilatore della fase 2: non cambia.
- `verilator --binary --timing` (5.054): già usato dal revisore esterno del giro 4 e qui per i banchi SV: serve a R1
  senza strumenti nuovi.
- Prove di questo giro in `/tmp/er21/` (non nel repo): `d6/c.v`, `d6/tb.cpp`, `d6/modello.py`, `d6/alta.py`,
  `d6/abbassato.py`, `d10/m.v`, `d10/tbf.cpp`, `d10/tbb.sv`, `d10/tbc_*.sv`, `d10/main_eval.cpp`, `calcoli/stime.py`.

## Failure modes

| Strada nuova | Guasto realistico | Test | Gestione | Utente vede |
|---|---|---|---|---|
| D6 senza `e` | `Rp` aggiornato male | provato a mano (4 guasti) | fermata del banco | chiaro |
| guscio D10 | banco UVM con `<=` misurato come forma C++ | GAP | regola sbagliata nel contratto | **silenzioso** → critical gap (termine gstack) finché R1 non è fatto |
| guscio D10 | clock diviso nel banco con `<=` (prova 2) | GAP | nessuna (fuori elenco, un solo `eval`) | **silenzioso** → critical gap finché R1 non è fatto |
| banco D9 | stimolo senza reset lungo all'avvio | — | guasto "reset senza fronte" non visto | nessun messaggio (copertura persa) |

Critical gaps (termine gstack: senza test, senza gestione, silenziosi): 2. Nel voto del progetto: un solo rilievo, A1 ALTO.

## Worktree parallelization strategy

Come nei giri 1-4: Lane A: T9 (`fase1/fnxir/`). Lane B: T1 → T2 → T3 → T4 → T5 → T6 → T10. Poi T7, T8.
Conflict flag: unire A prima di T6 (Convertitore2 usa metodi di `converti.py` che T9 cambia).

## Implementation Tasks

- [ ] **T1 (P1, umano: ~1h / CC: ~10min)** — piano D10 e T10 — banchi SV nella misura, forme (f) e (g), regola per il modulo SV, forme fuori tabella non supportate, stima T10
  - Surfaced by: A1 (r. 132-140)
  - Verify: `/tmp/er21/d10/objb/Vtbb` (p vecchio) e `/tmp/er21/d10/objf/Vm` (p nuovo) nella tabella di T10; `tbc_nba` deve dare la fermata del guscio
- [ ] **T2 (P3, umano: ~15min / CC: ~2min)** — D9 e T4 — citazione dei guasti di `Rp`, condizione sullo stimolo
  - Surfaced by: B1 (r. 118-121)
  - Verify: lettura
_No new tasks from Sezione 4._
Ipotesi dei rapporti umano/CC: testo ~10x. JSONL per `/autoplan`: non scritto (altri file vietati).

## TODOS.md (proposte, non salvate: il file non esiste)

- cocotb nella tabella di T10: What: misurare come cocotb scrive le porte rispetto al fronte; Why: il guscio serve
  anche a cocotb (fase 5b); Cons: cocotb non installato; Depends on: fase 5b. Scelta: A) aggiungere, deciso dal
  revisore, da rivedere.

## Unresolved decisions

Nessuna scelta senza risposta: R1-R2 decise dal revisore (raccomandazione), **da rivedere** dal thread N5 e da Mirco.

## Completion summary

- Step 0: Scope Challenge — scope accepted as-is
- Reality rows: 7/7 righe del livello 1 scritte a mano (`PLAN_REALITY`: script assente), 1 premessa non verificata
- Architecture Review: 1 issue found (A1)
- Code Quality Review: 1 issue found (B1)
- Test Review: diagram produced, 3 gaps identified
- Performance Review: 0 issues found
- NOT in scope: written
- What already exists: written
- TODOS.md updates: 1 item proposed (non salvato)
- Failure modes: 2 critical gaps flagged (termine gstack; nel voto del progetto: 1 alto)
- Unresolved decisions: 0 in this review (2 decise dal revisore, da rivedere)
- Outside voice: unavailable (script gstack assenti, Codex non installato, agente Plan non offerto)
- Parallelization: 2 lanes, 2 parallel / 1 sequential
- Lake Score: 1/1 (la risposta con punteggio ha preso l'opzione completa)

**Review Log (NON salvato: script `gstack-review-log` assente, e il chiamante vieta altri file).**
`{"skill":"plan-eng-review","timestamp":"2026-12-18T20:00:00Z","status":"issues_open","unresolved":0,"critical_gaps":2,"issues_found":5,"mode":"FULL_REVIEW","commit":"048c4f7"}`
(issues_found = 1 architettura + 1 qualità + 0 prestazioni + 3 buchi dei test). Outcome: **Report-back** per il log.

**Learnings proposti (non salvati):**
- `pitfall` `eval-non-basta-per-il-guscio`: in Verilator 5.054 un ingresso cambiato dal C++ prima dell'`eval` del fronte
  e uno cambiato con `<=` da un banco SV danno le stesse porte alla fine dell'istante ma risultati opposti; un clock
  diviso nel banco con `<=` sale nella regione NBA dello stesso `eval`. Le regole del guscio vanno misurate con banchi
  SV (osservato, `/tmp/er21/d10`, confidenza 9).
- `pattern` `d6-senza-e`: con `e_ora = R and not Rp` il `mux(R, V, d)` interno tiene il reset; il suo guasto si vede
  sempre (osservato, `/tmp/er21/d6`, confidenza 9).

**Next steps:** `/plan-design-review` e `/plan-ceo-review` non servono. "All relevant reviews complete." Prossimo:
correggere R1-R2 nel piano (testo), far rileggere da un revisore esterno nuovo (CLAUDE.md); poi T1.

## Suppressed findings (appendice, confidenza 3-4)

- Con un guscio SV che campiona gli ingressi nel suo `always @(posedge clk)` la forma (b) potrebbe venire giusta da
  sola (stessa regione del chip). Non provato: il guscio non esiste. Per questo A1 chiede la misura, non una regola.

## Comandi delle prove (in `/tmp/er21/`, ambiente `source /home/claude/strumenti/ambiente.sh`)

```
cd /tmp/er21/d6
verilator --cc --build -j 4 --vpi --public-flat-rw --x-initial 0 --x-assign 0 --no-timing -Wno-fatal -Wno-lint \
  -Wno-style --top-module c --exe tb.cpp c.v --Mdir obj0 -o Vc
python3 modello.py piano            # corse 120, corse con differenze 0
for v in con_e rp_fermo0 rp_fermo1 rp_solo_ca rp_init0 rp_ritardo2 senza_mux_R; do python3 modello.py $v; done
                                    # 0, 60, 120, 117, 90, 120, 120 su 120
python3 alta.py piano 0.4; python3 alta.py piano 0.03   # 0 su 90, 0 su 90
python3 abbassato.py                # forma D3: 0 su 120
cd /tmp/er21/d10
verilator --cc --build -j 4 --x-initial 0 --x-assign 0 -Wno-fatal -Wno-lint -Wno-style --top-module m --exe tbf.cpp m.v --Mdir objf -o Vm
verilator --binary -j 4 --timing --x-initial 0 --x-assign 0 -Wno-fatal -Wno-lint -Wno-style --top-module tbb tbb.sv m.v --Mdir objb
./objf/Vm; ./objb/Vtbb              # p nuovo contro p vecchio, stesse porte
verilator --binary -j 4 --timing -DNBA ... --top-module tbc_nba tbc_nba.sv m.v --Mdir objc_nba   # (idem -DBLOC, nessuna)
./objc_nba/Vtbc_nba                 # rb = ra nuovo (1, 3, 5): diverso dal modello
./obje/Ve                           # "eval n.2 tempo=5 clka=1 clkb=1 ra=1 rb=1": un solo eval
python3 /tmp/er21/calcoli/stime.py  # 9.75 - 12.75 in due modi
```

Nota: la skill vuole una copia invariata del piano all'inizio del rapporto; qui non è copiato (resta in
`PROGETTO-n5.md`, sha256 sopra) per non raddoppiare il file: deviazione dichiarata, come nei giri 1-4.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | codex (non installato), ripiego nativo non offerto | Independent 2nd opinion | 0 | unavailable | — |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 5 (non salvati nel log) | ISSUES OPEN | 5 issues, 2 critical gaps (provati: 0 critici, 1 alto, 0 medi, 1 basso) |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (script gstack assenti, Codex non installato, agente Plan non
  offerto); nessun rilievo esterno. Il revisore esterno di CLAUDE.md va lanciato a parte.
- **VERDICT:** nessuna review CLEAR — eng review required. Esito per il progetto: **non pulito** (1 alto provato: A1,
  misura del guscio solo con il banco C++). D6 senza `e` e D9 corretti davvero. Decisioni R1-R2 prese dal revisore,
  da rivedere.

NO UNRESOLVED DECISIONS
