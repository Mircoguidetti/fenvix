# Corse vecchie (codice del commit ae5fe100, prima delle correzioni del giro 1)

- `misure-prima-corsa.csv`, `analisi-prima-corsa.txt`, `analisi_awk-prima-corsa.txt`: la prima misura pulita
  (21/12/2026, cartella `/home/claude/g0u0/lav`). Il file non ha la colonna `impronta`: allora l'impronta si leggeva
  solo nei registri delle corse e nessun programma la controllava (rilievo ALTO della revisione gstack, giro 1). Per
  questo `analisi.py` di oggi non lo accetta più; i numeri si confrontano a mano con quelli di oggi.
- `rifai-ae5fe100.txt`: `rifai.sh` del commit ae5fe100 lanciato da zero in `/home/claude/g0u0-rifatto`.
