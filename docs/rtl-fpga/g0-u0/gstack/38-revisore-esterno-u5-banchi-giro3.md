# Revisore esterno, giro 3: U5 banchi (`lab/rtl-fpga/g0-u0/u5/banchi/`, `u5/RICOGNIZIONE.md`, commit 9e8df0f1)

Revisore esterno indipendente (un'altra istanza di Claude, solo file e domanda). Domanda: `RISULTATI.md` dice il vero?
Numeri e affermazioni sono sostenuti da script, `risultati/` e log (`/home/claude/agw/u5b`, `/home/claude/agw/u5r`,
`/home/claude/agw/u5r/regfile-reset`)? Gli script fanno quello che dice il testo e si possono rifare?
Prove mie in `/home/claude/agw/rev-u5-est3/`. Nessun file del repository cambiato tranne questo rapporto.

## Esito: NON PULITO

0 CRITICO, 1 ALTO, 1 MEDIO, 1 BASSO.

## Rilievi

### R1 (ALTO): `+verilator+rand+reset+1` non dà "valori a caso": mette tutto a 1; metà delle 77 letture viene da una scrittura finta

Il testo dice (RISULTATI.md, "Risultato in breve"): "con l'opzione di Verilator `+verilator+rand+reset+1` (valori
iniziali a caso, quindi `rst_n` parte a un valore a caso)". La stessa frase è nell'intestazione di
`prova_regfile_reset.sh`. È falso.

Prova 1, il codice di Verilator 5.054 (`/home/claude/strumenti/inst/share/verilator/include/verilated.cpp` r. 667-673):

```
IData VL_RAND_RESET_I(int obits) VL_MT_SAFE {
    const int randReset = Verilated::threadContextp()->randReset();
    if (randReset == 0) return 0;
    IData data = ~0;
    if (randReset != 1) data = VL_RANDOM_I();  // if 2, randomize
```

Con il valore 1 ogni variabile parte a **tutti 1**; solo il valore 2 dà valori a caso.

Prova 2, una sonda: copia del banco (`rev-u5-est3/regfile_sonda`, solo `tb_top.sv` con un `$display` a 1 ns), stessa
costruzione di `rifai_banchi.sh`, `reg_test` sui semi 1-300:

- con `+verilator+rand+reset+1`: `300 SONDA rst_n=1 wr_en=1 rd_en=1` (in tutti i 300 semi `rst_n` è 1, mai 0); letture
  giuste 77, differenze 0 (gli stessi numeri del file `risultati/regfile-reset.txt`, quindi la sonda non cambia nulla);
- senza opzione: `rst_n=0 wr_en=0 rd_en=0`;
- con `+verilator+rand+reset+2` (questo sì a caso): `141 rst_n=0`, `159 rst_n=1`; con il **chip giusto** 44 letture
  giuste, **23 differenze in 20 semi** (errori falsi, come senza opzione).

Quindi il banco funziona solo perché il valore 1 mette `rst_n` sempre a 1, non perché parte "a caso". Chi segue il testo
(valori a caso) e usa l'opzione che fa davvero valori a caso riavrà errori falsi.

Prova 3, cosa contano le 77 letture. Con tutto a 1 all'inizio, l'interface parte con `wr_en=1`, `addr=15`,
`wdata=0xFF`: al primo fronte il chip scrive 0xFF in `mem[15]` e il monitor la registra come scrittura (in tutti i 300
log `giusto-rand-*`: `captured write, tr# 1` a 10000 ps; nei log `giusto-senza-*` la prima scrittura è a 30000 ps).
Conteggio sui log di `/home/claude/agw/u5r/regfile-reset`:

```
grep -h "matched:" giusto-rand-*.log | sed 's/.*addr=//' | sort | uniq -c | sort -rn | head -1
     39 15 matched: 0xff
```

39 delle 77 letture controllate sono la rilettura di questa scrittura finta (non viene dalla sequenza del banco); le
altre 38 sono le stesse 38 letture controllate senza opzione (1 + 37). Il testo ("controlla 77 letture", punto 2 di
"Cosa serve dopo": "Il controllo è piccolo (77 letture) ma vero") non lo dice. I numeri 77/0/77/73 sono giusti, la
spiegazione e il significato no.

Da correggere: dire che il valore 1 mette tutte le variabili a 1 (quindi `rst_n` = 1 in ogni seme, il reset del chip
non è mai provato), che il valore 2 (a caso) dà di nuovo errori falsi (23 in 20 semi, sonda sopra), e che delle 77
letture 39 sono di `mem[15]` = 0xFF scritto dai valori iniziali, 38 dalla sequenza del banco. Nel punto 2 il valore
iniziale che il modello deve avere è "tutto a 1", memoria compresa.

### R2 (MEDIO): la strada "ogni `gated_clk_cell` sostituita con un filo dritto" non supera la regola D6

"Cosa serve dopo", punto 1: "Strada che non tocca file di altri, per provare subito: nella copia di prova, ogni
`gated_clk_cell` sostituita con un filo dritto dal clock della MMU". La cella è già un filo dritto
(`gen_rtl/clk/rtl/gated_clk_cell.v`: `assign clk_out = clk_in;`). Il controllo di N5 guarda se la variabile del fronte
è una porta di ingresso del modulo (`forme_negedge.py` r. 130, `var.get("direction") == "INPUT"`; `converti2.py`
r. 239: tutti i fronti devono esserlo). Un filo `assign lru_clk = forever_cpuclk;` resta un filo.

Prova (`rev-u5-est3/filo/filo.v`): modulo con `wire lru_clk; assign lru_clk = forever_cpuclk;` e due blocchi
`always @(posedge lru_clk or negedge cpurst_b)` e `always @(posedge forever_cpuclk or negedge cpurst_b)`:

```
forme_negedge:  ('filo.v', 1, 78)  [[('NEG', True), ('POS', False)]]    <- clock dal filo
                ('filo.v', 1, 103) [[('NEG', True), ('POS', True)]]     <- clock dalla porta
converti2.py:   ERRORE: registro x/q_filo: reset attivo basso non scritto come `negedge porta` nel sorgente:
                non supportato (D6; ...)
```

Quindi la strada proposta (STIMATA 1-2 h) si fermerebbe sullo stesso errore. Per passare bisogna riscrivere i blocchi
con il clock della porta (`posedge forever_cpuclk`), cioè cambiare 135 dei 137 blocchi `always @(posedge ...)` di
`mmu_unico.v` (solo i 2 di `fpga_ram`, `PortAClk`, hanno già una porta), o cambiare il convertitore. La spiegazione
dell'errore D6 data nel testo invece è giusta (confermata dalla stessa prova).

### R3 (BASSO): "Tutto è stato rifatto da zero ... da `rifai_banchi.sh`"

L'intestazione dice "Tutto è stato rifatto da zero in una cartella nuova da `rifai_banchi.sh`, con gli stessi numeri".
`rifai_banchi.sh` non lancia `prova_regfile_reset.sh` né `prova_mmu_init0.sh` (`grep prova_ rifai_banchi.sh`: niente);
le due prove sono state lanciate una volta a mano sulla cartella `u5r` (più una corsa a mano della RAM a 0 in
`/home/claude/agw/u5i`, con numeri diversi, come il testo dice). Il regfile con l'opzione l'ho rifatto io (sonda di R1:
77/0, uguale), quindi il numero regge; la frase va ristretta a quello che lo script fa.

## Confermati (con la prova)

- `risultati/risultato-rifai.txt` è uguale alle righe di `/home/claude/agw/u5r/risultato.txt` e ai log: regfile 20+20
  semi, UVM_ERROR 0, letture controllate 0, saltate 58 e 0; nei 20 log di `reg_test` 0 righe "mismatch at".
- `rst_n` solo dichiarato (`grep -rn rst_n tb/`: solo `regfile_if.sv:5` e le letture in `regfile.sv`); senza opzione
  vale 0 (sonda) e il chip resta in reset.
- Prova del regfile sui 300 semi, ricontata da me dai log: senza opzione 1 giusta, 37 differenze, 717 saltate (755
  letture), 34 semi con UVM_ERROR, primo al seme 22 `expected=0x82, actual=0x0`; con l'opzione giusto 77/0/0, rotto
  0/77/73; rotto senza opzione uguale al giusto.
- Adder: 3 semi con dati diversi (terza somma 0x14+0x30, 0xa3+0x89, 0x74+0xda), 18 PASS l'uno; convertitore 14
  operazioni, 3 registri, 0 memorie, 1,0 s, 58 MiB; rigioco 44 tick, 0 differenze; rotto 18 UVM_ERROR, differenza al
  tick 6 (0x0 contro 0x1). `rigioca_adder.py` (versione del commit, con i percorsi resi assoluti) rifatto da me con
  percorsi relativi: `44 tick attivi, 0 differenze`.
- MMU: `Walltime 144.180 s` (u5b) e `124.278 s` (u5r) nei `mmu-build.log`; 0/685/720/1407/5913 controlli giusti in
  entrambe le corse; rotta 622 su 685; tempi dei test 0,029-24,08 s (u5b); convertitore 153,3 s e 3983 MiB
  (`u5b/conv/mmu.log`), 132,1 s e 4403 MiB (u5r); RAM a 0: 154,5 s e 4363 MiB (`u5i/convb.log`), 177,2 s e 5045 MiB
  (u5r); prova con `for` dentro `initial` fermata con Q4 (`u5i/conv.log`).
- Riferimenti di riga: `mmu_unico.v` r. 672 (`module fpga_ram`), 843-871 e 973-980 (istanze); `ct_mmu_iplru.v` r. 396;
  `Makefile` della MMU r. 362-372 (COV=1 dentro `ifeq ($(SIM),vcs)`); `adder-build.log` r. 1 con `uvmvlt/src`;
  `rifai_banchi.sh` r. 45 e r. 98; 28 file e 15.288 righe; `ct_spsram_256x196` usa `ct_f_spsram_256x196`.
- Corsa da zero 06:23-06:40 (17 min, tempi dei file); `libpython3.11` senza `PyThreadState_GetUnchecked` (`nm -D`: 0),
  presente nelle intestazioni del 3.13; macchina 4 core Xeon 2,80 GHz, 15 GiB.
- Copertura del regfile con Verilator (`Makefile` r. 36 `VERILATOR_COV`, bersaglio `coverage`; covergroup in
  `tb/reg_coverage.svh` r. 6); adder senza covergroup né opzioni di copertura (`grep`).
- Il clock della MMU: 135 dei 137 blocchi `always @(posedge ...)` hanno un clock uscito da `gated_clk_cell` ("quasi
  tutti" è vero).

## Aperti

- Il tempo di lavoro (5:45-7:30 UTC, 1 h 15 min) non si può controllare dai file; i primi file di `u5b` sono delle 5:54,
  coerente.
- I 72 s di costruzione del regfile della prima corsa non sono in un log (già aperto nel testo); la mia costruzione
  della sonda ha preso 92 s, come la corsa da zero.
