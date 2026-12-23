# Confronto D4, giro 3: gstack `plan-ceo-review` (22/12/2026)

**Esito: NON PULITO.** 0 CRITICI, 1 ALTO, 3 MEDI, 3 BASSI. Skill gstack 1.113.1.0, istanza di Claude separata, su `f1a05c43`. Questo file riassume il suo
rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: programmi e tabelle uguali; giorni, euro, BRAM; l'ordine "sintesi prima del compilatore" e la raccomandazione reggono.
- NON verificato: area, clock, q, d, catena su lr10, stato della sintesi in corso.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| A1 ALTO | due cicli in volo: i conti dividono lo scambio per 2, ma `ISA-v4.md` §5.4 non lo permette. 100 programmi con un anello fra FPGA: periodo mai sotto quello con V = 1 | periodo mai sotto catena + L + X nei due programmi; 1,71-2,01 diventa 1,44 e il caso senza A2 non arriva |
| M1 | la regola può dare due risposte (94 % e VCPL che cresce; clock bassi) | una regola sola, R, ricalcolata sempre con i valori misurati |
| M2 | "al peggio perde il 5 %" vale solo per lr10 | scritti anche 8 % e 12 % |
| M3 | la riga di lr10 nasconde q 100 % | scritto l'intervallo intero |
| B1-B3 | tetto della sintesi 20 €, 3 giorni e non 2, "clock" non definito | corretti |
