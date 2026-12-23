# Sintesi di prova, giro 3: gstack `review` completa, `--all-specialists` (23/12/2026)

**Esito: PULITO** (0 CRITICI, 0 ALTI), 1 MEDIO, 2 BASSI. Istanza di Claude nuova, specialisti fatti uno per uno, su `0a96ded8` contro `e4584ddb`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: tutte le prove rifatte (292 e 84 casi, 28 guasti, area identica, comandi AWS, 17 casi della macchina finta); 11 guasti suoi nell'adattatore e 17 nei rapporti.
- NON verificato: Vivado e AWS veri.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | come `121` M1: con P10 il 40 % degli INCERTO della sua griglia ha lo scambio più veloce di "oggi" | come `121` M1 |
| B1 | da emissione a errori la v4 ha un livello in più del core di oggi, ma conta "oggi" | conta "solo v4" |
| B2 | la prova non vede `-hold` al posto di `-setup`, una partenza `altro`, `SRL*` tolto dal filtro | il Vivado finto applica il filtro e rifiuta le ricerche sbagliate; i tre guasti sono presi |
| sospetto | la regola su un DCP non instradato | come `123` M2 |
