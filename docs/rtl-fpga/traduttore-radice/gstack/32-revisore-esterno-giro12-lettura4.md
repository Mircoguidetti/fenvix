> **Quarta lettura del giro 12 (24/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `b4113c57`. Ogni rilievo critico e alto è stato rifatto da chi scrive il codice, ed era vero. 1, 2, 3 e 4 corretti (1 e 2 ora si fermano); 5 corretto per gli array ma non per i vettori (lo ha mostrato la quinta lettura, corretto lì); 6 ora si ferma, ma non nei processi con clock (trovato e corretto nella quinta lettura); 7 corretto nel piano. La correzione deve ancora passare da revisori nuovi (quinta lettura). I circuiti citati sono in `lab/rtl-fpga/traduttore-radice/casi/round12/pass4/reviewer_b/`, i generatori in `casi/round12/generators/` (`gen_a`...`gen_h` lì si chiamano `q_a`...`q_h`).

NON PULITO — 1 CRITICO, 2 ALTI, 3 MEDI, 1 BASSO

Revisore B, giro 12, quarta lettura (24/12/2026). Codice letto: commit `b4113c57`, cartella `front/`. Cartella di lavoro `/tmp/rev_g12p4_b`; i circuiti sono in `findings/`, i programmi in `tools/`.

| N. | Voto | Cosa | Dove | Prova |
| --- | --- | --- | --- | --- |
| 1 | **CRITICO** | `m[a][p] <= d;` seguito da `m[a] = y;` nello stesso processo: gli altri bit della parola restano quelli vecchi. Nessun avviso. Verilator (4 versioni) e standard danno un altro valore | `execute.py`, `assign`, ramo `ARRAYSEL` con posizione che cambia | `findings/f1_mix.sv` |
| 2 | **ALTO** | Processi scritti nello stesso posto del testo (un `for` di `generate`, o un `task` chiamato da due processi) che scrivono con `=`: l'ordine letto dall'albero è attribuito al processo sbagliato. Il valore non è di nessun Verilator; c'è solo l'avviso generico sull'ordine | `netlist.py`, `views`, `self.sources` | `findings/f2_order.sv`, 6 circuiti a caso |
| 3 | **ALTO** | Il giudice scusa un errore vero come "due risposte", quando è raro e il circuito ha una variabile che il Verilator del cliente toglie | `bench.py`, `compare` (stati a caso) con `shows` | `tools/judge_rare2.py`: 5 errori su 14 scusati |
| 4 | MEDIO | Avviso falso su codice comune, nato con l'ultima correzione: `for ... begin m[i] = ...; if (m[i]) ... end`. Con il rilievo 3 nasconde errori veri | `execute.py`, `select`, `self.pieces` | `findings/v16.sv`, `tools/judge_rare3.py` |
| 5 | MEDIO | Fermata falsa: `for (genvar g...) always @(posedge clk) p[g] = ...;` senza nessuna corsa fra processi | `netlist.py`, `turns`, `check_order` | `findings/m1.sv`, `m2.sv` |
| 6 | MEDIO | Funzione di un'interfaccia con `/*verilator no_inline_task*/`: valore diverso da ogni Verilator, senza avviso. Il nostro è quello dello standard | manca un avviso in `remarks` | `findings/f5_noinline.sv` |
| 7 | BASSO | Il piano dice che `mutants.py` "passa da tutto il giudizio": la scusa "undefined" non è mai provata | `check.py`, `if found and not spoil` | lettura del codice |

I rilievi 2 e 5 hanno la stessa radice: il traduttore riconosce i processi dal posto nel testo, che per due processi può essere lo stesso.

---

## 1. CRITICO: scrittura `<=` di un bit di una parola, poi `=` sulla stessa parola

```
module f1_mix(input clk, input [1:0] a, input [2:0] p, input d, input [7:0] y, output [7:0] q);
  logic [7:0] m [4];
  always @(posedge clk) begin
    m[a][p] <= d;     // arriva alla fine: un bit solo
    m[a] = y;         // subito: tutta la parola
  end
  assign q = m[a];
endmodule
```
`FRONT_PLAIN=all python3 -I check.py f1_mix.sv f1_mix - clk=2`
```
DIFFERENZA tick 0: memory f1_mix.m[2]: ours 0x80, Verilator 0x9b / tick 3: m[1]: ours 0x1, Verilator 0x4d ... (nessun NOTE)
```
**Perché ha ragione Verilator.** `m[a] = y` vale subito; alla fine del tick arriva solo il bit `p`. Quindi la parola è `y` con il bit `p` uguale a `d`. Con un banco Verilog (`f1_tb.sv`: y=F6, p=3, d=1) Verilator normale, `-O0`, `-O3`
e `--public-flat-rw` danno tutti `fe`, che è il valore dello standard. Verilator non stampa `BLKANDNBLK` su questo file.

**Causa.** Con una posizione che cambia, `assign` scrive l'elemento intero. I bit non toccati li prende da `self.element(st, var, address)`, cioè dal valore *in quel punto* del processo. In `run`, `end.array_later[v] = now + later`:
la scrittura intera arriva dopo e cancella quello che `=` ha scritto più sotto. Per i vettori semplici non succede (foglie `keep` e funzione `over`).

**Correzione.** La più semplice: fermarsi se la stessa variabile ha un `<=` a posizione variabile e una scrittura con `=`. Provata in `findings/correzioni_provate.diff`. Quella completa: tenere maschera e dati nella `Write`, e
prendere i bit vecchi quando la scrittura arriva.

## 2. ALTO: l'ordine di un altro processo, quando due processi stanno nello stesso posto del testo

```
module f2_order(input clk, clk2, input [3:0] d, output reg [3:0] x, output [7:0] o);
  logic [3:0] p [2]; logic dv=0; always @(posedge clk) dv <= ~dv; wire [1:0] ck = {dv,clk2};
  always @(posedge clk2) x <= p[0];
  for (genvar g=0;g<2;g++) always @(posedge ck[g]) p[g] = d + 4'(g);
  assign o={p[1],p[0]};
endmodule
```
`check.py f2_order.sv f2_order - clk=2,clk2=2`
```
DIFFERENZA tick 0: register f2_order.x: ours 0x0, Verilator 0x8 (346 in all; NOTE 1 values that depend on the order ...: f2_order.p)
```
- Le **stesse** scritture su due righe (`f2_order_lines.sv`) danno **0 differenze**: cambia solo come è scritto il testo.
- Con il banco `f2_tb.sv`, Verilator normale, `-O0`, `-O3` e `--public-flat-rw` danno tutti `x` = `d` dello stesso tick (1, 4, 7, a, d, 0). Noi diamo il valore di prima.
- A caso: `gen_d.py` (generate) 3 diversi su 70, semi 953000009, 953000013 e 953000059; `gen_f.py` (un `task` chiamato da più processi) 3 su 45, semi 955000000, 955000017 e 955000026.

**Perché ALTO e non CRITICO.** Lo standard qui non fissa l'ordine e un avviso su `p` c'è. Ma la regola R2 del piano promette l'ordine di Verilator, oppure una fermata: qui non c'è né l'uno né l'altra. Per il criterio 5.1 è un "diverso".

**Causa.** `self.sources = {nome: {passo: id(q) for q in owners for passo in s.of([nome], places(q))}}`. Due processi con lo stesso `loc` trovano gli stessi passi, e nel dizionario resta solo l'ultimo. Se quello rimasto non parte in quel
tick, il traduttore crede che nessuno abbia scritto prima.

**Correzione provata.** In `views`, se due padroni della stessa variabile hanno un passo in comune, il risultato è "non si sa", e la traduzione si ferma (diff). Con la correzione i 6 semi si fermano, `f2_order_lines.sv` resta uguale, e 240
circuiti nuovi di `gen_d` e `gen_f` danno 0 diversi.

## 3. ALTO: il giudice scusa un errore vero

`tools/judge_rare2.py` scrive un circuito giusto e cambia apposta un bit di una costante nella netlist. L'errore si vede circa un tick su 1.000. Il registro sbagliato (`p`) ha un avviso comune ("bits that may be read past the end of a vector").

| Circuito | Errori visti dal giudice | Detti "different" | **Scusati "two answers"** |
| --- | --- | --- | --- |
| con in più `always @(posedge clk) aside <= aside + y;`, che nessuna uscita mostra (`judge_rare2.py 1 1 25`, primi 23: il 24° tagliato dal limite di tempo) | 14 | 9 | **5** |
| lo stesso senza `aside` (`judge_rare2.py 0 1 25`) | 13 | 13 | 0 |
| con `aside`, dopo la correzione qui sotto (`judge_rare_fixed.py 1 1 40`) | 25 | 25 | 0 |

Esempio: `js1_1 two answers | DIFFERENZA tick 47: register js1_1.p: ours 0x1e, Verilator 0x1f`. Nessun Verilator dà 0x1e: l'errore l'ho messo io.

**Causa.** In `bench.compare` gli stati a caso si estraggono da un generatore solo, seguendo la lista `ref.state`. Il modello senza variabili pubbliche non ha `aside`, quindi da lì in poi riceve **altri stati e altri ingressi**. L'errore raro non
capita più e `left -= can - names(...)` lo prende per "questo modello dà i nostri valori". `shows` controlla che la variabile non dipenda da quella mancante, ma non che le due prove siano le stesse.

**Conseguenza.** Il piano (sezione 4) dice quando un altro modello vale come prova, e lì questo caso non c'è. "two answers" non è fra gli esiti che fanno fallire una corsa (`FAILED`): un errore vero e raro può essere già in quel gruppo.

**Correzione provata.** Un generatore per variabile, `random.Random(f"{seed} {k} {nome}")`: scusati da 5 a 0. Meglio ancora: scusare solo se l'altro modello, dallo stesso stato e con gli stessi ingressi del tick sbagliato, dà proprio il nostro
valore. Dopo la correzione vanno rifatti i circuiti "two answers" delle corse già fatte.

## 4. MEDIO: avviso falso sui cicli che scrivono un bit e lo rileggono

```
module v16(input [15:0] a,b, output logic [15:0] m, output logic hit);
  always_comb begin hit=0; for (int i=0;i<16;i++) begin m[i]=a[i]&b[i]; if (m[i]) hit=1; end end
endmodule
```
Esce `NOTE a vector or an array that a process writes in part and then reads as a whole ...: v16.m`. Non è vero: legge solo il bit che ha appena scritto. Lo stesso codice senza ciclo (`v1.sv`) non ha l'avviso, e il codice di prima
(`0861210a`) su `v16` nemmeno: è nato con l'ultima correzione. È la forma normale di una CAM, di una cache o di un arbitro (`c5/p02.sv`).

**Perché conta.** L'avviso copre tutto quello che dipende da `m`. Con `judge_rare3.py` 4 errori veri su 9 sono scusati grazie a questo avviso falso.

**Causa e correzione provata.** `select` guarda se il nodo dell'indice è di tipo `CONST`, ma in quel punto dell'albero il ciclo è ancora un ciclo e l'indice è `i`. Basta guardare il valore: `if self.g.value(low) is not None: self.pieces.add(...)`.
Con questo `v16` e `p02` non hanno più l'avviso. Non ho rifatto con questa modifica i casi noti che avevano fatto nascere la regola.

## 5. MEDIO: fermata falsa di un `generate` con `=`

`m1.sv`: `for (genvar g=0;g<4;g++) begin: b always @(posedge clk) p[g] = d[g] ^ 8'(g); end`, letto solo da un `assign`.
```
FERMATO: m1.p: written with = by more than one clocked process and read outside of them (the order is not defined)
```
Ogni processo scrive un elemento suo: non c'è nessun ordine da decidere. Lo stesso su righe separate (`m3.sv`) passa, e con `<=` passa. La forma non è nella sezione 3 del piano.
Anche due porte di scrittura fatte con un `generate` su un vettore impacchettato si fermano (`c8/r1.sv`), mentre scritte su due righe passano (`c8/r2.sv`); lì la corsa c'è davvero.

**Correzione.** Quando i processi scrivono bit diversi, l'ordine non serve: usare le posizioni già note in `runner.writes`. Oppure scrivere la forma nella sezione 3.

## 6. MEDIO: `no_inline_task` su una funzione che legge i segnali dell'interfaccia

`f5_noinline.sv`: `function automatic logic fire(); /*verilator no_inline_task*/ return val && rdy; endfunction`, usata con `wire f = x.fire();`.
```
DIFFERENZA tick 0: output w: ours 0x1, Verilator 0x0 / register f5_noinline.q: ours 0xa, Verilator 0x0 (156 in all)     (nessun NOTE)
```
Verilator, anche con `-O0`, non ricalcola `w` quando cambiano `val` e `rdy`. Il nostro valore è quello dello standard, quindi non è un valore sbagliato. Ma un cliente vede due numeri diversi e nessuno glielo dice (regola R5).
Senza il commento i due sono uguali. **Correzione:** un avviso, o una fermata, quando una funzione rimasta funzione legge variabili che non sono sue.

## 7. BASSO: cosa provano davvero gli errori messi apposta

Il piano, sezione 4, dice: "`mutants.py` passa da tutto il giudizio". In `compared` però c'è `if found and not spoil: found = go(translation(True, watch))`: con un errore messo apposta la seconda traduzione, quella che
decide "undefined", non si usa mai. La frase va corretta. Non ho trovato un errore vero scusato per quella strada.

---

## Cosa ho verificato / cosa NON ho verificato

**Verificato**, tutto eseguito, quasi sempre anche contro `-O0` (`FRONT_PLAIN=all`):
- Circa 140 circuiti scritti a mano: FIFO, arbitri, cache, AXI-Lite, CPU, FIFO a due clock, porte di clock, mux di clock per la prova del chip, JTAG, I2C, SPI, divisori, latch, struct, union, interfacce, funzioni, `generate`, memorie a due porte,
  primitive, tre stati, AES, SHA-256, GHASH, Keccak. Oltre ai rilievi qui sopra: 0 valori diversi. Si sono fermati un latch SR fatto di porte e un registro che si azzera da solo; altri 2 li rifiuta Verilator.
- Circa 1.850 circuiti a caso di 8 generatori miei:

| Generatore | Cosa scrive | Circuiti | Diversi |
| --- | --- | --- | --- |
| `gen_a` | `=` e `<=` mescolati, cicli, salti | 760 | 0 (con il rilievo 1 già fermato nella mia copia) |
| `gen_b` | SystemVerilog ricco | circa 370, interrotto da me | 0 |
| `gen_c` | processi nello stesso posto del testo | 30 | 0 |
| `gen_d` | `generate` con clock diversi | 70 + 120 | 3, poi 0 dopo la correzione |
| `gen_e` | porte di scrittura con `generate` | 80 | 0 |
| `gen_f` | `task` condivisi | 45 + 120 | 3, poi 0 dopo la correzione |
| `gen_g` | contatori a onda, catene di clock | 50 + 120 | 0 |
| `gen_h` | commenti di Verilator nel testo | 85 | 2, entrambi il rilievo 6 |

- Giudice: circa 125 circuiti con un errore raro messo apposta.
- Verilator con `-O3` e senza `--x-assign`/`--x-initial` (un cliente che non mette opzioni): una cinquantina dei circuiti a mano, nessuna differenza in più.
- Tempi: 19 circuiti grandi (AES, SHA-256 di 64 giri, CAM da 256, arbitro 32x32, rete di ordinamento da 64, tabella di 4.000 voci, somme e prodotti a 1.024 bit): il più lento 10,6 s di traduttore, con la macchina carica.
- Documenti: tornano i 4.039 casi noti, 136.900 / 99.812 / 37.088 di `gen_twice` e le righe dei file del traduttore (le prove sono 1.413 righe, non 1.412).

**NON verificato:** le corse su GitHub, l'elenco intero dei casi noti e i file di ChiBench dal 4.000 in poi, come chiesto; chip interi scritti da altri; le mie correzioni sull'elenco dei casi noti (sono prove della causa, non correzioni finite);
quanti dei "two answers" delle corse già fatte siano errori veri. `gen_g` ha dato alcuni "two answers", tutti con l'avviso sul primo istante o sull'ordine: non li ho guardati uno per uno.
