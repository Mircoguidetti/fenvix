# G1, giro 41: revisione gstack (`review`, full, `--all-specialists`) delle correzioni del giro 40

gstack 1.111.7.0 (commit `c2a5f2a`), un'istanza di Claude con tutte le liste degli specialisti. Codex non c'è: il revisore esterno è un'altra istanza (`85-revisore-esterno-giro41.md`). Esito: **PULITO**. Cosa si è
corretto: `lab/rtl-fpga/g1-g2/RISULTATI.md`, "Giro 41". Sotto, il rapporto intero, con le sue sezioni "Verified" e "NOT verified".

PR type: application. gstack review, specialist pass, round 41 (cf0acf4f against e85a589d).

RESULT: CLEAN. 0 CRITICO, 0 ALTO, 0 MEDIO, 3 BASSO (all false stops, never silent values).

## Verified (cases of my own, in /tmp/rev41/g/w)
"Full run" = chip and wrapper both run with run_case.sh and their lines compared. "genera.py only" = I saw it stop with its message or finish; no comparison.
- genera.py, calls into packages (genera.py only). It stops as it should on an index that can leave, or unique/priority, in: a package function (a6, two packages and three calls deep), a package function called from an interface (f5), from a function of the module through a second package (g4), a static function of a class in a package (a3), of a parameterized class (j1), of a derived class through a typedef (j3), of a class in the module (j2), `synopsys full_case` in a package function (b8).
- No false stop on: safe unique case in packages (c3), uncalled functions in a package or an interface (c5), functions called only in constants (c6), priority if/else (f4; same function in a module, i4, also passes).
- Full run, same 7 lines: package functions called inside an interface used twice in a chain (l2).
- Delays (genera.py only): 13 forms with a delay on a net, assign, gate, pullup or in a process, in modules and interfaces (m1, m3-m9, n1-n5), none passes. n4 stops with the new "iface ...: a delay on a net" message; the others stop in the converter or in Verilator (m7, m8, n3, n5 are refused by Verilator, so they prove nothing about the new check). m2 (UDP) stops because of the primitive.
- uscite_bloccanti still reads only modules. I looked for a silent case (a1, a2, a9, a10, a12, b1-b5): every interface with its own `=` register, async reset, clocking block or writing task stops in the converter. No counter-example found.
- $exit: 31 system calls placed in an initial and an always, and 20 single items (system calls in initial/final, assert, cover, covergroup, let): only the unused `let` passes, and it is harmless.
- TIME: `sub # 10ns u()` is refused by circt-verilog.
- _counts / HARMLESS: 27 comment forms inside an `ifdef, preprocessor part, both commits. No comment that changes the chip was taken as harmless.
- endpackage comments: 12 layouts (d1-d6, q1-q6). d3 with timing_off after the package: full run, same lines.
- prova_casi.sh: package_index, interface_index, lint_restore_after_package: 3 of 3 as expected. Read the change for rows with `genera`: correct.
- RISULTATI.md: 137 cases is right (54+26+19+15+13+10); round 40 row and section agree (1 ALTO, 3 MEDIO).

## NOT verified
- fuzz_env.py and fuzz_scope.py: no seeds run. The other 7 cases of round40 and the other tables: not run here (GitHub Actions).
- -Wall builds of my cases; benches with --trace.
- Interfaces with modports: my two chips with modports and registers (f3, k5) stop in the converter, so no wrapper of that form was run.

## Findings
### 1. BASSO, new in this round: a `//` lint comment that contains `/* */` is counted as chip text
File: directives.py, `_counts` (HARMLESS has `[^*]*`, so a `*` in the comment makes it "count").
Verilator drops the inner comment: `-E` gives `/*verilator lint_off WIDTH*/`.
Chip p2.sv has, inside `ifdef DBG: `// verilator lint_off WIDTH /* checked by hand */`
Command: VLX=-DDBG run_case.sh p2 p2 p2.sv tb_p2.sv
chip:    10 q 3 / 20 q 10 / 30 q 17
wrapper: does not build, FNX_GUSCIO_FERMO_la_macro_DBG_e_definita_nel_banco_e_cambia_il_chip
e85a589d: wrapper builds and prints the chip's lines. So this is a regression, loud and rare.
Same cause, preprocessor part only (no build): `/*verilator fargs x*/` in an `ifdef, which -E removes, is OK in e85a589d and a stop now.
Fix: in `_counts`, drop `/*...*/` inside a `//` comment before the match; add `fargs` to HARMLESS.

### 2. BASSO, old: lint_restore inside the package, lint_save before it
File: directives.py, `piece` (the wrapper's own lint_save/lint_restore around the package). Round 40 fixed only the comments after `endpackage`.
Chip r2.sv: lint_save, lint_off WIDTH, `package r2_p; ...`, lint_restore, `endpackage`.
chip:    10 q 11 / 20 q 18 / 30 q 25
wrapper: none. genera.py exits 1; the message, seen on the same form in q4.sv: "guscio_q4.sv:68:1: /*verilator lint_restore*/ without matching save"
e85a589d: also exits 1.
Fix: inside the package, drop a lint_restore that has no lint_save in the same package.

### 3. BASSO, old: `public_flat_rw @(...)` in an `ifdef that the chip does not take
File: directives.py, `code`/`_counts` against `_chip_text`: the comment is called harmless, but the texts still differ. Probable reason, not checked: Verilator writes the `@(...)` outside the comment.
Chip r1.sv: `/*verilator public_flat_rw @(posedge clk)*/` in `ifdef DBG. The bench does not define DBG.
chip:    10 q 0 / 20 q 3 / 30 q 10
wrapper: none. genera.py: "chip and wrapper differ with DBG defined: the chip has another text and the wrapper does not stop (form not proven)"
e85a589d: same message on the same form (k3.sv).
Fix: let `_counts` return True for `public_flat_rw @`.

## Checklist
Gate Integrity: no gate relaxed; `genera` rows are now stricter (the chip must build and run). Shell injection, enum completeness, simplification: nothing to report. Testing: finding 1 has no case in cases/.
Not applicable: SQL, LLM trust boundary, frontend, migrations, API contract, auth, money.
