# Revisore esterno, G3 giro 3: PULITO
0 CRITICO, 0 ALTO, 2 MEDIO, 0 BASSO. Il codice sotto revisione non è stato toccato. Casi in `/tmp/rev50/ext/w` (tre stati in `/tmp/rev50/ext/z`).

Comandi, da `/tmp/rev50/ext/w`:
- "RC" = `bash rc.sh` (chiama `run_case.sh` di rev50 con `R=$PWD/r`).
- "GENERA" = `/home/claude/strumenti/venv/bin/python -I /home/claude/rev50/lab/rtl-fpga/g1-g2/genera.py`.

## Cosa ha verificato / cosa NON ha verificato
**Verificato (eseguito), chip e guscio con lo stesso banco, stesse righe** (cambia solo il punto in cui la riga "guscio ...: N Vcycle" di stderr si mescola alle altre):
- `alu`: ALU con flag, `!ac`, `|ac`, `^ac`, `&ac`, shift con segno.
- `shr`: due skid buffer in fila, banco valid/ready, cambi di `up_r` ed `empty` stampati.
- `rf`: memoria di 12 parole letta da due porte, bypass, FIFO di 5 parole, clocking block. Costruito con `--accetta-rapporto`: senza, `genera.py` si ferma per gli indici che possono uscire (H6).
- `dc`: catena chiusa nel banco, `ci = {co[6:0],0}`.
- `clkin`: SPI master con `@(posedge sck)`, `$strobe`, `$monitor`.
- `sram`: byte enable, 32 parole, 150 letture uguali anche al modello del banco.
- `st_pl`: `assign (pull1, strong0)` con contesa e resistenze nel banco.

**Tre stati:**
- `fuzz_tristate.py --seeds 20000:20199`: 128 viste e fermate, 0 sfuggite, 27 fermate senza bisogno, 10 rifiutate da Verilator.
- 16 forme a mano, fra cui forme che il generatore non fa: forza dei driver, `task` con uscita, parametro con `z`, campo di struct, fetta di `localparam`, vettore pilotato a metà, streaming, array di reti.
  - Nessuna forma accettata da `_released` mostra una `z` in Verilator.
  - `highz1` è rifiutato da Verilator stesso.
  - `output tri1` è accettato, ma il mio banco non si costruiva: per quella forma non ho una prova.
- Il generatore non fa queste forme, ma non ho trovato difetti dietro.

**Prova a caso:** `fuzz_comb.py`, semi 9030:9033, 2 varianti: 8 `same`.

**`genera.py --senza-confronto` su 22 chip piccoli** (contatori, arbitro, APB, FSM): 17 passano, 5 si fermano.
- `k3` e `m4`: è il limite 7 già scritto (`~|c` o `!c` insieme a `c == 0`).
- `fs1`, `fs2`, `fs3`: rilievo 1.

**Fermate del convertitore di fase 1, fuori dal diff, non contate:** valore di default su una porta, `input tri1`, `pullup` su un ingresso, cicli `for` in un processo, campi di struct.

**NON verificato:** PicoRV32, `prova_casi.sh`, `prova_cone.py`, `prova_comb_rotto.sh` (non lanciati), 2 FPGA, cocotb e UVM, costo per ciclo, simulatori diversi da Verilator 5.054. Il giro è durato circa 36 minuti, più dei 30 chiesti.

## 1. MEDIO: `genera.py` si ferma sulla FSM più comune, un'uscita che vale 1 nello stato di riposo data da un `always @*` con `case`
Chip `f/fs1.v`:
```verilog
module fs1(input clk, input rst_n, input v, input b, output reg rdy, output reg w);
 reg [1:0] st; reg [1:0] nx;
 always @(posedge clk) if (!rst_n) st<=0; else st<=nx;
 always @* begin nx=st; rdy=0; w=0; case(st) 2'd0: begin rdy=1; if(v) nx=1; end 2'd1: begin w=1; if (b) nx=2; end 2'd2: if (v) nx=0; default: nx=0; endcase end
endmodule
```
Comando: `GENERA --senza-confronto --top fs1 --verilog f/fs1.v -o f/g_fs1`, exit 1:
```
computed outputs at time 0, chip / wrapper: constant rdy 1 changes 0 / constant rdy 1 changes 1; declared ...; initial ...; ... with --no-timing (form not proven)
```
Si fermano allo stesso modo `fs2` (tre uscite), `fs3` (con `hs = rdy & v`) e `axl.sv`, uno slave AXI-lite (`awready 1 changes 0 / changes 1`; questo senza `--senza-confronto`). Passano `fs4` (`assign rdy = st==0`) e `fs5` (un `case` con la sola `rdy`).

Il valore è uguale, cambia solo quante volte scatta `always @(rdy)` al tempo 0. **Il chip da solo non ha un riferimento** (`tb_fs1.sv`, solo il chip):
```
di serie         rdy 1 changes 0
-fno-gate        rdy 1 changes 0
-fno-dfg         rdy 1 changes 1
--public-flat-rw rdy 1 changes 1
```
Quindi il guscio (1 cambio) fa come il chip con `-fno-dfg`: è l'eccezione che `PIANO-g3.md`, "Contratto", accetta già. La fermata è inutile. Non è il limite 7: qui la logica è scritta in un modo solo.

**Causa:** `lab/rtl-fpga/g1-g2/genera.py`, `comb_at_zero` (da 1045): `if got == list(want)` vuole il conto di ogni singola opzione. Per `fs1` prova 4 testi (visto stampandoli): copia di `st` nella dichiarazione o nell'`initial`, ognuna senza e con `~|x`. Nessuno toglie il cambio in più, e `kept` corregge solo il verso opposto.

**Correzione più piccola (non provata):** misurare il chip anche con `-fno-dfg`. Se il valore è uguale e il conto del guscio è quello che il chip dà con una delle opzioni, fare il guscio, scrivere l'uscita nel resoconto e nel limite 3. Aggiungere `fs1` ai casi fissi. `fuzz_comb.py` non ha `case` fra le sue espressioni: conviene aggiungere una FSM di questa forma.

## 2. MEDIO: `force` al tempo 0 su un'uscita costante, tolto prima del primo fronte: valore sbagliato in silenzio
È il controllo nuovo del giro 2. Chip `fc.v`:
```verilog
module fc(input clk, input [3:0] in, output [3:0] mask, output [3:0] y);
  reg [3:0] q = 0; assign mask = 4'h7; assign y = in & mask ^ q; always @(posedge clk) q <= q + 1;
endmodule
```
Banco `tb_fc.sv`: `initial begin force dut.mask = 4'hc; #3 $display(...); release dut.mask; ...`, primo fronte a 9.
Comando: `RC fc fc fc.v tb_fc.sv` (genera: exit 0)
```
chip:    3 yc mc     guscio:  3 y7 mc      <- nessun messaggio, exit 0
         4 y7 m7              4 y7 m7
```
Le altre righe sono uguali. Il chip dà `3 yc mc` anche con `-fno-dfg`, `--public-flat-rw` e `-fno-gate`. Forma rara: se il `force` dura fino al fronte, resta il controllo al fronte.

**Causa:** `genera.py` 1994, `always @(n) if ($realtime > 0 && n !== K) $fatal`. Il `force` scatta al tempo 0, dove la condizione è falsa, e dopo l'uscita non cambia più fino al `release`. Il limite 4 di `RISULTATI-g3.md` dice che su un'uscita costante il guscio si ferma: qui non è vero.

**Correzione più piccola, provata a mano sul guscio di `fc`:** togliere `$realtime > 0 &&` da quella riga. Con il `force` il guscio si ferma a 0 con il suo messaggio; senza `force` dà le righe giuste. Tutte e due le cose di serie e con `--public-flat-rw`. **Non provato** sulle costanti dietro un `always_comb` o un registro (`g3_constant_behind*`), che al tempo 0 passano da 0: se lì si ferma senza motivo, tenere la condizione solo per le uscite in `behind`, o scrivere il caso nel limite 4.
