> **Cinquantesima lettura del giro 12 (31/12/2026): NON pulita per questo lettore.** Rapporto salvato così come l'ha scritto il lettore, sul codice `ee1032a8`. I rilievi sono corretti, o scritti fra i limiti, dopo questa lettura (`CONSEGNA.md`, cause 394-400).

NON PULITO: 0 CRITICO, 1 ALTO, 1 MEDIO, 4 BASSO, 1 AVVISO

Lettura 50, revisore B. Codice `ee1032a8`. Circuiti in `findings/`, strumenti in `tools/`. Le prove si rifanno dopo `source /tmp/rev_g50_b/env.sh`.

| N. | Voto | Cosa | Nato con le ultime correzioni? | Circuito |
| --- | --- | --- | --- | --- |
| F1 | ALTO | Il giudice si rompe (`GUASTO`) su un pezzo di elemento in una griglia, anche con gli indici tutti controllati: `if (a < 5 && b < 5) x[a][b][3:1] <= d` | sì (`Runner.turned`) | `F1/f1j.sv`, `f1g.sv`, `f1b.sv`, `f1d.sv` |
| F2 | MEDIO | Fermata falsa: corsie spostate a stadi, `if (t >= 0) x[l+1][t] = ...` | no | `F3/v4.sv`, `t6.sv` |
| F3 | BASSO | Avviso falso su `t[set][way].v <= 1` con tutti gli indici controllati | sì (`Runner.middle`) | `F2/f2a.sv`, `f2d.sv`, `f2e.sv` |
| F4 | BASSO | Avviso falso su `if (p < 40) m[p] <= d` con `int p = base + off` | no | `F3/v5.sv`, `v7.sv`, `v1.sv`, `v2.sv` |
| F5 | BASSO | Avviso falso "writes with <= more than once" con due `if` che non sono mai veri insieme | no | `n/r1.sv`, `d/d05.sv` |
| F6 | BASSO | Il reset è preso per un clock quando clock e reset arrivano in una struttura | no | `p/c3.sv`, `c1.sv` |
| A1 | AVVISO | Una riga oltre la fine che ricomincia da capo scrive un'altra riga, e manca l'avviso: struttura in due livelli, o tre indici | la regola è nuova e non li vede | `F1/f1a.sv`, `h01`-`h04.sv` |

## F1, ALTO: il giudice si rompe su un pezzo di elemento di una griglia

Circuito più piccolo (`findings/F1/f1j.sv`), dove niente può uscire:

```
module f1j(input logic clk, input logic we, input logic [7:0] a, b, input logic [2:0] d, output logic [4:0][4:0][3:0] x);
  always_ff @(posedge clk) if (we && a < 5 && b < 5) x[a][b][3:1] <= d;
endmodule
```

Uno vero (`findings/F1/f1g.sv`): pesi caricati a metà per volta, 5 righe, 4 colonne, 12 bit. Il contatore delle righe torna a 0 dopo 4, quindi niente esce mai.

```
always_ff @(posedge clk) if (v) begin if (h) w[r][c][11:6] <= d; else w[r][c][5:0] <= d; end     // logic [4:0][3:0][11:0] w
```

Comando: `python3 -I check.py /tmp/rev_g50_b/findings/F1/f1j.sv f1j -` (uguale con `f1g`)

```
GUASTO: ErroreFnx('add: 3 argomenti invece di 2') op:94 < put:2383 < asked:2473
```

Lo stesso con `w[r][c][11] <= s` (`f1b.sv`) e in logica con `t[r][c][2] = d` (`f1d.sv`). La versione prima (`base/`) su `f1b`, `f1d`, `f1g`, `f1j` e `f1k` dice `0 differenze ... proved for all the states`. Quindi è nato con la causa 392 (4). L'esito `broken` è fra quelli che contano come errore (`FAILED` in `check.py`).
La traduzione da sola finisce, e il netlist è giusto: si rompe `net.asked`, cioè il giudice, e il circuito resta senza giudizio. A caso: `gdim.py` 1 su 720 con intervalli da 0, 8 su 470 con intervalli qualsiasi (`RANGES=1`), `garr.py` 2 su 147 (semi 36 e 64), un generatore scritto per altro. Succede quando la dimensione della griglia non è una potenza di 2 e la somma dei massimi degli indici passa i bit della posizione.

Riga: `execute.py`, `turned`: `whole = g.op("add", w + 4, [g.fit(x, w + 4) for x in sides])`. Con riga, colonna e un pezzo costante le parti sono tre, ma `add` in FNX-IR ne ha due. Il grafo poi calcola solo le prime due. Con `h01.sv` si vede anche questo effetto: per `t[r][j][k]` il conto perde la riga e l'avviso non esce (vedi A1).

Correzione: sommare due alla volta, `functools.reduce(lambda x, y: g.op("add", w + 4, [x, y]), ...)`. Provata in memoria (`tools/patched.py`): `f1b`, `f1d`, `f1g`, `f1j` e i due casi di `garr.py` tornano `0 differenze`. Conviene anche che `graph.op` rifiuti un numero di argomenti sbagliato.

## F2, MEDIO: fermata falsa su corsie spostate a stadi

`findings/F3/v4.sv`: 16 corsie, ogni stadio le sposta di 1, 2, 4, 8 posti; è il modo solito di togliere i buchi fra i dati validi.

```
automatic int t = gap[l][i][l] ? i - (1 << l) : i;
if (t >= 0) begin x[l+1][t] |= x[l][i]; gap[l+1][t] |= gap[l][i]; end
```

`python3 -I check.py findings/F3/v4.sv v4 -`: `FERMATO: line 5: bits that may be written past the end of an element of an array, where Verilator writes them in the next element`. Uguale con `t6.sv` (32 corsie, 3 stadi).
Il posto è sempre fra 0 e `i`, quindi non esce mai. Con 8 corsie (`v9.sv`), o con un solo stadio (`s1.sv`), si traduce. La sezione 3 del piano ferma le scritture che **possono** finire oltre: questa non può. Con 16 corsie e righe più strette (`t7.sv`) si traduce, con un avviso falso.
C'era anche prima (`base/` si ferma allo stesso modo).

Riga: `execute.py`, ramo `ARRAYSEL` di `assign` (`raise Stop ... in the next element`), e `within` in `graph.py`. `t` vale `c ? -4 : 0` e la strada dice `t >= 0`, ma `c` dipende da più di 10 bit (`TRIED`): `within` rinuncia, anche se basta provare `c` a 0 e a 1.
Correzione: in `within` prendere come una foglia sola una condizione di `mux` che sta sia nella strada sia nel posto.

## F3, BASSO: avviso falso su `t[riga][colonna].campo`

`findings/F2/f2a.sv`: `if (fill && set < 6 && way < 3) begin t[set][way].v <= 1'b1; ... end` con `w_t [5:0][2:0] t`. Esce "bits that may be written past the end of a field of a struct, or of an element of a vector with more than one dimension", e niente può uscire. In lettura uguale (`f2d.sv`). La versione prima non lo dava.
Con circuiti a caso (`tools/gdim.py 1000 1120`): avvisi falsi 4 prima, 18 adesso. Su 720 circuiti sono 124. Questo avviso non scusa differenze nel giudice (non ha variabili), ma scusa ogni differenza in `other_simulator.py`.

Riga: `execute.py`, `middle`: `at` è il posto intero, riga compresa (`set * 15 + way * 5`), e viene confrontato con `last`, che è il massimo dentro **una** riga. Dalla seconda riga in poi risulta sempre fuori.
Correzione: guardare solo la parte dell'indice suo. In `tools/patched.py` c'è una prova: i falsi tornano 4, ma con tre livelli e quello di mezzo non controllato (`gdim.py 1360 1480`) manca un avviso giusto, quindi va rifinita.

## F4, BASSO: avviso falso con una posizione `int`

`findings/F3/v5.sv`: `int p; assign p = base + off;` (8 e 3 bit senza segno), poi `if (we && p < 40) q[p] <= d;`. Esce "an index with more bits than it needs". `p` non è mai negativo e la condizione lo ferma a 39. Con `wire [8:0] p` (`v6.sv`) l'avviso non esce. Uguale con una memoria (`v7.sv`).

## F5, BASSO: avviso falso su due scritture che si escludono

`findings/n/r1.sv`: `if (div == 3) s <= 1; if (div == 7) s <= 0;` e `always_ff @(posedge s)`. Esce "a process writes with <= more than once ... may be one more edge", ma le due condizioni non sono mai vere insieme. Con `else if` (`r2.sv`) e con `case` (`r3.sv`) non esce.
Riga: `netlist.py`, `flashes` (`rewritten_later`): basta non contare due scritture se `never(both(a, b))`.

## F6, BASSO: il reset preso per un clock dentro una struttura

`findings/p/c3.sv`: `cr_t c` con dentro `clk` e `rst_n`, passata a un modulo che scrive `always_ff @(posedge c.clk or negedge c.rst_n) if (!c.rst_n) ...`.
`python3 -I check.py .../c3.sv c3 -` prova `[clk=2@0,rst_n=6@1]`: 6 registri e 32 operazioni. Con `clk=2` scritto a mano: 2 registri e 7 operazioni. I valori sono giusti tutti e due, ma chi non scrive il clock ha un circuito più grande e un reset che batte come un clock. Con una `interface` (`c5.sv`) va bene.
Riga: `netlist.py`, `tested` e `read` in `clocks_of`: guardano solo variabili di 1 bit, e qui `c` ne ha 2. Correzione: guardare i bit letti (`c.rst_n`), non la variabile intera. È la stessa cosa della causa 393, in un posto non guardato.

## A1, AVVISO: la riga oltre la fine che ricomincia da capo, dove la regola nuova non guarda

`findings/F1/f1a.sv`: 3 vie, 8 posti, struttura di 10 bit, 240 bit in tutto. `t[way][set].v <= 1'b1` con `way = 3`, `set = 2`: il posto è 269, Verilator tiene 8 bit e scrive il bit 13, cioè `t[0][1].tag[3]`. Per lo standard non si scrive niente. Eseguito con il C++ di Verilator (`tools/sim.sh`): `... 00002000`. Il nostro valore è lo stesso di tutti i modelli, e non c'è nessun avviso.

Due motivi, tutti e due in `turned`:
1. con un campo dopo i due indici la somma più esterna ha 32 bit (`32'h9 + EXTEND(ADD a 8 bit)`), e `w` si prende da lì: il taglio è nella somma interna (`f1a`, `h03`, `h04`; `gdim.py` 1076, 1081, 1189, 1462);
2. con tre indici il conto perde la terza parte, come in F1 (`h01`, `h02`: `t[r][j][k] <= d` con `k < 10`).

Correzione: guardare ogni `ADD` con la sua larghezza, e sommare due alla volta. Con la prova in memoria l'avviso esce in tutti e cinque.

La causa 392 (4) di `CONSEGNA.md` dice che questa forma ora ha l'avviso: è vero per `v[r][i]`, non per queste due.

## Cosa ho verificato

- Il codice nuovo (`git diff 898bf37e..HEAD`), letto tutto; di `execute.py`, `netlist.py`, `graph.py`, `standard.py` ho letto solo i pezzi che servivano.
- 222 file scritti a mano (cartelle `a b d e f k m n p u w x F1 F2 F3 sj`; in `u`, `w`, `F2` e `t1`-`t5` ho guardato solo gli avvisi, il resto l'ha giudicato il giudice): code con due clock, arbitri, file di registri con clock spento da latch, ponte AXI-APB, un processore, moltiplica e somma in virgola mobile, crossbar con interfacce, SPI, JTAG, cambio di clock, matrice sistolica con scan, indirizzi di tensori, requantizzazione, due banchi, rinomina dei registri, ROB, CAM, liste collegate, Viterbi, ECC, CRC, Keccak, SHA. Quasi tutti giudicati anche contro `-O0`. **Nessun valore sbagliato.**
- Contro Icarus dove li legge: le differenze rimaste sono sue (espressione su una porta più larga, `always @*` che non parte al tempo 0) o la corsa fra latch e registro già scritta nel piano (`k02`).
- 1.250 circuiti a caso di `tools/gdim.py` (scritture a posti che cambiano in vettori a 1-3 livelli, con il valore giusto calcolato dal programma): nessun valore sbagliato con indici dentro; senza avviso solo la forma A1.
- 147 di `tools/garr.py` (array scritto e riletto nello stesso processo con cicli, `if`, `break`), senza dimostrazione: 145 uguali, 2 F1.
- Due clock che si muovono insieme: 6 circuiti con tre coppie di periodi, tutti uguali.
- L'avviso sul filo letto fra due `=` (`x01`-`x10`) e quello sull'indice tagliato (`u01`-`u10`): giusti tutti.
- Errori messi apposta: `misread.py` su 6 circuiti e `unseen.py` su 3, nessuno scusato. Uno (`GT` letto come `GTE` in `c01`) rompe il giudice: è F1.
- Tempi, 35 disegni a 1-5 misure, processore di lettura, traduzione e avvisi insieme. I più pesanti: rete 8x8 di 64 router 70 s e 1 GB (4x4: 15 s, quindi cresce come le celle); matrice sistolica 32x32 con clock spento per riga 42 s e 1,2 GB; permutazione di 1.024 posti 57 s; rotatore di 512 byte con il resto della divisione 12 s e 0,5 GB.
- I generatori `closes`, `loops`, `ties`, `by_zero`, `lanes`: 12 circuiti ognuno, nessun difetto.

## Cosa NON ho verificato

- Il pezzo nuovo di `cxx.py` (`shift`), `growing` e `elsewhere` di `standard.py`: letti, provati solo con pochi circuiti.
- `solver.py` e `proof.py` non li ho riletti. Le corse lunghe del progetto e l'elenco dei casi noti non li ho rifatti. ChiBench non l'ho aperto.
- La correzione in `tools/patched.py` è una prova in memoria: quella di F1 regge, quella di F3 va rifinita. Il repository non è cambiato.
