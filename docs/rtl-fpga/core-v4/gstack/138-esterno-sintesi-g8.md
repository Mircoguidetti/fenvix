# Sintesi di prova, giro 8: revisore esterno (23/12/2026)

**Esito: PULITO** (0 CRITICI, 0 ALTI, 0 MEDI), 1 BASSO. Istanza di Claude nuova, solo file e domanda, su `d4a04250`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: D4 riscritta e confrontata su 60.000 casi; 84 casi della CL e 244 suoi con semi nuovi, 4 alla taglia della sintesi (0 errori); i sorgenti mandati ad AWS sono quelli provati; comandi e costi; numeri dei documenti contro i file.
- NON verificato: Vivado e AWS veri; liste intere; Yosys.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| B1 | se i rapporti scadono, `LEGGIMI.md` non dice quale riga usare e `regola.py` si ferma su `host=?` | scritto, e `?` è accettato |
