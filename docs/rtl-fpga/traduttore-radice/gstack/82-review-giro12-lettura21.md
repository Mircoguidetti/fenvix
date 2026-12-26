> **Ventunesima lettura del giro 12 (26/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `b0cc45a8`. I rilievi sono corretti dopo questa lettura, o scritti fra i limiti del piano. Circuiti: `lab/rtl-fpga/traduttore-radice/casi/round12/pass21/reviewer_a/`.

NON PULITO: 0 CRITICO, 4 ALTO, 4 MEDIO, 3 BASSO

Lettura 21, lettore A. Commit letto: `b0cc45a8`. Skill gstack `review`. Tutti i percorsi `findings/…` sono in `/tmp/rev_g21_a/`; le righe sono di `front/standard.py`.

| N | Voto | Cosa | Dove | Circuito |
| --- | --- | --- | --- | --- |
| A1 | **ALTO** | Crash: una funzione usata solo in una costante (`localparam D = f(...)`) che legge una tabella con un pezzo di un numero (`DIV[mode[1:0]]`). `KeyError('type')`, nessuna traduzione | riga 929, `cut` | `A1_table.sv`, `A1_const_function.sv` |
| A2 | **ALTO** | `unique if` con due condizioni vere insieme: nessuna NOTE se parlano di due istanze diverse (`m[0].valid`, `m[1].valid`), di due pezzi di larghezza diversa (`op[1:0]`, `op[7:0]`) o di due funzioni diverse | righe 818-821, `same`, usata da `alone_true` (492) | `A2_arbiter.sv`, `A2_decoder.sv`, `A2_function.sv` |
| A3 | **ALTO** | Uscita di un `task` statico scritta in un ciclo che non la scrive tutta (uscita anticipata, passo 2, ciclo esterno con zero giri): nessuna NOTE | riga 576 e riga 538, `unset` | `A3_first_one.sv`, `A3_even.sv` |
| A4 | **ALTO** | Due blocchi `generate` con un `localparam` dallo stesso nome: la regola guarda il tipo di quello sbagliato, nessuna NOTE | riga 180, `constant` | `A4_generate.sv` |
| M1 | MEDIO | Tempo esponenziale negli avvisi con una catena di `localparam` che leggono due volte quello prima: 20 costanti 14 s, 24 costanti 5 minuti. Nato in `b0cc45a8` | riga 388, `value` + `worth` | `M4_time.py`, `M4_20.sv`, `M4_24.sv` |
| M2 | MEDIO | Costante con cifre `?` letta da un `casez` **e** da un `if` di un `generate`: l'avviso, che c'era in `7ac722eb`, è sparito | riga 72, `asked_of` | `p/h27.sv`, `p/x5.sv` |
| M3 | MEDIO | Costante con cifre `x` data da un'istanza e confrontata in un `if` di un `generate`: nessuna NOTE | `valued` (794) con l'albero `cells` | `p/c16.sv`, `p/c17.sv`, `p/f12.sv` |
| M4 | MEDIO | `localparam` con il segno e un valore che non ci sta (`logic signed [3:0] S = 15`, cioè -1) in una potenza: nessuna NOTE | riga 394, `value` | `p/l1.sv`, `p/l11.sv` |
| B1 | BASSO | Avviso falso su ogni `unique if (st == IDLE) … else if (st == RUN)` con nomi di `enum` o di `localparam` | `alone_true`, `facts` | `p/r1.sv`, `p/r2.sv` |
| B2 | BASSO | L'avviso su `always @*` con un `task` o una funzione che legge da sé dice "qui parte"; se il processo non legge altro, qui non parte più | `against`, `hidden` | `p/D1.sv`, `p/D3.sv` |
| B3 | BASSO | `bus === 1'bz` su un filo che non può essere `z`: l'avviso tace se un altro modulo ha un filo con lo stesso nome che può esserlo | riga 77, `open_` | `p/z1.sv` |

Nessun valore diverso da Verilator, e il giudice non ha scusato niente di sbagliato.
A2 e A3 sono difetti delle regole aggiunte per la lettura 20. A1 e A4 c'erano già in `7ac722eb` (A1 provato con `p/K3.sv`, A4 con `p/x9`, `x11`, `x12`, `d1`, `d3`, `d5`, `d7`, `i1`).

## A1. Crash su una costante presa da una tabella (ALTO)

```
package cfg_pkg;
  localparam logic [7:0] DIV [4] = '{8'd1, 8'd3, 8'd7, 8'd15};
  function automatic logic [7:0] div_of(input logic [7:0] mode); return DIV[mode[1:0]]; endfunction
endpackage
module t(input clk, input [7:0] a, output logic [7:0] q);
  localparam logic [7:0] D = cfg_pkg::div_of(8'h21);
  always_ff @(posedge clk) q <= a ^ D;
endmodule
```
Comando: `python3 -I check.py findings/A1_table.sv t - clk=2`
Uscita: `GUASTO: KeyError('type') cut:929 < cuts:846 < still:880`. Verilator lo accetta senza errori.

Perché: la funzione serve solo a una costante, quindi l'albero di `t.written()` non ha più quell'indice. `written` è `{}`, `walk({})` dà `{}`, e `y["type"]` non c'è.
Contro me stesso: se la stessa funzione è chiamata anche dalla logica, non si rompe (`p/X9.sv`). Altre forme che si rompono: tabella locale alla funzione (`p/K10`), `generate if (f(1) == 3)` (`p/K18`), una costante di un package (`p/X14`), una S-box (`p/W7`).
Correzione, provata su una mia copia: `for y in (walk(written) if written else ())`. Poi il circuito dà `0 differenze`, e 220 funzioni costanti a caso passano tutte.

## A2. `unique if`: l'avviso tace dove serve (ALTO)

```
interface req_if; logic valid; logic [7:0] data; endinterface
module arb(req_if m[2], output logic [7:0] y);
  always_comb begin
    y = 8'h00;
    unique if (m[0].valid)   y = m[0].data;
    else if (!m[1].valid)    y = 8'hff;
  end
endmodule
```
Comando: `FRONT_PLAIN=all python3 -I check.py findings/A2_arbiter.sv t - clk=2`
Uscita: `0 differenze (0 registers, 0 memories, 15 operations, 100% of the bits moved)`, nessuna NOTE.
Verilator, con d0=5a, v0=1, v1=0: `y=00` con le opzioni normali, `-O0`, `-O3`, `--public-flat-rw` e `--no-assert`. Giusto: `5a`, il primo ramo vero (12.4.2, come già scritto in `PIANO-v1-due-lettori.md`).

Perché: `same(a, b)` confronta tipo, `varp` e figli. Non guarda `dotted` (quale istanza), `widthConst` (quanti bit) né `taskp` (quale funzione). Così `m[0].valid` e `m[1].valid` sembrano la stessa cosa, una vera e una falsa, "mai insieme".
Lo stesso con `unique if (op[1:0] == 2'b11) … else if (op[7:0] == 8'h13)` (`A2_decoder.sv`) e con `lo(op) == 1`, `hi(op) == 2` (`A2_function.sv`).
Icarus non legge `unique if`.
Correzione, provata su una mia copia: confrontare in `same` anche `taskp`, `widthConst`, `dotted`, `inlinedDots` e `name`. Con questa i tre circuiti hanno la NOTE.
Il tipo `path` di `standard_check.py` non la vede perché usa sempre pezzi larghi uguali di un segnale solo.

## A3. Uscita di un `task` statico scritta in un ciclo (ALTO)

```
task fill(input [7:0] x, output [7:0] y);     // uno fino al primo bit acceso
  integer i;
  begin : loop
    for (i = 0; i < 8; i = i + 1) begin
      y[i] = 1'b1;
      if (x[i]) disable loop;
    end
  end
endtask
always @(posedge clk) fill(x, q);
```
Comando: `FRONT_PLAIN=all python3 -I check.py findings/A3_first_one.sv t - clk=2`
Uscita: `0 differenze (5 registers, …)`, nessuna NOTE.
Icarus: `DIFF q at tick 2: Icarus ff, ours 3f`. Per lo standard i bit non scritti tengono il valore della chiamata prima (13.3.1, citato a memoria); nel circuito l'uscita `p`, scritta con `if`, dà il valore giusto.
Secondo caso, `A3_even.sv`: `if (sel) y = x; else for (i = 0; i < 8; i = i + 2) y[i] = x[i];` dà `DIFF q at tick 22: Icarus 72, ours 50`, nessuna NOTE.

Perché: `unset` legge il ciclo una volta sola e conta `y[i]` come se scrivesse già tutti i posti da 0 a 7. Quindi:
- un'uscita al primo giro sembra aver scritto tutto (`p/y17`);
- un passo 2, `{i[1:0],1'b0}` o `7-2*i` sembrano scrivere anche i posti in mezzo (`p/y2`, `y7`, `y9`);
- `for (i < N)` con `N = 0`, o un ciclo a giri variabili con dentro uno a giri fissi, sembrano girare sempre (`p/y5`, `p/w1`, `y14`, `y20`).
Correzione: nei cicli con giri noti fare i giri uno per uno, con il valore vero di `i`; altrimenti contare come scritto solo quello che è scritto in ogni caso. Oppure, più semplice, dare la NOTE quando nel ciclo c'è un'uscita, un passo diverso da 1, o i giri possono essere zero.
In `standard_check.py path` manca un ciclo con passo 2, con uscita dopo una scrittura, o con zero giri.

## A4. Due blocchi `generate` con lo stesso nome (ALTO)

```
if (1) begin : small_ localparam logic [7:0]  BASE = 8'hf0;    region #(.LAST(BASE + 8'h20))  u(a, lo); end
if (1) begin : large_ localparam logic [15:0] BASE = 16'h1000; region #(.LAST(BASE + 16'h20)) u(a, hi); end
```
`LAST` è `logic [15:0]`, quindi per lo standard il primo vale `0110`; Verilator e noi abbiamo `0010`.
Comando: `FRONT_PLAIN=all python3 -I check.py findings/A4_generate.sv t - clk=2`
Uscita: `0 differenze`, nessuna NOTE. Icarus: `DIFF lo at tick 0: Icarus 1, ours 0`.
Controprova: togliendo solo il secondo blocco (`A4_alone.sv`) la NOTE c'è.

Perché: `params[n["name"]] = …` tiene un parametro solo per nome in tutto il modulo, l'ultimo trovato. Succede anche con un `localparam` del modulo e uno dentro un blocco (`p/x11`, `d7`) o dentro una funzione (`p/x12`). Colpisce anche la regola nuova sui parametri uguali al default (`p/d1`, `d2`, `d3`) e quella sulla potenza (`p/i1`).
Correzione: cercare il nome dal blocco dove è scritto verso l'esterno. In attesa di questo, se un modulo ha più parametri con lo stesso nome e tipo o valore diverso, trattarlo come "non si sa" (la regola già dà la NOTE in quel caso).

## Medi

- **M1, tempo.** `localparam int A1 = A0 - A0/8; … A23 = A22 - A22/8; c #(.X(A23 * 2)) u(…)` con `X` di 64 bit. `check.py` (`FRONT_PLAIN=0`): 20 costanti 14,4 s, 24 costanti 5 min 7 s. Il solo passo degli avvisi: 16 costanti 1,0 s, 18 4,7 s, 20 18,4 s. In `7ac722eb` 22 costanti prendono 0,1 s. `worth` richiama `value` senza passare `deep`, quindi il limite di 8 riparte ogni volta, e niente è ricordato. Correzione: ricordare il valore per nodo. Voto MEDIO e non ALTO perché una catena doppia così lunga non è comune; una catena semplice di 400 costanti prende 0,3 s.
- **M2, avviso perso.** `localparam [7:0] K = 8'b1???_????; if (K == 8'h80) … else …` più un `casez (a) K:`. Icarus 0, noi 1, nessuna NOTE; `7ac722eb` la dava. `asked_of` guarda solo le letture rimaste nell'albero tardi, dove l'`if` del `generate` non c'è più. Correzione: contare anche le letture dell'albero `cells`.
- **M3, cifre `x` da un'istanza.** `module m #(parameter [3:0] S = 0) … if (S == 4'd0) …` con `.S('x)`: Icarus 0, noi 1, nessuna NOTE. Se il confronto è nella logica (`p/f1`) o se la `x` è nel default (`p/f13`) la NOTE c'è. Correzione: per un parametro guardare anche i valori che gli danno le istanze (`at_parameters`).
- **M4, costante non tagliata.** `localparam logic signed [3:0] S = 15; localparam [7:0] Q = U + S**2` con `U` senza segno: Icarus e1, noi 1, nessuna NOTE; con `S = -1`, lo stesso numero, c'è (`p/l2`). Anche con `localparam byte S = 200`. `value` restituisce il numero scritto, non quello che resta nel tipo. Correzione: tagliarlo alla larghezza e al segno che dà `kind`.

## Bassi

- **B1.** `facts` riconosce solo i numeri scritti sul posto. Con `enum` o `localparam`, cioè il modo normale di scrivere gli stati, la NOTE esce anche se le condizioni si escludono. `CONSEGNA.md` (punto 104) dice che "tace dove le condizioni si escludono da sole": con i nomi non è vero.
- **B2.** `always @* k;`, con `k` che legge `a`: Verilator e noi restiamo fermi al primo valore (`g` sempre 0), la NOTE dice "for Verilator and here it does".
- **B3.** `open_` tiene i nomi senza il modulo: qui l'unica NOTE che esce parla di un altro filo.

## Pre-Landing Review: 4 issues (4 critical, 7 informational)
`gstack-review-precision gate --read-only` ne tiene 1 come critico (A3) e segna gli altri tre come "outside_diff_preexisting", perché la riga citata non è nel diff nuovo. Per questo compito tutto il traduttore è in esame, quindi il voto resta ALTO; e A2 viene comunque da `alone_true`, che è nuova.
Commit letto: `b0cc45a8`; base `7ac722eb`. Gate edits: none (solo righe aggiunte ai casi noti; nessuna prova tolta o allentata vista).
Scelte al posto di una persona: solo lettura, nessuna correzione nel repo; passo "cross-cutting" fatto da me, senza altri agenti; Codex non usato. Non fatti: push, commenti, registro (`gstack-review-log`), telemetria.

## Cosa ho verificato / cosa NON ho verificato
Verificato:
- circa 980 circuiti (piccoli, scritti a mano o fatti da `tools/b2.py`, `b5.py`, `b10.py`, `b13.py`, `cf.py`) con `tools/pair.py`: la stessa cosa scritta due volte, 1.500 passi ciascuno. Di questi 220 sono funzioni costanti a caso, calcolate da Verilator prima e durante. Le differenze senza avviso sono quelle qui sopra; le altre erano errori miei nella seconda forma, rifatti a mano, o valori `x`;
- 25 circuiti di processi (fronti, latch, reset, clock derivati) contro Icarus: 22 uguali, 2 con avviso, 1 spiegato dal passaggio da `x` a 0 all'inizio;
- 100 circuiti `r_forms` contro Icarus: 90 uguali, 4 con avviso, 0 `DIFF`, 6 non giudicabili;
- `fuzz.py`, 40 circuiti ciascuno: `r_forms` e `r_const` tutti uguali; `r_whole` 37 uguali e 3 "due risposte" con avviso; `r_empty` 39 e 1;
- `standard_check.py`, 500 circuiti ciascuno per `name`, `path`, `place`, `call`, `inside`, `list`: 0 senza avviso; `typed_check.py`, 60 per tipo: nessun valore sbagliato;
- 7 moduli in stile di chip vero (`findings/r/all.sv`): tutti uguali;
- tempi di 9 famiglie nuove, oltre alle catene di M1: la più lenta 5,5 s di avvisi (`unique if` con 400 rami); la decima, 50 istanze con la catena doppia, non è finita in 95 s ed è M1.

NON verificato:
- chip interi, casi noti interi, corse lunghe, file di ChiBench; `past_end.py`, `variants.py`, `scale.py`, `mutants.py`;
- `r_whole` contro Icarus: ha porte che quel confronto non accetta (150 su 150 non provati);
- i numeri delle corse scritti in `CONSEGNA.md` e `PIANO.md`;
- lo standard IEEE sul libro: i punti 12.4.2 e 13.3.1 sono citati dal piano e a memoria;
- non ho letto riga per riga tutto il traduttore: per intero `standard.py` nuovo e gli avvisi di `netlist.py`, il resto l'ho provato con i circuiti.
