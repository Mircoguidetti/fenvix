> **Quarantanovesima lettura del giro 12 (31/12/2026): NON pulita per questo lettore.** Rapporto salvato così come l'ha scritto il lettore, sul codice `898bf37e`. I rilievi sono corretti, o scritti fra i limiti, dopo questa lettura (`CONSEGNA.md`, cause 387-393).

NON PULITO — 0 CRITICO, 1 ALTO, 0 MEDIO, 3 BASSO, 5 AVVISO

# Lettura 49, revisore A

Modo: skill gstack `review` completa (full review), con i passi "cross-cutting" ed "edge-case-audit" fatti da me, uno dopo l'altro. Codice letto: `898bf37e`, confrontato con la versione di prima (`base/`, `f0a34d74`).
Nessun valore sbagliato in silenzio, nessuna rottura, nessuno sbaglio nostro scusato dal giudice. C'è un tempo che è peggiorato con l'ultima correzione, e cinque posti dove manca l'avviso "Verilator non fa quello che dice lo standard".

| N. | Voto | Che cosa | Nato quando | Dove nel codice |
| --- | --- | --- | --- | --- |
| 1 | **ALTO** | Gli avvisi di una rete fatta con `generate`, dove ogni cella tiene i suoi valori in un piccolo array, chiedono minuti: griglia 16x16 280 s (prima 22), rete di ordinamento di 32 numeri 79 s (prima 7,5) | **con l'ultima correzione** (causa 380, punto 5) | `netlist.py`, `elements_behind`; `execute.py`, `between` |
| 2 | AVVISO | Manca l'avviso su un indice con il segno fatto con un campo di una `struct` dentro un'altra: `v[2'(s.g.f - q)]` | **con l'ultima correzione** (causa 384): prima c'era | `position.py`, `uncut` |
| 3 | AVVISO | Lo stesso con il solo cast: `v[2'(s.g.f)]`, `v[2'(m[i].f)]` | c'era già | `position.py`, `standard`, ramo `CASTPARSE` |
| 4 | AVVISO | Un numero scritto con la sua misura come posto in un vettore, o array, che parte sotto lo 0: `x[2'd2]` con `logic [5:-2] x` legge un altro bit | c'era già | `position.py`, `falls` (esce sui numeri) |
| 5 | AVVISO | Un indice di mezzo oltre la sua dimensione, quando dopo c'è ancora un bit o un campo: `v[r][j].v = 1` con tre vie e `j = 3` scrive nella riga dopo | c'era già | `standard.py`, `fields` |
| 6 | AVVISO | La riga oltre la fine in un vettore con righe di 5 bit: `v[r][i] = a` con `logic [2:0][4:0] v` e `r = 3` ricomincia da capo e scrive `v[0]` | c'era già | `execute.py`, `outside` / `wraps`; `standard.py`, `cuts` |
| 7 | BASSO | Avviso falso "a wire that a process reads between two =" su ogni rete di stadi in un array fatta con `generate` (interruttori, ordinamento, griglie) | c'era già; la causa 380 (5) lo toglie solo in un verso | `netlist.py`, `middle` |
| 8 | BASSO | Avvisi falsi nuovi: "an index made of a sum" su `v[s.g.f]` con `logic [4:1] v` (stessa causa del n. 2); "registers of more than 64 bits written in pieces" su `m[0][{s,5'd0} +: 32] <= a; m[1] <= m[0];` | **con l'ultima correzione** | `position.py`, `uncut`; `execute.py`, `assign` |
| 9 | BASSO | Clock e reset trovati da soli: con `rst_n \| test` come reset e un dato che legge il clock sono scambiati; con clock e reset scelti tutti e due da `scan` il reset diventa un clock | c'era già; la causa 379 ne corregge altri | `netlist.py`, `find_clocks` |

## 1. ALTO: minuti per gli avvisi di una rete fatta con `generate` (nato con l'ultima correzione)

**Circuiti.** `findings/t/sorta_32.sv` (rete di ordinamento di 32 numeri, un `always_comb` per ogni confronto, la coppia in `logic [W-1:0] o [2]`) e `findings/t/affine_16.sv` (allineamento di sequenze, 16x16 celle di logica, tre punteggi per cella in `logic [W-1:0] s [3]`). Il pezzo che conta:
```
logic [W-1:0] o [2];
always_comb begin o[0] = st[I][i]; o[1] = st[I][i+K]; if (st[I][i] > st[I][i+K]) begin o[0] = st[I][i+K]; o[1] = st[I][i]; end end
assign st[I+1][i] = o[0]; assign st[I+1][i+K] = o[1];
```
**Comando.** `tools/tim.sh FILE...` (solo traduzione e avvisi; `BASE=1` usa la versione di prima). Tempi degli avvisi, con altri lavori sulla macchina; fra parentesi il tempo di processore di tutto:

| Circuito | prima (`f0a34d74`) | adesso | con la correzione che propongo |
| --- | --- | --- | --- |
| griglia 8x8 | 3,1 s (3) | 8,5 s (8) | 3,2 s (3) |
| griglia 12x12 | 9,0 s (9) | 58 s (53) | 10 s (9) |
| griglia 16x16 | 22 s (23) | **280 s (265)** | 21 s (24) |
| ordinamento di 16 | 4,3 s (4) | 6,2 s (6) | 4,7 s (5) |
| ordinamento di 32 | 7,5 s (7) | **79 s (59)** | 7,9 s (9) |
| ordinamento di 64 | 18,8 s (19) | **più di 8 minuti di processore, poi fermata da me** | 20 s (22) |

La stessa rete con due variabili (`lo`, `hi`) al posto dell'array: 7,3 s a 32, 14,6 s a 64. La traduzione da sola chiede da 1 a 4 s.
**Perché.** `between` (`execute.py`) chiama `elements_behind` (`netlist.py`) per ogni processo, e ogni volta questa risale tutta la logica che sta dietro il filo, fino a 5.000 passi, rifacendo da capo `g.support` di ogni pezzo. Il profilo di `affine_8` dà 18,6 s su 28,7 a `elements_behind` (con il profilatore acceso). E quello che esce è un avviso falso (n. 7).
**Correzione (provata in `fix/`).** Tenere in un dizionario quello che ogni passo `(variabile, elemento)` trova: è uguale per tutti i processi che lo chiedono. La griglia 16x16 torna da 280 a 21 s, l'ordinamento di 32 da 79 a 8 s, con lo stesso avviso. Una famiglia nuova in `scale.py` (celle con un array proprio) lo terrebbe d'occhio.

## 2. AVVISO: campo di una struct dentro un'altra, l'avviso si è perso (nato con l'ultima correzione)

**Circuito** `findings/A1/two_ways_field.sv`: `g` come lo scrive il sorgente, `h` con il valore dello standard, un posto alla volta.
```
typedef struct packed {logic [2:0] x; struct packed {logic [1:0] hi; logic signed [1:0] f;} g;} s_t;
module top(input s_t s, input signed [1:0] q, input a, output logic [8:1] g, h);
  always_comb begin g = '0; g[2'(s.g.f - q)] = a; end
```
**Comando** `python3 -I tools/ways.py findings/A1/two_ways_field.sv`: adesso `notes: []`, `different: 103 of 400` (per esempio `f = -1`, `q = 1`, `a = 1`: noi `g = 8'b10`, lo standard 0). Con la versione di prima gli stessi 103 valori diversi e **due avvisi** ("an index with more bits than it needs", "an index with a sign").
**Perché il valore giusto è 0.** `f` e `q` hanno il segno, quindi anche la differenza e il cast (il cast con una misura tiene il segno di quello che c'è dentro): -2 è fuori da `[8:1]` e non si scrive niente. `check.py` con `FRONT_PLAIN=all` dice "0 differenze": tutti i Verilator fanno come noi. Con una variabile al posto del campo (`findings/A1/same_with_variable.sv`) l'avviso c'è, e Icarus dà 0 dove noi diamo 2.
**Riga.** `uncut` in `position.py`: `if op == "MEMBERSEL": return x if x["type"] in ("SEL", "STRUCTSEL") else w`. Per un campo che sta in fondo a una struct interna, o all'elemento di un array impacchettato (`ar[c].f`), la selezione tolta non è il taglio del cast: è quella del campo stesso. Resta il pezzo più grande, senza segno, e la regola rinuncia.
**Quanto capita.** Con `tools/kinds.py`, 1.440 indici a caso (semi 1-24): 23 senza avviso adesso, 12 prima; 11 sono nati con `uncut`.
**Correzione (provata in `fix/`).** Contare i passi del nome: per ogni `MEMBERSEL` o `SELBIT` del sorgente c'è una selezione nell'albero; si toglie quella di fuori solo se ne avanza una.

## 3. AVVISO: lo stesso campo con il solo cast (c'era già)

`findings/A2/y1.sv` e `y2.sv`: `g[2'(s.g.f)] = a` con `logic [1:8] g`, o `[8:1]`. `tools/ways.py`: `notes: []`, `different: 92 of 400` e `104 of 400`; con una variabile (`y3.sv`) gli avvisi ci sono. Vale anche per il campo di un elemento di un array (`2'(ur[c].d) +: 2`, seme 6 di `kinds.py`).
**Riga.** `Index.standard` in `position.py`, ramo `CASTPARSE`: `if w["type"] == "SEL" and not number(w["lsbp"][0]) and w["fromp"][0]["type"] != "VARREF" ...: w = w["fromp"][0]`. È lo stesso scambio del n. 2. **Correzione (provata):** se dentro il cast c'è un `MEMBERSEL`, usare `uncut` corretta. Con le due correzioni i sei semi che avevano questi casi (1, 3, 6, 11, 16, 18) non ne hanno più; restano due forme strane, `(x > 0 ? x : x) +: 2` e `(w[c] <<< 1) +: 2` di un bit, dove Verilator ha già ridotto l'indice.

## 4. AVVISO: un numero con la sua misura in un vettore che parte sotto lo 0 (c'era già)

**Circuito** `findings/A3/b2.sv`:
```
module top(input logic [7:0] u, output g, h);
  logic [5:-2] v; assign v = u;
  assign g = v[2'd2];      // il posto 2 è il quinto bit: u[4]
  assign h = u[4];
endmodule
```
**Uscita** di `tools/ways.py`: `notes: []`, `different: 201 of 400`. `check.py` con `FRONT_PLAIN=all`: 0 differenze. Icarus: `DIFF ... g at tick 5: Icarus 1, ours 0`. Verilator somma 2 all'indice con i soli 2 bit del numero, e 4 diventa 0.
Succede anche con `P` se è `localparam logic [1:0] P = 1`, con un nome di un `enum`, con `x[2'd0 +: 2]` (`A3/z4.sv`, `r1`-`r3`, `r6`), in scrittura, e con gli array normali (`logic [3:0] v [5:-2]`, `A3/c1.sv`-`c4.sv`, dove si legge un'altra parola). Sono i numeri con la virgola fissa (`[3:-4]`). Con `v[2]`, o `v[3'd1]` se la somma ci sta, il valore è giusto. Su 717 circuiti di `tools/consts.py`: 26 diversi, 17 senza avviso.
**Riga.** `falls` in `position.py`: `if ... k["type"] == "CONST": return None # a number is looked at by itself`; ma le regole sui numeri (`PART_READ`) guardano solo se si esce dal vettore. **Correzione:** per un numero basta un conto solo: posto dello standard contro posto che Verilator ha scritto nell'albero di `width`.

## 5. AVVISO: un indice di mezzo oltre la sua dimensione, quando dopo c'è ancora un bit o un campo (c'era già)

**Circuito** `findings/A4/t5.sv` (i bit "valido" di tre vie in due insiemi):
```
typedef struct packed {logic v; logic [2:0] id;} s_t;
module top(input [0:0] r, input [1:0] j, input [2:0] a, output logic [23:0] g, h);
  s_t [1:0][2:0] v;
  always_comb begin v = '0; v[r][j].v = a[0]; g = v; end
```
**Uscita:** `notes: []`, `different: 21 of 400`: con `j = 3` noi (e Verilator) scriviamo `v[r+1][0].v`; per lo standard l'indice è fuori e non si scrive niente. Lo stesso con `v[r][j][0]`, `[2]`, `[2:1]` (`t1`, `t3`, `t4`), e con un ultimo indice che cambia ma ci sta: `v[r][j][i]`, `m[r].w[j][i]` (`findings/g/m3.sv`, `m4.sv`: 23 su 400). Con l'elemento intero, `v[r][j] = a` (`t2`), l'avviso c'è ("bits that may be written past the end of a field of a struct, or of an element of a vector with more than one dimension").
**Riga.** `fields` in `standard.py` guarda ogni selezione contro quella che la contiene, e la segna con il suo posto nel testo; poi Verilator unisce la catena e resta solo il posto dell'ultima, che ci sta. **Correzione:** segnare quello che si trova anche con il posto delle selezioni più in fuori della stessa catena.

## 6. AVVISO: la riga oltre la fine, e il posto ricomincia da capo (c'era già)

**Circuito** `findings/A4/q4.sv`: `logic [2:0][4:0] v; v[r][i] = a[0];` con `r` e `i` di 2 bit. **Uscita:** `notes: []`, `different: 35 of 400`: con `r = 3`, `i = 3` il posto è 18, ma Verilator lo tiene in 4 bit (il vettore ne ha 15) e scrive il bit 2, cioè `v[0][2]`. Lo standard non scrive niente. `check.py` con `FRONT_PLAIN=all`: 0 differenze. Anche `v[r][4:3] = ...` e `v[r][4] = ...` (`s4`, `s5`).
Le regole guardano se `r` ha più bit di quelli che servono (no: 3 righe, 2 bit) e se `i` esce dalla riga (no), non se la somma `r * 5 + i` passa i bit del posto. Con righe di 8 bit non succede. Fra 5 e 6, `tools/shapes.py` (vettori con righe di misure qualunque) trova 23 circuiti senza avviso su 106 diversi, in 240.
**Correzione:** nel posto fatto di una somma, confrontare il massimo di `r * W + i` (con i valori che `r` può avere davvero lì) con i bit del posto.

## 7. BASSO: avviso falso "a wire that a process reads between two ="

`findings/n/between.sv`, e `findings/n/idx.sv` più corto: `lo = st[s][0]; if (st[s][0] > st[s][1]) lo = st[s][1]; ... assign st[s+1] = {hi, lo, ...}`. `check.py`: "0 differenze, proved for all the states", con l'avviso su `t.st`. La causa 380 (5) guarda di quale elemento dell'array **scritto** è fatto il filo; qui l'array è quello **letto**, e il pezzo letto (`st[s]`) non dipende da `lo`: dipende solo `st[s+1]`. Esce su ogni rete di interruttori, di ordinamento o griglia scritta così. **Correzione:** tenere in `looks` anche l'elemento letto, e partire da quello in `elements_behind`.

## 8. BASSO: due avvisi falsi nuovi

- `logic [4:1] v; v[s.g.f] <= a[0]` con `f` di 2 bit senza segno, in fondo alla struct interna: adesso "an index made of a sum, or of a difference", prima niente, e il valore è giusto. Stessa causa del n. 2. Se `f` ha il segno, l'avviso c'è ma dice la cosa sbagliata ("a sum" al posto di "a sign").
- `m[0][{s,5'd0} +: 32] <= a; m[1] <= m[0];` (`findings/a/d7.sv`, `d8.sv`, `findings/t/s3_32.sv`): adesso "registers of more than 64 bits written in pieces that depend on themselves", prima niente; tutti i modelli sono d'accordo e la dimostrazione è completa. La sezione 3 del piano dice già che l'avviso è prudente sulle catene di corsie; adesso esce anche quando una riga intera passa nella successiva.

## 9. BASSO: clock e reset trovati da soli

`tools/clk.py scanboth mrst2`. `wire r = rst_n | test; always_ff @(posedge clk or negedge r) if (!r) q <= 0; else q <= d ^ clk;` dà clock `{rst_n}` e reset `{clk}`. Con `scan ? tck : clk` e `scan ? trst_n : rst_n` dà clock `{clk, rst_n}`. Uguale nella versione di prima. Conta solo se nessuno dà i clock a mano; il confronto resta giusto (`findings/c/mrst2.sv`: 0 differenze in tutti e due i modi), ma il circuito viene provato con un periodo solo per il segnale sbagliato.


## Cosa ho verificato / cosa NON ho verificato

**Verificato** (circa 2.360 circuiti; ogni confronto con i tre modelli di Verilator e la dimostrazione, quasi sempre con `FRONT_PLAIN=all`):

| Che cosa | Circuiti | Esito |
| --- | --- | --- |
| `few`: righe larghe di un array scritte in pochi posti dell'elemento, con `=` o `<=` (`execute.py`, `assign`) | 277 | uguali, fermati, o due risposte con avviso |
| `local`: registri scritti con `=` e letti da altri attraverso variabili locali, fili, funzioni, su uno o due clock | 298 | come sopra |
| `mid`: elementi di un array scritti con `=` fra le letture di fili fatti con gli altri elementi | 267 | come sopra; 8 senza riferimento, perché i miei circuiti avevano un vero anello di logica |
| `duo`, `cross`: due clock che si muovono insieme, clock spenti, reset fatti dentro; latch chiusi da due clock | 290 e 290 | 1 fermato, 2 due risposte con avviso, gli altri uguali |
| `both`: un processo con `=` e `<=` sulle corsie dello stesso array | 439 | 172 uguali, 266 fermati (il traduttore rifiuta `=` e `<=` insieme quando un altro legge), 1 due risposte con avviso |
| `jumps`: `return`, `break`, `continue`, `disable` sotto condizioni che il percorso ha già deciso | 220 | 218 uguali, 2 due risposte con avviso |
| `core`: pezzi di un acceleratore: arrotondare, tagliare, spostare, accumulare, memorie a banchi | 141 | uguali; almeno uno con tre memorie non dimostrate del tutto |
| `noc`: reti fatte con `generate`, con array e struct in ogni cella, interfacce, memorie condivise | 93 | 57 uguali, 2 rifiutati, 34 senza riferimento per un mio errore di scrittura nel generatore (non contano) |
| `ini`: valori all'inizio, reset e clock di ogni tipo | 16 | 13 uguali, 3 due risposte con avviso |
| `closes` (il generatore nuovo del progetto) | 6 | uguali |
| Circuiti a mano: moltiplicatori in griglia, virgola mobile, FIFO con due clock, interruttori, corsie, clock spenti con un latch | circa 25 | uguali o fermati, come prima dell'ultima correzione |

- In tutto questo: **nessun "diverso", nessun "senza avviso", nessuna rottura.**
- Gli avvisi mancanti (2-6) li ho cercati con un secondo conto mio, che scrive il valore dello standard a parte: circa 3.200 prove piccole (`kinds.py`, `consts.py`, `swing.py`, `rows.py`, `shapes.py`, `nest.py`). `swing.py` (269 circuiti: indici con il segno dopo un ciclo con `break`) non trova niente: quella correzione è giusta.
- L'avviso sui fili che nessuno pilota (`undriven`) c'è ancora in tutti gli 11 circuiti provati.
- Icarus su 40 circuiti `fewi`: ogni differenza è spiegata (avviso già scritto, valori `x`, o cast con il segno).
- Prove del progetto: `test_folded` (seme 77), `test_values`, `test_log`, `test_graph` (1.500), `test_bounds` (300), `test_lanes` con 12 corsie: tutte giuste.
- `misread.py` su 6 circuiti miei, 24 sbagli messi apposta: 15 trovati ("diverso"), 6 fermati, 3 che non cambiano nessuna uscita, **nessuno scusato**.
- Tempi: griglia di 32x32 celle in moduli separati 12 + 19 s e 814 MB, corsie fino a 128, onde, interruttori: nessun altro peggioramento oltre al n. 1.
- Le correzioni dei n. 1, 2 e 3 le ho provate solo nella mia copia `fix/`, sui circuiti scritti sopra, con `check.py` su `affine_8` e `sorta_16` (0 differenze), `test_folded` e `test_values` (tutto giusto). Le altre correzioni sono proposte, non provate.

**La skill `review`.** Letti e seguiti: `SKILL.md`, i passi degli specialisti, "edge-case-audit", "cross-cutting" e "gate-integrity". Il solo test toccato dalla differenza (`test_folded.py`) aggiunge attributi che mancavano: nessun controllo allentato. Mancano in questa macchina i comandi di aiuto di gstack (`gstack-review-log`, il confronto dei cancelli, il filtro di precisione) e Codex: quei passi non sono stati fatti. Saltati, come chiesto, i passi che salvano, pubblicano o fanno domande.

**NON verificato:**
- i file di ChiBench dal numero 4.000 in poi (vietati) e l'elenco completo dei circuiti già noti;
- le prove su GitHub;
- gli altri generatori del progetto per intero, e chip interi;
- il tempo giusto degli avvisi dell'ordinamento di 64: l'ho fermato dopo 8 minuti di processore;
- quante volte i n. 4, 5 e 6 capitano in codice vero: li ho trovati con circuiti fatti apposta o a caso;
- tutti i modi del n. 9 con circuiti grandi.
