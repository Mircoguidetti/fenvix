# Revisore esterno, U5 banchi, giro 1 (22/12/2026)

Revisore indipendente (altra istanza di Claude). Ho ricevuto solo i file e la domanda. File rivisti: tutta
`lab/rtl-fpga/g0-u0/u5/banchi/` e la parte di `lab/rtl-fpga/g0-u0/u5/RICOGNIZIONE.md` cambiata nel commit 52ff1a56.
Ho letto anche `n5-clock/fnxir2/converti2.py`, `forme_negedge.py`, `n5-clock/guscio/guscio.py` e
`docs/rtl-fpga/contratti/FNX-IR-v2.md` §4, senza cambiarli. Le mie prove sono in `/home/claude/agw/rev-u5-est1/`.

Domanda: i numeri e le affermazioni sono veri e hanno una prova? Gli script fanno quello che dicono? Le prove con il chip
rotto mostrano che i banchi controllano davvero il chip?

## Esito: PULITO (0 CRITICO, 0 ALTO; 2 MEDIO, 6 BASSO)

I risultati di fondo sono veri e li ho rifatti o ricontrollati: i tre banchi girano, adder e MMU vedono il chip rotto,
il regfile no, nel convertitore passa solo l'adder, e regfile e MMU si fermano per i motivi scritti. Gli errori trovati
riguardano solo la descrizione (quale UVM, la copertura, i tempi), non le conclusioni.

## Confermati (con la prova)

1. **Regfile, 0 letture controllate.** Nei log di `u5r` su 20 semi `reg_test` ha 42 scritture, 58 letture e 58
   "skipping". Quindi ogni lettura è saltata, a qualunque livello di dettaglio dei messaggi (il messaggio "matched" è
   `UVM_HIGH`, `reg_scoreboard.svh`). `reg_write_only_test` ha 100 scritture e 0 letture. I semi cambiano davvero la
   corsa: i log dei semi 1, 2, 4, 5 e 20 hanno md5 diversi.
   **Prova mia (chip rotto del regfile, che il lavoro non aveva fatto):** `vif.rdata <= ~mem[vif.addr]`, stessa
   costruzione, 20 semi di `reg_test`. Risultato: UVM_ERROR totali 0, 58 letture saltate. Il banco non vede un chip
   rotto, come dice RISULTATI.
2. **Adder.** `rigioca_adder.py`, rifatto da me: chip giusto → `PASS 18, FAIL 0`, "44 tick attivi, 0 differenze",
   rc 0. Chip rotto → `UVM_ERROR : 18, PASS 0, FAIL 18`, "DIFFERENZA: tick attivo 6 (tempo 65000) ... modello 0x0,
   chip 0x1", rc 3. Il registro del guscio ha 44 righe F. `rigioca()` (guscio.py r. 281-293) confronta tutte le uscite
   a ogni tick. Il modello viene dal chip giusto e il banco usa quello rotto, quindi la differenza mostra che il
   confronto funziona. I 3 semi danno dati diversi (`adder-1.log` e `adder-2.log` diversi dalla riga 24) e sono uguali
   fra la prima corsa e quella da zero (le righe PASS/FAIL coincidono).
3. **MMU.** I 5 test e il chip rotto danno i numeri scritti (685, 720, 1407, 5913, e col chip rotto 622 errori su 685),
   uguali in `u5b` e `u5r`. La riga cambiata nella copia rotta è `ct_mmu_iutlb.v` r. 573 (`... ^ 1;`). I cloni dei
   banchi hanno 0 file cambiati (`git status`); solo `mmu_rotto/rtl/openc910` ha `ct_mmu_iutlb.v` cambiato.
4. **`tt-whisper-mmu` pubblico oggi.** `git ls-remote` dà `refs/heads/main` = ad5ce96d, lo stesso del sottomodulo
   (`git ls-tree`).
5. **Convertitore.** Tempi e memorie in `risultati/` sono uguali ai log: `u5r/conv-mmu.log` 132,1 s e 4403 MiB;
   `u5b/conv/mmu.log` 153,3 s e 3983 MiB; `u5i/convb.log` 154,5 s e 4363 MiB; `u5i/conv.log` fermato da Q4 con il
   `for` dentro un `initial`; `u5r/conv-mmu-init0.log` 177,2 s e 5045 MiB. `risultato-rifai.txt` è uguale byte per
   byte a `u5r/risultato.txt`. La corsa a mano (`u5i/mmu_init0b.v`) e quella dello script (`u5r/mmu_init0.v`) hanno lo
   stesso codice.
6. **"Il convertitore supera la memoria" con la RAM a 0.** È vero. Il controllo della memoria è in `C.mlir_da_verilog`
   (`fase1/fnxir/converti.py` r. 886), che `converti2.py` chiama alla r. 451, prima di `converti2_testo` (r. 457), dove
   c'è D6.
7. **Causa del D6.** Ho lanciato `forme_negedge.forme_negedge` di N5 su `u5r/mmu_init0.v` (`forme.py`, `forme.out`).
   Per `refill_num_index` (righe 1809 e 4158) dà `[('NEG', True), ('POS', False)]`: il reset è un fronte su una porta di
   ingresso e il clock no. `_sorgente_negedge` (`converti2.py` r. 238) vuole che tutti i fronti siano su porte di
   ingresso. Il filo è `wire lru_clk` (r. 1849 di `mmu_unico.v`), che esce da `gated_clk_cell`. Ho contato 234
   posizioni su 239 con un fronte che non è su una porta, quindi "quasi tutti i blocchi" è giusto.
   `forme_negedge.py` r. 130 e `ct_mmu_iplru.v` r. 396 sono citati giusti.
8. **Altre righe citate:** `mmu_unico.v` r. 672 (`module fpga_ram`), 843-871 e 973-980 (istanze di `fpga_ram`);
   FNX-IR v2 §4 (r. 85-149, memorie e variabili di interface); piano r. 546-550 (UART, 497 s); Verilator 5.054;
   macchina con 4 core Xeon a 2,8 GHz.
9. **Script.** `rifai_banchi.sh` fa quello che dice: cloni ai commit, controllo dei sottomoduli, costruzioni, test,
   chip rotti come copie e convertitore. `prova_mmu_init0.sh` controlla che `mem` sia dichiarata una sola volta e
   aggiunge una riga sola (`diff`: solo `693a694`). `memoria.py` usa `RUSAGE_CHILDREN`, cioè il massimo RSS del singolo
   processo figlio più grande (come scritto), non la somma.

## Corretti (errori provati)

1. **MEDIO. Il UVM 1.2 di `gchinna` non è quello dell'adder: è quello della MMU.** RISULTATI dice "adder: ... con UVM
   1.2 di `gchinna/uvm-1.2` a3cb9113 e `uvm-verilator`", e nel NON verificato "la copia di UVM 1.2 usata per l'adder".
   Prova: `u5r/adder-build.log` r. 1 compila `/home/claude/agw/u5r/uvmvlt/src/uvm_pkg.sv`, cioè `uvm-verilator`
   (`UVM_VERSION 2020`, `uvm_version_defines.svh` r. 40). `u5r/mmu-build.log` r. 3 e 56 invece usano
   `/home/claude/agw/u5r/uvm12/src/uvm_pkg.sv`, e `rifai_banchi.sh` passa `UVM_ROOT=$W/uvm12` solo alla MMU. Quindi il
   dubbio "uguale al pacchetto di Accellera" vale per la MMU (il banco di Tenstorrent scarica UVM 1.2 da accellera.org,
   `Makefile` r. 514-515), e la descrizione della MMU non dice quale UVM usa.
2. **MEDIO. "Nessuno dei tre [banchi] raccoglie la copertura con Verilator" è falso per il regfile.** Il `Makefile` del
   regfile ha `VERILATOR_COV := --coverage --coverage-user` e i target `run_cov`, `coverage` e `functional_coverage`
   (`verilator_coverage --filter-type covergroup`). L'agente crea `reg_coverage`, un `covergroup` su addr, wr_en e rd_en
   (`reg_agent.svh` r. 9, 41-42, 54-55). La MMU ha la copertura solo nel ramo VCS (`Makefile` r. 360-370).
3. **BASSO. "13-24 s l'uno" per i 5 test della MMU.** `mmu_base_test` dura 0,029 s (`u5b`) e 0,043 s (`u5r`). Gli
   altri 4 vanno da 11,6 a 24,1 s (`walltime` nei log).
4. **BASSO. Durata della corsa da zero.** RISULTATI scrive "circa 30 minuti" e l'intestazione dello script "circa 25
   minuti". La cartella `u5r` nasce alle 06:23:12 e `risultato.txt` è scritto l'ultima volta alle 06:40:13 (`stat`):
   17 minuti.
5. **BASSO. "Stessi risultati della prima corsa ... regfile 20 + 20 semi".** La prima corsa (`u5b`, indicata da
   RISULTATI) ha solo i semi 1 e 2 per test (`regfile-reg_test-{1,2}.log`, `regfile-reg_write_only_test-{1,2}.log`),
   anche se tutti con 0 letture controllate. Le 20 + 20 sono solo nella corsa da zero.
6. **BASSO. Spiegazione di Python 3.13.** "Con il 3.13 di sistema manca `PyThreadState_GetUnchecked`" è al contrario:
   `nm -D` trova il simbolo solo in `libpython3.13.so.1.0` (3.11: 0, 3.12: 0, 3.13: 1). Il `Makefile` della MMU per
   default mescola le intestazioni del `python3` di sistema (3.13, r. 150) con `libpython3.11` (r. 152), e il simbolo
   manca nella 3.11. La soluzione scelta (3.11 per intestazioni e libreria) resta giusta.
7. **BASSO. Cartella della cella di clock.** RISULTATI scrive "`assign clk_out = clk_in`, la cella della cartella
   `fpga` di C910". La cella è `gen_rtl/clk/rtl/gated_clk_cell.v` (`find` trova solo quel file; `filelist.f` r. 22).
8. **BASSO. `rigioca_adder.py` con una cartella relativa non funziona.** `python3 -I rigioca_adder.py ... rig-ok` dà
   `FileNotFoundError: 'rig-ok/obj/Vtb_top'`, perché il programma è lanciato con `cwd=d` e un percorso relativo a `d`
   (r. 51). Con un percorso assoluto funziona. `rifai_banchi.sh` passa percorsi assoluti, quindi i risultati non
   cambiano; serve solo `os.path.abspath(d)` o una riga nell'"Uso".

## Aperti (non provati come errori)

- **"Era privato il 21/12".** L'unica base è il commento di `.gitmodules` ("the repo is still private"). La ricognizione
  di prima non ha provato l'accesso (nel testo vecchio non c'è `ls-remote`, `clone` né `403`), e il commit ad5ce96d è
  dell'11/08/2026. Non posso dimostrare che il 21/12 fosse già pubblico (`gh api` non è permesso in questa sessione).
  Meglio scrivere "il 21/12 l'accesso non era stato provato".
- **Costruzione del regfile "72 s".** Nei log non c'è nessun tempo. Dai `stat` la corsa da zero ci mette circa 92 s
  (`regfile.f` alle 06:23:20, `Vtb_top` alle 06:24:52). Non è smentito, ma manca la fonte.
- **RAM a 0 e circt-verilog.** FNX-IR v2 §4 (r. 128-129) dice che per le memorie senza valore iniziale "il valore
  iniziale non si può dare (circt-verilog lo perde, MISURATO)". RISULTATI dice solo che il convertitore supera la
  memoria, e questo è vero (confermato 6). Non dice se il modello che ne esce parte con la RAM a 0. Va controllato
  quando la conversione arriva alla fine.
- **"4-4,5 GiB".** Le due conversioni normali danno 3983 MiB (3,9 GiB) e 4403 MiB (4,3 GiB); quella con la RAM a 0
  arriva a 5045 MiB (4,9 GiB). È una approssimazione, non un errore.
- "Corse uguali" nella riga dell'adder si può leggere come "i 3 semi danno la stessa corsa", che è falso (dati
  diversi). Se vuol dire "uguali fra le due corse", è vero.

## Comandi principali (in `/home/claude/agw/rev-u5-est1/`)

- `forme.py` su `u5r/mmu_init0.v` → `forme.out` (rc 0).
- `regrotto/` + `rr-*.log`: regfile con `~mem`, 20 semi, UVM_ERROR 0.
- `rig-ok/`, `rig-rotto/`: `rigioca_adder.py` rifatto (rc 0 e 3).
- Controlli in sola lettura su `u5b`, `u5r` e `u5i` (`grep`, `diff`, `stat`, `nm -D`, `git status`, `git ls-remote`).
