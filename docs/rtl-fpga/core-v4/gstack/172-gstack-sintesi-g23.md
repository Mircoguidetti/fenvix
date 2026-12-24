# Sintesi di prova, giro 23: gstack `plan-eng-review` e `review` completa (23/12/2026)

**Esito: PULITO tutte e due** (`plan-eng-review` 0/0/1/0, `review` 0/0/1/3; il medio è lo stesso). Una istanza di Claude nuova, solo su `git diff 1e870d7e 090ad7c9` nelle cartelle del core v4. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: il diff intero; `regola.py --prova`; una prova ridotta dei casi con le ore; 8 guasti messi apposta, 6 presi; nessuna macchina sbagliata guardata o spenta.
- NON verificato: AWS, CloudShell e Vivado veri; prove intere; parti delle skill non aperte.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | se la pagina si chiude prima degli orari, nessuno dice più l'ultima ora | la dice ogni controllo |
| B1 | lancio con il commit corto e raccolta con quello intero: "altra corsa" | si confronta la parte comune |
| B2 | due guasti nelle ore non presi dalle prove | prova nuova, `aws/test_collect.py` |
| B3 | un commento vecchio | corretto |
