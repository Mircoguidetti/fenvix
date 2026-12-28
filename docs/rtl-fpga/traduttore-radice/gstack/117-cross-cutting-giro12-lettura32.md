> **Trentaduesima lettura del giro 12 (27/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `bb8dd1ea`. I rilievi sono corretti dopo questa lettura (`CONSEGNA.md`, cause 226-235).

NON PULITO — CRITICO 0, ALTO 3, MEDIO 1, BASSO 7, AVVISO 1

Trentaduesima lettura, lettore C: ogni regola in ogni posto. Codice `bb8dd1ea` (prima: `b0da4982`). I circuiti sono in `/tmp/rev_g32_c/findings/`, i programmi in `/tmp/rev_g32_c/tools/`.

| N. | Voto | Che cosa | Prova |
|---|---|---|---|
| 1 | ALTO | Un filo collegato all'uscita di un'istanza, che riceve il valore da un `initial` (o è una porta del modulo più alto, o una variabile di un pacchetto): due risposte di Verilator, nessun avviso. La causa 214 è chiusa a metà | 18 circuiti: `a1/d11net`, `a2/e5wide`, `a2/e1topport`, `b4/i9`... |
| 2 | ALTO | Il predefinito di una porta collegata, se un `initial` scrive quel segnale solo sotto una condizione che è falsa: due risposte, nessun avviso | `a8/m5initif`, `a8/m7task` |
| 3 | ALTO | Il giudice non prova mai un confronto con un prodotto o un quoziente (`cnt == w * h - 1`): un ramo perso passa come "0 differenze" | 10 circuiti: `j/u5`, `u6`, `u7`, `u10`, `u11`, `s1`, `s2`, `s9`, `u1`, `u4` |
| 4 | MEDIO | Un `case` completo senza `default` su un pezzo di vettore: ci si ferma ancora, e la sezione 3 del piano dice che passa | `tools/a6.txt` k1, k2if |
| 5 | AVVISO | `case (s) 4'hf:` con `s` con il segno, in una funzione costante: il ramo che si prende è creduto morto e l'avviso si perde. Nato con le ultime correzioni | `a9/case`, `a9/casew`; `tools/t3.txt` (8 righe) |
| 6 | BASSO | Avviso falso "past the end of a field" con l'indice protetto, se ci sono altre condizioni vicine | `tools/b5.txt` g1, g2, g3; `b6.txt` w1, w3, r1, r2 |
| 7 | BASSO | Avviso falso "a latch in the same vector" su logica pura. Nato con le ultime correzioni | `tools/a5.txt` h14 |
| 8 | BASSO | Avviso "signals that never change" dato per la copia sbagliata del modulo | `b2/w6`, `b2/w7` |
| 9 | BASSO | Avviso falso sul valore iniziale (`output logic q = 1'b1` collegata a `logic w = 1'b0`: tutti uguali) e su `$signed(a) / $signed(b)` di 16 bit dati a 32 | `a1/d12both`, `tools/b7.txt` z4 |
| 10 | BASSO | Fermate false: array guidato in parte da un'istanza (il messaggio parla di una funzione che non c'è); `initial` su un campo e `assign`/`always_comb` sull'altro; `$past` di un segnale con un valore iniziale in un'interfaccia o in un pacchetto | `b1/p4`, `p9`, `p11`, `p14`; `b3/past3`, `past6` |
| 11 | BASSO | Tempo: lo stesso ciclo su 1.024 bit prende 35,8 s con un `case` completo senza `default`, 2,0 s con il `default` | `tools/time.py partcase 1024`, `partdef 1024` |
| 12 | BASSO | Il piano (riga 178) nomina `bench.aimed`, che non c'è più: ora è `bench.Aims` | `grep -n aimed bench.py` |

Ogni circuito della tabella si rifà con `source /tmp/rev_g32_c/env.sh; python3 -I /tmp/rev_g32_c/tools/batch.py tools/FILE.txt 2 NOME` (giudice) o `python3 /tmp/rev_g32_c/tools/notes.py tools/FILE.txt` (solo avvisi). `FRONT_PLAIN=all` dove dico "tutti i modelli".

## 1. ALTO: il valore iniziale di un filo guidato da un'istanza

```
module s(input clk, input rst, input [7:0] d, output logic [7:0] q); always_ff @(posedge clk) if (rst) q <= 0; else q <= q + d; endmodule
module t(input clk, input rst, input [7:0] d, output logic [7:0] o); reg [7:0] cnt; initial cnt = 8'd200; s u(.clk, .rst, .d, .q(cnt)); assign o = cnt; endmodule
```
Uscita del giudice: `DUE RISPOSTE SENZA AVVISO: DIFFERENZA tick 0: output o: ours 0x0, Verilator 0xc8`. Verilator accetta il file senza nessun avvertimento suo (guardato con `--lint-only` su `d11net`, `d1`, `d14pkg`).

Lo stesso circuito con `logic w = 1'b1;` (il valore nella dichiarazione, `a1/d1`) ha l'avviso. Il testo di quell'avviso dice già "or in an `initial`", ma lì non esce. `CONSEGNA.md`, causa 214, dice "Ora c'è l'avviso".

Dove manca:
- `initial` nel modulo che contiene l'istanza: `d11net`, `e4initreg`, `e5wide`, `e6cond`, `e7tdecl`, `e14task`, `i1`, `i8`, `i10`, `m14gen`; `initial` in un altro modulo (`d16hier`); `initial` con `<=` (`e8nb`).
- la porta di uscita del modulo più alto, con il valore nella dichiarazione (`e1topport`) o da un `initial` (`e2topinit`, `i9`). In `i9` la differenza resta per 300 confronti.
- una variabile di un pacchetto: `d14pkg`, `e15pkg2`.
- se il filo è un clock, il circuito resta sfasato per tutta la prova: `m10outclk`, 150 differenze.

**Causa** (`tree.py`, `Tree.started`), tre pezzi:
1. `if whole: driven.add(v)`: un `initial` che scrive tutta la variabile toglie il caso. È giusto per il predefinito di un ingresso, non quando il valore che conta è proprio quello dell'`initial`.
2. Il filtro `begun` tiene solo le variabili che hanno cambiato nome (`ports... != var.loc`). Quando resta la variabile di fuori (porta del modulo più alto, pacchetto) non la vede.
3. `starts` guarda solo `ASSIGN`, non `ASSIGNDLY`.

**Come si corregge.** Per il pezzo 1 ho provato, e poi tolto: aggiungere a `driven` solo se `ports.get(x["loc"], ...)` è il posto della variabile stessa, e solo se l'assegnazione sta direttamente nell'`initial`. Sui 19 circuiti dei rilievi 1 e 2 che ho rifatto, 14 hanno preso l'avviso; restano `d14pkg`, `e1topport`, `e2topinit`, `i9` (pezzo 2) e `e8nb` (pezzo 3). Non ho rifatto i casi noti con questa modifica.

## 2. ALTO: il predefinito di una porta, con un `initial` sotto condizione

```
module s(input clk, input logic e = 1'b1, output logic q); assign q = e; endmodule
module t(input clk, input d, output logic o); logic v; task tk(input x); if (x) v = 0; endtask initial tk(1'b0); always_ff @(posedge clk) v <= d; s u(.clk, .e(v), .q(o)); endmodule
```
`DUE RISPOSTE SENZA AVVISO: DIFFERENZA tick 0: output o: ours 0x0, Verilator 0x1`. Senza l'`initial` (`a8/m2reg`) l'avviso c'è. L'`initial` qui non scrive niente, ma `starts` cerca le assegnazioni con `walk`, quindi conta anche quelle dentro un `if`. Stessa riga del rilievo 1, altro posto del linguaggio. La modifica provata sopra mette l'avviso in tutti e due i circuiti.

## 3. ALTO: il giudice e i prodotti

```
module t(input clk, input rst, input [7:0] w, h, input [7:0] d, output logic [7:0] q, output logic [15:0] c);
always_ff @(posedge clk) if (rst) c <= 0; else if (c == w * h - 16'd1) begin c <= 0; q <= d; end else c <= c + 1; endmodule
```
Con `tools/lost.py` metto un errore solo nella traduzione: il ramo dietro il confronto non si prende mai. Il giudice, con le sue prove normali, risponde `same` ("0 differenze").

| Circuito | Confronto | Giudice con l'errore dentro |
|---|---|---|
| u5, u6, u7 | `n == w * h`, `cnt == w * h - 1`, contatore con quel limite | `same` |
| u10, u11 | `a * 3 == b`, `a * b + c == 123456` | `same` |
| s1, s9, u1 | `a * b == 1000000`, `a * b == 32'sh40000000` (anche nella forma della saturazione) | `same` |
| s2, u4 | `a / 10 == 4321`, `a / b == 77` | `same` |

Con 2.500 colpi e quattro prove, `u5` e `u7` si vedono (primo segno al tick 608 e 606); `u1` ancora no. I confronti dietro somme, `xor`, maschere, spostamenti variabili, conteggi di bit e byte girati invece si vedono (provati: `j1`-`j5`, `k1`, `k2`, `k4`-`k6`, `s3`-`s6`, `s8`, `s10`, `s11`).

È la stessa classe delle cause 216-218 (alti della lettura scorsa), chiusa per le somme e non per i prodotti. Non è un errore del traduttore: qui le traduzioni vere sono giuste.

**Causa** (`bench.py`, `Aims.aim`): su `mul`, `divu`, `divs` si finisce in `return True   # nobody knows here`. In `u5` l'unica situazione cercata è `n` a un numero a caso, mai uguale al prodotto.

**Come si corregge.** Fare il conto in avanti: scegliere a caso gli ingressi del prodotto, calcolarlo, e chiedere quel valore all'altro lato (`n`, `c`). Quando l'altro lato è un numero fisso, provare i suoi divisori.

## 4. MEDIO: `case` completo senza `default` su un pezzo di vettore

```
module t(input [7:0] a, b, input c, output logic [7:0] y); always_comb begin
case (a[1:0]) 0: y[3:0] = a[3:0]; 1: y[3:0] = b[3:0]; 2: y[3:0] = 5; 3: y[3:0] = ~a[7:4]; endcase
if (y[1]) y[2] = c;
if (c) y[7:4] = y[3:0]; else y[7:4] = b[4:1]; end endmodule
```
`STOP line 1: a latch that is read and then written again in the same process (t.y depends on how many times it runs)`. Non c'è nessun latch. Con `default` al posto di `3` (`k6default`) passa. La sezione 3 del piano dice: "con un pezzo di un vettore o un campo di una `struct` passa anche senza". Si fermava anche nella versione di prima. Le forme più semplici passano (`h1`, `h3`-`h13`, `k3`-`k5`, `l1`-`l10`). In un generatore a caso su queste forme (`g1.py`) 57 file su 90 si fermano; non ho controllato uno per uno se sono tutti questa causa.

**Causa probabile:** `settle_part` (`execute.py`) sistema solo i bit letti in quel punto; dopo la scrittura di `y[2]` la prova su tutto `y[3:0]` non riesce più. Il punto preciso non l'ho isolato.

## 5. AVVISO: segno e `case` nelle funzioni costanti (nato con le ultime correzioni)

```
module t(input clk, output logic [7:0] y); function automatic logic [7:0] f(input logic signed [3:0] s, input int k); f = 0; case (s) 4'hf: k = k + 1; default: ; endcase f[k] = 1; endfunction
localparam logic [7:0] L = f(-1, 7); assign y = L; endmodule
```
Per lo standard, se una voce non ha il segno si confronta senza segno: `-1` su 4 bit è `4'hf`, quindi `k` vale 8, `f[8]` non scrive niente e `y` è 0. Verilator e noi diamo 1. Nessun avviso. La versione di prima lo dava (rifatto con `base/`). Le altre righe della tabella `t3.txt` sono la stessa cosa in lettura.

**Causa** (`standard.py`, `Run.item`): `x == y` confronta -1 con 15. **Correzione:** confrontare i due valori nei bit del più largo, con il segno solo se tutte le voci e il soggetto lo hanno.

## 6-12. Bassi
- **6.** `assign o = (i < 6 && s.v[i]) || (j < 6 && s.v[j]);` con `s.v` campo di 6 bit: avviso falso. `Runner.outside` usa solo `g.never(here e bad)`; più condizioni ci sono, più ingressi ci sono da provare, e la prova rinuncia. `select` e `assign` usano anche `g.within`: basta fare lo stesso in `outside`. Con un vettore normale (`w4`, `w5`, `r3`, `r4`) l'avviso falso non c'è.
- **7.** `h14`: due `case` completi senza `default` su `z[0]` e `z[1]`, poi `if (z[1][0]) z[1][2] = 1`. Nella versione di prima nessun avviso.
- **8.** `at_once` in `tree.py` è un insieme di posti nel testo, uguale per tutte le istanze. In `w6` la copia con `w` legata a `a` riceve l'avviso dell'altra.
- **9.** `z4`: un numero di 16 bit esteso a 32 non può essere il più piccolo a 32 bit.
- **10.** Le ho cercate nella sezione 3 e non le ho trovate. C'erano tutte anche nella versione di prima.
- **11.** Da 512 a 1.024 bit il tempo cresce di 5 volte (6,9 e 35,8 s). La versione di prima su questo circuito si fermava.

## Cosa ho verificato / cosa NON ho verificato

**Verificato**
- 770 file scritti qui e passati dal giudice (alcuni con 2 o 8 moduli dentro). Per il giudice, 30 circuiti piccoli con errori messi apposta nella traduzione (altri 12 li ho scritti e non provati, o l'errore non ci entrava). Nessun valore nostro diverso da tutti i modelli di Verilator. Tre generatori a caso (valori iniziali attraverso le porte; costrutti misti con due clock; `case` completi) senza differenze non spiegate, oltre ai rilievi 1 e 2.
- Tabelle con il valore giusto accanto, circa 2.280 righe: 669 nuove (indici, copie con parametri diversi, tipi come parametri, funzioni costanti, cifre `x`, segno nei confronti) e 1.609 prese a caso dalle tabelle del progetto e spostate dentro un'interfaccia, un array di istanze, un `generate case` e un modulo annidato con `defparam`. Avvisi mancanti: solo le 8 righe del rilievo 5.
- 988 circuiti guardati solo per gli avvisi: scritture oltre la fine in 18 modi per 18 tipi di variabile, il segno nelle condizioni in 16 posti, le letture protette da `?:`, `&&`, `||` in 25 forme. Nessun avviso perso.
- I tempi di 10 famiglie fino a 512 o 1.024: solo il rilievo 11.
- Documenti: il numero delle famiglie di `scale.py` (69), le righe di `r31.txt` (114) e i casi noti (26.600) sono giusti; le frasi sbagliate sono nei rilievi 1, 4 e 12.

**NON verificato**
- Lo standard sul rilievo 1: un filo con un `initial` e un'istanza che lo guida è probabilmente vietato dallo standard, ma Verilator lo accetta senza dire niente. Il voto viene dalle due risposte senza avviso, come nella lettura scorsa.
- Icarus: non usato.
- La correzione del rilievo 1 sui casi noti, e quelle degli altri rilievi (solo proposte).
- `cxx.py`, `early.py`, `graph.py` e `schedule.py` non li ho letti per intero; `netlist.py` e `standard.py` solo nelle parti nuove e negli avvisi.
- I casi noti, le corse lunghe e i file di ChiBench: non toccati, come chiesto.
