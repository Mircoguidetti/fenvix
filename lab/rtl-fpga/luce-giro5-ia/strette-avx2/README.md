# Parole strette con AVX2 scritto a mano (21/12/2026)

Piano: `docs/rtl-fpga/luce-giro5-ia/PIANO-strette-avx2.md`. Risultato: `docs/rtl-fpga/luce-giro5-ia/RISULTATO-strette-avx2.md`.
Prima: `bash lab/rtl-fpga/installa.sh`. Usa da fuori, senza cambiarli: `../strette/genera_strette.py`,
`../strette/prova_strette.py`, `../strette/prepara.sh`, `../strette/compila_variante.sh`, `../vl_grande.sh`,
`../tempo.py`, `../../luce-giro4/lotti_grandi/prova_interprete.py`.

- `genera_avx2.py CHIP.fnx CHIP.ist.json CARTELLA`: come `genera_strette.py`, poi aggiunge a `lotti.h` il ramo AVX2
  (`#elif defined(__AVX2__) && (BL == 4 || BL == 8) && !defined(STRETTE_GENERICO)`), dopo quello AVX-512 e prima
  di quello generico. Con `-DSTRETTE_RICHIEDI_AVX2` la strada generica non compila (prove e misure lo usano).
- Prove: `prova_conversioni.py [N]` (le 6 conversioni contro `__builtin_convertvector`, B = 4 e 8, -O1/-O3, anche
  con `-fsanitize=address`); `prova_avx2.py` (chip finti di `prova_strette.py` contro l'interprete con il generatore
  AVX2 e `-mno-avx512f`); `prove_tutte.sh` (tutti i chip finti → `risultati/prove-*.txt`); `mutanti_avx2.py --chip`
  (12 errori nelle conversioni); `codice_conversioni.py` (istruzioni per conversione → `risultati/codice.txt`).
- Chip veri: `../strette/prepara.sh NOME /tmp/av/NOME 3`, poi `BS=4 bash prepara_avx2.sh /tmp/av/NOME 2` (lotti AVX2,
  base generica B = 4 senza AVX-512, Verilator senza AVX-512 con `vl_noavx512.sh`, controllo `objdump`);
  `correttezza.sh CARTELLA CICLI CICLI_INT USCITA` (impronte e dump contro `strette/lotti_b8`, poi interprete).
- Misure: `misura_tutte.sh` (3 serie da 5 corse per chip con `misura_avx2.sh`), poi `calcola.py` →
  `risultati/tabelle.txt`. Durante le misure non deve girare nient'altro.
- Memoria: non compilare più chip insieme (a 16 tile un file di g++ arriva a 2 GB; con 6 compilazioni insieme la
  macchina da 15 GB ha ucciso processi, MISURATO il 21/12).
