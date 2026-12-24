# plan-eng-review: quali lavori possono partire (24/12/2026)

gstack 1.114.1.0, commit 225af3000430, skill `plan-eng-review`. Gli script di gstack e Codex non sono installati: controlli fatti a mano; la seconda voce è un'altra istanza di Claude che vede solo i file e la domanda. Oggetto: `../LAVORI-24-12.md`, ramo al commit bb60b458.

## Scope
Domanda: quali lavori della tabella di marcia partono adesso, accanto a quelli in corso, a 0 €, senza toccare file di altri. Solo lettura. Ambito accettato.

## Architecture
- Strategia di lavoro parallelo: una cartella nuova per lavoro, ingressi letti a un commit fissato.
- Il lavoro 1 usa il compilatore v4 mentre è in revisione: accettato perché la copia è ferma ad a5e90ee0; il difetto noto è scritto.
- Il lavoro 3 e lo script AFI del lavoro 4 anticipano l'ordine di W: segnati "deciso da Claude, da rivedere".

## Code quality
Nessun codice in questo lavoro. Copiare `fase3a/aws` e `core-v4-shell/aws` crea doppioni: accettato, l'alternativa è cambiare cartelle di altri.

## Tests
Ogni lavoro ha prove di chiusura e un guasto apposta. Lacuna dichiarata: con i programmi disponibili lavora un core su 97.

## Performance
451.524 cicli di lr10 intero a 60 cicli in 115 s fanno circa 10 giorni: prova sostituita con un programma corto intero, più finestre.

## NOT in scope
Lanciare i lavori, scrivere agli altri thread, cambiare PIANO-v4.md o la tabella di marcia.

## What already exists
lr10 intero nel modello da stati a caso; corsa di Verilator a 64 KiB; tre banchi UVM pubblici; comandi AWS della fase 3a. Nessuno si rifà.

## Corsie
| Corsia | Lavoro | Cartella | Aspetta |
| --- | --- | --- | --- |
| A | 1, programma in lr10 | `lr10-program/` | niente |
| B | 2, kit Verilator | `verilator-lr10/` | niente; la misura vera aspetta il lavoro 1 e il sì |
| C | 3, banco UVM | `uvm-reference-bench/` | niente; il guscio aspetta G4 |
| D | 4, kit 32 vCPU | `f2-short-run/` | niente; lo fa il thread della tabella di marcia, la corsa aspetta il sì |

## Failure modes
| Guasto | Come si vede |
| --- | --- |
| Due thread fanno lo stesso kit Q1 | il lavoro 4 non si apre in un thread nuovo |
| Il programma corto è ancora troppo lungo | primo passo del lavoro 1, prima del codice |
| Il compilatore rifiuta le memorie | difetto noto, scritto nelle trappole |
| Il banco non trova dove attaccare gli agenti | primo passo del lavoro 3 |

## Outside voice
Giro 1: 0 critici, 2 alti, 4 medi, 7 bassi (`02-revisore-esterno.md`). Giro 2: 0, 3, 5, 4 (`03-revisore-esterno-giro2.md`). Tutti controllati sui file e corretti. Giro 3: 0, 0, 2, 4, pulito (`04-revisore-esterno-giro3.md`). Giro 4: 0, 0, 2, 6, pulito (`05-revisore-esterno-giro4.md`). Poi controllo automatico con `check_paths.py`.

## Tasks
- [ ] T1 (P1): il coordinatore apre i lavori 1, 2 e 3 con i testi pronti.
- [ ] T2 (P1): Mirco risponde alla scheda sulle 32 vCPU; il thread della tabella di marcia fa il lavoro 4.
- [ ] T3 (P2): rifare questo controllo il 26/12, dopo la raccolta della sintesi, e a ogni lavoro che chiude.

## GSTACK REVIEW REPORT
| Review | Runs | Status | Findings |
| --- | --- | --- | --- |
| Eng Review | 1 | CLEAR | fatta a mano, script non installati |
| Outside Voice (Claude) | 4 | CLEAR | 0 critici in tutto, 5 alti corretti, ultimi due giri puliti |
| CEO, Design, DX Review | 0 | non servono qui | nessun cambio di prodotto o di pagine |

**VERDICT:** ENG CLEARED, i lavori 1, 2 e 3 possono partire in thread nuovi.

NO UNRESOLVED DECISIONS
