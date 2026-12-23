# Conti D4 e ISA 4.1, giro 7: gstack `review` (22/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 1 MEDIO, 3 BASSI. Skill gstack 1.113.1.0, "full review" con `--all-specialists`, istanza di Claude separata, su
`5ce5786d..ca154262`. Questo file riassume il suo
rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: 3.000 casi a caso uguali fra python, awk e una terza versione sua; 570 guasti nel python, 518 visti; nessuna regola del contratto cambiata.
- NON verificato: area, clock, giorni, stime di partenza.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | come 47-B1 | come 47-B1 |
| B1 | il messaggio tace che B arriva all'obiettivo | aggiunto |
| B2 | a 266 core le `XRCV` sono 34 e non 28: nessuna scelta cambia | scritto accanto al numero |
| B3 | il confronto con i 6 numeri non è salvato | `prova_casi.sh` e `casi.txt` |
