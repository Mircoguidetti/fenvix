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
- **NON verificato, e pesa sulle conclusioni: quanti byte scambia lr10.** Budget, obiettivo e VCPL della fase 2 sono
  di lr10 (il chip dell'obiettivo); i byte scambiati del conto sono del Rocket a 64 core, perché lr10 non ha FNX-IR
  (rischio R5 del piano). I numeri "64 core" qui sotto valgono quindi per lr10 solo se lr10 scambiasse quanto il
  64 core. La stima per lr10 (byte da 2,10 a 3,32 volte, STIMATO) è nella sezione "lr10" più sotto e cambia il
  quadro: nel caso leggero si arriva all'obiettivo in 3 casi su 4 con i byte × 3,32 (in 4 su 4 con × 2,10), nel
  pesante no.

## La corsa

Macchina `i-06dbd68e89482355c`, f2.6xlarge, us-east-1b, AMD EPYC 7R13, 24 vCPU, 1 socket, 1 nodo NUMA (M9,
MISURATO). Accesa alle 15:10:32 UTC, prova partita alle 15:11:27 (`FNX|INIZIO`); tutto il lavoro sulla macchina (SDK, immagine,
misure, driver) è durato fra 1 e 2 min (riga `FNX|FINE|1min`: il programma conta i minuti interi). Dopo la fine la
macchina si spegne da sola in 15 min (`shutdown -h +15`), quindi al più verso le 15:28:30; `raccogli.sh`, lanciato
da Mirco verso le 15:35, l'ha trovata in spegnimento e ha confermato la terminazione (ora, stato e disco vengono
dall'uscita di `raccogli.sh` incollata da Mirco, che nel repo non è salvata per intero: DICHIARATO). Controllo finale: 0 macchine,
0 allarmi, 0 dischi rimasti. Costo: fra circa 18 e 25 min di f2.6xlarge, cioè fra 0,67 e 0,94 € con IVA (STIMATO con
i prezzi di `costo.py` e il disco vero da 120 GB; la fattura non c'è ancora), contro 2,27 € stimati per il caso
tipico da 60 min. La differenza viene quasi tutta dalla macchina: avvio e lavoro sono durati 2-3 min invece dei 32
previsti (avvio 5, strumenti e driver 15, immagine 2, misure 10); l'attesa fino a `raccogli.sh` è stata di circa
22 min invece di 28.
Bus master spento dopo il caricamento dell'immagine e acceso con `setpci` (come previsto dal piano). Driver XDMA
installato dallo script di AWS (codice 0).

## Numeri MISURATI (latenze: mediana, p50; bande M3 e M4: una corsa di 512 raffiche per punto; un ciclo = 4 ns, clk_main_a0 a 250 MHz)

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

## Da 1 FPGA a 8 FPGA, con i byte del 64 core (STIMATO dai numeri MISURATI)

Conto: `python3 conto/otto.py risultati/corsa-21-12.txt`, rifatto in `awk -v dati=../fase2/numeri/dati.txt -f
conto/otto.awk risultati/taratura.txt risultati/corsa-21-12.txt` (t_x e margini scritti da capo; `conto/prova_otto.sh`
controlla che i due modi diano le stesse righe su questa corsa): stessi numeri nei due modi. I numeri sono stati
rifatti da capo, in modo indipendente, dai revisori dei risultati (`docs/rtl-fpga/fase3a/gstack/08*` per il primo
giro; `09*` anche per i numeri aggiunti dopo: p99, barriera attiva). Formula, byte per ciclo (fase 2, RIPORTATO) e intervalli
STIMATI (k da 1,0 a 1,5 per 8 FPGA insieme, altro socket da 0 a 404 ns) come nel piano, sezione 5.

| Modo | t_x con 8 FPGA | Pezzi |
| --- | --- | --- |
| **PCIM diretto** (le FPGA scrivono e leggono la memoria dell'host da sole) | **da 5,71 a 13,92 µs** | scrittura 2,71 µs (35.840 B a 14,31 GB/s + 208 ns); attesa delle bandierine 1,15-2,30 µs; lettura 1,84-4,00 µs (fra 8.716 e 35.840 B a 12,60 GB/s + 1,15 µs) |
| Con l'host, via BAR4 | da 33,85 a 55,84 µs | dominato dalla barriera M8 (22,8 µs) e da BAR4 a 1,26 GB/s |
| Con l'host, via XDMA | da 57,65 a 71,66 µs | dominato da M8 e dai 26 µs di ogni chiamata al driver |
| Con l'host, via BAR4, barriera ad attesa attiva | da 12,05 a 34,04 µs (1 µs); da 13,05 a 35,04 µs (2 µs) | barriera di 1 o 2 µs (STIMATO, non misurata sulla F2) al posto di M8 |
| Con l'host, via XDMA, barriera ad attesa attiva | da 35,85 a 49,86 µs (1 µs); da 36,85 a 50,86 µs (2 µs) | resta dominato dai 26 µs del driver |

**Confronto con il budget e con la fase 2 (se lr10 scambiasse quanto il 64 core):**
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

  Con i byte del 64 core il risultato è buono: a 375 MHz, e a 250 MHz con k 96, si arriva all'obiettivo in tutto
  l'intervallo (per lr10, che scambia di più, vedi la sezione "lr10"). L'unico caso
  sotto 1 è k 80 a 250 MHz con il t_x più pesante (0,91). Margine 1 lì vuol dire t_x al più 35,96 − 6.084 / 250 =
  11,62 µs: servono 2,3 µs in meno del caso pesante (13,92), oppure k 96 invece di k 80, oppure 375 MHz. Il caso pesante viene da quattro ipotesi prudenti tutte insieme: il lettore
  più carico a 35.840 B (il massimo possibile, non quello vero: la matrice 8 × 8 vera chiede il FNX-IR del 64 core,
  rischio R4), l'attesa delle bandierine al suo massimo (2 letture invece di 1: da sola vale 1,73 µs dei 2,3 che
  mancano), k = 1,5 e 404 ns di altro socket. La matrice vera è il primo passo gratis per stringere l'intervallo.
- Il modo con l'host, con la barriera misurata (`pthread_barrier`, 22,8 µs), non arriva all'obiettivo: margine al
  più 0,10 a 250 MHz e 0,15 a 375 MHz. Con una barriera ad attesa attiva (non misurata sulla F2; sulla macchina di
  sviluppo, Intel con 4 core, `banco/barriera.c` con 4 thread ha dato da 0,57 a 1,28 µs nelle corse note, contro
  25-32 µs di `pthread_barrier`, MISURATO lì: `risultati/barriera-sviluppo-21-12.txt` e le revisioni 08/09) si
  contano 1 µs (caso centrale) e 2 µs (caso alto, con 8 thread), STIMATO. Il modo via BAR4 va allora da 12,05 a
  34,04 µs (1 µs) o da 13,05 a 35,04 µs (2 µs): nel caso leggero arriva all'obiettivo in 3 casi su 4 (k 96 a 250 MHz
  1,16 o 1,12; sotto 1 solo k 80 a 250 MHz, 0,98 o 0,94), nel pesante no; via XDMA resta fuori (margine al più
  0,01). Il disegno resta PCIM diretto, come nel piano, perché è più veloce in tutto l'intervallo; il modo con
  l'host resta il piano B. Per tenerlo vivo con un numero vero basta far girare `banco/barriera.c` con 8 thread
  alla prossima corsa sulla F2 (gratis da aggiungere), insieme alle misure qui sotto.

## lr10, il chip dell'obiettivo (STIMATO)

Cosa si conta: lo stesso t_x in modo PCIM diretto, con i byte del 64 core moltiplicati per un fattore f, perché lr10
non ha FNX-IR (rischio R5 del piano: "i suoi byte scambiati si stimano dal 64 core in proporzione"). Conto in `otto.py` e
`otto.awk` (righe `lr10`), stessi numeri nei due modi (`prova_otto.sh`, con un caso fatto a mano).

| Stima dei byte di lr10 | f | t_x con 8 FPGA |
| --- | --- | --- |
| In proporzione alla grandezza (R5): istruzioni x86 per ciclo, lr10 5,12 M (RIPORTATO, Parendi) / 64 core 1,54 M (MISURATO) | 3,32 | da 13,13 a 32,55 µs |
| Con la crescita vista nella fase 2: le parole scambiate a F = 8 crescono come le operazioni alla 0,62 (Rocket grande 3.291 parole con 32.565 operazioni, 64 core 34.865 con 1.470.854, MISURATO in `docs/rtl-fpga/fase2/FRA-FPGA.md` e `REGISTRI.md`; un punto solo, quindi STIMATO) | 2,10 | da 9,23 a 22,78 µs |

Margini con f = 3,32 (stessa formula e stesse etichette della tabella sopra):

| Divisione della fase 2 | 250 MHz | 375 MHz |
| --- | --- | --- |
| k 96 (VCPL 5.135) | 0,17-1,11 | 0,25-1,67 |
| k 80 (VCPL 6.084) | 0,14-0,94 | 0,21-1,41 |

Il caso leggero è buono: 13,13 µs sta sotto il budget di 14,68 e arriva all'obiettivo in 3 casi su 4 (k 96 a 250 e
375 MHz, k 80 a 375 MHz; k 80 a 250 MHz dà 0,94). Il caso pesante (32,55 µs) no: supera il budget di 17,9 µs.
Quanto devono essere piccoli i byte di lr10, rispetto al 64 core, per avere margine 1 anche nel caso pesante: al più
1,19 volte (k 96, 250 MHz), 2,04 (k 96, 375 MHz), 1,72 (k 80, 375 MHz), 0,71 (k 80, 250 MHz). Nel caso leggero
bastano 4,04, 6,18, 5,39 e 2,85 volte. Come arrivarci, dal meno caro:
1. **A2 della fase 2** (`docs/rtl-fpga/fase2/REGISTRI.md` sez. 4, già scritto e in attesa proprio di questa misura):
   tenere l'albero dei contatori nella FPGA che li possiede. I contatori copiati sono il 45% di tutte le parole
   scambiate e l'80-81% di ogni coppia della FPGA 3, che oggi è lo scrittore più carico e dà la coppia più carica:
   sono loro a fissare il caso pesante. Stima 1-2 giorni, 0 €. Quanto scende il caso pesante si sa solo con la matrice
   (punto 2).
2. **La matrice 8 × 8 vera** (R4: rigenerare il FNX-IR del 64 core con `installa-rocket.sh`, circa 2 giorni, 0 €):
   toglie una delle quattro ipotesi prudenti del caso pesante, il lettore più carico al massimo possibile (35.840 B),
   e misura A2. Con f = 3,32 quell'ipotesi vale circa 10,7 µs: con il lettore alla media il caso pesante scende da
   32,55 a 21,82 µs (STIMATO, `otto.py` e `otto.awk`), ancora 7,1 µs sopra il budget. L'altra ipotesi grande, k = 1,5
   per 8 FPGA insieme (anche lei circa 10,7 µs), si toglie solo misurando sulla f2.48xlarge. Per questo A2 (punto 1)
   è il passo che conta: è l'unico che riduce i byte stessi.
3. **375 MHz** invece di 250: con f = 3,32 il caso pesante resta fuori, ma il fattore ammesso sale da 1,19 a 2,04
   (k 96), cioè circa quanto la stima con la crescita della fase 2 (2,10).
4. Il modo con l'host per lr10 non è contato: con byte da 2 a 3 volte più grandi è più lento del PCIM diretto, che
   resta la scelta.

## Cosa resta da misurare

- I byte scambiati da lr10 (R5): gratis solo in parte. lr10 non ha FNX-IR; il passo più vicino è la matrice del 64
  core qui sotto e A2, che dicono quanto pesa la parte che cresce con il chip.
- 8 FPGA insieme (k), l'altro socket (Δ_s) e la bandierina vista da un'altra FPGA: servono una f2.48xlarge e la
  quota F a 192 vCPU (fase 3a del piano v4, `docs/rtl-fpga/PIANO-v4.md` r. 65, prima della fase 4).
- Una barriera ad attesa attiva fra 8 thread sulla F2 (per il piano B con l'host): da fare nella stessa corsa.
- La matrice 8 × 8 dei byte per ciclo (rischio R4): gratis, rigenerando il FNX-IR del 64 core (`installa-rocket.sh`).
