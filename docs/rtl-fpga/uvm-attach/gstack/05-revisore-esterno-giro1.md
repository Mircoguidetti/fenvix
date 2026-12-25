# Revisione esterna: uvm-attach

**Esito: PULITO** (zero critici e zero alti provati). CRITICO 0, ALTO 0, MEDIO 3, BASSO 3.
Letto il commit 1048d007. Prove con i programmi in /tmp/ua, file miei in /tmp/rev1b.

## MEDIO 1. Un pacchetto perso all'ultima fermata non lo vede nessuno
**Dove:** `pk_attach.cpp:179-183` e `213-222`; `link_faults.sh`, cicli `for q in 4 25 60`.
**Perché:** un puntatore letto con uno in meno si scopre solo alla fermata dopo, quando il pacchetto arriva in ritardo. All'ultima non c'è un dopo. La somma non aiuta: il guasto è messo prima.
**Prova:** 3×3, 8 agenti, copia del programma di traffico con 1 giro (dura 57.981 cicli), `--break fewer:113 --break-name t0/d_wp`:
- senza guasto: `test finished at cycle 57953`, 1 errore, 6.390 operazioni, `exit 0, engine 0`;
- con guasto (somme accese): `FAULT struck 1`, stessa fine, stesso unico errore, **6.389** operazioni, `exit 0, engine 0`, nessun `[LINK]`. Manca la riga del ciclo 57981.

L'errore comune alle due dice solo che con 1 giro nessun core rilegge i suoi dati. Finestra (50.000 e 12.000) e somme (spente e accese) sono diverse, non cambiano le operazioni. Con `+MAX_CYCLES=5000` e somme spente: 4 puntatori su 4 non visti (524 operazioni invece di 525); alla fermata prima, 4 su 4 visti. Non provato con 3 giri: supera i 2 minuti.
**Effetto:** il piano dice «tutti devono dare `UVM_FATAL [LINK]`». Vale solo per gli ultimi pacchetti di una corsa; `check.sh` lo vedrebbe dalle operazioni, un banco vero senza confronto no.
**Correzione:** prima di `BYE` rileggere i puntatori e confrontarli con `seen`; aggiungere l'ultima fermata a `link_faults.sh`.

## MEDIO 2. `link_faults.sh` esce con 0 quando un guasto non è visto
**Dove:** `link_faults.sh`, ultima riga: `grep '| NOT ' "$OUT"`.
**Prova:** copia con una sola riga e tempo di 25 s: `swapped ... | NOT PUT IN | | exit 124, engine 124`, e lo script esce con **0**. Se invece sono tutti visti, `grep` non trova niente ed esce con 1. Non controlla neanche quante righe dovevano esserci, né che i due programmi si siano chiusi da soli: 124 è solo stampato.
**Effetto:** chi guarda l'uscita legge il contrario. Chi legge le righe vede giusto.
**Correzione:** contare le righe attese, tenere un elenco chiuso di guasti che si sa scoperti, uscire con 0 solo se tutto torna e nessuna uscita è 124.

## MEDIO 3. `check.sh` può dare SAME a una corsa sbagliata: due righe usano gli stessi file
**Dove:** `check.sh`, `name=` e `t=` in `one()`: `tr -dc 'A-Za-z0-9'` toglie il segno meno.
**Prova:** `+STOP_EVERY=50` (ogni 50 cicli) e `+STOP_EVERY=-50` (a caso) danno lo stesso nome, `a8_s1_fgoodSTOPEVERY50`: stesso log e stesse operazioni, con `PAR=2`. Con `check.sh` e `compare.py` veri e due programmi finti, la corsa -50 scrive operazioni sbagliate. Da sola: `OPERATIONS DIFFER`, `same: 0 of 1`, uscita 1. Insieme all'altra: **`same: 2 of 2`, uscita 0**.
**Effetto:** serve che le due righe siano nella stessa lista e che la buona scriva dopo. Non l'ho visto nei risultati di oggi. In più, tutte le righe con `STOP_EVERY` diversi rifanno insieme la corsa di oggi sugli stessi `.ready`, `.delay` e `.0.ops`.
**Correzione:** tenere il segno nel nome, rifiutare nomi doppi, fare la corsa di oggi una volta sola prima delle altre.

## BASSO 1. I motivi delle fermate sono falsati con `STOP_EVERY`
**Dove:** `pk_attach.cpp:337-341`.
**Prova:** `+MAX_CYCLES=500 +STOP_EVERY=1`: `stalls_over 481 cycle_limit 0`. Senza `STOP_EVERY`: `stalls_over 0 cycle_limit 1`. Le attese non sono mai finite.
**Effetto:** «ogni motivo deve capitare» sembra vero per `stalls_over` quando non lo è, e nessuno script lo controlla.
**Correzione:** un motivo a parte, `forced`.

## BASSO 2. Senza motore, UVM si interrompe e il messaggio si perde
**Dove:** `pk_attach.cpp:416-418`: `attach_word` non è protetta come le altre.
**Prova:** `Vtb +SOCKET=/tmp/rev1b/none +WAIT_MS=1000`: `Aborted`, uscita 134, log di **0 byte**.
**Effetto:** è comunque un errore, ma senza `UVM_FATAL [LINK]`.
**Correzione:** in `tb_attach.sv` non chiamare `attach_word` dopo `broken()`, o proteggerla.

## BASSO 3. Prove del piano senza uno script
**Prova:** ricerca negli script. Mancano: UVM chiuso a metà; 2.000 cicli con `--twin`; guasti senza contatore in Verilator **prima** di convertire (sezione 4, punto 2); viaggio in più per `ack` (prova 6); corsa che UVM chiude a 50 errori. Su quest'ultima `compare.py` non può dire SAME: sul log `same_2_8`, confrontato con se stesso, risponde `NOT COMPLETE: run A has no END`.
**Correzione:** aggiungerle, o scrivere che si fanno a mano.

## Controllato e trovato a posto
- **Conto:** `table4.py` e `table4.sh` su `/tmp/ua/fake.csv`, rapporto 1,1: 24 righe su 24 uguali. Il limite «4x holds with UVM up to» lo calcola solo `table4.py`.
- **`taps_test`:** 300 prove, 97.199 pacchetti uguali, 52 tipi di errore su 52; con un bit rovinato se ne accorge.
- **Tempi:** (d) parte dopo il reset e conta tutto il programma. L'orologio di processore qui è affidabile, provato con un programma a parte.
- **Confronto shadow, solo letto:** un nome mancante o una larghezza diversa fermano tutto; `stop_next` si confronta a ogni ciclo. Non ho rovinato una memoria per vedere se la nota.
- **`faults_same.sh`, letto:** vuole 32 righe uguali su 32. Alla mia lettura la corsa non era finita.
- **UVM ucciso a metà, a mano:** il motore esce con 4, non resta appeso.
- **Tempo scaduto:** un guasto messo ma fermato dal limite dà `NOT PUT IN`, non un falso `SEEN`.

**Non controllato:** 5×5, `measure.sh` dal vivo, `native_gen.cpp` riga per riga, i 7 guasti con il motore.
