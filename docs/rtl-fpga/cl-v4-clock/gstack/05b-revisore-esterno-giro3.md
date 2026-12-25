# Clock dei core separato: revisore esterno, giro 3

Revisione del commit `9d51b3f5` nella copia `/tmp/rev05b/repo`. Nessun file del repo è stato cambiato: le prove con modifiche sono in copie sotto `/tmp/rev05b`.

**Esito: non pulito.** 0 critici, 1 alto, 2 medi, 2 bassi.

## Cosa ha verificato / cosa NON ha verificato

**Verificato, con prove eseguite qui:**
- `run_tests.py --quick` su lint, wires, connections, constraints, fifo, crossing, start, reset, bridge: tutto passa.
- Passaggio da solo, semi da 0 a 8, 8 milioni di cicli l'uno: 0 errori.
- Passaggio spento uguale a E2: solo il caso `mirror 0`, 67.276 cicli.
- CL intera: gruppo `shell reset` completo (40 semi per 5 frequenze). **5 programmi su 200 falliscono** (rilievi 1 e 2).
- CL intera, a 200 MHz e a caso: `clock lost` semi 0-3, `full` 0, `full no rst` 0, `circuits` 0, `crashes` 0. Passano.
- Lettura di circuito, prove, controllo dei vincoli, documenti e script del kit AWS.
- Innesto provato in una copia: file copiati, liste aggiornate, prove di `cl-v4-exchange` lanciate in parte.

**NON verificato:**
- gli altri programmi `cores` e `rest` sulla CL intera, `headers`, il resto di `same`;
- `run_faults.py`, `crossings.py --faults`, `space.py`;
- `cl-v4-merge` dopo l'innesto;
- il comportamento di Vivado e della scheda veri;
- quanto dura davvero un reset della shell: nella specifica AWS (sezione "CL Reset", riga 210) la durata non c'è.

**Perdite, doppioni, scambi d'ordine tra i due clock:** nessuno trovato.

## Rilievi

### 1. ALTO: clock perso subito prima della fine di un reset della shell, il lato core resta spento

**Dove:** `lab/rtl-fpga/cl-v4-clock/rtl/fnxk_control.sv`, righe 37 e 44.

**Cosa succede.** `locked_f` arriva con qualche ciclo di ritardo. Se il clock cade negli ultimi cicli prima che il reset della shell finisca, `LOCK` vede ancora il vecchio "clock buono" e passa a `RESET`. Un ciclo dopo vede il clock perso e va in `LOST`. Da `LOST` si esce solo con un altro reset della shell, che su F2 l'host non può dare (`RISULTATI.md` riga 65). Il generatore viene fatto ripartire, ma nessuno lo ascolta più.

**Cosa contraddice.** `PIANO.md` riga 65: se dopo un reset della shell il clock non c'è, il reset del MMCM si ripete "finché parte". Anche la prova 4 (riga 85) chiede "poi reset e una corsa giusta".

**Prova:** `run_tests.py --mhz random "shell reset:5"`, tre volte su tre:

    WRONG random MHz, shell reset 5: Difference: cycle 42852: 0x34 reads 131072002 after the reset of the shell

131072002 = 2000 << 16 | 2, cioè "clock perso". Traccia degli stati (copia del circuito con una sola stampa in più):

    t=99706 st=UP    rst_f=0 locked=0 locked_f=1
    t=99708 st=UP    rst_f=1 locked=0 locked_f=1
    t=99709 st=LOCK  rst_f=0 locked=0 locked_f=1
    t=99710 st=RESET rst_f=0 locked=0 locked_f=0
    t=99711 st=LOST  rst_f=0 locked=0 locked_f=0

**Causa confermata.** In una copia ho cambiato solo la riga 44: nei primi 16 cicli di `RESET` un `locked_f` basso riporta a `LOCK` e non a `LOST`. Con questo, e con la correzione del rilievo 2, i semi 0, 5, 10, 20, 30 a caso, 250 e 187,5 MHz passano tutti (15 su 15). È una prova della causa, non una correzione rivista.

**Quanto pesa.** La finestra è di pochi cicli da 4 ns, quindi sulla scheda è rara. L'host non è ingannato: 0x34 dice "perso", e ricaricare l'immagine risolve. È alto perché una prova richiesta dal piano fallisce sempre, ed è lo stesso tipo di difetto dato per corretto al giro 1.

**La prova del passaggio da solo non lo vede:** 9 semi da 8 milioni di cicli, 0 errori.

### 2. MEDIO: la prova `shell reset` dà 4 errori falsi

**Dove:** `lab/rtl-fpga/cl-v4-clock/bench/clock_cores.py`, riga 134.

**Cosa succede.** `break_it` scrive `mem.on = false` ("moduli fermi") e poi, nel caso 3, fa ancora da 0 a 5 passi con il circuito acceso e il reset non ancora dato. Se in quei passi lo scambio usa il bus, cosa giusta, l'arbitro segna errore.

**Prova:** `run_tests.py --mhz random,200,250,225,187.5 "shell reset"`:

    WRONG random MHz, shell reset 10: FPGA 0: read with the modules stopped
    WRONG random MHz, shell reset 20: FPGA 1: read with the modules stopped
    WRONG 250 MHz, shell reset 10: FPGA 0: write with the modules stopped
    WRONG 187.5 MHz, shell reset 30: FPGA 0: write with the modules stopped

In una copia ho spostato `mem.on = false` dopo quei passi: i 4 errori spariscono, e resta solo il rilievo 1.

**Conseguenza per 1 e 2.** I semi sono fissi e `github/run.txt` lancia `rest`, che contiene `shell reset`, a tutte le frequenze. Se la corsa su GitHub usa questo stesso codice, le righe a caso, 250 e 187,5 MHz finiranno NOT PASSED. Non ho guardato la corsa. I guasti di `run_faults.py` usano i semi 0-3 a 200 MHz, che passano: non sono toccati.

### 3. MEDIO: l'elenco dell'innesto dimentica file che si rompono

**Dove:** `docs/rtl-fpga/cl-v4-clock/INNESTO.md`, riga 44 (e 32 per `prova_design.py`).

**Prova**, nella copia con l'innesto fatto:
- `cl-v4-exchange/bench/reset_bench.cpp` non è in elenco. Non dà un valore al nuovo ingresso `write_ahead`, che parte a caso. `run_tests.py reset` finisce NOT PASSED: `ERROR at cycle 1267: bit 4 is on for no reason`. La copia usata da `cl-v4-clock` lo corregge già (`bench/bridge_tests.py` riga 19), ma l'elenco non lo dice.
- `cl-v4-exchange/run_faults.py` non è in elenco. 2 guasti su 183 non si applicano più: il 99 (testo presente 2 volte) e il 153 (testo presente 0 volte).
- `core-v4-shell/aws/prova_design.py` riga 87 cerca `.rx_pronto(1'b1), .*);`, che non c'è più. Il file è nominato, ma per un altro controllo.

Sono tutti errori che si vedono subito, non silenziosi.

### 4. BASSO: frase sbagliata sui nomi dei file dei vincoli

**Dove:** `INNESTO.md`, riga 25: `cl_timing_user.xdc` sarebbe "l'unico che `synth_CL_TEMPLATE.tcl` legge".

**Prova:** lo script del kit, righe 91-94, legge due file: `cl_synth_user.xdc` e `cl_timing_user.xdc`. Inoltre l'incarico (punto 9) chiede che la prova prenda i nomi dagli script veri del kit, e l'elenco non lo dice.

### 5. BASSO: stima vecchia nel piano

**Dove:** `PIANO.md`, riga 44: 7,0 µs a 187,5 MHz e 7,7 a 170.

**Prova:** `RISULTATI.md`, righe 56 e 58: 6,1 µs misurati e 6,7 stimati. Il limite di 170 MHz resta prudente.
