> **Quarantasettesima lettura del giro 12 (30/12/2026): NON pulita per questo lettore.** Rapporto salvato così come l'ha scritto il lettore, sul codice `e06e5c23`. I rilievi sono corretti dopo questa lettura (`CONSEGNA.md`, cause 364-367).

NON PULITO: 0 CRITICO, 1 ALTO, 1 MEDIO, 3 BASSO, 0 AVVISO

Lettura 47, lettore C (il cliente che disegna chip per l'AI). Codice `e06e5c23`. Nessun valore sbagliato trovato in silenzio. L'unico ALTO è di memoria e tempo, c'era già prima, e cresce in proporzione al numero delle copie: non è nato con le ultime correzioni. Uno dei tre BASSI invece è nuovo.

| N. | Voto | Che cosa | Circuiti (`findings/`) |
| --- | --- | --- | --- |
| 1 | ALTO | Tabelle scritte con `case` in un modulo ripetuto: gli avvisi caricano l'albero di `-O0` e finiscono la memoria. Una catena AES-128: 20 s e 1 GB; due: 41 s e 2 GB; quattro: `MemoryError` a 3 GB | `f2_aes1.sv`, `f2_aes2.sv`, `f2_aes4.sv` |
| 2 | MEDIO | `misread.py` non prova quasi mai lo sbaglio "l'altro fronte del clock", che il piano dice di provare: lo mette fra quelli "che non cambiano niente" senza aver mai mosso gli ingressi. Il giudice, se glielo si chiede, lo vede | `f5_edge.sv` |
| 3 | BASSO | **Nuovo, nato con le ultime correzioni**: avviso falso "an element of more than 64 bits written with = at a place that is read from the same array" su incroci, alberi di somme e catene scritte con un ciclo | `f1_small.sv`, `f1_xbar.sv`, `f1_tree.sv` |
| 4 | BASSO | Avviso falso "bits that may be read past the end of a vector" (e, in scrittura, "an index with more bits than it needs") quando l'indice è un resto fra `int`, `(int'(p) + i) % N`: il modo solito di scrivere un arbitro a turno | `f3_rr2.sv` |
| 5 | BASSO | Avviso falso "a name used before the declaration of the same block" quando l'argomento di un `let` ha il nome dell'argomento di una funzione di una classe | `f4_let.sv` |

Le misure sono di `tools/tr.py` (traduzione e avvisi, senza il giudice; tempo di processore, memoria massima del processo). La macchina era divisa con altri due lettori. Comandi: `source /tmp/rev_g47_c/env.sh`, poi quello scritto sotto.

## 1. ALTO: la memoria degli avvisi su tabelle `case` ripetute

**Circuito.** `f2_aes1.sv` è una catena AES-128 da un blocco per colpo di clock (la cifratura dei dati verso la memoria). La S-box è un modulo con un `always_comb case (a)` di 256 voci, 20 copie per giro, 10 giri: 200 copie. `f2_aes2.sv` ha due catene, `f2_aes4.sv` quattro (512 bit per colpo).

**Comando e risultato** (`GB=3` è il tetto di 3 GB che usa anche il giudice):

```
GB=3 python3 -I /tmp/rev_g47_c/tools/tr.py 300 findings/f2_aes1.sv
== f2_aes1 ok verilator 1s load 0.0 translate 1.5 notes 18.6 mem 988MB
GB=3 python3 -I /tmp/rev_g47_c/tools/tr.py 500 findings/f2_aes4.sv findings/f2_aes2.sv
== f2_aes4 MemoryError:  after 18s mem 2196MB
== f2_aes2 ok verilator 2s load 0.1 translate 3.3 notes 38.1 mem 1951MB
```

La traduzione da sola costa 1,5 s per catena: il resto sono gli avvisi. Dove va (`tools/mem.py`, una catena):

```
  tree active: file 110 MB, kept 165 MB, 1.5s, peak 396      (albero di -O0)
  tree cast:   file 254 MB, kept 422 MB, 6.3s, peak 981      (albero di -O0)
  doubts 20.4 s     rest of notes 0.9 s
```

Con le opzioni normali Verilator fa del `case` una tabella (albero di 2 MB). Con `-O0` ne fa 256 `if` uno dentro l'altro in ogni copia, e il file è anche pieno di spazi, uno per ogni livello.

**La stessa radice, altre tabelle** (`exp(-x)` a 16 bit, una copia per corsia):

| Voci x corsie | Avvisi | Memoria |
| --- | --- | --- |
| 256 x 128 | 11 s | 0,6 GB |
| 512 x 64 | 11 s | 0,6 GB |
| 1.024 x 32 | 11 s | 0,7 GB |
| 2.048 x 64 | 48 s | 2,7 GB |
| 4.096 x 16 | 25 s, più 18 s di traduzione | 1,9 GB |

L'ultima lascia sul disco, mentre lavora, circa 2 GB di alberi.

**Perché ho provato a smentirmi, e che cosa resta.**
- La stessa S-box scritta come tabella costante (`localparam logic [7:0] T [256]`) costa 5 s e 314 MB: chi incontra il problema può aggirarlo.
- Il giudice su un solo motore (`f2_aes1.sv`) dice `same`, ma in 122 s e 1343 MB, e senza la prova formale ("NOT PROVED: too large"). I file `f2_rom32.sv` e `f2_rom64.sv` non li ho misurati fino in fondo: non contano come prova.
- La versione di prima (`base/`) fa lo stesso: 19 s e 994 MB. Non è una regressione.
- La crescita è in proporzione alle copie, come nelle griglie "con un processo per cella" già scritte nella sezione 3 del piano. Lì però si parla di griglie, non di tabelle. Se il limite si considera lo stesso, il voto scende a MEDIO e basta scriverlo.
- Il tempo di quattro catene non l'ho misurato: si ferma prima per la memoria. Non ho rifatto la prova con 6 GB, il tetto della seconda prova del giudice, perché il mio limite era 3 GB.

**Riga del codice.** `tree.py`, `customer(..., ["-O0"], False)` chiamato da `doubts` (riga 230), e `dumped` (`json.load(h, object_hook=shared)`, riga 91), che legge il file intero, spazi compresi, e tiene ogni nodo di ogni copia.

**Correzione.** Tenere una volta sola le copie uguali dello stesso modulo nell'albero di `-O0`, o leggere quell'albero un modulo alla volta. Ho provato solo la parte facile, togliere gli spazi mentre si legge: il massimo scende da 981 a 842 MB, quindi non basta. In alternativa, scrivere il limite nella sezione 3 con questi numeri.

## 2. MEDIO: `misread.py` non prova lo sbaglio sul fronte del clock

Il piano (sezione 4, `misread.py`) dice che fra gli sbagli messi apposta c'è "l'altro fronte del clock", e che il giudice intero li deve vedere tutti.

**Circuito** (`f5_edge.sv`): `always_ff @(posedge clk) q <= q + d;`, con `negedge` al posto di `posedge` nell'albero che il traduttore legge.

**Comando e risultato:**

```
python3 -I /tmp/rev_g47_c/tools/edge.py findings/f5_edge.sv f5_edge
   together says the same: True | values given to the inputs in 2000 ticks: 0
f5_edge 0 edge -> misread.py: no difference
   the judge, asked all the same: different DIFFERENZA tick 0: register f5_edge.q: ours 0x97, Verilator 0x0 ...
```

Lo stesso su `c/k/k1.sv`, `c/v/v04.sv`, `c/e04.sv`. Con un reset asincrono (`c/f04.sv`, `c/b04.sv`) invece arriva al giudice.

**Perché.** Prima di chiamare il giudice, `misread.py` fa girare insieme il circuito giusto e quello sbagliato (`together`). Gli ingressi cambiano solo su un fronte che tutti e due seguono. Se uno segue solo la salita e l'altro solo la discesa non succede mai: gli ingressi restano a 0 per 2.000 tick, niente si muove, e i due sembrano uguali.

**Che cosa cambia per chi legge.** Sui circuiti noti segnati uguali (`tools/edges.py 95 47`), 10 sbagli di questo tipo: 5 arrivano al giudice, 5 sono messi da parte senza che gli ingressi si siano mai mossi. In un secondo gruppo (`tools/edges2.py 420 48`) ho chiesto al giudice anche quelli messi da parte: 26, di cui 25 `different` e 1 `no witness`, che conta come errore. Quindi il giudice li vede. Quindi i conti in `CONSEGNA.md` (righe 117, 124 e 152: "49", "33" e "96 che non cambiano niente") comprendono anche sbagli mai provati. Il giudice in sé non ha colpa.

**Riga del codice.** `unseen.py`, `together`, riga 121 (`if not times or max(times) == t`) e riga 130 (`return True`).

**Correzione provata.** Alla fine, `return bool(now) or not free`: se gli ingressi non si sono mai mossi non si dice "uguali", e si chiede al giudice. Con questa, `f5_edge`, `k1` ed `e04` danno `different`.

## 3. BASSO, nuovo: avviso falso sugli array di parole larghe scritti in un ciclo

**Circuito** (`f1_small.sv`):

```
logic [127:0] m [4];
always_comb begin m[0] = a; for (int i = 1; i < 4; i++) m[i] = m[i-1] + 128'd1; end
```

**Comando e risultato.** `python3 -I /tmp/rev_g47_c/tools/tr.py 60 findings/f1_*.sv`: con `repo/` l'avviso "an element of more than 64 bits written with = at a place that is read from the same array (`m[m[k].next] = d`)" esce su tutti e tre i circuiti; con `base/` non esce su nessuno. Esce anche in un incrocio 32x32 da 128 bit, in un router e in un compattatore a stadi (`c/d03.sv`, `c/a04.sv`, `c/b03.sv`).

**Perché è falso.** Il posto è solo il contatore del ciclo, che non viene dall'array. Il giudice con `FRONT_PLAIN=all` dice "0 differenze, proved for all the states" su tutti e tre.

**Nasconde uno sbaglio?** Nelle prove fatte no: 42 sbagli messi con `misread.py` nei tre circuiti, nessuno scusato (17 visti, 13 che non cambiano niente, 12 fermati).

**Riga del codice.** `netlist.py`, riga 468, in `moving_place`: `v in self.seen_through(read)`. `seen_through` parte dal contatore, trova il processo che lo scrive, e aggiunge tutto quello che quel processo legge, array compreso.

**Correzione provata.** `self.seen_through(read, exact=True)`: l'avviso sparisce dai tre circuiti e resta sui due veri della lettura 46 (`pass46/reviewer_a/alto/e3.sv`, `e4.sv`). Sparisce anche su `f1_true.sv`, dove il posto passa da una variabile dello stesso processo (`k = m[k][2:0]; m[k] = d;`): lì è giusto, il giudice non trova differenze in nessun modello.

## 4. BASSO: avviso falso con un indice `(int'(p) + i) % N`

**Circuito.** `f3_rr2.sv`: un arbitro in due passi, prima la porta a turno e poi il canale a turno, `rq[p][c]` con `p = 3'((int'(first) + i) % 5)`.

**Comando e risultato.** `python3 -I /tmp/rev_g47_c/tools/tr.py 60 findings/f3_rr2.sv` dà "line 6: bits that may be read past the end of a vector". L'indice non supera mai 4 e le porte sono 5. In scrittura (`g[(s + i) % N] = 1` con `s = $countones(m) % N`, `c/y/ya.sv`) esce anche "an index with more bits than it needs: a write past the end goes to another element".

**Riga del codice.** `graph.py`, `highest`, riga 744: conosce il resto senza segno (`modu`) ma non quello con il segno (`mods`), che è quello che si ottiene con gli `int`. Con pochi bit la prova di tutti i valori lo copre; quando nell'indice entra anche altro, no.

**Correzione provata.** `mods` nella lista della riga 729 e, dopo la riga 744:

```
elif op == "mods" and h[0] < 1 << w - 1 and 0 < (self.value(args[1]) or 0) < 1 << w - 1: r = min(h[0], self.value(args[1]) - 1)
```

Gli avvisi spariscono da `f3_rr2.sv`, `c/a04.sv`, `c/y/ya.sv`, `yb.sv`, `yg.sv`. Restano, per la stessa ragione, con `int'(m) / 342` e `(int'(m) * N) >>> 16` (`c/y/yc.sv`, `yd.sv`, `ye.sv`): lì mancano `divs` e `shrs`. L'avviso non nasconde sbagli nella prova fatta (`c/y/z01.sv`: 12 sbagli, nessuno scusato). C'era già in `base/`.

## 5. BASSO: avviso falso sui nomi con un `let`

**Circuito.** `f4_let.sv`: `let twice(x) = ...` in un modulo, una classe con una funzione che ha un argomento `x`, e un segnale `x` dichiarato dopo il `let`. Esce "a name used before the declaration of the same block, when there is one outside with the same name".

**Riga del codice.** `standard.py`, `scopes`, riga 236: `LET` non è fra i posti che hanno nomi loro, quindi l'argomento del `let` viene preso per il segnale del modulo. In più, riga 226, fra i nomi "di fuori" ci sono anche gli argomenti delle funzioni.

**Correzione provata.** Aggiungere `"LET"` e `"CLASS"` alla lista della riga 236: l'avviso sparisce da `f4_let.sv` e da `c/g01.sv`.

## Cosa ho verificato e trovato giusto

**Circuiti scritti a mano, come li scrive un cliente.** Con pacchetti, interfacce, strutture, `enum`, `generate`, funzioni, parametri. 56 giudicati nelle cinque code (`c/log1.txt` - `log5.txt`) e circa 40 giudicati a parte: nessun valore diverso, nessun blocco. Nelle code: quantizzazione a 64 corsie, sommatori e moltiplicatori in virgola mobile da 16 e 32 bit, `bfloat16`, matrici 16x16 di celle con interfacce, router di rete con canali virtuali, incrocio 32x32 da 128 bit, arbitri, tabelle softmax, memorie a banchi con abilitazioni a byte e ECC, DMA, controllore HBM, compattatori e ordinatori, FIFO fra due clock, clock spenti con un latch, unità vettoriale da 512 bit, Keccak, CRC da 512 bit.
- Le code 1-3 sono state giudicate contro due modelli di Verilator, le code 4 e 5 anche contro `-O0` (`FRONT_PLAIN=all`).
- I circuiti più grandi (allocatore 20x20 a due giri, griglia 32x32 di strutture, rete 2x2 di router, compattatore a 128 corsie, 64 corsie su 64 banchi) sono stati giudicati senza il risolutore (`c/ns.txt`): 0 differenze, ma lì niente è dimostrato.
- Fermate: una sola, `c/k/m6.sv`, un array di due fili in catena letto da un processo con clock che scrive con `=`. Non l'ho contata fra i rilievi: è una forma rara e simile a quelle già scritte nella sezione 3.

**Tempi** (traduzione e avvisi). Quasi tutti sotto i 10 s, anche alle misure grandi: 256 corsie di quantizzazione, somma in virgola mobile ad albero da 256, 1.024 corsie di massimo, vettori da 2.048 bit (22 s, 0,7 GB). I più lenti: coda di 64 posti e 8 uscite scritta con array di bit 68 s e 0,85 GB; allocatore 32x32 a due giri 48 s e 0,5 GB; matrice 32x32 di istanze 30 s e 1 GB; rete 4x4 di router 71 s e 1,4 GB (quattro volte la rete 2x2, quindi cresce con le copie).

**Circuiti a caso, con due generatori miei** (`front/gen_alloc.py`: tabelle e allocatori scritti a posti che cambiano; `front/gen_jmp.py`: cicli lasciati presto su condizioni che tornano). 152 del primo (45 con `FRONT_WIDE=4`): 151 uguali e 1 troppo lento (`c/q/gen_alloc_2000000128.sv`, tradotto in 25 s). 241 del secondo, contro tutti i modelli: 237 uguali, 4 con due risposte di Verilator e l'avviso. Nessuna differenza senza avviso.

**Il giudice con sbagli messi apposta.** `unseen.py` su 7 miei circuiti: 142 visti, 23 che danno lo stesso circuito, 3 non calcolati, 0 non visti. `misread.py` su miei circuiti: nessuno scusato. Uno, su `v04`, è uscito `no witness`: diverso, ma senza un esempio provato; non l'ho approfondito.

**L'avviso vero sulle liste collegate** (lettura 46): 12 forme nuove (`c/k/m1.sv` - `m12.sv`) contro tutti i modelli. Dove Verilator dà due risposte l'avviso c'è sempre (5 su 5).

**Secondo simulatore** (Icarus): 17 circuiti uguali. Quattro diversi, guardati a mano: in due sbaglia Icarus (il segno di un elemento di un vettore di vettori, che per lo standard non c'è; il segno del risultato di una funzione di un pacchetto), gli altri due sono una corsa fra il clock usato come dato e chi lo legge, già scritta fra i casi noti.

## Cosa NON ho verificato

- I casi noti interi, le corse lunghe, i file di ChiBench dal 4.000 in poi (vietati).
- Quattro catene AES con più di 3 GB: né il tempo né la memoria finali.
- Il giudice sui circuiti ingranditi (`c/big/`), tranne tre: degli altri ho misurato solo la traduzione.
- Le correzioni provate (in `front_fix/`, accanto a `front/`): le ho rifatte solo sui circuiti di questo rapporto, non sui casi noti.
- La maggior parte dei miei circuiti non gira su Icarus, che non legge molte forme: lì il confronto con lo standard è solo con Verilator e con gli avvisi.

**Da sapere sulla cartella.** `tmp/` contiene circa 3 GB lasciati da due mie misure interrotte (`front__yr9mll7`, `front_gx9zizqa`): sopra il limite di 1 GB. Non li ho potuti cancellare, il comando mi è stato negato. Si possono buttare.
