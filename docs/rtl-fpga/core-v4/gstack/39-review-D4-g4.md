# Conti D4 e ISA 4.1, giro 4: gstack `review` (22/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 0 MEDI, 5 BASSI. Skill gstack 1.113.1.0, "full review" con `--all-specialists`, istanza di Claude separata, su
`5ce5786d..b67355f5`. Questo file riassume il suo
rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: A e C uguali a una sua simulazione a eventi; 400 casi a caso con i valori misurati, 0 differenze fra python e awk; 35 guasti su 39 visti nel python
  e 9 su 9 nell'awk; `scambio_oggi.py` rifatto con Verilator, stessa uscita; nessuna regola del contratto cambiata.
- NON verificato: area, clock, q, d, giorni, catena e scambi di lr10.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| 1 | la preparazione contata due volte nella strada B (4 cicli) | tolta; 51,8 diventa 51,9 kHz |
| 2 | la catena non conta la `XRCV` | 14 cicli in più nella v4; 1,44 diventa 1,43 |
| 3 | il comando con i valori misurati accetta numeri impossibili | controlla quanti sono e gli intervalli; la catena vale sempre |
| 4 | passi di consegna sbagliati per B senza A2 | corretti, stessa uscita |
| 5 | fonte del prezzo: `PIANO-v4.md` §6 e non §7 | corretta |
