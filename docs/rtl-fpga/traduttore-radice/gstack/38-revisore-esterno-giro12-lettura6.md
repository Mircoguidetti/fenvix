> **Sesta lettura del giro 12 (24/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `30076969`. Ogni rilievo alto è stato rifatto da chi scrive il codice, ed era vero. 1, 2, 3, 4, 5, 7, 9 (prima metà) e 10 corretti (di 4 resta una fermata: la funzione dentro `?:`). 6, 8 e `$monitor` restano fermate con un messaggio, scritte nella sezione 3 del piano. La correzione deve ancora passare da revisori nuovi (settima lettura). I circuiti citati sono in `lab/rtl-fpga/traduttore-radice/casi/round12/pass6/reviewer_b/`, i generatori in `casi/round12/generators/`.

NON PULITO — 0 CRITICI, 2 ALTI, 3 MEDI, 5 BASSI

Revisore B, giro 12, sesta lettura (24/12/2026). Codice letto: `30076969`, cartella `front/`. Cartella di lavoro `/tmp/rev_g12p6_b`. Circuiti dei rilievi in `findings/rilievi/` (`uscita.txt` = codice consegnato, `versioni.txt` = le versioni di
Verilator con un banco mio, `uscita_8bc1ff7e.txt` = codice di prima, `uscita_corretta.txt` = con le correzioni provate). Correzioni provate: `findings/correzioni_provate.diff`. Generatori: `tools/generatori/`. La copia non modificata è `repo_orig/`.

| N. | Voto | Cosa | Dove | Prova |
| --- | --- | --- | --- | --- |
| 1 | **ALTO** | Logica che non legge nessun segnale e chiama una funzione rimasta funzione (ricorsiva, o di un'interfaccia con `no_inline_task`), che legge un valore messo da un `initial` (per esempio una tabella): Verilator la calcola una volta sola, prima dell'`initial`, e resta a 0. Noi diamo un altro valore senza avviso. **Nato con l'ultima correzione**: prima ci si fermava | `netlist.py`, `behind` e `self.moving` | `r1_tutti`, `r1_iface`, `r1_albero`, `r1_ricorsiva` |
| 2 | **ALTO** | Una variabile con un `initial` e una logica diventata costante (porta collegata a una costante, parametro che spegne una funzione, reset fisso): Verilator può eseguire l'`initial` per ultimo e quel valore resta per sempre. Nessun avviso. C'era già prima | `netlist.py`, `start` e `remarks` | `r2_porta`, `r2_decodificatore`, `r2_latch`, `r2_reset`, `r2_parametro`, `r2_filo` |
| 3 | MEDIO | Due processi che scrivono con `=` parti diverse di un vettore, a una posizione che cambia: avviso falso ("dipende dall'ordine"), o fermata falsa con `generate for`. Il rilievo 4 della quinta lettura è chiuso solo a metà | `netlist.py`, `left_alone` | `r3_nota`, `r3_fermata` |
| 4 | MEDIO | Una funzione con un semplice `if` dentro `'{...}`: `a jump inside an expression`, ma nessun salto esce. Il rilievo 3 della quinta lettura è chiuso solo per le funzioni senza `if` | `execute.py`, `expr`, `EXPRSTMT` | `r4_if`, `r4_primo`, `r4_return`, `r4_assign` |
| 5 | MEDIO | I bit "valido" di una cache, un processo per via: `valid[w][idx] <= ...` con `logic [15:0] valid [2]` si ferma. Ogni processo scrive solo il suo elemento. Il piano lo elenca solo "con un reset asincrono" | `netlist.py`, `find_registers` | `r5_vie`, `r5_amano` |
| 6 | BASSO | `const logic [7:0] k = 8'h17;` si ferma con un messaggio falso ("its type is not made of bits") | `tree.py`, `SKIPPED` | `r6_const` |
| 7 | BASSO | Funzione ricorsiva con `if (n < 2) return ...; return f(n-1)` e `n` che cambia: fermata falsa. La forma al contrario ha già il suo controllo | `execute.py`, `statement`, `IF` | `r7_ricorsione` |
| 8 | BASSO | Memoria di 262.144 posti azzerata da un `for` in un `initial`: `too many steps`. Con 131.072 passa. Non è nel piano | `execute.py`, `MAX_STEPS` | `r8_memoria` |
| 9 | BASSO | Funzione ricorsiva che legge un ingresso, in un processo con clock: si ferma e il messaggio parla di `no_inline_task`, che non c'è. `$monitor` ferma tutto (`ALWAYSPOSTPONED`). Nessuna delle due è nel piano | `netlist.py`, `behind`, `sort` | `r9_ricorsiva_clock`, `r10_monitor` |
| 10 | BASSO | Un esito scritto in `known.tsv` non è quello che esce: `round11/run5/case_10108937.sv` è segnato `same`, il codice consegnato dà `two answers` (6 prove su 6). L'avviso c'è ed è giusto (ciclo che tiene un valore): è sbagliata la riga dell'elenco, e la corsa dovrebbe segnalarla | `casi/known.tsv` | `known.py 53/90` |

Non ho trovato nessun valore nostro sbagliato rispetto allo standard. Nel rilievo 1 il valore nostro è quello dello standard e Verilator sbaglia. Nel rilievo 2 a rigore l'ordine al tempo zero non è deciso, e le versioni di Verilator non sono d'accordo fra loro. In tutti e due il traduttore non lo dice.

---

## 1. ALTO: funzione rimasta funzione, valore di un `initial`

`r1_tutti.sv`:
```
interface cfg(input logic clk); logic [7:0] k [8]; initial for (int i=0;i<8;i++) k[i] = 8'(i*37+5);
 function automatic logic [7:0] get(input logic [2:0] x); /* verilator no_inline_task */ return k[x]; endfunction endinterface
module r1_tutti(input clk, input [7:0] b, output logic [7:0] y, z); cfg c(clk);
 always_ff @(posedge clk) y <= b; always_comb z = c.get(3'd2); endmodule
```
`python3 -I check.py r1_tutti.sv r1_tutti - clk=2`
```
| DIFFERENZA tick 0: output z: ours 0x4f, Verilator 0x0 (450 in all)
```
`r1_albero.sv` non ha nessun commento per Verilator: è una somma ad albero scritta con una funzione ricorsiva su una tabella riempita da un `initial`. Esito: `DUE RISPOSTE SENZA AVVISO`.

Banco C++ mio, che usa solo le porte: tick diversi dal nostro valore su 300.

| Circuito | normale | `-O0` | `-O3` | `--public-flat-rw` | codice `8bc1ff7e` |
| --- | --- | --- | --- | --- | --- |
| `r1_tutti` | 300 | 300 | 300 | 300 | si fermava |
| `r1_iface` | 0 | 222 | 0 | 222 | si fermava |
| `r1_albero` | 0 | 0 | 0 | 300 | si fermava |
| `r1_ricorsiva` | 0 | 0 | 0 | 300 | si fermava |

**Perché il nostro valore è giusto.** `always_comb` parte al tempo zero dopo che sono partiti tutti gli `initial`, e guarda anche quello che leggono le funzioni che chiama (IEEE 1800, 9.2.2.2): `z` deve valere 2*37+5 = 0x4f.
Nel C++ di Verilator (`Vt___024root___eval_initial`) la chiamata di `get` sta prima dell'`initial` che riempie `k`.

**Perché non è CRITICO.** In `r1_tutti` siamo diversi da tutte le versioni di Verilator, ma non dallo standard.

**Causa.** La correzione ha tolto da `behind` le variabili che scrive solo un `initial` ("non cambiano"). È giusto per un processo con clock (`c5` in `findings/k1`) e per logica che legge anche un segnale vero (`r1_giusto`): non per logica che da sola non legge
niente che cambi.
**Correzione provata.** Per quella logica contano anche le variabili scritte dagli `initial`. "Che cambia" va calcolato a partire da ingressi e registri, non da "scritto da una logica" (`d1` in `findings/k1` passa da un filo costante). I quattro circuiti si fermano, `r1_giusto` resta uguale.

## 2. ALTO: `initial` e logica costante

`r2_porta.sv`, un modulo con una porta collegata a una costante:
```
module sub #(parameter P=0)(input [7:0] i, output reg [7:0] o); initial o = 8'h77; always @(*) if (P) o = 0; else o = i; endmodule
module r2_porta(input clk, input [7:0] a, output [7:0] z, output reg [7:0] y);
 sub #(0) s(.i(8'h3), .o(z)); always @(posedge clk) y <= z + a;
endmodule
```
```
DUE RISPOSTE SENZA AVVISO: DIFFERENZA tick 0: output z: ours 0x3, Verilator 0x77 / tick 1: output y: ours 0x80, Verilator 0xf4 (598 in all)
```
`r2_reset.sv`, un reset spento da un parametro: `reg r; initial r = 0; always @(*) r = EN ? rn : 1'b1;`. Con `--public-flat-rw` il reset resta attivo per tutta la prova e il registro resta a 0.

| Circuito | normale | `-O0` | `-O3` | `--public-flat-rw` |
| --- | --- | --- | --- | --- |
| `r2_porta` | **300** | 0 | **300** | 0 |
| `r2_decodificatore` | **300** | 0 | **300** | 0 |
| `r2_latch` | **300** | 0 | **300** | 0 |
| `r2_reset` | 0 | 0 | 0 | 299 |
| `r2_parametro` | 0 | 0 | 0 | 300 |
| `r2_filo` | 0 | 0 | 0 | 300 |

Nei primi tre è diverso il Verilator **di un cliente**, quello normale e `-O3`. `r2_decodificatore` è un `always @*` con un `case` il cui selettore è collegato a una costante.

**Perché il nostro valore è il più sensato.** La porta `i` prende il valore 3 al tempo zero e fa partire `always @(*)`. A rigore al tempo zero l'ordine fra i due processi non è deciso: per questo è "due risposte", e la regola R5 vuole un avviso.

**Non è raro, nei miei circuiti.** Sul codice consegnato: con `rb_e` (parametri spenti) 11 `unwarned` su 45 (semi da 980070000); con `rb_g` (moduli con ingressi collegati a costanti) 4 su 45 (semi da 980080000). Il difetto c'era già in `8bc1ff7e`.

**Correzione provata.** Un avviso nuovo in `remarks`: variabile scritta da un `initial` (non dalla dichiarazione) e che, risolta fino in fondo, ha dei bit costanti diversi da quelli dati dall'`initial`.
Bisogna guardare il valore risolto, non i nomi letti: la mia prima versione guardava i nomi e perdeva `r2_decodificatore`, che nel testo legge `a`, e il seme 980080017 di `rb_g`. Con la versione finale: tutti i circuiti `r2_*` hanno l'avviso, `rb_e` 0 `unwarned` su 60, `rb_g` 0 su 45.
È una prova, non una correzione finita: dà ancora un avviso di troppo quando la logica legge una variabile che scrive solo un `initial` (`a3` e `c2` in `findings/k2`: lì Verilator è d'accordo con noi).

## 3. MEDIO: avviso falso e fermata falsa sulle parti di un vettore

```
logic [31:0] g; always @(posedge clk) begin g[{1'b0,i}] = d[0]; if (e) g[3:0] = a[3:0]; end
always @(posedge clk) g[31:16] = d[31:16];
```
Il primo processo scrive solo i bit 0-15 (`i` ha 4 bit), il secondo solo 16-31, nessuno legge. Esce `NOTE 1 values that depend on the order that Verilator gives to the processes: r3_nota.g`: non è vero.
Con lo stesso schema in un `generate for` (`r3_fermata`, 128 bit) ci si ferma: `written with = by more than one clocked process...`. Senza la seconda scrittura (`r3_giusto`) passa. Il piano dice che ci si ferma solo se altri leggono sullo stesso fronte o se il
processo rilegge sé stesso: qui non succede.
Conta perché un avviso su `g` rende "spiegata" ogni differenza su tutto ciò che dipende da `g`.

**Causa.** `left_alone` attraversa `concat`, `mux`, `and`, `or`, ma non `extract`. Dopo una scrittura a posizione variabile e una a posizione fissa, i bit non toccati restano dentro un `extract` e sembrano letti.
**Correzione provata.** 2 righe: attraversare anche `extract`. `findings/i5/a1`-`a6`: tutti uguali, senza avviso e senza fermate.

## 4. MEDIO: `'{f(a), f(b)}` con un `if` nella funzione

```
function automatic logic [7:0] sat(input logic [7:0] x); sat = x; if (x>8'd200) sat = 8'd200; endfunction
logic [7:0] m [2]; always_ff @(posedge clk) m <= '{sat(a), sat(b)};
```
`FERMATO: line 3: a jump inside an expression`. Lo stesso con un ciclo che trova il primo bit (`r4_primo`), con `return` (`r4_return`), con `assign` (`r4_assign`). Non è nella sezione 3 del piano.
**Causa.** Il codice accetta solo se `block` restituisce lo stesso oggetto `st`; dopo un `if` `merge` ne fa uno nuovo.
**Correzione provata.** Copiare in `st` i valori dello stato nuovo quando il percorso (`path`) è lo stesso: i quattro circuiti danno 0 differenze, anche contro `-O0` e `-O3` con il mio banco. Con la chiamata dentro `?:` (`r4_scelta`) ci si ferma ancora.

## 5. MEDIO: i bit di validità di una cache, un processo per via

```
logic [15:0] valid [2]; for (genvar w=0; w<2; w++) always_ff @(posedge clk) if (we[w]) valid[w][idx] <= ~inv[w];
```
`FERMATO: ... bits at a position that changes, written by more than one process`. Lo stesso senza `generate` (`r5_amano`) e con un reset sincrono. Con `logic [1:0][15:0] valid` passa. Il piano lo elenca, ma solo "con un reset asincrono": chi legge pensa che senza passi.
**Correzione provata.** 1 riga: fermarsi solo se le parti scritte dai due processi si toccano. Tutti uguali.

## 6-10. BASSI

Una riga ciascuno nella tabella. Per il 7 ho provato una riga in più (se il resto del percorso non è mai possibile, la condizione è vera): il circuito passa.

---

## Cosa ho verificato / cosa NON ho verificato

**Verificato.**
- 247 circuiti scritti a mano in `findings/` (senza contare le copie in `rilievi/`): FIFO, cache, ROB, TLB, crossbar, SHA-256, interfacce, `bind`, tre stati, `wand`, porte ad array e struct, latch, contatori a onda, asserzioni, effetti dentro le espressioni (`m[i++] = ...`), cicli tenuti.
- Generatori miei con il giudice del progetto, sul codice consegnato o sulla mia copia con le correzioni provate ("corretta"):

| Generatore | Primo seme | Circuiti | Codice | Uguali | Fermate | Due risposte con avviso | Senza avviso |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `rb_a` (anche `-O0`) | 980000000 | 60 | consegnato | 48 | 11 | 1 | 0 |
| `rb_a` | 980061000 | 70 | corretta | 64 | 6 | 0 | 0 |
| `rb_b` (anche `-O0`) | 980020000 | 300 | consegnato | 291 | 1 | 8 | 0 |
| `rb_c` | 980030000 | 45 | consegnato | 21 | 21 | 3 | 0 |
| `rb_c` | 980030100 | 25 | corretta (solo 5) | 16 | 7 | 2 | 0 |
| `rb_c` | 980031000 | 500 | corretta (solo 5) | 403 | 79 | 18 | 0 |
| `rb_c` | 980062000 | 100 | corretta | 77 | 18 | 5 | 0 |
| `rb_d` | 980040000 | 24 | corretta (solo 5) | 23 | 0 | 1 | 0 |
| `rb_d` | 980041000 | 160 | corretta (3 e 5) | 155 | 1 | 4 | 0 |
| `rb_e` | 980070000 | 45 | consegnato | 33 | 1 | 0 | **11** |
| `rb_e` | 980070000 | 60 | corretta (finale) | 45 | 3 | 12 | 0 |
| `rb_e` (anche `-O0`) | 980071000 | 400 | corretta (prima versione del 2) | 291 | 41 | 68 | 0 |
| `rb_g` | 980080000 | 45 | consegnato | 35 | 5 | 1 | **4** |
| `rb_g` | 980080000 | 45 | corretta (finale) | 37 | 3 | 5 | 0 |

  Una corsa di `rb_a` da 980010000 l'ho fermata io prima della fine: non la conto.

- A parte gli 11 e i 4 senza avviso (rilievo 2), nessuno di questi ha dato un "different", un guasto o un "troppo lento". I "due risposte" che ho aperto (6; gli altri non li ho aperti) sono corse vere fra processi, o processi che partono prima del primo clock, e l'avviso è giusto.
- Un giudice mio (`tools/own.py`: valutatore del netlist scritto da me, banco C++ che usa solo le porte) su 240 circuiti a caso (`rb_a`-`rb_d`) contro `-O0` e `-O3`, in buona parte con le correzioni 3 e 5: 214 uguali, 20 fermate, 6 con avviso, 0 senza.
- Le novità dell'ultimo diff: `lowest`/`furthest`, `foreign`, cicli letti dall'albero del cliente, `MOSTSETBITP1`, `inside`. Oltre ai rilievi 1, 3 e 4 non ho trovato altro.
- Tempi: 9 circuiti pesanti (`findings/h7`) da 3 a 18 s con tutto il giudizio; 512 processi `generate` su un vettore o su un array da 4 a 17 s.
- Le correzioni provate: 6 parti su 90 dei casi noti (3, 12, 27, 41, 53, 66; 288 circuiti), un solo esito inatteso, il rilievo 10, che esce uguale sul codice consegnato. Solo le parti 12 e 53 sono con la versione finale del 2.
- Documenti: righe dei file, 4.304 casi noti, 55 generatori: vero.

**NON verificato.** I casi noti interi e le corse lunghe (girano altrove). ChiBench dal file 4.000 in poi: mai aperto. Chip interi. I totali delle corse GitHub. Le correzioni provate sull'elenco intero dei casi noti.
Quante volte le forme 1 e 2 capitano nel codice vero: non l'ho misurato.
