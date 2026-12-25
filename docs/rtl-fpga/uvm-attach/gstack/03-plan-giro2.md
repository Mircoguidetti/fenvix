# Piano "pacchetti UVM attaccati al motore": gstack `plan-eng-review`, giro 2 (25/12/2026)

**Esito: PULITO. 0 critici, 0 alti, 1 medio, 3 bassi.** Il piano, eseguito com'è scritto, copre le sei prove dell'incarico. Non ho trovato un punto
che dia un risultato sbagliato in silenzio nelle prove richieste. Il medio riguarda messaggi d'errore che nessuna prova tocca.

Revisore nuovo, che non ha scritto il piano e non ha letto gli altri rapporti. Skill seguita a mano: script di gstack e Codex non installati,
nessuna domanda alla persona. Nessuna prova pesante lanciata: ho letto il codice e interrogato i file già pronti in `/tmp/ua/probe`.

## Rilievi

### 1. MEDIO (sicurezza 9/10): la lettura dei campi d'errore è codice nuovo, e le prove ne toccano una parte piccola
- **Fatto.** `pk_attach.cpp` riscrive in C++ quello che oggi fa `uvm-packets/tb/pk_taps.sv` (`push_error`, righe con `t.a_addr = pk_tile.x_a_addr`...). La logica ha
  52 tipi di errore: 40 in `pk_tile.sv` (`ERRS = 40`) e 12 in `pk_slave.sv` (`ERRS = 12`).
- **Prova.** In `uvm-packets/results/3x3f.txt` i 7 guasti fanno scattare nella logica solo: misura sbagliata di un ReleaseAck (guasto 6, senza numeri nel testo), finestre
  senza traffico, richiesta troppo vecchia (guasto 1). `RESULT`, `DATA` e `COHERENCE` nascono in UVM. UP provò gli altri con 882 corse rovinate
  (`corrupt.py`, `checks_seen.txt`); il piano non rifà niente del genere e non lo dice.
- **Che cosa succede.** Un campo scambiato, per esempio `x_c_addr` al posto di `x_a_addr`, passa tutte le prove 1-4: l'errore si vede, ma con un indirizzo sbagliato.
- **Stesso buco, secondo esempio.** Sui bus il posto da leggere sta **dentro** l'evento: `h = pk_slave.head[ev[5:0]]` (`pk_taps.sv:78`). Di solito il posto è uguale al numero
  dell'evento, quindi si può chiedere tutto nel viaggio 2. Se il chip usa due volte la stessa sorgente (errore `e[3]`) no: richieste ai posti 3 e 4 con sorgente 5, la risposta alla prima
  dà un evento che indica il posto 4. Chi ha chiesto il posto 3 consegna la richiesta sbagliata.
- **Correzione.** Nella prova 1 Verilator è già nello stesso programma: legargli `pk_taps.sv` com'è e confrontare, a ogni fermata, quello che dà con quello che dà `pk_attach.cpp`.
  Poi a chip fermo mettere valori a caso, diversi per ogni campo, in `err`, `x_*`, tabelle ed eventi, uguali per i due lettori: ognuno dei 52 bit almeno una volta. Costa pochi secondi.
  Se il posto scritto nell'evento non è fra quelli chiesti, un viaggio in più, contato nella prova 6. L'incarico non lo chiede: per questo non è alto.

### 2. BASSO (10/10): i registri tolti dal convertitore sono quattro, non tre
- **Prova.** Confronto dei nomi di `u_mem` e `u_mmio` in `both.fnx`: a `u_mmio` mancano `u_watch/longest`, `u_watch/windows`, `u_watch/from` **e `row_q`** (512 bit, `pk_slave.sv:143`). In `u_mmio` non
  c'è memoria, quindi `row_q` riceve sempre 0.
- **Effetto.** Con l'elenco chiuso di tre e la regola "ogni altro nome che manca ferma tutto", il confronto fatto dai registri del Verilog si ferma da solo. Rumoroso, non pericoloso.
- **Correzione.** Aggiungere `u_mmio/row_q` all'elenco e controllare anche lui a 0. Dire che la regola vale nei due versi solo per `pk_logic`; per il chip vale da FNX-IR a Verilator.

### 3. BASSO (9/10): `nth` costante, ma i banchi lo scrivono
- **Prova.** `uvm-reference-bench/uvm/tb.sv:73` e `uvm-packets/tb/tb_pk.sv:209`: `$value$plusargs("FAULT_NTH=%d", fnx_fault_pkg::nth)`. Se `nth` diventa costante **nel package**, i banchi, che non si devono
  cambiare, scrivono su una costante.
- **Correzione.** `sel`, `nth` e `hits` restano variabili nel package; il 20 fisso si mette solo dentro il chip. Scrivere che `+FAULT_NTH` lì non ha più effetto.

### 4. BASSO (8/10): l'orologio di paragone non è nella tabella dei tempi
- **Prova.** "UVM da solo" di UP §4 (c) legge `packets_N.trace`, fatti dalle registrazioni **lunghe** del 5×5: 506.181 cicli (`measure_uvm.sh`, `results/measure.csv`). Il 5×5 in Verilator fece 133.587 cicli
  in circa 135 s (`results/5x5.txt`): due registrazioni sono circa 17 minuti, più i programmi da costruire. La sezione 7 non le conta.
- **Correzione.** Aggiungere la riga, oppure scrivere che si usa la registrazione corta e che il rapporto fra le macchine ha quell'errore in più.

## Che cosa ho controllato e regge
- **Fermata.** Il cono di `stop` rifatto da me su `both.fnx`: 70 registri, 0 memorie, ingressi `limit` e `draining`. Con i valori futuri è la stessa cosa che il banco di oggi vede dopo il fronte.
- **Letture anticipate.** 132 nel programma (`prog.lavoro/chip.fnx`), tutte legate alla loro memoria: 0 in `pk_logic`. Dipendono da come si divide il chip fra le FPGA:
  con `stop_next` il programma cambia, quindi lo script va lanciato su **ogni** programma, 3×3 compreso.
- **Nomi.** 456 registri su 900 hanno il punto (144 + 96 + 120 + 96). Le 831 memorie del chip sono le stesse 831 del programma, senza copie: una scrittura basta.
- **Modello tradotto.** Letto `native_gen.cpp` contro `motore.cpp`: riporti, sottrazioni, SEND in ritardo, scritture in volo, passaggio fra i pezzi. Nessun errore trovato; decide il confronto a ogni ciclo.
- **Guasti.** 32 righe = 8 scelte per 4 numeri di agenti. `tiles.txt` si scrive in `prepare.sh`: la riga in più in `tiles_connect.svh` va messa dopo, se no i core contati sarebbero 7.
- **Collegamento.** Al più un pacchetto per ciclo in ogni anello: "ciclo crescente" è giusto. Fra due fermate al più 4.094 cicli.
- **Conto del 4×.** `uvm_verdict.py` accetta i numeri così come sono; la correzione fra macchine va solo a nostro sfavore.
- **Tempi.** I cicli delle prove 1, 2 e 5 tornano con i risultati di UP e BR.

## Che cosa NON ho verificato
Se il 5×5 sta nel container, i 2.761 cicli al secondo, se il convertitore accetta il chip guasto riscritto: sono già dichiarati nel piano.
