# Sintesi di prova, giro 26, l'ultimo: revisore esterno (23/12/2026)

**Esito: PULITO** (0 CRITICI, 0 ALTI, 0 MEDI), 2 BASSI. Istanza di Claude nuova, solo file e domanda, su `5bc93213`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: 60 corse buone dalla macchina a `regola.py`: 0 fermate, 0 passi sbagliati; `costo.py` e `costo.awk` concordano; tempi, freni, terminazione e tabella letti senza errori.
- NON verificato: AWS e Vivado veri; le tre prove lunghe.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| B1 | righe già raccolte da un'altra regione: dice "perse" | dice dove sono; il LEGGIMI chiede la stessa regione del lancio |
| B2 | con due macchine accese ne spegne una sola | quella ancora accesa viene prima, anche se è la più vecchia |

Sospetto non provato: su un circuito buono dentro la shell di AWS, Vivado potrebbe dire "non collegato tutto". Il LEGGIMI ora chiede di guardare le righe dell'instradamento prima di rifare qualcosa.
