> **Ventisettesima lettura del giro 12 (26/12/2026): per questo lettore pulita; nell'insieme NON pulita** (un critico in `100`). Rapporto salvato così come l'ha scritto il revisore, sul codice `b131eb54`. I rilievi sono corretti dopo questa lettura (`CONSEGNA.md`, cause 168-182). Circuiti: `lab/rtl-fpga/traduttore-radice/casi/round12/pass27/reviewer_b/`; righe con il valore giusto: `casi/tables/r27_a.txt` e `r27_c.txt`.

PULITO — CRITICO 0, ALTO 0, MEDIO 2, BASSO 2, AVVISO 1

# Lettore B della ventisettesima lettura (commit `b131eb54`, cartella `front/`)

Nessun valore sbagliato in silenzio, nessuna doppia risposta senza nota, nessun guasto, nessun tempo lungo su codice comune. Restano due stop falsi su codice comune, uno raro, una nota che manca e un elenco incompleto.

| N. | Voto | Cosa | Dove nel codice | Circuito |
|---|---|---|---|---|
| 1 | MEDIO | Tabella impacchettata a due dimensioni, un processo per riga, indice più largo del necessario ma protetto (`if (j < 3)`): si ferma. CONSEGNA.md, causa 163, dice che questa forma "ora si traduce" | `execute.py` `outside` (riga 429) e `graph.py` `never` (riga 356) | `rowcomb.sv` `rc1`, `rc3`; `row3.sv` `row3l`, `row3c`; `row5.sv` `r5c` |
| 2 | MEDIO | Array a due dimensioni, un processo per riga, si scrive solo un pezzo dell'elemento (`t[0][j][1:0] = d`): si ferma. Con l'elemento intero passa | `execute.py` riga 684, caso `split` | `rowlane.sv` `rl1`, `rl2`; `rowcomb.sv` `rl4` |
| 3 | BASSO | Il giudice si ferma su un circuito che il traduttore, da solo, traduce: variabile `automatic` in un processo sul fronte di discesa di un clock spento da un registro | `netlist.py` riga 1947 | `loc2.sv` `k1`, `k2`, `k3`, `k5` |
| 4 | AVVISO | Potenza con esponente negativo in un'espressione senza segno, quando la base ha già la larghezza piena: lo standard dà un altro valore e non esce la nota | `standard.py` righe 157 e 162 | `pow_sign.sv` `ps1`, `ps2`, `ps4` |
| 5 | BASSO | PIANO.md, riga 90: `gen_beyond.py` manca dall'elenco delle prove, e le righe sono 3.353, non 3.322 | documento | — |

I circuiti sono in `/tmp/rev_g27_b/findings/`. I comandi si danno dopo `source /tmp/rev_g27_b/env.sh`, con `F=/tmp/rev_g27_b/findings`.
Le correzioni di 1, 2 e 3 sono in `findings/correzioni.patch`. Le ho applicate a una copia, mai a `repo/`: i circuiti qui sotto passano con "0 differenze" e `test_graph.py` dà 0 errori. **Sulla copia non ho rifatto l'elenco dei circuiti noti**: va fatto prima di usarle.

## 1. MEDIO — una riga per processo, con l'indice protetto

```systemverilog
module rc1(input [2:0] j, input [3:0] d, input e, output [23:0] o);
logic [1:0][2:0][3:0] t;
for (genvar i = 0; i < 2; i++) always_comb begin t[i] = '0; if (j < 3) t[i][j] = d ^ {4{e}} ^ 4'(i); end
assign o = t;
endmodule
```
- Comando: `python3 -I $FR/check.py $F/rowcomb.sv rc1 -`
- Uscita: `FERMATO: rc1.t: bits 12 to 15 are driven by 2 processes`
- `rc3` (righe di 5 posti, indice di 8 bit): `bits 20 to 31 are driven by 2 processes`. `row3l`, `row3c`, `r5c` sono la stessa cosa con i latch.
- Con l'indice largo giusto (`rc2`, `[1:0] j`) passa. In un processo con clock (`row3`) non si ferma, ma escono note in più.

**Perché è un rilievo.** Le due righe non si toccano mai, e la guardia lo dimostra. CONSEGNA.md riga 292 (causa 163) dice: "un processo per riga con righe di 3, 5 o 6 posti e l'indice protetto ora si traduce". È vero solo se l'indice ha i bit giusti. La sezione 3 del piano parla di un processo per *colonna* con l'indice *non* protetto: è un altro caso.

**Causa.** La posizione usa solo i 2 bit bassi di `j`, la guardia ne usa 3. Sono due foglie diverse del grafo, e `Graph.never` prova i loro valori come se fossero indipendenti: trova "guardia vera, ma bit bassi = 3" e non dimostra niente. È prudente, quindi non dà valori sbagliati.

**Correzione (provata).** In `never` e in `table` i pezzi della stessa variabile prendono i bit dallo stesso numero (funzione `spread` nella patch). Dopo: `rc1`, `rc3`, `row3l`, `row3c`, `r5c` danno 0 differenze. `most` conta i bit nello stesso modo e va allineata.

## 2. MEDIO — una riga per processo, si scrive un pezzo dell'elemento

```systemverilog
module rl4(input [1:0] j, input [3:0] d, output [63:0] o);
logic [7:0] t [2][4];
for (genvar i = 0; i < 2; i++) always_comb begin t[i] = '{default: '0}; t[i][j][3:0] = d ^ 4'(i); end
...
```
- Comando: `python3 -I $FR/check.py $F/rowcomb.sv rl4 -`
- Uscita: `FERMATO: rl4.t: bits 56 to 59 are driven by 2 processes`. `rl1` (latch) e `rl2`: `bits 28 to 29 are driven by 2 processes`. `rl3`, uguale a `rl1` ma con l'elemento intero, passa.

**Causa.** `execute.py` 683 calcola quali elementi si possono toccare (`self.reach`), ma alla riga 684, quando si scrive un pezzo (`split`), si segnano tutti: `range(s.words())`.

**Correzione (provata).** `range(first, last)` al posto di `range(s.words())`. Dopo: `rl1`, `rl2`, `rl4` danno 0 differenze.

## 3. BASSO — il giudice si ferma dove il traduttore traduce

```systemverilog
logic s0; always_ff @(negedge clk) s0 <= en; wire g = clk & s0;
always @(negedge g) begin : sb automatic logic [7:0] loc; loc = 1; loc = loc + w; if (loc[0]) loc = loc ^ 3; o <= loc; end
```
- Comando: `python3 -I $FR/check.py $F/loc2.sv k1 -`
- Uscita: `FERMATO: k1.sb.loc: read before anything has written it`. Non è vero: la prima istruzione la scrive.
- `python3 -I /tmp/rev_g27_b/tools/watch.py $F/loc2.sv k1 clk=2`: senza la modalità del giudice traduce (5 registri), con quella si ferma.

**Causa.** `netlist.py` 1947 aggiunge la vista del registro alla lista senza dire di chi è (`reader`). Un registro che tiene il suo vecchio valore sembra letto da un altro.

**Correzione (provata).** `reader.setdefault(x, v)` sulla stessa riga. Dopo: `k1`, `k2`, `k3`, `k5` danno 0 differenze.

Voto basso: la forma è rara (con il fronte di salita, `k6`, passa) e chi usa solo il traduttore non la vede.

## 4. AVVISO — potenza con esponente negativo

```systemverilog
module ps2(input signed [31:0] a, input signed [2:0] b, input [31:0] u, output [31:0] r); assign r = u + a ** b; endmodule
```
- Comando: `FRONT_PLAIN=all python3 -I $FR/check.py $F/pow_sign.sv ps2 -`
- Uscita: `0 differenze`, senza nota.
- Verilator 5.054 (`findings/pow_val.cpp`), con `u = 0`: `a=-1 b=-1 r=ffffffff`, `a=-1 b=-2 r=00000001`. Il nostro circuito è uguale.
- Lo standard: `u` è senza segno, quindi anche `a` lo perde (11.8.2). La base diventa 4.294.967.295, maggiore di 1, con esponente negativo: il risultato è **0** (tabella 11-4).
- Controprova: in `ps5` la base è dichiarata senza segno e Verilator stesso dà 0.
- Con la base più stretta (`ps3`) la nota esce.

**Causa.** Le righe 157 e 162 cercano un allargamento con segno (`EXTENDS`) dentro la base. Se la base è già larga giusta non c'è.

**Correzione (non provata).** Dare la nota anche quando l'esponente ha il segno (`POWSS`) e può essere negativo.

**Limite della prova.** Icarus 12 dà lo stesso valore di Verilator, ma lo dà anche in `ps5`, dove sbaglia di sicuro: non è un testimone. Il valore dello standard l'ho ricavato dal testo, non da un simulatore.

## 5. BASSO — elenco delle prove

`wc -l` sui file elencati dà 3.322; manca `gen_beyond.py`, 31 righe. Il totale è 3.353. Gli altri conti che ho rifatto sono giusti (`standard.py` 1.756, `netlist.py` 2.104, `execute.py` 798, circuiti noti 20.977).

## Visto e non contato

- `d1.sv` `d9`: due istanze guidano lo stesso filo da porte `inout`. Passa senza nota, mentre con due `assign` (`d5`) la nota c'è. Dove i due valori sono diversi lo standard dà `x`, non 0 o 1: non è un AVVISO.
- `u1.sv`: `if (i < 2) t[i] ...` in un processo e `t[2]` in un altro, con `=`, si ferma. È della stessa famiglia dei limiti scritti nella causa 166.

## Cosa non fanno i generatori che c'erano già

Funzioni e task dentro un'`interface` con clock; array di interfacce; variabili di un `package` cambiate da task; scritture con nome gerarchico nei registri di un altro modulo; `bind`; eventi con una funzione, con `edge` o con un elemento scelto da un filo; clock che passano da primitive; pezzi veri a due clock (DDR, divisore dispari, scambio di clock, FIFO asincrona, SPI); circuiti noti cambiati a caso; segni diversi con la stessa larghezza. Li ho scritti io, in `tools/`: `hb`, `hc`, `hd`, `he`, `hw`, `hz`, `hs`, `hx`, `mut`.

## Cosa ho verificato

| Prova | Circuiti | Esito |
|---|---|---|
| `check.py` sui miei generatori (dai registri delle corse) | 2.750 | 2.445 uguali, 57 uguali ma con qualche registro non confrontato, 56 con due risposte e la nota, 135 fermati, 57 senza riferimento. **0 diversi, 0 due risposte senza nota, 0 guasti** |
| Contro Icarus, con più clock (`he`, `mut`) | circa 1.070 provati, circa 500 uguali in `he` | nessuna differenza nostra: fronti al tempo zero, gare fra clock e dati, o errori di Icarus |
| Contro Icarus, segni ed espressioni (`hx`) | 1.020 provati, 939 uguali | 69 differenze. Ne ho lette circa 10: spostamenti con quantità negativa, `<<=` con quantità larga, una gara dentro Icarus. Le altre hanno lo stesso aspetto, e spariscono togliendo quelle forme dal generatore |
| Solo traduzione, in cerca di guasti e tempi | circa 390 | 0 guasti, 0 oltre 12 secondi |
| Famiglie che crescono (`slow.py`) | 25 | tempi regolari |
| Tabelle di valori fatte a mano | 112 forme | giuste; 2 rifiutate |

- Più di un terzo del tempo è andato su più clock, latch, clock fatti dentro, reset asincroni, memorie e task con effetti. Solo `hz` (2 o 3 clock) sono 1.142 circuiti.
- Il codice nuovo (`reach`, `outside`) l'ho provato anche con moduli a parametri diversi e due clock (`rowpar.sv`): 0 differenze.

## Cosa NON ho verificato

- Dei 2.750 circuiti, più della metà (almeno 1.419) è stata giudicata solo con il modello pubblico (`FRONT_PLAIN=0`), cioè tutti gli `hz` e `hw` e una parte di `hc` e `mut`: lì una doppia risposta di Verilator non si vede.
- Le 56 doppie risposte: ne ho lette a mano 4, giuste. Per le altre mi fido del giudice.
- L'elenco completo dei circuiti noti, le corse lunghe e i file ChiBench: non toccati, come da regole.
- Le prime corse, fatte prima di tenere i registri, non sono nel conto. Lì, con `hs`, il giudice ha detto "nessun modello dà il nostro valore" su due forme già note (cause 157 e 161: `{<<N{x}}` con N più largo di x, e `x ** esponente` largo). La seconda l'ho rifatta a mano: il nostro valore è giusto.
