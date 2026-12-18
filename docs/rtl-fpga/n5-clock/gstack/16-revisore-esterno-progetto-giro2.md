# Revisore esterno, progetto N5, giro 2 (18/12/2026)

Revisore: istanza di Claude nuova, solo file e domanda. File letti: `PROGETTO-n5.md`, `PROVA-DIVISORE.md`,
`contratti/FNX-IR.md` (in parte), `fase1/fnxir/converti.py` (S8c-bis, Q5, main), `fase1/fnxir/interprete.py`,
`fase1/banco/verilator.py`, `fase1/banco/confronto.py`, `fase1/banco/vlib.cpp`, `controesempi/misura_q5.sh`.
Non ho letto gli altri file di `gstack/`. Nessun file del repo cambiato tranne questo. Prove in `/tmp/rev16/`.
Strumenti: Verilator 5.054, firtool/CIRCT 1.165.

## Esito: **non pulito** (2 alti, 1 medio, 1 basso)

## Cosa torna (provato)

- **D3 + D6 + D11 sono giusti** quando Verilator parte davvero dai livelli del tick -1. Chip di prova
  (`/tmp/rev16/d3/m.v`): 3 clock, salita e discesa, memoria scritta su A e letta su B, un registro con reset attivo
  basso su salita e uno su discesa (partono con `rst_n = 0` senza fronte, poi cambi casuali ai tick attivi), un reset
  attivo alto. Modello a mano del piano (`b2.cpp`): calendario D11, contatore `fnx_tick` da 0, abilitazioni D3, Rp/e di
  D6. **0 differenze** su uscite e stato in 24 corse (8 calendari × semi 7/11/23, anche fasi ≥ PERIODO/2, L = 1,
  tick 0 non attivo, H fino a 60), con le copie interne dei clock messe ai livelli del tick -1 (vedi rilievo 1).
- **D12 con la cella di rocket-chip** (latch trasparente con clock basso): 0 differenze (3 semi, 2.000 tick; più 5
  calendari con abilitazioni prese da registri dello stesso clock e dell'altro, e `test_en`).
- **`misura_q5.sh`: pulito.** Prove su una copia in `/tmp/rev16/q5` con convertitori finti:

| Caso | Scritte | Uscita |
|---|---|---|
| uscita 2, `ERRORE: ... (Q5)` | 10 FERMATO | 0 |
| uscita 2, altro `ERRORE:` | 10 ERRORE | 1 |
| uscita 2, `circt-verilog è fallito` | 10 ERRORE | 1 |
| eccezione Python (uscita 1) | ERRORE | 1 |
| uscita 0 senza `.fnx` | ERRORE | 1 |
| uscita 2 da argparse | ERRORE | 1 |
| convertitore mancante | ERRORE | 1 |
| convertitore vero | 10 ACCETTATO, uguale a `risultato_q5.txt` | 0 |

  Il solo messaggio con "(Q5)" in `converti.py` è quello del controllo Q5 (r. 336). Se `prova_q.py` si rompe non
  stampa niente (`check=True`), quindi la regex dà ERRORE.

## Rilievi

### 1. ALTO — D9/D11: mettere i livelli del tick -1 prima del primo `eval` non basta con le opzioni del banco

Il piano (D2/D11 r. 41-42, D9 r. 98-100) dice che, se il banco mette i livelli del tick -1 prima del primo `eval`,
Verilator non vede fronti al tick 0. **Con `--public-flat-rw` (opzione fissa del banco, `verilator.py` r. 79) è falso.**
Verilator 5.054, al primo `eval`, mette i "valori di prima" dalle copie interne dei segnali (`_eval_static`:
`__Vtrigprevexpr___TOP__m__DOT__A__0 = m__DOT__A`), che hanno ancora il valore del costruttore: 0 nella copia 1, 1
nella copia 2 (`randReset 1`). Quindi ogni porta messa a un valore diverso prima del primo `eval` fa un fronte.

Prova (`/tmp/rev16/t0`, `c.v`: `r <= r + 1` su `posedge clk`; `a` con `negedge rst_n`, V = 0x5A):

| Opzioni | Prima del primo eval | Dopo il primo eval |
|---|---|---|
| nessuna | clk=1, rst_n=1 | r=0, a=00 (nessun fronte) |
| `--public-flat-rw` | clk=1, rst_n=1 | **r=1, a=33** (fronte di salita) |
| `--vpi --public-flat-rw` | clk=1, rst_n=0 | **r=1, a=5a** |
| `--vpi --public-flat-rw`, unique, randReset 1 (copia 2) | clk=0, rst_n=0 | **a=5a** (discesa di rst_n falsa) |

Effetti:
- **Copia 1:** ogni clock usato in salita con livello 1 al tick -1 (cioè FASE ≥ PERIODO/2, proprio il caso che T6
  deve provare) ha un fronte in più prima del tick 0. Chip `m.v` con lo schema D9 così com'è scritto: 3-7 uscite e
  2-29 stati diversi su 400 cicli in 5 calendari su 7 (es. A=2@1: primo tick diverso 1, Verilator a=5a, modello 00).
  Il banco si ferma con una Differenza falsa. Con le copie interne messe agli stessi livelli: 0 su 24 corse.
- **Copia 2:** discese false su `rst_n` e sui clock con livello 0 al tick -1. Il registro si resetta solo nella
  copia 2 (prova con `banco/verilator.py compila()` vero: copia 1 `a=0x0`, copia 2 `a=0x5a`), quindi i bit di V
  diventano "dipendenti da X" e non si confrontano. Il guasto messo apposta "reset senza fronte" al tick 0 (modello
  che legge V subito) **non si vede**: differisce dalla copia 1 solo sui bit di 0x5A, tutti mascherati.

La prova dei guasti del piano dovrebbe accorgersene, ma il piano non ha una regola che funzioni. Una che ha dato 0
differenze: prima del primo `eval` mettere ai livelli voluti anche le copie interne (con VPI, il banco le ha già
scrivibili), in tutte e due le copie, anche per i reset.

### 2. ALTO — D12: firtool non fa il Verilog della cella, e il risultato dipende dalla cella

Il piano (D12 r. 113) dice "con il Verilog della cella fatto da firtool". **Falso:** firtool 1.165 su
`intrinsic(circt_clock_gate ...)` scrive solo un'istanza `EICG_wrapper ckg (.in, .out, .en, .test_en)`, senza il
modulo (`/tmp/rev16/cg/out.sv`); `firtool --help` ha solo le opzioni per il nome (`--ckg-name` ecc.); Verilator senza
il file dell'utente si ferma (`%Error-MODMISSING: ... 'EICG_wrapper'`). Il convertitore vede solo `seq.clock_gate` nel
MLIR, Verilator usa la cella che dà il cliente. Stesso chip (`/tmp/rev16/cg2/top.v`, 2 clock P=2 fasi 0 e 1),
modello D12, 2.000 tick:

| Cella `EICG_wrapper` | Tick diversi, semi 7 / 11 / 23 |
|---|---|
| latch come rocket-chip | 0 / 0 / 0 |
| porta AND (`out = in & en`) | 456 / 409 / 439 |
| flip-flop sulla discesa | 1.268 / 1.300 / 1.328 |

Quindi una forma accettata dalla v1 dà un risultato diverso senza fermarsi, se la cella del cliente non è un latch
come quella di rocket-chip. Serve un controllo sulla cella (leggerla e accettare solo la forma provata) o la fermata.

### 3. MEDIO — D6/D10: lo schema del tick 0 dipende da un valore prima del tick 0 che il guscio non fissa

D6 sceglie Rp iniziale dalla polarità (attivo basso → R = 1 prima del tick 0; attivo alto → 0), cioè suppone porte
a 0 prima del tick 0. Nel banco è vero (D9 le mette a 0). Nel guscio (D10) il valore prima del tick 0 lo decide il
banco del cliente, e il piano non dice né di fissarlo né di controllarlo. Prova (`/tmp/rev16/rst`, Verilator senza
opzioni, clk sale al tick 0):

- `rst_n = 1` prima del primo `eval`, `rst_n = 0` al tick 0 (forma comune per avere una discesa): Verilator `a = 5a`
  già prima del fronte; modello D6 (Rp = 1, e = 0 → e_ora = 0) legge `a = 00`.
- `rst = 1` (attivo alto) prima del primo `eval`: Verilator `b = 00` fino al primo fronte; modello (e_ora = R) legge
  `c3`.

Il cambio è al tick 0, che è attivo, quindi il controllo "reset solo ai tick attivi" non ferma niente. Le differenze
durano fino al primo fronte del dominio del registro.

### 4. BASSO — D9: anche `__init__` fa un `eval`

Il piano (r. 21-22) dice che vanno riscritti `valuta()` e `fronte()`. Anche `ModelloVerilator.__init__`
(`verilator.py` r. 104-105) mette il primo clock a 0 e chiama `eval`: una sottoclasse che lo tiene non può più
mettere i livelli "prima del primo eval". Provato con `compila()` vero (`/tmp/rev16/d9/p.py`): copia 2 resettata
(`a=0x5a`), copia 1 no. Va scritto che si riscrive anche `__init__` (e vale il rilievo 1).

## Comandi principali

```
source /home/claude/strumenti/ambiente.sh
cd /tmp/rev16/t0 && ./o/b 0 1 1; ./opublicflatrw/b 0 1 1; ./ovpipublicflatrw/b 0 1 0; ./ou/b 1 0 0
cd /tmp/rev16/d3 && ./o/b 7 2 1 2 0 2 1 30          # schema D9 com'è: differenze
cd /tmp/rev16/d3 && INTERNE=1 ./o2/b 7 2 1 2 0 2 1 30   # copie interne ai livelli del tick -1: 0
cd /tmp/rev16/cg2 && ./o_rocket/banco 7; ./o_and/banco 7; ./o_ff/banco 7
```
