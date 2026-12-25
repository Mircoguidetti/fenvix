> **Undicesima lettura del giro 12 (25/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `13de50bb`. Ogni rilievo alto è stato rifatto da chi scrive il codice, ed era vero. 1 corretto: il moltiplicatore 32x32 passa da oltre 440 s a 138 s di giudizio, con una traduzione di 11 s; quello che resta è il tempo di Verilator e di g++. 2, 3, 4 e 5 corretti. 6 scritto fra i limiti.

NON PULITO: 0 CRITICO, 1 ALTO, 3 MEDIO, 2 BASSO

Lettore B, undicesima lettura del giro 12. Nessun valore sbagliato in silenzio trovato. Il codice in `repo/` non è stato toccato; le correzioni provate stanno in `tmp/fix/lab/rtl-fpga/traduttore-radice/front`.

| n. | voto | cosa | prova | dove |
|---|---|---|---|---|
| 1 | ALTO | Minuti di tempo su un moltiplicatore 32x32 fatto di sommatori con `generate`: il giudice impiega 440 s e 462 s (2 circuiti, macchina carica), oltre il limite di 240 s; `verilator --cc` da solo 3,1 s | `findings/perf/arrmul.sv`, `dadda.sv`, `arr2_32.sv` | `netlist.py:369`, più i lanci di Verilator con `--public-flat-rw` e `-O0` |
| 2 | MEDIO | Fermata falsa "a loop of logic that goes into another loop or closes a latch" su circuiti senza latch: una catena scritta con `generate` che decide un `if` con dentro una funzione, un ciclo o una variabile locale | `findings/stop/s7.sv`-`s11.sv`, `i4.sv`; 28 su 60 dei circuiti a caso di `gen4` | `netlist.py:1062-1068` |
| 3 | MEDIO | AVVISO falso "bits past the width of a calculation of more than 64 bits" su RAM, FIFO e registri più larghi di 64 bit; fa scusare al giudice le differenze su quelle uscite | `findings/edge/p1.sv`, `p2.sv`, `p4.sv`, `p6.sv` | `cxx.py:141` e `cxx.py:94` |
| 4 | MEDIO | AVVISO falso `life-post` sui registri a scorrimento fatti con un array di più di 64 elementi e un `for`; scusa le differenze in tutti e tre i modelli | `findings/edge/sh66.sv`, `sh640.sv`, `shw.sv` | `execute.py:600` |
| 5 | BASSO | LEGGIMI dice "79 generatori scritti dai revisori", sono 84 | conteggio | `LEGGIMI.md:32` |
| 6 | BASSO | AVVISO "bits that may be written past the end" anche quando l'indice è protetto da `if (i<N)` | `findings/edge/h1.sv` | prudente, non sbagliato nel valore |

Come rifare: `bash tools/run.sh <percorso assoluto del file>` (giudice, `FRONT_PLAIN=all`, cioè anche i modelli normale e `-O0`); `tools/run2.sh` è lo stesso sulla copia corretta.

## 1. ALTO: minuti di tempo su un moltiplicatore a schiera

Circuito: `arrmul.sv`, un sommatore `fa` per bit, 32 righe, collegati con `wire [N:0][2*N:0] s, c`. `dadda.sv`: 32 righe di 64 `fa`. `arr2_32.sv`: la forma da libro con 1.024 celle.

| circuito | giudice, tempo | giudice, CPU | esito |
|---|---|---|---|
| arrmul 32x32 | 440,5 s | 339,8 s | 0 differenze |
| dadda 32 | 462,0 s | 270,5 s | 0 differenze |
| arr2_32 | 234,9 s (con un primo tentativo da 60 s buttato) | 122,4 s | 0 differenze |
| arr2 16x16 | 41,2 s | - | 0 differenze |
| arrmul, solo `verilator --cc` | 3,1 s | 1,9 s | - |

Tempi presi su una macchina carica (carico 6-11 su 4 processori): per questo c'è anche la CPU. I primi due si misurano con `tools/slow.py` (una corsa sola con un limite più alto). Il giudice vero dà 60 s e poi 240 s (sezione 5 del piano), quindi, con questi tempi, li segnerebbe "lento": l'ho dedotto dai tempi, non ho fatto girare `check.apart` su quei due.

Dove va il tempo (CPU, `dadda`, sola traduzione): Verilator 31,0 s, caricamento 0,8, traduzione 31,7, avvisi 39,3.

Cause:
- (a) `netlist.py:369`: `r.common = {v for v, ps in self.makers.items() if len(ps) > 1}` si rifà per ogni processo. Il costo è processi x variabili. Correzione provata: calcolarlo una volta sola dopo `spread()`. La traduzione scende: arrmul 27,0 -> 7,7 s; dadda 31,7 -> 9,9; arr2_32 14,6 -> 5,8; `cells4000.sv` (4.000 porte) 27,9 -> 11,5. Da sola non basta: restano Verilator e gli avvisi.
- (b) il lancio con `--public-flat-rw` scrive alberi enormi (moltiplicatore 16x16: 111 MB di `sched` e 72 MB di `cast`; 20,5 s contro 1,1 s del modello del cliente), e il `cast` di `-O0` costa altri 14,9 s. Consiglio, NON provato: scrivere solo gli alberi che servono e non leggere le parti uguali tre volte.

Vicino, ma sotto il limite: `m1.sv` (memoria dati di una cache, 8 vie x 64 righe x 128 bit con scrittura a byte) 211 s, 109 s di CPU. Ricordare il risultato di `next_value()` per gli array porta la traduzione da 38 a 19,5 s.

## 2. MEDIO: fermata falsa, non c'è nessun latch

`s7.sv` è un sommatore con riporto in `generate` e saturazione con una funzione:
```
for (genvar i=0;i<8;i++) assign c[i+1] = (a[i]&b[i]) | (c[i]&(a[i]^b[i]));
always_comb begin y = a^b^c[7:0]; if (c[8]!=c[7]) y = sat(y); end
```
Uscita: `FERMATO: t.c: a loop of logic that goes into another loop or closes a latch`. Lo stesso per `i4.sv` (`lzc` nello stile di common_cells e `if (!e) n = swap(d[c])`): `FERMATO: t.u.sel_nodes: ...`. Con la catena fuori dalla condizione (`s1`-`s6`) passa.

Causa: `check_loops()` guarda tutti i `self.latches`, e lì ci sono anche le variabili di servizio della funzione, del ciclo o del blocco, che sotto un `if` non sono scritte su ogni strada. Nessuno le legge fuori dal processo, quindi non tengono niente.

La sezione 3 del piano elenca la regola R2b, ma per fili che "chiudono un latch" o entrano in un altro giro. Qui non succede, e il messaggio manda chi legge a cercare un latch che non c'è.

Quanto è frequente: `tools/stops.py gen4 730000001 60`: 28 fermate su 60 circuiti, tutti senza latch (il generatore è mio e cerca questa forma: non è la frequenza nel codice vero).

Correzione provata: togliere dal giro le variabili private di un solo processo, che nessuno legge prima di scriverle o a metà, salvo quelle in `read_latches`. `s7`, `s9`, `s11`, `i4` danno 0 differenze; le fermate scendono a 7 su 60. Su 160 circuiti di `gen4`: 133 uguali, 27 fermati, 0 diversi. Restano fermati i casi con variabili locali del blocco (`s8`, `s10`). La correzione non è stata provata sulla lista nota.

## 3. MEDIO: avviso falso sui valori più larghi di 64 bit

`p4.sv` è una RAM di 72 bit: `if (we) m[a]<=d; q<=m[a];`. `p6.sv` è una FIFO di 73 bit. `p2.sv` è un registro con parità. Tutti danno 0 differenze e l'avviso "bits past the width of a calculation of more than 64 bits, that the C++ of Verilator does not take away" (su p4 "only with public variables"; su p6 anche per il modello del cliente).

Prova che è falso: 1.000.000 di tick a caso in C++, guardando i bit di `q` oltre il 72: sempre 0. `p2` con il modello normale, `-O0`, `-O3`, `--public-flat-rw`; `p4` con `--public-flat-rw -fno-life-post`. Sulla FIFO `p6` questa prova in C++ non l'ho fatta: lì ho le 0 differenze del giudice e la stessa causa nel codice.

Danno (`tools/exp.py`, chiama `explained()`): su `p6` un'eventuale differenza sulle uscite `e`, `f`, `o` verrebbe scusata, con il modello del cliente e con quello pubblico. La stessa FIFO larga 64 (`p6_64.sv`) non scusa niente. Non ho trovato un errore vero coperto così: il danno è possibile, non avvenuto.

Cause in `cxx.py`:
- riga 141: ogni `<<` su 32 bit prende tutto il campo (`(k, 0, FULL[k][1], right)`) anche quando il risultato ci sta. Correzione provata: usare il campo pieno solo se `high << last > FULL[k][1]`. L'avviso sparisce da `p2`; su `p1` e `p6` resta solo quello delle variabili pubbliche.
- riga 94: di una `WORDSEL` si conosce la larghezza dell'ultima parola solo se viene da una variabile, non da un elemento di array: si prendono 32 bit. Correzione consigliata, NON provata.

Non è nato in questa lettura: il codice di `12ba1816` dà lo stesso avviso su `p4` e su `real/ecc.sv`.

## 4. MEDIO: avviso falso `life-post` sui registri a scorrimento lunghi

`for (int i=1;i<66;i++) l0[i] <= l0[i-1];` con `logic [7:0] l0[66]` (una linea di ritardo o un buffer di riga). Sopra i 64 giri Verilator tiene il ciclo e il traduttore scrive: "a register written with <= and read again in a loop that Verilator leaves as a loop: its pass `life-post` may write it at once...".

Prova che è falso su questi circuiti: `sh66`, `sh640`, `shw` (con azzeramento di tutto l'array) in C++, 200.000 tick, 5 modelli (normale, `-O0`, `-O3`, `--public-flat-rw`, `-fno-life-post`): stessa firma delle uscite in tutti e 5, per ogni circuito. Il giudice dà 0 differenze. Motivo nel sorgente di Verilator (`V3Delayed.cpp`, `chooseScheme`): un array non impaccato scritto a elementi dentro un ciclo passa da una coda di scritture, quindi `life-post` non può anticiparlo.

Danno: su `sh66` `explained()` scusa `q` e `r` in tutti e tre i modelli.

Dove: `execute.py:600`. Il commento parla di array piccoli, che Verilator spezza in variabili: lì l'avviso può essere vero, e per i vettori (`r[7-i]`) è vero, come già provato in letture precedenti. Correzione consigliata, NON provata: non darlo per gli array non impaccati che Verilator non spezza.

## 5 e 6. BASSO

- `LEGGIMI.md:32` dice 79 generatori. In `casi/round12/generators/` ci sono 84 file e `len(fuzz.REVIEWERS)` è 84.
- `h1.sv`: `if (i<N) r[i] <= ...` riceve l'avviso sulle scritture oltre la fine, che lì non possono avvenire. Prudente.

## Cosa ho verificato

- Circuiti: 171 file in `findings/` (scritti a mano o salvati dai generatori) e circa 600 a caso da 4 miei generatori (`gen1` codice da ingegnere, `gen2` espressioni, `gen3` 3 clock con fasi, funzioni e task, `gen4` catene che decidono). Circa 200 dei 600 sono passati sulla copia corretta, non sul codice originale.
- Diversi in silenzio: nessuno. I "two answers" usciti da `gen1` avevano tutti un avviso.
- Disegni in stile vero (`findings/real`): aes, fifo asincrona, arbitro, clock gate, sommatore fp, cache, uart, sha256, rob, cordic/fir/divisore, spi, ecc, noc, stream, glitch mux, tlb, booth, cpu. Tutti 0 differenze, anche con `-O0`.
- Riconoscimento automatico dei clock su 6 circuiti: 0 differenze.
- Codice letto: le modifiche `12ba1816..HEAD`, `execute.py`, `tree.py`, `cxx.py`, `moment.py`, `check.py` interi; `netlist.py`, `graph.py`, `bench.py` quasi interi. Le memorie nuove (`grown`, `driven`/`ends`, `join`/`span`): nessun errore trovato leggendo.
- Documenti: righe di `front` (6.114), di prove e banco (2.417), casi noti (5.814) corrispondono al piano.

## Cosa NON ho verificato

- Le correzioni sulla lista nota e sulle corse lunghe del progetto (vietate in questa lettura): prima di tenerle vanno provate lì.
- La correzione (b) del punto 1, quella di riga 94 del punto 3 e quella del punto 4.
- I tempi su una macchina scarica.
- `axi_xbar`: Verilator lo rifiuta per errori miei, quindi non è stato giudicato. Lo stesso per `f4` e `q3`.
- `-O3` solo su circa 50 circuiti a caso e sui circuiti dei punti 3 e 4.
- I file chiusi di ChiBench: mai aperti.
- L'ultima corsa a caso (`gen1` da 701000000, copia corretta) l'ho fermata prima della fine, oltre il seme 701000052. Fin lì 3 "two answers", tutti con avviso.
