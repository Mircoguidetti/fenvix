# Simulazione dei chip su FPGA: fase 1, verifica (14/12/2026)

## Cosa ha verificato / cosa NON ha verificato

- **Verificato:** numeri di velocità letti nelle tabelle degli articoli (PDF scaricati da arXiv: Manticore 2301.09413
  v4 tab. 3, WaferSim 2612.14096 tab. I e sez. IV); che WaferSim è solo simulato (frase dell'articolo); licenze e date
  dei repository Manticore e Parendi (pagine GitHub); prezzi F2 e c7i dal listino pubblico AWS
  (`lab/rtl-fpga/script/prezzi_aws.sh`); costo per miliardo di cicli (caso A, caso B, Parendi) rifatto in due modi.
- **Aggiunto dopo i giri 1-4 del revisore esterno:** caso regressione CI (un test per core, con i core dell'host F2
  tolti dal prezzo), il conto sui SoC Rocket grandi con i dati di Parendi, il miglior Verilator sulle tre macchine
  dell'articolo, i primi tetti della fase 2 (`script/tetti_fase2.py`, rifatto in awk).
- **NON verificato:** prezzi di VeriFire, ZeBu, Palladium e quanto spende una startup per la simulazione (non
  pubblici, cercati su Vendr, AWS Marketplace, blog Synopsys); dimensione del mercato (solo un rapporto commerciale);
  quante startup usano Verilator; i 5-40× di GEM. Nessun codice ancora compilato qui (primo passo della fase 2).

**Cosa vendiamo e a chi:** un servizio cloud che fa girare più veloce la simulazione RTL (il progetto di un chip
scritto in SystemVerilog) dentro la CI di chi progetta chip. Cliente: startup di chip (RISC-V, AI) che oggi usano
Verilator, gratis ma lento, e non comprano emulatori da milioni. Ogni numero fuori da questa riga non si conta.

Etichette come in `docs/handoff.md` (tolto il 23/12/2026, si legge con `git show 1060073e:docs/handoff.md`). Calcoli: `lab/rtl-fpga/script/costo.py` (primo modo) e
`lab/rtl-fpga/script/regressione.py`, `lab/rtl-fpga/script/parendi.py`, `lab/rtl-fpga/script/tetti_fase2.py` (primo
modo); `lab/rtl-fpga/script/verifica_awk.sh`, `lab/rtl-fpga/script/parendi_awk.sh`, `lab/rtl-fpga/script/tetti_fase2_awk.sh` (secondo modo); dati e risultati in `lab/rtl-fpga/dati/`. I due
modi danno gli stessi numeri, e la media di Manticore contro Verilator multithread (2,06×) coincide con quella stampata nell'articolo (2,07×).

## 1. Risposta breve

- **Il servizio ha già concorrenti che lo vendono:** VeriFire (SilverLining EDA) fa emulazione su FPGA AWS come
  servizio, più i tre grandi. Per la regola di Mirko è un buon segno. Quanto pagano i clienti non è pubblico:
  **NON VERIFICATO che una startup paghi per questo.**
- **Sui chip grandi il metodo spaziale costa già meno della CPU, con dati pubblicati, ma con test scritti in solo
  Verilog.** Parendi (5.888 piccoli processori su 4 IPU Graphcore) sui SoC Rocket di Chipyard: sul più grande va
  **85×** un core con Verilator e, per una regressione CI, costa **0,52** volte la CPU. Il pareggio arriva intorno ai
  SoC medi (sr9 1,03; lr8 0,84) [calcolo, dati e prezzi dell'articolo, sezione 5bis]. Il vantaggio cresce con la
  dimensione del chip. Limite: Parendi gira solo con un test in Verilog, senza chiamate a programmi C++ (DPI), mentre
  il flusso normale di Chipyard le usa molto [fonte, Parendi sez. 5.3]. Per un cliente vuol dire riscrivere parte dei
  test, come già succede con gli emulatori.
- **Sui chip piccoli e su FPGA è vicino al pareggio.** Manticore (225 processori, FPGA vera) va in media 1,58× il
  miglior Verilator dell'articolo (2,06× il multithread su EPYC). In regressione CI su F2 costa meno della CPU su 2
  design (mm 0,79, mc 0,82) e manca poco su altri 2 (noc 1,44, vta 1,51) (sezione 5).
- **Il "chip messo direttamente sulla FPGA" (il metodo di VeriFire e FireSim):** nella tabella di WaferSim la
  frequenza massima del chip sintetizzato su FPGA è 207-3.826× Verilator a 1 thread, ma è la frequenza dopo il routing
  in Vivado, non una misura di quei prodotti con i loro test. VeriFire dichiara cose diverse in due blog AWS:
  "typically 10x" (2025) e "up to 125 MHz" (2024). Con il dato tipico (10×) il metodo spaziale è già sopra (Parendi
  85× un core su lr10). Confronto vero tra i due metodi: **non ancora fatto.**
- **Verdetto:** sì, si continua, ma non copiando Manticore. Sui SoC grandi (lr10, sr15) Manticore così com'è non
  sta in nessuna F2: servono da 7,8 a 32,2 milioni di istruzioni per ciclo, ne tiene da 0,92 a 13 milioni (sezione 7).
  Un motore nuovo che usa tutta la memoria interna per le istruzioni passa la soglia di costo su 8 FPGA (f2.48xlarge:
  tetto 47 kHz contro soglia 36,7 kHz su lr10) anche con l'efficienza media, ma solo con scaling perfetto e senza
  contare la comunicazione tra FPGA; su 1 FPGA passa solo con l'efficienza del design migliore. È vicino: la fase 2
  deve misurare l'efficienza vera su un SoC grande e il costo della comunicazione.

## 2. Pezzi pubblici (fase 1a)

| Pezzo | Cosa fa | Codice | Stato | Note |
|---|---|---|---|---|
| Manticore (EPFL, ASPLOS 2024) | 225 piccoli processori su FPGA Alveo U200, 475 MHz | github.com/ManticoreRTL, MIT/ISC | ultimo aggiornamento 29/01/2024 [fonte] | solo un clock, "non supporta la maggior parte di SystemVerilog", niente forme d'onda [fonte, sez. 8] |
| WaferSim (Toronto, DATE 2027) | registri su 850.000 core Cerebras WSE-2 | nessun link al codice [fonte] | articolo dell'8/12/2026 | **tutti i risultati vengono dal simulatore del WSE-2, non da hardware vero** [fonte, sez. IV]; design limitati da 48 KB per core |
| Parendi (EPFL) | 5.888 core Graphcore IPU | github.com/epfl-vlsc/parendi, LGPL-3.0 | prototipo | serve un IPU vero; Graphcore è hardware di nicchia |
| FireSim (Berkeley) | chip messo direttamente su FPGA, anche AWS F2 | github.com/firesim/firesim, open source | attivo | concorrente gratuito del "chip su FPGA" |
| GEM (NVIDIA) e Jacquard | simulazione su GPU | github.com/NVlabs/GEM, Apache-2.0 | attivo | dichiara 5-40× sui simulatori CPU [fonte, non verificato] |
| ESSENT, RepCut, GSIM | simulatori CPU più veloci di Verilator | pubblici | non letti a fondo | da guardare in fase 2 |

Nessuno di questi codici è ancora stato compilato qui: è il primo passo della fase 2.

## 3. Quanto pagano e quanti sono i clienti (fase 1b)

- **Concorrente diretto sul nostro stesso canale:** SilverLining EDA vende VeriFire, emulazione su FPGA AWS F1/F2,
  presentata come "il primo Verification-as-a-Service", con "tipicamente 10×" sulla simulazione software [fonte: blog
  AWS HPC, 20/05/2025]. Prezzo non pubblico.
- **I tre grandi:** Synopsys (ZeBu Cloud, licenze VCS a minuti con FlexEDA), Cadence, Siemens tengono circa l'80% del
  mercato della verifica assistita da hardware [fonte: MarketsandMarkets].
- **Dimensione:** verifica assistita da hardware circa **786 milioni $ nel 2025**, stimata 3,26 miliardi nel 2032
  [fonte terza; le sue somme regionali non tornano: 3,05 contro 3,26]. **NON VERIFICATO.**
- **Prezzi:** non pubblici. Unico dato: contratto Synopsys mediano **28.000 $/anno** su 47 acquisti (Vendr), ma non
  dice quali prodotti. **NON VERIFICATO quanto paga una startup per la simulazione.**
- **Quanti clienti:** 80 startup di chip hanno raccolto soldi nel solo terzo trimestre 2026 (8,5 miliardi $)
  [fonte: Semiconductor Engineering]. Non dice quante simulano RTL con Verilator. **NON VERIFICATO.**

## 4. Costo delle FPGA in affitto (fase 1c)

| Istanza | FPGA | $/ora USA (Virginia) | $/ora Francoforte |
|---|---|---|---|
| f2.6xlarge | 1 × AMD VU47P | 1,98 | 2,475 |
| f2.12xlarge | 2 | 3,96 | 4,95 |
| f2.48xlarge | 8 | 15,84 | 19,80 |
| c7i.4xlarge (CPU, 16 vCPU, per Verilator) | nessuna | 0,714 | 0,8148 |

Fonte primaria: listino pubblico AWS letto il 14/12/2026 (`lab/rtl-fpga/dati/prezzi_aws_14-12.txt`). Una prova di un
giorno su f2.6xlarge costa 47,52 $ in USA o 59,40 $ a Francoforte. **Non si affitta niente senza il sì di Mirko.**

## 5. Costo per miliardo di cicli simulati (Manticore, dati del suo articolo)

Ipotesi: le velocità misurate su Alveo U200 e su EPYC 7V73X valgono uguali su F2 e su c7i [non verificabile senza
hardware: è la prova da fare].

**Caso A: un test lungo alla volta** (per esempio far partire un sistema operativo sul chip). Conta il tempo:
Manticore contro il miglior Verilator dell'articolo. `script/costo.py`.

| Design | Manticore / miglior Verilator |
|---|---|
| mm | 5,96× |
| mc | 3,33× |
| noc | 2,77× |
| bc | 2,61× |
| cgra | 2,51× |
| vta | 1,74× |
| blur | 1,40× |
| rv32r (core RISC-V) | 1,36× |
| jpeg | 0,05× |

Media 1,58× (2,06× contro il solo Verilator multithread su EPYC, come nell'articolo). "Miglior Verilator" = il più
veloce tra 1 thread e multithread sulle tre macchine dell'articolo (i7, Xeon, EPYC).

**Caso B: regressione CI, tanti test insieme.** Su CPU ogni test prende un core con Verilator a 1 thread (8 core
fisici per c7i.4xlarge, quindi 0,089 $/ora per test); velocità per core: la migliore delle tre macchine dell'articolo
(prudente, a sfavore della FPGA). f2.6xlarge ha anche 24 vCPU (12 core fisici) [listino AWS]: su quei core girano
altri test Verilator, quindi alla FPGA si addebitano solo 1,98 − 12 × 0,089 = **0,909 $/ora**. Pareggio: la FPGA deve
essere **10,2×** più veloce di un core. `script/regressione.py`, rifatto in `verifica_awk.sh`.

| Design | Manticore / 1 core | FPGA costa quante volte la CPU per test |
|---|---|---|
| mm | 12,93× | **0,79** |
| mc | 12,48× | **0,82** |
| noc | 7,09× | 1,44 |
| vta | 6,73× | 1,51 |
| cgra | 2,77× | 3,67 |
| bc | 2,61× | 3,91 |
| rv32r | 2,02× | 5,03 |
| blur | 1,40× | 7,29 |
| jpeg | 0,05× | 201,89 |

Lettura: con un prototipo del 2023, 2 design su 9 costano già meno e 2 sono a 44-51% dal pareggio. I design lenti su
Manticore sono quelli piccoli o sequenziali (jpeg: "Huffman table lookup is the bottleneck") [fonte].

## 5bis. Chip grandi: Parendi sui SoC Rocket (dati dell'articolo)

Parendi (arXiv 2403.04714, ASPLOS 2025) misura SoC Rocket di Chipyard da circa 200.000 a circa 20 milioni di porte,
con Verilator a 1 thread e multithread su due server, e Parendi su IPU-POD4 (5.888 core). Prezzi dell'articolo:
IPU-POD4 2,13 $/ora (GCore), un core Azure 0,048 $/ora. Pareggio: 44,4× un core. `script/parendi.py`, rifatto in awk.

| SoC | Parendi / miglior Verilator a 1 core | IPU costa quante volte la CPU per test |
|---|---|---|
| sr2 (il più piccolo) | 0,5× | 85,87 |
| sr5 | 16,1× | 2,75 |
| sr9 | 42,9× | 1,03 |
| sr12 | 61,9× | 0,72 |
| sr15 (circa 20 milioni di porte) | 73,7× | 0,60 |
| lr8 | 52,7× | 0,84 |
| lr10 (circa 20 milioni di porte) | 85,0× | **0,52** |

Tabella completa in `lab/rtl-fpga/dati/risultato_parendi.txt`. Il conto usa la velocità del core più veloce
(server ix3 o ae4) con il prezzo di un core Azure Dv4, che l'articolo misura più lento (sr15: 222 Hz contro 430 Hz):
è prudente, a sfavore dell'IPU. Lettura: il metodo "tanti piccoli processori" batte
la CPU anche sul prezzo, proprio sui chip grandi. Limiti: test solo in Verilog, senza DPI ("Parendi supports only a
Verilog test driver"), mentre "Chipyard's default simulation flow heavily uses DPI calls" [fonte, sez. 5.3]; è su IPU
Graphcore, non su FPGA; il compilatore di Manticore non legge i "packed arrays" usati in questi SoC [fonte, Parendi
sez. 7]; il prezzo
GCore è quello citato nell'articolo (2024) e non l'ho ritrovato oggi; Parendi è un prototipo ("non sostituisce
Verilator").

## 6. Cosa potrebbe essere sbagliato

1. Velocità misurate su Alveo U200, EPYC, Xeon e IPU, prezzi di F2 e c7i: lo stesso core non va alla stessa velocità
   su macchine diverse. Da misurare su F2 prima di vendere.
2. Manticore non contiene chip grandi (circa 900.000 istruzioni) [fonte]; Parendi sì, ma su IPU.
3. WaferSim è solo simulato. Contro il miglior Verilator fa 11,2× su un design, che diventa 29,4× con 4 copie dello
   stesso design [fonte]: anche qui il vantaggio cresce con la dimensione.
4. I prezzi di VeriFire e dei grandi non sono pubblici; senza quelli non si sa quanto margine c'è.
5. Tempo di compilazione: sui benchmark piccoli Manticore è più lento (fino a 16 minuti contro meno di 1 di
   Verilator) [fonte]. Su tutti i benchmark di Parendi (minimo e massimo, non lo stesso SoC): Parendi 26 s - 40 min e
   fino a 55 GB, Verilator 3 s - 8 ore e fino a 1.043 GB (Parendi tab. 2) [fonte]; l'articolo dichiara "compiles
   large designs 12× faster". Contro il "chip su FPGA" (VeriFire: 30
   minuti su F2, design non dichiarato) il confronto non c'è.
6. Manticore non legge SystemVerilog vero e ha un solo clock: il compilatore resta il lavoro più grosso.
7. VeriFire: "up to 125 MHz" (blog AWS del 6/11/2024) e "typically 10x" (blog AWS del 20/05/2025). Numeri del
   venditore, in contraddizione tra loro; il confronto vero con il metodo spaziale non c'è.
8. Test in solo Verilog: i numeri di Parendi non valgono per un flusso con testbench C++ o DPI. Da scegliere se il
   prodotto chiede al cliente test sintetizzabili (come gli emulatori) o porta il DPI sull'FPGA.

## 7. Fase 2 proposta (gratis, senza FPGA)

Le misure di Verilator sui SoC grandi sono già pubblicate (Parendi, su server da 28-32 core); rifarle su questa
macchina (4 core, 15 GB) darebbe numeri peggiori, quindi non si rifanno. La domanda aperta è la **capacità della
FPGA**. Parendi tiene lr10 nella memoria interna di 4 IPU (circa 4 × 900 MiB) [fonte]. La VU47P di F2 ha 70,9 Mb di
Block RAM + 270,0 Mb di UltraRAM = 340,9 Mb (42,6 MB) [fonte: guida di selezione AMD UltraScale+], circa 89 volte
meno, più 16 GB di HBM a 460 GB/s [fonte AMD]. È quasi la stessa memoria della FPGA del prototipo Manticore (U200).

**Primi tetti, già calcolati** (`script/tetti_fase2.py`, rifatto in `script/tetti_fase2_awk.sh`; stime d'ordine di
grandezza, ottimiste: niente stato del chip, niente comunicazione tra FPGA, scaling perfetto). Dai 9 design di
Manticore: da 1,71 (design migliore, mc) a 6,29 (media) cicli di un core Manticore per ogni istruzione x86 di
Verilator; ogni istruzione Manticore è da 8 byte ("4096×64 URAM") [fonte]. Core per FPGA: 225 (prototipo) o al
massimo 398, perché ogni core usa 2 URAM ("This limits the total number of cores on the U200 to 398") [fonte, app.
A.7]. La soglia è il pareggio del caso B, ricalcolata per ogni istanza togliendo i core dell'host.

| lr10 | efficienza | soglia | tetto di calcolo | tetto HBM | istruzioni per ciclo | Manticore com'è ne tiene |
|---|---|---|---|---|---|---|
| 1 FPGA, 225 core | media | 4,58 kHz | 3,32 | 2,14 | 32,2 M | 0,92 M |
| 1 FPGA, 225 core | migliore | 4,58 kHz | 12,23 | 16,84 | 8,7 M | 0,92 M |
| 1 FPGA, 398 core | media | 4,58 kHz | 5,87 | 2,14 | 32,2 M | 1,63 M |
| 1 FPGA, 398 core | migliore | 4,58 kHz | 21,63 | 16,84 | 8,7 M | 1,63 M |
| 8 FPGA (f2.48xlarge), 398 core l'una | media | 36,67 kHz | 47,00 | non serve | 32,2 M | 13,04 M |
| 8 FPGA (f2.48xlarge), 398 core l'una | migliore | 36,67 kHz | 173,03 | non serve | 8,7 M | 13,04 M |

sr15 dà lo stesso quadro (`lab/rtl-fpga/dati/risultato_tetti_fase2.txt`). Lettura:
- **Manticore così com'è non basta:** 1 URAM di istruzioni per core non contiene un SoC grande in nessuna
  configurazione (a parte 8 FPGA con l'efficienza migliore).
- **Un motore nuovo** che usa tutta la BRAM e URAM per le istruzioni (42,6 MB per FPGA) e legge il resto dalla HBM:
  su 1 FPGA passa solo con l'efficienza migliore; con l'efficienza media la banda HBM lo ferma a 2,14 kHz. Su 8 FPGA le
  istruzioni stanno tutte dentro (341 MB contro 258 MB) e il tetto è 47 kHz contro una soglia di 36,7: margine del
  28%, che la comunicazione tra FPGA può mangiare.

Come arrivare all'obiettivo, da verificare nei prossimi passi:
1. **efficienza vera su un SoC grande:** la differenza tra 1,71 e 6,29 cicli per istruzione decide tutto. Da stimare
   con il compilatore su un design grande (serve un frontend che legga i packed arrays: quello di Verilator, che
   Parendi usa, oppure yosys-slang);
2. **comunicazione tra le 8 FPGA** di f2.48xlarge: come sono collegate e quanto costa uno scambio per ciclo RTL;
3. **core più piccoli:** togliere il secondo URAM (scratchpad) dove non serve, come propone l'articolo stesso
   ("heterogeneous implementation"), per avere più core e più istruzioni per FPGA;
4. ogni conto con programma salvato e rifatto in un secondo modo; revisione gstack e revisore esterno.
Soglia per passare alla prova vera su F2 (costo da approvare: un giorno su f2.6xlarge 47,52 $, su f2.48xlarge
380,16 $): un progetto di motore che, con l'efficienza misurata e la comunicazione contata, stia sopra la soglia di
costo della sua istanza su lr10 [deciso da Claude, da rivedere].
