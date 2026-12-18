# Revisore esterno: piano A4 e A2 (N4), 18/12/2026

Revisore esterno indipendente (un'altra istanza di Claude). Ha ricevuto solo i file e la domanda. Non ha letto gli
altri file di `docs/rtl-fpga/n4-memoria/gstack/`. Nessuna compilazione pesante: solo letture e piccole prove (Yosys
su moduli da poche righe, in `/tmp/rev-a2/`).

Da rivedere: `docs/rtl-fpga/n4-memoria/PIANO-A4-A2.md`, `lab/rtl-fpga/n4-memoria/a4/SimRAMLoadHex.sv`,
`lab/rtl-fpga/n4-memoria/a4/corsa_a4.sh`.

## Esito: PULITO

0 CRITICO, 0 ALTO, 2 MEDIO, 1 BASSO (tutti provati). Il metodo risponde alle due domande: per A4 non ho trovato
nessun caso in cui le misure direbbero "uguale" con una corsa diversa; per A2 le varianti coprono il contratto e
Yosys conta i BRAM come li conterebbe Vivado sui casi che ho provato. I due MEDIO riguardano il modo di ottenere i
numeri (LUT e FF con Yosys; preparazione delle cartelle di A4 non salvata), non la risposta.

## Cosa ho controllato (con la prova)

### A4

- **Lo strumento non cambia il circuito.** `diff` fra `SimRAMLoadHex.sv` di Parendi e la copia: cambiano solo il
  commento in cima e il blocco "misure N4 A4" (righe 52-71), che legge `addr`, `wen`, `ren`, `wstrb`, `wdata` e
  scrive solo variabili `n4_*`. `cycle_counter` c'era già nell'originale.
- **Le cartelle preparate sono quelle giuste.** Confronto file per file di `/tmp/a4/s16384/src` e `/tmp/a4/s8192/src`
  con `workloads/src/rocket/BigRocket10x10CoreMeshConfig` (1.568 file): in `s16384` cambia solo `SimRAMLoadHex.sv`
  (uguale byte per byte alla copia del repo) e c'è in più `Main.sv` (uguale a `workloads/src/chipyard-common/Main.sv`,
  come nel Makefile di Parendi); in `s8192` cambiano in più solo `SimTLRAM.sv` r. 318, `SIZE(16384)` → `SIZE(8192)`.
  `/tmp/a4/VHarness.cpp` è uguale a `workloads/common/VHarness.cpp`. Repo di Parendi al commit `46cb8a77`.
- **"Uguale" non può nascondere una corsa diversa.** In `SimTLRAM.sv` l'indirizzo della memoria è
  `d_wb ? d_address[16:3] : auto_in_a_bits_address[16:3]` (14 bit); con `SIZE(8192)` la porta ha 13 bit e Verilog
  tiene i 13 bit bassi. `SimRAMLoadHex` è istanziato una sola volta (solo in `SimTLRAM.sv`). Se nella corsa a 128 KiB
  ogni `addr` con `wen` o `ren` è sotto 8.192, il bit 13 vale sempre 0 e i due circuiti vedono gli stessi indirizzi;
  `rdata = storage[addr_q]` usa solo indirizzi passati con `ren` (più `addr_q` iniziale 0); le voci sopra 8.191 non
  sono mai lette. Quindi con la condizione del piano (indirizzo più alto < 8.192 nella corsa a 128 KiB) le due corse
  sono uguali per costruzione, e le impronte sono un controllo in più. Il caso "accessi sopra 128 KiB" è coperto:
  8.192 divide 16.384, quindi tagliare a 13 bit un indirizzo già tagliato a 14 dà lo stesso risultato, e il taglio a
  14 bit lo vede già `max_addr`.
- **Il blocco `final` si stampa.** `VHarness.cpp` esce dal ciclo quando `Verilated::gotFinish()` e poi chiama
  `top->final()`. `$finish` arriva da `SimMMIOToHostSnooper` ("Test passed", scrittura di 1 in `tohost`, che è MMIO e
  non passa dalla memoria) o da `Main.sv` ("Timed out!" a `max_cycles`, letto da `+max-cycles`).
- **Il programma entra in 64 KiB.** `mt-mm_32.hex` ha 8.192 righe e nessun indirizzo `@`; `$readmemh` riempie le voci
  0-8.191 in tutte e due le corse.
- **Piano B di Verilator esiste.** `BigRocket5x5CoreMeshConfig` c'è, con lo stesso `SimTLRAM.sv` r. 318
  `SIZE(16384)`. Intanto la corsa a 128 KiB ha passato Verilator: `allocated 7180.594 MB`, 347 s
  (`/tmp/a4/s16384/verilator.log`), quindi il piano B per la memoria non serve.

### A2

- **Varianti contro il contratto.** `ISA.md` §4 r. 123: "una porta di scrittura dalla rete, oltre a quella della
  pipeline" → 2 scritture per ciclo. `isa.csv`: `LUT` legge 4 registri (a, b, c, d), `ADDC`/`SUBB` leggono V[a], V[b],
  C[c], `MUX` e `LST` 3: al più 4 letture; 17 bit per porta coprono V e C. Le varianti (1) 1 scrittura, (2) LVT a 2
  scritture, (3) doppia frequenza coprono il contratto e il caso senza seconda porta.
- **Yosys conta come Vivado sui casi provati** (Yosys 0.72, `synth_xilinx -family xcup -run :map_luts; stat`):
  - 2.048 × 17, 1 lettura e 1 scrittura: **1 RAMB36E2** (forma 2K × 18, come Vivado);
  - 2.048 × 17, 4 letture e 1 scrittura in un solo array: **4 RAMB36E2** (Yosys copia la memoria per ogni lettura);
  - 2.048 × 17, 4 letture e 2 scritture in un solo array: **0 RAMB, 34.884 FDRE** (`MEMORY_MAP`: tutto in flip-flop).
  Quest'ultimo è il motivo per cui la variante (2) va scritta con i banchi espliciti (LVT), come dice il piano.
- **Vivado non raggiungibile:** `curl` verso `www.xilinx.com`, `download.amd.com`, `www.amd.com` → `CONNECT tunnel
  failed, response 403` (rete della sessione). Confermato.

## Rilievi

### MEDIO 1: con questo Yosys il flusso completo `synth_xilinx` si ferma in silenzio, quindi LUT e FF non escono

Il piano promette "RAMB36 equivalenti per core, LUT e FF". Prova:

```
yowasp-yosys -p "read_verilog rf1x1.v; synth_xilinx -family xcup -top rf1x1; stat; log FINE_MARK" > c.log; echo rc $?
rc 0
```

`c.log` finisce con `2.48.12.5. Executing ABC9. / Running ABC command: "/yosys-abc" ...`: non c'è "Printing
statistics" e `FINE_MARK` compare solo nella riga del comando (r. 9), non come uscita. Il codice di uscita è 0, quindi
uno script che guarda solo il codice crede che la sintesi sia finita. Fermandosi prima di `map_luts`
(`-run :map_luts`) i BRAM escono (prove sopra), e `abc -lut 6` classico funziona su un modulo piccolo; ABC9 no.
Conta per la risposta: per la variante LVT il costo in LUT e FF della tabella "chi ha scritto per ultimo" (2.048
voci, 2 scritture, 4 letture) può decidere i core per FPGA più dei BRAM. Correzione: nel piano scrivere come si
ottengono LUT e FF (per esempio `-run :map_luts` e poi `abc -luts ...`/`opt`/`stat` a mano, o `-abc9` sostituito) e
controllare nello script che "Printing statistics" ci sia.

### MEDIO 2: `prepara_a4.sh` non esiste, la preparazione delle cartelle di A4 non è salvata

`corsa_a4.sh` r. 6: "cartelle preparate in $A4 ... vedi prepara_a4.sh". `find / -name prepara_a4.sh` non trova
niente; in `lab/rtl-fpga/n4-memoria/a4/` ci sono solo i due file rivisti. La preparazione (copia dei 1.568 file, `Main.sv`,
`VHarness.cpp`, copia dello strumento, modifica di `SimTLRAM.sv` r. 318) è solo in `/tmp/a4`, che non resta. Oggi
le cartelle sono giuste (controllo sopra), ma la corsa non si rifà dal repo e la regola "programma salvato con i
dati" non è rispettata. Correzione: salvare `prepara_a4.sh` (con il controllo che in `s8192` cambi solo la r. 318).

### BASSO 1: il tetto di memoria dello script è sopra l'80%

`corsa_a4.sh`: `ulimit -v 14000000` (KB). `MemTotal: 16473144 kB` → 14.000.000 / 16.473.144 = 85%, sopra l'80% del
tetto della sessione chiesto da `CLAUDE.md` (Autorizzazione). La corsa vera è rimasta sotto (Verilator 7.180 MB, 44%),
quindi nessun superamento misurato; il tetto però non fa rispettare la regola. Correzione: `ulimit -v` a circa
12.900.000 o meno.

## Punti aperti (senza voto)

- **Programma più lungo di 1.000.000 cicli.** Se `mt-mm_32` non finisce entro `+max-cycles=1000000`, tutte e due le
  corse stampano "Timed out!" e il piano non dice l'esito (non c'è "Test passed" da confrontare). Non provato che
  succeda; basta scrivere cosa si fa (per esempio ripetere con un tetto più alto).
- **Indirizzo sopra 8.191 ma corse uguali.** Il piano dà "no" se la corsa a 128 KiB tocca sopra i 64 KiB anche con
  cicli e impronte uguali (per esempio un accesso che non cambia il risultato). È prudente, ma porta al piano B di
  O7 senza bisogno; conviene scrivere che in quel caso si guarda quale accesso è (indirizzo e ciclo) prima di decidere.
- **Variante (3) a doppia frequenza.** Il conto dei blocchi a mano è facile, ma la variante vale solo se il BRAM regge
  il doppio della frequenza del core (piani a 250-500 MHz, `PIANO.md` r. 86, `PIANO-v3.md` r. 122): il tetto di
  frequenza dei BRAM per la VU47P va preso dal datasheet e scritto accanto al numero.
- **Letture "trasparenti".** Il contratto vieta di leggere un registro con una scrittura in volo (`ISA.md` §2), quindi
  il Verilog delle varianti deve usare letture che non vedono la scrittura dello stesso ciclo; una descrizione con
  lettura del dato appena scritto può aggiungere logica di bypass o cambiare il modo del BRAM e falsare il conto.
- **Strada per Vivado.** Il piano scrive che Vivado non si può avere qui. La strada esiste ma chiede il sì di Mirco
  (host AMD permessi nella rete della sessione, account AMD; disco libero oggi 47 GB): va scritta come alternativa,
  insieme alla domanda se la versione gratuita copre la VU47P (non verificato da me).
- **Core per FPGA solo dai BRAM.** La formula floor(1.680 / b) e floor(2.016 / b) conta solo i BRAM; per la variante
  LVT anche LUT e FF possono essere il limite (vedi MEDIO 1).

## File delle prove

`/tmp/rev-a2/` (fuori dal repo): `rf1x1.v`, `rf1.v`, `rf2.v`, i log `rf1x1.pre.log`, `rf1.pre.log`, `rf2.log`,
`c.log`.
