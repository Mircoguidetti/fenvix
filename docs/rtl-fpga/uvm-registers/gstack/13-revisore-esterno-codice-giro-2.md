## Cosa ha verificato / cosa NON ha verificato

Revisore esterno, commit `c44ae512`, 25/12/2026. Non ho letto gli altri rapporti in `gstack/`. Chip, banchi e risultati sono in `/tmp/rev-ext-c2` (cartella temporanea: i testi che servono sono copiati qui sotto).

**Verificato (con prove eseguite):**
- letto per intero o quasi: `deposit_check.py`, `uvm_hdl_fnx.cpp`, `guscio_comune.cpp`, `list_binds.py`; le parti `--backdoor` di `genera.py`; il ciclo di prova di `deposit_check.cpp`; `fewest_kept` di `programma.py`;
- 8 chip scritti da me passati da `genera.py --backdoor` fino al guscio: `dup`, `dup2`, `prt`, `nar`, `mem2`, `shad`, `shab`, `genb`; altri circa 15 rifiutati dal convertitore con un messaggio (task che scrivono registri, `=` e `<=` sulla stessa variabile, struct, divisione, `unique case` in `always_comb`, scritture parziali);
- `random_backdoor.py`, 2.000 cicli: `mem2` (memorie `[0:11]`, `[3:0]`, `[1:4]`, scritture a mezza parola, uscita che legge una memoria) 1.239 scritture e `nar` (`enum`, `[0:7]`, `[8:1]`, `++`, `+=`, `{a,b} =`) 1.987 scritture: uguali al chip;
- due registri uguali non vengono uniti dal convertitore (`dup`, `dup2`: letto il `.fnx`);
- porte con segno e con intervalli `[0:7]` e `[8:1]` lette da un `bind`, con scritture di pezzi: stesse 29 righe su chip e guscio (`prt`);
- `list_binds.py` su circa 15 forme di `bind`: parametri, interfacce, `$root`, funzioni, `$bits`, `bind` dentro un modulo, file `include`, `checker`, più istanze nella stessa istruzione.

**NON verificato:** Rocket piccolo e PicoRV32 (non rifatti); `--F 2` e la regola (a) sulle memorie; il banco UVM intero (ho usato `mini_uvm.sv`, con il codice C vero di UVM per il chip); più istanze dello stesso chip; `unique case` in un `always_ff`: ho letto solo il `.fnx`, che è giusto; le prove del repo (`prova_*.py`, `rifai_uvm.sh`) non le ho rilanciate. I chip `dup` e `dup2` non hanno avuto il confronto a caso.

## Rilievi

### 1. ALTO — regola (b): blocca il registro sbagliato e lascia scrivere quello vero, valore sbagliato senza messaggio
**Dove:** `lab/rtl-fpga/g1-g2/deposit_check.py`, `_tree.walk` righe 84-93, usato da `kept_cases` riga 117.

**Perché:** il percorso di una variabile contiene solo le istanze e i blocchi `generate`. Una variabile dichiarata dentro un blocco con nome (`begin : pick`) riceve il nome senza il blocco. Se il modulo ha un registro con lo stesso nome, il programma crede che la scelta del `case` sia quel registro. Il piano dice «il registro si trova dal punto esatto nell'albero, non dal solo nome»: qui non succede.

**Controesempio** (`/tmp/rev-ext-c2/chips/shad.sv`, banco `tb_shad.sv`):
```verilog
module shad(input clk, input rst, input [31:0] key, input [7:0] d, output reg [7:0] q, output reg [1:0] z);
  reg [1:0] sel, ph; reg [7:0] v;
  always @* begin : pick
    reg [1:0] sel;
    sel = ph;
    (* full_case *) case (sel) 2'd0: v = d; 2'd1: v = ~d; 2'd2: v = 8'h55; endcase
  end
  always @(posedge clk) if (rst) begin sel <= 0; ph <= 0; q <= 0; z <= 0; end
  else begin sel <= d[1:0]; z <= sel; ph <= ph == 2 ? 2'd0 : ph + 2'd1; q <= key == 32'hC0DE1234 ? v : 8'd0; end
endmodule
```
Resoconto di `genera.py`: `only to read: sel (a full_case that the converter needs depends on it ...)`. `sel` del modulo non c'entra niente; `ph`, che decide davvero, resta scrivibile. La prova a caso non se ne accorge, perché la differenza è dietro una chiave di 32 bit.

Stesso banco, `uvm_hdl_deposit("tb.dut.ph", 3)` al tempo 80:

| | la scrittura dà | `q` a 91 | errori |
| --- | --- | --- | --- |
| chip in Verilator | 1 | **11** | 0 |
| guscio | 1 | **55** | 0 |

Per lo standard è giusto il chip: nessun ramo vale, `v` resta com'era.

### 2. ALTO — un registro scritto con `<=` letto già nuovo al fronte, senza messaggio
**Dove:** `lab/rtl-fpga/g1-g2/deposit_check.py`, `blocking` righe 136-137, con lo stesso `_tree.walk`; effetto in `guscio_comune.cpp`, `if (moment == 2 && !d.blocking)`.

**Perché:** stessa causa. Una variabile locale di un blocco con nome, scritta con `=`, fa segnare come «scritto con `=`» il registro del modulo che ha lo stesso nome.

**Controesempio** (`/tmp/rev-ext-c2/chips/shab.sv`, banco `tb_shab.sv`):
```verilog
module shab(input clk, input rst, input [7:0] d, output reg [7:0] q, output reg [7:0] y);
  reg [7:0] acc;
  always @(posedge clk) begin : work
    reg [7:0] acc;
    acc = d ^ 8'h0f; if (d[0]) acc = acc + 8'd3;
    if (rst) y <= 0; else y <= acc;
  end
  always @(posedge clk) if (rst) begin acc <= 0; q <= 0; end else begin acc <= acc + d; q <= acc; end
endmodule
```
Lettura di `tb.dut.acc` da un `initial`, dopo `@(posedge clk) #0 #0`:

| tempo | prima del fronte | chip, al fronte | guscio, al fronte |
| --- | --- | --- | --- |
| 35 | 11 | **11** | **22** |
| 45 | 22 | **22** | **33** |
| 55 | 33 | **33** | **44** |

`errors 0` in tutti e due. Un monitor UVM che legge al fronte vede ogni valore un ciclo prima.

Rilievi 1 e 2 hanno una causa sola: la stessa correzione (una variabile di un blocco, di una funzione o di un task non deve avere il percorso di un registro del modulo) li può chiudere tutti e due.

### 3. MEDIO — registro con nome «escaped» scritto con `=`: al fronte si legge il valore vecchio, senza messaggio
**Dove:** `deposit_check.py`, `blocking` (nome dell'albero) confrontato con il nome di VPI in `_table` (`int(n in now)`).

**Perché:** l'albero di Verilator scrive `esc__02ex`, VPI scrive `\esc.x `. I due nomi non sono mai uguali, quindi il registro non viene segnato.

**Controesempio** (`/tmp/rev-ext-c2/chips/genb.sv`, banco `tb_genb.sv`): `reg [7:0] \esc.x = 0;` e `always @(posedge clk) begin \esc.x = \esc.x + d; pl <= \esc.x ; if (rst) \esc.x = 0; end`. Lettura di `tb.dut.\esc.x ` al fronte: valore prima 99, chip **aa**, guscio **99**, nessun messaggio. I registri `g[0].t` e `g[1].l.t` dello stesso chip, scritti con `=`, sono giusti. MEDIO e non ALTO perché servono insieme un nome escaped, `=` e una lettura proprio al fronte.

### 4. MEDIO — due istanze in un solo `bind`, tutte e due sulle porte: tolte tutte e due, con un motivo falso
**Dove:** `lab/rtl-fpga/g1-g2/list_binds.py`, `constants_read` riga 156: toglie dalle parole solo il nome della propria istanza, non quello dell'altra.

**Controesempio** (`/tmp/rev-ext-c2/lb2/tb3.sv`): `bind prt lk four(.clk(clk), .x(q)), five(.clk(clk), .x(cs));` con `clk`, `q` e `cs` porte del chip. Uscita:
```
REMOVED ... bind prt lk four: it names five, which is not a port of prt
REMOVED ... bind prt lk five: it names four, which is not a port of prt
```
e uscita 0. Il banco originale si costruisce anche con il guscio e dà la stessa riga del chip (`65 a2 tb.dut.four.a2`); con la copia di `list_binds.py` quell'errore non esce più. L'incarico chiede che le asserzioni sulle porte diano lo stesso esito. Non è in silenzio, perché sono nell'elenco: per questo MEDIO.

### 5. BASSO — registri dentro un array di istanze non raggiungibili, e il limite non è nel piano
**Dove:** `deposit_check.py`, `_table` (`hidden` cerca solo la forma `_N.`, mentre qui il convertitore scrive `arr_1/t`).

**Prova** (`genb.sv`): `lb arr [1:0] (...)`. Sul chip `tb.dut.arr[1].t` si legge (77, poi 88); sul guscio il nome non c'è. I registri sono nel resoconto (`without a name in the chip: arr_0/o, arr_0/t, arr_1/o, arr_1/t`), ma un nome ce l'hanno. Un messaggio c'è, il valore non è mai sbagliato; `PIANO.md` scrive questo limite solo per i nomi rifatti da `firtool`.

## Conto

CRITICI 0, ALTI 2, MEDI 2, BASSI 1.

**NON PULITO**
