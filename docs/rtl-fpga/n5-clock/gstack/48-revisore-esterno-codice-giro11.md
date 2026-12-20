# Giro 11, revisore esterno del codice N5

Sono un'istanza di Claude separata e ho ricevuto solo i file e la domanda. Non ho letto gli altri rapporti in
`gstack/` né la memoria del progetto. Data: 20/12/2026.

Bersaglio: `git diff 01063dc8 45a03b22` su `lab/rtl-fpga/fase1/fnxir/converti.py`, `lab/rtl-fpga/fase1/prova_pico.py`,
`lab/rtl-fpga/n5-clock/`, `docs/rtl-fpga/n5-clock/RISULTATI-n5.md`, `PROGETTO-n5.md` e
`docs/rtl-fpga/contratti/FNX-IR-v2.md`. Ho guardato con più attenzione la parte cambiata dopo 67a7938c
(`_fine_istruzione`, `posizioni_vere`, `_colonna_vera`, la mappa di `copie_con_zeri`). HEAD = 76ba3209: sui percorsi
del bersaglio non cambia niente rispetto a 45a03b22.
I convertitori di prima sono stati estratti con `git archive` in `/tmp/r48/g10` (67a7938c) e `/tmp/r48/g9`
(01063dc8). I file di prova sono in `/tmp/r48/t/`. Lo script del confronto è `/tmp/r48/bin/prova.sh FILE oggi|g10|g9
[argomenti]`: è `prova2.py` con `FNX_CONVERTI`, come `misura_giro11.sh`, con 200 tick attivi, semi 1 e 2, modi v2 e v0.

## Cosa ha verificato / cosa NON ha verificato

Verificato:
- MISURATO: `misura_giro11.sh` con il convertitore di oggi e con quello di 67a7938c dà gli stessi esiti scritti in
  `risultato_giro11.txt` e in RISULTATI-n5 (sezione 5). Con 67a7938c, z_t1, z_t5, z_t6, z_c1, z_c6, z_t7 (seme 1) e
  z_t14 sono diversi da Verilator, mentre z_t8, z_t9 e z_n1 si fermano per D2. Con oggi, i 5 casi con un commento e i
  3 in discesa danno 0 differenze; z_t7 si ferma per la sonda, z_t14 si ferma per D6, e il messaggio di z_t17 cita il
  file dell'utente.
- MISURATO: `test_converti2.py` dà "56 su 56 come atteso". L'uscita è uguale a `risultato_test_converti2.txt`, a parte
  i nomi delle cartelle temporanee.
- MISURATO: PicoRV32. `converti.py` produce un `.fnx` con sha256 `42c73f10…0c44` e 148 registri. `prova_pico.py`
  confronta 621.533 cicli uguali, il firmware risponde "ok" e la lista dei nomi mai confrontati è quella dichiarata.
  Quindi "6 registri in più" (148 − 142) è confermato.
- MISURATO: 2×PicoRV32, solo seme 1 (modi v2 e v0, 1000 tick attivi, maschera P1): 0 differenze, 296 registri,
  2 memorie, maschera su 298 nomi. Sono gli stessi numeri del documento.
- MISURATO: i tre file `fuzz/esiti/*giro11*.jsonl.xz` danno i numeri della tabella della sezione 9: 0/173/1827,
  9/162/1829 e 0/146/1854.
- MISURATO, prova a caso con un seme nuovo: `fuzz_n5.py 400 4811 1` con il convertitore di oggi. Esito: 0 accettati
  DIVERSI, 30 accettati uguali, 370 fermati, 0 errori.
- MISURATO, prova a caso con la sonda forzata: ho usato una copia di `converti.py` in `/tmp/r48/ss` che non scrive lo
  0 nel modo "initial". In pratica simula un `` ` `` in ogni dichiarazione, così tutto passa dalla sonda. Comando:
  `fuzz_n5.py 400 4812 1`. Esito: 0 DIVERSI, 22 accettati uguali, 378 fermati. Sulle forme della prova a caso la
  sonda non sbaglia.
- MISURATO: le prove mirate qui sotto, ognuna con oggi, 67a7938c e 01063dc8.

NON verificato:
- `test_forme.py` (704 × 400 tick), la tabella dei costi (`risultato_misura_t7.txt`), le corse di prova a caso da
  2000 casi, 2×PicoRV32 con i semi 2 e 3, e i test interi della fase 1 (`risultato_t8_test_fase1.txt`).
- Colonne in byte contro caratteri con lettere accentate prima del nome sulla stessa riga: ho letto il codice ma non
  l'ho misurato.

## Rilievi

### 1. ALTO: un `;` dentro un commento `/* */` prima della dichiarazione, sulla stessa riga, mette ancora lo 0 nel commento (differenza silenziosa)

La causa è misurata. Verilator conta un commento `/* … */` come un solo carattere quando calcola la colonna. Le prove
sono gli alberi `_albero_dei_file` dei file reali:
- `b2_mix.sv`, riga `  logic [3:0] a, /* ; */ b;`: Verilator dà a `b` la colonna 20, ma la colonna vera è 26.
- `e2_ml.v`: `t` 13 contro 30 (dopo un commento su due righe), `u` 15 contro 22, `w` 32 contro 46.

`_inserisci_iniziali` controlla solo due cose: che a quella colonna ci sia il nome e che dopo non ci sia una lettera.
Non controlla il carattere prima, e non controlla se la posizione è dentro un commento. Se il commento contiene il
nome proprio a quella colonna, la voce viene "trovata" dentro il commento. Allora `_fine_istruzione` parte da dentro
il commento senza saperlo, trova il `;` del commento e ci mette `initial t = 0;`. Nel modo "dichiarazione" il
` = 0` finisce dentro il commento allo stesso modo. In tutti e due i casi la variabile conta come azzerata, quindi
non passa dalla sonda. Un caso naturale è una dichiarazione vecchia lasciata in commento sulla stessa riga.

`/tmp/r48/t/c1_comm.v`:
```verilog
module q(input clk, input c, output [3:0] o0, output [3:0] o1);
  /*reg [3:0] t;*/ reg [3:0] t;
  reg [3:0] p = 4'd0;
  always @(posedge clk) begin if (c) t <= 4'd4; p <= p + 4'd1; end
  assign o0 = t; assign o1 = p;
endmodule
```
La copia scritta dal convertitore (vista con `/tmp/r48/bin/spia.py`) è
`  /*reg [3:0] t; initial t = 0;*/ reg [3:0] t;`, con messe `['t']` e mancate `[]`. Nel MLIR resta solo il registro
`p`, perché circt-verilog sostituisce `t` con 4.

Comando: `/tmp/r48/bin/prova.sh /tmp/r48/t/c1_comm.v oggi|g10|g9`
- oggi (45a03b22): `seme 1 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x4,
  verilator 0x0`. Lo stesso succede con il seme 1 modo v0 e con il seme 2 nei due modi.
- 67a7938c: stessa differenza, 0x4 contro 0x0 al tick attivo 0, nelle 4 corse.
- 01063dc8: si ferma ("registro senza valore iniziale tolto da circt-verilog: q.t").
- Controllo `c1b_spazi.v`, con il commento sostituito da spazi: oggi 0 differenze nelle 4 corse.

Variante `always_ff`, modo "dichiarazione", in `/tmp/r48/t/c2_ff.sv` (`/*logic [3:0] t;*/ logic [3:0] t;` con
`always_ff @(posedge clk) if (c) t <= 4'd4;`). Oggi e 67a7938c danno 0x4 contro 0x0 al tick attivo 0 nelle 4 corse;
01063dc8 si ferma.

C'era già con 67a7938c, non con 01063dc8. Questo smentisce in parte due frasi. FNX-IR-v2.md dice: "Fino al giro 10
un `;` dentro un commento metteva l'`initial` nel commento (risultato sbagliato) …: corretti al giro 11". RISULTATI-n5
dice che commenti e stringhe sono riconosciuti nel cercare la fine della dichiarazione: la ricerca parte da una
posizione che può già essere dentro un commento.

### 2. MEDIO: un identificatore con escape che contiene `//` fa saltare il vero `;` (differenza silenziosa nuova del giro 11)

`_fine_istruzione` prende il `//` di `\k//x` per l'inizio di un commento e salta il resto della riga. Lo 0 finisce
allora dopo il primo `;` della riga dopo, che qui è dentro un blocco generate con una sua `t`. La `t` di fuori conta
come azzerata ma non lo è.

`/tmp/r48/t/a3d_esc.v`:
```verilog
module q(input clk, input c, output [3:0] o0, output [3:0] o1);
  localparam [3:0] \k//x = 4'd0;
  reg [3:0] t, y = \k//x ;
  generate if (1) begin : g
  reg [3:0] t;
  always @(posedge clk) t <= t + 4'd1;
  end endgenerate
  always @(posedge clk) if (c) t <= 4'd4;
  assign o0 = t; assign o1 = g.t ^ y;
endmodule
```
Nella copia `initial t = 0;` sta dopo `reg [3:0] t;` dentro `g`, con messe `['g.t', 't']`. Nel MLIR c'è solo il
registro `g.t`.

`prova2.py` qui non arriva al confronto per un limite del banco che c'era già. `verilator.py` `stato_grezzo` si
ferma con `ValueError: invalid literal for int() with base 16: ''` sul nome con `//`. Per questo ho confrontato solo
le uscite, senza `--public-flat-rw`, con `prova2.prepara_senza_pfrw` e `corsa_senza_pfrw` (script
`/tmp/r48/bin/uscite.py CONVERTI.py FILE`):
- oggi: `seme 1 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x4, verilator senza
  --public-flat-rw 0x0`. Lo stesso nelle 4 corse.
- 67a7938c: `0 differenze sulle uscite` nelle 4 corse. Il codice vecchio prendeva il primo `;` della stessa riga, che
  qui era quello giusto.
- 01063dc8: si ferma ("registro senza valore iniziale tolto … q.t").

È nuovo di 45a03b22. Il voto è MEDIO perché servono un identificatore con escape che contiene `//` dopo il nome e una
variabile con lo stesso nome nell'istruzione dopo. Se invece il `;` saltato porta dentro un blocco `always`,
circt-verilog dà un errore di sintassi e la conversione si ferma.

### 3. MEDIO: fermate sbagliate quando il primo `;` dopo una porta ANSI non è la fine dell'intestazione, con un messaggio che dà la colpa al file dell'utente

Per una porta `output reg` scritta in un blocco con fronte, `initial o = 0;` va dopo il primo `;` che segue il nome.
Questo produce codice non valido in due casi provati.

`/tmp/r48/t/a6b_timeunit.sv` (SystemVerilog valido: circt-verilog e Verilator lo accettano):
```systemverilog
module q(input clk, input c, output reg [3:0] o);
  timeunit 1ns; timeprecision 1ps;
  always @(posedge clk) if (c) o <= o + 4'd1;
endmodule
```
- oggi: `ERRORE del convertitore: circt-verilog è fallito (1): ../../../tmp/r48/t/a6b_timeunit.sv:2:12: error: time
  scale declaration must come before all other items in scope`. Il file dell'utente alla riga 2 è giusto: l'errore è
  della copia. Dal giro 11 `posizioni_vere` scrive il nome del file vero, quindi il messaggio sembra un errore
  dell'utente.
- 67a7938c: si ferma con lo stesso errore, ma citando la cartella `fnx_zeri_…`.
- 01063dc8: accettato, 0 differenze nelle 4 corse.

`/tmp/r48/t/a7_bits.sv` (`output reg [3:0] o, input [$bits(struct packed {logic a; logic b;})-1:0] s`): `initial`
finisce dentro la struct della porta dopo. Oggi e 67a7938c si fermano con 8 errori di sintassi "nel file
dell'utente"; 01063dc8 lo accetta con 0 differenze nelle 4 corse.

Questo c'è da 67a7938c, cioè dal giro 10, e non c'era con 01063dc8. Non è una differenza silenziosa, ma è una fermata
sbagliata su codice valido, con un messaggio che indica un errore inesistente nel file dell'utente.

### 4. MEDIO: D6 aggirato dalla colonna di Verilator dopo un commento `/* */` (differenza silenziosa che c'era già, `forme_negedge.py` non cambiato)

È lo stesso fenomeno del rilievo 1 (Verilator conta il commento come un carattere), ma in `forme_negedge.py`. La
chiave è (file, riga, colonna di Verilator) e viene confrontata con la colonna vera di CIRCT. Dopo un commento sulla
stessa riga, la colonna di Verilator di una variabile `w` può coincidere con la colonna vera di un registro `b`. Allora
`b` riceve le forme di `w`.

`/tmp/r48/t/d4_d6.sv`: riga 4 = commento di 84 caratteri, poi `reg [3:0] b = 4'd0;`, poi sulla stessa riga un
`always @(posedge clk or negedge rst_n) begin : blk automatic logic [3:0] w; …`. `b` è scritto con
`always @(posedge clk or posedge rst)` e `wire rst = ~rst_n`, cioè la forma che D6 deve fermare. File intero (il
commento è `/*`, 80 `x`, `*/`):
```systemverilog
module q(input clk, input rst_n, input [3:0] x, output [3:0] o0, output [3:0] o1);
  wire rst = ~rst_n;
  reg [3:0] k = 4'd0;
  /*xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx*/ reg [3:0] b = 4'd0; always @(posedge clk or negedge rst_n) begin : blk automatic logic [3:0] w; if (!rst_n) begin w = 4'd0; k <= w; end else begin w = x; k <= w; end end
  always @(posedge clk or posedge rst) if (rst) b <= 4'd5; else b <= b + x;
  assign o0 = b; assign o1 = k;
endmodule
```
- oggi: `--reset rst_n` dà `DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x0, verilator
  0x5` nelle 4 corse.
- 01063dc8: stessa differenza, quindi c'era già.
- Controllo `d4b_d6.sv` (commento sostituito da spazi): oggi si ferma per D6, come deve.

Contraddice la docstring di `forme_negedge.py` ("se le posizioni non coincidono … la conversione si ferma (mai
accettata in silenzio)"). Il voto è MEDIO perché la forma è molto artificiale: serve un commento lungo e un blocco con
una variabile `automatic` sulla stessa riga della dichiarazione. Il rilievo è fuori dalla parte cambiata, ma la causa
è la stessa del rilievo 1. Una correzione che riporti le colonne di Verilator a quelle vere, o che rifiuti le righe con
un `/*` prima del nome, chiuderebbe tutti e due.

## Prove (comandi)

- Ambiente: `source /home/claude/strumenti/ambiente.sh`.
- Confronti: `/tmp/r48/bin/prova.sh /tmp/r48/t/FILE oggi|g10|g9 [--clock clk=2 --reset rst_n]`.
- Copie e voci: `python3 -I /tmp/r48/bin/spia.py FILE`.
- Solo uscite: `python3 -I /tmp/r48/bin/uscite.py CONVERTI.py FILE`.
- Colonne di Verilator: `converti._albero_dei_file([FILE], 'q', ())` e poi `loc` dei nodi VAR.
- Prove a caso: `/tmp/r48/fz/s4811/esiti.jsonl` e `/tmp/r48/fz/ss4812/esiti.jsonl`.

Idee di correzione, non provate:
- In `_inserisci_iniziali`, rifiutare (cioè passare alla sonda) una voce se la colonna data da Verilator cade dentro
  un commento o una stringa, scandendo la riga dall'inizio con lo stato dei commenti delle righe prima; oppure se il
  carattere prima del nome è una lettera.
- In `_fine_istruzione`, riconoscere gli identificatori con escape (`\` fino allo spazio).
- Per le porte ANSI, mettere `initial` dopo il `)` che chiude l'intestazione e prima di `timeunit`/`timeprecision`,
  oppure passarle alla sonda se dopo l'intestazione c'è un `timeunit`.

## Esito

**NON PULITO**: 0 critici, 1 alto, 3 medi, 0 bassi, tutti provati.
- ALTO 1: c'era già con 67a7938c, non con 01063dc8.
- MEDIO 2: nuovo in 45a03b22.
- MEDIO 3: c'è da 67a7938c.
- MEDIO 4: c'era già anche con 01063dc8.

Le misure dei documenti che ho rifatto (controesempi del giro 11, test 56/56, PicoRV32 con sha, 148 registri e
621.533 cicli, 2×PicoRV32 seme 1, tabelle della prova a caso) sono confermate.
