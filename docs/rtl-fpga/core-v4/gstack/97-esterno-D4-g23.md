# Confronto D4, giro 23: revisore esterno (solo file e domanda) (23/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 1 MEDIO, 1 BASSO. Istanza di Claude nuova, su `a1dd5b2e`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: 108 numeri di `dati.txt`; un modello suo evento per evento; 250 ingressi a caso; due misure RTL rifatte uguali; soldi, giorni, ISA 4.1.
- NON verificato: area e clock, compilazioni, 3 copie sull'RTL, listini.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | `scambio_vero.py` accetta programmi che il circuito rifiuta: con 4,3 volte le parole servono 1.086 righe su 1.024 | sopra 96 core usa i limiti del circuito (1.024 righe con 2 lotti in volo, 256 posti) |
| B1 | la stessa citazione di `96` B1 | corretta |
