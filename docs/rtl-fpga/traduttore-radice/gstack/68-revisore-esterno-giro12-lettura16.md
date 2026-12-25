> **Sedicesima lettura del giro 12 (25/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `de5c15ca`. I rilievi sono corretti dopo questa lettura, o scritti fra i limiti del piano. Circuiti e programmi: `lab/rtl-fpga/traduttore-radice/casi/round12/pass16/reviewer_b/`.

NON PULITO: 0 CRITICO, 2 ALTO, 4 MEDIO, 1 BASSO

Lettore B, sedicesima lettura del giro 12. Codice letto: `de5c15ca`. Tutto è in `/tmp/rev_g16_b` (`findings/`, `tools/`).
**Nessun valore diverso da Verilator, nessun guasto del traduttore, nessun "senza avviso" del giudice.** I due alti sono forme dove tutte le versioni di Verilator e noi diamo lo stesso valore, lo standard ne dà un altro sicuro (0 o 1, non x), e non esce nessun avviso.

| n. | voto | cosa | dove | nato con l'ultima modifica? |
|---|---|---|---|---|
| F1 | **ALTO** | `assign y = pick(sel);` con `pick` che legge da sé `a`, `b`, `c`: per lo standard `y` non cambia quando cambia solo `b`; noi e Verilator sì. Nessun avviso (con `always @*` lo stesso codice ce l'ha) | `front/standard.py:23` e `:26`: si guardano solo i nodi `ALWAYS` | no |
| F2 | **ALTO** | `x inside {...}` con `x` con il segno e i valori senza segno e più larghi (o un intervallo senza segno, anche della stessa larghezza): Verilator confronta con il segno, lo standard senza. Nessun avviso | manca in `front/standard.py`; in Verilator `V3Width.cpp`, `visit(AstInside*)` | no |
| F3 | MEDIO | Avviso falso "a variable that a process of logic reads before ... it writes it" su **ogni** processo di logica che scrive un array non impacchettato, anche se non lo legge mai. Mostra solo 3 nomi: quello vero può restare fuori | `front/netlist.py:257` con `front/execute.py`, `array` (`self.seen(var)` anche in scrittura) | **sì** |
| F4 | MEDIO | Avviso falso "a write past the end" su ogni ciclo `for (int i...)` dentro una funzione o un task che scrive `f[i]`. Mostra solo 3 righe: una scrittura vera fuori misura può restare fuori | `front/execute.py:384-388`, `front/standard.py`, `fitting` (ramo `found[None]`) | **sì** |
| F5 | MEDIO | `reg [3:0] y = 1; always @* y = T;` con `T` parametro: per lo standard il processo non parte mai e `y` resta 1; noi e Verilator 7. Nessun avviso | manca in `front/standard.py` | no |
| F6 | MEDIO | `v inside {TABELLA}` (un array) si ferma: "CMETHODHARD is not supported". Non è nella sezione 3 | `front/execute.py` | no |
| F7 | BASSO | Il piano dice: dove lo standard dà `x`, anche leggendo fuori da un array, "qui c'è 0". Falso: `v[i + 1]` con `i = 7` dà `v[0]` | `PIANO.md`, sezione 3, "Vale per ogni circuito" | no |

Ambiente: `. tools/env.sh`. `tools/vals.py FILE` stampa le uscite di Verilator accanto a quelle calcolate da me; `tools/jj.py FILE` giudica ogni `t_*` con `FRONT_PLAIN=all`; `tools/fsim.py FILE TOP PASSI USCITE customer,-O0,-O3,public` prova le quattro versioni.

## F1. ALTO: funzione che legge altri segnali dentro un `assign`

`findings/a/f1.sv`:
```
module t_m1(input [1:0] sel, input [7:0] a, b, c, output [7:0] y);
  function [7:0] pick(input [1:0] s); case (s) 0: pick = a; 1: pick = b; 2: pick = c; default: pick = 8'h00; endcase endfunction
  assign y = pick(sel); endmodule
```
Passi `sel=1,a=1,b=2,c=3; b=9; b=20; sel=0; sel=1` (esadecimale), uguale per normale, `-O0`, `-O3`, `--public-flat-rw`:
```
Verilator e noi:  2  9  14  1  14
standard:         2  2   2  1  14
jj.py: t_m1 (assign)    | same | 0 differenze, NESSUNA NOTE
       t_m2 (always @*) | same | NOTE an `always @*` that calls a function that reads other variables by itself ...
```
- **Perché il giusto è l'altro.** IEEE 1800-2017, 10.3.2: l'assegnamento si rifà quando cambia un operando dell'espressione a destra; 4.9.1: il processo è sensibile agli elementi dell'espressione. Lì c'è solo `sel`. Guardare dentro le funzioni è una regola del solo `always_comb` (9.2.2.2.1). È la stessa ragione per cui il progetto dà già l'avviso su `always @*`.
- **Dubbio.** Non ho un secondo simulatore qui: il valore dello standard è letto dal testo (a memoria, i numeri dei paragrafi non li ho riaperti), non misurato.
- Stesso buco in `wire w = f(a);`, in una porta `.i(f(a))` e in un `assign` che fa da clock (`s3.sv`: `t_fa1`, `t_fa2`, `t_fa3`; `s8.sv`: `t_a4`; `sa.sv`: `t_e4`).
- **Correzione provata in una copia** (`findings/a/f1_proposed.diff`, due righe): `hidden(p, at)` anche per `ASSIGNW` e `PIN`. L'avviso esce su `t_m1`, `t_fa1`-`t_fa3`, `t_e4` e non su `t_e1` (processo con clock). Non provata sui casi noti.

## F2. ALTO: `inside` con un numero con il segno e valori senza segno

`findings/a/f4.sv` e `f5.sv`:
```
t_z1: input signed [3:0] a;  i = a inside {8'h0f};  e = a == 8'h0f;  w = a ==? 8'h0f;  c = case (a) inside 8'h0f;  r = a inside {[8'h0e:8'h0f]};
  a=15:  Verilator (4 versioni) e noi:  i=0 e=1 w=1 c=1 r=0      standard: tutti 1
t_z2: lo stesso con 8'hff:
  a=15:  Verilator e noi:               i=1 e=0 w=0 c=0 r=1      standard: tutti 0
t_u1: input signed [7:0] a;  i = a inside {[8'h80:8'hbf]};  j = a inside {[8'h20:8'h90]};  k = a >= 8'h20 && a <= 8'h90;
```
Il giudice: `same | 0 differenze`, **nessuna NOTE** su nessuno.
- **Perché il giusto è l'altro.** IEEE 1800, 11.4.13: `inside` confronta con `==?` (`>=` e `<=` per gli intervalli); 11.8.1: se un operando non ha il segno, il confronto è senza segno, quindi `a` si allunga con gli zeri. Verilator stesso dà il valore giusto per `==`, `==?` e `case ... inside`, scritti accanto con gli stessi numeri: solo `inside` è diverso.
- **Causa.** `V3Width.cpp`, `visit(AstInside*)`: `numeric = nodep->exprp()->dtypep()->numeric()`, cioè il segno viene solo dal primo operando, mai dagli altri.
- **Come l'ho trovato.** Un generatore mio con un calcolatore dello standard scritto da zero (`casi/round12/generators/w16b.py` nella mia copia, `tools/orc.py`): i semi 900200024 e 900200041.
- **Perché ALTO, e il dubbio.** Una costante con la larghezza (`8'h0f`) è senza segno, ed è il modo normale di scriverla. Serve però un segnale con il segno: chi lo ritiene raro può leggerlo come MEDIO.
- **Correzione (non provata):** in `standard.py`, un avviso per ogni nodo `INSIDE` con il primo operando con il segno e almeno un valore (o estremo) senza. I tipi si leggono nell'albero del passo `width` o prima.

## F3. MEDIO: avviso falso su ogni array scritto in un processo di logica

`findings/a/s5.sv`, `t_p4`: il processo scrive `m` e non lo legge mai.
```
logic [3:0] m [4]; always_comb for (int i = 0; i < 4; i++) m[i] = v[i*4 +: 4]; assign y = m[s];
-> NOTE a variable that a process of logic reads before, in the text, it writes it: ... t_p4.m at line 1
```
Il codice di prima (`67ec78e0`, rifatto con `tools/jjo.py`) non dà niente. Anche `t_n2`, `t_n3`, `t_n5`, `t_n7`, `t_n8` (`s4.sv`), tutti giusti.
- **Nasconde quello vero.** `findings/a/hide2.sv`: tre array scritti bene e `en` letto davvero prima di essere scritto. L'avviso nomina `aa`, `bb`, `cc` e **non** `en`.
- **Causa.** `Runner.array` chiama `self.seen(var)` (che riempie `reads`) anche con `writing=True`.
- **Correzione (non provata):** per questo avviso contare solo le letture vere, con un insieme a parte riempito quando `writing` è falso; `reads` serve com'è ad altri controlli.

## F4. MEDIO: avviso falso su ogni ciclo dentro una funzione

`findings/a/sf.sv` (`t_x1`-`t_x4`), `sg.sv` (`t_y1`, `t_y2`, `t_y4`), `s6.sv`:
```
function automatic [7:0] f(input [7:0] g); for (int i = 0; i < 8; i++) f[i] = g[7-i]; endfunction
-> NOTE an index with more bits than it needs: a write past the end goes to another element ...
```
L'indice va da 0 a 7 su 8 bit: non esce mai. In un `always_comb` (`t_w2`) l'avviso non c'è; con `integer k` e una funzione non `automatic` neanche. In `67ec78e0` i `t_w*` non lo davano.
- **Nasconde quello vero.** `findings/a/hide.sv`: tre funzioni giuste (righe 3, 5, 7) e una scrittura vera fuori misura a riga 9 (`m[i + 1]`). L'avviso dice "line 3, line 5, line 7", **non** la 9. Le prove di `past_end.py` non hanno funzioni e contano solo se l'avviso c'è.
- **Causa.** Nella funzione Verilator ha già aperto il ciclo: l'indice arriva come numero, l'espressione intera (`i`) non si sa quanto vale, e `fitting` la mette in `found[None]`, "sempre sbagliata".
- **Correzione (non provata):** se l'espressione è fatta solo di variabili locali della funzione, contare i valori dei numeri già tagliati insieme ai giri del ciclo; almeno, mettere questi casi incerti in fondo all'elenco e quelli sicuri per primi.

## F5. MEDIO: `always @*` che non legge niente

`findings/a/s9.sv`, `t_c1`: `reg [3:0] y = 1; parameter T = 7; always @* y = T; assign z = y;` dà `z = 7` in tutte e 4 le versioni e da noi, nessuna NOTE. Per lo standard (9.2.2.2.2) `always @*` aspetta un cambiamento, qui non ce n'è nessuno, e `z` resta 1. Con il valore iniziale dato da un `initial` un avviso esce già (`c1.sv`, `t_c1a`). MEDIO perché serve anche un valore iniziale: senza, lo standard dà x. **Correzione (non provata):** avviso su un `ALWAYS` con `COMBO_STAR` senza letture di variabili, se ciò che scrive ha un valore nella dichiarazione.

## F6. MEDIO: `inside` con un array

`findings/a/si.sv`, `t_j1`: `localparam logic [7:0] C [2] = '{8'h0f, 8'h03}; assign z = v inside {C};` -> `stop: CMETHODHARD is not supported`. Verilator lo fa giusto (1 con 3, 0 con 1). Né il piano né la consegna nominano la forma. **Correzione:** un confronto per elemento, o una riga nella sezione 3.

## F7. BASSO: "qui c'è 0" non è vero per gli indici tagliati

`findings/a/s2.sv`, `t_rd1`: `input [2:0] i; assign y = v[i + 1];` con `i = 7`: `y = 1` se `v = 1`, `y = 0` se `v = 254`, cioè `v[0]`. Lo stesso in `t_rd2` con una memoria (`m[8]` dà `m[0]`, 9). In scrittura l'avviso c'è, in lettura no, e il piano dice 0. Basta correggere la frase.

## Cosa ho verificato / cosa NON ho verificato

**Verificato**
- 211 circuiti piccoli scritti a mano (`findings/x/`), quasi tutti giudicati con `FRONT_PLAIN=all`; per circa 110 ho calcolato a mano il valore dello standard e l'ho confrontato con Verilator.
- 6 circuiti in stile chip vero (`findings/r/`): fifo fra due clock, registri su bus con interfacce e pacchetti, SHA-256, TAP JTAG, clock con cancelli e divisori per 3, cache a 4 vie. Tutti uguali.
- Generatore mio `w16b` (istruzioni a caso, segni, larghezze fino a 130 bit, cicli con `break`/`continue`, `case`, task): 36 circuiti dal giudice, tutti uguali. Con il mio calcolatore dello standard contro Verilator: oltre 130 circuiti da 60 ingressi. Le differenze rimaste, dopo aver corretto tre errori del mio calcolatore, sono solo F2; tolta quella forma, circa 100 circuiti senza differenze (semi da 900300000, corsa fermata da me prima della fine).
- Tempi: 15 famiglie mie a tre misure (`tools/sc.py`). Nessuna lenta per colpa del traduttore. La più pesante: 800 registri con un nome ciascuno in un `case`, 19 s di traduzione (misurati con il profilo acceso) dopo 15 s di Verilator per una sola lettura.
- F3 e F4 rifatti sul codice `67ec78e0`: lì gli avvisi falsi non ci sono.
- Avviso sulle scritture fuori misura: 14 forme (task, funzioni, interfacce, struct, `+=`, `++`, concatenazioni, cicli): c'è sempre.

**NON verificato**
- Nessun secondo simulatore qui: i valori dello standard sono calcolati da me, e i paragrafi di IEEE 1800 sono citati a memoria.
- Le correzioni di F2-F7 non le ho provate; quella di F1 solo su circuiti piccoli, non sui casi noti.
- Non ho rifatto `known.py`, `scale.py`, `past_end.py`, i generatori del progetto, né le corse lunghe; non ho aperto le raccolte.
- Dei documenti ho letto la sezione 3 e la regola R5 del piano e `LEGGIMI.md`, non tutto `CONSEGNA.md`. Il codice l'ho letto a pezzi, non riga per riga.
