# plan-eng-review: che cosa sblocca la chiusura della traduzione dello scambio (24/12/2026)

gstack 1.114.1.0, commit 225af3000430, skill `plan-eng-review`, seguita a mano: script e Codex non installati. Oggetto: `../CONTROLLO-24-12-scambio.md`, ramo al commit 81d57f47.

## Scope
Solo quello che cambia con questa chiusura. Solo lettura. Ambito accettato.

## Architecture
- E1 era una delle due attese di E2; l'altra, la sintesi, resta. Tutto quello che viene dopo E2 resta fermo.
- QK in W è un blocco solo dopo E3. Dentro ci sono pezzi che non usano né il circuito né il clock: comandi AFI, freni, FPGA finte. Si staccano. Il resto (circuito, caricatore) no.
- Il contratto dello scambio vale per v4 e strada B: il lavoro non si butta con nessuno dei due risultati.

## Code quality
Una piattaforma nuova accanto a `exchange_platform.c`: doppione voluto, per non riaprire un lavoro chiuso.

## Tests
Sei prove di chiusura, con guasti messi apposta e SDK finto. Lacuna dichiarata: niente gira su una F2 vera finché Mirco non dice sì.

## Performance
Non si giudica qui: la velocità dello scambio la misura Q2.

## NOT in scope
Lanciare il lavoro, scrivere ai thread, cambiare W, P4 o la tabella di marcia; E2 anticipato sulla sola v4 (P4 lo mette dopo la sintesi).

## What already exists
`fnxs_host.h` (parte host), `exchange_platform.c` (solo FPGA vere), `fake_sdk.*`, banchi in Verilator, comandi AWS con AWS finto. Si riusano.

## Corsie
| Lavoro | Cartella | Aspetta |
| --- | --- | --- |
| Parte gratis di QK | `f2-exchange-prep/` | niente |
| E2, poi E3, K1, H1, resto di QK | dopo | sintesi |

## Failure modes
| Guasto | Come si vede |
| --- | --- |
| La FPGA vera riceve indirizzi vuoti per le finte | prova 3 con l'SDK finto |
| Il file della sintesi si perde con la macchina | comandi AFI provati prima, con AWS finto |
| Mirco dice no alle 20 ore | le FPGA finte sono l'ultimo pezzo |

## Outside voice
Giro 1: 0 critici, 0 alti, 5 medi, 4 bassi, pulito, corretti tutti. Giro 2, un altro revisore: 0, 0, 3, 6, pulito, corretti tutti; poi solo `check_paths.py`. Rapporti in `07-revisore-esterno-scambio.md`.

## Tasks
- [ ] T1 (P2): il coordinatore apre il lavoro con il testo pronto.
- [ ] T2 (P1): rifare il controllo appena arriva il risultato della sintesi.

## GSTACK REVIEW REPORT
| Review | Runs | Status | Findings |
| --- | --- | --- | --- |
| Eng Review | 1 | CLEAR | fatta a mano, script non installati |
| Outside Voice (Claude) | 2 | CLEAR | vedi sopra |
| CEO, Design, DX Review | 0 | non servono qui | nessun cambio di prodotto o di pagine |

**VERDICT:** ENG CLEARED, un lavoro può partire.

NO UNRESOLVED DECISIONS
