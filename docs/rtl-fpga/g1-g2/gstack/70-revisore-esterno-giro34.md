# Giro 34, revisore esterno: il guscio di genera.py mantiene il contratto?

## Cosa ha verificato / cosa NON ha verificato

**Verificato (MISURATO, Verilator 5.054, `run_case.sh` del worktree 0197ab0e; confronto con il codice di prima, e92900a8, estratto in `old/`):**
- primo valore delle uscite: 12 forme (dichiarazione, `initial`, `assign`, `always_comb`, `always @*`, istanza, costante, enum, con segno, `[0:3]`) lette al tempo 0 e con `always @(...)`;
- parametri: 73 combinazioni valore di serie / valore del banco (`c/par.sv`, `c/par2.sv`): nessun valore diverso in silenzio;
- copia dell'albero: `case` generate con lo stesso nome, albero ricorsivo, cicli in giù e triangolari, indici negativi, array di istanze, `else if` senza nome, con `bind` senza collegamenti e collegati (`c/gen1.sv`, `c/gen2.sv`): righe uguali o fermata;
- banchi (`c/tb_acc.sv`, 17 varianti): clock a 1 al tempo 0, clock diviso con `<=`, clocking block `#1step` e `#0`, `force`/`release` di ingressi e clock, asserzioni con `$past`, `$monitor`, `$strobe`, 2 istanze: righe uguali; la scrittura di un'uscita si ferma;
- 41 chip piccoli con costrutti strani (`b/`): 35 fermati da `genera.py`, 6 accettati e confrontati con il banco: 5 uguali, 1 diverso (B1);
- header e macro con file prima del chip e `-D`/`+define+`;
- `fuzz_scope.py`, semi 9100-9103: 4 chip `same`, 3 parametri `same`, 0 sbagliati.

**NON verificato:** `fuzz_env.py`, `prova_vecchio.sh`, `rifai_g12.sh`, PicoRV32 (non lanciati, come chiede il brief); altri simulatori; `--fnx`, `--senza`, `--accetta-rapporto`; parametri stringa nei sotto-moduli (`genera.py` si ferma nel confronto a caso); il codice C++ del guscio non riletto.

Per rifare: `cd /tmp/rev34/ext; ./run.sh NOME TOP CHIP BANCO` (chiama `run_case.sh`; `runold.sh` fa lo stesso con e92900a8). Le differenze sotto escludono la riga `guscio X: N Vcycle`.

## A1. ALTO: un'uscita costante (`assign version = 8'h21`) vale 0 al tempo 0 (regressione di questo giro)

`set_by_initial` cerca i blocchi `INITIAL` nell'albero `--json-only`. Verilator però scrive lì come `INITIAL` anche ogni `assign x = COSTANTE` (MISURATO sull'albero di `c/t5.v`: tre `assign`, tre nodi `INITIAL`, nessun `ASSIGNW`). Quindi ogni uscita costante diversa da 0 fatta con `assign` finisce in `late`: perde il valore nella dichiarazione e lo prende dall'`initial` del guscio. Nel chip il valore c'è da prima di ogni `initial`.

Chip `c/t5.v` (`assign ready = 1'b1; assign version = 8'h21; assign lanes = LANES;`), banco `c/tb_t5.sv`: un driver a classi che legge `v.lanes` in `new`, dall'`initial`.
Comando: `./run.sh t5 t5 c/t5.v c/tb_t5.sv` (con `multi.sh`, 4 varianti del banco su 4 diverse).

| | righe |
| --- | --- |
| chip | `driver: 4 lanes, version 21` / `driver: q 10` |
| guscio | `driver: 0 lanes, version 00` / `driver: q 0` |
| guscio di e92900a8 | uguale al chip |

Qui cambia tutta la prova, non solo una riga. Altri due banchi sullo stesso difetto, chip `c/t1.v`:
- `./run.sh t1d t1 c/t1.v c/tb_t1d.sv` (un modulo che controlla la versione in un `initial`): chip `id_check: version 21 ready 1` / `id_check: PASS`; guscio `id_check: version 00 ready 0` / `id_check: FAIL`. Con e92900a8: uguale.
- `./run.sh t1 t1 c/t1.v c/tb_t1.sv` (`always @(posedge ready)`, `always @(version)`): chip `q 3 edges 0 ready 1 version 21`; guscio in più `0 ready rises`, `0 version changed to 21`, poi `edges 1`. Con e92900a8: uguale.

`RISULTATI.md` dice ancora che un'uscita costante è "una `reg` con il valore nella dichiarazione": non è più vero.
Nota: lo standard non fissa l'ordine fra un `assign` e un `initial` al tempo 0, ma non è il caso del limite "ordine delle istanze legate": qui il chip dà sempre 21 in tutti i banchi provati, e il guscio di prima anche.

## A2. ALTO: una macro di un header del chip ridefinita da un file del banco cambia il chip e non il guscio, senza avvisi

Caso: per la simulazione si accorcia una costante. Il file `to/sim_defs.vh`, compilato prima, include l'header del chip e fa `` `undef TIMEOUT `` / `` `define TIMEOUT 8'd10 ``. Il chip salta l'header (guardia già definita) e usa 10; il guscio è fatto con 200.
Comando: `VLX=-Ito PRE=to/sim_defs.vh ./run.sh to wdog to/wdog.v to/tb.sv`

| | riga |
| --- | --- |
| chip | `PASS: expired, cnt 10` |
| guscio | `FAIL: not expired, cnt 20` |

Un secondo chip (`mac/rtl/ch.v`, file `mac/p5.sv`, `VLX=-Imac/rtl`): chip `q 54`, `STEP 11`; guscio `q 30`, `STEP 3`. Lo stesso con `mac/p4.sv` (36 contro 30) e `mac/p7.sv` (27 contro 30).

**Rapporto con i limiti scritti.** `RISULTATI.md` (r. 612-613) scrive il limite così: un valore diverso "dà un avviso `REDEFMACRO` di Verilator e non una fermata". L'avviso non c'è: `verilator --lint-only --timing --top-module tb -Ito to/sim_defs.vh r/gen-to/guscio_wdog.sv to/tb.sv` con gli avvisi di serie esce con 0 e zero avvisi, e con `-Wall` c'è solo `PROCASSINIT` sul banco. Il motivo: il guscio fa `` `define X `` / `` `undef X `` di ogni macro del chip dentro `lint_off REDEFMACRO`, quindi il valore del banco è già tolto quando il guscio ripete il suo. (Su un file con due `define diversi lo stesso Verilator l'avviso lo dà.) Quindi il valore diverso è in silenzio, e il limite scritto non copre il caso com'è. C'era già in e92900a8 (stesse righe). Se si decide che il limite scritto basta, resta almeno falsa la frase sull'avviso.

## M1. MEDIO: il primo valore dato da un `initial` si perde se fra registro e uscita c'è un `always_comb` o `always @*`

La correzione del giro 33 segue solo `assign` e le porte delle istanze. Con `always_comb begin q = q_r; ready = ready_r; end` il guscio tiene il valore nella dichiarazione e il banco non vede il cambio al tempo 0. Stesso sintomo del MEDIO del giro 33; c'era già in e92900a8.
Comando: `./run.sh t2 t2 c/t2.sv c/tb_t2.sv`
- chip: `0 ready rises`, `0 q changed to 4`, ..., `q 12 edges 2 ready 1`
- guscio: (mancano le prime due righe), ..., `q 12 edges 1 ready 1`

## M2. MEDIO: `always @* begin mode = 4'd6; en = 1'b1; end` (solo costanti)

Un `always @*` che non legge niente non parte mai: in Verilator le uscite restano 0 per sempre, nel guscio valgono 6 e 1 per tutta la corsa. Il resoconto di `genera.py` elenca i due nomi fra i "mai stretti (X in Verilator)", ma non si ferma e il guscio non dice niente. C'era già in e92900a8. MEDIO perché la forma è rara (Verilator la segnala con `ALWNEVER`).
Comando: `./run.sh t8 t8 c/t8.v c/tb_t8.sv`
- chip: `q 2 mode 0 en 0`
- guscio: `q 2 mode 6 en 1`

## B1. BASSO: registro con lo stesso valore nella dichiarazione e in un `initial` (regressione)

`logic [7:0] r = 8'd4; initial begin r = 8'd4; end assign q = r;`: nel chip nessun cambio al tempo 0, nel guscio 0 -> 4.
Comando: `./multi.sh declinitsame ch b/declinitsame.sv b/tb.sv 0`. Il guscio stampa in più `0 q -> 4`; con e92900a8 le righe sono uguali. Forma rara.

## B2. BASSO: fermata di troppo e senza il nome previsto, istanza legata con il nome di un `genvar` del chip

`for (genvar m = ...)` nel modulo `wr` e nel banco `bind wr mon #(2) m();`: con il chip va, con il guscio `Unsupported in C: Instance has the same name as generate block: 'm'` (né `FNX_GUSCIO` né `Found definition`).
Comando: `./multi.sh gen2 gen2 c/gen2.sv c/tb_gen2.sv 1`

## B3. BASSO: fermata di troppo, valore di serie fra parentesi o con il `+`

`parameter F = (5)` o `T = +5` con `#(.F(8'd5))`, `#(.F(32'd5))`: per Verilator è il valore di serie e il chip non cambia (`q 51109524` in tutti i casi), il guscio si ferma con `FNX_GUSCIO_FERMO_parameter_F_changed_by_the_bench`. `_wrapper_parameters` riconosce come numero solo il numero nudo.
Comando: `./multi.sh par2 par2 c/par2.sv c/tb_par2.sv 0 12 13 31 32`

## Verdetto

**NON PULITO**: CRITICO 0, ALTO 2, MEDIO 2, BASSO 3.
A1 e B1 sono regressioni di questo giro; A2, M1 e M2 c'erano già in e92900a8.
