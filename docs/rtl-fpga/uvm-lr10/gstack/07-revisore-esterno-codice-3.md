# Codice nuovo, giro 4: revisore esterno nuovo (commit cc031c036)
Ha ricevuto solo i file, il piano e la domanda. **Esito: NON PULITO.** 0 critici, 1 alto, 3 medi, 1 basso. Riassunto fedele.
- **I circuiti sono giusti:** con un programma suo ha confrontato le espressioni di `trim.py` e `near.py` con quelle del chip intero a 6 core: identiche.
- **ALTO.** Il controllo che doveva vedere un errore in quei circuiti era troppo debole. Ha spento le scritture delle 6 copie di `u_mmio/head` e legato `stop_next_3` a 0: `cycles.sh` diceva EQUAL. In 30 cicli `head` non si scriveva mai.
- **MEDIO.** La corsa del chip e `trim.fnx` si riusavano solo perché c'erano, anche con un altro chip accanto.
- **MEDIO.** `--whole` accettava un programma senza 365 registri di `u_logic` (solo a mano, non da `cycles.sh`).
- **MEDIO.** Scambi diversi nello stesso file: il conto prendeva l'ultimo.
- **BASSO.** `six.sh`, come in `06`.
- Non ha verificato: lr10, il motore con UVM, i lavori su GitHub, che lo scambio duri 1.919.

## Che cosa è cambiato
- `same_circuit.py`: la prova del revisore, riscritta e più severa, adesso è un passo obbligatorio. Vale per ogni stato, non per 30 cicli. Su lr10 con 22 agenti: 184.674 registri e memorie uguali, 12.631 tolti, nessuno della logica dei pacchetti, 20 copie, 45 pezzi di `stop_next`.
- `run_early.py` confronta il programma con quel circuito, ogni copia e ogni pezzo da solo. Metà dei cicli hanno valori scelti, non solo a caso. Se `head` non si scrive o un pezzo di `stop_next` non prende tutti e due i valori, la prova si rifiuta. `--whole` non c'è più.
- La corsa del chip ha nel nome l'impronta del chip e della prova.
- I due guasti del revisore ora sono visti da tutte e due le prove.
Le correzioni si rileggono nel giro finale.
