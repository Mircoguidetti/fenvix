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
- **Esito "no":** piano B di O7 (core da 4 URAM, nuova ISA), già scritto in `N4-MEMORIA.md`. "No" solo se la corsa a
  128 KiB tocca la memoria sopra i 64 KiB e le due corse danno uscite diverse; se la tocca ma le uscite sono uguali,
  si scrive così e si guarda dove (non si passa al piano B senza motivo).
- **Altri esiti (non dicono nulla sulla memoria):** "Timed out!" (il programma supera `+max-cycles=1000000`): si
  rifà con un tetto più alto. "Test failed" (`$stop`, la riga delle misure non esce): si confronta tutta l'uscita
  delle due corse e si cerca la causa prima di concludere. Si confronta sempre tutta l'uscita, non solo "Test passed".
- **Che basti la corsa a 128 KiB:** se lì l'indirizzo più alto è sotto 8.192, per costruzione la corsa a 64 KiB
  accede alle stesse voci (l'indirizzo è `address[16:3]`, `SimTLRAM.sv` r. 322, e a 64 KiB resta `[15:3]`): la
  seconda corsa è una conferma.
- **Limite:** prova il programma di Parendi sul suo chip, non il chip a 64 KiB del nostro flusso (quello è A3).
- **Memoria:** `ulimit -v` sotto l'80% della RAM della macchina (`CLAUDE.md`). La prima corsa è partita con 14 GB
  (85%): la correzione vale dalla seconda; Verilator ha usato "7180.594 MB" (MiB: 7,5 GB, circa metà della RAM).
- **Rifare la prova dal repo:** `a4/prepara_a4.sh` (cartelle in `/tmp/a4`) e poi `a4/corsa_a4.sh`.
- **Piano B se Verilator non ci sta in 15 GB:** `-O0` o `--output-split` più piccolo; se non basta, lr10 più piccolo
  della stessa famiglia (`BigRocket5x5CoreMeshConfig`, stesso banco di prova) e lo si scrive.

## A2: quanti BRAM usa il banco dei registri di un core

- **Cosa si sintetizza:** solo il banco dei registri del core FNX-W: 2.048 registri da 17 bit (16 di `V` più il
  riporto `C`, `ISA.md`), 4 letture per ciclo (`LUT` legge 4 registri), 2 scritture per ciclo: il contratto dice "una porta
  di scrittura dalla rete, oltre a quella della pipeline" (`ISA.md` v1 §4, r. 123-124; nella v2 la regola è cambiata). Si misura anche il caso con 1
  sola scrittura, per sapere quanto costa la seconda porta.
- **Strumento:** Yosys 0.72 `synth_xilinx -family xcup` (UltraScale+, gli stessi blocchi RAMB36E2/RAMB18E2 della
  VU47P). Vivado non si può avere qui (vedi sopra): lo si scrive nel risultato. Yosys conta i blocchi di memoria, non
  fa il piazzamento né i tempi.
- **Varianti:** (1) 1 scrittura e 4 letture: 4 copie da 1 lettura e 1 scrittura (è il caso di Manticore, dove i
  messaggi della rete entrano come istruzione `SET` dalla memoria di programma: arXiv 2301.09413, app. A.2 e §5.2,
  letto il 18/12); (2) 2 scritture e 4 letture con la tabella "chi ha scritto per ultimo" (LVT); (3) 2 scritture e 4
  letture con il banco **diviso** in due metà da 1.024 registri, una scritta solo dalla pipeline e una solo dalla rete
  (proposta del revisore del piano: chiede una regola nuova nel contratto); (4) 2 copie a doppia frequenza (solo il
  conto dei blocchi: i tempi non si misurano con Yosys, e servono BRAM al doppio della frequenza del core).
- **Come si scrive il Verilog (perché Yosys non dia "0 BRAM" senza errore):** lettura sincrona (registro d'uscita),
  una memoria per ogni porta di scrittura, la lettura non vede la scrittura dello stesso ciclo; dopo la sintesi si
  controlla che nessuna memoria sia finita in LUTRAM (`RAM64M`, `RAM32M`, `RAM128X1D`, `RAM256X1D`) o in flip-flop.
- **Secondo modo (`CLAUDE.md`):** i BRAM si contano anche dalla forma dei blocchi (RAMB36E2 = 2.048 × 18 in una
  lettura e una scrittura, RAMB18E2 = 1.024 × 18). Per memorie così semplici Vivado e Yosys usano gli stessi blocchi,
  quindi il numero dei BRAM è lo stesso; i LUT invece possono cambiare (Yosys è l'unica misura dei LUT qui).
- **Uscita:** RAMB36 equivalenti per core, LUT e FF, e i core per FPGA = min(URAM, BRAM, LUT): URAM con O8 "1 su 4"
  (533 / 640), BRAM floor(1.680 / b) e floor(2.016 / b) (`conti_n4.py` r. 25), LUT con 545 LUT per core di
  Manticore (`CAPACITA.md` §2, che hanno già 4 BRAM di banco) più i LUT in più della variante.
- **Vivado:** non si raggiunge (rifiuto 403 della rete per www.xilinx.com, download.amd.com, www.amd.com) e chiede un
  account AMD; è stato detto a Mirco prima di partire (messaggio del 18/12 13:32 UTC). Per averlo servono il suo sì
  ad aprire quegli host e un account AMD. Anche con Vivado, il livello gratuito (BASIC) non ha le Virtex UltraScale+
  (le ha da CORE in su, a pagamento): gratis ci sono le Kintex UltraScale+ KU3P e KU5P, con gli stessi blocchi
  RAMB36E2 (RIPORTATO, pagina AMD "Vivado licensing options", letta il 18/12). Quindi in ogni caso la sintesi gratuita
  è su una UltraScale+ diversa dalla VU47P, come Mirco ha previsto.

## Revisione

Piano: `plan-eng-review` + revisore esterno. Risultati: `review` (full, `--all-specialists`) + revisore esterno, fino a
PULITO. File: `lab/rtl-fpga/n4-memoria/a4/`, `lab/rtl-fpga/n4-memoria/a2/`, risultato in `N4-MEMORIA.md` §5 e in un
file di risultati per prova.
