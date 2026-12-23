# Confronto D4, giro 17: gstack `plan-ceo-review` (23/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 1 MEDIO, 2 BASSI. Skill gstack 1.113.1.0, istanza di Claude separata; sezione 11 saltata (nessuna interfaccia), voce esterna della skill non lanciata (c'è il revisore esterno, `79`), su `9f6d937e`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: `prova_casi.sh`, formule riscritte (3.000 casi uguali), tabelle, 400 procedure complete simulate.
- NON verificato: misure sull'RTL, compilazioni, clock e area, giorni.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | il passo 5 non dice cosa fare se con il clock vero il margine scende sotto 1 (a 220 MHz 0,95, con O8 a 320 core 1,01) | non si va avanti con le 30: valgono di nuovo le regole del passo 4 sull'obiettivo e decide Mirco |
| B1 | O8 nel core c'è già come parametro (`SENZA_MEM`) ed è già approvato | 2,5-3 giorni; Mirco decide solo quando |
| B2 | "due cicli in volo" mai spiegato | aggiunto fra le parole |
