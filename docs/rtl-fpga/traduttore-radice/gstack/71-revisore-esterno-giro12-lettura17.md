> **Diciassettesima lettura del giro 12 (25/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `9582833d`. I rilievi sono corretti dopo questa lettura, o scritti fra i limiti del piano. Circuiti: `lab/rtl-fpga/traduttore-radice/casi/round12/pass17/reviewer_b/`.

NON PULITO: 0 CRITICO, 3 ALTO, 2 MEDIO, 0 BASSO (lettore B, lettura 17, commit 9582833d)

| n. | voto | cosa | dove | nato con l'ultima modifica? |
|---|---|---|---|---|
| F1 | **ALTO** | `case (t) inside` con `t` con il segno e **una** voce senza segno: i numeri negativi non trovano più la loro riga. Temperatura -5: zona 0 invece di 1. Tutti i Verilator e noi uguali, **nessun avviso** | manca in `front/standard.py` (righe di `inner`: si guardano solo i nodi `INSIDE`); in Verilator `V3Width.cpp`, `visit(AstCase*)`, e `V3Case.cpp:947` | no; ma la regola nuova su `inside` lascia fuori questa forma (chiusa a metà) |
| F2 | **ALTO** | `bus <= 16'({<<{crc}})` con `bus` da 32 bit: per lo standard il numero sta nei 16 bit bassi, Verilator e noi lo mettiamo in **alto** (`80000000` invece di `00008000`). **Nessun avviso** | manca in `front/standard.py`; Verilator perde la conversione di misura quando la larghezza è già quella | no |
| F3 | **ALTO** (forma rara) | Un numero costante diviso per 0 (o `%`, o `0 ** -1`), costanti tutti e due: Verilator normale scrive 0 per **tutta** l'espressione, `-O0` calcola `0 + 3 = 3`. Due risposte, **nessun avviso** (`unwarned`) | `front/netlist.py`, `unfolded`: guarda solo `DIVS` con MIN / -1 e le letture oltre la fine | no; è la stessa famiglia della causa 69, chiusa a metà |
| F4 | MEDIO | `somma + x**2` con `x` con il segno e la somma senza: per lo standard `x` si allarga senza segno (`x = ff`: `fe01`), Verilator e noi con il segno (`1`). Scritto `x*x` viene giusto. **Nessun avviso** | manca in `front/standard.py`; `V3Width.cpp:2431-2437` | no |
| F5 | MEDIO | `x inside {[lo:hi]}` con `x` con il segno, `lo` senza e `hi` con: Verilator e noi 0, lo standard 1. **Nessun avviso** | `front/standard.py`, riga con `EXTENDS` / `endswith("S")` | la regola è dell'ultimo diff, questa forma è fuori |

Nessun valore nostro diverso da **tutti** i Verilator: su questo non ho trovato niente.

Comandi usati per ogni circuito: `tools/chk.sh FILE TOP` (è `check.py FILE TOP - clk=2` con `FRONT_PLAIN=all`) e `tools/val.py FILE TOP "ingressi;ingressi"` (le uscite di Verilator normale, `-O0`, `-O3`, `--public-flat-rw`).

## F1. `case ... inside` con segni misti (ALTO) - `findings/ci2.sv`, `findings/ci1.sv`

```
module ci2(input clk, input signed [7:0] t, output logic [1:0] zone, output logic [1:0] same);
  always_comb case (t) inside
      [-128:-1]: zone = 1;     // sotto zero
      [0:9]:     zone = 2;
      8'd10:     zone = 3;     // solo questo numero non ha il segno
      default:   zone = 0;
  endcase
  always_comb if (t >= -128 && t <= -1) same = 1; else if (t >= 0 && t <= 9) same = 2; else if (t == 8'd10) same = 3; else same = 0;
endmodule
```
`val.py ... "clk=0,t=0xfb;t=5;t=10;t=50"`: normale, `-O0`, `-O3`, `--public-flat-rw` danno tutti
`zone=0 same=1 | zone=2 same=2 | zone=3 same=3 | zone=0 same=0`. Giudice: `0 differenze (0 registers, 0 memories, 25 operations, 100% of the bits moved)`, senza NOTE.

**Perché il giusto è 1.** Nel `case inside` (IEEE 1800, 12.5.4) ogni voce si confronta con l'operatore `inside`, una per una: per `[-128:-1]` contano solo `t` e i due estremi, tutti con il segno. Verilator usa la regola del `case` normale:
una voce senza segno toglie il segno a tutte. Prova interna: in `ci1.sv` le stesse voci scritte con `if (d inside {-1})` danno 2, con `case (d) inside` danno 0 (`y=0 z=2`). In `ci1` l'avviso esce solo sulla riga dell'`if`, dove il valore è giusto, e non sul `case`.

**Correzione.** NOTA quando un `CASE` con `inside` ha il segno nella sua espressione (o in qualche voce) e almeno una voce senza segno, con larghezze diverse o un intervallo. Va guardato nell'albero del passo `width` o in quello del testo.

## F2. Bit girati con una conversione di misura (ALTO) - `findings/st2.sv`, `findings/st1.sv`

```
module st2(input clk, input [15:0] crc, input v, output logic [31:0] bus, output logic [31:0] ref_);
  wire [15:0] rev = 16'({<<{crc}});
  always_ff @(posedge clk) if (v) begin
    bus  <= 16'({<<{crc}});
    ref_ <= rev;
  end
endmodule
```
Con `crc = 0001`: `bus=80000000 ref_=8000` in tutti e quattro i modelli; per noi lo stesso (0 differenze, nessuna NOTE).

**Perché il giusto è 00008000.** `16'(...)` è un'espressione di 16 bit senza segno: assegnata a 32 bit prende zeri davanti. Le regole che allineano a sinistra valgono solo se il `{<<{}}` è da solo a destra dell'assegnamento.
Verilator toglie la conversione perché la larghezza è già 16, poi vede un `{<<{}}` nudo. In `st1.sv` la **stessa** cosa scritta in altri modi viene giusta: `byte_t'({<<{b}})`, `{8'h00, 8'({<<{b}})}`, `8'({<<{b}}) + 16'd0`, una funzione che la restituisce, un ramo di `?:`; anche come porta più larga (`b6.sv`, `c100pinstream`). Solo l'assegnamento diretto dà `8000` invece di `0080`.
Vale anche per `{<<4{i}}` e `{>>{...}}` (trovati a caso: `tools/lrm2.py`, semi 102, 105, 108).

**Correzione.** NOTA (o il valore giusto) quando il lato destro di un assegnamento, nel testo, è una conversione di misura con dentro un `STREAML`/`STREAMR` e il lato sinistro è più largo.

## F3. Costante diviso zero costante (ALTO, forma rara) - `findings/dz6.sv`, `findings/dz9.sv`

```
module dz6(input clk, input [7:0] x, output [15:0] a, output [15:0] b, output [15:0] c, ...);
  wire [15:0] freq = 16'd1000; wire [15:0] off = 16'd0;
  assign a = freq / off + 16'd3;
  wire [15:0] lim = freq / off; assign b = lim + 16'd3;
  assign c = freq % off + 16'd3;
```
| | normale | `-O0` | `-O3` | `--public-flat-rw` | noi |
|---|---|---|---|---|---|
| a | 0 | **3** | 0 | 0 | 0 |
| b (lo stesso in due passi) | 3 | 3 | 3 | 3 | 3 |
| c | 0 | **3** | 0 | 0 | 0 |

Giudice: `DUE RISPOSTE SENZA AVVISO: DIFFERENZA tick 0: output a: ours 0x0, Verilator 0x3 / output c: ours 0x0, Verilator 0x3 (600 in all)`.
In `dz9.sv` lo stesso con il divisore preso da un parametro (`#(parameter DIV=0)`, `freq / DIV + 3`) e con `z ** n` (`0 ** -1`).

Per lo standard qui è `x`, e il piano (sezione 3) dice che dove c'è `x` non si scrive un avviso. Ma qui i Verilator danno **due** risposte: per le regole di questa lettura è ALTO. Il motivo: il calcolo di Verilator sulle costanti dà `x`, la `x` si mangia
tutta la somma e alla fine diventa 0; con `-O0` lo fa il C++, dove la divisione vale 0 e il resto si conta. Prove contrarie: con il numero o il divisore che arriva dalla **porta** di un'istanza (`dz1`, `dz3`, `dz5`, `dz7`, `dz8`) i modelli sono d'accordo; servono due fili o parametri costanti nello stesso modulo. Per questo dico "forma rara".
Trovato da `tools/consts.py` (3 circuiti su 204: `k1041`, `k1143`, `k1308`).

**Correzione.** In `unfolded`, segnare fra i `risks` anche `DIV`, `DIVS`, `MODDIV`, `MODDIVS` con il divisore 0 e il dividendo costante, e `POW*` con base 0 ed esponente negativo, quando mancano dall'albero normale e ci sono in quello di `-O0`.

## F4. Potenza con il segno in una somma senza segno (MEDIO) - `findings/pow2.sv`, `findings/pow1.sv`

```
module pow2(input clk, input signed [7:0] x, output [31:0] p, output [31:0] m, output [31:0] k);
  wire [31:0] zero = 0;
  assign p = zero + x**2;
  assign m = zero + x*x;
```
`x = ff`: `p=1 m=fe01`; `x = fb`: `p=19 m=f619`, in tutti i modelli; per noi lo stesso, nessuna NOTE. In `pow1.sv` è un accumulatore di energia (`acc <= acc + x**2`): dopo due campioni `ff` vale 2, per lo standard 1fc02.

**Perché il giusto è fe01.** La base di `**` prende larghezza e segno da tutta l'espressione, come gli operandi di `*` (11.6.1 e 11.8.2); solo l'esponente sta per conto suo. `zero` non ha segno, quindi `x` si allarga con zeri. Verilator lo fa per `*` e non per `**`: `V3Width.cpp:2434` rimette apposta il segno della base.
MEDIO e non ALTO perché `**` su un segnale che cambia è raro in un chip vero, e chi lo scrive di solito vorrebbe proprio il valore di Verilator.

**Correzione.** NOTA quando un `POWSS`/`POWSU` sta dentro un'espressione più larga e senza segno.

## F5. `inside` con un intervallo dai segni misti (MEDIO) - `findings/ir1.sv`

`y = x inside {[lo:hi]}` con `x` di 16 bit con il segno, `lo` di 8 senza, `hi` di 8 con. Con `x=fff0, lo=5, hi=3`: `y=0`, mentre `(x >= lo) && (x <= hi)`, che è la definizione dell'intervallo, dà `z=1`. Uguale in tutti i modelli, nessuna NOTE.
**Correzione.** Guardare i segni dei due estremi separatamente: basta che uno dei due sia diverso da quello dell'espressione.

## Cosa ho verificato / cosa NON ho verificato

**Verificato**
- 149 circuiti piccoli scritti a mano (`findings/b1.sv` ... `b10.sv`), ognuno con il valore giusto scritto in un secondo modo: interfacce, pacchetti, struct, union, enum, tabelle, `generate`, moduli che richiamano sé stessi, array di istanze, primitive, bus a tre stati, FIFO, macchine a stati, porte di clock, due fronti, CRC, divisioni, conversioni con la virgola. Provati con Verilator normale e `-O0`, e uno per uno con il giudice. Le differenze rimaste nelle uscite (`c01`-`c04`, `c13`, `c149`, `c153`) erano errori dei **miei** valori attesi, non del traduttore.
- Circa 3.800 espressioni e assegnamenti a caso con un calcolatore mio delle regole di larghezza e segno dello standard (`tools/lrm.py`, `lrm2.py`, `lrm3.py`): da qui F1, F2, F4, F5. Tolte quelle forme, 1.610 circuiti di fila senza una differenza.
- 212 circuiti (circa 4.400 espressioni) con fili che non cambiano mai (`tools/consts.py`), giudicati con `FRONT_PLAIN=all`: da qui F3. 4 sono rifiutati da Verilator.
- 405 moduli con processi a caso (`=`, `<=`, cicli, `break`, `continue`, pezzi di vettore, array, task) contro un interprete mio (`tools/seq.py`): 0 differenze; 360 di questi anche con il giudice: 0 differenze.
- 11 circuiti grandi (`findings/perf/`: SHA-256 in un ciclo solo, matrice 16 x 16, ordinamento, CAM...): da 1 a 12 s. Una fermata, già scritta nella sezione 3 (tabella costante da 96.000 bit).
- Ho provato a smontarmi: pensavo che `9'(a + b)` dovesse perdere il riporto, ma il testo dello standard (6.24.1, "would hold after being assigned the expression", letto in una discussione di Accellera) dà ragione a Verilator. Non è un rilievo.

**NON verificato**
- Nessun secondo simulatore (qui non c'è): dove dico "lo standard" il valore viene dalle regole e da un modo diverso di scrivere la stessa cosa in Verilator. Il testo di 11.4.13, 11.4.14, 11.8.2 e 12.5.4 non l'ho riaperto: lo cito a memoria.
- Le correzioni proposte non le ho scritte né provate. Se F1-F5 c'erano già nelle versioni vecchie non l'ho provato: "nato con l'ultima modifica" viene dalla lettura del codice.
- Non ho rivisto a fondo: `check.py` e `bench.py` dopo l'ultimo cambio, `scale.py`, `past_end.py`, le modifiche a `fixed` e `MAX_EMPTY`, i numeri dei documenti, i circuiti con molti clock.
