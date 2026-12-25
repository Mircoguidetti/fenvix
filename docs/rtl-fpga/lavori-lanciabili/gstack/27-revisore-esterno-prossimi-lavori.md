# Revisore esterno: i prossimi lavori (25/12/2026)

Riassunto di chi ha scritto il documento, non il testo dei revisori. Ogni revisore è un'istanza nuova di Claude, con solo i file e la domanda. Codex non è installato.

## Giro 1: **pulito**, 0 critici, 0 alti, 2 medi, 2 bassi
| Grado | Rilievo provato | Che cosa è cambiato |
| --- | --- | --- |
| MEDIO | i 7 guasti del chip non passano dal convertitore: un filo usato prima della dichiarazione, e una scelta scritta da fuori dal banco (provato con `converti_lr10.py`) | trappola nei paragrafi 2 e 3, stima del lavoro 5 alzata |
| MEDIO | `pk_feasible.sh` si ferma in un container nuovo: manca `venv-o8` con `numpy` | comando nel testo 2 e in testa allo script |
| BASSO | per il Rocket piccolo e P0 servono strumenti che il testo 1 non nominava | aggiunti |
| BASSO | il reset dei core arriva anche dalla shell, non solo da 0x30 | corretto; quel reset dura di più, la decisione resta |

Rifatti da lui, con lo stesso esito: `reset_length.sh`, `backdoor.sh`, `pk_feasible.sh` (stesse impronte). Controllati: nessun file in comune fra i lavori e i rami aperti, nessun workflow che parte da solo, le 12 correzioni di `25-revisore-esterno-orologio.md`, la decisione sul reset.
Non controllati: la generazione intera del guscio a 6 core, la durata di `rifai_g12.sh`, i costi in euro da zero, le pagine web.

## Giro 2, sulle correzioni: **pulito**, 0 critici, 0 alti, 1 medio, 1 basso
| Grado | Rilievo provato | Che cosa è cambiato |
| --- | --- | --- |
| MEDIO | il convertitore rifiuta il chip guasto anche per il contatore `hits`; tolto quello, passa (4 conversioni). E "le stesse righe" non si può chiedere: contengono tempo e memoria | trappola completata nei paragrafi 2 e 3 |
| BASSO | in cima a `prova_g4.sh` non c'è il comando per `pyslang` | comando scritto nel testo 1 |

## Giro 3, breve, sulle due correzioni: **pulito**, 0 critici, 0 alti, 0 medi, 1 basso
| Grado | Rilievo provato | Che cosa è cambiato |
| --- | --- | --- |
| BASSO | nel paragrafo 3 la scelta del guasto come ingresso del chip obbliga a cambiare una riga del banco | riscritto con le parole del revisore; nessun altro giro, perché gli ultimi due hanno trovato solo dettagli |

Dopo il giro 3 è finita la generazione del guscio a 6 core: riuscita, 1579 s (`probes/wrapper.txt`). Nel foglio è cambiata solo quella frase; il confronto con Verilator resta da fare nel lavoro 5.
