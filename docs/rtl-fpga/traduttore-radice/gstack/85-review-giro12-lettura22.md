> **Ventiduesima lettura del giro 12 (26/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `45791a21`. I rilievi sono corretti dopo questa lettura, o scritti fra i limiti del piano. Circuiti: `lab/rtl-fpga/traduttore-radice/casi/round12/pass22/reviewer_a/`.

NON PULITO: 1 CRITICO, 5 ALTO, 1 MEDIO, 2 BASSO

# Lettura 22, lettore A — traduttore radice (`front/`), HEAD 45791a21, base b0cc45a8

Skill gstack `review`, modo completo, fatta tutta da me: prima il diff b0cc45a8..HEAD, poi il traduttore. Circuiti in `/tmp/rev_g22_a/findings/`, attrezzi in `/tmp/rev_g22_a/tools/`.
Comandi dalla cartella `front/`, dopo `source /tmp/rev_g22_a/env.sh`. `F` = `/tmp/rev_g22_a/findings`. "I quattro Verilator" = normale, `-O0`, `-O3`, `--public-flat-rw`.

| N. | Voto | Cosa | Circuito | Dove |
|---|---|---|---|---|
| C1 | CRITICO | Una ROM o un registro riempito in `initial` (o nella dichiarazione) con un `case` che Verilator trasforma in tabella vale 0: nessuno stop, nessuna NOTE | `C1_seven_segments.sv`, `W5g.sv`, `PS.sv` | `netlist.py:721`, `:1650` |
| A1 | ALTO | `casez`/`casex` con `?` in una funzione costante: quelle voci non corrispondono mai; nessuna NOTE | `N7_casez.sv` | valutatore di costanti di Verilator; manca la regola in `standard.py` |
| A2 | ALTO | `import p::*` e poi `import q::X` nello stesso posto: resta `p::X`; nessuna NOTE | `N1_import.sv` | `V3SymTable.h:234-243`; manca la regola |
| A3 | ALTO | Scrittura oltre la fine dentro una funzione costante: fa il giro; nessuna NOTE | `N3_mask.sv` | `execute.py:384-389` (`wraps`) guarda solo i processi |
| A4 | ALTO | `sum()`, `**` e `inside` con segni misti nelle costanti: valore diverso dallo standard; nessuna NOTE | `N4_sum.sv`, `N5_power.sv`, `N6_inside.sv` | `standard.py:94-103`, `:137`, `:219` |
| A5 | ALTO | Il traduttore si rompe con `type(x)'(...)`: `KeyError('name')` | `N8_type_cast.sv`, `N8_type_inside.sv` | `standard.py:418`, nato in b0cc45a8 |
| M1 | MEDIO | Un nome usato prima di una dichiarazione interna con lo stesso nome prende quella interna; nessuna NOTE | `N2_before.sv` | manca la regola |
| B1 | BASSO | NOTE falsa su `c #(.K(i))` con `i` genvar e `parameter K=0` | `q13.sv`, blocco f1 | `standard.py` |
| B2 | BASSO | `@(posedge {a[0], a[1]})` non parte mai; la NOTE non dice il motivo vero | `E4_concat.sv` | `netlist.py` |

A1, A3 e A4 hanno la stessa radice: le regole non guardano dentro le funzioni usate solo per calcolare costanti. C1 è più vecchio del diff: stesso errore con b0cc45a8 e con 67ec78e0. A5 è nato in b0cc45a8.

## C1 — CRITICO
Il circuito è la solita tabella per il display a sette segmenti:

    function automatic [6:0] seg(input [3:0] x); case (x) 4'h0: seg = 7'h3f; ... endcase endfunction
    initial for (int i = 0; i < 16; i++) ROM[i] = seg(i[3:0]);
    always_ff @(posedge clk) g <= ROM[a];

`FRONT_PLAIN=all python3 -I check.py $F/C1_seven_segments.sv t - clk=2`
→ `DIFFERENZA tick 0: register t.g: ours 0x0, Verilator 0x7 (450 in all)`, senza NOTE.
`python3 -I other_simulator.py $F/C1_seven_segments.sv:t` → `DIFF ... g at tick 1: Icarus 3f, ours 0`.
I quattro Verilator danno tutti `3f 6 5b 4f` ai primi quattro indirizzi: è il valore giusto. Qui esce 0.

Altri casi rifatti:
- `C4_declaration.sv` (`logic [6:0] r = seg(4'd5);`): `register t.r: ours 0x0, Verilator 0x6d`.
- `C6_leading_zeros.sv` (`casez`): `ours 0x0, Verilator 0x2 (365 in all)`.
- `W5g.sv` (il più piccolo, `casez` scritto direttamente in `initial`): `register t.ROM: ours 0x0, Verilator 0x9`.
- `PS.sv` (`g <= $past(f(a))`), stessa radice in un'altra riga: `tick 0: register t.g: ours 0x0, Verilator 0x47`.
- Sbagliano anche `C2_verilog`, `C3`, `C5`, `W2` e sette forme di `q23.sv` (interfaccia, generate, reset asincrono e altre).

Causa. Verilator mette i valori del `case` in una costante larga, `__Vconstpool.CONST_n`, col numero in `valuep`. `netlist.py:721` (`start`/`settle`) legge una variabile che non è un array con `... if v in tables else 0`: quindi sempre 0. `netlist.py:1650` (`value_before`) fa lo stesso con `self.declared.get(v, 0)`.

Perché non si è visto. Serve la larghezza nelle voci (`4'd3:`). Con `3:` il `case` è di 32 bit, Verilator non fa la tabella e il risultato è giusto. Il giudice l'errore lo vede (`DIFFERENZA`), ma nessun generatore che ho letto scrive un circuito così.

Correzione, provata nella mia copia (`/tmp/rev_g22_a/tmp/netlist.fixed.py`): alla 721 usare il numero di `valuep` quando è un `CONST` e nessuno scrive la variabile; alla 1650 usare `self.init` per queste variabili. Con questa C1–C6, W5g, tutto q23 e PS danno `0 differenze`. Conviene aggiungere a un generatore un `initial` con un `case` a voci larghe quanto il valore.

## A1 — ALTO
`N7_casez.sv`: `top_bit(8'b0010_1100)`, con `casez` e voci `8'b001?????`, calcola un `localparam`. Deve dare 6, dà 0.
`check.py $F/N7_casez.sv t - clk=2` → `0 differenze`, nessuna NOTE. Icarus: `DIFF q at tick 4: Icarus 0, ours 2`. I quattro Verilator: `a=ff q=ff`; il giusto è 3.
Causa: `V3Simulate.h:1142-1176` confronta le voci con un `==` semplice. La stessa funzione su un valore che cambia, o in `initial`, è giusta. Succede anche nella larghezza di una porta (`k6.sv`), in `k5.sv` e in `q18.sv`.
Correzione: NOTE, o stop, quando un `casez`/`casex` con cifre diverse da 0 e 1 sta in una funzione chiamata da un'espressione costante.

## A2 — ALTO
`module t import common_pkg::*, wide_pkg::WIDTH; (...)`, con `WIDTH` 8 nel primo pacchetto e 16 nel secondo. Per lo standard (26.3) vince l'import esplicito: 16 bit. Qui e in Verilator il registro è di 8.
`check.py $F/N1_import.sv t - clk=2` → `0 differenze`, nessuna NOTE. Icarus: `DIFF q at tick 4: Icarus 1d2e, ours 2e`. I quattro Verilator: `d=abcd q=cd`. Verilator non avvisa nemmeno con `-Wall`.
Causa: `V3SymTable.h:234-243` non sostituisce un nome già importato. Vale anche per funzioni, tipi, enum e task, e nel corpo del modulo, nei pacchetti e nelle interfacce (`q3`, `q4`, `q5`). È giusto se l'import esplicito viene prima, o sta in un blocco interno.
Correzione: NOTE quando nello stesso posto c'è `p::*` prima di `q::X` e `X` esiste in tutti e due.

## A3 — ALTO
`N3_mask.sv`: `for (int i = 0; i < LEN; i++) mask[FIRST + i] = 1'b1;` con FIRST 6 e LEN 4, in una funzione usata per un `localparam`. Il giusto è `c0` (i bit fuori si perdono), esce `c3`.
`check.py` → `0 differenze`, nessuna NOTE. Icarus: `DIFF q at tick 3: Icarus 0, ours 2`. I quattro Verilator: `d=ff q=c3`.
Il piano (sezione 3) dice che in scrittura l'avviso c'è: qui non c'è. La stessa funzione usata nella logica o in `initial` ce l'ha. Altri casi in `k3.sv` e `k2.sv`.

## A4 — ALTO
Tutti con `check.py ... t - -` → `0 differenze` e nessuna NOTE. I quattro Verilator sono d'accordo tra loro.
- `N4_sum.sv`: `localparam int TOTAL = p::SIZE.sum();` su numeri di 8 bit. Lo standard dà 24, qui 280 (con a=a5: `1bd`, il giusto è `bd`). Icarus non lo compila.
- `N5_power.sv`: `u + s ** 2`, con `u` senza segno e s = -3. Il giusto è 64010, qui 10. Icarus: `DIFF y at tick 0: Icarus fa0a, ours a`.
- `N6_inside.sv`: `s inside {5'd15, 5'd2}`, con `s` di 4 bit con segno che vale -1. Con a=a5 il giusto è `a5`, esce `5a`. Icarus non ha `inside`.

Le stesse espressioni nella logica hanno la NOTE. Correzione per A1, A3 e A4 insieme: applicare le regole anche alle funzioni chiamate da espressioni costanti. Per `unique if`, cast, liste, `repeat` e confronti con x è già così (visto in `k.sv`).

## A5 — ALTO
`timer #(.TOP(type(N)'(N - 1))) u(...)`:
`check.py $F/N8_type_cast.sv t - clk=2` → `GUASTO: KeyError('name') typed:418 < kind:382 < look:265`.
`assign y = type(a)'(a + 1) inside {[1:9], 20};`:
`check.py $F/N8_type_inside.sv t - -` → `GUASTO: KeyError('name') typed:418 < kind:382 < apart:468`.
Verilator accetta tutti e due. La riga 418 di `standard.py` usa `to['name']`, che in un `type(...)` non c'è.
Correzione provata: `to.get('name')` e, in fondo alla ricerca, `or {'type': ''}` al posto di `or {}`. Servono tutte e due: con la sola prima si rompe con `KeyError('type')`. Dopo, i circuiti di `k8.sv` e 440 circuiti a caso passano senza rotture.

## M1 — MEDIO
`N2_before.sv`: `wire [7:0] low = a & ((1 << W) - 1); localparam int W = 5;` in un blocco, con `W = 2` fuori. Il giusto è W = 2, perché quello interno non è ancora dichiarato; qui e in Verilator vale 5 (a=ff: y=1f invece di 03, z=8 invece di 02). `check.py ... t - -` → `0 differenze`, nessuna NOTE.
Medio perché è codice raro. Anche Icarus fa come Verilator: la prova è solo la regola dello standard, che cito a memoria.
Correzione: NOTE quando un nome è usato prima della sua dichiarazione e ne esiste uno uguale più fuori.

## B1, B2 — BASSO
- B1: `q13.sv`, blocco f1: con `c #(.K(i))`, `i` genvar uguale a 0 e `parameter K=0`, esce la NOTE "a parameter without a type … equal to its default but another width or sign". I tipi sono uguali: è falsa, e la forma è comune. Con un `localparam int Z = 0` non esce.
- B2: `E4_concat.sv`: `always @(posedge {a[0], a[1]}) g <= g + 1;` non parte mai (Icarus g=1, qui 0; Verilator come qui). La NOTE dice solo che a `t.g` nessuno dà un valore. Correzione: dire che il fronte è su più segnali messi insieme.

## Cosa ho controllato, specialista per specialista
- **Passi della review sul diff** (ambito, passaggio critico, casi ai bordi): ho letto tutto il diff e provato le regole nuove di `standard.py`. Il controllo sulle modifiche alle prove dice: il diff aggiunge casi, e gli "excused" di `other_simulator.py` sono più severi. Non ho visto controlli allentati.
- **Trasversale** (`cross-cutting.md`, l'unico file di specialista che c'è nella skill):
  - errori zitti: C1, A1–A4, M1;
  - strade di errore: A5; 1.190 circuiti a caso cercando rotture, trovata solo quella;
  - bordi: larghezze, segni, indici fuori, valori zero;
  - confini tra pezzi: albero di Verilator → regole → netlist → giudice;
  - fiducia nei dati in ingresso: nomi con `\`, nomi lunghi, parole del C++ (10 su 10 uguali);
  - danni che non si annullano: niente da segnalare in ciò che ho letto.
- **Prove, tempi, manutenzione** (nessun file nella skill, guardati lo stesso): 20 circuiti grandi più altri mirati. Il giudice più lento 18,1 s (1.000 moduli con parametri diversi), le note più lente 13,6 s. Niente nell'ordine dei minuti.
- **Non fatto della skill**: seconda opinione di Codex o di altri agenti (vietata dal compito), domande a persone, registri, telemetria, installazioni.

## Cosa ho verificato
Circa 1.300 circuiti o blocchi miei, più 4.800 di `standard_check.py` e 2.450 coppie `unique if`.
- `standard_check.py all 1350000000 1350000003`: 0 differenze senza avviso.
- `fuzz.py`, 40 circuiti ciascuno: r_forms 39 uguali e 1 con due risposte; r_const 40 uguali; r_empty 35 e 5; r_whole 37 e 3. Tutte le due risposte stampate hanno la NOTE.
- `unique if`: 1.715 coppie diverse dallo standard, 0 senza NOTE, 781 NOTE in più del necessario.
- 98 corpi di funzione × 7 valori, costante contro logica: senza avviso differisce `casex` (A1); le altre differenze sono valori x, o letture oltre la fine con la NOTE. Gli stessi corpi in `initial`: 97 giusti, 0 sbagliati.
- 80 circuiti a caso con `case` in tabella nella logica normale: 80 uguali. C1 riguarda solo i valori iniziali e `$past`.
- Le correzioni di C1 e A5 sono provate solo nella mia copia, su questi circuiti, non sulla lista conosciuta. Poi ho rimesso i file originali. L'unica modifica rimasta nella copia è in `standard_check.py` (da 4 processi a 1).

## Cosa NON ho verificato
- **Quattro differenze con Icarus senza NOTE, causa non dimostrata**: `clocks_1352000001`, `clocks_1352000007`, `rare_1352000002`, `zero_1352000037` (copie in `/tmp/rev_g22_a/tmp/four/`). Contro Verilator il giudice dà `0 differenze` su tutti e quattro (i due `clocks` con `clk=2,clk2=6`). Sospetto passaggi da x a 0 all'inizio o gare tra due clock, ma non l'ho provato: non le conto come errori e vanno guardate.
- Molti circuiti di Icarus non si compilano (per esempio 38 su 40 di `zero`): lì il confronto non dice niente.
- Chip interi, lista conosciuta, ChiBench, `past_end.py`, `variants.py`, `scale.py`, `mutants.py`, `typed_check.py`.
- I numeri scritti in CONSEGNA e PIANO.
- Lo standard è citato a memoria (26.3, 7.12.3, capitolo 11): non avevo il testo.
- Non ho letto riga per riga tutto il traduttore: ho letto il diff, gran parte di `standard.py` e parti di `netlist.py` ed `execute.py`.
