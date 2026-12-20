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
- **16 tile** (`docs/rtl-fpga/luce-giro5-ia/RISULTATO-16tile.md`): `genera.sh Fnx16Gemmini16ProvaConfig gen-16g16 16 16 16`;
  Verilator con `vl_grande.sh CARTELLA [PROCESSI]` (la ricetta di `prepara_chip.sh` non entra in 15 GB: dopo
  `prepara_chip.sh`, che si ferma a g++ di Verilator); lotti B = 4 con `bash ../luce-giro4/lotti_grandi/fai.sh 4 2`
  nella cartella dei lotti. Misure: `misura_corsie.sh` (8 e 16 corsie), `misura_corsie_n.sh` (due numeri di corsie qualsiasi), `misura_b.sh`
  (B = 8 e B = 4);
  `banda/banda.c` (banda di un core); `analisi/parole_toccate.py` e `analisi/larghezze.py` (stato toccato a ogni ciclo), `analisi/operandi_misti.py`
  (operandi di larghezza diversa); quota nei tile uguali con `../n4-memoria/quota_ripetuta.py` (`risultati/quota-tile-16g16.txt`).
- **Codice dei tile scritto una volta** (`docs/rtl-fpga/luce-giro5-ia/PIANO-tile-condiviso.md`, `RISULTATO-tile-condiviso.md`):
  FNX-IR con `../gemmini/converti_gemmini.py ... --mappa-istanze X.ist.json`, poi
  `python3 -I tile/genera_tile.py X.fnx X.ist.json CARTELLA` e `bash ../luce-giro4/lotti_grandi/fai.sh 8 4` nella
  cartella; `tile/tile_comuni.py` controlla che i tile siano uguali; misure con `misura_tile.sh`.
