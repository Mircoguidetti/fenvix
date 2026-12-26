# Revisione gstack `review` completa: somma degli anelli UVM, d07750a6..0ef7b9cd

**Esito: NON PULITO.** Critici 0, alti 1, medi 2, bassi 0.

## Come è stata fatta
- Letti per intero: il diff, `pk_attach.cpp`, `sum_test.cpp`, `sum_all.sh`, `sum_mutants.sh`, `pk_slave.sv`, `pk_ring_sum.sv`, `ring_sum.h`, `PIANO.md`. `RISULTATI.md` e `results/` saltati come chiesto.
- La skill installata non ha l'opzione `--all-specialists` né `checklist.md`: ha un solo specialista (`cross-cutting.md`). L'ho fatto io, senza altri agenti.
- Non fatti: il secondo modello esterno della skill, il suo registro e il suo controllo automatico dei critici (`gstack-review-log`, `gstack-review-precision`).
- Prove su copie in `/tmp/ua/rv_i`, 3 core, stesso Verilog già compilato in `/tmp/ua/sums3/obj`. Il repository non è stato toccato.

## 1. ALTO: un chip che sbaglia fa ancora scattare il falso allarme del collegamento
**Dove:** `lab/rtl-fpga/uvm-ring-sum/pk_attach.cpp:195-206` (`place_answered`, `places_free`).

**Che cosa succede.** L'errore nasce quando lo stesso posto resta indietro per due giri di fila (richieste 1, 65, 129: tutte nel posto 1).
1. La risposta della richiesta 1 è in ritardo. Intanto la 65 riscrive tutto il posto 1. `places_free` toglie la 1 da `waiting` (riga 200).
2. Arriva la registrazione della richiesta 1. `place_answered` non trova più la 1 e segna `answered` per il posto 1 (riga 197). Quel segno finisce alla 65, che invece non è ancora stata registrata.
3. Quando la 65 finisce, `places_free` la crede registrata e non la mette in `waiting` (riga 203).
4. La 129 comincia a riscrivere il posto prima della registrazione della 65. La somma non torna, ma `mixed` è falso: `Broken`, cioè `UVM_FATAL [LINK]`.

**Prova.** Ho aggiunto a `sum_test` una storia con due giri (`/tmp/ua/rv_i/storia_due_giri.diff`), senza nessun guasto del collegamento:
```
out_l/sum_test 4 900001 6000 0
cycle 154  ap 117 dp 66   waiting 53 54 64     answered 1fffffffffc2     <- la 65 non c'è
cycle 167  ap 1   dp 70   waiting 66 67 68     mixed 0                   <- la 65 manca ancora
FALSE ALARM at cycle 174: u_logic/u_mem/event: the records read up to cycle 174 do not have the sum of the ring
```
Con 50 semi diversi (9000101, 9000111, ... 9000591): **50 falsi allarmi su 50**. Errori del bus: `188`, cioè 3, 7 e 8. `CAPACITY` non c'è mai.

**Perché i test non lo vedono.** Le storie fisse fanno un giro solo. Quelle a caso non ci arrivano: 2.998 storie in più (semi da 2003 a 5000), zero allarmi.

**Effetto.** Un errore del chip viene detto errore del collegamento e la corsa si ferma. È falsa la frase di `PIANO.md` §2 che dà il caso per corretto dopo i giri 2 e 3.

**Correzione.** Quando una richiesta in attesa viene coperta, ricordare il suo posto. La prima registrazione che arriva da quel posto non deve segnare come risposta la richiesta nuova. Il ricordo si cancella quando la richiesta nuova finisce.
- Provata in `/tmp/ua/rv_i/correzione_provata.diff`: 50 storie buone su 50, e le storie 1-400 restano 400 buone su 400, con 11 bus lasciati come prima.
- Limite della mia correzione: se la richiesta vecchia non viene mai registrata, la nuova può restare in attesa anche se la sua risposta è già stata letta. L'eccezione varrebbe allora una volta di troppo al giro dopo. Va deciso e scritto.
- Mettere la storia dei due giri fra quelle fisse.

## 2. MEDIO: il test usa come giudice lo stesso conto che deve controllare
**Dove:** `lab/rtl-fpga/uvm-ring-sum/sum_test.cpp:443` (`excused = agents_after[b].mixed`) e `:453`; `sum_mutants.sh:41-43`.

**Che cosa succede.** Un guasto è accettato come "solo scritto nel log" se `mixed` è vero anche senza guasto. Ma `mixed` lo calcola il lettore sotto prova. Se il lettore scusa troppo, scusa troppo anche il giudice.

**Prova.** In una copia ho cambiato la riga 253 di `pk_attach.cpp` in `g.mixed = g.out_of_step;`. Così, dopo il primo errore 7 o 8, si scusa qualunque guasto su quel bus, per sempre.
```
storie 1-400:                                   400 GOOD, 0 FALSE ALARM, 0 MISSED
modi "0 3", "1 3", "2 3", "3 1", "3 2":         tutti GOOD, 0 MISSED
guasti solo "said" nelle 400 storie:            versione vera 0, versione sbagliata 390
```
**Effetto.** Un'eccezione molto più larga di quella del piano passa la prova delle storie e i cinque modi provati. Il mutante `log_only` non copre il caso, perché cambia l'`if` e non `mixed`. In più, nelle 400 storie della versione vera nessun guasto è mai caduto dentro l'eccezione (0 "said").

**Correzione.** Calcolare nel test la verità dal chip, senza il lettore: seguire nella logica quale posto è stato riscritto (`here`, `a_done`, `ap`) prima del suo `d_done`, e accettare "said" solo in quel caso. Aggiungere il mutante `g.mixed = g.out_of_step` e chiedere un numero minimo di guasti dentro l'eccezione.

## 3. MEDIO: si scusa un guasto anche quando nessun posto è stato riscritto
**Dove:** `lab/rtl-fpga/uvm-ring-sum/pk_attach.cpp:253` (`g.asked >= n0 + SLOTS`); `PIANO.md` §2 e §5.

**Che cosa succede.** Con `asked == n0 + 64` la richiesta nuova può essere cominciata oppure no. Il lettore non lo sa e scusa sempre. Se il chip smette di mandare richieste, l'eccezione resta aperta a ogni fermata, non solo "nella fermata in cui questo succede".

**Prova.** Storia in cui il chip manda le richieste 0-64 e poi tace. Il posto 1 non viene mai riscritto e la richiesta 1 è in attesa:
```
TR=1 out_l/sum_test 4 900003 3000 300
cycle 1060 ... 3100: ap 65, waiting 1 2 3 4, mixed 1 a tutte le fermate
TR=1 out_l/sum_test 4 900003 6000 300     -> SAID at cycle 2562: ap 65, request in progress 0, fault: the sum itself, one bit
TR=1 out_l/sum_test 4 9000103 6000 300    -> SAID at cycle 6142: ap 65, request in progress 0, fault: the sum itself, one bit
```
Un bit sbagliato nella somma finisce solo nel log, a migliaia di cicli dall'ultima richiesta e senza nessuna richiesta a metà.

**Effetto.** Il piano dice "se un posto è stato riscritto ... in ogni altro caso resta `UVM_FATAL [LINK]`". Non è vero: il guasto è scusato e quel bus non si controlla più. Resta visibile l'errore del chip, per questo è medio.

**Correzione.** Mandare al lettore anche `u_mem/a_left` e `u_mmio/a_left` (5 bit per bus). Quando `asked == n0 + 64`, scusare solo se `a_left != 0`. In alternativa, scrivere nel piano che l'eccezione vale anche quando il posto è solo il prossimo da riscrivere, e per quante fermate dura.

## Risposte alle domande
- **L'eccezione è quella del piano?** No, in tutti e due i sensi: resta un falso allarme (1) e si scusa un caso in più (3).
- **I conti sono giusti?** Il giro dei contatori torna: nella storia 1 `ap` passa da 127 a 0 senza errori. Per `CAPACITY`, risposte fuori ordine, risposte mai registrate e guasti sui puntatori non ho trovato errori provati, leggendo il codice e con le prove sopra. L'errore è nel posto coperto e registrato dopo (1).
- **Un test può passare quando dovrebbe fallire?** Sì (2).
- **Una frase del piano è falsa?** Sì, due: il falso allarme corretto (1) e "in ogni altro caso resta `UVM_FATAL [LINK]`" (3).

Controllo dei test allentati (`Gate edits`): il cambio in `sum_test.cpp:453` è più severo di prima, ma con il giudice sbagliato (2). Gli altri cambi negli script non allentano niente.

## Verdetto
**NON PULITO.** CRITICO 0, ALTO 1, MEDIO 2, BASSO 0.
