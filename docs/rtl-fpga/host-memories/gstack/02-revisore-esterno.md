# Piano, giro 1: revisore esterno (28/12/2026)

Un'altra istanza di Claude (Codex non è installato), con solo i file e la domanda. **0 critici, 2 alti, 1 medio: NON PULITO.**
Ha applicato i cambi del piano a una copia: 109 programmi 104/105 con immagini, pezzi e derivati sul modello C++, 0 differenze dal modello Python. Nessun errore nel codice proposto.

| Voto | Rilievo provato | Che cosa è cambiato |
| --- | --- | --- |
| ALTO | la prova finale con 2 FPGA e con 105 non si compila così; pezzi su due FPGA impossibili (12 divisioni a caso: sempre 20 e 0) | come nel giro di gstack |
| ALTO | 105 con registri derivati non era coperto: 348 programmi `isa` 5, 0 con derivati; un guasto messo lì (niente ricalcolo con la corsia) non si vedeva | la prova 3 usa anche circuiti con letture anticipate, li conta e ne vuole un minimo; il guasto è nella prova 6 |
| MEDIO | `runtime-host/tests/run_tests.py:1610` vuole il rifiuto di 105 | nella prova 7 |
