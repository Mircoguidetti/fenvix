# E3, clock dei core: revisore esterno, giro 1 (codice, commit 98d23d51)

**Esito: NON pulito.** 0 critici, **1 alto**, 0 medi, 3 bassi.

L'alto: se il clock dei core si perde mentre la shell è in reset, o al più 3 cicli prima, il generatore non viene mai riavviato. I core restano spenti anche dopo altri reset della shell: rimane solo ricaricare l'immagine. Le prove non lo vedono, perché il loro generatore finto si riaggancia da solo e quello vero no.

Per il resto non ho trovato ordini di eventi in cui il circuito perde, raddoppia, scambia o inventa dati.

Parole: **MMCM** = generatore di clock dentro la FPGA; **`locked`** = il suo segnale "il clock è buono"; **shell** = la parte di AWS.

## Cosa ha verificato / cosa NON ha verificato
**Verificato, su una copia in `/tmp/rev03b/repo`:**
- letti tutti i file del circuito, dei vincoli e delle prove; lo scambio (invio, ricezione, presa dei registri); gli script veri del kit AWS al commit c0671419 (sintesi, collegamento, clock, vincoli della DDR);
- lanciate le loro prove: `lint`, `wires` (con i 16 fili sbagliati apposta), `constraints`, e in forma breve `fifo`, `crossing`, `start`: tutte passate;
- lanciati a 187,5 MHz 8 programmi sulla CL intera (`clock lost` 0, 1, 3; `shell reset` 0, 1; `full` 0; `crowded` 0; `dense` 0): 0 sbagliati;
- **MISURATO** a 170 MHz, il minimo ammesso, che `measure_crossing.py` non misura: su 5 programmi la richiesta PCIS più lunga dura 6,7 µs, sotto gli 8 della shell;
- banchi miei: perdita del clock attorno al reset della shell; clock fermo con `locked` alto; il loro banco del passaggio con il MMCM che segue le regole di AMD; il controllo dei vincoli con vincoli sbagliati.

**Letto e giusto:** il file `cl_timing_user.xdc` è quello che la sintesi del kit legge per nome, dopo i clock di AWS. Il kit passa `-keep_equivalent_registers`, quindi i registri `from` non si fondono con i contatori uguali a loro. Un MMCM alimentato da `clk_hbm_ref` c'è anche negli esempi di AWS, con lo stesso script di piazzamento.

**NON verificato:**
- niente è passato da Vivado: qui non c'è. Restano da vedere alla prima sintesi i nomi veri delle celle, `report_bus_skew`, e se `concat` (riga 30 del controllo) lascia le celle utilizzabili da `get_property`: la guida AMD (UG894) elenca i comandi di lista adattati agli oggetti di Vivado, e `concat` non c'è;
- le corse lunghe su GitHub Actions, `run_faults.py`, i gruppi `same`, `bridge`, `reset` e `headers`: non li ho rilanciati;
- il reset di almeno 64 cicli con più di 8 × 8 core;
- quanto spesso un clock si perda davvero su F2: non ho cercato dati.

**Nota:** una mia ricerca di testo su tutto il repository ha mostrato alcune righe di altri rapporti di questa cartella (piano, giri 1 e 2: chi legge i vincoli, da dove prende il clock il MMCM). Non li ho aperti, e i rilievi qui sotto non vengono da lì.

## Rilievi

### 1. ALTO: clock perso attorno a un reset della shell, il generatore non riparte più
**Dove:** `lab/rtl-fpga/cl-v4-clock/rtl/fnxk_control.sv:28-33`. Il reset del MMCM parte solo dallo stato `LOST`. Nello stato `LOCK` si aspetta `locked` per sempre, senza riprovare. Ma il reset della shell porta sempre in `LOCK`, anche se il clock si è appena perso.

**Che cosa dice AMD:** "The MMCM must be reset after LOCKED is deasserted" ([UG974, MMCME4_ADV](https://docs.amd.com/r/2022.2-English/ug974-vivado-ultrascale-libraries/MMCME4_ADV)). Quando il clock d'ingresso torna, "a RESET must be applied" ([UG572](https://docs.amd.com/r/en-US/ug572-ultrascale-clocking/Missing-Input-Clock-or-Feedback-Clock)).

**Prova 1**, banco mio (`/tmp/rev03b/mine/lock.cpp`) sul circuito vero, con un MMCM che si riaggancia solo dopo un reset:
```
clock lost, reset 10 cycles later               up again: yes  MMCM resets given: 1
clock lost, reset 3 cycles later                up again: NO   lost=0 dead=1 MMCM resets given: 0; after 10 more resets of the shell: still NOT up
clock lost in the cycle of the reset            up again: NO   lost=0 dead=1 MMCM resets given: 0; after 10 more resets of the shell: still NOT up
clock lost 10 cycles into the reset (of 250)    up again: NO   lost=0 dead=1 MMCM resets given: 0; after 10 more resets of the shell: still NOT up
clock lost 1000 before, back 1000 after reset   up again: NO   lost=0 dead=1 MMCM resets given: 1; after 10 more resets of the shell: still NOT up
```
L'ultima riga è il caso in cui il clock d'ingresso torna dopo che il reset del MMCM è già finito.

**Prova 2**, il loro banco `crossing_alone.cpp` con una sola differenza: dopo una perdita il MMCM si riaggancia solo se riceve un reset. Fallisce con tutti e tre i semi provati (0, 1, 2), per esempio `case 6, cycle 73179: still not open 3000 cycles after the reset`. Nel loro banco invece `locked` torna da solo (`bench/crossing_alone.cpp:193` e `:197`), quindi questa prova non può vedere l'errore.

**Danno:** i core restano spenti finché non si ricarica l'immagine. Il registro 0x34 dice "non pronto" e non "clock perso" (bit 1 a 0), quindi l'host aspetta. È anche il contrario di quello che promette il piano (riga 65): il reset della shell fa ripartire anche il MMCM. I bus non si bloccano e non escono numeri sbagliati.

**Correzione:** in `LOCK`, se `locked` non arriva entro un tempo più lungo dell'aggancio (per esempio 65.536 cicli, 262 µs), ridare il reset al MMCM e riprovare. L'ho provata in una copia: con un contatore a 16 bit tutti i casi sopra ripartono, e il loro banco passa ancora (seme 1, un milione di cicli, 0 sbagliati). Nel banco il MMCM deve seguire la regola di AMD, e la perdita del clock deve cadere anche durante il reset e subito prima.

### 2. BASSO: clock fermo con `locked` alto mentre i core lavorano, i bus aspettano per sempre
**Dove:** `rtl/fnxk_control.sv:37`. Il tempo massimo c'è solo in `RESET` e `LEAVE`, non in `UP`.

**Prova** (`/tmp/rev03b/mine/hang.cpp`): clock fermato a circuito acceso, una lettura OCL e una PCIS:
`OCL answered -1, PCIS answered -1 in 1000000 cycles (4 ms); lost=0 dead=0`. La shell si arrende a 8 µs, e dopo può servire ricaricare l'immagine.

**Perché è basso:** UG572 dice che il MMCM abbassa `locked` quando manca il clock d'ingresso, quindi serve un guasto fuori dalle regole del pezzo. Il banco lo sa e fa ripartire il clock (`bench/crossing_alone.cpp:198`), ma il piano non lo dice.

**Correzione:** scriverlo nel piano, oppure un piccolo segnale di vita dal lato core, con un tempo massimo anche in `UP`.

### 3. BASSO: il controllo dei vincoli dice "OK" anche con limiti sbagliati
**Dove:** `aws/check_crossings.tcl:40` e `:48`. Guarda che un limite ci sia, non quanto vale né se è rispettato.

**Prova** (`/tmp/rev03b/mine/chk.py`, con il loro Vivado finto). In tutti e tre i casi risponde `FNXK CROSSING OK ... every crossing has its limit`:
- limiti di 40 ns al posto di 4;
- una delle due righe `set_bus_skew` tolta (il loro commento lo ammette);
- `report_bus_skew` che risponde `Slack (VIOLATED) : -1.250ns`.

**Danno:** piccolo. Il file dei vincoli lo scrive `make_clock.py`, e `make_clock.py --check` ne controlla il testo. Con il limite di 4 ns rispettato anche la differenza fra i bit resta piccola. Però il controllo sul circuito finito promette più di quello che fa.

**Correzione:** confrontare il numero dentro `EXCEPTION` con 4,000; contare i vincoli di differenza; fermarsi se il rapporto contiene `VIOLATED`.

### 4. BASSO: i nomi cercati nei vincoli prendono anche celle che non sono registri
**Dove:** `aws/check_crossings.tcl:28` e `:46` (`out_reg*`), `make_clock.py:67-71` (`mem_reg*`, `out_reg*`, `from_reg*`).

**Prova:**
- Vivado dà nomi con `_reg` anche a celle di logica. In un [rapporto vero](https://gitfront.io/r/goblinrum/Hke4SAYfgWvX/FPGA-RISC-V-CPU/blob/hardware/build/impl/post_route_timing_summary.rpt): `mem_reg_r1_0_31_6_11_i_46` è una LUT6, `wb_alu_reg[0]_i_37` è un CARRY4;
- il controllo conta tutte le celle `out_reg*` come righe da limitare. Aggiungendo al loro Vivado finto 16 celle `u_cred/out_reg[N]_i_1` (la coda dei crediti ha 512 posti e 16 bit, quindi fra memoria e registro c'è una scelta fra più blocchi) si ferma per errore: `16 of the 2686 crossings are not timed at all`;
- il Vivado finto contiene solo registri e memorie, quindi `try_constraints.py` non può vederlo.

**Danno possibile:** una sintesi già pagata fermata da un falso allarme. È basso perché **non ho provato** che Vivado metta davvero quelle celle in quel punto.

**Correzione:** filtrare anche per tipo di cella, come fa AWS nel suo esempio `cl_mem_perf` (`PRIMITIVE_SUBGROUP==LUTRAM`, `PRIMITIVE_TYPE =~ REGISTER*`), e mettere qualche cella di logica nel Vivado finto.
