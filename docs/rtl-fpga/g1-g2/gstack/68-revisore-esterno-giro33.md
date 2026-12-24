# G1, giro 33: revisore esterno (un'altra istanza di Claude, solo i file e la domanda)

Testo del revisore, com'è. Commit `e92900a8`. Correzioni e difese: `67-review-giro33.md` e `RISULTATI.md`, "Giro 33".

# Revisione esterna indipendente, giro 33 (G1-G2)

## Cosa ha verificato / cosa NON ha verificato

**Verificato** (chip e guscio con lo stesso banco, `run_case.sh`, Verilator 5.054, commit e92900a8):
- lettura di `genera.py` nelle parti cambiate: albero, `source_names`, `internals`, `_type_text`, `_mirror`, `_mirror_lines`, `_marked_names`, `_wrapper_parameters`, `testo_sv`;
- circa 35 chip miei con il loro banco (`/tmp/rev33/ext/c`, uscite in `/tmp/rev33/ext/r-NOME.out`): parametri, `generate` con e senza nome, moduli ricorsivi, array di istanze, enum e tipi nelle porte, segnale con il nome di un package, filo implicito con il nome di una cosa del package, ordine delle righe con più processi, `-Wall`;
- 4 semi nuovi di `fuzz_scope.py` (9000-9003): 4 chip `same`;
- le frasi della sezione "Giro 32" elencate in fondo.

**NON verificato:** `prova_vecchio.sh`, `rifai_g12.sh`, `prova_pico.sh`, `fuzz_env.py` (non lanciati, come dice il brief); le parti su macro, `timescale` e direttive (non cambiate, non rilette riga per riga); il placeholder di un'interfaccia (il mio chip con un'interfaccia lo ferma il convertitore); simulatori diversi da Verilator.

Come rifare un caso: `cd /tmp/rev33/ext/c && bash run.sh NOME` (chip `NOME.v` o `NOME.sv`, banco `tb_NOME.sv`).

## Rilievi

### 1. ALTO: un parametro senza tipo, negativo, dato dal banco con lo stesso numero ma un'altra larghezza, passa e i valori sono diversi

- File: `c/sgnt.v`, `c/tb_sgnt.sv`. Chip: `parameter STEP = -3`, `output reg [15:0] q`, `q <= q + d + STEP`. Banco: `localparam logic signed [7:0] STEP = -3;` e `sgnt #(.STEP(STEP)) dut(...)`, `d = 5`.
- Comando: `bash run.sh sgnt`
- Chip: `q 258`, `q 516`, `q 774`
- Guscio: `q 2`, `q 4`, `q 6` (si costruisce, esce con 0, nessun avviso del guscio)
- Al contrario (`c/sgnp.v`: `parameter OFF = -8'sd3`, `q <= d + (OFF >> 1)`, banco `#(.OFF(-3))`): chip `q fe`, guscio `q 7e`.
- Con `parameter signed OFFS = -8'sd2` (`c/pswp.v`, banco `#(.OFFS(-2))`, stampa anche `$bits(dut.OFFS)`): chip `q fe 32`, guscio `q fe 8`.

Causa: `_wrapper_parameters`, ramo senza tipo, controlla `type(K) == type(real) || K !== valore`. `!==` fra due valori con segno allarga il più corto con il segno, quindi `8'shfd` e `32'shfffffffd` sono uguali. Verilator invece li considera diversi e il parametro del chip prende larghezza e segno del valore del banco. Con i numeri positivi che ho provato (`4'd9` con `9`, `8'd5` con `5`, `c/wpar.v`) Verilator tiene il valore di serie, e le righe sono uguali. È lo stesso controllo del MEDIO `#(.K(2.0))` del giro 32, corretto solo per il reale. Voto ALTO perché qui chip e banco sono normali. Una strada: confrontare anche `$bits` quando il valore è negativo, o il tipo intero (ferma di più).

### 2. MEDIO: la copia dell'albero si butta via con un `if`/`else` senza nome dentro un ciclo; il `bind` dà un altro numero di righe

- File: `c/ripple2.v`, `c/tb_ripple2.sv`. Chip: `for (...) begin : g_bit  if (i == 0) r2_reg u_first(...); else r2_reg u_next(...);  end`. Banco: `bind r2_reg r2_mon u_mon();`, che stampa `%m`.
- Comando: `bash run.sh ripple2`
- Chip: `mon tb.dut.g_bit[3].genblk1.u_next.u_mon`, `mon tb.dut.g_bit[2].genblk1.u_next.u_mon`, `mon tb.dut.g_bit[1].genblk1.u_next.u_mon`, `mon tb.dut.g_bit[0].genblk1.u_first.u_mon`, poi `q 0`, `q 5`, `q 5`
- Guscio: `mon tb.dut.fnx_dup_0.u_mon`, poi `q 0`, `q 5`, `q 5`
- Lo stesso con moduli diversi e la stessa etichetta nei due rami (`if (FAST) begin : g_impl gs_fast u_i ... else begin : g_impl gs_slow u_i`, due versioni; `c/gsame.v`): chip 3 righe `mon`, guscio 2 (`fnx_dup_2`, `fnx_dup_0`). E con `if`/`else` senza nome e moduli diversi (`c/ripple.v`): chip 3 righe, guscio 1.

Causa: i due rami hanno lo stesso nome di blocco (`genblk1`, o l'etichetta uguale). `_mirror_lines` li unisce in un blocco solo e poi solleva `NotMirrored` ("instance u_next only in some versions of its module", "instance u_i of different modules"). Il resoconto dice "NOT COPIED", ma il banco non si ferma e non avvisa. La sezione "Giro 32" dice che il limite non c'è più. `fuzz_scope.py` non lo vede: i suoi rami hanno sempre nomi diversi (`ka`/`kb`, `big`/`low`).

### 3. MEDIO: anche con l'albero "copied", i segnaposto cambiano l'ordine delle istanze legate

- File: `c/lvl.v`, `c/tb_lvl.sv`. Chip: `lv_buf #(OUTREG = 1)` con un `lv_reg` in un `if (OUTREG)`; la cima ha `lv_chan u_ch` (che usa `lv_buf #(.OUTREG(0)) u_b`) e `lv_buf u_buf`. Banco: `bind` senza collegamenti in `lv_buf`, `lv_reg`, `lv_chan`.
- Comando: `bash run.sh lvl`
- Chip: `tb.dut.u_buf.g_reg.u_r.u_mon`, `tb.dut.u_buf.u_mon`, `tb.dut.u_ch.u_b.u_mon`, `tb.dut.u_ch.u_mon`
- Guscio: `tb.dut.u_ch.u_b.u_mon`, `tb.dut.u_ch.u_mon`, `tb.dut.u_buf.g_reg.u_r.u_mon`, `tb.dut.u_buf.u_mon` (ogni riga comincia con `mon`; le righe `q` sono uguali)
- Lo stesso con il valore di serie 0 o 2 (`lvo`, `lvp`), con chip ridotti (`lvm`, `lvn`) e con un albero di 44 righe `mon` (`tree3`).

Causa provata: tolte dal guscio le righe con le istanze `FNX_GUSCIO_FERMO_inner_name_...` (file `r/y1.sv`), l'ordine torna quello del chip. Il perché dentro Verilator non l'ho cercato. Senza parametri (`nop1`) e con `wid` l'ordine è uguale.

### 4. MEDIO: con `-Wall` il guscio non si costruisce quando un sotto-modulo ha porte in maiuscolo

- File: `c/wall.v`, `c/tb_wall.sv` (sotto-modulo con porte `CLK`, `D`, `Q`; cima con `clk`, `d`, `q`).
- Comando: `verilator --binary -Wall -Wno-DECLFILENAME --top-module tb ...`, stesse opzioni per chip e guscio.
- Chip: nessun avviso, `q 01`, `q 04`, `q 04`
- Guscio: `%Warning-SIMILARNAME: guscio_wall.sv:43:65: Declaration overlaps another with different case: 'CLK'` (e `'D'`, `'Q'`), `%Error: Exiting due to 3 warning(s)`

Causa: ogni parola scritta nel modulo ha un'istanza, anche il nome di porta in `.CLK(clk)`, e `SIMILARNAME` non è fra gli avvisi spenti in testa. Il messaggio non ha un nome `FNX_GUSCIO`. Succede anche con `chip/sub_versions.v` (`'g'`). Nel giro 32 un caso simile era BASSO; qui MEDIO perché le celle con porte maiuscole sono comuni.

### 5. BASSO: il testo rimanda a una sezione che non c'è

"Risultati sotto, 'Prova a caso dei nomi interni'" (r. 795-796): in `RISULTATI.md` quella sezione non c'è (`grep`: solo il rimando) e in `risultati/` non c'è un file con `scope` nel nome.

## Frasi della sezione "Giro 32"

- **False:** "con `-Wall` il guscio non ha avvisi suoi" (rilievo 4); "le istanze legate partono nell'ordine del chip" (rilievo 3); "Il limite 'due versioni con istanze diverse' non c'è più" (rilievo 2: resta con lo stesso nome di blocco); il rimando ai risultati (rilievo 5).
- **Vere, rifatte:** `packed_parameter.sv` righe uguali; `#(.K(2.0))` fermato con il nome; `sub_versions.v` 17 istanze nello stesso ordine; `type_parameter_struct.sv` ferma con un messaggio; `keyword_name.v` non è più fermato e dà le righe del chip; `shared_names.sv` con il segnale `count` si ferma ("Found definition of 'count' as a CELL"); 34 forme e 6 elenchi di parametri in `fuzz_scope.py`.
- **Non rifatte:** le altre forme di `shared_names.sv`, `escaped_import.sv`, il processo separato del confronto, le funzioni in un `generate`.

NON PULITO: 0 CRITICO, 1 ALTO, 3 MEDIO, 1 BASSO
