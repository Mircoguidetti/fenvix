# Revisore esterno, U5 banchi, giro 7 (22/12/2026)

Revisore esterno indipendente (un'altra istanza di Claude, nessuna skill). Ho ricevuto solo i file e la domanda.
File rivisti: `lab/rtl-fpga/g0-u0/u5/banchi/RISULTATI.md` ("Risultato in breve", tabella, punti 1-3 di "Cosa serve
dopo") e `lab/rtl-fpga/g0-u0/u5/banchi/prove-d6/` al commit 1bfaefb4. Prove mie in `/home/claude/agw/rev-u5-est7/`
(nessuna conversione intera della MMU; nessun file del repository cambiato tranne questo rapporto).

**Esito: PULITO** (0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO provato).

## Cosa ho rifatto (MISURATO)

1. `bash prove-d6/rifai.sh /home/claude/agw/rev-u5-est7/rifai`: 8 casi su 8 con l'esito atteso, `esito: 0`, 6,8 s.
   `filo` e `v95` uscita 2 con D6; `sotto` e `v01` uscita 0; `fpga_ram_varianti1/2` uscita 0 (1 e 2 memorie);
   `fpga_ram_varianti3` uscita 2 con `fpga_ram.mem`; `regfile_due_blocchi` uscita 0 (14 operazioni, 2 registri,
   1 memoria).
2. **Meccanismo dei due errori di conteggio**, con un involucro mio (`w/spia.py`) che stampa gli argomenti di
   `memorie_tolte` senza cambiare `converti.py`:
   - varianti 1/2/3: la sonda dà 1/2/3 voci uguali `('fpga_ram','mem','e,16:23,16:26')`; ogni `hw.module`
     (`fpga_ram`, `fpga_ram_0`, `fpga_ram_1`) ha una riga `%mem = seq.firmem ...` e una `%2 = seq.firmem.read_port
     ...`, che l'espressione `(seq\.firreg|seq\.compreg|seq\.firmem)\b` conta tutte e due (il `\b` sta fra `m` e `.`).
     Quindi memorie = 2 per variante: 1 e 2 voci passano, 3 voci > 2 si fermano. Vero come scritto.
   - Con le due correzioni proposte applicate in memoria (`w/corretto.py`, `MODO=dedup|firmem|entrambi`):
     solo doppioni tolti → varianti 1/2/3 passano (1/2/3 memorie); solo `read_port` non contato → 1 passa, 2 e 3 si
     fermano; tutte e due → 1/2/3 passano. Quindi "con questo `fpga_ram_varianti3.v` passa" (RIPORTATO nel file) l'ho
     rifatto: vero.
   - Secondo errore che nasconde una memoria persa: `maschera2.v` (del revisore gstack del giro 6, copiato in `w/`)
     passa con "1 memorie" anche se `m2` ha un elemento scritto con una costante; `sola2` (solo `m2`) si ferma su
     `sola2.m2`. Con il conteggio di `read_port` corretto `maschera2` si ferma. Vero come scritto (lì RIPORTATO, ora
     rifatto).
   - "Per la MMU non cambia niente, il suo unico array è `fpga_ram.mem`": in `u5r/mmu_unico.v` l'unico array unpacked
     dichiarato è r. 693 (`grep` delle dichiarazioni `reg/wire [..] nome [`). Vero.
   - "3 istanze (48, 42 e 4 bit, come nella MMU)": `mmu_unico.v` r. 790-791 (`WRAP_SIZE_1 = 4`, `WRAP_SIZE_2 = 48`) e
     r. 939 (`WRAP_SIZE = 42`). Vero. 15.288 righe (`wc -l`). Vero.
3. **Regfile riscritto che passa:** nella sonda di `rf2` c'è una `seq.firmem` vera (non passa per l'errore di
   conteggio): passa anche con le due correzioni. Equivalenza con `regfile_riscritto.sv` in Verilator 5.054 (banco mio
   `eq/tb.sv`, 20.000 cicli, reset che cambia a caso, 3 semi, ~2.500 letture per seme): **0 differenze** con
   `+verilator+rand+reset+0` e `+1`; con `+2` 60-96 differenze, che vengono solo dalla memoria non scritta (valori a
   caso diversi nelle due copie: con valori iniziali uguali spariscono). Il file dice "fa lo stesso ... su 20.000 cicli
   a caso": vero, con la condizione (scritta al punto 3) che lo 0 iniziale della memoria vada controllato.
4. Il regfile pubblicato (`regfile_porte.sv`) e `regfile_riscritto.sv` col convertitore di oggi: stessi messaggi della
   tabella (Q2d su `rdata`; memoria `regfile_riscritto.mem`). Adder: 14 operazioni, 3 registri, 0 memorie. Vero.
5. Log delle conversioni intere: `u5b/conv/mmu.log` 153,3 s e 3.983 MiB; `u5r/conv-mmu.log` 132,1 s e 4.403 MiB,
   `fpga_ram.mem`; `u5r/conv-mmu-init0.log` D6 su `refill_num_index`, 177,2 s e 5.045 MiB; `rev-u5-est4/conv-mmu-clk.log`
   D6 su `dutlb_plru_read_hit_x`, 159,1 s e 4.524 MiB; `rev-u5-est5/conv-mmu-i0-r2.log` S8c-bis su
   `x_ct_mmu_ptw/lsu_data_flop`, 152,6 s e 4.912 MiB. Tutti come scritti nel file.
6. Altri punti: `gated_clk_cell` di `mmu_unico.v` è `assign clk_out = clk_in` (vero); `forme_negedge.py` r. 130
   vuole `direction == "INPUT"` (vero); `converti2.py` r. 233 cerca il blocco con `_posizione(op.loc)` (vero);
   `for` dentro `initial` su `fpga_ram_varianti3.v` → Q4; il blocco generate di `prova_mmu_init0.sh` sullo stesso file
   → supera la memoria e si ferma su S3 (coerente con "con la RAM a 0 S3").

## Rilievi

**BASSO 1 — numeri di riga di `converti.py` superati.** `RISULTATI.md` (punto 1) e `prove-d6/rifai.sh` (r. 4 e 6)
citano `memorie_tolte` a r. 1497-1535, l'espressione a r. 1518 e `converti()` a r. 2295-2331. Al commit rivisto
(1bfaefb4) sono a r. 1587-1626, r. 1608 e r. 2385 (`grep -n "def memorie_tolte\|def converti(" converti.py` → 1587 e
2385; `git show 87351feb:...converti.py` → 1497 e 2295). Il commit N5 d5f512aa (22/12 09:49, 9 minuti prima di
1bfaefb4) ha aggiunto ~90 righe prima. Il contenuto citato è giusto, cambiano solo i numeri. Correzione: r. 1587-1626,
r. 1608, r. 2385-2421, oppure citare il commit (87351feb) a cui si riferiscono.

## Aperti (non rilievi)

- **Versione del convertitore.** Le conversioni intere della MMU (tutte prima delle 09:49) sono state fatte con
  `converti.py` di 87351feb; quello di oggi (d5f512aa) cambia la strada degli zeri dei registri (`zeri_arrivati`). Il
  file non scrive con quale commit del convertitore sono i numeri. Ho confrontato i due convertitori (vecchio estratto
  con `git archive` in `vecchio/`) su pezzi della MMU: `ct_mmu_iplru` (D6 `refill_num_index`), `ct_mmu_ptw` (D6
  `ptw_cur_st`), `ct_mmu_jtlb_data_array` (Q1), `ct_mmu_jtlb` su `mmu_unico.v` (`fpga_ram.mem`) e su `mmu_init0.v` (D6
  `ta_vld`): **stesse fermate** con tutti e due. Non ho rifatto la MMU intera (vietato dal compito): che le tre fermate
  della MMU intera restino le stesse con d5f512aa è molto probabile ma non misurato. Consiglio: scrivere il commit del
  convertitore accanto ai numeri.
- I 5 test in Verilator sulle copie riscritte della MMU non ci sono (il file lo dice già, sezione in cima).
- Con le due correzioni il messaggio su `maschera2` nomina anche `m1`, che è tenuta (il nome della `seq.firmem` si
  perde): non è un'affermazione del file, è un dettaglio per chi corregge N5.

## Confermati

Fermate del convertitore (D6 con filo, D6 con Verilog-1995, passaggio con porta di sottomodulo e `output reg`), i due
errori di conteggio e il loro meccanismo, il passaggio di `fpga_ram_varianti3.v` con la correzione proposta, il
mascheramento di una memoria persa (`maschera2`), il regfile riscritto che passa e la sua equivalenza in Verilator, i
messaggi della tabella per regfile e adder, i numeri dei log delle conversioni intere, le larghezze 4/48/42.
