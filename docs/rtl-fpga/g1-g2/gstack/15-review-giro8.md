# G1-G2, revisione gstack `review` (full review, `--all-specialists`), giro 8 (22/12/2026)

**Bersaglio:** `git diff 83ce592e 5cb45ce3 -- lab/rtl-fpga/g1-g2`, cioè le correzioni del giro 7:
- `genera.py`: `uscite_bloccanti` conta come "cambia subito" ogni scrittura (VARREF con accesso WR o RW) che non è il
  bersaglio di un `<=`. Si ferma su un blocco con più di un fronte, su una funzione o un task che scrive variabili del
  modulo dal corpo, e su un task che aspetta. Gli errori del compilatore escono come messaggio;
- le prove nuove `chip/bl_funzione.sv` e `chip/ar.v` in `prova_vecchio.sh`;
- i testi di `RISULTATI.md`, `rifai_g12.sh` e `risultati/risultato-rifai.txt`.

Ho letto anche i rapporti del giro 7 (`13-review-giro7.md`, `14-revisore-esterno-giro7.md`), le loro prove
(`/home/claude/agw/rev-g12-gstack7/c`, `/home/claude/agw/rev-g12-est7/c`) e la corsa da zero `/home/claude/agw/g12r9`.

Stato del checkout:
- `g1-g2` al HEAD del checkout è uguale a 5cb45ce3 (`git diff --quiet 5cb45ce3 HEAD -- lab/rtl-fpga/g1-g2`);
- fra 83ce592e e 5cb45ce3 il convertitore (`fase1`) e il motore (`fase2`) non cambiano.

Non ho cambiato nessun file del repository tranne questo rapporto.

Le mie prove sono in `/home/claude/agw/rev-g12-gstack8/`:
- `src/`: il codice preso con `git archive 5cb45ce3`;
- `c/`: i miei chip (`h_*`), più quelli dei revisori del giro 7 (`c/`, `c/e7/`);
- `p/`: le corse;
- `s/conf.sh`: genera il guscio, costruisce chip e guscio con lo stesso banco in Verilator 5.054
  (`--x-initial 0 --x-assign 0`) e confronta le stampe (lo script del giro 7, con il codice di 5cb45ce3);
- `s/scan.py`: dice se il convertitore accetta un chip e cosa trova `uscite_bloccanti`;
- `s/fix-varxref.diff`: la correzione provata per A1.

Ho cancellato tutte le cartelle `obj-*`.

## Esito: NON PULITO (0 CRITICO, 1 ALTO)

| Voto | Quanti |
| --- | --- |
| CRITICO | 0 |
| ALTO | 1 (A1) |
| MEDIO | 0 |
| BASSO | 1 (B1) |

In breve:
- I rilievi del giro 7 sono corretti, e le correzioni li chiudono. Ho rifatto i casi di tutti e due i revisori con il
  codice nuovo.
- Le correzioni non hanno rotto niente che io abbia trovato: nessuna fermata sbagliata, nessuna uscita vista come
  `=` per sbaglio, e `prova_vecchio.sh` rifatto dà lo stesso testo della corsa da zero.
- I numeri di `RISULTATI.md` tornano.
- Resta un buco nelle due regole nuove: contano solo i nodi `VARREF`, non i `VARXREF` (nomi gerarchici, come
  `bl.q = s` dentro il modulo `bl`). Il convertitore conta tutti e due. Con un chip legale che il convertitore
  accetta, il guscio dà valori diversi dal chip, in silenzio, in due modi (A1).

## Rilievi del giro 7: sono corretti? Le correzioni li chiudono?

| Rilievo del giro 7 | Rifatto con il codice di 5cb45ce3 |
| --- | --- |
| A1 gstack: uscita scritta dall'argomento `output` o `ref` di una funzione | **Corretto, e chiuso.** `t_ffout.sv` e `t_ffunc.sv` ora sono visti come `['q']`. Con `tb_blv.sv` (11 righe), `tb0.sv` (`#0`, 10 righe) e `tb_corsa.sv` (10 righe), tutte e sei le corse danno `UGUALI` (`p/t_ffout-*`, `p/t_ffunc-*`). Al giro 7 erano diverse |
| A1 esterno: reset asincrono su un registro interno | **Corretto, e chiuso.** `ar3.v` (`tb_ar3.sv`) e `ar2.v` (`tb_ar2.sv`) ora fermano `genera.py` con uscita 1 e il messaggio "un blocco di ar3 ha più di un fronte (reset asincrono o due clock) ..." (`p/e-ar3`, `p/e-ar2`). Si ferma anche `ar.v`, con il reset sull'uscita (`p/e-ar`) |
| M1 gstack: lettura al fronte con `=`, corsa | **Corretto.** Ora è scritto fra i limiti (RISULTATI r. 128-132). Il testo è vero: è la corsa misurata al giro 7 |
| B1 esterno: `--senza` vale 0 in Verilator | **Corretto.** Ora è scritto (RISULTATI r. 273-276) |
| B2 esterno: traceback del compilatore | **Corretto, e chiuso.** `c/h_ops.v` (`q <= a / b`) ora dà uscita 1 e "genera.py: compilatore del motore: ErroreLegalizza: %3 = divu: divisione e resto non supportati in v1 ...", senza traceback (`p/h_ops.log`) |
| B1 gstack: conto del tempo | **Corretto, e chiuso.** Vedi "I numeri tornano?" |

## Le correzioni hanno rotto qualcosa?

**`prova_vecchio.sh` rifatto** dal codice di 5cb45ce3 (`p/pv`, 3.000 cicli, 3 min 25 s): uscita 0. Il testo è uguale
alla sezione `prova_vecchio` di `g12r9/risultato.txt`, tolti i percorsi (`diff` vuoto). Ci sono le righe nuove:
- `ar`: `genera.py` uscita 1, "più di un fronte";
- `bl_funzione`: `['q']`, riga 4 `4 04 06 06`, traccia uguale.

**Fermate per sbaglio.** Le ho cercate su chip normali, e non ne ho trovate:

| Chip (`c/`) | Che cosa ha | Risultato |
| --- | --- | --- |
| `h_gen.v` | reset asincrono in un ramo di `generate if` spento dal parametro | nessuna fermata (`[]`), il convertitore accetta |
| `h_gen2.v` | lo stesso, in un sotto-modulo con il parametro dato dall'istanza | nessuna fermata (`[]`) |
| `h_unused.v` | nel file anche un modulo non usato con un reset asincrono | nessuna fermata (`[]`) |
| `h_unusedf.v` | una funzione non usata che scrive una variabile del modulo | nessuna fermata (`[]`) |
| `h_fi.v` | funzione con un `integer i` locale per il ciclo | nessuna fermata di `uscite_bloccanti`. Il convertitore si ferma da solo, con il suo messaggio (Q2e-ter) |
| `h_cref.sv` | `q <= ...` e `q` passata come `const ref` a una funzione che la legge | `[]` (giusto), `UGUALI (11 righe)` con `tb_blv.sv` (`p/h_cref`) |

**Viste come `=` per sbaglio.** Non ne ho trovate:
- `h_refrd.sv` (`ref` letto), `h_inout.sv` (`inout` letto), `h_mix.sv` e `h_mix2.sv` (`=` e `<=` sulla stessa
  uscita): il convertitore li ferma tutti ("variabile q scritta con `<=` e anche con `=` nello stesso blocco");
- `h_xdly.sv` (`bl.q <= s`): `[]` (giusto), `UGUALI` (`p/h_xdly`).

**Altre forme provate:**
- `h_2blk.v` (reset in un secondo blocco `always @(posedge rst)`): il convertitore si ferma ("due domini di clock");
- `h_vec.v` (clock e reset come due bit di uno stesso ingresso): il convertitore si ferma;
- `h_neg.v` (reset attivo basso): si fermano tutti e due;
- `h_cast.sv` (`$cast(q, s)`) e `h_globi.v`, `h_globi2.v` (funzione che scrive un `integer` del modulo): li ferma il
  convertitore. Per `h_globi*` si ferma anche `uscite_bloccanti`, ed è scritto come limite (RISULTATI r. 126-127).

**Gate.** `gstack-gate-diff 83ce592e`: `listed=10 eligible=10 inspected=10 unread=0`. Tutte le righe sono fuori da
`g1-g2` (`core-v4`, `lr10-fnxir`, `o8-memorie`, `fase3`). In `g1-g2`, `prova_vecchio.sh` aggiunge solo controlli
(`rc_ar`, `bl_funzione` nei `grep` e nei `cmp`), e nessuno è allargato. `Gate edits: none in g1-g2`.

## I numeri tornano?

- `risultati/risultato-rifai.txt` di 5cb45ce3 è uguale a `g12r9/risultato.txt` (`diff` vuoto).
- 371 + 409 + 66 + 95 + 45 + 49 + 214 + 739 = 1.988 s, come scritto. `g12r9/risultato.txt` è delle 19:31:05, quindi
  la corsa è partita alle 18:57:57, come scritto ("18:57-19:31 UTC"). Il commit 5cb45ce3 è delle 19:31:40, e il testo
  dice "dalle 18:35 alle 19:35 UTC circa".
- "Rispetto alla corsa del giro 6 cambiano solo le due righe nuove": il `diff` fra `g12r8` e `g12r9`, tolti percorsi e
  tempi, dà solo le righe di `ar` e di `bl_funzione`.
- Tempo: 105 + 60 + 90 + 30 + 75 + 45 + 65 + 43 + 45 + 60 = 618 min, cioè 10 h 18 min ("circa 10 h 20 min"), e
  10,3 / 11 = 94%. Torna.
- `rifai_g12.sh` r. 5: 1.988 s sono 33,1 min, dentro "31-35 minuti".

## Rilievi nuovi (con la prova)

### A1 (ALTO). `uscite_bloccanti` guarda solo i `VARREF`, non i `VARXREF`: con un nome gerarchico il guscio dà valori diversi dal chip, in silenzio

**Dove:** `genera.py` a 5cb45ce3. Le due regole nuove cercano solo `VARREF`:
- r. 160: `fronti = {(si.get('edgeType'), tuple(sorted(r.get('varp') for r in _nodi(si, ('VARREF',)))))`;
- r. 174-177: `ritardate` e `bloccanti |= {r.get('varp') for r in _nodi(proc, ('VARREF',)) ...}`;
- r. 154: anche il controllo del corpo delle funzioni.

Il convertitore invece conta tutti e due i nodi:
- `fase1/fnxir/converti.py` r. 421, 429 e 477: `y.get("type") in ("VARREF", "VARXREF") and y.get("access") in ("WR", "RW")`.

Quindi la frase di RISULTATI r. 124 ("gli accessi WR e RW dei VARREF, come il convertitore") non è vera. Non è vera
neanche quella di `genera.py` r. 14-15 ("Con `--verilog` un blocco con più di un fronte ... ferma il generatore").

Nell'albero di Verilator, `bl.q = s` dentro il modulo `bl` (un nome gerarchico che parte dal nome del modulo, legale
in Verilog e in SystemVerilog) diventa `VARXREF q dotted=bl access=WR varp=(I)`. È la stessa variabile della porta
`q` (stampato da `--json-only` di `c/h_xref.sv`).

**Caso 1: scrittura con `=`.** `c/h_xref.sv`:
```
always @(posedge clk) begin bl.q = s; s <= s + 8'd3; end
```
- Il convertitore lo accetta (`s/scan.py`: `ACCETTA`).
- `genera.py` esce con 0 e scrive "uscite che cambiano con = nel chip (e nel guscio): []".
- Il guscio esce con 0, senza messaggi. Le corse sono in `p/h_xref-tb_blv`, `p/h_xref-tb0`, `p/h_xref-tb_corsa`:

| Banco | Chip | Guscio |
| --- | --- | --- |
| `tb_blv.sv` (`banco/tb_bl.sv` del repository con `$display`) | `2 03 03 03`, `3 06 03 03`, `4 09 09 09` | `2 03 06 06`, `3 06 06 06`, `4 09 0c 0c` |
| `tb0.sv` (`#0` dopo il fronte, nessuna corsa) | `2 q 03 snap 03`, `3 q 06 snap 06` | snap uguale al valore di prima (9 righe diverse su 10) |
| `tb_corsa.sv` | `2 03 03 00` | diverso (9 righe su 10) |

È lo stesso effetto dell'A1 del giro 7: il valore di `q` è giusto, ma cambia nel punto sbagliato del passo.

**Caso 2: reset asincrono.** `c/h_xrst2.v` è `ar3.v` del revisore esterno del giro 7, con i due fronti scritti con
il nome gerarchico:
```
always @(posedge ar3.clk or posedge ar3.rst)
  if (rst) cnt <= 8'h10; else cnt <= cnt + 8'd1;
always @(posedge clk) q <= cnt;
```
- Il convertitore lo accetta. Nel FNX-IR c'è `%3 = mux 8 %0 %2 %1`, cioè il reset letto solo al fronte.
- Le due voci di `fronti` sono `('POS', ())`: tutte e due hanno la tupla vuota, quindi `len(...) == 1`, e
  `genera.py` non si ferma. Esce con 0.
- Con `tb_ar3.sv` (`p/h_xrst2`) il chip dà `1 q 10`, `2 q 11`, `3 q 12`, `4 q 13`, `5 q 14`, il guscio
  `1 q 00`, `2 q 01`, `3 q 02`, `4 q 03`, `5 q 04`. Il guscio esce con 0, senza messaggio.

Questo è proprio l'A1 dell'esterno del giro 7, che riapre. Con un solo nome gerarchico
(`c/h_xrst.v`: `posedge clk or posedge ar3.rst`) invece si ferma, ma solo per caso: le tuple sono `(clk)` e `()`.

**Perché ALTO:**
- Dà valori sbagliati in silenzio, con un chip legale che il convertitore accetta, e con il banco del repository.
- Il testo dice che queste forme si fermano o sono viste.
- È la stessa classe degli ALTI dei giri 6 e 7, e la correzione del giro 7 l'aveva promessa in generale ("come il
  convertitore").
- I nomi gerarchici verso il proprio modulo sono rari nei chip veri: lo scrivo, ma non cambia il voto. Lo stesso
  valeva per l'argomento `output` del giro 7, votato ALTO.

**Correzione provata** (`s/fix-varxref.diff`, solo su una copia): in `uscite_bloccanti` cercare
`('VARREF', 'VARXREF')` nei quattro punti (r. 154, 160, 175, 176). Il `VARXREF` ha lo stesso `varp` della variabile.
Con questo:
- `h_xref.sv` è visto come `['q']`, e `tb_blv.sv` dà `UGUALI (11 righe)` (`p/fix-xref`);
- `h_xrst2.v` ferma `genera.py` con "più di un fronte" (`p/fix-xrst2`).

Un'altra strada: fermarsi con un messaggio su ogni `VARXREF` del chip. Poi aggiungere `h_xref.sv` e `h_xrst2.v` a
`prova_vecchio.sh`, e correggere le due frasi.

Prova del gate di precisione: `gstack-review-precision gate --read-only --diff-base 83ce592e` dà
`[CRITICAL] (confidence: 9/10, blocking: yes) lab/rtl-fpga/g1-g2/genera.py:176`.

### B1 (BASSO). La docstring di `uscite_bloccanti` descrive ancora la regola vecchia

**Dove:** `genera.py` r. 137-139: "un'assegnazione bloccante (ASSIGN, non ASSIGNDLY) dentro un ALWAYS o un
INITIAL...".

Il codice di questo diff fa altro:
- conta ogni `VARREF` WR o RW che non è il bersaglio di un `ASSIGNDLY`;
- si ferma su più fronti, e su funzioni o task che scrivono il modulo o aspettano.

Il giro 7 l'aveva scritto come consiglio ("dopo la correzione dell'A1 va aggiornata"), e non è stata aggiornata.
Non cambia nessun numero né valore, quindi BASSO.

## Consigli (non sono rilievi)

- Il controllo di funzioni e task (r. 149-158 di `genera.py`) non ha una prova in `prova_vecchio.sh`. In tutti i casi che ho provato
  (`h_xfun.sv`, `h_globi*.v`, i task del giro 7) il convertitore si ferma prima o insieme. Se resta, serve un chip di
  prova che lo faccia scattare da solo; se non ce n'è nessuno, si può togliere.
- RISULTATI r. 137-138 cita ancora "come vuole lo standard per una corsa così (IEEE 1800 §4.7)" per `.d(q)`. Il giro 7
  consigliava §23.3.3 senza "corsa". Nessun numero cambia.

## Come ho seguito la skill

`gstack` (router), poi `review` con `full --all-specialists`, seguendo `review/SKILL.md` e
`sections/full-workflow.md`.

**I comandi della skill:**
- `gstack-skill-start --skill review`;
- `gstack-review-log --start review` e `--start edge-case-audit`;
- `gstack-review-precision select --diff-base 83ce592e --all-specialists --markers` ha dato:
  - `REVIEW_MODE: multi-agent`;
  - `Dispatching 10 specialists: security, data-migration, api-contract, design, performance, state-machines,
    testing, maintainability, simplification, cross-cutting.`
- Il diff di quel comando è più largo del bersaglio (tutto il ramo da 83ce592e). Ho rivisto solo
  `git diff 83ce592e 5cb45ce3 -- lab/rtl-fpga/g1-g2`, come chiesto: 7 file, 127 righe aggiunte e 51 tolte.

**Gli specialisti:** questo agente non ha uno strumento per lanciare altri agenti. Li ho applicati io sui file del
bersaglio:
- data-migration, design, state-machines: non si applicano;
- api-contract: il patto "uscite con `=` come nel chip, o una fermata" (A1); `genera()` e `uscite_bloccanti` non
  hanno altri chiamanti;
- testing: i casi nuovi di `prova_vecchio.sh` prendono le regole vecchie. Con la regola "solo ASSIGN" `bl_funzione`
  dà `[]` e il `grep` fallisce; senza il controllo dei fronti `rc_ar` è 0 e la r. 142 mette `esito=1`. La prova che
  manca è quella dell'A1;
- security: `subprocess.run` con una lista, senza `shell=True`; `except Exception` copre solo `PR.prepara`, e
  rilancia `ErroreGuscio`;
- performance: tre visite in più del sotto-albero per ogni processo. PicoRV32 nella corsa da zero: 739 s (775 s prima);
- maintainability: B1;
- simplification: il primo consiglio;
- cross-cutting ed edge-case (inline, con la lente "defensive-security and chaos engineer"): le ricerche sopra.
  `EDGE-CASE AUDIT (inline):` ha trovato A1.

**Gli altri passi:**
- Gate: sopra. Termini vietati: `none` (nessuna lista nel repository).
- QA funzionale: le corse in `p/`, con `prova_vecchio.sh` per intero.
- Passo 4.8: `gstack-codex-probe preflight` dà `CODEX_MODE: not_installed`, quindi nessun revisore esterno dentro la
  skill. Il revisore esterno lo lancia il chiamante, a parte.
- Calibrazione: A1 è un difetto provato che dà valori sbagliati, quindi `CRITICAL` nella scala di gstack (gate di
  precisione: blocking) e ALTO nella scala del progetto, come gli A1 dei giri 6 e 7. B1 è INFORMATIONAL.
- `gstack-review-log --finish` (review ed edge-case-audit) con `issues_found`, `completed: true`.
- Nessuna correzione nel repository: la revisione è di sola lettura, come chiesto.

`Pre-Landing Review: 2 issues (1 critical, 1 informational)`
- `[CRITICAL] (confidence: 9/10) lab/rtl-fpga/g1-g2/genera.py:176 — VARXREF ignorato: scrittura gerarchica con =
  non vista, e i fronti gerarchici non fermano il reset asincrono`
- `[INFORMATIONAL] (confidence: 9/10) lab/rtl-fpga/g1-g2/genera.py:138 — docstring con la regola vecchia`

`Gate edits: none in g1-g2`
