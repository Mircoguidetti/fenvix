# Revisione esterna: somma di controllo sugli anelli UVM

**Verdetto: NON PULITO.** Critici 0, alti 1, medi 1, bassi 1.

## 1. ALTO: due bit di dati sbagliati su un bus possono passare sempre in silenzio
**Dove:** `rtl/pk_ring_sum.sv:63` e `ring_sum.h:31` (`bus_record`). Le frasi false: `RISULTATI.md` §2, righe "due bit di dati sbagliati, ovunque: **sempre**" e "la più corta sono 5 bit"; `PIANO.md` §1, le stesse due; `check_sum.py:42`.

**Perché.** La somma di un core è un flusso unico, e lì la garanzia vale. Quella di un bus no: ogni richiesta ha una somma sua, lunga fino a 8×72+96 = 672 bit, ma l'anello avanza solo di 128 bit per richiesta. Quindi le richieste vicine si sovrappongono: un bit di una e un bit della successiva possono cadere nello stesso posto e annullarsi. Non è "1 volta su 2^64": succede sempre, con qualunque dato.

**Esempio.** Due scritture da 8 parole una dopo l'altra: bit 16 dell'ultima parola della prima, bit 0 della terzultima parola della seconda. Il posto è 96+16+128 = 96+2×72+0 = 240 per tutti e due. In due scritture così le coppie cieche sono 344 su 262.144.

**Prova 1**, solo `ring_sum.h` (`/tmp/ua/rv_f/b/h`):
```
good           2bd911dddf68d158
one bit wrong  3bc811dddf68d143
two bits wrong 2bd911dddf68d158  SAME AS GOOD
```
**Prova 2**, logica vera e lettore vero: `sum_test.cpp` copiato, cambiato solo il guasto "one wrong bit" (`/tmp/ua/rv_f/two.cpp`), traffico solo lecito (modo 0), `./two 0 1 200000 20000`:
```
BAD mode 0 seed 1
FAULT TWO data bits, one in each of two writes in a row | tried 606 | seen 0 | ... | nothing changes for UVM 0 | MISSED 606
```
606 su 606 non visti, e in tutti i 606 casi UVM riceve dati diversi. Controllo: spostando di un posto uno dei due bit (`CONTROL=1`), 574 su 574 visti.

**Perché le prove di oggi non lo trovano.** `check_sum.py` prova due bit solo dentro un pacchetto di un core, e la riga 42 parla di un CRC a flusso unico. In `sum_test.cpp` il guasto `BITS2` mette tutti e due i bit nello stesso pacchetto.

**Effetto.** La garanzia centrale è falsa per memoria e mmio: un guasto fuori dai limiti scritti dà a UVM un dato sbagliato senza avviso. Servono però due bit in posti precisi: due bit a caso ci cadono di rado.

**Correzione.** Far avanzare l'anello di almeno 736 bit per richiesta (672 + 64 dell'evento), cioè moltiplicare la somma per x^736 invece di x^128, nella logica e in `ring_sum.h`. Così ogni bit ha un posto suo e la garanzia torna vera. Non ho costruito né provato questa correzione. Costa operazioni in più: vanno rifatti `convert.sh`, i chip e il margine. In alternativa si toglie "ovunque" e si scrive il limite. In tutti e due i casi: aggiungere a `check_sum.py` tutte le coppie di bit fra richieste vicine e a `sum_test` due bit in due pacchetti diversi.

## 2. MEDIO: falso allarme `[LINK]` con un chip molto guasto, prima di `CAPACITY`
**Dove:** `pk_attach.cpp:215` (`lost_places` guarda solo l'errore `CAPACITY`); `rtl/pk_slave.sv`, `done_to` e `e[11]`.

**Perché.** Se il chip riusa un numero di richiesta ancora aperto, chi controlla le risposte resta indietro rispetto a chi le manda. Un posto viene dato per libero prima che il suo evento sia scritto. Una scrittura nuova ci mette sopra le prime parole, e `CAPACITY` scatterebbe solo alla sua ultima parola. In mezzo la somma non torna, ma il collegamento è sano.

**Prova:** `/tmp/ua/rv_f/st.cpp`, che cambia solo gli ingressi del bus, `DIRECT=1 ./st 0 1 3000 0`. Prime richieste: 1 parola con numero 0, 8 parole con numero 1, 4 parole di nuovo con numero 0. Poi altre fino a 65, e una scrittura lasciata a metà:
```
na 65 beat 3 ... ap 65 dp 3 ep 2 free_to 2 d_left 0 m_slot 1
FALSE ALARM at cycle 153: u_logic/u_mem/event: the records read up to cycle 153 do not have the sum of the ring
```
Nessuna riga `RINGS ... not checked any more`: `CAPACITY` non era scattato.

**Effetto.** UVM si ferma dando la colpa al collegamento, mentre il guasto è del chip. UVM ha già dato gli errori del chip (qui 50 fermate con errore). Servono più di 60 richieste in attesa: un chip corretto, con 16 aperte al massimo, non ci arriva.

**Correzione.** Liberare un posto solo quando il suo evento è scritto. Oppure, nel lettore, non confrontare più la somma del bus, con la riga nel log, quando un evento parla di un posto già liberato. Aggiungere questo caso a `sum_test`.

## 3. BASSO: 6 dei 95 guasti nuovi sono ripetizioni
**Dove:** `link_faults.sh:28`, `results/link-faults-new.txt`.

**Prova.** `words` su `t0/d_head` alle domande 12, 25, 40 e 60 colpisce sempre lo stesso pacchetto (fermata al ciclo 56784 in tutte e quattro le righe). Lo stesso su `t5/d_head` (46676 in tutte e quattro). Il guasto aspetta la prima fermata dove può cambiare qualcosa, ed è sempre quella.

**Effetto.** I casi diversi sono 89, non 95. La stessa cosa c'era già nei 128 vecchi: `t0/d_data` alle domande 25 e 60 dà tre coppie uguali (56784).

**Correzione.** Scrivere 89 casi diversi in `RISULTATI.md`, o scegliere domande dove quell'anello ha dati diversi.

## Che cosa ho provato e regge
- **Falsi allarmi con ingressi del tutto a caso** su ogni campo di core e bus: 8 corse da 400.000 cicli, nessun allarme. In 6 delle 8 il terzo core era fermo.
- **Polinomio, garanzie degli anelli dei core, blocchi di 64 bit dentro una parola:** corretti.
- **Guasti del programma originale**, 3.000 rifatti: nessuno perso.
- **Puntatore e somma vecchi insieme:** dal codice, li vede il controllo dei cicli alla fermata dopo, o la rilettura finale dei puntatori. Non l'ho provato con una corsa.
- **Conto del margine**, con dati finti fatti da me: `cost4.py` e `cost4.sh` uguali in 40 casi su 40. Senza somma danno gli stessi numeri di `table4.py` (22 agenti: 4,06-5,87 e 4,04-5,54).
- **Operazioni, registri e memorie in più** scritti nel piano (270, 1.136, 3.152; 4, 28, 84; 2): tornano con `convert.txt`.
- **Non rifatti:** le corse intere con il motore e UVM, e i 9 sbagli di `sum_mutants.sh`. Ho letto script e risultati salvati.

**NON PULITO: 0 critici, 1 alto, 1 medio, 1 basso.**
