# Sintesi di prova, giro 2: revisore esterno (23/12/2026)

**Esito: NON PULITO.** 0 CRITICI, 1 ALTO, 0 MEDI, 2 BASSI. Istanza di Claude nuova, solo file e domanda, su `cc6515b2`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: 292 e 84 casi, 11 guasti, rapporti, comandi AWS, area di tre pezzi, opzioni e proprietà di Vivado nella documentazione AMD, conti del piano.
- NON verificato: Vivado vero; gli altri 14 guasti; le 1.680 BRAM libere.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| A1 | O preso dalla porta dell'host: `regola.py 175 230 180` dà V4, senza dà SOTTO | come `118` A1 |
| B1 | il reset non basta a Vivado per non fare una memoria a scorrimento (UG1387) | `shreg_extract = "no"` anche nel passo, frase corretta |
| B2 | `sorgenti.txt` nomina un file che non c'è | corretto |
