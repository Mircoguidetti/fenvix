# Confronto D4, giro 10: gstack `plan-ceo-review` (22/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 1 MEDIO, 2 BASSI. Skill gstack 1.113.1.0, istanza di Claude separata; sezione 11 saltata (nessuna interfaccia), voce esterna della skill non lanciata (c'è il revisore esterno, `58`), su `3df57df0`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: `prova_casi.sh`, modello rifatto a parte, tabelle, giorni, soldi, area, procedura di §6, piano B.
- NON verificato: clock e area veri, q e d, lr10, 8 FPGA, giorni; la crescita vera di VCPL sul 64 core.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | il passo 3 non misura quanto le regole della v4 allungano il programma; 28 è la media, sul Rocket piccolo un core ne riceve 30 contro 5,9 di media | misurato (`conti-d4/xrcv.txt`), conti rifatti, passo 3 lo misura |
| B1 | 1,56-1,69 contro A su lr10 pesante non è il massimo: 1,58-1,79 | corretto e stampato dai programmi |
| B2 | due cicli in volo valgono solo se il banco non interviene a ogni ciclo | scritto in §1 |
