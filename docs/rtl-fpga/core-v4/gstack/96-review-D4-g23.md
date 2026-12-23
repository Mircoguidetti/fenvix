# Confronto D4, giro 23: gstack `review` completa, `--all-specialists` (23/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 0 MEDI, 2 BASSI. Istanza di Claude separata, specialisti fatti uno per uno, su `a1dd5b2e`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: 2.500 casi con un terzo conto; 13 guasti messi apposta, 12 presi (il tredicesimo adesso è un caso); RTL vero con 102 core; due misure rifatte uguali; regole del contratto non cambiate.
- NON verificato: compilazioni del Rocket, 3 copie sull'RTL.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| B1 | la fonte citata per la memoria dice che a 80 core il FNX-IR si fa; è a 96 che non si fa | frase corretta |
| B2 | se A2 su lr10 non toglie, `scambio_vero.py` si ferma con un errore e la carta non dice come leggerlo | un rifiuto vuol dire che non ci sta: decide Mirco |
