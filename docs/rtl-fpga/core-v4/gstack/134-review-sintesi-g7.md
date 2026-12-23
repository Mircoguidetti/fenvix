# Sintesi di prova, giro 7: gstack `review` completa, `--all-specialists` (23/12/2026)

**Esito: PULITO** (0 CRITICI, 0 ALTI, 0 MEDI), 2 BASSI. Istanza di Claude nuova, specialisti fatti uno per uno, `e4584ddb..10c44f19`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: regola riscritta da capo (200.000 casi uguali); 20 guasti suoi in regola e rapporti, tutti presi; percorsi con Yosys per coppie di pezzi; comandi AWS; 10 guasti suoi in anello e consegna.
- NON verificato: Vivado e AWS veri; liste intere. Della skill non ha letto per intero `gate-integrity.md`, `specialist-dispatch.md` e `system-functional.md`.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| B1 | con `piena` sempre accesa 46 casi passano | i casi "specchio" vogliono `piena` = 0; guasto aggiunto alla lista e preso |
| B2 | "170 guasti", sono 171 | corretto |
