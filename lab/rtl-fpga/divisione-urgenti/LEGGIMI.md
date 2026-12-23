# Dividere il chip fra le 8 FPGA contando il lavoro urgente

Piano e risultati: `docs/rtl-fpga/divisione-urgenti/`. Tutto gira su questa macchina, 0 €. Compilatore, `quota-scambio` e core v4 si usano da fuori, senza toccarli.

| File | Cosa fa |
| --- | --- |
| `grafo.py` | il grafo che il compilatore di oggi divide, in vettori (una volta, 6 minuti, 8 GB) |
| `pesi.py` | quante istruzioni compilate vale ogni operazione |
| `dividi_urgenti.py` | prima strada (peggiora) e, con `--cieca`, la divisione di confronto che non guarda l'urgente |
| `sposta_urgenti.py`, `sposta.cpp` | la divisione nuova: sposta pozzi e blocchi rifacendo il conto vero a ogni mossa |
| `prepara_corta.py` | compila gli 8 programmi con una divisione data; con quella di oggi è uguale a `quota-scambio/prepara.py` |
| `scambio_x.py` | i cicli di scambio di una divisione, dalle sue parole |
| `catena.sh`, `metti_div.py`, `periodi.sh`, `confronto.py` | compilazione e 3 semi, scelta del seme, periodi, tabella |
| `prova_x.sh` | un calendario lento con un altro X: periodo, controllo, RTL (RISULTATI §4) |
| `scartato/scegli_semi.py` | scegliere i semi guardando lo scambio: in 3 minuti e mezzo non batte la regola semplice (4.651 contro 4.650, a0 lento, un lotto per parola: visto a schermo, uscita non salvata) |

`dividi_urgenti.py`, `sposta_urgenti.py` e `pesi.py` vogliono numpy (python3 di sistema) e kahypar (venv): `export PYTHONPATH=/home/claude/strumenti/venv/lib/python3.x/site-packages`.
Per i calendari serve `QUOTA_LISTA` (`quota-scambio/LEGGIMI.md`). `tutto.sh` rifà le tabelle in fila; in testa dice che cosa non rifà. `conto.awk` rifà i conti di `confronto.py` in un secondo modo, `prove.py` prova gli strumenti.
