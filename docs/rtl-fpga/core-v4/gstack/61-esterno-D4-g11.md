# Confronto D4, giro 11: revisore esterno (22/12/2026)

**Esito: NON PULITO.** 0 CRITICI, 1 ALTO, 0 MEDI, 1 BASSO. Altra istanza di Claude, nuova, con solo i file e la domanda, su `96ffc325`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: conti rifatti, fonti aperte, un programma del Rocket a 64 core ricompilato e il suo scambio provato sull'RTL.
- NON verificato: clock e area, lr10, q e d con gli ordini nuovi, i giorni.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| A1 | con i core veri lo scambio dentro la macchina è 1.373 cicli (v4, al più 192 per core) e 1.533 (B), non 380-787: i margini di lr10 pesante erano troppo belli. La raccomandazione non cambia | rifatto da me: 1.373 e 1.534. Rimedio provato (al più 16 valori di un lotto per core), scambio misurato per ogni programma e per quando partono i valori (`conti-d4/scambio_vero.txt`), conti, carta e contratto rifatti |
| B1 | `xrcv.py` sceglie anche core che non esistono (toro 10 × 10 con 96 core) | solo core occupati |
