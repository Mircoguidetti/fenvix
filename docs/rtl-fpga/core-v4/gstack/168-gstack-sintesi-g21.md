# Sintesi di prova, giro 21: gstack `plan-eng-review` e `review` completa (23/12/2026)

**Esito: PULITO tutte e due** (`plan-eng-review` 0/0/0/1, `review` 0/0/0/3). Una istanza di Claude nuova, solo su `git diff 5cd5c826 93cd5e47`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: l'impronta con gli script veri su 33 caratteri o sequenze (accenti, CRLF, righe oltre 300 caratteri), locale C e UTF-8; il comando di raccolta in una sessione vuota con `aws` e `curl` finti; 16 modifiche apposta, tutte prese.
- NON verificato: AWS, Vivado, CloudShell e GitHub veri; suite intere; file lunghi delle skill letti in parte.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| B1 | il LEGGIMI non dice "subito" oltre l'ora limite | corretto |
| B2 | uno spazio in più dentro una riga non cambia l'impronta, ma cambia la lettura | anche gli spazi dentro le righe contano nell'impronta |
| B3 | la prova del comando stampato confronta la costante con sé stessa | controlla che l'indirizzo sia un file del repo |
| B4 | la corsa che non riesce a scaricare lo script non ha impronta | ce l'ha: SENZA NUMERI |
