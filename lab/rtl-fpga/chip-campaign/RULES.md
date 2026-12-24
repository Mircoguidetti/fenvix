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
