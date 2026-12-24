> **Settima lettura del giro 12 (24/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `db469845`. Ogni rilievo critico e alto è stato rifatto da chi scrive il codice, ed era vero. 1, 2, 3, 4, 5 e 6 corretti. 7: ora ogni funzione che cambia un segnale dentro un'espressione ferma, quindi il piano torna vero. 8: resta un avviso di troppo, scritto nella sezione 3 del piano. La correzione deve ancora passare da revisori nuovi (ottava lettura). I circuiti citati sono in `lab/rtl-fpga/traduttore-radice/casi/round12/pass7/reviewer_c/` (il nome della cartella è diventato l'inizio del nome del file), i generatori in `casi/round12/generators/`.

NON PULITO: 1 CRITICO, 5 ALTO, 0 MEDIO, 2 BASSO

Revisore C (specialista "cross-cutting" della skill `review`), settima lettura del giro 12. Codice `db469845` (parte nuova `30076969..HEAD`).
Tutto è stato eseguito in `/tmp/rev_g12p7_c`: circuiti in `findings/`, programmi in `tools/`, correzioni provate in `findings/correzioni_provate.diff` (fatte solo in una copia, `fixed/`).

| n. | voto | cosa | dove | nato con l'ultimo diff? | prova |
|---|---|---|---|---|---|
| 1 | CRITICO | una funzione che resta funzione legge una variabile che il processo scrive **dopo** e poi rilegge: valore diverso da tutti i Verilator e dallo standard, nessun NOTE | `netlist.py:245` (`behind`) | no: c'era già, chiuso a metà | `a1` `a5` `a6` `h7` |
| 2 | ALTO | il traduttore muore su `always_ff @(posedge clk iff ok(st, vld))`: una funzione qualsiasi in una condizione `iff` o in un fronte | `execute.py:253` + `netlist.py:325` | **sì** (prima: uguale) | `t1` `r6` `r8` `r1` |
| 3 | ALTO | il traduttore muore se un processo con `=` e `<=` sullo stesso registro chiama una funzione che resta funzione e ha un array suo | `netlist.py:760` + `817` | **sì** (prima: uguale) | `c1`, `case_995100013` |
| 4 | ALTO | funzione (o `n++`) che cambia un segnale dentro `'{...}`, e l'array viene riscritto prima di essere letto: il Verilator di un cliente perde il cambiamento. Due risposte, nessun NOTE | `execute.py:252` | no: dalla quinta lettura (prima ci si fermava) | `g8` `g17` `g18` |
| 5 | ALTO | il controllo nuovo "la funzione cambia un segnale usato nella stessa istruzione" non guarda dentro le funzioni che restano funzioni: valore diverso da tutti i Verilator, nessun NOTE | `execute.py:574` (`apart`) | la correzione della sesta lettura è a metà | `s1` |
| 6 | ALTO | il giudice perde un valore sbagliato già trovato: se il **secondo** modello di Verilator si ferma, tutto diventa "senza riferimento", che non conta come errore | `check.py:191` e il ciclo a `check.py:120` | in parte: prima un modello senza fine era "lento", cioè un errore; ora no | `m4` contro `m1` |
| 7 | BASSO | il piano dice che `'{f(a), f(b)}` con `f` che conta si ferma: passa, ed è giusto | PIANO, sezione 3, "Dalla sesta lettura" | sì | `g15` |
| 8 | BASSO | NOTE falso "a function that never gives its result" per una funzione che il risultato lo dà sempre, se è chiamata sotto un `if` | `netlist.py` (`garbage`) | no | `r3` |

Domanda della skill sul danno che non si annulla: nessuno. Il codice scrive solo in cartelle temporanee.

Le correzioni 1-5 sono state provate sui circuiti qui sotto, **non** sui casi noti.

## 1. CRITICO: la funzione legge prima, il processo scrive dopo

```verilog
module a1(input clk, input [7:0] a, output logic [7:0] y, output logic [7:0] z);
  logic [7:0] t;
  function automatic [7:0] f(input [7:0] x, input [1:0] n); if (n != 0) f = f(x, n - 2'd1) + 1; else f = t ^ x; endfunction
  always_comb begin y = f(8'h1, 2); t = a; z = t; end
endmodule
```
`FRONT_PLAIN=all python3 -I check.py findings/a1.sv a1 - clk=2` -> `DIFFERENZA tick 0: output y: ours 0x7e, Verilator 0x3 (152 in all)`, nessun NOTE.

`tools/versions.py` (due corse da 150 tick, solo uscite):

| circuito | riferimento | normale | `-O0` | `-O3` | `--public-flat-rw` | `-fno-dfg` |
|---|---|---|---|---|---|---|
| `a1` (ricorsiva, `always_comb`) | 157 | 300 | 300 | 300 | 157 | 300 |
| `a5` (funzione di un'interfaccia con `no_inline_task`) | 157 | 300 | 300 | 300 | 157 | 300 |

`a6` (`always @*`) e `h7` (tabella riempita dopo la lettura) sbagliano allo stesso modo con `check.py`.

- **Perché è giusto Verilator:** `y` legge `t` prima che il processo la scriva, quindi vale il `t` di prima. Una variabile scritta nel processo non lo fa ripartire (`always_comb` la toglie dalla lista; con `always @*` il processo sta girando, non aspettando). Il nostro dà il `t` nuovo.
- **Le due parti:** `behind` toglie quello che il processo legge da solo (`hidden - here`): qui `z = t` basta a far sparire la fermata. `written_first`, che dovrebbe riconoscere il caso, entra nella funzione e vede "prima letta", mentre Verilator non ci entra e vede "prima scritta".
- **Il piano** (sezione 3) dice che una funzione così ferma sempre: non è vero in questo caso.
- La stessa riga senza funzione (`a3`: `y = (t ^ 1) + 2; t = a;`) è uguale a Verilator: lì Verilator la lettura la vede e rifà il giro.
- **Correzione provata:** fermarsi anche quando la funzione legge `v`, nel testo del processo la prima cosa che si fa a `v` è scriverla, e `written_first` non la contiene. `a1`, `a5`, `a6`, `h7` si fermano; `a2`, `a4`, `h6` restano uguali.

## 2. ALTO: muore su una funzione in `iff`

```verilog
function automatic logic ok(input st_t s, input logic v); return s == RUN && v; endfunction
always_ff @(posedge clk iff ok(st, vld)) y <= a;
```
`python3 -I check.py findings/t1.sv t1 rst_n clk=2` -> `AttributeError: 'Runner' object has no attribute 'around'`; con `check.apart`: `('broken', "... expr:253 < bool:282 < sense:325")`.

| versione | `t1` | `r6` | `r8` (`@(posedge inv(clk))`) |
|---|---|---|---|
| oggi | muore | muore | muore |
| `30076969` | uguale | uguale | uguale |

- **Le due parti:** `self.around` nasce solo in `statement()`; `Netlist.sense` chiama `expr` senza passare da un'istruzione.
- È codice normale e il traduttore lo passava: è un passo indietro.
- **Correzione provata:** `self.around = None` in `Runner.__init__`, e in `sense` metterci la condizione. `r1`, `r6`, `r8`: 0 differenze.

## 3. ALTO: muore su un array dentro una funzione

```verilog
function automatic [7:0] f(input [7:0] x); /*verilator no_inline_task*/ logic [7:0] m[2]; m[0] = x; m[1] = ~x; f = m[x[0]]; endfunction
always_ff @(posedge clk) begin r = a; if (b) r <= ~a; y <= f(a); end
```
`check.py findings/c1.sv c1 - clk=2` -> `KeyError: <execute.Local object>` (`shape:458 < behind_wires:817 < find_early:760`). Con `30076969`: 0 differenze.

- **Le due parti:** `runner.reads` contiene anche le variabili delle funzioni (`Local`); il controllo nuovo di `find_early` le dà a `behind_wires`, che conosce solo quelle del circuito.
- **Correzione provata:** `for w in p.runner.reads if w in self.names`.

## 4. ALTO: il cambiamento perso dentro `'{...}`

```verilog
function automatic [7:0] pop(input [7:0] x); g = g + 1; pop = x; endfunction
always_ff @(posedge clk) begin g = a; m = '{pop(b), 8'd0}; if (b[0]) m = '{pop(a), 8'd1}; else m = '{pop(b), 8'd2}; y <= g; z <= m[0] ^ m[1]; end
```
`check.py findings/g17.sv g17 - clk=2` -> `DUE RISPOSTE SENZA AVVISO: tick 1: output y: ours 0x7f, Verilator 0x7e (298 in all)`.

| circuito | riferimento | `-O0` | pubblico | normale | `-O3` | `-fno-dfg` | `-fno-life` |
|---|---|---|---|---|---|---|---|
| `g17` | 0 | 0 | 0 | 298 | 298 | 298 | 0 |
| `g8` | 0 | 0 | 0 | 300 | 300 | 300 | non provato |
| `g18` (`m = '{n++, 3}; m = '{n++, 9};`) | 0 | 0 | 0 | 596 | 596 | 596 | non provato |

- **Causa:** `V3Life.cpp:152-162` cancella l'assegnamento coperto da uno dopo, anche se dentro ha una funzione che cambia qualcosa. Il nostro valore è quello dello standard, ma manca il NOTE.
- **Correzione provata:** un NOTE ogni volta che le istruzioni dentro `'{...}` scrivono una variabile del circuito: i tre circuiti diventano "due risposte" con NOTE. Prezzo: NOTE anche dove non serve (`g15`, `g10`).

## 5. ALTO: `apart` non entra nelle funzioni chiamate

```verilog
interface cfg; logic [7:0] k; function automatic logic [7:0] bump(input logic [7:0] x); /* verilator no_inline_task */ k = k + 1; return k ^ x; endfunction endinterface
always_comb begin c.k = a; m = '{c.k + c.bump(8'h1), c.bump(a) - c.k}; y = m[0]; z = m[1] ^ c.k; end
```
`check.py findings/s1.sv s1 - clk=2` -> `DIFFERENZA tick 0: output y: ours 0xfc, Verilator 0xfd (300 in all)`, nessun NOTE. Con `versions.py`: 300 differenze su riferimento, normale e `-O0`.

- È il rilievo 2 della sesta lettura (`h1`), chiuso solo per le funzioni messe in linea: `walk(n)` non segue `CCALL`. `behind` non aiuta, perché il processo scrive `c.k` anche da solo.
- **Perché ALTO e non CRITICO:** come allora, lo standard non dice quale lato del `+` viene prima.
- `s2` e `s3` (la stessa funzione fuori da `'{}`) hanno 0 differenze.
- **Correzione provata:** seguire le chiamate, sia nella funzione sia nel resto dell'istruzione. `s1` si ferma, `s2` e `s3` restano uguali, `h1` `h2` `h5` `h6` della sesta lettura si fermano ancora.

## 6. ALTO: il giudice perde la differenza che ha già trovato

`m1` e `m4` hanno lo stesso errore vero (quello del rilievo 1). `m4` ha in più un giro di logica lungo 6.000 passi, che il riferimento finisce e il modello `-O0` no (limite di Verilator: 10.000).
```
m1  DIFFERENZA tick 0: output y: ours 0x7e, Verilator 0x3 (152 in all)
m4  ('no reference', 'the model of Verilator stops the program', 13.1)
m3  (come m4 senza l'errore)  ('same', '0 differenze ...')
```
Comando: `python3 -I tools/apart.py CARTELLA_FRONT findings/m4.sv m4 clk=2`.

- **Le due parti:** quando il riferimento trova una differenza, `compared` prova altri modelli **nello stesso processo**. `except tree.NoReference` prende il rifiuto di Verilator, non il modello che chiude il programma. `once` vede solo un processo morto e scrive "no reference", senza sapere che il primo confronto era già finito.
- "no reference" non è in `FAILED`, non è fra gli errori di `exam.py` e `bad.sh` non lo stampa. All'esame un errore così non si vedrebbe.
- **`mutants.py`:** su `m5` (uguale a `m3`) 3 errori messi apposta danno `seen 0 | not seen 0 | nothing to see 0`: spariscono dal conto, perché la risposta non ha la barra.
- **Il diff nuovo lo allarga:** un modello che non finisce mai prima era `slow` (un errore), ora con `SIGVTALRM` è "no reference". Questa parte l'ho letta nel codice, non l'ho provata con un circuito.
- Lo stesso vale per `NoReference` alzata dentro `shared()` o da `outputs_only([], None)`, che nessuno prende (letto, non provato).
- **Quanto è raro:** servono insieme un nostro errore e un secondo modello che muore. Il circuito è costruito apposta.
- **Correzione (idea, non provata):** far girare ogni secondo modello in un processo suo, oppure scrivere nella pipe il risultato del primo confronto prima di provare gli altri; se poi il processo muore, l'esito è "different".

## 7 e 8. BASSO

- `g15`: `m = '{f(a), f(b)}` con `f` che conta ha 0 differenze anche con `-O0`. Verilator fa un'istruzione per elemento, quindi l'ordine c'è. Si ferma solo se il segnale è usato **nello stesso elemento** (`'{g + f(a), ...}`). Basta correggere l'esempio nel piano.
- `r3`: `always_latch if (en) y = f(a, 1) + c;` con `f` ricorsiva che dà sempre un risultato: NOTE su `__VlefCall_0__f`. È la variabile in cui Verilator mette il risultato, vuota solo quando `en` è 0 e nessuno la usa.

## Cosa ho verificato / cosa NON ho verificato

**Verificato**
- Letti per intero `execute.py`, `netlist.py`, `moment.py`, `schedule.py`, `tree.py`, `check.py`, `mutants.py`, `exam.py`, `known.py`, `sample.py`, `regress.py`; quasi tutto `bench.py`; la parte finale di `fuzz.py`; `corri.sh`, `corsa.txt`, `tot.py`, `pull.sh`, `bad.sh`, il workflow, CONSEGNA, LEGGIMI e il piano fino alla sezione 5.4.
- 86 circuiti scritti a mano (alcuni rifiutati da Verilator), quasi tutti anche contro `-O0`.
- Circuiti a caso con un generatore mio (`tools/gc7.py`: funzioni che restano funzioni, effetti dentro `'{}`, tabelle divise fra processi, `=` con `<=`): 60 sul codice di oggi (1 muore: rilievo 3) 900 sulla copia corretta: 147 uguali, 161 uguali in parte (l'array dentro la funzione non si confronta), 43 con due risposte e NOTE, 549 fermati, 0 diversi, 0 senza avviso, 0 guasti. La copia corretta è cambiata mentre giravano (correzioni 2 e 5): non sono tutti passati dalla stessa versione. Sei su dieci si fermano, quindi la prova è meno larga del numero.
- Numeri dei documenti: 4.505 casi noti, 64 generatori, 5.348 righe di cui 2.182 di prove e banco: giusti.
- Parti nuove che non sono riuscito a rompere: `strides`/`lanes` (tabelle divise per colonna, con `=`, `<=` e reset), `lowest`/`furthest` nella logica, due processi sulla stessa memoria in righe diverse, `drop`, `is_int` con `SHIFTL`.
- Tempi: vettore di 4.096 bit scritto uno per uno 5,3 s (prima 4,2); 256 processi sullo stesso vettore 7,4 s (prima 3,4); catena di 3.000 `always_comb` con un clock fatto dentro 5,8 s (prima 2,6). Più lento di prima, ma lontano dai minuti.

**NON verificato**
- I casi noti interi, le corse lunghe, ChiBench (mai aperto), i chip interi.
- Le correzioni provate non sono passate dai casi noti; quella del rilievo 6 non è scritta.
- `graph.py`, `test_graph.py`, `covered.py`, `cost.py` e gli altri generatori: non letti.
- La frase di CONSEGNA sui 4.304 casi "come prima tranne 2 e 2" e i totali delle corse.

## Rilievi nel formato della skill

{"severity":"CRITICAL","confidence":10,"path":"lab/rtl-fpga/traduttore-radice/front/netlist.py","line":245,"category":"cross-cutting","summary":"behind() drops a variable that a kept function reads as soon as the process also reads it itself, even when the process only writes it after the call: new value instead of the old one, against every Verilator and the standard, no NOTE","fix":"stop when the first direct access in the text is a write and written_first does not hold the variable","fingerprint":"netlist.py:245:cross-cutting","specialist":"cross-cutting"}
{"severity":"CRITICAL","confidence":10,"path":"lab/rtl-fpga/traduttore-radice/front/execute.py","line":253,"category":"cross-cutting","summary":"self.around is set only by statement(), but Netlist.sense evaluates expressions outside of a statement: any function in an iff or in an edge crashes the translator","fix":"initialise it in __init__ and set it in sense()","fingerprint":"execute.py:253:cross-cutting","specialist":"cross-cutting"}
{"severity":"CRITICAL","confidence":10,"path":"lab/rtl-fpga/traduttore-radice/front/netlist.py","line":760,"category":"cross-cutting","summary":"runner.reads also holds Local variables of functions; behind_wires looks them up in the circuit: KeyError","fix":"skip what is not in self.names","fingerprint":"netlist.py:760:cross-cutting","specialist":"cross-cutting"}
{"severity":"CRITICAL","confidence":10,"path":"lab/rtl-fpga/traduttore-radice/front/execute.py","line":252,"category":"cross-cutting","summary":"V3Life of Verilator deletes an overwritten array literal together with the side effect inside it: two answers without a NOTE","fix":"write a NOTE when the statements of an EXPRSTMT write a variable of the circuit","fingerprint":"execute.py:252:cross-cutting","specialist":"cross-cutting"}
{"severity":"CRITICAL","confidence":9,"path":"lab/rtl-fpga/traduttore-radice/front/execute.py","line":574,"category":"cross-cutting","summary":"apart() does not follow CCALL: a kept function that writes a signal used in the same expression gives a value different from every Verilator build, no NOTE","fix":"walk through the called functions","fingerprint":"execute.py:574:cross-cutting","specialist":"cross-cutting"}
{"severity":"CRITICAL","confidence":9,"path":"lab/rtl-fpga/traduttore-radice/front/check.py","line":191,"category":"cross-cutting","summary":"a second model that stops the process turns a difference already found into 'no reference', which no total counts as a failure; mutants.py loses those mistakes too","fix":"run the other models in a process of their own, or save the first result before trying them","fingerprint":"check.py:191:cross-cutting","specialist":"cross-cutting"}
{"severity":"INFORMATIONAL","confidence":9,"path":"docs/rtl-fpga/traduttore-radice/PIANO.md","line":138,"category":"cross-cutting","summary":"the example '{f(a), f(b)} is listed as stopped, but it is translated, and rightly","fix":"use '{g + f(a), ...} as the example","fingerprint":"PIANO.md:138:cross-cutting","specialist":"cross-cutting"}
{"severity":"INFORMATIONAL","confidence":7,"path":"lab/rtl-fpga/traduttore-radice/front/netlist.py","category":"cross-cutting","summary":"false NOTE 'a function that never gives its result' on __VlefCall_ variables of a kept function called under an if","fix":"leave out variables that are read only where they have been written","fingerprint":"netlist.py:garbage:cross-cutting","specialist":"cross-cutting"}
