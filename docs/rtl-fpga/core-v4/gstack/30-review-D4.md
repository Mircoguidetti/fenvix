# Conti D4 e ISA 4.1, giro 1: gstack `review` (22/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 2 MEDI, 4 BASSI. Skill gstack 1.113.1.0, "full review" con `--all-specialists`, istanza di Claude separata, su
`5ce5786d..a5b8bff4`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: i due programmi uguali, 9 guasti su 11 visti (gli altri due sotto l'arrotondamento); ingressi uguali alle fonti; nessuna regola del contratto
  cambiata; prove sull'RTL v4 con 12 × 8 core e 8 FPGA.
- NON verificato: giorni, area, clock, FNX-IR di lr10.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| 1 MEDIO | i conti mettono la scadenza a 0 senza dirlo; sull'RTL, con scadenze tardi, lo scambio è tutto nascosto anche con l'ultimo `XSEND` al 100 % (0 pause) | d è un ingresso dei conti e della misura; "mai" tolto |
| 2 MEDIO | §1 indica l'X del caricatore, §9 ne usa uno più piccolo | tutti e due in §9 e nel confronto |
| 3 | lr10 con `XSEND` sparsi: raccolta di 4.281-4.792 passi, rifiutata | scritto in §2 |
| 4 | "% del periodo" è % di VCPL | corretto |
| 5 | `conti_v4.py` fa ancora i conti vecchi | scritto in §15 dell'ISA (quella cartella non si tocca) |
| 6 | punto di §13 già chiuso | chiuso |
