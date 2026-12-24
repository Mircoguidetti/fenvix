# G1, giro 39: revisione gstack (`review`, full, `--all-specialists`) delle correzioni del giro 38

gstack 1.111.7.0 (commit `c2a5f2a`), un'istanza di Claude con tutte le liste degli specialisti (la modifica era di 68 righe). Codex non c'è: il revisore esterno è un'altra istanza
(`81-revisore-esterno-giro39.md`). Esito: **NON PULITO** (1 ALTO). Cosa si è corretto: `lab/rtl-fpga/g1-g2/RISULTATI.md`, "Giro 39". Sotto, il rapporto intero, con le sue sezioni
"Verified" e "NOT verified".

PR type: application. gstack review (full, all specialists), G1-G2 round 39, commit 9b24bfa4 vs 8737e260.

OUTCOME: NOT CLEAN. 0 CRITICO, 1 ALTO (old, not from this round), 2 MEDIO (both born in this round), 6 BASSO.

## Verified (run by me)
- Diff read whole (directives.py, fuzz_env.py, prova_lettore.py, cases/round38, RISULTATI.md); checklist.md and the specialist lists.
- 20+ chips/benches of my own in /tmp/rev39/g/w, chip and wrapper with run_case.sh; the important ones also with rev38.
- 14 wrong changes to a copy of directives.py, over the 90 chips of cases/round35-38 (generation only: `chip_directives`), and prova_casi.sh on 3 of them. Caught: `bits` off (bits_of_text_other: chip "q 12", wrapper "q 0"), no `line` before bits (file_macro), no '.' in _joins (real_from_macro), old `glued` (empty_macro_in_operator), _tokens in every context (lint_in_package_ifdef), strict package edges (comment_after_package).
- Fine: a 29 KB macro text with a string (bits wider than 65536) builds and gives the same lines; comments around a package, `a.`MACRO`, "S`DOT`FLD", numbers half from a macro.
- 114 fixed cases and 15 in round38: the counts in RISULTATI.md are right.
- fuzz_env.py seeds 9100:9105, 3 variants: same 4, stop 5, genera_stop 1, discard 8; no defect.
## NOT verified
- fuzz_scope.py, prova_lettore.py, prova_vecchio.sh, rifai_g12.sh, prova_pico.sh: not run. Generation-only results do not say if a bench of the tables would see a wrapper that is different.
- Verilator's --timescale-override and C++ benches on `public` names under an `ifdef.

## Findings from the corrections of this round

### 1. MEDIO - an `ifdef that changes the time scale now passes, and a time literal of the chip has the wrong value, silently
directives.py `_chip_text` (r. 347-350) drops `timescale before the comparison `same = _chip_text(chip) == base` (prove). order_of then only says that chip and wrapper leave the same directives, not that the chip's own values are the same. 8737e260 stopped in genera.py.
Files (w/): timescale.v = `ifndef TIMESCALE_V / `define / `timescale 1ns/1ps / `endif`; tg.v = `include "timescale.v"`, `localparam [15:0] STEP = 10ns; always @(posedge clk) q <= q + STEP;`; pre_tg.v (before the chip) = `include "timescale.v"`, `timescale 1ps/1ps`, a module.
Command: PRE=pre_tg.v run_case.sh tg tg tg.v tb_tg.sv
  chip:    q 10000, 20000, 30000, 40000
  wrapper: q 10, 20, 30, 40        (genera.py exit 0, bench exit 0, no message)
  8737e260: genera.py: "chip and wrapper differ with TIMESCALE_V defined: the chip has another text and the wrapper does not stop"
Same with `ifdef PICO `timescale 1ps/1ps `else `timescale 1ns/1ps `endif and +define+PICO (ts2.v: chip 10000.., wrapper 10..).
MEDIO and not ALTO because a time literal used as a number is rare in RTL; the guard and the bench are ordinary. This is the form that case timescale_guard_alone opened.
Fix: keep the time-scale directives in `_chip_text` when the chip text has a time literal (`\d\s*(s|ms|us|ns|ps|fs)\b`), $timeunit and the like: then the old stop comes back only for those chips.
Same hole, today closed only by the converter that refuses the chips (so not findings): `unconnected_drive in an `ifdef (ud.v: the CHIP gives 0,0,0,0 without and 3,6,9,12 with +define+PULL; prove says 13 same) and `// verilator timing_off` in an `ifdef (tm.v: prove says 13 same). Both stopped in prove at 8737e260. A `_chip_text` that names what it may drop (lint_*, default_nettype, celldefine...) is safer than one that drops all but `_case`.

### 2. MEDIO - a constant in round brackets is no longer compared as a value: wrong value, silently
directives.py `_constant` (r. 353-361) does not know `( )`; the old CONSTANT did. `bits` does not see it because \" and " are the same in the text.
s3b.v: `ifndef VER / `define VER ({"a","b"}) / `endif`, `wire [63:0] w = `VER; q <= d + w[23:16]`; pre3.v: `define VER ({"a\",\"b"})
Command: PRE=pre3.v run_case.sh s3 s3 s3b.v tb_s3.sv
  chip:    q 47, 54, 61
  wrapper: q 3, 10, 17
  8737e260: the wrapper does not build, FNX_GUSCIO_FERMO_macro_VER_not_the_one_of_the_chip
RISULTATI.md (Giro 37, limit 7) gives this as a limit only for texts "che non sono costanti", so it is not covered. Very odd bench, hence MEDIO at most. Fix: let `_constant` take `( X )` around ONE constant (not a list); or a word in limit 7.

### 3. BASSO - a chip with the word `timescale in a string stops genera.py
directives.py prove: `if '`timescale' in _chip_text(chip): return 'no chip'` also looks in strings (_chip_text keeps them), so every context is "no chip".
s2.v: `if (0) $display("no `timescale here");`  -> rev39: "chip and wrapper differ with nothing (form not proven)" (a message that says nothing true); 8737e260: OK, 8 same.
Fix: look for it after taking the strings out.

### 4. BASSO - PROOF_STOP is not shown by the job that runs it
github/run.sh r. 28: `grep ' WRONG\| GENERA_ERROR'` was not given the new class. The workflow has no artifacts ("the results are in the printed lines"), so a red `env` job shows the count and not the seed or the message. Fix: add `\| PROOF_STOP`.

### 5. BASSO - tests that do not see a wrong change (same result on all 90 chips of cases/round35-38)
- `'_case' in m.group(0)` removed from `_chip_text` (a full_case comment in an `ifdef would pass): no case has it in an `ifdef.
- the new "no chip" line for a `timescale that Verilator does not take, removed: nothing changes.
- the two new stops for `undefineall removed: no fixed case (only fuzz_env.py; prove stops anyway, the message is what is lost).
- `(_chip_text if i_context else _tokens)` made always `_chip_text`: nothing changes, so "all comments in the first context" has no test.
- "it does not begin and end with its own pieces" removed: nothing changes.

### 6. BASSO - two files left by mistake in the commit
lab/rtl-fpga/g1-g2/a.v (`x `FZ_B`) and b.v: no script, table or document names them. Delete.

### 7. BASSO - small words in the docs
RISULTATI.md, table of files: the row with cases/round38/ still says "(giri 35-37)"; same in the header of prova_casi.sh ("rounds 35 to 37"). Limit 7 says "l'unico caso conosciuto di valore sbagliato in silenzio": not true with findings 1, 2 and 8.

## Other findings (not from this round)

### 8. ALTO - the delay of a net declaration is dropped without a word: `wire [7:0] #7 w = r;`
No options, no macros, no file before. circt-verilog drops the delay (for d9.v it prints only `seq.firreg %d`), genera.py does not look for it. The other forms I tried (`q <= #7 d`, `#1 q <= d`, `assign #7`, `buf #7`) all stop, so this one is a hole in a stop that exists. Nothing in RISULTATI.md.
d8.v: `always @(posedge clk) r <= d; wire [7:0] #7 w = r; assign q = w;`
Command: run_case.sh d8 d8 d8.v tb_d8.sv (the bench reads q 3 after the edge and at the negedge)
  chip:    t+3 q 0 / neg q 3 / t+3 q 3 / neg q 10 / t+3 q 10 / neg q 17
  wrapper: t+3 q 3 / neg q 3 / t+3 q 10 / neg q 10 / t+3 q 17 / neg q 17
d9.v, the value at the clock edge is wrong too, not only its time: `wire [7:0] #1 d_i; assign d_i = d; always @(posedge clk) q <= d_i;` with 1ns/1ps, d changed 0.5 ns before the edge:
  chip:    6000 q 3, 16000 q 3,  26000 q 10, 36000 q 17
  wrapper: 6000 q 3, 16000 q 10, 26000 q 17, 36000 q 24
genera.py exits 0, and the comparison with random inputs says "8000 cicli uguali" (it does not see delays inside a cycle). `#(1,2)` and `#(1:2:3)` generate too (not run with a bench).
8737e260: the same for d8.v (run: same wrong wrapper lines). d9.v not run there.
Fix: genera.py stops on a net with a delay in its declaration, as for the other forms (from Verilator's tree, not from the text, so macros and headers are covered).

### 9. BASSO - in a package, a number with a macro after `e-` stops genera.py
s1.sv: `define NEXP 3`, `localparam real A = 1.0e-`NEXP;` in a package. The chip builds ("A 0.001000"); genera.py: "%Error: s1.sv:4:26: syntax error, unexpected IDENTIFIER" (it is the wrapper: the `line` goes between `1.0e-` and `3`, but the message names the chip file). `_joins('-', '3')` is False; the preprocessor's text is the same, so prove passes. Same at 8737e260.

## Specialists
testing: 5. testing-reliability: 4, 5. maintainability: 6, 7. reliability/cross-cutting: 1, 2, 3, 8, 9. performance: nothing (the old regular expression that did not end is gone; 90 chips generated in 18 s). security, api-contract, data-migration, state-machines, simplification: no findings.
Gate integrity: lettore_safe.txt now has a kind on each row (tighter, not looser); PROOF_STOP makes the random test stricter; no test removed.
Files: chips and benches /tmp/rev39/g/w, mutations /tmp/rev39/g/mut.py, results /tmp/rev39/g/m/*.json.
