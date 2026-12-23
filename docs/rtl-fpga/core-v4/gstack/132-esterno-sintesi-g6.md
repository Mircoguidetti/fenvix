# Sintesi di prova, giro 6: revisore esterno (23/12/2026)

**Esito: PULITO** (0 CRITICI, 0 ALTI, 0 MEDI), 2 BASSI. Istanza di Claude nuova, solo file e domanda, su `4f28b495`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: 93 casi suoi sulla CL, 3 alla taglia della sintesi (0 errori); D4 riscritta e confrontata su 200.000 casi: mai "v4" dove D4 dice B, né il contrario; comandi AWS, costi, script del kit, numeri dei documenti contro i file.
- NON verificato: Vivado e AWS veri; liste intere; che il commit sia già su GitHub.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| B1 | `rnd`, `plen`, `vcpl` stanno nella porta | come `131` B1 |
| B2 | i registri della zona 6 sono quattro, non tre | corretto |
