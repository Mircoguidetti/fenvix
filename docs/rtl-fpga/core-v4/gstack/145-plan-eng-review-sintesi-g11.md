# Sintesi di prova, giro 11: gstack `plan-eng-review` (23/12/2026)

**Esito: PULITO** (0 CRITICI, 0 ALTI), 1 MEDIO, 2 BASSI. Istanza di Claude nuova, su `d588ba8a`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: diff, piano, regola, circuito, comandi AWS e rapporti; fili larghi sulla rete vera; `equivalenze.py`, `lint_f2.sh`, `test_aws_finto.sh`, i conti del costo (8,43 € e 17,40 €).
- NON verificato: Vivado, rete 8 × 8, prove lunghe, `test_macchina.sh` con il kit vero, il rapporto dei 112,9 MHz.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | se il più lento è la porta dell'host, Vivado lavora prima su quella (UG904, UG835): S e C possono essere tirati poco, e "sotto" non lo dice (120 130 130 90) | avviso in `regola.py` e piano §4: si corregge anche l'host nella stessa sintesi, e alla B si passa solo se lì non è più il peggiore |
| B1 | piano e programma non coincidono quando i pezzi di oggi sono lenti e la regola non passa | piano corretto, avviso anche con "sotto" |
| B2 | tre guasti di reset della lista non si possono prendere, due perché non cambiano niente | i due tolti e spiegati; per il terzo il banco chiede anche durante il reset |
