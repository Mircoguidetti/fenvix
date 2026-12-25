> **Undicesima lettura del giro 12 (25/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `13de50bb`. Ogni rilievo alto è stato rifatto da chi scrive il codice, ed era vero. A1, A2 e A3 corretti insieme, con una regola sola al posto di una per ogni forma (`front/early.py`). B1 e B2 corretti.

NON PULITO: 0 CRITICO, 3 ALTO, 0 MEDIO, 2 BASSO

Pre-Landing Review: 5 issues (3 critical, 2 informational). Revisore A, giro 12, undicesima lettura, codice `13de50bb`. Skill gstack `review` in "full review" con `--all-specialists`.
Gate edits: none: sola lettura, nessuna modifica al codice in esame (le prove di correzione stanno in una copia, `fix/`).

| N | Voto | Dove | Che cosa succede |
|---|---|---|---|
| A1 | ALTO, chiuso a metà dall'ultima modifica | `front/tree.py:173` (`tables`, `tabled`) | Numero più piccolo diviso -1: l'avviso nuovo sparisce se lo stesso modulo c'è due volte e una sola copia diventa una tabella. Noi 0, Verilator normale, `-O3` e pubblico 0x80000000, nessuna NOTA |
| A2 | ALTO, **nato con l'ultima modifica** | `front/tree.py:103` (`itself`) | `(a + k) / a` con `k` filo che vale 0: noi 1, Verilator `-O0` 0, nessuna NOTA. Il codice di prima (`12ba1816`) la NOTA la dava |
| A3 | ALTO, c'era già | `front/netlist.py:507` (`common`) | `r / s` con due registri uguali: il Verilator normale li unisce e fa 1 anche per 0 / 0; noi, `-O0` e quello pubblico 0. Nessuna NOTA |
| B1 | BASSO | `front/schedule.py:56` (`families`) | Un registro `q` scritto da due processi si traduce; se accanto c'è un registro che si chiama `q_1` il traduttore si ferma. Con il nome `qq` passa |
| B2 | BASSO | `front/netlist.py:230` (`affected`) | Il giudice dice "senza avviso" anche se l'avviso giusto c'è, quando l'uscita è una costante |

I tre alti sono la stessa famiglia: **gli avvisi sulle divisioni**, corretti una forma alla volta nella nona e nella decima lettura. Serve un metodo solo (in fondo).
Nessun valore sbagliato in silenzio diverso da tutte le versioni di Verilator. Nessuna rottura. Nessun caso di minuti su codice comune.

Comandi da `findings/`, dopo `. ../tools/env.sh` (`F` = cartella `front`).

## A1 (ALTO): il numero più piccolo diviso -1, con lo stesso modulo due volte

`findings/e01.sv`:

    module e01u #(parameter N = 4)(input signed [N-1:0] a, input signed [3:0] b, input [1:0] op, output logic signed [31:0] y);
     always_comb case (op)
       0: y = $signed({a, {(32-N){1'b0}}}) / 32'(b);
       1: y = 32'(a) * 32'(b) + 32'sd5;
       2: y = (a > b) ? 32'(a) - 32'(b) : 32'(b) - 32'(a);
       default: y = 32'(a ^ b) | 32'h100;
      endcase
    endmodule
    module e01(input signed [3:0] a, b, input [1:0] op, input [15:0] c, output signed [31:0] y, z);
     e01u #(4) tiny (.a(a), .b(b), .op(op), .y(y));
     e01u #(16) big (.a(c), .b(b), .op(op), .y(z));
    endmodule

`FRONT_PLAIN=all python3 -I $F/check.py e01.sv e01 -`

    DUE RISPOSTE SENZA AVVISO: DIFFERENZA tick 126: output y: ours 0x0, Verilator 0x80000000 (1 in all)

Con una copia sola (`e02.sv`, stesso processo) l'avviso c'è: `VERILATOR HA DUE RISPOSTE ... NOTE the smallest number divided by -1 in a process that Verilator turns into a table ... line 3`.

Verilator da solo, senza codice del progetto (`bash tools/e01.sh`), a = -8, b = -1:

| Modello | y | z |
|---|---|---|
| normale, `-O3`, `--public-flat-rw` | 80000000 | 00000000 |
| `-O0`, `-fno-table` | 00000000 | 00000000 |

- **Causa:** `tabled(posto)` chiede se in quel punto del testo non c'è più nessuna divisione. Il punto è lo stesso per tutte le copie del modulo: la copia grande resta una divisione, e copre quella piccola.
- **Quale valore è giusto:** -2^31 / -1 in 32 bit fa 0x80000000; è la regola che il traduttore usa già con le costanti.
- **Documento:** `PIANO.md` (R5) dice "l'avviso lo dice (dalla decima lettura)". Qui non è vero.
- **Perché non CRITICO:** `-O0` dà il nostro valore.
- **Correzione che NON basta, provata:** contare le divisioni per posto invece di cercarne una. Nell'ultimo albero la logica è scritta più volte e il conto torna uguale.

## A2 (ALTO, regressione): `(a + k) / a` con un filo costante

`findings/m12.sv` e `m13.sv`:

    module m12(input clk, input c, input [7:0] a, b, output logic [7:0] y); wire [7:0] k = 8'd0; always_ff @(posedge clk) y <= (a + k) / a; endmodule
    module m13(input clk, input c, input [7:0] a, b, output logic [7:0] y); wire on = 1; always_ff @(posedge clk) y <= (on ? a : b) / a; endmodule

`FRONT_PLAIN=all python3 -I $F/check.py m12.sv m12 -`

| Codice | m12 e m13 |
|---|---|
| HEAD | `DUE RISPOSTE SENZA AVVISO: DIFFERENZA tick 28: output y: ours 0x1, Verilator 0x0 (41 in all)` |
| `12ba1816` | `VERILATOR HA DUE RISPOSTE: ... NOTE a division of a value by itself, that Verilator has written as 1 ...` |

Verilator da solo (`tools/vers.sh`), a = 0: normale, `-O3`, `--public-flat-rw`, `-fno-dfg`, `-fno-table`, `-fno-gate` danno 1; `-O0` dà 0.

- **Causa:** per togliere un avviso falso (`a / k`) ora si chiede che sopra e sotto ci siano **gli stessi** segnali. Verilator però semplifica prima: `k` sparisce, resta `a / a`.
- **Quanto è larga:** generatore mio di sole divisioni (`tools/g_div.py`), semi da 707.000.000. 19 circuiti segnalati nei primi 22, tutti in `findings/div/`. Sui primi 12, il codice di prima dava l'avviso giusto a 7. Una parte dei 19 viene da A3 e da B2.
- **Correzione provata, parziale:** `used(sotto) <= used(sopra)` al posto di `==`. `m12` e `m13` tornano a posto, e gli avvisi falsi della decima lettura non tornano (`n01`, `h_n3`, `a2`, `a5`: 0 differenze, nessun avviso). **Non basta** per `v / (v * uno)`: i 12 circuiti a caso restano senza avviso.

## A3 (ALTO): due registri uguali

`findings/q01.sv`:

    module q01(input clk, input [7:0] a, output [7:0] y);
     logic [7:0] r, s;
     always_ff @(posedge clk) r <= a;
     always_ff @(posedge clk) s <= a;
     assign y = r / s;
    endmodule

`python3 -I $F/check.py q01.sv q01 -` (basta il giudice normale, senza `FRONT_PLAIN=all`)

    DUE RISPOSTE SENZA AVVISO: DIFFERENZA tick 0: output y: ours 0x0, Verilator 0x1 (45 in all)

Verilator da solo (`tools/v4.sh`, `v5.sh`), a = 0: normale, `-O3`, `-fno-dfg` danno 1; `-O0`, `--public-flat-rw`, `-fno-gate` danno 0.

- **Altre due forme:** `q03.sv` (tutto in un processo) e `r03.sv` (due catene di ritardo in due array). Stesso esito.
- **Non succede con:** due contatori con reset in due istanze (`q02.sv`), registri con valore iniziale diverso (`r01.sv`), reset asincrono (`r02.sv`).
- **Causa:** `common()` confronta i valori del nostro grafo, dove `r` e `s` sono due cose diverse. Il passo `gate` di Verilator (spento con le variabili pubbliche) le unisce, e poi scrive 1 al posto di `r / r`.
- **Il codice di prima** ha lo stesso difetto.
- **Quanto capita:** la forma è rara nel codice vero. Il voto segue la regola della pagina comune.
- **Correzione provata** (`fix/`, `netlist.py` e `tree.py`): se una divisione può essere 0 / 0 e il suo posto non c'è più nell'ultimo albero di un modello, scrivere un avviso. `q01` e `q03` escono "due risposte" con la NOTA; `k06` (divisore da 64 bit) e `s/t05` (unità di calcolo) restano senza avviso. Con questa copia una prova di circa 100 s di `g_div` (semi da 707.000.100, giudice normale) non ha dato nessun "senza avviso". Non provata sui casi noti. Ha lo stesso limite di A1: guarda il posto, non la copia.

## B1 (BASSO): fermata per colpa del nome

`findings/h01.sv`:

    module h01(input clk, input set, clr, input [7:0] a, b, output logic [7:0] q, q_1);
     always @(posedge clk) begin q <= q + a; q_1 <= q ^ a; end
     always @(posedge clk) begin if (set) q_1 <= b; if (clr) q <= 0; end
    endmodule

    h01: FERMATO: h01.q: written by more than one process on the same edge (the order is not defined)
    h02 (uguale, con `qq` al posto di `q_1`): 0 differenze, con la NOTA sull'ordine

- **Causa:** `families` toglie `_1` dal nome, perché Verilator fa così con le sue copie. Le scritture del registro vero `q_1` finiscono fra quelle di `q`.
- **Misura:** 31 circuiti a caso con nomi così (`tools/rename.py`), ognuno rifatto con nomi senza numero: 6 si fermano solo per il nome. Nessun valore sbagliato.
- **Perché BASSO:** serve un registro scritto da due processi, o con `=` letto da un altro processo: codice raro.
- **Correzione (non provata):** non unire un nome che è di una variabile della sorgente.

## B2 (BASSO): l'avviso c'è, ma il giudice non lo collega

`findings/m15.sv`: `assign y = {a[7:4], a[3:0]} / a;` con `FRONT_PLAIN=all`

    DUE RISPOSTE SENZA AVVISO: ... output y: ours 0x1, Verilator 0x0 (30 in all; NOTE a division of a value by itself ... with -O0 it may give 0 there: line 1)

- **Causa:** quando il risultato è una costante, Verilator scrive `m15.y = 1` e la porta `y = 1` come due assegnamenti separati (`tools/act.py`). L'avviso vale per `m15.y`, non per la porta.
- **Danno:** solo un falso allarme del giudice. C'era già prima.

## Consiglio: cambiare metodo sulle divisioni

Tre letture di fila hanno trovato una forma nuova della stessa cosa. Ogni avviso prova a indovinare che cosa ha fatto Verilator partendo dal testo. Sarebbe più sicuro partire dal risultato: per ogni **variabile** scritta (non per ogni posto del testo) guardare se la divisione è rimasta nel C++ di ciascuno dei tre modelli. Se non c'è più, e il nostro grafo non esclude 0 / 0 o il numero più piccolo diviso -1, scrivere l'avviso. Questa versione non l'ho provata. `tools/g_div.py` (con `FRONT_PLAIN=all`) copre la famiglia e può entrare fra i generatori.

## Cosa ho verificato
- **Codice letto:** la modifica intera, tutto `graph.py`, `cxx.py`, `execute.py`, `tree.py`, `check.py`, `schedule.py`; di `netlist.py` le righe 66-330, 480-600 e 770-960; `by_hand.py`, `known.py` e `guarded.py` solo nella parte cambiata; `PIANO.md` fino alla riga 170 e le parti cambiate di `CONSEGNA.md`.
- **Circuiti a mano:** circa 90, in `findings/` e `findings/s/`. Fra questi: strutture, unioni, interfacce, porte logiche, tre stati, asserzioni, coda fra due clock, memoria cache, sommatore con la virgola, decodificatore RISC-V. Fuori dai rilievi qui sopra: uguali, fermate già nel piano, o avviso giusto. Due (`s04`, `t01`) non li accetta Verilator.
- **Circuiti a caso:** circa 1.400, semi 700.000.000-709.000.024, con otto generatori miei in `tools/`. Fuori da `g_div`: nessun "diverso", nessun "senza avviso". Un "senza testimone" (`g_inst_706001135`): rifatto a mano, il nostro valore 0x7ffffff è giusto.
- **La parte nuova della decima lettura:** `test_graph.py`, 300 grafi e 7.500 espressioni, 0 errori. 339 circuiti con elementi di array scritti un bit alla volta (`g_elem`): 0 differenze.
- **`by_hand.py`:** rifatto, 5 circuiti, 1.200 prove l'uno, 0 differenze dal nostro valore. Come dice il documento.
- **Tempi di traduzione:** trasposta con maschera 64 x 64 2,4 s, moltiplicatore 48 x 48 4,5 s, arbitro da 256 1 s, riporto da 2.048 bit 11 s. `r2048` 5,1 s e `r4096` 20,5 s, contro 3 e 14 del piano: la macchina era occupata da altri, quindi non lo conto.
- **Numeri dei documenti:** 5.814 casi noti, 17 "written over", 6.114 righe, 84 generatori: veri.

## Cosa NON ho verificato
- La lista nota intera, le corse lunghe e ChiBench dal posto 4.000: vietati dalla pagina comune.
- Le correzioni proposte sui casi noti.
- Il resto di `netlist.py`, `moment.py` e `bench.py`: non li ho letti in questa lettura.
- `guarded.py`: letto, non eseguito. Quindi "17 su 17" non l'ho rifatto.
- Quanto spesso A1, A2 e A3 capitano in circuiti di clienti: non ho un dato.

## Passi della skill
- **Fatti da me:** ricerca della modifica, lettura completa, casi limite, controlli allentati (trovato A2: il controllo di `itself` è stato ristretto troppo), `specialists/cross-cutting.md`, che è l'unico file della cartella, e prova di ogni rilievo.
- **Saltati perché scrivono nella cartella personale o mandano dati:** avvio e fine di gstack, telemetria, `gstack-review-log`, `gstack-gate-diff`, `gstack-review-precision`.
- **Saltati perché usano servizi esterni:** `gh`, `git fetch`. Base usata: `12ba1816`, come da consegna.
- **Saltati per ordine di chi mi ha lanciato:** altri agenti e correzioni del codice. Il revisore di un'altra famiglia (Codex) non è installato.
