# Revisore esterno su codice e risultati, giro 1 (24/12/2026)

La skill `review` di gstack non sostituisce il revisore esterno: è un'altra istanza di Claude (Codex non è installato), che ha ricevuto solo i file, il lavoro da chiudere e la domanda, senza le mie conclusioni e senza questa cartella. Riassunto, non il suo testo. La corsa lunga `mt-mm_32` su lr10 era ancora in corso.

**Esito: PULITO.** 0 critici, 0 alti, 2 medi, 2 bassi. Nessun risultato sbagliato.

| Voto | Rilievo | Correzione |
| --- | --- | --- |
| MEDIO 1 | nel banco pubblicato la memoria è da 128 KiB: è dimezzata nei due lati e il documento non lo diceva | scritto in cima, con il motivo per cui non cambia niente |
| MEDIO 2 | "modello svelto uguale a quello di riferimento" su lr10 vale solo per 772 cicli su 16.652, in tre finestre, due da stati salvati dal modello svelto | scritte le finestre; aggiunto il controllo su `mt-mm_32` |
| BASSO 3 | in `results/` mancavano le impronte delle tracce | aggiunte (`fingerprints.txt`) |
| BASSO 4 | la velocità del modello va da 31 a 145 cicli al secondo, non da 55 | corretto |

**Che cosa ha rifatto con programmi suoi:** il confronto dei bus su `mt-mm_2` di lr10 (16.271 cicli, 0 differenze), sui tre programmi del 3x3 (0 differenze) e sui primi 60.490 cicli di `mt-mm_32` su lr10 (0 differenze); i sorgenti dei due chip (identici) e la differenza intera con quelli pubblicati; `mt-mm_4` sul 3x3 con il modello di riferimento (traccia e stato identici); la funzione LUT del modello svelto (1,3 milioni di casi, 0 differenze); impronte, tempi e conti contro i log. Nessun segreto o dato personale nei file.

**Che cosa non ha controllato:** il resto di `mt-mm_32` su lr10; non ha ricostruito Verilator, convertitore e compilatore.
