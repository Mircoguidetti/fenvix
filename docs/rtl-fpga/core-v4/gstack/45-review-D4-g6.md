# Conti D4 e ISA 4.1, giro 6: gstack `review` (22/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 0 MEDI, 3 BASSI. Skill gstack 1.113.1.0, "full review" con `--all-specialists`, istanza di Claude separata, su
`5ce5786d..fc1c7b24`. Questo file riassume il suo
rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: 5.200 casi a caso uguali fra python e awk; 29 guasti su 29 visti nel python e 10 su 13 nell'awk (uno equivalente); `scambio_oggi.py` rifatto in
  Verilator; nessuna regola del contratto cambiata.
- NON verificato: area, clock, q, d, giorni.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| B1 | come 44-B1 | come 44-B1 |
| B2 | margini arrotondati accanto a R troncato: "1.00" ma non arriva | troncati anche i margini |
| B3 | ISA r. 6 cita righe vecchie del piano | cita le sezioni |
