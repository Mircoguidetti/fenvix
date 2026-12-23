# Confronto D4, giro 10: revisore esterno (22/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 1 MEDIO, 0 BASSI. Altra istanza di Claude, nuova, con solo i file e la domanda, su `3df57df0`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: conti rifatti con una simulazione sua, 39 casi su 39 uguali; fonti aperte una per una; Rocket a 64 core ricompilato con le `XRCV` nel calendario.
- NON verificato: clock e area, lr10, q e d con gli ordini nuovi, i giorni; scambio dentro la macchina letto dai file.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | le `XRCV` costano più di 28 cicli: VCPL 4.605 → 4.799 (+4,2 %) e 5.040 → 5.182 (+2,8 %); il core più carico ne ha fino a 650 e la cassetta ha 256 posti. R cambia di circa 0,01 | misurato con `conti-d4/xrcv.py`, che ridà lo stesso 4.799, e con il rimedio (al più 192 per core); conti, carta e contratto rifatti |
