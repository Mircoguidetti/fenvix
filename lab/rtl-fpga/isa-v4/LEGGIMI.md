# Modello e prove dell'ISA v4

Contratto: `docs/rtl-fpga/isa-v4/ISA-v4.md`. Solo Python 3, nessun pacchetto.

| File | Cosa |
| --- | --- |
| `modello_v4.py` | modello di riferimento: F FPGA ognuna con il suo tempo, trasporto con ritardi a caso, host |
| `genera_v4.py` | circuiti a caso, letture di memoria anticipate, interprete RTL, piccolo compilatore con schedule modulare (solo per le prove) |
| `prove_v4.py` | tutte le prove, circa 50 s |
| `guasti_v4.py` | 105 guasti e ogni controllo tolto uno alla volta, circa 5 min su 4 core; `--parte regole` o `--parte controlli` ne fa metà |
| `conti_v4.py`, `conti_v4.awk` | i conti di §9 e §10, nei due modi |
| `risultati/` | uscite dell'ultima corsa |

Usa da fuori, senza cambiarli, `fase2/motore/isa.py` e (in una prova) `fase3/modello/modello_rif.py`.
