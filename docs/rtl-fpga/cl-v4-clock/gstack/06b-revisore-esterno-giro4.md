# Clock dei core separato: revisore esterno, giro 4

Commit `d94d83c4`, copia `/tmp/rev06b/repo`. Nessun file del repository è stato cambiato: le prove con modifiche sono in copie sotto `/tmp/rev06b`.

**Esito: pulito.** 0 critici, 0 alti, 1 medio, 2 bassi.

## Cosa ha verificato / cosa NON ha verificato
**Verificato, eseguito qui:**
- `run_tests.py lint control constraints`: passa. 15.816 casi del clock perso attorno al reset, 0 sbagliati; vincoli 49 su 49.
- `run_tests.py --quick fifo crossing connections bridge reset start wires`: passa. 2.672 bit, 36 gruppi, 25 catene, 205 collegamenti e 7.071 bit, come scritto in `RISULTATI.md`.
- CL intera a frequenza a caso, 250 e 187,5 MHz: `shell reset` 0, 5, 10, 20, 30 (i semi che al giro 3 fallivano), `clock lost` 0 e 1, `full` 0, `full no rst` 0, `circuits` 0: tutto passa.
- Guasti: i 267 testi da cambiare ci sono tutti, una volta sola. Lanciati fino in fondo solo 22, 23, 25, 26, 27: come devono essere (la corsa si è fermata al mio limite di 290 s).
- Cinque errori miei in `fnxk_control.sv`: quattro visti (LOST che riparte da solo, reset del generatore tagliato, attesa di 4 cicli invece di 32, limite di 127 invece di 1.023). Il quinto non si vede perché cambia solo il limite da 1.023 a circa 1.015 cicli: non è un difetto.
- Richiesta più lunga a 170 MHz, che i documenti danno come stima: misurata 6,71 µs su 2 programmi. La stima di 6,7 è giusta.
- Innesto del circuito provato in una copia seguendo `INNESTO.md` §1: `fai_ponte.py --controlla` passa; i guasti che non trovano più il testo sono proprio il 99 e il 153; con la riga 0x34 in `CL.md`, `prova_mappa` passa ancora. Righe citate del kit AWS e di `prova_design.py`: giuste.

**NON verificato:** i 271 programmi interi, `headers`, gli altri guasti, `crossings.py --faults`, `space.py` (corse lunghe su GitHub); i comandi AWS dopo l'innesto, che non sono ancora scritti; Vivado e la scheda veri.

**Dati persi, doppi o fuori ordine; host o shell bloccati con il clock dichiarato perso:** nessun caso trovato.

## Rilievi

### 1. MEDIO: `INNESTO.md` non dice che la prova 1b perde il suo termine di confronto
**Dove:** `docs/rtl-fpga/cl-v4-clock/INNESTO.md:46`; `run_tests.py`, `same_as_before`; `bench/clock_cores.py`, modo `base`; `measure_crossing.py`, stesso modo.

La prova 1b confronta il nostro top a passaggio spento con quello di `cl-v4-exchange`, che legge i file di `core-v4-shell/rtl/`. Dopo l'innesto quei file **sono** i nostri: il circuito di E2 non è più lì. `INNESTO.md` dice solo "le nostre prove restano in `cl-v4-clock/`" e non nomina né 1b né la copia ferma `cl-v4-exchange/frozen/e2/`.

**Prova**, nella copia con l'innesto del circuito fatto e `cl-v4-exchange/sources.txt` aggiornato (`make_rtl.py`: "as they should be"):

    same_as_before(('mirror', 0))
    (False, "mirror 0: 813f798597857b8b/67276 and there wrong: does not build: verilator fallito: ...")

Nella copia `cl_cores.py` non ha ancora i due clock, come chiede la riga 46. Con quelli si potrebbe costruire, ma il confronto sarebbe fra il circuito nuovo e se stesso, non con E2 (questo l'ho letto, non eseguito).

**Conseguenza:** si rompe anche la prova 8, che l'incarico chiede di rifare dopo l'innesto: il guasto "the crossing cannot be turned off" usa `same`, e `run_faults.py` pretende che senza guasti passi. Si vede subito, non è silenzioso.
**Basta:** scrivere nell'elenco con che cosa si confronta dopo (per esempio il top e il ponte fermi, con il core del momento).

### 2. BASSO: con il clock fermo e `locked` alto, 0x34 dice "buono", e la regola per il contratto non lo dice
**Dove:** `lab/rtl-fpga/cl-v4-clock/README.md:29`; `docs/rtl-fpga/cl-v4-clock/INNESTO.md:45`.

Il caso è dichiarato non coperto (README e `RISULTATI.md`), e il README dice (UG572, non ricontrollato da me) che il generatore abbassa `locked` se perde l'ingresso: serve un generatore guasto. Però il README dice che bit 0 = 1 e bit 1 = 0 rendono buoni i dati di un DMA, e in `CL.md` si porterebbe solo la regola "dopo ogni DMA si legge 0x34", senza l'eccezione.

**Prova** (`/tmp/rev06b/silent.cpp`, passaggio da solo, clock fermato a code aperte):

    clock stopped, locked high
    PCIS read: no answer after 100000 cycles
    read 34: 07d00001
    read 08: no answer in 100000 cycles
    read 34: not even taken in 100000 cycles
    dead 0 lost 0 mmcm_rst 0

La lettura non ha avuto risposta e 0x34 dice "attivo, non perso". Dopo una lettura OCL verso il ponte non risponde più nemmeno 0x34.
**Basta:** aggiungere l'eccezione alla riga 45 di `INNESTO.md` e alla frase del README.

### 3. BASSO: nel piano la richiesta più lunga ha il numero di un altro ponte
**Dove:** `docs/rtl-fpga/cl-v4-clock/PIANO.md:44`.

Dice "la richiesta PCIS più lunga (1.314 cicli, `CL.md` §3)" e poi 6,1 µs a 187,5 MHz. I due numeri non vanno insieme: 1.314 cicli a 187,5 MHz sono 7,0 µs, e a 170 sono 7,7. 1.314 è il ponte della fase 3; quello della v4 fa 1.137 cicli (`results/crossing_cost.txt`, riga `cl-v4-exchange`). I tempi in µs sono giusti (6,71 misurati qui a 170), il limite di 170 MHz resta valido.

**pulito**
