# Sintesi di prova, giro 26, l'ultimo: gstack `plan-eng-review` e `review` completa (23/12/2026)

**Esito: PULITO tutte e due** (`plan-eng-review` 0/0/0/2, `review` 0/0/0/3). Una istanza di Claude nuova, solo su `git diff 4e038253 5bc93213`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: il diff intero; 16 guasti messi apposta in `read_run` e `raccogli.sh`, tutti presi; `rapporti.tcl` vecchio e nuovo in 5 situazioni; 11 situazioni di raccolta; 6 corse intere. Le 1.728 combinazioni sono 1.305 testi diversi.
- NON verificato: AWS e Vivado veri; `test_macchina.sh`, `test_aws_finto.sh`, `test_collect.py` interi; sezioni lunghe delle skill lette in parte.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| B1 | il testo della regola dice "collegato tutto", il programma "non risulta scollegato" | corretto il testo |
| B2 | lancio mai partito: il LEGGIMI dice di rifarlo, `raccogli.sh` di no | `raccogli.sh` distingue i due casi |
| B3 | senza il clock la prima strada manca, ma `errori=0` | si conta |
| B4 | un errore nella ricerca dell'anello, che la regola non usa, ferma una corsa buona | si dice ma non si conta |
| B5 | nessuna prova su questi errori | quattro casi in più |
