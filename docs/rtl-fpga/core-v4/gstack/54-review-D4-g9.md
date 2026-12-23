# Confronto D4, giro 9: gstack `review` completa, `--all-specialists` (22/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 0 MEDI, 4 BASSI. Skill gstack 1.113.1.0, istanza di Claude separata, specialisti fatti uno per uno, su `690b2d24`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: 8.000 casi a caso contro un terzo conto, 0 differenze; 12 guasti mirati visti su 12; `scambio_oggi.py` rifatto; ISA 4.1 senza regole cambiate.
- NON verificato: clock, area, giorni, q e d veri, LUT e URAM di §5 dalle fonti, awk diversi da mawk.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| B1 | 34 `XRCV` a 266 core cambiano 2 dei 39 casi vicini alla soglia | commento corretto |
| B2 | prendere la distanza più alta è prudente e non è scritto (simulato: 6.342 cicli veri, 7.236 della formula) | scritto |
| B3 | quattro numeri della carta non stanno in `risultato.txt` (rifatti: giusti) | stampati dai due programmi |
| B4 | parametro morto in `c2` | tolto |
