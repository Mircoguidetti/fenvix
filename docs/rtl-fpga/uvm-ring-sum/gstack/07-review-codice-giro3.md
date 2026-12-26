# Codice, giro 3: gstack `review` completa (09c027db..d07750a6, solo `uvm-ring-sum/`)

**Verdetto: PULITO.** Critici 0, alti 0, **medi 2**, **bassi 1**.

La correzione della somma è giusta: sui bus due bit sbagliati non si annullano più. Non ho trovato coppie di bit, parole o scambi di parole che il piano dice "sempre visti" e che la somma non vede. La correzione del falso allarme invece ha due difetti: ne resta uno, e scusa più guasti del collegamento di quanti ne dica il piano.

## 1. MEDIO: dopo una risposta sbagliata del chip, un guasto del collegamento può scusarsi da solo, anche se nessun posto è stato riusato
**Dove:** `pk_attach.cpp:193` (`mixture`), usata alle righe 296-297 e in `same_sums`. Frasi false in `PIANO.md`:
- §5: "un guasto del collegamento che cade proprio su un posto riusato si vede solo come riga nel log";
- §2: "In ogni altro caso resta `UVM_FATAL [LINK]`".

**Perché.** `mixture()` decide se un posto è stato riusato guardando il numero del posto e il ciclo della richiesta, cioè dati appena letti dal collegamento e non ancora controllati. Se il guasto rovina proprio quei campi, il lettore crede a un posto riusato e dà la colpa al chip. `out_of_step` resta acceso fino a fine corsa, quindi basta un solo errore 7 o 8 prima.

**Prova.** `sum_test` copiato in `/tmp/ua/rv_g/s2`, con una riga in più che dice se nella lettura buona di quella fermata c'era un posto riusato. `sum_test 2 S 60000 3000`, semi da 1 a 6, 2 core:
```
86 SAID a packet of another ring         | place really reused in this stop: no | without the sums of the rings: passes | packets changed: yes
 2 SAID one wrong bit                    | place really reused in this stop: no | without the sums of the rings: passes | packets changed: yes
 5 SAID two wrong bits                   | place really reused in this stop: no | without the sums of the rings: passes | packets changed: yes
 1 SAID wrong bits within 64 in a row    | place really reused in this stop: no | without the sums of the rings: LINK   | packets changed: yes
```
94 guasti scusati, e in **nessuno** c'era un posto riusato. Si vede anche col programma già compilato: `/tmp/ua/sums2/sum_test 2 7 60000 3000` dà 12 guasti "said" e "0 buses given up after wrong answers".

**Effetto.**
- UVM riceve pacchetti cambiati senza `[LINK]`: resta una riga nel log, e quel bus non si controlla più fino alla fine. Prima di questa correzione ogni somma diversa fermava la corsa.
- Nell'ultimo caso la somma accesa vede **meno** della somma spenta: `!(ring_sums && g.mixed)` spegne anche il controllo dell'ordine.
- `sum_all.sh` resta verde: questi guasti vanno nella colonna "said", che nessuno controlla.

Non è alto perché serve prima un errore 7 o 8, che UVM ha già dato, e la riga nel log c'è.

**Correzione.** Decidere solo con i puntatori, non con i dati letti: il lettore tiene la lista dei posti già liberati (`done_to`) di cui non ha ancora letto l'evento, e scusa solo se `ap` è tornato su uno di questi. In alternativa lo dice la logica con un bit. Non l'ho costruita. Altrimenti si correggono le due frasi del piano. In tutti e due i casi `sum_test` deve dare errore quando un guasto è "said" e nella lettura buona non c'era un posto riusato.

## 2. MEDIO: resta un falso allarme `[LINK]` quando il posto è riscritto nello stesso ciclo della sua vecchia risposta
**Dove:** `pk_attach.cpp:296`, `request <= event`. Frase falsa in `PIANO.md` §2: "corretto dopo il giro 2: era un falso allarme".

**Perché.** La nuova richiesta finisce di scrivere il posto nello stesso ciclo in cui si registra la risposta vecchia di quel posto. La logica somma la richiesta vecchia, il lettore trova quella nuova. I due cicli sono uguali e il posto risulta occupato, quindi `mixture()` dice "tutto normale".

**Prova.** Una seconda storia fissa, nuova (`story2` in `/tmp/ua/rv_g/s2/sum_test.cpp`): cambia solo gli ingressi del bus. 10 richieste in attesa: la 0 da 1 parola, la 1 da 8, dalla 2 alla 8 da 1, la 9 da 8 parole con di nuovo il numero 0. Poi altre fino a 65, e la numero 65 finisce insieme all'ultima parola della risposta. `SHOW=1 b2/sum_test 5 1 3000 0`:
```
place 9 request 31 event 39 out_of_step 1 mixed 0
place 1 request 1316 event 1316 out_of_step 1 mixed 0
ap 66 dp 10 ep 2 free_to 9 err 80
FALSE ALARM at cycle 1317: u_logic/u_mem/event: the records read up to cycle 1317 do not have the sum of the ring
```
Uguale con i semi 1, 2, 3 e 4. `CAPACITY` non era scattato. Controllo: se le due cose non cadono nello stesso ciclo, la corsa è GOOD.

**Effetto.** Lo stesso del medio del giro 2: UVM si ferma e dà la colpa al collegamento, mentre il guasto è del chip. È più raro, perché serve la coincidenza di un ciclo. Le corse a caso non lo trovano.

**Correzione, provata su questa storia** (`/tmp/ua/rv_g/s_fix`): `request < event` al posto di `request <= event`. Il risultato diventa la riga `RINGS ... not checked any more` e la corsa è GOOD. Scusa però qualche caso in più: una risposta nello stesso ciclo della richiesta è normale. Quindi va fatta insieme alla correzione del punto 1. Aggiungere questa storia a `sum_test`.

## 3. BASSO: `sum_all.sh` non si accorge più se `CAPACITY` non è mai capitato
**Dove:** `sum_all.sh:12-14`.

**Perché.** Prima contava le fermate "after CAPACITY". Ora conta "a bus not checked any more", e la storia fissa (modo 4) ne dà sempre 86. Il conto quindi non può mai essere zero.

**Prova.** Il comando `awk` di `sum_all.sh` su un'uscita vera, in cui ho tolto a mano `CAPACITY` dalle 4 corse del modo 3 (primo numero: 0 = tutto bene, 1 = manca un caso raro):
```
senza CAPACITY, con mode 4:              few: 0 245 1175 64 296 86
stesso file senza la riga di mode 4:     few: 1 245 1175 64 296 0
```
**Effetto.** Le corse di prova potrebbero non riempire mai la tabella e il risultato sarebbe lo stesso buono. Oggi non succede: nelle 4 corse del modo 3 che ho fatto `CAPACITY` c'è sempre.

**Correzione.** Contare solo le righe del modo 3, oppure guardare l'errore 11 in `kinds of error: buses`.

## Che cosa ho controllato e torna
- **Il posto di ogni bit su un bus.** Una richiesta con il suo evento è lunga 736 bit. Fra una e la successiva l'anello avanza di 1.024 + 128 = 1.152, quindi non si sovrappongono mai. `check_sum.py` rifatto: tutto OK, 2.740 bit sbagliati in 4 richieste danno 2.740 somme diverse; 2.344 su 2.344 per i core.
- **`after1024`:** la formula di x^1024 è giusta, il pezzo alto sta in 48 bit, logica e lettore fanno lo stesso conto.
- **Parole di un core sbagliate o scambiate, gruppi entro 64 bit, anello intero dall'inizio:** le garanzie del piano reggono (dimostrazione riletta).
- **Falsi allarmi con traffico a caso:** modi 1, 2 e 3, seme 21, 300.000 cicli ciascuno, 3 core: GOOD. Altre 17 corse corte su 17 GOOD.
- **Numeri del piano:** 314 operazioni in più con 1 agente (2.386 contro 2.072); 42-44 in meno prima della correzione; 3.194 su 2.416.819 = 0,13%.
- **Il file del repository** non è stato toccato.

## Che cosa non ho fatto
- Non ho rifatto gli 11 sbagli di `sum_mutants.sh` (una corsa di altri era in corso e non aveva ancora risultati), né i 128 guasti con motore e UVM, né le misure di costo. Script letti.
- `sum_all.sh` l'ho provato solo con corse corte (20.000 cicli, 4 semi): 17 corse buone su 17, ma è uscito con errore per "few faults", cioè troppo pochi guasti di un tipo, come deve fare con corse così corte.
- `RISULTATI.md` e `results/` saltati, come chiesto.
- In questa versione di gstack c'è un solo specialista (`cross-cutting`) e non esiste `checklist.md`: passata fatta da me. Non ho lanciato i programmi di gstack che scrivono registri, né la seconda voce (è il revisore esterno).

Pre-Landing Review: 3 issues (0 critical, 3 informational). Gate edits: 1, il controllo di `CAPACITY` in `sum_all.sh` allentato senza motivo (rilievo 3), aperto.

**PULITO: 0 critici, 0 alti, 2 medi, 1 basso.**
