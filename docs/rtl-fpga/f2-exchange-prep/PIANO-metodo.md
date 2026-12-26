# Piano: cambiare metodo per dire che cosa la ripetizione non prova (25/12/2026)

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** i due alti del giro 13 (`gstack/13`, `gstack/13b`); il prototipo `tests/stuck.py` si costruisce, e il circuito giusto passa le ripetizioni con ogni registro mascherato.
- **NON verificato:** la durata della prova intera (stima sotto), e se l'elenco che ne esce chiude davvero questo tipo di rilievo. **Com'è andata (26/12):** l'elenco è stato finito dopo il giro 18 e controllato nel giro 19; la durata è in `PASSAGGIO.md`, paragrafo 3; i numeri in `RISULTATI.md`, paragrafo 7.

## Il problema
Dal giro 8 al 13 gli alti sono quasi tutti dello stesso tipo: un revisore taglia un contatore, un indirizzo o un confronto di qualche bit, nessuno dei programmi registrati se ne accorge, e nessun elenco lo dice. `not_moved.txt` non basta: "mosso" non vuol dire "guardato", e per tre volte il conto è risultato sbagliato (accensione, prima FPGA, istanze diverse unite).

## La proposta
`tests/stuck.py`: nel testo del circuito ogni `registro <= valor;` diventa `registro <= valore & maschera;`. La maschera si sceglie all'avvio, quindi il circuito si costruisce una volta sola per forma. Per ogni bit di ogni registro, memorie comprese (566 voci per 559 registri: una voce è un modo di scrivere un registro; quanti bit lo stampa la prova), si tiene il bit a 0 e si rifanno le ripetizioni: se nessuna si ferma, il bit va in `not_seen.txt`, scritto dalla macchina. Un registro più stretto del dovuto è un registro con dei bit a 0. Non copre i confronti che ignorano dei bit: quelli restano in `circuit_faults.py`.
Scorciatoie, tutte dalla parte prudente (allungano l'elenco, non lo accorciano): 6 giri e non 24 (2 per tre programmi); solo la prima e l'ultima FPGA di ogni programma al posto della vera; un bit a cui nessun programma dà mai 1 non si prova, perché a 0 non cambia niente.

**Che cosa resta fuori, da scrivere nei documenti:** bit tenuti a 1, due bit insieme, una copia sola (core, corsia, posto di tabella), i confronti che ignorano dei bit, i fili che non passano da un registro, i quattro registri non provati (`e1`, `passo[1]`, `testa`).

## Le alternative
| | Pro | Contro |
| --- | --- | --- |
| A. `stuck.py` al posto di `moved.py` nella prova su GitHub; `not_moved.txt` resta, marcato come superato | un elenco solo, che risponde alla domanda giusta | ore di macchine gratuite |
| B. tutti e due, con `moved.py` corretto (partenza da zero, istanze separate) | `moved.py` guarda anche i fili | due elenchi da tenere giusti |
| C. solo `moved.py` corretto, e un programma in più per ogni rilievo | poco lavoro | è il metodo che ha fallito sei volte |

Consiglio: A. **Deciso A dalla skill gstack `plan-eng-review`** (`gstack/14-plan-eng-review-metodo.md`, deciso da Claude, da rivedere); i 9 rilievi sono corretti nello strumento e qui.

## Prove del metodo stesso
1. I tagli già trovati dai revisori devono tornare: agenda a 12 bit, lunghezza del programma (bit 11), lotto (bit 9) e Vcycle della corsa a 8 bit si vedono.
2. Il circuito mascherato, senza bit tenuti, non deve mai essere fermato.
3. L'elenco si rifà uguale due volte: la corsa su GitHub lo confronta e fallisce se è diverso.

## Quando si chiude
Un giro intero senza critici né alti. Se un rilievo è un bit scritto in `not_seen.txt` è un limite dichiarato, e il voto lo dà il revisore.
