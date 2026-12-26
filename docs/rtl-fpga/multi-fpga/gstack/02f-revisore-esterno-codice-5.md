# Revisore esterno, giro 5 sul modo nuovo di scegliere le scadenze: 26/12/2026

Un'altra istanza di Claude, nuova: solo i file e la domanda. **Esito: "non pulito", 0 critici, 1 alto, 4 medi, 3 bassi.** Nessun programma sbagliato e nessun ciclo troppo corto; l'alto è nella tabella dei risultati, non nel compilatore.

| Voto | Rilievo | Che cosa ho fatto |
| --- | --- | --- |
| ALTO | la tabella applica la regola 2 anche se una delle 4 divisioni manca del tutto, senza dirlo | elenco fisso delle 4 divisioni: se una manca non c'è scelta; prova e guasto |
| MEDIO | l'avviso "più di un compilatore" guarda solo i programmi con la corsia; la prova della tabella non vede uno scambio mescolato né un altro numero di Verilator | guarda tutti; 4 guasti nuovi, tutti visti |
| MEDIO | quando una coda è piena il ciclo si allunga fino al 6% più del necessario | bisezione: 2.292 invece di 2.296 sul caso 14, e un guasto |
| MEDIO | con un limite di registri finto (3 invece di 256) un chip su 500 ora è rifiutato e prima no | **non corretto, voluto:** succede nei due sensi, uno per parte, e con i 256 registri veri non c'è nessuna differenza. Il compilatore prova già da 7 scadenze a nessuna |
| MEDIO | in `03` mancava che il primo giro sceglie `words-2` | scritto |
| BASSO | "le dipendenze sono sempre rispettate" è vero solo con una scadenza per parola | frase corretta |
| BASSO | un'ora sbagliata in `03` | corretta |
| BASSO | non ha riprodotto il motivo della finestra più lunga in `six_more` | i casi 1201 e 1733 di `random` lo mostrano: l'attesa dell'avvio passa da una FPGA all'altra e finisce al nono ciclo, poi zero pause fino al trentesimo (MISURATO) |

Controllato da lui e giusto: 1.260 chip contro il compilatore di prima (596 più corti, 538 uguali, 50 più lunghi, somma −2,6%), 749 contro quello del primo giro, i numeri di lr10 uguali ai file, 119 programmi con zero pause.
