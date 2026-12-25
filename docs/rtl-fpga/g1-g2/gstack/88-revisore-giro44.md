# Revisore esterno, giro 44 (HEAD contro de423fe9, solo lab/rtl-fpga/g1-g2)

PR type: mixed (Python, casi di prova, documenti).

## Verdetto: PULITO (0 CRITICO, 0 ALTO provati; 2 MEDIO, 1 BASSO)

Attenzione: la fermata nuova **non chiude del tutto** la classe `timing_off`. Restano due forme con valori diversi in silenzio, e tutte e due sono **regressioni di questo giro** (de423fe9 dava le righe giuste).
Il voto MEDIO è un mio giudizio, come nei giri 41-43: servono insieme un `timing_off` del chip e un task del suo package chiamato dal banco. I valori sbagliati sono provati.

## Verificato (eseguito)
- Letto tutto il diff, `Skeleton.build`, `piece`, `lint_off`, e in Verilator tutti i punti che usano `timingOn()` (`V3Width.cpp`, `V3AssertPre.cpp`, `verilog.y`). Oltre a `#`, `@` e `wait`, `timing_off` cambia una cosa sola che conta in un package: `fork`.
- Chip e guscio con lo stesso banco: f1, f2, f3, q7, u1, v1 con HEAD; q2 con HEAD (solo il chip gira, `genera.py` si ferma); f1, f3, q2, q7 anche con de423fe9.
- La fermata scatta come deve (solo `genera.py`) con: `timing_off` dentro una macro (q3), nel modulo dopo il package (q4), scritto `//Verilator` (q5), fra commenti con una virgoletta spaiata (q1, q6).
- Uguali chip e guscio: `fork .. join` con un solo ramo (f2); `timing_off` dopo `timeunit`, che finisce anche nel guscio (u1): nel modulo del guscio che ho letto (f1) non ci sono ritardi, attese o fork; `timing_off -file "*v1.sv"` in un file `.vlt` del banco (v1).
- `prova_casi.sh`: `timing_off_in_header`, `timing_off_in_package_header`, `timing_off_no_waits`: 3 su 3 come attesi. Righe delle tabelle: 148, numero giusto.
- `fuzz_scope.py` semi 15950:15951: nessun difetto segnalato.
- Lista gstack: i 4 casi passati da `same` a `genera ...` sono prove allentate, ma il cambio di metodo è scritto e motivato in RISULTATI.md ("Giro 43"). Le altre categorie non danno rilievi.

## NON verificato
- Le altre righe `timing_*` delle tabelle (4), `fuzz_env.py` (non scrive mai `timing_off`), `rifai_g12.sh`, `prova_vecchio.sh`, `prova_pico.sh`, GitHub Actions.
- `lint_off()` con `-Wall`: solo letto, non provato.
- La correzione proposta: provata solo con `genera.py` su f1, f3, q7 (si ferma) e tn (passa), non su tutta la tabella.

## Rilievi

Comando (da /tmp/rev44/ext/w): `bash .../run_case.sh NOME NOME NOME.sv tb_NOME.sv` del worktree rev44 (o rev43, con `R=$PWD/r43`).

### 1. MEDIO, NUOVO in questo giro: un package con un `fork` e senza `#`, `@`, `wait` non ferma `genera.py` (f1, f3)
File: `directives.py` r. 582, `[#@]|\bwait\b`.

Causa: con `timing_off` Verilator trasforma `fork .. join*` in `begin .. end` (`V3Width.cpp`, `visit(AstFork*)`: `if (!nodep->fileline()->timingOn() ...) new AstBegin`). Nel chip il ramo di `join_none` gira subito, nel guscio dopo. La ricerca non conosce `fork`, e il guscio non copia più lo stato di `timing_off`.

    // f1.sv
    // verilator timing_off
    package f1_pkg; localparam logic [7:0] V = 8'd8;
    int seen = 0; int cnt = 0;
    task automatic log(output int r); fork cnt = cnt + 1; join_none r = cnt; endtask
    endpackage
    module f1(input logic clk, input logic [7:0] d, output logic [7:0] q);
      always @(posedge clk) q <= d + f1_pkg::V;
    endmodule
    // tb_f1.sv: repeat(3) begin @(negedge clk); f1_pkg::log(r); $display("%0t q %0d r %0d", $time, q, r); d = d+7; end

| caso | chip | guscio HEAD | guscio de423fe9 |
| --- | --- | --- | --- |
| f1 | `10 q 11 r 1`, `20 q 18 r 2`, `30 q 25 r 3` | **`10 q 11 r 0`, `20 q 18 r 1`, `30 q 25 r 2`** | come il chip |
| f3 (task e metodo di una classe) | `10 q 11 n 2 c 5`, `20 q 18 n 4 c 5`, `30 q 25 n 6 c 5` | **`10 q 11 n 0 c 0`, `20 q 18 n 2 c 5`, `30 q 25 n 4 c 5`** | come il chip |

`genera.py` esce 0, il guscio si costruisce e non stampa nessun messaggio.
**Correzione:** `[#@]|\b(?:wait|fork)\b`, e f1 fra i casi. Con questa `genera.py` si ferma su f1 e f3, e `tn` passa ancora.

### 2. MEDIO (alla lettera del brief; in pratica quasi mai), NUOVO in questo giro: un nome "escaped" con una virgoletta nasconde il ritardo (q7)
File: `directives.py` r. 579 e 582: `STRING` non salta i nomi `\nome`.

    package q7_pkg; localparam logic [7:0] V = 8; localparam int \w" = 1; task automatic settle(); #3; $display("s"); endtask endpackage

La virgoletta del nome apre una "stringa" che finisce a quella di `$display`, e il `#3` in mezzo sparisce. (Tolte le righe `s`:)
- chip: `5 q 0`, `15 q 18`, `25 q 25`, `35 q 32`
- guscio HEAD: **`8 q 11`, `18 q 18`, `28 q 25`, `38 q 32`**
- guscio de423fe9: come il chip.

**Correzione:** nelle due `re.sub` mettere `\\\S+|` davanti a `STRING`. Provata: `genera.py` si ferma su q7.

### 3. BASSO, NUOVO in questo giro: fermata falsa, con un messaggio sbagliato, se il package ha una classe con parametri (q2)
File: `directives.py` r. 582: ogni `#` conta come ritardo.

    // verilator timing_off
    package q2_pkg; localparam logic [7:0] V = 8'd8; class C #(int W=1); static function int w(); return W; endfunction endclass endpackage

- chip: `10 q 11 w 3`, `20 q 18 w 3`, `30 q 25 w 3`; guscio de423fe9: uguale.
- HEAD: `genera.py: chip directives: package q2_pkg has delays or waits and the chip has a `timing_off` comment`. Il package non ha né ritardi né attese.

È dalla parte sicura. Basta scriverlo fra i limiti: il `#` dei parametri conta come un ritardo. RISULTATI.md ("Giro 43") oggi dice "senza ritardi nel package va come prima", e qui non è vero.

## Altro
Il resto del cambio (`lint_off()` solo per gli avvisi) non dà rilievi. Le forme i1 e i4 del giro 43 ora si fermano; i2, i3 e i5 non le ho rifatte.
