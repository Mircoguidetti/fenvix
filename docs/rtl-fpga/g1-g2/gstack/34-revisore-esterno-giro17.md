# G1-G2, revisore esterno del giro 17 (23/12/2026)

Chi scrive è un revisore indipendente: un'altra istanza di Claude, senza skill. Ho rivisto `lab/rtl-fpga/g1-g2/` al
commit a17a73bb: `genera.py`, `confronto_casuale.py`, `programma.py`, `guscio_comune.cpp`, `prova_vecchio.sh` e
`RISULTATI.md`. La domanda: il guscio generato è giusto, e `RISULTATI.md` dice il vero?

Le mie prove sono in `/home/claude/agw/rev-g16-est17/`:
- `c/`: i chip e i banchi scritti da me;
- `corri.sh NOME TOP CHIP BANCO`: `genera.py` di serie (confronto a ingressi a caso da 8000 cicli), poi chip + banco e
  guscio + banco in Verilator 5.054 (`--binary --x-initial 0 --x-assign 0 -Wno-fatal`, come `prova_vecchio.sh`), con
  il chip compilato prima del banco;
- `fuzz_mem.py` + `corri_fm.sh` (chip a caso con memorie) e `fuzz_catene.py` + `corri_fc.sh` (chip a caso con catene
  lunghe di `if`/`else if` e `case`); `fm-batch.txt`, `fc-batch.txt`;
- `mut/g1-g2/`: copie rotte apposta, per vedere se le prove prendono i guasti.

Non ho cambiato nessun file del repository, tranne questo rapporto. Ho cancellato le cartelle `obj-*`. Non ho rifatto
`rifai_g12.sh` intero: ho letto la corsa in `/home/claude/agw/g16r1` (8 passi su 8; i numeri di PicoRV32 nel
resoconto, 39%, 22%, 39%, 43%, 46%, 142 registri e 1 memoria, `ATTENZIONE: 26 ... tenuti`, sha256 `924658ef...`,
tornano con `RISULTATI.md`).

## Esito: PULITO (0 CRITICO, 0 ALTO, 0 MEDIO, 2 BASSO)

Non ho trovato un chip o un banco legale con cui il guscio dà valori diversi dal chip senza fermarsi, fuori dai limiti
già scritti.

## Rilievi

### BASSO 1: un `unique case` (o `priority case`) che copre tutti i valori senza `default` ferma `genera.py`, e `RISULTATI.md` non lo dice

**Dove.** `genera.py`, `controlla_albero` (r. 209-217): un `case` con `unique`/`priority` non si ferma solo se ha un
`default` (`any(not v for v in voci)`) e rami costanti e diversi. Un `case` che elenca tutti i valori del selettore
senza `default` non può fallire, ma si ferma lo stesso.

**Prova** (comandi in `/home/claude/agw/rev-g16-est17/`):
- `c/unico_tutti.sv`: `unique case (s)` su 2 bit con i rami `2'd0`, `2'd1`, `2'd2`, `2'd3`, senza `default`.
  `genera.py` esce con 1: "dal sorgente: ut, case unique (sorgente e,11:12,11:16): asserzione implicita che il chip in
  Verilator controlla e il motore no". Il chip con `c/tb_ut.sv` in Verilator con `--assert`, 2000 cicli con `s` a caso:
  nessun "Assertion failed", `tb_ut: 2000 cicli q 90`, uscita 0.
- `c/unico_enum_tutti.sv`: lo stesso con un `enum` di 4 stati, tutti elencati: `genera.py` esce con 1, stesso
  messaggio. Con un `default` (`c/unico_enum.sv`) passa, 8000 cicli uguali: la forma con `default` va.

**Perché BASSO.** È una fermata con un messaggio chiaro, e la forma consigliata (con `default`, guida di lowRISC) passa.
Il revisore gstack del giro 10 (`19-review-giro10.md`, M1) aveva scritto "con `default`, o con tutti i valori"; la
correzione copre solo il `default`. `RISULTATI.md` r. 186-187 dice solo che quella con `default` non ferma.

**Correzione possibile.** Non fermarsi anche quando i rami costanti e diversi sono 2^larghezza del selettore (`case`,
non `casez`/`casex`); oppure scriverlo fra i limiti.

### BASSO 2: "In Verilator (2 stati) il chip dà 0 anche lui" vale solo con certe opzioni di Verilator

**Dove.** `RISULTATI.md` r. 154-155, sulle uscite costanti che nel chip sono `'bx` (`pcpi_insn`, `trace_data`): "il
convertitore scrive quelle X come 0 ... In Verilator (2 stati) il chip dà 0 anche lui".

**Prova.** `c/vuota.v` ha `assign k = 4'bx01x;`. Il guscio la fa costante `4'h2`
(`gen-vuota/guscio_vu.txt`: "costanti: ['z', 'k', 'spare']"). Il chip con `c/tb_vu.sv`:
- `--x-assign 0` e `--x-assign fast` (il valore di serie): `k 0010`, uguale al guscio;
- `--x-assign 1`: `k 1011`;
- `--x-assign unique`: `k 0011`.

Il guscio dà `0010` in tutti i casi, senza messaggio. Verilator consiglia `--x-assign unique` per cercare i problemi di
X. Per PicoRV32 la frase vale con le opzioni di `prova_pico.sh` (di serie, `fast`: l'impronta `altre` è uguale), non in
generale.

**Perché BASSO.** È un bit X: per la regola P1 del progetto non è un bit stretto, e il limite dei simulatori a 4 stati
è già scritto. Ma la frase dice di Verilator una cosa che dipende da `--x-assign`. Correzione: "con `--x-assign 0` o
`fast`; con `1` o `unique` il chip dà altri valori e il guscio 0".

## Confermati (provati, nessun rilievo)

- **Motore contro chip, memorie** (non c'erano nel fuzz del giro 16). 14 chip a caso (`fuzz_mem.py`): 1 o 2 memorie
  da 1 a 100 bit, da 2 a 64 voci, scritture intere o per corsie da 8 bit (`m[a][15:8] <= ...`), da 1 a 3 letture a
  registro, anche con l'indirizzo preso da un registro o da un'altra lettura. Con F = 1 (6 chip) e F = 2 (8 chip, da
  4 a 12 scambi): 3000 righe uguali fra chip e guscio in tutti (`fm-batch.txt`).
- **Motore contro chip, catene di mux** (passo `catene_mux` del compilatore, da 8 rami in su). 17 chip a caso
  (`fuzz_catene.py`): da 8 a 19 rami di `if`/`else if` o di `case` per registro, condizioni che si sovrappongono, con e
  senza `else`/`default`, larghezze da 1 a 65. F = 1 (9 chip) e F = 2 (8 chip, da 5 a 11 scambi): tutti con 3000
  righe uguali (`fc-batch.txt`).
- **Tempo.** Un sottomodulo o un `package` con il `timeunit` e il modulo del chip senza (`c/sotto_unita.sv`,
  `c/pacchetto.sv`): in Verilator darebbe al banco il tempo del sottomodulo (V3LinkLevel.cpp r. 111-118), ma il
  convertitore si ferma prima ("design element does not have a time scale defined but others in the design do").
  Quindi "quelli dentro gli altri moduli non si copiano" non porta a valori diversi.
- **Macro.** Macro con argomenti, con un argomento di serie, su più righe con `\`, con una stringa e vuote, usate dal
  banco compilato dopo (`c/macro.v`, `c/tb_mc.sv`): stessa riga con il chip e con il guscio.
- **Porte `int`, `integer`, `byte`, `shortint`** (`c/intero.sv`, collegate a fili più larghi): il segno passa, stessa
  riga (`q ffffffffad r ffffffff49 b ffad s fffc29`).
- **Fermati con un messaggio** (non sono errori del guscio): `assign #3 q = r` (`llhd.delay`); un ingresso con un valore
  di serie, `input logic [7:0] k = 8'h11` ("valore iniziale su una porta", Q2); un'uscita non scritta (Q1);
  `@(posedge clk iff en)` e `@(posedge clk or negedge clk)` (`llhd.prb`); porte con espressione `.a(x)` (Verilator:
  "complex ports"); un'uscita presa con un'espressione da un registro scritto con `=` (`r[7:0]`, `+r`, `{r}`,
  `r[7:0] | 8'h00`: Q5 del convertitore).
- **Le prove prendono i guasti** (copie rotte in `mut/g1-g2`):
  - senza i `timeunit` dentro il modulo del guscio: con `chip/unita_dentro.sv` il guscio fa 12000 Vcycle e dà
    `d bd q be` invece di `d 41 q 42`; `prova_vecchio.sh` lo prende ("12 Vcycle");
  - con il controllo degli attributi da `include` solo quando ci sono copie: `chip/attributo_include` passa
    (`genera.py` uscita 0) e il guscio dà `q 22` dopo la scrittura di 04; `prova_vecchio.sh` lo prende
    (`rc_ai` deve essere diverso da 0);
  - con la vecchia `PEZZI` (`\(\*(?!\))`) e la scrittura nuova carattere per carattere: `chip/stella_spazio.v` dà
    "1 tolti" invece di 2, ma la stessa traccia (`q 5a p 3c`), perché il suo `full_case` copre tutti e 4 i valori e non
    cambia niente. `prova_vecchio.sh` lo prende lo stesso, ma solo dal conto "2 tolti", non dalla traccia. Non è un
    rilievo: il controllo c'è. La frase di `RISULTATI.md` "toglieva le due scritture dei registri" è del codice di
    prima (regola vecchia e scrittura con le virgole insieme), ed è vera per quello.
- **`unique` di serie in Verilator.** Un `unique case` senza ramo valido dà "Assertion failed" anche senza `--assert`
  (`c/uv.sv`); con `--no-assert` no. Quindi "il chip in Verilator controlla" è vero con le opzioni di serie.

## Aperti (non contati)

- Non ho cercato quanto è comune nel codice pubblico un `unique case` con tutti i valori e senza `default`.
- Non ho provato simulatori a 4 stati.
