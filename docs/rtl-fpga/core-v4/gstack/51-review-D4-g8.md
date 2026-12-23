# Conti D4 e ISA 4.1, giro 8: gstack `review` (22/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 1 MEDIO, 2 BASSI. Skill gstack 1.113.1.0, "full review" con `--all-specialists`, istanza di Claude separata, su
`5ce5786d..a99f0046`. Questo file riassume il suo
rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: 1.500 casi a caso uguali fra python, awk e un terzo programma suo; `scambio_oggi.py` rifatto; nessuna regola del contratto cambiata.
- NON verificato: area, clock, q, d, giorni.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | come 50-M2: con -3 % scritto come 0 la scelta può cambiare | come 50-M2 |
| B1 | `prova_casi.sh` non vede 6 guasti nella scelta su 55 | casi vicini alle soglie aggiunti |
| B2 | come 50-M3 | come 50-M3 |
