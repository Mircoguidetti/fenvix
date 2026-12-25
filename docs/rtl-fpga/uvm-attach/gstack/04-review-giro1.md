# Revisione gstack `review` (full, --all-specialists) di `lab/rtl-fpga/uvm-attach/`, commit 1048d007

**Esito: NON PULITO.** CRITICI 0, ALTI 1, MEDI 2, BASSI 4.
Non ho trovato errori nel motore, nel collegamento o nel conto. I difetti sono nelle prove: alcune passano anche quando non dovrebbero.

## Rilievi

**1. ALTO. `early_reads.py:11`: il controllo delle letture anticipate non può mai scattare.**
Cerca `u_logic` nel nome del registro aggiunto, ma il compilatore lo chiama sempre `anticipa/<numero>` (`anticipa.py`, `nome = f'{PREFISSO}{i}'`). Quindi "of the packet logic: 0" e uscita 0 escono sempre.
- Prova: ho aggiunto al programma 3×3 `anticipa/189513`, il numero di una lettura di `u_logic/u_mem/delay` in `prog.lavoro/chip.fnx`. Lo script risponde `154, of the packet logic: 0`, `exit 0`.
- Effetto: la regola del piano (§6, "se nel 5×5 una tocca una memoria scritta da UVM, ci si ferma") oggi non esiste. Resta solo il confronto con Verilator, dove si usa.
- Oggi il valore è giusto lo stesso. L'ho rifatto seguendo il `next` di ogni registro fino alla sua `memr` (`/tmp/rev1a/ant4.py`): 0 su 153 (3×3), 0 su 141 (3×3 guasto), 0 su 395 (5×5).
- Correzione: leggere `prog.lavoro/chip.fnx`, risalire da ogni `anticipa/*` alla memoria, fermarsi se una non si risolve. Più un caso che deve fallire.

**2. MEDIO. `attach_engine.cpp:265-275`: `--twin` non vede errori nello scambio fra le FPGA.**
A ogni ciclo il gemello riparte dallo stato del motore, poi si confrontano solo registri padroni, uscite e memorie. Caselle, registri d'arrivo e copie no.
- Prova: in una copia ho rovinato un bit di **tutte** le caselle a ogni ciclo non controllato. `--twin 1:36` dice `TWIN cycles 36`, uscita 0. Con `--shadow` lo stesso motore si ferma al ciclo 3 (uscita 3).
- Effetto: la condizione del piano §3 ("stesso stato completo di `vcycle()`") non è provata da questa opzione, anche se il commento dice "same state, word for word". La prova 1 copre il buco dove gira.
- Correzione: confrontare anche `caselle`, le destinazioni di `scambi` e le copie. In più, se i cicli chiesti non si fanno tutti, uscire con errore: `--twin 5000:2000` su 70 cicli esce 0 senza dire niente.

**3. MEDIO. `link_faults.sh:12` e `:27`: verdetto e uscita sbagliati.**
- L'ultimo comando è `grep '| NOT '`, quindi l'uscita è rovesciata. Senza nessun programma: 0 visti su 106, **exit 0**. Con 106 SEEN su 106: **exit 1**.
- "Neither program may hang" non è controllato. Con programmi finti, UVM che scrive `[LINK]` e motore che esce 124 (tempo scaduto), tutte le 106 righe dicono `SEEN`. Per `die` non si guarda nemmeno che l'uscita del motore sia 9.
- Effetto: chi guarda l'uscita o il solo conto dei SEEN può prendere per buona una prova fallita.
- Correzione: SEEN solo senza 124 (e con 9 per `die`); elenco chiuso dei casi attesi "NOT SEEN"; stampare "visti X di N"; uscita 0 solo se tutto torna.

**4. BASSO. `table4.py:23` e `:57`: il "sì" a 4× si decide su numeri già arrotondati a due decimali.**
Prova: 22 agenti, 19,9 kHz, 5,5×, UVM a 2,585 µs. Stampa "at least 4x: yes", e più sotto "4x holds with UVM up to 2.57". Correzione: decidere sui valori non arrotondati.

**5. BASSO. `table4.py:60-65`: se 4× non si raggiunge nemmeno con UVM a zero, stampa "4x holds with UVM up to 0.00".**
Prova: 0,4 viaggi per ciclo, 19,9 kHz. Correzione: scrivere "mai".

**6. BASSO. `check.sh:12`: due corse diverse possono avere lo stesso nome.**
`+STOP_EVERY=5` e `+STOP_EVERY=-5` diventano entrambe `STOPEVERY5`. Nella stessa lista con `PAR=2` scrivono insieme lo stesso registro e lo stesso `.1.ops`. Correzione: tenere il segno nel nome.

**7. BASSO. `taps_test.cpp:29`: non si accorge se `pk_attach.cpp` non libera i posti.**
Prova: tolta la riga 276 (`pk_push_slots`), dà ancora `SAME: 300 trials`, perché i posti li ha già liberati `pk_taps.sv` nello stesso `pk_host`. Correzione: contare le chiamate dei due lati, o rimettere `last_slot` com'era prima della seconda lettura.

## Controllato e a posto
- **Concorrenza (`cycle`, `work`, `Compare`):** ordine di `left`, `task`, `go` letto caso per caso, nessuna corsa trovata. 3.020 cicli con 3 thread e Verilator accanto: `SAME`, 14.507 registri, 831 memorie, 3.001 confronti delle memorie.
- **Un bit cambiato (`--flip 40`):** visto subito, uscita 3.
- **`native_gen.cpp`:** ogni istruzione, riporti, ordine di letture e scritture, SEND a fine ciclo, confrontati riga per riga con `motore.cpp`. `native.so` di un altro chip: il motore si ferma con errore.
- **`link.h`:** letti lunghezze, messaggi a metà, chiusura, tempo massimo; provato "doppio" (domanda 6 e ultima): visto.
- **`pk_attach.cpp`:** campi, ordine al contrario degli elementi, limiti degli indici, tipo `svLogicVecVal` uguale all'intestazione di Verilator. `taps_test` 300 prove: uguale, 52 tipi di errore su 52; con `BREAK` 125 differenze viste.
- **`lookahead.py`:** `stop_next` giusto a ogni ciclo.
- **`check.sh`:** due corse interrotte (uscita 143) segnate `NOT VALID`, non uguali.
- **`faults_same.sh`:** le chiavi prendono esito, fine, errori, nomi e volte.
- **Tempi:** `cpu_ns` parte dopo il reset e arriva alla chiusura; `measure.sh` legge bene le colonne di una riga vera.
- **`table4.py` e `table4.sh`:** stessi numeri in tutti i 24 casi di prova.

## Limiti
- Ho usato un piccolo programma al posto di UVM (`/tmp/rev1a/src/uvm-attach/mini.cpp`), con corse corte. Nessuna corsa UVM intera, niente 5×5 eseguito.
- `faults_convertible.py` letto, non rilanciato.
- La skill ha un solo file in `specialists/` (`cross-cutting.md`): fatto a mano, senza altri agenti. `gstack-gate-diff` e `gstack-review-precision` girano; avvio, registro e Codex non lanciati.
- Gate edits: `noqa: E402` in `lookahead.py` giustificato; `[skip ci]` nei due commit, nessun controllo tolto.
