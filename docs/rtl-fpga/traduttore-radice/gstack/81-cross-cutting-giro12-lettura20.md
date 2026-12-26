> **Ventesima lettura del giro 12 (26/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `7ac722eb`. I rilievi sono corretti dopo questa lettura, o scritti fra i limiti del piano. Circuiti: `lab/rtl-fpga/traduttore-radice/casi/round12/pass20/reviewer_c/`.

NON PULITO: 0 CRITICO, 1 ALTO, 4 MEDIO, 1 BASSO

# Lettura 20, giro 12: lettore C (quello che sta fra le parti)

`$F` = `/tmp/rev_g20_c/repo/lab/rtl-fpga/traduttore-radice/front`. I circuiti stanno in `/tmp/rev_g20_c/findings/`.
Un circuito si prova con: `source tools/env.sh; cd $F; python3 -I check.py FILE t_NOME - clk=2`. I quattro Verilator (normale, -O0, -O3, --public-flat-rw) con `tools/models.sh FILE TOP "a=1;a=2" USCITE`.

| n | voto | cosa | circuiti | riga |
|---|---|---|---|---|
| F1 | ALTO | parametro senza tipo che riceve un valore uguale al suo default ma di un altro tipo: valore diverso dallo standard, nessuna NOTE | `x/e1 e2 e3 e5 e6 e9 e10`, `w/en3 en4 en5`, `vp/*` | `standard.py:145-151` e `wider` (633-637) |
| F2 | MEDIO | parametro che riceve un conto più stretto di lui: la NOTE manca se un pezzo del conto è un cast, una funzione, un campo, un elemento, o se il parametro è di un'interfaccia | `r/ra rd re rf rg rh ri rj rk rl`, `q/nar8 nar9` | `standard.py`, `look` in `narrow`; `at_parameters` (246) |
| F3 | MEDIO | un commento fra `assert (c);` e `else` fa sparire la NOTE | `i/asel aselif asstr covac asuac aspar asifd`, `e/ascom aslab asser` | `standard.py:129-130` |
| F4 | MEDIO | `typed_check.py` scusa un valore sbagliato con qualunque NOTE, ed esce con 0 | `$F/typed_broken.py` | `typed_check.py:361` |
| F5 | MEDIO | `$past`, `$rose`, `$changed` di un ingresso in un `always_ff` con reset asincrono: ci si ferma, i quattro Verilator sono d'accordo, e la sezione 3 del piano non lo dice | `l/pr1 pr2`, `n/pa pc pd pf`, `k/pastif` | `netlist.py:1923` |
| F6 | BASSO | due `assign` sullo stesso filo dentro un `generate` o un'interfaccia: nessuna NOTE (fuori dal `generate` c'è) | `o/ta2 ta3` | `standard.py:139-140` |

## F1 (ALTO): il valore uguale al default

```systemverilog
module gate #(parameter EN = 1)(input [3:0] a, output [3:0] y); assign y = a & {4{EN}}; endmodule
module t_e1 #(parameter logic EN = 1'b1)(input clk, input [3:0] a, output [3:0] o); gate #(.EN(EN)) u(a, o); endmodule
```
Un modulo con `parameter EN = 1`, chiamato da uno che ha lo stesso parametro con il tipo scritto.

- `check.py`: `0 differenze`, **nessuna NOTE**.
- a = f, 6: i quattro Verilator danno `1 | 0`, e noi come loro.
- Lo standard (IEEE 1800, 6.20.2: un parametro senza tipo prende il tipo del valore finale, dopo le sostituzioni) dà `f | 6`: EN ha 1 bit, quindi `{4{EN}}` è `1111`. Icarus: con a = 7 dà 7, noi 1.

Secondo caso, `x/e10`: `parameter V = 5`, `a > V` con `a` signed di 8 bit, e fuori `.V(TH)` con `parameter [7:0] TH = 5`. Con a = 80 (esadecimale), 7, 3 i quattro Verilator danno `0 | 1 | 0`; lo standard `1 | 1 | 0`, perché V è senza segno. Icarus dà 1 dove noi diamo 0.

**Controprova** (`x/e11`): lo stesso circuito con default 6 invece di 5 è giusto, uguale a Icarus. È proprio "uguale al default" che cambia il valore.

Altri: `x/e3` (`{2'b10, EN, 1'b0, d}` con `.EN(DEPTH > 8)`: Icarus `a0`, noi `20`); `x/e2` (`~ACTIVE_LOW ? rst : !rst`: Icarus 0, noi 1); `w/en4` (`if (~EN)` in un generate: Icarus `f`, noi `0`); `x/e9` (`.V(8'd5)` con default 5). In `vp/` ci sono 16 modi di scrivere un valore da 1 bit, tutti senza questa NOTE.

**Causa.** In Verilator, `V3Param.cpp`, `cellPinCleanup`, circa riga 1680: "Setting parameter to its default value. Just ignore it". Butta il valore, e con lui il tipo. Da noi `wider` guarda solo come sono scritti i numeri e non confronta mai con il default. Il piano (riga 117) dice che le forme dove Verilator e lo standard non vanno d'accordo hanno un avviso, e l'avviso per il parametro senza tipo c'è: qui non esce.

**Perché ALTO.** Tutti i Verilator e noi uguali, lo standard dà un altro valore preciso, nessuna NOTE, ed è codice che si scrive davvero.

**Correzione provata** (`findings/possible_fix_FA.diff`, solo nella mia copia e poi tolta): per ogni parametro senza tipo, NOTE se il tipo del valore dato è diverso da quello del default e i due numeri sono uguali o non si sanno. Tutti i circuiti sbagliati di `x`, `vp`, `w` prendono la NOTE. È però troppo larga: esce anche su circuiti giusti (`e11`, `w/en2`, 13 di quelli in `up/`), perché il valore di molti conti lì non si sa. Per stringerla serve il valore già calcolato. Non l'ho passata sui casi noti. Il controllo sulle interfacce va messo anche qui: la riga 145 guarda solo i MODULE.

## F2 (MEDIO): il conto più stretto

```systemverilog
module c #(parameter logic [15:0] P = 0)(output [15:0] o); assign o = P; endmodule
module t_ra(input clk, input a, output [15:0] o); localparam [7:0] K = 200; c #(.P(K + 8'(100))) u(o); endmodule
```
- `0 differenze`, nessuna NOTE. I quattro Verilator: `2c`. Standard e Icarus: `12c` (il conto si fa a 16 bit, 200 + 100 = 300).
- Con `K + 8'd100` la NOTE c'è (`r/rb`, `q/nar3`). Con un cast, una funzione, un campo di struct, un elemento, un enum, un pezzo di vettore: non c'è.
- `r/rl`: la lista `'{1,0,0,0}` data al parametro `[0:3]` di un'interfaccia: Verilator 1, standard 8, nessuna NOTE.
- Causa: `look` esce in silenzio quando non sa la larghezza di un pezzo; `at_parameters` prende solo i MODULE e lascia fuori le interfacce.
- Correzione provata (`findings/possible_fix_F2.diff`): larghezza che non si sa → NOTE; interfacce comprese. I 12 circuiti prendono la NOTE. Non passata sui casi noti.

## F3 (MEDIO): il commento davanti a `else`

```systemverilog
    if (en)
      assert (ok);
    // count the idle cycles
    else
      n <= n + 1;
```
- `0 differenze`, nessuna NOTE. Con en = 0,0,0,1,0 e ok = 1, i quattro Verilator danno n = `0 | 0 | 0 | 0 | 0`: danno l'`else` all'`assert`. Per lo standard l'`else` è dell'`if`, e n conta quando en = 0.
- Senza il commento (`e/asnoc`) la NOTE c'è.
- Causa: la prima domanda (riga 129-130, `any(elses(x)) ... for x in raw`) si fa sul testo con i commenti ancora dentro; il testo pulito si guarda solo dopo.
- Correzione provata (`findings/possible_fix_F1.diff`): togliere i commenti prima della domanda. `asel`, `aselif`, `asstr`, `covac` prendono la NOTE.

## F4 (MEDIO): `typed_check.py` scusa tutto quello che ha una NOTE

Riga 361: `"noted" if [... or not os.environ.get("PAT")] else "WRONG"`. `PAT` non la mette nessuno, quindi basta una NOTE qualunque.

- Prova: `BREAK=1 python3 -I typed_broken.py registers 1170002000 1170002059` (rovescio un bit in ogni circuito): 30 WRONG, **24 "noted"**, 6 fermate. Il seme 1170002001 è scusato da una NOTE sui reset attivi alti, che non c'entra. Da solo, quel seme esce con 0.
- `bad.sh` non mostra le righe "with a remark", `tot.py` le conta e basta.
- **Oggi non nasconde un errore vero**: su 1.380 circuiti con semi nuovi, uno solo è "noted" (1170001255, potenza `**`) e il motivo è giusto.
- Correzione: scusare solo con le frasi che parlano di quella forma, come fa `standard_check.says`, oppure uscire con errore anche per "noted".

## F5 (MEDIO): `$past` di un ingresso con reset asincrono

```systemverilog
module t_pr1(input clk, input rst, input [7:0] a, output logic [7:0] o); always_ff @(posedge clk or posedge rst) if (rst) o <= 0; else o <= $past(a); endmodule
```
- Ci si ferma: `$sampled, $past or $rose of a wire that changes together with an input or a clock: its value depends on the options of Verilator`.
- I quattro Verilator sono d'accordo: `0|11|22|0|44|55`; `pr2` con `$rose`: `0|1|0|0|0|0`.
- Con reset sincrono (`pr4`) o su un registro (`pr3`) si traduce.
- La regola R2c della sezione 2 dice qualcosa di vicino; la sezione 3 (la lista di quello che si ferma) no. Correzione minima: scriverlo nella sezione 3 e dire "ingresso" nel messaggio.

## F6 (BASSO): due `assign` in un `generate`

`if (1) begin : g wire [3:0] w; assign w = a; assign w = b; ... end`: nessuna NOTE; la stessa cosa a livello del modulo ce l'ha (`ta1`, `ta7`). Per lo standard il valore è x, non 0 o 1. Correzione: camminare dentro i blocchi e le interfacce.

## Cosa ho verificato

- Circa 300 circuiti scritti a mano: nessuna "differenza", nessun guasto. In tutto in `findings/` ci sono 647 file, compresi quelli generati.
- 310 circuiti a caso (operazione pericolosa × posto): zero senza NOTE, zero rotti. Scritture oltre la fine in 33 posti: la NOTE c'è sempre.
- fuzz, 180 circuiti (`r_empty`, `r_whole`, `r_const`): 162 uguali, 18 con due risposte e la NOTE.
- `typed_check`, 1.380 circuiti con semi nuovi: nessun valore sbagliato. `standard_check`, 4 lanci: zero avvisi mancanti.
- Tempi: 28 famiglie sotto circa 6 secondi. Netlist di porte (LUT4 + FD): crescita circa lineare; 2.000 celle: 17 s di traduzione + 37 s di avvisi, 1,25 GB, a macchina carica.
- Numeri dei documenti: le righe dei file nella tabella del piano, le 14.329 righe di `known.tsv` e le 40 famiglie di `scale` sono giuste.

## Cosa NON ho verificato

- Non lanciati (girano altrove, o fuori dal mio tempo): lista dei casi noti intera, corse lunghe, GitHub, `mutants`, `variants`, `past_end`, `scale`, `guarded`. ChiBench dal posto 4.000 mai aperto.
- Le correzioni sono provate solo sui miei circuiti, non sui casi noti.
- Il testo dello standard è citato a memoria. Per F1 e F2 Icarus dà lo stesso valore dove legge la forma.
- 2.000 celle con parametri tutti diversi su un solo vettore largo: non finito in 110 secondi a macchina carica. Non ho separato il carico dal costo vero, quindi non è un rilievo.
