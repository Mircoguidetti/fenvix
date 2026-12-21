# Fase 3a, N3: risultati della corsa su f2.6xlarge (21/12/2026)

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO, una corsa, una FPGA):** latenza e banda del viaggio FPGA → memoria dell'host → FPGA con il
  generatore di traffico dell'immagine pubblica di AWS `agfi-09d63a981b83fa3ea` (XDMA Shell 0x10052623), letture e
  scritture da 64 B a 4 KB; il tempo in cui l'host vede una scrittura della FPGA (M5); host → scheda con BAR4 (M6) e con
  il driver XDMA (M7); una barriera fra 8 thread dell'host (M8); la topologia della macchina (M9). Righe grezze:
  `risultati/corsa-21-12.txt` (49 di 49, 0 errori, tutte e quattro le chiamate di misura con `errori=0`).
- **NON verificato:** 8 FPGA insieme (con la quota F di oggi c'è una FPGA sola); il passaggio da un socket all'altro
  (la f2.6xlarge ha un socket e un nodo NUMA: M9); che l'immagine pubblica sia fatta dallo stesso `cl_tst.sv` del
  commit c0671419 (rischio R6: il valore di partenza di 0x14 era quello atteso, nessun avviso). Il tempo con 8 FPGA
  qui sotto è quindi STIMATO dai numeri MISURATI con la formula del piano (`docs/rtl-fpga/fase3a/PIANO-3a.md` sez. 5).
- Una corsa sola: la ripetibilità fra macchine diverse non è misurata. Dentro la corsa ogni latenza è la mediana di
  10.000 campioni (M5, M6: 2.000) e p99 è vicino a p50 (sotto).

## La corsa

Macchina `i-06dbd68e89482355c`, f2.6xlarge, us-east-1b, AMD EPYC 7R13, 24 vCPU, 1 socket, 1 nodo NUMA (M9,
MISURATO). Accesa alle 15:10:32 UTC, prova partita dopo 1 min; tutto il lavoro sulla macchina (SDK, immagine, misure, driver) è durato circa 1 min
(riga `FNX|FINE|1min`); terminata da `raccogli.sh`
verso le 15:35 UTC. Controllo finale: 0 macchine, 0 allarmi, 0 dischi rimasti. Costo: circa 25 min di f2.6xlarge, cioè
circa 0,94 € con IVA (STIMATO con i prezzi di `costo.py` e il disco vero da 120 GB; la fattura non c'è ancora), contro
2,27 € stimati per il caso tipico: la differenza è l'attesa di `raccogli.sh`, che è stata più corta del previsto.
Bus master spento dopo il caricamento dell'immagine e acceso con `setpci` (come previsto dal piano). Driver XDMA
installato dallo script di AWS (codice 0).

## Numeri MISURATI (mediana, p50; un ciclo = 4 ns, clk_main_a0 a 250 MHz)

| Misura | Valore | Note |
| --- | --- | --- |
| M1, lettura FPGA → memoria host → FPGA, 64 B | 288 cicli = **1,152 µs** (p99 1,164 µs) | 4 KB: 416 cicli = 1,664 µs |
| M2, scrittura + conferma + rilettura degli stessi 64 B | 343 cicli = **1,372 µs** (p99 1,616 µs) | il viaggio intero; 4 KB: 614 cicli = 2,456 µs |
| L_w = M2 − M1 − b(1), conferma della scrittura | (343 − 288 − 3) × 4 = **208 ns** | b(1) = 3 cicli: taratura sul modello Verilator (MISURATO lì) |
| M3, banda in lettura | **12,60 GB/s** con 16 o 32 letture in volo; 2,46 con 1; 9,74 con 4 | indirizzo fisso e che cresce uguali (±0,1) |
| M4, banda in scrittura | **14,31 GB/s** | indirizzo fisso e che cresce uguali |
| M5, la FPGA scrive, l'host se ne accorge | **1,61 µs** | orologio della CPU |
| M6, host → scheda con BAR4 | 64 B + rilettura 1,92 µs; 4 KB + rilettura 3,26 µs (1,26 GB/s); lettura OCL 0,97 µs | un massimo isolato di 0,6 s su 2.000 campioni di 64 B |
| M7, driver XDMA | 64 B 26,4 µs (h2c), 26,1 µs (c2h); 64 KB 32,9 / 36,1 µs; 1 MiB 140,7 / 150,6 µs | 64 KB: 1,99 GB/s h2c |
| M8, barriera fra 8 thread dell'host | **22,8 µs** per barriera | `pthread_barrier`, 8 thread fissati su 8 dei 24 vCPU |

I contatori della shell (`contatore_shell`) contano 32.768 per ogni corsa di 512 raffiche da 4 KB, cioè 64 per
raffica: la shell conta a 64 B, non a raffiche (non è un errore: nessun contatore di errore è salito).

## Da 1 FPGA a 8 FPGA (STIMATO dai numeri MISURATI)

Conto: `python3 conto/otto.py risultati/corsa-21-12.txt`, rifatto in `awk -f conto/otto.awk risultati/taratura.txt
risultati/corsa-21-12.txt`: stessi numeri nei due modi. Formula, byte per ciclo (fase 2, RIPORTATO) e intervalli
STIMATI (k da 1,0 a 1,5 per 8 FPGA insieme, altro socket da 0 a 404 ns) come nel piano, sezione 5.

| Modo | t_x con 8 FPGA | Pezzi |
| --- | --- | --- |
| **PCIM diretto** (le FPGA scrivono e leggono la memoria dell'host da sole) | **da 5,71 a 13,92 µs** | scrittura 2,71 µs (35.840 B a 14,31 GB/s + 208 ns); attesa delle bandierine 1,15-2,30 µs; lettura 1,84-4,00 µs (fra 8.716 e 35.840 B a 12,60 GB/s + 1,15 µs) |
| Con l'host, via BAR4 | da 33,9 a 55,8 µs | dominato dalla barriera M8 (22,8 µs) e da BAR4 a 1,26 GB/s |
| Con l'host, via XDMA | da 57,7 a 71,7 µs | dominato da M8 e dai 26 µs di ogni chiamata al driver |

**Confronto con il budget e con la fase 2:**
- Budget di scambio del piano v3: 14,68 µs per ciclo RTL (RIPORTATO). **Il modo PCIM diretto ci sta in tutto
  l'intervallo**, anche nel caso più pesante (13,92 µs).
- I due punti che la fase 2 aveva ipotizzato erano 2 µs e 10 µs: il valore stimato sta fra i due (5,7 nel caso
  leggero, 13,9 nel pesante).
- Margine verso l'obiettivo (clock × (35,96 µs − t_x) / VCPL; sopra 1 vuol dire obiettivo raggiunto), da `otto.py`:

| Divisione della fase 2 | 250 MHz | 375 MHz |
| --- | --- | --- |
| 64 core su 8 FPGA, k 96 (VCPL 5.135) | 1,07-1,47 | 1,61-2,21 |
| 64 core su 8 FPGA, k 80 (VCPL 6.084) | 0,91-1,24 | 1,36-1,86 |

  Il risultato è buono: a 375 MHz, e a 250 MHz con k 96, si arriva all'obiettivo in tutto l'intervallo. L'unico caso
  sotto 1 è k 80 a 250 MHz con il t_x più pesante (0,91). Margine 1 lì vuol dire t_x al più 35,96 − 6.084 / 250 =
  11,62 µs: servono 2,3 µs in meno del caso pesante (13,92), oppure k 96 invece di k 80, oppure 375 MHz. Il caso pesante viene da tre ipotesi prudenti tutte insieme: il lettore
  più carico a 35.840 B (il massimo possibile, non quello vero: la matrice 8 × 8 vera chiede il FNX-IR del 64 core,
  rischio R4), k = 1,5 e 404 ns di altro socket. La matrice vera è il primo passo gratis per stringere l'intervallo.
- Il modo con l'host non sta nel ciclo da 35,96 µs: con questi numeri il disegno va fatto in modo PCIM diretto, come
  già previsto dal piano. La barriera dell'host da 22,8 µs (M8) lo esclude da sola.

## Cosa resta da misurare

- 8 FPGA insieme (k) e l'altro socket (Δ_s): servono una f2.48xlarge e la quota F a 192 vCPU (fase 4 del piano v4).
- La matrice 8 × 8 dei byte per ciclo (rischio R4): gratis, rigenerando il FNX-IR del 64 core (`installa-rocket.sh`).
