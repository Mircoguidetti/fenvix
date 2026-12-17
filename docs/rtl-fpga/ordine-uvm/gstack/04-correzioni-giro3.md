# plan-eng-review sulle correzioni del giro 3 (17/12/2026)

Skill: gstack `plan-eng-review` 1.111.7.0, bersaglio C. Revisore esterno giro 3 (istanza nuova): **PULITO**, 0 CRITICO,
0 ALTO, 0 MEDIO, 1 BASSO: l'estremo basso del rimedio (6 h di U5, 9 h con U4) era un conto a mano. Correzione:
`margine.py` e `margine.awk` stampano l'intervallo intero ("U5 6.00-13.33 h; con U4 9.00-18.33 h"), stesso
risultato nei due programmi; il testo del piano (6-13,3 h, 9-18,3 h) non cambia. Esito skill: 0 CRITICO, 0 ALTO.
Correzione a un revisore nuovo (giro 4).

Revisore esterno giro 4 (istanza nuova): **PULITO**, 0 rilievi. Giri in tutto: 4 (giro 1: 2 MEDIO, 2 BASSO; giro 2: 2 BASSO; giro 3: 1 BASSO; giro 4: 0). Tutti corretti.
