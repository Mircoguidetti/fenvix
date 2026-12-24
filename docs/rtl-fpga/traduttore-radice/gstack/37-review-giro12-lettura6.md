> **Sesta lettura del giro 12 (24/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `30076969`. Ogni rilievo alto è stato rifatto da chi scrive il codice, ed era vero. A1 corretto: una lettura o una scrittura nascosta in una funzione che resta funzione dà un avviso, o ferma. M1, M2, B1 e B2 corretti. La correzione deve ancora passare da revisori nuovi (settima lettura). I circuiti citati sono in `lab/rtl-fpga/traduttore-radice/casi/round12/pass6/reviewer_a/`, i generatori in `casi/round12/generators/`.

NON PULITO: 0 CRITICO, 1 ALTO, 2 MEDIO, 2 BASSO

# Lettura A, giro 12, sesta lettura (skill gstack `review`, full review)

Codice letto: `30076969`. Base del diff `4e21426c`, parte più nuova `8bc1ff7e..HEAD`. Il codice sotto esame non è stato cambiato (nella mia copia ho solo aggiunto un generatore a `fuzz.py`).
Le correzioni sono provate in una copia a parte (`fix/`); le differenze sono in `findings/correzione_provata.diff`.

| N. | Voto | Cosa succede | Nato con | Prova (`findings/`) |
| --- | --- | --- | --- | --- |
| A1 | **ALTO** | Un processo che scrive un registro e lo rilegge **dentro una funzione ricorsiva** (o tenuta separata): il Verilator di un cliente dà un altro valore, noi quello giusto, e nessuno lo dice. Se è la funzione a scrivere e il processo a leggere, nella prova sono diversi anche `-O0` e `-O3`. Basta un modulo normale, senza interfacce e senza commenti speciali | c'era già; la correzione della quinta lettura (rilievo 2 del rapporto 36) l'ha chiuso solo a metà | `z1` `r1` `r1b` `m4` `r7c` `n1` `r1c` `p1_ifset` `p1_d` `p1_e` `p1_f` |
| M1 | MEDIO | Fermata falsa su tabelle divise fra processi: bit di validità per via, byte di un banco di registri con reset. Il piano dice che si ferma solo con un reset asincrono: non è così | c'era già; M1 della quinta lettura, chiuso solo a metà | `q1` `q2` `q3` `q4` `q5` `aa4` `c1` |
| M2 | MEDIO | Fermata falsa su funzioni e task ricorsivi in un processo con clock. Prima dell'ultimo diff passavano con 0 differenze | **l'ultimo diff** | `w8` `m3` `m6` |
| B1 | BASSO | Il giudice dice `DIFFERENZA` su un valore giusto che ha la sua NOTE (bit lasciati da Verilator oltre la fine di un registro) | c'era già | `case_983000007` |
| B2 | BASSO | NOTE falsa "depend on the order" su tabelle a tre dimensioni o con una dimensione che non è una potenza di due | c'era già | `d3a` `da1` |

Comando per tutte, da `front/`: `FRONT_PLAIN=all python3 -I check.py FILE t - clk=2`.

## A1 (ALTO): la lettura o la scrittura nascosta dentro una funzione

```verilog
module t(input clk, input [7:0] a, output logic [7:0] y);                              // z1.sv
 logic [3:0][7:0] sh;
 function automatic logic [7:0] s(input int i); return i == 3 ? sh[3] : sh[i] ^ s(i+1); endfunction
 always_ff @(posedge clk) begin sh <= {sh[2:0], a}; y <= s(0); end
endmodule
```
```
DUE RISPOSTE SENZA AVVISO: DIFFERENZA tick 1: output y: ours 0x0, Verilator 0x7d (291 in all)
```

Tick con uscite diverse su 300, contro lo stesso circuito riscritto senza funzione. Il banco è mio, in C++, senza codice del progetto (`tools/vers.py FILE FILE_ok`):

| Circuito | normale | `-O0` | `-O3` | `--public-flat-rw` | pubblico con `-fno-life-post` | Esito del giudice |
| --- | --- | --- | --- | --- | --- | --- |
| `z1` registro a scorrimento, parità ricorsiva | 298 | 0 | 298 | 298 | 0 | SENZA AVVISO |
| `r1` | 296 | 0 | 296 | 296 | 0 | SENZA AVVISO |
| `r1b` parità ad albero di un registro | 298 | 0 | 298 | 298 | 0 | SENZA AVVISO |
| `p1_d` funzione di interfaccia con `no_inline_task` | 298 | 0 | 298 | 298 | 0 | SENZA AVVISO |
| `n1` un task ricorsivo scrive `k` con `=`, il processo legge `k` | 297 | 297 | 297 | non finito | non finito | SENZA AVVISO |
| `r1c` lo stesso, in `always_comb` | 297 | 297 | 297 | 0 | 0 | DIFFERENZA, senza NOTE sul punto |
| `p1_ifset` metodo `set` di un'interfaccia | 299 | 299 | 299 | 0 | 0 | DIFFERENZA, senza NOTE sul punto |

**Perché il nostro valore è giusto.** Con `<=` la funzione deve leggere il valore di prima. In `n1`, `r1c` e `p1_ifset` il filo fuori deve seguire la variabile appena scritta. Il circuito riscritto dà i nostri valori. Per questo non è CRITICO.
È ALTO perché chi usa Verilator con le opzioni normali vede altri numeri e il traduttore non lo dice (regola R5, criterio 5.1).

**Causa.** `netlist.py:184-194`, `behind()`. Raccoglie le variabili che le funzioni leggono o scrivono di nascosto, poi toglie **tutte** quelle che il processo nomina, in qualunque modo (`return out - {...}`, riga 194). Ma Verilator vede solo quello che il processo fa da sé:
1. il processo **scrive** `x` e la funzione lo **legge**: il passo `life-post` non vede la lettura e scrive subito `x`;
2. il processo **legge** `x` e la funzione lo **scrive**: chi mette in ordine la logica non sa che `x` cambia lì;
3. la stessa cosa attraverso un filo (`r7c`: la funzione legge `w = x + 3`).

**Quanto spesso.** Il mio generatore `tools/gen_a.py` mette una funzione ricorsiva in circa un circuito su tre: 3 "senza avviso" su 500 (semi 982100212, 982100394, 982100493), tutti con questa causa. Se la scrittura e la chiamata stanno dentro un `if` (`z2`, `z3`) non succede.

**I documenti.** Il piano (sezione 3) dice che queste forme si fermano, e parla solo di interfacce con `no_inline_task`. Non è vero per nessuna delle due cose.

**Correzione provata** (`findings/correzione_provata.diff`):
- `behind()` distingue letture e scritture: una variabile si toglie solo se il processo fa da sé la stessa cosa;
- una NOTE nuova in `remarks()` quando un processo con clock legge dentro una funzione un registro (anche attraverso un filo) che lui stesso scrive con `<=`.

Esito: tutti i circuiti della tabella e i 3 semi a caso danno la NOTE o si fermano. `r7a`, `r7f` e `r4`, dove il problema non c'è, restano a 0 differenze. I 32 casi noti con funzioni ricorsive o tenute separate danno l'esito atteso.
Un falso stop nuovo: `r7e` (una memoria scritta con `<=` e letta dalla funzione), oggi a 0 differenze.

## M1 (MEDIO): fermata falsa sulle tabelle divise fra processi

```verilog
logic [15:0] valid [2];                                                                 // q1.sv: reset sincrono; q2.sv: nessun reset
for (genvar w=0; w<2; w++) always_ff @(posedge clk) if (rst) valid[w] <= '0; else if (we[w]) valid[w][i] <= 1'b1;
```
`FERMATO: t.valid: bits at a position that changes, written by more than one process`

```verilog
logic [31:0] r [8];                                                                     // aa4.sv: banco di registri, un processo per byte
for (genvar b=0;b<4;b++) always_ff @(posedge clk) if (rst) for (int i=0;i<8;i++) r[i][b*8 +: 8] <= 0; else if (be[b]) r[s][b*8 +: 8] <= d[b*8 +: 8];
```
`FERMATO: t.r: written by more than one process on the same edge (the order is not defined)`

Nessun bit è scritto da due processi. Sono forme normali di cache e banchi di registri. Un banco simile senza reset (`bl1`, 4 posti, un processo per byte) passa.
La sezione 3 parla solo di "un elemento di un array **con un reset asincrono**": `q1` e `q2` non ce l'hanno e si fermano lo stesso, `q4`, `q5`, `aa4` e `c1` non sono elencati.

**Causa e correzione provata, due righe:**
- `netlist.py:661`: si ferma appena un array ha più scrittori e una posizione che cambia, senza guardare se scrivono gli stessi elementi. Basta confrontare gli intervalli: `q1`, `q2` e anche `q3` (reset asincrono) passano con 0 differenze.
- `netlist.py:822-833`, `check_order()`: non guarda `lanes()`, che `clash()` invece guarda. Con `if self.lanes(p, q, v): continue` passano `q5` e `aa4`.
- Restano fermi `q4`, `c1` (tabella in un solo vettore, un processo per colonna): `lowest`/`highest` danno solo minimo e massimo, e le colonne si incrociano. Se non si corregge va scritto nella sezione 3.

Prova sulla copia corretta: 90 circuiti di `gen_a`, 54 uguali, 36 fermati, 0 diversi. **Non provata** sull'elenco intero dei casi noti.

## M2 (MEDIO): fermata falsa su funzioni e task ricorsivi

```verilog
function automatic logic [7:0] f(input int n); if (n == 0) f = b; else f = f(n-1) + b; endfunction   // m3.sv, b è un ingresso
always_ff @(posedge clk) y <= f(2) ^ a;
```
`FERMATO: line 3: a function kept apart with no_inline_task reads or writes t.b by itself`

| Circuito | Prima (`8bc1ff7e`) | Oggi |
| --- | --- | --- |
| `m3` funzione ricorsiva che legge un ingresso | 0 differenze | FERMATO |
| `m6` task ricorsivo, `k` scritto con `=` | 0 differenze | FERMATO |
| `w8` task ricorsivo con argomento `inout` | 0 differenze (2 variabili interne non confrontate) | FERMATO su `__Vtask_t.rev__v_0`, una variabile che ha fatto Verilator |

Il messaggio parla di `no_inline_task`, che nel testo non c'è, e la sezione 3 non elenca la ricorsione.
**Causa:** `run()` chiama `behind()` per ogni processo, e conta anche le variabili di lavoro di Verilator e i fili fatti solo di ingressi. **Correzione provata in parte:** saltare le variabili `BLOCKTEMP` fa passare `w8` e anche `x1` (che si fermava già prima). Per `m3` e `m6` serve riconoscere i fili fatti solo di ingressi: non l'ho scritto.

## B1 (BASSO): `DIFFERENZA` su un valore giusto con la sua NOTE

`FRONT_PLAIN=1 python3 -I check.py case_983000007.sv case_983000007 - clk=2` (generatore `e_std`):
```
DIFFERENZA tick 127: output o_m6_1: ours 0x1b, Verilator 0x1f (2 in all; NOTE ... bits that may be written past the end of a vector ...)
```
- `-O0` (pubblico e del cliente) dà il nostro valore. Le versioni normale, `-O3` e il riferimento danno l'altro (`tools/dump2.py`).
- Se il banco ripulisce i registri del riferimento, la differenza sparisce anche lì (0 differenze, 5 ripuliture).
- **Causa:** `check.py`, `shared()`. Rifà il riferimento guardando solo le uscite, quindi senza ripulire, e conclude "è nostra". Fa fallire una corsa senza motivo, non nasconde errori. Lo stesso succede con il codice di prima.
- **Correzione (non provata):** in `shared()` usare il riferimento che ripulisce lo stato.

## B2 (BASSO): NOTE falsa sull'ordine

`m[g][i][j] <= a` con tre dimensioni (`d3a`) e `logic [7:0] m [2][5]` con indice da 3 bit (`da1`): ogni processo scrive solo la sua parte, ma esce `NOTE 1 values that depend on the order`. `lowest()` non passa dalle moltiplicazioni e `highest()` non sa che l'indice è già controllato. Non ho trovato un errore nascosto così.

## La skill, passo per passo

- **Base coverage:** nessun `fetch` (vietato uscire dalla cartella); base data nel compito.
- **Specialisti:** nella versione installata della skill la cartella `specialists/` contiene solo `cross-cutting.md`. Lo fa un altro lettore, come chiesto: **qui non è stato fatto**.
- **Danno che non si annulla:** nessuno, il codice scrive solo in cartelle temporanee.
- **Voce esterna (Codex):** `Codex not installed; outside coverage unavailable`.
- **Pre-Landing Review: 5 issues (1 critical, 4 informational).** Nella scala della skill A1 è "critical", in quella del progetto è ALTO.
  - `[CRITICAL] (10/10) lab/rtl-fpga/traduttore-radice/front/netlist.py:194 - una lettura o scrittura nascosta in una funzione viene tolta se il processo nomina la variabile`
  - `[INFORMATIONAL] (10/10) front/netlist.py:661 e 822 - fermata falsa su tabelle divise fra processi`
  - `[INFORMATIONAL] (10/10) front/netlist.py:283 - fermata falsa sulla ricorsione`
  - `[INFORMATIONAL] (9/10) front/check.py, shared() - "diverso" su un valore giusto con NOTE`
  - `[INFORMATIONAL] (9/10) front/execute.py, lowest() - NOTE falsa`
- **Gate edits: none** da contestare. `gstack-gate-diff` non riconosce questi file (0 in elenco), quindi ho guardato a mano `known.tsv`: 5 casi da "two answers" o "same" a "stop" (scritti in `CONSEGNA.md`) e `case_10205393` da "same" a "two answers". `mutants.py` ora fa fallire la corsa sotto il 95%: è più severo.
- **Non eseguiti:** `gstack-review-log`, `gstack-review-precision` e l'avvio della skill, perché scrivono fuori dalla mia cartella. `gstack-gate-diff` ha creato un file vuoto in `/root/.gstack/projects/repo/gate-diff/`: l'ho tolto.
- **Cosa avrei chiesto:** per A1, NOTE o fermata? Consiglio la NOTE quando il processo scrive con `<=` e la funzione legge (il nostro valore è giusto e `-O0` lo conferma), la fermata quando è la funzione a scrivere.

## Cosa ho verificato / cosa NON ho verificato

**Verificato, eseguendo:**
- circa 190 circuiti scritti a mano (`tools/b*.txt`, testo in `findings/`): funzioni ricorsive e tenute separate, `EXPRSTMT` e effetti nelle espressioni, cicli rimasti e svolti, vettori divisi fra processi con `=` su fronti diversi, FIFO a due clock, latch, reset doppi, task con `ref` e `inout`, più file con `include` e `define`. Oltre ai rilievi, nessun valore sbagliato in silenzio.
- circuiti a caso, semi nuovi:

| Generatore | Circuiti | Esito |
| --- | --- | --- |
| `gen_a` (mio) | 70 + 500 | 321 uguali, 246 fermati, 3 senza avviso (A1) |
| `b_gt` | 60 + 300 | sui 300: 233 uguali, 43 fermati, 24 due risposte con NOTE; sui 60 non ho i totali; 0 diversi |
| `ra_own` | 50 | 22 uguali, 28 fermati |
| `gen_mix`, `b_gr`, `e_std` | corse non finite, fermate dal tempo | nessun diverso fra quelli stampati, tranne B1 |

- Tempi: 6 circuiti grandi (512 processi su un vettore, 256 per 16 bit, sommatore da 256, 32 scritture a posizione calcolata): 10 secondi al massimo.
- Le correzioni della quinta lettura che ho riprovato: la NOTE sui cicli, anche con `define` e più file, tiene; `left_alone` (vettori divisi scritti con `=`) tiene; `EXPRSTMT` e `MOSTSETBITP1` danno 0 differenze.
- Numeri dei documenti: 5.228 righe, 2.168 di prove e banco, 1.460 / 620 / 198 / 647, 4.304 casi noti, 55 generatori: tornano.

**NON verificato:**
- l'elenco intero dei casi noti e le corse lunghe (vietati qui), quindi nemmeno le mie correzioni contro quell'elenco: solo 32 casi noti e circa 95 circuiti a caso;
- `n1` con `--public-flat-rw`: il mio banco non ha finito nel tempo dato;
- quanto sono comuni A1, M1 e M2 nel codice vero: non l'ho contato;
- in `gen_mix` una parte dei circuiti fa cadere Verilator (`V3Broken`), quindi lì non c'è un confronto;
- la parte "cross-cutting", i file di ChiBench dal posto 4.000 in poi (mai aperti), chip interi, un simulatore diverso da Verilator.
