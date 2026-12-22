# Progetto del core v4, giro 6: revisore esterno (22/12/2026)

**Esito: PULITO.** 0 critici, 0 alti, 1 medio, 1 basso. Un'altra istanza di Claude, con solo i file e la domanda.
Questo file riassume il suo rapporto: voti, prove e correzioni sono le sue.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: progetto e contratto per intero, i moduli principali; memorie, matrice A2 (547, 336, 2.666), X, giorni, soglie di DP rifatti.
- NON verificato: i numeri con la sola fonte in `gstack/`; le corse intere; area e frequenza.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 MEDIO | la fermata non è nel conto dello scambio: con l'X calcolato 22 pause in 12 Vcycle (n = 20, 40, 100); contandola, 0 pause | come 15-M1 |
| B1 | 96 dei 160 casi di `guasti4.py` non passano dal modello del contratto; accesi da lui: 86 validi, 10 saltati | la corsa "senza guasti" li controlla |
