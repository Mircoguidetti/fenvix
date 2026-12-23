# Sintesi di prova, giro 17: gstack `plan-eng-review` e `review` completa (23/12/2026)

**Esito: PULITO tutte e due** (`plan-eng-review` 0/0/1/1, `review` 0/0/1/2; il medio è lo stesso). Una istanza di Claude nuova, solo su `git diff cb49f7b9 f355fa1f`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: quattro modi in cui la corsa può finire, con Vivado finto; 8 modifiche apposta ai testi; `raccogli.sh` e `sulla_macchina.sh` letti.
- NON verificato: Vivado, AWS, prove lunghe, gratuità di GitHub Actions.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | in tre finali l'ordine scritto non dà una riga sola (build morta dopo `post_phys_opt`, instradamento non letto, classe mancante) | metodo cambiato: non lo decide più chi legge, ma `regola.py --corsa`, dalle righe della corsa; ogni finale ha una prova, anche con le righe vere di `rapporti.tcl` |
| B1 | "non si conta" può sembrare anche fuori dalle 5 sintesi | scritto: conta nelle 5 e nei soldi |
| B2, B3 | frasi di `LEGGIMI.md` non provate; l'ordine non si stampa | i comandi li dà il programma; `--tabella` stampa l'ordine |
