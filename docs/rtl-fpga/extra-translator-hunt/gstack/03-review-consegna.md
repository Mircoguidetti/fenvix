# Revisione gstack della consegna (review)

## Cosa ha verificato / cosa NON ha verificato
- Verificato: la skill `review` del clone di gstack (fuori dal repository) seguita a mano sul diff fra `1502b58d` e `babcf36e`. Ho letto tutti i programmi `.py` e i documenti; circuiti e tabelle a campione.
- Verificato: il secondo lettore chiesto dal passo 4 della skill (revisione trasversale) è un'altra istanza di Claude, nuova, che ha ricevuto solo il diff e la lista di controllo della skill.
- NON fatto: i passi che vogliono i programmi di gstack installati (preambolo, registro, controllo automatico dei rilievi) e Codex, che non c'è. Al suo posto c'è il revisore esterno del foglio `04`.

Danno che non si può annullare: un dato privato pubblicato, perché il repository è pubblico. Cercato nel diff: niente chiavi, nomi o indirizzi.

## Pre-Landing Review: 8 rilievi (2 critici, 6 informativi)

| Voto | Dove | Difetto | Prova | Correzione |
|---|---|---|---|---|
| CRITICAL (10/10) | `RISULTATI.md`, "Cambiare Verilator basta?" | Il testo diceva "rifatti tutti i 1016 circuiti", la tabella ne aveva 431 | conto delle righe di `results-newer.tsv` | Tabella finita: 1016 righe. Le conclusioni non cambiano. `report.py` ora scrive "Tabella a metà" quando manca qualcosa |
| CRITICAL (9/10) | `run.py`, scrittura della tabella | Un circuito cambiato mentre la prova gira teneva il verdetto vecchio con l'impronta del testo nuovo | rifatto dal lettore con un giudice finto | L'impronta si prende prima del verdetto, e la riga esce se il circuito è cambiato |
| INFORMATIONAL (9/10) | `orders.tsv`, `two_writers.tsv` | 12 pezzi contati in più: circuiti interi contati come pezzi | conto con le funzioni dei programmi | Regola corretta in `packs.py` e `sweep.py`, righe rifatte |
| INFORMATIONAL (9/10) | `run.py` | Senza l'ambiente giusto ogni circuito diventava "prova non riuscita", e il programma finiva come se tutto andasse bene | rifatto dal lettore | Si ferma subito; un verdetto buono non viene coperto; codice di uscita diverso da 0 |
| INFORMATIONAL (9/10) | `wrapped.py` | `-w` con un solo argomento cancellava gli altri | rifatto dal lettore | Rifiutato |
| INFORMATIONAL (7/10) | `sweep.py` | Con e senza `-k` i circuiti hanno lo stesso nome nella stessa cartella | due testi diversi per lo stesso nome | Cartella propria per ogni processo. Dagli orari dei registri le due prove non sono mai andate insieme sulle stesse larghezze: tabelle valide |
| INFORMATIONAL (9/10), trovato da me | `other_simulator.py` | Se Verilator si fermava a metà, si confrontava solo la prima parte e l'esito era "uguale" | lettura del codice | Il numero di righe deve essere lo stesso; tabella rifatta da capo |
| INFORMATIONAL (9/10), trovato da me | `run.py` | Un nome di argomento sbagliato dava "0 provati" senza errore | eseguito | Rifiutato |

Gate edits: none, perché nessun controllo esistente è stato tolto o allentato.

## Prove rifatte dopo le correzioni
- `test_hunt.py`: 17 righe su 17 giuste.
- `run.py` senza ambiente: si ferma con un messaggio, codice 1.
- Conto dei pezzi di ogni tabella contro i programmi che li generano: vedi il foglio `04`.
