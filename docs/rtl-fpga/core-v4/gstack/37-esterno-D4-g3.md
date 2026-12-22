# Confronto D4 e ISA 4.1, giro 3: revisore esterno (22/12/2026)

**Esito: NON PULITO.** 0 critici, 1 alto, 2 medi, 2 bassi. Un'altra istanza di Claude, con solo i file e la domanda, su `f1a05c43`. Questo file riassume il suo
rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: X, tabella di R, tetto, giorni, euro, BRAM rifatti a parte; citazioni aperte; nessun errore nel contratto.
- NON verificato: corse RTL non rilanciate; clock, area, giorni, catena su lr10.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| A1 ALTO | come 35-A1, con il compilatore di prova del repository; la catena c'è nei chip veri (`sovrapposizione/RISULTATO.md`, 57 istruzioni) | come 35-A1 |
| M1 | come 35-M1 | come 35-M1 |
| M2 | come 35-M2 | come 35-M2 |
| B1, B2 | intervallo di q; costo della sintesi e giorni persi | corretti |
