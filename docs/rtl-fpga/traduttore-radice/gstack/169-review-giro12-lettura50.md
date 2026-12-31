> **Cinquantesima lettura del giro 12 (31/12/2026): PULITA per questo lettore.** Rapporto salvato così come l'ha scritto il lettore, sul codice `ee1032a8`. I rilievi sono corretti, o scritti fra i limiti, dopo questa lettura (`CONSEGNA.md`, cause 394-400).

PULITO — 0 CRITICO, 0 ALTO, 0 MEDIO, 3 BASSO, 3 AVVISO

# Lettura 50, revisore A

Modo: skill gstack `review` completa (full review); i passi "cross-cutting" ed "edge-case-audit" li ho fatti io, uno dopo l'altro. Codice letto: `ee1032a8`, confrontato con la versione di prima (`base/`, `898bf37e`).
Nessun valore sbagliato in silenzio, nessuna rottura, nessuna differenza fra due Verilator senza avviso, nessuno sbaglio messo apposta scusato dal giudice, nessun tempo di minuti su codice comune.
Quello che ho trovato riguarda solo gli avvisi. Cinque cose su sei stanno nelle righe dell'ultima correzione (cause 391 e 392).

| N. | Voto | Che cosa | Nato quando | Dove |
| --- | --- | --- | --- | --- |
| 1 | AVVISO | Riga oltre la fine in un vettore a tre livelli, `q[i+1][2][k] <= d`: scrive un'altra riga, nessun avviso | regola nuova (causa 392, punto 4) che somma solo due pezzi su tre | `execute.py:835`, `turned` |
| 2 | AVVISO | La stessa cosa con un campo, `q[r][k].d <= d`: nessun avviso | la stessa regola guarda la larghezza sbagliata | `execute.py:834`, `turned` |
| 3 | AVVISO | Avviso perso: `y = s[64 - 6'(i << 2)]; s[64] = a;` legge prima di scrivere | **con l'ultima correzione** (causa 391, punto 3); prima c'era | `netlist.py`, `in_other_bits`, `place` |
| 4 | BASSO | Due avvisi falsi nuovi su codice comune: vie di una cache, `for ... break` su una tabella di `struct`, router | **con l'ultima correzione** (causa 392, punto 3) | `execute.py:845`, `middle` |
| 5 | BASSO | L'avviso falso su `int p` che parte da 0 e cresce resta quando `p` è dichiarata dentro il blocco | corretto a metà (causa 391, punto 5) | `standard.py`, `growing` |
| 6 | BASSO | `LEGGIMI.md` dice 104 famiglie in `scale.py`; sono 107 | con l'ultima correzione | `LEGGIMI.md` |

Le correzioni dei numeri 1-5 sono provate in `fix/` (una copia; `repo/` non è cambiata).

## 1. AVVISO: riga oltre la fine, vettore a tre livelli
**Circuito** `findings/g/r3.sv`:
```
module t(input clk, input [1:0] i, input [1:0] k, input d, input we, output logic [2:0][2:0][4:0] q);
 always_ff @(posedge clk) if (we) q[i+1][2][k] <= d;
endmodule
```
Con `i = 3`, `k = 1`, `d = 1`, partendo da `q = 0`: la riga 4 non esiste, quindi per lo standard non si scrive niente e `q` resta 0.
**Uscita** (`tools/r3.cpp`): Verilator normale, `-O0`, `-O3`, `--public-flat-rw`: `q = 00000000080`, cioè il bit 7, nella riga 0. `check.py` con `FRONT_PLAIN=all`: `0 differenze`, e l'unico avviso è "a wire ... that nothing gives a value to", che parla d'altro.
`tools/gh.py < findings/g/around.txt`: `X[i+1][2][k]` 48 valori diversi su 400, `notes: []`; `X[i+3][2][k]` con `i` con il segno 60 su 400, `notes: []`. Con due soli pezzi nella posizione (`X[i+3][2]`) l'avviso c'è.
**Perché.** Il posto è 15*(i+1) + 10 + k = 71, che in 6 bit diventa 7. `turned` fa la somma con `g.op("add", w + 4, [tre pezzi])`, ma l'addizione di `graph.py` calcola solo i primi due: ho stampato tutti i valori e la somma "vera" arriva a 63 invece di 73 (`tools/dbg6.py`). La somma serve solo all'avviso, non entra nella rete: nessun valore cambia.
**Correzione (provata).** Sommare due pezzi alla volta: `functools.reduce(lambda x, y: g.op("add", w + 4, [x, y]), [...])`. Tutte le nove righe di `around.txt` che sono diverse hanno l'avviso; quella giusta non lo ha.

## 2. AVVISO: riga oltre la fine, con un campo
**Circuito** `findings/g/w2.sv`:
```
typedef struct packed {logic v; logic [2:0] a; logic [4:0] d;} e_t;
module t(input clk, input [1:0] r, input [4:0] k, input we, input [4:0] d, output e_t [2:0][31:0] q);
 always_ff @(posedge clk) if (we) q[r][k].d <= d;
endmodule
```
Con `r = 3`, `k = 20`, `d = 31`: tutti e quattro i Verilator danno `word 0 = 01f00000` (scritto `q[0][2].d`); per lo standard niente (`tools/w.cpp`). `check.py`: 0 differenze, nessun avviso su questo. Lo stesso in `w1.sv` (`n[r][k].v = 1` in un `always_comb`): nessun avviso. L'elemento intero, `q[r][k] <= d` (`w3.sv`), l'avviso lo ha.
**Perché.** Verilator taglia la posizione della riga a 10 bit e poi la allarga a 32 per aggiungere il campo. `turned` confronta con i 32 bit di fuori: `if sum(...) >> w == 0: return`.
**Correzione (provata).** Quando passa da un `EXTEND` a un `ADD`, tenere la larghezza più piccola: `w = min(w, self.width(x))`.

## 3. AVVISO: letto prima di essere scritto, l'avviso si è perso
**Circuito** `findings/l/p1.sv` (e `p2.sv`, con `s[7'd64 - {1'b0, i << 2}]`):
```
module t(input clk, input [5:0] i, input a, input [63:0] d, output logic y, output logic [64:0] s);
 assign s[63:0] = d;
 always_comb begin y = s[64 - 6'(i << 2)]; s[64] = a; end
endmodule
```
**Uscita.** Versione di prima: 1 avviso ("a variable that a process of logic reads before, in the text, it writes it"). Adesso: 0. `check.py` con `FRONT_PLAIN=all`: `0 differenze`, senza avvisi. Con `i = 0` e `a` che passa da 0 a 1 i quattro Verilator danno `y = 1`; per lo standard `y` ha il valore di `s[64]` di prima, 0, perché il processo non riparte per quello che scrive lui. Icarus: `DIFF p1.sv | y at tick 2: Icarus 1, ours 0`; `DIFF p2.sv | y at tick 17: Icarus 0, ours 1`.
**Perché.** I posti sono 64, 60, 56... I limiti calcolati sono (1, 64), e il passo è 4. La riga `b -= (b - a) % 4` conta i passi partendo da 1, che non è un posto possibile, e arriva a 61: il bit 64, l'unico che conta, resta fuori.
**Correzione (provata).** Allineare i due limiti al passo: `a, b = a + -a % step, b - b % step`.

## 4. BASSO: due avvisi falsi nuovi su codice comune
**Circuito** `findings/i/n3.sv`, la prima via libera di una tabella:
```
always_ff @(posedge clk) if (rst) m <= '0; else if (we) for (int w=0;w<3;w++) if (!m[set][w].v) begin m[set][w].v <= 1; m[set][w].tag <= d; break; end
```
**Uscita.** Adesso: "bits that may be read past the end of a field of a struct..." e "bits that may be written past the end...". Con la versione di prima: nessuno. `w` non passa mai 2, e tutti i modelli sono uguali.
Lo stesso con `if (way < 3) m[set][way].v <= 1` (`n1.sv`), con `m[r][c][0]` sotto `c < 6` (`n4.sv`), con `rq[i][v].v` in un ciclo con `break` (`m1.sv`, `m5.sv`), in un router 5x2 canali (`findings/big/noc2.sv`), e in due circuiti già noti: `pass36/reviewer_c/c/e1.sv` e `pass49/reviewer_c/f/f01b_8.sv`.
**Perché.** Verilator dà a tutta la somma (posto della riga + posto della colonna) il luogo nel testo dell'ultimo indice. `middle` cerca i pezzi per luogo, prende la somma intera e la confronta con la fine di una riga: basta che la riga non sia la prima. Questi avvisi non scusano nessuna differenza (sono senza nomi), per questo BASSO.
**Correzione (provata).** Dividere sempre la somma prima di guardare il luogo. Con tutte le correzioni insieme, su 167 circuiti (34 del rilievo 5 della lettura scorsa e altri noti) cambiano solo `e1.sv` e `f01b_8.sv`: perdono questi avvisi falsi e nient'altro.

## 5. BASSO: `int p` dentro il blocco
**Circuito** `findings/a/grow1.sv`: `always_comb begin int p; p = 0; b = '0; for (...) begin b[p +: 8] = s[i]; p = p + l[i]; end end`. **Uscita:** ancora "some bits of a vector, partly outside of it on the side of its lowest number". Con `int p;` fuori dal blocco (`b/g1.sv`) non esce più.
**Perché.** Per `int p;` in un blocco Verilator aggiunge una prima scrittura (`CRESET`), e `growing` la prende per il valore da cui `p` parte. **Correzione (provata):** saltare quella scrittura.

## 6. BASSO: un numero nel documento
`LEGGIMI.md`: "104 famiglie di circuiti". `len(scale.FAMILIES)` dà 107 (le tre nuove delle cause 387-388 non sono contate).

## Cosa ho verificato

- **Codice:** tutte le modifiche `898bf37e..HEAD` in `front/`, riga per riga, con chi le chiama. Sul resto del traduttore ho guardato i pezzi che queste usano: `within`, `never`, `compute`, `decided` in `graph.py` e `execute.py`; `seen_through`, `find_clocks` in `netlist.py`; `cuts`, `fields`, `rounds` in `standard.py`; `Index` in `position.py`.
- **Avvisi di prima e di adesso, fianco a fianco:** 2.197 circuiti noti (354 delle letture 40-49, 1.843 a caso delle altre) e 75 miei. Le differenze lette sono i numeri 3 e 4, avvisi falsi tolti bene (`p5_128.sv`) e avvisi nuovi giusti.
- **Circuiti scritti a mano, contro tutti i Verilator (anche `-O0`):** circa 60 (matrici di moltiplicatori con clock spenti, somma in virgola mobile, FIFO con due clock, router, tabelle di attesa, arbitri, memorie a due porte con byte, interfacce, JTAG, divisore, moltiplicatore di Booth, FFT, LRU, Reed-Solomon, Keccak, ECC) e 82 forme del linguaggio: 76 uguali, 6 fermate, tutte forme già scritte nella sezione 3. Uno con due risposte (`j/a06.sv`), con l'avviso.
- **Circuiti a caso con programmi miei, tutti i Verilator:** `tools/jmp.py` 400 (salti sotto condizioni che seguono una dall'altra), `tools/dual.py` 240 (due clock che si muovono insieme, latch, reset), `tools/mid.py` 198 (fili letti fra due scritture): nessuno diverso, nessuno senza avviso. `fuzz.py`: 60 di `closes` e 60 di `given`, semi nuovi: nessuno sbagliato.
- **Contro lo standard, calcolato da un secondo modo di scrivere la stessa cosa:** `tools/ways.py` 600 circuiti (scritture e letture a posti che cambiano, da 1 a 3 livelli, `struct`, pezzi), da cui il numero 1; `tools/ixf.py` 480 (indici fatti di campi, conversioni e segni): nessun avviso che manca. Con le correzioni di `fix/`, altri 500 circuiti a 2 e 3 livelli (`tools/ways3.py`): 309 diversi dallo standard, tutti con l'avviso.
- **Icarus** su 132 dei miei: 81 uguali, 48 che non legge, 1 diverso (`z/f004.sv`: `.next()` di un valore fuori dall'`enum`, che per lo standard è `x`).
- **Giudice:** `misread.py` su 7 circuiti miei (28 sbagli: nessuno scusato), `unseen.py` su 6 (tutti visti, o lo stesso circuito).
- **Tempi** (traduzione + avvisi): ordinamento di 64 numeri 12 s, di 128 50 s; 576 celle con un array proprio 19 s; rotatore di 512 corsie 18 s e 491 MB; matrice 32x32 con un clock spento per cella 29 s e 1,1 GB; rete 4x4 di router 22 s; dodici blocchi grandi (register file 128x64 con 12 letture e 8 scritture, CRC su 512 bit, 64 sommatori in virgola mobile...) da 0 a 10 s. Il più lento in proporzione è `f/C64.sv` (64 scritture con rilettura in 3x64 `struct`), 61 s; con 96 posti ne bastano 11, quindi non è una crescita.
- **Prove del progetto con semi nuovi:** `test_folded`, `test_log`, `test_values`, `test_proof`, `test_graph`, `test_bounds`: 0 errori.
- **Prove allentate** (`gstack-gate-diff`): una sola riga di `known.tsv` cambia esito, `pass45/reviewer_b/y25.sv` da "stop" a "same"; rifatta, è uguale.

## Cosa NON ho verificato

- Non ho rifatto i casi noti interi, le corse lunghe, `table.py`, `standard_check.py`, `typed_check.py`, `scale.py` per intero; non ho aperto i file di ChiBench dal 4.000 in poi.
- `proof.py`, `solver.py`, `mixed.py`, `moment.py` li ho provati solo da fuori, non riletti riga per riga.
- Il confronto fra le correzioni in `fix/` e il codice di adesso è su 167 circuiti, non sull'elenco intero.
- Passi della skill non fatti: registro delle revisioni, `gh`, Codex (non è installato) e un lettore a parte per la parte "cross-cutting" (il compito chiede di fare tutto da solo). `git fetch` non fatto: la copia non ha un remoto.
- `tools/mid.py`: una prima corsa è stata chiusa dal tempo senza scrivere il totale; non la conto. Lo stesso per due corse di `ways.py` (non avevano scritto nessun avviso mancante).
