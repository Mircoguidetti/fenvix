# U5, proposta 2: i tre banchi UVM pubblici in Verilator 5.054 e i loro chip nel convertitore di N5 (22/12/2026)

Proposta 2 di `../RICOGNIZIONE.md`: costruire e far girare in Verilator 5.054 i tre banchi UVM pubblici con un chip
vero (`regfile`, `adder`, MMU di C910), **senza guscio**, e passare i loro chip dal convertitore di N5
(`lab/rtl-fpga/n5-clock/fnxir2/converti2.py`, usato da fuori, non cambiato), guardando tempo e memoria.
Ogni banco è provato anche con il chip rotto apposta, per vedere che il banco controlla davvero qualcosa.
Per l'adder, l'unico chip che il convertitore accetta, il traffico del banco UVM è anche rigiocato nel modello FNX-IR v2
(guscio di prova di N5, `n5-clock/guscio/guscio.py`, usato da fuori).

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO):** costruzione e test dei tre banchi con Verilator 5.054 e UVM al commit scritto sotto; i
  test con il chip rotto apposta; il regfile con `+verilator+rand+reset+1` su 300 semi, chip giusto e rotto
  (`prova_regfile_reset.sh`); il convertitore di N5 sui tre chip, con il messaggio di errore, il tempo e la memoria
  (massimo RSS dei figli, `memoria.py`); per l'adder il confronto tick per tick fra il chip nel banco UVM e il modello
  FNX-IR v2. Costruzioni, test, chip rotti e convertitore sono stati rifatti da zero in una cartella nuova da
  `rifai_banchi.sh`, con gli stessi numeri (sezione "Rifatto da zero"); le due prove aggiunte dopo
  (`prova_regfile_reset.sh` e `prova_mmu_init0.sh`) usano quella cartella e sono state fatte con il loro script
  (`prova_regfile_reset.sh` due volte, con gli stessi numeri: la seconda dopo aver aggiunto la conta delle letture
  vere; la revisione gstack del giro 4 ha ricostruito l'eseguibile del regfile in `u5r` con lo stesso comando, 600 log
  su 600 uguali byte per byte).
- **NON verificato:** il banco con il chip **dietro il guscio** (non c'è ancora il guscio generato: G1-G4); la copertura
  dei banchi: il regfile la raccoglie con Verilator (`Makefile`: `VERILATOR_COV := --coverage --coverage-user`,
  bersagli `coverage` e `functional_coverage`; `tb/reg_coverage.svh` ha un covergroup, revisione del giro 1), la MMU
  solo con VCS (`Makefile` r. 362-372, `COV=1` dentro `ifeq ($(SIM),vcs)`), l'adder no (nessun covergroup né opzione di
  copertura nel repository, `grep`); non l'ho fatta girare; che la copia di UVM 1.2 usata per la **MMU**
  (`gchinna/uvm-1.2`, la stessa di `mercato/uvm/prepara.sh`) sia uguale al pacchetto di Accellera (il download da
  accellera.org è stato rifiutato dal proxy, HTTP 403); l'adder e il regfile usano invece UVM di `uvm-verilator`
  (`adder-build.log` r. 1: `+incdir+.../uvmvlt/src`; `rifai_banchi.sh` r. 45); il regfile e la MMU nel modello (il convertitore li ferma, sotto);
  le copie della MMU cambiate (la RAM a 0 di `prova_mmu_init0.sh`, il clock della cella, le uscite su due righe):
  convertite (la prima da noi, le altre solo dai revisori esterni dei giri 4 e 5, una volta l'uno) e **mai
  controllate con i 5 test in Verilator** (`prova_mmu_init0.sh` non fa girare test). Verificati invece (MISURATO) i moduli
  piccoli di `prove-d6/` (comandi ed esiti in `prove-d6/COME.md`).
- **Macchina:** Xeon a 2,8 GHz, 4 core, 15 GiB (la stessa di `../../agenti/risultati/lscpu-22-12.txt`).

## Risultato in breve

Sì, i tre banchi girano in Verilator 5.054 senza cambiare i loro file. Due su tre controllano davvero il chip
(adder e MMU: il chip rotto dà errori UVM). Il banco del regfile invece è rotto così come è pubblicato: non pilota mai
il reset (`rst_n` è solo dichiarato in `tb/regfile_if.sv` r. 5, nessuna scrittura in `tb/`), Verilator lo tiene a 0 e
il chip resta sempre in reset; su 20 semi non controlla nessuna lettura, e su 300 semi dà errori falsi con il chip
giusto. Si usa lo stesso senza cambiare il banco, con l'opzione di Verilator `+verilator+rand+reset+1`: il valore 1
mette **tutte le variabili a 1** all'inizio (non a caso: a caso è il valore 2; guida di Verilator 5.054, `exe_sim.rst`,
e `verilated.cpp` r. 608-616), quindi `rst_n` vale 1 e il chip non è mai in reset. Su 300 semi controlla 77 letture: 38
vengono dalla sequenza del banco e 39 rileggono `mem[15] = 0xFF`, scritto al primo fronte dall'interface tutta a 1 (una
scrittura finta, non del banco). Chip giusto: 0 differenze; chip rotto: 77 differenze, di cui 38 sulle letture vere in
35 semi (`prova_regfile_reset.sh`, sotto). Con il valore 2 (a caso) tornano gli errori falsi: 23 differenze in 20 semi
con il chip giusto (revisori del giro 3). Nel convertitore
di N5 passa solo l'adder, e il suo traffico UVM rigiocato nel modello FNX-IR v2 dà 0 differenze in 44 tick (il chip
rotto ne dà una al tick 6). Il regfile è fermato da due regole volute del convertitore di N5 (variabile di interface
scritta in un blocco con fronte; memoria che circt-verilog sostituisce con costanti). La MMU invece è fermata prima
da un **errore di conteggio del convertitore** (la stessa memoria `fpga_ram` usata con 3 larghezze diverse: con 1 o 2
passava, con 3 si fermava, `prove-d6/`; corretto da N5 il 22/12 alle 13:28 UTC, commit 47210950: ora passa), poi da due casi della regola D6 (clock che passa da una cella; uscita dichiarata
su due righe) e poi da un valore di reset non costante (S8c-bis, revisore esterno del giro 5). Servono correzioni del
convertitore, che è un file di N5, oppure una copia del chip riscritta da noi (sotto, "Cosa serve dopo").

| Banco | Costruzione | Test | Chip rotto | Convertitore di N5 |
| --- | --- | --- | --- | --- |
| `regfile` (`iamavolk/UVM_3.1_Testbench` f6afd725) | 72-92 s | `reg_test` e `reg_write_only_test`: 20 semi l'uno, UVM_ERROR 0 e UVM_FATAL 0; letture controllate **0** (58 saltate da `reg_test` perché "lette prima di una scrittura"). Revisione gstack del giro 1, stesso eseguibile, semi 1-300: 755 letture, 717 saltate, 1 giusta e 37 `mismatch ... actual=0x0` (UVM_ERROR) in 34 semi **con il chip giusto** (primo: seme 22, `expected=0x82, actual=0x0`), perché il chip è sempre in reset. Con `+verilator+rand+reset+1` (tutto a 1 all'inizio; `prova_regfile_reset.sh`, semi 1-300): 77 letture giuste (38 della sequenza, 39 di `mem[15] = 0xFF` scritto dall'interface tutta a 1), 0 differenze, 0 semi con UVM_ERROR | `rdata <= ~mem`: senza l'opzione, 300 semi, uguale al chip giusto (1 giusta, 37 differenze, 34 semi: il banco non lo vede); con `+verilator+rand+reset+1`: 0 giuste, **77 differenze in 73 semi**, di cui 38 sulle letture della sequenza in 35 semi | si ferma: variabile di interface `rdata` senza valore iniziale scritta in un blocco con fronte (regola di FNX-IR v2 §4); 0,6 s, 42 MiB. Riscritto da noi con le variabili nel modulo (prova, non il chip del cliente): si ferma su una memoria senza valore iniziale |
| `adder` (`cheajguevara/Verilator_UVM` 41aed9ff) | `make compile` così com'è | 3 semi (dati diversi): UVM_ERROR 0, 18 PASS su 18 in ognuno | `sum + 1`: 18 UVM_ERROR, 0 PASS | passa: 14 operazioni, 3 registri, 0 memorie, 1,0 s, 58 MiB; traffico UVM nel modello: 44 tick, **0 differenze**; chip rotto: differenza al tick 6 (modello 0x0, chip 0x1) |
| MMU di C910 (`tenstorrent/tt-riscv-mmu-tb` b0847b7d) | 144 s | 5 test: `mmu_base_test` PASS (0 controlli), `mmu_ifu_test` 685 su 685, `mmu_lsu_test` 720 su 720, `mmu_ifu_lsu_test` 1407 su 1407, `mmu_tlb_inv_test` 5913 su 5913; da 0,03 s (`mmu_base_test`) a 24 s l'uno | bit 0 dell'indirizzo fisico dell'IFU invertito: `mmu_ifu_test` FAIL, 622 errori su 685 | si ferma: memoria `fpga_ram.mem` "senza valore iniziale che circt-verilog non tiene come memoria", dopo 153 s e 3.983 MiB; ma circt-verilog la tiene (`seq.firmem`): è un errore di conteggio del convertitore con 3 varianti dello stesso modulo (revisore esterno del giro 5, rifatto da noi: `prove-d6/fpga_ram_varianti*.v`); corretto da N5 nel commit 47210950 (22/12, 13:28 UTC): oggi la MMU si fermerebbe sugli ostacoli dopo (punto 1 sotto; non riconvertita) |

Tutti i numeri sono MISURATI su questa macchina. Il riassunto della corsa da zero è in `risultati/risultato-rifai.txt`
, quello della prova della RAM a 0 in `risultati/mmu-init0.txt` e quello del regfile con `+verilator+rand+reset+1` in `risultati/regfile-reset.txt`; i log interi sono in `/home/claude/agw/u5b` (prima
corsa) e `/home/claude/agw/u5r` (rifatto da zero), fuori dal repository perché pesano centinaia di MB.

## Cosa è cambiato rispetto alla ricognizione

- **Il modello di riferimento della MMU (`tenstorrent/tt-whisper-mmu`) ora è pubblico:** `git ls-remote` dà il ramo
  `main` al commit ad5ce96d, lo stesso registrato come sottomodulo nel banco. Quindi la cartella finta proposta nella
  ricognizione non serve: lo scoreboard ha il suo riferimento vero e controlla ogni traduzione (685-5913 controlli
  per test). `../RICOGNIZIONE.md` è aggiornata.
- **L'adder non è più fermato dal reset asincrono:** FNX-IR v2 lo accetta (`negedge rst_n`).

## Come è fatto (niente file dei banchi cambiati)

- `regfile`: la lista dei file del repository nomina `tb/tb_extras_pkg.sv`, che non c'è; usiamo una lista nostra
  (scritta da `rifai_banchi.sh`). `--trace-fst` chiede `lz4.h`, che sulla macchina non c'è: chiamiamo `verilator` con le
  stesse opzioni del suo script, senza la traccia. La porta del chip è un'interface: per il convertitore il chip è
  messo dentro `regfile_porte.sv`, un modulo nostro con porte semplici.
- `adder`: `make compile UVM_HOME=... VERILATOR=verilator`, così com'è, con UVM di `uvm-verilator` 5d72b661
  (`+define+UVM_NO_DPI`; `adder-build.log` r. 1: `+incdir+.../uvmvlt/src`); lo stesso UVM per il regfile
  (`rifai_banchi.sh` r. 45). Solo la MMU usa UVM 1.2 di `gchinna/uvm-1.2` a3cb9113 (`UVM_ROOT=$W/uvm12`, r. 98).
- MMU: `make compile` e `make run-only` del banco con variabili (`PYBIN_DIR`, `PY_INC`, `PY_SHLIB`, `CXX`,
  `VLT_LDFLAGS_OVERRIDE`): Python 3.11 con le sue intestazioni e la sua libpython (con le intestazioni del 3.13, prese
  dal `python3` del PATH, e la libpython 3.11 il simbolo `PyThreadState_GetUnchecked` non c'è: esiste solo nel 3.13),
  pacchetti Python a versione fissa e solo già compilati in una cartella nostra (`astor==0.8.1 intervaltree==3.2.1
  pybind11==3.1.0 pysv==0.3.1 sortedcontainers==2.4.0 z3-solver==5.5.0.0`), le intestazioni di lz4 v1.9.4 prese da
  GitHub con sha256 controllato e un collegamento `liblz4.so` alla `liblz4.so.1` di sistema in una cartella nostra
  (nessun pacchetto di sistema installato). Sottomoduli ai commit registrati nel banco, controllati con `git ls-tree`:
  openc910 f3bbd357, tt-whisper-mmu ad5ce96d, whisper 934df59a, mem-manager 585efffd, riescue c78c55ed.
- MMU nel convertitore: `converti2.py` sul top `ct_mmu_top` con `--clock forever_cpuclk=2`, sui 28 file del chip
  messi in un solo file nell'ordine della lista del banco (`mmu_unico.v`): file per file si fermava perché la macro
  `PA_WIDTH` è definita in un file e usata negli altri (unità separate).
- Chip rotti: copie nella cartella di lavoro, mai i file dei banchi. Adder: `sum <= {1'b0, a} + {1'b0, b} + 1;`
  (`adder_rotto.sv`). MMU: `^ 1` sul bit 0 di `mmu_ifu_pa` in `ct_mmu_iutlb.v`.
- Rigioco dell'adder (`rigioca_adder.py`): il guscio di prova di N5 (`guscio.genera_sv`) è legato al chip con `bind`
  in un file nostro, scrive i valori di ogni fronte; `tick_da_fronti` e `rigioca` di N5 li danno all'interprete del
  FNX-IR v2 e confrontano le uscite. I tempi del registro sono in ps (precisione 1 ps): un tick base = 5000.

## Rifatto da zero

`bash rifai_banchi.sh CARTELLA_NUOVA` rifà tutto da una cartella vuota (cloni ai commit scritti, costruzioni, test,
chip rotti, convertitore) e scrive `risultato.txt`. Corsa del 22/12 in `/home/claude/agw/u5r` (circa 17 minuti, dai tempi
dei file): stessi risultati della prima corsa per ogni test (regfile: la prima corsa aveva 2 + 2 semi, uguali; la
corsa da zero 20 + 20 semi, con 0 letture controllate; adder 18 PASS su 18
per 3 semi e 18 errori col chip rotto, 44 tick con 0 differenze e differenza al tick 6 col chip rotto, MMU 685, 720,
1407 e 5913 controlli giusti, 622 errori su 685 col chip rotto) e stessi messaggi del convertitore. Cambiano i tempi
(costruzione della MMU 124,3 s contro 144,2 s, `Walltime` nei due `mmu-build.log`; costruzione del regfile 92 s contro
72 s) e la memoria della conversione della MMU: 132 s e 4.403 MiB (prima 153 s e 3.983 MiB): la memoria non è un numero
fisso: 3,9-4,3 GiB sul chip vero (MISURATO, 2 corse) e 4,3-4,9 GiB sulla copia con la RAM a 0 (2 corse).

## Cosa serve dopo (soluzione concreta)

1. **U5 si può fare oggi solo con l'adder** (chip piccolo: 2 uscite, 3 registri). Per mostrare un chip vero serve la
   MMU. La prima fermata, su `fpga_ram.mem`, **non** è la regola voluta di FNX-IR v2 §4 (memoria sostituita con
   costanti): circt-verilog tiene la memoria come `seq.firmem`, e la fermata viene da un errore di conteggio in
   `memorie_tolte` (`lab/rtl-fpga/fase1/fnxir/converti.py` r. 1497-1535 al commit 87351feb, r. 1587-1625 a d5f512aa, usato da `converti2.py`): per un modulo
   con un array usato con più valori dei parametri, la sonda dà una voce dell'array per ogni variante (voci uguali, che
   non dicono di quale variante sono) e il controllo di ogni variante le conta tutte; in più la riga
   `seq.firmem.read_port` conta come una memoria (r. 1518 a 87351feb, r. 1608 a d5f512aa: `seq\.firmem\b`), quindi ogni memoria vale 2: per questo
   con 2 varianti passa. Questo secondo errore da solo fa anche passare senza dirlo una memoria sostituita davvero con
   costanti, se nello stesso modulo c'è un'altra memoria tenuta (revisori del giro 6, provato da loro con moduli
   piccoli, RIPORTATO); per la MMU non cambia niente, il suo unico array è `fpga_ram.mem`. Prova (MISURATO, 22/12, revisore esterno del giro 5 e rifatto da noi): `fpga_ram`
   così com'è in `mmu_unico.v`, in 1 o 2 istanze di larghezza diversa passa (1 e 2 memorie), in 3 istanze (48, 42 e 4
   bit, come nella MMU) si ferma con lo stesso messaggio (`prove-d6/fpga_ram_varianti1-3.v`). È un file del thread N5:
   la correzione la fa il suo padrone: togliere i doppioni della sonda per modulo, nome e posizione (con questo
   `fpga_ram_varianti3.v` passa: provato dal revisore esterno del giro 6 con un involucro suo, `converti.py` non
   toccato, RIPORTATO) e contare solo le righe `seq.firmem` vere, non `read_port`. Casi minimi e comando per rifarli:
   `prove-d6/rifai.sh`. **Aggiornamento del 22/12 (commit 47210950 delle 13:28 UTC):** N5 ha corretto i due errori nel commit 47210950
   ("una voce per nome ... e seq.firmem.read_port non conta come memoria"; scrive di aver provato fpga_ram_varianti1-3
   uguali a Verilator, RIPORTATO): oggi `fpga_ram_varianti3.v` passa con 3 memorie (MISURATO, `prove-d6/rifai.sh`,
   `risultati/prove-d6.txt`, ora atteso così). La MMU con il convertitore di oggi non l'ho riconvertita: restano
   almeno tre ostacoli noti scritti sotto (i due casi D6, clock da `gated_clk_cell` e uscita dichiarata su due righe,
   e il reset non costante S8c-bis), poi le fermate Q1/S3 delle SRAM (viste dai revisori dei giri 5 e 6; scritte qui dopo il giro 10). Prima della
   correzione di N5 la strada concreta che non toccava nessun file era una copia della MMU con `initial` a 0 sulla
   memoria, scritta da noi come per il regfile; con il conteggio corretto quella copia non serve più (punto sotto). `fpga_ram` è la RAM della
   jTLB, quindi è parte della MMU vera: `ct_mmu_jtlb_tag_array.v` e `ct_mmu_jtlb_data_array.v` usano
   `ct_spsram_256x196` e `ct_spsram_256x84`, che nella lista del banco sono i modelli `ct_f_spsram_*` della cartella
   `gen_rtl/fpga/rtl`, fatti con `fpga_ram` (letto in `mmu_unico.v` r. 672 e 843-871, 973-980). Nel silicio è una
   SRAM con contenuto iniziale non definito, quindi lo 0 cambia il risultato solo se il chip legge una voce prima di
   scriverla: la prova lo deve controllare (chip con 0 contro chip senza 0, tutto in Verilator, stesso esito dei 5
   test).
   **Provato (MISURATO, 22/12):** una copia di `mmu_unico.v` con un blocco generate che mette a 0 ogni voce di `mem`
   in `fpga_ram` (`initial mem[i] = 0`; con un `for` dentro un `initial` il convertitore si ferma, Q4, provato). Con
   questa copia (`prova_mmu_init0.sh`, che la scrive da `mmu_unico.v`) il convertitore supera la memoria e si ferma
   dopo 154,5 s e 4.363 MiB (prima corsa a mano) o 177,2 s e 5.045 MiB (corsa dello script; il massimo RSS è per
   processo, quindi la differenza non viene dalle altre prove che giravano; non ne so il motivo) su un'altra regola:
   `x_ct_mmu_iutlb/x_ct_mmu_iplru/refill_num_index: reset attivo basso non scritto come negedge porta` (D6). Il blocco
   nel sorgente è `always @(posedge lru_clk or negedge cpurst_b)` (`ct_mmu_iplru.v` r. 396): il reset è nella forma
   giusta, ma il clock `lru_clk` è un filo che esce dalla cella `gated_clk_cell` e non una porta di ingresso, e
   `forme_negedge.py` di N5 vuole che ogni fronte sia di una variabile con `direction INPUT` (r. 130). Quasi tutti i
   blocchi della MMU hanno il clock da una `gated_clk_cell`. Quindi per la MMU servivano almeno quattro cose nel
   convertitore di N5 (lavoro del suo padrone, da stimare), più quelle che si vedranno dopo: il conteggio delle memorie
   (sopra; corretto da N5 nel commit 47210950, quindi ne restano tre), il clock che passa da una cella che lo copia (`assign clk_out = clk_in`, la cella
   `gen_rtl/clk/rtl/gated_clk_cell.v` di C910), l'uscita dichiarata su due righe e il reset non costante S8c-bis
   (sotto). Strada che non tocca file di altri, per
   provare subito: nella copia di prova, i blocchi che hanno il clock da una `gated_clk_cell` riscritti (con uno
   script nostro) con il clock d'ingresso della cella, che è una porta del loro modulo, dichiarata come chip cambiato e
   controllata con i 5 test in Verilator (stesso esito). Un filo dritto al posto della cella **non basta**: con un
   modulo piccolo, `assign c2 = clk` e `always @(posedge c2 or negedge rst_b)`, il convertitore si ferma sullo stesso
   D6; con il clock preso da una porta di ingresso di un sottomodulo passa (MISURATO, 22/12, moduli in `prove-d6/`
   `filo.v` e `sotto.v`). Nella MMU i blocchi `always` sono 162, di cui 136 con un fronte (gli altri 26 sono
   combinatori); dei 136, 131 hanno il clock da `gated_clk_cell` e 5 da una porta (revisioni gstack dei giri 4 e 5,
   due conteggi; un `grep "always @(posedge"` dà 137 perché conta 6 commenti e non vede 5 blocchi scritti `always@(`).
   **Provata dal revisore esterno del giro 4** (MISURATO da lui, una conversione intera, 159,1 s e 4.524 MiB): con i
   blocchi riscritti il registro `x_ct_mmu_iplru/refill_num_index` passa, ma la conversione si ferma ancora su D6 per
   `x_ct_mmu_dutlb/x_ct_mmu_dutlb_read0/dutlb_plru_read_hit_x`, che ha già clock e reset su porte: l'uscita è
   dichiarata su due righe nello stile Verilog-1995 (`output [15:0] x;` e poi `reg [15:0] x;`), Verilator dà al
   blocco una riga e il MLIR un'altra, e `converti2.py` cerca il blocco per posizione (r. 233-234). Rifatto da noi con
   un modulo piccolo: `output q; reg q;` si ferma su D6, `output reg q` passa (`prove-d6/v95.v`, `v01.v`). Soluzione
   concreta nella stessa copia di prova: una seconda riscrittura che unisce `output` e `reg` in `output reg` (le due
   forme dichiarano la stessa porta). **Provata anche questa dal revisore esterno del giro 5** (RIPORTATO: una
   conversione intera, 152,6 s e 4.912 MiB, log in `prove-d6/COME.md`): copia con la RAM a 0, clock dal `clk_in` della
   cella e 4 uscite unite; la conversione supera i due D6 e si ferma su `x_ct_mmu_ptw/lsu_data_flop: valore di reset
   asincrono non costante (S8c-bis)`, un registro scritto a pezzi da due blocchi con reset asincrono: una quarta
   correzione, nel convertitore o con una terza riscrittura nella copia (STIMATO 1 h, non provata). Le riscritture non
   sono ancora controllate con i 5 test in Verilator. Dopo i registri ci sono altre fermate già viste sui soli moduli
   delle SRAM della MMU: con la RAM a 0 S3, con il conteggio corretto Q1 (revisori dei giri 5 e 6, RIPORTATO; nel
   convertitore questi controlli vengono dopo quelli sui registri, `converti()` r. 2295-2331 a 87351feb, r. 2385-2421 a d5f512aa, e nella MMU intera non
   ci si è ancora arrivati). Quindi la lista non è chiusa: STIMATO almeno mezza giornata per le riscritture, le
   fermate S3/Q1 e i 5 test, senza sapere quante altre fermate ci sono dopo. La strada più corta resta la correzione
   del convertitore da parte del padrone di N5.
2. **Il regfile vale come prova di U5 senza cambiare il banco, con `+verilator+rand+reset+1`** (revisione gstack del
   giro 2, rifatto da noi con `prova_regfile_reset.sh`, MISURATO): l'opzione mette tutto a 1, quindi il chip non è
   mai in reset; su 300 semi 38 letture della sequenza del banco controllate (più 39 di una scrittura finta a
   `mem[15]`), 0 differenze con il chip giusto, 38 differenze vere in 35 semi con il chip rotto. Il controllo è piccolo
   ma vero, e il banco raccoglie la copertura con Verilator. Il chip pubblicato si ferma su due regole giuste del
   convertitore: la variabile di interface scritta in un blocco con fronte (`regfile_porte.sv`, Q2d, tabella) e la
   memoria sostituita con costanti (`regfile_riscritto.sv`; circt-verilog dà un `llhd.sig` con un aggregato di zeri e
   nessuna `seq.firmem`, revisore esterno del giro 5). Ma una copia riscritta con la scrittura della memoria in un
   blocco suo (`prove-d6/regfile_due_blocchi.sv`) **passa già oggi** (MISURATO, `prove-d6/rifai.sh`: 14 operazioni,
   2 registri, 1 memoria) e fa lo stesso di `regfile_riscritto.sv` in Verilator su 20.000 cicli a caso (revisore
   esterno del giro 6, RIPORTATO); non è ancora provata con il banco UVM. È la stessa strada della copia riscritta
   proposta per la MMU, dichiarata come chip cambiato. Con il guscio, l'opzione vale anche per i registri del guscio: va controllato che il
   modello parta con gli stessi valori, tutti a 1 (punto 3).
3. **Quando la conversione della copia della MMU con la RAM a 0 arriverà alla fine** va controllato che il modello parta
   con la RAM a 0 come la copia in Verilator (con il conteggio del punto 1 corretto la copia con lo 0 non serve più) (FNX-IR v2 §4: circt-verilog perde il valore iniziale delle memorie; revisore esterno, punto
   aperto).
4. **La memoria del convertitore conta:** 4 GiB e 153 s per i 15.288 righe della MMU su 15 GiB di macchina. Per chip
   più grandi vale quello che il piano già dice per la UART (r. 546-550).

## Tempo

Stima della proposta 2 (ricognizione): 2-4 h (STIMATO). Tempo reale (MISURATO con l'orologio, 22/12, dalle 5:45 alle
7:30 UTC, insieme all'inizio di G1-G2): circa 1 h 15 min di lavoro mio, più circa 1 h di macchina (costruzioni, test,
la corsa da zero di `rifai_banchi.sh` e la prova della RAM a 0). Il lavoro mio è circa il 60% della stima bassa (1 h 15
min su 2 h), molto meno della stima: per la regola del
progetto il lavoro va riletto da capo, e la revisione gstack e quella esterna sono state chieste come rilettura da capo
di tutti i file, non solo del risultato. Il motivo del tempo corto, per quanto lo vedo: due dei tre banchi si
costruiscono così come sono con variabili di `make`, e la stima contava 1 h per banco fra dipendenze ed errori.

## Revisioni

| Giro | gstack `review` (full, `--all-specialists`) | Revisore esterno | Cosa è cambiato |
| --- | --- | --- | --- |
| 1 | NON PULITO: 0 CRITICO, 1 ALTO, 2 MEDIO, 4 BASSO (`docs/rtl-fpga/g0-u0/gstack/33-review-u5-banchi-giro1.md`) | PULITO: 0 CRITICO, 0 ALTO, 2 MEDIO, 6 BASSO (`.../34-revisore-esterno-u5-banchi-giro1.md`) | ALTO: il banco del regfile non pilota il reset (errori falsi su 35 semi su 300 con il chip giusto; ricontati nel giro 2: 34), corretto in tabella, nel risultato e nel punto 2 di "Cosa serve dopo". MEDI: UVM 1.2 di `gchinna` è della MMU, non dell'adder; il regfile raccoglie la copertura con Verilator. BASSI: cartella di `gated_clk_cell`, forchetta della memoria, sezione in cima di `RICOGNIZIONE.md`, semi della prima corsa, durata della corsa da zero (17 min), tempo di `mmu_base_test`, spiegazione di Python 3.13, percorsi relativi in `rigioca_adder.py` (resi assoluti). Punti aperti: i 72 s di costruzione del regfile non sono in un log (92 s nella corsa da zero); il modello con la RAM a 0 si controllerà quando la conversione della MMU finirà |
| 2 | NON PULITO: 0 CRITICO, 1 ALTO, 1 MEDIO, 3 BASSO (`.../35-review-u5-banchi-giro2.md`) | PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO, 4 BASSO (`.../36-revisore-esterno-u5-banchi-giro2.md`) | ALTO: il regfile si usa senza cambiare il banco con `+verilator+rand+reset+1`; rifatto da noi su 300 semi (`prova_regfile_reset.sh`: chip giusto 77 letture e 0 differenze, chip rotto 77 differenze in 73 semi), corretti risultato, tabella e punto 2. MEDIO: l'adder usa UVM di `uvm-verilator`, non di `gchinna` (sezione "Come è fatto"). BASSI: 34 semi (non 35), memoria nell'intestazione di `rifai_banchi.sh` (3,9-4,3 GiB), numeri della lista 1-4 in ordine, "meno della metà della stima bassa" era falso (è il 60%), nella corsa da zero cambiano anche gli altri tempi (costruzione della MMU 124,3 s contro 144,2 s) |
| 3 | PULITO: 0 CRITICO, 0 ALTO, 2 MEDIO, 3 BASSO (`.../37-review-u5-banchi-giro3.md`) | NON PULITO: 0 CRITICO, 1 ALTO, 1 MEDIO, 1 BASSO (`.../38-revisore-esterno-u5-banchi-giro3.md`) | ALTO (esterno) e MEDIO (gstack): `+verilator+rand+reset+1` mette tutto a 1, non a caso (verificato da noi in `verilated.cpp` r. 608-616); delle 77 letture 38 sono della sequenza e 39 di una scrittura finta a `mem[15]` (ricontate da noi nei log: chip rotto 38 differenze vere in 35 semi); corretti risultato, tabella, punto 2 e `RICOGNIZIONE.md`. MEDIO (gstack): per il regfile servono due correzioni del convertitore, non una. MEDIO (esterno): il filo dritto al posto di `gated_clk_cell` si ferma ancora su D6 (rifatto da noi con un modulo piccolo); la strada scritta ora è riscrivere i blocchi con il clock della porta. BASSI: "rifatto da zero" ristretto a `rifai_banchi.sh`; 35 semi della riga del giro 1; `prova_regfile_reset.sh` si ferma con un messaggio giusto se la cartella non c'è |
| 4 | PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 3 BASSO (`.../39-review-u5-banchi-giro4.md`) | PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO, 1 BASSO (`.../40-revisore-esterno-u5-banchi-giro4.md`) | MEDIO (esterno): la strada della riscrittura dei blocchi provata dal revisore: passa `iplru` ma si ferma su D6 per un'uscita dichiarata su due righe (Verilog-1995); rifatto da noi con un modulo piccolo (`prove-d6/`), scritta la terza correzione e la seconda riscrittura. BASSI: 136 blocchi, non 137 (131 con `gated_clk_cell`); `prova_regfile_reset.sh` girato due volte; il "Risultato in breve" diceva "una correzione". Incidente nelle prove del revisore gstack: una sua copia con collegamenti ha cambiato `u5r/regfile/tb/regfile.sv`; rimesso con `git checkout` e ricostruito, 600 log su 600 uguali |
| 5 | PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 3 BASSO (`.../41-review-u5-banchi-giro5.md`) | NON PULITO: 0 CRITICO, 1 ALTO, 0 MEDIO, 1 BASSO (`.../42-revisore-esterno-u5-banchi-giro5.md`) | ALTO (esterno): la fermata della MMU su `fpga_ram.mem` non è circt-verilog ma un errore di conteggio di `memorie_tolte` con 3 varianti dello stesso modulo; rifatto da noi (`prove-d6/fpga_ram_varianti1-3.v`: 1 e 2 passano, 3 si ferma), corretti risultato, tabella, punti 1, 2 e 3. Dato nuovo dello stesso revisore: con le tre riscritture la conversione si ferma su S8c-bis (scritto nel punto 1, RIPORTATO). BASSI: 162 blocchi `always`, 136 con fronte (spiegazione del 137 corretta); sezione in cima con le copie riscritte non controllate; `prove-d6/COME.md` con comandi, top e log. Quinto giro non pulito: la rilettura delle correzioni l'ha chiesta il coordinatore (lavoro gratis già deciso da una misura) |
| 6 (rilettura delle correzioni del giro 5) | PULITO: 0 CRITICO, 0 ALTO, 2 MEDIO, 3 BASSO (`.../43-review-u5-banchi-giro6.md`) | PULITO: 0 CRITICO, 0 ALTO, 2 MEDIO, 1 BASSO (`.../44-revisore-esterno-u5-banchi-giro6.md`) | MEDI: secondo errore di conteggio (`seq.firmem.read_port` conta come memoria), scritto nel punto 1 e in `rifai.sh`; fermate S3/Q1 già viste sulle SRAM, scritte con una stima più lunga; il regfile riscritto con la memoria in un blocco suo passa già oggi (provato da noi con `rifai.sh`), punto 2 corretto. BASSI: la correzione proposta per N5 ora si può fare (doppioni per modulo, nome e posizione); `rifai.sh` controlla anche il messaggio; la copia con la RAM a 0 non è mai passata dai 5 test (sezione in cima); "almeno tre cose" diventa "almeno quattro" |
| 7 (rilettura delle correzioni del giro 6) | PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 2 BASSO (`.../45-review-u5-banchi-giro7.md`) | PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO (`.../46-revisore-esterno-u5-banchi-giro7.md`) | BASSI: i numeri di riga di `converti.py` erano di 87351feb e il commit d5f512aa di N5 li ha spostati: ora sono scritti tutti e due con il commit; `rifai.sh` controlla anche il numero di memorie dei casi che passano. Aperto (revisore esterno): le conversioni intere della MMU sono state fatte con il convertitore di 87351feb; su 5 pezzi della MMU quello di d5f512aa dà le stesse fermate |
| 8 (rilettura dei bassi del giro 7, solo revisore esterno) | - | PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 2 BASSO (`.../47-revisore-esterno-u5-banchi-giro8.md`) | BASSI: righe di `converti()` a d5f512aa 2385-2421 (non 2385-2436); `rifai.sh` controlla il numero di memorie con un carattere che non è una cifra davanti ("0 memorie" non trova più "10 memorie") |
| 9 (rilettura dei bassi del giro 8, solo revisore esterno) | - | PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 0 BASSO (`.../48-revisore-esterno-u5-banchi-giro9.md`) | nessun rilievo: righe di `converti()` uguali fra 87351feb e d5f512aa (`diff` vuoto); `prove-d6/rifai.sh` esce con 0 e con un convertitore finto che scrive 10, 11, 12 o 20 memorie i casi da 0 memorie danno "NON ATTESO". Fine delle revisioni dei banchi |
| 10 (fpga_ram_varianti3 passa dopo la correzione di N5: esito atteso e testi) | dentro la revisione gstack del giro 6 di G1-G2: 1 BASSO, lo stesso del revisore esterno (`docs/rtl-fpga/g1-g2/gstack/11-review-giro6.md`, B2) | PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO, 0 BASSO (`.../49-revisore-esterno-u5-banchi-giro10.md`) | MEDIO: per la MMU gli ostacoli noti che restano sono almeno tre (i due D6 e S8c-bis), non due, e il conteggio delle memorie era ancora fra le cose da fare: corretto; ora del commit 47210950 (13:28 UTC) |
| 11 (rilettura dei testi del giro 10, solo revisore esterno) | - | PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 3 BASSO (`.../50-revisore-esterno-u5-banchi-giro11.md`) | BASSI corretti: la copia della MMU con la RAM a 0 non serve più dopo la correzione di N5; la riga della MMU nella tabella dice che il conteggio è corretto; Q1/S3 viste dai giri 5 e 6. Per la regola del 22/12 (giro pulito con soli bassi: si correggono, si rifà la prova automatica, si chiude) `prove-d6/rifai.sh` rifatto: uscita 0, uguale a `risultati/prove-d6.txt`. Fine delle revisioni dei banchi |
