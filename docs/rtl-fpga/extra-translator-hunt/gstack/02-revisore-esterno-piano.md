# Revisore esterno sul piano e sui programmi di prova

Un'altra istanza di Claude, nuova. Ha ricevuto solo i file e la domanda, non le mie conclusioni. Ha trovato 5 difetti, tutti provati, nei programmi di prova. Questo foglio è il mio riassunto del suo rapporto, non il testo originale.

| N. | Difetto | Correzione |
|---|---|---|
| 1 | Tre strade di `sweep.py` non venivano mai compilate: il circuito era scritto male e Verilator lo rifiutava | Scrittura corretta, le tre strade ora danno esiti |
| 2 | Una differenza che esce solo con tutte le coppie insieme andava persa | Il circuito intero ora è segnalato come `pack` |
| 3 | Gli esiti vecchi restavano in tabella dopo aver cambiato un circuito | Ogni riga ha l'impronta del circuito, le righe vecchie escono |
| 4 | "Confrontato solo in parte" contava come uguale | Ha la sua colonna |
| 5 | Gli esiti di `sweep.py` non erano consegnati | `sweep.tsv` e `sweep-constants.tsv` |

Le correzioni sono rilette nella revisione finale della consegna.
