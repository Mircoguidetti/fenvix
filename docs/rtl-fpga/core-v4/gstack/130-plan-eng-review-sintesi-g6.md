# Sintesi di prova, giro 6: gstack `plan-eng-review` (23/12/2026)

**Esito: PULITO** (0 CRITICI, 0 ALTI), 2 MEDI, 2 BASSI. Istanza di Claude nuova, su `4f28b495`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: D4 riscritta e confrontata su 200.000 casi; tutta la tabella delle classi; percorsi rifatti con Yosys sulle due CL 2 × 2; comandi AWS e costi; 44 casi del core, 84 della CL.
- NON verificato: Vivado e AWS veri; liste intere; tempi su GitHub Actions (STIMATI).

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | `regola.py 240 195 250 240 comune` dice v4 senza avviso: la v4 costruita va a 195, i pezzi di oggi da soli a 240 | "incerto" se i pezzi di oggi vanno, dentro la v4, meno del 95 % di P10 |
| M2 | stato → emissione, stato → errori e stadi → errori contano "oggi", ma nella v4 hanno logica in più (10 livelli contro 8, 9 contro 7) | contano "solo v4" |
| B1 | manca l'avviso quando P10 è fermo nel buffer degli `XSEND` | c'è, anche per la porta dell'host |
| B2 | "il core è cambiato una volta": due | frase corretta |

Sospetti: gli errori dei 64 core arrivano a un registro solo; il percorso dall'host può prendersi lo sforzo di Vivado; la risposta di `ROUTED_FULLY` con la shell di AWS non si può provare qui.
