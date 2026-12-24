> **Quarta lettura del giro 12 (24/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `b4113c57`. Ogni rilievo critico e alto è stato rifatto da chi scrive il codice, ed era vero. C1, C2, A1, A2, A3 e M1 corretti; M2 resta una fermata, il messaggio parla di un latch che non c'è: è nella sezione 3 del piano. La correzione deve ancora passare da revisori nuovi (quinta lettura). I circuiti citati sono in `lab/rtl-fpga/traduttore-radice/casi/round12/pass4/reviewer_c/`, i generatori in `casi/round12/generators/` (`gen_a`...`gen_h` lì si chiamano `q_a`...`q_h`).

NON PULITO: 2 CRITICO, 3 ALTO, 2 MEDIO, 0 BASSO

# Giro 12, quarta lettura: lettore C, "cross-cutting" della skill `review` (commit `b4113c57`)

| N. | Voto | Che cosa | Circuito | Nato con l'ultimo diff? |
| --- | --- | --- | --- | --- |
| C1 | **CRITICO** | Array scritto dentro due blocchi (o `continue` + `break`): una scrittura vecchia torna dopo quella finale. Nessun NOTE. La correzione della terza lettura ne copre solo una parte | `J1`, `J2`, `y_deep_*` | No: c'era, ma il diff dice di averlo chiuso |
| C2 | **CRITICO** | Un processo legge un pezzo di un vettore (o struct) e **dopo** ne scrive un altro valore: noi usiamo il valore nuovo, tutti e sei i Verilator quello vecchio. Nessuna fermata, nessun NOTE | `T8`, `T4` | No, c'era già |
| A1 | **ALTO** | La stessa forma di C2 quando il Verilator di un cliente la semplifica: due risposte senza NOTE, e noi diversi dal Verilator di riferimento | `T7`, `S1`, `T5`, `T6` | No, c'era già |
| A2 | **ALTO** | Latch perso dal passo `dfg` in un **array**: il NOTE è sparito | `L1` | **Sì** |
| A3 | **ALTO** | Il giudice scusa come "due risposte" un valore sbagliato che tutti i Verilator smentiscono | `jr17`, `jr23`, `jr26`; `jr2`, `jr15`, `jr25` | **Per metà sì** (i primi tre prima erano "diverso") |
| M1 | MEDIO | Un latch di 1 bit con reset, che prende il riporto di un sommatore, ora si ferma | `b1`, `b3` | **Sì** |
| M2 | MEDIO | Una funzione con un array locale, `continue` e `return` si ferma, e il messaggio parla di un latch che non c'è | `v3` | No |

Circuiti in `/tmp/rev_g12p4_c/findings/`, attrezzi in `tools/`. La copia `repo/` non è cambiata; le correzioni provate sono in `fix_lab/` e in `findings/correzioni_provate.diff`.

Come rifare: `cd /tmp/rev_g12p4_c; . tools/env.sh; ck findings/NOME.sv NOME - clk=2`. Con `F=repo/lab/rtl-fpga/traduttore-radice/front python3 -I tools/four.py findings/NOME.sv NOME` si vede quali dei sei Verilator (riferimento del progetto, `-O0` pubblico, non pubblico, cliente, cliente `-O0`, cliente `-O3`) sono diversi da noi, solo sulle uscite.

## C1 (CRITICO) - una scrittura coperta torna fuori

```verilog
always_ff @(posedge clk)
  for (int i = 0; i < 3; i++) begin
    if (z[i]) t[1] <= 0;
    else begin
      t[0] <= a; t[1] <= b;
      if (x[i]) continue;
    end
    if (y[i]) begin t[0] <= c; break; end
  end
```
```
J2 | DIFFERENZA tick 1: register J2.t[0]: ours 0x9b, Verilator 0xbd (140 in all)     nessun NOTE
J1 | DIFFERENZA tick 16: register J1.t[0]: ours 0x18, Verilator 0x7e (61 in all)     nessun NOTE
```
Con `z=0, x=0, y=1` al primo giro l'ultima scrittura su `t[0]` è `c`: per lo standard fra due `<=` vince l'ultimo. Noi diamo `a`. `check.py` dice "diverso" dopo aver provato anche `-O0` e il modello non pubblico: nessuno dà il nostro valore. Stesso errore a `0861210a` e a `1502b58d`.

**Causa.** `execute.py:482`, `queued()`: riconosce una scrittura fatta prima della divisione solo se è **lo stesso oggetto** nei due elenchi. Ma `joined()` (riga 499) e `queued()` stessa la rifanno come oggetto nuovo. Quando la prima uscita ha la copia rifatta e la seconda ha l'originale, `queued()` non la riconosce, la lascia con la condizione larga e la rimette in fondo, sopra `c`. Le due funzioni sono state scritte insieme, ma una rompe quello su cui conta l'altra.

**Quanto spesso.** `tools/y_deep.py` (blocchi dentro blocchi, uscite da ognuno): **12 diversi su 120** sul codice in esame.

**Correzione provata.** Ogni `Write` porta con sé le scritture da cui viene (`roots`); `joined()` le unisce, `queued()` confronta quelle. Esito nella tabella in fondo. Il circuito non cresce (`w1`: 2.435 operazioni prima e dopo). Stringere invece sempre la condizione è giusto ma costa: `w1` passa a 27.717 operazioni.

## C2 (CRITICO) - un pezzo di vettore letto prima di essere riscritto

```verilog
logic [3:0] t;
always @* begin
  t[1:0] = a[1:0];
  if (s) begin t[3:2] = a[2:1]; q = t[2]; end
  else t[3:2] = {a[3], t[3]};        // t[2] prende il t[3] di prima
end
```
```
T8 | DIFFERENZA tick 6: output o: ours 0xd, Verilator 0x9 (79 in all)                nessun NOTE
four.py: riferimento 48, -O0 pubblico 48, non pubblico 85, cliente 85, cliente -O0 85, cliente -O3 85 differenze
```
Il processo parte una volta quando cambia un ingresso, quindi `t[2]` prende il `t[3]` lasciato dalla volta prima. Il cambio di `t[3]` fatto dal processo stesso non lo fa ripartire: mentre gira non sta aspettando. Così fanno tutti e sei i Verilator. Noi diamo a `t[2]` il `t[3]` nuovo. In `T4` l'errore è lo stesso, con un NOTE che parla d'altro.

È la causa numero 1 di `CONSEGNA.md` ("una variabile letta prima che ogni strada l'abbia scritta, e poi riscritta"), data per chiusa.

**Causa.** `netlist.py:526-530`, `check_again()`. Per un array il valore si guarda pezzo per pezzo, con la posizione. Per un vettore si passa `(v, None, x)` e la riga 530 (`if low is None or ...: leaves -= own`) toglie **tutte** le letture del vettore stesso, con il commento "it keeps its value". È vero solo se ogni bit resta al suo posto: qui il bit 3 va nel bit 2. `foreign()` non aiuta: guarda se i bit sono di altri, e questi sono suoi. `partly` nemmeno: le letture a pezzi costanti sono escluse (`pieces`). Ognuno dei tre pensa che ci pensi un altro.

**Correzione provata.** Passare anche i vettori a pezzi con la loro posizione, come gli array (così lavora `keeps()`). Tutti i circuiti `S*` e `T*` si fermano con il messaggio. Su 101 casi noti presi uno ogni 40, solo traduzione: esiti e operazioni uguali. Su 68 di `round12`: nessuna fermata nuova.

## A1 (ALTO) - la stessa forma, due risposte senza NOTE

```verilog
always_comb begin
  r.v = a[3]; m = 0; m[i] = a[0];
  r.prev = r.cur;          // r è una struct impacchettata
  r.cur  = a[1:0];
end
```
```
T7 DUE RISPOSTE SENZA AVVISO: output o: ours 0x5, Verilator 0x1 (116 in all)
four.py: riferimento 110, -O0 pubblico 110, cliente -O0 181 differenze; non pubblico, cliente e -O3: 0
```
Tre Verilator danno il valore di prima, tre quello nuovo. Il NOTE non c'è, e noi non seguiamo il riferimento del progetto. `T8` e `T7` differiscono solo perché in `T8` il passo `dfg` non semplifica. Stessa causa e stessa correzione di C2; lo conto a parte perché lo scrive un `always_comb` normale. Anche `S1`: `t[3]=a[0]; t[2]=t[4]; t[4]=a[2];`.

## A2 (ALTO) - il NOTE del latch perso è sparito per gli array

```verilog
logic [1:0] t [0:1];
always @* begin if (c) t[0] = a; t[1] = b; end
```
```
0861210a: L1 VERILATOR HA DUE RISPOSTE ... (324 in all; NOTE a latch in a vector or an array ...)
b4113c57: L1 DUE RISPOSTE SENZA AVVISO: output o: ours 0xb, Verilator 0x8 / register L1.t[0]: ours 0x3, Verilator 0x0 (324 in all)
```
La stessa cosa con un vettore (`L2`) ha ancora il NOTE.

**Causa.** `netlist.py:185`, `lost()` ora toglie `p.runner.reads`. Ma `Runner.array()` (`execute.py:298`) mette in `reads` ogni array **anche quando lo si scrive soltanto**. Quindi per gli array `lost()` è sempre vuoto. Il nome del campo dice una cosa, chi lo riempie ne fa un'altra.

**Correzione provata.** Per gli array togliere solo quelli che il testo del processo legge davvero (`written(p.node, "RD")`). Il NOTE torna.

## A3 (ALTO) - il giudice scusa un valore sbagliato

`jr17.sv` è il difetto C1 in un `always_comb`, dietro una condizione rara (`k + j == 17`), con accanto un registro `dead` che nessuno legge:
```
150 tick (il normale): VERILATOR HA DUE RISPOSTE: output o: ours 0x200, Verilator 0x201 (1 in all; NOTE a jump out of two blocks ...)
1.500 tick:            DIFFERENZA (4 in all): "different"        (tools/longer.py)
```
Su 30 circuiti uguali tranne la costante (`tools/mkj.py`), il giudice vede l'errore in 10 e in **6 lo scusa**: 2, 15, 17, 23, 25, 26. A `0861210a` ne scusava 3 (2, 15, 25). In tutti e sei il valore sbagliato è nostro. Le cause sono due.

**Causa 1, nata con questo diff** (17, 23, 26). `check.py:114` toglie un nome quando il secondo modello "non ha differenze" su quel nome. `bench.py:181`, `shows()`, ora accetta anche modelli con **meno registri**. Ma `bench.compare()` (`bench.py:385-436`) prende stati e ingressi dalla **stessa** sequenza di numeri a caso: un registro in meno sposta tutti i numeri dopo. Il secondo modello prova altri ingressi, la condizione rara non capita, e "non l'ho visto" diventa "dà il nostro valore". `tools/why_repo.py` lo mostra: per 17, 23 e 26 la differenza c'è con il riferimento e con `-O0`, e manca con il modello non pubblico. Capita con ogni registro che quel modello toglie.

**Causa 2, c'era già** (2, 15, 25). `check.py:127`: se le tre corse normali non vedono niente e la differenza esce solo nel confronto con il Verilator di un cliente, si scrive `again = []`, cioè "è quel modello che è diverso". Nessuno chiede al riferimento che cosa dà con gli stessi ingressi.

Contro la frase del piano, sezione 4: "Vale se quel modello si può mettere in tutti gli stati da cui la variabile dipende". Si può mettere, ma non ce lo si mette. Senza un NOTE sul punto l'esito è "senza avviso", che conta come errore: il rischio c'è quando sul punto c'è un NOTE che parla d'altro.

**Correzioni provate.** (1) Una sequenza per ogni tick per gli ingressi, e una per ogni tick e nome di registro per gli stati. (2) Prima di dire che è diverso il modello del cliente, rifare lo stesso confronto con il riferimento: se la differenza c'è anche lì, è nostra. Con la sola (1) ne restano scusati 2 su 16 visti (19 e 28); con tutte e due nessuno dei due. `L2` e `p1`, due risposte vere, restano "due risposte".

## M1 (MEDIO) - fermata nuova su un latch con reset

`b3.sv`: sommatore a riporto fatto con quattro moduli e `wire [4:0] c`, poi `always_latch if (!rst_n) q <= 0; else if (en) q <= c[4];`
```
0861210a: b3 | 0 differenze (6 registers, 50 operations, 100% of the bits moved)
b4113c57: b3 FERMATO: b3.c: a loop of logic that goes into another loop or closes a latch
```
**Causa.** `netlist.py:545`, `blended()`. Su 1 bit `graph.py` scrive `rst ? 0 : (en ? d : y)` come `and(!rst, mux(...))`, e `blended()` prende ogni `and`/`or` per "qualcosa aggiunto al valore vecchio". Con 4 bit (`b2`) la scelta resta una scelta e passa. Il piano (sezione 3) elenca solo il latch che **aggiunge** al suo valore vecchio, e questo non lo fa.
**Correzione provata.** Per `and`/`or`: proseguire nei lati che contengono il valore vecchio, e contare fra le cose che decidono solo gli altri. `b1` e `b3` passano; `k2`-`k5` (che aggiungono davvero) si fermano ancora.

## M2 (MEDIO) - funzione con array locale che si ferma

`v3.sv`: `t[0..3]` scritti tutti all'inizio, poi un ciclo con `continue` e `return t[j]`, chiamata sotto `if (en)`. Il risultato non dipende mai dal passato, ma esce: `FERMATO: line 9: a latch that is read and then written again in the same process (__Vfunc_v3.pick__Vfuncout_0 ...)`. Si fermava anche a `1502b58d`. Le forme vicine `v6` e `v7` passano, ma con 5 e 7 registri che non servono e un NOTE falso ("a value that a function leaves from the time before").
**Causa.** Dopo più uscite la strada unita è un `or`, e `surely()` (`execute.py`) cerca solo dentro gli `and`: la prima scrittura non risulta più sicura. Correzione non provata.

## Cosa ho verificato / cosa NON ho verificato

**Verificato.** Letto tutto il diff `0861210a..HEAD` di `front/`; letti per intero `execute.py`, `moment.py`, `schedule.py`, `check.py`, quasi tutti `graph.py`, `bench.py` e `netlist.py`; `PIANO.md` e i rapporti 28 e 30. Circa 45 circuiti scritti a mano e 30 varianti di `jr`, più quelli a caso:

| Generatore (semi) | Codice | Circuiti | Uguali | Fermati | Due risposte con NOTE | Senza avviso | Diversi |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `y_nest` (950000000) | in esame | 150 | 150 | 0 | 0 | 0 | 0 |
| `y_deep` (953000000) | in esame | 120 | 108 | 0 | 0 | 0 | **12** (C1) |
| `y_deep` (stessi semi) | con le correzioni | circa 150, fermato da me | tutti | 0 | 0 | 0 | 0 |
| `z_dfg` (951001000) | senza la correzione di C2 | circa 350, fermato da me | | | 15 | **2** (A1) | **1** (C2) |
| `z_dfg` (951002000) | con le correzioni | 400 | 269 | 123 | 7 | 0 | 0 |
| `z_arr` (954000000 e 954001000) | con le correzioni | 235 | 180 | 55 | 0 | 0 | 0 |

`z_dfg` 951002000: un altro circuito fa morire Verilator. I 123 fermati sono tanti perché il generatore scrive apposta processi che rileggono sé stessi. `y_mem` (memorie con `task`): meno di 50 circuiti, nessuna differenza, non finito.

- `y_nest`, `y_deep`, `y_mem`, `z_dfg`, `z_arr` sono nuovi (`tools/`). Tutti con `FRONT_PLAIN=all`.
- Provate e giuste: `life-post` nei cicli con lettura in funzioni, condizioni, `while`, fili (`p1`, `p2`, `q1`-`q3`); liste di segnali con funzioni di pacchetto (`f1`, `f2`, nessun NOTE falso); variabili locali scritte a metà (`u1`-`u4`); 128 uscite da un ciclo con array in 0,2 s (`w1`).
- Prima domanda della skill (danni che non si annullano): nessuno, il codice scrive solo in cartelle temporanee.

**NON verificato.** I casi noti interi e le corse lunghe; ChiBench (mai aperto); chip interi; `mutants.py` con il giudice corretto; quante fermate in più costa la correzione di C2 su codice vero. Le correzioni sono prove mie: devono rifare il giro.

## Righe JSON per la skill

```json
{"severity":"CRITICAL","confidence":10,"path":"lab/rtl-fpga/traduttore-radice/front/execute.py","line":482,"category":"cross-cutting","summary":"queued() recognises a write shared by two paths by object identity, but joined() and queued() itself rewrite those writes as new objects: with two nested exits the original comes back, with its broad condition, after the final write. Wrong value in silence.","evidence":"findings/J1.sv 61, J2.sv 140 differences; tools/y_deep.py 12 of 120","fix":"Carry the set of original writes (roots) in Write and compare those. Tried.","fingerprint":"lab/rtl-fpga/traduttore-radice/front/execute.py:482:cross-cutting","specialist":"cross-cutting"}
{"severity":"CRITICAL","confidence":10,"path":"lab/rtl-fpga/traduttore-radice/front/netlist.py","line":530,"category":"cross-cutting","summary":"check_again() drops every read of a plain vector from itself without looking at the position, so a piece read before another piece is written again is taken with its new value. All six Verilator models disagree with us, no NOTE; with a struct in always_comb it is two answers without a NOTE.","evidence":"findings/T8.sv, T4.sv, T7.sv, S1.sv","fix":"Give vectors to the check piece by piece with their position, as arrays are. Tried.","fingerprint":"lab/rtl-fpga/traduttore-radice/front/netlist.py:530:cross-cutting","specialist":"cross-cutting"}
{"severity":"CRITICAL","confidence":10,"path":"lab/rtl-fpga/traduttore-radice/front/netlist.py","line":185,"category":"cross-cutting","summary":"lost() now subtracts runner.reads, but Runner.array() adds every array to reads also when it is only written: the NOTE on latches lost by dfg never comes out for arrays.","evidence":"findings/L1.sv: two answers with NOTE at 0861210a, unwarned now","fix":"For arrays use the variables that the text really reads. Tried.","fingerprint":"lab/rtl-fpga/traduttore-radice/front/netlist.py:185:cross-cutting","specialist":"cross-cutting"}
{"severity":"CRITICAL","confidence":10,"path":"lab/rtl-fpga/traduttore-radice/front/bench.py","line":181,"category":"cross-cutting","summary":"shows() accepts models with fewer registers, but compare() draws inputs and states from one random sequence, so such a model is tested on other values: a rare wrong value is not met again and is excused as two answers.","evidence":"tools/mkj.py: 6 of 10 wrong circuits excused (3 at 0861210a); three of them from this cause, three from check.py:127, which never asks the reference model when only the customer model has shown the difference; findings/jr17.sv is different with 1500 ticks","fix":"One sequence per tick for the inputs and one per tick and register name for the states; in check.py repeat the outputs-only comparison with the reference before blaming the other model. Both tried.","fingerprint":"lab/rtl-fpga/traduttore-radice/front/bench.py:181:cross-cutting","specialist":"cross-cutting"}
{"severity":"INFORMATIONAL","confidence":10,"path":"lab/rtl-fpga/traduttore-radice/front/netlist.py","line":545,"category":"cross-cutting","summary":"blended() takes the and/or that graph.py makes out of a 1 bit choice for something added to the old value: a 1 bit latch with a reset fed by a ripple carry now stops.","evidence":"findings/b1.sv, b3.sv: 0 differences at 0861210a, stopped now","fix":"For and/or go on into the sides with the old value and count only the others. Tried.","fingerprint":"lab/rtl-fpga/traduttore-radice/front/netlist.py:545:cross-cutting","specialist":"cross-cutting"}
{"severity":"INFORMATIONAL","confidence":9,"path":"lab/rtl-fpga/traduttore-radice/front/execute.py","line":144,"category":"cross-cutting","summary":"surely() does not see through the `or` of joined exits: a function with a fully written local array, continue and return is stopped as a latch.","evidence":"findings/v3.sv","fix":"Not tried.","fingerprint":"lab/rtl-fpga/traduttore-radice/front/execute.py:144:cross-cutting","specialist":"cross-cutting"}
```
