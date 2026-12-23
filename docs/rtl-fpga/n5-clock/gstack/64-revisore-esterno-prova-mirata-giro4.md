# Revisore esterno, prova mirata, giro 4 (23/12/2026)

Revisore esterno indipendente (un'altra istanza di Claude, solo i file e la domanda; non ho letto gli altri
rapporti in `gstack/`). Ramo `claude/agenti`, HEAD 681740b6 (il convertitore è uguale a 7065644b:
`git diff --stat 7065644b HEAD -- lab/rtl-fpga/fase1/fnxir lab/rtl-fpga/n5-clock/fnxir2` non dà righe).
Correzione: `docs/rtl-fpga/n5-clock/correzione-prova-mirata.patch`, applicata da me con `patch -p1` a una copia
(`git archive HEAD lab/rtl-fpga`) in `/tmp/r64/ramofix`; i 3 file risultano identici byte per byte a quelli di
`/tmp/pm/fix` (`cmp`). Albero del ramo senza correzione: `/tmp/r64/ramo`.

Banco usato per ogni caso: `/tmp/r64/prova.py` = lo stesso codice di `misura_prova_mirata.sh` (copia byte per byte
del file, `@SELF@` sostituito, `prova2.prepara` + `prova2.corsa`, semi 3 e 5, modi v2 e v0, 200 tick attivi), con
l'albero del convertitore come argomento:
`python3 -I /tmp/r64/prova.py ALBERO FILE TOP RESET CLOCK`, dopo `source /home/claude/strumenti/ambiente.sh`.

## Cosa ha verificato / cosa NON ha verificato

Verificato (MISURATO):
- Con la correzione, due design che il convertitore accetta e che danno un valore diverso da Verilator (rilievi 1
  e 2). Il secondo il ramo lo fermava: è la correzione ad aprirlo.
- Con la correzione, senza la variabile `LD_LIBRARY_PATH` di `ambiente.sh`, ogni design si ferma; il ramo lo
  converte uguale a Verilator (rilievo 3).
- `misura_prova_mirata.sh` rifatto con la correzione: 24 casi, stesso testo della parte "correzione preparata" di
  `prova-divisore/controesempi/risultato_prova_mirata.txt` (confronto con `diff`, primi 150 caratteri di ogni riga:
  uguale; 28 corse "0 differenze", 17 fermati, 0 DIFFERENZA).
- `test_converti2.py` con la correzione: "68 su 68 come atteso".
- I numeri di PROVA-MIRATA.md tornano con `fuzz/risultato_prova_mirata.txt`: mem 673/327/0, firmem 168/32/0,
  firmem 64 + registro-array 104, mem 673 registro-array; forme in `mem` 117, 138, 183, 152, 132, 268; in `firmem`
  35 e 45; vicine 290/710/0, bersaglio 56/244/0, bersaglio2 37/163/0; prima (c4d21662) DIVERSI 1 (caso 315) e 2
  (casi 85, 209); fermate di troppo 26 V3, 2 V1, 8 B1; 43 B2 da fermato a uguale; fix3 80/120, 132/68, 66/134;
  1900 casi = 1000+300+300+100+200. Il "134" delle memorie di tipo `bit` non è nel file dei risultati, ma l'ho
  ricontato dagli esiti `esiti/pm_nuovo_mem.jsonl.xz` (casi accettati nel top: logic 137, bit 134, reg 134): torna.
- Tabella 3.3: torna con `risultato_prova_mirata.txt` (parte del ramo e parte della correzione).
- Altre forme provate e trovate senza errore: `__FILE__` (stesso valore nei due strumenti nel banco), macro con
  `//` e `\` di continuazione, argomenti di default, `` `" ``, virgole dentro `{}`/`()` (stesso testo da
  `circt-verilog -E` e `verilator -E`); file con fine riga `\r\n` con macro su più righe e commenti (accettato,
  0 differenze, nessun `\r` da solo nel testo di `-E`); identificatore con escape `\sm[0] ` scritto a pezzi per
  imitare un pezzo di `sm` (la posizione di circt-verilog comincia dal `\`, il registro non viene contato per `sm`;
  in quel caso circt-verilog tiene anche il pezzo costante come registro e il convertitore accetta; il confronto con
  Verilator non si è potuto fare: il banco `verilator.py stato_grezzo` si rompe sul nome con escape, ValueError);
  memoria scritta da un task (fermata, Q5); memoria scritta da più blocchi (fermata, D5).

NON verificato:
- Le corse a caso (mem, vicine, bersaglio, firmem, bersaglio2) non le ho rifatte: ho controllato solo i conti dagli
  esiti salvati.
- Non ho cercato altre differenze fra i preprocessori oltre a quelle elencate sopra (per esempio macro ricorsive,
  `` `undefineall ``, `` `pragma ``).
- `` `ifdef VERILATOR `` con circuiti diversi nei due rami: il convertitore lo accetta (prova `t2_ifdef.v`, uscita
  diversa), ma è un limite già scritto in `RISULTATI-n5.md` ("lì Verilator e circt-verilog simulano chip diversi
  anche senza il convertitore"): non lo conto come rilievo.

## Rilievi

### 1. CRITICO — `` `line `` costruito da un argomento di macro aggira il controllo D2/D6 (anche nel ramo)

Il controllo della correzione (forme_negedge.py) cerca nel testo `` `line ``, ``` `` ``` e `` `include ``. Una
macro con un argomento scritto dopo il backtick (`` `define LA(d) `d 13 "f" 0 `` usata come `` `LA(line) ``)
produce la direttiva `` `line `` senza lasciare nel testo né `` `line `` né ``` `` ```. Entrambi i preprocessori la
eseguono (MISURATO: con `` `define L(d) `d 30 "q.v" 0 `` e `` `L(line) ``, `` `__LINE__ `` dopo vale 30 sia in
`circt-verilog -E` sia in `verilator -E`). È proprio il caso che PROVA-MIRATA.md mette fra i NON verificati
("direttive `` `line `` costruite in un modo che non lascia la parola ... non se ne conosce uno"): esiste.

File di prova (`/tmp/r64/casi/r64_d6_line_da_argomento.v`: è `pm_d6_line_in_macro.v` con le due macro cambiate):

```verilog
`define LA(d) `d 13 "@SELF@" 0
`define LB(d) `d 5 "@SELF@" 0
module s(input clk, input rst_n, input [3:0] x, output [3:0] o);
`LA(line)
  reg [3:0] k = 4'd0;
`LB(line)
  always @(posedge clk or negedge rst_n) if (!rst_n) k <= 4'd0; else k <= x;
  assign o = k;
endmodule
module q(input clk, input rst_n, input [3:0] x, output [3:0] o0, output [3:0] o1);
  wire rst = ~rst_n;
`ifdef VERILATOR
  reg [3:0] k = 4'd0;
`else
  reg [3:0] k = 4'd0;
`endif
  always @(posedge clk or posedge rst) if (rst) k <= 4'd5; else k <= k + x;
  s u(.clk(clk), .rst_n(rst_n), .x(x), .o(o1));
  assign o0 = k;
endmodule
```

Comando: `python3 -I /tmp/r64/prova.py /tmp/r64/ramofix r64_d6_line_da_argomento.v q rst_n clk=2`
(`grep -c '`line\|``' r64_d6_line_da_argomento.v` → 0). Risultato, con la correzione e uguale nel ramo:

```
  seme 3 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x0, verilator 0x5
  seme 3 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x0, verilator 0x5
  seme 5 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x0, verilator 0x5
  seme 5 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x0, verilator 0x5
```

È la stessa uscita di `pm_d6_line_in_macro.v` nel ramo; con la correzione quel file si ferma, questo no.

### 2. CRITICO — nuovo con la correzione: con lo stesso trucco un pezzo costante di una memoria divisa in registri passa

`_posizioni_sicure` (converti.py della correzione) dice "posizioni sicure" se nei file non ci sono `` `line ``,
`` `include `` né ``` `` ```: con `` `L(line) `` (rilievo 1) le posizioni di circt-verilog si spostano su una riga
scelta da chi scrive. `_diviso_per_intero` legge allora, alla posizione del registro senza nome di un'altra
variabile (`zzzzz[1:0]`, scalare con valore iniziale scritto a pezzi), il testo `sm[0][1:0]` di un'altra riga, e
conta quel registro come il pezzo `sm[0][1:0]` che circt-verilog ha sostituito con la costante 1.

File di prova (`/tmp/r64/casi/r64_mem_pezzo_costante_line_da_argomento.v`):

```verilog
`define L(d) `d
module q(input clka, input we, input [7:0] a, input [7:0] b, output [7:0] o0, output [7:0] o1);
  reg [3:0] sm [0:1];
  reg [3:0] zzzzz = 4'd0;
  always @(posedge clka) if (we) begin sm[0][3:2] <= a[3:2]; sm[1] <= a[7:4];
                                       sm[0][1:0] <= 2'd1; end
  always @(posedge clka) begin
`L(line) 6 "@SELF@" 0
                                       zzzzz[1:0] <= b[1:0];
`L(line) 10 "@SELF@" 0
    zzzzz[3:2] <= b[3:2];
  end
  assign o0 = {sm[1], sm[0]};
  assign o1 = {4'd0, zzzzz};
endmodule
```

Registri contati per `sm` (MISURATO con una spia su `_elementi_per_nome`):
`[(4, 'sm[1]'), (2, 'sm[0][3:2]'), (2, 'sm[0][1:0]')]`: il terzo è il registro di `zzzzz[1:0]`.
Comando: `python3 -I /tmp/r64/prova.py ALBERO r64_mem_pezzo_costante_line_da_argomento.v q - clka=2`. Risultato:

```
== ramo
FERMATO: ... (memoria senza valore iniziale che circt-verilog non tiene come memoria: q.sm (e,3:13,3:15)) ...
== ramofix (ramo + correzione)
  seme 3 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x1, verilator 0x0
  seme 3 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x1, verilator 0x0
  seme 5 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x1, verilator 0x0
  seme 5 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x1, verilator 0x0
```

Il ramo lo ferma, la correzione lo accetta con un valore sbagliato in silenzio.

Rimedio possibile (non provato): fermare (o dire "posizioni non sicure" e fermare D2/D6) quando il corpo di un
`` `define `` contiene un backtick seguito da un nome di argomento della macro, oltre a `` `line ``, ``` `` ``` e
`` `include ``; oppure confrontare le righe che `verilator -E` (senza `-P`) segna con `` `line `` con quelle del
file. Ogni rimedio va riprovato con i due file sopra.

### 3. MEDIO — con la correzione ogni design si ferma se manca `LD_LIBRARY_PATH` (il ramo lo converte)

`righe_contate_diverse` lancia `circt-verilog -E` con `subprocess.run` senza l'ambiente che `_esegui` prepara
(`LD_LIBRARY_PATH` con `inst/lib`). Senza `source ambiente.sh` circt-verilog non trova `libz3.so.4` e la conversione
si ferma su ogni design. Il ramo usa solo `_esegui` e converte. PROVA-MIRATA.md non lo dice (la sezione 5 fa
`source ambiente.sh`, quindi le prove del documento non lo vedono).

Prova (`pm_mem_elemento_costante.v`, design giusto, in una shell senza `source ambiente.sh`):

```
--- fix senza ambiente
FERMATO: circt-verilog -E fallito, il fine riga non si può controllare: /home/claude/strumenti/circt/bin/circt-verilog: error while loading shared libraries: libz3.so.4: cannot open shared object file: No such file or directory
--- ramo senza ambiente
  seme 3 modo v2: 0 differenze   (e 0 differenze nelle altre 3 corse)
--- fix con ambiente
  seme 3 modo v2: 0 differenze   (e 0 differenze nelle altre 3 corse)
```

È una fermata con un messaggio, non un valore sbagliato; si toglie usando `_esegui` (o lo stesso `env`) anche lì.

## Risposte alle 3 domande

1. Sì: con la correzione esistono design accettati con un valore diverso da Verilator (rilievi 1 e 2; il 2 è
   aperto dalla correzione).
2. Sì, uno: senza `LD_LIBRARY_PATH` la correzione ferma ogni design che il ramo convertiva (rilievo 3). Nelle
   altre fermate nuove che ho guardato (`` `include ``, ``` `` ```, `\r`, nomi doppi, `` `line `` nei commenti) il
   documento le dice.
3. Sì, i numeri tornano con i file dei risultati (sezione in cima); il 134 si ricava solo dagli esiti, non dal file
   dei risultati.

## Esito

**Non pulito**: 2 CRITICI, 0 ALTI, 1 MEDIO, 0 BASSI provati.
