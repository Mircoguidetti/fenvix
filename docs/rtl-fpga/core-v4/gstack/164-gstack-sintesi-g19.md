# Sintesi di prova, giro 19: gstack `plan-eng-review` e `review` completa (23/12/2026)

**Esito: PULITO tutte e due** (`plan-eng-review` 0/0/0/2, `review` 0/0/0/2). Una istanza di Claude nuova, solo su `git diff 896aa66f e9306203`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: i finali possibili, con un a capo in ogni punto; 32 modifiche apposta a `regola.py` (26 prese); i 179 guasti uguali alla lista; "k senza giro" rifatto (3 partenze nuove su 4 lo prendono, le 3 vecchie no).
- NON verificato: Vivado e AWS veri, `test_macchina.sh`, `test_aws_finto.sh`, la lista intera dei guasti, le durate. File di sezione delle skill letti in parte.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| B1 | una riga della regola senza `S=` salta il controllo della fine | si controllano tutte |
| B2 | "si rilancia raccogli.sh" anche se le righe sono perse | corretto |
| B3 | due `raccogli.sh` nello stesso file: dice "più di una corsa" | dice di tenere l'ultimo RIASSUNTO |
| B4 | 6 modifiche su 32 non prese | casi in più: 34 modifiche apposta, 34 prese |
