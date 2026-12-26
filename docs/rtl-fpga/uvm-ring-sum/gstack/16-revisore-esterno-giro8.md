# Revisore esterno nuovo, giro 8: commit c5d790ad
Riassunto fedele del rapporto (in inglese). **Esito: PULITO.** 0 critici, 0 alti, 0 medi, 3 bassi.

1. **BASSO.** Con esattamente 64 risposte vere in una fermata tutti i posti hanno un evento nuovo: un puntatore troppo alto viene scusato. Prova: una storia costruita apposta, 4 scusati. Chiede 128 richieste senza risposta e un guasto del collegamento proprio in quella fermata.
   Proposta: usare `mixed` al posto dell'errore 11; provata su 84 finestre, 0 scusati e 0 falsi allarmi.
   **Non fatto, deciso da Claude, da rivedere:** se una richiesta ne copre un'altra non ancora risposta, tutte e due le risposte possono arrivare senza che il posto sia riscritto dopo. Lì `mixed` resta spento e verrebbe un falso allarme. Fra i due casi rarissimi teniamo quello dove UVM ha già dato gli errori del chip. Scritto in PIANO §5. (Ragionamento, non provato con una corsa.)
2. **BASSO.** Le prove non coprono quel confine. Scritto in PIANO §5.
3. **BASSO.** `gstack/15` diceva che tutte le 40 storie nuove fallivano con il lettore di prima: sono 20 su 40. Corretto.

**Controllato:** 1.117 storie mai usate e 6 corse da 700.000 cicli, nessun falso allarme; tutti i numeri cambiati nel foglio, rifatti.
**Non guardato:** corse vere con UVM, 5×5, tempi, `cost4.sh`.
