# Confronto D4, giro 19: gstack `review` completa, `--all-specialists` (23/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 0 MEDI, 1 BASSO. Skill gstack 1.113.1.0, istanza di Claude separata, specialisti fatti uno per uno, su `d880b768`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: 2.924 ingressi uguali fra python e awk, periodi simulati uno per uno, `dati.txt` ricostruito, 2 misure RTL e 4 conti del caricatore uguali, ISA 4.1.
- NON verificato: compilazioni del Rocket, RTL con 2 e 3 copie, giorni.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| B1 | `xrcv.txt`: 17.216 non sono parole diverse (un valore che va a più FPGA conta una volta per ognuna) | riga corretta |
