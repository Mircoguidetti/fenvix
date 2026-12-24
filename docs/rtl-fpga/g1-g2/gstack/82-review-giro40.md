# G1, giro 40: revisione gstack (`review`, full, `--all-specialists`) delle correzioni del giro 39

gstack 1.111.7.0 (commit `c2a5f2a`), un'istanza di Claude con tutte le liste degli specialisti, più una ricerca delle forme che il convertitore della fase 1 dimentica senza dirlo. Codex non c'è: il revisore esterno è
un'altra istanza (`83-revisore-esterno-giro40.md`). Esito: **NON PULITO** (1 ALTO). Cosa si è corretto: `lab/rtl-fpga/g1-g2/RISULTATI.md`, "Giro 40". Sotto, il rapporto intero, con le sue sezioni "Verified" e "NOT
verified".

# Round 40, gstack `review` specialist (all specialists). PR type: application
Pre-Landing Review: 7 issues (0 CRITICO, 1 ALTO, 2 MEDIO, 4 BASSO). **NOT CLEAN.**

## Verified
- Diff read in full: directives.py, genera.py, prova_casi.sh, github/. 182 small chips of mine run through genera.py; each one that passed was built with the bench (619 lines, special values 0, 1, 31, 32, 33, 77, 2^31, 2^32-1, ... on both inputs) as chip and as wrapper.
- Same lines: casex/casez/case with x or z digits, `==` and `<` with x digits, `case (1'b1)`, shifts by any amount, signed compare/multiply/negate, drive strengths on one driver, nmos, initial values with x, register never written, `if` on an x register, default 'bx, early return.
- genera.py stops: / and % and **, inside and ==? with wildcards, casts and $clog2 with sign, two drivers, wand/wor/tri0/tri1/supply/trireg, pullup, bufif, tran, alias, UDPs, gate delays, #0, intra-assignment delays, repeat/@ in an assignment, wait, event, two waits in one always, iff, force/release/assign/deassign, latches, negedge, gated clock, @(clk), @(edge clk), posedge+negedge, fork, $random/$urandom/$time/$stime/$test$plusargs/$value$plusargs/$readmemh/$timeformat/$fopen, $display/$write/$monitor/$strobe/$error/$info/$fatal/$finish/$stop, final, immediate/deferred/concurrent assertions and cover, covergroup, $past/$rose, indexes that can leave a vector or a memory (in a module), real, package variables, interface registers.
- Net delays in a module: list, generate block, separate assign, #0, delay only on the net: all stop with the new message.
- fuzz_env.py seeds 11900-11903, 12 cases: 1 same, 5 stop, 6 discard, 0 wrong.
- Many of these stops are side effects of what CIRCT leaves unconverted (llhd.prb, llhd.process), not a check written for that form.
## NOT verified
- fuzz_scope.py, prova_casi.sh as a whole, more seeds; programs, checkers, bind; --senza-confronto; the timing of GitHub Actions. $test$plusargs only stopped for a sign-extension reason in the forms I tried.

## Findings

### 1. ALTO: the checks on the Verilator tree look only at modules, so an `interface` or a `package` escapes them. The net delay of round 39 is still forgotten in an interface
Cause: genera.py:173 collects only `MODULE` nodes in `moduli`; genera.py:209 (new delay check, this round) and genera.py:746 (`controlla_albero`: index that can leave, unique/priority/full_case) loop on it. One cause, three effects. Not a written limit. 9b24bfa4 gives the same wrapper lines (run for a, b, c): the round 39 correction left (a) open, (b) and (c) are old.
Files in /tmp/rev40/g/f; run with `bash lk.sh NAME NAME NAME.sv tb_NAME.sv` (it calls run_case.sh).

(a) `ifd`: `interface bus_if(input [7:0] a); wire [7:0] #7 w; assign w = a; endinterface`, chip `bus_if b(d); always @(posedge clk) q <= b.w;`, period 10, d changes at negedge.
  chip:    10 q 0 | 20 q 3 | 30 q 10 | 40 q 17 | 50 q 24
  wrapper: 10 q 3 | 20 q 10 | 30 q 17 | 40 q 24 | 50 q 31   (exit 0, no message)
  Control: the same with `module bus_if` stops ("module bus_if: a delay on a net or on an assign (w)").
  Other interface forms stop by luck in the converter (`assign #7`, `wire #7 w = a`).
(b) `pks`: package function `nib = v[i*4 +: 4]`, v 16 bits, i 3 bits, called behind `if (addr == 16'hBEEF)`.
  chip:    i 4 q 1 | i 5 q 2 | i 6 q 3 | i 7 q 4
  wrapper: i 4 q 0 | i 5 q 0 | i 6 q 0 | i 7 q 0
  Control: the same kind of function inside the module stops (a/i_po3.sv). In an interface, as a net or a function: also silent (a/i_is2.sv, a/i_is3.sv: chip 0000000a, wrapper 00000000).
(c) `pkf`: package function with `unique case (op)`, 3 values of 2 bits, behind `if (addr == 32'h4000_0004)`.
  chip:    op 0 q 13, op 1 q 5, op 2 q 13, then "Assertion failed in cmd_pkg.alu: unique case, but none matched for '2'h3'", exit 1
  wrapper: op 0 q 13, op 1 q 5, op 2 q 13, op 3 q 0, op 0 q 13, op 1 q 5, exit 0
  Control `pkm` (function in the module): genera.py stops. Also silent: `unique if` and `// synopsys full_case` in a package (a/i_pi.sv, a/i_pc.sv), `unique case` in an interface (a/i_iu3.sv).
  The random comparison finds these only when random inputs reach them (without the address test, `pkf` and i_po.sv stop there).
Fix: collect MODULE, IFACE and PACKAGE for the checks of delays, controlla_albero and uscite_bloccanti (`cima` stays by name among the modules), with cases for each.

### 2. MEDIO: `$exit` in the chip is dropped in silence
`ex`: `always @(posedge clk) begin q <= d; if (d == 8'd17) $exit; end`
  chip: 10 q 3 | 20 q 10, then the simulation ends. wrapper: 10 q 3 | 20 q 10 | 30 q 17 | 40 q 24 | 50 q 31 | 60 q 38.
$finish and $stop stop genera.py; $exit does not, and is not in the converter's report. Rare form outside a `program`. 9b24bfa4: same wrapper lines (run).
Fix: stop on the statement in Verilator's tree or in the source tree.

### 3. MEDIO: `lint_save` ... `lint_restore` around a package still stops genera.py (false stop on a common form)
d/pp.sv: `// verilator lint_save`, `// verilator lint_off DECLFILENAME`, package, `// verilator lint_restore`, module.
  chip: 9 9 9. genera.py: "Verilator --cc (sonde del tempo, banco dopo) si è fermato: guscio_pp.sv:66:1: /*verilator lint_restore*/ without matching save".
The chip's `lint_restore`, copied after `endpackage`, closes the wrapper's new `lint_save` (directives.py:688 and 725), and the wrapper's own `lint_restore` has nothing left. 9b24bfa4 stopped too, for the chip's restore alone. The new lint_off() reads save/restore before the package but not the one copied with it.
Fix: in the copied piece drop the chip's lint_ comments after `endpackage`, or repeat the open saves.

### 4. BASSO: new false stops of the time check (all passed at 9b24bfa4)
- t2.sv: a module with its own `timeunit 1ns; timeprecision 1ps; localparam int T = 10ns;`: the value does not depend on the bench. Now stops; at 9b24bfa4 the wrapper gave the chip's lines (13 20 27 34 41).
- t1.sv: `timescale in the chip, `localparam time T = 10ns` in a package that only the bench uses. Now stops; at 9b24bfa4 same lines (4 11 18 25 32).
- d/k3.sv: `# 10ns` (space after #) in a package task; d/h2.sv: escaped name `\a+3s ` (TIME's look-behind has no `\`, and accepts an operator inside the name); d/k4.sv: `/*verilator tag 5s*/`. Preprocessor part only.
### 5. BASSO: `/* verilator public_flat_rw @(posedge clk) */` or `public_flat_rw_on` in an `ifdef` stops ("chip and wrapper differ with FOO defined"): Verilator -E leaves `/**/` in the text and HARMLESS does not remove it. Old too for d/h4.sv and d/h5.sv.
### 6. BASSO: prova_casi.sh, header: "the chip must always run and print something" is not true for the new `genera TEXT` rows: one() returns before it builds the chip, so a bench that does not build passes. Build and run the chip first.
### 7. BASSO: no case in cases/ or chip/ has an `interface` (`grep -rl endinterface cases chip`: nothing), so the class of finding 1 had no test.
