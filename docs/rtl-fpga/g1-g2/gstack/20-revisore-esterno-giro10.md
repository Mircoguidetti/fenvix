# G1-G2, revisore esterno, giro 10 (22/12/2026)

Sono un revisore esterno indipendente (un'altra istanza di Claude). Ho ricevuto solo i file e la domanda, non le
conclusioni di chi ha scritto il codice. Non ho letto la revisione gstack di questo giro. Ho letto il rapporto del
revisore esterno del giro 9 (`18-revisore-esterno-giro9.md`) solo per non rifare le sue prove. Ho rivisto
`lab/rtl-fpga/g1-g2/` al commit 7453f5fa: `git diff 7453f5fa --stat` su `g1-g2`, `fase1` e `fase2` è vuoto. Ho
guardato soprattutto `genera.py`, `programma.py`, `guscio_comune.cpp`, `prova_vecchio.sh` e `RISULTATI.md`.
Domanda: il guscio generato è giusto, e `RISULTATI.md` dice il vero?

Le mie prove sono in `/home/claude/agw/rev-g12-est10/`:
- `prova.sh NOME CHIP TOP BANCO` (copiato da quello del giro 9, cambia solo la cartella). Genera il guscio con
  `genera.py --verilog`. Poi costruisce con Verilator 5.054 il chip e il guscio con lo stesso banco e le stesse opzioni
  di `prova_vecchio.sh` (`--binary --x-initial 0 --x-assign 0`). Alla fine confronta le tracce con `cmp`;
- `c/tb.sv`: un banco con 300 fronti. `d` cresce di 37 a ogni discesa del clock e `en` cambia. Ogni riga dice i valori
  presi al fronte e q dopo il fronte;
- `dump.py`: mostra i nodi SEL dell'albero di Verilator (`--json-only`), cioè quello che legge `controlla_albero`;
- chip e banchi sono in `c/`, i risultati in `o/NOME/` (`genera.log`, `t-rtl.txt`, `t-gus.txt`, `gen/c.fnx`).

Non ho cambiato nessun file del repository, tranne questo rapporto. Ho cancellato le cartelle `obj-*`.

## Esito: NON PULITO

0 CRITICO, 2 ALTO, 0 MEDIO, 0 BASSO, tutti e due provati (sotto).

## Rilievi

### A1 (ALTO): un indice che esce sempre o a volte, ma che Verilator ha già tagliato nell'albero, passa `controlla_albero` e il guscio dà valori diversi senza dire niente

`RISULTATI.md` dice: "G1 calcola il valore più grande e più piccolo dell'indice [...] e si ferma se il pezzo può
uscire". La correzione del giro 9 legge l'indice nell'albero di `--json-only`. Ma Verilator, in quell'albero, ha già
ristretto l'indice al numero di bit che servono al vettore (3 bit per 8 bit). Quando l'indice è un `{...}` o una somma
con una costante, Verilator butta via i bit alti e l'albero mostra un indice che non può uscire. Così il controllo non
vede niente. Il convertitore non dice niente anche lui (`rapporto del convertitore: letto; [...] niente che vada
diverso`).

Prova 1, lettura (`c/o10.v`, porte `d[7:0]`, `en`, `q[7:0]`):

```
always @(posedge clk) q <= {7'b0, d[{en, d[6:4]}]};
```

`./prova.sh o10 c/o10.v c c/tb.sv` → `genera rc=0`, `TRACCE DIVERSE`, 76 righe diverse su 301. Prima riga diversa:

```
fronte 6: d=ee en=1 -> q: 01   (chip in Verilator)
fronte 6: d=ee en=1 -> q: 00   (guscio)
```

Il calcolo: l'indice è {1, d[6:4]} = {1, 110} = 14, fuori dagli 8 bit. Verilator lo taglia a 3 bit (6) e legge
d[6] = 1 (0xee = 1110 1110): esce 01. Il FNX-IR dà 0 per ogni indice da 8 in su: esce 00. Per lo standard il valore
sarebbe X. Nell'albero di Verilator (`dump.py c/o10.v c`) l'indice del SEL è già `d[6:4]` (SEL di 3 bit da `3'h4`):
`en` non c'è più.

Prova 2, scrittura (`c/o11.v`):

```
always @(posedge clk) begin v[{en, d[6:4]}] <= d[0]; q <= v; end
```

`./prova.sh o11 c/o11.v c c/tb.sv` → `genera rc=0`, `TRACCE DIVERSE`, 295 righe diverse su 301:

```
fronte 2: d=5a en=1 -> q: 08   (chip in Verilator)
fronte 2: d=5a en=1 -> q: 80   (guscio)
```

Il calcolo per il fronte 1 (d = 0x35, en = 1; q mostra v un fronte dopo): l'indice è {1, 011} = 11, fuori misura.
Per lo standard non si scrive niente e v resta 00. Verilator scrive v[3] = d[0] = 1, quindi 08. Il FNX-IR
(`o/o11/gen/c.fnx`, `%10 = mux 3 %7 %8 %9` con %9 = 7 quando en = 1) scrive il bit 7, quindi 80. Escono tre valori
diversi, e il guscio è diverso anche dallo standard. Qui non scatta nemmeno la regola H6-bis del convertitore.

Altre forme con la stessa causa, tutte con `genera rc=0` e tracce diverse (151 righe su 301):
- `c/o7.v`: `v[d[2:0] + 4'd8]` (l'indice va da 8 a 15, sempre fuori). Nell'albero c'è solo `d[2:0]`;
- `c/o8.v`: `v[{1'b1, d[2:0]}]` (sempre fuori);
- `c/o3.v`: `reg [15:8] v; v[d[2:0] + 6'd40]` (sempre fuori). Nell'albero c'è `EXTEND(d[2:0])`.

Controprove, che si fermano come devono:
- `c/o9.v`: lo stesso indice passato da un filo `wire [3:0] i` si ferma con `(0, 15)`;
- `c/o4.v`: `reg [15:8] v; v[d[2:0]]` si ferma con `(-8, -1)`.

Quindi il buco c'è solo quando Verilator riesce a semplificare l'espressione dell'indice.

Perché è ALTO: sono valori diversi in silenzio, nella stessa classe che la correzione del giro 9 dice di aver chiuso.
E `v[{a, b}]` con un indice composto è una forma comune. La frase di `RISULTATI.md` ("si ferma se il pezzo può uscire")
per questi chip non è vera.

Cosa suggerisco (non fatto): guardare la larghezza dell'indice com'è scritto nel sorgente, prima del taglio di
Verilator. Per esempio dall'albero di un passo prima, o confrontando la larghezza dell'espressione dell'indice con
quella del SEL. Oppure cercare nel FNX-IR la forma con cui CIRCT ferma l'indice: `mux(c, extract, const)` su uno
spostamento, la stessa che il convertitore riconosce in `_indice_ristretto`. Aggiungere `o10` e `o11` alle prove.

### A2 (ALTO): l'attributo `(* full_case *)` cambia il FNX-IR: quando nessun caso va bene, il guscio prende l'ultimo caso, il chip no

`RISULTATI.md` dice: "Gli attributi `(* full_case, parallel_case *)` di PicoRV32 Verilator non li controlla e G1 non
li ferma". È vero che Verilator non li controlla. Ma il convertitore (CIRCT) li usa come fa la sintesi: con
`full_case`, l'ultimo caso diventa quello che vale quando nessun altro va bene. In simulazione, invece (chip in
Verilator e IEEE 1800 §12.5), quando nessun caso va bene non si scrive niente. Il guscio quindi dà valori diversi in
silenzio, sulla forma che PicoRV32 usa in 10 punti (`picorv32.v` r. 402, 1251, 1268, 1485, 1627, 1836, ...).

Prova 1 (`c/a10.v`), la forma "valore prima, poi `case (1'b1)`":

```
always @* begin w = 8'h00; (* parallel_case, full_case *) case (1'b1) d[0]: w = 8'h11; d[1]: w = 8'h22; endcase end
always @(posedge clk) q <= w;
```

`./prova.sh a10 c/a10.v c c/tb.sv` → `genera rc=0`, `rapporto del convertitore: letto; [...] niente che vada
diverso`, `TRACCE DIVERSE`, 76 righe diverse su 301:

```
fronte 0: d=10 en=0 -> q: 00   (chip in Verilator)
fronte 0: d=10 en=0 -> q: 22   (guscio)
```

Il calcolo: d[1:0] = 00, quindi nessun caso va bene e w resta 8'h00 (lo dice anche lo standard). Il FNX-IR
(`o/a10/gen/c.fnx`) è `%8 = mux 8 %5 %6 %7` con %5 = (d[0] == 1), %6 = 0x11, %7 = 0x22, cioè `w = d[0] ? 11 : 22`.
Lo `w = 8'h00` è sparito.

Prova 2 (`c/a9.v`, registro che deve tenere il valore):

```
always @(posedge clk) (* full_case, parallel_case *) case (1'b1) d[0]: q <= 8'h11; d[1]: q <= 8'h22; d[2]: q <= 8'h33; endcase
```

→ `genera rc=0`, 38 righe diverse su 301. Al fronte 0 (d = 0x10, d[2:0] = 000) il chip tiene q = 00 e il guscio dà
33. Al fronte 8 (d = 0x38) il chip tiene 11 e il guscio dà 33.

Prova 3 (`c/a5.v`, `(* full_case *) case` con due casi uguali, 2'd1 → 22 e 2'd1 → 33): il chip prende il primo (22,
come vuole lo standard), il guscio l'ultimo (33), 150 righe diverse su 301.

Controprove: lo stesso chip senza attributo (`c/a3.v`) e con il solo `(* parallel_case *)` (`c/a4.v`, `c/a2.v`,
`c/a6.v`) danno tracce uguali, e così `c/a8.v`. Quindi la differenza la fa `full_case`.

Perché è ALTO: sono valori diversi in silenzio con un attributo legale e comune, che PicoRV32 stesso usa. E la frase
di `RISULTATI.md` lo presenta come innocuo. In PicoRV32 la prova passa per due motivi: prima del `case` c'è
`= 'bx`, e il valore che si prende quando nessun caso va bene non arriva alle impronte. Ma questo non vale in generale.

Cosa suggerisco (non fatto): fermare `genera.py` su `full_case` anche come attributo. L'albero di Verilator
probabilmente non lo porta, quindi va cercato nel sorgente o nel testo che arriva al convertitore. Si può lasciar
passare solo quando, prima del `case`, ogni variabile scritta riceve `'bx` (la forma di PicoRV32), o con
`--accetta-rapporto`. Poi correggere la frase di `RISULTATI.md` e aggiungere `a9` e `a10` alle prove.

## Confermati (provati da me)

- `prova_vecchio.sh` rifatto da me al commit 7453f5fa: `esito: 0` in 4 min 42 s
  (`/home/claude/agw/rev-g12-est10/vecchio.out`). Ho letto i controlli in fondo allo script. Ogni riga che
  `RISULTATI.md` dichiara ha un controllo che fa uscire con 1 se il guasto non è preso: bit_fuori deve dare 2 righe,
  unico "case unique", e bit_dentro non deve fermarsi e deve dare la traccia del chip. Quindi un `controlla_albero`
  che non trova niente, o che ferma tutto, fa fallire la prova.
- Indici con il segno (`c/s1.v`, `c/s2.v`): tracce uguali.
- Indici scritti con `-` e vettori spostati (`c/o1.v`, `c/o2.v`, `c/o4.v`, `c/o5.v`): fermati con un messaggio.
- Bit scelto da un `localparam`, da un elemento di memoria, dal valore di una funzione o da un filo (`c/p1.v`,
  `c/p5.v`, `c/p6.v`, `c/p7.v`): fermati.
- `w[d[1:0]*8 +: 8]`, `w[8*b +: 8]`, `w[15 - d[3:0] -: 1]` e `w[~d[2:0]]` (`c/n2.v`-`c/n5.v`): non fermati, tracce
  uguali.
- Cicli `for` (`c/f1.v`-`c/f4.sv`): li ferma il convertitore (Q4 e H6-bis).
- `unique case` in una funzione, `priority if` in `always_comb` e `unique casez` con casi sovrapposti (`c/u1.sv`-`c/u3.sv`):
  fermati da `genera.py`. `case inside` (`c/u4.sv`): lo ferma il convertitore.
- Un'uscita che cambia con `=` attraverso `always @*` o un sottomodulo (`c/bla.v`, `c/bld.v`): li ferma il convertitore
  (Q5). `=` prima di `<=` nello stesso blocco (`c/blb.v`): traccia uguale.
- Clock diviso, clock con porta logica e due domini (`c/k2.v`, `c/k3.v`, `c/k5.v`): li ferma il convertitore.
  `posedge clk or posedge clk` (`c/k4.v`) e un blocco vuoto su `negedge en` (`c/k6.v`): tracce uguali.
- Banco che cambia gli ingressi con `=` al fronte, in un `always` o in un `initial forever` (`c/tbr.sv`, `c/tbr2.sv`
  con `c/r1.v`): tracce uguali in Verilator.
- Bus interno a tre stati (`c/t1.v`), due `<=` sullo stesso registro (`c/t4.v`) e `===` con `'bx` (`c/t5.v`): tracce
  uguali. `wor` e due driver (`c/t2.v`, `c/t3.v`): li ferma il convertitore.

## Non contati (limiti già scritti)

- `w[{d[1:0], 3'b000} +: 8]` (`c/n1.v`, la scelta di un byte, un modo di scrivere comune) ferma `genera.py` con
  `(0, 31)`, ma l'indice non esce mai. `RISULTATI.md` lo dice già fra i limiti: `{...}` non è fra le operazioni che G1
  sa limitare ("ogni altra cosa vale da 0 a 2^larghezza - 1"). Quindi non lo conto. Se si corregge A1 guardando la
  larghezza vera dell'indice, conviene contare anche `{x, costante}`.

## Aperti

- Non ho rifatto `rifai_g12.sh` intero (circa 35 min, più del limite di un comando in primo piano). Ho rifatto
  `prova_vecchio.sh`.
- Non ho cercato altri attributi che CIRCT usa come la sintesi, oltre a `full_case` e `parallel_case`.
