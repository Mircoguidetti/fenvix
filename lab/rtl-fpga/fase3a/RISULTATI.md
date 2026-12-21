# Fase 3a, N3: risultati della corsa su f2.6xlarge (21/12/2026)

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO, una corsa, una FPGA):** latenza e banda del viaggio FPGA → memoria dell'host → FPGA con il
  generatore di traffico dell'immagine pubblica di AWS `agfi-09d63a981b83fa3ea` (XDMA Shell 0x10052623), letture e
  scritture da 64 B a 4 KB; il tempo in cui l'host vede una scrittura della FPGA (M5); host → scheda con BAR4 (M6) e con
  il driver XDMA (M7); una barriera fra 8 thread dell'host (M8); la topologia della macchina (M9). Righe grezze:
  `risultati/corsa-21-12.txt` (49 di 49, 0 errori, tutte e tre le chiamate di misura con `errori=0`).
- **NON verificato:** 8 FPGA insieme (con la quota F di oggi c'è una FPGA sola); il passaggio da un socket all'altro
  (la f2.6xlarge ha un socket e un nodo NUMA: M9); che l'immagine pubblica sia fatta dallo stesso `cl_tst.sv` del
  commit c0671419 (rischio R6: il valore di partenza di 0x14 era quello atteso, nessun avviso). Il tempo con 8 FPGA
  qui sotto è quindi STIMATO dai numeri MISURATI con la formula del piano (`docs/rtl-fpga/fase3a/PIANO-3a.md` sez. 5).
- Una corsa sola: la ripetibilità fra macchine diverse non è misurata. Dentro la corsa ogni latenza è una mediana:
  M1 e M2 su 10.000 campioni; M5, M6 a 64 B e la lettura OCL su 2.000; M6 a 4 KB e M7 a 64 B e 4 KB su 200; M7 a
  64 KB e 1 MiB su 20; M8 è una media su 100.000 barriere. p99 / p50: M1 1,01, M2 1,18, M5 1,18; M6 ha code più
  lunghe, 1,73 a 64 B e 2,17 a 4 KB.
- Non verificato: che la conferma della scrittura (L_w) copra anche l'arrivo della bandierina nella memoria dell'host
  vista da un'altra FPGA. È un'ipotesi del conto: l'attesa delle bandierine (da 1 a 2 letture intere) dovrebbe
  coprirla, perché la lettura fa la stessa strada, ma non è misurato (si misura con 2 FPGA, sotto).
- Il costo e l'ora di fine sono STIMATI: la fattura non c'è ancora.

## La corsa

Macchina `i-06dbd68e89482355c`, f2.6xlarge, us-east-1b, AMD EPYC 7R13, 24 vCPU, 1 socket, 1 nodo NUMA (M9,
MISURATO). Accesa alle 15:10:32 UTC, prova partita alle 15:11:27 (`FNX|INIZIO`); tutto il lavoro sulla macchina (SDK, immagine,
misure, driver) è durato fra 1 e 2 min (riga `FNX|FINE|1min`: il programma conta i minuti interi). Dopo la fine la
macchina si spegne da sola in 15 min (`shutdown -h +15`), quindi al più verso le 15:28:30; `raccogli.sh`, lanciato
da Mirco verso le 15:35, l'ha trovata in spegnimento e ha confermato la terminazione. Controllo finale: 0 macchine,
0 allarmi, 0 dischi rimasti. Costo: fra circa 18 e 25 min di f2.6xlarge, cioè fra 0,67 e 0,94 € con IVA (STIMATO con
i prezzi di `costo.py` e il disco vero da 120 GB; la fattura non c'è ancora), contro 2,27 € stimati per il caso
tipico da 60 min. La differenza viene quasi tutta dal lavoro sulla macchina: 1-2 min invece dei 32 previsti
(strumenti e driver 15, immagine 2, misure 10, avvio 5); l'attesa fino a `raccogli.sh` è stata di circa 22 min
invece di 28.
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
| M6, host → scheda con BAR4 | 64 B + rilettura 1,92 µs; 4 KB + rilettura 3,26 µs (1,26 GB/s); lettura OCL 0,97 µs | a 64 B il massimo è 0,6 s: al più 20 campioni su 2.000 stanno sopra p99 (3,33 µs) |
| M7, driver XDMA | 64 B 26,4 µs (h2c), 26,1 µs (c2h); 64 KB 32,9 / 36,1 µs; 1 MiB 140,7 / 150,6 µs | 64 KB: 1,99 GB/s h2c |
| M8, barriera fra 8 thread dell'host | **22,8 µs** per barriera | media; `pthread_barrier` (i thread dormono e il sistema li risveglia), 8 thread fissati su 8 dei 24 vCPU |

I contatori della shell (`contatore_shell`) contano 32.768 per ogni corsa di 512 raffiche da 4 KB, cioè 64 per
raffica: la shell conta a 64 B, non a raffiche (non è un errore: nessun contatore di errore è salito).

## Da 1 FPGA a 8 FPGA (STIMATO dai numeri MISURATI)

Conto: `python3 conto/otto.py risultati/corsa-21-12.txt`, rifatto in `awk -v dati=../fase2/numeri/dati.txt -f
conto/otto.awk risultati/taratura.txt risultati/corsa-21-12.txt` (t_x e margini scritti da capo; `conto/prova_otto.sh`
controlla che i due modi diano le stesse righe su questa corsa): stessi numeri nei due modi. I numeri sono stati
rifatti una terza volta, da capo, dai due revisori dei risultati (`docs/rtl-fpga/fase3a/gstack/08*`). Formula, byte per ciclo (fase 2, RIPORTATO) e intervalli
STIMATI (k da 1,0 a 1,5 per 8 FPGA insieme, altro socket da 0 a 404 ns) come nel piano, sezione 5.

| Modo | t_x con 8 FPGA | Pezzi |
| --- | --- | --- |
| **PCIM diretto** (le FPGA scrivono e leggono la memoria dell'host da sole) | **da 5,71 a 13,92 µs** | scrittura 2,71 µs (35.840 B a 14,31 GB/s + 208 ns); attesa delle bandierine 1,15-2,30 µs; lettura 1,84-4,00 µs (fra 8.716 e 35.840 B a 12,60 GB/s + 1,15 µs) |
| Con l'host, via BAR4 | da 33,85 a 55,84 µs | dominato dalla barriera M8 (22,8 µs) e da BAR4 a 1,26 GB/s |
| Con l'host, via XDMA | da 57,65 a 71,66 µs | dominato da M8 e dai 26 µs di ogni chiamata al driver |
| Con l'host, via BAR4, barriera ad attesa attiva | da 12,05 a 34,04 µs | barriera di 1 µs (STIMATO, non misurata sulla F2) al posto di M8 |
| Con l'host, via XDMA, barriera ad attesa attiva | da 35,85 a 49,86 µs | resta dominato dai 26 µs del driver |

**Confronto con il budget e con la fase 2:**
- Budget di scambio del piano v3: 14,68 µs per ciclo RTL (STIMATO nel piano v3, r. 57). **Il modo PCIM diretto ci
  sta in tutto l'intervallo**, anche nel caso più pesante (13,92 µs). Con i p99 di M1 e M2 al posto delle mediane
  (con 8 FPGA per ciclo conta la più lenta) il caso pesante sale a 14,33 µs (STIMATO, `otto.py` e `otto.awk`): ancora
  sotto 14,68, ma con soli 0,35 µs di spazio.
- I due punti che la fase 2 aveva ipotizzato erano 2 µs e 10 µs (`docs/rtl-fpga/fase2/RISULTATI-fase2.md`). Il caso leggero
  (5,71 µs) sta fra i due. Il caso pesante (13,92 µs) supera di 3,9 µs il punto pessimista: con 10 µs tutti i
  margini a 250 MHz erano sopra 1 (1,07-1,26), con 13,92 µs k 80 a 250 MHz scende a 0,91 (tabella sotto).
- Margine verso l'obiettivo (clock × (35,96 µs − t_x) / VCPL; sopra 1 vuol dire obiettivo raggiunto), da `otto.py` e
  `otto.awk`. Ciclo di 35,96 µs dall'obiettivo di 27.810 Hz (RIPORTATO, `fase2/numeri/dati.txt`); VCPL 5.135 e
  6.084 MISURATI nella fase 2 (stesso file); 250 e 375 MHz sono le due ipotesi di clock della fase 2 (non misurate);
  t_x STIMATO qui sopra:

| Divisione della fase 2 | 250 MHz | 375 MHz |
| --- | --- | --- |
| 64 core su 8 FPGA, k 96 (VCPL 5.135) | 1,07-1,47 | 1,61-2,21 |
| 64 core su 8 FPGA, k 80 (VCPL 6.084) | 0,91-1,24 | 1,36-1,86 |

  Il risultato è buono: a 375 MHz, e a 250 MHz con k 96, si arriva all'obiettivo in tutto l'intervallo. L'unico caso
  sotto 1 è k 80 a 250 MHz con il t_x più pesante (0,91). Margine 1 lì vuol dire t_x al più 35,96 − 6.084 / 250 =
  11,62 µs: servono 2,3 µs in meno del caso pesante (13,92), oppure k 96 invece di k 80, oppure 375 MHz. Il caso pesante viene da quattro ipotesi prudenti tutte insieme: il lettore
  più carico a 35.840 B (il massimo possibile, non quello vero: la matrice 8 × 8 vera chiede il FNX-IR del 64 core,
  rischio R4), l'attesa delle bandierine al suo massimo (2 letture invece di 1: da sola vale 1,73 µs dei 2,3 che
  mancano), k = 1,5 e 404 ns di altro socket. La matrice vera è il primo passo gratis per stringere l'intervallo.
- Il modo con l'host, con la barriera misurata (`pthread_barrier`, 22,8 µs), non sta nel ciclo da 35,96 µs. Con una
  barriera ad attesa attiva (non misurata sulla F2; sulla macchina di sviluppo, Intel con 4 core, `banco/barriera.c`
  dà 0,57-0,83 µs con 4 thread contro 27,0-30,7 µs di `pthread_barrier`, MISURATO lì,
  `risultati/barriera-sviluppo-21-12.txt`; 1 µs con 8 thread sulla F2 è quindi STIMATO) il modo via BAR4 andrebbe da 12,05 a 34,04 µs (STIMATO): nel caso
  leggero arriva all'obiettivo (k 96 a 250 MHz margine fino a 1,16), nel pesante no; via XDMA resta fuori (margine
  al più 0,01). Il disegno resta PCIM diretto, come nel piano, perché è più veloce in tutto l'intervallo; il modo con
  l'host resta il piano B. Per tenerlo vivo con un numero vero basta far girare `banco/barriera.c` con 8 thread
  alla prossima corsa sulla F2 (gratis da aggiungere), insieme alle misure qui sotto.

## Cosa resta da misurare

- 8 FPGA insieme (k), l'altro socket (Δ_s) e la bandierina vista da un'altra FPGA: servono una f2.48xlarge e la
  quota F a 192 vCPU (fase 3a del piano v4, `docs/rtl-fpga/PIANO-v4.md` r. 65, prima della fase 4).
- Una barriera ad attesa attiva fra 8 thread sulla F2 (per il piano B con l'host): da fare nella stessa corsa.
- La matrice 8 × 8 dei byte per ciclo (rischio R4): gratis, rigenerando il FNX-IR del 64 core (`installa-rocket.sh`).
