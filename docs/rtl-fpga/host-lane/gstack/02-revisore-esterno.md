# Piano, giro 1: revisore esterno (commit 0ac75129)
Un'altra istanza di Claude, con i soli file e la domanda. Riassunto fedele. **Esito: NON PULITO.** 0 critici, 1 alto, 4 medi, 2 bassi.
1. **ALTO.** Pc: il riferimento vuole l'uguaglianza (seme 0, Pc 4096: con 2048 e 1024 rifiuta, il piano accettava). Corretto.
2. **MEDIO.** Prova 4 che non può fallire, per il reset di `program()`. Corretto.
3. **MEDIO.** `XSEND` della corsia non in ordine di ciclo: 88 corsie su 117 con almeno due `XSEND`. Corretto: si ordinano, e un guasto apposta toglie l'ordine.
4. **MEDIO.** `forget()` cancellerebbe il puntatore alle parole, o resterebbe quello vecchio. Corretto; prova 5, 4, 5.
5. **MEDIO.** `motore4.cpp` non crea la corsia se il programma non la usa. Corretto in `model.cpp`.
6. **BASSO.** K13 rifiuta anche vero e falso. Corretto.
7. **BASSO.** "A zero" non vale per i programmi dei posti. Corretto.
