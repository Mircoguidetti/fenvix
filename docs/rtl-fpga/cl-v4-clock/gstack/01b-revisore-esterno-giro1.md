# Revisore esterno, giro 1, sul piano E3 (24/12/2026)

Ho ricevuto solo i file e la domanda. Non ho letto le altre revisioni.

**Esito: 0 critici, 1 alto, 3 medi, 2 bassi. Non pulito.**
L'alto si corregge con una riga del piano, e la correzione è già provata qui in simulazione.

## Cosa ho verificato / cosa NON ho verificato
- **Letto:** piano, incarico §2 e testo 2, top, ponte, macchina, passo, scambio, presa dei registri, `CL.md`, `SCAMBIO.md`, script e vincoli del kit AWS.
- **Simulato (Verilator 5.054):** il ponte vero di E2 (`fnx4_cl.sv`) e la presa vera (`exchange_ocl_tap.sv`), con code scritte da me come le descrive il §3 e una macchina finta. File in `/tmp/rev_e3/` (`tb.sv`, `stub.sv`), fuori dal repository.
- **NON verificato:** niente con Vivado, che qui non c'è; lo svuotamento di 0x30 e i reset li ho solo letti, perché il codice non esiste ancora; le misure del §1 non le ho rifatte.

## Rilievi

### 1. ALTO: "una richiesta PCIS alla volta" al lato 250 fa partire i core con una scrittura ancora in attesa
**Dove:** §3, riga "PCIS". Contraddice la riga due punti sotto: "il ponte deve vedere la scrittura prima dell'OCL che la segue".

**Perché:** il ponte rifiuta `avvio` se vede una scrittura (`fnx4_cl.sv:287`: `(ps == P_LIBERO && pcis_awvalid) || P_WDATO || P_WCORSIE || P_BRESP`). Oggi, con più scritture in fila, `pcis_awvalid` resta alto e il ponte le vede tutte. Con il piano la seconda resta ferma al lato 250 finché la risposta della prima non è tornata alla shell. In quel buco il ponte non vede niente e accetta `avvio`. La shell può avere fino a 32 richieste aperte (`AWS_Shell_Interface_Specification.md:237`).

**Prova:** scritture PCIS una dietro l'altra, poi `avvio` (0x44) in 42 momenti diversi:

| Circuito | `avvio` partito con una scrittura ancora da fare |
| --- | --- |
| E2, un clock, 4 scritture | **0** su 42 |
| piano, core a 200 MHz, 4 scritture | **20** su 42 |
| piano, core a 187,5 MHz, 4 scritture | **17** su 42 |
| piano, core a 200 MHz, 2 scritture | **10** su 42 |
| piano, 1 scrittura sola, 200 e 187,5 MHz | 0 su 42 |
| stesse code, ma le scritture passano senza aspettare, 4 scritture, 200 e 187,5 MHz | **0** su 42 |

**Danno:** viola la regola 10 di `CL.md` (l'`avvio` non deve partire e si accende il bit 2 di 0x08). La scrittura arriva a motore acceso e si perde. Non è in silenzio: per la regola 1 la macchina accende il suo bit 0. Un host che segue la regola 9 non ci arriva. Per questo è alto e non critico.

**Correzione:** le **scritture** entrano nella coda senza aspettarsi fra loro; aspetta solo una **lettura**, finché le scritture prima di lei non sono finite (e una scrittura dietro una lettura). La prova va fatta con almeno 2-4 scritture in fila: **con una sola passa anche sul circuito sbagliato** (riga 5).

### 2. MEDIO: se il MMCM perde l'aggancio, il piano azzera lo scambio con il bus in uso
**Dove:** §3, "Reset della shell, o MMCM fermo: azzera tutti e due i lati. Entra subito".

**Prova (lettura):**
- `exchange_shell.sv:9`: il reset "must never act while the bus is busy". `SCAMBIO.md` regola 7, punto 2: il modulo "non si azzera mai con letture o scritture in volo".
- `fnxs_send.sv:317` e `:389`: il reset cancella i dati delle raffiche il cui indirizzo è già uscito.
- Spec della shell, righe 299-304: se i dati non arrivano entro 8 µs il PCIM non funziona più, finché non si ricarica l'immagine.
- Con il lato 250 in reset anche `s_awready` è 0 (`exchange_ocl_tap.sv:40`): l'host non può leggere né `fermo` né il motivo.

La prova 4 copre solo il reset della shell, che è un caso diverso. È medio perché un MMCM che perde l'aggancio in corsa è raro.

**Correzione:** il lato 250 si azzera solo con il reset della shell. L'aggancio perso tiene in reset il lato core, svuota le code come fa 0x30 e resta scritto in un bit che l'host legge. Una prova: aggancio tolto a metà di una raffica PCIM, e il bus finisce pulito.

### 3. MEDIO: a 250 MHz la prova 1 non prova il passaggio
**Dove:** §2 ("250 vuol dire passaggio spento: niente MMCM e niente code") contro §5 prova 1 ("due clock veri; core a 250...; il top provato è quello che si sintetizza").

**Prova:** le due frasi non possono valere insieme. Con 250 il generatore toglie il secondo clock, quindi i 271 programmi a 250 girano sul circuito di E2 e passano anche con le code rotte. L'incarico (§2, prova 1) chiede 250 con due orologi veri, e tiene "passaggio spento" come caso a parte.

**Correzione:** due parametri separati, frequenza e passaggio acceso o spento. Il caso 250 della prova 1 si fa con il passaggio acceso e una fase a caso; "spento" resta solo per la 1b.

### 4. MEDIO: `cl_timing_user.xdc` non lo legge il piazzamento, e dopo la sintesi nessuno controlla i vincoli
**Dove:** §4, "letto dalla sintesi e dal piazzamento".

**Prova:**
- `grep` nel kit: quel file lo legge solo `synth_CL_TEMPLATE.tcl:92-97`. `build_level_1_cl.tcl` legge solo il file delle zone e `${SHELL_MODE}_cl_pnr_user.xdc`. I vincoli arrivano al piazzamento **dentro il file della sintesi** (`post_synth.dcp`), messo sotto `WRAPPER/CL`.
- `synth_cl_header.tcl`: i clock d'ingresso scritti da AWS sono marcati `OUT_OF_CONTEXT`, con il commento "Do not propagate local clock constraints for clocks generated in the SH". Nel piazzamento `clk_main_a0` e `clk_hbm_ref` sono quindi quelli della shell. AWS stessa, nell'esempio `cl_dram_hbm_dma`, cerca il clock anche con `.*CL/clk_hbm_ref`.

Un controllo che si ferma "dentro la sintesi" può quindi passare, e i vincoli possono non valere dopo. Se succeda davvero lo dice solo Vivado: qui è provato che il piano non lo guarda.

**Correzione:** correggere la frase. Rifare lo stesso controllo dopo `link_design` e prima di `place_design`: `clk_core` esiste, ha il periodo chiesto, ogni limite trova i suoi registri. Se manca qualcosa ci si ferma lì, prima delle ore di piazzamento.

### 5. BASSO: la coda dei crediti ha due misure diverse
**Dove:** §3: "un solo tipo di coda per tutto: ... 32 posti", e subito dopo "con `NLOT × 8` posti ci stanno sempre", cioè 512.

**Prova (conto):** fino a 7 × 64 = 448 crediti in viaggio. Lo scambio ne dà al più uno per ciclo a 250 MHz, i core a 200 MHz ne tolgono 0,8: con 32 posti la coda si riempie dopo circa 160 crediti di fila, e lo scambio non può aspettare (`cred_v` non ha un "pronto"). Con 512 il conto del piano è giusto.

**Correzione:** scrivere "32 posti, tranne i crediti: `NLOT × 8`". Un guasto apposta con 32 posti, che la prova deve vedere.

### 6. BASSO: il limite di 8 µs non "conta come oggi"
**Dove:** §3, riga "PCIS".

**Prova (conto):** `CL.md` §3 dà 1.314 cicli per la transazione più lunga dentro una chiamata da 8 KB. Sono 5,3 µs a 250 MHz, 6,6 a 200 e **7,0 a 187,5**, senza contare i passaggi. Sotto circa 164 MHz si superano gli 8 µs. Il margine scende da 2,7 a 1,0 µs, e i "rapporti a caso" della prova 1 possono superarlo.

**Correzione:** scrivere la frequenza minima ammessa, farla controllare da `make_clock.py`, e misurare questo tempo nella prova 7.

## Che cosa ho cercato e non ho trovato sbagliato
- **Confine A:** è quello indicato dall'incarico; il rischio dei 250 MHz per lo scambio è dichiarato, con un piano B.
- **7 crediti per lotto:** giusto (`fnx4_passo.sv:66`, `occupati < q_max`, 3 bit), e il conto copre anche quelli dentro la coda.
- **`rx_pronto`:** lo scambio lo sa usare, e la macchina prende sempre: rispetta `SCAMBIO.md` §5.
- **Svuotamento con 0x30:** la sequenza a quattro passi va bene **se** il lato core riparte solo quando la risposta del lato 250 è tornata a 0. Il piano non lo scrive: conviene scriverlo.
- **MMCM da `clk_hbm_ref`:** permesso dalla spec (riga 199); è lo stesso ingresso di AWS_CLK_GEN. I passi di 2,5 MHz vicino a 200 tornano.
- **Da guardare alla prima sintesi, non è un rilievo:** il kit ha già un `set_clock_groups` su `clk_main_a0` (`cl_ddr_timing_aws.xdc`), con il secondo gruppo vuoto se la DDR è spenta. Vivado in quel caso dovrebbe rifiutarlo ("only one non-empty group remains", da un blog, non da AMD). Se lo accettasse, i fili dimenticati non si vedrebbero. Basta controllare `report_exceptions`. C'è anche `mmcm_cascade.xdc`, commentato nello script del kit: serve se Vivado protesta per il MMCM in fila a quello della shell.

## Verdetto
**Non pulito:** 1 alto provato (rilievo 1). Critici: nessuno.
