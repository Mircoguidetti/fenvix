> **Trentaseiesima lettura del giro 12 (29/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `ee601d50`. I rilievi sono corretti dopo questa lettura (`CONSEGNA.md`, cause 274-287).

NON PULITO: 0 CRITICI, 2 ALTI, 1 MEDIO, 4 BASSI, 0 AVVISI

Lettura 36 del giro 12, lettore A (skill gstack `review` completa, più il lettore "cross-cutting" fatto da me). Codice letto: `ee601d50d`. Data: 29/12/2026.
Nessun valore sbagliato del traduttore. I due ALTI sono nel giudice, tutti e due nel codice nuovo (`proof.py`): il testo dice "proved for all the states" dove non è vero.

| N. | Voto | Che cosa | Dove | Nato con l'ultima correzione |
| --- | --- | --- | --- | --- |
| G1 | ALTO | La dimostrazione non chiede mai i latch, né i registri che il traduttore aggiunge (`~sense`, `~was`, `~up`...), e il testo dice lo stesso `proved for all the states`. Una traduzione che perde una scrittura in un latch passa come `same` e dimostrata | `proof.py:861` | sì |
| G2 | ALTO | Il numero più piccolo diviso -1, a 32 e 64 bit: per il C++ di Verilator (e per il nostro FNX-IR) fa 0, per la dimostrazione fa il numero più piccolo, da tutte e due le parti. Una traduzione con `x / -1` scritto `0 - x` passa come `same` e dimostrata | `proof.py:165-170`, `solver.py:239` | sì |
| G3 | MEDIO | Fermata falsa, non scritta nella sezione 3: un array di istanze con un pezzo di array normale su una porta (`c u[N](.clk, .a(x[0:N-1]), .o(x[1:N]))`) | `execute.py:383` | no, c'era già |
| G4 | BASSO | Avviso falso "a wire that a process reads between two = ..." quando le due scritture sono in rami che si escludono (`if`/`else`) | `netlist.py:253` | no |
| G5 | BASSO | Due avvisi falsi quando l'indice in un `generate` è una funzione costante della variabile (`q[off(i) +: 4]`) | `standard.py` (avvisi sugli indici) | no |
| G6 | BASSO | `casi/known.tsv` accetta come buono "no witness, and nobody has worked it out by hand" per un circuito. L'ho calcolato io: il nostro valore è giusto | `known.tsv`, `f414910320` | no |
| G7 | BASSO | L'elenco dei limiti della dimostrazione (PIANO, sezione 4) non dice due casi comuni nei chip AI: alberi e reti fatti su un solo vettore, memorie con i byte abilitati | `PIANO.md`, sezione 4 | sì |

---

## G1 (ALTO): i latch e i registri aggiunti non vengono mai chiesti, e il testo non lo dice

**Prova 1, un latch.** `findings/r4.sv`: una parola di un buffer fatto di latch, scritta quando `base + off` è uguale a `tag`.

```
module r4(input logic clk, we, input logic [31:0] base, off, tag, input logic [7:0] d, output logic [7:0] q);
 logic [7:0] l; logic en; always_latch if (!clk) en = we && base + off == tag; wire g = clk & en; always_latch if (g) l = d; assign q = l; endmodule
```

`tools/losteq.py` fa girare il giudice su un traduttore che perde quel confronto (sempre 0, quindi il latch non si scrive mai). Lo sbaglio l'ho messo io, il traduttore non lo ha.

```
$ python3 -I tools/losteq.py findings/r4.sv:r4 clk=2          (uguale con FRONT_PLAIN=all)
('same', '0 differenze (6 registers, 0 memories, 15 operations, 100% of the bits moved, proved for all the states, 18 limits of which 6 NOT TRIED)')
```

- Il circuito è davvero diverso, e ci si arriva: con ingressi piccoli (`tools/losteq2.py ... x`) lo stesso confronto dice `different: tick 24: register r4.l: ours 0x1, Verilator 0x3`.
- Con un registro al posto del latch (`findings/r5.sv`) lo stesso sbaglio si vede al tick 1: è proprio il latch che manca.
- Il testo ha un `6 NOT TRIED`, ma dice anche `proved for all the states`, su un circuito di 15 operazioni. La traduzione giusta ha lo stesso testo (`8 NOT TRIED`), quindi non mette in guardia.

**Prova 2, un registro aggiunto.** `findings/d3.sv`: due registri, due clock, un reset asincrono comune.
Se `~sense1` (quanto valeva il reset prima) si aggiorna solo su `rclk` invece che a ogni tick:

```
$ python3 -I tools/wrong.py findings/d3.sv:d3 - "i=[k for k,x in f.regs.items() if x['nome'][0]=='~'][0]; f.dom_reg[i]=('rclk',None)"
('same', '[rclk=2@0,wclk=6@1] 0 differenze (3 registers, 0 memories, 10 operations, 100% of the bits moved, proved for all the states, 8 limits all tried)')
```

Qui il testo non dice che manca qualcosa. Con altri semi (1, 2 e 4, 3.000 tick) la differenza c'è: `tick 106: register d3.w: ours 0xd5, Verilator 0x0`. Il reset è attivo e il registro non torna a 0.

**Che cosa viene chiesto davvero** (`tools/asked.py`):

| Circuito | Chiesti | Mai chiesti |
| --- | --- | --- |
| `r2.sv` | `q` | `r2.en`, `r2.l`, `~was`, `~up`, `~down`, `~turn` |
| `r6.sv` (file di registri a latch) | `q` | `r6.en`, `r6.m[0..3]` e gli aggiunti |
| `o2.sv` (clock spenti e latch) | uscite e registri | 4 latch dei clock, 4 parole di latch, gli aggiunti |

**Perché.** La riga 861 prende solo `(v, j) in net.live`, e i latch non ci sono. I registri di `net.added_ids` sono dati per giusti all'inizio del tick (riga 786) e mai controllati alla fine. `said()` conta solo quello che ha chiesto.
Per questo in PIANO, sezione 4, la frase "chiede se un'uscita, un registro o una memoria può essere diversa ... per tutti gli stati" non è vera.

**Come si corregge.**
1. Latch: prenderli nel ciclo della riga 861 (`(v, j) in net.live or v in net.latches`). Provato in `fix/`: lo sbaglio si vede al tick 2, e `r2`, `r4`, `r6`, `e3`, `o2` giusti restano `proved for all the states`.
2. Registri aggiunti: alla fine del tick chiedere che valgano quello che dice `Rest` sullo stato di dopo. Questo non l'ho provato.
3. Finché manca una delle due cose, il testo deve dirlo.

## G2 (ALTO): il numero più piccolo diviso -1

`findings/q4.sv`: `q <= (u * v + w - z) / K`, a 32 bit con segno, con `K = -1`.

| Chi | 0x80000000 / -1 |
| --- | --- |
| C++ di Verilator (`VL_DIVS_III`, `verilated_funcs.h:1323`) | 0 |
| FNX-IR (`fase1/fnxir/ops.py`, `_div`) | 0 |
| `proof.py:165` (`divided`) e `solver.py:239` (`made`) | 0x80000000 |

Il commento di `solver.py:239` dice "as ops.py": vale per la divisione per 0, non per questo caso. `tools/wrongneg.py` è un traduttore che scrive `x / -1` come `0 - x`, una semplificazione che per lo standard è giusta e contro Verilator no:

```
$ python3 -I tools/wrongneg.py findings/q4.sv:q4 clk=2        (uguale con FRONT_PLAIN=all)
('same', '0 differenze (1 registers, 0 memories, 5 operations, 100% of the bits moved, proved for all the states)')
```

Con ingressi scelti fra 0 e 0x80000000 (`tools/wrongneg2.py ... x`): `tick 0: register q4.q: ours 0x80000000, Verilator 0x0`. Il traduttore vero dà 0 e ha l'avviso: è giusto.

**Come si corregge.** Aggiungere il caso in tutti e due i posti (`DIVS`/`divs`, 32 e 64 bit). In `proof.py` l'ho provato: lo sbaglio si vede al tick 1. In `solver.py` non l'ho provato; se si corregge solo uno dei due, le divisioni giuste possono diventare `NOT PROVED`. Una prova utile per tutta la classe: ogni operazione di `made` e di `Machine` contro `ops.py`, con i valori ai limiti.

## G3 (MEDIO): array di istanze con un pezzo di array su una porta

`findings/j3.sv`, una catena di stadi:

```
module c(input logic clk, input logic [7:0] a, output logic [7:0] o); always_ff @(posedge clk) o<=a+1; endmodule
module j3 #(parameter N=4)(input logic clk, input logic [7:0] a, output logic [7:0] q); logic [7:0] x[N+1]; assign x[0]=a, q=x[N]; c u[N](.clk,.a(x[0:N-1]),.o(x[1:N])); endmodule
```

`python3 -I check.py findings/j3.sv j3 - clk=2` dà `FERMATO: line 3: element of a CMETHODHARD`.
- Si fermano anche `h1`, `h5`, `h6`, `j4`, `m2/ba1` e `w/modarr1024`.
- Passano: l'array intero (`h2`), un pezzo su una sola istanza (`h3`, `h4`), un vettore impacchettato (`m2/ba2`).
- Verilator legge tutto. Nella sezione 3 del piano non c'è. Il codice di prima si fermava allo stesso modo.

**Come si corregge.** Nell'albero è un `CMETHODHARD` di nome `slice`, con un numero fisso, sotto un `ARRAYSEL`: basta sommare quel numero all'indice. Oppure scriverlo nella sezione 3.

## G4 (BASSO): avviso falso sul filo riletto

`findings/n6.sv` (e `n5.sv`, `l1.sv`, un commutatore fra due interfacce di memoria): `if (x) begin q0=r[1]; g[0]=g1; end else begin q0=r[0]; g[0]=g0; end`, con `g0 = q0`. In ogni ramo `q0` si scrive una volta sola, prima della lettura.
Con `FRONT_PLAIN=all`: 0 differenze, e l'avviso c'è. L'ordine si conta riga per riga, anche fra rami che non succedono insieme.
**Correzione:** contare una scrittura solo se può venire dopo la lettura sulla stessa strada.

## G5 (BASSO): avvisi falsi con una funzione costante come indice

`findings/p1.sv`: `for (genvar i=0;i<4;i++) always_ff @(posedge clk) q[o(i)+:4] <= a[o(i)+:4]+1;`, con `o(k) = 4*k`. I posti sono 0, 4, 8 e 12, tutti dentro. Escono due avvisi ("an index with more bits than it needs" e "some bits of a vector that does not begin at 0 or that goes up"). Lo stesso in `p2` e `m2/bb5`.
Con `localparam int O = o(i)` (`p3.sv`) non escono. Uguale prima delle ultime correzioni.

## G6 (BASSO): un caso noto accettato senza che nessuno l'abbia calcolato

`round12/pass34/run37/f414910320.sv` in `known.tsv` ha come esito buono "two answers or no witness, and nobody has worked it out by hand". `check.py` dice che `no witness` va calcolato a mano, e CONSEGNA non ne parla. `witness.py` risponde `noted`: anche Icarus è diverso da noi.
L'ho calcolato (`tools/hand.py`, 40 semi, 16.000 confronti): **il nostro valore è giusto**, 0 differenze. Icarus legge `e1` prima che il clock lo chiuda, ed è una corsa che lo standard permette.
**Correzione:** mettere il conto in `by_hand.py`.

## G7 (BASSO): limiti della dimostrazione non scritti nel piano

Il testo del giudice lo dice, quindi non è un errore nascosto, ma l'elenco nella sezione 4 è incompleto:
- alberi e reti di scambio fatti su un solo vettore (`m8/ha2.sv`, `m8/ha3.sv`): `NOT PROVED: the program of Verilator goes round too many times`;
- memorie con i byte abilitati: 64 x 72 bit (`i3.sv`, 66 su 76), 32 x 1.024 bit (`s3.sv`, 3 su 37).

---

## Cosa ho verificato

**Circuiti miei.** Circa 70 scritti uno per uno, 120 piccoli in nove gruppi (`findings/m1` ... `m9`) e 86 a caso (`tools/gen_ai.py`, semi da 100 a 185). Ci sono array di moltiplicatori, virgola mobile scritta a mano, saturazione, buffer doppi, FIFO, arbitri, commutatori, anelli, interfacce, struct, clock spenti, due clock, reset asincroni, scan, vettori fino a 2.048 bit. Nessun valore sbagliato, nessun blocco. Per quelli a caso il programma scrive solo gli esiti cattivi e quelli lenti, e non ne ha scritto nessuno cattivo (uno lento, il seme 139: `same`, 128 s). L'ho fermato prima della fine, quindi non ho il conto di quanti siano `same` e quanti `two answers` o `no reference`.

**Sbagli messi apposta di altri tipi** (`tools/mut2.py`: dominio di clock, reset, valore iniziale, registro fermo, scrittura in memoria tolta, registri aggiunti):

| Circuiti | Visti | Stesso circuito | Non visti |
| --- | --- | --- | --- |
| 5 miei, sbagli di registri e memorie | 124 | 22 | 2 |
| 5 miei, sbagli nelle operazioni | 184 | 12 (e 4 senza risposta) | 0 |
| 80 noti, solo registri aggiunti | 67 | 3 (e 13 in registri che nessuno vede) | 3 |
| 9 miei, solo registri aggiunti | 123 | 0 (e 16 in registri che nessuno vede) | 7 |
| 110 noti, registri e memorie | 449 | 38 (e 10 in registri che nessuno vede) | 4 |

I 16 non visti sono tutti in registri aggiunti. Tre li ho rifatti con più tick e non danno differenze: `z8.sv` `~sense1`, `r7.sv` `d~was`, `d4.sv` `key~was`. `d3.sv` invece cambia, ed è la prova 2 di G1. Gli altri non li ho separati: possono essere sbagli che non cambiano niente oppure altri casi di G1.

Con `unseen.py`, gli sbagli del progetto: su 14 circuiti miei nessuno `NOT SEEN`; su una parte dei noti (`unseen.py 150 78 7/40`, 4 circuiti) 28 visti, 17 stesso circuito, 0 non visti. La corsa degli sbagli nelle operazioni su 90 noti non ha dato risultato: non conta.

**Tempo della traduzione** (secondi di processore): 784 unità in un array 15,2 s; 256 corsie 17,9 s; 256 FIFO con interfacce 6,5 s. Cresce in proporzione alla grandezza. Un commutatore 64 x 64 da 64 bit: 19 s di orologio (non confrontabile con gli altri numeri).

**Documenti:**

| Frase | Esito |
| --- | --- |
| Righe di ogni file nella tabella del PIANO; casi noti 33.035 | vere |
| Cause 263 e 264 (blocco e tempi), rifatte con circuiti miei; le quattro famiglie nuove di `scale.py` | vere |
| Causa 265 (avvisi falsi tolti) | vera sulle forme scritte lì; restano G4 e G5, che sono altre forme |
| Cause 266, 267 e 271 | vere, rifatte |
| Causa 270 | vera: `by_hand.py` su `case_424550211.sv`, 1.200 confronti, 0 sbagliati i nostri, 550 quelli di Verilator |
| Causa 272 | vera: `X6.sv`, 0 differenze |
| 320 su 330 dimostrati per intero | plausibile: su 160 noti presi da me, 150 |
| `test_graph.py` | 0 sbagliati |
| Sezione 4: la dimostrazione guarda "un'uscita, un registro o una memoria" | **falsa** per i latch e i registri aggiunti (G1) |
| I sette esiti attesi cambiati dopo la corsa n. 38 | quattro rifatti: giustificati |

**Skill gstack.** `review` completa in sola lettura, tutte le sezioni; il lettore "cross-cutting" l'ho fatto io, uno dopo l'altro. Il controllo di precisione (`gstack-review-precision gate`) conferma G1 e G2 come bloccanti. Gate edits: nessun controllo del codice allentato senza motivo; l'unico accettato senza conto è G6.
Saltati, come chiesto: telemetria, registro delle revisioni, pull request, domande a una persona, altri agenti. Il secondo modello (Codex) non l'ho lanciato: la lettura esterna è di un altro lettore.

## Cosa NON ho verificato

- Le cause 261, 262, 268 e 269: lette nel codice, non rifatte con una prova mia.
- La causa 273: il mio circuito (`findings/doc/c273.sv`) dà 0 differenze, ma non riproduce l'errore descritto. Quindi non la conferma.
- La correzione dei registri aggiunti (G1, punto 2) e quella di `solver.py` (G2).
- Le tabelle intere, i casi noti interi, le corse su GitHub, i confronti degli avvisi su 1.700 circuiti, l'esame ChiBench (mai aperto).
- Icarus ha letto solo 8 circuiti dei miei (tutti uguali); gli altri usano forme che non legge.
