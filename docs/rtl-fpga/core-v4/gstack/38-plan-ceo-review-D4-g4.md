# Confronto D4, giro 4: gstack `plan-ceo-review` (22/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 3 MEDI, 2 BASSI. Skill gstack 1.113.1.0, istanza di Claude separata, su `b67355f5`. Questo file riassume il suo
rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: conti, tabelle, giorni, euro; la domanda a Mirco segue dai numeri; la regola dà sempre una risposta.
- NON verificato: clock, area, q, d, giorni, catena su lr10.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | R può scegliere una strada che non arriva all'obiettivo, e il controllo viene dopo il compilatore (230 e 250 MHz, q 100: B a 0,86-0,91) | controllo nel passo 4, il comando lo dice |
| M2 | il clock di B non è quello del core di oggi se il percorso peggiore è nel buffer `XSEND` | clock di B definito nel passo 4; riga di §5 corretta |
| M3 | il clock a 64 core è un limite alto per lr10 (72 % delle LUT, 84 % delle BRAM); manca 1 giorno per le URAM | scritto in §2, §4, §5; una sintesi alla taglia di lr10 prima delle 30 |
| B1 | le BRAM di B senza raccolta e consegna | 1.285-1.528 |
| B2 | "3×" non spiegato | spiegato in "Le parole" |
