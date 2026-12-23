# Sintesi di prova, giro 8: gstack `plan-eng-review` (23/12/2026)

**Esito: PULITO** (0 CRITICI, 0 ALTI, 0 MEDI), 3 BASSI. Istanza di Claude nuova, su `d4a04250`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: D4 riscritta e confrontata su 400.000 casi; classi dei percorsi contro i due core; consegna, passo, raccolta e caricatore letti a mano; 30 casi del core e 28 della CL; comandi AWS e costi.
- NON verificato: Vivado e AWS veri; liste intere; area 8 × 8.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| B1 | l'elenco dei registri fermi durante la corsa ne nomina 3 e mancano i due con i percorsi più lunghi | elenco completo nel piano §4 |
| B2 | "v4" con raccolta o consegna lente non dice di correggerle | lo dice |
| B3 | se Vivado non legge il codice il costo è circa 2 €, non 1 | corretto in §7 |

Sospetti: durata delle ricerche di Vivado; il rumore di una corsa sola non è misurato, quindi 93-97 % va letto con prudenza.
