# G1-G2, revisione gstack `review` (full review, `--all-specialists`), giro 3 (22/12/2026)

**Bersaglio:** `git diff 6876c057 d676fbc1 -- lab/rtl-fpga/g1-g2` (correzioni del giro 2: `genera.py`, `nomi.cpp`,
`nomi.h`, `guscio_comune.cpp`, `prova_vecchio.sh`, `chip/vecchio.v`, `banco/tb_vecchio.sv`, `banco/tb_amb.sv` in
`prova_segno.sh`, prova 7 di `prova_nomi.py`, `RISULTATI.md`, `risultati/risultato-rifai.txt`). Letti anche i rapporti
del giro 2 (`03-review-giro2.md`, `04-revisore-esterno-giro2.md`) e le loro prove (`/home/claude/agw/rev-g12-gstack2`,
`rev-g12-est2`), la corsa `/home/claude/agw/g12r4` con `nomi-2`. Nessun file del repository cambiato tranne questo
rapporto. Prove mie in `/home/claude/agw/rev-g12-gstack3/` (codice preso da `git archive d676fbc1`; catture gstack in
`qa/.qa-evidence/001-009`).

**Domande:** (1) ogni rilievo del giro 2 è corretto davvero? (2) le correzioni hanno rotto qualcosa, c'è un chip legale
che il guscio sbaglia in silenzio? (3) i numeri di `RISULTATI.md` tornano con `risultati/risultato-rifai.txt` e
`g12r4`? (4) errori nuovi?

## Esito: PULITO (0 CRITICO, 0 ALTO)

| Voto | Quanti |
| --- | --- |
| CRITICO | 0 |
| ALTO | 0 |
| MEDIO | 1 (M1) |
| BASSO | 3 (B1-B3) |

Tutti i rilievi del giro 2 sono corretti per i casi che li hanno fatti nascere (rifatti tutti, tabella sotto). Il più
serio dei nuovi (M1) è la stessa radice del M1 del revisore esterno del giro 2, corretta solo per i tipi semplici: se il
tipo della porta ha un nome (typedef, typedef in un package, parametro di tipo, enum), l'intervallo non si legge e un bit
letto con il nome gerarchico è sbagliato senza messaggio. Le porte collegate al banco hanno il valore giusto. Corsa da
zero mia: 8 passi su 8 come attesi, riassunto uguale a `risultati/risultato-rifai.txt`.

## Rilievi nuovi (con la prova)

### M1 (MEDIO). Porta con un tipo con nome: l'intervallo si perde, un bit letto con il nome gerarchico è sbagliato in silenzio

- **Dove:** `genera.py:93-94`: `tipo = tipi.get(n.get('dtypep'), {})` e `m = re.fullmatch(r'(-?\d+):(-?\d+)',
  str(tipo.get('range') or ''))`. Quando il tipo della porta ha un nome, `dtypep` punta a un `REFDTYPE` (o a un
  `ENUMDTYPE`) che non ha `range`; l'intervallo sta nel tipo a cui punta (`refDTypep`). Il segno invece c'è anche sul
  `REFDTYPE` (per questo il segno va e l'intervallo no).
- **Prova (albero di Verilator di `p/e/td.sv`, `typedef logic [0:7] t8; typedef logic signed [8:1] s8;`):**
  `d REFDTYPE t8 range None -> BASICDTYPE range 0:7`; `r REFDTYPE s8 range None signed True -> BASICDTYPE range 8:1`.
- **Prova (cattura 001, `p/q-td/`):** `module td (input clk, input t8 d, output t8 q, output s8 r)`, banco che stampa
  `dut.q[0]`, `dut.q[7]`, `dut.r[8]`, `dut.r[1]`, `dut.d[0]`:
  - `genera.py`: `porte signed: ['r']; intervalli diversi da [w-1:0]: []`; nel guscio `input wire [7:0] d`,
    `output reg [7:0] q`, `output reg signed [7:0] r`;
  - chip: `1 q=01 r=0001 dq0=0 dq7=1 dr8=0 dr1=1 dd0=0`; guscio: `1 q=01 r=0001 dq0=1 dq7=0 dr8=1 dr1=0 dd0=0`.
- **Stessa cosa (cattura 002 e `p/q-en/`):** typedef in un package (`pq::b8`), parametro di tipo
  (`parameter type T = logic [0:7]`): `dq0=0 dr0=0` contro `dq0=1 dr0=1`; enum `typedef enum logic [0:1]`:
  `q0=0` contro `q0=1`. Nessun avviso, e il resoconto di `genera.py` dice "intervalli diversi da [w-1:0]: []".
- **Perché MEDIO e non ALTO:** stesso sintomo e stesso voto del M1 del revisore esterno del giro 2: servono un
  intervallo diverso da `[w-1:0]`, dato con un tipo con nome, e un banco che legge un bit della porta con il nome
  gerarchico; il valore delle porte collegate è giusto (`q`, `r` uguali), e nessun numero di `RISULTATI.md` cambia. Però
  `RISULTATI.md` r. 87 ("Segno e intervallo di ogni porta ... si leggono dal sorgente") non è vero, e il limite di
  r. 32-34 parla solo di struct.
- **Correzione:** in `porte_da_verilog` seguire `refDTypep` (e `subDTypep` per gli enum) finché si trova un tipo con
  `range`, o fermarsi se il tipo ha un nome e non si trova; prova con i tre file sopra (`p/e/td.sv`, `pk.sv`, `en.sv`
  con i loro banchi) nel modo di `prova_vecchio.sh`.

### B1 (BASSO). `prova_vecchio.sh` non prova il valore al tempo 0, ma `RISULTATI.md` dice di sì

- **Dove:** `RISULTATI.md` r. 23-24: "(dato già nella dichiarazione della porta, quindi anche al tempo 0:
  `prova_vecchio.sh`)". `banco/tb_vecchio.sv` scrive la prima riga a `#1` (tempo 1), quando l'`initial` del guscio ha
  già messo il valore anche senza la correzione (lo diceva già il revisore esterno del giro 2: "Dopo `#1` tutti e due
  danno `5a`").
- **Prova (cattura 003):** copia di `genera.py` senza `= {w}'h{inizi[n]:x}` (`repo-mut/`, nel guscio `output reg [7:0] q,`
  senza valore): `prova_vecchio.sh` dà `gus: traccia uguale`, `esito: 0`. Il banco del revisore esterno, che legge al
  tempo 0, lo prende (cattura 004: `< t0 q=5a`, `> t0 q=00`); con il codice di `d676fbc1` dà `t0 q=5a` tutti e due
  (cattura 008).
- **Perché BASSO:** il codice è giusto (cattura 008); è sbagliata la frase che dice quale prova lo fa vedere.
- **Correzione:** in `tb_vecchio.sv` una riga a tempo 0 (`initial $fwrite(... "t0 ...")` prima di `#1`), o togliere
  `prova_vecchio.sh` dalla frase.

### B2 (BASSO). Una porta `[0:0]` diventa una porta da 1 bit senza intervallo: un banco con `dut.q[0]` non si costruisce

- **Dove:** `genera.py:140`: `if intervallo and ... and (w > 1 or intervallo != (0, 0)):`. Per una porta `[0:0]`
  (legale, Verilator dà `range 0:0`; una porta da 1 bit senza intervallo ha `range None`, quindi la condizione non
  serve per quelle) il guscio scrive la porta senza intervallo.
- **Prova (cattura 005, `p/q-b1/`):** `input [0:0] d; output [0:0] q; reg [0:0] q; output [5:5] p; reg [5:5] p;`,
  banco che stampa `dut.q[0]` e `dut.p[5]`: il guscio ha `output reg q = 1'h0` e `output reg [5:5] p`; con il chip il
  banco si costruisce, con il guscio Verilator si ferma: `Illegal bit or array select; type does not have a bit range
  ... data type is 'logic'` su `dut.q[0]`.
- **Perché BASSO:** si vede (il banco non si costruisce), non dà valori sbagliati.
- **Correzione:** togliere `and (w > 1 or intervallo != (0, 0))`.

### B3 (BASSO). Tre frasi di `RISULTATI.md` non tornano con il codice di oggi

- r. 123-125: "un ingresso e un registro che si chiamano tutti e due `x` (si caricano e si trovano separati, `in:x` e
  `x`)": `in:x` era il prefisso tolto in questo giro; oggi la prova 7 ha ingresso, registro e uscita `x` più un
  registro chiamato `in:x` (`prova_nomi.py` r. 243-250; uscita della corsa: "voci 0, 1, 3, 2, separate").
- r. 171-173: le correzioni dei giri 1 e 2 "non toccano il percorso di ogni ciclo": il giro 1 ha messo
  `if (fnx_g == null) $fatal(...)` dentro `always @(posedge ...)` (`genera.py:205`; assente in `28fe850f`,
  `git show 28fe850f:lab/rtl-fpga/g1-g2/genera.py`), come diceva B4 del giro 2. È un confronto per fronte: la
  conclusione sulla velocità non cambia, la frase sì.
- r. 226-229 "In tutto circa 3 h 15 min": conta la prima versione e il giro 1, non le correzioni del giro 2 (commit
  `6876c057` alle 10:53, `d676fbc1` alle 12:08, corsa `g12r4` 11:42-12:02). La conclusione (molto meno della stima)
  resta.
- **Correzione:** riscrivere le tre frasi.

## Rilievi del giro 2: corretti?

| Rilievo | Correzione | Verificato da me |
| --- | --- | --- |
| gstack M1 / esterno M2: porte alla vecchia maniera | `isPrimaryIO` al posto di `varType == 'PORT'` | **Sì.** `nonansi/chip.v` dell'esterno (`reg signed`, `wire signed`): `porte signed: ['q', 'r']`, traccia uguale al chip su un filo da 16 bit (`q=fff0`; cattura 007). Generati anche `chip2.v`, `chip3.v`, `chip4.v`, `c_vecchio.v`, `c_nonansi.v` (`q` signed), `c_w1.v` (`q` signed), `c_w3.v`, `c_vecchio2.v`. Miei: porte dichiarate dopo il `reg` (`ord.v`), `reg signed` con valore iniziale negativo e intervallo `[0:7]` (`neg.v`): uguali, anche al tempo 0. `c_w2.v` e `c_nonansi2.v` (`output signed [7:0] q; wire/reg [7:0] q;`) si fermano già nel convertitore (Verilator: "Non-ANSI I/O declaration of signal conflicts with type declaration"), con un messaggio |
| esterno M1: intervalli `[0:7]`, `[8:1]` | intervallo dal tipo di Verilator in `_decl` | **Sì per i tipi semplici**: `asc/` dell'esterno, `dut.q[0]`, `dut.r[8]`, `dut.r[1]` uguali al chip (cattura 006), `prova_vecchio.sh` passa. **No** per i tipi con nome: M1 |
| esterno B1: uscite al tempo 0 | valore iniziale nella dichiarazione della porta | **Sì** nel codice: `t0/` dell'esterno dà `t0 q=5a` dal chip e dal guscio (cattura 008); la prova del repository non lo vede: B1 |
| gstack B1: nomi legali che si scontrano | tre elenchi in `nomi.cpp`, ricerca esatta nel guscio | **Sì**: rifatte le catture 003-004 del giro 2 con il codice nuovo: ingresso `x` + registro `in:x` -> `apri: ok`; registri `a.b` e `a/b` su due uscite -> `apri: ok` (cattura 009). `tb_amb.sv` in `prova_segno.sh` prende il caso dietro il guscio (`tb_amb: 200 cicli, 0 errori`). Gli altri usi di `fnxn_trova` sono solo in `g1-g2` (`grep`) |
| gstack B2: costanti di PicoRV32 e `'bx` | scritto (r. 94-100) | **Sì**: `picorv32.v` r. 1038 `pcpi_insn <= WITH_PCPI ? mem_rdata_q : 'bx;`, r. 1476 e 1668 `eoi <= 0;`, r. 1512 `eoi <= irq_pending & ~irq_mask;`; `picorv32.fnx` r. 2313 e 2316 `out pcpi_insn %174`, `out eoi %174` |
| gstack B3: UVM su 2 FPGA | frase (r. 45-48) e commento di `prova_pico.sh:75` | **Sì** |
| gstack B4: velocità del guscio del giro 1 | scritto (r. 171-173) | **In parte**: la data e il commit sono scritti; la frase sul percorso di ogni ciclo no (B3) |
| gstack B5 / esterno B2: "un quarto" | "il 30% della stima bassa (3,25 h su 11 h)", frase ricucita | **Sì** (il totale non conta il giro 2: B3) |
| esterno B3: le uscite del guscio dal padrone | scritto (r. 26-31) | **Sì** |
| consiglio gstack del giro 2: traceback del convertitore | `except Exception` in `main` | **Sì**: `c_w2.v` dà `genera.py: convertitore o FNX-IR: ErroreConversione: ...`, senza traceback |

## Le correzioni hanno rotto qualcosa?

Cercato un chip legale che il guscio sbaglia in silenzio. Trovato solo M1 (bit gerarchici con un tipo con nome).
Provati e giusti: porte non-ANSI con e senza segno, con valore iniziale negativo e intervallo crescente (`neg.v`, anche a
tempo 0 e con `dut.q < 0`), porte dichiarate prima del `reg` (`ord.v`), intervalli `[0:7]` e `[8:1]` sugli ingressi e
sulle uscite (`asc/`), porta `[5:5]`. Il valore iniziale nella dichiarazione viene dal FNX-IR, che lo tiene nella
larghezza (`fnx.py` r. 258-259: "valore iniziale fuori da w bit"), quindi `{w}'h{...:x}` non può essere negativo o troppo
largo. Due nomi uguali fra registro e memoria si fermano già in `fnx.py` (r. 37 e 54-57: un solo insieme per lo stato,
come l'elenco 0 di `nomi.cpp`).

## I numeri tornano?

- `risultati/risultato-rifai.txt` = `/home/claude/agw/g12r4/risultato.txt` più la parte `nomi-2` aggiunta in fondo
  (`diff`: solo le righe 71-82 in più); `g12r4/nomi-2/prova_nomi.txt` uguale a quella parte.
- `RISULTATI.md` r. 213-217: 7 passi su 8 (319 + 51 + 75 + 39 + 37 + 25 + 627 s), `nomi` fermo dopo 30 s, `nomi-2`
  332 s: come nel file; 30 + 1.173 s = 20 min, come 11:42-12:02. Le tabelle (G2, `largo`, segno, X/Z, PicoRV32,
  `prova_vecchio`) sono uguali alle righe del file.
- **Corsa da zero mia** (`bash rifai_g12.sh /home/claude/agw/rev-g12-gstack3/rifai`, codice di `d676fbc1` preso con
  `git archive`): **8 passi su 8 come attesi** (442 + 424 + 58 + 84 + 47 + 42 + 34 + 727 s = 31 min), uscita 0;
  `risultato.txt` uguale a `risultati/risultato-rifai.txt`, tolti percorsi e secondi (la parte `prova_nomi` uguale a
  `nomi-2`; `prova_nomi --rotto`, `largo`, `largo_piu`, `segno`, `x`, `vecchio`, `pico` riga per riga).

## Consigli (non sono rilievi)

- Nessuna prova del repository ha una porta alla vecchia maniera **con segno** (`chip/vecchio.v` non ne ha): la
  correzione va (cattura 007), ma un passo indietro non sarebbe preso. Basta un `reg signed` in `chip/vecchio.v` letto
  su un filo più largo.

## Come ho seguito la skill

`review/SKILL.md` letto per intero, con `sections/preamble.md`, `full-workflow.md`, `review-army.md`,
`edge-case-audit.md` (rilevazione), `checklist.md`, e di QA `sections/exploratory.md`, `scope.md`,
`system-functional.md`.

- **Passo 0-1:** base = `6876c057`, bersaglio fino a `d676fbc1` (= `HEAD`, albero pulito tranne un file non tracciato
  di U5). `gstack-skill-start --skill review` (telemetria: domanda non fatta, nessun utente nella sessione; resta
  `off`). `gstack-review-log --start review` e `--start edge-case-audit`. `gstack-review-precision select
  --all-specialists`: `REVIEW_MODE: multi-agent`, `Dispatching 10 specialists: security, data-migration, api-contract,
  design, performance, state-machines, testing, maintainability, simplification, cross-cutting.` (conta tutto il diff
  del repository; il bersaglio è `g1-g2`, 14 file, +344 -110). Questo agente non ha uno strumento per lanciare altri
  agenti: gli specialisti li ho applicati io sui file di `g1-g2`. data-migration, design, state-machines: non
  applicabili (nessuno schema, interfaccia grafica o macchina a stati). api-contract: M1 (il resoconto di `genera.py`
  dice "intervalli diversi: []"), B2. testing: B1, il consiglio. security: `subprocess.run` con lista, nessun
  `shell=True`; i nomi nel C++ passano ancora da `testo_c` (cattura 009: `"in:x"`, `"a.b"`, `"a/b"`). performance:
  niente. maintainability: B3. simplification: niente. cross-cutting ed edge-case (inline, "defensive-security and
  chaos engineer"): M1, B2, la ricerca sopra.
- **Passo 1.5 (piano = rilievi del giro 2):** 11 voci, 9 DONE, 2 PARTIAL (intervalli: M1; velocità: B3).
- **Passo 3.5:** `gstack-gate-diff 6876c057`: `listed=5 eligible=1 inspected=1 tagged={}`, l'unica riga letta è in
  `fase3/banco/test_cl.py` (fuori dal bersaglio). `Gate edits: none in g1-g2`. Parole vietate: nessun elenco. Slop
  scan: non disponibile.
- **Passo 4.7 (QA funzionale):** 9 catture con `gstack-qa-evidence` in `/home/claude/agw/rev-g12-gstack3/qa/`, più le
  prove in `p/` (`e/` chip e banchi miei, `q-*` corse, `nomi/`) e la corsa da zero in `rifai/`.
- **Passo 4.8:** audit dei casi limite inline. `CODEX_MODE: not_installed`: la voce esterna della skill non c'è; il
  revisore esterno lo lancia il chiamante a parte.
- **Calibrazione:** `gstack-review-precision gate` su M1: tenuto `CRITICAL` nella scala a due voti di gstack (difetto
  di comportamento provato, confidenza 9). Nella scala del progetto è MEDIO (motivo sopra, stesso voto del giro 2 per
  lo stesso sintomo).
- **Passo 5.8:** `gstack-review-log` chiuso con `issues_found`, `completed: true`.
- **Passo 5 (correzioni):** nessuna: revisione di sola lettura, come chiesto.
