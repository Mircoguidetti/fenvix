# Revisore esterno, giro 5: U5 banchi (`lab/rtl-fpga/g0-u0/u5/banchi/RISULTATI.md` e `prove-d6/`, commit 0e2a96f1)

Revisore esterno indipendente (un'altra istanza di Claude, solo file e domanda). Domanda: `RISULTATI.md` dice il vero,
in particolare "Cosa serve dopo" (cosa serve per convertire la MMU e il regfile, e le strade proposte)? Ogni numero è
sostenuto da script, `risultati/`, log (`/home/claude/agw/u5b`, `/home/claude/agw/u5r`) e dai moduli di `prove-d6/`?
Prove mie in `/home/claude/agw/rev-u5-est5/`. Nessun file del repository cambiato tranne questo rapporto. Una sola
conversione intera della MMU (152,6 s, 4.912 MiB).

## Esito: NON PULITO

0 CRITICO, 1 ALTO, 0 MEDIO, 1 BASSO.

## Rilievi

### R1 (ALTO): la MMU non si ferma perché "circt-verilog sostituisce la memoria con costanti": circt-verilog la tiene come memoria, e il convertitore si ferma per un errore di conteggio

Il testo dice ("Cosa serve dopo" punto 1): "il convertitore di N5 deve accettare le memorie senza valore iniziale
(`fpga_ram.mem`), che oggi ferma per classe perché circt-verilog 1.165 le sostituisce con costanti (FNX-IR v2 §4)";
nel "Risultato in breve": "fermati da due regole volute del convertitore"; nella tabella: "(regola di FNX-IR v2 §4)";
al punto 2 per il regfile: "è la stessa correzione della MMU". Non è così per la MMU.

1. **La regola di FNX-IR v2 §4 non ferma per classe.** `docs/rtl-fpga/contratti/FNX-IR-v2.md` r. 128-133: le memorie
   senza valore iniziale scritte in un blocco con fronte si accettano se circt-verilog le tiene, in ogni hw.module che
   viene dal loro modulo, "come `seq.firmem` (contate: il nome si perde)"; si fermano solo altrimenti. Il test del
   convertitore "memoria vera scritta con dati, accettata" (`n5-clock/fnxir2/test_converti2.py`) lo conferma.
2. **circt-verilog tiene `fpga_ram.mem` come memoria.** Con i moduli veri della MMU (righe 672-1150 di
   `u5r/mmu_unico.v`, non cambiate: `fpga_ram`, `ct_f_spsram_256x196`, `ct_f_spsram_256x84`, `ct_spsram_*`, più un
   modulo in cima mio, `rev-u5-est5/sram_vere.v`), circt-verilog dà tre hw.module, uno per insieme di parametri, e in
   tutti e tre c'è la memoria:
   ```
   HW fpga_ram   ['%mem = seq.firmem 0, 1, undefined, undefined : <256 x 4, mask 1>', ...]
   HW fpga_ram_0 ['%mem = seq.firmem 0, 1, undefined, undefined : <256 x 48, mask 1>', ...]
   HW fpga_ram_1 ['%mem = seq.firmem 0, 1, undefined, undefined : <256 x 42, mask 1>', ...]
   TOLTE ['fpga_ram.mem (e,23:23,23:26)']
   ```
   (`rev-u5-est5/dbg.py`, che stampa quello che riceve `memorie_tolte` di `fase1/fnxir/converti.py`). Il convertitore
   dà lo stesso messaggio della MMU intera ("memoria senza valore iniziale che circt-verilog non tiene come memoria:
   fpga_ram.mem").
3. **La causa è il conteggio di `memorie_tolte`** (`fase1/fnxir/converti.py` r. 1497-1535): la sonda dà una voce per
   ogni insieme di parametri, tutte uguali (`'modulo': 'fpga_ram', 'nome': 'mem', 'loc': 'e,23:23,23:26'`, 3 voci),
   e ogni variante si confronta con tutte e 3 (`if len(mancano) > memorie`, r. 1533); `memorie` conta 2 per variante,
   perché l'espressione di r. 1518 prende anche `%2 = seq.firmem.read_port` (provato: `re.match` su quella riga dà
   `seq.firmem`). 3 > 2: si ferma. Lo prova la dipendenza dal numero di varianti, con `fpga_ram` da sola
   (`rev-u5-est5/fp_*.v`, `a*.v`): una variante (4, 42, 48, 1 o 2 bit) passa; due varianti (48+42, 4+48, 4+42)
   passano (2 voci, 2 > 2 falso); tre varianti (48+42+40, `a3.v`) si fermano, e circt-verilog dà `seq.firmem` in
   tutte e tre (`circt-verilog --ir-hw --top=cx a3.v`). Nella MMU le varianti sono tre: (4,8) e (48,8) in
   `ct_f_spsram_256x196` (r. 843-871), (42,8) in `ct_f_spsram_256x84` (r. 973-980).
4. **Togliendo le voci doppie** (solo in memoria, `rev-u5-est5/dedup.py`, nessun file cambiato): `a3.v` passa
   (`cx: 14 operazioni, 3 registri, 3 memorie`), e `sram_vere.v` supera la memoria e si ferma su altro
   (`rete "s1/x_ct_f_spsram_256x196/Q": uso llhd.net.extract non previsto (Q1)`).

Conseguenza per "Cosa serve dopo": per la MMU la prima correzione del convertitore non è "accettare le memorie senza
valore iniziale" (che toccherebbe la regola X contro 0 del contratto), ma un errore del controllo, dentro la regola
del contratto (voci doppie della sonda e `read_port` contato come memoria). Anche il punto 3 ("controllare che il
modello parta con la RAM a 0") vale solo per la copia con `initial` a 0, non per la correzione vera. Per il regfile
invece la fermata è vera: circt-verilog non fa una memoria (`circt-verilog --ir-hw` su `regfile_riscritto.sv`:
`%mem = llhd.sig : <!hw.array<16xi8>>` con un `hw.aggregate_constant` di zeri nel processo, nessun `seq.firmem`), quindi
"è la stessa correzione della MMU" (punto 2) e "Il regfile ha lo stesso problema" (punto 1) non sono veri: sono due
problemi diversi.

Da correggere: diagnosi della fermata della MMU nel punto 1, nel "Risultato in breve" e nella tabella; punto 2 (la
correzione del regfile non è la stessa); punto 3 legato alla sola copia con lo 0.

### R2 (BASSO): i blocchi `always` della MMU sono 162, non 136

Il testo: "Nella MMU i blocchi `always` sono 136 (non 137: `grep` contava 6 righe di commento); 131 hanno il clock da
`gated_clk_cell`, 5 da una porta". `rev-u5-est5/conta.py` su `u5r/mmu_unico.v` (commenti tolti): `con fronte 136
combinatori 26 {'porta': 5, 'cella_clkin_porta': 131}`. I numeri 136/131/5 sono giusti per i blocchi **con fronte**;
in tutto i blocchi `always` sono 162. Basta scrivere "blocchi `always` con fronte".

## Confermati (con la prova)

- `prove-d6/` rifatti con `converti2.py`: `filo.v` ERRORE D6; `sotto.v` (top `cima`) passa, `cima: 7 operazioni, 2
  registri`; `v01.v` passa, `v01: 7 operazioni`; `v95.v` ERRORE D6. Come dice il testo.
- `forme_negedge.py` r. 130: `var.get("direction") == "INPUT"`; `converti2.py` r. 233-234: `blocchi =
  self.forme_negedge.get(_posizione(op.loc))`, `if not blocchi:`; `ct_mmu_iplru.v` r. 396 `always @(posedge lru_clk or
  negedge cpurst_b)`; `gated_clk_cell.v`: `assign clk_out = clk_in;`. Le 131 celle dei blocchi hanno tutte il `clk_in`
  su una porta del modulo (`conta.py`: `cella_clkin_porta 131`).
- `mmu_unico.v`: 15.288 righe; `fpga_ram` a r. 672, istanze a r. 843-871 e 973-980.
- `initial` con un `for` sulla memoria: il convertitore si ferma (`ffor.v`: `ciclo (for/while) in un processo ...
  (Q4)`).
- Piano: `PIANO-v4.md` r. 546-550 (UART, memoria del convertitore) e sezione 9 voce 10 (r. 696-699).
- `risultati/*.txt` uguali ai log di `u5r` (MEMORIA 132,1 s / 4.403 MiB, 177,2 s / 5.045 MiB, 0,6 s / 42 MiB,
  0,9 s / 59 MiB, 1,0 s / 58 MiB; Walltime 144,180 s e 124,278 s); conteggi del regfile, dell'adder e della MMU come
  nella tabella.

## Aperti (dati nuovi, non errori del testo)

- **La strada di prova del punto 1, fatta da me fino in fondo una volta:** `u5r/mmu_init0.v` + clock dal `clk_in`
  della cella (131 blocchi) + `output`/`reg` uniti in `output reg` (4 uscite: `PortADataOut`,
  `dutlb_plru_read_hit_x`, `mmu_cp0_data`, `sysmap_mmu_flg_y`; `rev-u5-est5/riscrivi2.py`, `verilator --lint-only`
  senza errori). Conversione intera: supera i due D6 e si ferma su una regola nuova:
  `ERRORE: registro x_ct_mmu_ptw/lsu_data_flop: valore di reset asincrono non costante: non supportato (S8c-bis)`,
  `MEMORIA: uscita 2, 152.6 s, massimo RSS 4912 MiB` (`rev-u5-est5/conv-mmu-i0-r2.log`). Il registro è scritto a
  pezzi da due blocchi con reset asincrono (`lsu_data_flop[58:0]` e `[63:59]`, `mmu_i0_r2.v` r. 11346-11364). Il
  testo dice già "si può fermare ancora su altro: non provato", quindi non è un rilievo: è una quarta cosa da
  aggiungere.
- Con i soli moduli delle SRAM della MMU (`sram_vere.v`), dopo la memoria si trovano altre fermate: con lo 0
  (`sram_init0.v`) `forma di array non riconosciuta: llhd.prb alla riga 278 (S3)`; senza voci doppie (`dedup.py`)
  `uso llhd.net.extract non previsto (Q1)` sull'uscita `Q` scritta a pezzi. Non so se nella MMU intera arrivano dopo
  S8c-bis (una sola conversione intera concessa).
- La riscrittura dei clock e delle uscite non è controllata con i 5 test in Verilator (lo dice anche il testo).
