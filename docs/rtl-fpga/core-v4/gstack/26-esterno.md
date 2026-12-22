# Progetto del core v4, giro 8: revisore esterno (22/12/2026)

**Esito: PULITO.** 0 critici, 0 alti, 1 medio, 4 bassi. Un'altra istanza di Claude, con solo i file e la domanda.
Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: i due documenti contro contratto, codice e risultati; totali, memorie, giorni, matrice di A2, trasporto, soglie di DP, numeri dei chip
  rifatti e giusti; 480 programmi con semi nuovi, 0 errori.
- NON verificato: `gstack/` (non doveva leggerla), corse intere, area, frequenza, stime in giorni.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 MEDIO | lo scambio dentro la macchina con la matrice di A2 arriva a 787-788 cicli (MISURATO sull'RTL), non 588: chi cerca X si fermerebbe troppo presto a 2.500 | rimisurato con un programma nostro, `scambio_a2.py`: 381 sparsi, 787-788 tutti insieme; X da provare fino a 3.150 |
| B1 | "ogni limite dichiarato": tabelle fino a 3.000 passi su 4.096, code fino a 316 su 512 | scritto; numeri rifatti |
| B2 | "periodo lungo quanto L": va da L a L + 8 | corretto |
| B3 | "ogni bit di errore": quella prova copre da 1 a 7, lo 0 è in "comandi in corsa" | corretto |
| B4 | la fermata nella consegna occupa 4 cicli, non 3 | corretto in §2.7 |
