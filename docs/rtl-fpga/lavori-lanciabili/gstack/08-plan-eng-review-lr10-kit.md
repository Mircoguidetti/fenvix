# plan-eng-review: che cosa sbloccano il programma su lr10 e il kit di Verilator (24/12/2026)

gstack 1.114.1.0, commit 225af3000430, skill `plan-eng-review`, seguita a mano: script e Codex non installati. Oggetto: `../CONTROLLO-24-12-lr10-kit.md`, ramo al commit 76886b1e, programma su lr10 al commit 2ea5d561.

## Scope
Solo quello che cambia con le due chiusure, più la domanda del coordinatore: un programma che usa più core serve adesso? Solo lettura. Ambito accettato.

## Architecture
- M1 era una delle due attese di L1; l'altra, la seconda parte del compilatore, resta. V1 aspetta una spesa. Nessun lavoro della tabella si sblocca.
- Il buco vero è scritto nella consegna di M1: 96 core fermi e 1 guasto visto su 12. Il lavoro nuovo lo copre senza ricompilare, perché il programma entra dalla porta di carico.
- Alternativa scartata: aspettare il compilatore finito. Le prove si riusano uguali, e un errore trovato oggi si corregge mentre quel lavoro è ancora aperto.
- Alternativa scartata: cambiare il programma del kit. `mt-mm_32` è quello di Parendi; prima si misura gratis se la scelta conta.

## Code quality
Si riusa `traffic.S`, già provato con 97 core in Verilator, con meno memoria. Il programma a caso di `chip-campaign/` non va bene: non finisce mai e non dà un risultato da controllare.

## Tests
Sette prove. Il controllo più forte è doppio: programma vero dal reset (core, rete e coerenza insieme) e stati a caso (parti che il programma non tocca). Il numero che conta è quanti guasti si vedono prima e dopo.

## Performance
Verilator con 1 e con 97 core al lavoro, solo rapporto, fino a 4 thread. Con 8 o più thread non si può sapere gratis: resta scritto come limite.

## NOT in scope
Lanciare il lavoro, scrivere ai thread, cambiare W, il kit o il programma della misura; nuova compilazione con il compilatore finito.

## What already exists
Modello svelto, confronti, guasti e corse a pezzi di `lr10-program/`; `traffic.S` e `make_hex.py`; `esegui_grande.py`; `harness.cpp` del kit. Si riusano.

## Corsie
| Lavoro | Cartella | Aspetta |
| --- | --- | --- |
| Tutti i core di lr10 nel motore | `lr10-all-cores/` | niente |
| E2, poi E3, K1, H1, resto di QK | dopo | sintesi |
| L1 | dopo | compilatore, seconda parte |

## Failure modes
| Guasto | Come si vede |
| --- | --- |
| Il programma da 128 KiB cancella sé stesso in 64 KiB | trappola scritta; prova 1 con il risultato calcolato a parte |
| I risultati dei core fermano il confronto | trappola scritta; risultati in memoria |
| Il traffico resta nelle cache e un errore non esce | i risultati passano da ogni core fino al core 0, che scrive 1 solo se sono giusti |
| Verilator rallenta con tutti i core | prova 2, detta subito al coordinatore |
