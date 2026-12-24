> **Sesta lettura del giro 12 (24/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `30076969`. Ogni rilievo alto è stato rifatto da chi scrive il codice, ed era vero. 1, 2, 3, 4 (tranne la funzione che scrive una variabile usata nella stessa istruzione: si ferma), 5, 6 e 7 corretti. La correzione deve ancora passare da revisori nuovi (settima lettura). I circuiti citati sono in `lab/rtl-fpga/traduttore-radice/casi/round12/pass6/reviewer_c/`, i generatori in `casi/round12/generators/`.

NON PULITO: 0 CRITICO, 3 ALTO, 3 MEDIO, 1 BASSO

Revisore C (specialista "cross-cutting" della skill `review`), sesta lettura del giro 12. Codice `30076969`, base `4e21426c`, parte nuova `8bc1ff7e..HEAD`.
Tutto è stato eseguito in `/tmp/rev_g12p6_c`: circuiti in `findings/`, programmi in `tools/`, correzioni provate in `findings/correzioni_provate.diff` (fatte solo in una copia, `patched/`).

| n. | voto | cosa | dove | nato con l'ultimo diff? | prova |
|---|---|---|---|---|---|
| 1 | ALTO | `mutants.py` non conta più gli errori che il giudice NON vede: dice sempre "0 non visti", anche con un giudice cieco | `check.py:114` + `mutants.py:96-97` | no, dal commit `60e0f115` (seconda lettura) | `tools/mutstub.py`; corse 8 e 9 |
| 2 | ALTO | una funzione che cambia un segnale, chiamata dentro `'{...}`: valore diverso da tutti e cinque i modelli di Verilator provati (compilati con g++), senza NOTE | `execute.py:251` | **sì** (prima si fermava) | `h1` `h2` `h6` |
| 3 | ALTO (al limite) | tempo che cresce con il quadrato dei processi: 32.000 `always` = 285 s solo in `drop()` | `netlist.py:110` | no | `tools/big.py`, `bigC.log` |
| 4 | MEDIO | falso stop: la stessa correzione di `'{f(a), f(b)}` si ferma se la funzione ha dentro un `if` con più istruzioni, un `if` in un ciclo o un `return` (`n6`, `n7`, più semplici, passano) | `execute.py:252` | sì (corretto a metà) | `n4` `n8` `n9` |
| 5 | MEDIO | falso stop di un crossbar normale: `req[g] = '0; req[g][dest[g]] = valid[g];` in un `generate` | `execute.py:531` | no (corretto solo per i processi con clock) | `r1` `r2` |
| 6 | MEDIO | il codice dice che il limite di `--public-flat-rw` è scritto nella sezione 3 del piano: non c'è in nessun documento | `tree.py:41`, PIANO | **sì** | `pf` |
| 7 | BASSO | la soglia del 95% di `mutants.py` è applicata a ogni parte da 10 circuiti: parti rosse senza motivo (dopo la correzione di 1) | `mutants.py:106` | sì | conto |

Domanda della skill sul danno che non si annulla: nessuno. Il codice scrive solo in cartelle temporanee.

## 1. ALTO: la prova del giudice non può più fallire

Le due parti, ognuna giusta da sola:
- `check.py:114`: se il giudice non vede l'errore messo apposta, risponde `"same", "add for sub: 500|"`, cioè niente dopo la barra;
- `mutants.py:96-97`: `kind, _, text = ....partition("|")`, poi `if not text: continue   # not translated`. Il testo dopo la barra è vuoto, quindi l'errore **non visto** viene saltato come "non tradotto".

Fino a `1502b58d` dopo la barra c'era `[]`, e il conto era giusto.

Comando: `python3 -I tools/mutstub.py CARTELLA_FRONT` (il giudice è sostituito da uno che non vede mai niente, 8 errori):
```
oggi       COUNT all | seen 0 | rare 0 | not seen 0 | nothing to see 0      exit code 0
corretto   COUNT all | seen 0 | rare 0 | not seen 8 | nothing to see 0      exit code 1
1502b58d   COUNT all | seen 0 | rare 0 | not seen 8 | nothing to see 0
```
Con il giudice vero, 12 circuiti e 48 errori (`mutants.py 12 981500000 0/1 1`, `FRONT_PLAIN=0`): oggi `seen 42 | rare 0 | not seen 0 | nothing to see 0`; corretto `seen 42 | rare 1 | not seen 0 | nothing to see 5`. I 6 non visti spariscono.

Si vede anche nei registri del progetto (`casi/round12/github_runs/totals.txt`): sesta corsa 680/6/11/79, settima 295/1/5/27, **ottava 674/0/0/0, nona 206/0/0/0**. Prima circa il 10% finiva sempre in "nothing to see".

- **Perché conta:** è la sola prova che il giudice vede gli errori (PIANO 5.1, "almeno 95%"). Da due corse dà 100% per costruzione, e la decima, fatta su `8bc1ff7e`, ha lo stesso difetto. Il codice di uscita aggiunto dalla quinta lettura non può diventare 1 per errori non visti, solo per quelli "scusati".
- **Correzione provata:** `kind, bar, text = ...partition("|")` e `if not bar: continue`. I numeri delle corse 8, 9 e 10 su questa riga non si possono usare: vanno rifatti.

## 2. ALTO: funzione con effetti dentro `'{...}`

La correzione del rilievo 3 della quinta lettura (`EXPRSTMT`) esegue le istruzioni della funzione da sinistra a destra. Verilator scrive `g + ([&](){ g = ...; }())`: in C++ l'ordine fra i due lati del `+` non è fissato.

```verilog
module h1(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y, output logic [7:0] z);
  logic [7:0] m[2]; logic [7:0] g;
  function automatic [7:0] f(input [7:0] x); g = g + 1; f = x ^ 8'h55; endfunction
  always_comb begin g = a; m = '{g + f(a), {g[3:0], 4'd0} ^ f(b) ^ g}; y = m[0]; z = m[1] ^ g; end
endmodule
```
`FRONT_PLAIN=all python3 -I check.py findings/h1.sv h1 - clk=2` -> `DIFFERENZA tick 0: output y: ours 0xa5, Verilator 0xa6 ... (600 in all)`, **nessuna NOTE**.

| circuito | normale | `-O0` | `-O3` | `--public-flat-rw` | riferimento | prima del diff (`8bc1ff7e`) |
|---|---|---|---|---|---|---|
| `h1` | 600 | 600 | 600 | 600 | 600 | FERMATO: EXPRSTMT |
| `h2` (`m <= '{g + f(a), g - f(g)}`) | 553 | 553 | 553 | 553 | 553 | FERMATO: EXPRSTMT |
| `h6` (generatore a caso: `'{nxt(), s ^ nxt()}`) | 133 | 133 | 133 | 133 | 133 | FERMATO: EXPRSTMT |

(differenze con `tools/pub.py`; `h7`, le stesse formule fuori da `'{}`, ha 0 differenze.)

- **Le due risposte:** lo stesso C++ di `h1` compilato con clang++ dà il nostro valore (a=03: y=59), con g++ l'altro (y=5a). `tools/h1_main.cpp`.
- **Perché ALTO e non CRITICO:** lo standard non dice quale lato si calcola prima, quindi il nostro valore è ammesso. Ma è un valore diverso da quello che ha il cliente, senza NOTE, ed è un passo indietro: prima ci si fermava.
- **Controllo:** `n1`, `h3`, `h5`, `i1`, `i3` (funzioni con effetti in ordine non ambiguo, struct, indici, `i++`) hanno 0 differenze.
- **Correzione (idea, non provata):** fermarsi, o scrivere una NOTE, quando le istruzioni dell'`EXPRSTMT` scrivono una variabile che non è della funzione e che il resto dell'espressione legge.

## 3. ALTO (al limite): `drop()` cresce con il quadrato

`netlist.py:110`: per ogni variabile scorre **tutti** i processi con clock rimasti: `[p for p in left if v in what[id(p)]]`. Un `always` per registro è uno stile comune e del tutto legale.

`python3 tools/big.py N a` scrive N registri, ognuno con il suo `always` e il suo `assign`; `tools/steps.py` misura i passi (macchina condivisa con altri lettori, quindi tempi da leggere come ordine di grandezza):

| processi | Verilator | `drop()` (due volte) | traduttore in tutto (`clocks_of` + `translate`) | con la correzione |
|---|---|---|---|---|
| 4.000 | 8 s | 2,8 + 3,2 s | 10 s | `drop()` 0,1 + 0,1 s |
| 16.000 | 32 s | 31 + 38 s | 95 s | `drop()` 0,4 + 0,9 s, in tutto 41 s |
| 32.000 | 71 s | 152 + 133 s | 380 s | non provato |

Il banco traduce più volte (seconda traduzione, modo generale), quindi lì costa di più. A 16.000 processi Verilator e traduttore da soli fanno 127 s, il doppio dei 60 s che il banco dà al primo tentativo. Il piano dichiara di non aver misurato i chip da centinaia di migliaia di registri; qui ne bastano 32.000. È al limite perché serve un circuito grande: chi ha pochi `always` grandi non lo vede (64 PicoRV32: 13 s nel piano).

**Correzione provata:** un indice `{variabile: processi che la scrivono}` fatto una volta, 4 righe. Non ho rifatto i casi noti con la correzione.

## 4. MEDIO: `'{f(a), f(b)}` si ferma ancora

```verilog
module n8(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y);
  logic [7:0] m[2];
  function automatic [7:0] f(input [7:0] x); logic [7:0] t; t = x; if (x[0]) begin t = t + 1; f = t ^ 3; end else begin f = t; end endfunction
  assign m = '{f(a), f(b)};
  assign y = m[0] ^ m[1];
endmodule
```
`FERMATO: line 4: a jump inside an expression`. Non c'è nessun salto: `block()` dà uno stato **nuovo** dopo ogni `if`, e `execute.py:252` pretende lo stesso oggetto (`is not st`). Uguale con un `for` con dentro un `if` (`n4`) e con `if (x[0]) return ...;` (`n9`). La sezione 3 del piano non lo dice.

**Correzione provata:** fermarsi solo se il risultato è `None`, altrimenti copiarlo in `st`. `n4`, `n8`, `n9`: 0 differenze.

## 5. MEDIO: crossbar e decodificatori, "driven by N processes"

```verilog
module r1 #(parameter N=4)(input [N-1:0] valid, input [N-1:0][1:0] dest, output logic [N-1:0][N-1:0] req, output logic [N-1:0] any);
  for (genvar g=0; g<N; g++) begin : m
    always_comb begin req[g] = '0; req[g][dest[g]] = valid[g]; end
  end
  always_comb begin any = '0; for (int i=0;i<N;i++) any |= req[i]; end
endmodule
```
`FERMATO: r1.req: bits 0 to 3 are driven by 4 processes`. Falso: ogni processo scrive solo la sua riga e non legge quelle degli altri. Verilator `-Wall` non dice niente. La stessa forma passa con il clock (`r5`), con un array non impacchettato (`r3`) e con un modulo per riga (`r4`).

- **Causa:** la correzione della quinta lettura stringe i limiti (`lowest`, `furthest`) solo nei processi con clock; per la logica resta `(0, s.width)`. Il motivo scritto nel codice ("for Verilator the others are its own too") vale solo se il processo **legge** i bit degli altri, e quel caso ora ha la sua fermata (`foreign(p, True)`).
- La nota in testa a `gstack/34` dice che il resto di M1 "è nella sezione 3 del piano": questa forma non c'è.
- **Correzione provata in parte:** gli stessi limiti anche per la logica. `r1` e `r2`: 0 differenze; `jj3` si ferma con il messaggio giusto. Difetto rimasto: `r2` esce con un latch che non serve (due registri `~was` in più), quindi la correzione va rifinita.

## 6. MEDIO: il limite di `--public-flat-rw` non è scritto

`tree.py:41` dice: "With --public-flat-rw no loop is unrolled [...] and `life-post` is wrong on all of them: section 3 of the plan says it once for all". Nel piano, in CONSEGNA e in LEGGIMI `--public-flat-rw` non compare mai (`grep`).

```verilog
module pf(input clk, input d, output logic [4:0] q);
  always_ff @(posedge clk) for (int i = 0; i < 5; i++) q[i] <= i == 0 ? d : q[i-1];
endmodule
```
`python3 -I tools/pub.py CARTELLA_FRONT findings/pf.sv pf`: 0 differenze con riferimento, normale, `-O0`, `-O3`; con `--public-flat-rw`: **213 differenze** (tick 4: nostro 0x1, Verilator 0x1f), `notes: []`.

Il valore giusto è il nostro (con `<=` si legge il `q` vecchio). Però la R5 del piano dice "noi diamo di regola i valori del Verilator con le variabili pubbliche": chi usa quell'opzione e si fida trova un registro a scorrimento diverso senza avviso. Il riferimento del progetto è giusto solo perché aggiunge `-fno-life-post`, e il piano non lo dice. L'ho messo MEDIO perché una NOTE su ogni registro a scorrimento sarebbe rumore: basta la riga nel piano.

**Correzione:** scrivere davvero la frase nella sezione 3 e completare R5 con `-fno-life-post`.

## 7. BASSO: soglia per parte

`corsa.txt` ha `mutants 400` su 40 parti: 10 circuiti, 40 errori, circa 36 utili per parte. `mutants.py:106` dà 1 già con 2 non visti (2 x 20 = 40 > 36). Con la frequenza della sesta corsa (11 su 697, cioè 98,4% visti: criterio passato) ogni parte ha l'11% di probabilità di diventare rossa: circa 4 parti su 40 a ogni corsa. Oggi non si vede solo per il difetto 1. **Correzione:** il conto del 95% sul totale, in `tot.py`.

## Cosa ho verificato / cosa NON ho verificato

**Verificato**
- Letto tutto il diff nuovo e per intero `execute.py`, `netlist.py`, `graph.py`, `moment.py`, `schedule.py`, `tree.py`, `check.py`, `known.py`, `exam.py`, `sample.py`, `mutants.py`, `fuzz.py`; `bench.py` tranne la fine; `corri.sh`, `corsa.txt`, `tot.py`, `bad.sh`; CONSEGNA e la parte del piano fino alla sezione 5.5.
- 93 circuiti scritti a mano (2 rifiutati da Verilator), quasi tutti anche contro `-O0`; 11 di questi, più 2 a caso, anche contro `--public-flat-rw` e `-O3`. I file `findings/z98...sv` sono i 2 a caso.
- Circuiti a caso con due generatori miei: `gz` 40 + 346 (277 uguali, 98 fermati, 11 con due risposte e NOTE), `gy2` 214 (177 uguali, 16 fermati, 21 con due risposte e NOTE). Nessuno diverso, nessuno senza avviso. Ho guardato a mano 2 dei "due risposte": la corsa fra processi c'è davvero.
- Le parti nuove che ho provato a rompere senza riuscirci: `left_alone` (vettori divisi fra processi con `=`), limiti `lowest`/`furthest` nei processi con clock, `inside` in `check_again`, avviso sui cicli (moduli ripetuti, task, `while`, `repeat`, `do`), `foreign`.
- Documenti: i numeri di righe del piano (5.228 in tutto) e i 4.304 casi noti sono giusti; i generatori dei revisori sono 55.

**NON verificato**
- I casi noti interi, le corse lunghe, ChiBench (mai aperto), i chip interi.
- Le correzioni provate non sono passate dai casi noti; quella del rilievo 2 non è scritta.
- Il tempo con la correzione a 32.000 processi; i tempi in genere sono presi con altri due lettori sulla stessa macchina.
- I totali storici delle corse scritti in PIANO e CONSEGNA: ho confrontato solo le righe `mutants`.

## Rilievi nel formato della skill

{"severity":"CRITICAL","confidence":10,"path":"lab/rtl-fpga/traduttore-radice/front/mutants.py","line":97,"category":"cross-cutting","summary":"check.compared returns 'mistake|' with nothing after the bar for a mistake it has not seen, and mutants.py skips an empty text as 'not translated': unseen mistakes are never counted, the 95% criterion cannot fail","fix":"test the presence of the bar, not the text after it","fingerprint":"mutants.py:97:cross-cutting","specialist":"cross-cutting"}
{"severity":"CRITICAL","confidence":9,"path":"lab/rtl-fpga/traduttore-radice/front/execute.py","line":251,"category":"cross-cutting","summary":"EXPRSTMT inside an array literal is run left to right, while the C++ of Verilator leaves the order to the compiler: different value from every Verilator model built with g++, without a NOTE","fix":"stop or write a NOTE when the statements write a variable that the rest of the expression reads","fingerprint":"execute.py:251:cross-cutting","specialist":"cross-cutting"}
{"severity":"CRITICAL","confidence":9,"path":"lab/rtl-fpga/traduttore-radice/front/netlist.py","line":110,"category":"cross-cutting","summary":"drop() scans every clocked process for every variable: 285 s for 32,000 always blocks","fix":"index of the writers of each variable","fingerprint":"netlist.py:110:cross-cutting","specialist":"cross-cutting"}
{"severity":"INFORMATIONAL","confidence":10,"path":"lab/rtl-fpga/traduttore-radice/front/execute.py","line":252,"category":"cross-cutting","summary":"false stop 'a jump inside an expression' for a function with an if inside an array literal","fix":"stop only on None, otherwise copy the new state","fingerprint":"execute.py:252:cross-cutting","specialist":"cross-cutting"}
{"severity":"INFORMATIONAL","confidence":10,"path":"lab/rtl-fpga/traduttore-radice/front/execute.py","line":531,"category":"cross-cutting","summary":"false stop 'driven by N processes' for combinational rows of a packed matrix written at a moving position","fix":"use lowest/furthest for logic too, now that foreign(p, True) stops the dangerous case","fingerprint":"execute.py:531:cross-cutting","specialist":"cross-cutting"}
{"severity":"INFORMATIONAL","confidence":10,"path":"lab/rtl-fpga/traduttore-radice/front/tree.py","line":41,"category":"cross-cutting","summary":"the docstring cites a statement about --public-flat-rw in section 3 of the plan that does not exist","fix":"write it in the plan","fingerprint":"tree.py:41:cross-cutting","specialist":"cross-cutting"}
{"severity":"INFORMATIONAL","confidence":8,"path":"lab/rtl-fpga/traduttore-radice/front/mutants.py","line":106,"category":"cross-cutting","summary":"the 95% threshold is applied to each part of 10 circuits: about 4 red parts out of 40 with a criterion that is met","fix":"apply it to the totals","fingerprint":"mutants.py:106:cross-cutting","specialist":"cross-cutting"}
