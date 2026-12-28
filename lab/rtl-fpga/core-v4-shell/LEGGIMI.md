# Core v4 nella shell di AWS: sintesi di prova

Il core v4 (`../core-v4`) dentro la CL della fase 3, per sapere da Vivado quanto va veloce ogni pezzo. Piano, regola e revisioni:
`docs/rtl-fpga/core-v4/PIANO-sintesi-v4.md`. Niente qui dentro tocca il core di oggi: `fase3` si usa da fuori, com'è.

| File | Cosa |
| --- | --- |
| `rtl/fnx_cl_f2.sv` | il top per la shell F2, scritto a mano: il ponte con la macchina, e lo scambio fra le FPGA (`../exchange-shell`, `../scambio-pcim`) sulla porta PCIM |
| `rtl/fnx4_sizes.vh` | i quattro numeri che una sintesi sceglie: core in x e in y, parole di memoria per core, quali core hanno la memoria. Qui ci sono i valori delle prove; sulla macchina lo riscrive `sulla_macchina.sh` con quelli dati a `lancia.sh` |
| `rtl/fnxk_*.sv`, `rtl/fnxk_clock_cfg.vh` | il clock dei core, diverso da quello delle porte di AWS: generatore, code fra i due clock, spegnimento. La frequenza la scrive `aws/make_clock.py`, insieme ai vincoli di Vivado; prove in `../cl-v4-clock` |
| `rtl/fnx4_per_cl.sv` | un modulo `fnx_macchina` con dentro la macchina v4 e le porte per lo scambio; risponde all'host 7 cicli dopo |
| `rtl/fnx4_cl.sv` | il ponte di `fase3/rtl/fnx_cl.sv` con le letture chieste in fila, le porte per lo scambio e le misure, e il reset dei soli core. Lo fa `fai_ponte.py`: non si cambia a mano |
| `rtl/fnx4_anello.sv` | **non è più nel circuito.** Rimandava alla macchina le righe e i crediti che mandava; lo leggono ancora le prove che confrontano il circuito con quello di prima |
| `sorgenti.txt` | l'elenco dei file, uno solo per tutti gli strumenti |
| `aws/` | i comandi per Mirco e la macchina. `fai_aws.py` li fa da quelli di P10; a mano ci sono solo `tetto.sh`, `rapporti.tcl` e quelli del clock: `make_clock.py`, `kit_clock.py`, `check_crossings.tcl`. Prima di accendere la macchina `lancia.sh` guarda il circuito che sta per spedire, la taglia, la forma dei core e la frequenza chieste: se manca lo scambio o il passaggio fra i due clock, o se un numero manca, è scritto male o non si può fare, si ferma |
| `regola.py` | dai clock della corsa a: v4, B o incerto, e il confronto con 140 MHz |
| `risultati/` | area e percorso peggiore di ogni pezzo, con Yosys |

## Prove (gratis)
Prima `source /home/claude/strumenti/ambiente.sh` (Verilator 5.054). Yosys 0.72 e tclsh 8.6 stanno in `/home/claude/strumenti`; `FNX_YOSYS` e `FNX_TCLSH` ne indicano altri.

| Comando | Cosa prova | Tempo |
| --- | --- | --- |
| `bash lint_f2.sh` | il top con i file veri di AWS | 10 s |
| `python3 ../cl-v4-exchange/run_tests.py --quick` | programmi veri attraverso OCL e PCIS e lo scambio, porta dell'host, comandi vietati, 8 × 8. Prende il posto di `prove_cl4.py`, che si ferma e lo dice | vedi `../cl-v4-exchange/README.md` |
| `python3 ../cl-v4-exchange/run_faults.py` | guasti nell'involucro, nel ponte, nei fili dello scambio, nella porta dell'host e nel core con le URAM (quelli dentro lo scambio li hanno `../exchange-shell` e `../scambio-pcim`). Prende il posto di `guasti_cl4.py` | come sopra |
| `python3 fai_ponte.py --controlla` | il ponte è quello generato | 1 s |
| `python3 prove_ponte.py` | le prove del ponte di P9 sul ponte nuovo, i cicli di una chiamata da 4 e 8 KB, e un banco a caso | 14-28 min, secondo le altre prove in corso |
| `python3 prove_ponte.py --guasti [--parte K/N]` | guasti nel ponte | 19 min |
| `python3 aws/prova_rapporti.py` | i pezzi e i conti di `rapporti.tcl`, con Vivado finto e i nomi veri di tutto il top; `rapporti.tcl` rotto apposta in 50 modi | 3 min |
| `python3 aws/fai_aws.py --controlla` | i comandi AWS sono quelli generati | 1 s |
| `bash aws/test_aws_finto.sh` | i comandi, con `aws` finto; con un circuito senza lo scambio o senza il passaggio, o con una taglia, una forma o una frequenza che manca o è sbagliata, non si accende niente | 30 s |
| `python3 aws/test_collect.py` | la raccolta in tutte le situazioni: ore, cartelle di altre corse, macchina spenta, errori di AWS | 1 min |
| `FNX_KIT_BASE=<kit> bash aws/test_macchina.sh` | la macchina, con il kit vero e Vivado finto. `TAGLIA="4 2 32768 41 187.5 256 lut 5 1"`: core in x, core in y, parole, maschera, MHz dei core, posti nella coda, cassetta, stadi, corsia (1 o 0) | 5 min |
| `FNX_KIT_BASE=<kit> python3 aws/prova_design.py` | la cartella che Vivado leggerebbe, aperta con Yosys: lo scambio c'è, l'anello no, e core, parole, maschera, coda, cassetta, stadi e corsia nella rete sono quelli chiesti; 19 errori messi apposta | 1-3 min |
| `FNX_KIT_BASE=<kit> python3 aws/prova_clock.py` | gli script veri del kit eseguiti con i comandi di Vivado finti, sul circuito che Yosys legge dagli stessi file: generatore, registro 0x34 e vincoli hanno la frequenza chiesta, e senza i vincoli giusti Vivado si ferma; 16 errori messi apposta e 9 kit (quello di oggi e uno con un altro nome accettati, 7 diversi rifiutati) | 2-3 min |
| `python3 regola.py --prova` | la regola | 15 s |
| `FNX_KIT_BASE=<kit> python3 ../cl-v4-merge/memory_mask_check.py` | la maschera delle memorie fatta in due modi, e le URAM contate nel circuito a 64 core. Si rilancia se cambia il top | 12 min |
| `python3 equivalenze.py` | la logica riscritta ad albero nel core è uguale a prima, per tutti gli ingressi | 5 s |
| `python3 stima_yosys.py` | area, percorso peggiore di ogni pezzo e di ogni classe, e nessun registro collegato a tutti i core (`tempi_yosys.py`) | 10-13 min |
| `python3 stima_yosys.py --prova-lenti` | un percorso allungato apposta risulta troppo lento | 6 min |
| `python3 stima_yosys.py --prova-larghi` | la ricerca dei registri collegati a tutti i core ne trova cinque messi apposta | 9 min |

## Lancio e raccolta (li fa Mirco, in AWS CloudShell; costi e tempi nel piano, §5)
0. **Prima, Claude, gratis.** Con la taglia che si vuole pagare: `python3 aws/prova_design.py --taglia "<core in x> <core in y> <parole> <maschera senza 2048'h> <coda> <cassetta> <stadi> <corsia>"` (1-2 minuti anche con 266 core). Apre la cartella che Vivado leggerebbe e controlla
   lati, parole ed elenco dei core con memoria: i rapporti della corsa non distinguono 4 × 2 da 2 × 4, né le parole fino a 16.384. `lancia.sh` guarda anche che ci stiano: 800 URAM, e core secondo la loro forma: al massimo, senza corsia, 342 con la cassetta nelle Block RAM, 385 con la cassetta nelle LUT e la coda da 256, 368 con quella da 512. È il conto di Yosys: vicino al massimo Vivado può non riuscire lo stesso.
   E con la frequenza che si vuole: `python3 aws/prova_clock.py --solo "2 2 1024 5 <MHz>"` (la frequenza non dipende dalla taglia, quindi basta una macchina piccola).
1. **Lancio.** Fra le 18 e le 20 ora italiana: così l'ora limite e l'ultima ora cadono di giorno, il giorno dopo. CloudShell si apre nella regione us-east-1. `<commit>` è quello scritto nel messaggio a Mirco. I comandi con un commit di prima non si usano più.
   ```
   export FNX_SHA=<commit> FNX_CORE_X=<core in x> FNX_CORE_Y=<core in y> FNX_PAROLE=<parole per core> FNX_MASCHERA="<maschera>" FNX_MHZ=<MHz dei core> FNX_CODA=<256 o 512> FNX_CASSETTA=<lut o bram> FNX_STADI=<da 3 a 14> FNX_CORSIA=<1 o 0>; curl -fsSL https://raw.githubusercontent.com/Mircoguidetti/fenvix/$FNX_SHA/lab/rtl-fpga/core-v4-shell/aws/lancia.sh | bash
   ```
   `FNX_MHZ` è la frequenza dei core, da 170 a 250, con al più un decimale (200, 225, 187.5): le porte di AWS restano a 250. Se il generatore non sa farla esatta, `lancia.sh` si ferma prima di accendere.
   `FNX_CODA` sono i posti nella coda degli invii di ogni core; `FNX_CASSETTA` è dove sta la memoria con cui un core riceve i dati dalle altre FPGA: `lut`, o `bram` (mezza Block RAM per core, come prima). Nemmeno loro hanno valori di riserva.
   `FNX_STADI` sono gli stadi di un core, da 3 a 14: devono essere quelli con cui si è compilato il programma, e non hanno un valore di riserva.
   `FNX_CORSIA` è 1 se la macchina ha la corsia, 0 se non ce l'ha: come nel programma. Nemmeno lei ha un valore di riserva. Con 1 ci vogliono almeno 5 stadi, e servono 8 URAM e circa 26.000 + 180 per core LUT in più.
   Le righe per le forme a 5 stadi da 324 core (18 × 18) e da 306 (18 × 17, quella con la corsia) le stampa `python3 ../clock-250/forms.py`, che dice anche se sono pronte per la sintesi.
   Il programma che carica i dati legge i posti e gli stadi dal circuito, e rifiuta un programma che vuole più posti o altri stadi.
   Solo se una corsa prima è finita SENZA NUMERI perché Vivado non riesce a piazzare il generatore del clock, si aggiunge `export FNX_MMCM_CASCADE=1`.
   La taglia sta nel messaggio a Mirco insieme al commit, e non ha valori di riserva: se manca, `lancia.sh` si ferma prima di accendere. Le parole sono 1.024, 2.048, 4.096, 8.192, 16.384 o 32.768. La maschera è la riga che stampa `memory_mask.py`, per esempio
   `2048'h4411441144114411` per 8 × 8 core con la memoria in 1 su 4: deve essere quella con cui si è compilato il programma.
   Alla fine deve dire "CORSA PARTITA". Stampa anche gli orari e il comando per raccogliere, già pronto. Se la pagina si chiude dopo "macchina: i-…", la corsa va avanti da sola e si usa il comando qui sotto. Se si chiude prima, non è partito niente: si rifà il lancio (se una macchina c'è già lo dice, e non ne accende un'altra).
2. **Controllo dopo un'ora.** Nella stessa regione del lancio.
   ```
   export FNX_SHA=<commit>; curl -fsSL https://raw.githubusercontent.com/Mircoguidetti/fenvix/$FNX_SHA/lab/rtl-fpga/core-v4-shell/aws/raccogli.sh | bash
   ```
   Se dice "NON ANCORA FINITA" va tutto bene, non ha toccato niente e dice a che ora rifarlo. Se la corsa si è fermata presto, spegne la macchina, che se no resta accesa a 0,94 €/h.
3. **Raccolta.** Lo stesso comando, all'ora detta dal controllo. Se dice ancora "NON ANCORA FINITA", si rifà all'ora che scrive. Salva le righe e spegne la macchina. All'ultima ora, scritta dal lancio e da ogni controllo, la macchina si cancella da sola e le righe si perdono.

## Dopo la corsa
Si salva in un file nuovo, uno per corsa, quello che stampa `raccogli.sh` (oppure si scarica `righe-<macchina>.txt` dalla cartella che scrive in fondo) e si lancia `python3 regola.py --corsa FILE`: dice come è finita la corsa, cosa fare e a quanto va davvero questa v4 (140 MHz: 3 volte Verilator con i numeri di oggi).

Come è finita la corsa lo legge `python3 regola.py --corsa FILE [rifatte]` dalle righe FNX, in quest'ordine: (1) il file non è intero o non si capisce (più di una corsa o quella di un altro commit, manca FNX|FINE, le righe FNX non sono quante ne dice righe=, il loro testo non dà l'impronta= scritta dalla macchina, instradamento non letto), oppure il circuito è arrivato in fondo (c'è un post_route e non risulta scollegato) ma la riga finale della regola manca, non ha i numeri o ha errori= diverso da 0, o la build è stata fermata dal tempo massimo: il programma si ferma e lo dice, non si decide niente; (2) build fermata dal tempo massimo: NON RIESCE; (3) la riga finale della regola con i numeri di un circuito instradato e collegato tutto ("post_route: collegato tutto" o "post_route.VIOLATED: collegato tutto"): V4, SOTTO o INCERTO; (4) Vivado dà un errore di posto (DRC UTLZ), piazzamento o instradamento, o il circuito instradato non è collegato tutto: NON RIESCE, tranne quando non riesce a piazzare i clock: se l'unico errore di posto, piazzamento o instradamento è un generatore di clock dietro un altro (cascata di MMCM) ed era senza FNX_MMCM_CASCADE=1 è SENZA NUMERI, se no il programma si ferma e non si decide niente; (5) tutto il resto: SENZA NUMERI. Una corsa SENZA NUMERI non si conta fra le sintesi rifatte, ma conta nelle 5 e nei soldi.

- **Con un numero di core diverso da 64** (lo dicono le righe `FNX|taglia` e `FNX|taglia_costruita`) la tabella non vale: il programma dà i clock e "NON SI DECIDE NIENTE CON LA TABELLA". Vale `CONFRONTO-D4.md` §5 punto 4, e si decide con gstack.
- **Se la taglia contata nel circuito non è quella chiesta** non si decide niente, comunque finisca la corsa: i numeri sarebbero di un altro circuito.
- **Se gli stadi, la cassetta o la coda contati nel circuito non sono quelli chiesti** (riga `FNX|forma_costruita`) vale lo stesso: dove mettere la cassetta per Vivado è un consiglio, e se fa altro spazio e clock sono di un altro core. Gli stadi si leggono dal numero più alto nei nomi dei registri `st_*`: nella sintesi del 24/12 i nomi dello stadio 2 e del 12 sono così; quello dell'ultimo registro non si è ancora visto.
- **Memoria della macchina.** Le righe `FNX|memoria_vivado` dicono il picco che Vivado scrive nel suo log e la memoria rimasta libera al minimo. Se il sistema ferma Vivado perché è finita, la corsa finisce `memoria_finita`: è SENZA NUMERI, e la stessa corsa finirebbe uguale.
- **`rifatte`:** dopo la prima sintesi andata male (SOTTO o NON RIESCE) si aggiunge in fondo al comando quante se ne sono fatte da allora: 1 alla successiva, poi sempre 2, senza contare le SENZA NUMERI. Il programma ripete il conto che ha usato.
- Se dice NON RIESCE perché il circuito non è collegato tutto, prima di rifare qualcosa Claude legge le righe `FNX|instradamento`: con 0 collegamenti in errore può essere solo il modo in cui Vivado conta i fili della shell di AWS (non si può verificare senza Vivado).
- Se il programma dice che i numeri mancano o sono parziali, la sintesi non si rifà: Claude legge le righe `FNX|rapporti_errore` e i numeri che ci sono, e decide con gstack.
- **Due clock.** `clock=` è la frequenza chiesta: se tutto la tiene, il numero vero può essere più alto e lo dice solo una sintesi con una frequenza più alta. `aws=` sotto 250 o `passaggio=lento` vuol dire che quel circuito non si può usare: si corregge lì, e la sintesi non conta come tentativo. Le righe `FNX|passaggio` dicono se i vincoli fra i due clock c'erano, e perché Vivado si è fermato se non c'erano.
- `host=?` vuol dire che nessuna ricerca ha trovato percorsi della porta dell'host. Non entra nel conto, ma se è la più lenta di tutti cambia il passo dopo (tabella nel piano, §4).
- La tabella vale solo per questa prova a 64 core; per la sintesi di lr10 vale `CONFRONTO-D4.md` §5 punto 4.
- Il clock della corsa del core di oggi (112,9 MHz) è fermo sul filo fra il ponte dell'host e i core: non entra nella regola. Serve solo a vedere se i pezzi di oggi vanno più piano dentro la v4 che da soli.
