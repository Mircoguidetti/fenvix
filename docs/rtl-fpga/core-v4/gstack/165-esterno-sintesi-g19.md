# Sintesi di prova, giro 19: revisore esterno (23/12/2026)

**Esito: PULITO** (0 CRITICI, 0 ALTI), 2 MEDI, 1 BASSO. Istanza di Claude nuova, solo file e domanda, su `e9306203`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: `--prova`; gli script e il Tcl di AWS letti; i 179 nomi dei guasti, 158 + 21 e 20 + 1.
- NON verificato: Vivado e AWS veri, prove lunghe, durate.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | "INSTRADAMENTO NON LETTO, guardare le righe FNX\|instradamento": `raccogli.sh` taglia la riga dall'ultimo `FNX\|`, i numeri spariscono e il programma dice "si rilancia" | `raccogli.sh` taglia dal primo; il testo non ha più `FNX\|`; le prove passano dal filtro vero |
| M2 | con `righe=90` e 3 righe nel file dice "si rilancia" | se il numero di righe non torna, si ferma |
| B1 | tempo scaduto dopo l'instradamento, con numeri buoni: "strada B" | si ferma: decide Claude con gstack |
