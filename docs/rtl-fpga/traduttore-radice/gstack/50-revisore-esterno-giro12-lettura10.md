> **Decima lettura del giro 12 (25/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `12ba1816`. Ogni rilievo alto è stato rifatto da chi scrive il codice, ed era vero. 1 corretto, con la seconda causa (`z5`): da 24 s a 0,4. 2 corretto. Il consiglio sulla versione di Verilator di cui parla un avviso è stato seguito.

NON PULITO: 0 CRITICO, 1 ALTO, 1 MEDIO, 0 BASSO

# Decima lettura del giro 12, revisore B (avversario), 25/12/2026

Nessun valore sbagliato in silenzio trovato. Nessun crash. Nessun circuito in cui il giudice ha perso una differenza vera, tranne quando l'errore l'ho messo io apposta (vedi 2).

| # | Voto | Cosa | Prova | Dove | Correzione |
| --- | --- | --- | --- | --- | --- |
| 1 | ALTO | Minuti di tempo su codice comune: un array scritto un bit (o un pezzetto) per volta in **un solo** `always_comb` (trasposta, matrice delle richieste di un crossbar, prodotti parziali di un moltiplicatore, inversione dei bit per corsia). Verilator ci mette 0,1 s | tempo del giudice: `t3.sv` (256 x 16) 272 s, e `slow more than 240 s` con la macchina carica; `u2.sv` (8 x 256) 165 s (297 s carica); `t1.sv` (64 x 64) 17 s di sola traduzione | `netlist.py:567`, `driven()` | tenere da parte l'elemento già calcolato: 3 righe, **provata**: `t1` 17,4 -> 0,6 s, `t3` 9 s, `u2` 7 s, 0 differenze |
| 2 | MEDIO | NOTE falsa, nata con l'ultima modifica: `a / k`, con `k` filo che vale una costante, è chiamata "a division of a value by itself ... (only with -O0)". Può scusare una differenza vera | `n1.sv`: NOTE, ma tutte le versioni di Verilator uguali; `n4.sv` contro `n5.sv` con un errore messo apposta | `tree.py:99-102`, `itself()`; `netlist.py:216`, `explained()` | guardare che sopra e sotto ci siano gli stessi segnali: 1 riga, **provata** |

Tutti i circuiti sono in `/tmp/rev_g12p10_b/findings/`. I comandi usano `/tmp/rev_g12p10_b/tools/` (`b.sh` = `check.py` della mia copia del repo, non modificata; `bf.sh` = con la correzione 1; `bf2.sh` = con la correzione 2; `bn.sh` = con l'errore messo apposta).

## 1. ALTO: minuti di tempo su un array scritto un bit per volta

**Circuito** (`big/t1.sv`, una trasposta 64 x 64):

```systemverilog
module t1 #(parameter R=64, C=64)(input clk, input [C-1:0] a [R], input [R-1:0] en, output logic [R-1:0] o [C]);
 logic [R-1:0] t [C];
 always_comb for (int r=0;r<R;r++) for (int c=0;c<C;c++) t[c][r] = a[r][c] & en[r];
 always_ff @(posedge clk) o <= t;
endmodule
```

**Comandi e uscite**

```
. tools/env.sh; python3 tools/tr.py findings/big/t1.sv t1      (secondi di processore)
   verilator cpu 0.1      translate 17.4        con la correzione: translate 0.6
. tools/env.sh; python3 tools/slow.py $PWD/findings/big/t3.sv $PWD/findings/big/u2.sv     (check.apart(60, ...), che poi riprova con 4 volte il tempo)
   macchina carica (circa 10):   t3.sv slow more than 240 s 300.3        u2.sv same 0 differenze ... 296.9
   macchina più libera (circa 3-4): t3.sv same 0 differenze ... 271.8     u2.sv same 0 differenze ... 164.6
   con la correzione:            t3.sv 9 s, 0 differenze                 u2.sv 7 s, 0 differenze
```

Altre misure (secondi di processore, sola traduzione):

| Circuito | Cos'è | Adesso | Con la correzione |
| --- | --- | --- | --- |
| `t1` | trasposta 64 x 64 | 17,4 | 0,6 |
| `t3` | trasposta 256 x 16 | non finita in 100 | 1,0 |
| `u3` | bit girati, 8 corsie da 128 | 13,8 | 0,2 |
| `v2` | richieste di un crossbar 64 x 64 | 17,2 | 0,6 |
| `v1` | lo stesso, scritto `q[s[r]][r] = 1` | 35,7 | 0,6 |
| `w3` | matrice dei confronti da 64 | 17,3 | 0,6 |
| `z2` | prodotti parziali 64 x 64 | 17,3 | 0,5 |
| `p3` | interleaver 8 x 128 | 32,7 | 2,0 |
| `x1` | bit girati, 16 corsie da 64 | 8,8 | 0,5 |
| `y5a` | matrice delle dipendenze da 32 | 7,9 | 0,5 |
| `y5` | la stessa, da 64 | non finita in 24 | 3,2 |
| `z5` | sommatore a prefissi da 128 | 48,6 | 23,6 (c'è una seconda causa) |

I tempi del giudice comprendono i primi 60 s, buttati perché il primo tentativo scade: il secondo ha preso circa 212 s (`t3`) e 105 s (`u2`). Quindi `t3` finisce appena sotto il limite di 240 s, e lo passa se la macchina è carica.

**Perché.** `find_latches`, `differs` e gli altri chiedono il valore finale un pezzo per volta (un bit per volta, se il codice scrive un bit per volta). `driven()` ogni volta rifà `after()` da capo per l'elemento **intero**, su tutte le scritture. Costo: bit x scritture x larghezza, cioè cresce con il cubo.

**Non è una regressione** (sul codice di `73232a88`: `t1` 19,0 s, `u3` 14,1 s). Il piano dichiara lenta un'altra forma ("una tabella in logica con un `always_comb` per colonna: 64 x 64 in 57 s"); qui il processo è uno solo. Lo stesso codice su un vettore impacchettato (`u4`: 1,9 s) o in un processo con clock (`u1`: 0,5 s) va bene.

**Perché ALTO.** La regola del giro dice ALTO per "minuti su codice comune". I casi da 64 x 64 costano 15-35 s, non minuti: i minuti arrivano da circa 2.000-4.000 bit con elementi larghi (`t3` è di 4.096 bit, come `t1`, ma con elementi da 256; `u2` è di 2.048 bit).

**Correzione provata**, in `driven()`, più `self.whole_elements = {}` in `__init__`:

```python
log = p.end.array_now.get(v, ()); key = id(p), id(log), len(log), v, k
if key not in self.whole_elements: self.whole_elements[key] = log, after(g, g.make("ref", s.width, (), (v, k * s.width)), g.const(k, max(k.bit_length(), 1)), self.touching(log, k))
out.append(g.extract(self.whole_elements[key][1], a - k * s.width, b - a))
```

Con la correzione, i 28 circuiti `findings/c` e 24 a caso (`pos`, semi da 800.006.000) danno 0 differenze (salvo `c3`, che non ha clock, e `d1`, che Verilator non legge). **Non** l'ho provata sulla lista nota.
La seconda causa (`z5`): `element()` rifà `after()` a ogni lettura di un elemento scritto a metà. Questa non l'ho corretta.

## 2. MEDIO: NOTE falsa "a division of a value by itself"

**Circuito** (`h/n1.sv`, accorciato): `wire [7:0] k = 8'd4; assign y = a / k;`

```
FRONT_PLAIN=all bash tools/b.sh $PWD/findings/h/n1.sv
   0 differenze (...; NOTE a division of a value by itself, that Verilator has written as 1 before the tree is read, also for 0: line 3 (only with -O0))
```

Qui niente è diviso per sé stesso, e niente è diventato 1: `k` vale 4, Verilator ha scritto la costante e poi uno spostamento. Tutte le versioni di Verilator danno il nostro valore.

**Riga.** `itself()` in `tree.py:99-102` prende ogni divisione della sorgente che ha un segnale nel divisore e che dopo non c'è più. Una divisione sparisce anche quando il divisore è un filo costante.
Succede anche con `wire dv = g + 1` in un `generate` (`h/n3.sv`). **Non** succede con `localparam`, con l'argomento di una funzione (`n2`) o con una porta legata a una costante (`j1`, `j2`).

**Perché può nascondere una differenza.** Ho spento apposta i dubbi di `cxx.py` (copia `nod/`), così il giudice deve trovare da solo un errore vero. `n4.sv` ha il filo costante, `n5.sv` è uguale ma con un `localparam`:

```
bash tools/bn.sh $PWD/findings/h/n5.sv
   DUE RISPOSTE SENZA AVVISO: tick 4: output f: ours 0x1, Verilator 0x3 (80 in all)          <- giusto: trovato
bash tools/bn.sh $PWD/findings/h/n4.sv
   VERILATOR HA DUE RISPOSTE: tick 4: output f: ours 0x1, Verilator 0x3 (80 in all; NOTE a division of a value by itself ... (only with -O0))   <- scusato dalla NOTE falsa
```

È un errore messo da me: **non ho trovato un caso vero**, senza errore messo apposta, in cui la NOTE falsa scusa una differenza. Per questo è MEDIO e non ALTO.

**Correzione provata** (copia `f2/`): chiamare "per sé stesso" solo se numeratore e divisore usano gli stessi segnali.

```python
used = lambda n: {y.get("varp") for y in walk(n) if y["type"] == "VARREF"} - fixed
return {x["loc"] for x in walk(early) if x["type"] in ("DIV", "DIVS") and used(x["rhsp"][0]) and used(x["rhsp"][0]) == used(x["lhsp"][0])} - {...come adesso...}
```

`n1`, `n3`, `n4`: la NOTE falsa sparisce. `n6.sv` (`a / a`, `(a^b) / (a^b)`, `b / b`): la NOTE vera resta. Non l'ho provata sulla lista nota.

**Consiglio, non provato.** `explained()` (`netlist.py:216`) non guarda di quale versione di Verilator parla la NOTE: una che dice "only with -O0" scusa anche una differenza della versione normale. Converrebbe far valere queste NOTE solo per la versione che nominano.

## Osservazioni che non conto come rilievi

- `cv32e40p_cs_registers` e la divisione di `cvfpu` si fermano: registro fatto in parte da un `assign` e in parte da un clock. È nella sezione 3 del piano. Segnalo solo che capita in un core RISC-V molto usato.
- `fpnew_cast_multi` (e `fpnew_opgroup_multifmt_slice`, che lo contiene) si ferma con "a loop of logic that goes into another loop or closes a latch" (`sel_nodes` di `lzc`). La sezione 3 lo copre con "gli anelli di logica della regola R2b". Da solo `lzc` passa.
- `genericfir` di dspfilters si ferma: ha davvero due scrittori sullo stesso segnale.
- `v/b1.sv` (uno spostamento con segno in un giro che bit per bit non è un giro) si ferma con "a loop of logic": forma rara.

## Cosa ho verificato / cosa NON ho verificato

**Verificato**
- Codice: letto il diff `73232a88..HEAD`, tutto `execute.py`, `graph.py`, `cxx.py`, `moment.py`, `check.py`, `netlist.py` fino a circa riga 1330, parte di `bench.py`. Nei documenti: le righe per file e le 5.438 righe di `known.tsv` con la loro divisione tornano.
- Circuiti scritti a mano: 134 file. Quelli finiti dal giudice danno 0 differenze, oppure una fermata o "due risposte" con la NOTE giusta, oppure Verilator non li legge. Eccezioni: i rilievi 1 e 2. Alcuni dei circuiti grandi li ho solo cronometrati, senza giudice.
- Fra questi, le forme di circa 20 errori di Verilator corretti dopo la 5.054 (`v/a*`, `b*`, `c*`): valore giusto con NOTE, uguale, o fermata.
- A caso, con quattro generatori miei (`pos`, `wid`, `col`, `mixb`), semi 800.000.100-800.006.023. Corse finite, con il totale scritto: 566 circuiti (`col` 330, `mixb` 110, `wid` 102, `pos` 24 con la correzione 1). Altri 500 circa vengono da corse che ho interrotto (`wid` circa 354, `mixb` circa 89, `pos` circa 65): il numero è una stima, perché il registro scrive solo i casi non uguali. In tutto zero diversi, zero senza avviso, zero rotti. 180 delle corse finite usano tutte le versioni di Verilator (`FRONT_PLAIN=all`).
- Codice vero di altri, un modulo per volta: common_cells, dspfilters, verilog-axis, verilog-i2c, verilog-pcie, zipcpu, ibex, i core di ultraembedded, core_ddr3, cv32e40p e cvfpu. 457 uguali, 2 parziali, 55 senza riferimento, 10 fermate, zero diversi.

**NON verificato**
- La lista nota e le corse lunghe (vietate dalle regole), i numeri di GitHub, l'esame chiuso di ChiBench (mai aperto).
- Le due correzioni sulla lista nota.
- `netlist.py` dopo la riga 1330 circa e il resto di `bench.py`: non letti per intero.
- I tempi su una macchina vuota: c'erano altri lavori (carico fra 4 e 10 su 4 processori). Per questo la tabella usa i secondi di processore; i tempi del giudice sono invece di orologio, e cambiano con il carico.
- cv32e40p intero, `cv32e40p_top` e `fpnew_top`: mancano file (la cella del clock, il divisore), quindi nessun riferimento.
