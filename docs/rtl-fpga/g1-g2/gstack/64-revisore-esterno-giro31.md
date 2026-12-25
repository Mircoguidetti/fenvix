# Revisore esterno, giro 31 (G1-G2, commit 8271ccf7)

**Verdetto: NON PULITO** (0 CRITICO, 1 ALTO, 1 MEDIO, 5 BASSO).

Tutti i casi stanno in `/tmp/rev31/ext/w` (uscite in `out-NOME.txt`, log in `r/`). Comando di ogni caso, da quella cartella:
`./go.sh NOME TOP "CHIP" BANCO.sv`, che chiama solo `run_case.sh` con gli stessi argomenti
(per `c10`, `c17` e `c17b` con `VLX="-I$PWD/c10"` o `VLX="-I$PWD/c17"` davanti).

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO):** 20 casi chip contro guscio scritti da me (tabella in fondo). Le frasi della sezione "Prima
  del giro 31": 374 chip uguali su 400 e 26 con l'enum (rifatto con le due versioni di `fuzz_env.py`: 374, 26, nessuno
  diverso senza enum); `verilator` contro `verilator_bin` su `-E -P` di `bl.v` (10 corse: 0,756 s e 0,045 s, stessa uscita);
  gusci di `h` e `bl` uguali byte per byte con i due programmi (`fz/gperl.py`); `prova_vecchio-giro31.txt` finisce con "esito: 0". Il codice di
  `prova_vecchio.sh` e `rifai_g12.sh`, con una simulazione delle funzioni vere del pool (`/tmp/rev31/ext/sim.sh`).
- **NON verificato:** i 528 s di `prova_vecchio.sh` (nel file dei risultati non c'è il tempo; non l'ho rifatta, come
  chiede il brief); i tempi 15,6-22,6 s e 4,3-6,9 s (a macchina carica ho avuto 39,9 s e 28,0 s su `h`: stesso verso,
  rapporto più piccolo, misura non confrontabile); l'uguaglianza byte per byte su `rb` e `wt`;
  `rifai_g12.sh` intera; PicoRV32; UVM; simulatori diversi da Verilator.

## Difetti

### 1. ALTO: un `bind` nel chip che usa un nome importato da un package, o un valore di un enum del modulo, trova un filo implicito a 0

È lo stesso effetto dell'ALTO esterno del giro 30. La correzione mette un'istanza per ogni segnale, `localparam` e
istanza, ma non per i valori degli enum dichiarati nel modulo e per i nomi che il chip vede con `import`. Una macchina a
stati con gli stati in un package e un monitor legato con `st == IDLE` è una forma comune di verifica.

Chip (`c1.sv`):
```
package fsm_pkg;
  typedef enum logic [1:0] {IDLE=2'd1, RUN=2'd2, DONE=2'd3} state_t;
  localparam logic [7:0] LIMIT = 8'd3;
endpackage
module fsm import fsm_pkg::*; (input logic clk, input logic rst, input logic go, output state_t st, output logic [7:0] cnt);
```
Banco (`t6.sv`): `bind fsm mon u_mon(.clk(clk), .idle(st == IDLE), .ok(cnt <= LIMIT));`

Comando: `./go.sh c6 fsm c1.sv t6.sv` (genera.py esce con 0, chip e guscio escono con 0). Prime 7 righe del monitor:

| Chip | Guscio |
| --- | --- |
| `mon idle 1 ok 1` | `mon idle 0 ok 1` |
| `mon idle 0 ok 1` | `mon idle 0 ok 1` |
| `mon idle 0 ok 1` | `mon idle 0 ok 0` |
| `mon idle 0 ok 1` | `mon idle 0 ok 0` |
| `mon idle 0 ok 1` | `mon idle 0 ok 0` |
| `mon idle 0 ok 1` | `mon idle 0 ok 0` |
| `mon idle 1 ok 1` | `mon idle 0 ok 0` |

Altre due prove:
- `./go.sh c1 fsm c1.sv t1.sv` (`.idle_code(IDLE), .limit(LIMIT)`): chip `mon st 1 idle 1 limit 3 hit 0`, guscio
  `mon st 1 idle 0 limit 0 hit 1`.
- `./go.sh c2c loc c2.sv t2c.sv` (enum dentro il modulo, senza package; `.x(S2)`): chip `mon x 02`, guscio `mon x 00`.

Quando è silenzioso: con `-Wno-lint` (opzione di `run_case.sh`) non esce niente; con `-Wno-fatal` da solo escono avvisi
`%Warning-IMPLICIT` e il guscio gira con i valori sbagliati (provato). Senza opzioni gli avvisi fermano la costruzione, e con
`` `default_nettype none `` nel banco c'è un errore: nei due casi si ferma, ma senza un nome `FNX_GUSCIO`.

Dove non succede: in un sotto-modulo, se il monitor è collegato anche a una porta (`.clk(clk)`), la costruzione si ferma
(`c11`: "Found definition of 'clk' as a CELL").

Non è fra i limiti scritti. La frase di `RISULTATI.md` r. 594 ("il guscio ha un'istanza con ogni nome interno") non è vera
per questi nomi.

### 2. MEDIO: `bind` senza collegamenti, righe in un ordine diverso con un array `[0:N]` o un ciclo `generate` che scende

`_mirror_lines` scrive sempre `[alto:basso]` e un ciclo che sale. `RISULTATI.md` (giro 30) dice "con gli stessi percorsi e
nello stesso ordine". Nel chip `c5b.v`: `leaf ar [0:2] (...)` e `for (i = 2; i >= 0; i = i - 1) begin : dn`.

Comando: `./go.sh c5b od c5b.v t5.sv` (`bind leaf mon m();`, con `%m` in un `initial`).
- Chip: `dn[0] dn[1] dn[2] last ar[2] ar[1] ar[0]`
- Guscio: `dn[2] dn[1] dn[0] last ar[0] ar[1] ar[2]`

I percorsi sono gli stessi, l'ordine delle righe no, senza avvisi.

### 3. BASSO: il limite della copia dell'albero non nomina i cicli con un passo diverso da 1

Con `for (i = 0; i < 6; i = i + 2)` gli indici sono 0, 2, 4: la copia di tutto l'albero si abbandona in silenzio.
`./go.sh c5 od c5.v t5.sv`: il chip stampa 10 righe `mon tb.dut...`, il guscio una sola (`mon tb.dut.fnx_dup_0.m`). Il
limite scritto parla di versioni elaborate diverse o di un nome che la copia non sa scrivere, non di questo caso.

### 4. BASSO: un parametro del chip con un tipo enum perde il tipo

`parameter pp::e_t INIT = pp::B`: nel guscio è `parameter INIT = 2'h1`. `./go.sh c4b pa c4.sv t4b.sv`, `%p` di `dut.INIT`:
chip `INIT B`, guscio `INIT 1`. Nella stessa riga `$typename(dut.STEP)`: chip `logic[7:0]`, guscio `bit[7:0]`.

### 5. BASSO: `$typename` diverso sulle porte di tipo `int`, `byte` e typedef `bit [7:0]`

`./go.sh c8 ty c8.sv t8.sv`: chip `bit[7:0] int byte`, guscio `logic[7:0] logic signed[31:0] logic signed[7:0]`. I valori sono
uguali in tutte le righe. È lo stesso tipo di differenza corretto in questo giro per gli enum.

### 6. BASSO: `genera.py` si ferma su una porta con il nome del suo package

`input mode::mode_t mode`: il chip si costruisce e gira, `genera.py` esce con 1 ("Verilator del confronto non si
costruisce"). `./go.sh c3b en c3b.sv t3.sv`. Lo stesso chip con la porta chiamata `md` passa (`c9`).

### 7. BASSO: due letture gerarchiche fermano il guscio senza un nome `FNX_GUSCIO`

Il contratto chiede quel nome o "Found definition of 'x' as a CELL".
- `dut.S2`, valore di un enum del modulo (`c14a`): chip `S2 2 q 1`; guscio "Can't find definition of 'S2' in dotted
  variable/method: 'dut.S2'".
- `dut.u_m.g[1].z`, segnale in un blocco `generate` (`c14b`, chip `hierarchy.v`): chip `z 0 q 0`; guscio "Can't find
  definition of 'z' in dotted variable/method".

Si ferma, quindi nessun valore sbagliato: manca solo il motivo.

## Le prove in parallelo possono nascondere un guasto?

No, non ho trovato un modo.
- Nomi: nessun nome doppio fra le 99 `coppia` e le 11 `prima`, né fra le cartelle dei gusci; ogni `coppia` ha il suo
  controllo; nessuna variabile `rc_*` scritta sia da un file sia direttamente.
- Simulazione con le funzioni vere (`bash /tmp/rev31/ext/sim.sh`): 8 casi buoni danno esito 0; un caso con il guscio che
  esce con 1 dà esito 1; un caso ucciso con SIGKILL prima di scrivere il suo file dà esito 1, sia con `uguali` sia con
  `stopped`; un `genera.py` che fallisce ferma lo script con uscita 1.
- `rifai_g12.sh`: chiede 8 righe "come atteso: si" e nessun file `failed-*`, quindi un passo che non parte fa fallire la
  corsa. Letto, non provato.
- `serie_header_def`: prima il guscio si costruiva soltanto, ora si costruisce e si lancia. Il controllo chiede ancora il
  nome `FNX_GUSCIO_FERMO` nel log di costruzione, quindi non perde niente.

## Cosa ho provato e va bene

| Caso | Cosa prova | Esito |
| --- | --- | --- |
| `c2a`, `c2b` | `bind` su un segnale mai usato nel chip e su un `localparam` | fermato (CELL) |
| `c4a` | parametri ridati dal banco con lo stesso valore, letti con `%h`, `$bits`, `~`, `{}` | uguale |
| `c7` | monitor con `.*`, porte enum e un'asserzione | uguale, tranne la riga `0 st IDLE` (sotto) |
| `c8`, `c12` | porte per posizione, `int`, `byte`, enum di 1 bit, due istanze, `force`/`release` su un ingresso enum | valori uguali |
| `c9` | enum con base `signed`, base `int`, base di 24 bit con testo, package con un parametro, valori non validi 6 e 7, `.next()`, estensione del segno | uguale |
| `c10` | package riesportato da un altro, tre file, `include` con una macro, `timescale` nel package, classe e covergroup nel banco | uguale |
| `c11` | `bind` in un sotto-modulo con nomi importati, `default_nettype none` | fermato (CELL) |
| `c17` | header con guardia incluso da chip e banco, array associativo con indice enum | uguale |
| `c17b` | parametro cambiato dal banco | fermato (`FNX_GUSCIO_FERMO_parameter_EXTRA...`) |

In `c7` il chip stampa in più `0 st IDLE` da un `always @(st)`: il valore iniziale nell'`initial` del chip dà un cambio al
tempo 0. È dentro il limite già scritto sull'ordine al tempo 0 (revisore esterno del giro 3), quindi non lo conto.

## Conto per grado

| Grado | Quanti |
| --- | --- |
| CRITICO | 0 |
| ALTO | 1 |
| MEDIO | 1 |
| BASSO | 5 |

## Verdetto

**NON PULITO**: un ALTO provato (difetto 1).
