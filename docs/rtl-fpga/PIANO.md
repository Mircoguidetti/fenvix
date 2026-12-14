# Piano di costruzione: simulatore di chip "spaziale" su FPGA affittate (versione 2, 14-15/12/2026)

## Cosa ha verificato / cosa è stato cercato senza risposta pubblica

- **Verificato** (dettagli, citazioni e link in `docs/rtl-fpga/VERIFICHE-PIANO.md`):
  - velocità di Manticore, Parendi e WaferSim dalle tabelle degli articoli (memo `docs/memos/rtl-fpga-verifica-14-12.md`);
  - prezzi dal listino ufficiale AWS (Price List Bulk API, versione dell'11/12/2026, letto il 14/12/2026);
  - **le 8 FPGA di f2.48xlarge non hanno un collegamento diretto supportato**: ogni scambio passa dalla memoria
    della CPU (risposta AWS su re:Post; risposta su GitHub aws/aws-fpga, issue 819);
  - l'AMI per sviluppatori FPGA ha licenze Vivado complete per la XCVU47P, gratis su EC2 (ingegnere AWS F2 su re:Post);
    la VU47P non è nel livello gratuito di Vivado fuori da AWS (guida AMD UG973): la sintesi si fa solo su EC2;
  - nel listino EC2 non c'è nessun prezzo per creare un'AFI; AWS Budgets aggiorna la spesa almeno una volta al giorno;
  - IVA AWS per l'Italia 22% con o senza partita IVA (tabella AWS EMEA); cambio 1,0820 $/€ (Banca d'Italia, 11/12/2026);
  - IPv4 pubblico 0,005 $/h (blog AWS); dominio .com su Route 53 16 $/anno (listino Route 53).
- **Cercato, senza un numero pubblico, e come lo misuriamo:**
  - latenza di uno scambio FPGA -> memoria della CPU -> FPGA su F2: nessuna misura pubblica su F2 (cercato in
    documentazione F2, GitHub aws-fpga, re:Post, articoli). Numero più vicino: lettura DMA da 64 byte 0,5-1,2 µs su
    server Xeon (Neugebauer et al., SIGCOMM 2018). Si misura nel passo 3a;
  - durata di una sintesi del nostro circuito: AWS dichiara 30-90 minuti per gli esempi del kit; si misura alla prima
    sintesi del passo 3a;
  - tempi con cui AWS concede la quota di vCPU per le F2: nessun tempo ufficiale; un caso su re:Post è rimasto in attesa
    almeno 2 giorni. Si chiede nella fase 1, con il sì di Mirko;
  - prezzi degli emulatori e quanto pagherebbe un cliente: nessun listino pubblico dei tre grandi; si sapranno parlando
    con i clienti (fase 6).

## 0. Regola di Mirko sulle spese (14/12/2026, sopra a tutto il resto)

Tutto quello che si può fare gratis non si fa su AWS. AWS (o qualsiasi spesa) si usa solo quando un passo è
dimostrato impossibile gratis, e ogni richiesta di spesa dice perché non si può fare gratis. Prima di ogni spesa si
controllano i crediti gratuiti e si chiede il sì di Mirko. Il tetto di spesa dell'intero piano è nella sezione 6.

## 1. Cosa vendiamo e a chi

Un servizio a ore che fa girare la simulazione RTL di un chip (Verilog/SystemVerilog) molto più veloce di Verilator,
dentro la CI di chi progetta chip. Cliente: startup di chip (RISC-V, AI, auto) da 10 a 200 ingegneri che oggi usano
Verilator e non comprano emulatori. Chi decide: il responsabile della verifica.

## 2. Il criterio di successo

1. **Test lungo** (un test alla volta, per esempio far partire Linux sul chip): conta il tempo. Misura: **velocità
   contro il miglior Verilator multithread**, sullo stesso SoC.
2. **Regressione** (migliaia di test corti): misura **costo per test contro Verilator su CPU in cloud**. Obiettivo:
   non oltre 2 volte la CPU.

Obiettivo del prodotto da mostrare: sul SoC grande di riferimento (lr10 di Parendi), **almeno 3× il miglior
Verilator multithread** (9,27 kHz, Parendi tab. 3): 27,81 kHz, cioè 35,96 µs per ciclo RTL. Parendi su IPU fa 4,13×.
[deciso da Claude, da rivedere]

## 3. Cosa costruiamo noi e cosa riusiamo

**Regola proposta a Mirko: nessuna modifica dentro librerie o strumenti esterni.** Ogni strumento esterno si usa così
com'è, e passa al nostro codice solo attraverso un file in un formato scritto da noi o in un formato pubblico
stabile. Così ogni strumento si può aggiornare o sostituire senza toccare il nostro codice. [deciso da Claude, da
rivedere: chiede il sì di Mirko]

```
 chip del cliente (SystemVerilog, oppure Chisel)
        |
        v
 [esterno, così com'è]  circt-verilog (SystemVerilog) oppure firtool (Chisel)  -->  file di IR di CIRCT (testo MLIR)
        |
        v
 [NOSTRO]  lettore dell'IR  -->  "netlist Fenvix" (formato nostro, documentato)
        |
        v
 [NOSTRO]  compilatore: divide il chip, assegna i pezzi ai core, genera le istruzioni, programma gli scambi
        |
        v
 [NOSTRO]  motore: griglia di piccoli processori in RTL, su 1 o 8 FPGA VU47P
        |      sintetizzato con Vivado [esterno, così com'è, obbligatorio su F2] dentro la shell AWS [esterna, così com'è]
        v
 [NOSTRO]  runtime sulla CPU della macchina: carica, avvia, fa gli scambi tra FPGA, legge i risultati
        |
        v
 [NOSTRO]  servizio: riga di comando, azione per la CI, conteggio delle ore
```

| Strumento esterno | Come lo usiamo | Dove si collega | Si modifica? | Se va sostituito |
|---|---|---|---|---|
| circt-verilog / firtool (CIRCT, Apache-2.0) | binario di una release fissata | scrive un file di IR; lo legge solo il nostro lettore | No | si cambia solo il lettore: altro frontend (Yosys, slang) che scrive la stessa "netlist Fenvix", 1-2 settimane |
| Verilator | binario fissato, solo per confronto | confronto dei risultati ciclo per ciclo, e numeri di velocità | No | Icarus o Arcilator per il confronto, 1-2 giorni |
| Vivado (sull'AMI AWS) | come lo dà AWS | sintesi del nostro motore in RTL | No | non sostituibile su F2 (lo impone AWS) |
| Shell AWS F2 e kit aws-fpga | come li dà AWS, interfacce pubbliche della shell | il nostro motore si attacca alle interfacce della shell | No | si cambia solo il nostro adattatore se si passa ad altra piattaforma (piano B 3a-B3), 3-4 settimane |
| Parendi | **non più usato come base** (andava modificato dall'interno: è la trappola da evitare) | solo come riferimento di numeri pubblicati | - | - |
| Chipyard (Rocket, BOOM) | come generatore dei chip di prova | produce i chip su cui proviamo | No | altri chip pubblici (PicoRV32, CVA6) |

## 4. Fasi, traguardi e tempi

Partenza: **lunedì 21 dicembre 2026**. Le durate sono ricavate lavoro per lavoro (sezione 5), non copiate dal piano
vecchio. Ogni data è un impegno: finire molto prima o molto dopo vuol dire che la stima era sbagliata.

| Fase | Cosa | Traguardo misurabile | Se non passa | Durata | Date | Tetto di spesa |
|---|---|---|---|---|---|---|
| 1 | Banco di prova a 0 € su questa macchina: PicoRV32, Rocket piccolo, il Rocket più grande che ci sta in 15 GB; frontend esterno + nostro lettore + nostro divisore | i chip divisi in pezzi danno lo stesso risultato di Verilator ciclo per ciclo | piano B (4b) | 10 giorni | 21/12 - 30/12 | 0 € |
| 2 | Compilatore + modello software del motore, a 0 € | stesso risultato di Verilator; **primo numero**: efficienza del compilatore (traguardo ≤ 4,8) e velocità stimata su 1 e 8 FPGA, con scambio di 0-10 µs e clock di 250-500 MHz | piano B (4b) | 4 settimane | 31/12 - 27/1 | 0 € |
| 3a | Misura dello scambio tra le 8 FPGA via memoria della CPU, con un piccolo circuito di misura nostro | tempo di uno scambio fra tutte e 8 (anche tra socket diversi), misurato | piano B (4b) | 1 settimana | 28/1 - 3/2 | dentro la fase 3 |
| 3 | Core del motore in RTL, sintesi per VU47P, prova su 1 FPGA | PicoRV32 e Rocket piccolo sulla FPGA con lo stesso risultato di Verilator; core e frequenza misurati dentro il **traguardo unico** (sotto) | piano B (4b) | 5 settimane | 4/2 - 10/3 | 3a + 3: vedi sezione 6 |
| 4 | 8 FPGA e SoC grande | **numero vero** su lr10 contro il miglior Verilator multithread | piano B (4b) | 4 settimane | 11/3 - 7/4 | sezione 6 |
| 5 | Testbench veri ($display, $finish, memorie da file, sottoinsieme di DPI) | riscv-tests e un benchmark sul SoC grande da riga di comando | piano B (4b) | 3 settimane | 8/4 - 28/4 | sezione 6 |
| 6 | Prodotto da mostrare: riga di comando, azione CI, pagina con i numeri | un estraneo carica un design pubblico e ottiene risultato e tempo | piano B (4b) | 2 settimane | 29/4 - 12/5 | sezione 6 |

**Totale: dal 21/12/2026 al 12/5/2027, circa 4,7 mesi** (20 settimane e 3 giorni). Caso peggiore, se in ogni fase
serve il piano B più lungo della sezione 4b: 2 + 4 + 4 + 2 + 4 + 3 + 2 = 21 settimane in più, fine il 6/10/2027.

**Traguardo unico per fase 2, passo 3a e fase 3: calcolo, scambio e memoria insieme** (rilievi del revisore
esterno, giri 1 e 2). Per il 3× su lr10 ogni ciclo RTL ha 35,96 µs. Con N core per FPGA a f MHz, efficienza del
compilatore e (cicli del core per istruzione x86 di Verilator) e scambio t:
- calcolo: le istruzioni per FPGA, 5,12 M × e / 8, devono finire in 35,96 − t µs: N ≥ istruzioni / (f × (35,96 − t));
- memoria: con la struttura di Manticore ogni core usa 4 BRAM da 36 Kb per i registri e 1 URAM da 288 Kb di
  scratchpad (arXiv 2301.09413, app. A.7); le istruzioni da 64 bit stanno nel resto dei 340,9 Mb della VU47P (70,9 Mb
  BRAM + 270,0 Mb URAM, AMD): più core vuol dire meno spazio per le istruzioni.
Il 3× è possibile solo se il minimo di core per il calcolo sta sotto il massimo per la memoria
(`lab/rtl-fpga/script/soglia_fase3.py` e `memoria_core.py`, rifatti in `soglia_fase3_awk.sh` e `memoria_core_awk.sh`). Efficienza massima ammessa:

| Clock (guida "F2 Clock Recipes") | Scambio 2 µs | Scambio 5 µs | Scambio 10 µs |
|---|---|---|---|
| 250 MHz (clk_main_a0, fisso) | ≤ 4,81 (363 core) | ≤ 4,61 (381 core) | ≤ 4,22 (417 core) |
| 375 MHz (clock extra) | ≤ 5,65 (284 core) | ≤ 5,47 (302 core) | ≤ 5,10 (336 core) |
| 450 MHz (clk_extra_b0) | ≤ 6,01 (252 core) | ≤ 5,83 (268 core) | ≤ 5,48 (301 core) |
| 500 MHz (clk_extra_a3) | ≤ 6,20 (234 core) | ≤ 6,03 (250 core) | ≤ 5,69 (281 core) |

Nei 9 benchmark di Manticore l'efficienza va da 1,71 a 166 (media geometrica 6,29); 5 su 9 stanno sotto 4,81 (vta
2,27; mc 1,71; noc 4,14; mm 2,54; bc 3,42). Con l'efficienza media 6,29 e questa struttura di memoria il 3× non c'è a
nessun clock della shell: serve un compilatore migliore della media di Manticore, oppure un core che usa meno memoria
(piano B fase 3-B1). È un obiettivo vicino, non lontano: metà dei benchmark pubblicati ci sta già.

I traguardi diventano:
- **fase 2:** efficienza misurata sui chip di prova ≤ 4,8 (3× a 250 MHz con scambio di 2 µs; con 5 µs ≤ 4,61, con
  10 µs ≤ 4,22); fra 4,8 e 6,2 il 3× resta possibile con un clock extra della shell (piano B fase 3-B2), sempre con
  scambio di 2 µs;
- **passo 3a:** con l'efficienza misurata in fase 2, lo scambio misurato deve lasciare almeno un clock della tabella
  in cui il 3× è possibile (`soglia_fase3.py` con i due numeri misurati);
- **fase 3:** il core sulla FPGA gira alla frequenza f e ci stanno N core, con N fra il minimo e il massimo calcolati
  da `soglia_fase3.py` con efficienza e scambio misurati.

## 4b. Se una fase non passa: il piano B

Un test che non passa non ferma il prodotto: si passa al piano B, che aggira il problema. Ogni piano B ha una fonte e
un costo in tempo e soldi; i soldi dei piani B sono già dentro il tetto unico (sezione 6, riserva). "Fermarsi" è solo
l'ultima voce.

**Fase 1, il frontend non legge un chip**
- B1: per i chip in Chisel (Rocket, BOOM) si usa firtool invece di circt-verilog: stessa IR, nessun parser di
  SystemVerilog. Arcilator (CIRCT) simula già Rocket e BOOM per questa strada (talk Arcilator, LLVM Dev Meeting 2023).
  +2 giorni, 0 €.
- B2: Yosys (aperto) legge il Verilog e scrive una netlist; un secondo lettore nostro la porta nella "netlist Fenvix".
  +1-2 settimane, 0 €.

**Fase 2, il modello dice meno di 3× su 8 FPGA**
- B1: dividere il chip copiando un po' di logica nei pezzi che ne hanno bisogno, così ogni pezzo lavora da solo e c'è
  un solo scambio per ciclo con meno dati (RepCut, Wang e Beamer, ASPLOS 2023: copia il 3,81% della logica su un SoC
  grande a 24 pezzi, meno del 25% su tutti i design provati). Il modello rifà il conto con la logica copiata.
  +2-3 settimane, 0 €.
- B2: obiettivo sui SoC medi su 1 FPGA e sulla regressione (costo per test). 0 settimane, cambia l'obiettivo di
  vendita: decisione di Mirko.
- B3: motore su GPU partendo da GEM (NVIDIA, codice pubblico; dichiara fino a 64× sul miglior simulatore CPU).
  Prova: 20 h di g6.xlarge a 0,8048 $/h, dentro la riserva. +3-4 settimane.

**Passo 3a, lo scambio fra le 8 FPGA è troppo lento per il traguardo unico**
- B1: meno dati per scambio (solo i segnali che cambiano, compressi) e un solo trasferimento DMA per FPGA per ciclo.
  +2 settimane nel compilatore e nel runtime, 0 €.
- B2: meno FPGA per test: f2.12xlarge (2 FPGA, 3,96 $/h): niente scambi tra socket; vale per i SoC che stanno in 2
  FPGA. Il modello della fase 2 rifà il conto a 0 €; una misura di 4 h costa 15,84 $ + disco, dentro la riserva.
  +1 settimana.
- B3: un'altra piattaforma con FPGA collegate in rete: l'Open Cloud Testbed (NSF) ha FPGA collegate a uno switch con
  due link da 100 Gbit/s, aperte alla ricerca. Costo: 0 € se l'accesso viene concesso; per un uso commerciale va
  chiesto, e se non viene concesso questo piano B non è disponibile. +3-4 settimane per l'adattatore.

**Fase 3, il core non sta dentro il traguardo unico**
- B1: rifare il core per usare meno memoria: per esempio registri in LUT invece che in 4 BRAM per core, così resta
  più memoria per le istruzioni e il massimo di core sale. +1-2 settimane, dentro la riserva (10 sintesi in più).
- B2: core su un clock extra della shell, fino a 450-500 MHz (guida "F2 Clock Recipes"): l'efficienza ammessa sale da
  4,81 (250 MHz) a 5,65 (375 MHz) e 6,20 (500 MHz), con scambio di 2 µs. +1 settimana, dentro le sintesi della riserva.
- B3: parte delle istruzioni nella HBM (460 GB/s per FPGA, AMD). +2 settimane, 5 sintesi da 12 h nella riserva
  (50,66 $ con disco e IPv4).

**Fase 4, il numero vero sta sotto 3×**
- B1: se è vicino (per esempio 2-3×) è già un buon risultato: si mostra così e si lavora sul compilatore (RepCut,
  scambi più piccoli) per arrivare a 3×. +2-3 settimane, 15 h di f2.48xlarge per rimisurare, dentro la riserva.
- B2: SoC medi su 1 FPGA e regressione (costo per test). 0 settimane.
- B3: GPU (fase 2 B3).

**Fase 5, i testbench usano DPI o C++ che il motore non esegue**
- B1: la parte C++/DPI gira sulla CPU della macchina e scambia dati con il chip sulle FPGA, come i "bridge" di FireSim
  (modello sulla CPU collegato alla FPGA con MMIO e DMA, documentazione FireSim). Attenzione: questo scambio usa lo
  stesso tempo dello scambio fra FPGA; con testbench DPI a ogni ciclo il 3× nel test lungo va rifatto con il modello.
  +3 settimane, 45 h di f2.6xlarge dentro la riserva.
- B2: prima versione solo per test sintetizzabili, come Parendi. 0 settimane.

**Fase 6, il servizio non regge un design sconosciuto o nessuno lo prova**
- B1: demo con design pubblici preparati prima (PicoRV32, Rocket, BOOM), presentata da Mirko. +3 giorni, ore
  dentro il tetto della fase 6.
- B2: +2 settimane per i casi che falliscono, 10 h di f2.48xlarge dentro la riserva.

## 5. Tempi ricavati lavoro per lavoro

**Base dei tempi.**
- Ritmo misurato di Claude in questo repo (git log del ramo `claude/agenti`): un esperimento completo con codice,
  misura e revisione ha richiesto da 1 a 13 ore (per esempio `exp9-densita-vera` 13 ore e 15 commit,
  `exp19-teraheap` 2 ore). I giri di revisione esterna del piano vecchio: 3 giri in un giorno.
- Sintesi: AWS dichiara 30-90 minuti per gli esempi; per il nostro motore, che riempie la FPGA, il piano usa 6-12 ore
  (fase 3) e 8-16 ore (fase 4) per sintesi. Le sintesi girano in parallelo su più macchine: stesso costo, meno giorni.
- Creazione dell'AFI: "can take hours" (guida AFI AWS): mezza giornata per ogni immagine nuova.
- Il tempo di attesa della quota F2 non entra nelle date: la richiesta parte il 28/12, 31 giorni prima del passo 3a.

**Fase 1, giorno per giorno (0 €, questa macchina, 4 core, 15 GB)**

| Giorno | Lavoro | Perché questa durata |
|---|---|---|
| lun 21/12 | Strumenti in una cartella del progetto: Verilator da sorgente (versione fissata), release fissata di CIRCT (circt-verilog e firtool), sorgenti PicoRV32, compilatore RISC-V già pronto; script che rifà tutto da zero | download e compilazione di Verilator su 4 core; ogni versione fissata e scritta |
| mar 22/12 | PicoRV32 con Verilator (riferimento) e con il firmware di prova; hash dello stato a ogni ciclo | primo confronto, il più piccolo |
| mer 23/12 | Nostro lettore: IR di CIRCT -> "netlist Fenvix" (formato scritto e documentato), provato su PicoRV32 | il formato è il pezzo che ci rende indipendenti dagli strumenti: va fatto bene |
| gio 24/12 | Nostro divisore v0: divide la netlist in N pezzi e la riscrive; PicoRV32 diviso = Verilator ciclo per ciclo | primo traguardo della fase su un chip piccolo |
| ven 25/12 - sab 26/12 | Chipyard (solo la parte che genera i chip): Rocket piccolo in FIRRTL e Verilog, firtool -> IR, Verilator di riferimento con riscv-tests | Chipyard richiede Java, sbt e la generazione Scala: è la parte più lenta da preparare |
| dom 27/12 | Rocket piccolo nel nostro lettore e divisore; confronto ciclo per ciclo | stesso lavoro del 24 su un chip 10-100 volte più grande |
| lun 28/12 | Il Rocket più grande che sta in 15 GB (si misura la memoria usata); numeri: pezzi, segnali scambiati per ciclo; **richiesta quota F2 ad AWS, solo con il sì di Mirko** | dà ai modelli della fase 2 i dati veri |
| mar 29/12 | Rapporto della fase 1 nel repo; gstack `review` completa | regola: ogni passo con skill gstack completa |
| mer 30/12 | Revisore esterno, correzioni, nuovo giro fino a "pulito" | dato misurato: 3 giri in un giorno nel piano vecchio |

**Fasi 2-6, per lavori**

| Fase | Lavori e durata | Totale |
|---|---|---|
| 2 | insieme di istruzioni del nostro core (2 giorni); generatore di istruzioni dalla netlist (1 settimana); programma degli scambi tra core e tra FPGA (1 settimana); modello ciclo per ciclo in C++ (3 giorni); confronto con Verilator sui 3 chip (3 giorni); numeri con scambio 0-10 µs e clock 250-500 MHz con `soglia_fase3.py`, rapporto, revisione (3 giorni) | 4 settimane |
| 3a | account, protezioni di spesa (sezione 6) e circuito di misura (2 giorni); 2 sintesi brevi e AFI (1 giorno); misura su 8 FPGA e rapporto (2 giorni); revisione (2 giorni) | 1 settimana |
| 3 | core in RTL e prove con Verilator a 0 € (1,5 settimane); 30 sintesi da 6-12 h, 3 macchine in parallelo = 10 turni (2 settimane, AFI comprese); prove su 1 FPGA e confronto (1 settimana); revisione (2-3 giorni) | 5 settimane |
| 4 | runtime per 8 FPGA (1,5 settimane); SoC grande compilato su r7i.8xlarge (2 giorni); 20 sintesi da 8-16 h, 4 in parallelo = 5 turni (1 settimana); misura del numero vero e confronto con GEM (1 settimana) | 4 settimane |
| 5 | $display, $finish, memorie da file (1 settimana); riscv-tests e benchmark sul SoC grande (1 settimana); primo sottoinsieme di DPI, revisione (1 settimana) | 3 settimane |
| 6 | riga di comando e azione CI (1 settimana); pagina con i numeri, prova con design pubblico, revisione (1 settimana) | 2 settimane |

**Quanto pesano i rischi sulle date.** La parte più incerta è il compilatore (fase 2): Manticore ha richiesto un
dottorato, ma con frontend e divisione già pronti la fase 2 fa un compilatore per 3 chip, non completo. Se una fase
supera la sua data di più del 20%, lo dico a Mirko subito, con il motivo.

## 6. Costi: tetto unico in euro, IVA compresa

**Tetto proposto: 3.500 € IVA compresa per tutto il piano** (fasi 1-6 e tutti i piani B con un costo AWS), **solo
nella regione us-east-1**: con le stesse ore e i prezzi EC2 di Francoforte del listino ufficiale il conto sale ad
almeno 4.034,47 € (`lab/rtl-fpga/script/tetto_francoforte.py`). [deciso da Claude, da rivedere: chiede il sì di Mirko]

Conto (`lab/rtl-fpga/script/tetto_euro.py`, rifatto in `tetto_euro_awk.sh`, stesso risultato):

| Voce | Ore (caso peggiore) | $ senza IVA |
|---|---|---|
| Fase 3 (3a compreso): 2 sintesi brevi + 4 h di f2.48xlarge; 30 sintesi × 12 h; 90 h di f2.6xlarge | 457 h | 551,59 |
| Fase 4: 20 sintesi × 16 h; 60 h di r7i.8xlarge per il SoC grande; 45 h di f2.48xlarge | 425 h | 1.113,95 |
| Fase 5: 60 h di f2.6xlarge, 8 h di f2.48xlarge | 68 h | 248,10 |
| Fase 6: 15 h di f2.48xlarge, dominio 16 $ | 15 h | 254,17 |
| Riserva per i piani B: prova GPU 20 h; 4 h di f2.12xlarge; 10 + 5 sintesi × 12 h; 30 h + 45 h di f2.6xlarge; 15 h + 10 h di f2.48xlarge | 304 h | 733,10 |
| S3: 50 GB per 12 mesi | - | 13,80 |
| **Totale** | | **2.914,71 $** |
| Con IVA 22% | | 3.555,95 $ |
| **In euro (1,0820 $/€)** | | **3.286,46 €** |

Ogni ora di macchina comprende 300 GB di disco gp3 e un IPv4 pubblico. Le fasi 1 e 2 costano 0 €. Il tetto di
3.500 € regge finché il cambio non scende sotto 1,016 $/€ (oggi 1,0820); se scende sotto, lo dico prima di spendere. I crediti AWS (100-200 $ per un account nuovo; 1.000-5.000
$ con Activate) abbassano la spesa ma non l'IVA. Uno Spot di f2.48xlarge a Francoforte costa molto meno (1,98-2,72
$/h secondo un sito di terzi): il prezzo si legge sul listino ufficiale con `describe-spot-price-history` quando c'è
l'account, ed è un modo per spendere meno, non per superare il tetto.

**Tetto per fase** (si ferma la fase quando ci arriva; la riserva si usa solo per i piani B, con il sì di Mirko):
fase 3: 551,59 $; fase 4: 1.113,95 $; fase 5: 248,10 $; fase 6: 254,17 $; riserva: 733,10 $.

**Come il tetto diventa sicuro** (quattro protezioni):
1. ogni macchina parte con lo spegnimento automatico dall'interno dopo le ore della sessione,
   "InstanceInitiatedShutdownBehavior = terminate" e "DeleteOnTermination = true" su ogni disco (guida EC2);
2. un allarme CloudWatch sulla macchina che la termina dopo le ore della sessione, anche se il sistema dentro è
   bloccato;
3. prima di ogni accensione: speso finora + ore della sessione × prezzo ≤ tetto della fase, controllato da uno script
   nel repo con il registro delle ore; se no, niente accensione e decisione di Mirko;
4. un budget AWS con allarmi al 50% e 80% e un'azione automatica al 100% che vieta di accendere nuove macchine (AWS
   Budgets aggiorna la spesa almeno una volta al giorno: è l'ultima rete, non la prima).
Creare account, chiavi, budget e chiedere la quota F2 chiede il sì di Mirko.

## 7. Rischi principali

1. **Scambio tra le 8 FPGA**: verificato che passa dalla memoria della CPU. Quanto tempo può durare dipende
   dall'efficienza del compilatore e dal clock (traguardo unico, sezione 4): con efficienza 4,81 a 250 MHz basta uno
   scambio di 2 µs; con efficienza 3,42 a 250 MHz ne bastano 10. Si misura nel passo 3a, prima di spendere per il
   core e la fase 4. Piani B in 4b.
2. **Efficienza del compilatore**: nei 9 benchmark di Manticore va da 1,71 a 166 (media geometrica 6,29); il 3× chiede
   ≤ 4,8 a 250 MHz e ≤ 6,2 a 500 MHz con scambio di 2 µs (meno con scambi più lenti, tabella in sezione 4). Si misura in fase 2, a 0 €.
3. **Quota F2**: un account nuovo può avere 0 o pochi vCPU per le F2 (f2.48xlarge ne chiede 192). Si chiede nella
   fase 1; piani B: f2.12xlarge (48 vCPU), il supporto AWS, Spot in us-east-1. Un'altra regione solo se il conto del
   tetto rifatto con i suoi prezzi resta sotto 3.500 €.
4. **Testbench dei clienti** in C++/DPI: fase 5, piano B con lo scambio verso la CPU.
5. **Concorrenza**: VeriFire (FPGA su AWS), FireSim gratuito, GEM su GPU (fino a 64× dichiarato da NVIDIA). Il nostro
   vantaggio da dimostrare: compilazione in minuti invece di ore e chip più grandi di una FPGA. In fase 4 il nostro
   numero va messo accanto a quello pubblicato da GEM.
6. **Nessun cliente sentito prima di 4,7 mesi di lavoro**: scelta di Mirko; lo riducono le soglie sui numeri.
7. **Durata**: se una fase supera la sua data del 20%, lo dico subito con il motivo.

## 7b. Concorrenti diretti: perché un cliente pagherebbe noi

Fonti: memo `docs/memos/rtl-fpga-verifica-14-12.md` (sezioni 1-3) e pagine lette il 14/12/2026.

| Concorrente | Cosa fa | Costo per il cliente | Dove è più forte di noi | Perché un cliente pagherebbe noi |
|---|---|---|---|---|
| FireSim (Berkeley) | mette il chip direttamente sulla FPGA, anche AWS | gratis (open source) + ore AWS | velocità altissima una volta costruito | ogni modifica del chip chiede una nuova immagine FPGA: "This whole process will usually take a few hours" (documentazione FireSim); con noi il chip cambia e si ricompila in minuti, senza sintesi; un chip più grande di una FPGA va diviso a mano |
| VeriFire (SilverLining EDA) | emulazione su FPGA AWS come servizio | prezzo non pubblico | servizio già in vendita | stesso limite della sintesi a ogni modifica (VeriFire dichiara 30 minuti su F2, design non detto); dichiara "typically 10x" (blog AWS 2025), il metodo spaziale ha numeri pubblicati più alti sui chip grandi (Parendi 85× un core su lr10) |
| GEM (NVIDIA) | simulazione su GPU dopo una sintesi a porte logiche | gratis (Apache-2.0) + ore GPU | GPU ovunque, "up to 5--40X" (README) e "up to 64×" (pagina NVIDIA) | è l'alternativa più pericolosa: il confronto si fa in fase 4 sugli stessi chip; se perdiamo, il piano B è usarlo (fase 2 B3) |
| Manticore (EPFL) | stesso metodo nostro, su 1 FPGA | prototipo di ricerca, ultimo aggiornamento 29/01/2024 | - | non legge SystemVerilog vero, un solo clock, non contiene chip grandi (circa 900.000 istruzioni): non è un prodotto |
| ZeBu, Palladium, Veloce (anche in cloud) | emulatori commerciali | prezzi non pubblici (cercati: nessun listino dei tre venditori) | maturità, supporto, testbench completi | per una startup da 10-200 ingegneri sono cari e lunghi da adottare; noi siamo a ore, dentro la CI |

## 7c. Clienti

Regola di Mirko, confermata il 14/12/2026: si parla con i clienti solo con il prodotto in mano (fase 6). Fino a lì la
verifica è sui numeri: le soglie di ogni fase e il confronto con i concorrenti (7b).

## 8. Cosa NON fa questo piano

- Non contatta clienti né aziende (Mirko parla con i clienti solo con il prodotto in mano, fase 6).
- Non copre SystemVerilog completo, UVM, timing, più domini di clock (dopo la fase 6).
- Non sceglie il prezzo di vendita (decisione di Mirko, dopo i numeri della fase 4).

## 9. Revisione

Versione 1: `docs/rtl-fpga/PIANO-revisione.md`. Versione 2: `PIANO-revisione-eng-v2.md` e
`PIANO-revisione-ceo-v2.md` (gstack), più i giri del revisore esterno in fondo a `VERIFICHE-PIANO.md`.

## 10. Cosa è cambiato dal piano v1 (1.184,98 $ e 21-28 settimane)

**Soldi: da 1.184,98 $ a 3.286,46 € IVA compresa** (`lab/rtl-fpga/script/ponte_costi.py`):

| Passo | Quanto aggiunge | Totale |
|---|---|---|
| Piano v1 (ore del piano, senza disco né IVA) | | 1.184,98 $ |
| Caso peggiore delle ore: ogni sintesi dura il doppio, ore sulle FPGA × 1,5 | +737,50 $ | 1.922,47 $ |
| Voci nuove: passo 3a e r7i.8xlarge per compilare il SoC grande (prima "fuori dal totale") | +192,79 $ | 2.115,26 $ |
| Disco 300 GB e IPv4 pubblico per ogni ora di macchina | +36,55 $ | 2.151,81 $ |
| Dominio (16 $) e S3 per 12 mesi | +29,80 $ | 2.181,61 $ |
| Riserva per i piani B | +733,10 $ | 2.914,71 $ |
| IVA 22% | +641,24 $ | 3.555,95 $ |
| In euro a 1,0820 $/€ (il cambio abbassa il numero) | | **3.286,46 €** |

Il v1 era la spesa "se tutto va come previsto", senza IVA. Il v2 è il massimo che si può spendere, IVA compresa.

**Tempo: da 21-28 settimane a 20 settimane e 3 giorni** (più 21 settimane nel caso peggiore dei piani B):

| Fase | v1 | v2 | Perché |
|---|---|---|---|
| 1 | 2 settimane | 10 giorni | niente Parendi e niente container per l'SDK Graphcore; CIRCT in versione già compilata (Verilator resta da sorgente); piano giorno per giorno |
| 2 | 4-6 settimane | 4 settimane | durata ricavata dai lavori (sezione 5) e dal ritmo misurato di Claude nel repo; il v1 alzava le durate per 3-5 giri di revisione, oggi misurati in 1 giorno |
| 3a | non c'era | 1 settimana | misura nuova dello scambio tra le 8 FPGA |
| 3 | 5-7 settimane | 5 settimane | le 30 sintesi girano 3 alla volta: stesso costo, un terzo dell'attesa |
| 4 | 4-6 settimane | 4 settimane | le 20 sintesi girano 4 alla volta |
| 5 | 3-4 settimane | 3 settimane | durata ricavata dai lavori |
| 6 | 3 settimane | 2 settimane | durata ricavata dai lavori (riga di comando e azione CI 1 settimana, pagina e prova 1 settimana) |

Il v2 sta vicino al valore basso del v1 (21 settimane): la differenza principale sono le sintesi in parallelo e la
fase 1 senza Parendi.
