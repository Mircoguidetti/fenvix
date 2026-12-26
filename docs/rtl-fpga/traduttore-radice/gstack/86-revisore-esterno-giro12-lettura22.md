> **Ventiduesima lettura del giro 12 (26/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `45791a21`. I rilievi sono corretti dopo questa lettura, o scritti fra i limiti del piano. Circuiti: `lab/rtl-fpga/traduttore-radice/casi/round12/pass22/reviewer_b/`.

NON PULITO: 0 CRITICO, 2 ALTO, 3 MEDIO, 2 BASSO

# Lettura 22, giro 12: lettore B (esterno, da avversario), commit 45791a21, 26/12/2026

Nessun valore nostro diverso da tutti i Verilator. I rilievi sono un crash, avvisi che mancano e un avviso falso su codice comune.
Tutto si rifà con `source /tmp/rev_g22_b/env.sh`, poi `FRONT_PLAIN=all python3 -I check.py FILE t - clk=2` (per F1 il reset è `rst`). `F` = `/tmp/rev_g22_b/findings`.

| N. | Voto | Cosa succede | Dove (`front/standard.py`) | Nato con l'ultima modifica? |
| --- | --- | --- | --- | --- |
| F1 | **ALTO** | Crash `KeyError('type')`: due moduli hanno un `typedef` con lo stesso nome (`data_t`) e uno dei due dà a un parametro con il tipo `data_t'(...)` | `typed`, riga 418, chiamata ora da `defaults` | **sì** per i parametri con il tipo (`b0cc45a8` li traduce); con quelli senza tipo si rompeva già in `b0cc45a8` |
| F2 | **ALTO** | `localparam DEPTHS = {D3, D2, D1, D0};` con parametri scritti `= 4`: per lo standard ha 128 bit, Verilator e noi ne teniamo 32. **Nessun avviso** | manca la regola: "parametro senza tipo" guarda solo i valori dati da un'istanza o da un `defparam` | no |
| F3 | MEDIO | Avviso falso su `#(.ID(i))` e `#(.N(i+1))` in un `generate for`: è in quasi ogni circuito con un `generate`, e in `other_simulator.py` scusa la differenza vera di F2 | `constant` (207) + `kind`: un `genvar` è "non si sa" | no, in `b0cc45a8` (in `7ac722eb` non c'era) |
| F4 | MEDIO | Due regole sui parametri tacciono ancora: `.COEF(K >> 1)` con `K` negativo; valore negativo uguale al default se viene da una funzione, da un elemento di array o da un parametro passato giù | `GROWS` in `narrow`; `value` che dà `None` in `defaults` (MINUS) | regole chiuse a metà |
| F5 | MEDIO | Un ritardo su una primitiva dell'utente (`mx #3 m1(...)`) sparisce senza avviso; su `buf #3` e `assign #3` l'avviso c'è | regola "a delay (#)" in `against` | no |
| B1 | BASSO | Una funzione statica che su una strada non dà il risultato, usata in un `assign` più largo di lei, si ferma ("read before anything has written it") | `execute.py` 149 / `netlist.py` 1926 | no |
| B2 | BASSO | Su `tri1` lasciato libero l'avviso dice "give 0 there", ma Verilator e noi diamo 1 (giusto) | regola "may be left without a value (z)" | no |

## F1. ALTO: crash con due `typedef` dello stesso nome

`F/F1_cast.sv`:
```systemverilog
module regs #(parameter logic [15:0] RESET = 0)(input clk, rst, input [15:0] d, output logic [15:0] q);
  typedef logic [15:0] data_t;
  ...
module t(input clk, rst, input [7:0] a, output [15:0] y);
  typedef logic [7:0] data_t;
  ...
  regs #(.RESET(data_t'(16'h1234))) u(.clk, .rst, .d({half, a}), .q(y));
```
```
python3 -I check.py F/F1_cast.sv t rst clk=2
  HEAD      GUASTO: KeyError('type') <genexpr>:418 < typed:418 < kind:382
  b0cc45a8  0 differenze (1 registers, ...)
  7ac722eb  0 differenze (1 registers, ...)
```
Verilator lo accetta (solo avvisi di stile). Nomi come `data_t`, `addr_t`, `state_t` ripetuti in più moduli sono normali.
Si rompe anche con un parametro senza tipo (`F/b10_d/k2.sv`, `k4.sv`: package e modulo, o due moduli) e con un `enum` (`F/b11_d/j4.sv`, `.P(st'(1))`).
**Perché.** `constant` scrive `at["typedef data_t"] = None` se il nome c'è due volte. In `typed` allora `to` diventa `{}`, `walk({})` dà `{}` e `y["type"]` non esiste. È la stessa causa dell'A1 della lettura 21, corretta solo in `cut`.
In `b0cc45a8` si rompono già `k2` e `k4` (parametro senza tipo), non `F1_cast` e `j4`: adesso `defaults` chiama `kind(x)` anche per quelli con il tipo.
**Correzione provata** (`F/correzione_provata.diff`): `(walk(to) if to else ())` nei due punti della riga 418. F1 dà `0 differenze`, e 1.400 circuiti a caso di `tools/crash.py` non si rompono più (prima 17 su 400). Meglio ancora: `walk` non deve dare un nodo vuoto.

## F2. ALTO: parametri messi in fila in un `localparam`

`F/F2_table.v`:
```verilog
module t(input clk, input [1:0] s, output reg [7:0] q, output [31:0] n);
  parameter D0 = 4, D1 = 16, D2 = 64, D3 = 128;
  localparam DEPTHS = {D3, D2, D1, D0};
  always @(posedge clk) q <= DEPTHS[32*s +: 32];
  assign n = $bits(DEPTHS);
endmodule
```
```
check.py            0 differenze (1 registers, ...)              nessuna NOTE
other_simulator.py  DIFF | n at tick 0: Icarus 80, ours 20; q at tick 3: Icarus 10, ours 4
s = 0,1,2,3 -> Verilator normale, -O0, -O3, --public-flat-rw:  4 4 4 4    bits=32
               Icarus:                                          4 16 64 128  bits=128
```
**Perché il giusto è 128 bit.** Un parametro senza tipo prende tipo e larghezza dal suo valore finale (1800, 6.20.2, citato a memoria): `D0 = 4` è un intero di 32 bit, quindi `{D3,D2,D1,D0}` ne ha 128.
Verilator stesso è d'accordo in ogni altro posto: `wire [63:0] y = {A, B}`, `localparam [63:0] H = {A, B}` e `parameter int` danno il valore giusto (`F/b12_d/m1.sv`, `F/b13_d/r1.sv`).
**Contro me stesso.** Lo standard non vuole costanti senza misura in una concatenazione, ma parla di numeri (`{1, 2}`), non di parametri; Icarus rifiuta i primi e accetta i secondi. Verilator avverte (`WIDTHCONCAT`, `WIDTH`) ma dà 32 bit. Mettere in fila i parametri e rileggerli con `[32*i +: 32]` è il modo usato in Verilog-2001 per passare una tabella.
Altre forme uguali, tutte senza NOTE: `{4{A}}`, `{8'd3, A}`, `~{A,A}`, `{{A,A},32'd1}`, un `genvar` (`{8'h1, i}`), il default di un parametro (`R = {P,P}`), il default in un'interfaccia (`F/b13_d`, `F/b14_d/r2.sv`, `F/b17_d/w3.sv`).
Fino a 32 bit in tutto è giusto. La causa è `V3Width.cpp` 3539-3548: se il valore non ha una misura, larghezza 32.
**Correzione (non provata).** Stesso avviso UNTYPED anche per il valore di un `localparam` o `parameter` senza tipo che contiene una concatenazione o una ripetizione di più di 32 bit con dentro un parametro senza tipo e senza misura, o un `genvar`. `standard_check.py name` non la vede: prova i valori dati da un'istanza.

## F3. MEDIO: avviso falso su ogni `genvar` dato a un parametro

`F/genvar2.sv`: `for (i=0;i<2;i=i+1) begin : g leaf #(.ID(i)) l(...); end`, con `parameter ID=0`.
Esce "a parameter without a type that is given a value equal to its default, but with another width or another sign". Con `#(.N(i+1))` (`F/genvar.sv`) escono due avvisi, anche "has less bits than it".
Un `genvar` è un intero di 32 bit con il segno, come il default: non c'è nessuna differenza e i valori sono giusti.
Con `7ac722eb` nessuno dei due avvisi.
**Perché può nascondere qualcosa.** `F/F2_widths.v` è F2 dentro un `generate`: Icarus `44332211`, noi `11111111`; `other_simulator.py` dice `noted`, non `DIFF`, per un avviso che parla di un'altra riga e di un'altra causa.
**Correzione provata** (stesso `.diff`): legare in `constant` anche i nomi dei `genvar`, e in `kind` dare `(32, True)` per un `genvar`. I due avvisi falsi spariscono; `standard_check.py name` e `place` (400 circuiti l'uno) danno gli stessi numeri di prima, 0 senza avviso. Non passata sui casi noti.

## F4. MEDIO: parametri, due regole che tacciono

Tutti con `0 differenze`, nessuna NOTE:

| Circuito | Forma | Noi e Verilator | Giusto (Icarus) |
| --- | --- | --- | --- |
| `F/b16_d/n1.sv` | `localparam signed [7:0] K = -8'sd100;` `.COEF(K >> 1)` in 16 bit | `004e` | `7fce` |
| `F/b16_d/n5.sv` | `.P(f(1))`, `f` dà `-1` su 8 bit, `parameter int P = 255` | `000000ff` | `ffffffff` |
| `F/b16_d/n6.sv` | `-1` che passa da un parametro con il segno di 8 bit del modulo in mezzo | `000000ff` | `ffffffff` |
| `F/b16_d/n7.sv` | `.P(A[0])`, array con `-8'sd1` | `000000ff` | `ffffffff` (a mano: Icarus non lo legge) |

**Perché.** Nel primo, `narrow` guarda solo i conti in `GROWS`; `>>` su un numero negativo porta giù bit che nel numero stretto non ci sono. Negli altri `value(x)` dà `None` e la regola MINUS allora tace, mentre quella accanto (SAME) in quel caso parla.
Il piano (riga 117) dice che le regole sui parametri valgono anche "quando la costante viene ... da un elemento o da una funzione": per MINUS non è vero.
**Correzione (non provata).** `SHIFTR` di un numero con il segno fra i conti di `narrow`; in MINUS, se `value` è `None` e il segno c'è, dare l'avviso.
MEDIO perché servono un valore negativo e uno `>>` logico, o un default con gli stessi bit.

## F5. MEDIO: ritardo su una primitiva dell'utente

`F/udp_delay.v`, `mx #3 m1(g, a[0], a[1], a[2]);` con `primitive mx`: `check.py` non dà l'avviso sul ritardo; con `buf #3` (`t2`, stesso file) lo dà.
Con ingresso che cambia a 10 e uscita guardata a 11 e a 16 (`F/tb.v`): Icarus `0` poi `1`; Verilator `--timing` `1` e `1`, cioè perde il ritardo anche lì; `other_simulator.py` su `F/b3_d/s9.sv` dice `DIFF`.
MEDIO: è roba da librerie di celle, non da RTL di tutti i giorni. Correzione: avviso "a delay (#)" se una cella che è una `primitive` ha un valore fra i parametri.

## Bassi

- **B1**: `F/a8_d/q1.sv`: `function [3:0] f4(input [1:0] x); case (x) 0: f4=1; 1: f4=2; 2: f4=4; endcase endfunction assign y1 = f4(a[1:0]);` con `y1` di 8 bit. Si ferma; con `automatic`, o in 4 bit giusti (`a9_d/q9.sv`), si traduce. La sezione 3 parla di una variabile non scritta su una strada, non di questa forma.
- **B2**: `F/b4_d/d12.sv`: `tri1 v; assign v = b ? a : 1'bz;`. Il valore è giusto, è il testo che non lo è.

## Cosa ho verificato / cosa NON ho verificato

**Verificato.** Letti il diff nuovo e `standard.py`. Circa 230 circuiti scritti a mano, ognuno con `check.py` (`FRONT_PLAIN=all`), quasi tutti con accanto il valore giusto scritto in un altro modo, e con Icarus dove li legge: larghezze e segni, vettori a più dimensioni, struct, array di istanze, interfacce, `generate`, task e funzioni statici, clock divisi e con porta, latch, FIFO con due clock, streaming, numeri larghi, testi, `z`, `unique if`.
Circuiti a caso miei: 1.800 per i crash (`tools/crash.py`); espressioni costanti con il valore calcolato secondo lo standard (`tools/parfuzz.py`): circa 11.000 date a parametri e 11.000 a `localparam` (da qui F2 e F4), e circa 15.000 in struct, array, funzioni, porte e assegnamenti: 0 diverse.
Tempi: 13 circuiti grandi (AES, SHA-256, CRC, divisore, crossbar...) da 1,2 a 7,8 s con il giudice; 11 famiglie che crescono (`tools/perf.py`): nessuna lenta.
Del progetto, con semi nuovi: `standard_check.py` name, path, cast, place (400 circuiti l'uno): 0 senza avviso; 327 di `fuzz.py` solo tradotti: nessun crash.

**NON verificato.** Le correzioni sui casi noti. `known.py`, `scale.py`, `past_end.py`, `variants.py`, `typed_check.py` non li ho lanciati. Il giudice (`bench.py`) l'ho usato, non attaccato. Le citazioni dello standard sono a memoria.
Non è un rilievo ma un dubbio: `{<<4{y}} = a` con 10 bit (`F/b2_d/sm1.sv`): non ho trovato una fonte che dica quale dei due ordini è giusto.
