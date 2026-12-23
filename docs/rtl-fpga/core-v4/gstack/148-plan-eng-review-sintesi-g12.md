# Sintesi di prova, giro 12: gstack `plan-eng-review` (23/12/2026)

**Esito: PULITO** (0 CRITICI, 0 ALTI), 2 MEDI, 2 BASSI. Istanza di Claude nuova, su `3763e9ae`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: regola con 11 casi suoi; banchi a caso del ponte e della porta; processo morto in `guasti4.py`; fili larghi sulla rete 2 × 2; `fai_ponte`, `fai_aws`, `prova_rapporti`, `lint_f2`, `test_aws_finto`.
- NON verificato: Vivado, rete 8 × 8, liste intere dei guasti, `test_macchina.sh`, il rapporto dei 112,9 MHz (non è nel repository).

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | se il più lento è l'host, §4 e programma dicevano "niente B", gli altri documenti "poi B" (120/130/130/90) | una frase sola, uguale nei tre documenti e nel programma; `regola.py --prova` controlla che lo sia |
| M2 | con risposta "v4" l'avviso sull'host mancava (124/130/130/90) | l'avviso esce per ogni risposta |
| B1 | piano: "il più lento di tutti"; programma: più lento di oltre il 5 % | tolto il margine, provato su 10.000 combinazioni |
| B2 | `LEGGIMI.md`: quattro fili messi apposta, sono cinque | corretto |
