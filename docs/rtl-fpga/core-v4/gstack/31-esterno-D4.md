# Confronto D4 e ISA 4.1, giro 1: revisore esterno (22/12/2026)

**Esito: NON PULITO.** 0 critici, 1 alto, 1 medio, 3 bassi. Un'altra istanza di Claude, con solo i file e la domanda, su `a5b8bff4`. Questo file riassume il suo
rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: conti rifatti da capo; citazioni; ISA 4.1 senza regole cambiate.
- NON verificato: Verilator non rilanciato; la terza strada non provata in RTL.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| A1 ALTO | come 29-A1, trovato da solo | come 29-A1 |
| M1 MEDIO | come 29-M1 | come 29-M1 |
| B1 | compilatore con più FPGA anche per il core di oggi | contato |
| B2 | "non più piano" non provato | come 29-M2 |
| B3 | tabella della raccolta al limite per lr10 | come 30-3 |
