# Sintesi di prova, giro 14: revisore esterno (23/12/2026)

**Esito: PULITO** (0 CRITICI, 0 ALTI), 1 MEDIO, 3 BASSI. Istanza di Claude nuova, solo file e domanda, su `b2e9332e`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: 18 casi della tabella; 25 guasti in `regola.py` e 12 in `core_di`; la rete vera.
- NON verificato: Yosys rifatto, `--prova-larghi`, Vivado, rete 8 × 8.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | come M1 di 154, e `LEGGIMI.md` non dice cosa fare se la corsa non riesce | come 154; `regola.py non-riesce` |
| B1 | `LEGGIMI.md` non dice da quale sintesi si conta | corretto |
| B2 | due guasti non presi da `--prova` (nota fuori posto, riga di comando) | provati tutti e due |
| B3 | `check_guard` prova solo i rifiuti | sette casi con il core atteso |
