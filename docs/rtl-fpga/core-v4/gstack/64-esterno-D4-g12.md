# Confronto D4, giro 12: revisore esterno (23/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 0 MEDI, 3 BASSI. Altra istanza di Claude, nuova, con solo i file e la domanda, su `b296a5fd`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: conti rifatti da capo, 400 casi del comando uguali, 3 misure RTL uguali, a0 a 96 core compilato per le due strade, fonti aperte.
- NON verificato: area e clock, q e d veri, lr10, 8 FPGA, giorni, scambio con 3 e 4 copie sull'RTL.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| B1 | a0 a 96 core esce dagli intervalli: VCPL 4.605 e 4.717, scambio 1.354 e 1.401; R 0,98-0,99 | aggiunto, con a0 a 80 core |
| B2 | lo scambio conta solo le parole lette, 17.216 su 20.165; con tutte cresce di circa 220 cicli, R cambia al più di 0,004 | scritto in §2 |
| B3 | la crescita dello scambio per lr10 è molto prudente: con 2 copie sull'RTL è il 39-59 % di quella contata | scritto in §2; se un margine cade fra 0,92 e 1 si misura con 3 copie prima di decidere |
