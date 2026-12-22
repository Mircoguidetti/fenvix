# Revisore esterno, U5 banchi, giro 6 (22/12/2026)

Revisore esterno indipendente (un'altra istanza di Claude, senza skill). Ho ricevuto solo i file e la domanda.
File letti: `lab/rtl-fpga/g0-u0/u5/banchi/RISULTATI.md`, `lab/rtl-fpga/g0-u0/u5/RICOGNIZIONE.md` (sezione del 22/12),
`lab/rtl-fpga/g0-u0/u5/banchi/prove-d6/` (commit 61b94a63), `risultati/*.txt`, `lab/rtl-fpga/fase1/fnxir/converti.py`
(`memorie_tolte`, `_varianti`), `lab/rtl-fpga/n5-clock/fnxir2/converti2.py`, `forme_negedge.py`, i log in
`/home/claude/agw/u5b`, `u5r`, `rev-u5-est4`, `rev-u5-est5`. Prove mie in `/home/claude/agw/rev-u5-est6/` (script in
`sc/`). Niente conversione intera della MMU. Nessun file del repository cambiato tranne questo.

Domanda: il file dice il vero sul perché il convertitore ferma il regfile e la MMU e su cosa serve per farli passare?

## Esito: PULITO

0 CRITICO, 0 ALTO, 2 MEDIO, 1 BASSO (tutti provati qui sotto).

## Confermati (rifatti da me)

- `bash prove-d6/rifai.sh /home/claude/agw/rev-u5-est6/rifai`: 7 casi, `esito: 0`, righe uguali a
  `risultati/prove-d6.txt` (filo 2, sotto 0, v95 2, v01 0, varianti1 0 con 1 memoria, varianti2 0 con 2 memorie,
  varianti3 2 con il messaggio su `fpga_ram.mem`).
- `fpga_ram_varianti1.v` righe del modulo = `mmu_unico.v` r. 672-723: `diff` vuoto.
- La MMU usa `fpga_ram` con 3 larghezze: `ct_f_spsram_256x196` (r. 843-871: 1 istanza `WRAP_SIZE_1 = 4` e 4 istanze
  `WRAP_SIZE_2 = 48`) e `ct_f_spsram_256x84` (r. 973-980: 2 istanze `WRAP_SIZE = 42`). Sono 7 istanze, 3 varianti.
- **Meccanismo della fermata della MMU (`memorie_tolte`, `converti.py` r. 1497-1535):** con un mio involucro
  (`sc/traccia.py`, che stampa `sonda["array"]` e i moduli hw) la sonda dà **una voce per variante, non per istanza**:
  3 istanze tutte da 48 bit → 1 voce, passa (`s48x3.v`, "3 memorie"); 4 istanze con 3 larghezze (48, 42, 4, 4) →
  3 voci, si ferma (`s48_42_4_4.v`). Le voci sono uguali (stesso `modulo`, `nome`, `loc`), quindi ogni variante conta
  tutte e 3. Confermato quello che dice il file.
- La correzione funziona: togliendo i doppioni della sonda per (modulo, nome, loc) (`sc/dedup.py`, solo un involucro
  mio, `converti.py` non toccato) `fpga_ram_varianti3.v` passa: "12 operazioni, 3 registri, 3 memorie".
- Regfile riscritto: `circt-verilog regfile_riscritto.sv` dà `hw.aggregate_constant [0 : i8, ...]` e
  `%mem = llhd.sig : <!hw.array<16xi8>>`, nessuna `seq.firmem`: la regola è giusta, come scritto. Un modulo uguale
  (`solo2.v`) si ferma su Q5 con 0 `seq.firmem`.
- v95: la posizione che usa `converti2.py` r. 233 è `('v95.v', 4, 7)` (la riga `reg q;`), la chiave di
  `forme_negedge` è `('v95.v', 3, 10)` (la riga `output q;`); in v01 le due sono `('v01.v', 1, 56)`. Confermato il
  motivo scritto (posizioni diverse).
- `forme_negedge.py` r. 130: `var.get("direction") == "INPUT"`. Confermato.
- Blocchi `always` in `mmu_unico.v` senza commenti: 162, di cui 136 con un fronte (mio conteggio in Python). 15.288
  righe (`wc -l`). Confermato.
- `x_ct_mmu_ptw/lsu_data_flop`: scritto a pezzi (`[58:0]` r. 11348-11354, `[63:59]` r. 11360-11362). Confermato.
- Log: `u5b/conv/mmu.log` 153,3 s e 3.983 MiB; `u5r/conv-mmu.log` 132,1 s e 4.403 MiB; `u5r/conv-mmu-init0.log`
  177,2 s e 5.045 MiB su D6 di `refill_num_index`; `rev-u5-est4/conv-mmu-clk.log` 159,1 s e 4.524 MiB su D6 di
  `dutlb_plru_read_hit_x`; `rev-u5-est5/conv-mmu-i0-r2.log` 152,6 s e 4.912 MiB su S8c-bis di `lsu_data_flop`. Tutti
  uguali ai numeri del file. Forchette: 3.983-4.403 MiB = 3,9-4,3 GiB; 4.363-5.045 MiB = 4,3-4,9 GiB. Giuste.
- `risultati/regfile-reset.txt`: 77/0, 77 differenze in 73 semi, 38 in 35 semi senza `addr=15`. Uguale al file e a
  `RICOGNIZIONE.md` (sezione del 22/12).

## Rilievi

### MEDIO 1: il "con 2 passa" viene da un secondo errore di conteggio, che il file non dice

Il file spiega: "la sonda dà una voce dell'array per ogni variante e il controllo di ogni variante le conta tutte".
Con questa sola regola anche 2 varianti dovrebbero fermarsi (2 voci mancanti, 1 memoria). Passano perché in
`memorie_tolte` la riga `re.match(r"\s*%([\w$.-]+) = (seq\.firreg|seq\.compreg|seq\.firmem)\b(.*)$", riga)` conta
anche `seq.firmem.read_port` (il `\b` vale davanti al punto). Ogni memoria conta 2. Prova (`sc/traccia2.py` su
`fpga_ram_varianti2.v`):

    HW fpga_ram mem seq.firmem  0, 1, undefined, undefined : <256 x 48, mask 1>
    HW fpga_ram 2 seq.firmem .read_port %mem[%PortAAddr], clock %PortAClk : <256 x 48, mask 1>

Quindi `memorie = 2` e `len(mancano) = 2`: non si ferma. Con 3 varianti 3 > 2 e si ferma. La soglia "3" viene da
questo doppio conteggio.

Il doppio conteggio nasconde anche una memoria persa davvero. `due.v` (in `rev-u5-est6`) ha due array nello stesso
modulo: `m1` diventa `seq.firmem`, `m2` (scritto nel blocco con reset asincrono, come nel regfile) no. Da solo, `m2`
si ferma su Q5 (`solo2.v`: `TOLTE ['solo2.m2 ...']`). Con `m1` accanto, `memorie_tolte` dà `TOLTE []` e la conversione
si ferma più avanti con un altro messaggio (`operazione sconosciuta llhd.prb ... (J2)`). Il risultato non è un modello
sbagliato, ma il controllo Q5 non vede la memoria persa.

Il file è la nota per il padrone di N5 (`rifai.sh`: "Per chi lavora su N5"). Va scritto che gli errori di conteggio
sono due: le voci della sonda ripetute per ogni variante, e `seq.firmem.read_port` contato come memoria. Con la sola
prima correzione la MMU passa questo controllo, ma il secondo errore resta.

### MEDIO 2: per il regfile non servono per forza le due correzioni del convertitore

Punto 2 di "Cosa serve dopo": "Per arrivarci, nel convertitore di N5 servono **due** correzioni". Per la MMU il file
propone una copia riscritta da noi. Per il regfile la stessa strada funziona già oggi, e il file non la scrive:
`regfile_riscritto.sv` con la scrittura di `mem` in un blocco suo, `always_ff @(posedge clk) if (rst_n && wr_en)
mem[addr] <= wdata;`, e `rdata` nel blocco con reset (`rev-u5-est6/rf2.sv`):

    converti2.py verilog rf2.sv --top rf2 --clock clk=2  →  rf2: 14 operazioni, 2 registri, 1 memorie, 5 ingressi, 1 uscite

`rf2` fa lo stesso di `regfile_riscritto`. Banco Verilator mio (`rev-u5-est6/eq/tb.sv`): 20.000 cicli a caso con
reset a caso, `fine: differenze 0`, sia con `+verilator+rand+reset+0` sia con `+1`. Quindi per il regfile c'è una
strada che non tocca file di N5: due riscritture (variabili nel modulo, memoria in un blocco senza reset), dichiarate
come chip cambiato come per la MMU. Le correzioni del convertitore servono solo se si vuole il chip così com'è.
"Servono due correzioni" va limitato al chip non cambiato. Non è ALTO: il "Risultato in breve" dice già "oppure una
copia del chip riscritta da noi". Non l'ho provata con il banco UVM del regfile.

### BASSO 1: la correzione scritta non si può fare così

"La correzione (contare per ogni variante solo le voci della sonda di quella variante)": le voci della sonda non
dicono a quale variante appartengono. Le 3 voci di `fpga_ram_varianti3.v` sono identiche:
`{'modulo': 'fpga_ram', 'nome': 'mem', 'testo': 'mem', 'loc': 'e,16:23,16:26', ..., 'elementi': 256}`.
Quello che si può fare è togliere i doppioni (per modulo, nome e posizione) prima del controllo. Con questo
`fpga_ram_varianti3.v` passa (`sc/dedup.py`, sopra). Oppure la sonda dovrebbe dare la variante. Va scritto così.

## Aperti (non provati da me)

- Le copie della MMU riscritte (clock della cella, uscite unite, RAM a 0) non sono mai passate dai 5 test in
  Verilator: il file lo dice già.
- Il quarto ostacolo (S8c-bis su `lsu_data_flop`): la stima di 1 h non è verificata.
- Dopo S8c-bis la conversione della MMU può fermarsi ancora (il file lo dice).
- Non ho rifatto `verilated.cpp` r. 608-616 né i 300 semi del regfile (giri precedenti).
