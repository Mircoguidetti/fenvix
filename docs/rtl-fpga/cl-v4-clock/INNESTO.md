# E3: l'innesto nei file comuni (25/12/2026)

K1 e il riporto sono chiusi (`docs/rtl-fpga/cl-v4-merge/RISULTATI.md`). Il circuito è innestato (§1). Questo è il disegno dei comandi AWS e dei rapporti (§2 e §3): le scelte sono *decise da Claude, da rivedere*.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** il circuito innestato è quello provato, con K1 dentro (lint, prove brevi, Yosys; quelle lunghe girano su GitHub); i testi del kit AWS nominati qui, letti nel kit al commit c0671419.
- **NON verificato:** che il vero Vivado legga i nomi dei registri come Yosys: non c'è Vivado qui. Per questo il controllo gira dentro la sintesi e la ferma.

## 1. Circuito (fatto)
I 5 file `fnxk_*.sv` e `fnxk_clock_cfg.vh` sono in `core-v4-shell/rtl/`, `make_clock.py`, `check_crossings.tcl` e `cl_timing_user.xdc` in `core-v4-shell/aws/`. `fnx4_cl.sv` lo fa `fai_ponte.py`. Il circuito di prima, con K1, è in `cl-v4-clock/frozen/` per il confronto.

## 2. Comandi AWS (`core-v4-shell/aws/`)
**La frequenza si dice al lancio, come la taglia, senza un valore di serie: `FNX_MHZ`.** Il passaggio c'è sempre (senza, i core andrebbero a 250 fissi, che è quello che E3 toglie).
1. `lancia.sh`: `FNX_MHZ` manca, è scritta male, o il generatore non la sa fare: si ferma prima di chiamare AWS (la chiede a `make_clock.py`, lo stesso che gira sulla macchina). Il circuito da spedire deve avere passaggio e generatore, e non il modello di prova `xilinx_models.sv`.
2. Sulla macchina, passo 1: `make_clock.py --mhz $FNX_MHZ` scrive insieme `fnxk_clock_cfg.vh` (letto dal circuito) e `cl_timing_user.xdc` (letto da Vivado): non possono dire due cose diverse.
3. Dopo aver creato la CL, il programma nuovo `kit_clock.py` cambia **la copia del kit sulla macchina** e si ferma se un testo non c'è una volta sola:
   - mette i vincoli nel file che `synth_fnx_cl_f2.tcl` legge, preso da quello script;
   - toglie il `set_clock_groups` di `cl_ddr_timing_aws.xdc` (senza la DDR il suo secondo gruppo è vuoto, e un gruppo solo vale "staccato da tutti gli altri clock", UG903: nasconderebbe il passaggio), e solo se nel nostro top `EN_DDR = 0`;
   - mette il controllo dei vincoli dopo `synth_design` e, nel collegamento, prima di `opt_design`: se fallisce Vivado si ferma lì, senza pagare il piazzamento.
4. `rapporti.tcl`: lo stesso controllo sul circuito finito. Se un limite manca conta come errore: la regola non decide. Se è instradato guarda anche che ogni percorso fra i due clock e gli scarti fra i bit dei puntatori **rispettino** il limite (`fnxk_late`): se no la riga dice `passaggio=lento`.
5. Le righe del controllo (`FNXK CROSSING …`) escono sulla console come `FNX|passaggio`: se Vivado si ferma si legge perché.
6. Se Vivado si ferma solo perché rifiuta di piazzare un generatore dietro l'altro (il nostro dietro quello della shell) la corsa vale SENZA NUMERI, non un tentativo contro la v4: `FNX_MMCM_CASCADE=1` accende la riga di `mmcm_cascade.xdc` che il kit tiene spenta. Di serie è spenta (deciso da Claude, da rivedere): è spenta anche nello script che usiamo, con cui AWS costruisce `cl_mem_perf`, che ha dentro generatori presi dallo stesso clock come il nostro. L'altra strada del kit (`hlx`, `opt_design_pre.tcl:136`) invece la accende. Quale serva a noi lo dice solo Vivado. Se la cascata era già accesa, o se Vivado non piazza un altro pezzo dei clock (BUFG, regioni di clock), o se c'è anche un errore di posto, il programma si ferma: la stessa corsa finirebbe uguale, decide Claude con gstack.

**Prova nuova, `prova_clock.py`:** prende la cartella che `sulla_macchina.sh` lascia nel kit vero, legge il circuito con Yosys, poi **esegue gli script veri del kit** (`synth_fnx_cl_f2.tcl`, `build_level_1_cl.tcl`) in Tcl con i comandi di Vivado finti. Guarda la frequenza del generatore nella rete, quella del registro 0x34 e quella dei vincoli contro quella chiesta. Errori messi apposta: vincoli assenti, vuoti, con un altro nome o di un'altra frequenza; riga del kit rimasta; controllo non messo; file tolto; generatore di una IP che lo script non legge; circuito con una frequenza diversa.

## 3. Rapporti e regola del 95 %
1. **Ogni percorso si classifica sul suo clock.** `generale` cerca i 20.000 arrivi peggiori da `clk_core` a `clk_core` e quelli da `clk_main_a0` a `clk_main_a0`. I percorsi fra i due non entrano nei conti: li guarda il controllo del punto 4 di §2.
2. **`aws=`, numero nuovo:** il peggiore sul clock di AWS (lo scambio, il lato AWS del passaggio, la shell). Deve tenere 250. Se il margine è positivo sono 250; se manca qualcosa conta in proporzione al limite di quel percorso, che nella shell può essere mezzo periodo o due. Non entra in S, oggi, scambio, né nel clock vero dei core. Se è sotto 250, o se il passaggio è lento, `regola.py` non applica la tabella: quel circuito non si può usare, si corregge lì, e la sintesi non conta come tentativo. Non è un motivo per la strada B, che lo avrebbe uguale.
3. **`scambio=` resta raccolta e consegna**, più il lato core del passaggio (pezzo nuovo `passaggio`), che anche la B avrebbe. I pezzi si fanno solo con i registri che Vivado dice essere sul clock dei core: il nome non basta, il passaggio ne ha da tutte e due le parti. `host=` resta il ponte e la porta, che ora vanno al clock dei core.
4. **Il tetto è la frequenza chiesta** (`clock=` nella riga della regola), non più 250: Vivado smette di migliorare un percorso quando la tiene. `S`, `oggi`, `scambio`, `memoria`, `host` si contano al più quella; `aws` al più 250. Se tutto la tiene, `regola.py` dice che il numero è un minimo: per sapere se si va più veloci serve una sintesi con una frequenza più alta. Così un "V4" vale **fino alla frequenza chiesta**: se S è sotto 237,5 e un pezzo comune è al tetto, `regola.py` scrive "V4 fino a 200 MHz".
5. Una riga senza `clock=` (la sintesi del 24/12) si legge come prima, con 250.
6. Un percorso che arriva troppo presto (hold) non dipende dalla frequenza: `regola.py` lo dice in fondo alla risposta, e quel circuito non si usa. I numeri valgono lo stesso per scegliere il core.
7. Un errore del passaggio (vincoli mancanti, frequenza costruita diversa) conta in `errori=`: il programma non decide.

File: `rapporti.tcl`, `prova_rapporti.py`, `regola.py`, §4 di `docs/rtl-fpga/core-v4/PIANO-sintesi-v4.md`. **La tabella "Cosa si fa" non si tocca.**

**Revisione di questo disegno** (`plan-eng-review`, `gstack/07-piano-innesto-gstack.md`): 0 critici, 1 alto, 5 medi, corretti tutti prima di scrivere il codice. L'alto: un percorso del passaggio in ritardo non lo vedeva nessuno.

## 4. Contratto e prove
- `docs/rtl-fpga/contratti/CL.md` §2: registro 0x34, 0x30 che svuota le code, bit 2 **e bit 4** di 0x08 che contano anche le scritture ferme prima del passaggio, e la regola "dopo ogni DMA si legge 0x34", **con la sua eccezione**: un clock che si ferma con il segnale di aggancio ancora alto non si vede in 0x34, si vede solo perché le letture non rispondono, quindi l'host deve avere un tempo massimo. La mappa per l'host (`fnx_cl_mappa.h`) è di H1: si scrive nel contratto che manca.
- `cl-v4-exchange/` prova il top vero con un clock solo (`CROSSING=0`, uguale ciclo per ciclo a prima); gli stessi programmi con i due clock girano in `cl-v4-clock/`.
- Prova 9: `fai_aws.py --controlla`, `prova_rapporti.py`, `test_aws_finto.sh`, `test_macchina.sh`, `prova_design.py`, `prova_clock.py`, `regola.py --prova`, e le prove 1, 3, 4, 6, 8 sui file veri. gstack e revisore esterno fino a zero critici e alti. Poi `claude/agenti`.
