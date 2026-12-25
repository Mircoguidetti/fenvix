# Revisione esterna, giro 2: uvm-attach al commit 73f5424d

**Esito: PULITO** (zero critici e zero alti provati). CRITICO 0, ALTO 0, MEDIO 2, BASSO 2.
Prove su 3x3, 8 agenti, THREADS=1, file miei in /tmp/rev2b. Per i due medi ho usato una copia modificata di `attach_engine.cpp` (`/tmp/rev2b/src`), che mette guasti che l'originale non sa mettere.

## MEDIO 1. Due pacchetti scambiati fra due core passano in silenzio, e la corsa dice PASS
**Dove:** `pk_attach.cpp`, `in_time()` e `collect()`; `link_faults.sh` (elenco dei guasti e commento in testa).
**Perché:** il controllo guarda solo il ciclo, anello per anello. Due pacchetti di anelli diversi con cicli vicini restano in ordine anche scambiati. `link_faults.sh` prova `swapped` solo dentro lo stesso anello. La somma non aiuta se lo scambio viene prima (posto sbagliato letto dal programma host): è lo stesso punto in cui lo script mette i suoi guasti.
**Prova, corsa intera, somme accese:** alla domanda 4 scambio la prima testata di `t0/d_head` con la prima di `t1/d_head` (solo la testata, non i dati):
`PASS ... test finished at cycle 171056 | errors 0 fatal 0 ... FAULT struck 1 | exit 0, engine 0`. Nessun `[LINK]`. Le operazioni sono 19.420 come nella corsa buona, ma l'impronta è diversa (4cb880ed9345 contro d17c867378e9).
**Altre prove, 5.000 cicli:** su 8 scambi fra core, 1 visto da `[LINK]`, 6 non visti dal collegamento ma con errori `COHERENCE` o `DATA` di UVM (che darebbero la colpa al chip), 1 muto del tutto (quello qui sopra).
**Effetto:** il piano (prova 4) vuole `UVM_FATAL [LINK]` per ogni pacchetto «scambiato con un altro», e vuole scritto quello che resta scoperto. Il commento dello script dice scoperte solo le parole di dati: non è vero.
**Perché non è alto:** è un guasto messo apposta, non un errore visto nel codice di oggi; `check.sh` lo vede, perché confronta le operazioni riga per riga. Un banco senza quel confronto non lo vede.
**Correzione:** aggiungere a `link_faults.sh` lo scambio fra anelli diversi e scriverlo come scoperto; oppure far riportare nella risposta il nome e il posto di ogni lettura (copre l'errore di indirizzo sul lato host, non una testata già sbagliata nell'anello).

## MEDIO 2. `--twin` non vede una differenza nei registri senza nome
**Dove:** `attach_engine.cpp`, `one_cycle()`: prima di ogni ciclo copia nel gemello tutto lo stato del motore, poi confronta solo registri con nome, copie, uscite, memorie e scambi.
**Perché:** nel programma 3x3 ci sono 1.539 registri letti, mai scritti e senza nome (costanti; contati su quattro tipi di istruzione). Se il motore ne rovina uno, il gemello riceve lo stesso valore rovinato e i due danno lo stesso risultato sbagliato.
**Prova:** `--twin 1000:300`, un bit cambiato in uno di questi registri al ciclo 1006: `TWIN cycles 300 | exit 0, engine 0`. Eppure il chip è cambiato: alla fine 51.996 byte in salita invece di 56.172.
**Quanto pesa:** con `--shadow` acceso lo stesso guasto si vede: `ENGINE DIFFERENT ... cycle 1073`, uscita 3. Quindi la prova 1 copre il buco, ma «stesso stato completo» (piano, sezione 3) non è quello che `--twin` prova.
**Correzione:** confrontare anche i registri che il ciclo dopo legge prima di scrivere; più semplice: tenere una copia di quelli mai scritti e controllare che non cambino.

## BASSO 1. La prova `flip` accetta una differenza qualsiasi
**Dove:** `other_checks.sh`: basta `exit 5, engine 3`; il ciclo è stampato, non controllato.
**Prova:** la stessa condizione dello script, con una differenza al ciclo 300 invece di 4000: stampa `OK: flip | , cycle 300`. Se motore e Verilator fossero diversi per un vero errore prima del bit cambiato, lo script direbbe OK.
**Collegato:** `--flip 300` senza `--shadow` non fa niente, non avvisa ed esce con 0 (provato).
**Correzione:** pretendere `flipped bit` e `cycle 4000` nel log; rifiutare `--flip` senza `--shadow`.

## BASSO 2. Il viaggio in più per `ack` non è contato
**Dove:** piano, sezione 1 («nella prova 6 si conta»); `measure.sh`, `table4.py` e `table4.sh` usano solo i viaggi del socket.
**Prova:** nessuno script lo nomina. Peso sul 3x3: 153 fermate in 171.084 cicli, a 10 us l'una = 0,009 us per ciclo. Non cambia il verdetto, ma il piano lo promette.
**Correzione:** una riga nel conto, o nei risultati.

## Controllato e a posto
- **Ultima fermata:** `fewer` su `u_mem/ep` alla domanda 9: `LINK CLOSED BADLY ... records not read at the last stop`, uscite 5 e 4. `more` su `t0/c_wp`: `UVM_FATAL [LINK]`, uscite 5 e 4.
- **Corse fra thread:** motore costruito con il controllo delle corse di g++ (`-fsanitize=thread`), con `--shadow`, 1.501 cicli: nessuna segnalazione, 14.507 registri e 831 memorie uguali. Copre il thread di Verilator, non più thread del motore: quella parte l'ho solo letta (THREADS=1 per regola) e non ho trovato errori.
- **Conto a 4x:** `table4.py` e `table4.sh` su `fake.csv`, rapporti 1 e 1,3: 24 righe su 24 e 4 limiti su 4 uguali ogni volta.
- **Tempo misurato, letto:** (d) va dalla fine del reset alla chiusura, tutto il programma; (a) esclude i viaggi. Le colonne del CSV sono giuste su una riga `ATTACH` vera.
- **Script, letti:** `check.sh`, `link_faults.sh` e `faults_same.sh` contano le righe attese ed escono con 1 se ne manca una. Non ho trovato altri falsi «tutto bene».

**Non controllato:** 5x5, `measure.sh` dal vivo, THREADS sopra 1, i 7 guasti del chip, `link_faults.sh` per intero (era in corso), chi muore a metà (visto solo nel codice e nei log già presenti).
