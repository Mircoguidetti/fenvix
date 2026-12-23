# Sintesi di prova, giro 2: gstack `review` completa, `--all-specialists` (23/12/2026)

**Esito: PULITO** (0 CRITICI, 0 ALTI), 3 MEDI, 2 BASSI. Istanza di Claude nuova, specialisti fatti uno per uno, su `cc6515b2` contro `e4584ddb`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: tutte le prove rifatte (292 e 84 casi, 25 guasti, area identica, comandi AWS, 17 casi della macchina finta); anello e adattatore letti per intero; guasti suoi.
- NON verificato: Vivado vero: il suo comportamento viene da documenti pubblici.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | Vivado si ferma a 500 oggetti quando una raccolta diventa lista (UG894) | limite tolto, niente `concat`; il Vivado finto si comporta così |
| M2 | con `-quiet` una ricerca fallita sembra "nessun percorso" (UG835) e `errori=0` è falso | tolto; anche il finto rispetta `-quiet` |
| M3 | la fila dei crediti non si riempiva mai: due guasti sopravvivevano | fase nuova nel banco dell'anello, i due guasti nella lista |
| B1 | freno scritto a qualunque registro della zona: sopravviveva | prova e guasto aggiunti |
| B2 | `sorgenti.txt` nomina un file che non c'è | corretto |
| sospetto | tempo dei rapporti | i 20.000 arrivi peggiori vengono per primi e danno già la regola |
