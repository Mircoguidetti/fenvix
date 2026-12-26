# Revisione esterna, commit 0ef7b9cd

## 1. ALTO: falso allarme del collegamento con un chip guasto, quando lo stesso posto di un bus viene coperto due volte
**Dove:** `pk_attach.cpp`, `place_answered` e `places_free` (la riga `if (g.asked > g.waiting[i] + SLOTS) g.waiting.erase(...)`).

**Che cosa succede.** Sia n una richiesta con la risposta in ritardo.
1. La richiesta n+64 copre tutta la n. Il lettore toglie n dalla lista `waiting`.
2. Arriva l'evento di n. Il lettore vede solo il numero del posto e segna il posto come "risposto" (`answered`).
3. Quando finisce la risposta di n+64, il lettore la crede già registrata, ma quell'evento era di n. Quindi n+64 non entra in `waiting`.
4. La richiesta n+128 comincia a scrivere nello stesso posto. Poi arriva l'evento, in ritardo, di n+64: i dati letti sono un misto e la somma non torna.
5. `mixed` vale 0, quindi il lettore lancia `Broken`, cioè `UVM_FATAL [LINK]`. Il collegamento però è sano.

**Prova.** Ho aggiunto a `sum_test.cpp` solo una storia fissa, la 9001 (`/tmp/ua/rv_j/story9001.patch`). `pk_attach.cpp` e `rtl/` sono identici al commit (controllato con `cmp` e `diff`). Nessun guasto inserito (FAULTS = 0).
```
JOBS=1 bash /tmp/ua/rv_j/src/build.sh sums /tmp/ua/logic2 2 /tmp/ua/rv_j/out
/tmp/ua/rv_j/out/sum_test 4 9001 9000 0
FALSE ALARM at cycle 2592: u_logic/u_mem/event: the records read up to cycle 2592 do not have the sum of the ring
BAD mode 4 seed 9001: ... kinds of error: buses 188
```
`188` sono gli errori 3, 7 e 8 del bus, tutti del chip. Nessun `CAPACITY`.
Con le stampe aggiunte in una copia (`DBG=1 /tmp/ua/rv_j/out2/sum_test 4 9001 9000 0`), n = 1:
```
event 1  place 1, asked 66  done 9    <- evento di 1, dopo che la 65 l'ha coperta
event 11 place 1, asked 129 done 72   <- evento di 65, mentre la 129 sta scrivendo
ap(asked) 129 done 72 mixed 0 waiting 66 67      <- la 65 manca
```

**Effetto.** È falsa la garanzia che un chip guasto non dà mai un falso allarme (PIANO §2, "Chip che sbaglia le risposte", e §4.2). Il cliente legge che è rotto il collegamento e la corsa si ferma.

**Quanto pesa davvero.** Con il limite normale di 50 errori UVM si ferma prima: nella prova gli errori del bus sono 163 e il 50° arriva al ciclo 94. Secondo il mio conto, non provato con una corsa, ne servono sempre almeno 50: 65 richieste con 16 numeri danno almeno 49 errori, più quello che crea il ritardo. Il caso esiste quindi solo con `+QUIT` più alto, che però è come `uvm-attach/check.sh` lancia i chip guasti (`+QUIT=1000000`). Do ALTO perché la garanzia è scritta senza questa condizione. Se la si limita per iscritto al limite di 50 errori, diventa MEDIO.
Non ho fatto la prova con UVM intero: ho usato `pk_logic` e il lettore vero dentro `sum_test`.

**Perché le prove non lo vedono.** Le storie dispari finiscono dopo circa 67 richieste oltre quella in ritardo, quindi non possono coprire un posto due volte. Quelle pari sono a caso e non ci arrivano. "2.002 storie buone" non dimostra la garanzia.

**Correzione.** Quando una richiesta esce da `waiting` perché coperta, ricordare che quel posto deve ancora un evento (`owed`). Finché è così, un evento su quel posto non deve segnare `answered` e non deve togliere niente da `waiting`.
Provata in una copia (`/tmp/ua/rv_j/src2`, attiva con `FIX=1`): la storia 9001 diventa GOOD, con il bus lasciato e scritto nel log; 400 storie su 400 GOOD, zero falsi allarmi e zero guasti persi; modo 1 seme 3 GOOD.
Prezzo: dopo errori del chip il dubbio si apre più spesso, e va scritto nei limiti (§5). Aggiungere una storia che copre due volte, e un errore piantato che toglie `owed`.

## Che cosa ho controllato senza trovare errori provati
- `check_sum.py`: tutto OK; `vector`: SAME.
- `sum_test` di `/tmp/ua/sums3` (3 core), 60.000 cicli e 6.000 guasti a corsa, semi nuovi: modo 0 seme 901, modo 1 seme 902, modo 2 semi 903 e 906, modo 3 semi 904 e 905. Tutte GOOD, zero MISSED.
- Letti: ordine delle parole, messaggi lunghi, messaggi che non lasciano pacchetto, risposta nello stesso ciclo, giro dei puntatori, `CAPACITY`, nomi degli anelli.
- Non rifatti: `sum_mutants.sh`, `link_faults.sh`, il costo, le corse con UVM intero.

## Verdetto: NON PULITO
Critici 0, alti 1, medi 0, bassi 0.
