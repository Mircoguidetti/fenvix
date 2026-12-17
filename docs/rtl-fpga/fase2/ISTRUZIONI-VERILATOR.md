# Piano T9: istruzioni x86 di Verilator per ciclo RTL (16/12/2026, corretto dopo i giri 1-3)

## Cosa ha verificato / cosa NON ha verificato
- **Verificato (MISURATO, PROGETTO-fase2 in cima):** `perf` non legge i contatori qui; `valgrind 3.22 --tool=callgrind`
  conta le istruzioni eseguite (prova con un ciclo di 10^6 giri: 6.000.176 istruzioni di differenza, circa 6 per giro).
- **Verificato (lettura del codice, 16/12):** il banco della fase 1 compila Verilator con `--vpi --public-flat-rw`,
  C++ `-O1` e due modelli per la regola P1 (`fase1/banco/verilator.py:73`): non è il modello da misurare. Il Rocket ha
  un solo ingresso, `reset`, e una sola uscita, `io.vivo := true.B`, che non dice nulla (`fase1/rocket/FnxRocket.scala`).
- **Verificato (MISURATO dal revisore della plan-eng-review, giro 1, prototipo in `/tmp/rev_t9`):** con Verilator
  5.054 e un `main` nostro, la memoria MMIO del Rocket si legge nel binario misurato senza VPI (`t->rootp->...Memory`,
  `V<top>___024root.h`): 0xC0FFEE01 e 0x2D13DE8. Rocket piccolo 15.438 istruzioni per ciclo (finestra 2.000-12.000);
  PicoRV32 1.965 (1.921 nella sola `eval`); nel `wfi` dopo la fine del programma 15.119 contro 15.381 durante (1,7%);
  callgrind rallenta di circa 42 volte; senza callgrind il Rocket piccolo fa 200.000 cicli in 0,275 s (11,2 × 10^9
  istruzioni al secondo, Xeon a 2,3 GHz). C++ `-Os` contro `-O3`: 0,4% di differenza.
- **RIPORTATO (Parendi, arXiv 2403.04714 v2, §6 e tab. 3):** lr10 = maglia Constellation 10 × 10 con 97 core Rocket
  grandi (FPU, VM), circa 20 M di porte; "#I" = 5,12 milioni di istruzioni x64 per ciclo RTL (Verilator), Verilator
  5.006, g++ 10.5, "-O3". Il paper non dice come conta le istruzioni né le opzioni X.
- **NON verificato:** il numero del Rocket grande e del 64 core (li misura il passo); se il 64 core si compila con
  l'`-O3` di Verilator (inlining senza limite) sotto il tetto di memoria.

## 1. Cosa fa
Per PicoRV32, Rocket piccolo, Rocket grande e Rocket a 64 core (FNX-IR e Verilog di oggi): un modello Verilator **solo
per la misura**, un thread, senza VPI né `--public`, con due opzioni distinte e scritte: `-O3` **di Verilator**
(inlining senza limite) e `-CFLAGS -O3` **del C++** (di serie `verilated.mk` usa `-Os`); `--x-assign 0 --x-initial 0`
(scelta nostra: il paper non le dice). Un ciclo RTL = due `eval` (fronte che sale e che scende), scritto nel
risultato accanto al confronto con lr10 (il paper non dice cosa conta). Un `main` nostro (`fase2/numeri/vl_misura.cpp`) fa N cicli di clock: Rocket con
`reset` alto nei primi 20 cicli e basso dopo (il banco della fase 1 lo rialza anche a metà prova: qui no, perché la
misura vuole un carico che gira); PicoRV32 con la memoria da 64 KiB e il firmware come `banco_pico.py`, in C++.
Istruzioni per ciclo = (Ir(N2) − Ir(N1)) / (N2 − N1) con callgrind: Rocket a 1 core N1 = 2.000, N2 = 10.000 (il programma
di prova finisce fra il ciclo 10.500 e 10.800, MISURATO dal revisore: la finestra resta dentro il programma); PicoRV32
2.000 e 12.000; 64 core 200 e 1.200 (callgrind circa 42 volte più lento). Si riportano due numeri: processo intero e
sola `eval` (`callgrind_annotate --inclusive`), perché il banco del PicoRV32 pesa circa il 2%.

## 2. Le scelte
- **S1. Verilator così com'è**, lo stesso binario della fase 1, stesso Verilog della fase 1 (firtool con `SYNTHESIS`
  per i Rocket, `picorv32.v` per PicoRV32). Il `main` è
  nostro e non tocca il codice generato; legge solo campi pubblici del modello (`rootp`).
- **S2. Controllo sul binario misurato, nella stessa corsa:** al ciclo 1.200, a N2 e alla fine il `main` stampa un'impronta (hash) di
  uscite, della memoria MMIO e **dei registri di ogni core** letti da `rootp` (per il Rocket `wb_reg_pc` e il banco dei
  registri `rf_ext...Memory` di ogni core; nomi cercati con grep in tutti gli header `V<top>*.h`: con l'`-O3` di Verilator stanno in `___024root.h`, nel
  ripiego B in `V<top>_TilePRCIDomain.h` e si raggiungono dai puntatori `__PVT__...tile_prci_domain_N` di `rootp`,
  MISURATO dal revisore del giro 3; il `main` conta i core trovati e si ferma se sono meno di quelli del chip): l'impronta
  della sola MMIO non distingue un `main` senza fronte di clock su 1.200 cicli, quella con i registri sì (MISURATO dal
  revisore del giro 2: con clock `wb_pc 10074`, senza 0). L'impronta si confronta (a) con una corsa dello stesso
  binario senza callgrind e (b) per i primi 1.200 cicli con gli stessi registri letti via VPI da **un solo** modello
  della fase 1 (`banco/verilator.py`, stesso Verilog, `--x-assign 0 --x-initial 0`, reset solo nei primi 20 cicli),
  che fa da riferimento indipendente dal nostro `main`. Controlli di lavoro giusto in più: Rocket a 1 core, in una
  corsa lunga dello stesso binario, 0xC0FFEE01 e 0x2D13DE8; PicoRV32 'ok\n' e trap al ciclo 621.533 (contato da 1).
  Per il 64 core il programma di prova non è mai stato provato su 64 hart (`start.S` dà a tutti la stessa pila): vale
  solo (a) e (b); l'hash della fase 1 non si può usare (altro reset, maschere di due modelli, nomi FNX-IR, FNX-IR di
  prima di C0: rilievo del giro 2). Il modello VPI del 64 core gira da solo: in fase 1 interprete e due modelli
  insieme facevano 9,75 GB (MISURATO, `rocket-64core-300cicli.txt`); uno solo fa 1.200 cicli in 4,8 s con 139 MB (MISURATO dal revisore del giro 3).
- **S3. Secondo modo:** il tempo vero senza callgrind (cicli al secondo, 3 corse, mediana) per ogni chip, scritto
  accanto con le istruzioni al secondo che ne vengono; forchetta indicativa (non una prova che fallisce): fra 0,5 e 5
  istruzioni per ciclo della CPU a 2,3 GHz, cioè 1,2-11,5 × 10^9 al secondo (il Rocket piccolo dà 11,2 × 10^9,
  MISURATO dal revisore).
- **S4. Programma salvato e conto rifatto:** `numeri/istruzioni_verilator.py` costruisce, lancia callgrind, legge la
  riga `summary:` dei file di uscita, scrive `risultati/istruzioni-verilator.txt`; il rapporto si rifà in awk.
- **S5. Confronto con lr10, onesto:** i nostri chip non hanno la maglia; il confronto si fa per core (5,12 M / 97 ≈
  53.000 per core, maglia compresa) e come ordine di grandezza; si scrivono le differenze di versione (Verilator 5.054
  contro 5.006, g++ 13.3 contro 10.5).

## 3. Prove (regola: nessuna prova senza un errore che prenderebbe)
1. Impronta della corsa con callgrind uguale a quella della corsa senza callgrind dello stesso binario (un `main` che
   non gira o un binario diverso la cambia).
2. I controlli di lavoro giusto di S2 per ogni chip.
3. Guasto: un `main` senza fronte di clock, sul Rocket piccolo e sul 64 core, deve fallire la prova 2 o il punto (b)
   di S2 (la linearità di Ir in N non lo prenderebbe: un
   ciclo vuoto è lineare, rilievo del giro 1; resta solo come informazione, scarto del punto di mezzo scritto).

## 4. Rischi e catena (tutte a 0 €)
- 64 core con l'`-O3` di Verilator oltre la memoria: B senza `-O3` di Verilator (inlining di serie), C C++ `-O1` come in
  fase 1 (dà più istruzioni, quindi un numero prudente per noi), D Rocket a 32 core.
- Nome della memoria MMIO diverso nel 64 core: si cerca con grep; se manca, S2 col confronto di 300 cicli.

## 5. Stima (da senior, STIMATO)
Programma e `main` 1,5 h; compilazioni (64 core: decine di minuti) e corse 1,5 h di macchina; revisioni 1,5 h. Circa
4-5 h, dentro le 5 h della riga "Numeri" del progetto insieme a T8.
