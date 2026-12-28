> **Trentaduesima lettura del giro 12 (27/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `bb8dd1ea`. I rilievi sono corretti dopo questa lettura (`CONSEGNA.md`, cause 226-235).

NON PULITO: 0 CRITICO, 4 ALTO, 1 MEDIO, 6 BASSO, 2 AVVISO (a parte)

# Trentaduesima lettura, giro 12: skill gstack `review` completa (lettore a)

Codice letto: `bb8dd1ea`, contro `b0da4982`, cartella `lab/rtl-fpga/traduttore-radice/front`. I file nominati qui stanno in `/tmp/rev_g32_a/findings/`, i programmi in `/tmp/rev_g32_a/tools/`.
Prima di ogni comando: `source /tmp/rev_g32_a/env.sh; export FR`.

| # | Voto | Cosa | Nato con questo diff? | Prova |
| --- | --- | --- | --- | --- |
| 1 | **ALTO** | Un valore di partenza messo con `initial` su un filo guidato dall'uscita di un'istanza, o su un'uscita del circuito: due risposte di Verilator **senza avviso** (causa 214 chiusa a metà) | no, ma la causa 214 dice che è chiuso | `o/o8.sv` |
| 2 | **ALTO** | Un elemento di un array guidato da un'istanza, letto da un `initial`: noi 1, il Verilator normale, `-O3` e con variabili pubbliche 5, solo `-O0` 1; nessun avviso che lo spieghi. **Prima ci si fermava** | **sì** | `b/b2.sv`, `c/c8.sv`, `c/c9.sv` |
| 3 | **ALTO** | Il giudice non vede `>` scambiato con `>=` se un operando è allargato: `addr + len > top` con `len` corto, `rs1 + immediato >= K`, `slti` (causa 217 chiusa a metà) | no | `j/j1.sv`, `j3`, `j16`, `j17` |
| 4 | **ALTO** | Il tetto di passi del giudice è uno solo per tutto il circuito: i primi confronti lo finiscono e gli altri restano senza valori. Un errore che il giudice di prima **vedeva** ora passa | **sì** | `j/k5.sv` |
| 5 | MEDIO | Tempo che cresce con il quadrato: registro scritto un bit alla volta in un `case` completo che rilegge il bit prima. 2.048 bit: 165 s, prima 8 s | **sì** | `time/ffloop*.sv` |
| 6 | BASSO | Avviso falso "signals that never change" su processi il cui segnale cambia | **sì** | `a/a3.sv`, `a20`, `h/h3.sv`, `h4` |
| 7 | BASSO | Avviso falso su `v[~i]` con `wire [0:15] v` e `i` di 4 bit | **sì** | `../tables/x2.txt`, riga 84 |
| 8 | BASSO | Avviso falso su `f[1][n]` protetto da `n < 3` | no | `n/n1.sv`, `n2` |
| 9 | BASSO | Avviso sparito: `i[6:0] < 100 ? f[i] : 0` con `i` di 8 bit | **sì** | `q/q2.sv` |
| 10 | BASSO | Un `for` con un `case` completo che rilegge il bit prima, in logica: ora passa, ma con due avvisi falsi, e a 512 bit prende 40 s | **sì** (prima si fermava) | `f/f7.sv`, `time/part512.sv` |
| 11 | BASSO | Il piano nomina ancora `bench.aimed`, che non c'è più | **sì** | `PIANO.md`, riga 178 |
| A1 | AVVISO | Indice come `n ^ ((n + 1) >> 1)` in un vettore che non parte da 0: manca l'avviso | no | `x/gray.sv` |
| A2 | AVVISO | L'avviso nuovo "per lo standard parte una volta all'inizio" dipende dal numero di bit | è una regola nuova | `r17.sv` contro `w/w4.sv` |

Nessun CRITICO trovato: in nessun circuito il nostro valore è diverso da tutti i modelli di Verilator insieme.

## 1. ALTO: valore di partenza con `initial` su un filo guidato da un'istanza

```
module s(input clk, output logic [3:0] q); always_ff @(posedge clk) q <= q + 1; endmodule
module t(input clk, output [3:0] y); logic [3:0] w; initial w = 4'd2; s u(clk, w); assign y = w; endmodule
```
- `FRONT_PLAIN=all python3 -I check.py .../o/o8.sv t - -`: `DUE RISPOSTE SENZA AVVISO: tick 0: output y: ours 0x0, Verilator 0x2 (300 in all)`. Non torna mai uguale: è un contatore senza reset.
- `tools/models.py`: normale, `-O0`, `-O3`, `-fno-dfg` danno 2, 3, 3, 4; con `--public-flat-rw` (anche con `-O0`) 0, 1, 1, 2.
- Senza avviso anche: `b/b19`, `d/d1`, `d2`, `d3` (`initial` su un'uscita del circuito), `d4` (`output reg [3:0] y = 4'd2`), `d6`, `d13` (`initial w <= 2`), `o/o4` (in un `generate`), `o7`, `o9` (dentro un task). Con `logic [3:0] w = 4'd2` l'avviso c'è (`b18`).
- Il testo dell'avviso dice "with a value where it is declared, **or in an `initial`**", e la causa 214 della consegna dice "Ora c'è l'avviso": per l'`initial` non è vero.
- Nota onesta: per lo standard un filo non può avere insieme un `initial` e un'uscita di istanza. Verilator però li accetta, e la forma con la dichiarazione, che ha lo stesso problema, era già stata votata ALTO.
- **Causa:** `tree.py:240`, `if whole: driven.add(v)`. Quell'`initial` è proprio la scrittura da segnalare, e viene preso per "un altro valore che arriva comunque". Per un'uscita del circuito (`d3`, `d4`) la causa è la riga dopo: nei due alberi la variabile ha lo stesso posto, e il caso si scarta.
- **Correzione provata sulla mia copia (poi tolta):** aggiungere a `driven` solo se nel nostro albero quella scrittura è sulla stessa variabile. `d1`, `d2`, `d6`, `o7`, `o8` prendono l'avviso, `b17` e `o6` restano senza. `d3` resta da fare: lì serve guardare chi scrive la variabile (un `assign` da noi, un processo con clock nell'altro).

## 2. ALTO: elemento di un array guidato da un'istanza, letto da un `initial`

```
module s(output [7:0] q); assign q = 8'd5; endmodule
module t(input clk, output [7:0] y, output reg [7:0] r);
  logic [7:0] m [0:1] = '{8'd1, 8'd2}; s u(m[0]); initial r = m[0]; assign y = m[1]; endmodule
```
- `check.py`: `DUE RISPOSTE SENZA AVVISO: output r: ours 0x1, Verilator 0x5 (300 in all; NOTE an initial that reads a wire that never changes: with -O0 it may run before the wire has its value)`.
- `models.py`: normale, `-O3`, variabili pubbliche, `-fno-dfg`: `r=5`. Solo `-O0`: `r=1`.
- L'avviso che esce dice il contrario di quello che succede: parla di `-O0`, ma siamo noi a dare il valore di `-O0`, contro il modello di riferimento.
- Prima del diff: `FERMATO: t.r: an initial that reads t.m, which is not a register`. Uguale per `c/c8.sv` (somma in un ciclo: 10 invece di 14) e `c/c9.sv`.
- **Causa:** `netlist.py:821`. L'array si toglie da quelli con un valore solo se è guidato **tutto**; se è guidato in parte resta con i valori della dichiarazione anche negli elementi guidati. Per i vettori c'è `unjoined`, per gli array no.
- **Correzione:** mettere anche negli elementi guidati il riferimento al filo, come fa `unjoined`, o fermarsi se un `initial` legge un elemento guidato. In `places_of`, per un array a più dimensioni, il primo bit è `k * w.width`, senza `w.words()`: da sistemare insieme.

## 3. ALTO: il giudice non vede `>` per `>=` con un operando allargato

`tools/spoil.py FILE N` fa il giro intero di `check.judge` con l'N-esimo confronto scambiato (`<` con `<=`, e così via).

| Circuito | Errore messo | Il giudice dice |
| --- | --- | --- |
| `j1`: `bad <= addr + len > top`, `len` di 8 bit, gli altri 32 | `>` diventa `>=` | **uguale** |
| `j3`: `adr = rs1 + {{20{insn[31]}}, insn[31:20]}`, `adr >= 32'h8000_0000 && adr < 32'h8000_1000` | l'uno o l'altro limite | **uguale**, tutti e due |
| `j16`: `$signed(rs1) < $signed(immediato)` (slti) | `<` diventa `<=` | **uguale** |
| `j17`: `{1'b0, acc} + d >= 50000`, `d` di 8 bit | `>=` diventa `>` | **uguale** |
| `j4`: come `j1`, ma `len` di 32 bit | `>` diventa `>=` | diverso (lo vede) |

- Con 5.000 tick al posto di 150 si vedono (`T=5000`: 2 o 3 differenze, la prima ai tick 1570, 4377, 4353): sono errori veri, non circuiti uguali.
- Il giudice di prima non vedeva `j1`, `j17` e il primo limite di `j3`; vedeva invece, con 1 o 2 differenze appena, il secondo limite di `j3` e `j16`.
- La causa 217 porta come esempio proprio `adr + len > top`: è chiusa solo quando le due larghezze sono uguali.
- **Causa:** `bench.py:357` e `bench.py:305`. Il valore a caso si sceglie per l'operando sinistro senza guardare com'è fatto. Se è `{24'b0, len}`, i 24 bit fissi non tornano, `aim` risponde "non si può" e la situazione si butta. Lo stesso con il segno ripetuto.
- **Correzione:** scegliere a caso i valori delle foglie dell'operando più stretto, calcolare quanto vale, e cercare l'altro operando di conseguenza.
- Stesso posto, più debole: un `==` fra due cose che cambiano, **perso** dalla traduzione, non si vede, perché i valori da provare vengono dalla traduzione sbagliata. Provato mettendo 0 al posto di `==`: il `full` di una coda (`j5`), un divisore (`j6`), `j9`, `j18`, `j11` dicono "uguale"; con i valori presi dal circuito giusto (`KEEP=1`) si vedono tutti. La frase del piano "un confronto perso da noi si vede lo stesso" vale solo per i confronti con un numero.

## 4. ALTO: il tetto di passi è in comune

`j/k5.sv`: un ordinamento di 24 valori da 8 bit e, accanto, `assign less = pp + 32'h12345678 < qq;`. L'errore messo è `<` al posto di `<=` in quel confronto (`tools/spoil_last.py`).

| Giudice | Con l'errore | Tempo del circuito giusto |
| --- | --- | --- |
| di prima (`b0da4982`) | **diverso**, dal tick 3, 25 differenze | 2,7 s |
| di oggi | **uguale** (ripetuto due volte) | da 17 a 18 s |
| di oggi, `k6.sv` (lo stesso senza l'ordinamento) | diverso | 1,8 s |

- `tools/order.py` su `k4.sv`, che è lo stesso circuito senza la costante: passi rimasti 0, valori da provare solo per `d`, nessuno per `pp` e `qq`.
- **Causa:** `bench.py:321`. `self.steps` (1.000.000) è uno per tutto il circuito e si spende nell'ordine dei nodi. Finito, `left` è 0 e `aim` risponde subito "va bene" senza aver trovato niente: spariscono anche i valori semplici che il giudice di prima trovava. Nessun messaggio lo dice.
- **Correzione:** fare prima le domande semplici, poi quelle lunghe; oppure un tetto per ogni confronto (il totale diviso per quanti sono); e scrivere nel risultato quando il tetto è finito.

## 5. MEDIO: un tempo nato con la causa 221

`always @(posedge clk) for (i...) case (op) 0: y[i] = a[i]; 1: y[i] = !a[i]; 2: y[i] = i ? y[i-1] ^ a[i] : a[0]; 3: y[i] = 1; endcase`. Solo traduzione, macchina condivisa:

| Bit | 128 | 256 | 512 | 1.024 | 2.048 |
| --- | --- | --- | --- | --- | --- |
| prima | 0,9 s | 1,2 s | 2,0 s | 3,3 s | 8,2 s |
| oggi | 2,0 s | 4,6 s | 18,0 s | 35,4 s | **165 s** |

- **Causa:** `execute.py:470` (`settle_part`). A ogni bit letto si rifanno da capo `support`, `never` e `replace` su tutto quello che c'è sotto (visto con `tools/prof.py`: 3,4 s su 4,3).
- Medio e non alto, perché i minuti arrivano solo a 2.048 bit, che non è codice comune.
- **Correzione:** dopo una risposta "può servire", non rifare la domanda per gli stessi nodi; tenere il risultato di `never` per ogni pezzo di `case` già visto.

## 6-11. BASSI

- **6.** `netlist.py:186` riconosce il processo solo dal posto nella sorgente (`at_once`). Due copie di un modulo, o un task chiamato anche da un `initial`, hanno lo stesso posto. In `a3` la copia `v` ha un segnale che cambia ed è elencata lo stesso (`line 2, line 2`; prima `line 2`). In `h3` basta `initial clear;` e lo stesso task in `always @(w or rst)`. La consegna (causa 215) dice "è esatto, e toglie anche gli avvisi di troppo". Correzione: chiedere anche che i segnali di quella copia non cambino, o guardare la copia nel nome. Ho provato a nascondere una differenza vera con questo avviso (`i/i2.sv`): il giudice la segnala lo stesso, quindi resta basso.
- **7.** Nato con l'aggiunta di `NOT` in `standard.py:2149`. `15 - (~i)` su 4 bit torna sempre giusto. Lo stesso per `(~i) / 3` e `~{c, n}`: 6 righe nuove su 414.
- **8.** `f[1][n]` con `n < 3`: l'avviso resta, con `if` e con `?:`. Con due indici variabili (`f[k][n]`, tutti e due protetti) non c'è.
- **9.** `i[6:0] < 100 ? f[i] : 0`: con `i` da 128 a 227 si legge oltre la fine e l'avviso di prima non c'è più. Per lo standard lì c'è una x, quindi non è un valore sbagliato. Con un `if` non c'era nemmeno prima.
- **10.** `f7.sv` si traduce bene, ma dice "writes in part and then reads as a whole" e "reads before, in the text, it writes it", che lì non sono veri. Tempi: 128 bit 3,3 s, 256 11,3 s, 512 39,8 s.
- **11.** Ora si chiama `bench.Aims`.

## AVVISI

- **A1.** `assign y = v[n ^ ((n + 3'd1) >> 1)];` con `input [0:15] v`. Con `n=7`, `v=16'h0100`: tutti i modelli di Verilator e noi 0. Scrivendo prima l'indice in un filo di 3 bit viene 1. Per lo standard l'indice si calcola con i suoi 3 bit: vale 7, e il bit è 1; anche Icarus dà 1. Nessun avviso. Causa: `same_width` (`standard.py:2154`) non entra in `&`, `|`, `^`. In `tables/x3.txt` mancano 12 avvisi su 19 righe con il valore sbagliato; altri 4 in `x2.txt`, della stessa forma.
- **A2.** `wire [2:0] w = (a + b) - a - b; always @(w) y = c;` ha l'avviso nuovo (`w/w4.sv`). Lo stesso con 8 bit no: `casi/round12/pass31/reviewer_a/q/r/r17.sv`, Icarus 22, noi e Verilator 0, nessun avviso. È già fra le differenze attese di `other_known.tsv`, ma la causa 215 non dice che l'avviso vale solo con pochi bit. Causa: `quiet` in `netlist.py:419` prova tutti i valori.

## La skill gstack `review`

- **Passo 1:** 11 file, 413 righe aggiunte e 126 tolte, letti tutti, più le funzioni che chiamano o sono chiamate. `gstack-gate-diff`: 2 pezzi elencati, tutti e due solo commenti `noqa`. **Gate edits: none** (nessun controllo del codice allentato; la condizione cambiata in `check.py` riguarda uscite già spiegate da un altro modello). In `known.tsv` 3 esiti attesi cambiati: non li ho rifatti uno per uno.
- **Passo 3 e 4:** lettura del codice e lettura "cross-cutting", fatte da me una dopo l'altra. La cartella `specialists` di questa versione ha solo quella. Il secondo modello non l'ho lanciato: mi è stato chiesto di lavorare da solo.
- **Danno che non si può annullare:** nessuno. Il diff cambia un programma che gira in locale.
- **Passo 5:** `gstack-review-precision gate --read-only` sui 4 alti: 3 confermati come CRITICAL della skill (2, 3, 4). Il primo è sceso a INFORMATIONAL, perché la riga 240 di `tree.py` non è nel diff. Resta ALTO con le regole di `COMMON.md`. Non ho corretto, salvato o spedito niente.

## Cosa ho verificato / cosa NON ho verificato

Verificato:
- circa 410 circuiti piccoli scritti da me: 180 solo tradotti con la versione di prima e quella di oggi (letture oltre la fine, 15 forme in 12 posti), gli altri quasi tutti anche con il giudice, di solito con `FRONT_PLAIN=all`;
- 238 circuiti a caso di un generatore mio (`tools/gen_mine.py`: fili guidati a pezzi, valori di partenza, `case` completi, processi fermi): 199 uguali, 20 due risposte con avviso, 16 fermati, 3 rifiutati, nessuno senza avviso;
- 700 circuiti a caso con semi nuovi di 15 generatori del progetto (`zd_ini`, `zd_ini2`, `zd_full`, `zd_hier`, `zd_mix`, `zd_lat`, `zd_blk`, `zd_ff`, `zd_set`, `zd_fn`, `zd_quiet`, `m_glob`, `beyond`, `given`, `za_g`): nessun diverso e nessuno senza avviso;
- quasi 6.000 righe di tabella: 5.400 condizioni a caso con segno e senza (0 avvisi mancanti), 414 + 56 indici, 88 funzioni costanti;
- 1.200 circuiti di `standard_check.py` (`place`, `name`, `truth`, `early`): 0 avvisi mancanti;
- avvisi confrontati prima e dopo su 1.280 casi noti a caso: 9 cambiati. Ho letto i sorgenti di 6: quelli mi sembrano giusti. Di `lt186.sv`, `c3004.sv` e `g.sv` ho visto solo la riga cambiata;
- i tempi di 22 famiglie di circuiti mie, a tre misure.

NON verificato:
- moduli veri scritti da altri: le raccolte non sono nella copia, e non ho aperto nessun file di ChiBench;
- la lista intera dei casi noti, le corse lunghe, `variants.py`, `past_end.py`, `test_bounds.py`, `scale.py`;
- la soluzione dei CRC nel giudice (`Aims.solve`): letta, non provata con errori miei;
- circuiti con due clock: solo con il generatore `given` e pochi altri, e i giri di `zc_two` e `idle` li ho fermati prima della fine;
- i tempi sono presi con altri lavori sulla macchina: contano i rapporti fra prima e dopo, non i secondi.
