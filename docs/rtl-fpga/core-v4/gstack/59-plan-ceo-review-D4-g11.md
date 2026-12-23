# Confronto D4, giro 11: gstack `plan-ceo-review` (22/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 2 MEDI, 1 BASSO. Skill gstack 1.113.1.0, istanza di Claude separata; sezione 11 saltata (nessuna interfaccia), voce esterna della skill non lanciata (c'è il revisore esterno, `61`), su `96ffc325`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: procedura di §6 eseguita con casi suoi, tabelle, giorni, soldi, piano B.
- NON verificato: clock e area veri, q e d, lr10, 8 FPGA, giorni.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | passo 4: "se nessun ordine arriva a 1, quello con due cicli" può calcolare R con l'ordine sbagliato (clock 235 e 250, B 4.980 al 90 %; ordini v4 5.149/90 contro 5.250/70: R 0,940 o 1,040) | R si legge sempre con un ciclo in volo; il margine con due si legge a parte |
| M2 | si leggono i registri della rete ma nessuna regola dice cosa fare sopra 256; "rimedio provato" è troppo | regola nel passo 4; piano B già misurato: banco della rete da 512, 0 BRAM e 536 LUT in più per core (`n4-memoria/BANCO-DIVISO.md`) |
| B1 | i registri che servono con due cicli in volo non sono noti | scritto in §2 |
