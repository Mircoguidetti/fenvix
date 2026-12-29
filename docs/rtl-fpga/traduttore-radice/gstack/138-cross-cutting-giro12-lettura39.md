> **Trentanovesima lettura del giro 12 (29/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il lettore, sul codice `9dc934da`. I rilievi sono corretti dopo questa lettura, o scritti come limiti (`CONSEGNA.md`, cause 310-318).

NON PULITO — CRITICO 0, ALTO 2, MEDIO 2, BASSO 5, AVVISO 0

# Lettore C (cross-cutting), trentanovesima lettura del giro 12

**In una riga:** il traduttore non ha dato nessun valore sbagliato su nessun circuito che ho scritto (griglie, crossbar, FIFO, FP a mano, quantizzazione, DMA, mesh, più clock...). I due ALTI sono tutti e due nel **giudice**: scusa uno sbaglio nostro in due modi, su circuiti di tre-sei righe.

| N. | Voto | Che cosa | Prova | Dove |
| --- | --- | --- | --- | --- |
| A1 | ALTO | Una nota che nomina il registro e dice "only with public variables" (o "only with -O0") fa scusare uno sbaglio vero: esito `two answers` | `findings/q/e1.sv`, `e2.sv` | `check.py:166`, secondo pezzo di `hidden` |
| A2 | ALTO | Se la traduzione sbagliata legge tutta fuori dal vettore, il giudice dice "0 differenze", esito `same`, e dà la colpa al C++ di Verilator | `findings/q/f1.sv`, `f4.sv` | `check.py:102-104`, `bench.py:776` |
| M1 | MEDIO | `check.py FILE TOP -` senza clock si ferma su una griglia con il clock spento da una variabile metà registro e metà filo; con `clk=2` passa | `findings/l/l1.sv`, `l2.sv`, `b/mx6.sv` | `netlist.py:2405` (`clocks_of`) |
| M2 | MEDIO | Array di registri a posti fissi oltre 65.536 bit (griglia 48x48 da 32 bit, linea di ritardo 17 x 4.096): fermata non scritta nel piano, con un motivo che non si capisce | `findings/l/acc.sv`, `h/grid48.sv`, `h/line.sv` | `netlist.py:1425-1427` |
| B1 | BASSO | Nota falsa "an index with more bits than it needs" con `int'(p)`, anche in un arbitro round-robin | `findings/o/ar4.sv`, `u1.sv` | `standard.py`, `span` |
| B2 | BASSO | Nota falsa "a word of a vector that is read before it is written" | `findings/m/s4.sv`, `q/e1.sv` | `cxx.py:307` |
| B3 | BASSO | Nota falsa `life-post` quando la logica sta tutta in un `always_comb` | `findings/t/m3.sv` contro `m4.sv` | `netlist.py`, `again` in `all_remarks` |
| B4 | BASSO | `known.tsv`: 5 righe nuove aspettano `stop`, ma oggi passano | `round12/pass37`: c8, q2, q3, q4, u3_12 | `casi/known.tsv` |
| B5 | BASSO | Documenti: un numero riscritto nel posto sbagliato, file che mancano dall'elenco | vedi sotto | `CONSEGNA.md` riga 100, `LEGGIMI.md` |

Tutti i comandi partono dopo `source /tmp/rev_g39_c/env.sh`. T = `/tmp/rev_g39_c/tools`, F = `/tmp/rev_g39_c/findings`.

## A1 (ALTO). Il giudice scusa uno sbaglio nostro se una nota nomina quel registro
Circuito (`q/e1.sv`): una linea di ritardo di byte in un vettore solo, con il primo posto fatto da un `assign`; a fine blocco entra un segno.
```
logic [15:0][7:0] p; logic [11:0] n; assign p[0]=in;
always_ff @(posedge clk) if (rst) n<=0; else n<=n+1;
for (genvar i=0;i<15;i++) always_ff @(posedge clk) p[i+1] <= n==12'd4000 ? 8'hff : p[i];
always_ff @(posedge clk) q<=p[15];
```
`T/wrong.py` cambia un numero nell'albero che legge il traduttore (4000 diventa 4001) e lascia stare il C++ di Verilator. È uno sbaglio nostro.
```
python3 -I $T/wrong.py $F/q/e1.sv clk=2 "12'hfa0" "12'hfa1"
e1 ... | two answers | DIFFERENZA tick 1: register e1.p: ours 0x0, Verilator 0xffffffffffffffffffffffffffffff00 (260 in all; NOTE line 3: a word of a vector that is read before it is written ... (only with public variables))
```
- Con `FRONT_PLAIN=all` è uguale. `two answers` non è fra gli esiti di `FAILED`, quindi conta come buono.
- Lo sbaglio è vero: `T/long.py`, le due reti dall'inizio, danno `q` diverso ai tick 4002 e 4017.
- Il giudice lo sapeva: la differenza l'ha trovata (260 volte) e `proof.differ` contiene il registro.
- **Causa:** il secondo pezzo di `hidden` dice "nascosto" per ogni registro o uscita che una nota nomina, se la nota riguarda solo modelli diversi da quello del cliente. Poi basta che il modello del cliente, in tre corse da 150 tick dall'inizio, non mostri niente: ogni sbaglio che si vede solo in uno stato raro (un contatore, un indirizzo) è scusato.
- C'era già nel commit di prima (`base/`), non è nato con l'ultimo diff. `unseen.py` non lo può vedere: chiama il banco e non `check.compared`, quindi non passa da questa scusa.
- Trovato con sbagli a caso nell'albero (`T/inj2.py`), su `c110.sv`, seme 5.
- **Correzione provata:** in quel pezzo non scusare i nomi che stanno in `limits.proof.differ`. Con questa, `e1`, `e2` e `c110` danno `different`, e `e1`, `e2` senza sbaglio restano `same`. Non l'ho provata sui casi noti: da rifare su quelli con `two answers`.

## A2 (ALTO). Una traduzione che legge fuori dal vettore passa per "0 differenze"
Circuito (`q/f1.sv`):
```
module f1(input clk, input [23:0] d, input v, output logic [7:0] q, output logic [7:0] n);
always_ff @(posedge clk) begin if (v) q<=d[15:8]; n<=n+d[7:0]; end endmodule
```
Senza sbaglio: `same`, `proved for all the states`, nessuna nota. Con la posizione letta 24 invece di 8:
```
python3 -I $T/wrong.py $F/q/f1.sv clk=2 "5'h8" "5'h18"
f1 ... | same | 0 differenze (... proved 3 of 4, NOT PROVED f1.q, 2 limits all tried; 179 values that the C++ of Verilator does not define, or gets wrong (Runner.junk); NOTE line 1: bits that are read past the end of a vector)
```
- `q` è sbagliato a ogni tick, l'esito è `same`. Uguale con `FRONT_PLAIN=all`. `f4.sv` (un bus da 160 bit, `d[63:32]`): lo stesso.
- Per lo standard e per ogni Verilator `d[15:8]` ha un valore solo. La frase "the C++ of Verilator does not define" qui è falsa.
- **Causa:** quali valori "non sono definiti" lo decide una seconda traduzione **nostra** (`translation(True, ...)`). Se la nostra lettura è sbagliata e finisce fuori, è lei stessa a scusarsi. La nota che rende buono l'esito nasce dallo stesso sbaglio.
- **Limite, detto chiaro:** il testo dice `NOT PROVED f1.q`, ma senza un perché, e l'esito è quello buono. Lo conto ALTO perché succede su un circuito piccolo e normale. Se la posizione sbagliata esce solo in parte (17, 20) il giudice lo vede.
- **Come si può correggere:** (non provato) prima di chiamare "non definito" un valore, chiederlo a Verilator: due modelli con numeri sporchi diversi in memoria devono dare due valori diversi lì. Se danno lo stesso, la differenza è nostra. In più, `said()` dovrebbe separare "trovato diverso" (`differ`) da "non dimostrato" (`open`).

## M1 (MEDIO). Senza il clock scritto, la forma nuova di `mixed.py` si ferma ancora
`l/l1.sv` (griglia 4x4 in un modulo, ogni colonna con il suo clock spento dal bit di validità) e `l/l2.sv`, `b/mx6.sv`:
```
python3 -I check.py $F/l/l1.sv l1 -          FERMATO: l1.vl: written both on a clock edge and by a combinational process
python3 -I check.py $F/l/l1.sv l1 - clk=2    0 differenze (37 registers ... proved for all the states)
```
- **Causa:** `clocks_of` fa `Netlist(tree, {})`, non `made(tree, {})`: cerca i clock prima di dividere la variabile. Lo usano anche `other_simulator.py`, `unseen.py` e gli elenchi senza clock, quindi queste griglie contano come fermate.
- **Correzione provata:** `made(tree, {})` in quella riga: `l1`, `l2`, `c8` e `q4` danno 0 differenze.

## M2 (MEDIO). Griglie e linee di ritardo oltre 65.536 bit si fermano
```
acc.sv     logic [31:0] s [46][46], s[i][j] <= ... + a[i]*b[j]    Stop: array of 2116 x 32 bits written in too many ways
accs.sv    lo stesso 45 x 45                                      passa, 0,8 s
acci.sv    46 x 46 in un vettore impacchettato                    passa
grid48.sv  griglia 48 x 48 con somme da 32 bit                    Stop: array of 2352 x 32 bits written in too many ways
line.sv    17 stadi da 4.096 bit                                  Stop; con un registro per stadio (line3.sv) passa in 0,1 s
```
- Per un chip AI 64 x 64 è una misura normale. Il piano (sezione 3) parla di 65.536 bit solo per le tabelle costanti; "memoria scritta a pezzi in troppi modi" non dice né il limite né che vale per dei registri. La causa 304 dice che le griglie "ora si leggono", senza il limite.
- **Come si può correggere:** se tutte le posizioni sono fisse, tenere registri separati anche sopra il limite. Almeno: scrivere il limite nel piano e nel messaggio, con il consiglio del vettore impacchettato.

## Bassi
- **B1.** `g[int'(p)] <= x` con `p` di 2 bit e `g` di 4: la nota dice che la scrittura può finire oltre, e non può. Lo stesso con `(int'(p)+i)%N` (arbitro round-robin, `ar1`-`ar6`), con `& 3`, e dentro `if (i<4)`. Senza `int'` la nota non c'è. Causa: `span` non conosce il nodo `CASTWRAP`. Correzione provata: aggiungerlo a `("EXTEND", "EXTENDS", "SIGNED", "UNSIGNED")`; le 15 note false provate spariscono e le due vere (`w1.sv`, `w2.sv`) restano.
- **B2.** `s4.sv`: una funzione che dà una `struct` di 100 bit (somma e riporto), chiamata in un ciclo. La parola letta sporca viene riscritta subito dopo. Con `FRONT_PLAIN=all` e la memoria sporca: 0 differenze, dimostrato. Lo stesso in `e1.sv` ("only with public variables"). Non è solo un fastidio: è questa nota falsa che apre A1.
- **B3.** `m3.sv` e `m4.sv` sono lo stesso circuito (vittima di una cache, PLRU a 128 vie). Se il calcolo di `h` e quello di `vic` stanno nello stesso `always_comb`, esce la nota "a register written with <= and read again in a loop" su `pl`, che il ciclo non legge. Diviso in due `always_comb`, la nota non c'è.
- **B4.** Le cinque righe, rifatte come sono scritte (anche con `FRONT_PLAIN=all`), danno "0 differenze". `known.py` le darebbe come esiti inattesi, quindi la corsa non può essere a zero. Vanno cambiate in `same`.
- **B5.** `CONSEGNA.md` riga 100 dice "I casi noti ora sono 35.426" dopo la trentaseiesima lettura: è il numero di dopo la trentottesima (riga 109); l'elenco del commit prima ne aveva 34.307. `LEGGIMI.md` non nomina `mixed.py` e `position.py` fra i file del traduttore, né `proof.py` e `solver.py` fra quelli del giudice.

## Cosa ho verificato / cosa NON ho verificato
**Verificato**
- 133 circuiti miei salvati in `findings/` (alcuni sono varianti di misura). Nessun valore sbagliato e nessun giudice rotto. Le forme: matrici sistoliche in un modulo, con istanze e con struct; somme ad albero, Booth e CSA; FP16, BF16 e FP32 a mano; quantizzazione, softmax, tabelle; buffer a due banchi, DMA con crediti, FIFO asincrona, crossbar con interfacce, anello, mesh 3x3; coda di scheduling, registri vettoriali da 512 bit, CSR con byte enable; clock spenti, divisi e scambiati, scan; CRC, ECC, CORDIC, FFT, ordinamento.
- Fermati, e scritti nel piano: `inout`, `$readmemh`, struct non impacchettate, un processo che scrive e legge pezzi dello stesso array, latch e filo in giro nello stesso vettore.
- `mixed.py`: 640 circuiti a caso (`T/mixgen.py`, `T/mixfast.py`), ognuno scritto in due modi, con una variabile mista e con due variabili. 544 tradotti: stessi valori per 2.000 tick in tutti; 96 si fermano in tutti e due i modi. In 6 la forma mista ha una nota in più (sempre quella di B2) e nessuna in meno: nessuna nota persa. Ho lasciato fuori dal confronto le note sui bit oltre la larghezza, che dipendono dal C++ di ogni circuito.
- 439 sbagli messi apposta (`T/inj.py` nella rete, `T/inj2.py` nell'albero). Quelli che cambiano qualcosa sono visti (`different` o `unwarned`), tranne: `c110` (A1), `ll_shift_bits` (è la forma di A2), `wi_edge_function` (il testo dice `NOT PROVED`, con la nota) e `w_n_lt` (l'uscita non cambia mai: falso allarme del mio programma).
- Icarus: dei circuiti che riesce a leggere, nessuna differenza. La maggior parte dei miei non li legge.
- Tempi: `scale` lineare su una griglia con un clock spento per cella, da 8 a 24 per lato (secondi di processore, traduzione + avvisi): 2,8, 10,7, 23,8; memoria 128, 441, 991 MB. Le altre prove di `t/` e `p/` sotto i 5 s, tranne `p7` (tabella da 256 posti con una funzione costante lunga: 37 s e 1,9 GB; il piano dice già che questa forma costa).
- Documenti: le righe di codice della tabella del piano sono giuste, una per una; le 81 famiglie di `scale.py` anche; i casi noti sono 35.426.

**NON verificato**
- Le correzioni di A1, M1 e B1 le ho provate solo sui circuiti qui sopra, non sui casi noti. Ho rimesso il codice com'era.
- "50 circuiti noti che si fermavano ora passano" (causa 304): dal confronto dei due elenchi ne vedo 43 (42 uguali, 1 con due risposte); gli altri 7 non li ho cercati.
- Griglie da 64 x 64 con istanze: non provate; dai numeri sopra verrebbero circa 7 GB. È un conto, non una misura.
- Non ho rifatto il confronto fra il codice di prima e quello di oggi: `base/` da sola non parte (le manca `calendario`).
- La cartella `tmp/` è rimasta piena (3,8 GB in tutto): il comando per svuotarla è stato bloccato.
