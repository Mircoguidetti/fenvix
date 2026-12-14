# Piano simulatore di chip su FPGA

Dec 14, 2026 · @Mirco Guidetti

## Sintesi

Il piano porta in 8 fasi (0-6, con il passo 3a), circa 20,5 settimane (STIMATO, senza contare le alternative), a un servizio che simula chip RTL su FPGA affittate più veloce del miglior Verilator multithread. Le fasi 0, 1 e 2 costano 0 €; le fasi 3-6 costano circa 1.548 € con IVA (STIMATO), con un tetto bloccato totale di 3.256,24 € (caso peggiore, alternative comprese). Nessuna fase parte e nessun euro si spende senza il sì di Mirco al passo preciso.

**Cosa vendiamo e a chi:** ore di simulazione RTL (Verilog/SystemVerilog) più veloci di Verilator, dentro la CI, a startup di chip (RISC-V, AI) che usano Verilator e non comprano emulatori. Nessun colloquio con clienti finché il prodotto non è pronto.

**Obiettivo misurabile:** sul SoC Rocket grande di riferimento (lr10) almeno 3× il miglior Verilator multithread, cioè 27,8 kHz (RIPORTATO da Parendi tab. 3, conto in `lab/rtl-fpga/script/tetti_fase2.py`).

**Regole:** prima gratis, AWS solo quando un passo è dimostrato impossibile gratis e spiegato; ogni numero ha un'etichetta (MISURATO, STIMATO, DICHIARATO, RIPORTATO); ogni fase passa da gstack e dal revisore esterno prima di dirsi finita.

**Cosa cambia rispetto al piano precedente (`docs/rtl-fpga/PIANO.md`):** Parendi esce dalla catena (solo confronto); gli strumenti esterni si usano senza modificarli, attraverso un formato nostro; la comunicazione tra le 8 FPGA passa dalla memoria dell'host (confermato da AWS, issue 819), quindi la fase 4 è riprogettata su questo.

## Cosa costruiamo noi e cosa usiamo da fuori

Costruiamo il compilatore, il motore su FPGA, il runtime e il servizio. Gli strumenti esterni si usano così come sono: il loro risultato viene convertito in un formato nostro ("FNX-IR", testo semplice versionato nel repo) e da lì lavora solo codice nostro.

| Pezzo | Noi o da fuori | Uso | Licenza |
| --- | --- | --- | --- |
| circt-verilog (slang) | da fuori, non modificato | legge il SystemVerilog del cliente e produce IR CIRCT, che un nostro convertitore traduce in FNX-IR | Apache-2.0 con eccezione LLVM (RIPORTATO) |
| Verilator | da fuori, non modificato | riferimento: stesso risultato ciclo per ciclo e velocità da battere | LGPL-3.0 / Artistic-2.0 (RIPORTATO) |
| KaHyPar (o METIS) | da fuori, non modificato | divide il grafo del chip in pezzi, input/output in file | MIT (RIPORTATO) |
| Kit AWS F2 (shell, AMI FPGA, Vivado) | da fuori, non modificato | sintesi e caricamento dell'immagine FPGA | AMI "free-to-use" (RIPORTATO); licenza Vivado per VU47P NON VERIFICATA |
| Chip di prova: PicoRV32, Rocket piccolo/medio | da fuori, non modificati | design di riferimento | open source |
| Convertitore IR CIRCT → FNX-IR | noi | formato nostro | - |
| Compilatore (assegna i pezzi ai core, genera istruzioni, programma gli scambi) | noi | cuore del prodotto | - |
| Modello software del motore (C++, ciclo per ciclo) | noi | primo numero gratis in fase 2 | - |
| Core e griglia in RTL per la VU47P | noi | il motore | - |
| Runtime host (carica, avvia, scambia i dati tra FPGA via memoria host) | noi | fase 3-4 | - |
| Servizio (riga di comando, azione CI, conteggio ore) | noi | fase 6 | - |
| Parendi | solo confronto | i suoi numeri pubblicati sono il termine di paragone; non entra nella catena | - |

Perché non Parendi come base: è un Verilator modificato e legato all'SDK Graphcore; la regola "strumenti esterni mai modificati" lo esclude, e circt-verilog fa la stessa lettura senza modifiche.

## Concorrenti

Tutti i numeri della tabella sono RIPORTATI dagli articoli e dai repository (memo di verifica). Il concorrente più pericoloso è GEM: stesso cliente, gratis, su GPU che tutti hanno. Il nostro vantaggio da dimostrare in fase 4: compilazione in minuti (non ore di sintesi a ogni modifica, come FireSim) e chip più grandi di una FPGA (che Manticore non regge). Fonti: memo `docs/memos/rtl-fpga-verifica-14-12.md`, non rifatte.

| Concorrente | Metodo | Numeri | Licenza e stato | Punto debole per il cliente |
| --- | --- | --- | --- | --- |
| GEM (NVIDIA) | simulazione RTL su GPU | 5-40× sui simulatori CPU (DICHIARATO, non verificato) | Apache-2.0, github.com/NVlabs/GEM, attivo | numeri non riprodotti da noi; da mettere accanto al nostro in fase 4 sugli stessi design |
| FireSim (Berkeley) | chip messo direttamente sulla FPGA, anche AWS F2 | molto veloce dopo la sintesi | open source, attivo | ore di sintesi a ogni modifica del chip; adatto a chi fa architettura, meno alla CI |
| Manticore (EPFL) | 225 piccoli core su FPGA, compilatore statico | 1,58× il miglior Verilator di media su benchmark piccoli (RIPORTATO) | MIT, ultimo aggiornamento 29/01/2024 | non contiene SoC grandi (max 398 core per FPGA), un solo clock |
| Parendi (EPFL), solo confronto | 5.888 core su IPU Graphcore | lr10: 4,13× il miglior Verilator multithread (RIPORTATO) | LGPL-3.0 | hardware Graphcore; è il numero da battere, non un pezzo nostro |

Altri già nel memo: VeriFire (SilverLining EDA, emulazione su FPGA AWS a servizio) e i tre emulatori grandi (ZeBu, Palladium, Veloce, prezzi non pubblici).

## Vincolo F2: le 8 FPGA si parlano solo tramite la memoria dell'host

Su f2.48xlarge non esiste un collegamento diretto supportato tra le FPGA: ogni scambio passa dalla memoria della CPU. Fonte: [aws/aws-fpga issue 819](https://github.com/aws/aws-fpga/issues/819) ("FPGA-to-FPGA connectivity on F2", 28/10/2026). Risposta di AWS (contributor TrahStevAmz): "There isn't a direct FPGA-to-FPGA (card-to-card) data path exposed to custom logic on F2", si consiglia "to stage it through host memory"; i collegamenti visti tra le 8 FPGA "are not supported by AWS on F2. Designs should not rely on those links." (RIPORTATO, letto oggi).

Cosa vuol dire per il piano (conti in `lab/rtl-fpga/script/soglia_fase3.py`, piano v2, rifatti in awk):

- Per il 3× su lr10 ogni ciclo RTL ha 35,96 µs. Con il tetto di calcolo di 47 kHz (efficienza media) il calcolo usa 21,28 µs e allo scambio restano 14,68 µs (STIMATO).
- Il tempo di uno scambio FPGA → memoria host → FPGA su F2 non è pubblicato: si misura nel passo 3a, prima di spendere per la fase 4. Riferimento più vicino: lettura DMA da 64 byte in 0,5-1,2 µs (RIPORTATO, piano v2).
- Il traguardo di efficienza del compilatore dipende dallo scambio: ≤ 4,81 con 2 µs, ≤ 4,61 con 5 µs, ≤ 4,22 con 10 µs, a 250 MHz (STIMATO, tabella del piano v2). 5 dei 9 benchmark di Manticore stanno già sotto 4,81 (RIPORTATO); sono benchmark piccoli, non lr10, quindi "obiettivo vicino" è STIMATO e lo decide la misura della fase 2.

## Prezzi dal listino ufficiale AWS

I prezzi vengono dalla Price List API ufficiale (file `offers/v1.0/aws/AmazonEC2/current/us-east-1/index.csv`, versione 20261211174825, on-demand Linux, tenancy condivisa), salvati in `lab/rtl-fpga/dati/listino-14-12/prezzi_price_list_api.csv` (MISURATO, letto oggi). Euro = dollari ÷ 1,0855 (cambio BCE del 10/12/2026 pubblicato da Banca d'Italia, RIPORTATO; sostituisce l'1,0820 del piano v2) × 1,22 (IVA).

| Istanza | Uso | $/ora | €/ora con IVA |
| --- | --- | --- | --- |
| m7i.4xlarge (16 vCPU, 64 GiB) | sintesi Vivado | 0,8064 | 0,91 |
| r7i.8xlarge (32 vCPU, 256 GiB) | compilare il SoC grande | 2,1168 | 2,38 |
| f2.6xlarge (1 FPGA) | prove su 1 FPGA | 1,98 | 2,23 |
| f2.48xlarge (8 FPGA) | prove su 8 FPGA | 15,84 | 17,80 |

f2.12xlarge (2 FPGA), usata solo in un'alternativa della fase 3a: 3,96 $/h, 4,45 €/h con IVA (RIPORTATO dal listino letto il 14/12, `lab/rtl-fpga/dati/prezzi_aws_14-12.txt`).

Francoforte costa di più (f2.48xlarge 19,80 $/h, RIPORTATO dal listino del 14/12): il piano usa solo us-east-1.

**Costo stimato e tetto bloccato per fase.** Costo stimato = ore centrali × prezzo (STIMATO). Tetto = caso peggiore del piano v2 (ore massime, disco gp3, IPv4, S3), convertito in euro; la riserva è invece la somma delle voci a pagamento delle catene di alternative, solo ore di istanza. Costi e tetti calcolati in `lab/rtl-fpga/script/costi_piano_eur.py`, rifatti in `costi_piano_eur_awk.sh`: stesso risultato.

| Fase | Costo stimato (€ con IVA) | Tetto bloccato (€ con IVA) |
| --- | --- | --- |
| 0, 1, 2 | 0 | 0 (la voce E della fase 1 si paga dalla riserva) |
| 3a (prima spesa) | 73,93 | 80,00 (73,93 arrotondato ai 10 € sopra, STIMATO; dentro quello della fase 3) |
| 3 (con 3a) | 370,59 | 619,94 |
| 4 (con 60 h di r7i.8xlarge per il SoC grande) | 821,84 | 1.251,98 |
| 5 | 178,03 | 278,84 |
| 6 | 178,03 | 285,66 |
| Riserva per le catene di alternative (somma delle voci a pagamento) | 0 | 804,32 |
| S3, 12 mesi | - | 15,51 |
| **Totale** | **1.548,48** | **3.256,24** |

I totali sono sommati prima di arrotondare: la somma delle cifre scritte può differire di 1 centesimo.

Il tetto si chiude da solo con quattro protezioni (piano v2): spegnimento automatico dall'interno della macchina; allarme CloudWatch che la termina dopo le ore previste; script nel repo che vieta l'accensione se speso + ore × prezzo supera il tetto della fase; budget AWS con azione al 100% che vieta nuove macchine (aggiornato una volta al giorno: è l'ultima rete). Account, chiavi, budget e quota F2 chiedono il sì di Mirco. I crediti gratuiti (AWS Activate) abbassano la spesa ma non l'IVA (STIMATO).

## Le fasi

Totale circa 20,5 settimane di calendario, lavorando anche nel fine settimana come nel piano v2 (STIMATO), di più se servono le alternative: ogni fase ha una catena B, C, D... con costo e tempo, dalla meno cara alla più cara, e fermarsi è possibile solo dopo 4 mesi bloccati in fase 3 o 4 (regola di Mirko, fine sezione). Le durate sono ricavate lavoro per lavoro dal piano v2 (base: ritmo misurato di Claude nel repo, da 1 a 13 ore per esperimento completo; sintesi della VU47P da 6-16 ore l'una, STIMATO). Se una fase finisce molto prima o molto dopo, si rivede il lavoro da capo.

### Fase 0. Crediti gratuiti e quota F2 (1 giorno, 0 €)

- **Alla fine esiste:** l'elenco dei crediti gratuiti possibili (AWS Activate e simili) con i requisiti; la domanda di quota F2 pronta, da inviare solo con il sì di Mirco (l'attesa della quota corre in parallelo alle fasi 1-2).
- **Durata:** mezza giornata di lettura dei requisiti, mezza per le richieste e la revisione.
- **Se non passa, catena dal meno caro al più caro:**
  - B: crediti per nuovi account AWS (100-200 $, RIPORTATO dal piano v2), +0,5 g, 0 €;
  - C: altri programmi startup che danno crediti AWS, +1 g, 0 €;
  - D: si procede senza crediti, con i tetti di questo piano (che non contano crediti), +0 g;
  - questa fase non ha un'ultima voce "fermarsi": non blocca nulla.

### Fase 1. Banco di prova (10 giorni, 0 €, questa macchina: 4 core, 15 GB)

- **Obiettivo:** PicoRV32, Rocket piccolo e il Rocket più grande che sta in 15 GB, letti da circt-verilog/firtool non modificati, convertiti in FNX-IR, divisi in pezzi dal nostro divisore, con lo stesso risultato di Verilator ciclo per ciclo (hash dello stato a ogni ciclo).
- **Durata:** strumenti con versioni fissate e controllo della licenza Vivado per la VU47P (1 g); PicoRV32 di riferimento (1 g); convertitore IR → FNX-IR (1 g); divisore v0 (1 g); Chipyard per generare Rocket, la parte lenta per Java/sbt (2 g); Rocket piccolo diviso (1 g); Rocket grande e numeri per la fase 2 (1 g); gstack e revisore esterno (2 g).
- **Costo:** 0 €. Tetto 0 €.
- **Se non passa, catena dal meno caro al più caro:**
  - B: firtool (CIRCT, non modificato) per i chip in Chisel, +2 g, 0 €;
  - C: Yosys non modificato scrive una netlist, nostro lettore verso FNX-IR, +1-2 settimane, 0 €;
  - D: fase 2 sui soli chip che passano (PicoRV32 e Rocket medio), il Rocket grande si aggiunge in fase 4, +0 g, 0 €;
  - E: se manca solo memoria per il Rocket grande, 10 h di r7i.8xlarge (23,79 €, STIMATO), solo con il sì di Mirko e il motivo scritto, +1 g;
  - F: ultima voce: si continua con la catena, anche oltre i 4 mesi (regola sotto).

### Fase 2. Compilatore e modello software: primo numero (4 settimane: 3,6 di lavori + 2 giorni di margine, 0 €)

- **Obiettivo:** compilatore nostro e modello C++ del motore ciclo per ciclo; stesso risultato di Verilator sui 3 chip; primo numero: efficienza del compilatore (traguardo ≤ 4,8 cicli del core per istruzione x86) e velocità stimata su 1 e 8 FPGA con scambio di 0-10 µs e clock 250-500 MHz.
- **Durata:** insieme di istruzioni del core (2 g); generatore di istruzioni (1 sett.); programma degli scambi tra core e tra FPGA via memoria host (1 sett.); modello C++ (3 g); confronto con Verilator (3 g); numeri, gstack, revisore (3 g).
- **Costo:** 0 €. Tetto 0 €. Il SoC grande si compila in fase 4 (ore già contate lì).
- **Se non passa (stima sotto 3×), catena dal meno caro al più caro:**
  - B: rifare il conto con i clock extra della shell (375-500 MHz): l'efficienza ammessa sale da 4,81 a 6,20 (STIMATO, tabella del piano v2), +1 g, 0 €;
  - C: ottimizzare il compilatore (meno istruzioni per ciclo, ordine migliore), +2 settimane, 0 €;
  - D: copiare un po' di logica nei pezzi per avere un solo scambio piccolo per ciclo (metodo RepCut, ASPLOS 2023: 3,81% di logica copiata su un SoC grande, RIPORTATO), +2-3 settimane, 0 €;
  - E: obiettivo sui SoC medi su 1 FPGA e sulla regressione (costo per test), +0 settimane, 0 €, cambia l'obiettivo di vendita: decisione di Mirko;
  - F: ultima voce: si continua con la catena, anche oltre i 4 mesi (regola sotto). Il ripiego su GPU del piano v2 è tolto: è un'altra idea e serve il via di Mirko.

### Fase 3a. Misura dello scambio tra le 8 FPGA (1 settimana, primo passo a pagamento)

- **Obiettivo:** tempo misurato di uno scambio FPGA → memoria host → FPGA fra tutte e 8 (anche tra i due socket), con un piccolo circuito di misura nostro. È il dato che manca (issue 819).
- **Durata:** account, protezioni di spesa e circuito (2 g); 2 sintesi brevi e immagine AFI (1 g); misura e rapporto (2 g); revisione (2 g).
- **Perché non gratis:** serve una f2.48xlarge vera; nessuna offerta gratuita di 8 FPGA collegate a un host è stata trovata.
- **Costo e tetto:** 73,93 € stimato (2 sintesi brevi + 4 h di f2.48xlarge); tetto bloccato proprio di 80 €, dentro quello della fase 3.
- **Se non passa (scambio troppo lento), catena dal meno caro al più caro (a parità di costo, dalla più breve):**
  - B: regressione con 8 test in parallelo, uno per FPGA, senza scambi (vedi fase 4), +0 settimane, 0 €;
  - C: usare solo le 4 FPGA dello stesso socket (ogni socket è collegato a 4 FPGA, RIPORTATO dalla guida AWS F2): si misura nella stessa sessione, +2 g, 0 € in più;
  - D: scambiare solo i segnali che cambiano, compressi, un solo DMA per FPGA per ciclo, +2 settimane, 0 €;
  - E: Open Cloud Testbed (FPGA collegate in rete), 0 € se l'accesso viene concesso, +3-4 settimane;
  - F: f2.12xlarge con 2 FPGA, 4 h di misura 17,80 € (STIMATO, nella riserva), +1 settimana;
  - G: ultima voce: si continua con la catena fino ai 4 mesi (regola sotto).

### Fase 3. Core in RTL su 1 FPGA (5 settimane)

- **Obiettivo:** core del motore in RTL per la VU47P; PicoRV32 e Rocket piccolo sulla FPGA con lo stesso risultato di Verilator; numero di core e frequenza dentro il traguardo calcolato da `soglia_fase3.py` con efficienza e scambio misurati.
- **Durata:** core e prove con Verilator a 0 € (1,5 sett.); 30 sintesi in 3 macchine parallele (STIMATO), AFI comprese (2 sett.); prove su 1 FPGA (1 sett.); revisione (2-3 g).
- **Perché non gratis:** sintesi per VU47P e FPGA vera. Prima si prova tutto in simulazione a 0 € La licenza Vivado per la VU47P (NON VERIFICATA) si controlla già in fase 1, a 0 €.
- **Costo:** 370,59 € stimato (3a compreso). **Tetto bloccato: 619,94 €.**
- **Se non passa, catena dal meno caro al più caro (spese nella riserva; solo ore di istanza, le prove su FPGA restano nelle ore della fase):**
  - B: meno core e obiettivo sui SoC medi su 1 FPGA, +1 settimana, 0 € in più;
  - C: core su un clock extra della shell, fino a 450-500 MHz (RIPORTATO, guida F2 Clock Recipes), 5 sintesi da 12 h (STIMATO) 54,38 €, +1 settimana;
  - D: istruzioni in parte nella HBM (460 GB/s per FPGA, RIPORTATO), 5 sintesi da 12 h 54,38 €, +2 settimane;
  - E: core che usa meno memoria (registri in LUT), 10 sintesi da 12 h 108,76 €, +1-2 settimane;
  - F: ultima voce: dopo 4 mesi di lavoro, bloccati qui, fermarsi è possibile e lo decide Mirko; prima si continua.

### Fase 4. 8 FPGA e SoC grande: numero vero (4 settimane)

- **Obiettivo:** lr10 sulle 8 FPGA, scambi via memoria host; numero vero contro il miglior Verilator multithread (traguardo 3× = 27,8 kHz) e accanto ai numeri pubblicati di GEM e Parendi.
- **Durata:** runtime per 8 FPGA con scambio via host (1,5 sett.); SoC grande compilato su r7i.8xlarge (2 g); 20 sintesi in 4 macchine parallele (1 sett.); misura e confronto (1 sett.).
- **Costo:** 821,84 € stimato (60 h di r7i.8xlarge comprese). Perché non gratis: servono 8 FPGA vere e una macchina da 256 GiB per il SoC grande (questa ne ha 15). **Tetto bloccato: 1.251,98 €.**
- **Se non passa (sotto 3×), catena dal meno caro al più caro:**
  - B: regressione con 8 test in parallelo, uno per FPGA, senza scambi: si misura con le ore già previste, +0 settimane;
  - C: SoC medi su 1 FPGA, +0 settimane, nessuna spesa in più;
  - D: solo le 4 FPGA dello stesso socket per il SoC grande, +1 settimana, dentro le ore della fase;
  - E: un risultato vicino (2-3×) è già buono: si mostra così e si lavora sul compilatore per arrivare a 3×, 15 h di f2.48xlarge per rimisurare 267,04 € nella riserva, +2-3 settimane;
  - F: ultima voce: dopo 4 mesi di lavoro, bloccati qui, fermarsi è possibile e lo decide Mirko; prima si continua.

### Fase 5. Testbench veri (3 settimane)

- **Obiettivo:** $display, $finish, memorie da file, primo sottoinsieme di DPI; riscv-tests e un benchmark sul SoC grande da riga di comando.
- **Durata:** primitive di testbench (1 sett.); riscv-tests e benchmark (1 sett.); DPI e revisione (1 sett.).
- **Costo:** 178,03 € stimato. **Tetto bloccato: 278,84 €.**
  - **Perché non gratis:** le primitive si scrivono e si provano a 0 € nel modello software; le ore AWS servono solo per la prova finale sul SoC grande in FPGA.
- **Se non passa (testbench con DPI o C++), catena dal meno caro al più caro:**
  - B: prima versione solo per test sintetizzabili, come Parendi, +0 settimane, 0 €;
  - C: nostro traduttore delle chiamate DPI semplici in Verilog sintetizzabile, +2 settimane, 0 €;
  - D: la parte C++/DPI gira sulla CPU e parla con le FPGA come i "bridge" di FireSim, 45 h di f2.6xlarge 100,14 € nella riserva, +3 settimane;
  - E: ultima voce: il prodotto non si ferma per i testbench; si spedisce con il punto B e si continua.

### Fase 6. Prodotto pronto da mostrare (2 settimane)

- **Obiettivo:** riga di comando, azione CI, pagina con i numeri; un estraneo carica un design pubblico e ottiene risultato e tempo. Solo dopo si parla con i clienti.
- **Durata:** riga di comando e azione CI (1 sett.); pagina, prova con design pubblico, revisione (1 sett.).
- **Costo:** 178,03 € stimato. **Tetto bloccato: 285,66 €.**
  - **Perché non gratis:** riga di comando e CI si fanno a 0 €; le 10 h di f2.48xlarge servono solo per la prova di un estraneo sulla FPGA vera.
- **Se non passa, catena dal meno caro al più caro:**
  - B: demo con design pubblici preparati prima (PicoRV32, Rocket, BOOM), +3 g, dentro il tetto della fase;
  - C: +2 settimane per correggere i casi che falliscono, 10 h di f2.48xlarge 178,03 € nella riserva;
  - D: ultima voce: il prodotto non si ferma qui; si torna a B con un altro design pubblico.

**Regola di Mirko sui 4 mesi.** Il prodotto non si ferma prima di 4 mesi di lavoro. Se una fase si blocca prima, si continua a provare le alternative della sua catena (e si riparte dall'inizio della catena con le misure nuove) fino ai 4 mesi. Fermarsi è possibile solo dopo 4 mesi, bloccati in fase 3 o 4, e lo decide Mirko. Se a 4 mesi siamo ancora in fase 1 o 2, non ci si ferma: si continua e si dice a Mirko dove siamo, con i numeri e il motivo del ritardo. In fase 5 o 6 il prodotto non si ferma: il numero vero esiste già. Ogni spesa resta soggetta al suo sì. Con le durate del piano la fase 4 finisce verso la settimana 15-16 (STIMATO), circa 2 settimane prima dei 4 mesi (17,4 settimane): il numero vero arriva prima della scadenza.

## Revisione gstack e revisore esterno

Il piano è passato da gstack (plan-ceo-review e plan-eng-review, modo HOLD SCOPE, letti dal codice di gstack) e da 3 giri di revisore esterno (un'altra istanza di Claude con solo il doc, i file e la domanda). Rilievi CRITICO/ALTO per giro: gstack 0/1; giro 1 0/2; giro 2 0/0; giro 3 0/0; giro 4 0/0.

| Giro | Rilievi principali | Esito |
| --- | --- | --- |
| gstack | mancava "perché non gratis" nelle fasi 4-6; due definizioni di tetto; 3a senza tetto proprio; "obiettivo vicino" senza etichetta; licenza Vivado da controllare prima | corretti tutti |
| Revisore, giro 1 | costo della fase 3 senza il passo 3a; ore r7i.8xlarge della fase 4 fuori dal costo; tetti senza secondo calcolo; caso peggiore e riserva copiati dal piano v2 | corretti tutti |
| Revisore, giro 2 | riserva non ricavata dalle catene; metodi diversi nelle voci della fase 3; regola dei 4 mesi incompleta; catene non in ordine di costo | corretti tutti |
| Revisore, giro 3 | arrotondamento di 1 centesimo; prezzo f2.12xlarge mancante; ultima voce delle fasi 1-2; durata della fase 2 | corretti, non riletti |

Giro 4 (revisore nuovo, lettura completa da capo): 0 CRITICO, 0 ALTO, 1 MEDIO (le fasi sono 8 con il passo 3a, non 6) e 4 BASSO (etichette mancanti, lettere delle voci nello script, 4 mesi = 17,4 settimane). Corretti, non riletti. Il cambio 1,0855 è RIPORTATO e non ricontrollato dal revisore.

Decisioni prese da Claude ai punti di approvazione, da rivedere: frontend circt-verilog invece di Parendi; ripiego su GPU tolto (è un'altra idea); tetti dal caso peggiore del piano v2.

## Fonti

- [aws/aws-fpga issue 819](https://github.com/aws/aws-fpga/issues/819), letto il 14/12/2026.
- Price List API AWS, us-east-1, versione 20261211174825: `lab/rtl-fpga/dati/listino-14-12/prezzi_price_list_api.csv`.
- [Cambi di riferimento Banca d'Italia, 10/12/2026](https://www.bancaditalia.it/compiti/operazioni-cambi/cambio/cambi_rif_20261210).
- Memo di verifica `docs/memos/rtl-fpga-verifica-14-12.md` e piano v2 (commit 0c58f84): ricerche già nel repository, non rifatte.
