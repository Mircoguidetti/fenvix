# Revisori esterni sui risultati (26/12)
**Skill `review` di gstack** (commit `759ed42`), seguita a mano su tutta la modifica: conti rifatti da `results/runs.txt`, regole confrontate con `PIANO.md`, ricerca di segreti nella modifica (nessuno), nessun file di altri lavori toccato.

## Giro 1: 0 critici, 0 alti, 3 medi, 4 bassi. Pulito
Un'altra istanza di Claude, con solo i file e le domande. Ha rifatto tutti i conti con un suo programma: stessi cicli, stesse mediane, regole applicate come scritte, ogni programma contato è stato confrontato con il chip.

| Voto | Rilievo provato | Che cosa si è fatto |
| --- | --- | --- |
| MEDIO | "tenere il più corto fra più programmi" era dato come da provare, ma i dati dei semi 1-6 rispondono già: +1,4% | scritto, e tolto dai passi da provare |
| MEDIO | "a una divisione pari serve molto, a `words-1` poco" vale per il calcolo, non per i cicli | tolto |
| MEDIO | non diceva che il circuito della corsia non esiste ancora e che il core a 5 stadi non è sintetizzato | scritto, anche in cima |
| BASSO | 2.064/1.999 fa +3,3%, non +3,2% | corretto |
| BASSO | le misure vecchie di `words-1` vengono da un compilatore precedente | scritto quali |
| BASSO | "non è il numero di parole" non vale per `even-1-0.03` | corretto |
| BASSO | senza corsia non è sempre la stessa FPGA la più lenta | corretto |

## Giro 2, sulle correzioni: 0 critici, 0 alti, 2 medi, 1 basso. Pulito
| Voto | Rilievo provato | Che cosa si è fatto |
| --- | --- | --- |
| MEDIO | "il programma più corto mai fatto": un altro lavoro ne ha uno da 1.856 cicli, con istruzioni nuove del core | scritto "con le istruzioni di oggi" |
| MEDIO | il circuito della corsia ora c'è, e lì lo scambio arriva a 2.240 cicli | scritto, anche in cima: conta per il guadagno |
| BASSO | "la più lenta è sempre la 1" e gli intervalli valgono sui semi 1-6 con la corsia | scritto |

## Giro 3, sulle correzioni: 0 critici, 0 alti, 0 medi, 2 bassi. Pulito
Due frasi in cima da precisare: "più veloce in tutte le otto prove" vale con lo scambio 1.919, e i guadagni con lo scambio 2.700 sono mediane. Corrette come proposto dal revisore. Restano solo dettagli di parole, quindi non si fa un altro giro uguale.
