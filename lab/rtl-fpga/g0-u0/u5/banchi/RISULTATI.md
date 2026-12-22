# U5, proposta 2: i tre banchi UVM pubblici in Verilator 5.054 e i loro chip nel convertitore di N5 (22/12/2026)

Proposta 2 di `../RICOGNIZIONE.md`: costruire e far girare in Verilator 5.054 i tre banchi UVM pubblici con un chip
vero (`regfile`, `adder`, MMU di C910), **senza guscio**, e passare i loro chip dal convertitore di N5
(`lab/rtl-fpga/n5-clock/fnxir2/converti2.py`, usato da fuori, non cambiato), guardando tempo e memoria.
Ogni banco è provato anche con il chip rotto apposta, per vedere che il banco controlla davvero qualcosa.
Per l'adder, l'unico chip che il convertitore accetta, il traffico del banco UVM è anche rigiocato nel modello FNX-IR v2
(guscio di prova di N5, `n5-clock/guscio/guscio.py`, usato da fuori).

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO):** costruzione e test dei tre banchi con Verilator 5.054 e UVM al commit scritto sotto; i
  test con il chip rotto apposta; il convertitore di N5 sui tre chip, con il messaggio di errore, il tempo e la memoria
  (massimo RSS dei figli, `memoria.py`); per l'adder il confronto tick per tick fra il chip nel banco UVM e il modello
  FNX-IR v2. Tutto è stato rifatto da zero in una cartella nuova da `rifai_banchi.sh`, con gli stessi numeri (sezione
  "Rifatto da zero").
- **NON verificato:** il banco con il chip **dietro il guscio** (non c'è ancora il guscio generato: G1-G4); la copertura
  dei banchi (nessuno dei tre la raccoglie con Verilator: non l'ho cercata oltre il codice dei test); che la copia di
  UVM 1.2 usata per l'adder (`gchinna/uvm-1.2`, la stessa di `mercato/uvm/prepara.sh`) sia uguale al pacchetto di
  Accellera (il download da accellera.org è stato rifiutato dal proxy, HTTP 403); il regfile e la MMU nel modello
  (il convertitore li ferma, sotto).
- **Macchina:** Xeon a 2,8 GHz, 4 core, 15 GiB (la stessa di `../../agenti/risultati/lscpu-22-12.txt`).

## Risultato in breve

Sì, i tre banchi girano in Verilator 5.054 senza cambiare i loro file. Due su tre controllano davvero il chip
(adder e MMU: il chip rotto dà errori UVM); il regfile no: su 20 semi non controlla nessuna lettura. Nel convertitore
di N5 passa solo l'adder, e il suo traffico UVM rigiocato nel modello FNX-IR v2 dà 0 differenze in 44 tick (il chip
rotto ne dà una al tick 6). Il regfile e la MMU sono fermati da due regole volute del convertitore di N5 (variabile di
interface scritta in un blocco con fronte; memoria senza valore iniziale): serve una correzione del convertitore, che è
un file di N5 (sotto, "Cosa serve dopo").

| Banco | Costruzione | Test | Chip rotto | Convertitore di N5 |
| --- | --- | --- | --- | --- |
| `regfile` (`iamavolk/UVM_3.1_Testbench` f6afd725) | 72 s | `reg_test` e `reg_write_only_test`: 20 semi l'uno, UVM_ERROR 0 e UVM_FATAL 0; letture controllate **0** (58 saltate da `reg_test` perché "lette prima di una scrittura") | non provato: il banco non controlla nessun dato, quindi non può vedere un chip rotto | si ferma: variabile di interface `rdata` senza valore iniziale scritta in un blocco con fronte (regola di FNX-IR v2 §4); 0,6 s, 42 MiB. Riscritto da noi con le variabili nel modulo (prova, non il chip del cliente): si ferma su una memoria senza valore iniziale |
| `adder` (`cheajguevara/Verilator_UVM` 41aed9ff) | `make compile` così com'è | 3 semi: UVM_ERROR 0, 18 PASS su 18, corse uguali | `sum + 1`: 18 UVM_ERROR, 0 PASS | passa: 14 operazioni, 3 registri, 0 memorie, 1,0 s, 58 MiB; traffico UVM nel modello: 44 tick, **0 differenze**; chip rotto: differenza al tick 6 (modello 0x0, chip 0x1) |
| MMU di C910 (`tenstorrent/tt-riscv-mmu-tb` b0847b7d) | 144 s | 5 test: `mmu_base_test` PASS (0 controlli), `mmu_ifu_test` 685 su 685, `mmu_lsu_test` 720 su 720, `mmu_ifu_lsu_test` 1407 su 1407, `mmu_tlb_inv_test` 5913 su 5913; 13-24 s l'uno | bit 0 dell'indirizzo fisico dell'IFU invertito: `mmu_ifu_test` FAIL, 622 errori su 685 | si ferma: memoria `fpga_ram.mem` senza valore iniziale (regola di FNX-IR v2 §4), dopo 153 s e 3.983 MiB |

Tutti i numeri sono MISURATI su questa macchina. Il riassunto della corsa da zero è in `risultati/risultato-rifai.txt`
e quello della prova della RAM a 0 in `risultati/mmu-init0.txt`; i log interi sono in `/home/claude/agw/u5b` (prima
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
- `adder`: `make compile UVM_HOME=... VERILATOR=verilator`, così com'è, con UVM 1.2 di `gchinna/uvm-1.2` a3cb9113 e
  `uvm-verilator` 5d72b661 (`+define+UVM_NO_DPI`).
- MMU: `make compile` e `make run-only` del banco con variabili (`PYBIN_DIR`, `PY_INC`, `PY_SHLIB`, `CXX`,
  `VLT_LDFLAGS_OVERRIDE`): Python 3.11 con la sua libpython (con il 3.13 di sistema manca `PyThreadState_GetUnchecked`),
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
chip rotti, convertitore) e scrive `risultato.txt`. Corsa del 22/12 in `/home/claude/agw/u5r` (circa 30 minuti):
stessi risultati della prima corsa per ogni test (regfile 20 + 20 semi con 0 letture controllate, adder 18 PASS su 18
per 3 semi e 18 errori col chip rotto, 44 tick con 0 differenze e differenza al tick 6 col chip rotto, MMU 685, 720,
1407 e 5913 controlli giusti, 622 errori su 685 col chip rotto) e stessi messaggi del convertitore. Cambiano solo tempo
e memoria della conversione della MMU: 132 s e 4.403 MiB (prima 153 s e 3.983 MiB): la memoria non è un numero
fisso, va letta come "4-4,5 GiB" (MISURATO, 2 corse).

## Cosa serve dopo (soluzione concreta)

1. **U5 si può fare oggi solo con l'adder** (chip piccolo: 2 uscite, 3 registri). Per mostrare un chip vero serve la
   MMU: il convertitore di N5 deve accettare le memorie senza valore iniziale (`fpga_ram.mem`), che oggi ferma per
   classe perché circt-verilog 1.165 le sostituisce con costanti (FNX-IR v2 §4). È un file del thread N5: la
   correzione la decide il suo padrone (sezione 9 voce 10 del piano, insieme alla correzione della memoria del
   convertitore). Strada concreta che non tocca nessun file: per la prova di U5 una copia della MMU con `initial` a 0
   sulla memoria, scritta da noi come per il regfile, e dichiarata come chip cambiato. `fpga_ram` è la RAM della
   jTLB, quindi è parte della MMU vera: `ct_mmu_jtlb_tag_array.v` e `ct_mmu_jtlb_data_array.v` usano
   `ct_spsram_256x196` e `ct_spsram_256x84`, che nella lista del banco sono i modelli `ct_f_spsram_*` della cartella
   `gen_rtl/fpga/rtl`, fatti con `fpga_ram` (letto in `mmu_unico.v` r. 672 e 843-871, 973-980). Nel silicio è una
   SRAM con contenuto iniziale non definito, quindi lo 0 cambia il risultato solo se il chip legge una voce prima di
   scriverla: la prova lo deve controllare (chip con 0 contro chip senza 0, tutto in Verilator, stesso esito dei 5
   test). Il regfile ha lo stesso problema più l'interface.
   **Provato (MISURATO, 22/12):** una copia di `mmu_unico.v` con un blocco generate che mette a 0 ogni voce di `mem`
   in `fpga_ram` (`initial mem[i] = 0`; con un `for` dentro un `initial` il convertitore si ferma, Q4, provato). Con
   questa copia (`prova_mmu_init0.sh`, che la scrive da `mmu_unico.v`) il convertitore supera la memoria e si ferma
   dopo 154,5 s e 4.363 MiB (prima corsa a mano) o 177,2 s e 5.045 MiB (corsa dello script, con altre prove che
   giravano sulla macchina nello stesso momento) su un'altra regola:
   `x_ct_mmu_iutlb/x_ct_mmu_iplru/refill_num_index: reset attivo basso non scritto come negedge porta` (D6). Il blocco
   nel sorgente è `always @(posedge lru_clk or negedge cpurst_b)` (`ct_mmu_iplru.v` r. 396): il reset è nella forma
   giusta, ma il clock `lru_clk` è un filo che esce dalla cella `gated_clk_cell` e non una porta di ingresso, e
   `forme_negedge.py` di N5 vuole che ogni fronte sia di una variabile con `direction INPUT` (r. 130). Quasi tutti i
   blocchi della MMU hanno il clock da una `gated_clk_cell`. Quindi per la MMU servono due cose nel convertitore di N5
   (lavoro del suo padrone, da stimare): la memoria senza valore iniziale e il clock che passa da una cella che lo
   copia (`assign clk_out = clk_in`, la cella della cartella `fpga` di C910). Strada che non tocca file di altri, per
   provare subito: nella copia di prova, ogni `gated_clk_cell` sostituita con un filo dritto dal clock della MMU (con
   uno script nostro), dichiarata come chip cambiato e controllata con i 5 test in Verilator (stesso esito). STIMATO
   1-2 h, e dopo la conversione si può fermare su altro: non provato.
2. **Il regfile non vale come prova di U5**: anche tutto in Verilator non controlla nessun dato (0 letture controllate
   su 20 semi). Serve solo come prova che il guscio regge una porta interface.
3. **La memoria del convertitore conta:** 4 GiB e 153 s per i 15.288 righe della MMU su 15 GiB di macchina. Per chip
   più grandi vale quello che il piano già dice per la UART (r. 546-550).

## Tempo

Stima della proposta 2 (ricognizione): 2-4 h (STIMATO). Tempo reale (MISURATO con l'orologio, 22/12, dalle 5:45 alle
7:30 UTC, insieme all'inizio di G1-G2): circa 1 h 15 min di lavoro mio, più circa 1 h di macchina (costruzioni, test,
la corsa da zero di `rifai_banchi.sh` e la prova della RAM a 0). È meno della metà della stima bassa: per la regola del
progetto il lavoro va riletto da capo, e la revisione gstack e quella esterna sono state chieste come rilettura da capo
di tutti i file, non solo del risultato. Il motivo del tempo corto, per quanto lo vedo: due dei tre banchi si
costruiscono così come sono con variabili di `make`, e la stima contava 1 h per banco fra dipendenze ed errori.
