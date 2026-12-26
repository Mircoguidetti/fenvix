# Revisione esterna: somma di controllo degli anelli UVM

**Verdetto: PULITO.** Critici 0, alti 0, medi 0, bassi 2.

Non ho trovato né un guasto del collegamento che passa in silenzio oltre i limiti scritti, né un falso allarme. I due rilievi riguardano solo le prove, non il prodotto.

## Rilievi

### 1. BASSO: `sum_test` stampa il doppio delle fermate vere, per una scrittura fuori da una tabella
- **Dove:** `pk_attach.cpp:378`, `stop_trips[std::min<uint64_t>(trips - trips0, 4) - 1]++`.
- **Causa:** in `sum_test` le domande non passano da `over_socket`, quindi `trips` non cresce. L'indice diventa 0 − 1 e il programma scrive prima dell'inizio di `stop_trips`, cioè su `stops`, che sta subito prima (riga 67). Per C++ è un comportamento non definito.
- **Prova 1, programma già costruito, non cambiato:** `/tmp/ua/sums4/sum_test 2 3 20000 0` stampa `20000 cycles, 31676 stops, ... 126704 sums compared`. Le fermate non possono essere più dei cicli. Gli anelli sono 8, e 126704 / 8 = 15838, cioè la metà esatta di 31676.
- **Prova 2, copia con un contatore mio accanto ad `A.stop`:** `TRUE STOPS 5167 ... 10334 stops`. Il doppio anche in tutte le altre 8 corse stampate.
- **Effetto:** ogni numero di fermate preso da `sum_test` è falso, il doppio del vero. Il controllo `A.stops > 20` scatta dopo la metà delle fermate. Le somme confrontate, i pacchetti e gli allarmi sono contati giusti. Con il collegamento vero `trips` cresce sempre, quindi UVM non è toccato.
- **Correzione:** far crescere `A.trips` nella funzione `get` di `sum_test.cpp`, oppure saltare quella riga se `trips == trips0`. Poi rifare i numeri di fermate già scritti.

### 2. BASSO: in `sum_all.sh` il controllo "ogni tipo di guasto è stato provato" non scatta se i guasti provati sono zero
- **Dove:** `sum_all.sh`, il conto `few`. Guarda solo le righe `FAULT` che esistono. Con `FAULTS` = 0 non ce n'è nessuna, e non si lamenta.
- **Prova:** ho lanciato le 24 corse dei modi 0-3 con `FAULTS` = 0 e ho dato il file allo stesso pezzo di script, estratto senza cambiarlo. Prima si lamentava solo perché mancava il caso raro "a bus without places"; aggiunta una corsa che lo contiene (`sum_test 3 1 300000 0`), risponde `few=[]`, cioè tutto a posto, con 0 righe `FAULT` nel file.
- **Effetto:** `sum_all.sh ... 0 SEEDS` può finire bene senza aver provato un guasto nei modi 0-3, mentre il commento dice che ogni tipo deve essere uscito. Succede solo se chi lancia chiede 0 guasti. Con un numero normale il controllo funziona.
- **Non provato:** il codice di uscita 0 dell'intero script. La mia corsa intera si è fermata al mio limite di tempo (280 s), durante le storie.
- **Correzione:** pretendere 17 righe `FAULT` nel file.

## Che cosa ho provato a rompere, senza riuscirci
Copia mia di `sum_test.cpp`, con 2 core e la logica di questa versione, e tre tipi di traffico nuovi:
- **chip del tutto a caso:** tutti i campi a caso su bus e core, misure fino a 15, bit `corrupt` e `denied`;
- **chip che riusa numeri aperti e riempie le tabelle:** richieste lasciate a metà, `d_ready` fermo a lungo, ritardi fino a 600 cicli;
- **lo stesso, con traffico buono sui core.**

| Prova | Corse | Falsi allarmi | Guasti non visti | `mixed` sbagliato |
| --- | --- | --- | --- | --- |
| traffico nuovo, semi da 100 in su, circa 6.000 cicli e 60 guasti chiesti per corsa | 1.422 | 0 | 0 | 0 |

In 37 casi un bus è stato lasciato senza controllo, come previsto dal piano.

- **`mixed` e il chip buono:** in 10 corse buone da 100.000 cicli non si accende mai. In altre 562 corse (modi 3 e 4 e traffico nuovo) si accende in 24 fermate, e quel bus aveva sempre già dato un errore del chip, prima o in quella stessa fermata. Le due frasi del piano reggono.
- **Conti a mano sul codice:** parole coperte da un secondo giro, risposta nello stesso ciclo della richiesta, `ack` nello stesso ciclo di una scrittura, puntatori che fanno il giro, più di 64 risposte fra due fermate. Non ho trovato un caso rotto.
- **La somma:** `check_sum.py` passa tutto. Ogni parola consegnata a UVM è nella somma, tranne quelle dei messaggi troppo lunghi, già scritte nei limiti.
- **I costi del piano:** rifatti con il convertitore sulla logica vecchia e confrontati con i registri di `/tmp/ua/logic3`. Operazioni in più 358, 1.222 e 3.238; registri 8, 32 e 88; memorie 2. Tornano.
- **`sum_mutants.sh`:** le 22 sostituzioni trovano tutte il loro testo una volta sola. Le 16 varianti non le ho ricostruite.

## Che cosa non ho provato
`link_faults.sh`, la corsa con UVM e il motore veri, il tempo di UVM (sezione 4, punto 7) e le 2.002 storie per intero (ne ho fatte 400).

## Conto
CRITICO 0, ALTO 0, MEDIO 0, BASSO 2. **PULITO.**
