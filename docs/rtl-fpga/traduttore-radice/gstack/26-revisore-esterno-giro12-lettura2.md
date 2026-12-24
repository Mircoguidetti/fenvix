> **Seconda lettura del giro 12 (24/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `1502b58d`. Ogni rilievo è stato rifatto da chi scrive il codice. Corretti nel commit `60e0f115`, tranne i registri con una parte fatta da un `assign` (M3 di A, M4 di B) e il messaggio "loop" su una porta di clock dentro un vettore (B3 di A): si fermano con un messaggio, non danno valori sbagliati, e sono scritti fra i limiti del piano (sezione 3). La correzione deve ancora passare da revisori nuovi (terza lettura). I file citati in `/tmp/rev_g12p2_b/` sono in `lab/rtl-fpga/traduttore-radice/casi/round12/pass2/` (`reviewer_b/`, `tools_b/`).

# Revisione esterna giro 12, secondo passaggio, revisore B (24/12/2026, codice `1502b58d`)

## Verdetto: **NON PULITO**

0 critici, **1 alto**, 4 medi, 2 bassi.

- **Nessun valore sbagliato in silenzio** nei 4.375 circuiti a caso confrontati (su 5.316 scritti) e nei 140 a mano confrontati (su 160): nessuno è diverso da tutti e quattro i Verilator.
- **L'alto è il tempo**: un vettore di bit che si accendono e spengono uno per uno (interruzioni, tabella di occupato, coda di istruzioni) tiene il traduttore occupato per minuti.
- **L'ultima modifica non è tutta giusta**: ferma con un motivo falso codice normale che prima passava ed era giusto (M1), e i NOTE nuovi sulle liste sbagliano in due direzioni (M2).

| N. | Voto | Rilievo | Circuito |
| --- | --- | --- | --- |
| A1 | **ALTO** | Tempo che cresce con il cubo dei bit (e oltre): vettore di 1.024 bit 525 s, matrice di età 32x32 512 s, coda da 64 posti 138 s. Per la regola del progetto (60 s, poi 240 s) è "lento", cioè prova non superata | `A1_pending_vector_1024.sv`, `A1b_age_matrix_32.sv`, `A1c`, `A1d` |
| M1 | MEDIO, **regressione** | Tabella riempita in `if`/`else` e letta con un indice nello stesso `always_comb`: fermata come "latch", ma il latch non c'è. Il codice di prima (`312ce890`) la traduceva giusta | `M1_table_if_else.sv`, `M1b_table_reversed.sv` |
| M2 | MEDIO | NOTE sulle liste di segnali (nuovo): manca in tre forme dove `-O0` è diverso; esce a torto quando i file sono più di uno | `M2a`, `M2b`, `M2c`, `M2d_two_files/` |
| M3 | MEDIO | NOTE falsi su codice comunissimo: `q[i*8 +: 8]`, `q[i]` di un vettore a due dimensioni, memoria scritta in un processo con reset asincrono. Un NOTE falso nasconde al giudice una differenza vera | `M3a`, `M3b`, `M3c`, `M3d`/`M3e` |
| M4 | MEDIO | Fermati i registri con una parte fatta da un `assign`: struct con un campo calcolato, `p[0] = d` in una pipeline, registro di stato con bit fissi | `M4a`, `M4b`, `M4c`, `M4d` |
| B1 | BASSO | RAM di latch con abilitazione per byte: "driven by 2 processes", falso (resto di M1 del giro 12: corretto solo per indirizzi costanti) | `B1_latch_ram_bytes.sv` |
| B2 | BASSO | `for (i = 0; i < n; i++)` con `n` di 4 bit e `repeat (n)`: fermati come "number of rounds is not constant" anche se i giri sono al massimo 15 e 7 | `B2_for_with_limit.sv`, `B2b_repeat.sv` |

## Cosa ho verificato / cosa NON ho verificato

**Verificato.** "Uguale" = le uscite del circuito tradotto (calcolate dal programma `jd.py` del revisore, non da `bench.py`) uguali a **quattro** Verilator: di serie, `-O0`, `-O3`, `--public-flat-rw`; 3 semi da 200 colpi (300 a mano).
Per ogni differenza ho controllato anche che il NOTE parli **di quell'uscita** (`Netlist.explained`). I generatori `n_*` sono nuovi.

| Generatore | Che cosa scrive | Circuiti | Uguali (con un NOTE) | Due risposte con NOTE giusto | Due risposte senza NOTE giusto | Diversi da tutti e quattro | Fermati | Rifiutati da Verilator |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `n_arr` | array scritti a pezzi da più processi, latch, più clock | 664 | 488 (13) | 5 | 0 | 0 | 171 (135 per M4) | 0 |
| `n_arr2` | array scritti e riletti con `=`, copiati interi, su clock derivati | 692 | 652 (162) | 34 | 0 | 0 | 6 | 0 |
| `n_clk` | alberi di clock e reset, fino a 3 clock | 1.120 | 1.035 (217) | 73 | 0 | 0 | 12 | 0 |
| `n_cpu` | pipeline con FIFO, ALU, registri, stati, interfacce | 256 | 256 (75) | 0 | 0 | 0 | 0 | 0 |
| `n_half` | variabili scritte a metà, cicli con `break`/`continue`/`disable`, funzioni | 600 | 558 (128) | 0 | 0 | 0 | 11 | 31 |
| `n_init` | prima valutazione, liste di segnali, `initial` | 480 | 405 (199) | 64 | **11** (*) | 0 | 0 | 0 |
| `n_tab` | tabelle riempite su ogni percorso | 696 | 263 (65) | 0 | 0 | 0 | **433** (M1) | 0 |
| `n_wide` | valori da 1 a 300 bit | 808 | 531 (483) | 0 | 0 | 0 | 0 | 277 |
| **Totale** | | **5.316** | **4.188** | **176** | **11** | **0** | **633** | **308** |

- I rifiutati da Verilator sono quasi tutti forme non ammesse scritte dai miei generatori.
- (*) Le 11 di `n_init` sono tutte M2: le ho guardate una per una.
- Le "due risposte con NOTE" di `n_arr` e `n_arr2` hanno tutte il NOTE sull'ordine dei processi; in molte il traduttore segue solo il Verilator con `--public-flat-rw`, come dice la regola R5 (ne ho aperta una: è una corsa vera); quasi tutte quelle di `n_clk` sono processi che partono prima del primo fronte (limite dichiarato).
- **A mano**: 263 file. Con il giudice a quattro Verilator ne sono passati 160 (cartelle a, b, g, i, j, k, o): 135 uguali, 4 due risposte con NOTE, 1 senza NOTE (M2), 17 fermati, 3 rifiutati da Verilator. Gli altri servono a misurare il tempo o a ridurre i rilievi.
  Stili provati: FIFO (anche a due clock), arbitri, CPU, banchi di registri, predittori, cache, ROB, code, UART, SPI, I2C, porte di clock, mux di clock, divisori, contatori a onda, reset di ogni tipo, latch, UDP, tre stati, `wor`, interfacce anche in array, struct, union, `bind`, `defparam`, asserzioni.
- **Prima e dopo l'ultima modifica**, solo traduzione, stessi semi: 1.590 circuiti di nove generatori (`tools/st2.py`, `tools/cmpst.py`). Fermati in più: 42 su 200 di `n_tab` (tutti M1: rifatti con il codice di prima, 42 su 42 uguali ai quattro Verilator) e 50 su 150 di `glat`, dove i tre che ho letto sono fermate giuste.
- **Difese provate:** ogni rilievo è stato confrontato con la sezione 3 e la regola R5 del piano. Non ho contato i limiti scritti lì (struct non impacchettate, anelli di logica, memoria scritta prima del primo fronte, prima valutazione).

**NON verificato.** Registri e memorie interne con il giudice a quattro (guarda solo le uscite). `known.py`, `fuzz.py` e `mutants.py` interi. Chip interi, file di altri, ChiBench (mai aperto).
Il motore e `abbassa.py` fuori da `check.py`. Ingressi che cambiano insieme al clock o che partono da 1. Le altre 47 fermate nuove di `glat`. Il vettore da 2.048 bit.

---

## A1 (ALTO): minuti su quattro righe di Verilog

```verilog
module vb #(parameter N=1024)(input clk, rst_n, input [N-1:0] set, clr, output logic [N-1:0] busy);
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) busy <= 0;
    else for (int i=0;i<N;i++) begin if (set[i]) busy[i] <= 1; if (clr[i]) busy[i] <= 0; end
endmodule
```

`python3 -I ../tools/tr.py FILE` (solo traduzione, senza confronto):

| Circuito | Tempo del traduttore | Verilator |
| --- | --- | --- |
| vettore da 128 / 192 / 256 / 512 / **1.024** bit | 1,7 / 4,7 / 9,4 / 73 / **525 s** | 0,1 s |
| matrice di età (arbitro "il più vecchio vince") 8 / 12 / 16 / 20 / 24 / **32** richieste | 0,5 / 3,4 / 12,7 / 40 / 83 / **512 s** | 0,1-0,3 s |
| coda di istruzioni 16 / 32 / **64** posti (`A1c`) | 1,0 / 7,6 / **138 s** | 0,2 s |
| controllore di interruzioni 256 / **512** sorgenti (`A1d`) | 22 / **140 s** | 0,2 s |

Memoria: 751 MB per 512 bit. Con la regola del progetto (`check.apart`: 60 s, poi 240 s e 6 GB, `tools/apart.py`):
```
A1_pending_vector_1024.sv ('slow', 'more than 240 s', 300.3)
A1b_age_matrix_32.sv ('slow', 'more than 240 s', 300.3)
```
I tempi sono presi con uno, due o tre altri miei processi in corso, su una macchina usata anche da altri: l'ordine di grandezza conta, non il secondo.

**Difesa provata.** Il piano dà 30 minuti a un chip intero, non a quattro righe. Un controllore di interruzioni RISC-V (PLIC) arriva a 1.023 sorgenti (a memoria, non ho riaperto la specifica) e una matrice di età da 32 è normale in un processore. Se il vettore è scritto senza ciclo sui bit (`v[a] <= 1`, 256 bit) il tempo è 0,1 s: il problema è la catena di scritture bit per bit.

**Causa.** `graph.py:120` (`extract`) e `graph.py:143-146` (`inner`): ogni scrittura di un bit taglia in due tutta la catena di scelte già fatta e la ripercorre; in più a ogni livello `sum(... self.nodes[before:])` riconta **tutti** i nodi nati sotto. Nel profilo della matrice da 12, 6,5 s su 7,2 stanno lì.

**Correzione.** (1) Provata in una copia (`fix/front/graph.py`): fermare il conto al secondo nodo. Stesso numero di operazioni, 256 bit 9,4 -> 2,6 s, 512 bit 73 -> 22 s, matrice da 24 83 -> 42 s. Non basta: cresce ancora con il cubo.
(2) Tenere un vettore scritto a pezzi costanti come elenco di pezzi in `State` e fare `merge` pezzo per pezzo, invece di tagliare ogni volta il vettore intero.

## M1 (MEDIO, regressione dell'ultima modifica): fermato codice giusto che prima passava

```verilog
module M1(input clk, input s, input [7:0] a, b, input i, output logic [7:0] y);
  logic [7:0] t [0:1];
  always_comb begin if (s) begin t[0] = a; t[1] = b; end else begin t[0] = b; t[1] = a; end y = t[i]; end
endmodule
```
```
$ python3 -I check.py M1_table_if_else.sv M1 - clk=2          # 1502b58d
FERMATO: line 2: a latch that is read and then written again in the same process (M1.y depends on how many times it runs)
$ (stesso comando, codice 312ce890)
| 0 differenze (0 registers, 0 memories, 19 operations, 100% of the bits moved)
```
Ogni elemento è scritto su tutti e due i rami: non c'è nessun latch e niente dipende da quante volte gira. Se la lettura `t[i]` sta fuori dall'`always_comb` passa. Con un `case` al posto dell'`if`, o un ciclo che gira l'ordine (`M1b`), si ferma lo stesso.
Quanto pesa: 42 circuiti su 200 di `n_tab` passavano e ora no; i risultati di prima erano giusti in 42 casi su 42.

**Lo stesso difetto c'era già, più stretto.** `n_tab` scrive solo tabelle riempite su ogni percorso, senza latch: ora ne ferma 433 su 696 (62%); prima, su 200, se ne fermavano già 81 (76 con "a loop of logic without a register"). Il più piccolo cambia un elemento prima di leggere: `t[1] = t[1] + t[0]; y = t[i];` (`M1c_table_changed.sv`).

**Causa.** `execute.py:114`: `if var in state.array_now: self.halfway.add(var)` segna l'array come "scritto solo su alcuni percorsi" quando `all_written` non riconosce la scrittura completa, e `all_written` guarda un percorso alla volta: due rami completi non li mette insieme. Poi `netlist.py:441-458` (`check_again`) confronta la prima e la seconda esecuzione, non riesce a dimostrare che sono uguali e si ferma.

**Correzione.** In `State.merge` (`execute.py`): se tutti e due i rami hanno scritto tutto l'array, unire i valori elemento per elemento, così l'array risulta completo. Una riga sola in `check_again` (togliere le foglie con `g.never(self.reached(x, {i}, {}))`), provata in una copia, sistema `M1` e `M1b` ma solo 15 dei 42.

## M2 (MEDIO): il NOTE nuovo sulle liste manca dove serve ed esce dove non serve

**Manca.** Stessa forma del rilievo M2 del giro 12, ma il ramo scelto è una costante:
```verilog
  wire bypass = 1'b1;
  always @(bypass) if (bypass) y = 4'd6; else y = a;
  always @(posedge clk) r <= y + a;
```
```
$ python3 -I check.py M2a_list_constant_branch.sv M2a - clk=2
| 0 differenze (1 registers, 0 memories, 2 operations, 66% of the bits moved)            <- nessun NOTE
$ FRONT_PLAIN=all python3 -I check.py M2a_list_constant_branch.sv M2a - clk=2
DUE RISPOSTE SENZA AVVISO: DIFFERENZA tick 0: output y: ours 0x6, Verilator 0x0 / DIFFERENZA tick 1: output r: ours 0xe, Verilator 0x8 (598 in all)
```
`y` vale sempre 6 con Verilator di serie e sempre 0 con `-O0`. Manca anche con la lista dentro una macro (`M2c`: `DUE RISPOSTE SENZA AVVISO`, 278 differenze) e con una costante insieme a un segnale (`M2b`, `always @(bypass or a)`: diverso finché `a` resta a 0;
`check.py` non lo vede neanche con `FRONT_PLAIN=all`, il mio giudice sì). `n_init` ne ha trovati 11 su 480 circuiti.

**Esce a torto.** Due file, tutti e due con un `always` alla riga 3, colonna 3:
```
$ python3 -I check.py M2d_two_files/one.sv,M2d_two_files/two.sv two - clk=2
| 0 differenze (...; NOTE a process with a list of signals that never change: Verilator takes it for plain logic, the standard and Verilator with -O0 do not: line 3, ...)
```
Il processo è `always @(a or b or s) y = s ? a : b;`, con la lista completa. E il contrario: con `m1.sv,m2.sv` il NOTE giusto sparisce (`DUE RISPOSTE SENZA AVVISO`, 240 differenze). In un progetto con molti file la coincidenza è facile.

**Difesa provata.** Il traduttore dà i valori di Verilator di serie, e la forma è rara: per questo resta MEDIO, come al giro 12.

**Causa.** `tree.py:51-60` (`listed`): di `loc` legge riga e colonna ma butta via la prima parte, che dice **quale file**, e prova tutti i file in ordine; cerca la parola `always` nel testo, quindi una macro non la trova. `netlist.py:135`: chiede `p.runner.reads` non vuoto (con il ramo costante è vuoto) e nessun nome della lista fra quelli letti (con `bypass or a` uno c'è).

**Correzione.** Usare il codice del file che c'è in `loc`. Togliere la condizione su `reads`. Dare il NOTE quando nella lista scritta c'è un segnale costante e il sorgente del processo legge un nome che nella lista non c'è. Se la lista non si riesce a leggere (macro), dire il NOTE lo stesso con "lista non letta".

## M3 (MEDIO): NOTE falsi sulle forme più comuni, che nascondono differenze vere

```
$ python3 -I check.py M3b_byte_index.sv M3b - clk=2        # input [1:0] i; reg [31:0] q; q[i*8 +: 8] <= d;
| 0 differenze (...; NOTE line 3: bits that may be written past the end of a vector, ...)
$ python3 -I check.py M3c_packed_index.sv M3c - clk=2      # logic [3:0][7:0] q; q[i] <= d; assign z = q[i];
| 0 differenze (...; NOTE line 3: ... written past the end of a vector; NOTE line 4: ... read past the end of a vector, ...)
$ python3 -I check.py M3a_memory_under_reset.sv M3a - clk=2  # if (!rst_n) n <= 0; else if (we) begin m[a] <= d; n <= n + 1; end
| 0 differenze (...; NOTE a process that an input starts, ... it may see the old value of the wire: M3a.a at line 4, M3a.d at line 4, ...)
```
- `i*8` vale al massimo 24 e 24 + 8 = 32: oltre la fine non si va mai. Lo stesso con `line[{ix,5'd0} +: 32]` (una riga di cache).
- Nel terzo, quando parte per il reset il processo non legge né `a` né `d`. Esce su ogni FIFO che scrive la memoria nel processo dei puntatori (`hand/a/fifo_flush.sv`) e su ogni memoria di riga (`hand/t/conv.sv`).

**Perché conta.** Il giudice accetta una differenza se c'è un NOTE che tocca quell'uscita. `M3d` ed `M3e` hanno lo stesso difetto di M2 e cambiano solo nel modo di scrivere un byte:
```
M3d (q[i*8 +: 8] <= d)      VERILATOR HA DUE RISPOSTE: ... output o: ours 0x6, Verilator 0x0 (300 in all; NOTE line 6: bits that may be written past the end of a vector)
M3e (case (i) 0: q[7:0]..)  DUE RISPOSTE SENZA AVVISO: ... output o: ours 0x6, Verilator 0x0 (300 in all)
```
Il primo non conta come errore, il secondo sì: il NOTE falso ha coperto quello che mancava.

**Causa.** `execute.py:489-491` (`furthest`) e la riga uguale in `select`: usano la larghezza dell'indice (5 bit = 31), non il valore più grande che può avere (24). `netlist.py:154-160` (`blind`): di una scrittura in memoria guarda indirizzo e dato anche quando, con il reset attivo, la condizione è 0.

**Correzione.** Una funzione "valore massimo" di un nodo (costante, `concat` con zeri in fondo, estensione, prodotto per una costante). In `blind` saltare le scritture la cui condizione, con i fatti noti, vale 0.

## M4 (MEDIO): registro con una parte fatta da un `assign`

```
$ python3 -I check.py M4a_struct_one_field_assign.sv M4a - clk=2
FERMATO: M4a.s: written both on a clock edge and by a combinational process
```
Il circuito è una struct con `valid` e `data` scritti con il clock e `assign s.par = ^s.data;`. Uguale per `assign p[0] = d;` con `p[i+1] <= p[i]` (pipeline, `M4b` array, `M4d` vettore) e per un registro di stato con bit fissi (`M4c`). I bit scritti dai due processi sono diversi, la forma è legale e i quattro Verilator la compilano.
Se gli stadi sono moduli (`hand/b/pipe_mod.sv`) passa. In `n_arr` sono 135 fermati su 664.
**Difesa provata.** La fermata è onesta e dice il motivo; ma la sezione 3 del piano non la elenca, e la sezione 4 dice solo che "non si confronta".
**Causa.** `netlist.py:92` (`self.mixed`) guarda la variabile intera, non i bit. **Correzione.** Usare i pezzi già scritti in `runner.writes`: "misto" solo se i bit si toccano; gli altri si leggono da chi li scrive.

## B1, B2 (BASSI)

- **B1** `always_latch if (clk & we[0]) m[a][7:0] = d[7:0]; always_latch if (clk & we[1]) m[a][15:8] = d[15:8];` -> `FERMATO: latram.m: bits 0 to 15 are driven by 2 processes`. Nessun bit ha due scrittori. `execute.py:478`: con un indirizzo che cambia `note` segna tutto l'array; le corsie (`lanes`) nuove ci sono già ma `netlist.py` (`cuts`) non le usa.
- **B2** `for (int i=0;i<n;i++) c += d[i];` con `input [3:0] n` -> `FERMATO: line 2: a loop whose number of rounds is not constant`. I giri sono al massimo 15: `execute.py` (`LOOPTEST`) non vede che `16 < n` è falso. Molti sintetizzatori lo rifiutano, per questo è basso.

## File

- `findings/`: un circuito per rilievo. `hand/`: circuiti a mano. `logs/`: esiti. `rnd/`: circuiti a caso non uguali.
- `tools/`: generatori nuovi `n_arr`, `n_arr2`, `n_half`, `n_wide`, `n_init`, `n_clk`, `n_cpu`, `n_tab`; `fuzz3.py` (quattro Verilator, più il controllo che il NOTE parli dell'uscita), `hand.py`, `tr.py` (tempo e NOTE), `st2.py`/`cmpst.py` (prima e dopo), `apart.py`.
- `old/`: codice di `312ce890`. `fix/`: le due correzioni provate.
