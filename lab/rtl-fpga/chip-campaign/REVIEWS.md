# Reviews of step C0

Each round is the full gstack `review` (all specialists) plus an external reviewer: another Claude that gets only the files and the question.
gstack `review` has no external reviewer of its own and Codex is not installed, so the second one is started apart, as `CLAUDE.md` asks.

## Round 1 (24/12/2026): 0 critical, 3 high, 7 medium, 4 low, two of them found by both

| Who | Grade | Finding | What was done |
|---|---|---|---|
| external | high | Snitch, seed 2: only 48.8% of the true registers move; the count had wires and temporary values in it | `registers.py` counts bit by bit; new inputs for Snitch; every chip ran again |
| gstack | high | "ready" was decided on a rounded percentage | exact numbers, each seed |
| gstack | high | 41 OpenCores designs were measured on files of two other projects | left out by content (`foreign.tsv`), both lists measured again |
| gstack | medium | a file name with a new line could run commands in the Yosys script; the workflow kept its token | names checked, `persist-credentials: false` |
| gstack | medium | the later resets lasted 6 ticks, the rules say 4 | 4 |
| gstack | medium | memories are not in the half and nobody said it | own column, written in the rules |
| gstack | medium | the rules said that our translator had seen none of the chips; it had seen PicoRV32 | written in rules and results |
| gstack | medium | an AXI crossbar counted as a whole design, against the plan | not counted |
| external | medium | the 463,985 cell design of the draw counted as sure without looking at it | looked at, kept apart |
| external | medium | the rounding, as above | as above |
| external | low | temporary values counted in Gemmini | as the first line |
| external | low | wrong number in the note on Snitch | corrected |
| gstack | low | the same note: a register bit is not always a cell | corrected |
| gstack | low | the second and third clock had edges on the ticks where the inputs change | other phases |

The external reviewer built 12 chips with a test bench of its own and found the same percentages; it also confirmed the repeated runs of 23 chips and the size of 4.

## Round 2 (24/12/2026, new reviewers): both "pulito", 0 critical, 0 high, 5 medium, 5 low

The external reviewer rebuilt 25 chips in a folder of its own: 25 rows of 25 the same, digests included. It matched the register bits of 24 chips with the flip-flops of Yosys, and
eight sizes with a script of its own.

| Who | Grade | Finding | What was done |
|---|---|---|---|
| both | medium/low | registers written inside a task, or living in an interface, were missed in silence | tasks are followed; a listed register that the chip does not have makes it not ready. None in the present chips |
| both | medium | the recipe did not make the images of the JPEG chip, nor download the large designs | both in the recipe; `large.py fetch`; a missing folder no longer spoils a good row |
| external | medium | Ternip: 5,336 of 20,200 bits are wires in some copies of a module | written in the rules with the true row; the chip is an extra, and the 25 change by 273 bits that never move |
| external | medium | not all the 31 large names are measured and the results did not say it plainly | written at the top of the results |
| external | medium | the plan asks for a program that compares: there was none | `campaign.py trace` and `compare` |
| external | low | the 40th design of the draw was missing among the skipped | added |
| external | low | "valid instructions" is not always true | written |
| external | low | four medium chips are medium only with their memories | written in rules and results |
| gstack | low | a design with refused file names was called "no Verilog" | "not measured", with the reason |
| gstack | low | the row of Caliptra mixed two reasons | the work folder is emptied first |

## Round 3 (24/12/2026, new reviewer, only on the corrections of round 2): 0 critical, 1 high, 2 medium, 2 low

| Grade | Finding | What was done |
|---|---|---|
| high | in the new trace a register after a memory got the number of another signal: `compare` could say "equal" on different runs, or name the wrong signal | memories last; the harness stops if a signal has not its own number |
| medium | registers that cannot be read were missing from the trace in silence | written in the trace; the answer becomes "equal only in part" |
| medium | a failed download still spoiled a good row and its commit | the commits are in `large.py`; a folder that is not at its commit is refused (not enough with submodules: round 4) |
| low | a trace cut by a full disk looked good | end mark, and an error when the writing fails |
| low | at most ten missing names, and the same exit code as "equal" | all the names, exit code 3 |

Method changed after this round, because the comparison is the piece that must not lie: `test_compare.py` puts one mistake at a time in registers, outputs and memories of every chip.

## Round 4 (24/12/2026, new reviewer, only on the corrections of round 3): 0 critical, 1 high, 5 medium, 1 low

| Grade | Finding | What was done |
|---|---|---|
| high | on chips sampled every few ticks, an output wrong between two samples was not seen: "equal" | inputs and outputs are in the trace at every tick |
| medium | there, such a mistake could also end as "different inputs" | same |
| medium | Snitch: bits that are not registers were written as 0 without saying it | the trace says which bits it compares, for each signal |
| medium | lines that came late in the file (a signal, something not read) were ignored | the file is refused |
| medium | some cut files made the program crash with the code of "different" | every reading error is "not comparable" |
| medium | with submodules, a failed download could still replace a good row | a failure never replaces a measure |
| low | the number of mistakes tried was not the one of the committed test | from the test itself |

`test_compare.py` now also has 41 traces written by hand, both ways round, and random cuts.

## Round 5 (24/12/2026, new reviewer): "pulito", 0 critical, 0 high, 1 medium, 1 low

It tried 4,000 pairs of random traces against a comparison of its own, and flipped 82 real bits inside running chips: always the right tick and signal. It ran one whole seed of the 64-core Rocket: same row.

| Grade | Finding | What was done |
|---|---|---|
| medium | a trace that goes on after its last tick, even cut, was accepted | refused; six more cases in `test_compare.py` |
| low | `trace ... LAST` stopped one tick before | it stops at LAST |

## Round 6 (24/12/2026, new reviewer, on the final results): "pulito", 0 critical, 0 high, 1 medium, 2 low

| Grade | Finding | What was done |
|---|---|---|
| medium | by the second measure the third whole design of the draw is CVE2, not PicoRV32 | written in rules and results; PicoRV32 stays, with the reason |
| low | not all the 31 unread designs miss generated files | corrected |
| low | no source for the size of one Rocket core | the commit is cited |

## Round 7 (25/12/2026, large chips: gstack `review` with all specialists, and a new external reviewer): both "pulito", 0 critical, 0 high, 4 medium, 8 low (some found by both)

| Grade | Finding | What was done |
|---|---|---|
| medium, low | "each register bit is a cell" is false: Yosys joins or drops some | Rocket and Snitch are large by the measured ratio, never under 2.78 logic cells per register bit in 28 chips |
| medium | the memory change does move bits from logic to memory, so the class can change | written in README and `large.py`; it is the rule of `cells.py` |
| medium | "few lines" changed in Caliptra: about 850 resets became synchronous | written |
| medium | RedMulE has no such memory: the change did nothing there | removed; what stops it is written |
| low | numbers of moved bits given as minimums from a rounded percentage | rounded |
| low | Snitch is not read, not "not finished"; the changes in Ara and the pads of PULPissimo were not declared; the start-up loop does not match MemPool; the wake-up loop differs over 32 bits | written |
| low | the five measures were not running yet | they start with the push of this commit |

## Round 8 (25/12/2026, new reviewer, on the corrections of round 7): "pulito", 0 critical, 0 high, 1 medium, 2 low

| Grade | Finding | What was done |
|---|---|---|
| medium | the lines changed in Ara are about 120, not few | written |
| low | the number of rounds was old; the input stage of PULPissimo in its version without clock gates was not declared | written |

## Round 9 (25/12/2026, results of the GitHub run 51701980950; gstack review in full mode with all specialists, and a new reviewer from outside): both "pulito", 0 critical, 0 high, 1 medium, 1 low, the same two

| Grade | Finding | What was done |
|---|---|---|
| medium | README: "a misread number cannot give a false medium" is false. Two counterexamples (400 memories of 32,768 bits: 67,682 cells instead of more than ten million) | the sentence is out; the rows are checked in another way: in the 113 rows with a complete run the cells are never less than logic plus memory bits, and in the false mediums they are (an indication, not a proof: the JPEG chip of the 25 is counted well and has fewer; found by the next reader) |
| low | the number of rounds was not the same in the documents | corrected |

## Round 10 (25/12/2026, Ara and MemPool from the GitHub run 51754433742): read together with the roadmap (`docs/rtl-fpga/tabella-di-marcia/gstack/26`)

gstack review and a new reviewer from outside: the two rows are the same as in the logs, the totals (13 measured, 15 sure, 21 in all, 11 missing) add up. Nothing found on this folder.

## Round 11 (25/12/2026, the third draw before it ran: gstack `review` in full mode by a new reviewer from outside): "pulito", 0 critical, 0 high, 1 medium, 0 low

| Grade | Finding | What was done |
|---|---|---|
| medium | a design that we already knew was drawn again, because its owner changed name (openhwfoundation, before openhwgroup) | the two names are the same for the draw; drawn again before the run |

## Round 12 (25/12/2026, the 23 names picked by us before they ran: gstack `review` in full mode, new reviewer): "pulito", 0 critical, 0 high, 1 medium, 0 low

| Grade | Finding | What was done |
|---|---|---|
| medium | with 3,600 s for each top a design could pass the 350 minutes of the job and lose its row | 2,400 s; the longest took 40 minutes |

## Round 13 (25/12/2026, results of the runs 51804391148 and 51805464977 and the proposal in `PROVA-300-CHIP.md`): both "pulito", 0 critical, 0 high, 3 medium, 6 low

gstack `review` in full mode and `plan-ceo-review` (HOLD SCOPE; the reviewer read it up to section 4 of 11, so this one is not whole), and a new reviewer from outside.

| Grade | Finding | What was done |
|---|---|---|
| medium | two of the 20 medium designs (Sobel, kasirga) are medium only because a part was measured | out: 18, about 204 in the whole list |
| medium | "logic" also counts memories that a design writes as registers: at least two pass the 10,000 only thanks to them | out of that count: 10, about 113; the limit is written |
| medium | nothing was said for the case in which the exam finds less than 100 chips | order of the fallbacks written; Mirco decides last |
| low | about 45 large on GitHub include nine that we have already; Ventus is half memories; more processors than written; the limit on small processors was only for the first exam and not defined; the number of rounds; a large design without a verdict was skipped in silence | corrected |

## Round 14 (25/12/2026, new reviewer on the corrections of round 13; also sections 5 to 11 of `plan-ceo-review`): "pulito", 0 critical, 0 high, 1 medium, 2 low

| Grade | Finding | What was done |
|---|---|---|
| medium | the plan counts about 70 medium designs of OpenCores but measured only the rest of GitHub | the other 715 of OpenCores added: about 6 hours, about 700 designs to look at |
| low | four of the seven OpenCores designs with enough logic are AES | at most 5 with the same function in an exam |
| low | the number of rounds was one ahead | true with this round |
