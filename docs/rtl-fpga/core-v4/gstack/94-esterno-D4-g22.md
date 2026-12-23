# Confronto D4, giro 22: revisore esterno (solo file e domanda) (23/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 2 MEDI, 1 BASSO. Istanza di Claude nuova, su `01012fa9`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: tutte le tabelle rifatte con un modello suo; `dati.txt`; una misura RTL rifatta uguale (1.372 cicli); formule contro il contratto; ISA 4.1.
- NON verificato: compilazioni, corse RTL con 3 copie, area e clock, giorni, prezzi.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | il passo 5 non si può fare con gli strumenti: con 16,75 µs il margine vero sarebbe 0,996, il comando dice 1,175 | come `92` M1 e `93` B1 |
| M2 | manca il costo di ricompilare lr10 | come `93` M1 |
| B1 | manca il passo che genera il FNX-IR di lr10 | scritto al passo 5: sulla stessa macchina, mezza giornata di preparazione prima |
