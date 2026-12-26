> **Ventitreesima lettura del giro 12 (26/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `232c26fa`. I rilievi sono corretti dopo questa lettura. Circuiti: `lab/rtl-fpga/traduttore-radice/casi/round12/pass23/reviewer_c/`.

NON PULITO: 0 CRITICO, 2 ALTO, 1 MEDIO, 1 BASSO

# Lettura 23, giro 12: lettore C (regole giuste, messe in un posto solo)

Codice letto: `232c26fa` (base `45791a21`). Circuiti in `/tmp/rev_g23_c/findings/`, programmi in `/tmp/rev_g23_c/tools/`. Prima di ogni comando: `source /tmp/rev_g23_c/env.sh`.
- `python3 -I check.py FILE TOP - clk=2` (da `front/`), con `FRONT_PLAIN=all`.
- `python3 -I /tmp/rev_g23_c/tools/vv.py FILE TOP "a=2;a=fe" y,e`: cinque Verilator (normale, -O0, -O3, --public-flat-rw, --no-assert). `y` e' la forma, `e` il valore dello standard scritto senza dubbi.
- `bash /tmp/rev_g23_c/tools/go.sh b1`: tutti i circuiti di una cartella, `y` contro `e`, con gli avvisi. `python3 -I /tmp/rev_g23_c/tools/tm.py FILE TOP`: i secondi.

| n | voto | cosa | circuiti | riga di `front/standard.py` | nato con l'ultima modifica |
|---|---|---|---|---|---|
| F1 | ALTO | `inside` con un intervallo su un numero con il segno, dentro una condizione (`if (x inside {[-4:4]})`, `?:`, `!`, `&&`, `{}`, `case (1'b1)`): Verilator e noi confrontiamo senza segno, l'intervallo non prende niente. Nessun avviso | `A1_inside.sv`, `b7/tg9.sv`, `b1/`, `b2/`, `mx/tinsr.sv` | `apart`, ramo `len(e) == 2` (647 e seguenti) | no: l'avviso c'e' solo per `case ... inside` |
| F2 | ALTO | tempo: modulo che contiene se' stesso e si passa `.W(W)`: 86 s di avvisi per 12 ingressi (`check.py`: 2 min 3 s), con la memoria 0,3 s | `time/A2_tree.sv` | `defaults`, funzione `full` (720) | **si'** (stessa causa corretta in `valued`, non qui) |
| F3 | MEDIO | regole nuove sui nomi: mancano i nomi di un `enum`, le `class`, e un `import` scritto dopo l'uso | `a2/ts19.sv`, `b9/tm13.sv`, `b8/th1.sv`, `b8/th2.sv` | `scopes` (197) | si', regola nuova chiusa a meta' |
| F4 | BASSO | avviso falso: lo stesso nome arrivato da due package, uno dei quali lo riesporta (`export p::X`) | `a2/ts11.sv` | `scopes` (197) | si' |

## F1. `inside` con il segno in una condizione (ALTO)

```systemverilog
module sat2(input signed [15:0] acc, output logic ok, good);
  always_comb if (acc inside {[-128:127]}) ok = 1; else ok = 0;
  assign good = acc >= -128 && acc <= 127;
endmodule
```
- `check.py A1_inside.sv sat2 -`: `0 differenze (0 registers, 0 memories, 11 operations, 50% of the bits moved)`, nessuna NOTE. Lo stesso `sat`, con il registro.
- `vv.py A1_inside.sv sat2 "acc=2;acc=fff0;acc=80" ok,good`: tutti e cinque `ok=0 good=1 | ok=0 good=1 | ok=0 good=0`. Giusto: 1, 1, 0.
- Caso di tutti i giorni, un limitatore a parametri (`b7/tg9.sv`, `sat = !(d inside {[MIN:MAX]})`, MIN = -8, MAX = 7): con d = 2 esce 7 e "saturato"; giusto 2. Nessuna NOTE.
- **Perche' il giusto e' quello:** tutti i numeri hanno il segno, quindi `x >= -4 && x <= 4` si fa con il segno. E Verilator si contraddice da solo: `assign y = x inside {[-4:4]}` da' il valore giusto, `if (x inside {[-4:4]})` no.
- **Dove succede** (`mx/tinsr.sv`, 32 posti): sbagliato in `if`, `else if`, `?:`, `!`, `&&`, `||`, `{}`, `{3{}}`, voce di un `case (1'b1)`, `while`, `for`, `unique if`, `|x`, `>>`, `always_ff`, `always_latch`. Anche prima del circuito: `localparam L = (K inside {[-4:4]}) ? 5 : 6`, il valore dato a un'istanza, una larghezza, una funzione costante (`b2/ta3`-`ta6`). Giusto in `assign` diretto, `return`, `==`, `+`, `if` di un `generate`. Gli intervalli tutti sotto zero o tutti sopra sono giusti. Anche a 70 bit (`b7/tg3.sv`).
- **Causa in Verilator.** `V3Width.cpp`, `visit(AstInside*)` (3886) fa con `newAndFromInside` due confronti senza segno; diventano con il segno solo se quel punto viene guardato una seconda volta.
- **Causa da noi.** `apart` conosce lo sbaglio per il `case` ("here always without"), ma per `inside` parla solo se i segni sono misti. In `standard_check.py` il tipo `inside` non mette mai la forma in una condizione. Icarus non legge `inside`, quindi neanche il secondo simulatore poteva vederlo.
- **Correzione provata** (`findings/fix_F1.diff`): un `elif s is not False: note(...)` in quel ramo. Tutti i circuiti di `b1`, `b2`, `b7` e `mc2` dove il valore e' sbagliato prendono la NOTE. Esce anche dove il valore e' giusto (`assign` diretto). Per non averla li' basta guardare nell'albero dopo `width` se il confronto e' `GTE`/`LTE` o `GTES`/`LTES`. Non passata sui casi noti.

## F2. Tempo con un modulo che contiene se' stesso (ALTO)

`A2_tree.sv`: somma di N numeri ad albero, quattro rami se N e' multiplo di 4, tre se di 3, altrimenti due (40 righe). Ogni istanza passa `.W(W)`; `pipe` ha un `parameter int WIDTH`, a cui si da' `W`.
- `tm.py`: `verilator 0.1 translate 0.0 notes 85.9 of which standard.against 85.8`. `check.py`: `0 differenze`, 2 min 3 s.
- Con quattro rami soli (`time/T7.sv`): 0,8 s, `full` chiamata 480.598 volte. Cresce come (rami + 1) alla ottava.
- **Causa.** `full` (nuova) segue i valori dati al parametro fino a 8 passi, senza ricordare quelli gia' visti: e' l'errore che questa stessa modifica corregge in `valued` con `seen`. La famiglia nuova di `scale.py` passa solo `N`, non `W`.
- `CONSEGNA.md`, causa 124 ("217 s, ora 0,3 s"), e' vera per quel circuito, non per la classe.
- **Correzione provata** (`findings/time/fix_full.diff`): un `seen` anche in `full`. Da 85,9 s a 0,3 s. Non passata sui casi noti. `loose`, che scende allo stesso modo, sui tre circuiti provati (`time/A2_loose*.sv`) resta a 0,3 s perche' si ferma al primo che trova.

## F3. Nomi: tre casi che la regola nuova non guarda (MEDIO)

```systemverilog
typedef enum logic [2:0] {P0=1} e0;
if (1) begin : g  wire [2:0] w = P0;  typedef enum logic [2:0] {P0=6} e1;  assign y = w;  end
```
- `a2/ts19.sv`: y = 6, giusto 1 (`P0` di dentro non e' ancora dichiarato). `check.py`: `0 differenze`, nessuna NOTE; `other_simulator.py`: `DIFF y at tick 0: Icarus 1, ours 6`. Con un `localparam` al posto dell'`enum` la NOTE esce.
- `b8/th1.sv`, `th2.sv`: `wire [7:0] w = X; import q1::*;` (o `import q2::X;`) in un blocco, con una `X` fuori: y = 5, giusto 3. Cinque Verilator uguali fra loro, nessuna NOTE.
- `b9/tm13.sv`: `import q13::*; import r13::C;` con una `class C` di funzioni statiche in tutti e due: resta quella di `q13` (y = a + 1, giusto a + 2). Cinque Verilator uguali fra loro, nessuna NOTE.
- **Causa.** In `scopes` i nomi del blocco sono solo `VAR` e `TYPEDEF`, quelli dei package non hanno `CLASS`, e degli `import` non si guarda la riga.
- MEDIO come `M1` della lettura 22: usare un nome prima della sua dichiarazione non e' codice comune.
- **Correzione (non provata):** aggiungere `ENUMITEM` (sta dentro il `typedef`) e `CLASS`; per un `import` confrontare la sua riga con quella dell'uso.

## F4. Avviso falso (BASSO)

`a2/ts11.sv`: `package r; import q::*; export q::X; endpackage`, poi `import r::X`: e' la stessa `X`, il valore e' giusto, ma esce la nota di `import p::*; import q::X`.

# Cosa ho verificato / cosa NON ho verificato

**Verificato**
- Circa 540 file di circuiti scritti da me, con il valore giusto accanto, piu' 10 file con circa 600 costanti l'uno. Molti sono tabelle "forma per posto": 30 forme da un bit in 32 posti, 33 forme con piu' bit in 43 posti, 26 indici e confronti in 50 posti, altre 32 forme in 25 posti, 38 forme in 16 posti dove si calcola prima del circuito. Dove il mio valore era diverso l'ho rifatto a mano: in una dozzina di casi avevo sbagliato io. Restano solo quelli di F1-F4. Una quindicina di file di queste tabelle si ferma (Verilator non accetta la forma, o fermate scritte nel piano): li' la forma e' provata solo in altri file, o non e' provata.
- Le regole nuove in tutti i posti del linguaggio che mi sono venuti in mente: `'1` come default (27 circuiti), nomi (58), funzioni calcolate prima (56), numeri senza misura in fila e `sum()` (35), fronte di piu' bit, `tri0`/`tri1`, ritardi (31), registri che partono da tabelle (13: struct, interfacce, package, latch, `generate`, 80 bit). Tutte bene, tranne F1-F4.
- Parametri di tipo, numeri con la virgola, testi, istanze con lo stesso valore e misura diversa (20): giusto o con l'avviso.
- 160 circuiti a caso (`first`, `r_const`, `r_empty`, `r_forms`, semi 1.420.000.000 e oltre): 154 uguali, 6 "due risposte" con la NOTE. `standard_check.py` `default`, `place`, `name`: 2.400 circuiti, nessuno senza avviso.
- Tempo: CRC a 32 bit, tabelle da 256 funzioni, 150 blocchi uno dentro l'altro, package con 3.000 costanti, 400 registri, 1.500 istanze, gerarchia a cinque livelli. Lento solo F2. Nessun guasto del programma.
- Documenti: 18.149 casi noti, 47 famiglie, 1.327 e 2.071 righe: veri.

**NON verificato**
- `standard_check.py early`: fermato dal mio limite di 45 secondi, nessun risultato.
- Le due correzioni provate non sono passate sui casi noti (il compito chiede di non lanciarli).
- Il giudice (`bench.py`, `check.py`), `cxx.py`, `moment.py`: usati, non riletti riga per riga. Nessun errore messo apposta.
- `z = {<<{a}}` con `a` piu' larga di `z` (`b5/tr19.sv`): Verilator tiene i bit bassi del risultato. Lo standard lo chiama errore, quindi non e' un rilievo.
- F1: Icarus non legge `inside`; il valore giusto viene dallo standard e dalla stessa cosa scritta con `>=` e `<=`.
