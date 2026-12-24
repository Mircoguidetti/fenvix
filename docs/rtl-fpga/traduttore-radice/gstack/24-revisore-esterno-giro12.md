> **Rilievi chiusi (24/12/2026).** Rapporto salvato così come l'ha scritto il revisore, sul codice `312ce890`. Ogni rilievo è stato rifatto da chi scrive il codice: tutti confermati. Corretti nel commit `1502b58d`, ma la seconda lettura (`gstack/26` e `27`) ha trovato che A1 (tabelle con due processi che scrivono) e M2 (lista dentro una macro o con un ramo costante) erano corretti solo in parte: chiusi con il commit `60e0f115`. La correzione deve ancora passare da revisori nuovi. I file citati in `/tmp/rev_g12_b/` sono in `lab/rtl-fpga/traduttore-radice/casi/round12/` (`reviewer_b/`, `tools_b/`).

# Revisione esterna giro 12, revisore B (24/12/2026)

## Verdetto: **NON PULITO**

0 critici, **1 alto**, 3 medi, 0 bassi. Non ho trovato **nessun valore diverso in silenzio** rispetto al Verilator di serie: né nei 4.504 circuiti a caso né nei 179 scritti a mano.
L'alto riguarda il tempo: una dozzina di righe di Verilog normale (una tabella di contatori con il reset) tengono il traduttore occupato per minuti, senza messaggio.

| N. | Voto | Rilievo | Circuito |
| --- | --- | --- | --- |
| A1 | **ALTO** | Il tempo cresce con il quadrato del numero di elementi di un array che non può essere una memoria (per esempio perché ha un reset). Predittore di salti da 8.192 contatori a 2 bit: 260 s; da 16.384: non finisce in 530 s. Nessun messaggio | `findings/a1_branch_predictor.sv` |
| M1 | MEDIO | Un array di fili scritto a bit, o una struct in un array scritta campo per campo con più `assign`, viene fermato con un messaggio **falso** ("driven by 2 processes"). Forma comune, non scritta fra i limiti del piano | `findings/m1_array_bits.sv`, `m1b_struct_fields.sv` |
| M2 | MEDIO | Lista di un `always` fatta di un filo costante: Verilator di serie e `-O0` danno due valori, nessun NOTE, e il giudice dice "0 differenze" | `findings/m2_list_on_constant.sv` |
| M3 | MEDIO | NOTE falso sulla memoria con le abilitazioni di byte (un processo per byte): dice che il valore dipende dall'ordine dei processi, ma nessuno scrive mai gli stessi bit | `findings/m3_byte_lanes.sv` |

Prima di tutto: `source /home/claude/strumenti/ambiente.sh; mkdir -p /tmp/rev_g12_b/tmp; export PYTHONDONTWRITEBYTECODE=1 TMPDIR=/tmp/rev_g12_b/tmp`.
`F` = `/tmp/rev_g12_b/repo/lab/rtl-fpga/traduttore-radice/front`. I comandi si lanciano da `/tmp/rev_g12_b/findings`.

---

## A1 (ALTO): minuti di lavoro su un circuito piccolo

Un predittore di salti: contatori a 2 bit, reset a "01", uno letto e aggiornato a ogni colpo. È una forma che c'è in quasi ogni processore.

```verilog
module bp(input clk, input rst_n, input upd, input taken, input [AW-1:0] uidx, input [AW-1:0] ridx, output pred);
  parameter AW = 13;
  reg [1:0] bht [0:(1<<AW)-1]; integer i;
  always @(posedge clk or negedge rst_n)
    if (!rst_n) for (i = 0; i < (1<<AW); i = i + 1) bht[i] <= 2'b01;
    else if (upd) begin
      if (taken && bht[uidx] != 2'b11) bht[uidx] <= bht[uidx] + 2'b01;
      else if (!taken && bht[uidx] != 2'b00) bht[uidx] <= bht[uidx] - 2'b01;
    end
  assign pred = bht[ridx][1];
endmodule
```

Solo il traduttore, senza il confronto (`python3 -I ../tools/tr.py FILE bp clk=2`):

| Contatori | Bit in tutto | Tempo |
| --- | --- | --- |
| 512 | 1.024 | 0,6 s |
| 1.024 | 2.048 | 2,0 s |
| 2.048 | 4.096 | 8,4 s |
| 4.096 | 8.192 | 31,1 s |
| 8.192 | 16.384 | più di 100 s (fermato da me) |
| 16.384 | 32.768 | **più di 530 s, non finito** (fermato da me) |

Ogni raddoppio costa circa 4 volte. Il limite del traduttore è 65.536 bit, quindi sono ammessi anche 32.768 contatori. Verilator scrive il C++ dello stesso file (8.192) in 0,2 s.

Il giudice sul file da 8.192:
```
$ python3 -I $F/check.py a1_branch_predictor.sv bp - clk=2
a1_branch_predictor.sv | 0 differenze (8194 registers, 0 memories, 81967 operations, 100% of the bits moved)
exit 0 260s
```
I valori sono giusti: il difetto è il tempo. I tempi sono presi con un altro processo mio in corso.

Succede anche senza reset. Con primi contenuti diversi da 0 e due processi che aggiornano la tabella: 2.048 elementi 18 s, 4.096 elementi 77 s (`findings/a1b_two_writers.sv`). L'ha trovato da solo anche il generatore `g_mem`:
seme 1062, memoria 2.048 x 16 con più di 4 indirizzi di scrittura, 47 s con il misuratore acceso.
Un array con reset ma senza "leggi e riscrivi" cresce allo stesso modo ma parte più basso (32 bit x 2.048: 2,5 s).

**Ho provato a smentirlo.** Il piano (sezione 3) mette "memorie grandi con un reset" fra le **fermate**, ma qui non si ferma: lavora per minuti e non dice niente. Il piano dà 30 minuti per un chip intero, non per una dozzina di righe.

**Causa** (misurata con il profilo su 4.096 elementi; il profilo rallenta, contano le proporzioni):
- `netlist.py:451` (`next_value`): per ogni elemento ripassa tutto l'elenco delle scritture. Con il reset sono N scritture per N elementi. 83 s su 195.
- `netlist.py:1083` (`emit`) chiama `g.support(x)` (`graph.py:239`) su ogni registro ripartendo da zero, e il valore letto con un indice che cambia ha N foglie: altro N per N. 105 s su 195.
- `netlist.py:474-476` decide che l'array diventa registri singoli fino a 65.536 bit (`MAX_ARRAY_BITS`), senza guardare quanti elementi sono.

---

## M1 (MEDIO): fermata con un motivo falso su una forma comune

```verilog
  wire [1:0] x [0:1];
  generate for (i = 0; i < 2; i = i + 1) for (j = 0; j < 2; j = j + 1) assign x[i][j] = a[i] & b[j]; endgenerate
```
```
$ python3 -I $F/check.py m1_array_bits.sv m1 - clk=2
m1_array_bits.sv FERMATO: m1.x: bits 2 to 3 are driven by 2 processes
$ python3 -I $F/check.py m1b_struct_fields.sv f1 - clk=2          # assign p[i].v = ...; assign p[i].d = ...;
m1b_struct_fields.sv FERMATO: f1.p: bits 4 to 4 are driven by 2 processes
```
Nessun bit ha due scrittori: ogni `assign` ne scrive altri. Chi legge il messaggio cerca nel suo chip un errore che non c'è.
Moltiplicatori ad array, crossbar e pipeline di struct si scrivono così. La forma non è fra le fermate della sezione 3 del piano. Fermarsi è onesto (per questo non è più di MEDIO), il motivo no.

**Causa:** `execute.py`, `assign`, ramo `ARRAYSEL`: `self.note(var, v * s.width, s.width)` segna come scritto **tutto l'elemento** anche quando la posizione dentro l'elemento è costante e nota (`at`). Poi `netlist.py:339-349` (`drivers`, `cuts`) vede due padroni.

---

## M2 (MEDIO): due risposte di Verilator senza NOTE, e il giudice non le vede

```verilog
module n4(input clk, input [3:0] a, output reg [3:0] y, output reg [3:0] r);
  wire bypass = 1'b0;
  always @(bypass) if (bypass) y = a; else y = ~a;     // vecchia lista che dimentica `a`
  always @(posedge clk) r <= y;
endmodule
```
```
$ python3 -I $F/check.py m2_list_on_constant.sv n4 - clk=2
m2_list_on_constant.sv | 0 differenze (1 registers, 0 memories, 2 operations, 100% of the bits moved)
$ python3 -I ../tools/three.py m2_list_on_constant.sv n4 clk=2
n4 NONOTE moved 8 regs 1 mem 0 t 0.1 {'O0': 'seed 1 y tick 0: ours 0xe O0 0x0'} notes 0
```
Con a = 0, 3, 5, 9 l'uscita `y` è: Verilator di serie 15, 12, 10, 6; `--public-flat-rw` 15, 12, 10, 6; **`-O0` 0, 0, 0, 0**. Il traduttore dà i valori di serie, quindi chi usa le opzioni normali non perde niente: per questo è MEDIO.
Nel circuito a caso `g_ev` seme 1187 la stessa forma aveva solo il NOTE "resets that are active when high", che non è il motivo vero.

**Ho provato a smentirlo.** Se la costante arriva dal modulo di sopra (`.en(1'b1)`) o da un parametro nella lista, i tre modelli sono d'accordo. Il difetto c'è solo con il filo costante dentro lo stesso modulo.

**Causa:**
- Verilator di serie sostituisce la costante e il processo diventa logica semplice prima dell'albero `active`; con `-O0` resta "parte quando cambia" e non parte mai. In `netlist.py:159` arriva già come logica, quindi `notes()` (`netlist.py:112`) non può accorgersene.
- `check.py:113-114`: quando i valori sono uguali si riprova solo il modello del cliente, mai `-O0`.

---

## M3 (MEDIO): NOTE falso sulla memoria più comune

```verilog
  generate for (i = 0; i < 2; i = i + 1) always @(posedge clk) if (we[i]) m[a][8*i +: 8] <= d[8*i +: 8]; endgenerate
```
```
$ python3 -I $F/check.py m3_byte_lanes.sv m3 - clk=2
m3_byte_lanes.sv | 0 differenze (1 registers, 1 memories, 13 operations; NOTE 1 values that depend on the order that Verilator gives to the processes: m3.m, 100% of the bits moved)
$ python3 -I ../tools/three.py m3_byte_lanes.sv m3 clk=2
m3 same moved 16 regs 1 mem 1 t 0.2  notes 1
```
I processi scrivono byte diversi: nessun ordine può cambiare il risultato, e i tre modelli di Verilator sono uguali. Il NOTE dice il contrario. Se esce su ogni RAM con i byte, chi legge smette di guardare i NOTE veri.

**Causa:** `netlist.py:647` (`clash`): per un array (`self.shape(v).dims`) si risponde "stessi bit" senza guardare quali bit dell'elemento. Uguale in `netlist.py:896` (`hit`). La radice è quella di M1: le scritture negli array si ricordano per elementi interi.

---

## Conti

"Uguale" = le mie uscite uguali a **tre** Verilator: di serie (senza opzioni), `-O0`, `--public-flat-rw`; 3 semi da 200 colpi. "Due risposte" = almeno uno dei tre è diverso da noi e c'è un NOTE.

| Generatore (mio) | Che cosa scrive | Circuiti | Uguali | Due risposte con NOTE | Diversi da tutti e tre | Fermati | Lenti | Senza riferimento |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `g_beh` | codice dentro gli `always`: struct, array, cicli, funzioni, segno, larghezze fino a 128 | 1.120 | 1.076 | 3 | 3 (*) | 0 | 0 | 38 |
| `g_sys` | celle vere collegate a caso: porte di clock, divisori, sincronizzatori, FIFO a due clock, latch, RAM | 672 | 467 | 204 | 0 | 1 | 0 | 0 |
| `g_ev` | liste strane, `iff`, clock e reset fatti dentro, più scrittori, `initial` | 936 | 667 | 58 | 0 | 211 | 0 | 0 |
| `g_quiet` | gerarchia, porte legate a costanti, larghezze fino a 100 | 928 | 528 | 64 | 0 | 321 | 0 | 15 |
| `g_mem` | memorie: porte, byte, struct, reset, due clock | 456 | 347 | 33 | 0 | 75 | 1 (A1) | 0 |
| `g_smp` | asserzioni con azione, `$past`, `$rose`, funzioni che scrivono variabili | 392 | 178 | 1 | 0 | 83 | 0 | 130 |
| **Totale** | | **4.504** | **3.263** | **363** | **3 (*)** | **691** | **1** | **183** |

(*) Semi 26, 1044, 1139: leggono o scrivono oltre la fine di un vettore. È il limite dichiarato (regola R4) e il NOTE c'è con la riga giusta. `check.py` li mette fra "values that the C++ of Verilator does not define". **Non li conto come difetti.**

- **A mano**: 122 circuiti con il mio giudice e `check.py` insieme: 110 uguali, 2 due risposte con NOTE, 8 fermati, 2 senza riferimento. Altri 28 sul tempo zero e i reset costanti contro i tre Verilator: 23 uguali, 1 due risposte con NOTE, 4 fermati. Dieci piccoli per ridurre i rilievi e 19 per il tempo. Sono in `hand/`.
- **Tempo** (`hand/t01`-`t19`): sommatore a 128 bit scritto a bit, moltiplicatore 24 x 24 a porte, AES con 16 S-box, banco di registri 64 x 64 con 4 scritture e 8 letture, matrice di 256 moltiplicatori, contatore a onda di 32 bit, 32 porte di clock: al massimo 12 s con `check.py`. Due dei 19 si fermano con un messaggio (`t03` per M1, `t16` per un anello di logica che fa partire un clock). Solo A1 è lento.
- **`check.py` contro il mio giudice:** sui 122 circuiti a mano, dove li ho lanciati tutti e due, mai "uguale" quando il Verilator **di serie** dava uscite diverse. L'unico punto cieco che ho trovato è `-O0` (M2). Sui circuiti a caso `check.py` è stato lanciato solo su quelli da capire.

## Cosa ho verificato

- Uscite contro Verilator **senza opzioni** (nemmeno `--x-assign 0`, che il giudice del progetto invece usa): nessuna differenza in silenzio, anche con `x` nei `case` e nelle costanti.
- I NOTE delle due risposte: ho diviso per tipo quelle di `g_ev` e `g_sys` (primi semi). In un solo caso il NOTE non era il motivo vero (M2).

## Cosa NON ho verificato

- Registri e memorie interne con il mio giudice: guarda solo le uscite. I registri li ho visti solo tramite `check.py`.
- Chip interi e file di altri. Non ho aperto ChiBench.
- `abbassa.py` e il motore: usati solo dentro `check.py`.
- Ingressi che cambiano insieme al clock o che non partono da 0 (limite dichiarato), ritardi con `--timing`, `--x-initial unique` con un seme a caso.
- Per le 363 "due risposte" ho guardato il tipo del NOTE, non la causa di ognuna.
- I primi tre lanci di `g_sys` (circa 800 circuiti) avevano quasi tutti un errore di sintassi del mio generatore: rifatti dopo la correzione, e non contati. Anche 33 dei 38 "senza riferimento" di `g_beh` e i 130 di `g_smp` sono forme che Verilator non accetta scritte dai miei generatori.
- Il tempo esatto per 16.384 e 32.768 contatori: so solo che il primo supera 530 s.

## File

- `findings/`: un circuito per rilievo.
- `tools/`: `jd.py` (giudice del giro 11, cambiate solo le cartelle), `fuzz3.py` (il mio: tre Verilator insieme), `three.py`, `threes.py`, `both.py`, `tr.py` (tempo del solo traduttore), `st.py`, i sei generatori `g_*.py`.
  Uso: `python3 -I fuzz3.py g_mem 400 1000 200` (generatore, quanti, seme, secondi).
- `hand/`: circuiti a mano. `logs/`: esiti. Il primo giro di `g_beh` (semi 1-48 e 1000-1299) è stato solo stampato: nei conti c'è, nei registri no.
