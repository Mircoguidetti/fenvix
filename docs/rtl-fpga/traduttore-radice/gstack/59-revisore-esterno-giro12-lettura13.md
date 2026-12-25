> **Tredicesima lettura del giro 12 (25/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `4b25143b`. I rilievi alti e medi sono corretti dopo questa lettura; i bassi sono corretti o scritti fra i limiti del piano. Circuiti e programmi: `lab/rtl-fpga/traduttore-radice/casi/round12/pass13/`.

NON PULITO: 0 CRITICO, 3 ALTO, 1 MEDIO, 2 BASSO

Lettore B, tredicesima lettura del giro 12. Codice letto: `4b25143b`. Tutto è in `/tmp/rev_g13_b` (`findings/`, `tools/`). Nessun valore sbagliato del traduttore rispetto a Verilator **e** allo standard.

| n. | voto | cosa | dove | nato con l'ultima modifica? |
|---|---|---|---|---|
| F1 | **ALTO** | Registro con `initial q <= K` scritto a pezzi con `<=` in un ciclo che Verilator tiene come ciclo: Verilator scrive solo l'ultimo giro. Il nostro valore è giusto, ma l'avviso non c'è (o ne esce uno con un'altra causa) e il giudice dice "diverso" o "senza avviso" | manca in `front/netlist.py` (`all_remarks`); in Verilator `V3Delayed.cpp:482` | no |
| F2 | **ALTO** | Tempo: gli avvisi su una catena `else if` o un `casez` lunghi crescono col quadrato: 1.000 rami da 4 a 96 s; il giudizio da 14 a 105 s | `front/cxx.py`, `run`, ramo `condp` | **sì** |
| F3 | **ALTO** | Tempo: `starters()` si rifà per ogni processo. 1.200 istanze con il loro clock gate: gli avvisi da 28 a 109 s, col quadrato | `front/netlist.py:242` (`pulses`) | **sì** |
| F4 | MEDIO | Forme dove Verilator e noi non facciamo quello che dice lo standard, **senza avviso**: `m[i+1] <= d`, `m[i-1]`, `q[{a,2'b0} +: 4]`; `always @(s.campo)`, `always @({a[7:4]})`; un filo o un'uscita senza guida (z) | `front/execute.py:374`, `front/standard.py` | **sì** (avviso nuovo, chiuso a metà) |
| F5 | BASSO | L'avviso "a process that starts on a part of a signal: ... it starts when any bit changes" è falso quando il processo legge anche altro: lì Verilator e noi partiamo solo da quel pezzo | `front/standard.py:20` | **sì** |
| F6 | BASSO | La fermata su `initial` con `<=` scatta anche se c'è **solo** `<=` (`initial en <= 1;`); il piano (sezione 3) dice "con `=` e poi con `<=`" | `front/netlist.py`, `check_postponed`; `PIANO.md` sezione 3 | **sì** |

Ambiente: `. tools/env.sh`; `tools/j.sh FILE.sv...` giudica con `FRONT_PLAIN=all`; `tools/sim.py FILE TOP PASSI USCITE` stampa le uscite di 4 Verilator; `tools/tm.py FILE` misura traduzione e avvisi (`tm_old.py` sul codice `2f3b5b1d`, `tm_fix.py` con le correzioni di prova in `fix/`).

## F1 — ALTO: `initial q <= K` e un ciclo tenuto

`findings/f1/y7.sv`:
```verilog
module y7(input clk, input [31:0] b, output [31:0] lo, hi); logic [99:0] q; initial q <= 4;
always @(posedge clk) for (int i=0;i<100;i++) q[i] <= b[i%32]; assign lo = q[31:0]; assign hi = q[99:68]; endmodule
```
`tools/sim.py y7.sv y7 'clk=0,b=0x12345678;clk=1;clk=0,b=0xffffffff;clk=1' lo,hi`: normale, `-O0`, `-O3` e `--public-flat-rw` danno tutti
```
lo=4 hi=0 | lo=4 hi=80000000 | lo=4 hi=80000000 | lo=4 hi=80000000
```
Dopo il primo fronte con `b=0x12345678` lo standard vuole `lo=12345678`; Verilator non lo scrive mai, cambia solo il bit 99 (l'ultimo giro).

`bash tools/f1.sh`:
```
x1 | DUE RISPOSTE SENZA AVVISO: register x1.q: ours 0x7d, Verilator 0x4 (437 in all)
y1 | DIFFERENZA tick 0: register y1.q: ours 0x5d5dd2f1b64c0eca07d0dd5da, Verilator 0x4 (448 in all)
y4 | DUE RISPOSTE SENZA AVVISO: register y4.q: ours 0x7d, Verilator 0x4 (440 in all)
y7 | DIFFERENZA tick 0: register y7.q: ours 0xa7d0dd5da7d0dd5da7d0dd5da, Verilator 0x8000000000000000000000004 (440 in all)
z2 | DIFFERENZA tick 0: register z2.sh: ours 0x2, Verilator 0x0 (304 in all; NOTE registers of more than 64 bits...; NOTE ... its pass `life-post` ...)
```
- `x1`: 8 bit, `for` di 8 giri. Il cliente e noi siamo uguali e giusti; sbaglia solo il modello con le variabili pubbliche, dove nessun ciclo si apre. È un falso "senza avviso" su codice normale: una corsa si ferma lì.
- `y1`, `y7`: 100 giri. Il ciclo resta anche nel Verilator del cliente, che dà un valore diverso dal nostro, e nessun avviso.
- `z2`: registro a scorrimento di 80 posti. Verilator non lo muove mai, in nessuna versione (`sim.py`: `o=0` sempre). L'avviso c'è ma dà la colpa a `life-post`: falso, sbaglia anche `-O0`, e `-fno-life-post` non aiuta.
- Con `initial q = 4` (`x4`, `y2`) tutto è uguale. Nei miei generatori la forma è uscita da sola 4 volte.

**Causa** (letta): in `V3Delayed.cpp` una variabile scritta con `<=` in un `initial` prende la strada `FlagUnique` (`m_inSuspOrFork`), che ha un posto solo per la scrittura in attesa: in un ciclo resta l'ultima. Il commento lì dice "might break in loops".
**Il piano** (sezione 3, `--public-flat-rw`) dice che per i cicli basta `-fno-life-post`: qui non basta.
**Correzione possibile (non provata):** avviso per una variabile scritta con `<=` in un `initial` e con `<=` dentro un ciclo; vale per ogni modello se il ciclo resta (`tree.loops()`), altrimenti "only with public variables".

## F2 — ALTO: il tempo degli avvisi su catene lunghe di `else if`

`findings/t1/t8.sv`: decodifica di indirizzi con 1.000 `else if (addr == ...)`, tre uscite. `t12.sv`: `casez` su un'istruzione, 1.000 righe, 8 segnali. Secondi dei soli avvisi (`Netlist.notes`), macchina condivisa:

| circuito | prima (`2f3b5b1d`) | oggi | con la correzione di prova |
|---|---|---|---|
| `t6`, 256 rami con una condizione più larga | 2,2 | 14,9 | - |
| `t7`, 512 rami | 3,1 | 50,6 | - |
| `t8`, 1.000 rami | 4,1 | 96,1 | 6,5 |
| `t10`, `casez` 150 righe x 25 segnali | 0,6 | 3,8 | - |
| `t11`, 300 x 25 | 1,0 | 13,7 | - |
| `t12`, 1.000 x 8 | 1,2 | 44,9 | 1,7 |

`check.py t8.sv t8 - clk=2`: 105 s oggi, 14 s prima.
**Causa.** Per ogni `if` si ripassano tutte le istruzioni che ha sotto. Prima lo si faceva solo se la condizione leggeva una variabile `__V...` di Verilator; l'ultima modifica ha tolto quel limite (serve alle copie, `copies`).
**Correzione di prova** (`fix/.../cxx.py`): rimesso il limite, il tempo torna quello di prima. È solo la prova della causa: toglie anche le copie che passano da una condizione. Quella vera: tenere per ogni `if` un nodo solo ("quello che si decide qui") legato una volta alle variabili scritte sotto, invece di una coppia per istruzione.

## F3 — ALTO: il tempo con tanti clock fatti dentro

`findings/t1/t16.sv`: 1.200 istanze di un registro da 4 bit con il suo latch di clock gate, forma normale nei chip.
```
prima:                    t16 translate 13.7 notes 28.1
oggi:                     t16 translate 14.0 notes 109.1
starters() una volta:     t16 translate  9.1 notes 17.6
```
Con 300 istanze (`t15`) gli avvisi prendono 5,7 s; il profilo (`tools/prof.py`) conta 600 chiamate a `starters`, una per processo, 7 s su 14,5. Con 600 istanze di una forma vicina (`t13`) 40,6 s contro 9,6.
**Causa.** `pulses = {v for p in self.edge for v in p.runner.rewritten & self.starters()}`: `starters()` guarda tutti i segnali e si rifà per ogni processo.
**Correzione provata:** calcolarlo una volta prima. Una riga.

## F4 — MEDIO: forme fuori dallo standard senza avviso

Il valore è quello di ogni Verilator; il piano (regola R5) dice che per queste forme l'avviso c'è, e la consegna dice che senza avviso è un rilievo.

**a) Indice calcolato.** `findings/n1/a6.sv`: `logic [7:0] m [0:3]; input [1:0] wp; m[wp] <= d; m[wp+1] <= d+1; m[wp+2] <= ~d;`. Con `wp=3`, `d=0x10` tutti e 4 i Verilator danno `o=1000ef11`: scrivono `m[0]=0x11` e `m[1]=0xef`.
Per lo standard `wp+1` si calcola su 32 bit (il numero 1 ne ha 32): vale 4, è fuori, la scrittura non fa niente. Esito: `0 differenze`, nessun avviso.
Lo stesso in `s1/d1.sv` (`m[i-1]`), `s1/d2.sv` (`m[i+1]` su un vettore), `s1/d4.sv` (`m[i ^ 4'(k)]`, `n[{i,1'b0}]`), `s3/b6.sv` (`for ... m[i+k]`), `t1/m2.sv`, `n1/a4.sv` (`q[{a,2'b0} +: 4]`: con `a=2` scrive `q[3:0]`).
L'avviso esce invece con `m[i]` largo, `a*4 +: 4` e con l'indice passato da una variabile (`s3/b5.sv`, che è lo stesso conto).
**Causa:** `wraps` cerca un `SEL` in cima all'indice. Verilator ha già stretto somme, differenze, `^` e `{}` ai bit che servono, e il `SEL` non c'è più.
**Correzione possibile (non provata):** quando l'indice non è un `SEL`, cercarlo nell'albero della sorgente (`t.written()`) e guardare lì quanti bit ha.

**b) Partenza da un pezzo.** `findings/s4/p3.sv`: `always @(v.h) q = v;` (campo di struct), `always @({a[7:4]}) r = a;`, `always @(a[7:4] + 4'd1) s = a;`, `always @(a & 8'hf0) t = a;`. Con `a` da 0x10 a 0x12 i 4 bit alti non cambiano: per lo standard le uscite restano 0x10; i 4 Verilator e noi diamo 0x12. Nessun avviso.
**Causa:** `SELECTS` conosce solo `a[..]` scritto da solo.

**c) Senza guida.** `findings/n1/a2.sv`: `bufif1 g(y, a[0], e)`, `w[3:2]` mai scritti, un'uscita di un modulo guidata solo in parte. Per lo standard sono z, qui 0, nessun avviso; per un ingresso scollegato l'avviso c'è.

## F5 — BASSO: un avviso falso

`findings/s4/p1.sv` e `p2.sv`: `always @(a[4]) q = n;`. Con `a` da 0x10 a 0x12 e `n` da 2 a 3, i 4 Verilator lasciano `q=2`: partono solo da `a[4]`, come vuole lo standard, e noi con loro. L'avviso su quella riga dice "for Verilator and here it starts when any bit of the signal changes".
È vero solo quando il processo legge soltanto i segnali della lista (`always @(a[4]) r = a;` in `p2`), perché lì Verilator ne fa logica. Non scusa nessuna differenza.
**Correzione possibile:** darlo solo se il processo è diventato logica.

## F6 — BASSO: la fermata è più larga di quello che dice il piano

`findings/i1/a5.sv` (`initial c <= 2'b11;` e un registro che parte da `c[1]`) e `s2/a4.sv` (`initial en <= 1;` e un clock gate) si fermano: "an `initial` changes it with <=...". Fermarsi è prudente, ma il piano parla solo di `=` **e poi** `<=`. Basta correggere la frase.

## Cosa ho verificato / cosa NON ho verificato

**Verificato**
- 146 circuiti scritti a mano e circa 1.700 a caso con 7 generatori miei (`tools/gen1.py`...`gen7.py`, semi 610.000.000-670.000.999), quasi tutti con `FRONT_PLAIN=all`; più 40 di `p_begin`. Tra i circuiti a caso gli unici esiti cattivi sono 4, tutti F1.
- I generatori: `gen1` circuiti comuni con funzioni, moduli, memorie, clock gate; `gen2` sintassi rara; `gen3` più clock fatti dentro e reset; `gen4` cicli tenuti; `gen5` `=` e `<=` insieme con fili letti in mezzo; `gen6` il tempo zero; `gen7` `initial` con `<=`.
- Del codice nuovo hanno retto: guide costanti (`k1/`, 8 circuiti), variabili di modulo o di funzione usate da più processi (`s3/a1`-`a6`), `initial` con `=` e `<=` mescolati (`i1/`), `lost_starts` con contenuto non traducibile nell'albero di `-O0` (`o1/`: non sono riuscito a romperlo), l'`initial` da 131.072 posti (`t1/m1.sv`).

**NON verificato**
- Il valore "dello standard" in F4 e F1 è ragionato sulle regole del linguaggio, non fatto con un secondo simulatore: qui non c'è.
- I tempi sono di una macchina condivisa con altri due lettori: valgono i rapporti, non i secondi esatti. Oltre 1.200 istanze e 1.000 rami non ho misurato.
- Le correzioni di prova di F2 e F3 le ho provate solo sul tempo, non sui casi noti. Per F1, F4, F5 non ne ho provate.
- Del giudice ho letto `check.py` e non ho trovato una scusa sbagliata, ma non ho messo errori apposta nel traduttore. Non ho rifatto i casi noti, né `by_hand.py` e `guarded.py`.
