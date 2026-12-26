# Codice, giro 2: gstack `review` completa, tutti gli specialisti (commit dd93dfec)
Riassunto fedele del rapporto. **Esito: PULITO.** 0 critici, 0 alti, 0 medi, 3 bassi.
**Provato da lui:** un programma suo che confronta vecchio e nuovo lettore su 3.000 casi a caso: 0 diversi, 314.127.933 byte confrontati. 4 sbagli messi apposta, tutti trovati.

I bassi dei due rapporti del giro sono quattro in tutto, qui e in `04`:
1. `tape.sh`: se UVM non si collega, il nastro aspetta per sempre. Corretto: 120 secondi al massimo.
2. `tape.sh record` diceva "bene" anche se il motore falliva. Corretto.
3. Il tempo della partenza non era ancora misurato. Coperto con `callgrind`: 7,37 → 7,83 milioni di istruzioni, una volta (`results/instructions.txt`).
4. `light4.sh` può dire DIFFERENT per un arrotondamento a metà. Lasciato e scritto in testa al file: non può dire SAME per sbaglio.

Visto e lasciato, uguale nel codice vecchio: uno spostamento di bit fuori misura in `Text::put(0,149)`, valore 0, senza effetto.
