> **Trentacinquesima lettura del giro 12 (29/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `9bac5a77`. I rilievi sono corretti dopo questa lettura (`CONSEGNA.md`, cause 261-273).

NON PULITO: CRITICO 0, ALTO 2, MEDIO 0, BASSO 3, AVVISO 3

# Lettura 35 del giro 12, lettore A (skill gstack `review` completa, `--all-specialists`)

Codice letto: tutto `git diff 44b76386..HEAD` su `lab/rtl-fpga/traduttore-radice/front/` e, del resto della cartella, i pezzi che il diff tocca o chiama (il resto della cartella **non** l'ho letto riga per riga: l'ho provato con i circuiti). "Prima" = la copia in `/tmp/rev_g35_a/base` (il codice di prima delle ultime correzioni).
I due ALTI, e quasi tutto il resto, stanno nel file nuovo `position.py` e in chi lo chiama (`standard.fallen`). **Nessun valore sbagliato in silenzio trovato.**

| N. | Voto | Che cosa | Dove | Nato con le ultime correzioni? |
| --- | --- | --- | --- | --- |
| A1 | ALTO | Il traduttore si rompe (`SyntaxError: too many nested parentheses`) su un indice fatto di una somma lunga: da 98 termini, o da 64 passi `(x ^ a) & b` | `position.py:155-156` | Sì: prima 0 differenze |
| A2 | ALTO | Tempo: 4.096 `always` di un `generate`, ognuno con un indice suo su un vettore `[0:1023]`: traduzione 85-123 s, prima 8 s | `position.py:12, 114-119, 158`; `standard.py:2238` | Sì |
| V1 | AVVISO | Manca l'avviso su `assign y = f(m[1][0])` se `f` legge `m[1][3]`, o un altro bit dello stesso campo | `standard.py`, `pieces` e `covered` (1758) | No, mancava già |
| V2 | AVVISO | Manca l'avviso su `p <= 0; if (a) p <= 1;` quando `p` è un elemento di un array o un bit a posizione variabile | `execute.py:723-725` | Regola nuova, chiusa a metà |
| V3 | AVVISO | Manca l'avviso "an index made of a sum..." nelle copie di un `generate` quando la prima copia ha un altro numero | `standard.py:2238` (`there[0]`) | Mancava già; la regola nuova lo prende solo se il ciclo va al contrario |
| B1 | BASSO | Avviso falso "an index made of a sum..." su `d[g*8+i]`, `m[s+i+1]`, `d[s+i]` dentro un `generate` | `standard.py:2238` (`there[0]`), stessa causa di V3 | Sì |
| B2 | BASSO | Avviso falso su `s[{i,3'b0} +: 8]` e su `s[i*8 +: 8]` con `logic [0:127] s` (il modo comune di scrivere un AES) | `position.py`, `standard()`: `REPLICATE` di una volta sola, e `MUL` che Verilator ha già fatto diventare `SHIFTL` | Il primo sì, il secondo c'era già |
| B3 | BASSO | Avviso falso "an `always @*` that calls a function..." se il processo legge gli stessi bit in più pezzi | `standard.py:1758` (`covered`) | Sì |

Come si rifà ogni prova: `source /tmp/rev_g35_a/env.sh`. I circuiti sono in `/tmp/rev_g35_a/findings/`, i programmi in `/tmp/rev_g35_a/tools/`
(`notes.py` stampa solo gli avvisi, `tr.py` i tempi della sola traduzione, `run.sh` lancia `check.py` con `FRONT_PLAIN=all`).

## A1 - ALTO: il traduttore si rompe su un indice fatto di una somma lunga

Circuito `findings/x/flash.sv`: il codice a termometro di un convertitore con 127 comparatori, corretto con una tabella numerata da 1.

```
module flash(input clk, input [126:0] t, input we, input [6:0] wa, input [7:0] wd, output reg [7:0] q);
reg [7:0] lut [1:128];
always @(posedge clk) begin if (we) lut[wa + 8'd1] <= wd; q <= lut[8'd1 + t[0]+t[1]+ ... +t[126]]; end
endmodule
```

`python3 -I check.py /tmp/rev_g35_a/findings/x/flash.sv flash - clk=2`

- codice di oggi: `GUASTO: SyntaxError('too many nested parentheses', ...) falls:155 < fallen:2238 < fitting:2185`
- codice di prima: `0 differenze (1 registers, 1 memories, 382 operations, 100% of the bits moved, 4 limits of which 2 NOT TRIED)`

Lo stesso con `findings/x/pop128.sv` (senza clock). Il limite, misurato: 97 termini passano, 98 no. Con `(x ^ a[i]) & b[i]` uno dentro l'altro bastano 64 passi (`nest64.sv`).
**Perché:** `falls` scrive l'indice come testo Python, due parentesi per ogni operazione, e lo dà a `eval`; Python ne accetta al massimo 200 una dentro l'altra.
L'`except` della riga dopo prende solo `Unknown, KeyError, IndexError`.
**Come si corregge:** prendere anche `SyntaxError`, `RecursionError` e `MemoryError` e rispondere `None` (la regola vecchia, più larga, vale ancora), oppure fare il conto con funzioni, senza testo.
Una prova con un indice di 200 termini va messa fra i casi noti.

## A2 - ALTO: tempo, da 8 s a un minuto e mezzo o due

Circuito `findings/t/mat3.sv`: 64 corsie da 64 bit, ogni bit preso da un bus numerato da sinistra.

```
module t #(parameter L=64, B=64)(input clk, input [0:1023] bus, input [9:0] row, input [3:0] col, output reg [L*B-1:0] q);
genvar i,j; generate for(i=0;i<L;i=i+1) begin:g for(j=0;j<B;j=j+1) begin:h
  always @(posedge clk) q[i*B+j]<=bus[(row+col*32+i*B+j)%1024]; end end endgenerate endmodule
```

`python3 tools/tr.py findings/t/mat3.sv t clk=2` (`FR=` la cartella del codice da misurare; macchina condivisa, carico 6-8):

| Circuito | Indici diversi | Traduzione, prima | Traduzione, oggi |
| --- | --- | --- | --- |
| `mat2.sv` (32 x 32) | 1.024 | 1,3 s | 25 s |
| `mat.sv` (64 x 16, base di 16 bit) | 1.024 | 1,0 s | 19,5 s |
| `rot.sv` (rotazione di 2.048 bit, `[2048:1]`) | 2.048 | 2,5 s | 36 s |
| `bsh.sv` (spostamento di 4.096 bit, `[4096:1]`) | 4.096 | 14 s | 34 s |
| **`mat3.sv` (64 x 64)** | 4.096 | **8,2 s** | **123 s, rifatto: 85 s** |

Anche `check.py` intero su `mat2.sv` passa da 10 a 32 s, con lo stesso risultato (0 differenze).
**Perché:** ogni indice diverso si prova con tutti i valori fino a 14 bit (16.384) o con 3.000 a caso: circa 20-25 ms l'uno. Il ricordo (`kept`) usa il testo dell'indice, e in un `generate` ogni copia ha un altro numero, quindi non aiuta.
Il tempo cresce in proporzione alle copie: con 8.192 sarebbero circa 3 minuti (calcolato, non misurato).
**Quanto è comune:** serve un `generate` di migliaia di giri con un indice che cambia, su un vettore che non comincia da 0 o che sale. Un `for` dentro un processo non ha il problema (`xbar3.sv`: 0,2 s). Le copie di un modulo con un parametro diverso ce l'hanno (`xbar4.sv`, 256 copie con 4 indici l'una: da 2,1 a 12,4 s).
**Come si corregge:** un tetto di prove per tutto il circuito, oltre il quale si usa la regola vecchia; oppure tenere insieme gli indici uguali tranne che per una costante. `scale.py` non ha questa famiglia: va aggiunta.
Non è fra i tempi scritti nella sezione 3 del piano.

## V1 - AVVISO: una funzione che legge un altro bit dello stesso elemento o dello stesso campo

`findings/h/c5.sv`: `wire [1:0][3:0] m; function f(input x); f = x ^ m[1][3]; endfunction assign y=f(m[1][0]);`
`c6.sv`: `s.i.q` e `s.i.p`; `c7.sv`: `s.p[0]` e `s.p[3]`.

- `check.py`, `FRONT_PLAIN=all`: `0 differenze`, nessun NOTE, tutti e tre.
- `other_simulator.py`: `DIFF c5.sv | y at tick 22: Icarus 0, ours 1`, `DIFF c6.sv | y at tick 4: Icarus 1, ours 0`, `DIFF c7.sv | y at tick 1: Icarus 0, ours 1`.
- Con un vettore semplice (`h/b11.sv`: `f(n[3:0])` e `f` che legge `n[7:4]`) l'avviso c'è: è la stessa forma.

**Perché è giusto lo standard:** un `assign` si rifà quando cambia un operando scritto lì (10.3.2). `m[1][3]` non è scritto lì.
**Riga:** `pieces` tiene solo la selezione più vicina alla variabile, quindi `m[1][0]` e `m[1][3]` diventano tutti e due "1", e `covered` dice che il processo li legge già.
**Come si corregge:** tenere tutta la catena delle selezioni, e dire "coperto" solo se quella del processo è l'inizio di quella della funzione, o la contiene.

## V2 - AVVISO: `<=` scritto due volte su un elemento di un array, o a una posizione variabile

`findings/g/g2.sv`:

```
module t(input clk, input a, output reg [3:0] q); reg p [0:1];
always @(posedge clk) begin p[0]<=0; if(a) p[0]<=1; end always @(posedge p[0]) q<=q+1; initial q=0; endmodule
```

- `check.py`, `FRONT_PLAIN=all`: `0 differenze`, nessun NOTE. Icarus: `DIFF | q at tick 4: Icarus 2, ours 1`.
- Nessun NOTE anche con `p[i]<=0; if(a) p[i]<=1;` (`g1`), `p[0]<=0; if(a) p[i]<=1;` (`g3`) e `p<=0; if(a) p[i]<=1;` (`g6`, la più comune). Lì Icarus dà il nostro valore, ma fa lo stesso anche con `p<=0; if(a) p<=4'd1<<i;` (`g7`), dove l'avviso esce: per i bit di un vettore non è un testimone.
- Scritti con `=`, l'array (`g4`) e la posizione variabile (`g5`) hanno l'avviso.

**Perché è giusto lo standard:** le scritture `<=` si fanno tutte, nell'ordine del testo (10.4.2): `p[0]` da 1 va a 0 e torna a 1, ed è un fronte.
**Riga:** `rewritten_later` si riempie solo nel ramo `VARREF` e solo se la posizione è un numero. Il ramo `ARRAYSEL` non la guarda mai.
**Come si corregge:** come per `rewritten` (`spots`): una posizione che cambia può essere qualunque.

## V3 e B1 - la stessa causa: `there[0]`

`fallen` cerca nella sorgente l'indice scritto in quel punto e prende sempre il **primo** (`there[0]`). Le copie di un `generate` stanno tutte nello stesso punto, con numeri diversi: la copia 3 viene confrontata con il numero della copia 0. `cuts`, poco sopra, sceglie invece quella giusta (`worth_there`).

**V3, l'avviso che manca.** `findings/n/j1.sv`:

```
module t(input [31:0] v, input [2:0] s, output [3:0] y); wire [31:1] d=v[31:1]; genvar i;
generate for (i=0;i<4;i=i+1) begin:g assign y[i]=i==0 ? v[0] : s==0 ? 1'b0 : d[s*3'(i)]; end endgenerate endmodule
```

- `check.py`, `FRONT_PLAIN=all`: `0 differenze`, nessun NOTE. Icarus: `DIFF | y at tick 5: Icarus 8, ours 0`.
- Lo stesso circuito con il ciclo al contrario (`j3.sv`, `for (i=3;i>=0;i=i-1)`) ha l'avviso; anche `d[s*3'd3]` da solo (`j2.sv`).
- Per lo standard `s*3'(i)` ha 3 bit: con s=3 e i=3 fa 9, cioè 1, e si legge `d[1]`; Verilator e noi leggiamo `d[9]`.

**B1, l'avviso falso.** `findings/n/e13.sv`: `input [0:63] d, input [2:0] i; generate for (g=0;g<8;g=g+1) assign q[g] = d[g*8+i];`. Il conto ha 32 bit e non riparte mai da 0; Icarus dà lo stesso valore; prima nessun avviso, oggi esce "an index made of a sum...".
Lo stesso su `n/e14.sv`, `n/e15.sv`, `a/x2.sv`, `a/k4.sv`, `b/n7.sv` e su `rot.sv`, `bsh.sv`, `mat2.sv` di A2.
**Come si corregge:** scegliere l'indice della sorgente per modulo e per numero, come fa `cuts`, o provarle tutte.

## B2 - BASSO: avvisi falsi sul modo comune di prendere un byte da un vettore `[0:127]`

- `findings/n/e5.sv`, `s[{i,3'b0} +: 8]` con `input [0:127] s, input [3:0] i`: "some bits of a vector ... partly outside of it". Non è vero: il posto è sempre un multiplo di 8, al massimo 120. Prima nessun avviso.
- `findings/n/e4.sv`, `s[i*8 +: 8]`: "an index made of a sum...". Non è vero: `i*8` ha 32 bit. C'era anche prima.
- Icarus dà lo stesso valore in tutti e due.

**Perché:** `{i,3'b0}` nella sorgente è un `REPLICATE` di una volta, che `standard()` non apre: lo prende per un numero qualsiasi. `i*8` nell'altro albero è già `SHIFTL`, i due non si somigliano, `falls` risponde `None` e resta la regola vecchia, che dà allo spostamento i 4 bit di `i`.
**Altri avvisi di troppo, visti confrontando 372 circuiti con Icarus:** `v[W'(a)+a]` con W un parametro, `v[(a+4'd3)*4'd2 +: 2]` e `v[s*4'sd2+4'sd1 +: 2]` su `[7:-8]`.

## B3 - BASSO

`findings/h/b6.sv`: `function f = x ^ m[7:4]`, `always @* y=f(b)^m[4]^m[5]^m[6]^m[7];`. Il processo legge tutti e quattro i bit, l'avviso esce lo stesso; Icarus dà lo stesso valore. `covered` vuole un pezzo solo che li contenga tutti.

## Pre-Landing Review: 8 issues (2 critical, 6 informational)

Le due CRITICAL della skill sono A1 e A2. Letture fatte da me, una dopo l'altra: correttezza, controlli allentati, tempi, giudice, documenti.
Controlli allentati nel diff, guardati uno per uno: `unseen.py` (con troppe domande tutto conta come dichiarato) e `bench.compare` (i latch rimessi com'erano). Il testo del giudice dice in tutti e due i casi `NOT TRIED`: giustificati.
Gate edits: none (nessuna modifica al codice sotto esame). Parti della skill non eseguite, perché vietate dal compito: installazione, aggiornamento, telemetria e registri, e con loro il programma `gstack-review-precision gate`. Il lettore esterno della skill non è stato lanciato: lo fa un altro.

## Cosa ho verificato / cosa NON ho verificato

**Verificato**
- 1.233 circuiti a caso con `fuzz.py`, semi 2.010.000.000-2.043.999.999, nelle corse finite: `given`, `idle` e `zd_full` (180) e cinque generatori nuovi, scritti da me e giudicati con `FRONT_PLAIN=all` (1.053): `ya_part` pezzi di vettori scritti e riletti, `ya_ck` clock, latch e reset presi da array e campi, `ya_arr` piccoli array con due clock, `ya_h` copie di moduli, `ya_w` valori larghi. **0 diversi, 0 senza avviso, 0 rotti.** I generatori sono in `tools/`.
- 372 circuiti sugli indici (62 indici in 6 forme) e 320 a caso contro Icarus: negli indici nessuna differenza senza avviso. Nei circuiti a caso le differenze senza avviso erano in circuiti con un latch che si chiude mentre il dato cambia (ne ho rifatto uno a mano: il nostro valore è giusto) e in uno con la forma di V2.
- Circa 300 circuiti scritti a mano: indici, struct, array, enum, funzioni, latch, più clock, numeri larghi, forme che si fermano (nessuna rottura, sempre un messaggio).
- Il giudice: `unseen.py` su 24 circuiti piccoli, nessuno sbaglio non visto e non dichiarato.
- I documenti: le righe dei file nella tabella del piano tornano (164, 2.384, 870, 2.346, 1.056, 4.314).

**NON verificato**
- La lettura riga per riga di tutta `front/`: `cxx.py`, `schedule.py`, `early.py`, `moment.py` e gran parte di `netlist.py` e `standard.py` li ho provati solo con i circuiti.
- I casi noti interi, `blind.py`, `starts.py`, `standard_check.py` e `variants.py`: il compito diceva di non farli, o girano altrove.
- `check.py` intero su `mat3.sv`: ho misurato solo la traduzione. Con 8.192 indici non ho misurato.
- I numeri delle corse su GitHub scritti in `PIANO.md` e `CONSEGNA.md`: non rifatti.
- I tempi sono presi con altri due lettori sulla macchina: valgono i rapporti (da 2 a 19 volte, 10-15 su `mat3.sv`), non i secondi.
