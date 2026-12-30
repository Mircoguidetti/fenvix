> **Quarantunesima lettura del giro 12 (30/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il lettore, sul codice `b4ae973a`. I rilievi sono corretti dopo questa lettura (`CONSEGNA.md`, cause 327-332).

NON PULITO — CRITICO 0, ALTO 1, MEDIO 1, BASSO 2, AVVISO 0

Lettore C, quarantunesima lettura. Codice: `b4ae973a`. Nessun valore sbagliato trovato, nessuno sbaglio nostro scusato dal giudice.

| N. | Voto | Che cosa | Circuito | Dove |
| --- | --- | --- | --- | --- |
| C1 | ALTO (tempo e memoria) | La griglia di calcolo con l'`if` dentro i cicli, scritta con array **impacchettati** (`logic [63:0][63:0][31:0] s`), costa ancora con il quadrato: a 64x64 più di 86 s di processore e più di 3,6 GB, e non aveva finito. Lo stesso circuito con array normali: circa 18 s e 198 MB. La causa 321 è chiusa solo per gli array normali | `tempo_packed.sv` | `execute.py`, `Values.copy` (188) e `State.copy` (200) |
| C2 | MEDIO (fermata falsa, non scritta nella sezione 3) | Un processo per colonna che scrive `g[(p + n) % 4][k]` (la matrice delle concessioni di un crossbar a turno): "bits 1 to 1 are driven by 2 processes". L'indice non può uscire. Con 5 righe al posto di 4 passa | `s8.sv`, `s9.sv`, `s1.sv`, `g02.sv`, `st/a6.sv`, `st/b2.sv` | `graph.py`, `_steady` (565) |
| C3 | BASSO (avviso falso) | "a write past the end goes to another element" su una catena a triangolo (`logic [7:0] sa [0:i]`) e su un albero di somme fatto con `generate`: gli indici sono numeri e stanno tutti dentro | `n1.sv`, `n6.sv`, `p6.sv` | `standard.py`, `cuts` (1927) e `fitting` (2245) |
| C4 | BASSO (avviso falso) | "`life-post` may write it at once, and the next round reads the new value" su un contatore per corsia da 65 corsie in su: il giro dopo legge un altro elemento, quindi il valore nuovo non lo legge nessuno | `lp1.sv`, `lp2.sv` | `netlist.py`, 242 e 252 |

I circuiti sono in `/tmp/rev_g41_c/findings/`, gli strumenti in `/tmp/rev_g41_c/tools/`.

## C1. ALTO: griglia impacchettata con gli `if` dentro i cicli

Circuito (`tempo_packed.sv`, N = 64):

```
logic [N-1:0][N-1:0][7:0] h, k; logic [N-1:0][N-1:0][31:0] s;
always_ff @(posedge clk or negedge rst_n) for (int r=0;r<N;r++) for (int c=0;c<N;c++)
  if (!rst_n) begin h[r][c] <= 0; k[r][c] <= 0; s[r][c] <= 0; end
  else begin if (ld) k[r][c] <= ...; if (en) begin h[r][c] <= ...; s[r][c] <= ...; end end
```

Comando: `tools/tr.py FILE TOP` (solo traduzione e avvisi, senza giudice). "Ricerca dei clock" e "traduzione" sono due passate dello stesso lavoro.

| Forma | Lato | Ricerca dei clock | Traduzione | Avvisi | Memoria |
| --- | --- | --- | --- | --- | --- |
| impacchettata, `if` dentro | 32 | 2,2 s | 2,6 s | 2,4 s | 332 MB |
| impacchettata, `if` dentro | 44 | 7,0 s | 7,7 s | 6,9 s | 1.030 MB |
| impacchettata, `if` dentro | 52 | 14,0 s | 14,7 s | 16,0 s | 1.913 MB |
| impacchettata, `if` dentro | 64 | fermata da me | non finita dopo 86 s di processore in tutto | - | più di 3.600 MB; con un tetto di 3,5 GB si rompe ("Cannot allocate memory") |
| array normali, `if` dentro (`tempo_unpacked.sv`) | 64 | 5,5 s | 11,7 s | 1,1 s | 198 MB |
| impacchettata, `if` fuori dai cicli (`tempo_outside.sv`) | 64 | 3,4 s | 3,9 s | 2,6 s | 164 MB |

Tempi presi con la macchina quasi libera, tranne la riga del lato 64 impacchettato (macchina carica: lì contano i secondi di processore e la memoria). Le righe impacchettate da 32 a 52 vengono da `tools/fam.py pgrid N`, che è lo stesso testo di `tempo_packed.sv`. Dai lati 44 e 52, a 64 mi aspetto circa 100 s e 4,4 GB: è una stima, non una misura.

Seconda prova, con il programma del progetto: `scale.py`, sulla sua famiglia "a grid of accumulators in one loop, with the `if` of the reset inside", dove ho cambiato solo la dichiarazione dei tre array (`tools/scale_q.py`):

```
ok   unpacked | 512: 1.6 s; 1024: 2.5 s; 2048: 6.3 s
SLOW packed translation notes | 512: 2.1 s and 0.9 s; 1024: 4.3 s and 1.6 s; 2048: 14.7 s and 6.0 s
```

**Perché è un difetto e non un limite già scritto.** La sezione 3 del piano parla di un vettore scritto "un bit alla volta con una condizione per ogni bit". Qui si scrivono parole intere con la stessa condizione per tutte, e il piano dice che le griglie 64x64 da 32 bit si leggono. La causa però è vicina a quella: se si decide che è lo stesso limite, il voto scende e va corretta la frase del piano. Non è nato con l'ultima correzione: il codice di prima ha gli stessi tempi e la stessa memoria (lato 44: 7,0, 8,1 e 6,9 s, 1.030 MB).

**Causa** (letta nel codice, non misurata con un profilo). A ogni `if`, `State.copy` chiama `Values.copy`, che chiede tutti i valori e quindi ricostruisce il vettore intero. Con 4.096 celle sono 4.096 vettori fatti di sempre più pezzi.

**Come correggere:** tenere i pezzi che aspettano in una lista che i due rami dell'`if` hanno in comune, come fanno `Log` e `Segment` per gli array normali. Aggiungere a `scale.py` la famiglia con gli array impacchettati. Non ho provato la correzione.

## C2. MEDIO: fermata su `g[(p + n) % 4][k]`

`s8.sv`:

```
module s8 (input logic clk, input logic [3:0][1:0] p, input logic [3:0] v, output logic [3:0][3:0] g);
  for (genvar k = 0; k < 4; k++) always_comb begin for (int n = 0; n < 4; n++) g[n][k] = 0; if (v[k]) g[(p[k] + 1) % 4][k] = 1; end
endmodule
```

`python3 -I check.py s8.sv s8 - clk=2` dice: `FERMATO: s8.g: bits 1 to 1 are driven by 2 processes`.
Con il clock (`s9.sv`): `written by more than one process on the same edge (the order is not defined)`.

Non è vero in nessuno dei due casi: `% 4` dà sempre da 0 a 3, e ogni processo scrive solo la sua colonna. Passano `2'(p + n)` (`s3.sv`), 5 righe (`s5.sv`) e l'array normale (`s10.sv`). Si ferma solo l'array impacchettato con un numero di righe potenza di 2, cioè la forma più comune di un arbitro a turno. La sezione 3 scrive la fermata solo per un indice che può andare oltre la fine.

**Causa:** Verilator scrive `% 4` come una maschera (`x & 12`, dopo aver moltiplicato per 4), e `_steady` non conosce `and`.

**Correzione provata nella mia copia** (poi tolta), prima della riga `if op == "extract" and numbers[0] == 0`:

```
if op == "and" and any(self.value(x) for x in args): c = next(v for v in map(self.value, args) if v); return c & -c, 0
```

Con questa riga `s8`, `s9`, `s1` e `g02` (un crossbar con interfacce) passano: 0 differenze, dimostrati per tutti gli stati. Non ho rifatto i casi noti con la correzione.

## C3. BASSO: avviso falso su catene a triangolo e alberi di somme

`n1.sv` è il ritardo a scala che sta davanti a ogni matrice sistolica:

```
for (genvar i = 0; i < 4; i++) begin : sk
  logic [7:0] sa [0:i];  assign sa[0] = a[i];
  for (genvar k = 1; k <= i; k++) begin : d always_ff @(posedge clk) if (en) sa[k] <= sa[k-1]; end
```

Avviso: `an index with more bits than it needs: a write past the end goes to another element ... line 6`. `k` va da 1 a `i` e l'array ha `i+1` posti: nessuna scrittura esce. Con N = 2 o 3 l'avviso non c'è. Lo stesso avviso esce sull'albero di somme (`n6.sv` riga 5, `p6.sv` riga 3).

**Causa** (vista stampando quello che riceve `fitting`): tutti i giri dei due `generate` hanno lo stesso posto nel testo. Per la copia con 2 posti l'albero ha l'indice 1; fra i numeri del testo c'è anche il 3 della copia più grande, e 3 tagliato a 1 bit fa 1. Le due copie vengono scambiate.

**Come correggere:** un indice del testo che esce va creduto solo se nessun altro numero dello stesso posto dà lo stesso valore restando dentro, oppure va legato alla sua copia con il nome del blocco `generate`. La prima strada può perdere un avviso vero.

## C4. BASSO: avviso falso su `life-post`

`lp1.sv`: 66 contatori, `for (int o...) if (a[o] || !ov[o]) c[o] <= c[o] + 1;`. Escono due avvisi, `registers of more than 64 bits written in pieces that depend on themselves` e `life-post ... the next round reads the new value: lp1.c`. Il giro dopo legge `c[o+1]`, che nessuno ha ancora scritto. Con `FRONT_PLAIN=all`: 0 differenze e dimostrato per tutti gli stati. Lo stesso per `lp2.sv`, una tabella di validità con un contatore.

Dove l'avviso serve davvero (`lp3.sv`, `c[o] <= c[o-1]`) Verilator dà due risposte e l'avviso è giusto.

**Come correggere:** non dare l'avviso se ogni giro legge solo l'elemento che scrive lui.

## Osservazioni che non sono difetti

- Un crossbar 64x64 con un arbitro a turno per uscita (`xbar`, in `tools/fam.py`): traduzione 16 s, avvisi 67 s, 2,2 GB. Cresce come il numero di incroci, non come il suo quadrato.
- `NOT PROVED: too long` su un circuito piccolo (`p6.sv`, 131 operazioni: un albero di somme e un rotatore scritto in un vettore solo). Il testo lo dice, quindi è un limite dichiarato.

## Cosa ho verificato / cosa NON ho verificato

**Verificato:**

- **Circuiti scritti a mano** nello stile di chip AI, di più gruppi con abitudini diverse: PE e griglie, fp16, bf16 e fp8, softmax con tabelle, memorie con byte, due banchi, FIFO su due clock, router, DMA, scoreboard, controllore di memoria, clock spenti e divisi, scan, BIST, interfacce annidate, `bind`, classi. Circa 110 passati dal giudice con `FRONT_PLAIN=all`: 0 differenze e nessuna rottura, tranne le fermate di C2, due fermate già scritte nel piano (`while` che dipende dai valori, struct non impacchettata) e `lp3.sv`, dove Verilator dà davvero due risposte e l'avviso c'è. Altri circa 40 solo tradotti, guardando avvisi e fermate.
- **Un secondo simulatore** (Icarus 12): provati 15 circuiti; 7 si leggono e non hanno dato differenze, gli altri 8 Icarus non li legge.
- **`Log` e `Segment`, il codice più nuovo:** 105 circuiti a caso con `if`, `case`, `break`, `continue`, funzioni e cicli annidati sugli stessi array, tradotti due volte, con il `Log` vero e con una lista semplice al suo posto. Netlist identiche in tutti e 105. Con uno sbaglio messo apposta nella lista la prova lo vede.
- **Il giudice, con sbagli messi nell'albero:**
  - `misread.py` sui miei circuiti: 28 sbagli che cambiano qualcosa, 28 visti;
  - lo stesso con dieci specie di sbagli mie (`<=` preso per `=`, reset asincrono perso, variabile scritta sbagliata, istruzione uscita dall'`if`, indice di un altro, ecc.): 30 su 30 sui miei circuiti, 25 su 25 su circuiti noti con array sopra 64 parole, 9 su 9 sul primo di prova. Nessuno scusato;
  - su `lp1` e `lp2`, che hanno gli avvisi falsi di C4: 10 visti su 10, quindi quegli avvisi non hanno coperto nessuno sbaglio.
- **Il giudice, con sbagli nella netlist:** `unseen.py` su 10 miei circuiti: 194 visti, 0 non visti, 4 non calcolati, 3 in un registro che nessuno vede.
- **Tempi** di 27 famiglie mie di circuiti grandi: solo quelle con array impacchettati e `if` dentro i cicli crescono con il quadrato (anche `bmat`, 64x64 bit: 28 s e 1,4 GB, ma quello è il limite già scritto).

**NON verificato:**

- Il tempo e la memoria finali di C1 a 64x64: mi sono fermato al tetto di memoria del compito. Per un momento il mio processo l'ha superato (3,6 GB), poi l'ho fermato.
- Le correzioni di C1, C3 e C4: sono proposte, non provate. Quella di C2 è provata solo su quattro circuiti.
- I casi noti interi, le corse lunghe e i generatori del progetto: non rifatti, girano altrove.
- Per un breve tratto `misread.py` ha usato 4 processi al posto di 2; me ne sono accorto e l'ho rifatto con uno.
