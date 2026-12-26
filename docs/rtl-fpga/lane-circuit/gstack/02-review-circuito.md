# review sul circuito della corsia (26/12/2026)

gstack, skill `review`, seguita a mano (gli script non sono installati). Oggetto: tutto quello che cambia rispetto a `270f477c3`, letto per intero nei file comuni.

Pre-Landing Review: 0 critici, 2 informativi.
- [INFORMATIONAL] `lane-circuit/faults5.py`: 9 guasti su 111 scappavano nella prima corsa su GitHub. Guardati uno per uno: nessuno è un errore del circuito. Mancavano prove (numeri di core oltre 50, prima lettura dell'host, posti oltre la corsia, un indirizzo della macchina), oppure il cambio non aveva effetto e ora è dichiarato con il motivo.
- [INFORMATIONAL] `core-v4/banco/banco4.cpp`: un comando dell'host dato nell'ultimo ciclo di una corsa lasciava la richiesta accesa. Era il banco, non il circuito. Corretto.

**Controlli allentati:** il banco ora aspetta la risposta dell'host fino a 5 cicli, ma solo se la porta ha i registri (`HR` = 1), e conta che le risposte siano tante quante le domande. Con `HR` = 0 chiede la risposta subito, come prima.
Gate edits: none: nessun controllo tolto.

Danno che un ripristino non cancella: nessuno, qui non si spende e non si pubblica niente. Il lettore di fuori c'è lo stesso, per regola del progetto: `02b-revisore-esterno-circuito.md`.
