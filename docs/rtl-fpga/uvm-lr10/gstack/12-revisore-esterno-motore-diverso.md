# Parte nuova del foglio (§6-8), giro 8: revisore esterno nuovo
Ha ricevuto solo il foglio e i fogli da cui vengono i fatti. Riassunto fedele. **Esito: NON PULITO.** 0 critici, 3 alti, 3 medi, 2 bassi.
1. **ALTO.** "Gli stessi test" con i pacchetti non è vero: agenti, sequenze di risposta e ciclo principale del test sono riscritti. Corretto.
2. **ALTO.** "Senza cambiare niente" con il guscio non vale sempre: alcuni banchi vanno ritoccati e alcuni chip sono rifiutati (`../multi-clock-wrapper/`, limiti). Corretto.
3. **ALTO.** Il costo di UVM non dipende solo dal banco: costa quasi il doppio quando aspetta a ogni fermata, e dipende dalla macchina. Corretto.
4. **MEDIO.** 1,8 volte Verilator vuole 250 MHz, mai ottenuti: a 229,9 è 1,4-1,7. Corretto.
5. **MEDIO.** Sono contati i piloti, non i test, e leggendo il codice, non provandoli. Corretto.
6. **MEDIO.** La riga "cosa vendiamo" era di prima del cambio di direzione. Corretto.
7. **BASSO.** Mancava il banco pubblico del sommatore. Aggiunto.
8. **BASSO.** Fermate su 316.351 cicli: lui trovava 316.352 nella corsa in Verilator. Il numero del foglio è quello della corsa con il motore (§4), adesso è scritto.
