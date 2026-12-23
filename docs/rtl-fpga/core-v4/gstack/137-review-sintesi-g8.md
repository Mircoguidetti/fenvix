# Sintesi di prova, giro 8: gstack `review` completa, `--all-specialists` (23/12/2026)

**Esito: PULITO** (0 CRITICI, 0 ALTI, 0 MEDI), 2 BASSI. Istanza di Claude nuova, specialisti fatti uno per uno, `e4584ddb..d4a04250`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: tutte le prove della cartella in forma corta; 24 guasti suoi in regola, rapporti e consegna; CL 2 × 2 rifatta con Yosys; somme e costi.
- NON verificato: Vivado e AWS veri; liste intere. Della skill non letti: `greptile-triage.md`, `TODOS-format.md`, `system-functional.md`, parte di `design-checklist.md`.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| B1 | `regola.py` non accetta `host=?`, che i rapporti possono stampare | accettato, e detto nella risposta |
| B2 | 5 guasti suoi non presi: le tre ricerche dell'host nei rapporti, due confronti in `regola.py` | controlli e casi nuovi: rifatti i 5 guasti, 5 presi |

Sospetto: il clock vero guarda solo il setup; l'hold sta in `FNX|tempi_tutto`.
