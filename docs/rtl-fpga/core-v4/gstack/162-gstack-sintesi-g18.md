# Sintesi di prova, giro 18: gstack `plan-eng-review` e `review` completa (23/12/2026)

**Esito: PULITO tutte e due** (`plan-eng-review` 0/0/0/3, `review` 0/0/0/3). Una istanza di Claude nuova, solo su `git diff f355fa1f 896aa66f`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: 17 modifiche apposta a `regola.py`; CRLF, prefissi, taglio a 300 caratteri, console senza FINE; il kit AWS letto.
- NON verificato: Vivado e AWS veri, `test_macchina.sh`, `test_aws_finto.sh`; alcune sezioni delle skill lette in parte.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| B1, B2 | il testo non nomina `post_route.VIOLATED` e si legge al contrario sulla riga finale | corretto |
| B3, B4 | "ogni finale" è falso: 7 modifiche su 17 non viste | un caso per ognuna: 17 modifiche apposta, 17 prese |
| B5 | due corse nello stesso file si mescolano in silenzio | il programma si ferma |
| B6 | con 15 avvisi `[Place` prima dell'errore, l'errore è tagliato | `sulla_macchina.sh` stampa prima gli ERROR |
