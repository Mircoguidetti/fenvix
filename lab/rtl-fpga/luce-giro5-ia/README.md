# Luce, giro 5: lotti SIMD su chip IA più grandi (19/12/2026)

Risultato e numeri: `docs/rtl-fpga/luce-giro5-ia/RISULTATO.md`. Prima: `installa.sh`, `installa-rocket.sh`,
`gemmini/installa-gemmini.sh`. Tutto usa da fuori il convertitore e l'interprete della fase 1, `gemmini/` e i lotti
del giro 4 (`luce-giro4/lotti_grandi/`).
- `scala/FnxGemminiGrande.scala`: Gemmini 32×32 di serie (`FnxGemmini32SerieProvaConfig`, `genera.sh ... gen-g32s 32 32`), 32×32 ridotto (`largeChipConfig`) e N tile Rocket + Gemmini 16×16.
- `genera.sh CONFIG CARTELLA DIM N [NH]`: classi, ROM (`programma/compila.sh`) e FIRRTL passato da `prepara_fir.py`:
  `bash genera.sh FnxGemmini32ProvaConfig gen-g32 32 32`, `... Fnx4Gemmini16ProvaConfig gen-4g16 16 16 4`,
  `... Fnx8Gemmini16ProvaConfig gen-8g16 16 16 8`. I FIRRTL già fatti sono in `generati/` (xz).
- `verifica_programma.py FIR ANNO CARTELLA N [NH]`: il programma di prova in Verilator, con il valore atteso
  (`programma/atteso_n.py`).
- `prepara_chip.sh FIR ANNO CARTELLA [B] [PROCESSI]`: FNX-IR, lotti B, Verilog e Verilator per la misura, con tempi
  (`tempo.py`) e dimensioni.
- Correttezza: `cartella/lotti/lotti_b8 CICLI 16 cartella/lotti/modello.mappa 1 FILE` e poi
  `python3 -I ../luce-giro4/lotti_grandi/prova_interprete.py cartella/chip.fnx CICLI 1 FILE`.
- Velocità: `../luce-giro4/lotti_grandi/misura.sh` e `misura_parallelo.sh`; secondo modo `misura_esterna.sh`; `tabelle.py` → `risultati/tabelle.txt`.
