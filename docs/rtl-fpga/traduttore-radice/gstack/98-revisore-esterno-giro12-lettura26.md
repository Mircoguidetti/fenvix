> **Ventiseiesima lettura del giro 12 (26/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `d89bdff4`. I rilievi sono corretti dopo questa lettura (che cosa resta è in `CONSEGNA.md`, causa 166). Circuiti: `lab/rtl-fpga/traduttore-radice/casi/round12/pass26/reviewer_b/`, righe con il valore giusto in `casi/tables/r26_b.txt`.

NON PULITO: 1 CRITICO, 0 ALTO, 2 MEDIO, 5 BASSO, 2 AVVISO

Lettura 26, lettore B (avversario). Commit letto: `d89bdff4`. Tutti i file sono sotto `/tmp/rev_g26_b/`.

| n. | voto | cosa | nato con l'ultima differenza? | circuito più piccolo |
|---|---|---|---|---|
| 1 | CRITICO | Un clock che serve solo dentro la condizione di un `iff` viene buttato via come clock: il registro prende un valore sbagliato, in silenzio | no, c'era già in `d2de953d` | `findings/crit3/k2.sv`, `findings/crit/c6.sv` |
| 2 | MEDIO | Fermata falsa: un processo per riga in un `generate`, con righe di 3 colonne (o un altro numero che non è una potenza di 2) | non controllato | `findings/h/onehot3.sv`, `findings/x/onehot_ff.sv` |
| 3 | MEDIO | Due clock con un periodo comune lungo (100 MHz e 48 MHz scritti in ps): il giudice dice GUASTO | non controllato | `findings/per/two.sv` |
| 4 | BASSO | Nota falsa "vector with more than one dimension" su `$signed(a[7:0]) * $signed(b[7:0])`, con `a` e `b` semplici `[7:0]` | sì | `findings/falsi/sgfull.sv` |
| 5 | BASSO | Nota falsa sul valore di un `enum logic [7:0] {LAST = $bits(a), CW = $clog2(N)}` | sì | `findings/falsi/enum1.sv` |
| 6 | BASSO | Nota falsa "index with more bits" su `assign y[2 ** l - 1 + k]` in un `generate` (gli alberi di lzc e arbitri) | no | `findings/falsi/n1.sv` |
| 7 | BASSO | Nota falsa "vector with more than one dimension" su `48'(a1[8'(a0) % 43 +: 87])` | non controllato | `findings/x/r3.sv` (non ridotto) |
| 8 | BASSO | Nota sulle classi con un tipo che dipende da un altro parametro, anche per `C#(4)` quando 4 è già il valore di partenza | non controllato | `findings/piece/c1.sv` |
| 9 | AVVISO | `!(i inside {n}) == 1'b1` e forme vicine: sbagliate per lo standard, uguali a Verilator, senza NOTE | no | `findings/wild/w1.sv` |
| 10 | AVVISO | La regola nuova sui pezzi con segno (PIECE) non guarda `==`, né i `localparam` e gli `if` calcolati prima del circuito | regola nuova, chiusa a metà | `findings/piece/p1.sv` |

## 1. CRITICO: un clock letto solo da un `iff`

```
//C clk=4,ck2=4@1
module k2(input clk, ck2, input [7:0] d, output logic [7:0] q);
  logic l; always_latch if (ck2) l = d[0]; always_ff @(posedge clk iff l) q <= d;
endmodule
```

Comando: `source env.sh; cd findings/crit3; FRONT_PLAIN=all python3 -I ../../tools/files.py k2.sv` (chiama `check.py` con i clock della prima riga).

Risultato, senza nessuna NOTE:
`different | tick 1: register k2.l: ours 0x0, Verilator 0x1 / tick 1: register k2.q: ours 0x0, Verilator 0x7d (221 in all)`

**Perché il valore giusto è quello di Verilator.**
- `clk` sale agli istanti 0, 4, 8 e scende a 2, 6. `ck2` sale a 1, 5 e scende a 3, 7. I fronti non cadono mai insieme, quindi non c'è nessuna gara.
- Tra 1 e 3 `ck2` è alto e il latch prende `d[0]` = 1. Quando `clk` sale a 4, `l` vale 1 e `q` prende `d`.
- Nel nostro circuito `ck2` è un ingresso guardato solo prima dei fronti di `clk`. Lì è sempre 0, quindi il latch non si apre mai e `q` resta 0 per sempre.
- Banco di prova scritto da me (`crit3/tb.sv`), Verilator normale, `-O0` e `-O3`: tutti e tre danno `t=5 l=1 q=00`, `t=9 l=1 q=7d`.
- Lo stesso circuito scritto con `if (l)` al posto di `iff l` (`crit3/k4.sv`) da noi è giusto (`same`).
- Icarus non legge `iff` (errore di sintassi), quindi non è un testimone.

**Altri casi.**
- `crit3/r1.sv`, scritto come in un chip a due fasi (comando di scrittura tenuto da un latch sulla seconda fase): `cfg` e `n` restano 0, Verilator 0xbd e 1, 297 differenze.
- Senza latch: `always_ff @(posedge clk iff ck2) q <= d;` con `clk=2,ck2=2` (`crit/c6.sv`): noi 0, Verilator 0x7d, 348 differenze. Qui i due fronti cadono insieme e lo standard lascia libero l'ordine. Il valore è comunque diverso da quello dei modelli di Verilator provati, e nessuno lo dice.
- Sbagliati anche con `iff !ck2`, un filo in mezzo, un campo di una struct, una funzione, `negedge`, `edge`, `iff ck2 or negedge d[3]`, un clock fatto dentro (`crit/v1,v4,v5`, `crit2/f5,f6,f8c,g2-g5`).
- Giusti: le stesse letture fuori da un `iff` (`if`, funzione, task, indice di memoria, latch più `if`).

**Riga.** `front/netlist.py:1739`, `read_inputs()`. Cerca gli ingressi letti dalle uscite e dai corpi dei processi, e il suo commento dice "what starts the processes does not count". La condizione di un `iff` sta proprio lì, ma decide se il registro cambia. Così alla riga 1709 `ck2` finisce tra i clock che "nobody looks at", e non diventa mai un clock vero. Il controllo nuovo in `emit` (riga 1927) non lo vede, perché `ck2` non è mai entrato in `self.dropped`.

**Correzione provata** (`tmp/f1.diff`, poi tolta): aggiungere a `read_inputs()`, alle righe 1709 e 1943, i clock che stanno nelle condizioni dei sensi:
```
def guard_clocks(self): return {self.g.nodes[i][3][0] for s in self.senses.values() if s.condition is not None
                                for i in self.g.support(self.free.resolve(s.condition)) if self.g.nodes[i][0] == "clock"}
```
Con questa tutti i circuiti `crit`, `crit3/k2-k4`, `crit2/f5,f6,f8,g2-g5` e `dr/x41,x42,x44` diventano `same`. Non ho rifatto le prove del progetto con la correzione. `gen_clocks.py`, `gen_corners.py` e `gen_moments.py` scrivono già degli `iff`: conviene aggiungere il caso "il clock è letto solo lì".

## 2. MEDIO: fermata falsa, un processo per riga con 3 colonne

```
module onehot3(input clk, input [2:0][1:0] i, output logic [2:0][2:0] g);
  for (genvar j = 0; j < 3; j++) begin : o always_comb begin g[j] = '0; if (i[j] < 3) g[j][i[j]] = 1'b1; end end
endmodule
```
- `stop | onehot3.g: bits 3 to 3 are driven by 2 processes` (`netlist.py:917`).
- Con `always_ff` (`onehot_ff.sv`): `written by more than one process on the same edge (the order is not defined)` (`netlist.py:1306`).
- `i[j] < 3` tiene ogni scrittura nella sua riga, quindi il codice è giusto. È la forma normale della concessione di un crossbar. Con `g [3]` (righe non impaccate) passa.
- La sezione 3 del piano elenca solo la forma girata, un processo per colonna.
- Correzione: con un indice di riga costante, prendere come zona scritta la riga intera; oppure scrivere la forma nella sezione 3.

## 3. MEDIO: periodo comune lungo

`cd front; python3 -I check.py /tmp/rev_g26_b/findings/per/two.sv two - clk=10000,usb_clk=20834@1`
→ `GUASTO: ErroreCalendario('periodo comune 104170000 troppo grande') tick_attivi:65 < abbassa:31 < __init__:248`

- Sono due contatori su due clock comuni. La traduzione riesce; si rompe il giudice (`bench.py:248`, che passa da `abbassa`).
- Il limite è nei documenti di N5, non nel piano.
- Nel modo generale lo stesso limite dà invece una fermata con un messaggio (`netlist.py:1836`).
- Correzione: dare FERMATO con il consiglio di usare periodi più corti, e scriverlo nella sezione 3.

## 4-8. BASSO: note false (i valori sono giusti)

Comando per 4-6: `python3 -I ../tools/files.py falsi/*.sv` da `findings/`. Dicono tutte `same`, con la NOTE.
- **4.** `sgfull.sv`: la nota parla di un vettore con più dimensioni, ma `a` e `b` ne hanno una. `standard.py:599`, `taken_whole`. Il codice vecchio non dava nessuna nota. Correzione: chiedere che il tipo di partenza abbia davvero più di una dimensione.
- **5.** `enum1.sv`: `$bits` e `$clog2` danno valori che entrano negli 8 bit. Il codice vecchio non dava nessuna nota. Correzione: non avvisare quando il valore costante entra.
- **6.** `n1.sv`: l'indice è una costante dentro i limiti.
- **7.** `x/r3.sv`: visto su un circuito fatto a caso, non ridotto e non cercato nel codice.
- **8.** La classe è la stessa con e senza il parametro scritto.

## 9. AVVISO: negazione di `inside` o `==?` confrontata con una costante

```
module w1(input [3:0] i, input bit [2:0] n, output y, e);
 assign y = !(i inside {n}) === 1'b1;
 assign e = i != {1'b0, n};
endmodule
```
- `n` è a due stati, quindi non ci sono jolly e il valore giusto è `e`. Verilator (normale e `-O0`) sbaglia 128 valori su 128 (`wild/tb.cpp`). Noi facciamo come lui: `same`, nessuna NOTE.
- Lo stesso con `== 1'b1`, `!= 1'b0`, `!!!(...)`, `(i !=? n) == 1'b1`, `^ 1'b1`, `-> 1'b0`, `!{2{X}}`, `!(int'(X))`. In `t5b.txt`: 309 forme, 43 senza la nota che serve, 51 con una nota di troppo.
- Riga: `standard.py:431`, `wild()`. Un confronto con una costante, o un `!` esterno, viene contato come una negazione anche quando non lo è.
- Correzione provata (`tools/wild.diff`, poi tolta): in quei casi dire "non si sa" e avvisare. Le note mancanti scendono da 43 a 4, quelle di troppo salgono da 51 a 79.

## 10. AVVISO: la regola PIECE è chiusa a metà

Con `logic signed [1:0][3:0] v` un pezzo `v[1:0]` per lo standard non ha segno; per Verilator e per noi sì. `findings/piece/p1.sv` ha queste tre forme insieme e `check.py` dice `same` senza nessuna NOTE:
- `v[1:0] == s`, con `s` con segno e più corto: `==` e `!=` non sono guardati;
- `localparam logic signed [1:0][3:0] K = 8'h93; localparam logic [15:0] L = K[1:0];`: dà `ff93`, giusto `0093`;
- `if (K[1:0] < 0)` che sceglie un pezzo di circuito.

La stessa costante usata dentro il circuito (`assign z = K[1:0]`, `piece/p2.sv`) la nota ce l'ha.

Riga: `standard.py:599`. Correzione: aggiungere EQ e NEQ, e chiamare la regola anche sulle costanti calcolate prima.

## Cosa ho verificato
- **Generatori miei**: circa 2.300 circuiti (moduli come nei chip, clock divisi e chiusi, vettori fatti a pezzi, `case`, reti di porte con celle e UDP). Nessun `different`, `unwarned` o GUASTO. Nell'ultima serie, reti di celle: 280 su 280 `same`; vettori fatti a pezzi: 342 su 342. I "no reference" vengono da un errore del mio generatore `mc.py`.
- **Difetto 1**: è venuto da 50 circuiti mirati ai clock che non servono (`findings/dr`): 3 `different`, 5 fermate elencate, 42 `same`.
- **A mano**: circa 110 circuiti come nei chip veri (ICG, APB, FIFO con Gray, arbitri, lzc, SECDED, AXI-lite, interfacce, union, SPI, catene di reset), 24 con clock fermi, più circa 60 varianti del difetto 1.
- **Valori giusti calcolati da me**: circa 700 righe di tabelle (`findings/t1`-`t8.txt`).
- **Icarus**: 86 circuiti. Le differenze erano valori x, oppure forme che hanno già la nota.
- **Errori improvvisi**: circa 730 circuiti con sintassi rara, `$bits`, `$size` e letture oltre la fine: nessuno.
- **Tempo**: circa 40 famiglie grandi, tutte quasi lineari. Le più lente: crossbar 32x32 44 s, AES a 10 giri 39 s.
- **Mutanti** in tre circuiti: visti tutti, tranne uno che non cambia nessun valore.
- **Documenti**: numeri di righe, famiglie e forme controllati, veri.

## Cosa NON ho verificato
- `-O3` in modo sistematico (solo sul difetto 1), Verilator con più thread.
- L'elenco dei casi noti, le prove lunghe e l'esame ChiBench (vietati), chip interi.
- Le prove del progetto con le correzioni che propongo.

Nella mia copia ho cambiato solo `check.py` (opzioni scelte da una variabile) e `bench.py` (libreria per la traccia); `netlist.py` e `standard.py` sono tornati come nel commit.
