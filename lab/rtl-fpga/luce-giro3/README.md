# Luce, giro 3: prototipi (18/12/2026)

Risultato e numeri: `docs/rtl-fpga/luce-giro3/RISULTATO.md`. Strumenti: `lab/rtl-fpga/installa.sh`.
- `lotti/`: L1, K test in ogni istruzione SIMD della CPU. `genera_lotti.py` (FNX-IR -> C++), `multi_pico.py` (N
  PicoRV32 in un modulo), `genera_banchi_multi.py` (banchi uguali per lotti e Verilator), `prova_multi.sh N CICLI
  CORSIE CARTELLA`, `banco_pico.cpp` (1 PicoRV32 col banco della fase 1). `misura_rumore.sh USCITA` (5 corse per chip, dopo `prova_multi.sh`). Uscite in `lotti/risultati/`.
- `catena/`: L2, K test a turno nel programma del motore. `misura_catena.py CHIP.fnx USCITA.json` (compilatore vero,
  con il python di `/home/claude/strumenti/venv`), `economia.py` (conto per dollaro, due modi). Uscite in
  `catena/risultati/`.
