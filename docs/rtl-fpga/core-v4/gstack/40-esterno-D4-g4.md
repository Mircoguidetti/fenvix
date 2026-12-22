# Confronto D4 e ISA 4.1, giro 4: revisore esterno (22/12/2026)

**Esito: PULITO.** 0 critici, 0 alti, 2 medi, 2 bassi. Un'altra istanza di Claude, con solo i file e la domanda, su `b67355f5`. Questo file riassume il suo
rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: R, margini, due cicli in volo e caso senza A2 rifatti con un programma suo; citazioni aperte; nessun errore nel contratto.
- NON verificato: corse RTL non rilanciate; clock, area, giorni, q, d.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | se la v4 è lenta in un pezzo che B riusa, anche B lo è (230 e 250 MHz: R 0,944; 230 e 230: 0,998) | clock di B definito nel passo 4 |
| M2 | la crescita di VCPL dell'ordine degli invii pesa anche su B, ma il conto la metteva solo sulla v4 | due crescite separate nel comando e nel passo 3 |
| B1 | come 38-B1 | come 38-B1 |
| B2 | la catena è la media di due tratti (77 e 37 istruzioni) | scritto in §2 con l'effetto: al massimo 0,05 su R |
