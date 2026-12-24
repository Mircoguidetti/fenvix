> **Quinta lettura del giro 12 (24/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `8bc1ff7e`. Ogni rilievo alto è stato rifatto da chi scrive il codice, ed era vero. 1 corretto (lo stesso di A1 e B1); 2 corretto: ora si ferma anche nei processi con clock e quando la funzione scrive; 3, 4, 5, 6, 7 e 8 corretti. La correzione deve ancora passare da revisori nuovi (sesta lettura). I circuiti citati sono in `lab/rtl-fpga/traduttore-radice/casi/round12/pass5/reviewer_c/`, i generatori in `casi/round12/generators/`.

NON PULITO: 0 CRITICO, 2 ALTO, 4 MEDIO, 2 BASSO

Revisore C (specialista "cross-cutting" della skill `review`), quinta lettura del giro 12.
Tutto è stato eseguito in `/tmp/rev_g12p5_c`. I circuiti sono in `findings/`, le correzioni provate in `findings/correzioni_provate.diff`.
Dove scrivo "prima del diff" intendo il codice al commit `b4113c57`, provato con gli stessi circuiti.

| n. | voto | cosa | dove | nato con questo diff? | circuiti |
|---|---|---|---|---|---|
| 1 | ALTO | un ciclo che Verilator tiene come ciclo perde la NOTE: "DUE RISPOSTE SENZA AVVISO" | `execute.py:15,391,395` → `netlist.py:137` | sì, prima la NOTE c'era | b1 b2 b3 b5 m1 m4 |
| 2 | ALTO | funzione o task di un'interfaccia tenuta separata (`no_inline_task`): valore diverso senza NOTE | `netlist.py:183` chiamata solo da `:506` | no, la correzione è rimasta a metà | v1 v2 v5 |
| 3 | MEDIO | la stessa `behind()` ferma funzioni che leggono una tabella costante | `netlist.py:183-193,506` | sì, prima 0 differenze | h1 h3 |
| 4 | MEDIO | l'esame conta come "confrontato" un modulo "poco provato", se la NOTE è lunga | `sample.py:115`, `public.py:33` → `exam.py` | la causa c'era già; la NOTE nuova sul filo vecchio la fa scattare | n1 |
| 5 | MEDIO | `tot.py`, che CONSEGNA dice di usare per leggere la decima corsa, si rompe sul formato nuovo di `fuzz.py`; `bad.sh` non mostra "unwarned" | `casi/round11/tools/` | sì (`tot.py`) | registro di prova |
| 6 | MEDIO | falso stop: `generate for` con `=` dove ogni processo scrive solo i bit suoi | `netlist.py:711`, `together()` contro `check_order()` | no | z1 z7 z8 |
| 7 | BASSO | falso stop: struct passata a una funzione mentre la si riempie | `netlist.py:525`, `check_again()` | no | r1 |
| 8 | BASSO | `mutants.py` finisce sempre con "tutto bene" | `mutants.py:108`, `github/corri.sh:28` | non controllato | - |

Domanda della skill sul danno che non si annulla: nessuno. Il codice scrive solo in cartelle temporanee.

## 1. ALTO: cicli tenuti da Verilator, NOTE persa

Le due parti che non vanno d'accordo: `execute.py` **indovina** se Verilator srotola il ciclo (al massimo 65 giri e 2.000 istruzioni, condizioni costanti *per noi*). Verilator decide in un altro modo: vuole le costanti scritte subito prima del ciclo, ubbidisce a `unroll_disable` e conta 30.000 nodi.

```verilog
module b1(input clk, input [7:0] d, input [2:0] k, output logic [4:0] q, output logic [2:0] o);
  always_ff @(posedge clk) begin
    for (int i = 0, j = k; i < 5; i = i + 1) begin q[i] <= i == 0 ? d[0] : q[i-1]; o <= j[2:0]; j = j + 1; end
  end
endmodule
```
Comando: `source tools/env.sh; ck $R/findings/b1.sv b1 - clk=2` (cioè `FRONT_PLAIN=all python3 -I check.py FILE TOP - clk=2`).

| circuito | com'è fatto | uscita di oggi |
|---|---|---|
| b1 | secondo contatore che parte da un ingresso | DUE RISPOSTE SENZA AVVISO: q nostro 0x1, Verilator 0x1f (209) |
| b2 | `/* verilator unroll_disable */` | uguale, 209 |
| b3 | `i=0; s=a; while (i<5)` | uguale, 209 |
| b5 | 60 giri con espressioni grandi | 298 differenze |
| m1 | come b1, letto attraverso un filo | 209 differenze |
| m4 | contatore dentro un `while` con if/else | 296 differenze |
| b6 | ciclo semplice (controllo) | 0 differenze, senza NOTE: giusto |

- **Perché il valore giusto è il nostro:** con `<=` ogni giro deve leggere il `q` vecchio. Anche il Verilator di riferimento dà il nostro valore; quello del cliente (con `life-post`) no.
- **Prova che il ciclo resta:** `tools/loops_left.py` trova il nodo LOOP dopo `unroll` in b1, b2, b3, b5, m1, m4 e non in b6.
- **Prima del diff:** b1, b2, b3 e b5 davano "VERILATOR HA DUE RISPOSTE" con la NOTE. È un passo indietro.
- **A caso:** 90 circuiti del mio generatore `w_l` (seme 972000000): 80 uguali, 2 con NOTE, **8 senza avviso**. Con la correzione sotto, gli stessi 8 hanno la NOTE.
- Contraddice il PIANO (R5) e la causa 7 di CONSEGNA.

**Correzione provata:** non indovinare. Si guarda l'albero di Verilator dopo il passo `unroll`, fatto con le opzioni del cliente (`tree.loops_left`), e solo per i cicli che possono dare il problema. L'albero già usato non basta: con `--public-flat-rw` anche b6 tiene il LOOP. Risultato: NOTE in tutti e sei, nessuna in b6.

## 2. ALTO: funzione o task di interfaccia tenuta separata

`behind()` dice quali variabili tocca una funzione di nascosto, ma è chiamata solo in `find_latches`, cioè per la logica senza clock, e guarda solo le letture. Restano fuori i processi con il clock e le scritture.

```verilog
interface ifc; logic [7:0] cnt; function automatic [7:0] get(input [7:0] d); /* verilator no_inline_task */ return cnt + d; endfunction endinterface
module v1(input clk, input [7:0] d, output logic [7:0] y, output logic [7:0] c);
  ifc i();
  always_ff @(posedge clk) i.cnt <= i.cnt + d;
  always_ff @(posedge clk) y <= i.get(d);
  assign c = i.cnt;
endmodule
```
- **v1:** DUE RISPOSTE SENZA AVVISO, tick 1, y nostro 0x7d, Verilator 0xfa (255). Il riferimento è uguale a noi, il cliente no. `<=` vuole il `cnt` vecchio, quindi 0x7d è giusto.
- **v2:** la stessa cosa, 594 differenze.
- **v5** (`always_comb i.put(d)`, con il task che scrive `i.cnt`, e `assign c = i.cnt + 1`): DIFFERENZA tick 0, c nostro 0x7f, Verilator 0x2 (228), nessuna NOTE. Sono diversi tutti e sei i modelli di Verilator che ho provato (`tools/six.py`). Il valore giusto è d + 2, cioè il nostro.
- **Perché non CRITICO:** il nostro valore è quello dello standard. Il giudice poi segnala l'errore, non lo nasconde.
- **Limite:** il caso è raro. Con le variabili di un modulo Verilator rifiuta il circuito, quindi succede solo con le interfacce.

**Correzione provata:** `behind()` per ogni processo (in `run()`), letture e scritture, saltando le variabili che nessuno cambia. v1, v2 e v5 si fermano con un messaggio.

## 3. MEDIO: falso stop su una tabella costante

```verilog
module h3(input [2:0] a, output logic [7:0] o);
  localparam logic [7:0] T [0:7] = '{8'd3,8'd7,8'd1,8'd9,8'd200,8'd11,8'd5,8'd77};
  function automatic [7:0] f(input [2:0] x, input int n); if (n == 0) f = 8'd1; else f = f(x + 1, n - 1) + T[x]; endfunction
  assign o = f(a, 3);
endmodule
```
`FERMATO: line 4: a function kept apart with no_inline_task reads h3.T by itself: Verilator does not work out this logic again when it changes`

Una costante non cambia mai, e in h3 `no_inline_task` non c'è nemmeno: la funzione è solo ricorsiva. Prima del diff: 0 differenze. Non è nella sezione 3 del piano. La correzione del punto 2 sistema anche questo: h1 e h3 passano.

## 4. MEDIO: l'esame conta male i moduli "poco provati"

`check.py` scrive la percentuale dei bit mossi **dopo** le NOTE. `sample.py:115` e `public.py:33` tagliano il testo a 300 caratteri. `exam.py` cerca la percentuale nel testo tagliato e, se non la trova, conta il modulo come confrontato.

Comando: `python3 -I tools/exam_cut.py $F $R/findings/n1.sv`. Il testo è lungo 312 caratteri e dice 13% dei bit mossi.
- com'è oggi: `compared 1`
- con il testo intero: `compared 0`, `same, little tested 1`

L'esame si fa una volta sola, quindi conviene correggerlo prima. **Correzione (non provata):** scrivere la percentuale e "does not define" prima delle NOTE, oppure non tagliare.

## 5. MEDIO: gli strumenti per leggere la decima corsa

CONSEGNA (righe 50 e 67) dice di leggere la corsa con `tot.py`.
- **`tot.py`** cerca la parola `seeds` nell'ultima riga di `fuzz.py`. Il diff ha cambiato quella riga in `COUNT {...} | ... | SEME: N circuits in ...`. Con un registro di oggi muore: `TypeError: 'NoneType' object is not subscriptable`, riga 18. Con la riga vecchia funziona.
- **`bad.sh`** cerca `different|broken|slow|two answers|partial`: manca `unwarned`, che oggi conta come errore. Su un registro di prova con un caso "different" e uno "unwarned" esce solo il primo.

**Correzione (non provata):** aggiornare le due ricerche.

## 6. MEDIO: falso stop di `generate for` con `=`

```verilog
module z1(input clk, input [3:0] d, output [3:0] o);
  logic [3:0] v;
  for (genvar g = 0; g < 4; g++) begin : l always @(posedge clk) v[g] = d[g]; end
  assign o = ~v;
endmodule
```
`FERMATO: z1.v: written with = by more than one clocked process and read outside of them (the order is not defined)`

Ogni bit ha un solo processo che lo scrive e nessun processo rilegge `v`: qualunque ordine dà lo stesso valore. Lo stesso stop c'è con i byte enable (z7) e con il reset asincrono (z8). La sezione 3 del piano elenca solo i bit letti da altri sullo stesso fronte o riletti dal processo stesso.

- **Le due parti che non vanno d'accordo:** `check_order()` ha la regola nuova "gli altri scrivono bit loro, ogni ordine va bene", ma per i vettori non serve mai, perché `together()` ha già messo la variabile in `raced`.
- **Stessa causa, NOTE falsa:** z2, z4 e z5 (pezzi separati, 0 differenze) hanno "1 values that depend on the order". Una NOTE falsa può scusare una differenza vera.
- **Correzione (idea, non provata):** in `together()` trattare i bit che un processo non tocca come "restano com'erano", non come una lettura.

## 7. BASSO: struct passata a una funzione mentre la si riempie

`r1`: `always_comb begin t.data = a[3:0] + a[7:4]; t.parity = code(t); y = t; z = t.parity; end` dà `FERMATO: a latch that is read and then written again (__Vfunc_r1.code__w_0 ...)`, ma qui non c'è memoria. Il voto è basso perché le parole della sezione 3 si possono leggere in modo da comprenderlo. Con la correzione provata: 0 differenze, e q1 e q2 si fermano ancora come devono.

## 8. BASSO: `mutants.py` finisce sempre bene

`main` non restituisce niente, quindi il `|| esito=1` di `corri.sh` non scatta mai, neanche con errori non visti. Gli esiti "broken" e "slow" spariscono senza una riga. L'ho letto nel codice. Nella mia prova (14 circuiti: 50 errori visti, 6 uguali, 0 non visti) non è sparito niente.

## Cosa ho verificato / cosa NON ho verificato

**Verificato, eseguendo:** 119 circuiti scritti a mano, più questi a caso (codice di oggi, salvo dove è scritto):

| generatore | cosa prova | circuiti | esito |
|---|---|---|---|
| w_x | misto | 60 | 35 uguali, 23 stop, 1 con NOTE, 1 senza riferimento |
| w_x, tutti i modelli | misto | circa 150, fermato da me | 0 diversi, 1 con NOTE, 2 in cui è caduto Verilator |
| w_l | cicli tenuti | 90 | 80 uguali, 2 con NOTE, 8 senza avviso (punto 1) |
| w_l sul codice corretto | cicli tenuti | circa 112, fermato da me | solo uguali o con NOTE |
| w_n | nomi che si somigliano | circa 86, fermato da me | 0 diversi |
| w_i | sottomoduli separati (non in tutti i circuiti) | circa 55, fermato da me, più 130 | 0 diversi, 20 con NOTE; i 2 che ho rifatto senza `no_inline_module` danno lo stesso risultato |
| w_c | cicli nella logica senza clock | 250 | 211 uguali, 39 stop (i 7 che il registro mostra per intero li ho guardati: sono giusti) |

- In w_i un caso è uscito "broken": l'ho interrotto io. Rifatto da solo, è uguale.
- **Trovati giusti** (0 differenze, oppure NOTE o stop corretti): fronti opposti con reset, `iff`, liste e memorie; la NOTE nuova sul filo vecchio; latch persi negli array; vettori scritti a pezzi; uscite da cicli annidati; variabili locali delle funzioni separate; ordine dei processi.
- **Tempi:** 16 circuiti grandi, da 1 a 78 secondi. Il latch da 512 bit ne impiega circa 23 di sola traduzione, come prima del diff.
- `two_answers.txt` rifà gli stessi circuiti (96 su 96) e `known.tsv` ha 4.154 righe, come scritto.

**NON verificato:**
- Le correzioni provate le ho controllate solo sui miei circuiti. Non ho fatto girare con esse la lista nota, che era vietata: vanno riprovate lì e rilette da un revisore nuovo.
- Le correzioni dei punti 4, 5, 6 e 8 non le ho scritte.
- Non ho aperto i file di ChiBench dal posto 4.000 in poi e non ho fatto le corse lunghe.
- Non ho misurato quanto sono comuni questi casi nel codice vero.

## Righe JSON per la skill

```
{"severity": "CRITICAL", "confidence": 10, "path": "lab/rtl-fpga/traduttore-radice/front/netlist.py", "line": 137, "category": "cross-cutting", "summary": "NOTE missing for loops that Verilator keeps: execute.py guesses the unrolling with UNROLLED, V3Unroll decides otherwise (b1 b2 b3 b5 m1 m4)", "fix": "look at the tree after the pass unroll of the customer's model", "fingerprint": "lab/rtl-fpga/traduttore-radice/front/netlist.py:137:cross-cutting", "specialist": "cross-cutting"}
{"severity": "CRITICAL", "confidence": 10, "path": "lab/rtl-fpga/traduttore-radice/front/netlist.py", "line": 506, "category": "cross-cutting", "summary": "behind() is applied only to combinational processes and only to reads: kept functions of an interface give a different value without a NOTE (v1 v2 v5)", "fix": "call it for every process, reads and writes", "fingerprint": "lab/rtl-fpga/traduttore-radice/front/netlist.py:506:cross-cutting", "specialist": "cross-cutting"}
{"severity": "INFORMATIONAL", "confidence": 10, "path": "lab/rtl-fpga/traduttore-radice/front/netlist.py", "line": 183, "category": "cross-cutting", "summary": "false stop of recursive or kept functions that read a constant table (h1 h3)", "fix": "ignore the variables that nobody changes", "fingerprint": "lab/rtl-fpga/traduttore-radice/front/netlist.py:183:cross-cutting", "specialist": "cross-cutting"}
{"severity": "INFORMATIONAL", "confidence": 10, "path": "lab/rtl-fpga/traduttore-radice/front/sample.py", "line": 115, "category": "cross-cutting", "summary": "text[:300] cuts the percent of moved bits that exam.py looks for: little tested counted as compared (n1)", "fix": "write the percent before the NOTEs or do not cut", "fingerprint": "lab/rtl-fpga/traduttore-radice/front/sample.py:115:cross-cutting", "specialist": "cross-cutting"}
{"severity": "INFORMATIONAL", "confidence": 10, "path": "lab/rtl-fpga/traduttore-radice/casi/round11/tools/tot.py", "line": 18, "category": "cross-cutting", "summary": "dies on the new last line of fuzz.py; bad.sh does not list unwarned", "fix": "update the two searches", "fingerprint": "lab/rtl-fpga/traduttore-radice/casi/round11/tools/tot.py:18:cross-cutting", "specialist": "cross-cutting"}
{"severity": "INFORMATIONAL", "confidence": 9, "path": "lab/rtl-fpga/traduttore-radice/front/netlist.py", "line": 711, "category": "cross-cutting", "summary": "false stop of generate for with = on separate bits: together() marks as raced what check_order() would accept (z1 z7 z8)", "fix": "treat untouched bits as kept, not as a read", "fingerprint": "lab/rtl-fpga/traduttore-radice/front/netlist.py:711:cross-cutting", "specialist": "cross-cutting"}
{"severity": "INFORMATIONAL", "confidence": 8, "path": "lab/rtl-fpga/traduttore-radice/front/netlist.py", "line": 525, "category": "cross-cutting", "summary": "false stop of a struct passed to a function while it is filled (r1)", "fix": "skip block temporaries whose old value is never read", "fingerprint": "lab/rtl-fpga/traduttore-radice/front/netlist.py:525:cross-cutting", "specialist": "cross-cutting"}
{"severity": "INFORMATIONAL", "confidence": 8, "path": "lab/rtl-fpga/traduttore-radice/front/mutants.py", "line": 108, "category": "cross-cutting", "summary": "main returns None: corri.sh never sees a failure", "fix": "return the number of mistakes not seen", "fingerprint": "lab/rtl-fpga/traduttore-radice/front/mutants.py:108:cross-cutting", "specialist": "cross-cutting"}
```
