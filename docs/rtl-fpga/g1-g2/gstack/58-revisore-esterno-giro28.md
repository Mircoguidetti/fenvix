# G1-G2, giro 28: revisore esterno (istanza di Claude separata, solo file e domanda)

Domanda: il guscio fatto da `lab/rtl-fpga/g1-g2/genera.py`, compilato in Verilator 5.054 al posto del chip in un banco
(anche con `+define+`, `-I`, file compilati prima o dopo il chip), dà sempre le uscite del chip, oppure si ferma? E
quello che `RISULTATI.md` dice di questo è vero?

Codice letto al commit `03241b12` (ramo `claude/agenti`; le modifiche del giro 27 sono `9ff1648a..4d5ed132`).

**Esito: NON PULITO** — 1 ALTO, 4 MEDIO, 2 BASSO, 0 CRITICO (tutti MISURATO, prova sotto).

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO, Verilator 5.054 `rev v5.054`):** 7 casi nuovi in cui chip e guscio danno valori diversi
  mentre `genera.py` esce con 0 e il guscio compila senza nessun `FNX_GUSCIO_FERMO_...`. Ogni caso è stato fatto girare
  con lo script `corri2.sh` (copiato in `/home/claude/agw/rev-g28-est/corri.sh`, con `R` cambiato e `-j 2`): `genera.py`,
  poi chip+banco e guscio+banco con le stesse opzioni (`-Wno-fatal -Wno-lint -Wno-style --binary --x-initial 0
  --x-assign 0`). I file dei casi sono in `/home/claude/agw/rev-g28-est/c/`, fuori dal repository (il testo è anche
  qui sotto). Ho anche provato 9 forme che **si fermano come devono** (sotto, "Provati e a posto").
- **Verificato leggendo il codice:** da dove viene ogni rilievo (`_last_dump`, `PEZZO_TEMPO`, `_override_checks`
  con `- nomi`, `_measured_macros`), riportato in ogni rilievo.
- **NON verificato:** il limite già scritto in `RISULTATI.md` sugli header scelti da un `-I` diverso del banco (r.
  503-518): non l'ho contato come rilievo perché è scritto; non ho rifatto `prova_vecchio.sh` né `rifai_g12.sh`; non
  ho provato altri simulatori; non ho cercato tutte le forme possibili dentro le categorie trovate (per esempio altri
  tipi di dichiarazione nell'unità di compilazione oltre a `localparam`); i voti sono un mio giudizio, messo accanto a
  quelli dati a casi simili nei giri passati.

## Rilievi

### R1 — ALTO: le dichiarazioni dell'unità di compilazione (fuori dai moduli) non sono nel guscio

`genera.py` ripete nel guscio solo direttive, `timeunit`/`timeprecision` e `define` del chip (`direttive_da_verilog`).
Un `import pkg::*;` o un `localparam` scritto nel file del chip fuori dal modulo sta nell'unità di compilazione, che in
Verilator è una sola per tutti i file. Così un nome dichiarato in un file del banco cambia il chip, e non il guscio.
Nessuna sonda lo misura.

(a) Un file del banco compilato **prima**: chip `c/ip.sv`, con il package del chip importato a livello di file:

```systemverilog
package ipkg; localparam logic [7:0] K = 8'd1; endpackage
import ipkg::*;
module ip(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= d + K;
endmodule
```

`c/prima_ip.sv` (file del banco prima): `localparam logic [7:0] K = 8'd5;`. Banco `c/tb_ip.sv` (d = 8'h40, 3 fronti).

```
./corri.sh ip ip c/ip.sv c/tb_ip.sv --cicli-confronto 500       -> genera ip: uscita 0; rtl q 41; gus q 41
PRIMA=c/prima_ip.sv SUF=p NOGEN=1 ./corri.sh ip ip c/ip.sv c/tb_ip.sv
rtl: 0 tb_ip: q 45
gus: 0 guscio ip: 3 Vcycle tb_ip: q 41
```

Chip `q 45`, guscio `q 41` (MISURATO). La compilazione del chip non dà nessun avviso (`grep -i warn` vuoto). La
dichiarazione esplicita di `K` nell'unità vince sull'`import ipkg::*`, quindi il chip prende il `K` del banco. Con
l'`import` dentro il modulo il chip dà `q 41` (MISURATO, `c/ip2.sv`), quindi conta solo l'`import` a livello di file,
che è una forma comune.

(b) Lo stesso nell'altro verso, con il banco **dopo**: `c/un.sv` ha `localparam int TB_N = 5;` fuori dal modulo, e
`c/tb_un.sv` importa un suo package con `TB_N = 20` e fa `repeat (TB_N)`:

```
./corri.sh un un c/un.sv c/tb_un.sv --cicli-confronto 500
genera un: uscita 0
rtl: 0 tb_un: 5 cycles, q 05
gus: 0 guscio un: 20 Vcycle tb_un: 20 cycles, q 14
```

Voto ALTO: (a) cambia le uscite del chip stesso con un file del banco prima, senza avvisi e senza fermata. È lo stesso
effetto dell'ALTO del giro 27 ("guardia di un altro header", chip `q 42`, guscio `q 41`). `RISULTATI.md` non nomina
l'unità di compilazione fra i limiti (`grep -n 'unit\b\|unità di compilazione'` trova solo `timeunit`).

### R2 — MEDIO: nome provato fatto da una macro con argomenti (`` `ifdef `USE(FAST) `` dentro un `define`)

`c/fn.v`:

```verilog
`define USE(x) USE_``x
`define OPZ `ifdef `USE(FAST) 8'd2 `else 8'd1 `endif
module fn(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= d + `OPZ;
endmodule
```

```
./corri.sh fn fn c/fn.v c/tb_fn.sv --cicli-confronto 500       -> genera fn: uscita 0; rtl q 41; gus q 41
VLX="+define+USE_FAST" SUF=d NOGEN=1 ./corri.sh fn fn c/fn.v c/tb_fn.sv
rtl: 0 tb_fn: q 42
gus: 0 guscio fn: 3 Vcycle tb_fn: q 41
```

Chip `q 42`, guscio `q 41` (MISURATO). Perché: `USE_FAST` non è scritto in nessun file. La sonda di `_measured_macros`
chiama `` `USE(FNX_ARG0) `` (esce `USE_FNX_ARG0`), e `` `OPZ `` dà solo `8'd1`, quindi `USE_FAST` non entra mai fra i
nomi provati. La regex di `macro_controllate` salta `` `ifdef ` `` dentro un corpo. `RISULTATI.md` r. 373-375 dice che
"anche un nome fatto incollando" è preso: vale solo se il nome esce dalla sonda, non quando l'incollatura avviene dentro
l'`ifdef`. Nota: nella prima prova il nome stava in un mio commento e veniva preso, perché i commenti entrano fra i
nomi; senza il commento passa. È la stessa classe dei MEDI dei giri 26-27.

### R3 — MEDIO: `_last_dump` taglia l'elenco di `--dump-defines` nel posto sbagliato

`_last_dump` fa cominciare un nuovo elenco dove un nome `` `define X `` a inizio riga viene, in ordine, prima di
quello di sopra. Ma una macro su più righe il cui corpo ha un `` `define `` a capo stampa quella riga a inizio riga
(MISURATO: `verilator -E -P --dump-defines` stampa `` `define ENABLE(CFG) \ `` e poi `` `define CFG 1 ``). `CFG` viene
prima di `ENABLE` e quindi fa da taglio: le macro prima del taglio (`BUS_N`, `ENABLE`) si perdono. `c/ld5.v`:

```verilog
`define BUS_N 5
`define ENABLE(CFG) \
`define CFG 1
module ld(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= q + d;
endmodule
```

Banco `c/tb_ld3.sv`: `` `ifndef BUS_N `define BUS_N 20 `endif ``, `repeat (`BUS_N)`.

```
./corri.sh ld5 ld c/ld5.v c/tb_ld3.sv --cicli-confronto 500
genera ld5: uscita 0
rtl: 0 tb_ld3: 5 cycles, q 05
gus: 0 guscio ld: 20 Vcycle tb_ld3: 20 cycles, q 14
```

Le righe dopo il modulo del guscio sono solo `` `define CFG 1 `` (MISURATO: `direttive_da_verilog` dà
`['`define CFG 1']`). Il guscio quindi perde `BUS_N` ed `ENABLE`, e definisce un `CFG` che il chip non ha.
`controlla_stato` non se ne accorge, perché taglia allo stesso modo l'elenco del chip e quello del guscio. Il taglio
serve solo se la macro con il `define` a capo viene, in ordine, prima di `FNX_SONDA_PRIMA`; se no la sonda "con un file
prima" ferma `genera.py` (MISURATO con `c/ld4.v`). MEDIO come il rilievo del giro 27 che ha fatto nascere `_last_dump`
(`undef` in fondo al secondo file, 20 contro 5 cicli).

### R4 — MEDIO: una macro di Verilator tolta dal banco (`--no-timing`, `-U`) non si misura; la frase su `--no-timing` non è sempre vera

`_measured_macros` prova a **definire** ogni nome prima del chip, e a non definirlo partendo da "tutti definiti". Una
macro che Verilator definisce da solo resta definita in tutte e due le prove, quindi la sua assenza non si misura mai.
La fermata c'è solo se la regex di `macro_controllate` vede l'`ifdef` scritto in chiaro. `c/vt.v`:

```verilog
`define SEL VERILATOR_TIMING
`define PASSO `ifdef `SEL 8'd1 `else 8'd2 `endif
module vt(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= d + `PASSO;
endmodule
```

Banco `c/tb_vt.sv` senza ritardi (`initial clk = 1;`, `final $display`), così si costruisce anche con `--no-timing`:

```
./corri.sh vt vt c/vt.v c/tb_vt.sv --cicli-confronto 500        -> genera vt: uscita 0; rtl q 41; gus q 41
VLX="--no-timing" SUF=n NOGEN=1 ./corri.sh vt vt c/vt.v c/tb_vt.sv
rtl: 0 tb_vt: q 42
gus: 0 guscio vt: 1 Vcycle tb_vt: q 41
```

Chip `q 42`, guscio `q 41` (MISURATO). `RISULTATI.md` r. 455-456 ("un banco con `--no-timing` ferma il guscio con il
nome della macro") e il commento di `genera.py` r. 83 lo dicono senza eccezioni: vale solo per l'`ifdef` scritto in
chiaro. Lo stesso con `-UVERILATOR` (`c/vb.v`, `` `define SEL VERILATOR ``): chip `q 42`, guscio `q 41` (MISURATO).
MEDIO: `--no-timing` è un'opzione normale per un banco in C++, e la frase in `RISULTATI.md` è falsa per questa forma.

### R5 — MEDIO: un modulo del banco con lo stesso nome di un sotto-modulo del chip

Il guscio non ha i sotto-moduli del chip. Con due moduli con lo stesso nome, Verilator 5.054 tiene il primo che legge
(avviso `MODDUP`, che con `-Wno-fatal`, come in `corri2.sh`, non ferma). `c/md.v` ha `module inc8` (`y = a + 1`), usato
dal modulo `md`. `c/prima_md.sv` è un file del banco prima, con un suo `inc8` (`y = a + 16`):

```
./corri.sh md md c/md.v c/tb_md.sv --cicli-confronto 500     -> genera md: uscita 0
PRIMA=c/prima_md.sv SUF=p NOGEN=1 ./corri.sh md md c/md.v c/tb_md2.sv
rtl: 0 tb_md2: q 50
gus: 0 guscio md: 3 Vcycle tb_md2: q 41
```

Chip `q 50`, guscio `q 41` (MISURATO): le uscite del chip stesso cambiano. Nell'altro verso (`c/tb_md.sv`, il banco
dopo con il suo `inc8` e una sua istanza) l'istanza del banco usa l'`inc8` del chip: chip `y 42`, guscio `y 51`
(MISURATO). La costruzione del chip dà l'avviso `MODDUP`, quella del guscio nessuno, e `genera.py` non lo dice.
MEDIO e non ALTO perché Verilator avvisa (solo con il chip).

### R6 — BASSO: `` `unconnected_drive `` (o un'altra direttiva) sulla riga di `endmodule` non si ripete

`PEZZO_TEMPO` prende le direttive solo a inizio riga (`(?P<dir>^[ \t]*`...)`). `verilator -E` tiene
`` endmodule `unconnected_drive pull1 `` su una riga sola (MISURATO), quindi la direttiva non va nel guscio. Le sonde
misurano solo il tempo e le macro. `c/ud.v` finisce con `` endmodule `unconnected_drive pull1 ``. Il banco
`c/tb_ud.sv` (dopo) ha un suo modulo con un ingresso di 1 bit scollegato:

```
./corri.sh ud ud c/ud.v c/tb_ud.sv --cicli-confronto 500    -> genera ud: uscita 0
rtl: 0 tb_ud: y 01 q 03
gus: 0 guscio ud: 3 Vcycle tb_ud: y 00 q 00
```

BASSO come il caso simile del giro 15 (ingresso scollegato tirato a 1 nel chip, a 0 nel guscio). Scrivere la direttiva
sulla riga di `endmodule` è raro.

### R7 — BASSO: macro di Verilator provata con `ifdef` e usata come valore: un `+define+` con un altro valore non ferma

`direttive_da_verilog` passa a `_override_checks` solo i nomi `- nomi`. Una macro di Verilator che il chip prova con
`ifdef` sta in `nomi`, e la sua fermata è solo `` `ifndef SV_COV_OK ``, che un `+define+` con un altro valore non fa
scattare. `c/cv2.v`: `` `ifdef SV_COV_OK q <= d + `SV_COV_OK; `else q <= d; `endif ``.

```
./corri.sh cv2 cv c/cv2.v .../banco/tb_verilator_macro.sv --cicli-confronto 500   -> genera cv2: uscita 0; q 41 / q 41
VLX="+define+SV_COV_OK=8'd5" SUF=d NOGEN=1 ./corri.sh cv2 cv c/cv2.v .../banco/tb_verilator_macro.sv
rtl: 0 tb_cv: q 45
gus: 0 guscio cv: 3 Vcycle tb_cv: q 41
```

BASSO: cambiare `SV_COV_OK` dalla riga di comando è raro. Ma `RISULTATI.md` r. 397-400 dice che il guscio si ferma
"con un `-D` di qualsiasi valore" e che per le macro di Verilator "si confronta il valore di Verilator": qui no.

## Provati e a posto (si fermano o danno le stesse righe)

Tutti MISURATO, file in `/home/claude/agw/rev-g28-est/c/`:

- parametro cambiato dal banco, per posizione `#(8'd5)` (`tb_par.sv`) e con `defparam` (`tb_defp.sv`): il guscio non
  compila (`PINNOTFOUND`, errore anche con `-Wno-fatal`);
- `always @(negedge clk)` (`ng.v`), `@(posedge clk iff en)` (`iff.v`), valore di serie su una porta d'ingresso
  (`dflt.sv`), ingresso `tri1` (`t1.v`): `genera.py` si ferma (convertitore);
- banco che cambia `d` con `=` allo stesso fronte, in un `always` (`tb_rr.sv`) e dopo `@(posedge clk)` in un
  `initial` (`tb_rr2.sv`): chip e guscio `d 13 q 13`;
- `` `ifdef `USE(FAST) `` nel testo, fuori da un `define`: `macro_controllate` ferma (forma non provata, dal codice);
- `-UVERILATOR` con `ifdef VERILATOR` scritto in chiaro: fermato da `` `ifndef VERILATOR `` (dal codice).

## Conteggio

| Voto | Numero | Rilievi |
| --- | --- | --- |
| CRITICO | 0 | |
| ALTO | 1 | R1 |
| MEDIO | 4 | R2, R3, R4, R5 |
| BASSO | 2 | R6, R7 |

Esito: **NON PULITO** (1 ALTO provato).
