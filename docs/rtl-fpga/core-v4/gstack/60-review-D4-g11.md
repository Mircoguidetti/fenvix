# Confronto D4, giro 11: gstack `review` completa, `--all-specialists` (22/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 1 MEDIO, 4 BASSI. Skill gstack 1.113.1.0, istanza di Claude separata, specialisti fatti uno per uno, su `96ffc325`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: conti contro un terzo modo, guasti, `xrcv.py` riletto e rifatto in parte, scambio con i core veri.
- NON verificato: clock, area, q, d e lr10 veri, stime in giorni.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | lo scambio 380-787 usa core di arrivo a caso (`scambio_a2.py`); con quelli veri, tetto 192 per core, 639-975 passi di consegna, 568 cicli sull'RTL con gli `XSEND` sparsi e 1.267 tutti insieme | come A1 di `61` |
| B1 | `xrcv.py` riconosce le FPGA dal solo VCPL | ora dai nomi dei valori |
| B2 | "in media 28 per core" non è la media misurata (22,6-24,2 a 96 core, 27 a 80) | frase tolta |
| B3 | `xrcv.py prova` non vede una `XRCV` che manca | ora il programma finito si controlla parola per parola |
| B4 | "circa 10 ore" vale solo con due compilazioni alla volta | scritto; ora sono 60 |
