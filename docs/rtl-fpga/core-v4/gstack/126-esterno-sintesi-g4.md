# Sintesi di prova, giro 4: revisore esterno (23/12/2026)

**Esito: PULITO** (0 CRITICI, 0 ALTI, 0 MEDI), 2 BASSI. Istanza di Claude nuova, solo file e domanda, su `20cfc500`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: un banco suo sulla sola consegna (54 corse da 1 milione di cicli, 0 errori, 3 guasti presi su 3); la durata massima dello scambio con prove sue (75 casi, 60 programmi, consegna piena: mai superata); 84 casi della CL, 17 della macchina finta, comandi e regola; confronto riga per riga con i comandi di P10; tetto e costi.
- NON verificato: Vivado e AWS veri; le liste intere del core e dei guasti; Yosys.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| B1 | numeri vecchi dello scambio in `PROGETTO-core-v4.md` | aggiornati |
| B2 | il testo dice che si riguarda anche se cambia la corsa, il codice guarda solo stato e j; a FPGA ferma non fa danni | frasi corrette |
