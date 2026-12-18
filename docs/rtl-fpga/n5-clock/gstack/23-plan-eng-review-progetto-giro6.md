# 23 — plan-eng-review sul progetto N5, giro 6 (`PROGETTO-n5.md` dopo le correzioni del giro 5)

- **Skill:** gstack `plan-eng-review` (commit gstack `c2a5f2a`, letta da `/tmp/gstack/plan-eng-review/`: `SKILL.md`,
  `sections/preamble.md`, `sections/review-sections.md` letta tutta (1.788 righe), `sections/checklist.md`,
  `manifest.json`). Fatta a mano da un'istanza di Claude (revisore), 18/12/2026. Gli script `gstack-*` non ci sono
  (`~/.claude/skills/gstack` non esiste): dove la skill li chiama ho scritto "script assente" e ho fatto il passo a mano.
- **Bersaglio (fisso):** `docs/rtl-fpga/n5-clock/PROGETTO-n5.md`, sha256 `3169faa7…a491bb527677`, ultimo cambio nel
  commit `ac3066c` (HEAD `6ffe6b7`, ramo `claude/agenti`); correzioni del giro 5 = `git diff 65aa65d HEAD -- PROGETTO-n5.md`.
- **Contesto letto:** rapporti 21 e 22 (tutti); `PROVA-DIVISORE.md` (intestazione); `fase1/fnxir/converti.py`
  (`valori_iniziali_non_supportati`, `bloccanti_letti_da_altri_blocchi`, `_controlla_reset_asincrono`, `_stato`,
  `mlir_da_verilog`, `mlir_da_firrtl`); `fase1/banco/verilator.py` (tutto) e `confronto.py` (`Mappa`, `confronta`);
  `PIANO-v4.md` r. 438-452; sorgenti di `dpretet/async_fifo` (commit `606b27e`, copia in `/tmp/pub/async_fifo`).
- **Prove:** solo in `/tmp/er23/` (chip, banchi e script nuovi, scritti da me). Strumenti:
  `source /home/claude/strumenti/ambiente.sh` (Verilator 5.054, CIRCT 1.165).
- Nessun file del repo è cambiato tranne questo rapporto. Niente commit.
- Ai punti di approvazione ho scelto la raccomandazione: ogni scelta è segnata **"deciso dal revisore, da rivedere"**.

## Esito in breve

**NON PULITO: 0 critici, 1 alto provato, 1 medio, 3 bassi.**

Cosa regge (provato oggi):
- **D6, forma `negedge porta`: fattibile e giusta.** L'albero `--json-only` di Verilator 5.054 ha, per ogni blocco
  `ALWAYS`, la lista di sensibilità (`SENITEM` con `edgeType` `NEG`/`POS` e il `VARREF` del segnale), la direzione del
  segnale (`direction: INPUT`) e la posizione (riga e colonna) del blocco e delle variabili che scrive. Provato su un
  chip piccolo e sul FIFO di T6 (7 blocchi trovati, 6 con `NEG` di una porta di ingresso). Lo schema con `Rp`, forma
  `negedge`, chip a due clock con un sottomodulo: **0 differenze contro Verilator in 72 corse con `--public-flat-rw` e
  0 in 72 corse senza**; i guasti di `Rp` messi apposta si vedono (54 corse su 72 in tutti e due i casi). La forma
  `posedge` di un filo negato, sullo stesso banco: 72 corse su 72 con differenze con l'opzione, 0 senza: il rilievo
  del giro 5 è vero e la regola "solo `negedge`" lo chiude.
- **Stime:** totale 10,25-13,5 g giusto (somma della tabella).

Cosa non regge:
- **A1 (ALTO): T10 non è ancora completo.** Le correzioni hanno messo le forme (f), (g) e il banco SystemVerilog, ma
  non le altre due parti del rimedio approvato al giro 5 (R1, colonna A): la regola scritta per il modulo SV (il piano
  dice ancora "il guscio guarda ogni `eval`") e "forme fuori tabella = non supportate". Misurato oggi: una forma fuori
  elenco (ingresso cambiato con `=` sul fronte da un banco SV) dà il risultato **opposto** alla forma (b) con le stesse
  porte alla fine dell'istante; e un guscio che scrive le uscite con `=` dà a un monitor del banco un valore diverso
  dal chip vero, senza messaggio.
- **M1 (MEDIO): D6 cerca il blocco "per file e riga", ma le posizioni non tornano così.** L'albero è del testo unico
  preprocessato (non dei file originali) e più registri stanno sulla stessa riga con forme diverse.

## Cosa ho verificato / cosa NON ho verificato

**Verificato (programma, oggi, `/tmp/er23/`):** albero di Verilator su un chip piccolo (`albero/`) e sul FIFO
(`fifo/`); posizioni nel MLIR di `circt-verilog --ir-hw` contro quelle dell'albero (un file e due file); D6 forma
`negedge` contro Verilator con e senza `--public-flat-rw` (`d6/`, `script/d6_test.py`); forma `posedge` di un filo negato
(`script/d6w_test.py`); stato via VPI senza `--public-flat-rw`; forme del guscio con banchi SV e C++ (`t10/`); somma
delle stime in due modi (`calcoli/stime.py`).

**NON verificato:**
- Il codice di N5 non esiste: le prove usano un banco a mano che segue D9 e un modello a mano che segue D3, D6, D11.
- cocotb: non installato (`ModuleNotFoundError`). Per `PIANO-v4.md` r. 451 cocotb è nella fase 5b, quindi fuori da T10.
- Clocking block di UVM: non provato.
- Che un guscio SV che campiona nel suo `always @(posedge clk)` vada bene per **tutte** le forme: provato solo su (b),
  (f) e la forma con `=` (vedi A1); l'ordine fra processi dello stesso istante è una scelta di Verilator.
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
| Prior Learnings | Script assente | domanda cross-project: B (solo progetto), deciso dal revisore, da rivedere; non salvata. Applicati a mano i learnings proposti nel rapporto 21: `eval-non-basta-per-il-guscio` (confermato, A1) e `d6-senza-e` (confermato, 0 differenze) |
| Retrospective learning (`git log`) | Sì | 7 commit sul piano (`eb8d595` … `ac3066c`), nessun revert. Area che si ripete: regola del guscio D10 (giri 3, 4, 5 e ora 6) |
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

**Cosa esiste già:** convertitore v0 (che legge già l'albero di Verilator per Q2d-Q2g e Q5), interprete v0, banco
`confronta()`, compilatore della fase 2. Nessun codice N5 nel repo oltre `lab/rtl-fpga/n5-clock/prova-divisore`. Il
guscio non esiste (fase 5).

**Minimo che serve:** D6 regge. Serve: in T10 la regola scritta per il modulo SV e la riga "fuori tabella = non
supportato" (A1); in D6 la chiave giusta per trovare il blocco (M1); tre frasi (B1-B3). Nessun cambio di architettura.

**Complessità (STIMATO dal testo, come nei giri 3-5):** circa 11 file nuovi o cambiati, 4 classi nuove. Il cancello B
scatta.

**Search check:** nessun modello nuovo di architettura. [Layer 1]. **TODOS:** `TODOS.md` non esiste.
**Distribuzione:** nessun artefatto da pubblicare.

**Reality rows (a mano, script assente).** Premesse nuove o cambiate del giro 5 (8 premesse, unverified=1):

| Premessa del piano | Stato | Prova |
|---|---|---|
| D6: l'albero `--json-only` ha la lista di sensibilità del blocco (r. 77-80) | VERO | `albero/`, `fifo/`: `SENITEM` `NEG`/`POS`, `direction`, posizione |
| D6: il blocco si trova "con la posizione nel sorgente (file e riga, come fa Q2g)" (r. 78-79) | FALSO come scritto | M1: l'albero è del testo preprocessato; Q2g usa (riga, colonna) |
| D6: forma `negedge`: Verilator con e senza `--public-flat-rw` dà lo stesso risultato (r. 99-102) | VERO | 0 differenze in 72 + 72 corse |
| D6: la forma `posedge` di un filo negato dipende dall'opzione (r. 74-77) | VERO | 72/72 con, 0/72 senza (RIPORTATO giro 5, rifatto oggi) |
| D6: il FIFO usa la forma `negedge` (r. 82-83) | VERO (elenco incompleto) | grep: manca `sync_w2r.v` r. 20 (consiglio C3) |
| D10: con le stesse porte un ingresso dal C++ e uno con `<=` da un banco SV danno valori diversi (r. 153-155) | VERO | `t10/`: p = 10 contro p = 0 |
| D10: "il guscio guarda ogni `eval`" (r. 156) | FALSO per il guscio del piano | `PIANO-v4.md` r. 444: modulo SV; A1 |
| Totale 10,25-13,5 g (r. 186) | VERO | `calcoli/stime.py` |

```
REALITY: premise-table finding 8 premesse, 2 false (D6 chiave, D10 eval), 1 riportata (unverified=1) docs/rtl-fpga/n5-clock/PROGETTO-n5.md:78
REALITY: already-done pass nessun codice N5 nel repo oltre prova-divisore; git log ac3066c lab/rtl-fpga/n5-clock/
REALITY: surface-check finding l'albero di Verilator è del testo preprocessato da circt-verilog -E, non dei file originali lab/rtl-fpga/fase1/fnxir/converti.py:115
REALITY: binding-decisions finding R1 colonna A del giro 5 (regola per il modulo SV, forme fuori tabella) approvata e non applicata docs/rtl-fpga/n5-clock/gstack/21-plan-eng-review-progetto-giro5.md:268
REALITY: numbers pass totale 10,25-13,5 g rifatto (riga Motivo: vedi C4) docs/rtl-fpga/n5-clock/PROGETTO-n5.md:186
REALITY: deferred-asks finding R2 del giro 5 chiedeva anche la condizione sullo stimolo in T4: non scritta docs/rtl-fpga/n5-clock/PROGETTO-n5.md:131
REALITY: pr-count pass nessuna PR prevista docs/rtl-fpga/n5-clock/PROGETTO-n5.md:4
```
`PLAN_REALITY`: script assente; controllo a mano: 7/7 righe del livello 1 presenti.

### B. Complessità (cancello scattato)

- Tagli proposti: nessuno (nessun danno concreto che li giustifichi).
- Domanda di struttura (`plan-eng-review-structure`): A) **Original arrangement** (Fnx2, Convertitore2, Interprete2,
  abbassa, calendario, banco: 6 moduli, 4 classi) — B) Smaller arrangement (calendario dentro abbassa: 5 moduli).
  Raccomandazione A: il calendario ha 4 chiamanti (D3 r. 60-61). Pending remedies non decisi qui: R1-R5.
- **Scope record:** feature answers: nessun taglio; structure: A (deciso dal revisore, da rivedere); accepted scope:
  piano com'è; pending remedies: R1-R5 (decise sotto).

### C. Rilievi della Scope Challenge

Premesse false: D6 chiave (M1), D10 "ogni `eval`" (A1). Esito: **scope accepted as-is** (MODE: FULL_REVIEW).

## Controllo dei rilievi del giro 5

| Rilievo del giro 5 | Correzione nel piano | Regge? | Prova di oggi |
|---|---|---|---|
| 22-ALTO: reset attivo basso come `posedge` di `~rst_n`, risposta di Verilator legata a `--public-flat-rw` | D6: solo `negedge porta` letta nell'albero, le altre forme si fermano; FIRRTL solo reset attivo alto; T5 prova con e senza l'opzione | **Sì nel merito**: forma fattibile (albero), schema giusto con e senza l'opzione. **No nel dettaglio** della ricerca del blocco (M1) | `d6/`: 0/72 e 0/72; `d6w`: 72/72 e 0/72; `albero/`, `fifo/` |
| 21-A1 ALTO: T10 solo con il banco C++ | forme (f), (g); ogni forma con banco C++ e banco SV | **In parte**: mancano la regola per il modulo SV e "fuori tabella = non supportato" (R1 colonna A del giro 5) | A1 |
| 21-B1 BASSO: citazione dei guasti di `Rp` | citazione rifatta (r. 134-135) | **In parte**: la condizione sullo stimolo in T4 (R2 del giro 5) manca | B1: 0/18 contro 18/18 |

## Prova di D6, forma `negedge` (MISURATO)

**Albero (fattibilità).** `albero/top.v` + `sub.v`: un registro in un sottomodulo con `negedge rst_n`, uno con `posedge`
di `wire rst = ~rst_n`, uno con `negedge clka or negedge rst_n`, uno con reset attivo alto. `verilator --json-only
--dump-tree-json` (come in `converti.py` r. 123), letto con `script/sens.py`:

```
ALWAYS e,2:3   sens: NEG rst_n (PORT, INPUT), POS clk          scrive: q  (e,1:68)
ALWAYS e,10:3  sens: POS rst (WIRE, NONE), POS clkb            scrive: o2 (e,6:110)
ALWAYS e,14:3  sens: NEG rst_n (PORT, INPUT), NEG clka         scrive: o3 (e,6:131)
ALWAYS e,17:3  sens: POS clkb, POS arst (PORT, INPUT)          scrive: o4 (e,6:152)
```
L'albero non è appiattito: un sottomodulo ha le sue porte (`PORT INPUT`) e i suoi `PIN`. Sul FIFO (`fifo/`, 6 file
preprocessati con `circt-verilog -E` come fa il convertitore): i 6 blocchi con reset hanno `NEG wrst_n`/`NEG rrst_n`,
ma con `varType` **`WIRE`** (porte scritte `input wire`) e `direction: INPUT` (consiglio C1).

**Schema contro Verilator.** Chip `d6/c23.v`: due clock; `a` (in un sottomodulo, salita `clka`, `negedge rst_n`, 0xA5),
`b` (discesa `clkb`, `negedge rst2_n`, 0xC3, valore iniziale 0x3C), `c` (reset attivo alto `arst`), `e` senza reset che
legge `a` e `b`, `f` (discesa `clka`, `negedge rst_n`). Tutti i registri escono su porte, così il confronto si fa anche
senza `--public-flat-rw`. Banco come D9 (`banco/verilator.py` usato da fuori; compilazione copiata con l'opzione tolta
a richiesta): primo `eval` con tutto a 0, ingressi in un `eval` a parte a ogni tick attivo, poi i livelli di tutti i
clock nello stesso `eval`. Modello a mano: D11, `e_ora = R and not Rp`, `Rp` = R a ogni tick attivo (iniziale 1),
lettura `mux(e_ora, V, q)`, `next = mux(e_ora, V, mux(en_D, mux(R, V, d), q))`. 6 coppie di periodi e fasi (2/2, 2/4@1,
4@1/6@2, 6@2/4, 8@3/6@1, 10@4/4@1), 3 semi, reset tenuto attivo dall'avvio per 0, 1, 5, 16 tick attivi, poi impulsi.

| Variante | `--public-flat-rw` | Corse con differenze |
|---|---|---|
| **piano, forma `negedge`** | con | **0 / 72** |
| **piano, forma `negedge`** | **senza** | **0 / 72** |
| guasto: `Rp` tolto (`e_ora = R`) | con / senza | 54 / 72 e 54 / 72 (566 tick) |
| guasto: `Rp` iniziale 0 | senza | 54 / 72 |
| forma `posedge` di `wire rst2 = ~rst2_n` (`c23w.v`), stesso modello | con | **72 / 72** (361 tick) |
| idem | senza | 0 / 72 |

I guasti non si vedono nelle 18 corse con il reset tolto al primo tick attivo (vedi B1).

**Esito su D6:** la regola "solo `negedge` di una porta di ingresso" è fattibile con l'albero di Verilator 5.054 e lo
schema con `Rp` dà 0 differenze contro Verilator per quella forma, con e senza `--public-flat-rw`. Il controllo di T5
"due compilazioni" distingue le due forme (72/72 contro 0/72). Senza `--public-flat-rw` però VPI non vede lo stato
(B3).

## Prova su T10 (MISURATO)

Chip `t10/m.v`: `p <= d` su salita `clka`; e un modulo `spia` che fa quello che `PIANO-v4.md` r. 444 dice del guscio
("a ogni fronte di clock passa gli ingressi al motore"): `always @(posedge clk) s <= d`.

```
SV (b)   always @(posedge clka) d <= d + 10      t=5  fine passo: clka=1 d=10 -> p=0  s=0
                                                  t=15 fine passo: clka=1 d=20 -> p=10 s=10
C++ (f)  clka=1; d=10*i; eval()                   fronte 1 dopo eval: clka=1 d=10 -> p=10 s=10
                                                  fronte 2 dopo eval: clka=1 d=20 -> p=20 s=20
SV '='   always @(posedge clka) d = d + 10        t=5  fine passo: clka=1 d=10 -> p=10 s=10   (due ordini dei processi: uguale)
```
1. (b) e (f): stesse porte alla fine del passo, risultato opposto (il giro 5 è confermato).
2. **Forma nuova, fuori da (a)-(g):** ingresso cambiato con `=` sul fronte da un banco SV dà `p` = valore nuovo, il
   contrario di (b). Il piano definisce il banco SV come "lo guida con `<=`" (r. 152-153), quindi questa forma non si
   misura e non ha una fermata.
3. Il modulo `spia`, che campiona gli ingressi nel suo `always @(posedge clk)`, dà `s = p` in **tutte e tre** le forme:
   una regola scritta come "cosa legge il guscio nel suo blocco sul fronte" va bene dove una regola "per `eval`" non può
   (stesse porte, risultati opposti).

Uscite (`t10/m2.v`, `tbo3.sv`): un monitor del banco che legge le uscite sul fronte dopo `#0`:
```
t=5  banco legge dopo #0: chip p=0  | guscio '=' sb=10 | guscio '<=' sn=0
t=15 banco legge dopo #0: chip p=10 | guscio '=' sb=20 | guscio '<=' sn=10
```
4. Un guscio che scrive le uscite con `=` (per esempio il valore di una chiamata DPI scritto subito) fa vedere al
   banco un valore diverso dal chip vero, senza messaggio; con `<=` no. Le forme (a)-(g) parlano solo di come il banco
   scrive ingressi e clock, non di quando il guscio scrive le uscite.

## Rilievi con voto e prova

Formato della skill: `[GRAVITÀ] (confidenza) file:riga — descrizione`. Voto del progetto: CRITICO/ALTO/MEDIO/BASSO.

### A1 — ALTO — D10/T10: regola ancora "per `eval`" e nessuna regola per le forme fuori tabella

`[CRITICAL] (confidenza: 8/10) docs/rtl-fpga/n5-clock/PROGETTO-n5.md:155-158 — "Ogni forma diventa una regola provata
(0 differenze su più semi) oppure una **fermata con errore** del guscio. Il guscio guarda ogni `eval` e controlla anche
il calendario di `--clock` ... Uscita di T10: tabella delle forme con il risultato misurato, regole nel contratto v2,
funzione `tick_da_fronti()` provata nel banco."`; `docs/rtl-fpga/PIANO-v4.md:444-445 — "Il guscio è un modulo
SystemVerilog generato da noi con le stesse porte del chip: a ogni fronte di clock passa gli ingressi al motore"`;
`gstack/21-plan-eng-review-progetto-giro5.md` (ledger R1, colonna A approvata): "Dove si scrive la regola | ... eventi
del modulo SV (cosa legge il guscio nel suo `always`; un fronte nello stesso istante dopo il tick già passato →
fermata)" e "Forme fuori tabella | ... limite scritto nel contratto: fuori tabella = non supportato".

Le correzioni del giro 6 hanno applicato due parti di R1 (forme (f), (g); banco SV) e lasciato fuori le altre due:
1. **"Il guscio guarda ogni `eval`"** è rimasto. Con un banco SV non c'è un `eval` del cliente: il guscio è un modulo SV
   e vede processi e regioni dello stesso istante. Misurato: (b), (f) e la forma con `=` hanno le stesse porte alla
   fine del passo e due risultati opposti; nessuna funzione delle porte per `eval` (`tick_da_fronti()`) è giusta per
   tutte. Un modulo che campiona nel suo blocco sul fronte è giusto in tutte e tre (prova 3).
2. **Nessuna regola per le forme non elencate.** "Ogni forma diventa una regola ... oppure una fermata" vale per (a)-(g).
   Oggi ho trovato due forme fuori elenco con un risultato diverso: ingresso con `=` sul fronte da un banco SV (opposto a
   (b), prova 2) e uscite scritte dal guscio con `=` lette da un monitor dopo `#0` (prova 4). Una regola presa da (b)
   e applicata a un banco con `=` dà un risultato sbagliato senza messaggio, contro D5 ("messaggio, mai risultato
   sbagliato"), e "una regola vale solo se torna nei due banchi" non lo vede, perché la forma con `=` non si misura.
3. La frase "ogni forma si misura con due banchi" non si può fare alla lettera per (b) (`<=` esiste solo in SV) e per
   (f) (solo C++): va detto quale forma si misura con quale banco.

Perché ALTO e non CRITICO: il guscio non esiste e N5 non lo spedisce; ma l'uscita di T10 sono regole nel contratto v2
e `tick_da_fronti()`, ed è lo stesso rilievo del giro 5 (A1, ALTO) chiuso solo in parte, con due controesempi nuovi.
Rimedio (R1) sotto: è solo testo (+0-0,25 g in T10, STIMATO: due banchi SV piccoli in più).

### M1 — MEDIO — D6: il blocco del registro "trovato con la posizione nel sorgente (file e riga)" non si trova così

`[INFORMATIONAL] (confidenza: 8/10) docs/rtl-fpga/n5-clock/PROGETTO-n5.md:77-79 — "il convertitore legge nell'albero
--json-only di Verilator ... la lista di sensibilità del blocco del registro, trovata con la posizione nel sorgente
(file e riga, come fa Q2g)"`; `lab/rtl-fpga/fase1/fnxir/converti.py:113-118` (Verilator legge un solo file,
`preprocessato_da_circt.sv`, fatto con `circt-verilog -E`); `converti.py:176-181` (Q2g confronta per **(riga, colonna)**
nel testo preprocessato, e lo confronta con il MLIR di `--ir-moore` fatto **dallo stesso testo**, r. 147-150).

Misurato (`albero/`, `fifo/`):
- Il MLIR della conversione (`mlir_da_verilog`, file originali) mette il registro alla posizione della **dichiarazione**
  della variabile nel file originale: `o2` = `"top.v":1:110`. Nell'albero la stessa variabile è a `e,6:110` (riga del
  testo unico). Nel FIFO il blocco che il piano cita come `wptr_full.v` r. 27 è a riga 162 dell'albero. Con "file e
  riga" del MLIR il blocco non si trova.
- Sulla stessa riga 6 ci sono `o2` (`posedge` di un filo negato: va fermato), `o3` (`negedge` di porta: va accettato)
  e `o4` (reset attivo alto). Con la sola riga la chiave non è unica.

Effetto: se la ricerca non trova il blocco e si ferma, il FIFO di T6 si ferma (piano B, tempo perso); se prende il
primo blocco della riga, può accettare `o2`, la forma che con `--public-flat-rw` dà 72 corse su 72 diverse: il rilievo
del giro 5 torna in silenzio. Il piano non dice cosa fare con 0 o più blocchi trovati. Rimedio (R2): chiave (riga,
colonna) della dichiarazione nel testo preprocessato, presa da un MLIR fatto dallo stesso testo (come Q2g), blocco
che scrive quella variabile; 0 o più blocchi di forma diversa → fermata con messaggio.

### B1 — BASSO — T4: manca la condizione sullo stimolo (parte di R2 del giro 5, approvata)

`docs/rtl-fpga/n5-clock/PROGETTO-n5.md:131-135` (elenco dei guasti di T4, nessuna condizione sullo stimolo);
`gstack/21-plan-eng-review-progetto-giro5.md` (R2, approvata): "in T4 'reset tenuto attivo per almeno 2 tick attivi
dall'avvio in una parte delle corse'". Misurato oggi (`d6_test.py`, guasti `Rp0` e `senza_Rp`): con il reset tolto al
primo tick attivo **0 corse su 18** vedono il guasto; con il reset tenuto 1, 5 o 16 tick attivi **18 su 18**. T6 dice
"reset attivo basso partito a 0" (r. 190), che comprende proprio il caso in cui il guasto non si vede. Copertura
persa, non un risultato sbagliato.

### B2 — BASSO — "Stato dopo 5 giri" descrive una correzione diversa da quella applicata

`docs/rtl-fpga/n5-clock/PROGETTO-n5.md:261` ("Restano 2 alti, ognuno con la correzione proposta (non ancora
applicata)") e r. 266-268 ("sceglie `Rp` iniziale 1 per `negedge rst_n` e 0 per `posedge (~rst_n)`") contro D6
r. 79-80 ("**ferma con un messaggio** ogni altra forma (`posedge` di un filo negato, logica)"). Due regole diverse
per la stessa forma nello stesso file; chi legge la sezione di stato può scrivere la regola vecchia. Rimedio (R4):
segnare la voce come superata dalla riga del 18/12 e togliere "non ancora applicata".

### B3 — BASSO — T5 "senza `--public-flat-rw`": lo stato non si legge, si confrontano solo le uscite

`docs/rtl-fpga/n5-clock/PROGETTO-n5.md:99-100` ("T5 la prova anche senza `--public-flat-rw` (una seconda compilazione
solo per questo confronto)"). Misurato: `ModelloVerilator.stato_grezzo()` sulla stessa libreria dà **19 nomi** con
l'opzione e **0** senza. `confronta()` in quel caso si ferma con "copertura dei nomi sotto il 100% (H5)"
(`confronto.py` r. 134-135), quindi niente falso "uguale", ma il confronto di T5 senza l'opzione si può fare solo
sulle uscite, con un chip di prova che porta i registri con reset alle uscite. Il piano non lo dice. Rimedio (R5).

## Decision ledger

Tutte le risposte = raccomandazione, **deciso dal revisore, da rivedere** (autorizzato dal chiamante). Sono correzioni
di testo e di prove dentro un piano già concordato, a costo 0 €.

### R1: regola del guscio e forme fuori tabella (A1)
Finding: A1, ALTO, 8/10, PROGETTO-n5.md:155-158, revisore.
Plan baseline: R1 colonna A del giro 5 (approvata, decisa dal revisore del giro 5); applicate solo forme (f), (g) e banco SV.
Runtime evidence: `t10/` prove 1-4 (p = 0 contro 10; forma con `=` opposta a (b); `s = p` in tutte; uscite con `=` sbagliate dopo `#0`).
Comparison grid:

| Scelta | Oggi | A | B |
|---|---|---|---|
| Dove si scrive la regola | "il guscio guarda ogni `eval`" | per il modulo SV: cosa legge il guscio nel suo `always @(posedge)`; uscite scritte con `<=`; un fronte nello stesso istante dopo il tick già passato → fermata; per un `main` C++ resta la vista per `eval` | come oggi |
| Forme | (a)-(g) | (a)-(g) più (h) ingresso con `=` sul fronte da un banco SV e (i) uscite lette dal banco sul fronte (anche dopo `#0`) | (a)-(g) |
| Forme fuori tabella | nessuna regola | contratto v2: fuori tabella = non supportato; il guscio si ferma dove lo può vedere | nessuna regola |
| Banchi per forma | "ogni forma con due banchi" | tabella forma → banco (C++, SV o tutti e due) | come oggi |
| R2-R5 | in sospeso | in sospeso | in sospeso |
| Lavoro | T10 1-1,5 g | +0-0,25 g in T10 (STIMATO) | 0 |

Question D1: T10 descrive ancora il guscio "per `eval`" e non ha una regola per le forme non elencate; misurato: una
forma con `=` da un banco SV è opposta a (b) con le stesse porte, e un guscio con uscite scritte con `=` sbaglia in
silenzio. Raccomandazione: A perché completa il rimedio già approvato al giro 5 e chiude le forme non elencate con un
limite scritto. ✅ nessun risultato sbagliato in silenzio nelle forme note e nelle altre ❌ +0-0,25 g.
Header: Regola del guscio
Options:
A) Regola SV e fuori tabella (recommended) — regola per il modulo SV, forme (h) e (i), forme fuori tabella = non supportate, tabella forma → banco; +0-0,25 g.
B) Lasciare — "ogni `eval`", forme (a)-(g), nessuna regola per le altre.
State: approved
Actual answer: A, deciso dal revisore, da rivedere
Accepted scope: colonna A (testo di D10 e T10, stima di T10 1-1,75 g).
History: R1 del giro 5 (colonna A) applicata in parte.

### R2: chiave per trovare il blocco del registro (M1)
Question D2: Raccomandazione A. Options: A) (riga, colonna) della dichiarazione nel testo preprocessato, da un MLIR
fatto dallo stesso testo come Q2g; blocco che scrive quella variabile; 0 blocchi o blocchi di forma diversa →
fermata con messaggio (recommended). B) lasciare "file e riga".
State: approved. Actual answer: A, deciso dal revisore, da rivedere. Accepted scope: testo di D6 r. 77-80 e T5. History: —

### R3: stimolo di T4 (B1)
Question D3: Raccomandazione A. Options: A) in T4 "reset attivo basso tenuto attivo per almeno 1-2 tick attivi
dall'avvio in una parte delle corse (con 0 i guasti di `Rp` non si vedono)" (recommended). B) lasciare.
State: approved. Actual answer: A, deciso dal revisore, da rivedere. Accepted scope: testo di D9/T4. History: R2 del giro 5.

### R4: sezione di stato (B2)
Question D4: Raccomandazione A. Options: A) segnare le due voci come applicate il 18/12 e la voce 2 come sostituita
dalla regola di D6 (recommended). B) lasciare.
State: approved. Actual answer: A, deciso dal revisore, da rivedere. Accepted scope: r. 259-271. History: —

### R5: T5 senza `--public-flat-rw` (B3)
Question D5: Raccomandazione A. Options: A) "confronto sulle sole uscite (VPI non vede lo stato senza l'opzione);
chip di prova con i registri con reset portati alle uscite" (recommended). B) lasciare.
State: approved. Actual answer: A, deciso dal revisore, da rivedere. Accepted scope: testo di D6 r. 99-102 e T5. History: —

Approval readiness: PASS (R1-R5, risposte: raccomandazione, deciso dal revisore, da rivedere).

## Sezione 1 — Architettura

Rilievi: A1, M1. Dispositions: accepted (R1, R2).

```
strada Verilog (D6):
 file .v ──circt-verilog -E──> testo unico ──verilator --json-only──> albero: ALWAYS{sentree, loc}, VAR{direction, loc}
    │                               └──circt-verilog (stesso testo, come Q2g)──> posizione (riga, colonna) della dichiarazione
    └──circt-verilog --ir-hw (file originali)──> seq.firreg reset async xor(porta,1)  [posizione nei file originali: M1]
 registro ──(riga, colonna)──> VAR ──> ALWAYS che lo scrive ──> NEG di porta INPUT? sì: Rp | no / 0 / ambiguo: fermata
strada FIRRTL: niente albero ──> solo reset attivo alto da porta (come oggi)

guscio (D10):
 banco C++ (f):  porte nuove, poi eval      ─┐
 banco SV (b):   @(posedge) d <= nuovo       ├─ stesse porte a fine istante, risultati diversi
 banco SV (h):   @(posedge) d = nuovo        ─┘  => regola per eval impossibile; campionare nel blocco del guscio: giusto in tutte
 uscite del guscio: '<=' giusto, '=' sbagliato per un monitor dopo #0 (forma i)
```

**Due forme:** come nei giri 1-5 (scelta A). **8 segnali:** il segnale 2 (informazione in più posti) torna in M1: la
posizione di un registro esiste in due testi diversi (file originali e testo unico); va presa da uno solo.

## Sezione 2 — Qualità del codice

Rilievi: B2 (due regole per la stessa forma nello stesso file), B3. Dispositions: accepted (R4, R5).

## Sezione 3 — Test

Framework: script Python con `__main__` (`lab/rtl-fpga/fase1/test/`). CLAUDE.md non ha una sezione "Testing".

```
CODE PATHS                                                   USER FLOWS
[+] D6 forma negedge (Convertitore2 + albero)                [+] Guscio (D10) / regola per il modulo SV
  ├── [★★★ PROVATO a mano] 0/72 con e 0/72 senza l'opzione    ├── [★★ PIANO] (a)-(g) con banco C++ e banco SV
  ├── [★★★ PROVATO a mano] posedge di filo: 72/72 vs 0/72     ├── [GAP] (h) ingresso con '=' da banco SV (R1)
  ├── [GAP] chiave (riga, colonna), 0 o più blocchi (R2)      ├── [GAP] (i) uscite lette sul fronte / dopo #0 (R1)
  └── [GAP] porta 'input wire' (varType WIRE) accettata (C1)  └── [GAP] forma fuori tabella -> non supportata (R1)
[+] Banco D9, guasti di Rp
  └── [★★ PIANO] guasti elencati; [GAP] stimolo con reset tenuto attivo (R3)
COVERAGE (proposte): 4/10 strade con un test nel piano o provato  |  GAPS: 6
```
Legend: ★★★ comportamento + bordi + errori | ★★ caso felice | ★ prova di esistenza.

**REGRESSION RULE:** D7 cambia `converti.py`: copertura già nel piano (T8), come nei giri 1-5.

**Test da aggiungere (schede):**
- Chiave del blocco — Value: protects=D6 sceglie il blocco giusto; fails_when=due registri sulla stessa riga con forme
  diverse o più file; why_new=M1; seam=none; no_claim=solo chip di prova.
- Porta `input wire` — Value: protects=il FIFO di T6 passa; fails_when=controllo su `varType == PORT`; why_new=FIFO ha
  `WIRE`; seam=none; no_claim=none beyond protects.
- Forma (h) e (i) — Value: protects=nessun risultato sbagliato in silenzio nel guscio; fails_when=regola presa da (b)
  o uscite con `=`; why_new=fuori da (a)-(g); seam=none; no_claim=guscio non esiste.
- Stimolo di T4 — Value: protects=guasti di `Rp` visti; fails_when=reset tolto al primo tick attivo; why_new=0/18;
  seam=none; no_claim=solo chip di prova.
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
- D6: blocco del registro trovato per (riga, colonna) nel testo preprocessato; forma negedge accettata, altre ferme
- guscio: forme (a)-(i) con il banco giusto per ognuna; forme fuori tabella non supportate
## Edge Cases
- due registri sulla stessa riga con forme diverse; porte 'input wire'; moduli con parametri (più blocchi, stessa posizione)
  Value: protects=D6 sceglie il blocco giusto; fails_when=chiave sbagliata; why_new=M1; seam=none; no_claim=solo chip di prova
## Critical Paths
- FIFO dpretet/async_fifo: 6 blocchi negedge accettati, confronto con e senza --public-flat-rw sulle uscite
  Value: protects=T6; fails_when=chiave o varType; why_new=M1, C1; seam=none; no_claim=un solo design pubblico
## Tests to Retire
- none
## Pending Decisions
- none
```
Dispositions: accepted (R1, R2, R3, R5).

## Sezione 4 — Prestazioni

Nessun rilievo provato. Leggere la lista di sensibilità dall'albero costa una visita in più dell'albero che il
convertitore fa già; se N5 non vuole cambiare `valori_iniziali_non_supportati` (D1), serve un secondo `verilator
--json-only` (0,4 s sul chip piccolo, MISURATO; sui design grandi non misurato). Vedi consiglio C2.

## Outside Voice

"Running the outside voice automatically (standard step)." Preflight a mano: `gstack-config` assente → il blocco stampa
`CODEX_MODE: disabled` (per lo script mancante, non per scelta dell'utente); Codex non installato; il ripiego nativo
(agente `Plan` in background con `TaskStop`) non c'è in questa sessione.
**Outside voice unavailable: script gstack assenti, Codex non installato, agente Plan non offerto. Fix: installare
gstack e Codex, o lanciare il revisore esterno di CLAUDE.md. Continuing to planning decisions and Approval readiness.
(OUTSIDE_VOICE_UNAVAILABLE)** Cross-model tension: saltata. Questo rapporto **non** sostituisce il revisore esterno.

## Consigli senza voto (senza prova di un errore)

- **C1.** D6/T5: "porta di ingresso" va controllata con `direction == INPUT`, non con `varType == PORT`: nel FIFO le
  porte sono `input wire` e nell'albero hanno `varType` `WIRE` (MISURATO, `fifo/`). Scrivere anche che la porta può
  essere di un sottomodulo (il FIFO ha i reset nei sottomoduli) e che il MLIR deve dare comunque `xor(porta del chip, 1)`.
- **C2.** L'albero oggi si fa dentro `valori_iniziali_non_supportati` in una cartella temporanea e si butta; D1 non
  permette di cambiare quella funzione. Scrivere in T5 che `fnxir2` rifà `verilator --json-only` sullo stesso testo
  preprocessato (o dire che cambia la v0).
- **C3.** D6 r. 82-83: l'elenco del FIFO manca `sync_w2r.v` r. 20 (`negedge rrst_n`, grep).
- **C4.** Riga "Motivo" del totale (r. 186): 11,5 + 1 + 0,5 + 0,5 + 0,5 = 14 contro 13,5 scritto (`calcoli/stime.py`);
  la differenza è l'aumento di T10 (+0,5 sul minimo, +0 sul massimo rispetto al piano 0,5-1,5). Scriverlo. Il totale
  della tabella è giusto.
- **C5.** Moduli con parametri diversi danno più blocchi con la stessa posizione nell'albero: accettare solo se hanno
  tutti la stessa forma (non provato su un caso vero).
- **C6.** T10: dire che cocotb è fuori (fase 5b, `PIANO-v4.md` r. 451), così la tabella non sembra completa per cocotb.
- **C7.** Consiglio C1 del giro 5 ancora aperto: in D8 scrivere che `Rp` si aggiorna a ogni tick attivo.

## NOT in scope

- Clock generati dentro il chip, reset da registro, `seq.clock_mux`: fermati (come nei giri 1-5).
- Clock con FASE ≥ PERIODO/2: fermati (D2).
- Porte di clock con abilitazione: fermate nella v1 (D12), decisione di Mirco.
- Reset attivo basso sulla strada FIRRTL: fermato (D6), perché Chisel lo scrive come filo negato.
- Il guscio vero: fase 5. cocotb: fase 5b.

## What already exists

- Lettura dell'albero di Verilator (`converti.py` r. 100-260) e confronto per posizione di Q2g (r. 640-665): sono il
  modello per R2.
- `bloccanti_letti_da_altri_blocchi` (r. 310-337) legge già `SENITEM` ed `edgeType` dei blocchi `ALWAYS`: la stessa
  visita serve a D6.
- `confronta()` e `ModelloVerilator`: riusati da fuori (D1, D9); il controllo H5 impedisce un falso "uguale" senza
  stato (B3).
- `verilator --binary --timing` (5.054): banchi SV di T10 senza strumenti nuovi.
- Prove di questo giro in `/tmp/er23/` (non nel repo): `albero/`, `fifo/`, `d6/c23.v`, `d6/c23w.v`, `script/sens.py`,
  `script/banco23.py`, `script/d6_test.py`, `script/d6w_test.py`, `t10/m.v`, `t10/tbb.sv`, `t10/tbf.cpp`, `t10/tbr.sv`,
  `t10/tbr2.sv`, `t10/m2.v`, `t10/tbo*.sv`, `calcoli/stime.py`.

## Failure modes

| Strada nuova | Guasto realistico | Test | Gestione | Utente vede |
|---|---|---|---|---|
| D6, ricerca del blocco | chiave "file e riga": blocco sbagliato su una riga con più registri | GAP | nessuna scritta | **silenzioso** se prende il primo → critical gap (termine gstack) finché R2 non è fatto |
| D6, ricerca del blocco | file diverso dal testo unico: blocco non trovato | GAP | fermata (se scritta) | chiaro, ma il FIFO si ferma |
| D6, porta `input wire` | controllo su `varType` | GAP | fermata | chiaro, FIFO fermo (C1) |
| guscio D10 | banco SV con `=` sul fronte, regola presa da (b) | GAP | nessuna (fuori elenco) | **silenzioso** → critical gap finché R1 non è fatto |
| guscio D10 | uscite scritte con `=`, monitor dopo `#0` | GAP | nessuna | **silenzioso** → critical gap finché R1 non è fatto |
| banco D9 | stimolo con reset tolto al primo tick attivo | — | guasti di `Rp` non visti | copertura persa (B1) |

Critical gaps (termine gstack: senza test, senza gestione, silenziosi): 3. Nel voto del progetto: A1 ALTO, M1 MEDIO.

## Worktree parallelization strategy

Come nei giri 1-5: Lane A: T9 (`fase1/fnxir/`). Lane B: T1 → T2 → T3 → T4 → T5 → T6 → T10. Poi T7, T8.
Conflict flag: unire A prima di T6 (Convertitore2 usa metodi di `converti.py` che T9 cambia).

## Implementation Tasks

- [ ] **T1 (P1, umano: ~1h / CC: ~10min)** — piano D10 e T10 — regola per il modulo SV, forme (h) e (i), fuori tabella = non supportato, tabella forma → banco, stima
  - Surfaced by: A1 (r. 152-158)
  - Verify: `/tmp/er23/t10/ob/Vtbb` (p vecchio), `of/Vm` (p nuovo), `o_tbr/Vtbr` (p nuovo con `=`), `o_tbo3/Vtbo3` (sb sbagliato) nella tabella di T10
- [ ] **T2 (P2, umano: ~30min / CC: ~5min)** — piano D6 e T5 — chiave (riga, colonna) nel testo preprocessato, 0 o più blocchi → fermata, `direction == INPUT`, secondo `--json-only` in `fnxir2`
  - Surfaced by: M1 (r. 77-80), C1, C2
  - Verify: `python3 -I /tmp/er23/script/sens.py /tmp/er23/fifo/out/Vasync_fifo.tree.json`
- [ ] **T3 (P3, umano: ~15min / CC: ~2min)** — D9/T4, stato, T5 — stimolo con reset tenuto attivo; voce di stato superata; confronto sulle uscite senza l'opzione
  - Surfaced by: B1, B2, B3
  - Verify: lettura; `d6_test.py pub Rp0` (0/18 con reset tolto subito, 18/18 con reset tenuto)
_No new tasks from Sezione 4._
Ipotesi dei rapporti umano/CC: testo ~10x. JSONL per `/autoplan`: non scritto (altri file vietati).

## TODOS.md (proposte, non salvate: il file non esiste)

- Uscite del guscio nella fase 5 (anche a un clock): What: scrivere le uscite nella regione NBA (`<=`) e misurarlo con
  un monitor che legge dopo `#0`; Why: prova 4; Cons: nessuno; Depends on: fase 5. Scelta: A) aggiungere, deciso dal
  revisore, da rivedere.

## Unresolved decisions

Nessuna scelta senza risposta: R1-R5 decise dal revisore (raccomandazione), **da rivedere** dal thread N5 e da Mirco.

## Completion summary

- Step 0: Scope Challenge — scope accepted as-is
- Reality rows: 7/7 righe del livello 1 scritte a mano (`PLAN_REALITY`: script assente), 1 premessa non verificata
- Architecture Review: 2 issues found (A1, M1)
- Code Quality Review: 2 issues found (B2, B3)
- Test Review: diagram produced, 6 gaps identified
- Performance Review: 0 issues found
- NOT in scope: written
- What already exists: written
- TODOS.md updates: 1 item proposed (non salvato)
- Failure modes: 3 critical gaps flagged (termine gstack; nel voto del progetto: 1 alto, 1 medio)
- Unresolved decisions: 0 in this review (5 decise dal revisore, da rivedere)
- Outside voice: unavailable (script gstack assenti, Codex non installato, agente Plan non offerto)
- Parallelization: 2 lanes, 2 parallel / 1 sequential
- Lake Score: 1/1 (la risposta con punteggio ha preso l'opzione completa)

**Review Log (NON salvato: script `gstack-review-log` assente, e il chiamante vieta altri file).**
`{"skill":"plan-eng-review","timestamp":"2026-12-18T21:00:00Z","status":"issues_open","unresolved":0,"critical_gaps":3,"issues_found":10,"mode":"FULL_REVIEW","commit":"6ffe6b7"}`
(issues_found = 2 architettura + 2 qualità + 0 prestazioni + 6 buchi dei test). Outcome: **Report-back** per il log.

**Learnings proposti (non salvati):**
- `tool` `albero-verilator-posizioni`: l'albero `--json-only` del convertitore è del testo unico di `circt-verilog -E`;
  il MLIR di `--ir-hw` dei file originali ha posizioni diverse; il registro sta alla dichiarazione della variabile
  (osservato, `/tmp/er23/albero`, confidenza 9).
- `pitfall` `porta-input-wire`: `input wire x` nell'albero di Verilator 5.054 è `varType WIRE`, `direction INPUT`
  (osservato, `/tmp/er23/fifo`, confidenza 9).
- `pattern` `guscio-campiona-nel-blocco`: un modulo che campiona gli ingressi nel suo `always @(posedge clk)` dà lo
  stesso valore del chip con banchi `<=`, `=` e C++; uscite con `=` sbagliano per un monitor dopo `#0` (osservato,
  `/tmp/er23/t10`, confidenza 8).

**Next steps:** `/plan-design-review` e `/plan-ceo-review` non servono. "All relevant reviews complete." Prossimo:
correggere R1-R5 nel piano (testo), far rileggere da un revisore esterno nuovo (CLAUDE.md).

## Suppressed findings (appendice, confidenza 3-4)

- Con l'ordine dei processi scelto da Verilator in altri banchi, il guscio che campiona nel suo blocco potrebbe vedere
  un valore diverso dal chip nella forma con `=` (corsa fra processi dello stesso istante). Non provato: nei due ordini
  provati `s = p`. Per questo R1 chiede di misurare la forma (h), non di darla per giusta.

## Comandi delle prove (in `/tmp/er23/`, ambiente `source /home/claude/strumenti/ambiente.sh`)

```
cd /tmp/er23/albero
verilator --json-only --dump-tree-json -Wno-fatal -Wno-lint -Wno-style --top-module top -Mdir out tutto.v
python3 -I /tmp/er23/script/sens.py out/Vtop.tree.json          # NEG rst_n (PORT, INPUT) / POS rst (WIRE)
circt-verilog --ir-hw --mlir-print-debuginfo --top=top sub.v top.v | grep '^#loc17 '   # "top.v":1:110
circt-verilog -E sub.v top.v > pre.sv; verilator --json-only ... -Mdir out2 pre.sv      # o2 a e,6:110
cd /tmp/er23/fifo; python3 -I /tmp/er23/script/sens.py out/Vasync_fifo.tree.json        # 6 blocchi NEG, varType WIRE
cd /tmp/er23/d6
python3 -I /tmp/er23/script/d6_test.py pub      # corse 72, con differenze 0
python3 -I /tmp/er23/script/d6_test.py nopub    # corse 72, con differenze 0
python3 -I /tmp/er23/script/d6_test.py pub senza_Rp; python3 -I /tmp/er23/script/d6_test.py nopub senza_Rp   # 54/72
python3 -I /tmp/er23/script/d6_test.py nopub Rp0                                                             # 54/72
python3 -I /tmp/er23/script/d6w_test.py pub; python3 -I /tmp/er23/script/d6w_test.py nopub                    # 72/72; 0/72
cd /tmp/er23/t10
./ob/Vtbb; ./of/Vm; ./o_tbr/Vtbr; ./o_tbr2/Vtbr2; ./o_tbo3/Vtbo3
python3 -I /tmp/er23/calcoli/stime.py           # 10.25 - 13.5 (tabella); 10.25 - 14.0 (riga Motivo)
```

Nota: la skill vuole una copia invariata del piano all'inizio del rapporto; qui non è copiato (resta in
`PROGETTO-n5.md`, sha256 sopra) per non raddoppiare il file: deviazione dichiarata, come nei giri 1-5.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | codex (non installato), ripiego nativo non offerto | Independent 2nd opinion | 0 | unavailable | — |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 6 (non salvati nel log) | ISSUES OPEN | 10 issues, 3 critical gaps (provati: 0 critici, 1 alto, 1 medio, 3 bassi) |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (script gstack assenti, Codex non installato, agente Plan non
  offerto); nessun rilievo esterno. Il revisore esterno di CLAUDE.md va lanciato a parte.
- **VERDICT:** nessuna review CLEAR — eng review required. Esito per il progetto: **non pulito** (1 alto provato: A1,
  regola del guscio ancora "per `eval`" e niente regola per le forme fuori tabella). D6 forma `negedge`: fattibile e
  0 differenze con e senza `--public-flat-rw`. Decisioni R1-R5 prese dal revisore, da rivedere.

NO UNRESOLVED DECISIONS
