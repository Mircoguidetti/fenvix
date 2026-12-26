# Revisore esterno nuovo, giro 7: risultati e commit 225d5cbf
Riassunto fedele del rapporto (in inglese). **Esito: PULITO.** 0 critici, 0 alti, 2 medi, 4 bassi.

- **MEDIO 1.** Lo stesso rilievo 1 di gstack, trovato per conto suo: 170 persi di 537, 215 di 578. Il foglio non diceva la regola delle 65-79 risposte.
- **MEDIO 2.** L'anello pieno non c'è in ognuna delle prove (10.805, 10.713, 10.715 nel modo 0; quasi mai negli altri).
- **BASSI.** Operazioni nel chip intero più alte di quelle della logica da sola (1.333 contro 1.222); lunghezza del programma non riportata; il 3,99 citato è di prima della somma; `taps_test` non con il lettore finale (rifatto: uguale).

**Rifatto con un programma suo:** tutti i numeri delle tabelle dei tempi e del 4×. **Prove di chiusura:** da 1 a 5 raggiunte.
**Non guardato:** corse vere con UVM e motore, 5×5, misure dei tempi, che le 28 corse siano state fatte due volte.

## Che cosa è cambiato dopo il giro 7
- Il caso "più risposte che posti" non lo dicono più i puntatori, ma i pacchetti: tutti i 64 posti devono avere un evento di dopo l'ultima fermata.
- 40 storie nuove (un errore 11, poi traffico buono e fermate lontane) con solo puntatori vecchi: tutti visti. Con il lettore di prima 20 su 40 fallivano.
- `one_pointer` non serve più: quella condizione non c'è più nel lettore. Al suo posto `old_pointers`, che crede ai soli puntatori.
- Corretto il foglio in tutti i punti detti.
