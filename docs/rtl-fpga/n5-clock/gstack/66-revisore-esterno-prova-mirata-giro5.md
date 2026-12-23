# Revisore esterno, prova mirata, giro 5 (23/12/2026)

Revisore esterno indipendente (un'altra istanza di Claude). Ha ricevuto solo i file e la domanda. Non ha letto gli
altri rapporti in `docs/rtl-fpga/n5-clock/gstack/`.

Domanda: con la correzione `docs/rtl-fpga/n5-clock/correzione-prova-mirata.patch` applicata, esiste un design Verilog
che il convertitore accetta e che dà un valore diverso da Verilator? La correzione ferma design giusti che il ramo
accettava, senza che `PROVA-MIRATA.md` lo dica? I numeri di `PROVA-MIRATA.md` tornano con i file dei risultati?

## Cosa ha verificato / cosa NON ha verificato

Verificato (MISURATO):
- Albero con la correzione: `git archive HEAD lab/rtl-fpga` (HEAD 1344ff69) + `patch -p1` della patch, in
  `/tmp/r66/fixh`. I 3 file cambiati sono identici byte per byte a quelli di `/tmp/pm/fix`. Albero del ramo:
  `/tmp/r66/ramo`.
- Banco: `/tmp/r66/prova.sh`, copia di `misura_prova_mirata.sh` (stesso `prova2.prepara` + `prova2.corsa`, semi 3
  e 5, modi v2 e v0, 200 tick). Controllo del banco: `pm_gen_f0_e_blocco_f_0.v` dà DIFFERENZA con il ramo e si ferma
  con la correzione, come scritto nel documento.
- `test_converti2.py` con la correzione: "risultati: 68 su 68 come atteso".
- Conti di `PROVA-MIRATA.md`, rifatti in modo indipendente dagli esiti `fuzz/esiti/pm_*.jsonl.xz` (un programma
  Python mio, non `analisi_mirata.py`): tornano tutti (dettaglio in fondo).
- La tabella 3.3 torna con `prova-divisore/controesempi/risultato_prova_mirata.txt`.
- Forme provate che la correzione ferma o tratta giuste (nessun rilievo): scrittura di un registro da un task;
  variabile di un package o di `$unit`; blocco generate con nome codificato da Verilator (`g__h` accanto a
  `g___05Fh`: Verilator non codifica il nome del blocco); elemento di memoria scritto con una macro con argomento
  (il registro non si attribuisce, si ferma); caratteri NUL, `\x1a`, NEL, U+2028, `\v`, `\f` dopo un `//` (i due
  preprocessori li trattano uguale); argomenti di macro con virgole fra `{}` e `[]`, commenti, argomento vuoto con
  valore predefinito (uguali); `` `unconnected_drive `` (si ferma); `__LINE__` nel corpo di una macro su più righe
  e fuori dalle macro (uguale).
- Fermate di troppo nuove della correzione: ho letto il codice cambiato (punti 1-10 della sezione 4). Ogni fermata
  nuova che ho trovato è scritta nel documento (nomi con escape, nomi doppi per circt-verilog, moduli `s`/`s_0`,
  ``` `` ``` anche nei commenti, `` `include `` che indica più file o un file che Verilator non legge, macro che
  mette `` ` `` davanti a un argomento, `-D` con `` ` ``, `\r`).

NON verificato:
- Nessuna corsa a caso rifatta (ho rifatto solo i conti dagli esiti salvati).
- Memorie a più dimensioni, in interface, scritte da task: non provate.
- Altre differenze del preprocessore oltre a quelle elencate sopra: non cercate tutte.
- Che i nomi dei moduli con `$` diano lo stesso errore del rilievo 2: non provato con un design (lo dice il
  codice: Verilator codifica anche `$`).

## Rilievi

### Rilievo 1 — CRITICO: `` `__LINE__ `` e `` `__FILE__ `` danno valori diversi da Verilator, accettati in silenzio

circt-verilog e Verilator danno valori diversi alle macro predefinite `` `__LINE__ `` (in una macro con un argomento
su più righe) e `` `__FILE__ `` (circt-verilog scrive il percorso relativo alla cartella corrente, Verilator il
percorso intero). Il convertitore accetta e il valore è diverso. Non è un `` `ifdef VERILATOR ``: è una differenza
fra i due preprocessori su un testo uguale, e dipende proprio dalla posizione nel sorgente.

File `/tmp/r66/casi/c1_line_macro_argomento.v`:

```verilog
`define RIGA(x) `__LINE__
module q(input clka, input we, input [7:0] a, output [7:0] o0, output [7:0] o1);
  reg [7:0] k = 8'd0;
  always @(posedge clka) k <= a;
  assign o0 = k;
  assign o1 = `RIGA(
     0);
endmodule
```

Comando: `bash /tmp/r66/prova.sh fixh casi/c1_line_macro_argomento.v q` (e `ramo`). Risultato, uguale con la
correzione e nel ramo:

```
  seme 3 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o1 diversa: interprete 0x6, verilator 0x7
  seme 3 modo v0: DIFFERENZA: ... interprete 0x6, verilator 0x7
  seme 5 modo v2: DIFFERENZA: ... interprete 0x6, verilator 0x7
  seme 5 modo v0: DIFFERENZA: ... interprete 0x6, verilator 0x7
```

Causa, vista con i due preprocessori: `circt-verilog -E` scrive `L = 4;` e `verilator -E` scrive `L = 5;` sullo
stesso file (la riga dove la chiamata comincia per circt-verilog, quella dove finisce per Verilator).

File `/tmp/r66/casi/c4_file.v`:

```verilog
module q(input clka, input we, input [7:0] a, output [7:0] o0, output [7:0] o1);
  localparam integer N = $bits(`__FILE__) / 8;
  reg [7:0] k = 8'd0;
  always @(posedge clka) k <= a;
  assign o0 = N;
  assign o1 = k;
endmodule
```

Risultato (cartella corrente `/tmp/r66`), uguale con la correzione e nel ramo:

```
  seme 3 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x14, verilator 0x1d
  (4 corse su 4)
```

`circt-verilog -E` scrive `"pp/f.v"`, `verilator -E` scrive `"/tmp/r66/pp/f.v"` per lo stesso file. Il valore del
convertitore cambia anche con la cartella da cui lo si lancia.

Stessa forma nel ramo: sì, sbaglia uguale (non è stata aperta dalla correzione).

### Rilievo 2 — CRITICO: il nome del modulo codificato da Verilator porta il controllo dei registri sul modulo sbagliato

`_contesto` e `_nomi_moduli` usano `origName` del MODULE. Per un modulo Verilator lo codifica come per le variabili
(`k__x` -> `k___05Fx`, MISURATO nell'albero `--json-only`: `k__x k___05Fx`, `k___05Fx k___05F_05Fx`). La correzione
è passata a `name` per le variabili (punto 5), non per i moduli. Così il registro senza valore iniziale del modulo
`k__x` si cerca nel hw.module `@k___05Fx`, che è un altro modulo dell'utente con un registro `k`: si trova, e il
registro tolto da circt-verilog passa.

File `/tmp/r66/casi/c2_modulo_nome_codificato.v`:

```verilog
module q(input clka, input we, input [7:0] a, output [7:0] o0, output [7:0] o1);
  wire [3:0] y0, y1;
  k__x u0(.clka(clka), .we(we), .x(a[3:0]), .y(y0));
  k___05Fx u1(.clka(clka), .x(a[7:4]), .y(y1));
  assign o0 = {y1, y0};
  assign o1 = a;
endmodule
module k__x(input clka, input we, input [3:0] x, output [3:0] y);
  reg [3:0] k;
  always @(posedge clka) if (we) k <= 4'd6;
  assign y = k;
endmodule
module k___05Fx(input clka, input [3:0] x, output [3:0] y);
  reg [3:0] k = 4'd0;
  always @(posedge clka) k <= x;
  assign y = k;
endmodule
```

Comando: `bash /tmp/r66/prova.sh fixh casi/c2_modulo_nome_codificato.v q` (e `ramo`). Risultato, uguale con la
correzione e nel ramo:

```
  seme 3 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x6, verilator 0x0
  seme 3 modo v0: DIFFERENZA: ... interprete 0x6, verilator 0x0
  seme 5 modo v2: DIFFERENZA: ... interprete 0x6, verilator 0x0
  seme 5 modo v0: DIFFERENZA: ... interprete 0x6, verilator 0x0
```

Controprova: se anche il registro di `k___05Fx` è senza valore iniziale (`/tmp/r66/casi/n1_modulo_codificato.v`),
il controllo lo cerca in `@k___05F_05Fx`, che non c'è, e si ferma ("registro senza valore iniziale tolto da
circt-verilog: k___05F_05Fx.k"). Il messaggio stesso mostra il nome codificato. È lo stesso tipo di errore di
`pm_nome_codificato.v` (giro 3), ma sul nome del modulo.

Stessa forma nel ramo: sì, sbaglia uguale.

Effetto secondario (non è un valore sbagliato): ogni modulo con `__` o `$` nel nome e un registro senza valore
iniziale si ferma per sbaglio, perché il nome codificato non è nel MLIR. Succede anche nel ramo.

## Domande 2 e 3

Fermate di troppo nuove non scritte nel documento: non ne ho trovate. Ogni fermata nuova che ho letto nel codice
della patch è nella sezione "NON verificato" o nella sezione 4 di `PROVA-MIRATA.md`.

Numeri: tornano. Li ho ricontati caso per caso dagli esiti salvati:
- `nuovo`: mem 673/327/0, firmem 168/32/0, vicine 290/710/0, bersaglio 56/244/0, bersaglio2 37/163/0.
- `vecchio`: vicine 1 DIVERSO; bersaglio 2 DIVERSI.
- Da `vecchio` a `nuovo`: vicine, 28 casi da uguale a fermato (26 V3 e 2 V1) e il DIVERSO (V1) fermato; bersaglio,
  8 casi da uguale a fermato e 2 DIVERSI fermati (tutti B1).
- Da `nuovo` a `fix`: bersaglio2, 43 casi da fermato a uguale (B2); vicine, bersaglio, mem (300) e firmem (100):
  nessun esito cambia (solo il testo di alcune fermate).
- `fix3` e `fix4`: b2 80/120, mem 132/68, vicine 66/134; da `fix` a `fix3` e da `fix3` a `fix4` nessun esito cambia.

Nota bassa, non contata come rilievo: nella tabella 3.3 la riga `pm_gen_f0_e_blocco_f_0.v` del ramo dice
DIFFERENZA. Nel file dei risultati è "copertura dei nomi sotto il 100% (H5)" e non un valore diverso. È comunque una
differenza vista dal banco.

## Esito

**Non pulito**: 2 CRITICI provati (rilievi 1 e 2). Tutti e due sbagliano anche nel ramo. Nessun ALTO, MEDIO o BASSO.
