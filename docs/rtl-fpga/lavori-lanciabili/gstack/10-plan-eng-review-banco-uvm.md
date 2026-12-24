# plan-eng-review: che cosa sblocca il banco UVM di riferimento (24/12/2026)

gstack 1.114.1.0, commit 225af3000430, skill `plan-eng-review`, seguita a mano: script e Codex non installati. Oggetto: `../CONTROLLO-24-12-banco-uvm.md`, ramo al commit 079876b0.

## Scope
Solo quello che cambia con questa chiusura. Solo lettura. Ambito accettato.

## Architecture
- In W solo PK aspetta BR; l'altra attesa è U3, che viene dopo G4. PK è un blocco solo, ma ha due pezzi: i pacchetti in Verilator con la loro misura, e i pacchetti attaccati al motore. Il primo non tocca il guscio.
- Il primo pezzo è la "prima domanda" di P4, a 0 €. Il suo numero entra in un conto già fatto che oggi usa un 4 supposto.
- Alternativa scartata: misurare solo quanto pesa il banco di oggi. P4 vuole i due casi misurati insieme, quindi la misura si rifarebbe.
- Alternativa scartata: aspettare U3. Non dà niente a questo pezzo.

## Code quality
Una seconda versione del banco accanto alla prima, in una cartella nuova: doppione voluto, perché la prima è il termine di confronto. Classi e controlli che non cambiano si includono da `uvm-reference-bench/`.

## Tests
Stesso ciclo finale, stessa lista di operazioni, stessi guasti visti, e un campo guastato per ognuno dei controlli spostati (aggiunto dopo il giro 1 del revisore: i 7 guasti ne provano uno su 44). Senza i guasti un banco più leggero potrebbe essere solo un banco che controlla meno.

## Performance
È lo scopo del lavoro. La misura si fa senza il chip acceso, perché su lr10 il chip copre il banco di circa cento volte.

## NOT in scope
Lanciare il lavoro, scrivere ai thread, cambiare W, P4 o il banco; guscio, motore, FPGA, licenza di lr10.

## What already exists
Banco con agenti scelti al lancio, 7 guasti, `check_results.py`; modo 3 e corse alternate di `g0-u0/agenti/`; `soglie.py`, `uvm55.py`. Si riusano.

## Corsie
| Lavoro | Cartella | Aspetta |
| --- | --- | --- |
| Pacchetti UVM, prima parte | `uvm-packets/` | niente |
| Tutti i core di lr10 nel motore | `lr10-all-cores/` | sì di Mirco |
| Resto di PK, seconda metà di BR | dopo | G4, U3 |
| E2 e seguenti | dopo | sintesi |

## Failure modes
| Guasto | Come si vede |
| --- | --- |
| Il banco è più leggero perché controlla meno | prova 4, con un campo guastato per ogni controllo spostato |
| Il guadagno viene da un banco di partenza lento | trappola scritta: si misura anche il banco corretto |
| Il costo del banco si perde nel tempo del chip | prove 2 e 5 con le uscite registrate |
| I pacchetti costano troppo dentro il chip | prova 6 |
