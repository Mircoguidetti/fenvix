# Giro 12, revisore esterno nuovo del codice N5

- Chi sono: un'istanza di Claude separata (Opus 5.5), senza skill gstack; ho ricevuto solo i file del repository e la
  domanda, non le conclusioni di chi ha scritto il codice.
- Data: 21/12/2026.
- Bersaglio: `git diff 01063dc8 1d63612f` (soprattutto `git diff 45a03b22 1d63612f`) su
  `lab/rtl-fpga/fase1/fnxir/converti.py`, `lab/rtl-fpga/fase1/prova_pico.py`, `lab/rtl-fpga/n5-clock/`
  (`fnxir2/forme_negedge.py`, `fnxir2/test_converti2.py`, `fuzz/`, `prova-divisore/controesempi/`),
  `docs/rtl-fpga/n5-clock/RISULTATI-n5.md`, `docs/rtl-fpga/n5-clock/PROGETTO-n5.md`,
  `docs/rtl-fpga/contratti/FNX-IR-v2.md`. Ramo `claude/agenti`, commit 1d63612f.
- Nessun file del repository modificato; file di lavoro in `/tmp/r50` (controesempi in `/tmp/r50/ce/`).

## Esito: NON PULITO

1 CRITICO, 0 ALTI, 0 MEDI, 0 BASSI provati.

Il rilievo è nuovo in 1d63612f: i convertitori di 45a03b22 e di 01063dc8 fermano gli stessi design.

## Cosa ha verificato / cosa NON ha verificato

Verificato (MISURATO, con il convertitore di 1d63612f, Verilator e circt-verilog così come sono):
- Ho letto il diff di `converti.py` (`testo_pulito`, `colonna_del_nome`, `_inserisci_iniziali`, `_fine_istruzione`,
  il ripiego senza copie in `mlir_da_verilog`) e di `forme_negedge.py`.
- **Trovato un design valido accettato con valori diversi da Verilator** (rilievo 1), in 6 varianti (5 con il
  confronto stretto di `prova2.py`, 1 con il confronto delle sole uscite). Le varianti passano per lo 0 nelle copie
  (modo `initial` e modo "dichiarazione") e per la sonda. Ho scritto le copie con lo 0 per vedere dove finisce.
- Rifatto `misura_giro12.sh` (13 controesempi `w_*`) con il convertitore di oggi: righe uguali a quelle salvate in
  `risultato_giro12.txt` (`diff` vuoto, a parte una riga vuota). 11 accettati con 0 differenze, `w_d4_d6` e
  `w_d4b_d6` fermati per D6: come scrive RISULTATI-n5.md.
- Ricontati dai file salvati i numeri dei documenti: test_converti2 61 su 61, di cui 25 accettati e 36 fermati
  (`risultato_test_converti2.txt`); forme 800 corse e 0 fermate (`risultato_test_forme.txt`); prova a caso del giro
  12: seme 1 181/1819, seme 2 162/1838, 45a03b22 2/162/1836; 78 = 40+38, 88 = 45+43, 45 = 29+16; 17 = 181 − 164.
  Tutti uguali ai documenti.
- Prova a caso nuova con il seme 9137 (150 casi, grammatica del giro 12, `fuzz_n5.py 150 9137 1`): 15 accettati
  uguali, 135 fermati, 0 diversi, 0 errori. Il generatore non produce identificatori con escape né macro che danno il
  nome di un registro, quindi non può trovare il rilievo 1.
- Verilator conta una tabulazione come una colonna (provato) e conta bene le colonne dopo un attributo `(* *)`
  (provato). Un commento `/* */` invece vale una colonna sola (provato: `v` a 3:17 invece di 3:25).

NON verificato:
- Non ho rifatto `prova_pico.py`, lo sha256 del `.fnx` di PicoRV32, i 621.533 cicli, 2×PicoRV32, i test della fase 1
  e le corse della prova a caso salvate (semi 1 e 2): ho ricontato solo i file salvati.
- Non ho rifatto `test_converti2.py` né `test_forme`: ho letto solo i file dei risultati.
- In `forme_negedge.py` lo stesso ripiego di `colonna_del_nome` può dare la chiave di una variabile a un'altra con lo
  stesso nome (per esempio `\b ` e `g.b`). Ho visto solo che in quel caso le forme si sommano: il controllo diventa
  più stretto, non più largo. Non ho cercato un caso che aggiri D2/D6.

## Rilievo 1 — CRITICO (nuovo in 1d63612f): lo 0 si scrive su un'altra occorrenza del nome, e il registro risulta "azzerato" senza esserlo

**Causa (codice).** `colonna_del_nome` (converti.py, nuova in 1d63612f) prende la colonna di Verilator solo se sulla
riga pulita c'è il nome intero lì. Altrimenti cerca il nome nella riga pulita e accetta la prima occorrenza, se ce
n'è una sola. Ma il nome dichiarato può non essere scritto alla lettera sulla riga:
- un identificatore con escape uguale a un nome semplice: `\u ` è lo stesso identificatore di `u` per lo standard.
  `testo_pulito` lo cancella, e la ricerca esclude ciò che segue `\`;
- un nome dato da una macro: `` `U ``.

In questi casi l'unica occorrenza alla lettera di `u` sulla riga è un'altra cosa: un uso in un ramo `generate`
spento, il nome di un attributo `(* u *)`, una variabile omonima in un blocco generate. Il convertitore ci scrive
` = 0` o `initial u = 0;` e mette il registro fra gli "azzerati". Così il registro non va più alla sonda
(`registri_diversi_da_zero`), mentre circt-verilog lo sostituisce con la costante 4 (`if (c) u <= 4`). Verilator
(copia 0) dà 0. Nella sonda la stessa ricerca mette `initial u = ...` nel ramo spento: le sonde 1 e 0 vedono tutte e
due il registro sparito, e la regola "si accetta se sparisce anche lì" lo accetta (variante r5).

45a03b22 e 01063dc8 chiedevano il nome alla colonna esatta di Verilator (`righe[r][col:col+len] == testo`), quindi
la voce andava alla sonda, che fermava. Il ripiego è nuovo in 1d63612f.

Validità dei design: tutti passano `verilator --lint-only -Wno-fatal` senza errori e `circt-verilog --ir-hw` (riga
`circt_ok` sotto).

### Controesempio principale: `/tmp/r50/ce/r1_esc_genmorto.v`

```verilog
module q(input clk, input c, input [3:0] x, output [3:0] o0, output [3:0] o1);
  reg [3:0] \u ; if (0) begin : g wire [3:0] w; assign w = u; end
  reg [3:0] p = 4'd0;
  always @(posedge clk) begin if (c) u <= 4'd4; p <= p + x; end
  assign o0 = u; assign o1 = p;
endmodule
```

Comandi (dalla radice del repo, dopo `source /home/claude/strumenti/ambiente.sh`):

```
$ verilator --lint-only -Wno-fatal /tmp/r50/ce/r1_esc_genmorto.v   # nessun errore
$ circt-verilog --ir-hw /tmp/r50/ce/r1_esc_genmorto.v >/dev/null && echo circt_ok
circt_ok
$ python3 -I lab/rtl-fpga/n5-clock/fnxir2/prova2.py /tmp/r50/ce/r1_esc_genmorto.v --top q --clock clk=2 --tick 200 --semi 3,5
q: clock {'clk': (2, 0)}, periodo comune 2, 1 tick attivi, contatore 0 bit
  seme 3 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x4, verilator 0x0
  seme 3 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x4, verilator 0x0
  seme 5 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x4, verilator 0x0
  seme 5 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x4, verilator 0x0
```

Dove finisce lo 0 (chiamate dirette a `valori_iniziali_non_supportati` e `copie_con_zeri` di 1d63612f):

```
azzerare [('u', 'e,2:13,2:15', 'initial')]
messe ['u'] mancate []
  reg [3:0] \u ; if (0) begin : g wire [3:0] w; assign w = u; initial u = 0; end
```

L'`initial` è nel ramo `if (0)`, che non viene elaborato, e `u` è contato fra i registri azzerati.

Con i convertitori vecchi (`git archive <commit> lab/rtl-fpga/fase1/fnxir | tar -x -C /tmp/r50/vecchio_<commit>`,
caricati con `FNX_CONVERTI` dal programma `/tmp/r50/prova_con.py`, uguale al blocco Python di `misura_giro12.sh`):

```
== 45a03b22
ERRORE del convertitore: costrutto che circt-verilog 1.165 traduce in modo diverso da Verilator e dallo standard (registro senza valore iniziale tolto da circt-verilog: q.u (e,2:13,2:15)): ...
== 01063dc8
ERRORE del convertitore: ... (registro senza valore iniziale tolto da circt-verilog: q.u (e,2:13,2:15)): ...
```

### Variante r6, senza generate (modo "dichiarazione", `always_ff`): `/tmp/r50/ce/r6_esc_attributo.sv`

```systemverilog
module q(input clk, input c, input [3:0] x, output [3:0] o0, output [3:0] o1);
  (* u, keep *) logic [3:0] \u ;
  logic [3:0] p = 4'd0;
  always_ff @(posedge clk) if (c) u <= 4'd4;
  always @(posedge clk) p <= p + x;
  assign o0 = u; assign o1 = p;
endmodule
```

```
circt_ok
$ python3 -I .../prova2.py /tmp/r50/ce/r6_esc_attributo.sv --top q --clock clk=2 --tick 200 --semi 3
  seme 3 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x4, verilator 0x0
  seme 3 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x4, verilator 0x0
copia scritta: [('u', 'e,2:29,2:31', 'dichiarazione')] messe ['u']
  (* u = 0, keep *) logic [3:0] \u ;
45a03b22: ERRORE del convertitore: ... (registro senza valore iniziale tolto da circt-verilog: q.u (e,2:29,2:31)) ...
```

Lo ` = 0` è finito nell'attributo: `(* u = 0 *)` è un attributo valido, quindi circt-verilog accetta la copia e il
ripiego senza copie non scatta.

### Variante r2, nome da una macro: `/tmp/r50/ce/r2_macro_genmorto.v`

```verilog
`define U u
module q(input clk, input c, input [3:0] x, output [3:0] o0, output [3:0] o1);
  reg [3:0] `U; if (0) begin : g wire [3:0] w; assign w = u; end
  reg [3:0] p = 4'd0;
  always @(posedge clk) begin if (c) u <= 4'd4; p <= p + x; end
  assign o0 = u; assign o1 = p;
endmodule
```

```
circt_ok
  seme 3 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x4, verilator 0x0
  seme 3 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x4, verilator 0x0
  seme 5 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x4, verilator 0x0
  seme 5 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x4, verilator 0x0
copia: [('u', 'e,3:13,3:14', 'initial')] messe ['u']
  reg [3:0] `U; if (0) begin : g wire [3:0] w; assign w = u; initial u = 0; end
45a03b22: ERRORE del convertitore: ... (registro senza valore iniziale tolto da circt-verilog: q.u (e,3:13,3:14)) ...
```

### Variante r3, modo "dichiarazione" in un ramo spento: `/tmp/r50/ce/r3_esc_ff.sv`

```systemverilog
module q(input clk, input c, input [3:0] x, output [3:0] o0, output [3:0] o1);
  logic [3:0] \u ; if (0) begin : g wire [3:0] w; assign w = (u); end
  logic [3:0] p = 4'd0;
  always_ff @(posedge clk) if (c) u <= 4'd4;
  always @(posedge clk) p <= p + x;
  assign o0 = u; assign o1 = p;
endmodule
```

```
circt_ok
  seme 3 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x4, verilator 0x0
  seme 3 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x4, verilator 0x0
  seme 5 modo v2: DIFFERENZA: ... interprete 0x4, verilator 0x0
  seme 5 modo v0: DIFFERENZA: ... interprete 0x4, verilator 0x0
copia: [('u', 'e,2:15,2:17', 'dichiarazione')] messe ['u']
  logic [3:0] \u ; if (0) begin : g wire [3:0] w; assign w = (u = 0); end
45a03b22: ERRORE del convertitore: ... (registro senza valore iniziale tolto da circt-verilog: q.u (e,2:15,2:17)) ...
```

### Variante r4, blocco generate vivo con una variabile omonima: `/tmp/r50/ce/r4_esc_genvivo.v`

```verilog
module q(input clk, input c, input [3:0] x, output [3:0] o0, output [3:0] o1);
  reg [3:0] \u ; if (1) begin : g reg [3:0] u;
    always @(posedge clk) u <= u + x;
  end
  always @(posedge clk) if (c) u <= 4'd4;
  assign o0 = u; assign o1 = g.u;
endmodule
```

Con il confronto stretto `prova2.py` si ferma sulla copertura dei nomi (H5: `mancano in Verilator ['g.u']`, banco e
non convertitore). Per questo ho confrontato le sole uscite, come fa `misura_giro12.sh` per `w_a3d_esc.v`
(`/tmp/r50/solo_uscite.py`, stesso codice: `P.prepara`, `P.prepara_senza_pfrw`, `P.corsa_senza_pfrw`):

```
$ python3 -I /tmp/r50/solo_uscite.py /tmp/r50/ce/r4_esc_genvivo.v 3,5
  seme 3 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x4, verilator senza --public-flat-rw 0x0
  seme 3 modo v0: DIFFERENZA: ... interprete 0x4, verilator senza --public-flat-rw 0x0
  seme 5 modo v2: DIFFERENZA: ... interprete 0x4, verilator senza --public-flat-rw 0x0
  seme 5 modo v0: DIFFERENZA: ... interprete 0x4, verilator senza --public-flat-rw 0x0
45a03b22: ERRORE del convertitore: ... (registro senza valore iniziale tolto da circt-verilog: q.u (e,2:13,2:15)) ...
```

Qui lo 0 di `u` (modulo) va su `g.u`: le due voci finiscono nello stesso punto, l'inserimento si fa una volta sola
e tutte e due risultano "messe".

### Variante r5, strada della sonda (porta scritta da `always_ff`, a cui lo 0 non si dà): `/tmp/r50/ce/r5_sonda_porta_ff.sv`

```systemverilog
module q(input clk, input c, output logic [3:0] \u , output [3:0] o1); if (0) begin : g wire [3:0] w; assign w = u; end
  logic [3:0] p = 4'd0;
  always_ff @(posedge clk) if (c) u <= 4'd4;
  always @(posedge clk) p <= p + 4'd1;
  assign o1 = p;
endmodule
```

```
circt_ok
$ python3 -I .../prova2.py /tmp/r50/ce/r5_sonda_porta_ff.sv --top q --clock clk=2 --tick 200 --semi 3
  seme 3 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita u diversa: interprete 0x4, verilator 0x0
  seme 3 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): uscita u diversa: interprete 0x4, verilator 0x0
45a03b22: ERRORE del convertitore: ... (registro senza valore iniziale tolto da circt-verilog: q.u (e,1:49,1:51)) ...
```

La sonda di `registri_diversi_da_zero` usa lo stesso `_inserisci_iniziali`: l'`initial u = type(u)'(1);` va nel
ramo spento, il registro sparisce con il valore 1 e con il valore 0, e il punto 3 lo accetta.

### Perché è CRITICO, e cosa dice dei documenti

- È un risultato sbagliato in silenzio su un design valido: il caso che il convertitore non deve mai dare. È nuovo
  rispetto ai due convertitori di prima, che fermavano.
- Le forme sono rare: un identificatore con escape uguale a un nome semplice, o il nome dato da una macro, più
  un'altra occorrenza alla lettera dello stesso nome sulla stessa riga. Ma sono Verilog valido, e r6 non ha bisogno
  di generate.
- Le frasi dei documenti del bersaglio non sono vere per questi casi (stessa causa, non lo conto come rilievo a
  parte):
  - `FNX-IR-v2.md` scrive "provati `//`, `/* */` e identificatori con escape", e anche "altrimenti il nome deve
    comparire una volta sola sulla riga pulita, se no lo 0 non si scrive (resta la sonda)". Qui il nome compare una
    volta, lo 0 si scrive nel posto sbagliato e la sonda viene saltata.
  - `RISULTATI-n5.md` mette fra i casi senza 0 solo "un commento `/* */` o una macro prima del nome sulla stessa riga
    quando il nome compare più di una volta sulla riga".
- Direzione di correzione (mia proposta, non provata): nel ripiego accettare l'occorrenza trovata solo se è davvero
  la dichiarazione. Per esempio richiedere che sulla riga vera (non pulita) alla colonna trovata ci sia il nome, e
  che prima della colonna di Verilator non ci sia né `\` né `` ` ``. Altrimenti lasciare la voce alla sonda, e nella
  sonda non accettare con il punto 3 quando l'inserimento non ha cambiato il testo elaborato.

## Riepilogo

| Voto | Numero | Rilievi |
|---|---|---|
| CRITICO | 1 | 1: lo 0 (e la sonda) su un'altra occorrenza del nome quando il nome dichiarato non è scritto alla lettera (identificatore con escape, macro); 6 varianti accettate con 0x4 contro 0x0 al tick attivo 0, tutte fermate da 45a03b22 |
| ALTO | 0 | |
| MEDIO | 0 | |
| BASSO | 0 | |

**Esito: NON PULITO** (1 critico, 0 alti, 0 medi, 0 bassi).
