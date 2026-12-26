# Piano, giro 1: revisore esterno nuovo (commit ec913019; solo file e domanda)
Riassunto fedele del rapporto (in inglese). **Esito: PULITO.** 0 critici, 0 alti, 1 medio, 5 bassi.
1. **MEDIO.** "Le prove vecchie valgono senza cambiarle" non segue dai messaggi uguali: `sum_test.cpp` usa l'interno del lettore e chiama `collect` senza `run()`; valori tradotti in `run()` renderebbero finti i guasti. Corretto nel §2.
2. **BASSO.** La voce "UVM" conteneva codice nostro (`pk_next`, `pk_need`, `pk_give_*`). Corretto: voce a parte.
3. **BASSO.** Circa 14 registri per agente, non 17 (304 ricerche con 22 agenti). Corretto.
4. **BASSO.** Il lavoro spostato alla partenza esce dal tempo misurato. Corretto: si misura e si scrive.
5. **BASSO.** Copia in `link.h`. Corretto.
6. **BASSO.** `taps_test` gira senza le somme. Corretto nel §6.

**Rifatto da lui:** 11,7 e 4,1 µs per operazione; il conto del 4× con 22 agenti, caso di mezzo: rapporto 1 → 4,041 e 5,432×; 0,70 → 4,215 e 5,177×; 0,65 → 4,246 e 5,137×; 0,36 → 4,439 e 4,916×. Con 1,92 e nessun guadagno 3,994.
**Non guardato:** nessun programma eseguito; il caso peggiore e i casi a 1 e 8 agenti del conto.
