# Sintesi di prova, giro 7: gstack `plan-eng-review` (23/12/2026)

**Esito: PULITO** (0 CRITICI, 0 ALTI), 1 MEDIO, 1 BASSO. Istanza di Claude nuova, su `10c44f19`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: ogni coppia di pezzi contata "oggi", letta nei due core e misurata con Yosys; consegna, anello e caricatore a mano; regola, rapporti, comandi AWS, costi; 29 casi del core e 13 della CL.
- NON verificato: Vivado e AWS veri; liste intere; area 8 × 8.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | con i numeri di Yosys (0,4 ns) `regola.py` dice "v4" e non nomina la porta dell'host, che è il pezzo più lento della v4 (7,99 ns contro 6,97) | `host=` nella riga della regola, chiesto da `regola.py`, che dice sempre il clock vero e chi lo ferma; scritto nel piano §4 e in `LEGGIMI.md` |
| B1 | "170 guasti" nella tabella di §3, sono 171 | corretto |

Sospetto: se i 60 minuti dei rapporti finiscono e una classe manca fra i 20.000 arrivi, il conto non si fa.
