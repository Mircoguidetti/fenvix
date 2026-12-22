# Progetto del core v4, giro 7: revisore esterno (22/12/2026)

**Esito: PULITO.** 0 critici, 0 alti, 1 medio, 2 bassi. Un'altra istanza di Claude, con solo i file e la domanda.
Questo file riassume il suo rapporto: voti, prove e correzioni sono le sue.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: progetto e contratto interi, quasi tutto il codice; memorie, matrice A2 (547 e 336), trasporto, giorni, "60 su 60", soglie di
  DP, "il caso peggiore per le code è senza pause" (dimostrato); 49 casi di prova rifatti.
- NON verificato: 166-588, 561-611 e 1.824-3.195 (fonte in `gstack/`), area, frequenza, corse intere.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 MEDIO | i passi della raccolta dipendono dall'ordine delle `voci`, che sceglie il compilatore, e il progetto non lo diceva. FPGA 3 di A2, `carica4._raccolta` vera (tabella sotto) | regola scritta in §2.1, §2.4 e §4 |
| B1 | "pause di continuo" non è vero per la consegna fra 3 e 6 cicli per lotto, né con ingressi fermi | come 19-B2 |
| B2 | una pausa nel secondo periodo con agende diverse | come 19-B1 |

| Caso (parole contate da A2 MISURATE; quando partono e quali sono in comune: ipotesi) | Voci in ordine di `XSEND` | A caso |
| --- | --- | --- |
| Valori in comune fra i lotti, `XSEND` in fondo | 547 | 842-847 |
| Valori in comune, sparsi | 2.808-2.939 | 3.935-3.985 |
| Valori tutti diversi, in fondo | 548-549 | 2.328-2.348 |
| Valori tutti diversi, sparsi | 3.631-3.685 | 4.193-4.233 (rifiutato: il massimo è 4.096) |
