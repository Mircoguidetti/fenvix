# fenvix

Simulatore di chip RTL (Verilog/SystemVerilog) su FPGA affittate, come servizio a ore dentro la CI di chi progetta chip.
Obiettivo: 5,5 volte più veloce di Verilator per andare live (deciso da Mirco il 23/12/2026; il 3× scritto nel piano è la
soglia per dire che il motore funziona).

Stato: pre-prodotto. La velocità su FPGA vera non è ancora misurata.

**Per riprendere il lavoro: leggi `CLAUDE.md`, poi `docs/rtl-fpga/PIANO-v4.md` (il piano in vigore).**

- `docs/rtl-fpga/`: piani, decisioni, risultati e revisioni. `HANDOFF.md` è il passaggio di consegne del 14/12: la
  sezione 6 (come lavorare con Mirko) vale ancora e va letta.
- `lab/rtl-fpga/`: codice, prove e misure (convertitore, compilatore, modello, motore, kit AWS).
- `docs/memos/rtl-fpga-verifica-14-12.md`: la verifica dell'idea, con le fonti.
- `studi/prezzi/`: prezzi e valore per il cliente.

Dal 23/12/2026, per ordine di Mirco, nel ramo ci sono solo il simulatore FPGA e la mappa del
repository (`docs/MAPPA-REPO.md`, con le voci sugli altri rami). Il progetto precedente (agenti AI, `fenvixd`), le
ricerche su altre idee e l'idea Java (che resta in riserva) si leggono nella storia di git, al commit `1060073e`.
