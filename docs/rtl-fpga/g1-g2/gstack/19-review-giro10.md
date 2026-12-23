# G1-G2, revisione gstack `review` (full review, `--all-specialists`), giro 10 (22/12/2026)

**Bersaglio:** `git diff 7981ade9 7453f5fa -- lab/rtl-fpga/g1-g2`, cioè le correzioni del giro 9:
- `genera.py`: la funzione nuova `controlla_albero` cerca nell'albero di Verilator (`--json-only`):
  - i bit e i pezzi di un vettore (nodi SEL con `declRange`) scelti con un indice variabile che può uscire, con il
    calcolo prudente `_intervallo`;
  - i `case` e gli `if` con `unique`, `unique0`, `priority`, `full`, `parallel`.

  Le sue righe vanno con quelle del rapporto del convertitore in `controlla_rapporto` e fermano `genera.py`
  (`--accetta-rapporto` per andare avanti). `--accetta-rapporto` con il solo `--fnx` ora è un errore;
- i chip nuovi `chip/bit_fuori.v`, `chip/unico.sv`, `chip/bit_dentro.v` con `banco/tb_bit.sv` in `prova_vecchio.sh`;
- i testi di `RISULTATI.md`.

Ho letto i rapporti del giro 9 (`17-review-giro9.md`, `18-revisore-esterno-giro9.md`), le loro prove
(`/home/claude/agw/rev-g12-gstack9/c`, `/home/claude/agw/rev-g12-est9/c`) e la corsa da zero
`/home/claude/agw/g12r11`.

Stato del checkout: fra 7453f5fa e HEAD `g1-g2`, `fase1` e `fase2` non cambiano (`git diff --quiet`). Fra 7981ade9 e
7453f5fa il convertitore e il motore non cambiano.

Non ho cambiato nessun file del repository tranne questo rapporto. Le prove sono in `/home/claude/agw/rev-g12-gstack10/`:
- `s/conf.sh NOME CHIP BANCO TOP`: genera il guscio con il `genera.py` del repository. Poi costruisce con Verilator
  5.054 (`--binary --x-initial 0 --x-assign 0`) il chip e il guscio con lo stesso banco, e confronta le stampe.
  `s/confv.sh` fa lo stesso con il `genera.py` di 7981ade9 (copia in `vecchio/`, con `fase1` e `fase2` del repository);
- `s/gen.sh` e `s/genv.sh`: solo `genera.py` (nuovo e vecchio), con il codice di uscita e il messaggio;
- `s/albero.py FILE TOP`: stampa i nodi SEL dell'albero di Verilator, l'intervallo che dà `_intervallo` e le righe
  di `controlla_albero`;
- `s/prova_fix.py`: una correzione di prova per A1, fuori dal repository;
- `c/`: i miei chip;
- `p/`: le corse.

Le cartelle `obj-*` sono cancellate.

## Esito: NON PULITO (0 CRITICO, 1 ALTO)

| Voto | Quanti |
| --- | --- |
| CRITICO | 0 |
| ALTO | 1 (A1) |
| MEDIO | 1 (M1) |
| BASSO | 2 (B1, B2) |

In breve:
- I rilievi del giro 9 sono corretti. Li ho rifatti con il codice vecchio: il guscio sbaglia in silenzio. Con il codice
  nuovo si fermano tutti.
- `controlla_albero` non rompe niente che io abbia trovato:
  - `prova_vecchio.sh` rifatto dà lo stesso testo della corsa da zero;
  - PicoRV32 non ha nessun nodo che si ferma;
  - sui 105 chip dei revisori del giro 9 cambiano solo i chip che devono fermarsi, più tre fermate prudenti.
- Ma `_intervallo` **non è prudente con un indice con segno** (A1). Un indice con segno più stretto del vettore
  passa, e il guscio dà valori diversi dal chip in silenzio. Lo stesso vale per una memoria.
- Un `unique case` che non può fallire (con `default`, o con tutti i valori) ferma `genera.py`. È la forma consigliata
  dalle regole di scrittura di lowRISC (M1).
- I numeri della corsa da zero tornano. Due numeri del testo no (B1, B2).

## Rilievi del giro 9: sono corretti? Le correzioni li chiudono?

Ho rifatto i casi con il `genera.py` di 7981ade9 (`s/confv.sh`) e con quello di 7453f5fa (`s/gen.sh`, `s/conf.sh`).

| Rilievo del giro 9 | Con 7981ade9 (prima) | Con 7453f5fa (ora) |
| --- | --- | --- |
| A2 gstack e A1 esterno: bit o pezzo con un indice che può uscire | `ps3`: rc 0, "niente che vada diverso", riga 4 chip `01`, guscio `00` (`p/v-ps3`). `z8`: fronte 13 chip `01`, guscio `00` (`p/v-z8`). `w6` (scrittura): fronte 2 chip `80`, guscio `00` (`p/v-w6`) | **Corretto, e chiuso.** `ps1`, `ps3`, `ps4`, `z8`, `w1`, `w3`, `w4`, `w5`, `w6` fermano `genera.py` con "dal sorgente: … indice che può uscire" (`p/g9-tutti.txt`, `p/e9-tutti.txt`) |
| A1 gstack e A2 esterno: `unique`, `priority`, `full_case` | `u2`: chip rc 1 "Assertion failed … unique case", guscio rc 0 (`p/v-u2`). `x3`: lo stesso (`p/v-x3`) | **Corretto, e chiuso.** `u2`, `u5`, `u6`, `u7` (con `--top top1`), `u8`, `x3`, `x4`, `x5`, `x7`, `x8` si fermano |
| B1 gstack: il perché di `mw5` | | **Corretto, e chiuso.** Il testo ora dice che il banco manda l'indice fuori (6 e 7) |
| B2 gstack: con `--fnx` e `--verilog` il rapporto manca | | **Corretto, e chiuso.** Il testo lo dice. `--accetta-rapporto` con il solo `--fnx` esce con "error: --accetta-rapporto con il solo --fnx non serve". Con `--verilog` e `--fnx` insieme `controlla_albero` gira e ferma `ps3` |

Ho provato anche le varianti che i revisori non avevano. Si fermano tutte, e il chip in Verilator fallisce davvero:
- `unique0 if` (`c/ui0.sv`: chip "'unique if' statement violated");
- `unique casez` con `default` (`c/ucz.sv`: "multiple matches found");
- `unique case` dentro una funzione (`c/ufn.sv`);
- `unique case (1'b1)` con `default` (`c/uci.sv`).

## Le correzioni fermano per sbaglio chip normali?

**Tutti i 105 chip dei revisori del giro 9, codice vecchio contro nuovo** (`p/vecchio-tutti.txt`, `p/nuovo-tutti.txt`):
- cambiano 22 chip, tutti da "rc 0" a "rc 1" per `controlla_albero`;
- gli altri 83 hanno lo stesso codice di uscita.

Dei 22, tre davano già la traccia del chip:
- `z5` (`d[d[2:0] +: 4]`, in parte fuori, tracce uguali per il revisore esterno del giro 9);
- `u1.sv` (`unique case` con tutti e quattro i valori: non può fallire);
- `u3.sv` (`priority if` senza `else`: può fallire, quindi la fermata è giusta).

`z5` è nel limite scritto ("si ferma se il pezzo può uscire: è prudente"). Per `u1` vedi M1.

**Indici comuni che non possono uscire.** Non si fermano, giusto (`s/albero.py`):
- `w[d[1:0]*8 +: 8]` e `w[8*d[1:0] +: 8]`: Verilator li scrive tutti e due come `<< 3`, intervallo `(0, 24)`;
- `w[b*8 +: 8]` con `b` di 2 bit;
- `a[d[1:0]]` su un array impacchettato `[3:0][7:0]`, intervallo `(0, 24)`;
- `chip/bit_dentro.v`;
- PicoRV32 (0 nodi SEL con indice variabile e `declRange`).

Si fermano invece, con un intervallo troppo largo:
- `w[{b, 3'b000} +: 8]` (CONCAT, `(0, 31)`);
- `integer i = d[1:0]; w[i*8 +: 8]` (MULS su 32 bit).

Sono nel limite scritto in RISULTATI r. 179-181 ("ogni altra cosa vale da 0 a 2^larghezza - 1 … un indice che non
esce davvero ma che G1 non sa limitare ferma lo stesso"), quindi non li conto come rilievi.

**Casi che il convertitore ferma da solo** (nessun guscio):
- indice costante fuori misura `d[9]` (`c/k9.v`): circt-verilog si ferma;
- struct impacchettata `x.b[d[7:4]]` (`c/st1.sv`): `hw.struct_extract`;
- bit di un elemento di un array impacchettato `a[i][j]` (`c/pa3.sv`, `c/pa4.sv`): `hw.bitcast`.

Lì il nodo SEL non ha `declRange`, e `controlla_albero` lo salterebbe. Oggi la fermata del convertitore copre il buco.

**Altre cose che il convertitore accetta.** Il guscio è uguale al chip con un valore `'bz` su un filo interno
(`c/zz1.v`: `UGUALI`). `$random`, `$urandom` e `$time` li ferma il convertitore (`c/rn1.v`, `c/rn2.v`, `c/tm1.v`).

**`prova_vecchio.sh` rifatto** (`pv/`, `p/pv.out`, 3.000 cicli, 4 min 42 s): `esito: 0`. Il testo, tolti i
percorsi, è uguale alla sezione `prova_vecchio` di `g12r11/risultato.txt` (`diff` vuoto).

## I numeri tornano?

- `risultati/risultato-rifai.txt` è uguale a `g12r11/risultato.txt` (`diff` vuoto).
- 363 + 400 + 63 + 103 + 47 + 51 + 246 + 746 = 2.019 s. `risultato.txt` è delle 22:04:18. Meno 2.019 s fa le 21:30:39:
  "21:30-22:04" torna.
- "Rispetto alla corsa del giro 8 cambiano …": il `diff` fra `g12r10` e `g12r11`, tolti percorsi e tempi, dà solo
  queste righe:
  - le tre righe nuove;
  - `mem_fuori` con `--accetta-rapporto`;
  - il rapporto di PicoRV32.

  Torna.
- `rifai_g12.sh` r. 5: 2.019 s sono 33,7 min, dentro "31-37 minuti".
- Tabella dei giri, riga 9: i voti sono quelli dei rapporti 17 e 18.
- "20 fermati" e "108%" non tornano (B1, B2).

## Rilievi nuovi (con la prova)

### A1 (ALTO). Un indice con segno più stretto del vettore passa `controlla_albero`, e il guscio dà valori diversi dal chip in silenzio

`_intervallo` (r. 170-171) dà a ogni nodo che non conosce l'intervallo `(0, 2^larghezza - 1)`, come se il valore fosse
sempre senza segno:

```
    w = n.get('widthConst') if t == 'SEL' else _larghezza_tipo(n.get('dtypep'), tipi)
    return (0, (1 << w) - 1) if w else None
```

Prendiamo un indice con segno più stretto di quello che serve al vettore. Verilator lo allarga con il segno (nodo
`EXTENDS`), il FNX-IR lo allarga con zeri. Con `s = 3'b101` (−3) su un vettore di 16 bit Verilator legge `v[13]`, il
guscio `v[5]`. Per lo standard sarebbe X: sono tre risultati diversi.

`_intervallo` non conosce `EXTENDS`. Usa la larghezza del nodo (4 bit) e dà `(0, 15)`, cioè dentro. Quindi
`controlla_albero` non scrive niente, e `genera.py` esce con 0 e "niente che vada diverso".

**Prova** (banco `c/tb1.sv`, 60 cicli, `d` = `d * 5 + 3`). Per tutti, `genera.py` esce con rc 0, "controlli del
sorgente … fatti; niente che vada diverso":

| Chip | Forma | Nodo (`s/albero.py`) | Chip / guscio |
| --- | --- | --- | --- |
| `c/sg2.v` | `wire signed [2:0] s = d[2:0]; wire [15:0] v = {~d, d}; q <= {7'b0, v[s]}` | `SEL[w1 dr[15:0]](v, EXTENDS<4s>(s)) -> (0, 15)` | riga 4: chip `4 d4 01`, guscio `4 d4 00`; 29 righe diverse su 60 (`p/sg2`) |
| `c/sg3.v` | `reg signed [3:0] s`, vettore di 32 bit | `EXTENDS`, `(0, 31)` | riga 5: chip `00`, guscio `01`; 15 righe diverse (`p/sg3`) |
| `c/sgw.v` | scrittura `v[s] <= d[7]` su 16 bit | `EXTENDS`, `(0, 15)` | riga 6: chip `6 c6 10`, guscio `6 c6 00`; 47 righe diverse (`p/sgw`) |
| `c/sgm.v` | memoria di 16 parole letta con `m[s]` (`s` con segno, 3 bit) | ARRAYSEL: `controlla_albero` non guarda le memorie, e il convertitore non dà H6-ter (l'indice è più stretto, non più largo) | riga 4: chip `dd` (`m[13]`), guscio `55` (`m[5]`); 29 righe diverse (`p/sgm`) |

Con la stessa larghezza non cambia niente: `c/sg1.v`, con un indice con segno di 3 bit su 8 bit, dà `UGUALI (60 righe)`,
perché non c'è `EXTENDS`.

**Perché ALTO:**
- Dà valori sbagliati in silenzio, con un chip legale che il convertitore accetta.
- Il resoconto dice "controlli del sorgente … fatti; niente che vada diverso".
- È la stessa classe dell'ALTO del giro 9, e smentisce due frasi:
  - RISULTATI r. 22-23: "così un bit di un vettore scelto con un indice che può uscire … ferma `genera.py`";
  - RISULTATI r. 180: "è prudente".
- Non è fra i limiti scritti.
- È raro (un indice con segno più stretto del vettore), ma le domande di questo giro chiedevano proprio un indice che
  esce, che non ferma `genera.py` e che dà un guscio diverso.

**Come si sistema (consiglio, provato solo fuori dal repository).**
- In `_intervallo`, `EXTENDS` (e in genere un nodo con segno) deve valere `(-(2^(w-1)), 2^(w-1)-1)` della larghezza
  del figlio. Così il minimo è negativo, e il chip si ferma.
- Per le memorie, `controlla_albero` deve guardare anche gli ARRAYSEL con un indice `EXTENDS`.

`s/prova_fix.py` fa queste due cose:
- ferma `sg2`, `sg3`, `sgw` e `sgm`;
- non ferma `sg1`, `chip/bit_dentro.v` e PicoRV32.

Poi bisogna aggiungere `sg2` o `sgm` a `prova_vecchio.sh`.

### M1 (MEDIO). Un `unique case` che non può fallire (con `default`, o con tutti i valori) ferma `genera.py`

`controlla_albero` r. 195 scrive una riga per ogni `case` o `if` con `unique`, `unique0`, `priority`, `full` o
`parallel`, anche quando l'asserzione non può scattare:

```
            parole = [k for k in ('unique', 'unique0', 'priority', 'full', 'parallel') if n.get(k)]
```

**Prova:**
- `c/ud.sv`: `unique case (d[1:0])` con i rami `0`, `1` e un `default`, tutte costanti diverse. Il chip in Verilator
  non fallisce mai (rtl rc 0, 60 cicli). `genera.py` si ferma con "case unique … asserzione implicita che il chip in
  Verilator controlla" (`p/ud`).
- Lo stesso per `u1.sv` del giro 9 (`unique case` con i quattro valori). Al giro 9 la revisione gstack lo aveva
  provato come chip normale che passa, e ora si ferma.

**Perché è un caso comune.** La guida di scrittura Verilog di lowRISC (Ibex, OpenTitan) dice: "`unique case` is the
best practice. Always define a default case". Consiglia il prefisso `unique` "before all case statements"
([lowRISC Verilog Coding Style](https://github.com/lowRISC/style-guides/blob/master/VerilogCodingStyle.md)). Quindi
un chip scritto così si ferma a ogni `case`, e serve `--accetta-rapporto` con una riga "ATTENZIONE" per ognuno.

È una fermata prudente con un messaggio, quindi non più di MEDIO. RISULTATI r. 181-183 dice che `unique` e `priority`
fermano `genera.py`, ma non che si fermano anche quelli che non possono fallire. Per gli indici invece lo scrive.

**Come si sistema (consiglio):** non scrivere la riga quando il `case` ha un `default` (o copre tutti i valori) e tutti
i rami sono costanti diverse, senza `casez` o `casex` con `?`. Lì non può mancare un ramo e non ce ne possono essere
due. `c/ucz.sv` e `c/uci.sv` (con `default`, ma con `?` o con rami variabili) falliscono davvero in Verilator: devono
restare fermati. Oppure, almeno, scriverlo fra i limiti.

### B1 (BASSO). RISULTATI r. 184: "20 fermati, gli altri come prima": sono 22

Sui 105 chip delle cartelle `c/` dei due revisori del giro 9, il codice di 7981ade9 e quello di 7453f5fa danno un
codice di uscita diverso per 22 chip:
- **gstack:** `ps1`, `ps3`, `ps4`, `u1`, `u2`, `u3`, `u5`, `u6`, `u7` (con `--top top1`), `u8`;
- **esterno:** `z8`, `w1`, `w3`, `w4`, `w5`, `w6`, `z5`, `x3`, `x4`, `x5`, `x7`, `x8`.

Le prove sono `p/vecchio-tutti.txt` e `p/nuovo-tutti.txt`, più `u7` a parte. Fra questi ci sono `u1` e `z5`, che
davano la traccia del chip: "gli altri come prima" lascia credere che si siano fermati solo quelli sbagliati. Nessuna
conclusione cambia.

### B2 (BASSO). RISULTATI r. 376-377: "il 108% della stima bassa (11,8 h su 11 h)": è il 107%

La somma della riga è 105 + 60 + 90 + 30 + 75 + 45 + 65 + 43 + 45 + 60 + 43 + 47 = 708 min, cioè 11 h 48 min.
708 / 660 = 107,3%, e anche 11,8 / 11 = 107,3%. Nessuna conclusione cambia: il tempo resta dentro la forchetta 11-17 h.

## Come ho seguito la skill

Ho usato `gstack` (il router), poi `review` con `full --all-specialists`, seguendo `review/SKILL.md`,
`sections/full-workflow.md` e `sections/review-army.md`.

**Comandi della skill:**
- `gstack-skill-start --skill review`.
- `gstack-review-log --start review` e `--start edge-case-audit`.
- `gstack-review-precision select --diff-base 7981ade9 --all-specialists --markers` ha dato:
  - `REVIEW_MODE: multi-agent`;
  - `Dispatching 10 specialists: security, data-migration, api-contract, design, performance, state-machines,
    testing, maintainability, simplification, cross-cutting.`
- Il diff di quel comando arriva fino al HEAD, quindi tocca anche `lr10-fnxir`, `n5-clock` e `docs`. Ho rivisto solo
  il bersaglio, `git diff 7981ade9 7453f5fa -- lab/rtl-fpga/g1-g2`: 9 file, 243 righe aggiunte e 45 tolte.
- Le richieste di aggiornamento, di telemetria e di learnings fra progetti chiedono una risposta della persona. Le ho
  lasciate senza risposta, e nessuna impostazione è cambiata.

**Gli specialisti:** questo agente non ha uno strumento per lanciare altri agenti. Li ho applicati io sui file del
bersaglio:
- data-migration, design, state-machines: non si applicano.
- api-contract: il patto è "il guscio come il chip, o una fermata con un messaggio". Lo rompe A1.
  - I chiamanti di `genera()` e `porte_da_verilog` non cambiano, a parte la terza voce resa.
  - `controlla_rapporto({}, …)` con `rapporto` None dà `[]`, come prima.
  - `--accetta-rapporto` con il solo `--fnx` ora esce con `ap.error` (codice 2).
- testing: i casi nuovi di `prova_vecchio.sh` hanno ognuno il suo `|| esito=1`.
  - `bit_dentro` controlla anche il numero di righe.
  - Il controllo di `mem_fuori` cambia stringa ("ACCETTATO con --accetta-rapporto") insieme al resoconto: non
    si allarga.
  - Manca una prova di A1.
- security: le righe di `controlla_albero` vanno in commenti `//` del modulo, con nomi Verilog e posizioni che non
  possono contenere un a capo. `subprocess.run` con una lista.
- performance: un giro in più sull'albero, che si vede appena (PicoRV32 746 s nella corsa da zero).
- maintainability e simplification: niente da segnalare oltre a M1.
- cross-cutting ed edge-case (inline, con la lente "defensive-security and chaos engineer"): le ricerche sopra.
  `EDGE-CASE AUDIT (inline):` ha trovato A1 (indice con segno, anche nelle memorie) e M1.

**Gli altri passi:**
- Gate (`gstack-gate-diff 7981ade9`): `listed=6 eligible=6 inspected=6 unread=0 tagged={RH-13:6}`, tutte le righe fuori
  da `g1-g2` (`lr10-fnxir`). In `g1-g2`, `prova_vecchio.sh` aggiunge solo controlli. Quindi `Gate edits: none in g1-g2`.
- Termini vietati: `none`.
- Passo 4.8: `gstack-codex-probe preflight` dà `CODEX_MODE: not_installed`, quindi nessun revisore esterno dentro la
  skill. Il revisore esterno lo lancia il chiamante, a parte.
- Gate di precisione (`gstack-review-precision gate --read-only --diff-base 7981ade9`, con `s/finding.jsonl`):
  - `[CRITICAL] (confidence: 9/10, blocking: yes) genera.py:170` (A1);
  - `[INFORMATIONAL] genera.py:195` (M1).
- Calibrazione: A1 è un difetto provato, `CRITICAL` nella scala di gstack e ALTO in quella del progetto (valori
  sbagliati in silenzio, stessa classe del giro 9). M1, B1 e B2 sono INFORMATIONAL.
- Ricerca sul web (WebSearch e WebFetch, Aside non c'è): solo la guida di lowRISC per M1, senza nomi del progetto.
- `gstack-review-log --finish` (review ed edge-case-audit) con `issues_found`, `completed: true`.
- Nessuna correzione nel repository: la revisione è di sola lettura, come chiesto.

`Pre-Landing Review: 4 issues (1 critical, 3 informational)`
- `[CRITICAL] (confidence: 9/10) lab/rtl-fpga/g1-g2/genera.py:170 — indice con segno più stretto del vettore (EXTENDS)
  visto come senza segno: non si ferma, guscio diverso dal chip in silenzio (anche per le memorie)`
- `[INFORMATIONAL] (confidence: 9/10) lab/rtl-fpga/g1-g2/genera.py:195 — unique case che non può fallire (default o
  tutti i valori) ferma genera.py; forma consigliata da lowRISC`
- `[INFORMATIONAL] (confidence: 9/10) lab/rtl-fpga/g1-g2/RISULTATI.md:184 — "20 fermati": sono 22`
- `[INFORMATIONAL] (confidence: 9/10) lab/rtl-fpga/g1-g2/RISULTATI.md:376 — "108%": è il 107%`

`Gate edits: none in g1-g2`
