# Confronto D4, giro 16: gstack `review` completa, `--all-specialists` (23/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 0 MEDI, 2 BASSI. Skill gstack 1.113.1.0, istanza di Claude separata, specialisti fatti uno per uno, su `d3cc85ed`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: terza versione in frazioni esatte (2.500 casi), 80 `dati.txt` cambiati a caso, 8 guasti trovati, 68 conti del caricatore e 2 misure RTL uguali, ISA 4.1.
- NON verificato: compilazioni del Rocket, RTL con 2 e 3 copie, giorni, area e clock.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| B1 | con R esatto al millesimo python e awk possono dare R e scelta diversi (`200 200 3366 10 300 350 4800 -20 300 300 300`) | stessa tolleranza dei margini in tutti e due, caso di prova aggiunto |
| B2 | 6.789 MiB sono 7,1 GB, non 6,8 | corretto |
