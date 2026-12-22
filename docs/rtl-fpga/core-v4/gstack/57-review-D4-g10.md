# Confronto D4, giro 10: gstack `review` completa, `--all-specialists` (22/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 0 MEDI, 5 BASSI. Skill gstack 1.113.1.0, istanza di Claude separata, specialisti fatti uno per uno, su `3df57df0`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: 6.000 casi a caso contro un terzo conto scritto dal contratto, 0 differenze; 1.600 guasti, uno alla volta; `scambio_oggi.py` rifatto; ISA 4.1 senza regole cambiate.
- NON verificato: gawk, clock, area, q, d e lr10 veri, stime in giorni.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| B1 | come B1 di `56` | corretto |
| B2 | "1,10 o più" con la catena lunga vale solo a VCPL uguale | riscritto |
| B3 | l'ordine migliore scelto con un ciclo in volo può nascondere quello che ci arriva con due | regola completata nel passo 4 |
| B4 | con la virgola decimale l'awk tronca in silenzio | rifiuta i campi non numerici |
| B5 | `prova_casi.sh` non prova gli ingressi da rifiutare | aggiunti |
