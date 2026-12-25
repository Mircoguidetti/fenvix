# plan-eng-review: che cosa sblocca lr10 con tutti i 97 core (25/12/2026)

gstack 1.114.1.0, commit 225af3000430, skill `plan-eng-review`, seguita a mano: script e Codex non installati. Oggetto: `../CONTROLLO-25-12-lr10-97-core.md`, ramo al commit 460904c7.

## Scope
Tre domande: che cosa si sblocca; se aggiungere corse alla misura pagata di Verilator; se e quando studiare i 33 guasti mai visti. Lettura, un conto e una prova veloce. Nessun lancio. Ambito accettato.

## Architecture
- In `works.csv` aspettano M1 solo L1 e V1. L1 aspetta anche A3; V1 è pronto e lo lancia Mirco. Nessuna riga nuova può partire.
- **Guasti in una cartella nuova, thread nuovo.** I file che legge sono di lavori chiusi, a un commit fissato. Il thread del compilatore ha guasti suoi, ma nel codice del compilatore e su circuiti piccoli a caso: non è un doppione.
- **Corse in più nel thread del kit.** I file sono suoi e sa perché sono fatti così. È fermo, non in corso.
- Alternativa scartata: lasciare il kit com'è. Risparmia circa 1,20 €, ma il caso con tutti i core richiederebbe poi un altro server.
- Alternativa scartata: sostituire `mt-mm_32` con il programma nuovo. Si perderebbe il confronto con l'articolo di Parendi, che è la base del 5,5×.
- Alternativa scartata: studiare i guasti dopo L1. L1 userebbe prove che sappiamo incomplete, e andrebbe rifatto.
- Alternativa scartata: chiudere qui i 33 guasti. La prova veloce risponde solo a metà; il resto (stato raggiungibile, prove migliori, lr10) è un lavoro vero.

## Code quality
La prova veloce sta in un file solo e legge gli stessi programmi `.fnxm` del modello. Le regole delle istruzioni sono riscritte per il risolutore: per questo il lavoro 1 le deve rifare per una seconda strada e provare ogni "cambia qualcosa" nel modello vero.

## Tests
- Controllo della prova veloce: 79 guasti già visti, nessuno "senza effetto" (73 "effetto", 6 senza risposta in 120 secondi). 7 dei 14 "senza effetto" si verificano a occhio: `OR` di un registro con se stesso.
- Prova 4 del lavoro 1: guasti nuovi, se no si misura quanto bene si è imparato l'elenco vecchio.
- Prova 1 del lavoro 2: il numero già approvato non deve muoversi. È il rischio più grande di toccare un kit pulito.

## Performance
10 coppie: 15-28 minuti fra 12 e 6 kHz, fine verso il minuto 195-208 su un limite di 283. Spesa in due modi, stesso risultato. Risolutore: 112 guasti in 7 minuti e mezzo con 4 CPU.

## NOT in scope
Lanciare lavori o la misura, scrivere ai thread, cambiare `works.csv`, decidere la spesa, cambiare il traguardo del 5,5×.

## What already exists
`faults.py`, `run_states.cpp`, `states.py`, `random_states.py`, `make_program.py`, `expected.txt`, la regola di `speed_report.py`, tutte le prove del kit. Si riusano.

## Failure modes
| Guasto | Come si vede |
| --- | --- |
| Il risolutore dice "senza effetto" per un errore nella formula | lavoro 1, prova 1: seconda strada, e i 79 già visti |
| "Cambia qualcosa" solo in stati impossibili | lavoro 1, prova 3, e la trappola scritta |
| Le corse nuove spostano il numero del 5,5× | lavoro 2, prova 1 |
| Un errore nella tappa nuova fa buttare la misura | lavoro 2, prova 2 |
| Mirco lancia due volte, con comandi vecchi e nuovi | lavoro 2, ultima trappola: resta una coppia sola |

## Esito
0 critici, 0 alti aperti. Scelte "decise da Claude, da rivedere": 5 + 5 coppie; per il 5,5× vale la velocità più alta fra i due programmi; traguardo del 90 % sui guasti nuovi.
