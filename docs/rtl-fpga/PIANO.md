# Piano di costruzione: simulatore di chip "spaziale" su FPGA affittate (14/12/2026)

## Cosa ha verificato / cosa NON ha verificato

- **Verificato** (memo `docs/memos/rtl-fpga-verifica-14-12.md`, 5 giri di revisore esterno): velocità di Manticore,
  Parendi e WaferSim dalle tabelle degli articoli; prezzi AWS F2 dal listino pubblico; tetti della fase 2
  (`lab/rtl-fpga/script/tetti_fase2.py`, rifatto in awk); il kit AWS per F2 supporta Vivado 2024.1-2025.2 e l'AMI per
  sviluppatori FPGA è "free-to-use" [fonte: awsdocs-fpga-f2]; nell'f2.48xlarge ogni socket CPU è collegato a 4 FPGA
  [fonte: guida AWS F2].
- **Verificato il 14/12/2026 sera** (dettagli e fonti in `docs/rtl-fpga/VERIFICHE-PIANO.md`): prezzi dal listino
  ufficiale AWS (Price List Bulk API, versione dell'11/12/2026), uguali a quelli usati; **le 8 FPGA di f2.48xlarge non
  hanno un collegamento diretto supportato** (risposte AWS su re:Post e su GitHub aws/aws-fpga, issue 819): ogni
  scambio passa dalla memoria della CPU; la licenza Vivado dell'AMI è gratuita per lo sviluppo F1/F2 su EC2 (risposta
  AWS su re:Post; la VU47P non è nominata); nel listino EC2 non c'è nessuna voce di prezzo per creare un'AFI; AWS
  Budgets aggiorna i dati di spesa almeno una volta al giorno (guida AWS).
- **Cercato, senza un numero pubblico, e come lo misuriamo:** latenza di uno scambio FPGA -> memoria della CPU -> FPGA
  su F2 (cercato su documentazione AWS, GitHub aws-fpga, re:Post, articoli: c'è solo 0,5-1,2 µs per una lettura DMA
  su server Xeon; si misura nel passo 3a); quanto dura una sintesi del nostro circuito (AWS dichiara 30-90 minuti per
  gli esempi del kit; si misura con la prima sintesi del passo 3a); prezzi degli emulatori e quanto pagherebbe un
  cliente (non pubblici: si saprà parlando con i clienti, fase 6). Le durate delle fasi e le ore di macchina sono
  stime: per questo la spesa ha un **tetto** per fase (sezione 6).

## 0. Regola di Mirko sulle spese (14/12/2026, sopra a tutto il resto)

Tutto quello che si può fare gratis non si fa su AWS. AWS (o qualsiasi spesa) si usa solo quando un passo è
dimostrato impossibile gratis, e ogni richiesta di spesa dice perché non si può fare gratis (cosa è stato provato e
cosa non ha funzionato). Prima di ogni spesa si controllano i crediti gratuiti (per esempio AWS Activate per
startup) e si chiede il sì di Mirko.

## 1. Cosa vendiamo e a chi

Un servizio a ore che fa girare la simulazione RTL di un chip (Verilog/SystemVerilog) molto più veloce di Verilator,
dentro la CI di chi progetta chip. Cliente: startup di chip (RISC-V, AI, auto) da 10 a 200 ingegneri che oggi usano
Verilator e non comprano emulatori. Chi decide: il responsabile della verifica.

## 2. Il criterio di successo (corretto rispetto al memo di verifica)

Il memo misurava "costare meno di Verilator su CPU". Il coordinatore propone "il cliente compra velocità". Sono
d'accordo **a metà**, e il piano usa due misure:
1. **Test lungo (un test alla volta, per esempio far partire Linux sul chip):** conta il tempo. Verilator qui non si
   può accelerare all'infinito comprando più CPU: un test usa al massimo i core di una macchina (Parendi lr10: 20,6×
   con 28 thread sul server migliore). Misura: **velocità contro il miglior Verilator multithread**, sullo stesso SoC.
2. **Regressione (migliaia di test corti):** qui il cliente può già comprare velocità con più CPU in cloud, quindi il
   prezzo per test conta. Misura: **costo per test contro Verilator su CPU in cloud**. Obiettivo: non oltre 2 volte la
   CPU (il cliente paga un po' di più perché i risultati arrivano prima); il pareggio del memo (1 volta) è il caso
   migliore, non la soglia.
Il prezzo contro un emulatore commerciale è il tetto di prezzo che il cliente accetta, ma i prezzi degli emulatori
non sono pubblici (cercati: nessun listino pubblico dei tre grandi), si usa solo come argomento di vendita, non come soglia.

Obiettivo del prodotto da mostrare: sul SoC grande di riferimento, **almeno 3× il miglior Verilator multithread** nel
test lungo (Parendi su IPU fa 4,13× il miglior multithread su lr10: 38,24 contro 9,27 kHz) e costo per test non oltre
2× la CPU nella regressione. Su lr10 il 3× vuol dire 27,8 kHz: il tetto stimato su 8 FPGA è 47 kHz con l'efficienza
media, quindi l'obiettivo regge se la comunicazione tra FPGA e le altre perdite si mangiano meno del 41%.
[deciso da Claude, da rivedere]

## 3. Cosa costruiamo (architettura)

```
 progetto del cliente (SystemVerilog)
        |
        v
 [1 frontend]  base A: Parendi (Verilator modificato, LGPL-3.0: legge già i SoC Rocket grandi e li divide
        |                in migliaia di pezzi per i core dell'IPU)
        |      base B, di riserva: circt-verilog (slang) -> IR di CIRCT (WaferSim usa il suo Arcilator)
        v
 [2 compilatore nostro]  prende i pezzi, li assegna ai core della FPGA, genera le istruzioni del nostro core,
        |                 programma gli scambi tra core (stile Manticore: tutto deciso prima, niente attese)
        v
 [3 motore]  griglia di piccoli processori nostri su FPGA VU47P, 1 o 8 FPGA (f2.6xlarge / f2.48xlarge)
        |     istruzioni nella memoria interna (BRAM+URAM 42,6 MB per FPGA), resto dalla HBM
        v
 [4 runtime]  programma sulla CPU dell'istanza: carica, avvia, legge i risultati, gestisce $display e test
        |
        v
 [5 servizio]  riga di comando + azione per GitHub/GitLab CI, conteggio delle ore
```

Perché la base A: Parendi ha già risolto la parte che a Manticore mancava (leggere e dividere SoC grandi: lr10 e sr15
in 5.888 pezzi). La licenza è LGPL-3.0, non AGPL: non ha la clausola sui servizi in rete, quindi un servizio che non
distribuisce il programma non deve pubblicare il codice (lettura mia della licenza, non di un legale).
Va sostituita solo la parte che genera codice per l'IPU. Rischio: si compila con l'SDK Graphcore Poplar 3.3; se non è
più scaricabile o non serve per la sola parte di divisione, si passa alla base B (fase 1 lo verifica).
[deciso da Claude, da rivedere]

Prima del motore vero su FPGA c'è un **modello software del motore** (simulatore ciclo per ciclo della griglia di
processori, in C++), che dà i primi numeri gratis e controlla che il risultato sia identico a Verilator.

## 4. Fasi, traguardi e soglie di stop

| Fase | Cosa | Traguardo misurabile | Soglia di stop | Durata stimata | Costo |
|---|---|---|---|---|---|
| 0 | Piano e passaggio (questo file) | piano approvato | - | 1 giorno | 0 |
| 1 | Banco di prova **a 0 €, su questa macchina** (4 core, 15 GB): chip RISC-V piccoli e medi (PicoRV32, Rocket piccolo, il SoC Rocket più grande che ci sta), simulati con Verilator; Parendi capace di dividerli (base A; l'SDK Poplar 3.3 vuole Ubuntu 20.04: serve un container, ma Docker qui è installato e spento, e avviarlo chiede il sì di Mirko), altrimenti circt-verilog (base B). Strumenti compilati da sorgente in una cartella del progetto, senza pacchetti di sistema; se serve un pacchetto di sistema, si chiede il sì. Il SoC grande (fino a 55 GiB per Parendi e 1.043 GiB per Verilator, Parendi tab. 2) non è in fase 1 | i design piccoli e medi divisi in pezzi da almeno una base, con lo stesso risultato di Verilator | se nessuna base legge nemmeno i SoC medi: piano B (sezione 4b) | 2 settimane | 0 € |
| 2 | Compilatore + modello software del motore, **a 0 €** su questa macchina | stesso risultato di Verilator ciclo per ciclo; **primo numero** sui SoC piccoli e medi: cicli-motore per ciclo RTL e velocità stimata a 250-475 MHz; per il SoC grande si usano i numeri di Verilator già pubblicati da Parendi | se la stima su 8 FPGA sta sotto 3× il miglior Verilator multithread: piano B (sezione 4b) | 4-6 settimane | 0 €. Un SoC grande (fino a 1.043 GiB per Verilator) solo se la stima sui medi non basta: allora si chiede, con il motivo |
| 3a | **Primo passo della fase 3, prima di tutto il resto:** misura dello scambio tra FPGA passando dalla memoria della CPU, su f2.48xlarge, con un esempio del kit AWS (niente nostro core) | latenza di uno scambio tra due FPGA dello stesso socket e di socket diversi, misurata | scambio più lento di 14,68 µs: con l'efficienza media il 3× su lr10 è impossibile su 8 FPGA (`lab/rtl-fpga/script/budget_comunicazione.py`): piano B (sezione 4b) prima di spendere il resto | 1 settimana (dentro la fase 3) | tetto 66,01 $ (4 h di f2.48xlarge = 63,36 $, 2 sintesi di esempi da 1,5 h = 2,42 $, disco 0,23 $), dentro il tetto della fase 3 |
| 3 | Core del motore in RTL, sintesi per VU47P, prova su 1 FPGA | motore su f2.6xlarge, PicoRV32 e Rocket piccolo con lo stesso risultato di Verilator, frequenza misurata | core × MHz per FPGA sotto il valore che serve per il 3×, ricavato dall'efficienza misurata in fase 2: core × MHz ≥ 3 × (miglior Verilator MT in kHz) × (istruzioni per ciclo RTL in milioni) / 8. Esempio lr10 con l'efficienza media: ≥ 112.000 (per esempio 300 core a 375 MHz). Sotto: piano B (sezione 4b) prima di spendere per la fase 4 | 5-7 settimane | base 303,59 $, **tetto 546,79 $** (3a compreso) |
| 4 | 8 FPGA e SoC grande | SoC grande su f2.48xlarge, misura della comunicazione tra FPGA, **numero vero** contro Verilator | sotto 3× il miglior Verilator multithread: piano B (sezione 4b) | 4-6 settimane | base 610,47 $, **tetto 982,85 $** |
| 5 | Test veri: supporto ai testbench (driver in Verilog, $display, $finish, memorie da file, un primo sottoinsieme di DPI) | riscv-tests e un benchmark che girano sul SoC grande da riga di comando | non girano entro il tetto di ore o entro 6 settimane: piano B (sezione 4b) | 3-4 settimane | base 159,88 $, **tetto 247,76 $** |
| 6 | Prodotto da mostrare: servizio con riga di comando, azione CI, pagina con i numeri | un estraneo carica un design pubblico e ottiene il risultato e il tempo | non ci riesce entro il tetto o entro 5 settimane: piano B (sezione 4b) | 3 settimane | base 178,73 $, **tetto 258,09 $** (dominio compreso) |

**Totale: circa 5-6 mesi** dal sì sul piano al prodotto da mostrare ai clienti (fasi 1-6: 21-28 settimane).
**Primo numero (fase 2): circa 6-8 settimane, a 0 €.**
**Spesa AWS: base 1.260,72 $, TETTO 2.043,54 $** (fasi 3-6, disco e S3 compresi). Il tetto è il massimo: ogni fase si
ferma quando arriva al suo tetto (sezione 6). Prima si cercano i crediti gratuiti (sezione 0).

## 4b. Se una fase non passa: il piano B

Un test che non passa non ferma il prodotto: si passa al piano B della fase, che aggira il problema. Ogni piano B ha
una fonte, un costo in tempo e in soldi, e chiede il sì di Mirko se spende. "Fermarsi" è solo l'ultima voce, dopo i
piani B. Spesa massima fino a quel punto = tetti cumulati (sezione 6).

**Fase 1, nessuna base legge i chip** (spesa fino a lì: 0 $)
- B1: prendere il chip da Chisel direttamente come IR di CIRCT con `firtool`, senza passare dal Verilog. Rocket e BOOM
  sono scritti in Chisel; Arcilator (CIRCT) li simula già così, almeno 2× più veloce di Verilator (DICHIARATO, talk
  Arcilator, LLVM Dev Meeting 2023, Rocket 1-2 core e BOOM). Costo: +1-2 settimane, 0 $.
- B2: dividere la netlist che produce Yosys (aperto, gratis). Costo: +2 settimane, 0 $.
- Ultima voce: decisione di Mirko.

**Fase 2, il modello dice meno di 3× su 8 FPGA** (spesa: 0 $)
- B1: dividere il chip in modo che ci sia **un solo scambio per ciclo**, copiando un po' di logica nei pezzi che ne
  hanno bisogno (metodo RepCut, Wang e Beamer, ASPLOS 2023: copia solo il 3,81% della logica su un SoC grande a 24
  pezzi, meno del 25% su tutti i design provati, DICHIARATO). Costo: +2-3 settimane nel compilatore, 0 $.
- B2: obiettivo sui SoC medi su 1 FPGA e sul costo per test nella regressione (il caso che il modello già regge).
  Costo: 0 settimane in più, si cambia l'obiettivo di vendita (decisione di Mirko).
- B3: motore su GPU partendo da GEM (NVIDIA, codice pubblico): fino a 64× sul miglior simulatore CPU (DICHIARATO,
  pagina NVIDIA Research). Una prova costa una macchina g6.xlarge a 0,8048 $/h (listino ufficiale AWS): circa
  20 h = 16,10 $, con il sì di Mirko.
- Ultima voce: decisione di Mirko.

**Passo 3a, lo scambio tra FPGA via memoria della CPU è più lento di 14,68 µs** (spesa: al massimo 66,01 $)
- B1: meno scambi per ciclo con il metodo RepCut (sopra), e scambi raggruppati in un solo trasferimento DMA per
  ciclo. Costo: +2 settimane nel compilatore, 0 $.
- B2: meno FPGA. f2.12xlarge ha 2 FPGA a 3,96 $/h (listino ufficiale): meno scambi tra socket, ma tetto di calcolo
  più basso; vale per i SoC che stanno in 2 FPGA. Costo: si rifà la stima della fase 2 a 0 $.
- B3: un'altra piattaforma con FPGA collegate in rete. L'Open Cloud Testbed (NSF) ha FPGA collegate direttamente a uno
  switch con due link da 100 Gbit/s, aperte ai ricercatori (pagina NSF PAR); per un uso commerciale va chiesto.
  Costo: il porting del core, 3-4 settimane.
- Ultima voce: motore su 1 FPGA per SoC medi (fase 2 B2) o decisione di Mirko.

**Fase 3, il core è troppo lento o troppo grande** (spesa fino a lì al massimo: 546,79 $)
- B1: frequenza più bassa e più core. La shell AWS dà 250 MHz; il core Manticore usa 545 LUT (DICHIARATO, app. A.7):
  la soglia core × MHz ≥ 112.000 si raggiunge con 448 core a 250 MHz. Costo: +1-2 settimane, dentro il tetto.
- B2: tenere una parte delle istruzioni nella HBM (460 GB/s per FPGA, AMD) invece che nella memoria interna.
  Costo: +2 settimane, dentro il tetto.
- Ultima voce: decisione di Mirko prima di spendere per la fase 4.

**Fase 4, il numero vero sta sotto 3×** (spesa al massimo: 1.529,64 $)
- B1: se il numero è vicino (per esempio 2-3×), è già un risultato buono: si vende come 2× nel test lungo, e si
  lavora sul compilatore (RepCut, raggruppare gli scambi) per arrivare a 3×, senza nuove spese di hardware.
- B2: vendere per SoC medi su 1 FPGA e regressione (costo per test).
- B3: GPU (fase 2 B3).
- Ultima voce: decisione di Mirko.

**Fase 5, i testbench usano DPI o C++ che il motore non esegue** (spesa al massimo: 1.777,39 $)
- B1: far girare la parte C++/DPI sulla CPU della macchina e il chip sulle FPGA, scambiando dati a ogni ciclo con
  DMA, come i "bridge" di FireSim (documentazione FireSim: modello sulla CPU collegato alla FPGA con MMIO e DMA).
  Costo: +2-3 settimane, dentro il tetto della fase.
- B2: prima versione del prodotto solo per test sintetizzabili, come Parendi.

**Fase 6, il servizio non regge un design sconosciuto** (spesa al massimo: 2.043,54 $)
- B1: demo con design pubblici preparati prima (PicoRV32, Rocket, BOOM), presentata da Mirko.
- B2: 1-2 settimane in più per i casi che falliscono, con il sì di Mirko.

## 5. Perché queste durate (responsabilità della stima)

- Il pezzo più lungo è il compilatore (fase 2): Manticore ha impiegato un dottorato, ma il frontend (CIRCT) e il
  partizionamento (algoritmi pubblici, KaHyPar in Parendi) esistono già. Stima 4-6 settimane per un compilatore che
  funziona sui 3 design, non per uno completo.
- Il core in RTL (fase 3) è piccolo (Manticore: 545 LUT per core, app. A.7), ma la chiusura dei tempi su una FPGA
  grande è lenta: ogni sintesi dura ore. Le 5-7 settimane sono soprattutto attese di sintesi e prove.
- Le stime valgono per un lavoro fatto da Claude con Mirko che approva i passi; se i giri di revisione sono 3-5 per
  passo (come nella verifica), le durate vanno verso il valore alto.
- Rischio di sottostima più grande: il supporto ai testbench reali (fase 5) e il DPI. Lì le aziende grandi hanno
  messo anni; noi ne facciamo un sottoinsieme.

## 6. Costi: base e tetto (ogni spesa con il sì di Mirko)

**Prezzi** (MISURATI, listino ufficiale AWS, Price List Bulk API, US East, versione dell'11/12/2026, letto il
14/12/2026, `lab/rtl-fpga/dati/prezzi_aws_ufficiali_14-12.txt` e `prezzi_aws_storage_14-12.txt`): m7i.4xlarge (sintesi
Vivado, 16 vCPU, 64 GiB) 0,8064 $/h; f2.6xlarge (1 FPGA) 1,98 $/h; f2.48xlarge (8 FPGA) 15,84 $/h; disco EBS gp3
0,08 $/GB-mese; S3 Standard 0,023 $/GB-mese.

**Ore** (STIMATE, nessuna misura): base = ore del piano; **tetto = caso peggiore**: ogni sintesi dura il doppio (12 h
in fase 3, 16 h in fase 4), ore sulle FPGA × 1,5. Disco: 300 GB per ogni macchina accesa, cancellato allo spegnimento.
S3: 50 GB per 7 mesi. Dominio: 20 $ (stima). Conti in `lab/rtl-fpga/script/tetto_spesa.py`, rifatti in
`tetto_spesa_awk.sh`: stesso risultato.

| Fase | Ore base | Ore tetto | Base | Tetto | Tetto cumulato |
|---|---|---|---|---|---|
| 1-2 | nessuna, questa macchina | - | 0 $ | 0 $ | 0 $ |
| 3 (con 3a) | 30 sintesi × 6 h, 60 h f2.6xlarge, 2 h f2.48xlarge | 30 × 12 h, 90 h, 4 h | 303,59 $ | 546,79 $ | 546,79 $ |
| 4 | 20 sintesi × 8 h, 30 h f2.48xlarge | 20 × 16 h, 45 h | 610,47 $ | 982,85 $ | 1.529,64 $ |
| 5 | 40 h f2.6xlarge, 5 h f2.48xlarge | 60 h, 8 h | 159,88 $ | 247,76 $ | 1.777,39 $ |
| 6 | 10 h f2.48xlarge, dominio | 15 h, dominio | 178,73 $ | 258,09 $ | 2.035,49 $ |
| S3 | 50 GB × 7 mesi | uguale | 8,05 $ | 8,05 $ | |
| **Totale** | | | **1.260,72 $** | **2.043,54 $** | |

Fuori dal totale, solo con un sì a parte e il motivo: r7i.8xlarge (256 GiB, 2,1168 $/h) per un SoC grande in fase
1-2, 60 h = 127,01 $.

**Come il tetto diventa sicuro** (tre protezioni, perché AWS Budgets vede la spesa solo una volta al giorno e da solo
non basta: in un giorno una f2.48xlarge dimenticata costa 380,16 $):
1. ogni macchina parte con lo spegnimento automatico dal suo interno dopo le ore previste per quella sessione, con
   "InstanceInitiatedShutdownBehavior = terminate" (guida EC2): la macchina e il suo disco spariscono da soli;
2. un registro delle ore nel repo, aggiornato a ogni accensione: prima di accendere si controlla che la fase non
   superi il suo tetto; al tetto, stop e decisione di Mirko;
3. un budget AWS con allarme al 50% e 80% e un'azione automatica (policy che vieta di accendere nuove macchine) al
   100% del tetto della fase (guida AWS Budgets).
Creare il budget e le chiavi sull'account AWS chiede il sì di Mirko.

Perché le fasi 3-6 non si possono fare gratis: servono una FPGA VU47P vera (solo su F2, nessuna offerta gratuita
trovata finora) e la sintesi Vivado per quella FPGA. Prima di spendere, in fase 3: (1) il core si prova gratis in
simulazione con Verilator su questa macchina; (2) si controlla se la sintesi gira su una macchina gratuita; (3) si
chiedono i crediti gratuiti. AWS solo per quello che resta.

Lo storage del progetto Claude è pieno: immagini FPGA e risultati grossi vanno su S3 (costo a parte, piccolo) o
fuori dal repo; nel repo solo file piccoli.

## 7. Rischi principali

1. **Comunicazione tra le 8 FPGA** (fase 4): **verificato che passa solo dalla memoria della CPU** (AWS non supporta
   collegamenti diretti, `VERIFICHE-PIANO.md`). Per il 3× su lr10 ogni ciclo RTL ha 35,96 µs; il calcolo ne usa 21,28
   con l'efficienza media (5,78 con la migliore), quindi per lo scambio restano 14,68 µs (30,18 µs)
   (`budget_comunicazione.py`, rifatto in awk). Una lettura DMA piccola dalla memoria della CPU dura circa 0,5-1,2 µs
   su server Xeon (DICHIARATO, Neugebauer et al., SIGCOMM 2018, non su F2): sulla carta ci sta, ma va misurato su F2
   (passo 3a) prima di spendere per il core e la fase 4. Ripiego: SoC che stanno in 1 FPGA (memoria interna 42,6 MB = circa
   5,3 M istruzioni da 8 byte) e più FPGA usate per test diversi in parallelo. Il ripiego **non raggiunge l'obiettivo
   su lr10**: su 1 FPGA il tetto è 16,84 kHz (1,82× il miglior multithread) con l'efficienza migliore e 2,14 kHz con
   quella media; vale solo per SoC medi.
2. **Efficienza del compilatore:** da 1,71 a 6,29 cicli per istruzione x86 nei benchmark di Manticore; decide se un
   SoC grande sta o no. Si misura in fase 2, prima di spendere.
3. **Testbench dei clienti** in C++/DPI (il flusso normale di Chipyard usa molto il DPI): senza, il prodotto vale solo
   per test sintetizzabili. Fase 5 ne copre un sottoinsieme.
4. **Concorrenza:** VeriFire (FPGA su AWS, chip messo direttamente sulla FPGA), FireSim gratuito, GEM/Jacquard su
   GPU (5-40× dichiarati, Apache-2.0, nessuna sintesi FPGA). GEM è l'alternativa più pericolosa: stesso cliente,
   hardware più comune. Il nostro vantaggio da dimostrare: compilazione in minuti invece di ore e chip più grandi di
   una FPGA. In fase 4 il nostro numero va messo accanto a quello pubblicato da GEM sugli stessi tipi di design.
5. **Nessun cliente sentito prima di 5-6 mesi di lavoro:** è la scelta di Mirko (parla con i clienti con il prodotto in
   mano). Il rischio è costruire per un bisogno sbagliato; lo riducono le soglie di stop sui numeri, non sulla domanda.
6. **Clock della shell AWS:** la shell dà al nostro circuito un clock di 250 MHz [fonte: specifica della shell AWS,
   letta dal revisore, non da me]; frequenze più alte richiedono un clock generato da noi. I tetti usano 475 MHz e
   tutta la VU47P: sono ottimisti.
7. **Licenza Vivado:** AWS dice che l'AMI per sviluppatori FPGA ha una licenza gratuita per lo sviluppo F1/F2 su EC2
   (re:Post). La VU47P non è nominata: si conferma con la prima sintesi del passo 3a.
8. **Durata:** stima mia; se una fase supera la durata alta del 50%, lo dico a Mirko con il motivo.

## 8. Cosa NON fa questo piano

- Non contatta clienti né aziende (Mirko parla con i clienti solo con il prodotto in mano, fase 6).
- Non copre SystemVerilog completo, UVM, timing, più domini di clock (dopo la fase 6).
- Non sceglie il prezzo di vendita (decisione di Mirko, dopo i numeri della fase 4).

## 9. Revisione

Vedi `docs/rtl-fpga/PIANO-revisione.md`.
