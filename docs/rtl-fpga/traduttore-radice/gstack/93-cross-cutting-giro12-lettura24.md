> **Ventiquattresima lettura del giro 12 (26/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `e4ce104d`. I rilievi sono corretti dopo questa lettura. Circuiti: `lab/rtl-fpga/traduttore-radice/casi/round12/pass24/reviewer_c/` e le tabelle in `casi/tables/`.

NON PULITO: 0 CRITICO, 4 ALTO, 3 MEDIO, 0 BASSO

# Lettura 24, giro 12: lettore C (tabella "regola per posto")

Codice letto: `e4ce104d` (base `232c26fa`). Circuiti in `/tmp/rev_g24_c/findings/` (`F/` = uno per rilievo, `t/` = tabelle, `time/` = tempi), programmi in `/tmp/rev_g24_c/tools/`. Prima di ogni comando: `source /tmp/rev_g24_c/env.sh`.
- `FRONT_PLAIN=all python3 -I check.py FILE top -` (da `front/`).
- `bash tools/vq.sh FILE top "a=10 s=f0" y e`: quattro Verilator (normale, -O0, -O3, --public-flat-rw). `y` è la forma, `e` il valore giusto scritto senza dubbi.
- `python3 -I tools/tab.py findings/t/NOME.txt -v`: molte forme in un file, una per riga; dice dove `y != e` e sulla riga non c'è nessun avviso.

In tutti i rilievi noi diamo lo stesso valore di Verilator, e `check.py` dice `0 differenze`: manca l'avviso.

| n | voto | cosa | circuiti | riga di `front/` | nato con l'ultima modifica |
|---|---|---|---|---|---|
| F1 | ALTO | conversione dentro una conversione, nella logica di tutti i giorni: `16'(16'(x >>> 1) + x[0])`, `acc <= 32'(acc + 32'(s >>> 4))`. Lo spostamento perde il segno | `F/C_round.sv`, `F/C_reg.sv`, `F/C_cast.sv`, `t/c2.txt`, `t/c3.txt` | `standard.py` 452 (`again`) | sì: regola nuova (causa 131) chiusa a metà |
| F2 | ALTO | scrittura oltre la fine di un campo di una struct, o di un elemento di un vettore a più dimensioni: `r.pend[idx] <= 1` con 5 bit e un indice di 3 scrive nel campo accanto | `F/G_field_only.sv`, `F/G_lane_only.sv`, `F/G_comb.sv`, `t/p3.txt` | `execute.py` 632 e 658, `standard.py` 1302 (`cut`) | no |
| F3 | ALTO | `inside` con un intervallo fra meno e più dentro una funzione calcolata prima del circuito | `F/A_fi2.sv`, `t/fm1.txt` | `standard.py` 755 (`seen_`) | sì: la condizione nuova `seen_` (causa 132) |
| F4 | ALTO | larghezze, dimensioni, `enum`, repliche, `+:`, limite di un `generate for`: le regole su ciò che è calcolato prima non ci guardano | `F/B_width.sv`, `F/B_sum.sv`, `F/B_enum.sv`, `F/B_gen.sv`, `t/mx1.txt` | `standard.py` 244 (`constant`) | no |
| F5 | MEDIO | funzione con un argomento `output`, `inout` o `ref`: due regole non vedono che cambia la variabile data | `F/H_dep.sv`, `t/d2.txt`, `t/d3.txt` | `standard.py` 1155 (`reached`) | no |
| F6 | MEDIO | valori dati ai parametri di una `class`: nessuna delle regole sui parametri li guarda | `F/D_cls.sv`, `t/pm.txt` (`cls`, `clsl`) | `standard.py` 573 (`at_parameters`) | no |
| F7 | MEDIO | due classi con parametri, stesso nome in due package e stesso valore: Verilator usa la prima per tutte e due | `F/F_cls.sv`, `t/e1.txt` | nessuna regola | no |

## F1. Conversione dentro una conversione (ALTO)

```systemverilog
module top(input signed [15:0] x, input signed [31:0] acc, output [15:0] y, e, output [31:0] q, r);
  assign y = 16'(16'(x >>> 1) + x[0]);            // metà, arrotondata
  wire signed [15:0] h = x >>> 1; assign e = h + {15'd0, x[0]};
  assign q = 32'(32'(acc >>> 8) + acc[7]);        // accumulatore scalato, arrotondato
  wire signed [31:0] k = acc >>> 8; assign r = k + {31'd0, acc[7]};
endmodule
```
- `check.py`: `0 differenze`, nessuna NOTE.
- `vq.sh C_round.sv top "x=8000 acc=80000000" y e q r`: tutti e quattro `y=4000 e=c000 q=800000 r=ff800000`. Giusto: c000 e ff800000 (-32768 / 2 = -16384, non +16384).
- Con un registro (`C_reg.sv`, `acc <= 32'(acc + 32'(s >>> 4))`): `0 differenze`, nessuna NOTE; `other_simulator.py`: `DIFF acc at tick 4: Icarus ffffff02, ours fffff02`. Icarus è d'accordo con il valore giusto anche su `C_round.sv`.
- **Perché il giusto è quello:** quello che sta dentro una conversione si calcola da solo (6.24.1), quindi `x >>> 1` tiene il segno di `x`. E Verilator si contraddice: `a + 16'(s >>> 2)` senza la conversione di fuori è giusto (`q=c` in `C_cast.sv`), con quella di fuori no (`y=400c`).
- **Dove succede** (`t/rm1.txt`, 24 forme in 71 posti; `t/c2.txt`, `t/c3.txt`): conversione di fuori della stessa larghezza, `ty'(...)`, `'{...}` di una struct packed, estremo di un `inside [..]`, numero confrontato con `inside`, indice di un array in `always_comb`; anche con `/` (`16'(a + 16'(ss / s))`). In `always_comb`, `always_ff`, funzioni, task, package, classi, interfacce, `generate` (`t/cm.txt`, riga 13 di ogni posto). Anche nel valore di un `localparam`, di un parametro dato a un'istanza e in una larghezza (`t/c3.txt` 0, 1, 4, 5).
- **Causa da noi.** `again` guarda solo ciò che è calcolato prima del circuito. Il testo dell'avviso e la causa 131 di `CONSEGNA.md` dicono che la seconda lettura succede solo lì: non è vero.
- **Correzione provata** (`findings/fix_AC.diff`, funzione `recast`): per ogni conversione con dentro uno spostamento o una divisione con il segno, si guarda nell'albero dopo `width` se lì il segno non c'è più. Tutti i casi nella logica prendono l'avviso. Esce anche in 5 righe di `c3.txt` dove il valore è giusto. Restano fuori i valori dei parametri (4 righe di `c3.txt`): lì `again` chiede `id(root) in at["ways"]`. Non passata sui casi noti.

## F2. Scrittura che finisce nel campo accanto (ALTO)

```systemverilog
module top(input clk, rst, input [2:0] idx, input set, input [7:0] id, output [12:0] y);
  typedef struct packed { logic [7:0] id; logic [4:0] pend; } ent_t;   // 5 richieste, indice di 3 bit
  ent_t r;
  always_ff @(posedge clk)
    if (rst) begin r.id <= id; r.pend <= '0; end
    else if (set) r.pend[idx] <= 1'b1;
  assign y = r;
endmodule
```
- `check.py G_field_only.sv` e `G_lane_only.sv` (`logic [2:0][4:0] busy; busy[lane][bitn] <= 1`): `0 differenze`, nessuna NOTE.
- `vq.sh G_comb.sv top "n=6" y e` (`s.v[n] = 1` con `v` di 5 bit): tutti e quattro `y=40 e=0`. Il bit 6 è nel campo `w`.
- **Perché il giusto è quello:** una scrittura fuori dai limiti non scrive niente (11.5.1), e i limiti sono quelli del campo.
- Lo stesso difetto su un vettore solo ha l'avviso ("bits that may be written past the end of a vector"). `PIANO.md`, sezione 3, dice "in scrittura c'è l'avviso": qui è falso.
- Altri posti senza avviso (`t/p3.txt`): `v[1][n]`, `v[c][n]`, dentro un `for`, `v[0][n +: 2]`, `{v[0][n], ...} =`, `v[1][0][n]` di un array, campo di un elemento, funzione calcolata prima. Con l'elemento in cima, o con larghezze potenza di 2, l'avviso c'è.
- Stessa famiglia, posizione fissa (`t/p1.txt` righe 5, 6, 7, 18, 19, 20, contate da 0; codice più raro): `z.v[7 -: 2]` in una struct, `.q(v[1 +: 2])` di un'istanza, argomento `output` di un task, `[4:1][3:0]`, `v[j +: 2]` in un `for`. La causa è `partly`, che guarda solo le variabili intere e gli assegnamenti.
- **Causa da noi.** `execute.py` confronta la posizione con la larghezza di tutta la variabile (`s.width`), `cut` con i bit dell'indice: nessuno dei due conosce la larghezza del campo. `past_end.py` non scrive mai questa forma: i suoi elementi hanno sempre 2, 4, 8 o 16 posti, oppure sono array.
- **Correzione (non provata):** nell'albero dopo `width` la selezione di fuori ha ancora il tipo del campo (`fromp`): confrontare lì il valore più grande dell'indice con la larghezza vera, e aggiungere a `past_end.py` struct e vettori a due dimensioni con 3, 5, 6 posti.

## F3. `inside` in una funzione calcolata prima (ALTO)

```systemverilog
function automatic int f(input logic signed [3:0] k); if (k inside {[-4:4]}) return 3; return 6; endfunction
localparam int P = f(4'sd2);   assign y = P;  assign e = 3;
```
- `check.py A_fi2.sv`: `0 differenze`, nessuna NOTE. Cinque Verilator (`vv.sh`, anche `--no-assert`): `y=6 e=3`.
- **Perché:** 2 sta fra -4 e 4. La stessa funzione chiamata nel circuito (`A_fi.sv`, `e = f(4'sd2)`) in Verilator dà 3.
- In `t/fm1.txt` (28 forme in 32 posti di una funzione): 46 righe senza avviso, tutte di questa forma (anche con `!`). Le altre 26 forme sono a posto.
- **Causa.** `apart` scrive l'avviso solo se `seen_` non dice "con il segno". Ma l'albero dopo `width` ha la funzione guardata due volte (con il segno), mentre il numero era già stato calcolato con la prima lettura (senza).
- **Correzione provata** (`findings/fix_AC.diff`, `early_`): non fidarsi di `seen_` per ciò che sta dentro una funzione di `at["early"]`. Le 46 righe prendono l'avviso.

## F4. Larghezze e dimensioni (ALTO)

```systemverilog
localparam logic [3:0] LEN [3] = '{9, 8, 7};
logic [LEN.sum() - 1:0] bus;                 // somma su 4 bit: 8
for (genvar i = 0; i < ((K inside {[-4:4]}) ? 5 : 6); i++) ...
```
- `B_width.sv` (`logic [8'(A2 >> 8) - 1 : 0]`): y=2, giusto 3. `B_sum.sv`: y=6, giusto 3 (tutti e due su cinque Verilator). `B_enum.sv`: y=301, giusto 304. `B_gen.sv`: z=18 (24 bit), giusto 8 (tutti e due su quattro). `check.py`: `0 differenze`; nessuna NOTE per queste righe (in `B_gen.sv` ne esce una, sulla riga 6, per un'altra forma).
- **Perché:** sono le stesse forme che in un `localparam` hanno l'avviso; il valore giusto è quello che le regole di `standard.py` già dicono.
- **Dove manca** (`t/mx1.txt`, 18 forme in 32 posti): `sum()`, `8'(v >> 4)` con un vettore a più dimensioni, potenza con il segno, `16'(V >>> 2)`, in `[N-1:0]`, `[N]`, `typedef`, campo di una struct, `{N{..}}`, `+: N`, valore di un `enum`, `N'(..)`, tipo che una funzione dà, istanze in fila. Nel limite di `generate for` mancano anche `inside`, `sum()`, `$clog2` e `$bits` di un `inside`.
- **Causa.** `constant` prende solo i valori dei parametri, `generate if` e `case`, `defparam` e parametri dati a un'istanza.
- Il voto è ALTO perché cambia la forma del circuito e il posto (una larghezza) è comune; le forme lo sono meno.
- **Correzione (non provata):** in `constant` aggiungere a `here` le espressioni di `RANGE`, dei valori di `ENUMITEM`, delle repliche, delle larghezze di `+:` e `-:`, di `GENFOR`.

## F5. Argomenti `output`, `inout`, `ref` (MEDIO)

`H_dep.sv`: `function automatic logic [3:0] take(output logic [15:0] v); v = d; return d[3:0];` e poi `k = 0; if (take(k) < 8'(DEPTH)) ...` con DEPTH = 16. Il confronto è sempre vero, Verilator toglie la chiamata, e `k` non si scrive.
- `vq.sh H_dep.sv top "d=1234" y e full`: tutti e quattro `y=0 e=1234`. `check.py`: `0 differenze`, nessuna NOTE.
- La regola c'è (`dropped`, "a function that changes a variable ... does not count") ed esce se la funzione scrive una variabile del modulo (`t/d2.txt` riga 0). Con un argomento no: 9 righe su 13.
- Stessa causa, altra regola: `y = z + f(z)` con `f` che cambia `z` da un argomento non ha l'avviso "what comes first" (`t/d3.txt`, 4 righe). Lì l'ordine è libero, quindi il valore non è un errore; ma `PIANO.md`, sezione 3, dice che l'avviso c'è.
- **Causa.** `reached` toglie le variabili locali della funzione, e l'argomento è una di quelle.
- **Correzione (non provata):** per ogni `FUNCREF` aggiungere a `wrote` le variabili date agli argomenti che non sono `INPUT`.
- MEDIO perché una chiamata dentro un confronto sempre vero non è codice comune.

## F6. Parametri di una classe (MEDIO)

`D_cls.sv`: `p::lim#(.MAX(8'd200 + 8'd100))::f(x)` con `parameter logic [15:0] MAX`. `vq.sh ... "x=7777"`: tutti e quattro `y=2c e=12c`. Nessuna NOTE; lo stesso con un modulo ce l'ha.
- In `t/pm.txt` (36 forme in 14 posti: modulo, interfaccia, `defparam`, istanze in fila, `generate`, parametro passato avanti...) mancano solo nei due posti con una classe: 15 forme in ognuno.
- **Causa.** `at_parameters` guarda `CELL` e `DEFPARAM`, non `CLASSORPACKAGEREF` con dei parametri. MEDIO perché le classi con funzioni statiche si usano poco nei chip.

## F7. Due classi con lo stesso nome (MEDIO)

`F_cls.sv`: `pa::sat#(5)::f` fa `x + W`, `pb::sat#(5)::f` fa `x ^ W`. `vq.sh ... "a=ff" y e z g`: tutti e quattro `y=4 e=4 z=4 g=fa`. `z` usa la funzione di `pa`. `check.py`: `0 differenze`, nessuna NOTE.
- Con valori diversi (`#(4)` e `#(5)`), con `#()`, o senza parametri è giusto (`t/e1.txt`).
- **Correzione (non provata):** un avviso quando due `CLASS` con parametri hanno lo stesso nome in due posti.

# Cosa ho verificato / cosa NON ho verificato

**Verificato**
- 5.313 righe di tabella (`findings/t/*.txt`), una forma in un posto ognuna, con il valore giusto accanto: 18 forme per 32 posti dove si calcola prima; 28 forme per 32 posti dentro una funzione (due volte: calcolata prima, e nel circuito); 24 forme per 71 posti della logica; 36 valori di parametro per 14 modi di darli; 23 forme per 20 contenitori. Circa 400 le rifiuta Verilator o ci fermiamo noi: lì la forma non è provata.
- Dove il mio valore era diverso l'ho rifatto a mano: una ventina di volte avevo sbagliato io (per esempio `loop/0`, `cs8/6`, `asr/6` in `rm1.txt`, `clsp` in `cm.txt`, dove si vede F7). Restano solo F1-F7.
- Circa 45 forme che non sono espressioni (ritardi, `z`, `@*`, `iff`, asserzioni, `$past`, più guide) in 11 contenitori (modulo, istanza, `generate`, interfaccia, istanze in fila, modulo dentro sé stesso...): gli avvisi sono gli stessi ovunque.
- Espressioni a caso con i valori calcolati da un mio programma (`tools/ex.py`): circa 11.800 nella logica e 15.600 costanti. Senza avviso solo F1 (più un errore del mio programma, corretto).
- `standard_check.py` (`inside`, `twice`, `early`, `cast`, 400 circuiti ognuno, semi 1.450.000.100-103): nessuno senza avviso. `fuzz.py` `r_forms` e `first`, 24 ognuno: nessun esito sbagliato.
- Tempo e memoria: 19 famiglie mie a misure che raddoppiano (matrici di CRC, ordinamenti, FIFO, arbitri, macchine a stati, interfacce, albero di sommatori che contiene sé stesso, `inside` in fila): il peggiore 7,6 s fra traduzione e avvisi e 439 MB (1.024 processi). Niente cresce come il quadrato.
- Documenti: 19.442 righe di casi noti, 48 famiglie, sedici tipi, 1.420 e 2.071 righe contate. Due frasi non vere: causa 131 di `CONSEGNA.md` (F1) e "in scrittura c'è l'avviso" di `PIANO.md` (F2; in parte F5).

**NON verificato**
- Le correzioni provate non sono passate sui casi noti (il compito chiede di non lanciarli).
- Il giudice (`bench.py`, `check.py`), `cxx.py`, `moment.py` e `graph.py`: usati, non riletti riga per riga. Nessun errore messo apposta.
- Icarus non legge le forme di F2, F3, F6: lì il giusto viene dallo standard e dalla stessa cosa scritta in un altro modo. Il testo dello standard l'ho citato a memoria, non l'ho riaperto.
- Vettori più larghi di 64 bit per F1 e F2: non provati.
