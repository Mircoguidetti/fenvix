# Revisore esterno, giro 4: U5 banchi (`lab/rtl-fpga/g0-u0/u5/banchi/`, `u5/RICOGNIZIONE.md`, commit 70d2f967)

Revisore esterno indipendente (un'altra istanza di Claude, solo file e domanda). Domanda: `RISULTATI.md` dice il vero?
Numeri e affermazioni sono sostenuti da script, `risultati/`, log (`/home/claude/agw/u5b`, `/home/claude/agw/u5r`,
`/home/claude/agw/u5r/regfile-reset`) e fonti (codice di Verilator)? Gli script si possono rifare? Le strade di "Cosa
serve dopo" sono possibili come sono scritte? Prove mie in `/home/claude/agw/rev-u5-est4/`. Nessun file del repository
cambiato tranne questo rapporto. Una sola conversione intera della MMU (159 s, 4.524 MiB).

## Esito: PULITO

0 CRITICO, 0 ALTO, 1 MEDIO, 1 BASSO.

## Rilievi

### R1 (MEDIO): la strada "blocchi riscritti con il clock d'ingresso della cella" non basta; nel convertitore non servono solo "due cose"

Il testo ("Cosa serve dopo", punto 1) dice: "Quindi per la MMU servono due cose nel convertitore di N5 [...]: la memoria
senza valore iniziale e il clock che passa da una cella che lo copia", e propone di riscrivere nella copia di prova i
blocchi con il clock d'ingresso della cella. L'ho fatto davvero.

Prova 1 (MMU intera). `rev-u5-est4/riscrivi.py` prende `/home/claude/agw/u5r/mmu_init0.v` (la copia con la RAM a 0
scritta da `prova_mmu_init0.sh`) e, in ogni modulo, cambia il clock dei blocchi `always @(posedge X ...)` dove `X` è il
`clk_out` di una `gated_clk_cell` con il `clk_in` della cella (ho controllato prima, `celle.py`: le 20 celle hanno tutte
il `clk_in` su una porta di ingresso del modulo). Poi il convertitore di N5, una volta:

```
ERRORE: registro x_ct_mmu_dutlb/x_ct_mmu_dutlb_read0/dutlb_plru_read_hit_x: reset attivo basso non scritto come
`negedge porta` nel sorgente: non supportato (D6; ...)
MEMORIA: uscita 2, 159.1 s, massimo RSS 4524 MiB
```

Il registro di prima (`x_ct_mmu_iplru/refill_num_index`) è passato: la spiegazione del testo su `lru_clk` è giusta. Ma la
conversione si ferma subito dopo sullo **stesso D6** in un blocco che ha già clock e reset su porte di ingresso
(`mmu_unico.v` r. 3782: `always @(posedge dplru_clk or negedge cpurst_b)`, `dplru_clk` è `input` di
`ct_mmu_dutlb_read`, r. 3426).

Prova 2 (la causa, con moduli piccoli, `rev-u5-est4/decl*.v`). Il registro è un'uscita dichiarata nello stile
Verilog-1995, in due righe (`output [15:0] dutlb_plru_read_hit_x;` r. 3522 e `reg [15:0] dutlb_plru_read_hit_x;`
r. 3542):

| file | dichiarazione | clock e reset | convertitore |
| --- | --- | --- | --- |
| `decl1.v` (`cima5`) | `output q;` + `reg q;` | porte del modulo in cima | ERRORE D6 |
| `decl.v` (`cima4`) | `output q;` + `reg q;` in un sottomodulo | porte del sottomodulo | ERRORE D6 |
| `decl2.v` (`cima6`) | `reg r;` interno + `assign q = r` | porte | passa |
| `decl3.v` (`cima7`) | `output reg q;` | porte | passa |

Il motivo: `forme_negedge.py` dà il blocco alla posizione `('decl1.v', 3, 8)` (riga di `output q;`, posizione di
Verilator), mentre il MLIR mette il registro a `loc("decl1.v":4:5)` (riga di `reg q;`); `converti2.py` r. 233 cerca il
blocco per posizione, non lo trova e dà D6. Quindi serve una terza cosa (nel convertitore, o una seconda riscrittura
nella copia: le due dichiarazioni unite in `output reg`). Nella MMU questo caso è piccolo: un solo registro scritto in un
blocco con reset asincrono (`dutlb_plru_read_hit_x`, due istanze; `uscite_reg.py`: l'altro, `PortADataOut` di
`fpga_ram`, non ha reset). Il testo dice già "dopo la conversione si può fermare su altro: non provato", per questo è
MEDIO e non ALTO; ma la frase "servono due cose" è smentita dal dato. Dopo questo terzo punto non so dove si ferma
(una sola conversione intera concessa).

Da correggere: "due cose" → tre (o "almeno tre"), con il caso `output` + `reg` dichiarati a parte e la riscrittura in
più nella strada di prova.

### R2 (BASSO): `prova_regfile_reset.sh` non è stata fatta "una volta"

L'intestazione dice che le due prove aggiunte "sono state fatte una volta, con il loro script". Nella cartella
`/home/claude/agw/u5r/regfile-reset` il chip rotto è costruito alle 08:43-08:45 (`rotto-build.log` 08:43:54,
`rotto/.obj_dir/Vtb_top` 08:45:17, prima del commit del giro 2 alle 08:48), mentre i 1.200 log e `riassunto.txt` sono
delle 09:05:13-09:07:23 (nuovo formato del giro 3): lo script è girato almeno due volte. I numeri sono gli stessi (e li
ho rifatti io, sotto), quindi il rilievo è solo sulla frase.

## Confermati (con la prova)

- **Prova del regfile rifatta da me con lo script del commit** (copia di `u5r/regfile`, `uvmvlt`, `regfile.f` in
  `rev-u5-est4/w`, `bash prova_regfile_reset.sh rev-u5-est4/w 300`, 2 min 44 s): il riassunto è **uguale riga per riga**
  a `risultati/regfile-reset.txt` (`diff`: nessuna differenza): giusto senza 1/37/34, giusto con l'opzione 77/0/0 e 38
  della sequenza, rotto senza 1/37/34, rotto con l'opzione 0/77/73 e 38 differenze vere in 35 semi.
- Dai log di `u5r/regfile-reset`: 755 letture, 717 saltate, primo errore falso al seme 22 (`mismatch at addr=7:
  expected=0x82, actual=0x0`); 39 differenze `addr=15: expected=0xff` nei log del chip rotto con l'opzione (77 − 38).
- `+verilator+rand+reset+1` = tutto a 1: `docs/guide/exe_sim.rst` r. 119-124 ("1 = Reset to all-ones. 2 = Randomize");
  `include/verilated.cpp` r. 607-617 è `VL_SCOPED_RAND_RESET_I`, con `if (randReset != 1) { // if 2, randomize`
  (r. 611), ed è proprio la funzione che inizializza `rst_n` nel banco costruito
  (`Vtb_top_regfile_if__0__Slow.cpp`: `vlSelf->rst_n = VL_SCOPED_RAND_RESET_I(1, ...)`). Sorgente al tag v5.054,
  uguale al file installato. `--x-initial unique` (necessario per l'opzione) è il default (`exe_verilator.rst` r. 2528).
- Valore 2: 23 differenze in 20 semi con il chip giusto, ricontate dai log del revisore del giro 3
  (`rev-u5-est3/sonda-rand2-*.log`).
- Monitor del banco (`tb/reg_monitor.svh`): la lettura `addr=15 matched: 0xff` del seme 109 arriva a 90000 ps, dopo la
  scrittura a 10000 ps fatta dall'interface tutta a 1: "rileggono `mem[15] = 0xFF` scritto al primo fronte" è giusto.
- MMU con la RAM a 0: 154,5 s e 4.363 MiB (`/home/claude/agw/u5i/convb.log`), 177,2 s e 5.045 MiB
  (`u5r/conv-mmu-init0.log` = `risultati/mmu-init0.txt`); forchette 3,9-4,3 GiB (3.983 e 4.403 MiB) e 4,3-4,9 GiB
  (4.363 e 5.045 MiB) giuste. `memoria.py` usa `RUSAGE_CHILDREN.ru_maxrss`, che è il massimo di un processo, non una
  somma: la frase sul massimo RSS per processo è giusta.
- Strada del clock, parte giusta: un filo dritto si ferma su D6 e un clock da porta di un sottomodulo passa (rifatto da
  me: `filo.v` ERRORE D6, `sotto.v` → `cima: 7 operazioni`); passa anche quando nel padre la porta del sottomodulo è
  l'uscita di una cella che copia il clock (`cella.v`, `cima2`), e due istanze dello stesso modulo (`due.v`). Nella MMU
  intera la riscrittura supera `x_ct_mmu_iplru` (prova 1 di R1). `gated_clk_cell.v` è `assign clk_out = clk_in;`.
  `--cella-clock-gate` di `converti2.py` accetta solo `EICG_wrapper.v` di rocket-chip (sha256 fisso, r. 34 e 265-268),
  quindi non aiuta per la cella di C910: serve davvero un lavoro sul convertitore o sulla copia.
- Controllo degli argomenti di `prova_regfile_reset.sh`: con una cartella che non esiste o senza argomenti esce con il
  messaggio d'uso, codice 1, e non crea `/regfile-reset`.
- Tabella "Revisioni": giro 3 gstack PULITO 0/0/2/3 (`37-...md` r. 22-29), esterno NON PULITO 0/1/1/1 (`38-...md`).
- `RICOGNIZIONE.md`: l'aggiornamento del 22/12 ("38 letture della sequenza", "38 differenze in 35 semi", "tutte le
  variabili a 1") è coerente con i log.

## Aperti

- Dopo la terza correzione di R1 non so dove si ferma la conversione della MMU (non rifatta: una sola corsa concessa).
  La riscrittura dei clock non è stata controllata con i 5 test in Verilator (lo dice anche il testo).
- La cartella dei log `u5r` è toccata da altri dopo il commit: `u5r/regfile/.obj_dir/Vtb_top` è stato riscritto alle
  09:23:30 (il commit è delle 09:14) e un'altra prova lavora in `/home/claude/agw/rev-u5-gstack4/` mentre scrivo (alla
  mia prima copia l'eseguibile mancava, e lo script dava 300 semi con UVM_ERROR: è un effetto della copia fatta durante
  quella ricostruzione, non dello script; rifatta con l'eseguibile, uguale). I log di `u5r/regfile-reset` (09:05-09:07)
  non sono cambiati.
- Il tempo di lavoro (5:45-7:30 UTC) non si controlla dai file (come nel giro 3).
