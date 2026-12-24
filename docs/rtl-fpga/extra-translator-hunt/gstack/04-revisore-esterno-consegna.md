# Revisore esterno sulla consegna

Ogni giro è un'altra istanza di Claude, nuova, con solo i file e la domanda, senza le mie conclusioni. Riporta solo difetti provati, con un voto. Questo foglio è il mio riassunto dei rapporti, non il testo originale.

| Giro | Commit letto | Critici | Alti | Medi | Bassi | Esito |
|---|---|---|---|---|---|---|
| 1 | un commit prima di `4c7b6ad9`, che contiene le correzioni | 0 | 0 | 4 | 6 | pulito |
| 2 | `babcf36e` | 0 | 0 | 1 | 2 | pulito |
| 3 | `3f1ee7fe` | 0 | 1 | 1 | 2 | non pulito |
| 4 | `967d3c3e` | 0 | 0 | 1 | 1 | pulito |
| 5 | `4194dbec` | 0 | 0 | 0 | 2 | pulito |

## Giro 1
- Medi: mancavano programma e tabella dietro il confronto con l'ultimo Verilator; le tabelle non dicevano i gruppi mancanti; righe doppie nelle prove sistematiche; il limite della prova a due thread non era scritto. Corretti.
- Bassi: 13 forme su 14 dell'errore 1 restano con l'ultimo Verilator; un circuito intero contato come pezzo; forme note escluse senza dirlo; il numero di differenze di `comb_chain` dipende dall'ordine degli ingressi; la riga senza verdetto di `top_word_ones_big` senza spiegazione; il valore `z` che arriva da un filo in `casez`, quarto sbaglio comune. Tutti corretti o scritti in `RISULTATI.md`.

## Giro 2
- Medio: il testo diceva "tutti i 1016 circuiti" con l'ultimo Verilator, la tabella ne aveva 431. Il revisore ha rifatto da solo gli argomenti mancanti e le conclusioni erano giuste. Tabella finita.
- Basso: 12 pezzi contati in più in `orders.tsv` e `two_writers.tsv`. Righe rifatte.
- Basso: in pochi circuiti `-newer` rifà anche il confronto con la 5.054, e il testo diceva di no. Testo corretto.
- Ha rifatto da solo: i file di `findings/` con il comando scritto, `run.py -Os int_overflow`, `test_hunt.py`, gli undici errori con l'ultimo Verilator, e banchi suoi per gli errori 1, 2, 3 e 4. Tutto uguale a quanto scritto.

## Giro 3
Gli undici errori reggono. I difetti erano nel confronto con Icarus, aggiunto dopo il giro 2.
- Alto: 60 dei 630 circuiti dati per "uguali anche in Icarus" non erano stati confrontati, perché Icarus parte da `x` e quei registri restano `x`. Uno (`sn_star_task`) nascondeva uno sbaglio comune a noi e a Verilator. Cambiato metodo: Icarus ora parte da zero come Verilator (`start_from_zero.c`), chi ha meno di metà dei bit noti è "non deciso", e tutti i circuiti sono rifatti. La prima versione di questo programma bloccava alcune porte: trovata guardando le differenze, corretta, tutto rifatto un'altra volta.
- Medio: per 3 dei 53 circuiti diversi il motivo scritto era sbagliato. Cambiato metodo anche qui: il motivo di ogni circuito sta in `icarus-reasons.tsv`, e `report.py` si ferma se manca un circuito o ce n'è uno in più. Da questo rilievo sono nati 37 circuiti nuovi (`cases/bounds.sv`) e lo sbaglio comune più importante, la scrittura fuori da una memoria.
- Bassi: l'impronta dei circuiti non comprendeva reset e clock; nella tabella "dentro un altro modulo" 8 circuiti rifiutati da Verilator stavano nella colonna sbagliata. Corretti.
- Trovato da me rifacendo le prove: due `run.py` insieme potevano leggere un file a metà. Ora il file si scrive in un colpo solo.

## Giro 4
- Medio: per 4 dei 90 circuiti diversi in Icarus il motivo scritto era falso, ma nessuno nascondeva uno sbaglio nostro. `wi_comb_twice` passa fra i casi che lo standard lascia liberi; la riga "tempo zero" ora dice quello che succede davvero.
- Basso: fra i 132 circuiti non provati ce ne sono 7 in cui è Verilator a fermarsi. Scritto.
- Ha rifatto da solo: tutti i 20 circuiti della radice "int", che con l'ultimo Verilator diventano uguali a Icarus; le tracce dei 9 casi "ordine"; i 21 circuiti che Icarus conosce solo in parte.

## Giro 5, l'ultimo
- Bassi: due frasi sopra le tabelle delle prove sistematiche non dicevano tutto (quali coppie sono escluse, e che cosa succede quando due risposte escono solo dal circuito intero). Scritte. Queste due frasi, le uniche cose cambiate dopo il giro 5, non sono state rilette da un altro revisore.
- Ha rifatto da solo i 13 circuiti di `findings/` con il comando scritto: valori e conti uguali al testo.
- I giri 4 e 5 hanno trovato solo dettagli, quindi non ne faccio un altro.
