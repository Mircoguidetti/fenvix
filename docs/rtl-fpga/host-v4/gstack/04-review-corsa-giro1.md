**Esito: 0 critici, 1 alto, 3 medi, 1 basso.** NON PULITO

# Revisione della corsa dell'host v4, giro 1 (25/12/2026)

Skill gstack `review`, revisione completa. Codice al commit 776e113a, esportato in `/tmp/rev4-gstack`. Nel repository ho scritto solo questo file.

**Risposta alla domanda.** La corsa è giusta contro i contratti in tutto quello che ho provato, tranne un controllo che manca (A1). È giusta ma lenta con 8 FPGA (M1). Le prove vedono quasi tutti i guasti, ma non tutti (M2), e la prova dei guasti può dire RIGHT anche quando non ha provato niente (M3).

## Cosa ha verificato / cosa NON ha verificato
- **Verificato con prove:** `run.c`, `places.c`, `backend.c`, `common.c` sul modello; le correzioni del caricatore di 79507642; `check.c` come cambiato da e3dac028; 24 guasti miei e 28 dei 53 di `faults.py`.
- **Verificato solo leggendo:** i registri e gli stati usati dalla corsa contro `fnx4_macchina.sv`, `fnx4_passo.sv`, `fnx4_consegna.sv`; le regole di `fnxs_host.h`.
- **NON verificato:** la corsa sul circuito in Verilator e sulla CL vera (è il pezzo dopo); quanto dura davvero la lettura di un registro sulla F2 (il piano dice circa 1 µs, STIMATO: M1 dipende da quel numero); il firmware intero di PicoRV32 (ho fatto 60.000 cicli su 621.533); gli altri 25 guasti di `faults.py`.

## Rilievi

### A1, ALTO: una maschera su un programma senza fermata viene accettata, e la corsa non si ferma mai
**Dove:** `src/run.c:208-213` (`all_of_it`): nessuno confronta `c->mask` con `p.has_stop`.
**Contratto:** ISA v4 §2.6, punto 3: la maschera è «0 se il programma non ha la fermata». Il modello di riferimento lo controlla (`modello_v4.py:671`). Il nucleo non può farlo: guarda solo che ci sia un nome in `condizioni` (`runtime-host/src/run.c:181`), e non sa niente dei lotti.
**Prova:** programma `counter` di `chip.small()` con `condizioni: ["full"]` e nessun lotto `fermata`.
```
reference, mask 0: fine, j = 3
reference, mask 1: ErroreV4 maschera in un programma senza fermata (§2.6)
opened; warnings b''
run 20 with mask 1 -> (0, 20, 0, 0) b''
```
La libreria apre il programma senza avvisi. La corsa torna 0, 20 cicli fatti, "non fermata", parola 0.
**Conseguenza:** chi chiede di fermarsi a una condizione crede che non sia mai scattata, e nessuno gli dice niente.
**Quanto è probabile:** serve un programma con i nomi delle condizioni e senza i loro lotti. Su 150 programmi dei generatori delle prove non ce n'è nessuno: lo farebbe un compilatore che sbaglia. È ALTO perché è un controllo chiesto dal contratto che non c'è, non perché oggi rompa un programma.
**La prova non lo può vedere:** `tests/chip.py:123` e `:130` tolgono le `condizioni` proprio in questo caso, prima di scrivere il file.
**Correzione:** in `all_of_it`, errore se `c->mask` non è 0 e `has_stop` è 0. L'ho provata in una copia: la corsa torna l'errore 5 con il suo testo, e 60 sequenze a caso restano RIGHT. In più, togliere le due righe di `chip.py` e aggiungere il caso.

### M1, MEDIO: con 8 FPGA guardare i registri rallenta molto la corsa
**Dove:** `src/run.c:178-206` (`look`). Appena un giro non muove niente si leggono 4 registri per ogni FPGA, più quelli di `check`. Intanto nessuno svuota gli anelli né ridà i crediti. `poll_ns` (20 µs) si conta dalla fine dello sguardo, quindi non limita quanto dura.
**Prova:** la libreria vera su una macchina a eventi mia, 300 cicli. Periodo 18 µs (circa 4.500 cicli a 250 MHz, il Rocket di ISA §9), viaggio 3,5 µs, Q = 2, ogni FPGA con un lotto di ingresso e uno di uscita. Lettura di un registro 1 µs (STIMATO nel piano). Numeri in µs per ciclo:

| FPGA | Corsa | letture gratis | 4 letture per FPGA (solo `run.c`) | 6 letture (con 2 in `check`) |
| --- | --- | --- | --- | --- |
| 2 | a flusso | 18,0 | 18,1 | 18,1 |
| 2 | reattiva | 25,4 | 28,2 | 32,2 |
| 4 | a flusso | 18,0 | 18,3 | 22,2 |
| 4 | reattiva | 25,8 | 36,1 | 44,1 |
| 8 | a flusso | 18,0 | 26,3 | 34,3 (+90 %) |
| 8 | reattiva | 26,5 | 52,5 | 68,5 (+159 %) |

Le 2 letture in `check` sono quelle del piano §2: 0x08 della CL e registro 4 dello scambio.
**Conseguenza:** i risultati sono giusti, ma la macchina da 8 FPGA può andare a metà velocità o meno. Con letture da 0,25 µs il danno sparisce a flusso e resta circa il 20 % nella corsa reattiva. Il codice segue il piano (§4.6): è la regola del piano da cambiare.
**Correzione:** guardare i registri solo se da un po' non si muove niente, per esempio 10 volte `poll_ns`, e subito quando i cicli sono tutti consegnati. Provata in una copia (`now - r->moved < 10 * poll_ns` finché `delivered < end`): con 8 FPGA si torna a 18,2 e 26,4 µs, e 100 sequenze a caso restano RIGHT. Per un programma senza lotti per l'host serve ancora lo sguardo di prima, perché lì i cicli si contano da j.

### M2, MEDIO: la prova non vede quattro guasti veri
**Dove:** `tests/runs.py`, `tests/chip.py`, `machines/model.cpp:389`.
**Prova:** una riga cambiata per volta e la stessa prova di `faults.py` (160 sequenze da 20000). Esito ogni volta: codice 0. Con programmi fatti apposta il codice di oggi è giusto e quello guasto no.

| Guasto | Perché scappa | Che cosa succede davvero |
| --- | --- | --- |
| tolto `flush` dalla corsa | `p_flush` del modello non fa niente: i crediti partono da soli, contro quello che dice `fnx_port.h` | la corsa si blocca al ciclo 2: `nothing moves, no error; state/j/t: r/2/0` |
| fine corsa guardando solo lo stato, senza j (`run.c:197`) | manca una FPGA che non dice niente all'host e parte tardi | dopo una corsa buona da 1 ciclo un registro vale 671 invece di 1. È la regola del piano §4.4 |
| cassette cercate per registro e non per parola (`places.c`, `by_word`) | manca un registro di più parole mandato a un'altra FPGA | un deposito scrive il valore sbagliato: `FPGA 1 core 0 mailbox 1.1` |
| `arrives` sempre 1 (`places.c`) | la prova mette le uscite al loro posto per conto suo, e non guarda il posto che dà `fnxrt_info` | posti 0, 1, 2, 4 invece di nessuno, nessuno, 0, 2: `output silent1: bits set above the width` |

**Conseguenza:** una modifica futura può rompere queste regole e la prova dice ancora RIGHT. La prima la vedrà forse la prova sulla CL, che qui non c'è.
**Correzione:** nel modello far partire i crediti solo con `send` o `flush`. Aggiungere a `small()` due programmi: due FPGA indipendenti di cui una muta, e un registro da 48 bit mandato a due FPGA con alcune uscite fuori dai lotti. Leggere le uscite dal posto di `fnxrt_info`. Mettere i quattro guasti in `faults.py`.

### M3, MEDIO: `faults.py` dice RIGHT anche se la prova sotto non è mai partita
**Dove:** `tests/faults.py`, `one()`: conta come "visto" qualunque codice diverso da 0, e nessuno prova prima la copia senza guasti.
**Prova:** un "guasto" che aggiunge solo uno spazio, con il modello che non si trova (`HOST_V4_MODEL=/tmp/none/model.so`):
```
seen   runs    no fault at all: OSError: /tmp/none/model.so: cannot open shared object file: No such file or directory
1 of 1 seen
RIGHT
```
Lo stesso con tre guasti dell'elenco: `3 of 3 seen`, `RIGHT`.
**Conseguenza:** `faults.py` costruisce solo `tests.so`, non il modello. Se il modello manca o non si apre, tutti i guasti risultano visti. Il conto "tutti visti" allora non vale niente. Nelle mie prove, con il modello al suo posto, i 28 guasti rifatti sono visti per il motivo giusto.
**Correzione:** prima dei guasti, ogni prova sulla copia non cambiata deve dire RIGHT; e un guasto è visto solo se nel testo c'è `DIFFERENT`, o se scade il tempo.

### B1, BASSO: se il programma host resta fermo più di 2 secondi, una corsa buona può finire con "nothing moves"
**Dove:** `src/run.c:203-204`. Il tempo massimo si confronta con l'orologio, senza riguardare prima gli anelli.
**Prova:** 400 corse a flusso da 20 cicli, orologio che salta di 3 s in un punto a caso. 371 bene, 29 con `nothing moves, no error; state/j/t: s/20/0`: le FPGA hanno finito, l'ultimo lotto è già nell'anello. In 400 corse reattive: 0.
**Conseguenza:** la corsa si perde e serve un caricamento. Nella prova succede solo se il salto cade alla fine della corsa, negli ultimi microsecondi: con corse lunghe è molto raro. Serve un Ctrl-Z, un debugger o una macchina virtuale ferma.
**Correzione:** quando il tempo scade, fare ancora un giro degli anelli prima di dare l'errore.

## Che cosa ho provato e non ha dato problemi

| Prova | Esito |
| --- | --- |
| `make`, senza avvisi del compilatore | bene |
| `runs.py`, semi nuovi: 400 sequenze da 700000 | RIGHT |
| `runs.py` con AddressSanitizer e UBSan, libreria e modello: 40 sequenze da 810000 | RIGHT |
| `loader.py`, 10 programmi, 800 rotti, 60 `storms` | RIGHT; 87 controlli su 88 scattati |
| `pico.py`, 60.000 cicli | RIGHT, uscite uguali all'interprete a ogni ciclo |
| programma mio: registro da 48 bit verso 2 FPGA, uscite che non arrivano, Q da 1 a 4; 100 sequenze | uguale al riferimento |
| programmi miei: FPGA muta che parte tardi, corse da 1 ciclo, corsa più lunga di `wait_ns` | bene |
| 28 guasti di `faults.py` | tutti visti |
| 24 guasti miei | 12 visti, 12 no |

**I 12 guasti non visti.** Quattro sono in M2. Gli altri otto, letti uno per uno, non cambiano il risultato sul modello: stato letto prima di j (nel modello lo scolo dura troppo poco per vederlo, lo può vedere solo il circuito), cambio che non fa ripartire il tempo, errori non guardati nello svuotamento, `flush` tolto dallo svuotamento, j più alto invece del più basso per i programmi muti, gruppi dopo la fermata, un gruppo solo alla volta (più lento), una FPGA oltre la fine (scatta il tempo massimo).

**Correzioni del caricatore (79507642), rilette:** il primo errore resta nel testo, il controllo delle uscite costanti, i caratteri di controllo negli avvisi, i casi nuovi della prova. Nessun rilievo. Il testo «at the first attempt» non lo guarda nessuna prova.
**`check.c` in e3dac028:** le uscite che non arrivano non hanno più un posto. È quello che chiede `fnx_backend.h`, e il programma da 48 bit lo conferma.

**Letto e giusto:**
- la finestra di 16 + Q cicli sta nei 32 posti (Q al più 4);
- ogni credito trattenuto torna prima della fine della corsa;
- il gruppo di un ciclo si chiede prima di consegnare il ciclo, e in modo reattivo solo dopo il ciclo prima;
- j si legge prima dello stato;
- gli ingressi vecchi li butta la macchina, e la corsa dopo ha un numero nuovo;
- un errore qualunque porta a un `reset` nel caricamento dopo.

I miei programmi sono in `/tmp/rev4-gstack-work/mine`: non sono nel repository.

## Parti della skill
- **Eseguite:** `SKILL.md` (sicurezza, passi 1, 3, 4, 5 in sola lettura, 5.8), `sections/review-army.md`, `specialists/cross-cutting.md`, `gate-integrity.md`. In questa versione c'è un solo specialista, quello trasversale, e non c'è `checklist.md`: lo specialista l'ho fatto io, senza lanciare altri.
- **Danno che non si può annullare (passo 4):** nessuno. Il codice non cancella dati e non spende; il peggio è un risultato creduto buono.
- **Pre-Landing Review: 5 issues (1 critical, 4 informational).** Per la skill un controllo che manca (A1) è `CRITICAL`; nella scala di questo progetto è ALTO.
- **Gate edits:** none: nessun controllo allentato nei commit guardati.
- **Saltate:** telemetria, configurazione, aggiornamento, `gstack-review-log`, `gstack-gate-diff`, `gstack-review-precision` (gstack non è installato). `edge-case-audit.md` letto ma non eseguito: Codex non c'è, e il revisore esterno è un lavoro a parte.
- **Base coverage:** nessun diff contro `main`: ho letto i file interi del commit 776e113a.
