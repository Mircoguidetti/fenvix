> **Ventiduesima lettura del giro 12 (26/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `45791a21`. I rilievi sono corretti dopo questa lettura, o scritti fra i limiti del piano. Circuiti: `lab/rtl-fpga/traduttore-radice/casi/round12/pass22/reviewer_c/`.

NON PULITO: 0 CRITICO, 2 ALTO, 1 MEDIO, 1 BASSO

# Lettura 22, giro 12: lettore C (quello che sta fra le parti)

Codice letto: `45791a21`. Circuiti in `/tmp/rev_g22_c/findings/`, programmi in `/tmp/rev_g22_c/tools/`. Nessun nostro valore diverso da tutti i Verilator, nessun guasto.
Prima di ogni comando: `source /tmp/rev_g22_c/env.sh`.
- `python3 -I /tmp/rev_g22_c/tools/ye.py FILE [TOP]`: la nostra traduzione, `y` (la forma) contro `e` (il valore dello standard scritto senza dubbi), e gli avvisi.
- `python3 -I /tmp/rev_g22_c/tools/vv.py FILE TOP "d=ffff" y,e`: cinque Verilator (normale, -O0, -O3, --public-flat-rw, --no-assert).
- `python3 -I /tmp/rev_g22_c/tools/tm.py FILE TOP`: i secondi. `tm_old.py` fa lo stesso con lo `standard.py` di `b0cc45a8` (serve in `/tmp/rev_g22_c/old/standard.py`; una copia e' in `tmp/standard_old.py`).

| n | voto | cosa | circuiti | riga di `front/standard.py` | nato con l'ultima modifica |
|---|---|---|---|---|---|
| F1 | ALTO | parametro **con** il tipo e default `'1`, a cui si da' `1` (o default `1`, a cui si da' `'1`): Verilator e noi teniamo il default, nessun avviso | `F1_ones.sv` t1-t6, tdir; `F1b.sv` t1, t2, t3, t6, t9; `r1.sv` | `defaults`, il filtro `typed` (531) | no, ma e' la regola appena allargata (MINUS), chiusa a meta' |
| F2 | ALTO | tempo: un modulo che richiama se' stesso con quattro rami (massimo di 16 numeri, 20 righe): 217 s di avvisi, prima 0,3 s | `F2_max.sv`, `F2_tree.sv` | `valued` (875) e `("given", ...)` (82) | **si'** |
| F3 | MEDIO | parametro largo a cui si da' un conto piu' stretto con `'1`, o uno spostamento a destra di un numero con il segno: nessun avviso | `F3_wide.sv` top, ts; `n1.sv` t1, t2, t5, t6, t11, t15 | `narrow` (257 e `look`) | no, regola chiusa a meta' |
| F4 | BASSO | avviso falso su codice comune con il valore giusto | `F3_decode.sv` td; `j1.sv` t10, t17 | regole "digits z" e "`inside` with an array" in `against` | no |

## F1. Default `'1` e valore `1` (ALTO)

```systemverilog
module lane #(parameter logic [3:0] LANES = '1)(input clk, input [3:0] a, output logic [3:0] q); always_ff @(posedge clk) q <= a & LANES; endmodule
module t1(...); lane #(.LANES(1)) u(clk, a, y); ...
```
- `check.py ... t1`: `0 differenze`, nessuna NOTE. I cinque Verilator con a = f: `y=f`, il giusto e' `1`. `other_simulator.py F1_ones.sv:t1`: `DIFF y at tick 2: Icarus 0, ours 2`.
- Lo standard: il parametro ha un tipo (4 bit), il valore dato e' 1, quindi vale 1 e non 15.
- Succede con `1`, `1'b1`, `4'd1`, `4'b0001`, un `localparam`, un `defparam`, per posizione, attraverso un altro modulo e in un'interfaccia. Con `3` va bene; con il default `~4'd0` o `{N{1'b1}}` va bene.
- Alla rovescia: `parameter logic [15:0] STRB = 1` e `.STRB('1)` (`r1.sv`, `F1b.sv` t1 e t2). Con a = ffff i cinque Verilator danno 1, il giusto e' ffff; Icarus e' con lo standard.
- E' codice comune: una maschera "tutto acceso" di default, di cui un'istanza tiene solo il primo bit.
- **Causa.** `'1` e' un numero di un bit. `V3Param.cpp`, `paramConstsEqualAtMaxWidth` (1430), lo confronta con 1, li trova uguali e butta il valore dato. Da noi `defaults` guarda i parametri con il tipo solo se il valore ha il segno ed e' meno di 0: conta sul fatto che gli altri numeri siano sempre giusti.
- **Perche' nessuna prova lo vedeva:** cercando `'1` in `standard_check.py`, `typed_check.py` e `gen_*.py`, non esce nessun caso dove e' dato a un parametro o e' il suo default.
- **Correzione provata** (`findings/possible_fix_F1_F2.diff`): avviso quando uno solo dei due e' `'1` e l'altro vale 1, o non si sa. I circuiti qui sopra prendono la NOTE. Esce in piu' su `F1b.sv` t7, dove il valore e' giusto perche' cambia anche un altro parametro. Non passata sui casi noti.

## F2. Tempo con un modulo che richiama se' stesso (ALTO)

`F2_max.sv`: il massimo di N numeri, con quattro istanze di se' stesso (`.N(N/4)`, `.N(N/2 - N/4)`, `.N((3*N)/4 - N/2)`, `.N(N - (3*N)/4)`) e tre `if (N == ...)` nel `generate`.
- `tm.py`: `verilator 0.1 translate 0.0 notes 217.6 of which standard.against 217.5`. Con lo `standard.py` di `b0cc45a8`: `notes 0.3`.
- `F2_tree.sv` (sommatore a quattro rami, piu' semplice): 13,0 s contro 0,3 s.
- **Causa.** L'ultima modifica fa seguire a `valued` anche i valori dati dalle istanze (`("given", ...)`). Il valore di N qui e' fatto di N, 7 volte; `valued` scende fino a 8 passi senza ricordare dove e' gia' stato: 7^8 = 5,7 milioni di giri per ogni confronto.
- `CONSEGNA.md`, punto 113, dice chiuso il tempo esponenziale delle costanti: la correzione ha messo la memoria in `value` e `worth`, non in `valued`. Nella famiglia nuova di `scale.py` nessun modulo richiama se' stesso.
- **Correzione provata** (stesso file): `valued` ricorda i parametri gia' visti. I due circuiti scendono a 0,2 s. Non passata sui casi noti.

## F3. Conto stretto dato a un parametro largo (MEDIO)

```systemverilog
module strb #(parameter logic [15:0] MASK = 16'h0003)(...);
module mid #(parameter FULL = 1)(...); strb #(.MASK(FULL ? '1 : 8'h0f)) u(clk, d, q); endmodule
```
- `check.py ... top`: `0 differenze`, nessuna NOTE. I cinque Verilator con d = ffff: `ff`; giusto `ffff` (il conto si fa largo come il parametro). Icarus: `DIFF y at tick 2: Icarus 6659, ours 59`.
- `ts`: `.MASK(S >> 1)` con `S` di 8 bit con il segno che vale -3: `7e`, giusto `7ffe`; anche Icarus dice cosi'.
- Lo stesso conto scritto in un `localparam` a 16 bit (`c0`) e' giusto: lo sbaglio c'e' solo dando il valore all'istanza.
- Altri senza avviso (`n1.sv`): `'1 >> 1`, `'1 ^ 1'b1`, `'1 / 8'd3`, `8'hf0 | '1`. `'1 - 1` ha l'avviso.
- **Causa.** `narrow` guarda solo i conti che hanno dentro un'operazione di `GROWS` (somma, prodotto...). Anche `'1` e il segno riempiono i bit a sinistra.
- **Correzione (non provata):** togliere quel filtro quando nel conto c'e' `'1`, o uno `>>` o una divisione di un numero con il segno, e lasciare decidere al confronto fra i due valori che c'e' gia'.
- MEDIO e non ALTO: `COND ? '1 : '0`, la forma di tutti i giorni, e' giusta; qui serve un altro ramo piu' stretto del parametro.

## F4. Avvisi falsi (BASSO)

- `td`: `typedef enum logic [6:0] {LOAD = 7'b00?0011, ...}` letto solo da un `casez`: esce "a value with digits z: they are 0". Il valore e' giusto in tutti i Verilator. Con un `localparam` l'avviso non esce piu' (`asked_of`): la stessa cosa manca per i nomi di un `enum`.
- `j1.sv` t17: `a inside {K}` con `K = 4'b1xx0` scalare: esce l'avviso sugli array, il valore e' giusto.

# Cosa ho verificato / cosa NON ho verificato

**Verificato**
- Circa 400 circuiti scritti a mano, la maggior parte con il valore giusto scritto accanto (in cinque il mio valore era sbagliato, rifatto a mano: aveva ragione il traduttore). Quelli dei rilievi F1 e F3 anche con cinque Verilator e, dove li legge, con Icarus.
- 75 circuiti a caso (`r_forms`, `r_const`, `r_empty`): 73 uguali, 1 fermato, 1 "two answers".
- Le regole nuove, provate anche in forme diverse da quelle dei rapporti: `unique if` (16 circuiti), uscite dei `task` statici (17), conversioni di vettori a piu' dimensioni (25), funzioni che leggono da sole con istanze e interfacce (13), nomi nei `generate`, numero negativo uguale al default (28). Dove il valore era diverso dallo standard l'avviso c'era sempre, tranne F1 e F3.
- `'1` in 28 altri posti (`case`, `inside`, porte, funzioni, `enum`, tabelle, package): giusto.
- Tempo: liste lunghe, `unique if` con 500 condizioni, 500 istanze con parametri loro, gerarchie a tre livelli, `task` con cicli da 256 giri. Lento solo F2.
- Documenti: le righe delle prove (3.009) e le 44 famiglie di `scale.py` sono vere.

**NON verificato**
- `r_whole`: la prova e' stata interrotta dal mio limite di tempo, nessun risultato.
- La correzione provata non e' passata sui casi noti (il compito chiede di non lanciarli), e in `valued` toglie il limite di 8 passi.
- Il giudice (`bench.py`, `check.py`), `cxx.py`, `early.py`, `moment.py`: usati, non riletti riga per riga. Non ho messo errori apposta.
- `{<<{n}} = a` con `a` piu' larga di `n`: Verilator tiene i bit dall'altra parte rispetto alla mia lettura dello standard. Il testo si puo' leggere in due modi, quindi non e' un rilievo (`m1.sv` t26).
- Icarus non legge alcuni file (`F1b.sv`, i bit girati): li' il valore giusto viene dallo standard, scritto a mano.
