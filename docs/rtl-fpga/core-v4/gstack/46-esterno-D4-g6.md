# Confronto D4 e ISA 4.1, giro 6: revisore esterno (22/12/2026)

**Esito: PULITO.** 0 critici, 0 alti, 1 medio, 2 bassi. Un'altra istanza di Claude, con solo i file e la domanda, su `fc1c7b24`. Questo file riassume il suo
rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: R e margini rifatti con un programma suo; fonti aperte; nessun errore nel contratto.
- NON verificato: clock, area, q e d sul 64 core (provati sul Rocket piccolo), giorni.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | il compilatore di oggi usa i valori ricevuti subito: sul Rocket piccolo d = 0 in 5 casi su 5. Misurata così, d nasconde il vantaggio della v4 | passo 3: ordini fatti apposta per la v4, d lotto per lotto |
| B1 | come 44-M1 | come 44-M1 |
| B2 | per B vale il tratto più lungo della catena (1.078 cicli): 1,30-1,38 e non 1,42 | corretto nei conti |
