> **Quarantacinquesima lettura del giro 12 (30/12/2026): pulita per questo lettore.** Rapporto salvato così come l'ha scritto il lettore, sul codice `6f59f27c`. I rilievi sono corretti dopo questa lettura (`CONSEGNA.md`, cause 352-356).

PULITO — CRITICO 0, ALTO 0, MEDIO 0, BASSO 3, AVVISO 0

# Quarantacinquesima lettura, lettore C (il cliente che disegna chip AI)

Codice: commit 6f59f27c. Nessun valore sbagliato, nessun crollo, nessuna fermata fuori dalla sezione 3 del piano, nessuno sbaglio messo apposta che il giudice abbia scusato, nessun tempo di minuti che sia colpa del traduttore.
Restano tre avvisi di troppo. Tutti e tre c'erano già nella versione prima (`base/`): non sono nati con l'ultima correzione.

| N. | Voto | Che cosa | Circuiti |
| --- | --- | --- | --- |
| B1 | BASSO | Avviso falso "an index with more bits than it needs: a write past the end..." su una riduzione ad albero, un PLRU o una compattazione scritti in una **funzione** (`for (int l=4; l>0; l=l>>1) for (int i=0; i<l; i++) f[i] ^= s[i+l];`) | `findings/B1/n1.sv` (n1a, n1c, n1d), `n2.sv` (n2b-n2f) |
| B2 | BASSO | Avviso falso "bits that are read past the end of a vector" sul conteggio degli zeri con un `while` protetto (`while (k<14 && !r[13-k]) k++;`) | `findings/B2/n3.sv` (n3a, n3b) |
| B3 | BASSO | Avviso falso sul segno perso con `32'(w)` di un vettore già di 32 bit dentro un'espressione (`32'(w) < 32'sd5`) | `findings/B3/h3.sv` (h3c, h3d) |

## B1. Riduzioni scritte in una funzione

```
function automatic logic [7:0][7:0] f(input logic [7:0][7:0] s); f='0;
 for (int l=4;l>0;l=l>>1) for (int i=0;i<l;i++) f[i]^=s[i+l]; endfunction
```
Comando: `FRONT_PLAIN=all python3 -I check.py findings/B1/n2.sv n2c -`
Esce: `0 differenze (... proved for all the states; NOTE an index with more bits than it needs: a write past the end goes to another element for Verilator and here, for the standard it does nothing: line 3)`.
`i` va da 0 a 3 su 8 posti: la scrittura non esce mai. Tutti i modelli di Verilator danno il nostro valore.

Dove esce e dove no:
- Esce in una funzione: albero dei massimi (n1c, n1d), PLRU con `n = 2*n+1+w` (n1a), passo che raddoppia (n2d), contatore `k++` (n2f), array normale (n2e).
- Non esce con lo stesso codice in un `always_comb` o `always_ff` (n1b, n1e), né in una funzione con un ciclo a triangolo (`j<=i`, n2a) o con `if (s[i]) begin f[k]=1; k++; end` (n2g).

Punto: `Runner.wraps`, `execute.py` da riga 690. La mia lettura del codice, non provata con una correzione: quando Verilator srotola il ciclo della funzione l'indice diventa un numero, `here` resta vuoto e nessuna delle prove che tolgono l'avviso viene fatta.
Come correggere: se l'indice è già un numero, cercare quanto valeva prima del taglio (nel giro srotolato è un numero anche lui). È della stessa famiglia del falso già scritto `srt[i ^ j] = t` in una funzione, ma qui l'indice è la variabile del ciclo e basta: è il modo più comune di scrivere una riduzione.

## B2. Zeri contati con un `while` protetto

`int k; k=0; while (k<14 && !r[13-k]) k++;` con `logic [14:0] r`.
Comando: `FRONT_PLAIN=all python3 -I check.py findings/B2/n3.sv n3a -` → `0 differenze (... proved for all the states ...; NOTE line 1: bits that are read past the end of a vector)`.
Quando `k` vale 14 la prima parte è falsa: per lo standard `&&` non guarda la seconda, e comunque `0 && x` è 0. Il valore è lo stesso. Con `while (y<16 && !r[15-y])` e `y` di 5 bit (n3c), o con un `for` (n3d), l'avviso non esce. Si trova nei sommatori in virgola mobile (`t3.sv`, modulo `fpl`).
Come correggere: nel giro in cui la guardia è già 0, saltare la lettura.

## B3. `32'(w)` di un vettore già di 32 bit, in un'espressione

`logic signed [3:0][7:0] w; y<=32'(w)<32'sd5; z<=w[1];` → NOTE "Verilator has forgotten it". Qui non l'ha dimenticato: il nostro valore è uguale a quello di Icarus (`other_simulator.py`: `same`).
Con `40'(w)` nello stesso posto (h3a, h3b) l'avviso non esce, ed è giusto. Se l'elemento è letto **prima** (`z<=w[1]; y<=32'(w)<32'sd5;`, `c/h2.sv`) l'avviso serve: Icarus dà 1, Verilator e noi 0.
Punto: `standard.py`, `unsigned_` (1941). `right` riconosce il segno tenuto solo dal nodo `EXTENDS`, che con la stessa larghezza non c'è. L'ultima correzione ha tolto solo il caso `t <= 32'(w)`.

## Osservazione, non contata

Se il clock arriva in un campo di una struct, in un bit di un vettore o in un elemento di un array (`cr.clk`, `ck[0]`, `clk[1]`; `c/s1.sv`) il circuito è giusto e provato. L'avviso però dice "resets that are active when high: they have to start from 0 (cr)": per un cliente quello è il clock, non un reset. Il consiglio (partire da 0) è giusto, la parola no.

Il giudice (non il traduttore) su qualche circuito piccolo ha preso più di due minuti di orologio, con la macchina carica (carico 11-13 su 4 processori): `e1_shft` 177 s, `al` a 8 corsie 168 s, il router `b1_noc` 129 s. L'esito è arrivato sempre, uguale. Non ho misurato i secondi di processore, quindi non lo conto come rilievo.

## Cosa ho verificato / cosa NON ho verificato

Verificato:
- **Circuiti miei:** 164 giudizi diversi con `FRONT_PLAIN=all`, tutti "0 differenze", quasi tutti provati per tutti gli stati. Uno è una piastra intera con due clock, FIFO, banchi con arbitro, griglia 3x3 con clock spento e contatori (`c/chip.sv`): 95 registri, 14 memorie, 0 differenze (lì la prova dice "too long").
- **Che cosa coprono:** alberi ricorsivi, griglie sistoliche (anche con i bordi nella stessa variabile), int4/int8/bf16/fp8/fp16, requantizzazione, arrotondamenti, fma, tabelle, formati sparsi, istogrammi e scritture sparse, DMA e descrittori, banchi, router, anello, crediti, coda HBM, matrice d'età, ECC, CRC, decodifica dei comandi, scoreboard, ROB, coda d'emissione, rinomina, PLRU, TCAM, CSR, contatori, scan, TAP, MISR, clock spenti, divisi e scelti, catene di reset, latch, FIFO fra due clock.
- **Stili:** classi con funzioni statiche, `bind`, `let`, tipi come parametri, tabelle di struct nei package, union, interfacce in fila, riferimenti a istanze, macro, `defparam`, `casex`, task, vettori alla rovescia, `do while`, `break`, `return`.
- **Il codice nuovo** (`element_part`, `after`): un generatore mio, `tools/gen_wr.py`, con sette forme di riga (struct, vettore piatto, indici al contrario o spostati, segno) e array a due indici. 210 circuiti tradotti nei due modi (`test_lanes.py`): uguali. 64 circuiti contro Verilator, 50 dei quali con `FRONT_WIDE=4`: tutti uguali. Altri 7 scritti a mano (`c/u1.sv`): uguali.
- **Generatori vostri con semi nuovi:** `lanes` 14 uguali; `ties` 14, senza errori (dove Verilator dà due risposte l'avviso c'è).
- **Sbagli messi apposta** (`misread.py`): 18 circuiti miei, 72 sbagli: 42 visti, 25 che non cambiano niente, 5 fermate, nessuno scusato.
- **Tempi** su circa 45 forme a due o tre misure. Griglia 32x32 di istanze: 52 s di processore e 1,1 GB. Griglia 128x128 di registri: 16-17 s. 32 righe da 4.096 bit, crossbar da 64 porte, ordinatore da 128 corsie: pochi secondi.
- **Fermate viste**, tutte già nella sezione 3: `.prev` su un `enum`, struct non impacchettata scritta con `'{...}`, `=` e `<=` sullo stesso vettore, catena di clock dentro un vettore, array sopra 262.144 parole per scritture (`gr1` a 64x64, `m3` a 64).
- **Un avviso solo per misura** (`c/w1.sv`): le stesse forme a 8 e a 200 posti; dove l'avviso cambia, cambia il ciclo che Verilator tiene, come scritto nel piano.

NON verificato:
- La griglia a stadi di compattazione in righe scelte da un puntatore (`t4.sv`, `rd`) a 256 corsie: a 128 prende 20 s e 677 MB e cresce di 5-6 volte a ogni raddoppio. È "scrive a un posto fra molti possibili", già scritto come lento nella sezione 3, quindi non lo conto.
- `dp` a 64 (`t5.sv`): non finisce, ma è Verilator da solo, senza le nostre opzioni, a non finire in 100 secondi. A 32 passa.
- Il valore per lo standard con un secondo simulatore: Icarus non legge quasi nessuno di questi stili. L'ho usato solo su 17 circuiti piccoli.
- `misread.py` sui circuiti grandi e `unseen.py`: non fatti.
- I giudizi interi sulle misure grandi: lì ho solo tradotto.
- I numeri di `CONSEGNA.md`.

Un `GUASTO` su `b1_noc` (FileNotFoundError) l'ho causato io, cancellando la cartella dei file provvisori mentre girava: rifatto, 0 differenze.

Nota: all'inizio `misread.py`, lanciato su file, ha usato 4 processi (il suo valore di partenza) per alcuni minuti, oltre il limite di 2. L'ho fermato per numero di processo e rifatto con 1.
