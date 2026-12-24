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
