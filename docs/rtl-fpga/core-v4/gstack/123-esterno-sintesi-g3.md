# Sintesi di prova, giro 3: revisore esterno (23/12/2026)

**Esito: PULITO** (0 CRITICI, 0 ALTI), 2 MEDI, 1 BASSO. Istanza di Claude nuova, solo file e domanda, su `0a96ded8`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: 84 casi, comandi AWS e macchina finta, rapporti, regola, equivalenze, lint, area rifatta (identica), costi in due modi, file del kit usati dalla build, fila dell'anello a mano.
- NON verificato: Vivado e AWS veri; guasti e `prove4.py` non rilanciati; i numeri presi da D4.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | come `121` M1 | come `121` M1 |
| M2 | la riga della regola è uguale anche con il solo DCP `post_place`, e un instradamento non riuscito non si vede (UG904) | `report_route_status`; la riga finisce con "collegato tutto" o "NON COLLEGATO TUTTO"; gli avvisi di posto e instradamento passano per primi |
| B1 | coda e cassetta nelle LUT costano 510 LUT per core, non 250 | corretto nel piano §6 |
| sospetto | un registro della raccolta assorbito nella BRAM | lasciato: la BRAM con il suo registro è più svelta, e il secondo registro resta |
