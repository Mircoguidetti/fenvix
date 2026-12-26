> **Ventiseiesima lettura del giro 12 (26/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `d89bdff4`. I rilievi sono corretti dopo questa lettura (che cosa resta è in `CONSEGNA.md`, causa 166). Circuiti: `lab/rtl-fpga/traduttore-radice/casi/round12/pass26/reviewer_c/`, righe con il valore giusto in `casi/tables/r26_c.txt`.

NON PULITO: 1 CRITICO, 3 ALTI, 0 MEDI, 1 BASSO, 4 AVVISI

Lettore C (trasversale), 26ª lettura del giro 12, 26/12/2026. Cartella `/tmp/rev_g26_c`. Metodo: "regola per posto", metà tempo sul nucleo, metà su `standard.py`.
Tutti i comandi partono con `source /tmp/rev_g26_c/env.sh`. I circuiti sono in `findings/`.
Il codice originale si prova da `repo/lab/rtl-fpga/tr_orig/front` (copia non toccata). In `repo/lab/rtl-fpga/traduttore-radice/front/netlist.py` c'è invece una riga cambiata da me, come prova della correzione di C1.

| n. | voto | cosa | circuito | uscita del giudice |
|---|---|---|---|---|
| C1 | CRITICO | `@(posedge clk iff X)` dove X legge un clock, anche attraverso un latch: quel clock viene buttato e X resta fermo | `ii4.sv`, `iff2.sv` | `different`, nessun avviso |
| A1 | ALTO | `{<<N{x}}` con N più largo di x: tutti i modelli di Verilator perdono bit, noi no; nessun avviso | `sl4.sv`, `st3.sv` | `different`, nessun avviso |
| A2 | ALTO | lettura oltre la fine in un posto fisso, divisione per un filo fermo a 0, o `0 ** -1`, dentro `* 0`, `% 1`, `x - x`, `x ^ x`, `x == x`: due risposte senza avviso | `rd0.sv`, `ro0.sv` | `unwarned` |
| A3 | ALTO | numero diviso 0 (o numero con cifre x) confrontato con un valore più stretto che passa da un `?:` fermo: due risposte senza avviso | `ri1.sv`, `ri7.sv` | `unwarned` |
| B1 | BASSO | avviso falso su `z[3][7:4] <= b[3:0]` | `pf1.sv` | valore giusto, avviso di troppo |
| AVV1 | AVVISO | pezzo intero di un vettore con segno, calcolato prima del circuito (localparam, `generate`, larghezza...): manca l'avviso | `pi1.sv` | uguale |
| AVV2 | AVVISO | `(n ==? r) -> 0`: manca l'avviso di `==?` | `wi1.sv` | uguale |
| AVV3 | AVVISO | due istanze con `#(3)` e `#(32'd3)`: Verilator ne fa una sola; manca l'avviso | `tw2.sv` | uguale |
| AVV4 | AVVISO | filo senza guida letto solo nella condizione `iff`: manca l'avviso | `un1.sv` | uguale |

## C1 - CRITICO: la condizione `iff` che legge un clock

`ii4.sv`, progetto a latch a due fasi; i fronti di `en` e `clk` non cadono mai insieme, quindi non c'è corsa:
```
logic qual; always_latch if (en) qual = f;
always_ff @(posedge clk iff qual) q <= a;
```
Comandi (da `repo/lab/rtl-fpga/tr_orig/front`):
```
FRONT_PLAIN=all python3 -I check.py /tmp/rev_g26_c/findings/ii4.sv ii4 - clk=4,en=4@1
  DIFFERENZA tick 4: register ii4.q: ours 0x0, Verilator 0x2 / register ii4.qual: ours 0x0, Verilator 0x1 (211 in all)
FRONT_PLAIN=all python3 -I check.py /tmp/rev_g26_c/findings/iff2.sv iff2 - clk=4@1,en=2
  DIFFERENZA tick 0: register iff2.q: ours 0x54, Verilator 0x0 (381 in all)
```
Siamo diversi da ogni modello di Verilator, e nessun avviso lo dice.
Stesso errore con la condizione dentro una struct, un filo, una funzione, con `or`, con `edge` e per una memoria: `iff1`, `iff3`, `k2`, `k6`-`k10`, `s3`, `ii2`, `ii3`.
Esce solo quando chi traduce dice che `en` è un clock. Con i clock trovati da soli `en` è un ingresso normale e il risultato è uguale a Verilator.

Causa: `Netlist.read_inputs` (`netlist.py`, riga 1741) cerca chi legge un ingresso solo nelle uscite e nel corpo dei processi. La condizione `iff` non è guardata, quindi `prepare()` crede che il clock non serva a nessuno e lo tiene fermo.
È la stessa classe dell'errore corretto dopo la 25ª lettura; il generatore `idle` non scrive mai un `iff`.

Come correggere (provato): aggiungere alla lista di partenza le variabili lette dalle condizioni.
```
*(self.g.nodes[i][3][0] for x in self.senses.values() if x.condition is not None for i in self.g.support(x.condition) if self.g.nodes[i][0] in ("ref", "aref"))
```
Con questa riga `iff1`-`iff3`, `k2`, `k6`-`k10`, `s3`, `ii2`-`ii4` diventano `same`, e circa 400 circuiti a caso con clock e latch non danno differenze. L'elenco dei circuiti noti con questa riga non l'ho rifatto. Conviene aggiungere `iff` al generatore `idle`.

## A1 - ALTO: `{<<N{x}}` con N più largo di x

`sl4.sv`: `assign z = {<<36{a}};` con `a` di 20 bit. Un pezzo più largo di tutto il valore lo lascia com'è (standard 11.4.14).
```
check.py findings/sl4.sv sl4 - clk=2   ->  output z: ours 0x7d0dd, Verilator 0xd (237 in all)
check.py findings/st3.sv st3 - clk=2   ->  output y: ours 0x8680, Verilator 0x280 (230 in all)
```
Il nostro valore è quello dello standard. Verilator sbaglia in tutti i modelli quando `x` cambia, ma dà il valore giusto quando è una costante (`sl1.sv`): sono due risposte, senza avviso.
Succede quando N è più largo di x e il resto di N diviso 32 (fino a 32 bit) o diviso 64 (da 33 a 64 bit) è più piccolo della larghezza: 33 e 40 su 9 bit, 65, 70 e 96 su 35 bit. Succede anche con un tipo al posto del numero: `{<<T{x}}` con T di 40 bit (`sl2.sv`). Oltre 64 bit, e con N fino alla larghezza, va bene.
Le righe 22 e 3428 della tabella del progetto `casi/tables/r25_c.txt` hanno lo stesso errore: `table.py` non le confronta con i modelli.

Causa: `VL_STREAML_III` in `verilated_funcs.h` (circa riga 2045) fa una maschera che ricomincia da capo; il suo commento dice che N non deve superare la larghezza. `cxx.py` non conosce questo caso; il valore nasce in `execute.py`, riga 305 circa.
Come correggere: in `cxx.py`, un avviso per `STREAML` con N più largo del valore.

## A2 - ALTO: lettura oltre la fine o divisione per 0, dove il valore "non conta"

`rd0.sv`: `wire [7:0] c = 8'h1; assign o3 = (c[c -: 8] * 8'd0) ^ 8'd1;`
```
FRONT_PLAIN=all check.py findings/rd0.sv rd0 - clk=2
  DUE RISPOSTE SENZA AVVISO: output o3: ours 0x0, Verilator 0x1 (300 in all)
```
Il Verilator normale dà 0, come noi; quello con `-O0` dà 1. Uguale con `% 8'd1` (`rc0`, `rd16`, `rb2`) e con `c[c -: 8] - c[c -: 8]` (`rd2`).
Lo stesso succede senza letture, con `wire [7:0] k0 = 0;`:
```
ro0:  o1 = ((8'd3/k0) * 8'd0) + 8'd1            -> ours 0x0, Verilator 0x1 (300), unwarned
ro3:  o1 = ((8'd3/k0) - (8'd3/k0)) + 8'd1       -> ours 0x0, Verilator 0x1 (300), unwarned   (rp1: uguale con ^)
ro4:  o1 = ((8'(k0 ** -1)) * 8'd0) + 8'd1       -> ours 0x0, Verilator 0x1 (300), unwarned
ro7:  o1 = {8{((8'd3/k0) == (8'd3/k0))}}        -> ours 0x0, Verilator 0xff (300), unwarned
```
Nella lettura oltre la fine, con `/`, `% 3`, `*` per altri numeri e `**` l'avviso "bits read past the end of a vector" c'è. Trovato dal generatore `tools/gen_f.py`, seme 1550310130.

Causa: qui nessuno dei due alberi ha più la lettura (`-O0` toglie `x * 0`, l'altro ha già messo x), quindi `Netlist.unfolded` conta zero perdite. L'ultima rete, `standard.still` (`standard.py`, riga 1481), guarda solo posizioni che sono un numero, non un filo che non cambia mai; per le divisioni guarda solo `x / x` e `0 / x`, e per la potenza niente.
Come correggere (non provato): in `still`, prendere anche le posizioni fatte di variabili, ogni divisione e ogni potenza, e tenere solo quelle dove i fili non cambiano mai e il valore cade nel caso dubbio (posto oltre la fine, divisore 0, base 0).

## A3 - ALTO: numero diviso 0, o con cifre x, confrontato con un valore più stretto

`ri1.sv`, con `v` di 4 bit: `wire z = 0; assign o1 = (8'd3 / 8'd0) > (z ? 4'd5 : v);`
`ri7.sv`: lo stesso con `8'hxx` al posto della divisione.
```
FRONT_PLAIN=all check.py findings/ri1.sv ri1 - clk=2
  DUE RISPOSTE SENZA AVVISO: output o1: ours 0x1, Verilator 0x0 (300 in all)
FRONT_PLAIN=all check.py findings/ri7.sv ri7 - clk=2
  DUE RISPOSTE SENZA AVVISO: output o1: ours 0x1, Verilator 0x0 (300 in all; NOTE a comparison ... for Verilator and here those digits are 0)
```
Uguale con `/` e `%`, con `==`, `!=`, `<`, `>`, `>=`, a 8, 40 e 70 bit, e con un `localparam` a 0 (`ri0`-`ri9`, `rj0`-`rj3`, `rk3`). Trovato dal generatore, seme 1550310108.
In `ri7` l'avviso c'è, ma dice "those digits are 0", e qui è falso: con 0 il confronto `>` non sarebbe mai vero, e noi diamo 1.
La sezione 3 del piano dice che dove lo standard dà x "qui c'è di solito 0", senza un avviso per ognuno. Non dice però che due Verilator danno due risposte, e questo il giudice lo conta come errore.

Causa: `still` guarda una divisione solo se il divisore contiene una variabile (riga 1485); nessuno guarda un confronto fra un numero con cifre x e un valore più stretto.
Come correggere (non provato): dare l'avviso a due risposte quando in un confronto un lato è un numero con cifre x, o diviso 0, e l'altro è più stretto.

## B1 - BASSO: avviso falso

`pf1.sv`: `logic [3:0][7:0] z; always_ff @(posedge clk) z[3][7:4] <= b[3:0];` è tutto dentro, e il valore è giusto (0 differenze). Esce però l'avviso "a write at a number on some bits of a vector that are not all inside of it".
Causa: in `standard.partly` / `begins` / `span` la costante `3'h4` è letta come -4. Non nasconde differenze: è un avviso senza variabili. Correzione: tagliare la costante alla sua larghezza quando non viene da una sottrazione.

## AVVISI (Verilator e noi uguali, lo standard dice un altro valore, nessun avviso)

- **AVV1** `pi1.sv`: `localparam logic signed [1:0][7:0] V = 16'h8001; localparam int W = V[1:0];`. L'avviso c'è nel circuito, ma manca in localparam, `generate if`, limite di un `for` di generate, larghezza, tabella `'{}`, parametro di istanza, campo di struct, costante di package, funzione costante e in una divisione (`t/n1.txt` righe 32-34; `t/n6.txt` righe 1-4 e 8-10).
- **AVV2** `wi1.sv`: `(n ==? r) -> 0` e `(n inside {r}) -> 1'b0` danno 0 dove lo standard dà 1 (`t/n4.txt` riga 10).
- **AVV3** `tw2.sv`: `q #(3) a1` e `q #(32'd3) a2` con `parameter P = 1` senza tipo. Verilator fa un modulo solo e vince il segno della prima: `v` vale 1, con Icarus 0. Vale anche per interfacce, classi e `defparam` (`t/n8.txt` riga 20, `t/n9.txt` riga 1, `t/n10.txt` righe 2, 3, 5, 11, 12).
- **AVV4** `un1.sv`: `wire nc; initial q = 5; always @(posedge clk iff !nc) q <= q + 1;`. Per lo standard `q` resta 5, qui conta. `Netlist.undriven` guarda i processi e non le loro condizioni `iff`: stessa dimenticanza di C1. Attraverso una porta (`un2.sv`) l'avviso c'è.

## Cosa ho verificato / cosa NON ho verificato

**Verificato** (sempre con `FRONT_PLAIN=all`, cioè anche contro `-O0`, dove non dico altro)
- 361 circuiti scritti a mano (`b/*.txt`), molti con più combinazioni di clock: clock fermati, latch, contatori a cascata, reset fatti dentro, memorie con due porte e valori iniziali, cicli di logica, `=` nei processi con clock, funzioni e task, scritture gerarchiche, `bind`, package, interfacce, unioni, tre stati, nomi strani, conti larghi, potenze, spostamenti. Nessuna differenza oltre ai rilievi qui sopra e alle fermate della sezione 3.
- Circuiti a caso, con generatori miei (`tools/gen_c`, `gen_d`, `gen_e`, `gen_f`): circa 1.120. I soli due casi cattivi sono quelli di A2 e A3. Gli ultimi 400 di `gen_f`: 348 uguali, 46 due risposte con avviso, 5 fermate, 1 senza riferimento.
- Circuiti a caso dei generatori del progetto, con ingressi dichiarati come clock (`tools/moreclk.py`, circa 600): 392 uguali, 22 due risposte, 13 in parte, 108 fermate; gli altri non hanno dato un confronto. Nessun "diverso" e nessun "senza avviso".
- La maggior parte dei circuiti a caso è girata con la riga di correzione di C1 già dentro. Gli esempi di C1, A1, A2 (`rd0`), A3 (`ri1`, `ri7`), AVV4 e B1 li ho rifatti sul codice originale.
- Tabelle: circa 330 righe mie (`t/n1`-`t/n11`). Quelle del progetto le ho confrontate con tutti i modelli di Verilator per le parti 1-7 di 8, e la parte 0 solo in parte (ogni file aveva al massimo 120 secondi: dove non bastavano, le ultime righe non sono provate): differenze solo sulle righe di A1. Alcuni gruppi di righe non hanno riferimento perché il modello di Verilator si ferma.
- Tempi: circa 40 famiglie di circuiti, anche per `doubts()`, che `scale.py` non misura. Niente di lento nel codice comune.
- Icarus su circa 65 miei file: differenze solo al tempo 0, su x e nelle corse, più `tw2` (AVV3).
- Documenti: i numeri "49 famiglie" e "sedici tipi" sono giusti.

**NON verificato**
- L'elenco dei circuiti noti, ChiBench (da 4.000 in poi non l'ho mai aperto) e i chip interi: non li ho fatti girare, come chiesto.
- Che la correzione di C1 non rompa un circuito noto: va rifatto l'elenco.
- Le correzioni proposte per A1, A2, A3 e B1: non le ho provate. Per A2 e A3 la causa viene dalla lettura del codice e, per `rd0`, da una stampa di quello che trovano `unfolded` e `still` (`tools/a2.py`).
- Quanto spesso queste forme escono nel codice vero: non l'ho misurato. A1, A2 e A3 mi sembrano rare; C1 richiede un `iff` e più di un clock dichiarato.
- Gli altri generatori del progetto a lungo.

