# Sintesi di prova, giro 22: gstack `plan-eng-review` e `review` completa (23/12/2026)

**Esito: PULITO tutte e due** (`plan-eng-review` 0/0/1/1, `review` 0/0/1/2; in tutto 1 MEDIO e 2 BASSI diversi). Una istanza di Claude nuova, solo su `git diff 93cd5e47 1e870d7e`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: 480 letture a caso con le funzioni vere, impronta sempre uguale; lo user-data vero; nessuna macchina sbagliata spenta; gli orari 18-20.
- NON verificato: AWS, CloudShell e Vivado veri; suite intere; file lunghi delle skill letti in parte, alcuni non aperti.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | con un secondo lancio mai acceso, o visto da un'altra cartella, `raccogli.sh` ridà la corsa vecchia come nuova | la macchina accesa vince e il suo nome si salva; se il commit è un altro lo scrive, e `regola.py` non decide |
| B1 | build a tempo scaduto con `post_route` già scritto: il testo promette di fermarsi, il programma dice NON RIESCE | si ferma |
| B2 | l'`aws` finto ignora il filtro di stato | lo rispetta |
