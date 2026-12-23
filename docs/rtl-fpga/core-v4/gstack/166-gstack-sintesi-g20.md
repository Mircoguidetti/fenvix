# Sintesi di prova, giro 20: gstack `plan-eng-review` e `review` completa (23/12/2026)

**Esito: PULITO tutte e due** (`plan-eng-review` 0/0/0/1, `review` 0/0/0/2; il B1 vale per tutte e due). Una istanza di Claude nuova, solo su `git diff e9306203 5cd5c826`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: i finali negli script; `raccogli.sh` vero con `aws` finto; 18 modifiche apposta a `regola.py` (16 prese, una innocua) e 5 al filtro e al testo (4 prese, l'altra innocua); circa 9 KB di righe sui 64 della console.
- NON verificato: AWS e Vivado veri; `test_macchina.sh` e `test_aws_finto.sh` solo letti; sezioni lunghe delle skill lette in parte.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| B1 | un messaggio del kernel spezza una riga sulla console: il conto delle righe torna, la risposta può essere sbagliata (13 punti su 598, 55 su 284) | la macchina scrive in fondo l'impronta delle righe; se non torna, il programma si ferma |
| B2 | nessuna prova con l'uscita intera di `raccogli.sh` | ogni finale è provato anche così |
