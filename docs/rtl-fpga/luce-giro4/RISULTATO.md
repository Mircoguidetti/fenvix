# Luce, giro 4: la velocità di UN test, con prototipi misurati (18/12/2026)

Richiesta: Mirco, 18/12 12:52 UTC ("Sì... iniziamo sull'idea 2"): quarto giro sulla velocità del singolo test su chip
grandi, con lo stesso metodo del giro 3 (idee, controllo "già fatta?", prototipi a 0 €, si chiude quello che non
regge). Poi, 13:35 UTC ("dai il sì anche per la 1"): ripetere l'idea 1 del giro 3 (lotti SIMD) su Rocket a 64 core e
Gemmini con i file salvati in `lab/rtl-fpga/n4-memoria/generati/`. Costo: 0 €. Nessun file del motore, del
compilatore, dell'interprete o di altre fasi cambiato: tutto è in `lab/rtl-fpga/luce-giro4/` e li usa da fuori.

**Cosa vendiamo e a chi** (`PIANO-v4.md`): ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di
chip che usano Verilator. Qui non ci sono numeri di mercato.

Etichette: MISURATO (oggi, da noi), STIMATO (calcolo o modello nostro), RIPORTATO (fonte terza o altro file del repo),
DICHIARATO (venditore).

## Cosa ha verificato / cosa NON ha verificato

- **MISURATO:** VCPL del compilatore della fase 2 (usato da fuori) con latenza L da 14 a 1 su 8 e 16 PicoRV32 e su un
  Rocket a 1 core preso dal Verilog pubblicato da Parendi; il grafo vero del calendario di ogni compilazione; i lotti
  del Rocket a 64 core e di Gemmini 16×16 uguali all'interprete della fase 1 su tutti i registri (Rocket: 79.468
  parole dopo 111 e 311 cicli, due corsie con reset diversi; Gemmini: 13.188 parole dopo 311 cicli); 80 prove casuali
  del generatore nuovo contro l'interprete e 40 con eval in pezzi da 7 nodi e poche uscite (`prova-larghe-pezzi7.txt`); tempi di compilazione e velocità (sezione 5).
- **STIMATO:** il guadagno della corsia veloce (modello sul grafo vero, non un calendario costruito); le frequenze.
- **NON verificato:** che un core con inoltro (latenza 2-4) giri alla stessa frequenza dei core a 14 stadi sulla
  VU47P di F2 (lo dice solo la sintesi, fase 3); il calendario vero con la corsia (serve un calendario nuovo); la
  corsia sul Rocket a 64 core su 8 FPGA (non entra in memoria qui, §4); i lotti su un server da 192 core (§5).

## 1. Cosa limita oggi la velocità di un test

Sui chip che stanno in una FPGA il ciclo simulato è fermato dalla **catena di istruzioni dipendenti**, non dal lavoro:
ogni istruzione aspetta L = 14 cicli il risultato della precedente (contratto `contratti/ISA.md` r. 52 della versione 2, era r. 41; come Manticore).
Dati già nel repo (`fase2/risultati/limite-calendario.txt`, MISURATO): Rocket grande a k 256, cammino 1.335 contro
carico 273; Rocket piccolo a k 64, cammino 1.164 contro carico 342. Con più core il lavoro per core scende, la
catena no: il VCPL resta fermo. Manticore non dice perché ha scelto 14 stadi senza inoltro: dice solo che toglie
"interlocks and scoreboards" e che il compilatore mette le attese (RIPORTATO, [arXiv 2301.09413](https://arxiv.org/pdf/2301.09413)).

## 2. Idee e controllo "già fatta da qualcuno?"

| Idea | Già fatta? | Esito |
| --- | --- | --- |
| Ibrido: chip fermo sintetizzato sulla FPGA, parte cambiata sui nostri processori (era P2 di Fable, `verifica-fable/verdetto-fable.md` r. 58, mai misurata) | **Sì.** Brevetto Synopsys US11853668B1 (priorità 24/09/2018, attivo fino al 2041): parte del progetto su "overlay" (CGRA) e parte direttamente sulla FPGA, collegate, con lo scambio quando la sintesi finisce (RIPORTATO, [Google Patents](https://patents.google.com/patent/US11853668)). Anche Cascade (VMware, ASPLOS 2019) fa partire il codice in software e lo sposta in hardware | **Scartata**: già fatta e brevettata |
| E1. Latenza più corta in tutti i core (inoltro) | Idea di progetto comune (i core RISC-V lo fanno, Lotus usa core a 4 stadi con inoltro) | Misurata (§3): utile, ma è un parametro, non una luce |
| E2. **Corsia veloce**: pochi core con inoltro (latenza 2-4) solo per le istruzioni della catena critica, tutti gli altri core restano a 14 stadi e alla frequenza alta | Non trovata: Manticore, Parendi, Lotus, ASH, RAMP (DATE 2026), Illinium hanno tutti core uguali (RIPORTATO: [Lotus](https://people.csail.mit.edu/sanchez/papers/2026.lotus.isca.pdf) mette "core specializzati piccoli" solo nel lavoro futuro; [ASH](https://people.csail.mit.edu/emer/media/papers/2023.10.micro.ash.pdf) 256 core uguali; [RAMP/CCSS](https://arxiv.org/html/2507.08406v1) core LUT uguali, ASIC simulato; [Illinium](https://courses.grainger.illinois.edu/ece427/fa2026/proposals/illinium.pdf) core uguali). Ricerca su 6 lavori, non su tutta la letteratura | Misurata sul grafo vero (§4) |
| Idea 1 del giro 3 (lotti SIMD) sui chip grandi | Già controllata nel giro 3 (`luce-giro3/RISULTATO.md` §2) | Rifatta su Rocket 64 e Gemmini (§5) |

## 3. E1: latenza più corta in tutti i core (MISURATO, compilatore vero)

I Rocket vengono dal Verilog pubblicato con Parendi (repository `epfl-vlsc/parendi-paperspace-demo`, commit 46cb8a7,
come `n4-memoria/esegui.sh`), convertito senza Maven da `luce-giro4/rocket/prepara_rocket.sh`: involucro con un
clock e un reset, `plusarg_reader` sostituito, convertitore v0 usato da fuori con meno memoria e due passi standard di
CIRCT in più (`converti_leggero.py`). **Approssimazione dichiarata:** i 3 file con reset asincrono preso da logica
(celle AsyncResetReg) diventano a reset sincrono (il convertitore li rifiuta); per il calendario cambia un MUX per
registro in quelle celle. Questi FNX-IR servono solo a misurare il calendario: non sono simulati. Nella sigla di
Parendi "3×3" vuol dire 3 × 3 − 3 = 6 core (`n4-memoria/N4-MEMORIA.md`).

Programma `lab/rtl-fpga/luce-giro4/latenza/sweep_L.py` (compila con L dato e calcola i limiti con le funzioni di
`fase2/analisi/limite_calendario.py`); uscite in `latenza/risultati/`; tabella in `risultati/tabelle.txt` (da
`tabelle.py`). VCPL migliore fra i k provati:

| Chip | L 14 | L 7 | L 4 | L 2 | L 14 / L 4 |
| --- | --- | --- | --- | --- | --- |
| 8 PicoRV32 | 627 | 386 | 294 | 264 | 2,13 |
| 16 PicoRV32 | 659 | 407 | 310 | 305 | 2,13 |
| Rocket piccolo a 1 core (Parendi) | 1.656 | 995 | 796 | 673 | 2,08 |
| Rocket grande a 1 core (Parendi) | 1.626 | 1.070 | 923 | 844 | 1,76 |
| Rocket grande a 6 core (Parendi, rete 3×3) | 3.889 | - | 1.923 | - | 2,02 (solo k 256) |

**Ma la velocità è f / VCPL**, e un core con meno stadi gira più piano. Manticore fa 475 MHz con 14 stadi
(RIPORTATO); il piano conta 250 MHz. Se un core con L 4 arriva a 250 MHz e uno con L 14 a 475 MHz, il guadagno netto
sul Rocket piccolo a 1 core è (250 / 796) / (475 / 1.656) = 1,09 (STIMATO). Quindi E1 conviene solo se il core a 14 stadi non
arriva sopra 250 MHz su F2: è un dato per la fase 3, non una luce.

## 4. E2: corsia veloce (STIMATO dal modello, sul grafo MISURATO)

Programma `lab/rtl-fpga/luce-giro4/corsia/corsia.py`: compila il chip (L 14), prende il grafo del calendario di ogni
FPGA e a passi sceglie i nodi di calcolo da mettere nella corsia: il cammino più lungo quando comanda il cammino,
altrimenti il cammino più lungo che passa per il core che dà il limite `core`. Si ferma quando comanda la corsia
("corsia"), quando il migliore degli ultimi 40 passi non scende sotto il migliore di prima ("piatto"), quando non resta
niente da spostare o dopo 1.500 passi (la colonna "fermata" dice quale; nessuna corsa è arrivata al tetto).
Latenze del modello: Lf per i nodi veloci; `salto` cicli in più su ogni arco di dato fra corsia e core normali; un
invio di un valore veloce lo fa la corsia (inoltro diretto). Ogni valore che passa fra le due parti costa un invio
(un posto di emissione) a chi lo produce; 8 core veloci (nf). Il limite del VCPL è il massimo fra quattro voci:
cammino, carico dei core normali, limite `core` dei core normali (la regola di Jackson di
`fase2/analisi/limite_calendario.py`, un nodo per ciclo per core, con le latenze del modello) e carico della corsia.
A zero nodi veloci il programma ridà cammino, carico e core di `limite_calendario.py` ("controllo ok" in ogni `.log`).

Come leggere i due guadagni:
- **trovato** = VCPL di oggi / limite con l'insieme di nodi veloci trovato. Il limite è ottimista per la corsia (non
  conta la rete, non mette "un nodo per ciclo" sui core veloci, conta Lf anche fra due core veloci diversi), ma il
  passo goloso non trova per forza l'insieme migliore: il trovato non è il tetto del modello. Errori del conteggio
  noti, misurati dai revisori del giro 4 e lasciati come sono perché piccoli: le copie delle parole di stato lette
  dalla corsia non sono contate (a favore della corsia: Rocket piccolo da 557 a 561); alcuni invii sono contati due
  volte e, quando comanda il carico, il passo goloso mira il core del limite `core` invece di quello del carico (a
  sfavore della corsia: Rocket grande k 64 da 905 a 873 mirando il core del carico, circa 870 togliendo anche gli
  invii doppi).
- **prudente** = VCPL di oggi / (limite con la corsia × distacco del calendario vero dal suo limite misurato in E1 a
  L 2 e 4, stesso chip e stesso k). Il distacco è 1,00-1,08 a L 14 ma 1,21-1,74 a L 2-4 sui Rocket ai k della tabella (MISURATO; su tutti i k
  provati il minimo a L 2-4 è 1,12): il
  calendario a lista di oggi, con latenze corte, si allontana dal limite.
Tutti e due sono calcolati da `tabelle.py` dai `.json` (`risultati/tabelle.txt`); la tabella qui sotto è stata
scritta da uno script usa e getta dagli stessi `.json` (non salvato) e riporta le corse con 8 core veloci; la corsa
con 16 è nel testo sotto la tabella e in `tabelle.txt`.

| Chip, k | Lf, salto | VCPL oggi | limite oggi | limite con la corsia | nodi nella corsia | guadagno trovato | guadagno prudente | fermata |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Rocket piccolo a 1 core, k 64 | 2, 2 | 1.656 | 1.534 | 557 | 12% | 2,97 | 1,83-2,10 | corsia |
| Rocket piccolo a 1 core, k 64 | 2, 4 | 1.656 | 1.534 | 562 | 13% | 2,95 | 1,81-2,08 | corsia |
| Rocket piccolo a 1 core, k 64 | 2, 8 | 1.656 | 1.534 | 563 | 12% | 2,94 | 1,81-2,08 | corsia |
| Rocket piccolo a 1 core, k 64 | 4, 2 | 1.656 | 1.534 | 571 | 12% | 2,90 | 1,79-2,05 | corsia |
| Rocket piccolo a 1 core, k 64 | 4, 4 | 1.656 | 1.534 | 575 | 13% | 2,88 | 1,77-2,04 | corsia |
| Rocket grande a 1 core, k 128 | 2, 2 | 1.626 | 1.586 | 635 | 7% | 2,56 | 1,47-1,69 | corsia |
| Rocket grande a 1 core, k 128 | 4, 4 | 1.626 | 1.586 | 663 | 8% | 2,45 | 1,41-1,62 | corsia |
| Rocket grande a 1 core, k 64 | 2, 2 | 1.970 | 1.849 | 905 | 10% | 2,18 | 1,54-1,62 | corsia |
| Rocket grande a 1 core, k 64 | 4, 4 | 1.970 | 1.849 | 912 | 8% | 2,16 | 1,53-1,61 | piatto |
| Rocket grande a 6 core, k 256 | 2, 2 | 3.889 | 3.873 | 1.448 | 3% | 2,69 | 2,22 (E1 solo a L 4) | corsia |
| Rocket grande a 6 core, k 256 | 4, 4 | 3.889 | 3.873 | 1.479 | 2% | 2,63 | 2,17 (E1 solo a L 4) | piatto |
| 16 PicoRV32, k 128 | 2, 2 | 659 | 655 | 390 | 6% | 1,69 | 1,55-1,56 | corsia |
| 16 PicoRV32, k 128 | 4, 4 | 659 | 655 | 393 | 7% | 1,68 | 1,54 | corsia |
| PicoRV32, k 16 | 2, 2 | 658 | 657 | 149 | 42% | 4,42 | non fatta (E1 non misurata) | corsia |
| PicoRV32, k 4 | 2, 2 | 620 | 601 | 226 | 76% | 2,74 | non fatta (E1 non misurata) | corsia |

Con la corsia **i core normali restano a 14 stadi e alla frequenza alta**: il guadagno non si paga in frequenza come
in E1, purché i core veloci tengano la stessa frequenza (NON verificato, vedi sotto). Guadagno STIMATO sui Rocket che
stanno in una FPGA: **trovato 2,2-3,0×, prudente 1,4-2,2×**, con il 2-13% dei nodi nella corsia (Rocket a 1 core:
trovato 2,16-2,97, prudente 1,41-2,10; Rocket a 6 core: trovato 2,63-2,69, prudente 2,17-2,22). Lf e salto contano
poco (Rocket piccolo: da 2,97 con Lf 2 e salto 2 a 2,88 con Lf 4 e salto 4): conta di più quanti nodi la corsia può
prendere. Quasi tutte le corse si fermano perché a un certo punto comanda la corsia, anche se nella riga migliore comanda
quasi sempre il carico o il limite `core`. Con 16 core veloci invece di 8 il trovato sale: Rocket piccolo, Lf 2 e
salto 2, da 2,97 a 3,44 (prudente 2,12-2,44), con il 21% dei nodi nella corsia (STIMATO, `sr1_k64_Lf2_s2_nf16`). Sul PicoRV32 da solo il trovato è 2,7-4,4×, ma lì la corsia prende il 42-76% dei nodi: non è più "pochi
core veloci", è un motore quasi tutto veloce, e vale quello che dice E1 sulla frequenza. Storia dei numeri: giro 1
2,0-2,6× (mancava il limite `core`), giro 2 1,65-1,9× (il passo goloso si fermava troppo presto), giro 3 1,6-2,2×
(scelta dei nodi non mirata al core che frena, invii dei valori veloci fatti passare dal core normale): vedi
"Revisione".

**Punti aperti, ognuno con la sua prova:**
1. *Frequenza del core veloce.* VexRiscv con inoltro fa 224 MHz su Artix-7, il modello più lento (RIPORTATO,
   [README](https://github.com/SpinalHDL/VexRiscv)); la VU47P è UltraScale+, più veloce, ma il numero a 475 MHz non c'è.
   Prova: sintesi del core veloce a 16 bit nella fase 3. Piano B: corsia a 250 MHz con Lf 2 e tutto il motore a
   250 MHz (il piano di oggi), che dà comunque i numeri della tabella.
2. *Calendario vero.* Il modello conta un limite, non costruisce il calendario. Prova: un calendario con latenza per
   core, in un file separato che usa il compilatore da fuori (stesso metodo di `misura_catena.py` del giro 3).
3. *Chip su 8 FPGA.* Il Rocket a 64 core su 8 FPGA non entra nella memoria di questa macchina: la compilazione con
   il grafo è stata fermata dal sistema a 6,6 GB (MISURATO, 18/12, `dmesg`). Lì il ciclo dipende anche dallo scambio
   fra FPGA. Soluzione: `corsia.py` ora analizza ogni FPGA subito e non tiene i grafi; se non basta, la stessa misura
   va su una macchina più grande (spesa: chiede il sì di Mirco).

## 5. Idea 1 (lotti SIMD) su Rocket a 64 core e Gemmini 16×16: **sul Rocket a 64 core batte Verilator**

File: `n4-memoria/generati/` (non modificati), decompressi in `/tmp/gen`, `sha256sum -c` giusto. FNX-IR del Rocket a
64 core dal FIRRTL con il convertitore del repo: sha `cc58e734…`, lo stesso della fase 2 (MISURATO). Gemmini con
`gemmini/converti_gemmini.py` senza mappa delle istanze: sha `4fdde121…` (123.145 operazioni).

**Cosa ho dovuto costruire** (in `lab/rtl-fpga/luce-giro4/lotti_grandi/`, il generatore del giro 3 usato da fuori):
`genera_lotti_pezzi.py` spezza eval in funzioni da 4.000 nodi in file separati (il Rocket ha 1,5 milioni di
operazioni: un file solo non si compila), aggiunge le operazioni larghe che il Rocket usa (moltiplicazione a 73 e 106 bit,
spostamento con segno a 65, 78 e 165 bit, confronti con segno a 65 bit; le divisioni oltre 64 bit sono supportate e
provate, ma il Rocket non le ha) e le scritture di memoria con
operandi presi da registri (fatte prima della copia dei registri). Banchi: `banco_lotti_rocket.cpp` (corsia l con
reset per 8 + l mod 4 cicli, così le corsie non sono uguali) e `banco_vl_rocket.cpp` (Verilator con le sole porte).

**Correttezza (MISURATO):** 40 prove casuali sulle operazioni larghe (`prova_larghe.py`) e le 40 del giro 3 con il
generatore nuovo (`prova_giro3_con_pezzi.py`): tutte uguali all'interprete. Rocket a 64 core: tutte le 79.468 parole
di registro uguali all'interprete dopo 111 cicli (corsia 0) e dopo 311 cicli (corsia 3, reset diverso). Gemmini:
13.188 parole uguali dopo 311 cicli. File in `lotti_grandi/risultati/`.

**Velocità (MISURATO, 5 corse alternate sullo stesso core, `misura.sh`; Verilator 5.054 `-O3`, `-DSYNTHESIS` come in
fase 2, C++ `-O3 -march=native` per tutti e due; Xeon 2,1 GHz, 4 core):**

| Chip | Verilator, 1 test (cicli/s) | Lotti B=8, 16 corsie (cicli × test / s) | **Lotti / Verilator, stesso core** |
| --- | --- | --- | --- |
| Rocket a 64 core | 612-690 | 1.207-1.586 | **1,80-2,39 (mediana 2,24)** |
| Rocket a 64 core, B=4 | 612-690 | 670-835 | 1,10-1,21 |
| Rocket a 64 core, 4 core occupati insieme (`misura_parallelo.sh`) | 2.445-2.569 in tutto | 4.316-4.678 in tutto | **1,69-1,87** |
| Gemmini 16×16 + Rocket | 37.196-44.711 | 17.422-18.414 | 0,40-0,47 |

**Perché vince sul Rocket e perde su Gemmini (giudizio con i dati):** il codice di Verilator del Rocket a 64 core è
22,3 MB, quello di Gemmini 2,4 MB (`size`, MISURATO); la cache L2 di questa CPU è 2 MB per core. Sul Rocket Verilator
legge 22 MB di istruzioni per ogni ciclo di UN test; i lotti ne leggono 33 MB ma per 8 test insieme. È il collo
"front-end" che ARMOR misura su Verilator (76,1% degli slot vuoti, RIPORTATO nel giro 3). Su Gemmini il codice di
Verilator sta quasi in cache e Verilator fa meno lavoro per ciclo del FNX-IR (ottimizza di più): vince Verilator.
Nel giro 3, sui chip piccoli, i lotti erano 0,63-0,88: il risultato cambia con la grandezza del chip, come scritto
nel giro 3 ("rifare su Rocket grande").

**Compilazione (MISURATO, con altre corse sulla macchina, quindi solo indicativa):** Rocket a 64 core, g++ dei lotti
23 minuti di CPU (12 min 50 s con 2 processi) contro 81 minuti di CPU di Verilator (29 min 46 s con 3 processi); in
più per i lotti la conversione dal FIRRTL (5 min) e la generazione (48 s). Gemmini: 2 min 53 s contro 5 min 40 s di CPU.

**Limiti:** le corsie differiscono solo per il momento del reset (il chip ha la ROM dentro: niente programmi
diversi); i cicli misurati sono i primi 1.000-1.500 dopo il reset; la memoria dei lotti è 300 MB per 16 corsie
(Verilator 27 MB): su un server da 192 core la banda della memoria può pesare più che su 4 core (con 4 core occupati
il vantaggio scende da 2,24 a 1,69-1,87). Il revisore esterno del giro 2 ha visto i lotti scendere a 0,95-1,4×
Verilator mentre accanto girava un programma Python da 2,4 GB che usava molta memoria (MISURATO da lui, non salvato
nel repo): il vantaggio è fragile se la macchina è condivisa con lavoro pesante sulla memoria. Gemmini è misurato solo con B=8. B=16 non è misurato sul Rocket (nel giro 3
era sempre peggio di B=8).

**Già fatto da qualcuno?** Il controllo del giro 3 resta: RTLflow fa i lotti su GPU, BatchSim mette insieme cicli, non
test. La sezione 5.2.3 della tesi UCSC ("Batch-Stimulus Transpilation") non l'ho letta intera, ma è nel capitolo
dell'accelerazione su GPU: il titolo della tesi è "High-Performance RTL Simulation: Replication-Aided Partitioning,
Deduplication, and RTL-Native GPU Acceleration" (H. Wang, 2026, RIPORTATO da [eScholarship](https://escholarship.org/uc/item/5gs863q7)).
Sulla CPU con test diversi nelle corsie SIMD non l'ho trovato.

## 6. Risposta: c'è una luce come Olix?

**No, non ancora una luce come Olix**: nessuna delle due idee dà da sola il salto grande di Olix (lotti 1,7-2,4×, corsia 1,4-3,0×, non 10×).
Ma questo giro ha due risultati veri, che il giro 3 non aveva:
1. **Lotti sulla CPU, chip grandi: 1,7-2,4× Verilator sullo stesso core sul Rocket a 64 core (MISURATO, risultati
   uguali all'interprete).** È la prima volta che una nostra idea batte Verilator su un chip grande, a 0 € e senza FPGA.
   Per la regressione dei chip grandi vuol dire circa metà del costo di Verilator sulla stessa CPU (STIMATO, con il
   limite della banda di memoria sopra), contro 0,52-0,79 della catena su F2 (giro 3). Su Gemmini perde (0,44).
2. **Corsia veloce per il singolo test: trovato 2,2-3,0×, prudente 1,4-2,2× (STIMATO sul grafo vero)** sui Rocket
   che stanno in una FPGA, con il 2-13% dei nodi su 8 core veloci e i core normali alla frequenza alta; non l'ho
   trovata in nessun simulatore simile. È un risultato buono: sul Rocket a 6 core anche il prudente supera 2×. Per
   sapere quanto resta davvero serve il calendario vero con la corsia (§7 punto 3): il prudente dice che il
   calendario a lista di oggi, con latenze corte, ne perde una parte, e un calendario migliore per le latenze corte
   è la strada per tenerla.

Supera il test di Olix (pezzi esistenti, messi insieme in un modo che non ho trovato fatto, contro il collo del
leader)? Le combinazioni sì; il salto no. Lo dico come fallimento di questo giro sul "salto", non come una chiusura.

## 7. Prossimo passo (a 0 €, con il piano B)

1. **Lotti più veloci prendendo le ottimizzazioni di Verilator.** Su Gemmini Verilator vince perché ottimizza di più.
   Idea: trasformare il C++ già ottimizzato da Verilator (strumento usato così com'è, il nostro passo viene dopo) in
   codice a corsie SIMD, invece di partire dal FNX-IR. Prova a 0 €: su PicoRV32 e Gemmini, contro Verilator. Piano B:
   le stesse ottimizzazioni (costanti, codice morto, fusioni) sul FNX-IR prima dei lotti.
2. **Lotti con tutti i core di una macchina grande.** Prova gratuita già fatta su 4 core (1,69-1,87); su 192 core
   serve una macchina a pagamento (chiede il sì di Mirco). Piano B gratuito: misurare la banda di memoria usata per
   ciclo e stimare il punto dove satura.
3. **Corsia veloce con il calendario vero:** calendario con latenza per core, in un file che usa il compilatore da
   fuori (stesso metodo del giro 3): dice quanto del guadagno trovato resta con un calendario vero. Poi la frequenza
   con la sintesi nella fase 3. Piano B: corsia a 250 MHz (tutti i numeri della tabella valgono anche lì).

## Revisione

**Giro 1** (skill gstack `review` 1.111.7.0 completa, tutti gli specialisti, eseguita da un'istanza di Claude perché
gli script `~/.claude/skills/gstack/bin` non sono installati: saltati preambolo, log, gate e statistiche; la skill non
ha un secondo modello perché Codex non c'è + revisore esterno nuovo, un'altra istanza di Claude con solo file e
domanda). Esito: **NON PULITO**.
- gstack: 3 CRITICAL. C1 la corsia non conta il limite `core` (per core, regola di Jackson), guadagno gonfiato;
  C2 `genera_file` usato da solo non salva in T gli operandi delle scritture (le prove passavano solo perché ogni
  nodo era un'uscita); C3 `prepara_rocket.sh` esce senza messaggio se nessun file ha il reset asincrono. Più
  informativi: commenti vecchi, misure solo in /tmp, codice morto.
- Revisore esterno: 1 ALTO (lo stesso C1, con i numeri: Rocket piccolo Lf 2 da 2,49 a 1,89), 1 MEDIO (la frase
  "il calendario vero sta fra 1,00 e 1,13 sopra il limite" è falsa: 1,40 e 1,43 nello stesso file), 1 BASSO (la
  forchetta del §6 non diceva su quali chip).
- Correzioni: `corsia.py` conta il limite `core` con le latenze del modello e lo controlla contro
  `limite_calendario.py` a zero nodi veloci (`--controllo`, "controllo ok" in tutte le 15 corse rifatte con
  `corsia/rifai.sh`); tabella del §4 rifatta con guadagno massimo e prudente (`tabelle.py`); frase dell'1,00-1,13
  tolta; forchette del §4 e §6 con i chip. `genera_file` mette da parte le scritture in `f._scritture_vere`, che
  `pezzi()` legge; nuova prova `prova_larghe.py --pezzi 7` (eval in pezzi da 7 nodi in blocchi separati, poche
  uscite): versione vecchia 8 sbagliate su 40, nuova 0 su 40 (MISURATO, `prova-larghe-pezzi7.txt`).
  `prepara_rocket.sh`: `grep || true`. Commenti vecchi corretti (`banco_lotti_rocket.cpp`, `misura.sh`,
  `genera_lotti_pezzi.py`). Non corretti, con il motivo: dimensioni e tempi di compilazione restano in /tmp (rifatti
  e uguali dal revisore gstack; sono numeri di contorno, non del risultato); codice morto in `LARGHE` (innocuo).

**Giro 2** (stessa skill gstack completa, eseguita da un'istanza di Claude come nel giro 1, + revisore esterno nuovo).
- Revisore esterno: **PULITO** (0 critici, 0 alti). 1 MEDIO: la forchetta "1,65-1,9" non includeva la riga 1,50.
  3 BASSI: VCPL dei PicoRV32 scritti male (657 e 601 sono i limiti; i VCPL sono 658 e 620); il "massimo" non è un
  massimo (il tetto è VCPL di oggi / limite, non limite di oggi / limite); il §5 descriveva male le operazioni larghe
  del Rocket (contate sul file: mul a 73 e 106 bit, shrs a 65, 78 e 165, slt/sgt a 65; nessuna divisione oltre 64).
  Ha anche visto i lotti scendere a 0,95-1,4× con un programma pesante accanto (aggiunto ai limiti del §5).
- gstack: **1 CRITICAL**: il passo goloso si fermava quando il cammino scendeva sotto il carico, ma ora comanda spesso
  il limite `core`: i "massimi" erano troppo bassi (prova del revisore: Rocket piccolo da 816 a 738, Rocket grande k 64
  da 1.507 a 1.241 continuando). 4 informativi: gli stessi del revisore esterno, più "16 corse" (sono 15). Ha
  verificato con un calendario ammissibile costruito da sé che il limite `core` è valido.
- Correzioni: `analizza` continua con il cammino che passa per il nodo che tiene alto il limite `core` e si ferma
  quando il limite non scende da 15 passi o comanda la corsia; il massimo ora è VCPL di oggi / limite
  (`guadagno_massimo`); 15 corse rifatte (le due del Rocket a 6 core in parallelo, stessa riga di comando di
  `rifai.sh`), tabella del §4 scritta da un programma dai `.json`; testi del §4, §5, §6 corretti.

**Giro 3** (stessa skill gstack completa, eseguita da un'istanza di Claude, + revisore esterno nuovo).
- Revisore esterno: **PULITO**. 1 MEDIO: gli invii dei valori veloci passavano dal core normale (L + h + 1 in più),
  quindi il "massimo" non era un tetto (prova: Rocket grande k 128 Lf 4 da 913 a 822 senza quel costo).
- gstack: **2 CRITICAL**. C1: il "massimo" non è un massimo: mirando il nodo del core che dà il limite `core` il
  limite scende fino al 19% (Rocket piccolo 738 → 599, PicoRV32 k 4 502 → 270). C2: la fermata dopo 15 passi non
  scattava sui tratti piatti, 10 corse su 15 finivano al tetto di 400 passi (una ancora in discesa: 913 → 872 a 1.200
  passi). Più informativi: la frase "Lf anche fra due core veloci diversi" tolta ma ancora vera; confronti fra Lf da
  ricontrollare.
- Correzioni: classe `Modello` (inoltro diretto degli invii e delle copie di un valore veloce: Lf dal produttore, 0
  verso la corsia, `salto` verso un core normale; contano nel carico della corsia); scelta mirata al core che dà il
  limite `core`; fermata "piatto" sul migliore degli ultimi 40 passi contro quello di prima, tetto 1.500 passi, la
  ragione della fermata scritta in ogni `.json`; il numero si chiama "trovato" (raggiunto dal modello, non un tetto);
  la frase sui core veloci diversi rimessa; 15 corse rifatte con `rifai.sh`; tabella del §4 con la quota di nodi nella
  corsia e la fermata, scritta da un programma.

**Giro 4** (stessa skill gstack completa, eseguita da un'istanza di Claude, + revisore esterno nuovo).
- Revisore esterno: **PULITO**. 2 BASSI: copie dello stato lette dalla corsia non contate (557 → 561, trovato 2,97 →
  2,95); forchetta del distacco da riferire ai k della tabella (minimo su tutti i k 1,12).
- gstack: **0 CRITICAL**, 6 informativi: quando comanda il carico il passo goloso mira il core sbagliato (a sfavore
  della corsia, fino a 905 → 873); invii contati due volte (a sfavore, fino a 7 cicli); "11 corse" erano 10; "fra 2
  e 3×" non vale per i lotti (1,7-2,4); "quasi tutte le corse si fermano perché comanda la corsia" vale per la
  fermata, non per la riga migliore, e la prova con 16 core veloci si poteva fare (fatta: 3,44); nessun test sulle
  regole d'inoltro. Ha verificato i limiti con un calendario a lista costruito da sé (mai sotto il limite).
- Correzioni: testi corretti; corsa con 16 core veloci aggiunta a `rifai.sh` e alla tabella dei risultati; gli errori
  del conteggio scritti nel §4 con il loro peso. Non corretti, con il motivo: i due errori a sfavore della corsia e le
  copie dello stato (insieme spostano il trovato di pochi per cento e non cambiano nessuna conclusione); il test delle
  regole d'inoltro va con il calendario vero della corsia (§7 punto 3), che le userà.

**Giro 5** (stessa skill gstack completa, eseguita da un'istanza di Claude, + revisore esterno nuovo, sulle correzioni
del giro 4). Revisore esterno: **PULITO**, 1 BASSO (l'intestazione di `tabelle.txt` diceva "nf = 8" anche sopra la
corsa con 16). gstack: **0 CRITICAL**, 4 informativi: la stessa intestazione; il docstring di `corsia.py` diceva "nessun
calendario scende sotto il limite" senza l'eccezione degli invii doppi (fino a 2 cicli per tipo sui passi della
corsa; tolti tutti e rifatta la corsa, la riga migliore scende di 4-7 cicli: Rocket piccolo 557 → 550); la tabella del §4 non è scritta da un programma salvato e non ha la corsa con 16 core
veloci; "fino a 905 → 873" vale per il solo core mirato (circa 870 togliendo anche gli invii doppi). Correzioni: tutte
e quattro fatte nel testo (nessun numero dei risultati cambia); riletta da un revisore nuovo (sotto).

**Rilettura delle correzioni del giro 5** (skill gstack completa + revisore esterno nuovo). Revisore esterno:
**PULITO**, nessun rilievo (ha rifatto 905 → 873 → 870). gstack: **0 CRITICAL**, 1 informativo: la frase "fino a 2
cicli, la riga migliore non cambia" vale per un solo tipo di invio doppio; tolti tutti e rifatta la corsa la riga
migliore scende di 4-7 cicli (Rocket piccolo 557 → 550, trovato 2,97 → 3,01, misurato dal revisore). Corretta la frase
con i suoi numeri; nessun numero dei risultati cambia. Esito finale: pulito (zero critici e zero alti provati).
