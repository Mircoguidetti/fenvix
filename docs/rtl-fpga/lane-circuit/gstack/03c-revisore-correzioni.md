# Revisore esterno sulle correzioni (26/12/2026)

Un altro Claude, nuovo. Domanda: "le correzioni risolvono i rilievi, e le frasi nuove sono vere?". Esito: **0 critici, 0 alti, 1 medio, 5 bassi. Nessun valore sbagliato nel circuito.** Le correzioni 1-10 di `03b` tornano.

| # | Voto | Rilievo | Correzione |
| --- | --- | --- | --- |
| 1 | MEDIO | 3.190 cicli con ingressi nuovi è una media con dentro la partenza: non si confronta con i 2.152 | scritto che cos'è, e che a regime non è misurato |
| 2 | BASSO | con filo da 0,4 anche la consegna di oggi è più lenta del core | scritto: vanno messi tutti i pezzi nuovi dei 250 MHz |
| 3 | BASSO | negli 11 cicli a ingressi fermi le uscite sono confrontate con il modello, non con il chip | scritto |
| 4 | BASSO | i registri e le memorie che cambiano non stavano in un file; le memorie erano 1 di troppo | `activity.py`, `results/lr10-activity.txt`: 2.100. Torna con la corsa: 1.315 + 2.100 = 3.415 |
| 5 | BASSO | nella prova tutti i core hanno la memoria grande: così non starebbe nella FPGA | scritto, con la maschera da dare |
| 6 | BASSO | `../clock-250/` è ancora su un altro ramo | scritto quale |

Due revisori di fila sui risultati hanno trovato frasi, non errori del circuito, e il secondo solo un medio e dettagli: qui ci si ferma.
