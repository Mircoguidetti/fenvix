# Sintesi di prova, giro 15: revisore esterno (23/12/2026)

**Esito: PULITO** (0 CRITICI, 0 ALTI), 1 MEDIO, 2 BASSI. Istanza di Claude nuova, solo file e domanda, su `24589f3f`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: tabella e testi nei tre documenti; 31 errori messi apposta in `regola.py` (20 presi, uno solo degli altri cambia il passo).
- NON verificato: Yosys, Vivado, AWS, i 112,9 MHz.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | come M1 di 156 (una v4 già promossa si butterebbe se lr10 non ci sta) | come 156 |
| B1 | il "2" da riga di comando non è provato | provato |
| B2 | `LEGGIMI.md` non dice cosa fare se Vivado non legge il codice | `regola.py senza-numeri` |
