# Piano di misura A4 e A2 (N4), 18/12/2026

Richiesta: Mirco, 18/12 12:59 UTC: "Sì ad A4 e A2. Per A2, se il Vivado gratuito non supporta la VU47P, sintetizza su
una FPGA UltraScale+ supportata con le stesse BRAM e scrivilo nel risultato. O8 sì, O5 no per ora."
Le due prove sono descritte in `N4-MEMORIA.md` §5. Costo 0 €, questa macchina (4 core, 15 GB).

## Cosa ha verificato / cosa NON ha verificato (questo piano)

- Verificato prima di scrivere il piano: il Makefile di Parendi ha una corsa x86 con Verilator (`workloads/common/rules.mk`,
  `medium/rocket/Makefile`), il programma `mt-mm_32.hex` finisce da solo (il modulo `SimMMIOToHostSnooper` stampa
  "Test passed" con il ciclo e chiama `$finish` quando il programma scrive 1 in `tohost`); Vivado non è raggiungibile
  da qui (www.xilinx.com e download.amd.com rifiutati dalla rete; serve anche un account AMD); Yosys 0.72 si installa
  da PyPI (`yowasp-yosys`, versione fissata, cartella isolata).
- NON verificato: quanta memoria e quanto tempo chiede Verilator per lr10 su questa macchina (lo dice la prova).

## A4: lr10 con il banco di prova a 64 KiB dà la stessa corsa?

- **Cosa si confronta:** due corse dello stesso Verilog di Parendi (commit 46cb8a7), una com'è (`SIZE(16384)`, 128 KiB)
  e una con `SIZE(8192)` (64 KiB, `SimTLRAM.sv` r. 318), stesso programma, stesse opzioni del Makefile di Parendi.
- **Misure (MISURATO):** ciclo e testo di "Test passed"; alla fine, dentro una copia di `SimRAMLoadHex.sv` che non
  cambia il circuito (`lab/rtl-fpga/n4-memoria/a4/SimRAMLoadHex.sv`): indirizzo più alto letto o scritto, numero di
  letture e scritture, impronta della sequenza delle scritture, impronta del contenuto dei primi 64 KiB.
- **Esito "sì":** nella corsa a 128 KiB l'indirizzo più alto è sotto 8.192 voci (nessun accesso sopra i 64 KiB) e le
  due corse hanno lo stesso ciclo di "Test passed" e le stesse impronte. Con `SIZE(8192)` l'indirizzo perde il bit
  alto (13 bit invece di 14): senza accessi sopra i 64 KiB il circuito si comporta uguale, ed è quello che si misura.
- **Esito "no":** piano B di O7 (core da 4 URAM, nuova ISA), già scritto in `N4-MEMORIA.md`.
- **Limite:** prova il programma di Parendi sul suo chip, non il chip a 64 KiB del nostro flusso (quello è A3).
- **Piano B se Verilator non ci sta in 15 GB:** `-O0` o `--output-split` più piccolo; se non basta, lr10 più piccolo
  della stessa famiglia (`BigRocket5x5CoreMeshConfig`, stesso banco di prova) e lo si scrive.

## A2: quanti BRAM usa il banco dei registri di un core

- **Cosa si sintetizza:** solo il banco dei registri del core FNX-W: 2.048 registri da 17 bit (16 di `V` più il
  riporto `C`, `ISA.md`), 4 letture per ciclo (`LUT` legge 4 registri), 2 scritture per ciclo: il contratto dice "una porta
  di scrittura dalla rete, oltre a quella della pipeline" (`ISA.md` §4, r. 122-123). Si misura anche il caso con 1
  sola scrittura, per sapere quanto costa la seconda porta.
- **Strumento:** Yosys 0.72 `synth_xilinx -family xcup` (UltraScale+, gli stessi blocchi RAMB36E2/RAMB18E2 della
  VU47P). Vivado non si può avere qui (vedi sopra): lo si scrive nel risultato. Yosys conta i blocchi di memoria, non
  fa il piazzamento né i tempi.
- **Varianti:** (1) 4 copie da 1 lettura e 1 scrittura (come Manticore); (2) 2 scritture e 4 letture con la tabella
  "chi ha scritto per ultimo" (LVT); (3) 2 copie a doppia frequenza (2 accessi per porta per ciclo del core: solo il
  conto dei blocchi, i tempi non si misurano con Yosys).
- **Uscita:** RAMB36 equivalenti per core, LUT e FF, e i core per FPGA con la formula di `N4-MEMORIA.md` (tetto
  floor(1.680 / b) e floor(2.016 / b)) per le varianti.

## Revisione

Piano: `plan-eng-review` + revisore esterno. Risultati: `review` (full, `--all-specialists`) + revisore esterno, fino a
PULITO. File: `lab/rtl-fpga/n4-memoria/a4/`, `lab/rtl-fpga/n4-memoria/a2/`, risultato in `N4-MEMORIA.md` §5 e in un
file di risultati per prova.
