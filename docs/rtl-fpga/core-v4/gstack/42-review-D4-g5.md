# Conti D4 e ISA 4.1, giro 5: gstack `review` (22/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 0 MEDI, 2 BASSI. Skill gstack 1.113.1.0, "full review" con `--all-specialists`, istanza di Claude separata, su
`5ce5786d..3a6ed493`. Questo file riassume il suo
rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: python e awk uguali anche su 600 casi con i valori misurati; 492 guasti nel python, 448 visti, gli altri senza effetto; formule rilette contro i due
  contratti; `scambio_oggi.py` rifatto in Verilator; nessuna regola del contratto cambiata.
- NON verificato: clock, area, q, d, giorni.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| 1 | R stampata 0,950 con scelta B (vera 0,94955) | stampa troncata, non arrotondata |
| 2 | "non ci sono pause" è troppo netto: nel primo periodo di una corsa ce ne sono | corretto in ISA §9 |
