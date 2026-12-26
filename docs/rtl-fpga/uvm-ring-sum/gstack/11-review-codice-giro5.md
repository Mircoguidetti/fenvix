# Revisione gstack `review`, completa: `mixed`, 0ef7b9cd..9388c4d1

## 1. MEDIO: resta un falso allarme del collegamento quando un bus riceve più di 128 richieste senza risposta
**Dove:** `lab/rtl-fpga/uvm-ring-sum/pk_attach.cpp:222` e `:290` (`in_time`); `rtl/pk_slave.sv:256` (`held`).

**Che cosa succede.** `held = ap - free_to` ha 7 bit. Se il chip manda 128 richieste senza prendere risposte, `held` torna a 0 e la logica crede la tabella vuota. Da lì il chip può prendere più di 64 risposte senza una fermata. La memoria degli eventi ha 64 posti, quindi i primi eventi vengono coperti. Chi legge trova un ciclo più nuovo al posto di uno vecchio e si ferma in `in_time`, prima di guardare `mixed`.

**Controesempio, eseguito.** Una storia in più in una copia di `sum_test.cpp` (`/tmp/ua/rv_k/storia_9000.patch`, contiene anche una stampa di traccia): 128 Get da 8 byte con numeri 0-15 a giro, poi 12 risposte, poi una richiesta e una risposta per ciclo. Logica e lettore non sono cambiati.
```
o_s2/sum_test 4 9000 3000 0
FALSE ALARM at cycle 223: u_logic/u_mem/event: a record of cycle 160 between the stops at 149 and 223, after one of cycle 223
BAD mode 4 seed 9000: ... kinds of error: buses 808
```
Traccia: 74 risposte registrate in una sola fermata, 64 posti. Succede in 9 semi su 40; negli altri una fermata messa a caso dal test spezza la sequenza. Guasti messi nel collegamento: zero.

**Effetto.** È falso che "in ogni altro caso" un allarme sia del collegamento (`PIANO.md` §2): qui la colpa è del chip.

**Perché non ALTO.** Prima servono sempre almeno 65 errori 11 (qui le fermate con errore sono 112). Il banco si ferma al 50° errore (`bench_test.svh:60`), quindi con il limite normale non ci si arriva: lo dico dal conto, non da una corsa con UVM. Ci si può arrivare con `+QUIT=1000000`, che `check.sh` e `check_live.sh` usano per i chip guasti. Il controllo `in_time` c'era già: questa modifica non lo crea, ma non lo copre.

**Correzione (non provata).** Nella logica: un bit che si accende quando `ap - free_to` arriva a 64 e resta acceso fino al reset, letto come `mixed`; con quel bit acceso il bus si abbandona prima di `in_time`. Oppure in chi legge: se in una fermata gli eventi nuovi sono più di 64 e c'è già stato un errore 7, 8 o 11, lo si scrive nel log e il bus si abbandona. Aggiungere la storia a `sum_test`.

## 2. BASSO: una frase dei limiti non è più vera
**Dove:** `docs/rtl-fpga/uvm-ring-sum/PIANO.md:46`: "quello che si legge da un bus dopo `CAPACITY`: arrivano a UVM senza somma".

**Prova.** Ora `CAPACITY` da solo non spegne più il confronto. `sums4/sum_test 3 2 300000 300` dà errori dei bus `9ff` (il bit 11 è `CAPACITY`) e "0 buses given up".

**Effetto.** Il piano dichiara scoperto un caso che è coperto. **Correzione:** scrivere "dopo una fermata con `mixed` acceso e la somma che non torna".

## Risposte alle domande
- **`mixed` è la condizione scritta nel §2? Sì.** Ho letto tutti i casi e ho fatto un banco mio per `pk_slave` da solo (`/tmp/ua/rv_k/u`), con un chip a caso molto guasto.

| Posti | Storie | Fermate | `mixed` acceso | `mixed` sbagliato | Falsi allarmi |
| --- | --- | --- | --- | --- | --- |
| 16 | 19.999 | 8.483.844 | 11.760 | 0 | 0 |
| 32 | 11.999 | 5.560.228 | 1.675 | 0 | 0 |
| 64 (misura vera) | 11.999 | 6.090.871 | 364 | 0 | 0 |

  Con 8 posti, misura che non si usa, esce il rilievo 1 (19 volte, poi il banco si ferma da solo per troppi errori). Il caso trovato lì mi ha portato alla storia con 64 posti.
- **Il banco sa fallire? Sì.** Cinque errori messi apposta in `mixed` (stesso ciclo, metà richiesta, riscrittura dopo, `ack`, risposta nel ciclo della richiesta): tutti trovati.
- **Falsi allarmi dal controllo dei cicli delle richieste? Nessuno** nelle prove della tabella; prima di un errore 7, 8 o 11 l'ordine regge anche con numeri riusati.
- **Un chip buono può dare un falso allarme? Non ne ho trovati.** Nel mio banco `mixed` non si è mai acceso senza un errore 7, 8 o 11 prima. Modo 0, 60.046 cicli: nessun allarme.
- **Si scusa un guasto oltre quello che è scritto? No.** Serve `mixed` acceso in quella fermata.
- **Un test può passare quando dovrebbe fallire?** Non ho trovato una prova che passi per errore. Manca solo la storia del rilievo 1. Nelle cartelle `mut4` già prodotte, i mutanti `orders`, `broad`, `no_doubt`, `log_only`, `mixed_halfway`, `mixed_same_cycle` e `mixed_after` risultano trovati nelle storie.
- **Numeri del piano:** rispetto alla versione prima, 44 operazioni e 4 registri in più con 0, 2, 6 e 20 core, come dice il piano. Il totale rispetto alla logica senza somme non l'ho rifatto.

## Che cosa ho eseguito
- `sum_test` di questa versione: modo 3, semi 1-5 a 300.000 cicli con 300 guasti; storie 1-3 e 5000-5300 con 40 guasti. Tutte buone, nessun guasto mancato.
- Un modo a caso in più dentro `sum_test`, sui due bus insieme: oltre 700 corse da 3.000 cicli nell'ultima versione, nessun errore.
- Passate fatte da me: correttezza, test, tempi e stessi cicli, contratto fra logica e lettore, sicurezza, prestazioni, manutenzione, documenti. In questa copia di gstack c'è un solo file specialista (`cross-cutting`) e `checklist.md` non esiste. Gli script di gstack (registro, `gate`) non li ho lanciati. Secondo modello (Codex): non lanciato.
- **Non fatto:** corse con UVM e motore interi, `sum_all.sh` e `sum_mutants.sh` completi.
- Gate edits: tolti i mutanti `late_cover` e `capacity`, perché il codice che cambiavano non c'è più; ne entrano 5 nuovi. Giustificato.

## Verdetto
**PULITO** (zero critici e zero alti provati). CRITICO 0, ALTO 0, MEDIO 1, BASSO 1.
