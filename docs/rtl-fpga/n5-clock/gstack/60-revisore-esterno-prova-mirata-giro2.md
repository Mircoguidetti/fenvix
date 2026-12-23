# Revisore esterno, prova mirata, giro 2 (22/12/2026)

Revisore esterno indipendente (un'altra istanza di Claude, con solo i file e la domanda). Ramo `claude/agenti`,
commit cce02ead. Correzione preparata `docs/rtl-fpga/n5-clock/correzione-prova-mirata.patch` applicata da me su una
copia del ramo (`/tmp/r60/conpatch`, fatta con `git archive HEAD lab/rtl-fpga` + `git apply`): i 3 file cambiati sono
byte per byte uguali a quelli di `/tmp/pm/fix`. Tutto il lavoro è in `/tmp/r60`; i file del repo non sono stati
toccati (salvo questo rapporto). Strumenti: circt-verilog 1.165 (LLVM 24.0.0git), Verilator 5.054.

## Cosa ha verificato / cosa NON ha verificato

Verificato (con comandi eseguiti):
- I conti: `risultato_prova_mirata.sh` rifatto dagli esiti salvati dà un testo **identico** a
  `risultato_prova_mirata.txt` (`diff` vuoto). Conto indipendente sugli stessi `esiti/pm_*.jsonl.xz` (programma mio,
  non `analisi_mirata.py`): mem 673/327/0, firmem 168/32/0, vicine 290/710/0, bersaglio 56/244/0, bersaglio2
  37/163/0, vecchio_vic 1 DIVERSO, vecchio_ber 2 DIVERSI, fix_* 0 DIVERSI, fix_b2 80 uguali; numeri dei casi senza
  doppioni (0..N-1). Le 86 fermate `mem` "memoria senza valore iniziale" del documento: 86 nel mio conto.
  Le cifre del documento (tabelle, 26/2/8/43 fermate cambiate, 64/104 `seq.firmem`/registro-array,
  117/138/183/152/132/268/261, 1900 casi) coincidono con i file dei risultati.
- Che gli esiti salvati siano veri: ho rifatto 24 casi `bersaglio2` (seme 1, casi 0-23) con il convertitore del
  ramo e con quello con la patch: esiti identici a quelli salvati, caso per caso (`/tmp/r60/rif_b2_*`).
- Domanda (b) e (c): 20 design scritti da me (in `/tmp/r60/casi/`), ognuno passato da `prova2.prepara` +
  `prova2.corsa` (modi v2 e v0, semi 3 e 5, 200 tick) con il convertitore del ramo e/o con la patch. Due classi danno
  un valore diverso da Verilator senza fermarsi, con **tutti e due** i convertitori (rilievi R1 e R2). Gli altri
  tentativi si fermano (elenco in fondo).

NON verificato:
- Non ho rifatto le corse a caso intere (1000 `mem`, 1000 `vicine`, ...): solo i conti dagli esiti e 24 casi.
- Non ho rifatto i test della fase 1, PicoRV32, Q5, i controesempi dei giri 8-14 con la patch (sezione 4 del
  documento): non li ho controllati.
- Non ho provato correzioni per R1 e R2: le proposte sotto non sono state provate.
- Non ho trovato un modo per ingannare la nuova regola "elemento a pezzi" della patch da sola (senza R1/R2): con
  un pezzo sostituito da una costante i registri hanno meno bit dell'array e la copertura non si chiude; ho provato
  pezzi in un `if` con costante, bit singoli con `reg [4:1]`, macro sul lato sinistro, blocchi generate con lo stesso
  nome: si fermano tutti. Non è una dimostrazione.

## Domanda (a): la prova copre i due punti con conti giusti, e il documento dice il vero?

Sì per i conti: tutti rifatti e uguali (vedi sopra). Il documento dice il vero su quello che è stato misurato, e
la sezione "NON verificato" è onesta ("non è una dimostrazione"). Però le due classi trovate qui (R1, R2) sono
proprio dentro i due punti chiesti da Mirco (R2: elemento di una memoria sostituito da una costante; R1: vicino della
forma 3, D6 con le posizioni spostate senza `` `line ``) e la prova a caso non le genera. Nota, non un errore: la
sezione 6 del documento ha ancora il segnaposto `@@GIRO2@@` (da riempire con questo giro).

## Rilievi

### R1 — CRITICO: un `\r` da solo (fine riga "vecchio Mac") sposta le righe solo per circt-verilog: D6 aggirato e codice nascosto a Verilator, valore sbagliato in silenzio (ramo e patch)

Causa (MISURATA): circt-verilog conta un `\r` non seguito da `\n` come fine riga; Verilator no (per lui è uno
spazio, e dentro un commento `//` il commento continua fino al `\n`). Sul file `x13_d6_cr.v`: la dichiarazione di
`q.k` per circt-verilog è a `10:13` (`#loc8 = loc("x13_d6_cr.v":10:13)`), per Verilator a `e,4:13`; alla riga 10
di Verilator c'è `b.k`, che ha `negedge rst_n`. Quindi il controllo D6 (forme_negedge.py + converti2.py) legge per
`q.k` la lista di sensibilità di `b.k` e accetta `posedge rst` con `rst = ~rst_n`, la stessa forma di
`p_c56_2_d6_stesso_nome_line.v`. La regola `` `line `` della patch non lo vede: nel file non c'è nessun `` `line ``.

File 1, `/tmp/r60/casi/x13_d6_cr.v` (sha256 a2b937f6…885b). Contiene 7 byte `\r` alla riga 3, quindi lo scrivo
come il programma che lo crea, byte per byte (`/tmp/r60/casi/genera_cr.py`, verificato con `cmp`):

```python
righe13 = [
"module q(input clk, input rst_n, input [3:0] x, output [3:0] o0, output [3:0] o1);",
"  wire rst = ~rst_n;",
"  " + "\r" * 7,
"  reg [3:0] k = 4'd0;",
"  always @(posedge clk or posedge rst) if (rst) k <= 4'd5; else k <= k + x;",
"  b u(.clk(clk), .rst_n(rst_n), .o(o1));",
"  assign o0 = k;",
"endmodule",
"module b(input clk, input rst_n, output [3:0] o);",
"  reg [3:0] k = 4'd0;",
"  always @(posedge clk or negedge rst_n) if (!rst_n) k <= 4'd0; else k <= k;",
"  assign o = k;",
"endmodule",
]
open("x13_d6_cr.v", "w", newline="").write("\n".join(righe13) + "\n")
```

File 2, `/tmp/r60/casi/x14_cr_commento.v` (sha256 1b4ba19b…f5cd): un `\r` dentro un commento nasconde una riga a
Verilator ma non a circt-verilog (stesso programma):

```python
righe14 = [
"module q(input clka, input we, input [7:0] a, output [7:0] o0, output [7:0] o1);",
"  reg [7:0] d = 8'd0;",
"  always @(posedge clka) begin",
"    d <= a; // nota\r d <= 8'd7;",
"  end",
"  assign o0 = d;",
"  assign o1 = a;",
"endmodule",
]
open("x14_cr_commento.v", "w", newline="").write("\n".join(righe14) + "\n")
```

Comando (`/tmp/r60/bin/prova.sh`: è `misura_prova_mirata.sh` per un file solo, ma legge e scrive il file con
`newline=""`; quello del repo apre il file in modo testo e trasforma ogni `\r` in `\n`, quindi con lui questi casi
sembrano fermarsi):

```
source /home/claude/strumenti/ambiente.sh
bash /tmp/r60/bin/prova.sh /tmp/r60/ramo/lab/rtl-fpga     x13_d6_cr.v q rst_n clk=2
bash /tmp/r60/bin/prova.sh /tmp/r60/conpatch/lab/rtl-fpga x13_d6_cr.v q rst_n clk=2
bash /tmp/r60/bin/prova.sh /tmp/r60/ramo/lab/rtl-fpga     x14_cr_commento.v q
bash /tmp/r60/bin/prova.sh /tmp/r60/conpatch/lab/rtl-fpga x14_cr_commento.v q
```

Risultato (uguale con ramo e patch):

```
x13_d6_cr.v
  seme 3 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x0, verilator 0x5
  seme 3 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x0, verilator 0x5
  seme 5 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x0, verilator 0x5
  seme 5 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x0, verilator 0x5
x14_cr_commento.v
  seme 3 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): registro d diverso: interprete 0x7, verilator 0x97
  seme 3 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): registro d diverso: interprete 0x7, verilator 0x97
  seme 5 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): registro d diverso: interprete 0x7, verilator 0x41
  seme 5 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): registro d diverso: interprete 0x7, verilator 0x41
```

Controllo: lo stesso `x13` senza i `\r` (`x13_controllo_senza_cr.v`, `tr -d '\r'`) si ferma con tutti e due:
"registro k: reset attivo basso non scritto come `negedge porta` nel sorgente: non supportato (D6 ...)".

Voto CRITICO: è un vicino della forma 3 corretta (D6 con posizioni diverse fra i due strumenti, stesso sintomo di
`p_c56_2` e dello CRITICO di gstack/58), dà un valore sbagliato in silenzio anche con la patch, e in `x13` i due
strumenti leggono lo stesso design (i `\r` sono solo spazi). Correzione proposta (NON provata): fermarsi se un file
letto da Verilator (le voci di `meta`, come fa già la patch per `` `line ``) o una `-D` contiene un `\r` non seguito da
`\n`; la stessa regola serve anche a `_posizioni_sicure` della patch (`_testo_da_loc` e `_nome_da_loc` dividono le
righe solo con `\n`). Per provarla serve un banco che non cambi i `\r` (non `misura_prova_mirata.sh` così com'è).

### R2 — ALTO: una variabile il cui nome comincia con `__V` salta il controllo "sostituito da una costante" (memorie e registri; ramo e patch)

Causa (letta e MISURATA): `converti.py`, `stato_senza_iniziale`, riga 971 (con la patch; stessa riga nel ramo
salvo spostamento): `... or str(n.get("name", "")).startswith("__V") ...: continue` ("variabili fatte da Verilator").
Ma per una variabile dell'utente chiamata `__Vsm` Verilator 5.054 scrive `"name":"__Vsm"` (con
`"origName":"___05FVsm"`): la variabile esce dalla sonda e né `memorie_tolte` né il controllo dei registri la
guardano. È la forma di `p_r55_mem_elemento_diviso.v` con un altro nome.

File `/tmp/r60/casi/x6_array_nome_V.v`:

```verilog
module q(input clka, input we, input [7:0] a, output [7:0] o0, output [7:0] o1);
  reg [3:0] __Vsm [0:1];
  always @(posedge clka) if (we) begin __Vsm[0] <= 4'd5; __Vsm[1] <= a[3:0]; end
  assign o0 = {__Vsm[1], __Vsm[0]};
  assign o1 = 8'd0;
endmodule
```

File `/tmp/r60/casi/x7_registro_nome_V.v`:

```verilog
module q(input clka, input we, input [7:0] a, output [7:0] o0, output [7:0] o1);
  reg [3:0] __Vk;
  reg [7:0] d;
  always @(posedge clka) begin if (we) __Vk <= 4'd6; d <= a; end
  assign o0 = {4'd0, __Vk};
  assign o1 = d;
endmodule
```

Comando: `bash /tmp/r60/bin/prova.sh /tmp/r60/{ramo,conpatch}/lab/rtl-fpga x6_array_nome_V.v q` (e lo stesso per
`x7_registro_nome_V.v`). Risultato, uguale con ramo e patch:

```
x6_array_nome_V.v
  seme 3 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x5, verilator 0x0
  seme 3 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x5, verilator 0x0
  seme 5 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x5, verilator 0x0
  seme 5 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x5, verilator 0x0
x7_registro_nome_V.v
  seme 3 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x6, verilator 0x0
  (le altre 3 corse uguali)
```

Controllo: gli stessi design con nomi normali si fermano con tutti e due i convertitori (`x0_senza_M.v`: "memoria
senza valore iniziale che circt-verilog non tiene come memoria: q.sm"; `x8_registro_nome_normale.v`: "registro senza
valore iniziale tolto da circt-verilog: q.k").

Voto ALTO (non CRITICO perché un nome che comincia con `__V` è raro nei design veri; ma è legale e dà un valore
sbagliato in silenzio, contro la regola di Mirco). Correzione proposta (NON provata): riconoscere le variabili di
Verilator da `origName` (per un nome dell'utente Verilator scrive `___05F...`) invece che da `name`, o fermarsi su
ogni variabile dell'utente con un nome che comincia con `__V`.

### Tentativi che si fermano (nessun rilievo)

Con il ramo e/o la patch, tutti fermati con un messaggio: memoria grande con valore iniziale nella dichiarazione
accanto a una memoria piccola con un elemento costante (`x1`, per contare una `seq.firmem` che "scusi" l'altra);
la stessa con `initial` e ciclo (`x2`); memoria scritta da un task (`x3`, `x4`); registro locale statico con lo stesso
nome in un blocco con nome (`x9`); registro e array con lo stesso nome in un blocco generate (`x10`, `x11`); variabile
di un package (`x12`); elemento a pezzi con costante in un ramo `if` (`p1`, fermato per S3); bit singoli con
`reg [4:1]` e un pezzo costante (`p3`); lato sinistro scritto con una macro e un pezzo costante (`p6`).
Il caso giusto `pm_elemento_a_pezzi_dati.v` con la patch: 0 differenze in 4 corse (rifatto).

## Verdetto

**Non pulito**: 1 CRITICO (R1, `\r` da solo: D6 aggirato e codice nascosto a Verilator, anche con la patch),
1 ALTO (R2, nomi che cominciano con `__V`: elemento di memoria o registro sostituito da una costante senza
fermarsi, anche con la patch). I conti della prova e del documento sono giusti.
