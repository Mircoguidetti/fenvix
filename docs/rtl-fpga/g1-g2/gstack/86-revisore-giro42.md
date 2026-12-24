# Revisore esterno, giro 42 (74edd21c contro cf0acf4f, solo lab/rtl-fpga/g1-g2)

PR type: application.

## Verdetto: PULITO (0 CRITICO, 0 ALTO provati; 1 MEDIO, 1 BASSO)

Attenzione: il MEDIO è una **regressione di questo giro**. Dà valori diversi in silenzio su chip che in cf0acf4f davano le righe giuste, quindi va corretto e riletto.
Voto MEDIO e non ALTO: serve insieme un `timing_off` nel chip e un package del chip con un task che aspetta, chiamato dal banco. È la stessa classe e la stessa rarità del MEDIO del giro 41. Il grado è un mio giudizio, i valori sbagliati sono provati.

## Verificato (eseguito)
- Diff di `directives.py` letto tutto, e confrontato con i sorgenti di Verilator (`V3ParseImp.cpp`, `V3PreProc.cpp`, `verilog.l`).
- `timing_off()`: 5 chip miei, chip e guscio con lo stesso banco (a1, a2, a3, e1, e2). I primi 4 sono sbagliati (rilievo 1). e2 dà righe uguali: coppia off/on esplicita, `timing_on` subito dopo `endpackage : nome`, due package. a1, a2, a3, e1 rifatti anche con cf0acf4f.
- `_counts`: 30 forme di commento confrontate con quello che scrive `verilator -E`, nei due commit. I due casi che il giro voleva correggere (commento dentro un commento `lint_off`, `public_flat_rw @(...)` normale) sono corretti. Resta il rilievo 2.
- `fargs` fra i commenti innocui: giusto, `verilator -E` lo toglie e Verilator lo legge solo nei file di opzioni (`V3Options.cpp`, r. 2153 e seguenti).
- `prova_casi.sh`: 3 casi del giro 41 su 3 come attesi (`timing_off_before_package`, `comment_in_comment`, `public_with_event_other`). Conteggio 141 giusto (54+26+19+15+13+10+4).
- `fuzz_env.py` semi 13900:13902, 3 varianti: 2 same, 4 stop, 3 discard, nessun WRONG. `fuzz_scope.py` semi 13950:13951: nessun difetto (2 `other_order`, limite scritto).

## NON verificato
- `public_with_event_in_ifdef` e le altre tabelle dei casi: non eseguite qui.
- Prove intere (`rifai_g12.sh`, `prova_vecchio.sh`, `prova_pico.sh`) e GitHub Actions: non rifatte, come chiede il brief.
- Un banco che include il file del chip con `` `include `` e un `timing_off` lasciato aperto: non provato.
- c1, c3, c4 del rilievo 2: solo la parte del preprocessore, senza costruire.

## Rilievi

### 1. MEDIO, NUOVO in questo giro: `timing_off()` non segue lo stato vero di Verilator (valori diversi in silenzio)
File: `directives.py`, `timing_off` (r. 747-750), usata a r. 700 e r. 742.
La funzione prende l'ultimo `timing_off`/`timing_on` in tutto il testo del chip. In Verilator lo stato è un altro:
- **ricomincia a ogni file** (`V3ParseImp::parseFile`, r. 382: un `FileLine` nuovo per ogni file);
- **`lint_save`/`lint_restore` salvano e rimettono anche il tempo** (`lexVerilatorCmtLintRestore`, `warnStateFrom`; il tempo è il codice `I_TIMING` nello stesso insieme degli avvisi).

Quindi il guscio può spegnere i ritardi di un package che nel chip li ha accesi. `genera.py` esce con 0 e il guscio si costruisce senza messaggi.

Comando (da /tmp/rev42/ext/w): `R=$PWD/r42 bash /home/claude/rev42/lab/rtl-fpga/g1-g2/run_case.sh NOME NOME "FILE" tb_NOME.sv` (per cf0acf4f: `/home/claude/rev41` e `r41`).

**e1, due file: il primo ha `timing_off` e basta.** Il package non è toccato da nessun commento.

    // e1_reg.sv
    // verilator timing_off
    module e1_reg(input logic clk, input logic [7:0] d, output logic [7:0] q);
    always @(posedge clk) q <= d;
    endmodule
    // e1.sv
    package e1_pkg;
    localparam logic [7:0] V = 8;
    task automatic tick(ref logic c); @(negedge c); endtask
    endpackage
    module e1(input logic clk, input logic [7:0] d, output logic [7:0] q);
    e1_reg r(.clk, .d, .q);
    endmodule

Banco: `repeat(3) begin @(posedge clk); e1_pkg::tick(clk); $display("%0t q %0d", $time, q); d = d+7; end`

| chip | guscio 74edd21c | guscio cf0acf4f |
| --- | --- | --- |
| `10 q 3` | `5 q 0` | `10 q 3` |
| `20 q 10` | `15 q 10` | `20 q 10` |
| `30 q 17` | `25 q 17` | `30 q 17` |

**a2, due file:** `a2_cells.sv` comincia con `// verilator timing_off` e ha un package; `a2.sv` ha `a2_pkg` con `task automatic settle(); #3; endtask`.
**a1, un file:** `lint_save`, `lint_off WIDTH`, `timing_off`, un package, `lint_restore`, poi `a1_pkg` con lo stesso `settle`.
Righe uguali per a1 e a2:

| chip | guscio 74edd21c | guscio cf0acf4f |
| --- | --- | --- |
| `8 q 11` | `5 q 0` | `8 q 11` |
| `18 q 18` | `15 q 18` | `18 q 18` |
| `28 q 25` | `25 q 25` | `28 q 25` |
| `38 q 32` | `35 q 32` | `38 q 32` |

**a3, il verso opposto (lasciato aperto, non nuovo):** `timing_off`, `lint_save`, `timing_on`, un package, `lint_restore`, poi `a3_pkg`.
Chip `5 q 0, 15 q 18, 25 q 25, 35 q 32`; guscio `8 q 11, 18 q 18, 28 q 25, 38 q 32`, uguale in cf0acf4f.

**In cf0acf4f:** e1, a1 e a2 erano giusti (regressione); a3 era già sbagliato.
**Correzione:** seguire off/on/save/restore in una lista sola, come fa `lint_off()` r. 752-763, mettendo il tempo fra le cose salvate, e ricominciare all'inizio di ogni file dato sulla riga di comando (non di ogni `` `include ``). `lint_off()` ha la stessa mancanza sui file, ma lì cambia solo gli avvisi. Servono casi in `cases/`: e1, a1, a3.

### 2. BASSO, NUOVO in questo giro: `// verilator public_flat_rw /* testo */` in un `ifdef` ferma `genera.py`
File: `directives.py`, `_counts` (r. 356-358).
Il codice butta il testo del commento interno, ma per i commenti che non sono `lint_*` Verilator toglie solo i segni `/*` e `*/` e tiene il testo (`commentCleanup`, `V3PreProc.cpp` r. 437). `verilator -E` di `// verilator public_flat_rw /* @(posedge clk) */` scrive `/*verilator public_flat_rw*/ @(posedge clk) /**/`, e `_counts` risponde False.
Comando: `python -I /tmp/sk36.py /home/claude/rev42/lab/rtl-fpga/g1-g2 c1:c1.sv c3:c3.sv` (c1: quel commento in `` `ifdef DBG ``; c3: `/* written by the bench */` al suo posto).
74edd21c: "chip and wrapper differ with DBG defined: the chip has another text and the wrapper does not stop (form not proven)" per tutti e due.
cf0acf4f: OK per tutti e due.
Mai un valore sbagliato: è una fermata con messaggio, su una forma rara. La stessa cosa con `// verilator public_flat_rw // testo` (c4) si ferma in tutti e due i commit.
Correzione: togliere il commento interno solo per `lint_*`; per `public_flat_rw*` contare qualsiasi testo dopo il nome, non solo `@`.

## Lista gstack
Gate Integrity: nessun controllo allentato, tranne l'innocuo `fargs`. Enum e completezza: rilievo 1 (la funzione gemella `lint_off()` gestisce save/restore, quella nuova no). Test: il caso nuovo `timing_off_before_package` ha solo la coppia off/on in un file, per questo non vede il rilievo 1.
Non applicabile: SQL, LLM, frontend, shell injection, migrazioni, CI, async.
