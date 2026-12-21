# Giro 13, revisore esterno nuovo del codice N5

- Chi sono: un'istanza di Claude separata (Opus 5.5), revisore esterno. Ho ricevuto solo i file e la domanda, non le conclusioni di chi ha scritto il codice. Non ho usato skill gstack.
- Data: 21/12/2026
- Bersaglio: `git diff 01063dc8 87351feb` (con più attenzione `45a03b22..87351feb` e `1d63612f..87351feb`): `lab/rtl-fpga/fase1/fnxir/converti.py` (`colonna_del_nome`, `_inserisci_iniziali`, `copie_con_zeri`), `fnxir2/forme_negedge.py`, `fnxir2/test_converti2.py`, `fuzz/fuzz_n5.py`, `fuzz/fuzz_nomi.py`, `prova-divisore/controesempi/`, `RISULTATI-n5.md`, `PROGETTO-n5.md`, `FNX-IR-v2.md`.
- **Esito: NON PULITO. 2 CRITICI, 0 ALTI, 0 MEDI, 0 BASSI.** Due design validi, accettati dal convertitore di 87351feb, che danno valori diversi da Verilator (0x4 contro 0x0 al tick attivo 0). Non sono nuovi di 87351feb: c'erano già con 45a03b22 (giro 11) e 1d63612f (giro 12).

## Cosa ha verificato / cosa NON ha verificato

Verificato (comandi eseguiti, file in `/tmp/r52/`):
- Le 13 prove `v_*` del giro 12 con `misura_giro13.sh` e il convertitore di 87351feb: tutte e 13 fermate dal convertitore, come scrive RISULTATI-n5 (`/tmp/r52/misura13.txt`).
- I numeri della tabella del giro 13 in RISULTATI-n5 §9, letti dai file `fuzz/esiti/*giro13*.jsonl.xz`: 156/1844, 143/1857, 175/1825, 170/830, 194/806, 49/423/528: tutti uguali. Anche "253 casi accettati giusti da 1d63612f oggi si fermano", "19 nella prova grande (11 dalla sonda, 8 per D2/D6)", "nessun caso accettato oggi era fermato dal giro 12" e "50 casi del seme 1 con solo nomi semplici, tutti accettati e uguali": giusti.
- Tab prima della dichiarazione: Verilator conta il tab come una colonna; il convertitore scrive lo 0 giusto (0 differenze, `/tmp/r52/t1/q.v`).
- CIRCT e Verilator seguono tutti e due la direttiva `` `line `` per le posizioni (MLIR `q.v:2:13` per il registro di `q` in R1): le chiavi di D2/D6 restano uguali fra i due; con due registri sulla stessa chiave `forme_negedge` mette insieme i blocchi e `_sorgente_negedge` chiede che siano tutti buoni (più fermate, non meno). Non ho trovato un modo di aggirare D2/D6.
- Prova a caso mirata nuova: `fuzz_nomi.py 300 5003 2` (seme nuovo 5003) con il convertitore di 87351feb: 300 casi, 67 accettati uguali, 233 fermati, 0 diversi, 0 errori (16 minuti, 2 processi). Questa prova non ha forme con `` `line `` o macro su più righe, quindi non vede R1 e R2.

NON verificato:
- Non ho rifatto `test_converti2.py` (63 casi), `test_forme`, i test della fase 1, PicoRV32 né la prova grande `fuzz_n5.py`.
- Non ho cercato altri casi con `` `include `` a metà riga o `` `line `` che punta a un altro file dato.
- Le pagine del piano e i documenti fuori dal bersaglio.

## Rilievo 1 (CRITICO): direttiva `` `line `` che riporta la dichiarazione su un'altra riga dello stesso file: lo 0 va sul registro di un altro modulo

Causa (letta nel codice e misurata): `copie_con_zeri` prende riga e colonna dall'albero di Verilator; con `` `line N "file" `` Verilator (e CIRCT) numerano le righe dopo la direttiva a partire da N. `colonna_del_nome` guarda solo la riga del file vero con quel numero: se lì, alla stessa colonna, c'è lo stesso nome intero senza commenti né backtick prima, accetta. Lo `initial t = 0;` finisce dopo la dichiarazione di `s.t` (riga 2), il registro `q.t` è segnato "azzerato" e non passa dalla sonda; circt-verilog lo sostituisce con 4.

Verilator dà per `q.t` la posizione `f,2:13,2:14` (riga 2 = dichiarazione di `s.t`), misurato con `verilator --json-only`.

File `/tmp/r52/R1_line.v` (la direttiva usa il percorso vero del file; per rifarlo altrove cambiare il percorso):
```verilog
module s(input clk, input [3:0] x, output [3:0] y);
  reg [3:0] t;
  always @(posedge clk) t <= x;
  assign y = t;
endmodule
module q(input clk, input c, input [3:0] x, output [3:0] o0, output [3:0] o1);
  s u(.clk(clk), .x(x), .y(o1));
`line 2 "/tmp/r52/l1/q.v" 0
  reg [3:0] t;
  always @(posedge clk) if (c) t <= 4'd4;
  assign o0 = t;
endmodule
```
(provato come `/tmp/r52/l1/q.v`)

Validità: `verilator --lint-only -Wall q.v` → solo `DECLFILENAME` (nome del file), nessun errore; `circt-verilog --ir-hw q.v` → va.

Comando: `source /home/claude/strumenti/ambiente.sh; /tmp/r52/prova.sh /tmp/r52/l1/q.v` (`prova.sh` è la stessa parte Python di `misura_giro13.sh`: `prova2.prepara([f], "q", ["clk=2"])`, `prova2.corsa` nei modi v2 e v0, semi 3 e 5, 200 tick attivi, confronto stretto).

Risultato con 87351feb:
```
  seme 3 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x4, verilator 0x0
  seme 3 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x4, verilator 0x0
  seme 5 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x4, verilator 0x0
  seme 5 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x4, verilator 0x0
```
Stesso risultato (4 differenze) con `FNX_CONVERTI` = converti.py di 1d63612f e di 45a03b22. Con 01063dc8 (prima del metodo degli 0) si ferma ("registro senza valore iniziale tolto da circt-verilog: q.t"). Quindi è nato al giro 10 con le copie con gli zeri, non è nuovo di 87351feb.

## Rilievo 2 (CRITICO): registro dichiarato da una macro su più righe: la colonna di Verilator cade prima del backtick e lo 0 va sulla variabile di un blocco generate

Causa (misurata): per la seconda riga del corpo di una macro (dopo `\`), Verilator dà la riga dove si usa la macro e la colonna della riga del corpo, cioè una colonna che può stare **prima** del backtick sulla riga vera. Il controllo `"`" not in riga[:colonna]` allora passa. Se lì c'è lo stesso nome intero (qui `t` di un blocco generate sulla stessa riga), `colonna_del_nome` accetta, lo `initial t = 0;` va dopo `reg [3:0] t;` dentro il blocco `g` (azzera `g.t`), e `q.t` (segnato azzerato) resta senza 0: circt-verilog lo sostituisce con 4.

Verilator dà per i due `t` la stessa posizione `e,4:30,4:31` (misurato con `verilator --json-only`).

File `/tmp/r52/R2_macro_due_righe.v` (provato come `/tmp/r52/m2/q.v`):
```verilog
`define DUE reg [3:0] a; \
                   reg [3:0] t;
module q(input clk, input c, input [3:0] x, output [3:0] o0, output [3:0] o1);
  if (1) begin : g reg [3:0] t; always @(posedge clk) t <= x; end `DUE
  always @(posedge clk) a <= x;
  always @(posedge clk) if (c) t <= 4'd4;
  assign o0 = t;
  assign o1 = g.t ^ a;
endmodule
```
Validità: `verilator --lint-only -Wall q.v` → nessun avviso; `circt-verilog --ir-hw q.v` → va.

Comando: `/tmp/r52/prova.sh /tmp/r52/m2/q.v 1` (confronto delle sole uscite: con il confronto stretto il banco si ferma per H5, "mancano in Verilator ['g.t']", come per `v_a4` e `v_r4` di `misura_giro13.sh`).

Risultato con 87351feb:
```
  seme 3 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x4, verilator senza --public-flat-rw 0x0
  seme 3 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x4, verilator senza --public-flat-rw 0x0
  seme 5 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x4, verilator senza --public-flat-rw 0x0
  seme 5 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x4, verilator senza --public-flat-rw 0x0
```
Stesso risultato con 1d63612f e 45a03b22: non è nuovo di 87351feb.

Frasi dei documenti che con questo non sono vere:
- RISULTATI-n5.md, "NON verificato": "dal giro 13 ogni ... macro prima del nome sulla stessa riga e ogni nome dichiarato con escape o da una macro (la colonna di Verilator non si può usare) ... Restano al controllo del giro 9 (sonda)": qui il nome è dichiarato da una macro, la colonna si usa e il registro non va alla sonda.
- FNX-IR-v2.md §4: "la colonna di Verilator ... si usa solo se prima di lei la riga non ha ... backtick, e se lì c'è il nome intero": è quello che fa il codice, ma l'idea che questo basti a trovare la dichiarazione vera non regge (R1, R2).

Voto: i due rilievi sono risultati sbagliati in silenzio su design validi, la cosa che la prova N5 deve escludere; forme poco comuni (direttiva `` `line `` sullo stesso file, macro su più righe con lo stesso nome prima del backtick, colonne allineate), ma valide per i due strumenti. Per questo CRITICO, come il rilievo analogo del giro 12.

Una strada possibile (non provata da me): dopo aver trovato la colonna, controllare che la dichiarazione trovata sia davvero quella del registro, per esempio che nessun'altra variabile dell'albero di Verilator abbia la stessa posizione e che nel file vero non ci siano `` `line `` né `\` di fine riga in un `` `define `` usato sulla riga; altrimenti niente 0 e decide la sonda.

## Conteggio

Giro 13, revisore esterno: CRITICI 2 (R1, R2; c'erano già prima di 87351feb), ALTI 0, MEDI 0, BASSI 0. **NON PULITO.**
