# Confronto D4, giro 5: gstack `plan-ceo-review` (22/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 4 MEDI, 2 BASSI. Skill gstack 1.113.1.0, istanza di Claude separata, su `3a6ed493`. Questo file riassume il suo
rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: conti, tabelle, giorni, euro, fonti; la domanda a Mirco regge.
- NON verificato: area, clock, q, d, giorni; stato della sintesi in corso.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | la sintesi in corso stampa solo il percorso peggiore (`rapporti.tcl` r. 69 e 79): se è nel buffer `XSEND`, il clock di B manca | rapporti pezzo per pezzo nel passo 1; cosa si usa se il dato manca |
| M2 | il passo 5 può ribaltare la scelta confrontando clock di taglie diverse | al passo 5 solo il controllo dell'obiettivo |
| M3 | il comando può dire "v4" quando B arriva e la v4 solo con due cicli in volo (`250 250 70 0 0 5`) | lo scrive, e in quel caso decide Mirco |
| M4 | "chiede meno al compilatore" contro 10 giorni e 6 | motivo riscritto, con gli 11 giorni in più |
| B1, B2 | i 75 € possono finire prima delle 5 sintesi; manca la data | scritti |
