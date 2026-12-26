# Revisione esterna 2: guscio con reset asincrono e più orologi (commit ef9a3523)

**Esito: NON PULITO** — 1 CRITICO, 0 ALTI, 2 MEDI.

Tutto è in `/tmp/rev-ext-2`. Ogni prova si rifà con `bash /tmp/rev-ext-2/r.sh tNN.py` (risultato in `tNN.out`): fa il guscio, costruisce lo stesso banco con chip e guscio, confronta le porte a ogni istante e le righe `$display`.

## 1. CRITICO — il reset asincrono di una memoria sparisce in silenzio: il guscio dà valori sbagliati

**Chip** (`w/cfg1/chip.v`): quattro registri di configurazione dietro un indirizzo di bus, azzerati dal reset. Forma comune.
```verilog
module c(input clk,input rst_n,input we,input [31:0] addr,input [7:0] wd,output [7:0] rd,output reg [7:0] n);
  reg [7:0] cfg [0:3];
  wire hit = addr[31:4] == 28'h4000_000;
  always @(posedge clk or negedge rst_n)
    if (!rst_n) begin cfg[0] <= 0; cfg[1] <= 0; cfg[2] <= 0; cfg[3] <= 0; end
    else if (we && hit) cfg[addr[3:2]] <= wd;
  always @(posedge clk or negedge rst_n) if (!rst_n) n <= 0; else n <= n + 1;
  assign rd = cfg[addr[3:2]];
endmodule
```
**Guscio:** `genera.py --top c --verilog chip.v --clock clk=2 -o g`, opzioni normali, **confronto a caso acceso** (8.000 tick per corsa). Esce con 0. Il resoconto dice "niente che vada diverso" e "1 registri e 1 memorie a ogni tick, bit confrontati 100%".

**Banco** (`t14.py`): `rst_n` a 1 a 22 ns, una scrittura di 5a con `<=`, poi un secondo reset lontano dai fronti.

| Momento | Chip | Guscio |
|---|---|---|
| in reset | `rd = 00` | `rd = 5a` |
| dopo il reset | `rd = 00` | `rd = 5a` |

```
DIFF cfg1/a: at 68: chip 1 0 0 40000004 5a 00 00, wrapper 1 0 0 40000004 5a 5a 00   rc=0,0
```
Nessuna fermata, il banco arriva in fondo e il valore resta sbagliato.

**Altre forme provate, stesso errore, confronto acceso:**
- `cfg <= '{default: 8'h0}` (`cfg2`, `t14.py`);
- reset attivo alto (`cfgh`, `t15.py`): dopo il reset chip 00, guscio 5a;
- con `--backdoor`, e **già al primo fronte** (`cfgw`, `t15.py`): con `we = 1` durante il reset iniziale il chip non scrive (00), il guscio scrive (77).

**Causa, letta nei file prodotti:**
- circt-verilog traduce l'array in `seq.firmem` e butta via il reset: `seq.firmem.write_port ... enable %2`, dove `%2` è solo `we && hit`.
- In `w/cfg1/g/c.fnx2` la riga è `memw %4 %20 %23 %3 clk`: nessun `areset`, e la scrittura non è bloccata durante il reset.
- `multi_clock.py` controlla solo i registri con `areset`, quindi non vede niente. `genera.py` elenca "asynchronous resets: 1 registers" e non dice che la memoria ha perso il suo.
- Il confronto a caso se ne accorge solo se la memoria viene scritta. Qui serve un indirizzo a 28 bit, che a caso non esce mai.

**Controprova:** lo stesso chip con scrittura facile (`we` da solo, `rfc` in `t13.py`) viene fermato: "uscita rd diverso: motore 0xdb, chip 0x3". Quindi la protezione dipende dalla fortuna.

**È nuovo per il guscio:** prima ogni blocco con due fronti si fermava; `--clock` toglie quella fermata.

**Non è dichiarato:** manca in "Limiti" di `PIANO.md` e nel contratto FNX-IR v2 §4. Un altro piano (`traduttore-radice/PIANO-v1-due-lettori.md`, righe 131, 307 e 424) lo conosce già come errore del convertitore "sbagliata in silenzio".

**Rimedio possibile (non provato):** fermarsi quando, nell'albero di Verilator, un blocco con più di un fronte scrive un array unpacked che nel FNX-IR è una `mem`.

## 2. MEDIO — con un orologio solo si ferma anche un ingresso che nessun registro legge: il limite scritto è falso

`PIANO.md`, "Limiti": un ingresso cambiato con `=` sul fronte ferma il banco "solo se un registro o una memoria di quel fronte lo legge". Con un orologio e un solo fronte usato non è vero: `body()` in `multi_clock.py` mette la maschera a -1 (`not m.calendar`), cioè "letto da tutti".

- **Chip** (`f_as`, `t8.py`): `always @(posedge clk or negedge rst_n) if(!rst_n) q<=0; else q<=q+d; assign y = sel[0] ? ~q : q;`
- **Banco:** `always @(posedge clk) sel = sel+1;` e `d` con `<=`.
- **Risultato, confronto acceso:** `stop f_as/sel_eq ... STOP@5 guscio c: the input sel changes with `=` at the same instant as an edge of a clock: the blocks of the chip would read some the old and some the new value`.

Nessun blocco del chip legge `sel`, quindi anche il messaggio è falso. Lo stesso chip con reset sincrono e senza `--clock` va fino in fondo, uguale al chip (`f_sy/sel_eq`). Con `--clock clk=2` si ferma (`f_sy2/sel_eq`).

## 3. MEDIO — `clk = 1` e un ingresso diverso da 0 nello stesso `initial` si fermano al tempo 0

`PIANO.md` dice che al tempo 0 si ferma un banco che cambia orologio e ingresso "in due `initial` diversi". Si ferma anche con **un solo** `initial`, che è una forma comune:
```verilog
initial begin clk=1; rst_n=0; d=8'h55; sel=1; #12 rst_n=1; #280 $finish; end
always #5 clk=~clk;
```
Risultato, stesso chip del punto 2, confronto acceso: `stop f_as/init ... STOP@0 guscio c: the input d changes with `=` at the same instant as an edge of a clock`.

- Con `d=0; sel=0` passa (`init_nd`).
- Il guscio a un orologio senza `--clock` passa con tutti e due i banchi, uguale al chip (`f_sy/init`).

## Cosa ho provato senza trovare errori

- **Banchi SystemVerilog:** `<=`, `=` lontano dal fronte, `assign`, clocking block (`#1step`/`#1`, `#0`/`#0`, `negedge`), interface con classe e virtual interface, `fork`, `#0`, `$strobe`, `wait`, `force`/`release` sugli ingressi, orologio che parte tardi, un orologio solo fatto con `<=`, reset dato e tolto con `<=` sul fronte, reset sincronizzato nel banco, ingressi che rispondono alle uscite, due gusci collegati fra loro, porte per posizione e porte non collegate.
- **Chip:** reset alto e basso, i due versi della stessa porta, reset usato come dato, due o tre orologi, `negedge`, fronti uguali, orologio diviso con `=`, `#0` o `assign`, porte da 131 bit e da 1 bit, costanti, memorie senza reset, parametri, FIFO asincrona con periodi 10 e 14.
- **Banco C++** con due orologi, con e senza tempo: 24 corse uguali fino in fondo; altre 8 si fermano per un reset attivo alto già a 1 al primo `eval`, come dice il contratto.
- **Accesso per nome** a registri di due domini, prima, durante e dopo i reset: 250 letture uguali.
- **Opzioni del banco:** `--threads 2`, `--public-flat-rw`, `--trace --assert`, `-O0`, `-O3 --x-assign unique`, `-fno-split -fno-reorder`.
- **`-D`:** 8 casi. Con macro diverse che cambiano il chip il banco non si costruisce, negli altri i valori sono uguali.
- **Chip a un orologio:** guscio e resoconto identici byte per byte al generatore di 1a7bc3d3 su 2 chip, con e senza `--backdoor`. Un terzo chip viene rifiutato da tutti e due con lo stesso messaggio.
- **Lettura veloce in `confronto_casuale.py`:** letta, non ho trovato un errore che nasconde e che la vecchia avrebbe visto. Non ho fatto una prova apposta.
- **`fuzz_multi.py`:** semi 770100-770103 a posto; i semi 770104-770112 non sono finiti nel tempo dato.
- **Fermati dal convertitore con un messaggio:** reset o orologio negati con un filo, due reset sullo stesso registro, registri con e senza reset nello stesso blocco, uscite scritte con `=` nel blocco del reset, `for` nel reset, la mia cella EICG. Quindi non provati nel guscio.

## NON PULITO
Il punto 1 dà un valore sbagliato in silenzio, con le opzioni normali e il confronto acceso.
