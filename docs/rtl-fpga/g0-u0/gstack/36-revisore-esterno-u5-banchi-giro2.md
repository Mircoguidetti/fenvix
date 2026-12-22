# Revisore esterno, giro 2: U5 banchi (commit 3c2a8e0b)

File rivisti: `lab/rtl-fpga/g0-u0/u5/banchi/` (tutta la cartella) e `lab/rtl-fpga/g0-u0/u5/RICOGNIZIONE.md`, con le
parti cambiate da 52ff1a56. Prove fatte da me in `/home/claude/agw/rev-u5-est2/` (nessun file del repository cambiato
tranne questo rapporto; nessun commit; `rifai_banchi.sh` non rilanciato intero; nessuna conversione intera della MMU).

## Esito: PULITO (0 CRITICO, 0 ALTO; 1 MEDIO, 4 BASSO)

## Rilievi provati

1. **MEDIO. La correzione del MEDIO del giro 1 sull'UVM dell'adder è fatta a metà.** `RISULTATI.md` r. 63 dice ancora
   "`adder`: `make compile UVM_HOME=... VERILATOR=verilator`, così com'è, con UVM 1.2 di `gchinna/uvm-1.2` a3cb9113 e
   `uvm-verilator` 5d72b661". È la stessa frase che i due revisori del giro 1 avevano indicato
   (`33-review-u5-banchi-giro1.md` r. 75-76, "r. 57-58"; `34-...` r. 61-62). Prova: `head -c 300
   /home/claude/agw/u5b/adder-build.log` e `.../u5r/adder-build.log` danno
   `verilator ... +incdir+/home/claude/agw/u5?/uvmvlt/src ... uvmvlt/src/uvm_pkg.sv rtl/adder.sv ...`: nessuna traccia
   di `uvm12`; in `rifai_banchi.sh` l'adder usa `U=$W/uvmvlt/src` (r. 47 e `make compile UVM_HOME=$U`), e `uvm12` entra
   solo in `V=(... UVM_ROOT=$W/uvm12 ...)` della MMU (r. 98). La r. 63 contraddice la r. 22-23 dello stesso file, e la
   tabella "Revisioni" (r. 145) dice il MEDIO corretto. Correzione: togliere "UVM 1.2 di `gchinna/uvm-1.2` a3cb9113 e"
   dalla r. 63 (resta `uvm-verilator` 5d72b661).

2. **BASSO. "35 semi" è 34.** `RISULTATI.md` r. 41 ("37 `mismatch ... actual=0x0` (UVM_ERROR) in 35 semi") e r. 145
   ("errori falsi su 35 semi su 300"). Prova: stesso eseguibile `/home/claude/agw/u5r/regfile/.obj_dir/Vtb_top`,
   `+UVM_TESTNAME=reg_test +verilator+quiet +verilator+seed+$s +UVM_VERBOSITY=UVM_HIGH`, semi 1-300, z3 nel PATH:
   `captured read` 755, `skipping check` 717, `matched:` 1, `mismatch at` 37, file con `mismatch at` **34**, file con
   UVM_ERROR diverso da 0 **34** (semi 22, 28, 32, 34, 35, 39, 42, 47, 53, 96, 112, 115, 120, 134, 136, 139, 143, 149,
   155×2, 158, 169, 171, 179, 185, 186, 206, 215, 226×2, 236, 237, 261, 273, 281×2, 285: 31 + 3×2 = 37). Anche i log
   del revisore gstack del giro 1 danno 34: `grep -l "mismatch at" /home/claude/agw/rev-u5-gstack1/seme-*.log | wc -l`
   = 34 (su 35 file salvati, 37 righe). Il resto dei numeri (755, 717, 1, 37, seme 22 `expected=0x82, actual=0x0`;
   con `+verilator+rand+reset+1` il seme 22 dà `matched: 0x82` e `UVM_ERROR : 0`) è confermato. La conclusione non
   cambia.

3. **BASSO. "Meno della metà della stima bassa" è falso con i numeri scritti.** `RISULTATI.md` r. 134-136: lavoro
   "circa 1 h 15 min" contro la stima bassa di 2 h; la metà di 2 h è 1 h, e 1 h 15 min > 1 h (con la macchina, 2 h 15
   min). Correzione: "meno della stima bassa" o "circa 60% della stima bassa".

4. **BASSO. Ordine dei punti di "Cosa serve dopo": 1, 2, 4, 3** (r. 95, 122, 126, 129). In Markdown un elenco
   numerato si rinumera da solo (CommonMark usa solo il primo numero), quindi chi legge la pagina vede "3." sul punto
   scritto "4." e "4." sul punto scritto "3.": un rimando "punto 3" o "punto 4" diventa ambiguo. Correzione: mettere il
   punto "Quando la conversione della MMU..." dopo il 3, o rinumerare.

5. **BASSO. "Cambiano solo tempo e memoria della conversione della MMU"** (r. 89) nella corsa da zero: cambiano anche
   gli altri tempi. Prova: costruzione della MMU `Walltime 144.180 s` (u5b/mmu-build.log) contro `124.278 s`
   (u5r/mmu-build.log); MMU rotta 157,0 s contro 118,7 s; `mmu_ifu_test` walltime 13,043 s contro 11,598 s;
   `mmu_tlb_inv_test` 24,083 s contro 21,662 s; costruzione del regfile 72 s contro 92 s (detto in tabella). I
   risultati dei test sono uguali (confermato). Correzione: "cambiano solo i tempi, e la memoria della conversione".

## Confermati (con la prova)

- `risultati/risultato-rifai.txt` è uguale byte per byte a `/home/claude/agw/u5r/risultato.txt` (`diff`: nessuna
  differenza); `risultati/mmu-init0.txt` ha gli stessi numeri di `u5r/conv-mmu-init0.log` (177,2 s, 5045 MiB, D6).
- Regfile, reset mai pilotato: `grep -rn rst_n tb` dà solo `tb/regfile_if.sv:5: logic rst_n;` e le due letture in
  `tb/regfile.sv` r. 6-7; `grep -rni "rst\|reset" tb` fuori da `regfile*` non trova scritture. `tb_top.sv` non tocca
  il reset. `git ls-remote` del repository: `main` = f6afd725 (il banco pubblicato oggi è quello). Prima corsa 2 + 2
  semi uguali alla corsa da zero (diff dei log: solo le righe `real/user/sys`).
- Copertura: regfile `VERILATOR_COV := --coverage --coverage-user` (Makefile r. 36-38), bersagli `coverage` (r. 68) e
  `functional_coverage` (r. 76), covergroup in `tb/reg_coverage.svh` r. 6; MMU `COV=1` dentro `ifeq ($(SIM),vcs)`
  (Makefile r. 362-372); adder: `grep -i "covergroup\|coverage\|coverpoint"` sui file del repository: niente.
- Adder: 3 semi con dati diversi (terza transazione: a=0x14/0x30, 0xa3/0x89, 0x74/0xda), 18 PASS ognuno.
  `rigioca_adder.py` rilanciato da me con **percorsi relativi** (`adder_clone uvmvlt/src rig1`): `banco UVM: uscita 0,
  UVM_ERROR : 0 UVM_FATAL : 0, PASS 18, FAIL 0` e `44 tick attivi, 0 differenze` (la correzione del giro 1 funziona).
  `adder_rotto.sv` del repository è uguale a quello generato in `u5r/rig-adder-rotto/`. Tempi del registro: il banco
  ha `` `timescale 1ns/1ps `` e `always #5 clk = ~clk`, il registro del guscio ha `C 5000 clk 1` (tick base 5000 ps).
- MMU: tempi dei test della prima corsa 0,029 s (`mmu_base_test`) - 24,083 s (`mmu_tlb_inv_test`), costruzione
  144,18 s; SB summary 0, 685, 720, 1407, 5913 controlli giusti; chip rotto 685 controllati, 63 giusti, 622 errori.
- Conversione della MMU: 153,3 s / 3983 MiB (u5b/conv/mmu.log) e 132,1 s / 4403 MiB (u5r); RAM a 0: 154,5 s / 4363
  MiB (u5i/convb.log) e 177,2 s / 5045 MiB (u5r): forchette 3,9-4,3 GiB e 4,3-4,9 GiB giuste. Il `for` dentro
  `initial` si ferma su Q4 (u5i/conv.log, riga 694 di `u5i/mmu_init0.v`). `u5i/mmu_init0b.v` e
  `u5r/mmu_init0.v` differiscono solo nel commento della riga aggiunta; `u5r/mmu_init0.v` è `mmu_unico.v` più una riga
  (`diff`), e `u5b/conv/mmu_unico.v` = `u5r/mmu_unico.v`. `memoria.py` usa `RUSAGE_CHILDREN.ru_maxrss`, che è il
  massimo del figlio più grande (per processo): la frase "non viene dalle altre prove" regge.
- Motivo del D6 dopo la RAM a 0: ho fatto girare `forme_negedge.forme_negedge()` di N5 su `u5r/mmu_init0.v` (3 s).
  Per `refill_num_index` (riga 1809) le voci sono `[('NEG', True), ('POS', False)]`: il reset è una porta di ingresso,
  il clock no, e `_sorgente_negedge` di `converti2.py` (r. 239-240) vuole tutte le voci con `ing` vero. Su 207 blocchi
  con `negedge`, solo 2 hanno tutte le voci da porte di ingresso; 206 hanno il clock non da porta. `gated_clk_cell` in
  `mmu_unico.v` r. 540-573 è `assign clk_out = clk_in`, dal file `gen_rtl/clk/rtl/gated_clk_cell.v` (`mmu_rtl.txt` r. 3).
  `ct_mmu_iplru.v` r. 396 = `always @(posedge lru_clk or negedge cpurst_b)`, `lru_clk` esce da `.clk_out` (r. 324).
- RAM della jTLB: `ct_spsram_256x196` istanzia `ct_f_spsram_256x196`, i due array della jTLB istanziano
  `ct_spsram_256x196` e `ct_spsram_256x84`; `fpga_ram` a r. 672, istanze a r. 843-871 e 973-980 di `mmu_unico.v`.
- Corsa da zero 17 min: nascita di `u5r/risultato.txt` 06:23:12, ultima scrittura 06:40:13. Costruzione del regfile
  92 s: `regfile-build.log` è vuoto (0 byte, mtime 06:23:20 = apertura), primo log di test 06:24:52.
- Python: `python3` del PATH è 3.13.18 e il `Makefile` della MMU prende `PY_INC` da `python3` (r. 150) con
  `PY_SHLIB` 3.11 (r. 152): la spiegazione nuova è giusta. Verilator 5.054 (`verilator --version`).
- RICOGNIZIONE: `.gitmodules` ha il commento "the repo is still private"; `git ls-remote` di `tt-whisper-mmu` dà
  `main` = ad5ce96d, uguale al sottomodulo; `Makefile` r. 354-357 e 642-655 dicono quello che il testo dice.
- `prova_mmu_init0.sh` fa quello che dice (controllo che la dichiarazione sia una sola, riga aggiunta dopo, convertitore
  con `memoria.py`). `rifai_banchi.sh`: letto per intero; le catene con `grep -c ... || true` e `|| true` sotto
  `pipefail` sono giuste; il controllo dei sottomoduli con `git ls-tree` c'è.

## Aperti (non provati, non contano come rilievi)

- I 72 s della prima costruzione del regfile non sono in un log (già scritto come aperto in `RISULTATI.md`).
- Il chip rotto del regfile (`rdata <= ~mem`, revisore esterno del giro 1) non l'ho ricostruito; segue dal reset sempre
  a 0, che ho provato sopra.
- Il motivo dei 5045 contro 4363 MiB fra due conversioni della copia con la RAM a 0 (stesso testo a parte un
  commento): non cercato.
