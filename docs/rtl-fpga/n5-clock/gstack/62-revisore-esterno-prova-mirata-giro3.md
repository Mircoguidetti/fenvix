# Revisore esterno, prova mirata, giro 3 (22/12/2026)

Revisore esterno indipendente (un'altra istanza di Claude). Ho ricevuto solo i file e la domanda; non ho letto i
rapporti già presenti in `docs/rtl-fpga/n5-clock/gstack/`.

Alberi usati (in `/tmp/r62`, nessun file del repo cambiato tranne questo rapporto):
- `ramo`: `git archive HEAD lab/rtl-fpga` (HEAD bd73b10c);
- `ap`: `ramo` + `docs/rtl-fpga/n5-clock/correzione-prova-mirata.patch` applicata con `patch -p1`. I tre file
  toccati (`converti.py`, `forme_negedge.py`, `converti2.py`) sono identici byte per byte (`cmp`) a quelli di
  `/tmp/pm/fix`.

Programma di confronto: `/tmp/r62/prova.py` (stessi passi di `misura_prova_mirata.sh`: `prova2.prepara` + `prova2.corsa`,
semi 3 e 5, modi v2 e v0, 200 tick) e `/tmp/r62/due.sh FILE TOP RESET CLOCK` (lo esegue su `ramo` e su `ap`).

## Cosa ha verificato / cosa NON ha verificato

Verificato (MISURATO):
- Con la correzione applicata esistono design che il convertitore accetta e che danno un valore diverso da
  Verilator: 2 forme (rilievi 1 e 2), tutte e due anche nel convertitore del ramo.
- Esistono design giusti che il ramo accettava uguali a Verilator e che la correzione ferma (rilievi 3 e 4).
- I numeri di `PROVA-MIRATA.md` sulle corse a caso tornano con gli esiti salvati (`fuzz/esiti/pm_*.jsonl.xz`),
  ricontati con un programma mio (`/tmp/r62/conti.py`, non `analisi_mirata.py`): mem 673/327, firmem 168/32,
  vicine 290/710/0, vecchio_vic 1 DIVERSO (caso 315), bersaglio 56/244/0, vecchio_ber 2 DIVERSI (85, 209),
  bersaglio2 37/163/0, fix 0 DIVERSI su 1000+300+300+100+200 = 1900, 43 casi B2 da fermato a uguale, 28 casi
  vicine (26 V3 + 2 V1) e 8 bersaglio B1 da uguale a fermato, firmem 64 + registro-array 104, forme accettate in
  mem (117, 138, 183, 152, 132, 268; `bit` come tipo 134 = 405 - 134 `reg` - 137 `logic`), firmem (35, 45).
- Ho rifatto 200 casi `bersaglio2` (seme 1) con la correzione finale (`ap`): 80 uguali, 120 fermati, 0 DIVERSI,
  esito identico caso per caso a `pm_fix_b2.jsonl.xz` (0 casi diversi su 200).
- `test_converti2.py` su `ap`: "risultati: 68 su 68 come atteso".
- Una tabella del documento non torna con il suo file dei risultati (rilievo 5).

Cercato senza trovare errori (MISURATO sui casi indicati, non è una dimostrazione):
- `_diviso_per_intero` (elemento a pezzi): tab e lettere accentate prima del lato sinistro (testo letto giusto),
  scritture a pezzi sovrapposte (circt-verilog tiene l'array intero), nomi con escape `\__Vq`, `\__Vm` (fermati).
- caratteri NUL (circt-verilog si ferma), `\x1a`, NEL, U+2028 in un commento `//` (0 differenze, i due strumenti
  leggono lo stesso testo); 18 forme del preprocessore (argomenti di macro con virgole, valori predefiniti,
  `` `" ``, `` `undefineall ``, `\` dentro un commento di una macro, ...): 16 con lo stesso testo in
  `circt-verilog -E` e `verilator -E`; `` `ifdef (A || B) `` fa fermare circt-verilog; `a/**/b` in una macro è
  stampato diverso da `-E` (`ab` / `a b`), ma la prova vera con `x &/**/& y` dà 0 differenze.
- task che scrive un registro del modulo: fermato (Q5).

NON verificato:
- Non ho rifatto le corse `mem`, `vicine`, `bersaglio`, `firmem` con la correzione, né i test della fase 1,
  PicoRV32, Q5, i controesempi dei giri 8-14 e del piano C, né `misura_prova_mirata.sh` intero.
- Non ho cercato oltre le forme dei rilievi 1 e 2 (per esempio altri modi di dare a circt-verilog un file che il
  controllo del `\r` non legge, o altre variabili con lo stesso nome dell'array in un altro ambito).
- Il limite già scritto in `forme_negedge.py` (`ifdef VERILATOR` con due circuiti diversi) non l'ho contato come
  rilievo.

## Rilievi

### 1. CRITICO: `\r` in un file incluso con il nome dato da una macro, in una sottocartella: valore sbagliato in silenzio

Il controllo nuovo `righe_contate_diverse` legge i file nominati da un `` `include "..." ``; se il nome è dato da
una macro legge solo i file **direttamente** nelle cartelle di inclusione (`os.listdir(c)`), non le sottocartelle.
circt-verilog trova il file `sub/x.vh` relativo alla cartella del file e lo legge: il `\r` da solo chiude il
commento `//` solo per circt-verilog, e i due strumenti leggono due circuiti diversi.

File di prova (`/tmp/r62/casi/inc_sub/`):

`q.v`:
```verilog
`define F "sub/x.vh"
module q(input clk, input [3:0] d, output [3:0] o0, output [3:0] o1);
  reg [3:0] r;
  always @(posedge clk) r <= d;
  assign o0 = r;
`include `F
endmodule
```
`sub/x.vh` (scritto con `printf "assign o1 = r + // nota\r 4'd1 +\n  4'd2;\n"`; c'è un byte `\r` da solo dopo
`nota`):
```
assign o1 = r + // nota<CR> 4'd1 +
  4'd2;
```

Comando: `/tmp/r62/due.sh /tmp/r62/casi/inc_sub q - clk=2`. Risultato, uguale con il ramo e con la correzione:
```
--[ap] /tmp/r62/casi/inc_sub
  seme 3 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o1 diversa: interprete 0x3, verilator 0x2
  seme 3 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): uscita o1 diversa: interprete 0x3, verilator 0x2
  seme 5 modo v2: DIFFERENZA: ... interprete 0x3, verilator 0x2
  seme 5 modo v0: DIFFERENZA: ... interprete 0x3, verilator 0x2
```
Lo stesso con il file fuori dalle cartelle (`` `define F "../inc/x.vh" ``, `/tmp/r62/casi/inc_fuori/`): stessa
DIFFERENZA con `ap`. `PROVA-MIRATA.md` cita il caso "fuori dalle cartelle" fra i NON verificati, ma non la
sottocartella; e in ogni caso il convertitore accetta e dà un valore diverso da Verilator, cosa che la regola del
progetto vieta.

### 2. CRITICO: memoria divisa in registri, elemento sostituito da una costante, contato come tenuto grazie a una variabile con lo stesso nome in un blocco generate

`_elementi_per_nome` attribuisce ogni registro senza nome al nome che trova nel testo alla sua posizione. Una
variabile `sm` dentro un blocco `generate` (`g.sm`) che circt-verilog divide in registri senza nome porta registri
con il nome `sm`, che `memorie_tolte` conta per l'array `sm` del modulo. Il primo controllo di `_diviso_per_intero`
(tenuto dalla correzione) guarda solo il numero e la larghezza dei registri: con un registro "prestato" da `g.sm`
l'array del modulo, a cui circt-verilog ha tolto `sm[1]`, risulta tenuto per intero.

File di prova (`/tmp/r62/casi/gen3.v`):
```verilog
module q(input clk, input we, input [3:0] a, input [3:0] b, output [3:0] o0, output [3:0] o1, output [7:0] o2);
  reg [3:0] sm [0:1];
  always @(posedge clk) if (we) begin sm[0] <= a; sm[1] <= 4'd5; end
  if (1) begin : g
    reg [7:0] sm = 8'd0;
    always @(posedge clk) sm[7:4] <= b;
    always @(posedge clk) if (we) sm[3:0] <= 4'd0;
  end
  assign o0 = sm[0];
  assign o1 = sm[1];
  assign o2 = g.sm;
endmodule
```
Registri attribuiti a `sm` da `_elementi_per_nome` (con `ap`): `[(4, 'sm[0]'), (4, 'sm[7:4]')]`: il secondo è di
`g.sm`; nel MLIR `o1` è la costante `%c5_i4` (elemento `sm[1]` tolto).

Comando: `/tmp/r62/due.sh /tmp/r62/casi/gen3.v q - clk=2`. Risultato, uguale con il ramo e con la correzione:
```
--[ap] /tmp/r62/casi/gen3.v
  seme 3 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o1 diversa: interprete 0x5, verilator 0x0
  seme 3 modo v0: DIFFERENZA: ... interprete 0x5, verilator 0x0
  seme 5 modo v2: DIFFERENZA: ... interprete 0x5, verilator 0x0
  seme 5 modo v0: DIFFERENZA: ... interprete 0x5, verilator 0x0
```
(Il commento di `memorie_tolte` dice "solo senza blocco generate" per l'array stesso; qui l'array è fuori dal
blocco generate, è l'altra variabile con lo stesso nome che sta dentro.)

### 3. MEDIO: fermata di troppo, ogni `` `include `` ferma il reset attivo basso e la discesa

Con la correzione un design con un qualsiasi `` `include `` (anche solo di `define`) e un reset attivo basso si
ferma; il ramo lo accettava con 0 differenze. È una forma molto comune. `PROVA-MIRATA.md` descrive la regola
(sezione 4, punto 3) ma non la conta fra le fermate di troppo ("Cosa ha verificato" e sezione 3.2 elencano solo 26
V3, 2 V1, 8 B1 e l'elemento a pezzi; la sezione 4 dice "nessun altro esito cambia", vero solo per i generatori, che
non producono `` `include ``).

File di prova (`/tmp/r62/casi/inc_reset/`): `defs.vh` = `` `define RV 4'd3 ``; `q.v`:
```verilog
`include "defs.vh"
module q(input clk, input rst_n, input [3:0] d, output [3:0] o0, output [3:0] o1);
  reg [3:0] r;
  always @(posedge clk or negedge rst_n) if (!rst_n) r <= `RV; else r <= d;
  assign o0 = r;
  assign o1 = d;
endmodule
```
`/tmp/r62/due.sh /tmp/r62/casi/inc_reset q rst_n clk=2`: ramo 4 corse su 4 "0 differenze"; correzione "FERMATO:
registro r: discesa o reset attivo basso in un design con la direttiva `line, `include o con l'operatore `` delle
macro (q.v) ...".

### 4. BASSO: fermate di troppo per `\v`, `\f` e per `` `` `` in un commento

- `\v` e `\f`: il messaggio dice che circt-verilog e Verilator li contano in modo diverso, ma non è così. File
  `/tmp/r62/casi/vt2.v` (riga 2: `// tab<VT> verticale <FF> e pagina`, riga 3: `reg [3:0] r;`): Verilator
  `loc e,3:13,3:14`, circt-verilog `#loc5 = loc("vt2.v":3:13)`; lo stesso in `ff.v` (`\f` alla riga 1). Con un
  reset attivo basso (`negedge rst_n`): ramo 0 differenze (le chiavi D6 coincidono), correzione "FERMATO: carattere
  di fine riga che circt-verilog e Verilator contano in modo diverso (\r senza \n dopo, \v o \f)".
- `` `` `` in un commento (`/tmp/r62/casi/bq.v`, riga 1: `` // nota: l'operatore `` delle macro non e' usato qui ``,
  reset attivo basso): ramo 0 differenze, correzione fermato con il messaggio della regola `` `line ``.
Scelta prudente possibile, ma il messaggio per `\v`/`\f` dice una cosa che non è vera e il documento non conta
queste fermate.

### 5. BASSO: tre righe della tabella 3.3 non tornano con il file dei risultati

`prova-divisore/controesempi/risultato_prova_mirata.txt`, sezione "convertitore del ramo", per
`pm_cr_commento.v`, `pm_nome_V_array.v` e `pm_nome_V_registro.v` dice:
`ERRORE del convertitore: --clock clk: non è un ingresso di clock del modulo (clock: ['clka'])` (in
`misura_prova_mirata.sh` la LISTA dà `clk=2`, ma i tre file hanno la porta `clka`). La tabella 3.3 di
`PROVA-MIRATA.md` per queste righe dice **DIFFERENZA**, che quel file non mostra. Rifatto con il clock giusto
(`python3 -I /tmp/r62/prova.py /tmp/r62/ramo <file> q - clka=2`): DIFFERENZA in tutti e tre (per esempio
`pm_nome_V_registro.v`: "uscita o0 diversa: interprete 0x6, verilator 0x0"). La conclusione del documento è giusta,
la prova salvata no: va corretta la LISTA di `misura_prova_mirata.sh` e rifatto il file. Nella sezione "correzione"
i tre file si fermano prima del controllo del clock, quindi lì l'esito non cambia.

## Esito

**Non pulito**: 2 CRITICI (rilievi 1 e 2: valore diverso da Verilator in silenzio, con la correzione e anche nel
ramo), 1 MEDIO (rilievo 3), 2 BASSI (rilievi 4 e 5). Nessun ALTO.
