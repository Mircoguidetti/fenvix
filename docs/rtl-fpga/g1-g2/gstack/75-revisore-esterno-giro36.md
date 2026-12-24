# Revisore esterno, giro 36 (HEAD a3d7fdda, confronto con 6f507447)

**Esito: PULITO secondo i voti del brief (0 CRITICO, 0 ALTO provati), ma con 5 MEDIO e 1 BASSO.**
Quattro MEDIO (M1-M4) sono nati in questo giro con `directives.py`: 6f507447 li faceva andare. M1 (macro con gli
argomenti su più righe) ferma una forma molto comune; M4 è l'unico valore sbagliato in silenzio nato in questo giro.

## Verificato (chip e guscio con lo stesso banco, righe uguali salvo dove detto)
- Banco tipo UVM: interface con clocking block, virtual interface, classi, mailbox, randomize senza vincoli, covergroup, assert/cover property, program.
- Clock: diviso con `<=`, con gate, 400 ps su un chip `1ns/1ns`, alto al tempo 0, `force`/`release` del clock.
- Più DUT: in catena, array di istanze, `generate`, collegati per posizione.
- `force`/`release` su ingressi e uscite: var (il guscio si ferma), `assign` e `generate if (REG_OUT) ... else assign` (righe uguali).
- Tempo 0: 12 forme di uscita; conteggio degli eventi, `$monitor`, `$strobe`, `wait`, `always_comb`; anche con `--public-flat-rw`, `--trace --threads 2`.
- Corse banco/chip al fronte (`@(posedge clk); d = ...`): 3 banchi, righe uguali.
- `bind`: con `.*`, nel modulo in cima, nei sotto-moduli in blocchi `generate`, su un filo implicito, su nomi di package (righe uguali o fermata con il nome).
- Header di vendor con CRLF, `ifdef VERILATOR`, macro su più righe con `\`, `+define+` uguale (passa) e diverso (si ferma); X-macro (lo stesso header incluso 4 volte).
- Opzioni: `--timescale-override`, `-O0 -fno-inline --no-assert`, `--trace --coverage --assert`, `--threads 4`.
- Oltre 30 forme di macro solo con il preprocessore (`pkt.py`); header con 600 `define: 73 s (macchina carica).

## NON verificato
- `fuzz_env.py` e `fuzz_scope.py`: non lanciati (ho preferito casi miei).
- Vincoli di `randomize` (manca `z3`), chip multi-clock, reset asincrono, struct nei registri: il convertitore si ferma prima.
- `--savable` e `--hierarchical`: non costruisce nemmeno il chip. Header con migliaia di `define: tempo non misurato.
- `bind` su una sola istanza nominata: la mia sintassi non passa nemmeno con il chip.

## Rilievi

### M1 - MEDIO - Una macro con gli argomenti su più di una riga ferma sempre genera.py (nuovo)
Chip `r5.sv`:
    `define PICK(s, a, b) ((s) ? (a) : (b))
    module r5(input clk, input d, input e, output reg q);
     always @(posedge clk) q <= `PICK(e, d, // when enabled
           q);
    endmodule
Comando: `bash go.sh r5 r5 r5.sv tb_r5.sv`
- chip: `1`
- HEAD: `genera.py: chip directives: chip and wrapper differ with nothing (form not proven)`
- 6f507447: guscio fatto, `1`
Stesso arresto senza commento (`pt_r1.sv`: `FF(q,<a capo>d,<a capo>clk)`), con `(` a capo (`pt_r2.sv`) e con un commento `/* */` su due righe (`pt_r4.sv`). `o1.sv` rifatto per intero nei due commit: stesso esito.
Causa: con un a capo negli argomenti `verilator -E` scrive `... = ` + a capo + `""" ... """;` (visto con `dbg.py`), e l'espressione di `directives.py:504` (`strings`) vuole `= """` sulla stessa riga; nessun testo trovato. Stessa forma a r. 812 (letta).

### M2 - MEDIO - Una macro che fa una stringa (`"x`") usata dal chip ferma sempre genera.py (nuovo)
Chip `r1c.sv`: `` `define STR(x) `"x`" `` e `localparam NAME = `STR(core0);`
- HEAD: `Verilator -E (direttive del chip) si è fermato: ... probe.sv:11:107: EOF in unterminated """ string`
- 6f507447: exit 0, guscio fatto (qui ho provato solo la generazione, non la corsa).
Stesso arresto in un package, in un parametro d'istanza (`.N(`"q`")`), in `ASSERT_INIT` e in `XSTR(`CORE)` (`pt_a, h, i, j, k, l, n3, n4`).
Causa: `directives.py:45` (`STR`) mette l'uso dentro un altro `` `"...`" `` e Verilator 5.054 non accetta quelli annidati (`se.v`). `fuzz_env.py` ha `FZ_STR` solo nel banco.

### M3 - MEDIO - Un byte non UTF-8 nel commento di un `define fa cadere genera.py con un traceback (nuovo)
Chip `lat.v`, commento in Latin-1: `` `define T_US 50     // 50 µs at 1 MHz `` (byte 0xB5), comune negli header vecchi dei vendor.
Comando: `bash go.sh lat lat lat.v tb_lat.sv`
- chip: `tick 525 0`, `tick 1035 0`, `8 50`
- HEAD: exit 1, `UnicodeEncodeError: 'utf-8' codec can't encode character '\udcb5' in position 232` (non è un messaggio di genera.py)
- 6f507447: righe uguali al chip
Causa: i file si leggono con `surrogateescape`, ma `genera.py:1064` (`misura` in `controlla_stato`) scrive senza; la stessa scrittura è a r. 1912 (letta, non raggiunta).

### M4 - MEDIO (il più vicino ad ALTO) - In un package del chip una macro con `__LINE__`/`__FILE__` vale altro nel guscio, in silenzio (nuovo)
Chip `lm.sv`:
    `define UID (100 + `__LINE__)
    `define NOTE(s) $display("%s:%0d: %s", `__FILE__, `__LINE__, s)
    package lm_pkg; ... localparam int ERR_BASE = `UID; ... function ... `NOTE(s); ...
    module lm(...); always_ff @(posedge clk) q <= d + 8'(lm_pkg::ERR_BASE);
Comando: `bash go.sh lm lm lm.sv tb_lm.sv`
- chip: `lm.sv:6: after one edge` / `base 105 q 106` / `PASS`
- guscio HEAD: `.../guscio_lm.sv:13: after one edge` / `base 112 q 106` / `FAIL`
- guscio 6f507447: `/tmp/rev36/ext/lm.sv:6: ...` / `base 105 q 106` / `PASS`
Causa: `directives.py:597` copia l'uso della macro com'è (`x.raw`) senza rimettere la riga del chip; solo `__LINE__` scritto direttamente è sostituito (pezzo `position`). Il controllo (r. 660) confronta il testo sempre alla riga 1, quindi non vede la differenza, e `prove` non confronta il testo dei package.
MEDIO e non ALTO perché serve una macro di posizione dentro un package del chip che il banco legge: forma rara.

### M5 - MEDIO (opzione insolita) - Con `+verilator+rand+reset+2` i registri senza reset valgono 0 nel guscio (vecchio, non scritto nei limiti)
`VLX="--x-initial unique" bash go.sh rr rr rr.v tb_rr.sv`, poi `Vtb +verilator+rand+reset+2 +verilator+seed+5`
- chip: `201 202 1 2`; guscio: `1 2 1 2`, senza messaggi; 6f507447 uguale.
Differisce solo prima del reset (per lo standard è X). In RISULTATI.md c'è `--x-assign`, non questo: basta scriverlo nei limiti.

### B1 - BASSO - Un banco C++ che non fa avanzare il tempo ferma il guscio al secondo fronte (vecchio)
`main.cpp` (`t.clk = 1; t.eval(); t.clk = 0; t.eval();` senza `timeInc`) su `cns.v`, `verilator --cc --exe`:
- chip: `1 1`, `4 2`, `7 3`, `10 4`
- guscio: `1 1`, poi `guscio cns: two rising edges of clk in the same time step: ...`; con `timeInc(1)` righe uguali.
Causa: `genera.py:1773` confronta `$realtime`. La fermata ha un messaggio ma il motivo scritto qui non è vero (sono due `eval()`). BASSO perché il contratto parla di banchi con `tb` in cima. Il controllo c'è anche in 6f507447 (letto, non rifatto).

Nota: un `__FILE__` scritto direttamente in un package stampa il percorso assoluto (chip `ln.sv:4`, guscio `/tmp/rev36/ext/ln.sv:4`); 6f507447 uguale.

## Arresti con un messaggio chiaro, non contati come rilievi
Valore iniziale o di serie su una porta ANSI, `tri0`/`tri1`, `q <= #1 d`, `$readmemh`, `parameter string`, `parameter real`, struct nei registri, `localparam type` che usa un `localparam` dell'elenco.

## Esito (scritto dopo, da chi corregge)

M1-M4 e B1 corretti, M5 scritto nei limiti del giro 36: `74-review-giro36.md`.
