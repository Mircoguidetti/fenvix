# First 25 chips: rules, written before running any of them (24/12/2026)

Plan: `docs/rtl-fpga/tabella-di-marcia/PROVA-300-CHIP.md`, step C0. Only Verilator and Yosys here; our translator is not run (step C1).

1. **List.** `chips.tsv`, saved before the first run. A chip leaves the list only if Verilator 5.054 does not build it, if it is not in the
   expected group by size, or if it is not a whole design. It is replaced by the next spare of the same group; the reason stays written in the results.
   A chip never leaves because of how our product behaves. A wrong top name in the list is corrected and written down.
2. **Size.** Yosys 0.60 (`yowasp-yosys==0.60.0.0.post1055`): `synth -top TOP; stat`, cells of the whole hierarchy. If Yosys does not read the
   SystemVerilog, sv2v first, and it is written. Small below 10,000 cells, medium up to 150,000, large above. The thresholds do not change any more.
3. **Parameters.** Defaults, unless the design does not build without a value; then the value is written.
4. **Reference.** Verilator 5.054, `--public-flat-rw`, everything starts from 0 (as `traduttore-radice/PIANO-v1-due-lettori.md` 5).
5. **Inputs** (same document, 5.3 A): clock period 2 ticks, second clock period 6 phase 1 (phase 0 with seed 2), third clock period 10 phase 3; seeds 1, 2, 3;
   at least 4,000 ticks (2,000 cycles). Reset: seeds 1 and 3 active for the first 12 ticks; seed 2 **off for the first 8**, then active for 12.
   After that, at each tick with probability 1/400 it is active again for 4 ticks. RISC-V instruction ports get valid random instructions.
   Everything else random.
6. **Moved enough.** At least half of the register bits, without the constants, change at least once. If not: better inputs, or replaced.
7. **Stable reference.** The same seed run twice gives the same digest of outputs and registers.
8. **Files of others** stay out of the repository: only name, address, commit and result.

## Changes made while doing the work (24/12/2026), all before our translator sees any chip

- **Rule 1, spares.** Four of the 18 medium chips are not medium when measured: DarkRISCV is small; SCR1 and ZipCPU pass 150,000 cells only because of
  memories inside; Ternip is large. Spare 1 (DDR3) is small too, so only SHA-512 could come in. The other three places go to the first whole designs of medium
  size in the random draw (`sample.tsv`, seed 20261224, drawn before any measure): SHA3 (21st), OpenSpike (58th), PicoRV32 (82nd). Skipped on the way because the medium
  top is only a piece or a mock: 35th, 49th, 62nd and 69th.
- **Rule 2, memories.** `synth` turns each writable memory bit into a flip-flop. A chip above 150,000 cells whose logic alone is below is called
  "large by memory" and counts neither as medium nor as large. When logic plus memory bits pass 300,000 the full run is skipped and the number has a ~ (`cells.py`).
  The build of Yosys is the native 0.60+8 of OSS CAD Suite 2025-12-05: on the 19 chips measured with both, 18 have the same cells
  as with the wasm 0.60 and one (AXI DMA) has one cell more (`results/readers.tsv`).
- **Rule 2, tops without outputs.** Rocket and Gemmini run a program and have one output that does not depend on it, so Yosys would remove everything.
  Their instances are marked `keep`.
- **Rule 4.** The large chips expose only their registers instead of every signal. On the one-core Rocket the digest is the same both ways (a47a75492e853173).
- **Rule 5, when inputs change.** Only on even ticks, while the main clock is low. Changing them together with the edge gave wrong handshakes in the first runs.
- **Rule 5, sequences.** Random numbers alone never start a chip behind a bus, so 15 chips have short sequences or a memory that answers (`chips.py`, `bus.h`).
  Some need the later resets further apart than 400 ticks, or none. The number is in `chips.py` for each chip.
- **Rule 5, seeds.** Rocket and Gemmini have only clock and reset: seeds 1 and 3 are the same run. Their second program is not written yet.
- **The Rocket.** The first one built had one core; the plan says 64. The list now runs the one with 64 cores. The program of the single core moved only 16%
  of the bits: the 64 cores share one bus, a cache asks all the others for each line, and the boot ROM is not cached. The program was rewritten four times, always
  looking only at how many bits move: it now runs from the main memory, uses few lines, and each core has its own data. It needs @TICKS@ ticks.
- "Large by memory" is a class that the plan does not have: decided by Claude, to be reviewed.
- **Rule 2, a third reader.** Some large designs are read by neither Yosys nor sv2v. For them, and for the random designs that nobody had read, the slang plugin
  of the same OSS CAD Suite is used. On three chips that all can read it gives 4,233 cells (the same), 23,144 (against 23,146) and 20,056 (Ibex, against 22,106):
  good enough to say small, medium or large, so the 25 keep the number of the first readers. The recipe of each design is in `large.py`, with every text that is changed.
