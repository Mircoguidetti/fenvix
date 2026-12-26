# Rilettura dei risultati corretti, giro 5 (25/12/2026)

Commit 2af3acc5. Due istanze nuove di Claude, ognuna per conto suo.
- **gstack `review` completa** (lo specialista che ha questa versione, fatto da lei stessa): **PULITO, 0 critici, 0 alti, 1 medio, 3 bassi.**
- **Revisore esterno**, solo file e domanda: **PULITO, 0 critici, 0 alti, 1 medio, 3 bassi.**

| Voto | Chi | Rilievo | Correzione |
| --- | --- | --- | --- |
| MEDIO | gstack | la misura sul perché i 18 sfuggivano era di una versione del programma mai salvata; con quella di adesso qualche numero cambia (3-36: 10 volte su 1.362 stati, non 6 su 2.000) | rifatta con il programma di adesso, comando nel README |
| MEDIO, BASSO | tutti e due | non solo 7 dei 18, ma tutti e 18 erano nell'elenco usato per scegliere gli stati | scritto nella prima riga e in §2 |
| BASSO | tutti e due | il README diceva ancora due file da cambiare; e "tre file e basta" non vale se il compilatore legge le memorie un ciclo prima | scritti tutti e due |
| BASSO | esterno | "non in 2 minuti, con più tempo in 2 minuti" non si capisce | tempi scritti per intero |
| BASSO | esterno | 1-8 e 3-36 ogni tanto si vedono anche con stati tutti a caso | scritto |
| BASSO | gstack | `06` dava per finita la prova più lunga sui 7 guasti vecchi, ancora in corso | finita dopo: 3 rispondono "cambia qualcosa", 4 no neanche con 32-50 minuti |

Rifatti da capo e uguali: tutti i conti con due programmi loro; ogni riga di `lr10-seed-1.txt` e `lr10-seed-2.txt` ritrovata nei log di GitHub delle 8 macchine.

## Giro 6, ultime correzioni
Un revisore esterno nuovo, solo file e domanda. Commit 832789de. **PULITO, 0 critici, 0 alti, 0 medi, 2 bassi**, corretti:
- in questa tabella un rilievo solo del revisore esterno era diviso in due righe: unite;
- "una volta ciascuno" (1-8 e 3-36) era vero, ma il file citato smetteva di provarli dopo la prima volta: rifatto con `--drop 0`, che li prova su tutti i 2.000 stati.
