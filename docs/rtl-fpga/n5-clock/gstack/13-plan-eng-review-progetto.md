# 13 — plan-eng-review sul progetto N5 (`PROGETTO-n5.md`)

- **Skill:** gstack `plan-eng-review` (commit gstack `c2a5f2a`, letta da `/tmp/gstack/plan-eng-review/`: `SKILL.md`,
  `sections/preamble.md`, `sections/review-sections.md` letta tutta, 1.788 righe, `sections/checklist.md`,
  `manifest.json`). Eseguita a mano da un'istanza di Claude (revisore), 18/12/2026.
- **Bersaglio (fisso):** `docs/rtl-fpga/n5-clock/PROGETTO-n5.md`, sha256 `e0de949f…fa6d7d`, commit del repo `eb8d595`.
- **Contesto letto:** `PROVA-DIVISORE.md`; `controllo-piano/CONTROLLO.md` r. 265-301; `contratti/FNX-IR.md`;
  `lab/rtl-fpga/fase1/fnxir/` (`converti.py`, `fnx.py`, `interprete.py`); `lab/rtl-fpga/fase1/banco/`
  (`verilator.py`, `confronto.py`, `vlib.cpp`); `fase2/compilatore/compila_fpga.py`; `fase1/test/test_banco.py`.
- **Prove:** solo in `/tmp/er13/` (nessun file del repo toccato tranne questo rapporto). Strumenti:
  `source /home/claude/strumenti/ambiente.sh` (Verilator 5.054, CIRCT 1.165).
- Ai punti di approvazione della skill ho scelto la raccomandazione: ogni scelta è segnata **"deciso dal revisore, da
  rivedere"**.

## Esito in breve

**NON pulito: 0 critici, 1 alto, 3 medi, 4 bassi provati.**

La parte centrale del progetto regge: la trasformazione D3 (un clock base con abilitazioni) scritta a mano su un chip
con 2 clock, fronti di salita e di discesa, memoria scritta in un dominio e letta in un altro, reset asincrono attivo
basso da porta, dà **0 differenze contro Verilator in 18 corse da 3.000 cicli** (rapporti 1:2, 2:3, 1:1 sfasato, 3:2,
1:3, fasi diverse). Il problema alto sta nel **banco di prova** (D9) e nella misura del ciclo 0 (T5): con il banco
come è scritto, la regola P1 del banco nasconde proprio gli errori del tick 0. Si corregge con poco (mettere i livelli
di tutti i clock e dei reset prima del primo `eval`, e guasti al tick 0 nel test del banco).

## Cosa ho verificato / cosa NON ho verificato

**Verificato (programma o lettura del codice, oggi):**
1. D3 contro Verilator (programma `/tmp/er13/modello.py` + `tb.cpp`, chip `due.v`): 0 differenze, 18 corse × 3.000
   cicli (dettagli nella prova P1 sotto).
2. Con il banco che imita `ModelloVerilator.__init__` (mette a 0 solo il primo clock), la copia di Verilator della
   regola P1 (`--x-initial unique`, `randReset(1)`) parte con gli altri clock e con `rst_n` a 1, perde il primo fronte e
   la maschera P1 nasconde gli errori del tick 0 (prove P2, P3, P4).
3. Un impulso di reset fra due tick attivi, anche più lungo di un tick base, sparisce nel modello (prova P5).
4. Forma MLIR del reset attivo basso: `comb.xor %rst_n, %true` + `seq.firreg … reset async %0` (circt-verilog 1.165 su
   `/tmp/er13/rn.v`): uguale a quanto scrive il piano.
5. `dpretet/async_fifo` (commit `606b27e`, licenza MIT, in `/tmp/pub/async_fifo`): in una variante con **un solo
   clock e reset attivi alti** (sed sui sorgenti, `/tmp/er13/fifo1/`), il convertitore v0 di oggi lo converte (12
   registri, 1 memoria, nessun errore). Quindi, tolti i due clock e il reset attivo basso, nessun altro controllo
   della v0 scatta su questo design. Questo riduce il "NON verificato" del piano, ma non lo chiude (vedi sotto).
6. Codice v0 citato dal piano: `_usa_clock` (converti.py r. 898-917), S8c-bis (r. 989-1001, 943-948, 1462-1465),
   `compila_fpga.py` r. 52, `confronta()` (confronto.py r. 129-205), `ModelloVerilator` (verilator.py r. 96-141).
7. Somma delle stime rifatta in due modi (programma in riga di comando, sotto: rilievo B2).

**NON verificato:**
- Il `dpretet/async_fifo` vero a due clock con il convertitore N5 (non esiste ancora).
- Che i clienti usino clock con abilitazione (ICG) o rapporti con molti tick attivi: nessun dato.
- Il testo pubblicato di IEEE 1800 (a pagamento).
- La ricerca sul web (passo "Search check") ha dato risultati poco utili: nessuna fonte usata per i rilievi.

## Passi della skill fatti (in ordine)

| Passo della skill | Fatto | Note |
|---|---|---|
| Scope gate | Sì | bersaglio nominato dal chiamante (eccezione 2): niente menu |
| Preamble `gstack-skill-start` | Script assente | modo degradato: `SESSION_KIND` trattato come sottoagente lanciato dal chiamante; niente telemetria |
| Shared preamble `e9d45b034bd7` | Letto | |
| Brain Context | Script assente | nessun digest |
| Aside / ricerca web | Aside assente | usata WebSearch (1 ricerca, risultati poco utili) |
| Design Doc Check | Script assente | "No design doc found" |
| Prerequisite Skill Offer (`/office-hours`) | Saltato | regola della skill: si salta per sessioni lanciate da un altro agente |
| Review record e write policy | Sì | file del rapporto = questo file (chiesto dal chiamante) |
| Prior Learnings | Script assente | domanda cross-project: scelta B (solo progetto), deciso dal revisore, da rivedere; non salvata |
| Retrospective learning (`git log`) | Sì | 8 commit N5, nessun revert; area che si ripete: buchi di Q5 (4 revisori su 8, `PROVA-DIVISORE.md`) |
| Confidence Calibration + Pre-emit gate | Sì | ogni rilievo con riga citata |
| Scope Challenge A (con reality rows a mano) | Sì | `gstack-plan-reality` script assente: righe fatte a mano |
| Scope Challenge B (complessità) | Sì | scatta (≥ 8 file, ≥ 2 classi nuove) |
| Scope Challenge C | Sì | |
| Sezione 1 Architettura (+ due forme, 8 segnali) | Sì | |
| Sezione 2 Qualità del codice | Sì | |
| Sezione 3 Test (5 passi, diagramma, piano dei test) | Sì | piano dei test non salvato in `$GSTACK_STATE_ROOT` (script assente, e il chiamante vieta altri file): è qui sotto |
| Sezione 4 Prestazioni | Sì | |
| Outside Voice | Non disponibile | preflight a mano: `gstack-config` assente → stampa `CODEX_MODE: disabled`; Codex non installato; il ripiego (agente Plan in background con TaskStop) non è offerto in questa sessione. Il revisore esterno lo lancia il chiamante (regola di CLAUDE.md) |
| TODOS.md | Sì | il file non esiste nel repo; proposte non salvate (sotto) |
| Approval readiness | Sì | |
| Required outputs, rapporto finale | Sì | |
| Review Log, dashboard, `gstack-review-read` | Script assente | campi del log scritti sotto come **non salvati** (Report-back) |
| Learning hooks, Brain write-back | Script assente / spento | learnings proposti sotto, non salvati |
| EXIT PLAN MODE GATE | Controlli 1-4 sul file; 5 non soddisfatto (script del log assente) | non in plan mode: niente ExitPlanMode |

## Scope Challenge

### A. Valutazione

**Cosa esiste già:** convertitore v0 (domini di clock: solo un ingresso, `_usa_clock` r. 898-917); interprete v0;
banco `confronta()` con regola P1 e test dei guasti (`test_banco.py`, 16 guasti); compilatore della fase 2 che legge
solo v0. Il piano li riusa da fuori (D1): giusto, perché 23-26 file fuori dalla fase 1 importano `converti` o
`interprete` (vedi B4).

**Minimo che serve:** v2 + Convertitore2 + abbassa + banco a più clock + reset attivo basso. Interprete2 (D8) non è
strettamente necessario (Verilator è già il giudice), ma è nel lavoro approvato ("Interprete e prove",
CONTROLLO.md r. 275) e aiuta a capire dove sta un errore: si tiene.

**Complessità (STIMATO dal testo del piano):** file nuovi o cambiati ≈ 10 (`fnxir2/` con Fnx2, Convertitore2,
Interprete2, `abbassa.py`, banco a più clock, `tick_da_fronti`; `contratti/FNX-IR-v2.md`; `converti.py` per D7; test
nuovi), classi nuove 4 (Fnx2, Convertitore2, Interprete2, sottoclasse di ModelloVerilator). Il cancello B scatta.

**Search check:** WebSearch "multi-clock RTL simulation convert clock domains to single base clock with clock enables
pitfalls emulation": risultati poco utili (forum MathWorks, brevetti USPTO, tra cui uno su "Clock generation and
distribution in an emulation system"). Nessuna fonte usata. La tecnica è [Layer 1] (nota negli emulatori), ma qui
l'equivalenza la prova la misura P1, non la ricerca.

**TODOS:** `TODOS.md` non esiste nel repo.

**Completezza:** i casi del tick 0, della maschera P1 e degli impulsi di reset fra tick attivi costano poco da
provare: vanno messi (rilievi A1, M3).

**Distribuzione:** nessun artefatto nuovo da pubblicare (solo codice in `lab/`).

**Reality rows (a mano, script `gstack-plan-reality` assente):**

Tabella delle premesse (11 premesse, unverified=1):

| Premessa del piano | Stato | Prova |
|---|---|---|
| Il convertitore v0 ferma clock generati e due domini | VERO | converti.py r. 913-917 |
| Ferma il reset attivo basso | VERO | converti.py r. 996-998 |
| Reset attivo basso = `comb.xor(rst_n, true)` | VERO | circt-verilog su `/tmp/er13/rn.v` |
| `async_fifo` commit `606b27e`, MIT | VERO | `git log -1` e `LICENSE` in `/tmp/pub/async_fifo` |
| `confronta()` vuole solo `imposta/valuta/fronte/stato` | QUASI | per Verilator vuole `stato_grezzo` e `cifre` (confronto.py r. 132-133, 163-164); la sottoclasse li eredita |
| `compila_fpga.py` r. 52 copia `f.clock` | VERO | r. 52 |
| 24 file importano la v0 | NON RIPRODUCIBILE | 23, 25 o 26 secondo il grep (B4) |
| `_usa_clock` chiamato in 4 punti | FALSO | 5 chiamate (B3) |
| Il guscio non esiste | VERO | `grep -rl guscio lab`: solo `ordine-uvm/margine.*` |
| 4 aziende IA su 13 con più clock | RIPORTATO | `aziende-ai/ANALISI.md` r. 469 lo dice; il dato di fondo non è verificabile da qui |
| Totale 9-12 g | FALSO di 0,5 g | somma delle righe 9-11,5 g (B2) |

```
REALITY: premise-table finding 11 premesse, 2 false, 1 riportata (unverified=1) docs/rtl-fpga/n5-clock/PROGETTO-n5.md:93
REALITY: already-done pass nessun codice N5 nel repo (lab/rtl-fpga/n5-clock/ ha solo prova-divisore; git log eb8d595) lab/rtl-fpga/n5-clock/
REALITY: surface-check finding ModelloVerilator.__init__ e valuta() mettono a 0 solo il clock 0 lab/rtl-fpga/fase1/banco/verilator.py:110
REALITY: binding-decisions finding "porte di clock con abilitazione" approvate in CONTROLLO.md e tolte dal piano senza dirlo docs/rtl-fpga/controllo-piano/CONTROLLO.md:274
REALITY: numbers finding totale scritto 9-12 g, somma 9-11,5 g; "4 punti" sono 5 docs/rtl-fpga/n5-clock/PROGETTO-n5.md:103
REALITY: deferred-asks finding clock con abilitazione rinviati senza piano B (rimando "piano B sotto" vuoto) docs/rtl-fpga/n5-clock/PROGETTO-n5.md:58
REALITY: pr-count pass nessuna PR prevista: lavoro in commit sul ramo claude/agenti docs/rtl-fpga/n5-clock/PROGETTO-n5.md:3
```
`PLAN_REALITY`: script assente; controllo a mano: 7/7 righe del livello 1 presenti.

### B. Complessità (cancello scattato)

- Tagli di funzioni proposti: nessuno (togliere T10 o Interprete2 restringerebbe il lavoro approvato senza un danno
  concreto: la skill vieta di raccomandarlo).
- Domanda di struttura (`plan-eng-review-structure`): A) **Original arrangement** (Fnx2, Convertitore2, Interprete2,
  abbassa, banco a più clock: 5 moduli, 4 classi) — B) Smaller arrangement (abbassa dentro Fnx2 come metodo: 4 moduli,
  4 classi; stesso lavoro, meno separazione fra testo e calendario). Raccomandazione A, perché `abbassa` ha una regola
  sua (il calendario dei tick) che va provata da sola. Pending remedies non decisi qui: R1-R8.
- **Scope record:** feature answers: nessun taglio; structure: A (deciso dal revisore, da rivedere); accepted scope:
  piano com'è; pending remedies: R1-R8 (poi decise sotto).

### C. Rilievi della Scope Challenge

1. B1 (binding-decisions / deferred-asks): vedi M2 sotto.
2. B2 e B3 (numbers): vedi bassi.
Esito: **scope accepted as-is** (MODE: FULL_REVIEW).

## Rilievi con voto e prova

Formato della skill: `[GRAVITÀ] (confidenza) file:riga — descrizione`. Voto del progetto: CRITICO / ALTO / MEDIO /
BASSO.

### A1 — ALTO — il banco D9 e la misura T5 non vedono gli errori del tick 0 (la regola P1 li nasconde)

`[CRITICAL→ALTO] (confidenza: 9/10) docs/rtl-fpga/n5-clock/PROGETTO-n5.md:79 — "Sottoclasse di ModelloVerilator: i
clock oltre al primo passano come ingressi di 1 bit"`; righe del codice che lo causano:
`lab/rtl-fpga/fase1/banco/verilator.py:110-111` (`self._metti(0, 0, 1)` / `self.lib.vl_valuta()`: nel costruttore si
mette a 0 **solo** il clock di indice 0) e `verilator.py:127` (`valuta()` rimette a 0 il clock 0 a ogni chiamata);
`confronto.py:151` e `:189` (maschera P1: si confrontano solo i bit uguali nelle due copie di Verilator).

Cosa succede: la seconda copia di Verilator della regola P1 è compilata con `--x-initial unique` e lanciata con
`randReset(1)`: **anche le porte di ingresso partono a 1**. Gli altri clock (D9) e `rst_n` (D6) restano a 1 nella
seconda copia e a 0 nella prima: la seconda perde il primo fronte. Da lì le due copie sono diverse su quei registri,
la maschera P1 li tratta come X e un errore del modello che fa la stessa cosa della seconda copia passa senza
fermarsi.

Prove (MISURATE, in `/tmp/er13/`):
- **P2** (`tb_init.cpp`): porte appena create con `randReset=0`: `clk_a=0 clk_b=0 rst_n=0 d=0`; con `randReset=1`:
  `clk_a=1 clk_b=1 rst_n=1 d=255`.
- **P3** (`cnt.v`, `tb_cnt.cpp`, 16 tick, clk_a periodo 2, clk_b periodo 4, banco come `ModelloVerilator.__init__`):
  fronti contati `clk_a=8 clk_b=4` con `randReset=0`; `clk_a=8 clk_b=3` con `randReset=1`.
- **P4** (`cnt2.v` con `reg [7:0] rb = 8'd0` — valore iniziale accettato dalla v0, Q2d —, `p1c.py`, 2.000 cicli,
  stessa regola P1 di `confronta()`):

  | Banco | Modello | Cicli diversi da Verilator (copia 0) | Il banco P1 si ferma? | Bit stretti di `nb` |
  |---|---|---|---|---|
  | livelli messi prima del tick 0 | giusto | 0/2000 | no | 100% |
  | livelli messi prima del tick 0 | **salta il primo fronte di clk_b** | 1999/2000 | **sì, al ciclo 1** | 100% |
  | come `ModelloVerilator.__init__` | giusto | 0/2000 | no | 75% |
  | come `ModelloVerilator.__init__` | **salta il primo fronte di clk_b** | **1999/2000** | **no** | 75% |

- **P1-bis** (`due.v`, `p1.py`, seme 11, primo `rst_n = 0`): con il banco come `ModelloVerilator.__init__` il modello
  è diverso da Verilator in 1 uscita (il ciclo 0 di D6), ma "prima differenza su bit stretti = None": **la misura del
  ciclo 0 di T5, fatta con `confronta()`, direbbe "nessun problema"**, quindi il piano B di D6 non partirebbe e il
  limite non finirebbe nel contratto. Con `rst_n = 1` prima del ciclo 0 (il piano B di D6): 0 differenze.
- Il test dei guasti di oggi non copre il tick 0: `test_banco.py:24` `def __init__(self, interp, tipo, nome, da=5)`
  (i guasti partono dopo il ciclo 5).

Perché ALTO e non CRITICO: non dà un risultato sbagliato nel prodotto; rende cieca la prova principale (T6) e la
misura T5 proprio sul tick 0, che `abbassa` (contatore `fnx_tick` che parte da 0) e il banco devono fare uguali.

Rimedio (R1): nel banco D9, prima del primo `eval`, mettere **in tutte e due le copie** il livello di ogni clock a
quello di "prima del tick 0" (dalla formula di D2) e i reset al valore "non attivo" (il piano B di D6 come regola, non
come ripiego); sovrascrivere `valuta()` perché non forzi il clock 0 a 0; aggiungere guasti al tick 0 (`da=0`) e un
guasto "salta il primo fronte di un clock" al test del banco a più clock; dire nel contratto v2 qual è il livello dei
clock prima del tick 0. Costo stimato: 0,25 g dentro T4.

### M1 — MEDIO — il testo v2 `reg … areset %R %V` non si può leggere con l'ordine della v0

`[INFORMATIONAL] (confidenza: 9/10) docs/rtl-fpga/n5-clock/PROGETTO-n5.md:39 — "reg ... areset %R %V: reset asincrono
(R 1 bit attivo alto, V costante)"`. Contratto `FNX-IR.md:32` ("in quest'ordine: intestazione, dichiarazioni,
operazioni in ordine topologico") e `:52` ("ogni `%ID` usato è definito in una riga prima"); lettore
`fnx.py:226` (`"reg": 3` prima delle operazioni, rango 4). Con il reset attivo basso (D6) `%R` è il risultato di
`xor(rst_n, 1)` e `%V` una `const`: sono **operazioni**, quindi definite dopo la riga `reg`. Un lettore "stretto come la
v0" (D2) rifiuta il testo, oppure va scritto un lettore meno stretto. Non dà risultati sbagliati, ma è un errore del
formato del contratto, da sistemare prima di congelarlo. Rimedio (R2): mettere il reset asincrono in una riga a parte
dopo le operazioni (per esempio `areset %REG %R %V` nella sezione di `next`), con `V` anche come intero `#V`.

### M2 — MEDIO — i clock con abilitazione sono tolti dal lavoro approvato senza dirlo, e il "piano B sotto" non c'è

`[INFORMATIONAL] (confidenza: 9/10) docs/rtl-fpga/n5-clock/PROGETTO-n5.md:57-58 — "seq.clock_gate e seq.clock_mux
(non provati: fuori v1, piano B sotto); porte di clock con abilitazione scritte come logica (sono clock generati)"`.
Il lavoro approvato dice: `controllo-piano/CONTROLLO.md:274` "clock con rapporto intero che arrivano da fuori (porte
del chip, **o porte di clock con abilitazione**) diventano un solo clock base". La sezione "Piani B" del piano
(r. 108-118) non ha nessuna voce sui clock con abilitazione: il rimando è vuoto. Fermarli nella v1 può essere giusto
(il passo 1 ha mostrato che i clock fatti da logica dipendono dal simulatore), ma va scritto come taglio rispetto a
CONTROLLO.md, con un piano B (per esempio: misurare con un caso piccolo se `seq.clock_gate` di firtool dà lo stesso
risultato di Verilator con il modello "abilitazione = en AND en_D", come fatto per il divisore). Rimedio (R3).

### M3 — MEDIO — il limite del reset in D6 è scritto più piccolo di quello vero, e il guscio non lo vede

`[INFORMATIONAL] (confidenza: 9/10) docs/rtl-fpga/n5-clock/PROGETTO-n5.md:62 — "un impulso più corto di un tick non
esiste nel modello"`. Nel modello gli ingressi cambiano solo ai tick **attivi** (r. 82); quindi sparisce ogni impulso
che non contiene l'inizio di un tick attivo, anche lungo più tick base. Il guscio (r. 85-86) passa gli ingressi "a
ogni tick attivo … con i valori di prima del fronte" e non dice di fermarsi.

Prova **P5** (MISURATA, `tb3.cpp`, `due.v`, clk_a periodo 8, clk_b periodo 16: tick attivi ogni 4 tick base, 400
cicli): impulso di `rst_n` basso ai tick base 101..103 (3 tick, fra i tick attivi 100 e 104): **374 cicli diversi su
400**, il primo al tick 104; impulso di 1 tick (101): stesso risultato. Verilator resetta `b`, il modello no.
Rimedio (R4): scrivere il limite giusto ("un impulso che non copre l'inizio di un tick attivo") e far fermare il
guscio (errore) quando un ingresso di reset asincrono cambia fuori da un tick attivo.

### B1 — BASSO — con L = 1 il contatore `fnx_tick` avrebbe 0 bit

`docs/rtl-fpga/n5-clock/PROGETTO-n5.md:43-44` "fnx_tick di ⌈log2 L⌉ bit"; `:48` "Con un solo dominio e periodo 2 non
si aggiunge niente". L = 1 capita anche in altri casi: due clock uguali 1:1 senza discesa usata (T6 prova 1:1), o un
clock solo dichiarato con periodo 4. ⌈log2 1⌉ = 0 e `fnx.py:51-52` (`if w < 1: raise ErroreFnx`) ferma la conversione.
Non è un risultato sbagliato (si ferma), ma un caso valido rifiutato. Rimedio (R5): con L = 1 nessun contatore e tutte
le abilitazioni `const 1`.

### B2 — BASSO — il totale delle stime è 9-11,5 g, non 9-12 g

`PROGETTO-n5.md:103` "**9-12 g, 0 €**". Somma delle righe T1-T11, rifatta in due modi (somma in giorni e somma in
quarti di giorno, `python3 -c …` in questa revisione): **9,0-11,5 g**. La differenza viene dal guscio, sceso da
0,5-1,5 g (CONTROLLO.md) a 0,5 g. Rimedio (R6): scrivere 9-11,5 g, o dire perché si tiene 12.

### B3 — BASSO — `_usa_clock` è chiamato in 5 punti, non 4

`PROGETTO-n5.md:93` "il convertitore v0 chiama `_usa_clock` in 4 punti". `grep -c "self._usa_clock(" converti.py` →
**5** (r. 922 registri, 1342 porta di lettura, 1412 porta di scrittura, 1416 e 1432 porta lettura-scrittura). La
stima di T2 non cambia di molto. Rimedio (R7): correggere il numero.

### B4 — BASSO — "24 file" non si rifà: 23, 25 o 26 secondo il grep

`PROGETTO-n5.md:22` "24 file Python fuori dalla fase 1 … (grep -l, MISURATO)". Con tre grep ragionevoli su
`lab/rtl-fpga` (fuori da `fase1/`): `import converti\|import interprete` → 23; righe `^import…`/`^from…` → 25; `import`
anche in mezzo alla riga → 26 (uno è il programma del passo 1 di N5). La conclusione (non toccare la v0) non cambia.
Rimedio (R8): scrivere il comando usato.

## Decision ledger

Tutte le scelte sotto: risposta = raccomandazione, **deciso dal revisore, da rivedere** (autorizzato dal chiamante).
Nessuna rientra nei casi 1-5 di "Autorizzazione" di CLAUDE.md (sono correzioni di un piano già concordato, a costo 0).

### R1: livelli iniziali e guasti del tick 0 nel banco D9 (A1)
Finding: A1, ALTO, 9/10, verilator.py:110 e PROGETTO-n5.md:79, revisore.
Plan baseline: D9 senza regola sul tick 0; D6 con "mettere `rst_n = 1` prima del ciclo 0" solo come piano B.
Runtime evidence: P2, P3, P4, P1-bis.
Comparison grid:

| Scelta | Oggi | A | B |
|---|---|---|---|
| Livelli prima del tick 0 (clock e reset, tutte e due le copie) | non detti | messi, regola nel contratto v2 | non messi |
| `valuta()` della sottoclasse | eredita il clock 0 forzato a 0 | sovrascritta | ereditata |
| Guasti al tick 0 nel test del banco | nessuno (da=5) | aggiunti (da=0, "salta il primo fronte") | nessuno |
| Lavoro | — | +0,25 g in T4 | 0 |

Question D1: Il banco a più clock perde gli errori del tick 0 (prove P3, P4). Raccomandazione: A perché costa 0,25 g e
rende di nuovo vera la prova T6 e la misura T5. Pros/cons: ✅ T6 e T5 tornano affidabili ❌ 0,25 g. Net: A.
Header: Tick 0 nel banco
Options:
A) Mettere livelli e guasti (recommended) — livelli prima del tick 0 in tutte e due le copie, `valuta()`
sovrascritta, guasti `da=0`; 0,25 g; rischio basso.
B) Lasciare come scritto — 0 g; T6/T5 ciechi al tick 0.
State: approved
Actual answer: A, deciso dal revisore, da rivedere
Accepted scope: le tre righe della colonna A, dentro T4 (+0,25 g).
History: —

### R2: riga `areset` dopo le operazioni (M1)
Finding: M1, MEDIO, 9/10, PROGETTO-n5.md:39, revisore. Plan baseline: `reg … areset %R %V`. Runtime evidence:
FNX-IR.md:32, :52; fnx.py:226.
Comparison grid: | Formato | oggi: dentro `reg` | A: riga `areset %REG %R %V` dopo le operazioni | B: lettore meno stretto |
Question D2: Il formato non si legge con l'ordine della v0. Raccomandazione A perché tiene il lettore stretto.
Header: Riga areset. Options: A) Riga a parte (recommended) — 0 g in più dentro T1. B) Lettore meno stretto — rompe la
regola "stretto come la v0".
State: approved. Actual answer: A, deciso dal revisore, da rivedere. Accepted scope: formato A nel contratto v2. History: —

### R3: clock con abilitazione dichiarati come taglio, con piano B (M2)
Finding: M2, MEDIO, 9/10, PROGETTO-n5.md:57-58, revisore. Plan baseline: fuori v1, "piano B sotto" vuoto.
Runtime evidence: CONTROLLO.md:274.
Comparison grid: | Clock con abilitazione | oggi: fermati, rimando vuoto | A: fermati + scritto come taglio + piano B "prova piccola contro Verilator, poi decidere" | B: dentro v1 subito |
Question D3: Raccomandazione A perché tiene la v1 sicura e non perde il caso. Header: Clock con abilitazione.
Options: A) Taglio scritto + piano B (recommended) — 0 g ora; prova piccola dopo T6. B) Dentro la v1 — 1-2 g non
stimati, rischio di risultato sbagliato come il divisore.
State: approved. Actual answer: A, deciso dal revisore, da rivedere. Accepted scope: frase in D5 e voce nei Piani B. History: —

### R4: limite del reset scritto giusto e guscio che si ferma (M3)
Finding: M3, MEDIO, 9/10, PROGETTO-n5.md:62, revisore. Runtime evidence: P5.
Comparison grid: | Limite | oggi: "più corto di un tick" | A: "non copre l'inizio di un tick attivo" + guscio si ferma | B: solo la frase |
Question D4: Raccomandazione A perché il guscio è il posto dove l'errore diventerebbe silenzioso. Header: Impulsi di
reset. Options: A) Frase + fermata nel guscio (recommended) — dentro T10. B) Solo frase.
State: approved. Actual answer: A, deciso dal revisore, da rivedere. Accepted scope: A dentro T5 e T10. History: —

### R5: L = 1 senza contatore (B1)
Question D5: Raccomandazione A (nessun contatore, abilitazioni `const 1`). Options: A) (recommended) dentro T3. B) errore.
State: approved. Actual answer: A, deciso dal revisore, da rivedere. Accepted scope: A. History: —

### R6, R7, R8: numeri del piano (B2, B3, B4)
Question D6-D8: correggere totale (9-11,5 g), "5 punti", comando del grep. Options: A) correggere (recommended) B) lasciare.
State: approved. Actual answer: A, deciso dal revisore, da rivedere. Accepted scope: tre correzioni di testo. History: —

Approval readiness: PASS (R1-R8, risposte: raccomandazione, deciso dal revisore, da rivedere).

## Sezione 1 — Architettura

Rilievi: A1 (banco), M1 (formato), M2 (taglio), M3 (limite). Dispositions: tutti accepted (R1-R4).

**Flusso (diagramma):**
```
Verilog/FIRRTL --(circt, controlli v0 + Q5 nuovo D7)--> MLIR
   --Convertitore2 (domini per registro/porta/ritardo; --clock; negedge; fermate D5)--> testo FNX-IR v2
        |                                   |
        |                                   +--> Interprete2 (giudice 2: tick attivi, aggiorna i domini con fronte)
        +--abbassa.py (calendario H, L, fnx_tick, en_D)--> testo FNX-IR v0 (clock fnx_clock_base)
                 |                                  |
                 |                                  +--> interprete v0 (giudice 3)
                 +--> compilatore fase 2 (non cambia; T7 conta le istruzioni)
Verilator (giudice 1) <-- banco D9: livelli dei clock a ogni tick base reale, ingressi ai tick attivi
```

**Calendario (D2/D3), esempio clk_a periodo 4, clk_b periodo 6, fase 0 (misurato da `modello.py`: H = 12, L = 8):**
```
tick base: 0  1  2  3  4  5  6  7  8  9 10 11
clk_a    : ^     v     ^     v     ^     v       (^ salita, v discesa)
clk_b    : ^        v        ^        v
attivi   : 0     1  2  3     4  5  6     7       (fnx_tick)
```

**Un guasto realistico per strada nuova:** dichiarazione `--clock` diversa dal banco del cliente (vedi consigli);
dominio sbagliato su una scrittura di memoria (coperto da T6 se c'è una memoria fra domini); tick 0 (A1).

**Due forme (il piano aggiunge moduli nuovi):**
- Forma A (piano): v2 come testo, `abbassa` separato, Interprete2 indipendente.
- Forma B (abbozzo): nessun testo v2; Convertitore2 scrive subito v0 con le abilitazioni e un file `.json` con il
  calendario; giudici: Verilator e interprete v0.
  ```
  class Convertitore2(Convertitore):  def converti(self, clock: dict) -> (Fnx, dict): not implemented
  def calendario(clock: dict) -> (int, list[int], dict[str, list[int]]): not implemented
  ```
- Scelta: **A**. Profondità: A nasconde la regola del calendario dietro una funzione sola (`abbassa`) e tiene i domini
  nel testo, provabili da soli; B mette tutto nel convertitore (modulo più grande, errori più difficili da trovare) e
  perde il terzo giudice approvato in CONTROLLO.md r. 275.

**Gli 8 segnali sulla forma A:**
1. Modulo poco profondo: no.
2. Informazione in più posti: **sì** — la regola "dove sono i fronti" (D2) va scritta in `abbassa`, Interprete2, banco
   D9 e `tick_da_fronti` (r. 85). Consiglio C1.
3. Divisione per ordine di esecuzione: no.
4. Metodo passacarte: no.
5. Stato con due padroni: **rischio** — domini assegnati con una pila nei metodi sovrascritti (r. 125-126): in
   `_porta_lettura` fra `_usa_clock` (converti.py r. 1342) e `_ritarda` (r. 1350) c'è `self.val(...)` (r. 1344), che
   può convertire un'altra porta. Consiglio C2.
6. Due modi per una cosa: no.
7. Parti interne importate: **sì** — Convertitore2 sovrascrive metodi privati della v0 (`_usa_clock`, `_porta_lettura`,
   `_scrivi_porte`, `_ritarda`) e D7 cambia `converti.py` nello stesso lavoro. Consiglio C3.
8. Elenco tenuto a mano in due posti: vedi 2.

## Sezione 2 — Qualità del codice

Rilievi provati: B1 (L = 1), B3 (numero dei punti). Buchi di errori: M1 (lettore), A1 (banco). Debito: la sottoclasse
di `ModelloVerilator` deve sovrascrivere `__init__` e `valuta()` (verilator.py r. 110, 127), non solo aggiungere clock.
Codice condiviso: la funzione del calendario (C1) ha 3 chiamanti proposti (abbassa, Interprete2, guscio: chiamanti
futuri, ipotesi del piano); il banco deve calcolare i livelli da solo per restare indipendente. Dispositions: accepted (R1, R5, R7).

## Sezione 3 — Test

Framework: script Python con `__main__` in `lab/rtl-fpga/fase1/test/` (uso: `python3 -I test/test_x.py`), risultati in
`fase1/risultati/`. CLAUDE.md non ha una sezione "Testing".

**Diagramma di copertura (strade proposte; nessun codice esiste ancora):**
```
CODE PATHS                                                   USER FLOWS
[+] abbassa.py (D3)                                          [+] Conversione di un chip a più clock
  ├── [GAP] L = 1 (nessun contatore)                         ├── [GAP] [→E2E] (headless) --clock mancante -> messaggio
  ├── [GAP] tick 0 attivo per una discesa (fase)             ├── [GAP] clock non dichiarato -> errore
  ├── [★★ PIANO] rapporti 1:1, 1:2, 2:3 (T6)                 └── [GAP] L > 65.536 -> errore
  ├── [GAP] reset alto in un tick attivo senza fronte del dominio
  └── [GAP] memw di un dominio con lettura latenza ≥1 in un altro
[+] Convertitore2                                            [+] Banco a più clock (D9)
  ├── [★★ PIANO] negedge, memoria fra domini, reset (T6)     ├── [GAP] livelli prima del tick 0 (A1)
  ├── [GAP] porta che converte un'altra porta di altro dominio├── [GAP] guasti da=0 e "salta il primo fronte" (A1)
  └── [★★ PIANO] fermate D5                                   └── [GAP] impulso di reset fra tick attivi (M3)
[+] Q5 rovesciato (D7)                                       [+] Uguaglianza v0 (T8)
  └── [★★★ PIANO] 5 file × 2 varianti + generatore            └── [★★ PIANO] fase 1 e PicoRV32
COVERAGE (proposte): 6/16 strade con un test nel piano  |  GAPS: 10 (1 E2E)
```
Legend: ★★★ comportamento + bordi + errori | ★★ caso felice | ★ prova di esistenza; [→E2E] = prova di integrazione.

**REGRESSION RULE:** D7 cambia `converti.py` (v0, usato da 23-26 file): la copertura di regressione è già nel piano
(T8 e test della fase 1). Contratto da proteggere: nessun `.fnx` cambia, solo nuove fermate. Approvato come scritto.

**Test da aggiungere (proposte, con scheda di valore):**
- Banco a più clock, guasti al tick 0 — Value: protects=il banco vede un errore al tick 0; fails_when=i livelli prima
  del tick 0 non sono messi in una copia; why_new=test_banco.py:24 parte da da=5; seam=none; no_claim=nessun chip vero.
- abbassa con L = 1 — Value: protects=1:1 e clock solo con periodo 4 si convertono; fails_when=contatore a 0 bit;
  why_new=nessun test con L=1; seam=none; no_claim=none beyond protects.
- Impulso di reset fra tick attivi nel guscio — Value: protects=il guscio si ferma; fails_when=manca il controllo;
  why_new=nuovo comportamento; seam=none; no_claim=solo banco, non UVM vero.
- Porta di lettura con latenza il cui indirizzo viene da un'altra porta con latenza di un altro dominio — Value:
  protects=dominio giusto dei registri di ritardo; fails_when=la pila dei domini sbaglia livello; why_new=T6 non lo
  nomina; seam=none; no_claim=solo strada firrtl.
- Tick 0 che è una discesa (fase che mette una discesa al tick 0) — Value: protects=livelli iniziali giusti;
  fails_when=livello prima del tick 0 a 0; why_new=nessun caso nel piano; seam=none; no_claim=none beyond protects.
Tests made obsolete: nessuno.

**Test Plan Artifact (non salvato in `$GSTACK_STATE_ROOT`: script assente e altri file vietati dal chiamante):**
```
# Test Plan
Generated by /plan-eng-review on 2026-12-18
Branch: claude/agenti
Branch-Source: git-raw
Repo: (non letto: nessuna richiesta di rete; origin non controllato)
## Affected Pages/Routes
- nessuna pagina: strumenti a riga di comando in lab/rtl-fpga/n5-clock/
## Key Interactions to Verify
- conversione con --clock NOME=PERIODO[@FASE]; errore senza --clock con più clock
## Edge Cases
- L = 1; tick 0 di discesa; reset fra tick attivi; porta dentro porta di altro dominio
  Value: (schede sopra)
## Critical Paths
- Verilator = Interprete2 = interprete v0 sul .fnx abbassato, con banco che mette i livelli prima del tick 0
  Value: protects=equivalenza D3; fails_when=errore di calendario o di dominio; why_new=T6 con banco corretto; seam=none; no_claim=solo rapporti provati
## Tests to Retire
- none
## Pending Decisions
- none
```
Dispositions: accepted (R1, R4, R5).

## Sezione 4 — Prestazioni

Nessun rilievo provato. Consiglio C4 (dimensione delle abilitazioni con L grande). Scala: con L tick attivi, un
dominio con n tick costa n `eq` + (n−1) `or` a ogni ciclo (dal testo di D3, r. 45); al limite ammesso L = 65.536 e un
dominio su metà dei tick: circa 65.000 operazioni per dominio per ciclo (STIMATO, aritmetica). T7 misura solo
rapporti piccoli.

## Outside Voice

"Running the outside voice automatically (standard step)." Preflight fatto a mano: `gstack-config` assente → il blocco
stampa `CODEX_MODE: disabled`; `codex` non installato. Questo "disabled" viene dallo script mancante, non da una scelta
dell'utente. Ripiego nativo: l'agente `Plan` in background con `TaskStop` e timer non è offerto in questa sessione.
**Outside voice unavailable: script gstack assenti, Codex non installato, agente Plan/TaskStop non offerti. Fix:
installare gstack e Codex, o lanciare un revisore esterno (istanza di Claude nuova, solo file e domanda) come chiede
CLAUDE.md. Continuing to planning decisions and Approval readiness. (OUTSIDE_VOICE_UNAVAILABLE)**
Cross-model tension: saltata. Questo rapporto **non** sostituisce il revisore esterno.

## Consigli senza voto (senza prova di un errore)

- **C1.** Una sola funzione per il calendario (H, tick attivi, domini per tick) usata da `abbassa`, Interprete2 e
  `tick_da_fronti`; il banco Verilator calcola i livelli dei clock per conto suo, così un errore del calendario non
  passa in tutti e tre i giudici insieme.
- **C2.** Passare il dominio come argomento esplicito (per esempio `_usa_clock` della sottoclasse che ritorna il
  dominio e `_ritarda(…, dominio)`), invece della pila: meno legato all'ordine delle chiamate.
- **C3.** Convertitore2 dipende da metodi privati della v0 che D7 cambia nello stesso lavoro: far girare T6 e T8 dopo
  T9, non prima.
- **C4.** Abbassare il limite di L (per esempio 4.096) o fare l'abilitazione con un confronto su intervalli / un anello
  di bit, e misurare in T7 anche un caso con L grande.
- **C5.** La dichiarazione `--clock` non si può controllare contro il banco del cliente: nel guscio (D10),
  `tick_da_fronti()` dovrebbe fermarsi se i fronti veri del banco non sono quelli dichiarati (oggi il piano non lo dice;
  un rapporto dichiarato sbagliato darebbe un risultato diverso da Verilator senza fermarsi).
- **C6.** Nella regola P1 la seconda copia parte con tutte le porte a 1: vale anche per gli ingressi dati del primo
  ciclo; il banco a più clock dovrebbe sempre scrivere tutti gli ingressi prima del primo `eval`.
- **C7.** Un design pubblico a due clock in più, oltre a `async_fifo` (il piano B lo prevede solo se `async_fifo` si
  ferma): `async_fifo` ha solo registri a `<=` e una memoria con lettura combinatoria, quindi non prova porte con
  latenza fra domini.

## NOT in scope

- Clock generati dentro il chip (divisori): fermati, misura del passo 1.
- Reset asincrono da registro: fermato (quattro controesempi del passo 1).
- Clock con abilitazione e `seq.clock_mux`: fermati nella v1 (R3: da scrivere come taglio con piano B).
- Abilitazione nel motore (ISA): solo se T7 dà un costo alto.
- Clock senza rapporto intero e L > 65.536: errore.

## What already exists

- Banco `confronta()` e `ModelloVerilator`: riusati da fuori (da sovrascrivere `__init__` e `valuta()`, A1).
- Interprete v0: riusato come terzo giudice sul `.fnx` abbassato.
- S8c-bis (reset come mux): riusato da `abbassa`.
- Compilatore della fase 2: non cambia (legge v0).
- `test_banco.py`: modello per i guasti del banco a più clock (da estendere al tick 0).

## Failure modes

| Strada nuova | Guasto realistico | Test | Gestione | Utente vede |
|---|---|---|---|---|
| banco D9 | tick 0 perso nella copia P1 | GAP (A1) | nessuna | **silenzioso** nella prova → **critical gap** finché R1 non è fatto |
| abbassa | L = 1 | GAP | errore del lettore | errore chiaro ma sbagliato |
| abbassa | dominio sbagliato su memw | T6 (memoria fra domini) | banco | Differenza |
| guscio D10 | impulso di reset fra tick attivi | GAP (M3) | nessuna | **silenzioso** → **critical gap** finché R4 non è fatto |
| guscio D10 | `--clock` diverso dal banco del cliente | nessuno | nessuna | silenzioso (consiglio C5, senza voto) |
| testo v2 | riga `areset` prima delle operazioni | T1 | lettore stretto | errore chiaro (M1) |

Critical gaps: 2 (banco al tick 0; impulsi di reset nel guscio).

## Worktree parallelization strategy

| Step | Modules touched | Depends on |
|---|---|---|
| T9 (Q5, D7) | `fase1/fnxir/` | — |
| T1-T3 (v2, Convertitore2, abbassa) | `n5-clock/fnxir2/`, `contratti/` | — (legge `fase1/fnxir/`) |
| T4-T6 (Interprete2, banco, prove) | `n5-clock/fnxir2/`, banco nuovo | T1-T3 |
| T7, T8 | misure | T6, T9 |
| T10 | guscio | T6 |

Lane A: T9. Lane B: T1 → T2 → T3 → T4 → T5 → T6 → T10. Poi T7, T8 dopo A e B.
Conflict flag: Convertitore2 sovrascrive metodi di `converti.py`, che T9 cambia: unire A prima di T6 (C3).

## Implementation Tasks

- [ ] **T1 (P1, umano: ~4h / CC: ~30min)** — banco D9 — livelli prima del tick 0, `valuta()` sovrascritta, guasti `da=0`
  - Surfaced by: Sezione 1 — A1 (verilator.py:110, :127; test_banco.py:24)
  - Files: `lab/rtl-fpga/n5-clock/` (banco nuovo), contratto v2
  - Verify: rifare P4 con il banco nuovo: il guasto "salta il primo fronte" deve fermarsi al ciclo 1
- [ ] **T2 (P1, umano: ~1h / CC: ~10min)** — contratto v2 — riga `areset` dopo le operazioni
  - Surfaced by: M1 (PROGETTO-n5.md:39; FNX-IR.md:32, :52)
  - Verify: test del lettore v2 con reset attivo basso
- [ ] **T3 (P2, umano: ~30min / CC: ~5min)** — piano — clock con abilitazione scritti come taglio + piano B
  - Surfaced by: M2 (PROGETTO-n5.md:57-58; CONTROLLO.md:274)
- [ ] **T4 (P1, umano: ~2h / CC: ~15min)** — D6/D10 — limite del reset giusto e fermata nel guscio
  - Surfaced by: M3 (PROGETTO-n5.md:62; prova P5)
  - Verify: rifare P5: il guscio deve fermarsi
- [ ] **T5 (P2, umano: ~30min / CC: ~5min)** — abbassa — L = 1 senza contatore
  - Surfaced by: B1 (PROGETTO-n5.md:43-48; fnx.py:51-52)
- [ ] **T6 (P3, umano: ~15min / CC: ~2min)** — piano — totale 9-11,5 g, "5 punti", comando del grep
  - Surfaced by: B2, B3, B4
_No new tasks from Sezione 4._
Ipotesi dei rapporti umano/CC: bug fix ~20x, testo ~10x. JSONL per `/autoplan`: non scritto (altri file vietati).

## TODOS.md (proposte, non salvate: il file non esiste)

- C4 (limite di L e misura con L grande): What: misura T7 con L grande; Why: costo che cresce con L; Pros: niente
  sorprese; Cons: 0,25 g; Context: D3 r. 45; Depends on: T6. Scelta: A) aggiungere, deciso dal revisore, da rivedere.
- C5 (controllo di `--clock` nel guscio): What: `tick_da_fronti()` si ferma se i fronti non sono quelli dichiarati;
  Why: altrimenti risultato diverso senza fermarsi; Cons: poco; Depends on: T10. Scelta: A), deciso dal revisore, da rivedere.

## Unresolved decisions

Nessuna scelta senza risposta: R1-R8 decise dal revisore (raccomandazione), **da rivedere** dal thread N5 e da Mirco.

## Completion summary

- Step 0: Scope Challenge — scope accepted as-is
- Reality rows: 7/7 righe del livello 1 scritte a mano (`PLAN_REALITY`: script assente), 1 premessa non verificata
- Architecture Review: 4 issues found (A1, M1, M2, M3)
- Code Quality Review: 2 issues found (B1, B3)
- Test Review: diagram produced, 10 gaps identified
- Performance Review: 0 issues found (1 consiglio)
- NOT in scope: written
- What already exists: written
- TODOS.md updates: 2 items proposed (non salvati)
- Failure modes: 2 critical gaps flagged
- Unresolved decisions: 0 in this review (8 decise dal revisore, da rivedere)
- Outside voice: unavailable (script gstack assenti, Codex non installato, agente Plan non offerto)
- Parallelization: 2 lanes, 2 parallel / 1 sequential (T7-T8)
- Lake Score: 5/5 (tutte le risposte con punteggio hanno preso l'opzione completa)

**Review Log (NON salvato: script `gstack-review-log` assente, e il chiamante vieta altri file).** Campi:
`{"skill":"plan-eng-review","timestamp":"2026-12-18T10:55:24Z","status":"issues_open","unresolved":0,"critical_gaps":2,"issues_found":16,"mode":"FULL_REVIEW","commit":"eb8d595"}`
(issues_found = 4 architettura + 2 qualità + 0 prestazioni + 10 buchi dei test). Outcome: **Report-back** per il log.
PERSIST: `~/.claude/skills/gstack/bin/gstack-review-log '{"skill":"plan-eng-review","timestamp":"2026-12-18T10:55:24Z","status":"issues_open","unresolved":0,"critical_gaps":2,"issues_found":16,"mode":"FULL_REVIEW","commit":"eb8d595"}'`

**Learnings proposti (non salvati):**
- `pitfall` `p1-porte-a-uno`: con `--x-initial unique` e `randReset(1)` anche le porte di ingresso di Verilator 5.054
  partono a 1; un banco che non scrive tutti i clock e i reset prima del primo `eval` fa perdere il primo fronte alla
  seconda copia e la maschera P1 nasconde gli errori del tick 0 (osservato, prova P2-P4, confidenza 9).

**Next steps:** `/plan-design-review` non serve (niente interfaccia); `/plan-ceo-review` non serve (nessun cambio di
prodotto). "All relevant reviews complete." Prossimo: correggere R1-R8 nel piano e far rileggere da un revisore
esterno nuovo (CLAUDE.md).

## Suppressed findings (appendice, confidenza 3-4)

- Interprete2 "reset asincrono con priorità" (r. 76) può voler dire "solo ai tick con fronte del dominio": se fosse
  così, un registro resterebbe con il valore vecchio dopo un reset in un tick senza fronte. Le letture `mux(R, V, q)`
  lo nascondono finché R è alto, ma alla discesa di R il valore in memoria sarebbe sbagliato. Non provato (il codice
  non esiste); da scrivere chiaro in D8: "con R alto il registro prende V a ogni tick attivo".

## Comandi delle prove (in `/tmp/er13/`, ambiente `source /home/claude/strumenti/ambiente.sh`)

```
# P1: D3 contro Verilator (18 corse, 0 differenze in tutte)
verilator --cc --build -j 4 --x-initial 0 --x-assign 0 --no-timing -Wno-fatal -Wno-lint -Wno-style \
  --top-module due --exe tb.cpp due.v --Mdir obj0 -o Vdue
for cfg in "2 0 4 0" "4 0 6 0" "4 1 6 0" "4 0 4 2" "6 0 4 1" "2 1 6 3"; do for s in 7 11 23; do
  python3 modello.py $cfg $s 3000 1 0; done; done
#   es.: "Pa=4 Fa=0 Pb=6 Fb=0 H=12 L=8 seme=7 cicli=3000 ... differenze=0"
# P2/P3: porte iniziali e fronti persi (obj_init1, obj_cnt: --x-initial unique --x-assign 1)
./obj_init1/Vinit 1   # "porte appena create: clk_a=1 clk_b=1 rst_n=1 d=255"
./obj_cnt/Vcnt 1      # "fronti contati clk_a=8 clk_b=3"
# P4: python3 p1c.py (tabella in A1); P1-bis: python3 p1.py (ultima riga: "uscite diverse ... =1, prima differenza su bit stretti=None")
# P5: tb3.cpp, obj3: "impulso di rst_n basso ai tick base 101..103 ...: cicli diversi = 374 su 400"
# async_fifo a un clock, reset alti: python3 -I .../converti.py verilog top1.v ... --top top1 -o top1.fnx
#   "top1: 84 operazioni, 12 registri, 1 memorie, 5 ingressi, 5 uscite"
```

Nota sull'ordine: la skill vuole una copia invariata del piano all'inizio del rapporto; qui il piano non è copiato
(resta in `PROGETTO-n5.md`, sha256 sopra) per non raddoppiare il file: deviazione dichiarata.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | codex (non installato), ripiego nativo non offerto | Independent 2nd opinion | 0 | unavailable | — |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 1 (non salvato nel log) | ISSUES OPEN | 16 issues, 2 critical gaps (provati: 0 critici, 1 alto, 3 medi, 4 bassi) |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (script gstack assenti, Codex non installato, agente Plan non
  offerto); nessun rilievo esterno. Il revisore esterno di CLAUDE.md va lanciato a parte.
- **VERDICT:** nessuna review CLEAR — eng review required. Esito per il progetto: **non pulito** (1 alto provato: A1).
  Decisioni R1-R8 prese dal revisore, da rivedere.

NO UNRESOLVED DECISIONS
