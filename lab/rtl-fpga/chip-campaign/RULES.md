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

## Changes made while doing the work (24/12/2026), all before step C1, where our translator runs on the 25

- **One chip of the 25 is not new for our translator:** PicoRV32 already passed the new translator (`PROVA-300-CHIP.md`). It came in from the draw,
  as the first whole medium design in order. It stays in the list and its result in step C1 says nothing new.
- **Rule 1, spares.** Four of the 18 medium chips are not medium when measured: DarkRISCV is small; SCR1 and ZipCPU pass 150,000 cells only because of
  memories inside; Ternip is large. Spare 1 (DDR3) is small too, so only SHA-512 could come in. The other three places go to the first whole designs of medium
  size in the random draw (`sample.tsv`, seed 20261224, drawn before any measure): SHA3 (21st), OpenSpike (58th), PicoRV32 (82nd). Skipped on the way because the medium
  top is only a piece or a mock: 35th, 40th, 49th, 62nd and 69th.
  That was on the first measure. The second one found the whole processor of the 62nd (CVE2, grown from Ibex), so by the new measure it would come before PicoRV32.
  PicoRV32 stays: rule 1 does not let a chip leave for this, and Ibex is already in the list. CVE2 goes to the next list. Decided by Claude, to be reviewed.
- **Rule 2, memories.** `synth` turns each writable memory bit into a flip-flop. A chip above 150,000 cells whose logic alone is below is called
  "large by memory" and counts neither as medium nor as large. When logic plus memory bits pass 300,000 the full run is skipped and the number has a ~ (`cells.py`).
  The build of Yosys is the native 0.60+8 of OSS CAD Suite 2025-12-05: on the 19 chips measured with both, 18 have the same cells
  as with the wasm 0.60 and one (AXI DMA) has one cell more (`results/readers.tsv`).
- **Rule 2, tops without outputs.** Rocket and Gemmini run a program and have one output that does not depend on it, so Yosys would remove everything.
  Their instances are marked `keep`.
- **Rule 4.** The large chips expose only their registers instead of every signal. On the one-core Rocket the digest is the same both ways (a47a75492e853173).
- **Rule 5, clocks.** The second clock rises at phase 2 of 6 and the third at phase 2 of 10, not 1 and 3: with those the edges fell on the ticks where the inputs change.
- **Rule 5, when inputs change.** Only on even ticks, while the main clock is low. Changing them together with the edge gave wrong handshakes in the first runs.
- **Rule 5, sequences.** Random numbers alone never start a chip behind a bus, so 15 chips have short sequences or a memory that answers (`chips.py`, `bus.h`).
  Some need the later resets further apart than 400 ticks, or none. The number is in `chips.py` for each chip.
- **Rule 6, what a register is.** The first count took every variable written in a clocked block. A reviewer found that some are wires or temporary values: with the true
  registers one seed of Snitch was at 48.8%, below the threshold. `registers.py` now decides bit by bit, from the tree of Verilator, and all the chips ran again. Known limits:
  latches are not counted; so are not the variables that a task writes with `=`; a variable that is a register in one copy of a module and a wire in another copy with the same width counts as a register in both
  (checked copy by copy: 272 bits in Snitch and 1 in CV32E40P, none of them moved; 5,336 in Ternip, one of the extra chips, whose true row is 14,864 bits and 64.9/65.8/66.0%);
  a register of the list that the running chip does not have makes the chip not ready;
  the fields of an unpacked struct cannot be read, so they count as never moved (145 bits in Snitch, none elsewhere).
- **Rule 6, memories.** The rule speaks of register bits: arrays are memories and are outside the half. `results/run.tsv` gives beside it how many of their words are not zero at the end.
  Some are low (SERV 4-6%, mor1kx 7-9%, and among the extra chips ZipCPU 2-5% and SCR1 0%): our inputs do not prove those memories.
- **Rule 6, no rounding.** The half is checked on the exact numbers, for each of the three seeds. The table shows one decimal.
- **Rule 5, instructions.** One of the control registers that the random instructions write is read-only (0xc00): that instruction is refused by the chip and it goes on. So "valid" is not true for a few of them.
- **Rule 5, Snitch.** Its random program now gives the DMA whole jobs (plain copies, copies in two dimensions, matrices turned over) and waits for each one. Before, a job of random
  length blocked the DMA, and with it the memory of all the cores. In long runs the DMA core still stops waiting for a job; the other eight go on to the end.
- **Rule 5, seeds.** Rocket and Gemmini have only clock and reset: seeds 1 and 3 are the same run. Their second program is not written yet.
- **The Rocket.** The first one built had one core; the plan says 64. The list now runs the one with 64 cores. The program of the single core moved only 16%
  of the bits: the 64 cores share one bus, a cache asks all the others for each line, and the boot ROM is not cached. The program was rewritten four times, always
  looking only at how many bits move: it now runs from the main memory, uses few lines, and each core has its own data. It needs 1,200,000 ticks.
- "Large by memory" is a class that the plan does not have: decided by Claude, to be reviewed.
- **Rule 2, a third reader.** Some large designs are read by neither Yosys nor sv2v. For them, and for the random designs that nobody had read, the slang plugin
  of the same OSS CAD Suite is used. On three chips that all can read it gives 4,233 cells (the same), 23,144 (against 23,146) and 20,056 (Ibex, against 22,106):
  good enough to say small, medium or large, so the 25 keep the number of the first readers. The recipe of each design is in `large.py`, with every text that is changed.
- **Random draw, files that are not of the project.** In 55 of the 120 OpenCores branches there are the same 37 files of two other projects (`foreign.tsv`). The first measure counted them.
  They are now left out by their content, and both lists were measured again from the start with the same program: every top that nothing else uses is tried, not only the first one,
  submodules are fetched, and file names that could be read as commands are refused.
- **Third draw, from GitHub (25/12/2026), written before any measure of it.** The two lists cannot give the 222 medium chips. The new source is every project that is not a fork and that GitHub calls
  Verilog or SystemVerilog, with 20 stars or more (`github.tsv`, 2,807 names). Without the ones that we already know, 240 are drawn with seed 20261225 (`sample3.tsv`) and measured with the same program, unchanged.
  What counts as whole follows `whole.tsv` as before; a design that is also in OpenCores or in another line counts once.
- **What is large.** `names.tsv` keeps apart a design that is large but that we do not know if we can use.
- **Medium by memory.** With the rule as written (all the cells, memories included) four of the 18 medium chips have less than 10,000 cells of logic alone:
  AXI DMA 5,109, Ethernet MAC 7,716, PicoRV32 9,267, Hazard3 9,482. They stay medium, because the thresholds do not change after the measure.
- **The comparison.** `campaign.py trace` writes every input and output of a run at every tick, every register at each sample and the memories at the end (format: `harness.cpp`).
  `campaign.py compare` reads two such files and gives the first tick where they differ and the signals. Different inputs, or a file that is cut or not exactly in the format, are
  "not comparable", never "equal"; if a signal or a register bit is only on one side, or the trace says that it could not read one, the answer is "equal only in part", with every name.
  Four exit codes: equal 0, different 1, not comparable 2, in part 3. In step C1 our side has to write the same file.
  Known limit: on the six chips whose registers are sampled every 4 to 200 ticks, a register that is wrong only between two samples, without any output showing it, is not seen.
  `test_compare.py` puts one mistake at a time in registers, outputs and memories of every chip and wants exactly that tick and that signal, then tries cut traces and 41 written by hand. Run of 24/12: 231 mistakes in 30 chips and 120 cuts, all seen.
