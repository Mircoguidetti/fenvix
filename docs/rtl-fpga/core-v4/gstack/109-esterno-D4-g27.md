# Confronto D4, giro 27: revisore esterno (23/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 3 MEDI, 3 BASSI. Istanza di Claude nuova, solo file e domanda, su `cfae89f6`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: consegna della B rifatta FPGA per FPGA; regola di §5 caso per caso.
- NON verificato: calendari rifatti, clock, giorni.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | §1 diceva "se non resta più veloce", §5 dice 95 % | §1 dice 95 % e cosa si accetta |
| M2 | come `107` M1 | come `107` M1 |
| M3 | come `107` B1 | corretto |
| B1 | "dall'host non basta" vale solo per la A | scritto |
| B2 | rifare la soglia con `lr10_vero.py` conta due volte le `XRCV` | formula scritta in §5 |
| B3 | come `107` M2 | come `107` M2 |
