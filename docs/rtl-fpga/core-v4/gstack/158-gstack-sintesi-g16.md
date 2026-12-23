# Sintesi di prova, giro 16: gstack `plan-eng-review` e `review` completa (23/12/2026)

**Esito: PULITO tutte e due** (`plan-eng-review` 0/0/1/2, `review` 0/0/1/0; il medio è lo stesso). Una istanza di Claude nuova, solo su `git diff 24589f3f cb49f7b9`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: numeri dei documenti contro i file dei risultati; 10 errori messi apposta nella regola (9 presi, il decimo accetta solo un argomento in più); `rapporti.tcl` con Vivado finto e piazzamento fallito.
- NON verificato: la prova nuova di `guasti4.py` (disco pieno), Yosys, Vivado, AWS.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | il circuito che non ci sta non dà la riga della regola: valevano sia "NON RIESCE" sia "SENZA NUMERI", con due passi diversi | l'ordine in cui si leggono le righe è scritto, uguale in piano, `LEGGIMI.md` e programma, e `--prova` lo controlla |
| B1 | "504 LUT in più": 412 senza quelle usate come memoria e registri | scritto cosa si conta |
| B2 | tempi diversi fra piano e `LEGGIMI.md` | allineati |
| avviso | disco pieno durante i guasti del core | cancellate le copie vecchie; i guasti e le prove falliti per quello si rifanno |
