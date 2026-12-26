> **Diciannovesima lettura del giro 12 (25/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `b4d79c16`. I rilievi sono corretti dopo questa lettura, o scritti fra i limiti del piano. Circuiti: `lab/rtl-fpga/traduttore-radice/casi/round12/pass19/reviewer_a/`.

NON PULITO: 0 CRITICO, 1 ALTO, 7 MEDIO, 2 BASSO

Lettore A, diciannovesima lettura del giro 12, commit `b4d79c16`, 25/12/2026. Tutto è in `/tmp/rev_g19_a`.
**Nessun valore nostro diverso da tutti i Verilator, nessun guasto del traduttore.** I rilievi sono avvisi che mancano (o falsi) e un tempo; quasi tutti sono nelle correzioni della diciottesima lettura, chiuse a metà.

| N. | Voto | Cosa succede | Dove (`front/`) | Nato con l'ultima modifica? |
|---|---|---|---|---|
| F1 | **ALTO** | Bit letti oltre la fine di un vettore costante, e `n / n` con `n` = 0: se la lettura sta in un `if`, un `case`, una porta, un `iff`, un ciclo, un `task`, o in uno dei due rami di `if ... else`, nessun avviso. Due risposte | `standard.py:483` (`still`), `netlist.py:336-338` | causa 88 chiusa a metà |
| F2 | MEDIO | Il tempo degli avvisi cresce con il cubo quando quella forma è ripetuta in molte copie: 400 copie 16 s, 600 copie 58 s | `netlist.py:336-338`, `carried` | sì |
| F3 | MEDIO | Array riscritto con `=` da sé stesso, letto **attraverso una funzione**: valore sbagliato in tutti i Verilator e da noi, nessun avviso | `standard.py`, `itself` | causa 89 chiusa a metà |
| F4 | MEDIO | Elenco senza indici dato a un **parametro** crescente, e `tipo'{default: ...}` dentro un'espressione: nessun avviso | `standard.py`, `listed` | causa 89 chiusa a metà |
| F5 | MEDIO | `case (x >>> 1) inside 7, u` con `x` con il segno: riga sbagliata, nessun avviso | `standard.py`, `apart` | causa 89 chiusa a metà |
| F6 | MEDIO | Avviso **falso** "logic that never changes" con `/`, `%`, `*`, spostamenti variabili: scusa le differenze su quel segnale | `graph.py:384` (`aimed`) | causa 95 chiusa a metà |
| F7 | MEDIO | L'azione di `assert property` legge un registro: per lo standard vede il valore **nuovo**, Verilator e noi il vecchio. Nessun avviso | manca in `standard.py` | no |
| F8 | MEDIO | L'azione di `cover` che scrive un registro sparisce senza avviso, se il registro ha un altro valore; il piano (R6) dice il contrario | manca in `standard.py`; `PIANO.md`, R6 | no |
| F9 | BASSO | Avviso falso su `assert (c) x = 1; else y = 1;` | `standard.py`, `ELSE` | sì |
| F10 | BASSO | `standard_check.py` si interrompe con un errore, senza i conti, se Verilator muore su un file | `standard_check.py`, `run` | sì |

Per rifare: `. tools/env.sh` (mette `FRONT_PLAIN=all`); `python3 tools/j.py FILE [MODULI]` giudica e confronta con Icarus; `python3 tools/sim.py FILE TOP "a=1,c;a=2,c" USCITE` stampa le uscite di quattro Verilator senza il banco; `python3 tools/bad.py FILE` dice dove il nostro valore non è quello scritto a mano nello stesso file (`bad` = 1), con gli avvisi.

## F1. ALTO: due risposte senza avviso - `findings/e1.sv`, `e2.sv`, `e3.sv`

```verilog
module t_p2(input clk, input [7:0] a, output logic [7:0] o); wire [15:0] k = 16'hf731;
  always_comb if (k[12 +: 8] == 8'h0f) o = a; else o = ~a; endmodule
module t_q1(...); wire [15:0] k = 16'hf731; always_ff @(posedge clk) if (a[0]) o <= a; else o <= k[12 +: 8]; endmodule
module t_q2(...); wire [7:0] n = 0;         always_ff @(posedge clk) if (a[0]) o <= a; else o <= n / n; endmodule
```
```
t_p2: DUE RISPOSTE SENZA AVVISO: tick 0: output o: ours 0x7d, Verilator 0x82 (300 in all)     nessuna NOTE
t_q1: DUE RISPOSTE SENZA AVVISO: tick 3: output o: ours 0xf, Verilator 0x0 (191 in all)       nessuna NOTE
t_q2: DUE RISPOSTE SENZA AVVISO: tick 3: output o: ours 0x0, Verilator 0x1 (191 in all)       nessuna NOTE
sim.py t_p2, a = 12 poi 80:  normale 12, 80 | -O0 ed, 7f | -O3 12, 80 | --public-flat-rw 12, 80
```
Lo stesso senza avviso: porta (`t_p1`, `t_p8`; con quattro copie `t_q6`), `case` (`t_p3`), numero di giri (`t_pe`), `iff` (`t_ph`, e `t_r4` con la posizione in un filo), `<<` e `**` nei due rami (`t_pj`), `generate` (`t_q7`). Con un generatore mio (`tools/h.py`, 160 circuiti: un'operazione pericolosa in ogni posto possibile) altri 6, tutti `0 / 0` (uno è il valore dato a un `task`).
**Controprova:** `assign o = f(k[12 +: 8])` (`t_p4`) e il ramo `if` invece dell'`else` (`t_q8`) l'avviso ce l'hanno.
- **Causa 1.** `still` guarda solo dentro i nodi `ASSIGN*`.
- **Causa 2.** L'avviso si attacca al processo cercando il posto dell'assegnamento nell'albero di `-O0`; ma lì Verilator ha già unito `if (c) o <= x; else o <= y;` in un assegnamento solo, con il posto del primo: il secondo non si trova e l'avviso si perde.
- **Quanto capita:** raro, come F3 della diciottesima lettura (serve un vettore o un divisore costante). Per lo standard quei valori sono `x`: manca solo l'avviso. Il voto è quello della pagina comune.
- **Correzione, provata** in una copia: in `still`, `n["type"].startswith("ASSIGN") or n["type"] in ("ALWAYS", "PIN")`. I 10 circuiti provati (`t_p1`, `p2`, `p3`, `p8`, `pe`, `ph`, `pj`, `q1`, `q2`, `q7`) diventano "due risposte" con l'avviso. Non provata sui casi noti, né per avvisi in più.

## F2. MEDIO: tempo degli avvisi - `tools/fam2.py`, famiglia "early sel"

`wire [15:0] m = 16'hf731; logic [7:0] q; always_ff @(posedge clk) q <= m[12 +: 8] ^ d;` in N copie (`generate for`). Solo gli avvisi, tempo di processore: 100: 0,3 s; 200: 2,0 s; 400: 14,5-16,4 s; 600: 57,6 s. La traduzione resta sotto 0,5 s. Con 800 copie non ha finito in 10 minuti sotto il profilatore (che rallenta); senza profilatore non l'ho misurato.
- **Causa** (profilo con 200 copie, `tools/prof.py`): tutte le copie hanno lo stesso posto, quindi `carried` è chiamata N x N volte (40.000), e ogni volta rifà un elenco di tutti i nomi.
- MEDIO e non ALTO: serve la lettura oltre la fine di una costante in centinaia di copie, non è codice comune. Con un vettore che cambia (`early moving`, fino a 800 copie) il tempo è 1,6 s.
- **Correzione (non provata):** tenere il risultato di `carried` per processo, e una volta sola per posto.

## F3. MEDIO: array da sé stesso, attraverso una funzione - `findings/w8.sv`, `findings/p1.sv` (`t_w8`)

```verilog
function automatic [7:0] g(input int k); return v[k]; endfunction
always_ff @(posedge clk) v = '{a, g(0), g(1), g(2)};
```
`a` = 1, 2, 3: `q = 1010101, 2020202, 3030303` in tutti e quattro i Verilator; giusto: `01000000`, `02010000`, `03020100` (prima si calcola tutta la destra, poi si scrive). `check.py`: `0 differenze`, nessuna NOTE. Con `v[0], v[1], v[2]` al posto di `g(...)` (`w8b`) l'avviso c'è.
- **Causa.** `itself` confronta i nomi scritti nell'assegnamento, non quelli letti dalle funzioni. **Correzione (non provata):** usare `reached`, come in `unordered`.
- È la regola del rilievo ALTO F2 di `gstack/74`; qui MEDIO perché la forma con la funzione e `=` è rara.

## F4. MEDIO: elenchi di valori - `findings/s2.sv` (`t_u5`, `t_u4`), `findings/s1.sv` (`t_y4`, `t_ya`)

```verilog
module pv #(parameter logic [0:3] SEL = 0)(input [3:0] a, output y); assign y = |(a & SEL); endmodule
pv #(.SEL('{1, 0, 0, 0})) u({a, 1'b0}, y);                  // y deve essere a[2]
wire [15:0] q = a[0] ? cube'{default: 4'd5} : 16'h5555;     // cube: logic [1:0][1:0][3:0]
```
`t_u5` con `a = 4`: `y` = 0 in tutti e quattro (`bad=1`), giusto 1 (il primo valore va a `SEL[0]`, il bit più a sinistra). `t_u4`: `0505` invece di `5555`. Nessuna NOTE in tutti e due. Porte, argomenti, `return`, `case`, `?:` e `assign` diretti l'avviso ce l'hanno (13 circuiti su 15 di `s1.sv` e 5 di `s2.sv`).
- **Causa.** `listed` segue solo il tipo di ciò che si assegna: non i parametri dati a un'istanza, né il tipo scritto davanti all'elenco quando il risultato va su un vettore semplice.

## F5. MEDIO: `case (x >>> 1) inside` - `findings/c_shr.sv`

`case (x >>> 1) inside 7, u: a = 1;` con `x` di 4 bit con il segno, uguale a -1, e `u = 0`: `a = 1` in tutti e quattro e da noi; giusto 0, perché `x >>> 1` vale -1 e non 7 (`b`, la stessa cosa scritta con `==`, dà 0). Nessuna NOTE. Trovato con `tools/sc.py`, una variante di `standard_check.py` con campi di struct, `enum`, funzioni, `localparam`: 1.100 circuiti, 291 con valori diversi, 3 senza avviso (2 sono questa forma).
- **Causa.** In `apart` l'insieme `made` ha `SHIFTL` ma non gli spostamenti a destra: 7 passa per "facile". **Correzione (non provata):** aggiungerli.
- Il terzo è `case (x + 4'sd1) inside ar[c], LN` (tutti con il segno, larghezze diverse): se la somma resti di 4 bit lo standard non lo dice con chiarezza, non lo conto.

## F6. MEDIO: avviso falso che scusa - `findings/n2.sv`, `findings/n1.sv`

```verilog
logic hit; initial hit = 1'b1; always @* hit = a % 100 == 0 && a / 100 == 7;
```
NOTE "another one from logic that never changes": falso, con `a = 700` vale 1 (`sim.py`: `y = 0, 1, 2, 2`). `net.explained({"y"})` è `True` (`tools/expl.py`): una differenza fra due Verilator su `y` sarebbe scusata. Lo stesso con `(a >> s) == 32'h1234`, `(a << s) == K`, `a * 3 == 21`, `a / 7 == 9 && b == 77`, `&{a, b, c[30:0], ~c[31]}`: 6 su 28 confronti.
- **Causa.** `aimed` non sa tornare indietro da `*`, `/`, `%`, spostamenti di una quantità variabile e `&{...}`. **Correzione:** dove non sa tornare indietro, dire "non si sa" e far uscire l'avviso senza variabili.

## F7. MEDIO: azione di un'asserzione - `findings/c1.sv` (`t_ra1`)

```verilog
always_ff @(posedge clk) q <= d;
assert property (@(posedge clk) a) else last <= q;
```
`a = 0`, `d` = 1, 2, 3, 4: `last` = 0, 1, 2, 3 in tutti e quattro e da noi. Per lo standard l'azione gira nella regione "Reactive", dopo le scritture `<=` dello stesso fronte: `q` è già nuovo e `last` deve essere 1, 2, 3, 4. Nessuna NOTE, e il piano non lo dice (cercato "reactive" e "reattiva" in tutti i documenti: niente).
- Icarus non accetta questa forma: il valore giusto viene solo dallo standard, citato a memoria. Un contatore di errori (`err <= err + 1`) non cambia.

## F8. MEDIO: `cover` con un'azione - `findings/d2.sv` (`t_cp`)

`initial n = 5; cover property (@(posedge clk) a) n <= n + 1;` con `a = 1`: `n` resta 5 in tutti e quattro e da noi; per lo standard conta 6, 7. Nessuna NOTE. Senza l'`initial` esce l'avviso "nothing gives a value to". Lo stesso per `cover (a) n <= n + 1` accanto a un reset (`t_cp2`, giudicato con 0 differenze e nessuna NOTE).
- `PIANO.md`, R6: "se l'azione di un'asserzione scrive una variabile, la scrittura c'è". Per `cover` non è vero.

## F9 e F10. BASSI

- **F9.** `assert (b != 3) y = 1; else bad = 1;` (`findings/a1.sv`, `t_as1`) dà l'avviso "an assertion without an action". L'azione c'è e l'`else` è suo. `ELSE` accetta qualunque testo fra `assert` e il primo `;`. Non porta variabili, non scusa niente.
- **F10.** `standard_check.run("index", 1149000001)` finisce con `NoReference: Verilator dies on this file`, non preso: tutta la corsa si ferma senza conti (`standard all` è in `github/corsa.txt`). Il circuito è `findings/t72.sv`; in piccolo `findings/v72.sv`: lì Verilator con le opzioni normali prende tutta la memoria. È un difetto di Verilator, già noto a `past_end.py`, che mette un limite; `standard_check.py` non lo mette.

## Metodo (gstack `review`)

Fatto: diff nuovo di `front/` (passo 3), domande di `cross-cutting` fatte da me, passata "avversaria", controllo delle prove allentate (Gate edits: nessuna trovata; `other_simulator.py` è diventato più severo). Questa versione della skill ha un solo elenco di specialista, `cross-cutting.md`. Non fatto, come da consegna: GitHub, telemetria, registro, altri agenti, secondo modello. `sections/preamble.md` non l'ho letto; `gstack-review-precision` e `gstack-gate-diff` non sono stati lanciati.

## Cosa ho verificato / cosa NON ho verificato

Verificato:
- Circa 270 circuiti scritti a mano: quasi tutti giudicati con `FRONT_PLAIN=all`, o con il risultato giusto scritto accanto (`bad`); quelli che Icarus accetta anche con Icarus, per i file giudicati con `tools/j.py`. Giusti fuori dai rilievi: segni e larghezze, conversioni, vettori e array crescenti e decrescenti, porte, `struct`, `union`, `enum`, `{<<{}}`, `foreach`, salti, funzioni con effetti, scambi, porte di clock, reset, `$past` e simili, posizioni oltre la fine in scrittura in 19 posti diversi (l'avviso c'è sempre).
- 160 circuiti di `tools/h.py` (6 senza avviso, tutti F1) e 360 a caso del progetto con semi nuovi (`r_empty`, `r_const`, `r_forms`): 348 uguali, 11 con due risposte e l'avviso, 1 senza riferimento.
- `standard_check.py` con semi nuovi: `inside`, `array`, `list`, `sign`, `repeat` 200 circuiti l'uno, `index`, `call`, `order` 100 l'uno: 0 senza avviso.
- 16 famiglie mie per il tempo: lenta solo quella di F2; due si fermano con un messaggio (array fatti in un colpo).
- `known.tsv` ha 13.301 righe e `other_known.tsv` 229, come dicono i documenti.

NON verificato:
- Casi noti, `variants.py`, `past_end.py`, `scale.py`, `mutants.py`, `guarded.py`: non lanciati. `r_whole`: partito, non finito nei 500 s dati, nessun conto. Le corse su GitHub e i loro numeri: non controllati.
- Le correzioni proposte, tranne quella di F1 su 10 circuiti. Il sovrapprezzo di F2 dopo la correzione di F1 (gli avvisi in più passano dallo stesso punto).
- Lo standard è citato a memoria. Il testo di `cxx.py`, `moment.py`, `schedule.py`, `early.py`, `bench.py` e di gran parte di `netlist.py` non l'ho letto riga per riga.

Dubbi, non contati: `{k, m[k]} = {j, a}` (`findings/g1.sv`, `t_g2`): Icarus usa il `k` vecchio, Verilator e noi il nuovo, nessuna NOTE; lo standard non mi pare deciderlo. `{<<{a}}` dato a una porta o a un argomento più largo (`h1.sv`, `t_id`, `t_ie`): noi a destra, forse va a sinistra. `{<<{p, q}} = a` con `a` più largo (`t_ii`) e `{<<4{q}} = a` con 9 bit (`t_il`): non sono sicuro dell'ordine.
