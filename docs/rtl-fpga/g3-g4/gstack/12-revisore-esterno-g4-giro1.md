# G4, revisore esterno (25/12/2026, commit b2bde0de)

## Verdetto: NON PULITO. 0 CRITICO, 1 ALTO, 3 MEDIO, 3 BASSO
**I numeri misurati sono veri:** li ho rifatti e tornano. L'ALTO è nello script: può uscire con 0 anche se il guscio non si costruisce. Non ha toccato le corse salvate.

## Cosa ha verificato / cosa NON ha verificato
**Verificato, con comandi eseguiti (cartella `/tmp/rev52/ext`):**
- **Rocket piccolo rifatto** in una cartella senza file `.cycles` vecchi (`run1.out`), con `gen/`, `src/` e `p1/` copiati: 21.527 cicli, guscio 0 diversi, `late` 21.336, `broken` solo le righe 3000 e 3001, exit 0.
- **Rocket grande**, solo dai file salvati: `chip.cycles` e `wrapper.cycles` identici (`cmp`), 24.300 cicli, `late` 23.970, `broken` 3000 e 3001. Le corse sono successive alle costruzioni.
- **PicoRV32 rifatto** con il guscio di adesso (`p/run.log`): 621.533 cicli, `tutto`, `altre`, `logic` e `changes` uguali al chip.
- **Porte dei due Rocket:** 77 e 114, uguali per nome, verso e larghezza fra chip e guscio. Nel vettore del banco ci sono tutte le uscite (288 e 488 bit) e il vettore è abbastanza largo (640 e 1024).
- **Funzione hash:** per ogni parola di 64 bit, una differenza in quella sola parola cambia sempre il passo (letto nel codice).
- **P0:** 0/0 sui tre gusci di adesso. Con `FNX_OTHER_SIMULATOR`, le macro `FORMAL`, `RISCV_FORMAL`, `DEBUG` e `PICORV32_REGS` definite dal banco fermano ancora, come scritto.
- **P1:** rifatto su Rocket piccolo e PicoRV32. La libreria buona passa, quella con `Verilated::time()` è fermata, nessuna funzione DPI è chiesta al simulatore.
- **Altri numeri veri:** 111 su 10.346 e 1.139 su 28.422 operazioni; 6,5 e 15 minuti; 3 min 22 s su PicoRV32; 15 e 22 secondi; 2 blocchi con reset asincrono, unica differenza fra `chip.sv` e `chip_sync.sv`; 0 cicli con i `ready` che cambiano un'uscita.

**NON verificato:**
- `genera.py` sui Rocket e `prova_pico.sh` intero, vietati dal brief. Il banco del Rocket grande non è stato rieseguito con il guscio.
- PicoRV32 su 2 FPGA e il banco UVM con il guscio del codice di adesso.
- I 14 GB del limite 1: non ho trovato un log della misura nelle cartelle indicate e non l'ho rifatta.
- L'accettazione di H6 in fase 1 (limite 3): non l'ho controllata a fondo.

## Rilievi

### 1. ALTO: `prova_g4.sh` dice "uguale" ed esce con 0 quando il guscio non si costruisce, se nella cartella ci sono i file di una corsa prima
- **Causa:** `lab/rtl-fpga/g4/prova_g4.sh`, righe 43-56. `run` non cancella `$W/$n.cycles` e `$W/$n.log`. Se la costruzione fallisce ritorna 1, ma quel codice si perde: i lavori sono in `&` seguiti da un `wait` senza argomenti, e la riga 56 non lo legge. Il confronto poi legge i file vecchi.
- **Prova (`run2.out`):** nella cartella della corsa buona ho messo nel guscio un modulo sconosciuto sotto `` `ifndef FNX_OTHER_SIMULATOR ``. È la forma delle fermate del guscio, che P0 non vede. Risultato:
```
P0 FnxRocketPorte: errors 0, unknown system functions 0 -> ok
wrapper: does not build, /tmp/rev52/ext/s/build-wrapper.log
late: does not build ...      broken: does not build ...
wrapper: 21527 cycles, 0 with another hash than the chip, 14.155 s, runs of the program with the right value 2
broken: cycles that differ: 3000 3001
exit 0
```
`wrapper.cycles` aveva ancora l'ora della corsa prima (02:47:36; la seconda corsa è delle 02:49:47).
- **Perché è plausibile:** lo script è fatto per essere rilanciato nella stessa cartella (salta `src/` e `gen/` se ci sono), e l'autore lo ha fatto (`small/g4.out` è delle 02:22, i `.cycles` delle 02:32).
- **Correzione minima:** all'inizio di `run`, `rm -f "$W/$n.cycles" "$W/$n.log" "$W/$n.seconds"`. Meglio anche raccogliere i codici (`wait $pid || e=1`).

### 2. MEDIO: un canale intero dei Rocket non è mai usato, e il limite non è scritto
- **Fatto:** nessuno dei due Rocket fa mai una lettura dalle periferiche. `mmio_ar_valid` e i 60 bit di `mmio_ar_bits_*` restano a 0 per tutta la corsa. Fermi a 1 anche `mmio_r_ready`, `mmio_b_ready`, `front_aw_ready` e `front_w_ready`. In tutto non cambiano mai 132 bit d'uscita su 288 nel piccolo e 203 su 488 nel grande (`t/*.tog`, letti una volta per ciclo).
- **Prova (`run3.out`):** guscio piccolo con `assign mmio_ar_valid = 1'b0;`, cioè un chip che non può leggere una periferica: `wrapper: 21527 cycles, 0 with another hash than the chip`, `exit 0`.
- **Conseguenza:** nel piccolo, che non ha la porta `mem`, nessuna lettura AXI del chip è provata. Anche l'errore messo apposta in `broken` sta su `mmio_ar_bits_addr`, un canale fermo.
- **Perché non ALTO:** nel grande la lettura AXI è provata sulla porta `mem`, e il criterio del piano (hash uguale per ciclo) è rispettato.
- **Causa:** il programma di prova scrive soltanto in MMIO (`fase1/rocket/prova/main.c`, righe 61-64; `start.S`, riga 13).
- **Correzione minima:** scrivere il limite in `RISULTATI-g4.md`. Meglio: far leggere al programma qualche parola da 0x60000000 e far stampare al banco i bit che non cambiano mai.

### 3. MEDIO: per PicoRV32 confronto e P0 riguardano due gusci diversi, e il testo non lo dice
- **Prova:** `/tmp/g3/pico/prova_pico.txt` è delle 23:47 del 24/12, con un guscio delle 23:35. `genera.py` è cambiato dopo (ultimo commit 56a102ca, 25/12 02:10). P0 è stato letto su `/tmp/g3/g4/pico`, un altro guscio. Quello che ha passato il confronto non passa P0:
```
prova_slang.py picorv32 /tmp/g3/pico/gen/guscio_picorv32.sv -> errors 44, NOT STANDARD
prova_slang.py picorv32 /tmp/g3/g4/pico/guscio_picorv32.sv  -> errors 0, ok
```
I due testi differiscono anche in 5 controlli sul `force`, non solo nelle virgolette. Il piano chiede P0 sul guscio che passa G4.
- **Il risultato resta vero:** ho eseguito il guscio di adesso con `tb_pico_porte.sv` e le impronte sono quelle del chip (`tutto 05a0b1b32028b015`, `altre 232cf090af3908ad`, `logic f2789e4b7088e326`, `changes 5bb86`). Mancano 2 FPGA e UVM.
- **Correzione minima:** finire la corsa di `prova_pico.sh` sul codice di adesso (ne ho vista una in corso in `/tmp/g3/pico2`), fare P0 e P1 su quel guscio e citare quella corsa.

### 4. MEDIO: per PicoRV32 non tutte le uscite sono lette nei tre momenti
- **Frase falsa:** `RISULTATI-g4.md`, tabella "Risultato": "tutte, con l'impronta di tutta la corsa: a ogni fronte, 2 unità dopo e a metà ciclo".
- **Causa:** in `g1-g2/banco/tb_pico_porte.sv` solo le 5 uscite `mem_la_*` sono lette nei tre momenti (`mix_la`, chiamata nei due `always` subito dopo la sua definizione). Le altre 13 sono lette solo al fronte (`tutto` e `altre`, blocco `banco`). `RISULTATI-g3.md` lo dice giusto.
- **Prova (`q/shim.sv`):** chip con `mem_addr` e `pcpi_rs1` invertiti da 1 unità dopo il fronte fino a 2 dopo la metà del ciclo. Il banco dà `G0 base: OK` e tutte le impronte uguali.
- **Correzione minima:** "tutte a ogni fronte; le 5 `mem_la_*` anche 2 unità dopo e a metà ciclo".

### 5. BASSO: P0 passa solo dicendo a slang qual è il modulo in cima, e nei risultati non è scritto
- **Prova (`errs.py`):** guscio PicoRV32 di adesso con `FNX_OTHER_SIMULATOR`: 0 errori con `topModules={picorv32}`, 7 errori `unknown module` senza. Con `mercato/guscio-slang/prova.py`, il programma citato dal piano, esce con 1. I due Rocket danno 0 in tutti i casi.
- **Giudizio:** la scelta è onesta (un banco indica il suo top) ed è spiegata in `prova_slang.py`, righe 2-4, ma non in `RISULTATI-g4.md`.
- **Correzione minima:** nel limite 4 aggiungere che il cliente deve indicare il modulo in cima (`-top`) e passare `+define+FNX_OTHER_SIMULATOR`; senza la macro slang dà 22 errori.

### 6. BASSO: il limite 4 dà una causa incompleta dei 22 errori
- **Prova:** il guscio di prima dà 44 errori: 22 per le tre virgolette, 21 `identifier used before its declaration`, 1 modulo sconosciuto. Nel guscio di adesso le tre virgolette non danno più errori, ma senza la macro ne restano 22: 21 nomi usati prima della dichiarazione e 1 modulo.
- **Conseguenza:** anche un simulatore che accetta IEEE 1800-2023 può rifiutare quei confronti. Il commento in `genera.py` (righe 2079-2081) nomina tutte e due le cause, i risultati una sola.
- **Correzione minima:** aggiungere "e nomi letti prima della loro riga".

### 7. BASSO: lo script non si accorge se manca il valore atteso, e taglia un numero citato nei risultati
- **Righe 57 e 65:** se il comando Python fallisce, `want` è vuoto e `grep -c "^run .*value $want"` conta tutte le righe. Provato con `want=""` su `small/chip.log`: 2, cioè "giusto". Il confronto con il chip resta valido. Correzione: `[ -n "$want" ] || die ...`.
- **Riga 60:** `cut -c1-90` taglia "cycles where the ready inputs change an output 0" prima del numero, e nessuno lo confronta. I risultati citano quello 0, vero solo leggendo i `.log`. Correzione: togliere il taglio.
- **`small/g4.out`:** è di una versione precedente (`broken: not found`, `exit 1`, `late` di 200.001 cicli) e contraddice i risultati. I `.cycles` successivi e la mia corsa li confermano. Correzione: salvare l'uscita dell'ultima corsa.

## Risposte alle domande
1. **La prova è abbastanza forte?** Il confronto sì: tutte le uscite, larghezze giuste, due letture per ciclo nei Rocket, errori messi apposta trovati. Lo script no, finché resta il rilievo 1. La copertura dei Rocket ha il buco del rilievo 2.
2. **P0 e P1 sono quelli del piano?** P1 sì. P0 sì nella sostanza: la macro è dichiarata nel limite 4, il modulo in cima no (rilievo 5). Per PicoRV32 va fatto sullo stesso guscio del confronto (rilievo 3).
3. **Numeri e frasi:** veri quelli controllati, tranne la cella di PicoRV32 (rilievo 4) e la causa dei 22 errori (rilievo 6). Limiti mancanti: rilievi 2 e 5.
