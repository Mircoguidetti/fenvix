> **Ventiquattresima lettura del giro 12 (26/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `e4ce104d`. I rilievi sono corretti dopo questa lettura. Circuiti: `lab/rtl-fpga/traduttore-radice/casi/round12/pass24/reviewer_b/`.

NON PULITO: 0 critici, 3 alti, 2 medi, 2 bassi

Lettore B, lettura 24 del giro 12. Tutti i casi sotto hanno la stessa forma: Verilator non fa quello che dice lo standard, il traduttore fa come Verilator, **e non c'è nessun avviso**. Non ho trovato nessun valore diverso da Verilator.

| N. | Voto | Cosa | Prova | Dove nel codice |
| --- | --- | --- | --- | --- |
| F5 | ALTO | `W'('1)` quando W vale 1: deve valere 1, qui riempie di uni tutto quello a cui va (`a + W'('1)` diventa `a - 1`). Anche mentre il circuito gira, non solo nelle costanti | `findings/F5_cast_of_fill.sv` | `standard.py`: nessuna regola |
| F3 | ALTO | Valore di un `enum` fatto da un conto con numeri più larghi dell'`enum` (`enum logic [3:0] {S1 = FREQ / 10000}`): i numeri si tagliano prima del conto, 0 invece di 10 | `findings/F3_enum_values.sv` | `standard.py` 244-272 (`constant`): gli ENUMITEM non si guardano |
| F1 | ALTO | `localparam HDR = {8'hA5, $bits(a)}` (anche `$size`, `$high`, `$countones`, `.num()`): 40 bit per lo standard, qui 32, e `8'hA5` sparisce | `findings/F1_concat_system_function.sv` | `standard.py` 189-206 (`beside`, `loose`) |
| F2 | MEDIO | I parametri dati a una classe, `c #(valore)::f()`: le regole che avvisano sui parametri dei moduli lì non guardano | `findings/F2_class_parameters.sv` | `standard.py` 267 e 573-581: solo CELL e DEFPARAM |
| F4 | MEDIO | Forme che hanno l'avviso in un `localparam`, e non l'hanno se scritte in un intervallo, una dimensione, `{n{..}}`, `(n)'(..)`, `[i +: n]`, un argomento per difetto | `findings/F4_forms_in_widths.sv` | `standard.py` 264-272 (`here`) |
| F6 | BASSO | Moltiplicatore 32 x 32 fatto di 2.048 sommatori in un vettore a due dimensioni: 98 s fra traduzione e avvisi | `findings/F6_multiplier.sv` | quasi tutto è l'albero che scrive Verilator (854 MB) |
| F7 | BASSO | Avviso di troppo ("a number less than 0 on less bits") su un parametro `string` | `w/b6.sv` t03 | `standard.py`, `defaults` (MINUS) |

Come leggere le prove: in ogni circuito l'uscita `bad` deve restare 0 (è il confronto con la stessa cosa scritta in forma semplice). Da noi vale 1. `check.py` con `FRONT_PLAIN=all` dice "0 differenze" e non scrive nessun NOTE: quindi anche i Verilator che prova danno il valore sbagliato.
Per F1, F2, F3 e F5 ho anche compilato un circuito unico con Verilator a mano, in quattro versioni (normale, `-O0`, `-O3`, `--public-flat-rw`). Tutte e quattro danno la stessa riga, con `a = 0`:

    f5=ff  en=ff  enum=0  hdr=8  mask=f          giusto: 1  1  a  a500000008  1

## F5 (ALTO) `W'('1)` con W = 1

    module t1 #(parameter int W = 1)(input [7:0] a, output [7:0] y, output bad); assign y = a + W'('1); assign bad = y != 8'(a + 8'd1); endmodule

- Comando: `FRONT_PLAIN=all python3 -I check.py findings/F5_cast_of_fill.sv t1 -`. Esce `0 differenze (0 registers, 0 memories, 5 operations, 88% of the bits moved)`, nessun NOTE.
- Con a = 0: noi `ff`, Icarus 12 `01`.
- Perché è giusto 1: il risultato di un cast a 1 bit è un numero di un bit (IEEE 1800, 6.24.1) senza segno, e ciò che è più largo prende zeri a sinistra. Con W = 4 Verilator fa giusto (`0f`), quindi lo stesso modulo cambia regola solo quando il parametro è 1.
- È codice comune: maschere e passi con la larghezza in un parametro. `t2`: maschera delle corsie `localparam logic [7:0] EN = LANES'('1)` con `LANES = 1`, tiene tutti gli 8 bit invece di uno. `t3`: contatore `c <= c + STEP_W'('1)` con `STEP_W = 1`, conta all'indietro (al tick 14: `ff` invece di `1`). `t4`: `a == 1'('1)` non è mai vero per a = 1.
- Vanno bene (provati): `logic'('1)`, `unsigned'('1)`, `$unsigned('1)`, `{a, 1'('1)}`, `localparam logic ONE = '1`.
- Causa: `V3Width.cpp` 3361-3365 toglie il cast ("CastSize not needed once sizes determined"). Quello che c'è dentro ha già un bit, quindi resta il `'1`, che poi si allarga da solo.
- Rara, stessa famiglia: un indice `a['1]` legge a[7] invece di a[1] (`w/c1.sv` t04).
- Come correggere: nell'albero del sorgente, un cast a 1 bit intorno a `'1` (anche dentro `~`, `&`, `?:` di soli `'0` e `'1`), se il posto dove va è più largo di 1 bit: avviso. Va guardato anche nelle costanti e nei valori dati ai parametri.

## F3 (ALTO) valore di un `enum`

    localparam int FREQ = 100000; typedef enum logic [3:0] {S0, S1 = FREQ / 10000} e;   // S1 = 10

- Comando: `FRONT_PLAIN=all python3 -I check.py findings/F3_enum_values.sv t5 -`: `0 differenze`, nessun NOTE. Noi `S1 = 0`, Icarus `a`.
- Altri: `t1` `PAGE = BASE >> 8` in 8 bit (41 -> 0), `t2` `BASE / 256` (41 -> 0), `t4` `ADDR[15:8] % 7` (4 -> 2), `t7` come t5 con un parametro senza tipo, `t8` un -3 di 8 bit in un `enum` di 16 senza segno (`fffd` -> `00fd`), `t9` un divisore `BIT = CLK_HZ / BAUD - 1`: il conteggio finisce nel posto sbagliato dal primo tick.
- Succede anche con soli numeri: `enum logic [2:0] {A = 16 >> 2}` dà 0 invece di 4, `enum logic [3:0] {D = 100 % 7 + 4}` (`w/b2.sv`).
- Perché è giusto: il valore si calcola con i bit dei suoi operandi e poi si mette nel tipo dell'`enum`. 100000 / 10000 fa 10 e ci sta in 4 bit. Nessuna lettura dello standard taglia 100000 a 4 bit prima di dividere.
- Vanno bene (provati): lo stesso conto dentro `8'(...)`, dentro una funzione, i confronti, somme e prodotti senza segno.
- Causa: `V3Width.cpp` 3752-3773 finisce il conto con il tipo dell'`enum`, senza prendere prima la larghezza più grande.
- Come correggere: per ogni ENUMITEM con un valore, avviso se il conto ha operandi più larghi dell'`enum` e dentro c'è qualcosa che riporta giù i bit alti (`>>`, `/`, `%`; le regole ci sono già, `DOWN` e `spills`), o se un operando con il segno va in un `enum` più largo senza segno.

## F1 (ALTO) una funzione di sistema dentro `{ }` in un parametro senza tipo

    localparam HDR = {8'hA5, $bits(a)};   assign tag = HDR >> 32;   // tag = a5

- Comando: `FRONT_PLAIN=all python3 -I check.py findings/F1_concat_system_function.sv t2 -`: `0 differenze`, nessun NOTE. Noi `HDR = 8`, `tag = 0`; Icarus `a500000008`, `a5`.
- Lo stesso per `$countones` (t3), `$size` (t4), `$high`, `{2{$bits(t)}}`, `X.num()` (`w/a6.sv`), e dentro una funzione (`w/c6.sv` t18).
- Perché è giusto: queste funzioni danno un `integer` o un `int`, che ha 32 bit suoi; 8 + 32 = 40.
- È la forma JOINED, che ha già l'avviso per `{A, B}` con numeri senza misura: `loose` guarda solo gli argomenti di `$bits`, non che il suo risultato per Verilator è "senza misura". `$bits(logic [7:0])` ha l'avviso per caso, per via del 7 e dello 0 scritti dentro.
- Come correggere: in `loose` rispondere vero per ATTROF, COUNTONES, COUNTBITS e i metodi degli `enum`. `$clog2` di un parametro con tipo oggi è giusto.

## F2 (MEDIO) i parametri di una classe

    class mask_c #(parameter logic [3:0] MASK = '1); static function automatic logic [3:0] f(input logic [3:0] x); return x & MASK; endfunction endclass
    assign y = mask_c#(1)::f(a);     // a & 1

- Comando: `FRONT_PLAIN=all python3 -I check.py findings/F2_class_parameters.sv t1 -` (fino a t6): `0 differenze`, nessun NOTE, `bad = 1`. `t7` è la stessa cosa con un modulo: lì il NOTE c'è.
- Mancano quattro avvisi che ci sono per i moduli: `'1` e 1 (t1, t6), stesso valore con un'altra larghezza (t2, t5), conto con meno bit del parametro (t3: 44 invece di 300), numero negativo corto (t4: 255 invece di -1).
- MEDIO e non ALTO: è il modo dello standard per avere funzioni con parametri (13.8), ma nei chip veri si vede poco.
- Come correggere: `at_parameters` e `constant` devono guardare anche i valori dati alle classi (CLASSREFDTYPE, CLASSORPACKAGEREF, `typedef c#(1) m`).

## F4 (MEDIO) le stesse forme dentro una larghezza

    localparam logic [3:0][7:0] CFG = 32'h00001200; wire [8'(CFG >> 8) - 1:0] x;     // 18 bit

- Comando: `FRONT_PLAIN=all python3 -I check.py findings/F4_forms_in_widths.sv t2 -`: `0 differenze`, nessun NOTE, `bad = 1`. La stessa espressione in un `localparam` (t1) ha il NOTE.
- Ho provato 18 forme in 32 posti (`tools/ctx.py`, `tools/ctxrun.py`). Le forme senza avviso sono tre: il cast EARLY di un vettore a più dimensioni, la potenza di un numero con il segno (t8: 13 invece di 37), il cast `16'(S >>> 1)` guardato due volte (t9). I posti sono: intervalli e `typedef`, dimensioni, campi di struct, `{n{..}}`, `(n)'(..)`, `[n-1:0]`, `[0 +: n]`, `enum`, argomento per difetto, porta. Non tutte e tre in tutti i posti. La terza manca anche nei campi di una lista di struct, negli argomenti e negli indici.
- t7: una dimensione `m [8'(A + B)]` con A = 200 e B = 100 di 8 bit perde il cast: 300 posti invece di 44.
- MEDIO: sono forme rare. La causa però è quella delle ultime letture: una regola giusta che guarda in un posto solo.
- Come correggere: in `constant`, mettere in `here` tutte le espressioni costanti dell'albero di `cells` (RANGE, dimensioni, `countp`, la larghezza di CASTSIZE e di SELPLUS/SELMINUS, `valuep` di ENUMITEM, i valori per difetto degli argomenti), non un elenco di nodi.

## F6 e F7 (BASSI)

- F6: 16 x 16 (512 sommatori) circa 12 s in tutto; 32 x 32 (2.048): Verilator 33,5 s, traduzione 10 s, avvisi 54 s. Gli avvisi rifanno girare Verilator. La sezione 3 del piano parla già di un moltiplicatore 32 x 32 piatto.
- F7: `ks #("AB")` con `parameter string S = "A"` porta l'avviso sui numeri negativi. Il valore è giusto.

## Cosa ho verificato / cosa NON ho verificato

Verificato:
- **Circuiti a mano: circa 250** (`w/a*.sv`, `b*.sv`, `c*.sv`, `same.sv`, `findings/`), quasi tutti con il risultato scritto anche in forma semplice, e con Icarus dove li accetta: FIFO, FIFO con due clock, UART, SPI, AXI-lite, arbitro, banco di registri, una CPU piccola e la decodifica RISC-V, cache, skid buffer con interfacce e struct, CRC, LFSR, ALU, FSM, moduli che contengono sé stessi, pacchetti, classi, macro, `generate`, nomi gerarchici, primitive, array di istanze. A parte i casi sopra, nessun errore. Ogni differenza con Icarus, o con il valore che aspettavo io, l'ho guardata: erano errori miei o di Icarus.
- **11 circuiti grandi** (AES, coda di issue, CAM, somma in virgola mobile, ordinamento, memoria a 4 scritture...): tutti uguali con `check.py`, traduzione e avvisi sotto i 2 s.
- **Generatori miei**, con il valore giusto calcolato da un mio programma in Python secondo lo standard:
  - `tools/gconst.py`: espressioni costanti in circa 18 posti, più di 45.000 moduli in corse finite. Da qui F1, F3 e F5.
  - `tools/grun.py`: le stesse espressioni mentre il circuito gira, in 24 posti, circa 6.000 moduli. Nessun errore vero (4 segnalazioni erano errori del mio generatore, corretti).
  - `tools/gfun.py`: funzioni con cicli, `break`, `return`, array e struct, calcolate prima e durante, 1.440. Nessun errore.
- **`tools/gsys.py`**: 1.130 sistemi con clock divisi e fermati, latch, reset asincroni, due clock, contro Icarus: 1.115 uguali, 3 con avviso, 12 diversi. Ne ho aperti 5: larghezza di un'espressione data a una porta più larga (errore noto di Icarus), due clock che si muovono insieme, ordine al tempo zero. Gli altri 7 non li ho aperti uno per uno.
- **La regola SAME** in 48 modi di scrivere il valore dato al parametro (`tools/same.py`): l'avviso c'è sempre.

NON verificato:
- Gli altri simulatori commerciali: per lo standard mi baso sul testo, sul mio calcolo e su Icarus.
- Due corse di `gconst.py` (semi da 1.450.001.000 e da 1.450.020.000) e una con le forme in più (da 1.450.410.000) le ho fermate io prima della fine; non sono nei conti.
- Il giudice con errori messi apposta (`mutants.py`), i chip interi, `standard_check.py` e `fuzz.py` del progetto: non li ho fatti girare.
- La verità dei documenti: ho letto la sezione 3 del piano, non il resto.
- `foreach`, `$past`, asserzioni, `wand` e simili: solo quello che è nei circuiti sopra.
