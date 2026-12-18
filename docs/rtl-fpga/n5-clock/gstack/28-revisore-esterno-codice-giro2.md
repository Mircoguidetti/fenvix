# N5, codice, giro 2: revisore esterno (18/12/2026)

## Chi sono e cosa ho fatto

- Istanza nuova di Claude, revisore esterno indipendente. Ho ricevuto solo i file e la domanda, non le conclusioni
  di chi ha scritto il codice. Non ho letto gli altri rapporti in `gstack/` né `n4-memoria`.
- File letti: `docs/rtl-fpga/n5-clock/RISULTATI-n5.md`, `docs/rtl-fpga/contratti/FNX-IR-v2.md`,
  `docs/rtl-fpga/n5-clock/PROGETTO-n5.md`; codice `fnxir2/` (calendario, abbassa, interprete2, converti2,
  forme_negedge, fnx2, banco2, prova2), `guscio/guscio.py`, `guscio/misura_t10.py`, `q5/casi_q5.py`,
  `prova-divisore/controesempi/` (`misura_q5.sh`, `po2.v`, `prova_q.py`, `banco_q.cpp`); diff di
  `lab/rtl-fpga/fase1/fnxir/converti.py` da `db4cba6b`.
- Strumenti: `source /home/claude/strumenti/ambiente.sh` (Verilator, circt-verilog, firtool). Tutto il lavoro in
  `/tmp/rev11e2` (anche `TMPDIR`). Nessun file del repo cambiato tranne questo rapporto.
- Rifatto (MISURATO da me):
  - `test_converti2.py`: 24 su 24 come atteso. `test_guasti.py`: 36 su 36 come atteso.
  - I 12 controesempi Q5 (6 file × 2 varianti, stesso procedimento di `misura_q5.sh`): 12 su 12 fermati con "(Q5)".
  - `casi_q5.py 120 7`: 19 accettati uguali, 101 fermati da Q5, 0 DIVERSI.
  - PicoRV32 con il convertitore v0: sha256 `72a19ad2…cbeb`, uguale a quello dichiarato.
  - Chip miei contro Verilator con `prova2.py` (modi v2 e v0): `ca.v` (3 clock, discesa con reset attivo basso,
    discesa con reset attivo alto, memoria scritta in discesa di clkc e letta registrata in clka, sotto-modulo con
    reset attivo basso, porta di reset letta come dato; rapporti 1:1:1, 4@1/6@2/10@3, 2/6@1/4@1) 12 corse da 800
    tick attivi; `cb.v` (stessa porta usata come reset attivo basso e attivo alto, discesa) 6 corse; `m2.fir`
    (FIRRTL: AsyncReset, memoria con latenza 1, scrittura in clka e lettura in clkb) 8 corse. Tutte 0 differenze.
  - Guscio: 12 forme di banco SV scritte da me con il chip `due.v` e la funzione `misura_sv` del repo (corse
    in `/tmp/rev11e2/gus`), più un banco mio su un chip mio (`g1.v`).
- Il modello a più clock (convertitore v2, abbassamento, Interprete2, calendario) nei casi che ho provato dà gli
  stessi valori di Verilator. I rilievi sono su Q5 e sul guscio.

## Esito

**Non pulito**: 0 critici, 3 alti, 0 medi, 1 basso (tutti provati).

## Rilievi

### 1. ALTO — Q5 accetta una variabile scritta con `=` attraverso l'argomento `output`/`inout` di una funzione

- Dove: `lab/rtl-fpga/fase1/fnxir/converti.py` r. 365-371 (`bloccanti_letti_da_altri_blocchi`): una variabile
  conta come "scritta" solo se è nel lato sinistro di un `ASSIGN`. Una chiamata `setv(r2, r1)` a una
  `function void` con `output` scrive `r2` attraverso un `ARG` di un `TASKREF` (nell'albero di Verilator
  `VARREF r2 access WR` sotto `TASKREF/ARG`, MISURATO con `--json-only`). L'`ASSIGN` dentro la funzione è sulla
  variabile locale `o`, che il codice salta. Quindi `r2` non è in `scritte` e non si controlla.
- Dichiarato: RISULTATI §5 r. 98: "una variabile scritta con `=` in un blocco con fronte (o in una funzione o task
  chiamata da lì) si accetta solo se nessun altro la nomina".
- Prova (`/tmp/rev11e2/q5/run.sh`, stesso banco `banco_q.cpp` e `prova_q.py` di `misura_q5.sh`, semi 7/11/23):
  ```
  module q(input clk, input a, output y_o, output r_o);
    reg r1 = 1'b0, r2 = 1'b0, r3 = 1'b0;
    function automatic void setv(output logic o, input logic i); o = i; endfunction
    always @(posedge clk) r1 <= a;
    always @(posedge clk) setv(r2, r1);
    always @(posedge clk) r3 <= r2;
    assign y_o = r3; assign r_o = r2;
  endmodule
  ```
  `t_fout`: ACCETTATO, differenze 5061/5092/5006 su 10.000 cicli. Uguale con `r_o = r1` (`t_fout_r1`), con `inout`
  (`t_fout_inout`), letta da un filo (`t_fout_wire`) e **in un sotto-modulo** (`t_sub_fout`: la porta `y` di `ch`
  scritta con `setv(y, d)` e letta dal padre): sempre ACCETTATO con 5061/5092/5006.
  Strada a più clock: `fo3.v` (2 clock, stessa forma) passa da `converti2.py`; il banco di `prova2.py` dà
  "DIFFERENZA: tick attivo 0: registro r3 diverso: interprete 0x0, verilator 0x1" nei modi v2 e v0. Quindi il
  banco vede l'errore, ma il convertitore non si ferma: chi converte senza banco riceve un modello sbagliato.
  (Un `task` con `output` invece si ferma per un altro motivo, `llhd.prb`.)
- Correzione proposta: nella regione del blocco contare come scritta ogni `VARREF`/`VARXREF` con `access` `WR` o
  `RW` che non sta nel lato sinistro di un `ASSIGNDLY` (anche negli `ARG` di `FUNCREF`/`TASKREF`); aggiungere
  `t_fout` e `t_sub_fout` ai controesempi e una forma "funzione con output" a `casi_q5.py`.

### 2. ALTO — Il guscio non si ferma con un clock diviso nel banco con `<=` quando le uscite non cambiano fra i due fronti

- Dove: `lab/rtl-fpga/n5-clock/guscio/guscio.py` r. 163-165: la sola difesa contro i fronti dello stesso istante in
  passi diversi è confrontare ingressi e uscite delle righe `F`. Se il registro aggiornato dal primo fronte non
  arriva a un'uscita, le due righe sono uguali e il guscio accetta.
- Dichiarato: contratto §5 r. 107-108 ("si ferma ... per esempio un clock diviso con `<=`"); RISULTATI r. 131
  ("(g) clock diviso nel banco con `<=` | guscio FERMATO"). La misura (g) è stata fatta solo con `due.v`, dove
  il registro `a` di clka è anche l'uscita `ya`.
- Prova (`/tmp/rev11e2/gus3/corri_g.py`: guscio generato da `guscio.genera_sv`, `tick_da_fronti` e `rigioca` del
  repo, Verilator `--binary --timing`). Chip:
  ```
  module g1(input clka, input clkb, input [7:0] x, output [7:0] y);
    reg [7:0] a, b;
    always @(posedge clka) a <= a + x;
    always @(posedge clkb) b <= b ^ a;
    assign y = b;
  endmodule
  ```
  Banco: clka come `GEN_A`, `always @(posedge clka) clkb <= ~clkb;`, ingressi come `X_PRIMA`; `--clock clka=2
  clkb=4@0`. Risultato: "guscio NON fermato; ... DIFFERENZA tick attivo 3 (tempo 70, fronti ['clka']): uscita y:
  modello 0x50, chip 0xa9". Lo stesso banco con `clkb = ~clkb` (forma g2): "guscio NON fermato; 1000 tick attivi
  rigiocati; 0 differenze". Quindi senza il chip vicino (il guscio vero della fase 5) il modello sbaglia in
  silenzio.
- Correzione proposta: non dipendere dalle uscite del chip. Per esempio il guscio tiene un suo contatore aggiornato
  con `<=` a ogni fronte di ogni dominio e lo scrive nella riga `F`: se una riga `F` dello stesso istante vede il
  contatore già cambiato, la regione NBA è passata e il guscio si ferma. Poi rifare (g) anche con `g1.v`.

### 3. ALTO — Il guscio non si ferma con un reset attivo basso che parte da 1 (valore della dichiarazione) e scende prima del tick 0

- Dove: `lab/rtl-fpga/n5-clock/guscio/guscio.py` r. 194-200: il controllo "reset prima del tick 0" parte da
  `v = 0` e guarda solo le righe `R` con un valore diverso da `v`. Verilator non scrive una riga `R` per il valore
  della dichiarazione (lo dice anche il commento della forma (l)). Quindi la discesa 1 -> 0 prima del tick 0 arriva
  come una riga `R ... 0`, uguale a `v`, e non si controlla. Poi il primo campionamento (0) è uguale all'ultimo
  cambio visto (0) e anche il passo 6 non si ferma.
- Dichiarato: contratto §5 r. 111-113 ("si ferma ... un reset attivo basso che scende prima del tick 0").
- Prova (`/tmp/rev11e2/gus/mie_forme3.py`, funzione `misura_sv` del repo, chip `due.v`, `rst_n = 1` nella
  dichiarazione, `initial begin #(T/2); rst_n = 0; #(20*T); rst_n = 1; end`):
  "seme 1: 0 tick attivi, DIFFERENZA tick attivo 0 (tempo 10, fronti ['clka']): uscita yc: modello 0x0, chip
  0x3". Il registro `guscio.log` comincia con `R 5 rst_n 0`, poi `F 10 clka ... | 00 00 03`: il chip ha già
  resettato `d` a 3 prima del tick 0, il modello no, e il guscio non si è fermato. Su `due.v` la differenza dura
  fino al primo fronte di clka; con un registro in un dominio lento durerebbe fino al primo fronte di quel
  dominio (STIMATO, non misurato).
- Correzione proposta: prima del tick 0 una riga `R` con valore 0 per una porta attiva bassa vuol dire per forza una
  discesa (`always @(p)` scrive solo i cambi): fermarsi. Oppure il guscio scrive i valori di tutti i reset con un
  `initial` all'istante 0. Aggiungere la forma (L4) alla tabella di T10.

### 4. BASSO — Messaggio sbagliato per un `always` con reset asincrono e una variabile temporanea scritta con `=`

- Dove: `lab/rtl-fpga/n5-clock/fnxir2/converti2.py` r. 156-158.
- Prova (`/tmp/rev11e2/chipC/cc.v`): `always @(posedge clka or negedge rst_n) if (!rst_n) q <= 8'd4; else begin
  t = x + q; q <= t ^ p; end`. circt-verilog scrive un `seq.firreg` asincrono giusto, ma con la porta `clka` di tipo
  `i1` e `seq.to_clock(%arg0)` (nessun `llhd.process` nel MLIR, 0 righe). Il convertitore si ferma con "--clock
  clka: per CIRCT è un ingresso di dati ...: è usato in logica (clock negato con un filo, porta di clock fatta con
  logica, clock letto come dato)". Nel sorgente il clock non è usato come dato. Il chip si ferma, quindi niente
  risultato sbagliato, ma il messaggio porta il cliente fuori strada (ed è una forma comune).
- Correzione proposta: riconoscere `seq.to_clock` preso direttamente da una porta `i1` usata solo così (e provarlo
  contro Verilator), oppure scrivere nel messaggio anche questo caso.

## Cosa regge (MISURATO in questo giro)

- Modello a più clock: 26 corse mie da 600-800 tick attivi su 3 chip (Verilog e FIRRTL), modi v2 e v0: 0
  differenze. Il banco vede un errore vero (rilievo 1, `fo3.v`: differenza al tick 0).
- Forme del sorgente per discesa e reset attivo basso: le inversioni passate per le porte dei sotto-moduli
  (`.c(~clk)`, `.r(~rst)`) si fermano (`h1.v`, `h2.v`).
- Guscio: le 11 forme SV mie con `=` o `#0` sul fronte, da `always`, da `initial` con `@`, da `task`, con ritardi
  sugli istanti dei fronti, e `#(41*T) rst_n = 1` (uso comune), si fermano tutte o danno 0 differenze (S2-S11).
