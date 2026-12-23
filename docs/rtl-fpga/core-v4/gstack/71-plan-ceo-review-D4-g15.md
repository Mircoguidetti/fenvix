# Confronto D4, giro 15: gstack `plan-ceo-review` (23/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 1 MEDIO, 3 BASSI. Skill gstack 1.113.1.0, istanza di Claude separata; sezione 11 saltata (nessuna interfaccia), voce esterna della skill non lanciata (c'è il revisore esterno, `73`), su `0ea9836b`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: `prova_casi.sh`, formule riscritte (400 casi uguali), 40.000 procedure complete simulate, tabelle e somme.
- NON verificato: misure sull'RTL, compilazioni, clock e area, giorni.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | fra le soluzioni manca O8 con 320 core: a 225 MHz a 80 core la v4 fa 0,97-0,99, a 96 core 1,02-1,07, con 3-4 giorni invece di 14 | aggiunto; i casi a 96 valgono solo con O8 fatto |
| B1 | l'ordine "non prima dello 0 %" è uguale a quello "per B" | tolto: 24 ordini, 48 programmi |
| B2 | due compilazioni insieme arrivano all'82-84 % della memoria, il limite è 80 % | una alla volta, circa 11 ore |
| B3 | gli ordini scelti con 1.699 cicli possono non essere i migliori con la crescita vera (0,85 % dei casi) | si riscelgono dopo la misura |
