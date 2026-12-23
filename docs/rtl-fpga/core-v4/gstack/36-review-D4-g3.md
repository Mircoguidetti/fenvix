# Conti D4 e ISA 4.1, giro 3: gstack `review` (22/12/2026)

**Esito: NON PULITO.** 0 CRITICI, 1 ALTO, 2 MEDI, 3 BASSI. Skill gstack 1.113.1.0, "full review" con `--all-specialists`, istanza di Claude separata, su
`5ce5786d..f1a05c43`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: python = awk = `risultato.txt`; 400 guasti nel Python, 32 non visti (equivalenti o sotto l'arrotondamento); ingressi uguali alle fonti;
  `scambio_oggi.py` rifatto, stessa uscita; nessuna regola del contratto cambiata.
- NON verificato: area, clock, q, d, catena sul 64 core, giorni.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| A1 ALTO | come 35-A1; sul modello v4, con un anello, VCPL minimo 225 con V = 1 e con V = 2 | come 35-A1 |
| M1 | come 35-M1 | come 35-M1 |
| M2 | come 35-M2 | come 35-M2 |
| B1 | senza A2 si usa il VCPL di A2 | scritto in §3 e nell'uscita |
| B2 | `LEGGIMI.md` di isa-v4 dice ancora "i conti di §9" | scritto in §15 dell'ISA (quella cartella non si tocca) |
| B3 | `PASSI_OGGI` non decide niente | tolto |
