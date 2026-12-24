# Revisore esterno sulla consegna

Ogni giro è un'altra istanza di Claude, nuova, con solo i file e la domanda, senza le mie conclusioni. Riporta solo difetti provati, con un voto. Questo foglio è il mio riassunto dei rapporti, non il testo originale.

| Giro | Commit letto | Critici | Alti | Medi | Bassi | Esito |
|---|---|---|---|---|---|---|
| 1 | un commit prima di `4c7b6ad9`, che contiene le correzioni | 0 | 0 | 4 | 6 | pulito |
| 2 | `babcf36e` | 0 | 0 | 1 | 2 | pulito |

## Giro 1
- Medi: mancavano programma e tabella dietro il confronto con l'ultimo Verilator; le tabelle non dicevano i gruppi mancanti; righe doppie nelle prove sistematiche; il limite della prova a due thread non era scritto. Corretti.
- Bassi: 13 forme su 14 dell'errore 1 restano con l'ultimo Verilator; un circuito intero contato come pezzo; forme note escluse senza dirlo; il numero di differenze di `comb_chain` dipende dall'ordine degli ingressi; la riga senza verdetto di `top_word_ones_big` senza spiegazione; il valore `z` che arriva da un filo in `casez`, quarto sbaglio comune. Tutti corretti o scritti in `RISULTATI.md`.

## Giro 2
- Medio: il testo diceva "tutti i 1016 circuiti" con l'ultimo Verilator, la tabella ne aveva 431. Il revisore ha rifatto da solo gli argomenti mancanti e le conclusioni erano giuste. Tabella finita.
- Basso: 12 pezzi contati in più in `orders.tsv` e `two_writers.tsv`. Righe rifatte.
- Basso: in pochi circuiti `-newer` rifà anche il confronto con la 5.054, e il testo diceva di no. Testo corretto.
- Ha rifatto da solo: i file di `findings/` con il comando scritto, `run.py -Os int_overflow`, `test_hunt.py`, gli undici errori con l'ultimo Verilator, e banchi suoi per gli errori 1, 2, 3 e 4. Tutto uguale a quanto scritto.
