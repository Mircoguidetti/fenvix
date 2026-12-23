# fenvix

Simulatore di chip RTL (Verilog/SystemVerilog) su FPGA affittate: la simulazione dei chip molto più veloce di Verilator,
come servizio a ore dentro la CI di chi progetta chip.

**Per riprendere il lavoro: leggi prima `docs/rtl-fpga/HANDOFF.md`, poi `CLAUDE.md`.**

- `docs/rtl-fpga/`: piani, decisioni, risultati e revisioni. Il piano in vigore è `docs/rtl-fpga/PIANO-v4.md`.
- `lab/rtl-fpga/`: codice, prove e misure (convertitore, compilatore, modello, motore, kit AWS).
- `docs/memos/rtl-fpga-verifica-14-12.md`: la verifica dell'idea, con le fonti.
- `studi/prezzi/`: prezzi e valore per il cliente.
- In riserva: Java (`lab/exp19-teraheap/`, `docs/memos/java-*.md`, con le loro fonti in `docs/ricerca-idee/`).

Il progetto precedente (agenti AI, `fenvixd`) e le ricerche su altre idee sono stati tolti dal ramo il 23/12/2026 per
ordine di Mirco. Restano nella storia di git, al commit `1060073e`.
