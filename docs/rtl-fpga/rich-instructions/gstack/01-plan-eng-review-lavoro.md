# gstack `plan-eng-review`: modello e compilatore (26/12/2026)

Target: `../PIANO-LAVORO.md`, version 18d3467d. Skill 1.111.7.0, whole. The decisions inside the skill were taken by Claude and are marked *decided by Claude, to be looked at again*; the go-ahead of the founder is the message of 26/12, 15:17.

## Scope challenge
**What already solves it.** Front end, split, schedule, registers, batches, checks: `multi-fpga/compile_multi.py`. Fusion: `rich.fused`. All readers and writers of instruction words go through `ISA.codifica/decodifica` and `LANE_ISA.codifica/decodifica` (`lane-compiler/emit_v5.py:64-107`, `verify_program.py:71-75`, `multi-fpga/fast_multi.py:166-169`, `corsia-v4/modello_v5.py:89,108`, `isa-v4/modello_v4.py:200`). `emit_v5._fields` already carries unknown fields (`fld`, `bit`) through.
**Minimum.** One module that owns the step (bits and meaning), the operand step in the two executors, a file format, the pipeline, the proofs.
**Complexity.** First draft: 5 programs, 1 contract, 1 bench = 7 files, about 3 new classes: the gate trips on the classes. D1 structure: *Smaller arrangement* (4 programs: the reference and the fast executor together, the step only in `rich_isa.py`). Same features. *Decided by Claude, to be looked at again.*
**Search.** No new infrastructure, no concurrency, no dependency: nothing to search. [Layer 1]
**Distribution.** None: programs of the repository, run by hand.

### Reality rows
Premises: "all words pass by two pairs of functions" receipt above, true; "306 cores fit" `SPAZIO.md` and `results/space.txt`, estimated by Yosys; "1,856 cycles" `results/lr10-rich-lane-3.txt`, measured; "nobody else has this" `git log --all --grep=rich`, only this branch. unverified=1 (real clock).
REALITY: premise-table pass unverified=1, the real clock, said in the plan docs/rtl-fpga/rich-instructions/PIANO-LAVORO.md:8
REALITY: already-done pass no commit of the base touches these programs lab/rtl-fpga/rich-instructions/rich.py:1
REALITY: surface-check pass the functions named exist lab/rtl-fpga/lane-compiler/emit_v5.py:64
REALITY: binding-decisions pass founder: circuit later, no file of the other account docs/rtl-fpga/rich-instructions/PIANO-LAVORO.md:5
REALITY: numbers pass 1,856 and 12 seeds re-read from the result files lab/rtl-fpga/rich-instructions/results/lr10-rich-lane-3.txt:1
REALITY: deferred-asks pass circuit, host loader, C++ model with the circuit docs/rtl-fpga/rich-instructions/PIANO-LAVORO.md:30
REALITY: pr-count n/a no pull requests in this repository docs/rtl-fpga/rich-instructions/PIANO-LAVORO.md:1

## 1. Architecture
Two shapes. (1) *One codec that contains today's*: `rich_isa.py` is put in the place of the codec inside the process; words of today keep their meaning, everything else is used from outside. (2) *Forked copies* of `emit_v5`, `verify_program`, `modello_v5`, `fast_multi`. Picked (1): one owner of the bits, today's fixes arrive by themselves; (2) copies about 900 lines of the other account, which are still moving. Red flags: hand-synced list (bits in `circuit.py` and in `rich_isa.py`), covered by proof 2.

```
chip.fnx -> front end -> fused (checked on random values) -> split -> schedule -> registers -> words (rich_isa) -> files .fnxr.bin
                                                                                                 |
                              contract checks (rich_model) <- decode (rich_isa) <----------------+-> names check -> refused | written
```
- **[CRITICAL] (confidence: 9/10) lab/rtl-fpga/core-v4/modello/carica4.py:25** — `XF=512`: the loader accepts queues of up to 512, but the cores fit only with a queue of 256 (`SPAZIO.md`). A program that needs more would compile and not run. Remedy: limit 256 in the new compiler, and lr10 compiled with it. **Accepted, in the plan.**

## 2. Code quality
- **[CRITICAL] (confidence: 9/10) lab/rtl-fpga/lane-compiler/verify_program.py:48** — `return self('LUT', table[fields['f']], *operands)`: the names check drops every other field of a LUT, so a wrong step on a LUT would be accepted. Remedy: the step is in the name; planted fault for it. **Accepted, in the plan.**
- **[INFORMATIONAL] (confidence: 9/10) lab/rtl-fpga/multi-fpga/compile_multi.py:** `errors, counts = verify_multi.check(out.doc, out.words, out.data, fr.parts, ...)`: the check starts from the program that is already fused; a mistake of the fusion is not seen there. Remedy: `fuse.same` at every compilation, stop if different; proofs 3 and 5 against the first chip. **Accepted, in the plan.**

## 3. Tests
```
[+] rich_isa.py      [GAP->proof 1] every instruction x every shape of step, out of range, bits outside the fields, words of today
[+] rich_model.py    [GAP->proof 2] step on in the core AND in the lane   [GAP->proof 3] whole chips   [GAP->proof 4] faults
[+] rich_compile.py  [GAP->proof 5] lr10, 1,856 cycles, 30 cycles against the chip   [GAP->proof 6] switch off = words of today
```
- **[CRITICAL] (confidence: 10/10) lab/rtl-fpga/rich-instructions/machine_test.py:4** — "A program of today has zeros where the bits of the step are": the two circuits of `write_machine`, whose words are the ones of the contract, have never run a step; `circuit_test.py` proves other forms, where the lane takes the step from a separate port. Remedy: proof 2 on those circuits, core and lane, through the 64 bit port. **Accepted, in the plan.**
Framework: programs with their own main, as in the rest of `lab/`.

## 4. Performance
Checking 3.1 million words in Python was already part of `compile_multi`; the lr10 compilation stays at 8-9 GB with 2 processes. No issues found.

## Decision
| Way | For | Against |
| --- | --- | --- |
| **A. build now** (picked) | free, can be undone, asked by the founder; lowers the clock needed for 5.5x from 227 to 204 MHz, and the clock is the biggest unknown; it finds out now whether the format holds | useless if the real clock drops by more than 10%; the block RAMs are at 90.0%, no room, as today |
| B. only the free part | no circuit | at least 1.5-2.6%, and it touches the files of the other account. Can be done after, does not exclude A |
| C. wait for the synthesis | the clock decides | 10 days lost; if the clock comes out between 204 and 227 MHz this work is what saves the 5.5x |

**Approved: A, with the three critical remedies in the plan.** The circuit stays out. What the 5.5x does not depend on: if the synthesis gives more than 236 MHz these instructions are not needed for the threshold, only for the margin.

NOT in scope: circuit, host loader, C++ model beside the circuit, first contents of memories if they need changes, better compiler with today's instructions.
Completion: findings 4 (3 critical, 1 informational), all accepted; unresolved decisions 0; unverified premises 1.
