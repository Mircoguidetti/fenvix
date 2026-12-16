# Piano T9: istruzioni x86 di Verilator per ciclo RTL (16/12/2026)

## Cosa ha verificato / cosa NON ha verificato
- **Verificato (MISURATO, PROGETTO-fase2 in cima):** `perf` non legge i contatori qui; `valgrind 3.22 --tool=callgrind`
  conta le istruzioni eseguite (prova con un ciclo di 10^6 giri: 6.000.176 istruzioni di differenza, circa 6 per giro).
- **Verificato (lettura del codice, 16/12):** il banco della fase 1 compila Verilator con `--vpi --public-flat-rw`,
  `-O1` e due modelli per la regola P1 (`fase1/banco/verilator.py`): non è il modello da misurare (VPI e `public`
  tolgono ottimizzazioni, `-O1` non è `-O3`). Il Rocket ha un solo ingresso, `reset` (`fase1/prova_rocket.py`).
- **RIPORTATO (Parendi, arXiv 2403.04714, tab. 3):** lr10 5,12 milioni di istruzioni x86 per ciclo RTL, un thread.
- **NON verificato:** le istruzioni per ciclo dei nostri chip (le misura il passo); se il 64 core si compila con `-O3`
  sotto il tetto di memoria (lo prova il passo: in fase 1 Verilator a 64 core è stato compilato con `-O1`).

## 1. Cosa fa
Per PicoRV32, Rocket piccolo, Rocket grande e Rocket a 64 core (FNX-IR di oggi, C0): un modello Verilator **solo per
la misura**, compilato come Parendi (un thread, senza VPI né `--public`, `-O3`, `--x-assign 0 --x-initial 0`), con un
`main` nostro in C++ (`fase2/numeri/vl_misura.cpp`) che fa N cicli di clock con lo stesso banco della fase 1 (Rocket:
`reset` alto nei primi 20 cicli; PicoRV32: memoria da 64 KiB con il firmware e risposta al ciclo dopo, come
`banco_pico.py`, scritta in C++). Istruzioni per ciclo = (Ir(N2) − Ir(N1)) / (N2 − N1) con callgrind, così l'avvio
e la costruzione non contano (N1 = 2.000, N2 = 12.000 per i Rocket a 1 core e PicoRV32; 200 e 1.200 per il 64 core,
perché callgrind rallenta di circa 50 volte, STIMATO).

## 2. Le scelte
- **S1. Verilator così com'è**, lo stesso binario della fase 1 (`/home/claude/strumenti/inst/bin/verilator`), stesso
  Verilog di firtool con `SYNTHESIS`. Il `main` è nostro e non tocca il codice generato.
- **S2. Controllo che il modello misurato fa il lavoro giusto:** a fine corsa il `main` stampa per il Rocket il segno di
  fine e il valore di controllo della memoria MMIO (con `--public-flat-rw` solo su quella memoria non si può senza
  cambiare le ottimizzazioni: si legge l'uscita del chip se c'è, altrimenti si compila una seconda volta con VPI solo
  per il controllo, non per la misura); per PicoRV32 il testo 'ok\n' scritto dal firmware e il ciclo di fine
  (621.533 come in fase 1). Un modello che non fa il lavoro giusto non conta.
- **S3. Due modi indipendenti (regola del progetto):** il secondo è il tempo vero senza callgrind (cicli al secondo con
  `-O3`, 3 corse, mediana), scritto accanto: non dà istruzioni ma dice se l'ordine di grandezza torna con la
  frequenza della CPU (istruzioni per ciclo × cicli al secondo ≈ istruzioni al secondo della macchina, fra 1 e 4 × 10^9,
  STIMATO).
- **S4. Programma salvato e conto rifatto:** `numeri/istruzioni_verilator.py` costruisce, lancia callgrind, legge
  `Ir` dai file di uscita (`callgrind_annotate` o la riga `summary:`), scrive `risultati/istruzioni-verilator.txt`; il
  rapporto si rifà in awk dalle due righe `summary` salvate.

## 3. Prove (regola: nessuna prova senza un errore che prenderebbe)
1. Linearità: Ir(N) per tre N (N1, (N1+N2)/2, N2) su una retta; scarto del punto di mezzo sotto l'1% (se il modello
   facesse lavoro per un solo avvio o non girasse, la retta non torna).
2. Il controllo di S2 per ogni chip (Rocket: 0xC0FFEE01 e 0x2D13DE8 dopo abbastanza cicli in una corsa senza
   callgrind; PicoRV32: 'ok\n' al ciclo 621.533).
3. Guasto: un `main` che non dà il fronte di clock (Ir per ciclo vicino a 0 e controllo di S2 sbagliato) deve fallire
   la prova 1 o 2.

## 4. Rischi e catena (tutte a 0 €)
- 64 core con `-O3` oltre la memoria: B `-O2`, C `-O1` come in fase 1 (scritto con il motivo: dà più istruzioni, quindi
  un numero prudente per noi), D Rocket a 32 core.
- Il Rocket non ha un'uscita per il controllo: S2 con la seconda compilazione con VPI.

## 5. Stima (da senior, STIMATO)
Programma e `main` 1,5 h; compilazioni (64 core: decine di minuti) e corse 1,5 h di macchina; revisioni 1,5 h. Circa
4-5 h, dentro le 5 h della riga "Numeri" del progetto insieme a T8.
