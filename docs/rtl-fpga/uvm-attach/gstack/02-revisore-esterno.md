# Revisore esterno sul piano, giro 1 (25/12/2026)

**Esito: pulito.** 0 critici, 0 alti, 3 medi, 3 bassi. Tutti e sei si correggono con una frase nel piano.
Nessuno porta a un risultato sbagliato in silenzio: fermano una prova, o la fanno fallire senza motivo.

Letti: il piano, l'incarico (paragrafo 2 e testo 2), `uvm-packets`, `uvm-reference-bench`, `lr10-program`, `motore.cpp`. Non ho letto gli altri file di `gstack/`.
Non ho eseguito il chip nel modello né in Verilator: le prove qui sotto sono piccole e separate.

## Rilievi

**1. MEDIO: un messaggio perso non dà `UVM_FATAL [LINK]`, lascia i due programmi appesi (§5, prova 4).**
Il collegamento è domanda e risposta (§1). Le due difese scritte guardano un messaggio **arrivato**: numero, ciclo, somma, ordine. Se la risposta si perde non arriva più niente da guardare.
La prova 3 parla di "non resta appeso" solo per un programma interrotto. L'incarico chiede che il guasto "perso" sia visto.
- Prova: due capi di un socket, messaggi con numero, ciclo e crc32, risposta 3 persa: `risposta 1 buona`, `risposta 2 buona`, `UVM ancora appesa dopo 10 s: True`.
- Correzione: terza difesa, un tempo massimo di attesa nei due programmi, che dà `UVM_FATAL [LINK]`. Deve essere più lungo della corsa più lunga tra due fermate:
  4.094 cicli, cioè 8,5 s a 480 cicli al secondo, di più sul 5×5.

**2. MEDIO: il chip guasto non si converte con le "tre cose" di §4.**
`faults.py` mette nel package anche `int nth = 20`, usato dai guasti 1 e 6 (`fnx_acks == fnx_fault_pkg::nth`). Il piano cambia la scelta, l'ordine delle dichiarazioni e `hits`; `nth` non è nominato.
- Prova: modulo di 5 righe con quella variabile di package e la scelta già come ingresso, `converti_lr10.py verilog --top top`:
  `ERRORE: operazione sconosciuta llhd.prb`, codice 2. Con `parameter int nth = 20`: convertito, codice 0.
- Correzione: aggiungere la quarta modifica, `nth` costante a 20 (il banco di oggi non lo cambia mai nelle 32 righe).

**3. MEDIO: 3 delle 28 corse con i guasti non possono risultare uguali con `compare.py` non cambiato (§5, prova 2).**
`compare.py` vuole `END`, `CHECKS` e `REQUESTS` in tutte e due le corse. Il banco si ferma a 50 errori e in quel caso `END` non c'è.
- Prova: in `3x3-faults.txt` 3 righe dicono `no end`: guasto 2 con 8 agenti, guasto 7 con 4 e con 8. `compare.py` su due registri uguali con 50 errori e senza `END`:
  `NOT COMPLETE: run A has no END`, codice 1. UP lo evitava con `+QUIT=1000000` (`check_live.sh`, riga `X="$X +FAULT=...`). Il piano non lo dice.
- Correzione: scrivere che la prova 2 usa `+MAX_CYCLES=300000 +QUIT=1000000`, e che il controllo 1 di §4 usa invece il limite normale di 50, altrimenti le 32 righe non tornano.
  Aggiungere una corsa con il limite a 50 nel collegamento: lì UVM finisce da solo a metà e il motore non deve chiamarlo guasto.

**4. BASSO: la prova "a ogni ciclo `stop_next` = `stop` del ciclo dopo" fallisce anche se il passo è giusto (§2).**
`stop` dipende anche da due ingressi, `limit` e `draining`, che l'host cambia proprio alla fermata.
- Prova: `logic_6.fnx` nell'interprete FNX-IR, 30 cicli, limite 8 alzato di 8 a ogni fermata: diversi ai cicli 9, 17 e 25 (previsto 1, visto 0), cioè a tutte e tre le fermate per il limite.
  In tutti gli altri cicli sono uguali: la scelta di `stop_next` è giusta, è la prova a essere scritta male.
- Correzione: confrontare con `stop` calcolato **prima** che l'host scriva `limit` e `draining`.

**5. BASSO: fermandosi in punti diversi cambiano anche le attese a caso (§5, prova 3).**
In `pk_agents.svh` ogni sequenza estrae prima le parole di `a_ready` (`repeat (words)`) e poi i ritardi (`repeat (delays)`), dallo stesso generatore. Quante per volta dipende da quando ci si ferma, quindi
lo stesso seme dà attese diverse e "stesso risultato" non vale. La prova 2 fissa le attese registrate, la 3 non lo dice.
- Correzione: "con la stessa tabella delle attese (`+STIM`) della corsa senza fermate in più".

**6. BASSO: le 2 ore di §7 non tengono conto della misura sul 5×5.**
- Prova: 5 numeri di agenti × 10 ripetizioni × 133.587 cicli (`5x5-good.txt`) = 6,68 milioni di cicli. Il 5×5 con la logica ha 606.594 operazioni contro 188.842: 3,2 volte.
  Se il tempo cresce con le operazioni (stima mia), 2.000 cicli al secondo sul 3×3 diventano circa 620, cioè circa 3 ore solo per la prova 5.
- Correzione: scrivere circa 3 ore per la prova 5, oppure chiedere una velocità più alta.

## Controllato, e va bene
- **La fermata un ciclo prima.** `motore.cpp` calcola le uscite dallo stato di inizio ciclo e dopo il ciclo i registri per nome hanno già il valore nuovo: la spiegazione di §2 è giusta.
  Nel chip convertito `stop` dipende da 70 registri, 0 memorie e 2 ingressi: il passo non si ferma da solo.
- **Scrivere le attese a chip fermo.** Il compilatore anticipa 132 letture di memoria, nessuna nella logica dei pacchetti. I posti nuovi di `pk_need` sono sempre quelli già passati.
- **Nomi.** I 14.507 registri convertiti ci sono tutti nel programma compilato, più i 132 delle letture anticipate; 831 memorie, nessun nome doppio.
- **Difesa senza somma.** Ogni anello riceve al massimo un pacchetto per ciclo: "dopo la fermata prima, non oltre questa, crescente" è vero per le corse buone.
- **Incarico.** Le sei prove di chiusura hanno tutte un posto nel piano; 12 corse buone, 28 con i guasti e 32 righe sono i numeri giusti. File permessi, licenza e zero macchine sono rispettati.
- **Memorie ogni 1.000 cicli** invece che a ogni ciclo: meno di quello che chiede l'incarico, ma dichiarato, e la prova 2 confronta ogni pacchetto. Non è un rilievo.
- **Conti:** 171.033 / 482 = 5,9 minuti; circa 7 milioni di cicli a 480 al secondo = 4 ore. Tornano.
