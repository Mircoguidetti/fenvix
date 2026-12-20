# Parole strette (luce giro 5, piano B, 20/12/2026)

Risultato e numeri: `docs/rtl-fpga/luce-giro5-ia/RISULTATO-parole-strette.md`. Prima: `bash lab/rtl-fpga/installa.sh`
e `source /home/claude/strumenti/ambiente.sh`. Usa da fuori, senza cambiarli: convertitore (`gemmini/converti_gemmini.py`),
interprete della fase 1, generatori del giro 3 e 4, `tile/genera_tile.py` e `tile/tile_comuni.py`, banco e `fai.sh` del giro 4.

- `genera_strette.py CHIP.fnx CHIP.ist.json CARTELLA`: lotti con il codice dei tile scritto una volta e lo stato in
  parole strette (1, 2, 4, 8 byte per corsia, solo i posti usati). Poi `bash ../../luce-giro4/lotti_grandi/fai.sh 8 3`
  nella cartella. La cartella deve essere nuova: il generatore si ferma se trova `.cpp`, cartelle `obj_*` o eseguibili `lotti_*`.
- `prepara.sh NOME CARTELLA [PROCESSI]`: per `4g16`, `8g16`, `16g16` fa FNX-IR con la mappa delle istanze (dai FIRRTL
  di `../generati/`), lotti di oggi (`tile`), lotti a parole strette (`strette`) e Verilator (`../vl_grande.sh`).
- Correttezza: `prova_strette.py SEME_DA SEME_A [--tile ...] [--pezzo ...] [--b 4] [--generico] [--larghe]` (chip finti a N tile
  contro l'interprete, ogni ciclo, tutte le uscite e tutti i registri); con `--larghe` anche le forme larghe di `mul/div/mod`, `shrs` e confronti con segno, ognuna visibile; `conta_larghe.py
  CHIP.fnx` le conta nei chip veri, `conta_larghe_finti.py SEME_DA SEME_A TILE... [--larghe]` nei chip finti (anche
  quante ne vede la prova); `mutanti_larghe.py [SEMI]` (un errore per forma larga deve essere scoperto); `mutanti.py` (5 errori messi apposta devono
  essere scoperti); sui chip veri `CARTELLA/strette/lotti_b8 CICLI 16 CARTELLA/strette/modello.mappa 1 FILE` e
  `python3 -I ../../luce-giro4/lotti_grandi/prova_interprete.py CARTELLA/chip.fnx CICLI 1 FILE`.
- Misure: `misura.sh CARTELLA CICLI CORSE CORE USCITA` (Verilator, lotti di oggi e strette, 8 e 16 corsie, mediane con
  `mediane.py`); secondo modo `../misura_esterna.sh`; `compila_variante.sh` e `misura_varianti.sh` (senza AVX-512);
  `stato_toccato.py` (MB di stato per ciclo dal codice generato); `tabelle.py` → `risultati/tabelle.txt`.
- Memoria: l'interprete a 16 tile usa fino a 11,2 GB (MISURATO, `risultati/correttezza-16g16.txt`): va fatto girare da solo sulla macchina da 15,7 GB.
