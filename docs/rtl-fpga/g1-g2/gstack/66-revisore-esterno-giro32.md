# Revisione esterna indipendente, giro 32 (G1-G2)

## Cosa ha verificato / cosa NON ha verificato

**Verificato** (con prove eseguite, chip e guscio con lo stesso banco, `run_case.sh`, Verilator 5.054):
- lettura della parte di `genera.py` che scrive il guscio (testo SV, parametri, nomi interni, copia dell'albero, import) e di tutto il diff di `genera.py`;
- circa 55 forme nuove di nomi interni, ognuna provata da sola in `bind` (porta e parametro), lettura gerarchica e nome letto da dentro il modulo legato (`my.py`, uscite `my1.txt`-`my4.txt`);
- circa 30 casi interi, chip contro guscio (chip e banchi in `c/`, uscite in `r/out-NOME.txt`);
- 2 semi nuovi di `fuzz_scope.py` (9001 e 9002): nessuna riga diversa;
- le frasi della sezione "Giro 31" che si possono provare in fretta (sotto).

**NON verificato:** la lettura riga per riga delle parti di `genera.py` su macro, `timescale` e direttive (non cambiate in questo giro), `nomi.cpp`, `guscio_comune.cpp`, PicoRV32, `prova_vecchio.sh`, `rifai_g12.sh`, `prova_pico.sh` (non lanciati, come dice il brief). Le interfacce dentro il chip: le tre forme provate le ferma il convertitore, quindi il segnaposto di un'interfaccia non l'ho provato in un banco che gira.

Come rifare un caso: `bash /tmp/rev32/ext/run.sh NOME TOP CHIP.sv BANCO.sv` (gira in `/tmp/rev32/ext/c`).

## Rilievi

### 1. ALTO: un segnale interno che si chiama come un'istanza di un ALTRO modulo resta senza segnaposto, e il `bind` legge 0

`internals()` mette i nomi delle istanze di tutti i moduli in un solo insieme (`cells`). `inner_names()` in `testo_sv` toglie da ogni modulo i nomi che stanno in quell'insieme, pensando che l'istanza ci sia già nella copia dell'albero. Ma l'istanza c'è solo nel suo modulo: negli altri il nome manca e Verilator fa un filo implicito a 0.

- File: `c/n1.sv`, `c/n1_tb.sv`. Il chip in cima ha il registro `count`; il sotto-modulo `n1_timer` ha un'istanza `n1_counter count(...)`. Il banco: `bind n1 n1_mon u_mon(.clk(clk), .count(count));`
- Comando: `run.sh n1a n1 n1.sv n1_tb.sv` (uscita `r/out-n1a.txt`)
- Chip: `mon count 5`, `mon count 10`, `mon count 15`, `q 12`
- Guscio: `mon count 0`, `mon count 0`, `mon count 0`, `q 12` (si costruisce, esce con 0)
- Al contrario (istanza in cima, segnale nel sotto-modulo): `c/n2.sv`, `c/n2_tb.sv`, `r/out-n2.txt`. Chip `mon tb.dut.acc.u_mon acc 15`, guscio `mon tb.dut.acc.u_mon acc 0`.
- Con `.*` il guscio invece non si costruisce ("Can't find definition of variable: 'count'", `r/out-n1b.txt`).

Voto ALTO: chip e banco normali, valori sbagliati in silenzio. `fuzz_scope.py` non lo vede perché i nomi delle istanze e dei segnali sono sempre diversi (il numero `§`).

### 2. ALTO: un parametro del chip in cima con più dimensioni, o con un intervallo diverso da `[N-1:0]`, cambia forma nel guscio

Il guscio scrive il parametro senza tipo (`parameter TAB = 32'h281e140a`), quindi `TAB[1]` è un bit e non un elemento.

- File: `c/p1.sv`, `c/p1_tb.sv`. Chip: `parameter logic [3:0][7:0] TAB = {8'd40, 8'd30, 8'd20, 8'd10}, parameter [0:7] REV = 8'h01`. Il banco legge `dut.TAB[1]` e lega `bind p1 p1_mon #(.LIM(TAB[2])) u_mon(..., .step(TAB[1]));`
- Comando: `run.sh p1a p1 p1.sv p1_tb.sv` (uscita `r/out-p1a.txt`)
- Chip: `mon q 20 step 20 lim 30`, `PASS`, `TAB[1] 20 REV[0] 0`
- Guscio: `mon q 20 step 1 lim 0`, `FAIL q 40 expected 2`, `TAB[1] 1 REV[0] 1`
- Lo stesso con un array di enum di un package (`parameter b4p::st_t [1:0] S`): `c/b4.sv`, `c/b4_tb2.sv`, `r/out-b4b.txt`. Chip `q 03 2 1`, guscio `q 03 0 1`.

Voto ALTO: una tabella di costanti come parametro è una forma plausibile, e il banco dà un esito diverso in silenzio. La frase dei limiti del Giro 31 "tutti gli altri usi danno gli stessi valori" è quindi falsa.

### 3. MEDIO: i valori di un enum scritto in un `typedef` con dimensioni o in un `localparam type` danno 0

`_declared()` guarda solo se il tipo è direttamente un enum. Non segue un array di enum, né il tipo di un `localparam type`.

- File: `c/e1.sv`, `c/e1_tb.sv`. Chip: `typedef enum logic [1:0] {IDLE = 2'd1, RUN = 2'd2, DONE = 2'd3} [1:0] pipe_t;` in cima, `localparam type sst_t = enum logic [1:0] {S_A = 2'd2, S_B = 2'd3};` nel sotto-modulo
- Comando: `run.sh e1 e1 e1.sv e1_tb.sv` (uscita `r/out-e1.txt`)
- Chip: `mon2 tb.dut.u_s.u_mon2 S_B 3`, `mon tb.dut.u_mon q 2 run 1`
- Guscio: `mon2 tb.dut.u_s.u_mon2 S_B 0`, `mon tb.dut.u_mon q 2 run 0`
- Anche con `typedef enum {...} ua_t [1:0];` (`my1.txt`, voce `typedef_unpacked`: chip 6, guscio 0).

Voto MEDIO: valori sbagliati in silenzio, ma le forme sono rare.

### 4. MEDIO: un parametro intero senza tipo cambiato dal banco con lo stesso valore scritto come reale passa

In Verilator un parametro senza tipo diventa reale se il banco dà un reale. Il controllo del guscio confronta solo il valore (`K !== 32'sh2`), e 2.0 passa.

- File: `c/s1.sv`, `c/s1_tb.sv`. Chip: `parameter K = 2`, `q <= d + 8'(K / 4) + ...`. Banco: `s1 #(.K(2.0)) dut(...)`
- Comando: `VLX='+define+XX=8 +define+PP=#(.K(2.0))' run.sh s1b s1 s1.sv s1_tb.sv` (uscita `r/out-s1b.txt`)
- Chip: `q 10`. Guscio: `q 9`.

Voto MEDIO: silenzioso, ma forma rara.

### 5. BASSO: un parametro di tipo in cima con un enum o una struct scritti lì ferma sempre il guscio

Il tipo di serie è scritto due volte nel guscio (parametro e `fnx_type_...`), e le due copie non sono lo stesso tipo.

- `c/o1.sv` (`parameter type st_t = enum logic [1:0] {OA, OB}`), `r/out-o1.txt`: chip `q 5`; il guscio non si costruisce, "Duplicate declaration of enum value: OA", senza un nome `FNX_GUSCIO`.
- `c/o2.sv` (`parameter type st_t = struct packed {logic a; logic b;}`), `r/out-o2.txt`: chip `q 5`; il guscio non si costruisce e dice `FNX_GUSCIO_FERMO_parameter_st_t_changed_by_the_bench`, ma il banco non ha cambiato niente.

### 6. BASSO: un `import` in un `if` di generate senza `begin` vale per tutto il guscio

- `if (1) import fs_pkg::PB;` (`my2.txt`, voce `import_in_gen_if_nobegin`, chip in `my/simport_in_gen_if_nobegin/fs.sv`): `.x(PB)` dà 0 nel chip (nome non visibile, filo implicito) e 9 nel guscio.
- `_module_scope` conta solo i blocchi con `begin`. BASSO perché nel chip quel `bind` è già un errore del banco.

### 7. BASSO: con `-Wall` il guscio non si costruisce, senza un nome `FNX_GUSCIO`

- `c/w2.sv` + `c/w2_leaf.sv` + `c/w2_tb.sv`, `verilator --lint-only --timing -Wall --top-module w2_tb`: con il chip nessun avviso; con il guscio `DECLFILENAME`, `BLKSEQ` (due volte), `PROCASSINIT` e "Exiting due to 4 warning(s)". Senza `-Wall` nessun avviso con tutti e due. In RISULTATI.md `-Wall` non c'è.

### 8. BASSO: numeri e testo in RISULTATI.md, "Giro 31"

- "26 forme di dichiarazione": `len(fuzz_scope.ITEMS)` dà 27.
- "due versioni elaborate dello stesso sotto-modulo con istanze diverse" è dato come il motivo per cui l'albero non si copia. C'è anche un motivo più comune: un ciclo `generate` con `if (i == 0) begin : first ... end else begin : rest ... end` (`c/g1.sv`, `r/out-g1.txt`). Il resoconto dice "NOT COPIED (st: indexes not at the same distance, or different contents)" e un `bind` senza collegamenti dà 4 istanze nel chip e 1 (`tb.dut.fnx_dup_0.u_mon`) nel guscio. È dentro il limite scritto al giro 30 ("una forma che la copia non sa scrivere"), quindi non lo conto come valore sbagliato nuovo.

## Provato e a posto

- `bind` con `.*`, `.*` e una porta con un valore di serie, `.nome`, collegamento per posizione: il guscio si ferma ("Found definition of 'cnt' as a CELL").
- Parametro cambiato con la stessa cifra ma larghezza o segno diversi: Verilator tiene il tipo di serie (10 forme), quindi non cambia niente nel chip. Il controllo dei parametri di tipo distingue segno, `bit`/`logic`, `[0:7]`, `[8:1]`, due dimensioni, struct, enum, `byte`.
- Porte con due dimensioni, struct, union, array di enum, valore di serie, `tri1`: `genera.py` si ferma.
- Porte `int`, `byte`, `shortint`, `bit` e parametri `byte`, `int`, `bit`, `time`, `longint`, `"AB"`: stesse righe con `%d %0d %p %h %s %c %b` (`r/out-t1.txt`).
- Variabili di un package scritte o lette dal chip: `genera.py` si ferma.
- Enum nelle porte, enum in struct, enum con larghezza da `localparam`, enum anonimi su più variabili, blocchi `generate` con `case`, senza nome o senza `begin`, `let` con argomenti, funzioni alla vecchia maniera, `clocking`, classi, nomi con escape, fili impliciti, segnale con il nome di un package: righe uguali o guscio fermo.
- Nomi di istanze dentro blocchi `generate` uguali a segnali: il guscio si ferma (`r/out-j1W*.txt`).
- Senza opzioni `-Wno`, i chip del giro 31 danno gli stessi avvisi con il chip e con il guscio.

Frasi del "Giro 31" controllate e vere: righe uguali per `bind_package_names` (10 righe), `tree_order` (38 righe, 37 istanze), `enum_parameter`, `type_parameter`, `sub_versions`; i tre arresti di `chip/stops/`; con il `genera.py` di 8271ccf7 un ciclo con due istanze muore con un `TypeError` di Python; 6 forme di uso dei nomi; 5 combinazioni di `import` (più nessuna). Le altre frasi (per esempio `$bits(tipo)` che dava 1 prima) non le ho riprovate con il codice vecchio.

## Conteggio

CRITICO 0, ALTO 2, MEDIO 2, BASSO 4.

**NON PULITO**
