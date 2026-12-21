# Corse vecchie (codice del commit ae5fe100, prima delle correzioni del giro 1)

- `misure-prima-corsa.csv`, `analisi-prima-corsa.txt`, `analisi_awk-prima-corsa.txt`: la prima misura pulita
  (21/12/2026, cartella `/home/claude/g0u0/lav`). Il file non ha la colonna `impronta`: allora l'impronta si leggeva
  solo nei registri delle corse e nessun programma la controllava (rilievo ALTO della revisione gstack, giro 1). Per
  questo `analisi.py` di oggi non lo accetta più; i numeri si confrontano a mano con quelli di oggi.
- `rifai-ae5fe100.txt`: `rifai.sh` del commit ae5fe100 lanciato da zero in `/home/claude/g0u0-rifatto`.
- `rifai-6724e0e4.txt`: `rifai.sh` del commit 6724e0e4 (correzioni del giro 1) in `/home/claude/g0u0-giro2`; le sue
  misure sono `../misure.csv`, quelle delle tabelle di `RISULTATI.md`.
- `rifai-7358a16a.txt`: `rifai.sh` del commit 7358a16a (correzioni del giro 2) in `/home/claude/g0u0-giro3`.
