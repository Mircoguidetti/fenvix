**1 critico, 0 alti, 1 medio, 2 bassi. Corsa (caricatore, run, backend, places): PULITO (0 critici, 0 alti, 1 basso). Porta (cl.c, aws.c e le loro prove): NON PULITO (1 critico, 1 medio, 1 basso).**

# Programma host v4: revisore esterno (25/12/2026)

## Risposta breve
- (a) Valore sbagliato senza errore: **sì, in un caso raro e riprodotto** (C1). Negli altri casi provati no.
- (b) Blocchi, lotti o crediti persi o doppi: nessuno trovato. Errore su macchina sana: sì, se arriva un segnale durante un DMA (M1).
- (c) Scritture dove non si deve nella memoria del computer: nessuna trovata (codice letto, banco che controlla gli indirizzi).
- (d) Resti del programma di prima: nessuno trovato, tranne il caso C1, dove i registri del caricamento non arrivano.
- Le prove di chiusura vedono quello che dicono, con due limiti: M1 (il banco dà un errore che il driver non dà) e B2 (due guasti non visti e non dichiarati).

## Cosa ha verificato / cosa NON ha verificato

**Verificato, con comandi eseguiti qui:**
- `make`; `cl.py --sequences 4 --first 90000`, `runs.py --sequences 10 --first 900000`: RIGHT.
- `cl.py --sequences 50 --first 880000 --often lost_access`: RIGHT, 50 sequenze nuove, 71 programmi.
- Accessi persi a caso, anche molti nella stessa azione (mio `many.py 100 110`): 251 azioni, 125 con almeno un accesso perso, 36 con 9 o più. Valori sbagliati: 0.
- Scheda muta per 4 ms che comincia in ognuno dei primi accessi del primo caricamento (30 punti con 33 istruzioni nel core 0, 40 con 988 e con 989; `count.py`): da qui C1.
- Accessi persi durante `fnxrt_open` (`opens.py`, 60 aperture; `size.py`, una lettura persa in punti diversi): da qui B1.
- Segnale durante deposito, fotografia, caricamento (`sigs.py`, con il banco cambiato in una copia): da qui M1.
- 14 guasti miei: 9 visti, 5 no (vedi B2). Più uno di prova con 3 FPGA (`twice3.py`).
- 6 guasti di `faults.py` legati ai rilievi 06/06b: 6 su 6 visti.
- Letti: `src/`, `include/`, `machines/cl.cpp`, le prove, PIANO, incarico, SCAMBIO, la parte RTL di CL, scambio, consegna e raccolta, i documenti AWS sulla shell, il sorgente del driver xdma.

**NON verificato:**
- Scheda F2 e shell vere. Il driver xdma l'ho letto, non eseguito.
- Che cosa fa davvero la shell con una lettura OCL scaduta: AWS parla di risposta tutta a 1 per gli accessi scaduti, il banco fa lo stesso. Su scheda non è provato.
- Allineamento dei buffer: il driver rifiuta (EINVAL) se l'hardware chiede un allineamento maggiore di 1 (`check_transfer_align`, `cdev_sgdma.c`). Il valore sta in un registro della scheda: ho cercato nel sorgente e nei documenti AWS e non c'è. Da guardare alla prima prova su F2.
- 4-8 FPGA (provate fino a 3).
- Non rifatte, come chiesto: le prove lunghe intere. Non rifatti nemmeno `faults.py` completo, `map.py --change`, `pico.py` e i sanitizer.

## I rilievi di prima (06 e 06b), ricontrollati
Li ho letti dopo la mia lettura.

| Rilievo | Esito | Come |
| --- | --- | --- |
| 06/06b C1, scritture OCL perse | chiuso | `many.py`: 0 sbagliati; 50 sequenze `lost_access` RIGHT |
| 06b A1, secondo programma senza reset | chiuso | guasto visto due volte, in `runs` e in `programs` |
| 06b M1, tempo guardato dopo le parole | chiuso | guasto visto da `late` |
| 06b B1, conto delle riletture non arrivato | chiuso | guasto visto da `lost` |
| 06 B1, BAR0 lasciata aperta | chiuso | guasto visto da `cl` |
| 06 M1, FPGA morta scelta male | chiuso | solo letto nel codice delle prove |
| 06 B2 e B3, elenchi dei file e PIANO §4.6 | chiusi | solo letti |

## Rilievi

### C1. CRITICO (porta). Il conto delle parole parte da una lettura fallita, e un blocco perso passa per arrivato
**Dove:** `src/cl.c` r. 66-74, `write_block`: `peek(..., V4_CL_WORDS, &before)` poi `if (now - before == n) return 0;`.

**Contratto violato:** incarico (a), nessun valore sbagliato senza errore quando la scheda non risponde. CL.md, regola 9: 0x0C deve salire del numero di parole scritte.

**Che cosa succede:** se la lettura di `before` scade, vale 0xFFFFFFFF, e nessuno lo controlla. Allora `now - before` = conto vero + 1. Se il conto vero è n−1, il blocco risulta arrivato anche se non è arrivato niente.

**Prova:** `python3 /tmp/rev7-ext-build/t/count.py 989 13 16 3 4000000`. AFI appena caricata, 989 istruzioni nel core 0, scheda muta 4 ms, con lo stesso guasto del banco (`bench_lose`, tipo 3):
```
after 14: 804 lost, first read of 0xc; resets 0; load -> 0 ''; state: 'FPGA 0 core 0 register 0: 75d2, not 0'; run/read/[0, 129546780308955, 'want', 9]
```
Caricamento "buono", corsa "buona", `q` = 129546780308955 invece di 9, nessun errore. I conti: 989 + 34 parole di controllo = 1023 = 1024 − 1, e il blocco dopo sono i 1024 registri.

**Quanto è raro:**
- Il contatore si azzera solo quando si carica l'AFI, quindi succede nei primi blocchi dopo quel momento (o quando il contatore gira dopo 2^32 parole).
- Servono 989 istruzioni nel core 0. Con 988: 0 casi su 40 punti.
- Con 33 istruzioni si perdono le 34 parole di controllo: anche lì il caricamento dice 0, ma la corsa dà errore 7 (non è in silenzio).

Il voto resta critico perché il risultato è sbagliato e nessuno lo dice.

**Correzione:** non partire mai da un `before` tutto a 1. Rileggerlo fino a `LOOKS` volte e poi dare errore `FNXRT_EMACHINE`. Provata nella mia copia: stesso comando, 0 sbagliati su 3 (il caricamento si ripete e `q` = 9); 10 sequenze nuove `lost_access` RIGHT.
Un'attenzione, non provata: 0xFFFFFFFF può essere anche un conto vero, una volta ogni 2^32 parole, e allora l'errore resterebbe a ogni caricamento fino a una nuova AFI. Si evita leggendo anche l'identità (0x00): se è giusta, si rilegge il conto e gli si crede. Serve anche una prova fissa con 989 istruzioni, perché le sequenze a caso non la trovano.

### M1. MEDIO (porta). Un segnale durante un DMA dà un errore su macchina sana, e il banco simula un caso diverso
**Dove:** `src/aws.c` r. 36 e 45 (`errno == EINTR` → riprova); `machines/cl.cpp` r. 289 (EINTR senza muovere niente); `tests/faults.py` r. 105.

**Contratto violato:** incarico (b), nessun errore su macchina sana; banco fedele al driver.

**Prova dal sorgente** (`dma_ip_drivers`, `libxdma.c`, r. 63-68 e 3405-3437): l'attesa si può interrompere e non viene ripresa. Se arriva un segnale il driver ferma il motore e torna **ETIMEDOUT**, non EINTR, e scrive che il trasferimento può essere ancora in corso. Quindi il `continue` su EINTR non serve in questo caso, e il guasto "a DMA interrupted while it writes" prova un caso che questo driver non dà.

**Prova al banco**, con il segnale fatto come il driver (`sigs.py`):
- deposito: errore 5, `the DMA of 1 words to 0xc20e0 has failed`; stato perso, serve ricaricare;
- fotografia: errore 5 in 6 casi su 6; stato perso;
- caricamento: 6 su 6 si salva da solo.

**Conseguenza:** un timer con gestore, un profiler (SIGPROF) o Ctrl-Z e poi `fg` possono far perdere lo stato di una corsa lunga. L'errore si vede, nessun valore sbagliato.

**Correzione:** bloccare i segnali (`pthread_sigmask`) attorno a `pread` e `pwrite`. Non basta ripetere su ETIMEDOUT: le parole già passate farebbero salire 0x0C oltre n. Nel banco: muovere alcune parole e poi dare ETIMEDOUT. La correzione non l'ho provata: serve il driver vero.

### B1. BASSO (corsa). Una lettura persa all'apertura dice "programma non adatto" invece di "la scheda non risponde"
**Dove:** `src/image.c`, `v4_read_sizes` (r. 20-28) e `suitable`: le misure lette non sono controllate contro la parola tutta a 1.

**Prova:** `size.py`, 2 FPGA uguali e sane, una sola lettura del DMA persa:
`code 3 the backend does not accept the program: FPGA 1 and FPGA 0 have cores with different sizes`.

**Conseguenza:** codice 3 (`EUNSUITABLE`) fa pensare a un problema fisso, e chi chiama non riprova. Riaprendo funziona. Nessun valore sbagliato.

**Correzione:** se una delle tre parole è tutta a 1, dare `FNXRT_EMACHINE` "does not answer".

### B2. BASSO (porta). Due guasti che contano non sono visti e non sono scritti in `faults.py`
1. **`c->on = 0;` tolto da `cl_reset` (`src/cl.c` r. 199).** Non visto da `loads`, `lost`, `map`, `reset`. Fa danno: con 3 FPGA e tre reset falliti le riletture contate passano da 127838 (giusto) a 128768 (`twice3.py`). Solo la statistica è sbagliata.
2. **`WRITES_LAND_NS` = 1 ns.** `late` resta RIGHT. Se il driver torna prima che le parole siano arrivate, darebbe errori su macchina sana.

Altri due non visti sono innocui, perché c'è una seconda difesa: "errori spenti e non riguardati" e "fine del reset non riguardata". Il quinto, "errori della macchina solo della FPGA 0", non è visto da `cl` ma lo vedono `--trouble 4` e `runs`.

**Correzione:** una prova con reset fallito e poi il conto delle riletture; in `late`, parole che arrivano dopo qualche microsecondo e che devono andare bene.

## Come rifare le mie prove
Programmi in `/tmp/rev7-ext-build/t`, banco cambiato in `/tmp/rev7-ext-build/x`, correzione di C1 in `/tmp/rev7-ext-build/cl.fixed.c`. In `/tmp/rev7-ext` non ho cambiato nessun sorgente.
