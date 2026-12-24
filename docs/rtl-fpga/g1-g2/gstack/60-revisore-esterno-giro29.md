# G1-G2, giro 29: revisore esterno (istanza di Claude separata, solo file e domanda)

Domanda: il guscio fatto da `lab/rtl-fpga/g1-g2/genera.py` (commit `4a890fbe`, ramo `claude/agenti`), compilato in
Verilator 5.054 al posto del chip con gli stessi file del banco (prima e dopo), le stesse opzioni `+define+`/`-D`/`-U`
e lo stesso comando, stampa le stesse righe del chip, oppure non si costruisce con un nome `FNX_GUSCIO_FERMO`, oppure
`genera.py` si ferma con un messaggio? E `fuzz_env.py` prova davvero quello che dice?

**Esito: NON PULITO**: 1 ALTO, 2 MEDIO, 3 BASSO, 0 CRITICO. Tutti MISURATO, con la prova sotto.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO, Verilator 5.054):** ogni caso è stato fatto girare con `/home/claude/agw/rev29/run_case.sh`
  (`R` nella mia cartella): `genera.py`, poi chip+banco e guscio+banco con le stesse opzioni (`-Wno-fatal -Wno-lint
  -Wno-style --binary --x-initial 0 --x-assign 0`). I chip e i banchi sono in `/home/claude/agw/rev29-est/c/`, i log
  in `/home/claude/agw/rev29-est/r/` (`genera-*.log`, `costr-*.log`, `corsa-*.log`). Le cartelle `obj-*` sono
  cancellate.
- **Verificato:** `fuzz_env.py` del commit, fatto girare da me su semi nuovi (`--seeds 500:529 --variants 4 -j 1`,
  120 casi, cartella `/home/claude/agw/rev29-est/fz/`, riassunto copiato in
  `/home/claude/agw/rev29-est/fz-summary-s500-529.txt`). Risultato: **WRONG 3**, discard 29, genera_stop 18, same 39,
  stop 31. I 3 WRONG sono tutti del seme `s519` e vengono dal difetto R1 qui sotto.
- **Verificato:** la versione di prima (`git archive 4d5ed132`, in `/home/claude/agw/rev29-est/vecchio/`, con
  `run_old.sh`) sul caso di R1, per dire se è una regressione.
- **Verificato leggendo il codice:** da dove viene ogni rilievo (`_define_elements`, `direttive_da_verilog.macro`,
  `controlla_stato.macro`, `_unit_items`, `testo_sv`), scritto in ogni rilievo.
- **NON verificato:** `prova_vecchio.sh` e `rifai_g12.sh` (non rifatti; gira un'altra prova lunga sulla macchina);
  PicoRV32; simulatori diversi da Verilator; ogni forma possibile dentro le classi trovate. I voti sono un mio giudizio,
  messo accanto a quelli dati a casi simili nei giri passati.

## Rilievi

### R1 — ALTO (regressione del giro 28): una macro su più righe che finisce con `\` e una riga vuota si mangia la macro dopo nel guscio

Una macro scritta con un `\` su ogni riga, chiusa da una riga vuota, è una forma comune:

```verilog
// c/bs2.v
`define BS_SUM(a, b) \
  ((a) + (b)) \

`define BS_WIDTH 8
module bs2(input clk, input [`BS_WIDTH-1:0] d, output reg [`BS_WIDTH-1:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= `BS_SUM(d, 8'd3);
endmodule
```

Il banco `c/tb_bs2.sv`, compilato dopo, usa `BS_WIDTH` del chip (`` `ifndef BS_WIDTH `define BS_WIDTH 4 `endif ``).

```
R=$PWD/r run_case.sh bs2 bs2 c/bs2.v c/tb_bs2.sv --cicli-confronto 500
genera bs2: uscita 0
rtl: 0 tb_bs2: width 8 d 40 q 43
gus: 0 guscio bs2: 3 Vcycle tb_bs2: width 4 d 0 q 3
```

Niente `FNX_GUSCIO_FERMO` nella costruzione del guscio. La fine del guscio (`r/gen-bs2/guscio_bs2.sv`) è:

```
`define BS_SUM(a, b) \
  ((a) + (b)) \
`define BS_WIDTH 8
```

La riga vuota è sparita. Così l'ultimo `\` continua la macro sulla riga dopo: `BS_WIDTH` entra nel corpo di `BS_SUM` e
non viene mai definita. Perché: `_define_elements` fa `'\n'.join(c).rstrip()`, che toglie la riga vuota finale
dell'elemento, e `joined()` in `direttive_da_verilog` lascia com'è l'ultima riga, che finisce ancora con `\`.
`controlla_stato` non lo vede perché confronta **insiemi di righe** senza il `\` finale: le righe sono le stesse
(`` `define BS_WIDTH 8 `` c'è in tutti e due, nel guscio come riga del corpo di `BS_SUM`).

- **Regressione:** con `4d5ed132` lo stesso caso dà `gus: 0 ... tb_bs2: width 8 d 40 q 43`, e il guscio tiene la riga
  vuota (`rv/gen-bs2/guscio_bs2.sv`).
- **Variante che non si costruisce:** `c/bs.v` + `c/tb_bs.sv` (il banco usa `` `BS_SUM ``): chip `q 43 expected 43`,
  il guscio non compila con `syntax error, unexpected $finish` e senza nessun nome `FNX_GUSCIO_FERMO`.
- **Lo trova anche `fuzz_env.py`:** seme `s519`, v0/v2/v3 (`fz/s519/`: il chip finisce con `` `define B \ `` e una
  riga di spazi): chip `B= ` e `STEP=8'd3`, guscio ``B= `define STEP 8'd3`` e `no STEP`.

Voto ALTO: il banco dà valori diversi senza avvisi, con una forma di macro comune, e il difetto è nuovo in questo diff.

### R2 — MEDIO: la fermata del giro 28 sulle dichiarazioni fuori dai moduli si salta con una direttiva sulla stessa riga

`_unit_items` toglie tutto il resto della riga dopo ogni `` ` `` (`re.sub(r'`[A-Za-z_][A-Za-z0-9_$]*[^\n]*', ' ', s)`).
Così una dichiarazione scritta dopo una direttiva sulla stessa riga non si vede. Lo stesso caso dell'ALTO del giro 28
(`import` a livello di file e un file del banco prima con la sua `K`) passa senza fermata. `c/ip3.sv`, con una macro
di testa su una riga:

```systemverilog
package ipkg; localparam logic [7:0] K = 8'd1; endpackage
`define CHIP_PREAMBLE `resetall import ipkg::*;
`CHIP_PREAMBLE
module ip(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= d + K;
endmodule
```

`c/prima_ip.sv` (un file del banco compilato prima): `localparam logic [7:0] K = 8'd5;`.

```
run_case.sh ip3 ip c/ip3.sv c/tb_ip.sv --cicli-confronto 500      -> genera ip3: uscita 0; rtl q 41; gus q 41
PRIMA=c/prima_ip.sv NOGEN=1 SUF=p run_case.sh ip3 ip c/ip3.sv c/tb_ip.sv
rtl: 0 tb_ip: q 45
gus: 0 guscio ip: 3 Vcycle tb_ip: q 41
```

Lo stesso con `` `celldefine import ipkg::*; `` scritto nel sorgente (`c/ip.sv`): chip `q 45`, guscio `q 41`. La stessa
macro su più righe (`c/ip2.sv`) invece ferma `genera.py` come deve, perché `verilator -E` tiene gli a capo. Il guscio
ripete la riga solo **dopo** il suo modulo (`` `resetall import ipkg::*; `` alla riga 66 di `r/gen-ip3/guscio_ip.sv`),
quindi non cambia niente per il chip. Voto MEDIO e non ALTO: l'effetto è lo stesso dell'ALTO del giro 28, ma la forma
(una direttiva e una dichiarazione sulla stessa riga) è rara. `RISULTATI.md` dice che `genera.py` "si ferma su ogni cosa
fuori dai moduli ... che non sia una direttiva": con questa forma non è vero.

### R3 — MEDIO: il segnaposto di un package del chip non ha i nomi del package; un banco che lo importa vede un altro `K`

Per ogni package del chip il guscio ha un package con lo stesso nome e il solo nome `FNX_GUSCIO_FERMO_package_...`.
Un banco che importa il package del chip (forma comune: i tipi e le costanti del DUT) trova i nomi nel chip e non nel
guscio. Con un nome uguale in uno scope più esterno, il guscio prende quello **senza errori**. `c/pk.sv`:

```systemverilog
package cfg_pkg; localparam logic [7:0] K = 8'd1; endpackage
module pk(input clk, input [7:0] d, output reg [7:0] q);
  import cfg_pkg::*;
  initial q = 8'h00;
  always @(posedge clk) q <= d + K;
endmodule
```

Il banco `c/tb_pk.sv` ha `localparam logic [7:0] K = 8'd9;` nel suo file (unità di compilazione) e
`import cfg_pkg::*;` dentro `module tb`, e stampa `K`:

```
run_case.sh pk pk c/pk.sv c/tb_pk.sv --cicli-confronto 500
genera pk: uscita 0
rtl: 0 tb_pk: q 41 K 01
gus: 0 guscio pk: 3 Vcycle tb_pk: q 41 K 09
```

Senza un nome esterno (`c/tb_pk2.sv`, che usa `cfg_pkg::K`) il chip dà `q 41 expected 41`. Il guscio invece non
compila con `Can't find definition of scope/variable/func: 'K'` e **senza** un nome `FNX_GUSCIO_FERMO`
(`r/costr-pk-gusb.log`): è una fermata, ma il messaggio non dice la causa. Per i moduli e le interfacce il segnaposto
ferma un uso da fuori con `..._used_outside_the_wrapper`; per i package no. Voto MEDIO: valori diversi senza avvisi,
ma serve un nome ripetuto fuori dal package. Della stessa classe del MEDIO R5 del giro 28 (nomi del chip divisi con il
banco).

### R4 — BASSO: una porta di tipo enum perde il tipo nel guscio (`%p`, `$typename` danno altro)

`c/en2.sv` ha `output en_pkg::st_t q` (un enum di un package). Il banco `c/tb_en2.sv` stampa
`$display("... p %p type %s", ..., dut.q, $typename(dut.q))`:

```
run_case.sh en2 en2 c/en2.sv c/tb_en2.sv --cicli-confronto 500     -> genera en2: uscita 0
rtl: 0 tb_en2: q 2 p STOP type enum en_pkg::st_t
gus: 0 guscio en2: 3 Vcycle tb_en2: q 2 p 2 type logic[1:0]
```

Il guscio dichiara la porta `[1:0]` (`porte_da_verilog` tiene intervallo e segno, non il tipo). `dut.q.name()` invece
non compila (fermata senza nome `FNX`). Voto BASSO: si vede solo stampando la porta del DUT con un nome gerarchico e
`%p` o `$typename`.

### R5 — BASSO: `endmodule : nome` (etichetta di fine, IEEE 1800-2017 §23.2) ferma `genera.py` con un messaggio sbagliato

```
run_case.sh lb lb c/lb.sv c/tb_lb.sv --cicli-confronto 500
genera lb: uscita 1 genera.py: declarations outside the modules (compilation unit, ...), first word ":" ...
```

`_unit_items` prende il `:` dopo `endmodule` come una dichiarazione dell'unità. Basta l'etichetta su un solo modulo
(`c/lb2.sv`, solo `endmodule : lb`, si ferma lo stesso). Senza etichette (`c/lb3.sv`) passa e dà `q 41` come il chip.
Lo stesso vale per `endpackage : nome` e `endinterface : nome` (dal codice, non provati). È nuovo in questo diff (il
controllo `_unit_items` è del giro 28). Voto BASSO perché è una fermata e non valori diversi. Però ferma ogni chip
SystemVerilog con le etichette di fine, e il messaggio dà una causa falsa.

### R6 — BASSO: due fronti del clock nello stesso istante (separati da `#0`): il motore fa due Vcycle, il chip uno

Con `<=`, al secondo fronte nello stesso istante il chip rilegge i valori di prima (gli NBA non sono ancora fatti),
quindi lo stato avanza una volta sola. Il guscio invece chiama `fnxg_ciclo` a ogni fronte e lo stato interno del
motore avanza due volte. `c/ac2.v`: `cnt <= cnt + d; q <= cnt >> 2;`. Il banco `c/tb_ac2.sv` fa
`#5 clk = 1; #0 clk = 0; #0 clk = 1;` al primo fronte:

```
run_case.sh ac2 ac2 c/ac2.v c/tb_ac2.sv --cicli-confronto 500       -> genera ac2: uscita 0
rtl: 0 tb_ac2: q 01 at 45 tb_ac2: q 02 at 85 tb_ac2: end q 02
gus: 0 guscio ac2: 10 Vcycle tb_ac2: q 01 at 35 tb_ac2: q 02 at 75 tb_ac2: end q 02
```

Qui il controllo "uscita scritta da fuori" non scatta, perché `q` al primo fronte non cambia. Quando `q` cambia
(`c/ac.v` + `c/tb_ac.sv`, `q <= q + d`), il guscio si ferma con un `$fatal` che dà la colpa a una "scrittura gerarchica
o force", che non c'è (chip `q 01`). Voto BASSO: un banco che fa due fronti nello stesso istante è raro.

## Già scritto fra i limiti (non contato)

- `c/t0.v` + `c/tb_t0.sv`: con `initial q = 8'h5a` nel chip, un `initial $display` del banco al tempo 0 dà `q 00` e
  poi l'evento `q changed to 5a at 0` con il chip, mentre con il guscio dà `q 5a` e nessun evento. È il limite del giro
  3 (BASSO) scritto in `RISULTATI.md` (ordine degli `initial` al tempo 0).
- I valori X con `--x-assign 1`/`unique` e le X dei registri senza valore iniziale: scritti in `RISULTATI.md`.

## Provati e a posto (MISURATO, file in `/home/claude/agw/rev29-est/c/`)

- `genera.py` si ferma con un messaggio su: ritardo dentro l'assegnamento `q <= #1 d` (`dl.v`) e prima (`#1 q <= d`,
  `dl2.v`), `always @(posedge clk or d)` (`w1.v`), `always @(clk) if (clk)` (`w2.v`), una scrittura con `=` fuori dal
  fronte (`w6.v`), `initial q = d` (`ii.v`), `$readmemh` (`rm/rm.v`), clock fatto nel chip `clk & en` (`gc.v`),
  ingresso di un sotto-modulo scollegato (`uc.v`).
- Stesse righe del chip: il clock come dato (`w3.v`), due `<=` sullo stesso registro (`w4.v`), il clock attraverso un
  `wire` (`w5.v`), anche con un fronte al tempo 0 (`tb_w5b.sv`, `tb_w5c.sv`), un ingresso che cambia insieme al clock
  con un `assign` o un `always @(clk)` del banco, due istanze (`tb_cd.sv`).
- Banco compilato con il solo `--binary` (senza `-Wno-*`, `tb_strict.sv`): il chip e il guscio si costruiscono senza
  avvisi.
- `` `default_nettype tri1 `` in un file prima: Verilator 5.054 non lo accetta (`Unsupported`), né con il chip né con
  il guscio.

## `fuzz_env.py`: prova quello che dice?

Sì per i pezzi che sa scrivere. Ho controllato: il chip e il guscio si costruiscono con gli stessi file, nella stessa
cartella e con le stesse opzioni; vengono tolte solo le righe di Verilator (`-`) e quelle del guscio (`guscio `); un
caso conta "uguale" solo se tutte le righe sono uguali. Sui miei 120 casi ha trovato R1 (3 WRONG, `s519`), che i 400
casi del commit (`risultati/fuzz-env-s100-199.txt`, 0 sbagliati) non avevano preso. Quindi "0 sbagliati" vale solo per
quei semi. Cosa non scrive mai: package e porte con tipo (R3, R4), etichette `endmodule : nome` (R5), una direttiva e una
dichiarazione sulla stessa riga (R2), più fronti nello stesso istante (R6), un modulo del banco con lo stesso nome dopo
il chip (scrive `fz_sub` solo nel file prima). La sua dichiarazione fuori dai moduli (`FZ_UNIT`) non è mai usata: prova
solo che `genera.py` si ferma.

## Conteggio

| Voto | Numero | Rilievi |
| --- | --- | --- |
| CRITICO | 0 | |
| ALTO | 1 | R1 |
| MEDIO | 2 | R2, R3 |
| BASSO | 3 | R4, R5, R6 |

Esito: **NON PULITO** (1 ALTO provato).
