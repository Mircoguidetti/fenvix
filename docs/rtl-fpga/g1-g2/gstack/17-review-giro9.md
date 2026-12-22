# G1-G2, revisione gstack `review` (full review, `--all-specialists`), giro 9 (22/12/2026)

**Bersaglio:** `git diff 5cb45ce3 7981ade9 -- lab/rtl-fpga/g1-g2`, cioè le correzioni del giro 8:
- `genera.py`: `uscite_bloccanti` conta anche i nomi gerarchici (VARXREF, costante `RIF`);
- `controlla_rapporto` legge il rapporto del convertitore (`programma.fnx_e_rapporto`). Ferma `genera.py` su ogni
  avviso, tranne "registro senza nome", e su ogni scartata `verif.*`, `sim.*`, `sv.*` o modulo esterno.
  `--accetta-rapporto` va avanti e li scrive nel resoconto e nel modulo;
- `prova_x.sh` senza sotto-shell;
- i chip nuovi `bl_xref.sv`, `ar_xref.v`, `mem_fuori.v`, `sva.sv` in `prova_vecchio.sh`;
- i testi di `RISULTATI.md`.

Ho letto i rapporti del giro 8 (`15-review-giro8.md`, `16-revisore-esterno-giro8.md`), le loro prove e la corsa da
zero `/home/claude/agw/g12r10`.

Stato del checkout:
- `g1-g2`, `fase1` e `fase2` al HEAD del checkout sono uguali a 7981ade9 (`git diff --quiet`);
- fra 5cb45ce3 e 7981ade9 il convertitore e il motore non cambiano.

Non ho cambiato nessun file del repository tranne questo rapporto. Le prove sono in `/home/claude/agw/rev-g12-gstack9/`:
- `s/conf.sh NOME CHIP BANCO TOP [opzioni]`: genera il guscio con il `genera.py` del repository. Poi costruisce con
  Verilator 5.054 (`--binary --x-initial 0 --x-assign 0`) il chip e il guscio con lo stesso banco, e confronta le
  stampe;
- `s/rap.py TOP FILE`: stampa il rapporto del convertitore e cosa ne fa `controlla_rapporto`;
- `c/`: i chip (i miei, più quelli del giro 8 che ho rifatto);
- `p/`: le corse;
- `copia/`: una copia di `g1-g2` con un `prova_x.sh` rotto apposta.

Le cartelle `obj-*` sono cancellate.

## Esito: NON PULITO (0 CRITICO, 2 ALTO)

| Voto | Quanti |
| --- | --- |
| CRITICO | 0 |
| ALTO | 2 (A1, A2) |
| MEDIO | 0 |
| BASSO | 2 (B1, B2) |

In breve:
- I rilievi del giro 8 sono corretti, e le correzioni li chiudono. Ho rifatto tutti i loro casi.
- Le correzioni non hanno rotto niente che io abbia trovato:
  - nessuna fermata sbagliata su un chip normale, fuori dai casi già scritti (`mw5`, `mw6`);
  - nessuna uscita vista come `=` per sbaglio;
  - `prova_vecchio.sh` e `prova_x.sh` rifatti danno lo stesso testo della corsa da zero.
- Il rapporto del convertitore è letto per intero: non c'è un'altra voce del rapporto con un effetto che passa.
- Ma il rapporto non dice tutto quello che va diverso. Ho trovato due forme legali, che il convertitore accetta con
  il rapporto vuoto. Per tutte e due il guscio sbaglia in silenzio, e il resoconto scrive "rapporto del
  convertitore: niente che vada diverso" (A1, A2). Nella fase 1 le prendeva il confronto con Verilator.
- I numeri di `RISULTATI.md` tornano. Due frasi sono imprecise (B1, B2).

## Rilievi del giro 8: sono corretti? Le correzioni li chiudono?

| Rilievo del giro 8 | Rifatto con il codice di 7981ade9 |
| --- | --- |
| A1 gstack, caso 1: `bl.q = s` (VARXREF) non visto come `=` | **Corretto, e chiuso.** `c/h_xref.sv` è visto come `['q']`. Con `tb_blv.sv` dà `UGUALI (40 righe)` (`p/xref`), con `tb_corsa.sv` anche (`p/xrefc`), e con `tb0.sv` anche (`p/xref0`). Al giro 8 erano diverse |
| A1 gstack, caso 2: `posedge ar3.clk or posedge ar3.rst` non fermava | **Corretto, e chiuso.** `c/h_xrst2.v` ferma `genera.py` con "un blocco di ar3 ha più di un fronte" (`p/xrst2`). Si ferma anche `c/h_xrst.v` (`p/xrst`) |
| A1 esterno: memoria scritta con un indice più largo (H6) | **Corretto, e chiuso.** `c/mw.v` ferma `genera.py` con l'avviso H6 (`p/mw`). Si ferma anche `mw5.v` (`p/mw5`): è già scritto in RISULTATI |
| A2 esterno: asserzione concorrente persa | **Corretto, e chiuso.** Si fermano tutti, ognuno con la sua scartata: `sy5` e `sy11` (`verif.clocked_assert`), `sy9` (`verif.clocked_assume`) e `sy8` (`verif.clocked_cover`). Si ferma anche un'asserzione messa con `bind` (`c/bd.sv`, `p/bd`), e una con una `property` con nome (`c/d15.sv`) |
| B1 esterno: `prova_x.sh` dava `esito: 0` se una copia rotta non si costruiva | **Corretto, e chiuso.** In `copia/g1-g2/prova_x.sh` la copia `senza-x` non si compila apposta (`SBAGLIO;`). La prova esce con **1** (`p/xrotto.out`). Il ciclo con `done > file` non è una sotto-shell, quindi `exit 1` esce dallo script |
| B1 gstack: docstring di `uscite_bloccanti` | **Corretto, e chiuso.** Ora dice VARREF o VARXREF con accesso WR o RW, non bersaglio di un `<=` (r. 145-147) |

## Le correzioni hanno rotto qualcosa?

**`prova_vecchio.sh` rifatto** (`p/pv`, 3.000 cicli, 3 min 39 s): uscita 0. Il testo, tolti i percorsi, è uguale alla
sezione `prova_vecchio` di `g12r10/risultato.txt` (`diff` vuoto).

**`prova_x.sh` rifatto** (`p/px`): uscita 0. Il testo è uguale alla sezione `prova_x` di `g12r10/risultato.txt`.

**Fermate per sbaglio.** I chip normali che ho provato passano `controlla_rapporto` (rapporto vuoto):
- `u1.sv`: `` `default_nettype none``, `(* keep *)`, `unique case` completo;
- `u3.sv`: `priority if`;
- `u4.sv`: macchina a stati con `typedef enum`;
- `d7.sv` e `d10.sv`: un `$fatal` in un `initial`, e un `$error` in un `generate if`, tutti e due spenti dal parametro;
- `hx2.v`, `hx3.v`, `hx4.v`.

Anche tutti i chip di `chip/`, tranne `mem_fuori` e `sva`, hanno il rapporto senza avvisi né scartate con un effetto.
PicoRV32 non ha avvisi (riga "niente che vada diverso" in `g12r10`). Quindi la frase "PicoRV32 e i nostri chip non
hanno avvisi" è vera.

**"Registro senza nome" lasciato passare.** È giusto. Ho provato `V_PEZZI` di `fase1/test/test_memorie.py` (`c/vp.v`):
ha tre avvisi "registro senza nome", e l'uscita `o1` è proprio un registro senza nome (una memoria di 1 parola).
`genera.py` va avanti, e con `--senza o` (l'uscita `o` è G3) le colonne `o1`, `f`, `g` sono uguali al chip per 200 cicli
(`p/vp`).

**Viste come `=` per sbaglio.** Non ne ho trovate. Il guscio è uguale al chip in tutti questi casi:
- `hx2.v`: lettura `g[0].r ^ g[1].r` da un blocco `generate`;
- `hx3.v`: `always @(posedge top1.clk)` con `top1.s <=` e `top1.q <=`;
- `hx4.v`: variabile locale di un blocco con nome, scritta con `=`.

Tutti danno `[]` e `UGUALI (60 righe)`.

**Casi che il convertitore ferma da solo** (quindi nessun guscio):
- scritture gerarchiche in un sotto-modulo (`xw1.v`, `xw2.v`);
- interface (`if1`-`if3`);
- `$display`, `$readmemh`, `#100` e `final` in un `initial`, e `$finish` in un `always` (`d1`, `d3`, `d4`, `d5`, `d6`);
- asserzione immediata in `always_comb` o in `always_ff` (`d8`, `d14`);
- `$fatal` acceso dal parametro (`d7b`).

**Il rapporto è letto per intero?** Sì. Ho letto `fase1/fnxir/converti.py`:
- **Avvisi.** Ne mette solo di tre tipi:
  - "registro senza nome" (r. 1727);
  - H6-ter (r. 2078);
  - H6 (r. 2425).
- **Scartate** (r. 2372-2383): `DIALETTI_SCARTABILI` (`sv.`, `verif.`, `sim.`, `emit.`, `om.`), `comb.*`, `hw.*`
  costanti, array e fili, `arith.select`, `hw.bitcast`, `seq.from_clock`, `seq.to_clock`, `seq.firmem.read_port`,
  `llhd.prb_net` e `hw.instance (esterno …)`.
- **Scartate che `genera.py` non ferma:**
  - `emit.*` e `om.*`: dati per i file e i metadati, senza effetto;
  - `comb.*` e `hw.*`: logica che serve solo ad asserzioni o stampe già scartate (r. 2370-2371). Se c'è
    un'asserzione, c'è anche la sua `verif.*`;
  - `llhd.prb_net` e la porta di lettura: letture che non arrivano a uno stato né a un'uscita.
- **`_info` di `mlir_da_verilog`** (`chiamate_vuote_tolte`) che `fnx_e_rapporto` butta: conta solo le chiamate a
  coroutine il cui corpo è solo `llhd.return` (r. 51-63), quindi niente con un effetto.

Il buco è altrove: ci sono cose che vanno diverse e che il convertitore non mette nel rapporto (A1, A2).

## I numeri tornano?

- `risultati/risultato-rifai.txt` è uguale a `g12r10/risultato.txt` (`diff` vuoto).
- 454 + 428 + 52 + 102 + 50 + 45 + 233 + 845 = 2.209 s.
- `g12r10/risultato.txt` è delle 20:45:25. Meno 2.209 s fa le 20:08:36, quindi "20:08-20:45 UTC" torna. Il commit è
  delle 20:46:01.
- "Rispetto alla corsa del giro 7 cambiano solo le righe nuove …": il `diff` fra `g12r9` e `g12r10`, tolti percorsi e
  tempi, dà solo queste righe:
  - `ar_xref`;
  - `mem_fuori` e `mem_fuori con --accetta-rapporto`;
  - `sva`;
  - `bl_xref`;
  - "rapporto del convertitore: niente che vada diverso" di PicoRV32.
- Tempo: 618 + 43 = 661 min, cioè 11 h 01 min ("circa 11 h, il 100% della stima bassa"). La prima versione è
  1 h 45 + 1 h = 2 h 45 min.
- Tabella dei giri, riga 8: i voti sono quelli dei rapporti 15 e 16.
- `rifai_g12.sh` r. 5: 2.209 s sono 36,8 min, dentro "31-37 minuti".

## Rilievi nuovi (con la prova)

### A1 (ALTO). `unique` e `priority` (`case` e `if`): il chip si ferma con "Assertion failed", il guscio passa senza un messaggio, e il resoconto dice "niente che vada diverso"

`unique case`, `unique if`, `priority case` e `unique0` sono asserzioni immediate implicite. IEEE 1800-2017 §12.4.2 e
§12.5.3: se nessun ramo è preso, o ne sono presi due, "a violation report shall be issued". Verilator 5.054 le
controlla (senza `--assert`, con le opzioni delle nostre prove) e si ferma con `%Error … Assertion failed`.
circt-verilog le toglie senza lasciare niente: il rapporto del convertitore è `{'scartate': {}, 'avvisi': []}`.
Quindi `controlla_rapporto` (r. 212) non le vede, e il resoconto scrive (r. 461) "rapporto del convertitore: niente
che vada diverso".

**Prova** (banco `c/tb1.sv`, 40 cicli, `d` = `d * 5 + 3`):

| Chip | Forma | `genera.py` | Chip (Verilator) | Guscio |
| --- | --- | --- | --- | --- |
| `c/u2.sv` | `unique case (d[2:0])` con i rami 0 e 1 | rc 0, "niente che vada diverso" | rc 1: `%Error: u2.sv:4: Assertion failed in tb.dut: unique case, but none matched for '3'h3'` | rc 0, 40 Vcycle |
| `c/u5.sv` | `unique if … else if …` | rc 0 | rc 1: `'unique if' statement violated` | rc 0 |
| `c/u6.sv` | `priority case` | rc 0 | rc 1: `priority case, but non-match found for '3'h3'` | rc 0 |
| `c/u7.sv` | `unique case` in un sotto-modulo (`always_comb`) | rc 0 | rc 1: `Assertion failed in tb.dut.s: unique case …` | rc 0 |
| `c/u8.sv` | `unique0 case` (nessun ramo va bene) | rc 0 | rc 0 | rc 0, `UGUALI` (giusto) |

Le corse sono in `p/u2`, `p/u5`, `p/u6`, `p/u7`, `p/u8`.

**Perché ALTO:**
- È la stessa classe dell'A2 esterno del giro 8, votato ALTO: il chip fallisce, il guscio passa, e un test che deve
  fallire passa.
- `unique case` e `priority case` sono comuni nell'RTL SystemVerilog.
- Il testo dice il contrario. RISULTATI r. 169: "`$display`, `$finish` e le asserzioni immediate li ferma già il
  convertitore". E il resoconto scrive "niente che vada diverso".
- Non è scritto fra i limiti: nessuna riga di RISULTATI, `genera.py` o PIANO-v4 dice "unique" o "priority".

**Come si sistema (consiglio, non l'ho provato):**
- Nell'albero di Verilator che `porte_da_verilog` legge già, i nodi `CASE` e `IF` hanno i campi `unique: true`,
  `priority: true` o `unique0: true` (stampati da `--json-only` di `u2`, `u5`, `u6`, `u8`). Si può trattarli come una
  scartata con un effetto: fermarsi, e con `--accetta-rapporto` scriverli nel resoconto e nel modulo.
- PicoRV32 non ne ha (0 nodi con questi campi), quindi non si fermerebbe.
- Poi aggiungere `u2` a `prova_vecchio.sh` e correggere la frase di r. 169.

### A2 (ALTO). Lettura di un bit o di un pezzo di un vettore con un indice variabile che può uscire: il rapporto è vuoto, il guscio dà valori diversi dal chip in silenzio

Prendiamo un vettore di 8 bit letto con un indice di 4 bit (`v[d[3:0]]`, `v[d[7:4] +: 4]`). Per lo standard un bit
fuori dal vettore vale X (IEEE 1800 §11.5.1). Verilator 5.054 qui dà il bit dell'indice ridotto: `v[13]` vale `v[5]`.
CIRCT dà 0. Il convertitore non lo dice, perché H6 e H6-ter guardano solo le memorie e gli array, non i vettori. Il
contratto della fase 1 lo sa: `docs/rtl-fpga/contratti/FNX-IR.md` r. 181-192 dice "letture fuori misura: CIRCT
sceglie un valore; FNX-IR segue CIRCT … con indice di 4 bit … si fermano … le selezioni tutte fuori. Nessun valore
diverso da Verilator è accettato". Ma lì "si fermano" vuol dire che le ferma il **confronto** con Verilator, e dietro
il guscio quel confronto non c'è. È proprio il motivo dei due ALTI esterni del giro 8 (RISULTATI r. 158-161).

**Prova** (banco `c/tb1.sv`):

| Chip | Rapporto | `genera.py` | Chip / guscio |
| --- | --- | --- | --- |
| `c/ps3.v`: `q <= {7'd0, v[d[3:0]]}`, `v = 8'hb5` | `{'scartate': {}, 'avvisi': []}` | rc 0, "niente che vada diverso" | riga 4: chip `4 d4 01`, guscio `4 d4 00`. Prima `d` = `5d`: indice 13, `v[5]` = 1 |
| `c/ps4.v`: `q <= {4'd0, v[d[7:4] +: 4]}` | vuoto | rc 0 | riga 5: chip `5 27 05`, guscio `5 27 00` |
| `c/ps1.v`: le due cose insieme, 200 cicli | vuoto | rc 0 | DIVERSE, 118 righe su 200 (`p/ps1/diff.txt`) |

Tutti e due escono con 0, senza un messaggio (`p/ps3`, `p/ps4`, `p/ps1`). `c/ps2.v` è la stessa lettura su un
array: lì c'è l'avviso H6-ter e `genera.py` si ferma, come deve.

**Perché ALTO:**
- Dà valori sbagliati in silenzio, con un chip legale che il convertitore accetta.
- Un indice più largo del vettore è comune (un selettore di byte o di bit preso da un campo più largo), e un indice
  che esce è proprio l'errore che un banco cerca.
- La causa è nel convertitore (fase 1), non nel diff. Ma il diff dice di fermare quello che va diverso, e il resoconto
  ora lo scrive in positivo ("niente che vada diverso").

**Come si sistema (consiglio):**
- Un avviso nuovo nel convertitore per i `comb.shru` e gli `extract` con un indice variabile più largo del vettore,
  come H6-ter.
- Oppure in `genera.py`, dall'albero di Verilator: i nodi `SEL` con `lsbp` non costante, quando l'indice può superare
  `declRange` (per `ps4`: `SEL widthConst 4, declRange [7:0], lsbp SEL`).
- Oppure, almeno, scrivere il limite in RISULTATI e togliere "niente che vada diverso" dal resoconto (meglio:
  "nessun avviso del convertitore").

### B1 (BASSO). RISULTATI r. 166-167: `mw5` "se il banco non manda mai l'indice fuori" non è vero

Con `tbmw.sv` l'indice di scrittura di `mw5` (`wa[2:0]`) vale anche 6 e 7, fuori dalle 6 parole: `wa` passa per
`0`-`f` (`p/mw5a/tr-rtl.txt`). La traccia è uguale lo stesso (`p/mw5a`, con `--accetta-rapporto`: `UGUALI (40
righe)`), perché la lettura è protetta (`ra < 6`). La conclusione ("si fermano chip che vanno bene, serve
`--accetta-rapporto`") resta vera. È sbagliato solo il perché. Nessun numero cambia.

### B2 (BASSO). "Con il solo `--fnx` il rapporto non c'è": manca anche con `--verilog` e `--fnx` insieme

`genera.py` r. 488 prende il FNX-IR dal file appena c'è `--fnx`, anche quando c'è `--verilog`, e allora il rapporto è
`None`. Prova: `genera.py --top mw --verilog chip/mem_fuori.v --fnx …/mw.fnx` esce con 0, e il modulo non ha nessuna
riga "ATTENZIONE" (`p/vf.log`). Il resoconto lo dice ("rapporto del convertitore: non c'è, il FNX-IR viene da --fnx"),
quindi non è in silenzio. Ma RISULTATI r. 168 e `genera.py` r. 31 dicono "con il solo `--fnx`". Anche
`--accetta-rapporto` con `--fnx` non fa niente, senza un messaggio.

## Come ho seguito la skill

Ho usato `gstack` (il router), poi `review` con `full --all-specialists`, seguendo `review/SKILL.md`,
`sections/full-workflow.md` e `sections/review-army.md`.

**Comandi della skill:**
- `gstack-skill-start --skill review`.
- `gstack-review-log --start review` e `--start edge-case-audit`.
- `gstack-review-precision select --diff-base 5cb45ce3 --all-specialists --markers` ha dato:
  - `REVIEW_MODE: multi-agent`;
  - `Dispatching 10 specialists: security, data-migration, api-contract, design, performance, state-machines,
    testing, maintainability, simplification, cross-cutting.`
- Il diff di quel comando arriva fino al HEAD, quindi tocca anche `lr10-fnxir`, `o8-memorie` e `docs`. Ho rivisto
  solo il bersaglio, `git diff 5cb45ce3 7981ade9 -- lab/rtl-fpga/g1-g2`: 11 file, 204 righe aggiunte e 59 tolte.
- La richiesta di telemetria e quella sulle learnings fra progetti chiedono una risposta della persona. Le ho
  lasciate senza risposta, e nessuna impostazione è cambiata.

**Gli specialisti:** questo agente non ha uno strumento per lanciare altri agenti. Li ho applicati io sui file del
bersaglio:
- data-migration, design, state-machines: non si applicano.
- api-contract: il patto è "il guscio come il chip, o una fermata con un messaggio". Lo rompono A1 e A2. Anche il
  resoconto "niente che vada diverso" fa parte del patto. Ho controllato i chiamanti di `fnx_da_verilog`
  (`prova_nomi.py`): non cambiano.
- testing: i casi nuovi di `prova_vecchio.sh` prendono le regole vecchie. Ogni caso ha il suo `|| esito=1`, e
  `prova_x.sh` prende una copia che non si costruisce. Mancano le prove di A1 e A2.
- security: `subprocess.run` con una lista. Le righe accettate vanno in commenti `//` del modulo, e un nome Verilog
  non può contenere un a capo.
- performance: nessun costo nuovo che conti (PicoRV32 845 s nella corsa da zero).
- maintainability e simplification: B2.
- cross-cutting ed edge-case (inline, con la lente "defensive-security and chaos engineer"): le ricerche sopra. La
  riga `EDGE-CASE AUDIT (inline):` ha trovato A1 e A2.

**Gli altri passi:**
- Gate (`gstack-gate-diff 5cb45ce3`): `listed=11 eligible=11 inspected=11 unread=0`, tutte le righe fuori da `g1-g2`
  (`lr10-fnxir`, `o8-memorie`). In `g1-g2`:
  - `prova_vecchio.sh` aggiunge solo controlli;
  - `prova_x.sh` stringe il suo (servono due righe fallite).

  Quindi `Gate edits: none in g1-g2`.
- Termini vietati: `none`.
- `gstack-approval-classes`: non disponibile (nessun `origin/<base>`).
- Passo 4.8: `gstack-codex-probe preflight` dà `CODEX_MODE: not_installed`, quindi nessun revisore esterno dentro la
  skill. Il revisore esterno lo lancia il chiamante, a parte.
- Gate di precisione: `gstack-review-precision gate --read-only --diff-base 5cb45ce3` dà `[CRITICAL] (confidence:
  9/10, blocking: yes)` per `genera.py:461` (A1) e per `genera.py:423` (A2).
- Calibrazione: A1 e A2 sono difetti provati, `CRITICAL` nella scala di gstack e ALTO in quella del progetto (stessa
  classe degli ALTI del giro 8). B1 e B2 sono INFORMATIONAL.
- `gstack-review-log --finish` (review ed edge-case-audit) con `issues_found`, `completed: true`.
- Nessuna correzione nel repository: la revisione è di sola lettura, come chiesto.

`Pre-Landing Review: 4 issues (2 critical, 2 informational)`
- `[CRITICAL] (confidence: 9/10) lab/rtl-fpga/g1-g2/genera.py:461 — unique/priority case e if: l'asserzione implicita
  del chip si perde, il resoconto dice "niente che vada diverso"`
- `[CRITICAL] (confidence: 9/10) lab/rtl-fpga/g1-g2/genera.py:423 — lettura di un bit o di un pezzo di un vettore con
  indice variabile fuori misura: rapporto vuoto, guscio diverso dal chip in silenzio`
- `[INFORMATIONAL] (confidence: 9/10) lab/rtl-fpga/g1-g2/RISULTATI.md:167 — mw5: il banco manda l'indice fuori`
- `[INFORMATIONAL] (confidence: 9/10) lab/rtl-fpga/g1-g2/genera.py:488 — rapporto assente anche con --verilog e --fnx`

`Gate edits: none in g1-g2`
