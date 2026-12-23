# Confronto D4, giro 13: revisore esterno (23/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 1 MEDIO, 1 BASSO. Altra istanza di Claude, nuova, con solo i file e la domanda, su `5bb9cbc8`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: conti rifatti da capo, casi a caso del comando uguali, registri di passaggio della rete contati (al più 1.181 per core: con il banco da 512 ci stanno).
- NON verificato: area e clock, q e d veri, lr10, 8 FPGA, giorni.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | come M2 di `65`: soglia 0,92 troppo alta | 0,85 |
| B1 | come M1 di `65` | il comando prende le due crescite misurate al posto dei 1.699 cicli; formula scritta (× 1,2 da 3 a 3,32 copie, sopra i 60 casi contati), sempre per le due strade; quattro casi di prova e tre ingressi sbagliati in più |
