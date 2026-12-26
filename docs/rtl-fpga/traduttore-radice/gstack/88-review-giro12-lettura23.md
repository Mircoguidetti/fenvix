> **Ventitreesima lettura del giro 12 (26/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `232c26fa`. I rilievi sono corretti dopo questa lettura. Circuiti: `lab/rtl-fpga/traduttore-radice/casi/round12/pass23/reviewer_a/`.

NON PULITO: 0 CRITICO, 2 ALTO, 1 MEDIO, 1 BASSO

Lettore A, ventitreesima lettura del giro 12. Codice `232c26fa`, base del diff `45791a21`.
Skill gstack `review`, lettura completa ("full review"), con la parte di ogni specialista fatta da me (in questa versione della skill ce n'è una sola: `specialists/cross-cutting.md`).

| N. | Voto | Cosa | Dove | Circuito |
| --- | --- | --- | --- | --- |
| F1 | ALTO | Una funzione chiamata **sia per un parametro sia nella logica**: nella logica `16'(v >>> 4)` (o `/`, `%`) perde il segno se sta in un'espressione senza segno. Nessuna NOTE | `standard.py`, nessuna regola (`before`, riga ~280; `worked_out`) | `findings/z1/round.sv`, `z1/mux.sv`, `F1b/proof.sv`, `F1/package.sv` |
| F2 | ALTO | La stessa conversione nella condizione di un `generate if` o di un `generate case`: viene costruito **il ramo sbagliato**. Nessuna NOTE | `standard.py`, nessuna regola (`constant`, rami `GENIF`/`GENCASE`) | `findings/genif8.sv`, `F3/genif.sv`, `F3/gencase.sv` |
| F3 | MEDIO | Funzione costante che scrive oltre la fine, chiamata con gli argomenti **per nome** in un altro ordine: l'avviso nuovo si perde | `standard.py`, `worked_out` (`given`) e `Run.call` (`zip(ports, args)`) | `findings/d2/n1.sv` contro `d2/n1b.sv` |
| F4 | BASSO | Il piano (tabella della sezione 2) dice che le prove sono 3.087 righe: sono 3.117. Manca `gen_first.py` (30 righe) | `PIANO.md`, tabella dei file | `wc -l` |

## F1. ALTO: la funzione usata per una costante cambia valore nella logica

```
function automatic logic [15:0] rnd(input logic signed [15:0] v, input logic [15:0] off);
  logic [15:0] r; r = off + 16'(v >>> 4); return r;
endfunction
localparam logic [15:0] INIT = rnd(16'sd160, 16'd5);      // la funzione serve qui...
always_ff @(posedge clk) o <= rnd(a, INIT);               // ...e nella strada dei dati
```
Con `a = -100`: `15 + (-100 >>> 4) = 15 - 7 = 8`.

| Chi | valore |
| --- | --- |
| Verilator normale, `-O0`, `-O3`, `--public-flat-rw` | `1008` |
| il nostro circuito | uguale a Verilator (`0 differenze`) |
| Icarus 12, e il conto a mano | `0008` |

- `FRONT_PLAIN=all python3 -I check.py findings/z1/round.sv t - clk=2` → `0 differenze (1 registers, ..., 90% of the bits moved)`, **nessuna NOTE**.
- `python3 -I other_simulator.py findings/z1/round.sv:t` → `DIFF o at tick 4: Icarus f9ef, ours 9ef`.
- Prova senza altri simulatori: `F1b/proof.sv` ha la stessa funzione scritta due volte, `scale` (chiamata anche da un `localparam`) e `scale2` (solo nella logica). Con lo stesso ingresso danno
  `y=2000fed4` e `z=0000fed4` in tutti e quattro i Verilator; Icarus dà `0000fed4` a tutte e due. Basta togliere il `localparam` e il valore torna giusto.

**Perché quello giusto è l'altro.** Per lo standard (6.24.1) quello che sta dentro una conversione si calcola da solo e il segno passa com'è: quello che c'è intorno non cambia lo spostamento.
Verilator lo sa, e nella logica normale lo fa giusto. Il valore della costante (`INIT`) è giusto. Sbaglia solo la seconda volta.

**Causa (dedotta dal comportamento, non seguita passo per passo nel suo codice).** `V3Param` chiede a `V3Width` le larghezze della funzione per calcolare la costante. Una conversione larga come quello che ha intorno sparisce dall'albero,
e quando `V3Width` ripassa la funzione insieme al resto lo spostamento si trova in un'espressione senza segno e diventa `>>`.

**Quando succede** (`tools/dbl.py`, `tools/dbl2.py`: 98 istruzioni, ognuna in due copie della stessa funzione; `tools/where.py`):
- la conversione è larga come quello che ha intorno, dentro c'è qualcosa con il segno, intorno qualcosa senza: `x ^ 32'(b >>> 1)`, `r += 32'(b / 3)`, `x ^ 32'(b % 7)`, `c ? 16'(v >>> 2) : 16'h1234`, `16'(v / 4) + x > m`, `x[7:0] ^ 8'(b >>> 1)`, `W'(b >>> 1)`;
- la chiamata costante sta in un `localparam`, nel parametro di un'istanza, in un `generate if`, in un ciclo `generate for`. Non succede se sta in una larghezza, in una replica, in un `enum` o in una voce di `case`;
- vale anche con la funzione in un `package`, usata per un parametro da un modulo e nella logica da un altro (`F1/package.sv`: Icarus `d4b66200`, noi `2a0bb754`).
- **Non** succede con `$signed(v >>> 4)`, con `int'(...)`, né se tutta l'espressione ha il segno (`signed_all.sv`).

È codice normale: arrotondare o scalare un numero con il segno, con la stessa funzione per il valore di reset e per i dati, e la conversione `16'(...)` che i controlli di stile chiedono. Per questo ALTO.

**Come correggere.** In `before` ci sono già le funzioni calcolate prima. Per quelle che hanno **anche** una chiamata ancora viva (`live`), o per prudenza per tutte, cercare nel primo albero una conversione di misura
(`CASTSIZE`, `CASTPARSE` con un numero) con dentro `SHIFTRS`, `DIV`, `MODDIV` (e ciò che `loses` già riconosce) e un segno (`kind(...)[1]` non `False`): se l'espressione intorno non ha il segno, o non si sa, una NOTE.
Una prova automatica è facile: `dbl.py` scrive la stessa funzione due volte e può diventare un tipo nuovo di `standard_check.py`.

## F2. ALTO: `generate if` e `generate case` scelgono il ramo sbagliato

```
module c #(parameter signed [7:0] TRIM = 0, parameter [7:0] BASE = 8'd40)(input [7:0] d, output [7:0] o);
  generate if (BASE + 8'(TRIM >>> 1) < 8'd40) begin assign o = d + 8'd1; end else begin assign o = d; end endgenerate
endmodule
```
Con `TRIM = -6`: `40 - 3 = 37 < 40`, vero: `o = d + 1`.
- `check.py findings/genif8.sv t - clk=2` (`FRONT_PLAIN=all`) → `0 differenze`, **nessuna NOTE**. `other_simulator.py` → `DIFF o at tick 0: Icarus 1, ours 0`.
- `F3/genif.sv` (`BASE + 32'(OFFSET / 2) < 256`, `OFFSET = -10`) e `F3/gencase.sv`: con `d = 7` i quattro Verilator danno `o=7`, Icarus `o=8`, il conto a mano 8.
- Lo stesso conto in un `localparam`, e poi `if (K < 40)`, è giusto: `tools/ev2.py` e `tools/expr.py` provano circa 150 espressioni in più posti, e l'unico tipo sbagliato e senza avviso è questo.
- Se il confronto sta dentro un altro (`(E == K) == 0`) è giusto.

**Causa (stessa famiglia di F1).** `V3Param.cpp`, `visit(AstGenIf*)`: la condizione passa da `V3Width` più volte (`iterateGenerateCond`, `widthGenerateParamsEdit`, `constifyGenerateParamsEdit`).
**Come correggere.** La stessa regola di F1 sulle espressioni che `constant` già raccoglie da `GENIF` e `GENCASE`.

## F3. MEDIO: argomenti per nome in una funzione costante

`d2/n1.sv` e `d2/n1b.sv` sono uguali, tranne la chiamata: `f(.m(8), .n(10))` e `f(10, 8)`. La funzione scrive `f[i]` con `i` fino a 9 su 8 bit.
Verilator, e noi, diamo `fc` in tutti e due; per lo standard è `ff` (Icarus su `n1b`; `n1` non lo legge). `n1b` ha la NOTE nuova, `n1` no.
Causa: `given` tiene i valori nell'ordine in cui sono scritti e `Run.call` li dà alle porte per posizione, quindi `n` diventa 8 e la scrittura sembra dentro.
Correzione: leggere il nome dell'argomento (`ARG`, campo `name`), come fa già `at_calls`. MEDIO e non ALTO perché servono due cose rare insieme: una scrittura oltre la fine e gli argomenti per nome in un altro ordine.

## F4. BASSO

`wc -l` dei file dell'elenco più `gen_first.py`: 3.117. La tabella dice 3.087 e non nomina `gen_first.py`.

## Cosa ho verificato / cosa NON ho verificato

Verificato:
- 201 circuiti scritti a mano (`findings/`), quasi tutti giudicati contro i Verilator normale, `-O0` e con le variabili pubbliche, e contro Icarus dove li legge; 26 circuiti grandi solo per i tempi; 660 circuiti a caso (`first`, `r_forms`, `r_const`, `r_empty`, `mix`, `rare`, semi 1400100000, 1400101000, 1400200000): 0 diversi, 0 senza avviso; `r_whole` non ha finito nel tempo dato. `standard_check.py`, 3.600 circuiti di 9 tipi: 0 avvisi mancanti;
- il diff nuovo, pezzo per pezzo: valori iniziali da tabelle (`settle`, `beginnings`), funzioni calcolate prima (`before`, `worked_out`, `Run`), `beside`, `scopes`, `added`, `narrow`, `defaults`, `still`. A parte F3 non ho trovato errori;
- 61 prove (espressione e valori) date al parametro più largo di un'istanza in quattro modi (`localparam`, `package`, parametro del modulo sopra, campo di una struct): dove Verilator perde i bit l'avviso `NARROW` c'è, in tutte quelle provate (una decina di prove sono cadute perché due mie corse scrivevano lo stesso file: ognuna è passata in almeno un altro modo);
- 149 espressioni con 150 gruppi di valori a caso, Verilator contro Icarus nella logica normale: 31.629 confronti, nessuna differenza (a parte bit `x`);
- 70 funzioni costanti (array, struct, cicli, `break`, `return`, numeri larghi): il valore della costante è uguale a quello della logica, tranne F1;
- tempi della traduzione e degli avvisi su 26 circuiti (array sistolico 24 x 24, 320 tabelle da 256 voci, CAM da 256 posti, crossbar, funzioni costanti da 1.000 giri chiamate 256 volte): il più lento 39 s, cresce in proporzione.

NON verificato:
- la causa dentro `V3Width.cpp` è dedotta dal comportamento e dalla lettura di `V3Param.cpp`, non seguita con un debugger;
- quanto spesso F1 e F2 capitano nei file di ChiBench: non li ho aperti;
- la lista intera dei casi noti, la corsa su GitHub, chip interi;
- passi della skill saltati perché scrivono fuori dalla mia cartella o lanciano altri: preambolo e telemetria, `gstack-review-log`, `gstack-gate-diff`, seconda opinione con un altro modello, correzioni. Nessun controllo tolto o allentato nel diff che ho letto, tranne `known.py`, che ora accetta un esito fra due ("same or two answers"): vale per 1 circuito solo ed è spiegato (Gate edits: giustificato).
