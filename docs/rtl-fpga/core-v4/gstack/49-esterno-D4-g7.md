# Confronto D4 e ISA 4.1, giro 7: revisore esterno (22/12/2026)

**Esito: PULITO.** 0 critici, 0 alti, 1 medio, 1 basso. Un'altra istanza di Claude, con solo i file e la domanda, su `ca154262`. Questo file riassume il suo
rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: tutto rifatto con un simulatore ciclo per ciclo; `scambio_oggi.py` rifatto in Verilator; fonti aperte; nessun errore nel contratto.
- NON verificato: clock, area, q, d, giorni.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | come 47-M1 | come 47-M1 |
| B1 | i numeri senza A2 valgono a 320 core (a 266: A 0,41, B 0,46-0,49) | scritto |
