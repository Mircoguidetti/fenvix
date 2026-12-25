# Revisione del codice E3, giro 2: skill gstack `review`, completa, con tutti gli specialisti (25/12/2026)

Guardato il commit 3f973bcb: tutto il cambiamento da cbeade43, e come codice nuovo le correzioni 98d23d51..3f973bcb. Prove fatte in una copia, `/tmp/rev04a/repo`.

**Esito: pulito. 0 critici, 0 alti, 2 medi, 5 bassi.**

- **Nel circuito non ho trovato errori.** Le due correzioni (generatore riprovato, richieste OCL ferme mentre le code si svuotano) funzionano e non hanno rotto niente di quello che ho provato.
- I due medi sono nelle prove. Uno fa finire `run_faults.py` con "NOT PASSED" qui, e mi aspetto lo stesso su GitHub: conviene correggerlo subito.

## Cosa ha verificato / cosa NON ha verificato
**MISURATO qui:**
- `lint`, `wires` (18 guasti su 18), `connections`, `constraints` (42 casi), `bridge`: passano in forma intera; `reset` in forma `--quick`: passa;
- `same` (passaggio spento = circuito di E2): 6 programmi dei 16, tutti uguali ciclo per ciclo;
- CL intera a 170 MHz, 9 programmi (`shell reset` 0-5, `clock lost` 0-1, `full` 4): 0 sbagliati;
- passaggio da solo con un banco mio più cattivo (clock perso anche durante la partenza): 64 milioni di cicli, 8 semi, circa 4.000 perdite in partenza, 0 errori;
- 175 guasti di `run_faults.py`: tutti i 22 `control`, i 12 `flush`, i 134 `wires`, più 71, 72, 73, 119, 123, 124 e 126. Uno solo non risulta come deve (rilievo 1);
- 10 errori miei, messi nel top o nel passaggio.

**Verificato leggendo:** tutto il codice delle correzioni, i due rapporti del giro 1, guide AMD UG835 (`write_xdc`) e UG903 (percorsi spezzati).

**NON verificato:**
- il vero Vivado, che qui non c'è: come scrive `set_bus_skew` in `write_xdc`, i nomi veri delle celle, il testo di `report_bus_skew`;
- i 271 programmi a tutte le frequenze, `fifo`, `start` e le forme lunghe: girano su GitHub, risultato non ancora uscito;
- i guasti dei gruppi `queue`, `clock`, `bridge`, `top` e `crossing` non elencati sopra;
- un MMCM vero che perde il clock.

## I rilievi del giro 1
| Rilievo | Risolto? | Come l'ho controllato |
| --- | --- | --- |
| 03 n. 1, ALTO: la prova `same` non parte | **Sì** | lanciata: `mirror 0: 67276 cycles`, uguale a E2. `XCL_RTL` ora viene dato al processo di E2 (`run_tests.py`, `same_as_before`) |
| 03b n. 1, ALTO: clock perso vicino al reset della shell, il generatore non riparte più | **Sì** | riletta la macchina a stati; il guasto 22 (tolta la correzione) si vede; il MMCM finto ora riparte solo dopo un reset, come dice AMD; il mio banco più cattivo passa. Tempo massimo calcolato: 65.536 cicli + 100 µs = 362 µs, sotto i 400 scritti nel README |
| 03 n. 2, MEDIO, e 03b n. 3, BASSO: il controllo per Vivado dice OK con limiti mancanti, sbagliati o violati | **Sì** | i casi sono in `try_constraints.py` e si fermano tutti. Resta fuori `set_false_path` di `locked`, con un motivo scritto che regge: quel segnale non ha clock |
| 03 n. 3, MEDIO: un limite di skew per dieci code | **Sì** | 20 righe, una per contatore; tolta una qualsiasi, il controllo si ferma |
| 03 n. 4, MEDIO: la shell vera non passa l'errore del DMA | **Sì** | regola scritta in README e piano; la prova legge 0x34 dopo il DMA |
| 03 n. 5, MEDIO: 13 guasti non risultano come devono | **In parte** | i fili ora si vedono tutti (134 su 134, più il 123); i quattro "uguali" sono visti dalla nuova prova; 0x34 sbagliato (124) e passaggio che non si spegne (126) si vedono; **il reset dei core a clock perso no: rilievo 1 qui sotto** |
| 03 n. 6, BASSO: clock usato come dato | **Sì** | due guasti nuovi in `crossings.py`, visti tutti e due |
| 03 n. 7, BASSO: reset delle code `u_ask` e `u_cmd` | **Sì** | guasti 72 e 73: visti ai cicli 22.671 e 69.501 |
| 03b n. 2, BASSO: clock fermo con `locked` alto | **Sì** | scritto nel README, "Not covered", come proposto dal revisore |
| 03b n. 4, BASSO: i nomi prendono anche celle di logica | **In parte** | corretto nel controllo, non nel file dei vincoli: rilievo 3 |

## Che cosa della skill è stato fatto
- Letti `SKILL.md`, `sections/preamble.md`, `sections/review-army.md`, `sections/edge-case-audit.md`, `gate-integrity.md` e l'unico specialista di questa versione, `specialists/cross-cutting.md`. Passata dello specialista fatta da me, senza altri agenti.
- `gstack-gate-diff cbeade43`: 9 pezzi. Letti a mano gli allentamenti nelle correzioni: l'attesa di 0x34 da 500 a 8.000 giri è giustificata dai 400 µs nuovi; i 134 guasti dei fili sono passati dai programmi alla lista dei collegamenti, che li vede tutti. `Gate edits: none` da contestare.
- `gstack-review-precision gate`: non lanciato, serve solo con almeno un critico.
- Non fatti, per incarico: revisore esterno, telemetria, registro personale, correzioni.

## Rilievi nuovi

### 1. MEDIO: un guasto del reset resta non visto, quindi `run_faults.py` non passa
**Dove:** `run_faults.py`, guasto 26 ("the core side not in reset when the clock is lost"); `run_tests.py`, `alone`, forma `--quick` di `crossing` (4 semi da 1 milione di cicli).
**Prova:** `python3 run_faults.py --processes 1 control flush`
```
unseen NOT AS IT MUST BE 26 control, the core side not in reset when the clock is lost: every test passes
NOT PASSED, part 0/1: 33 of 34, of which 4 change nothing and must go unseen; 848 s
```
In forma lunga si vede con 8 semi su 8, ma tardi: fra 1.352.159 e 7.953.713 cicli. I semi sono fissi, quindi mi aspetto lo stesso risultato su GitHub (non l'ho visto lì).
**Perché è raro:** il controllo del banco che lo cerca vuole 40 cicli di core con il clock perso (`crossing_alone.cpp:244`). Il clock finto però si ferma al più 20 cicli dopo la perdita (riga 233), o appena il MMCM va in reset (riga 198).
**Danno:** la prova 8 ("tutti visti") non si chiude. Fallisce a voce alta, non in silenzio. Il circuito è giusto.
**Correzione:** nel banco, qualche volta, lasciare girare il clock per qualche centinaio di cicli dopo la perdita. Aumentare solo i cicli funziona, ma resta un caso di fortuna: con 2 milioni lo vede il seme 2, a 1.986.487.

### 2. MEDIO: la lista dei collegamenti dice "tutto a posto" con una porta PCIM scollegata
**Dove:** `bench/top_wires.py:40`. Le porte fra scambio e shell si prendono da quelle che risultano collegate: una lasciata aperta sparisce dalla lista invece di essere un errore.
**Prova:** nel top, `exchange_shell u_exchange (.cl_sh_pcim_bready(), ...`, cioè BREADY verso AWS scollegato:
```
204 connections of the top around the crossing, 7070 bits: each goes where it must      (uscita 0; giuste sono 205)
```
Lo stesso con `cl_sh_pcim_wvalid`, `cl_sh_pcim_rready`, `cl_sh_pcim_awaddr` e `cl_ocl_rdata`. Con BREADY aperto passano anche `lint` e i programmi `mirror:0`, `full:0`, `crowded:0`, `shell reset:0`, `clock lost:0`. Il motivo probabile è che il simulatore dà un valore a caso, ma fisso, al filo aperto.
**Danno:** nessuno oggi, i collegamenti sono giusti (205 su 205). Ma il programma promette "each port of u_exchange", ed è la prova che si rifà dopo l'innesto. Lì un filo perso verso la porta PCIe passerebbe tutte le prove che ho lanciato.
**Correzione:** partire dalle porte scritte nel modulo `exchange_shell`, non da quelle collegate; aggiungere una porta aperta ai guasti.

### 3. BASSO: il file dei vincoli prende ancora celle che non sono registri
**Dove:** `make_clock.py`, funzione `xdc`; `aws/cl_timing_user.xdc`. Il controllo ora filtra `REF_NAME =~ FD*`, le righe dei vincoli no.
**Prova:** nel Vivado finto, con 16 LUT `out_reg[N]_i_1` (le stesse della prova del progetto) e 16 LUT `mem_reg_0_31_0_13_i_N`: 32 celle di logica finiscono fra gli estremi dei `set_max_delay`, e il risultato è "CROSSING OK".
**Danno possibile:** per AMD un estremo non valido in `set_max_delay` spezza il percorso, e "other paths [...] are still broken" ([UG903](https://docs.amd.com/r/en-US/ug903-vivado-using-constraints/Path-Segmentation)). È basso perché **non ho provato** che Vivado faccia così anche quando riceve celle, né che quei nomi escano in questo circuito.
**Correzione:** lo stesso filtro sul tipo di cella anche nelle righe dei vincoli.

### 4. BASSO: il README promette troppo sul registro 0x30
**Dove:** `README.md:30`: "after the write of 1 the next OCL request is answered only when the queues of the exchange are empty and open again".
**Prova, dal codice:** vale solo per le richieste che arrivano al ponte. 0x34 risponde subito (`fnxk_crossing.sv`, `o_status`), e i registri dello scambio 0x200-0x3FF rispondono prima ancora del passaggio (`exchange_ocl_tap.sv`, stato `OWN`).
**Danno:** chi scrive l'host (H1) può accendere lo scambio subito dopo la scrittura di 0x30, a code ancora chiuse, e perdere righe. Il piano lo dice giusto: "quando l'host ha riletto 0x30".
**Correzione:** scrivere "rileggere 0x30 prima di toccare 0x200-0x3FF".

### 5. BASSO: il controllo per Vivado può leggere il file della tappa prima
**Dove:** `aws/check_crossings.tcl`, `write_xdc -quiet -force`. Con `-quiet` un errore non ferma niente ([UG835](https://docs.amd.com/r/en-US/ug835-vivado-tcl-commands/write_xdc)), e il file ha sempre lo stesso nome.
**Prova:** Vivado finto con `write_xdc` che non scrive nulla, nella cartella della tappa prima e senza nessuna riga `set_bus_skew`: risponde `FNXK CROSSING OK ... every crossing has its limit`, uscita 0.
**Danno:** serve che `write_xdc` fallisca, caso raro.
**Correzione:** cancellare il file prima di scriverlo, e togliere `-quiet`.

### 6. BASSO: il banco non perde mai il clock durante la partenza
**Dove:** `bench/crossing_alone.cpp:11-12` dice "The clock is lost at any time, also just before, during and just after a reset". Le perdite però nascono solo durante il reset (riga 190) o a code aperte (righe 229 e 233), mai fra la fine del reset e l'apertura.
**Prova:** ho aggiunto quel caso in una copia del banco: il circuito vero lo regge (circa 4.000 perdite, 0 errori).
**Danno:** nessuno oggi; una modifica sbagliata lì potrebbe passare.
**Correzione:** aggiungere il caso, o correggere la frase.

### 7. BASSO: nessuna prova lanciata vede la misura sbagliata della coda dei crediti nel top
**Dove:** `rtl/fnx_cl_f2.sv:115`, `.NLOT(NLOT)`.
**Prova:** con `.NLOT(4)`, cioè 32 posti invece di 512, passano `connections` e i programmi `mirror:0`, `crowded:0`, `dense:0`, `full:0`. Gli altri programmi non li ho provati. Il guasto uguale dentro il passaggio c'è, quello sul numero passato dal top no.
**Danno:** nessuno oggi, il numero è giusto. Se nell'innesto si perdesse, i crediti potrebbero andare persi solo con molto traffico.
**Correzione:** controllare anche questo numero nella lista dei collegamenti.
