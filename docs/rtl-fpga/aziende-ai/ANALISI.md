# Aziende che fanno chip per l'IA: cosa potrebbe fare Fenvix per loro (17/12/2026)

Richiesta di Mirco (17/12, 13:34 UTC, thread "Analizzare aziende chip AI per Fenvix", sì inoltrato dal coordinatore
alle 13:35): analisi delle 13 aziende, solo fonti pubbliche, 0 €, niente contatti. Solo ricerca: nessun file del
motore, del compilatore, dell'interprete o della fase in corso è stato toccato o fatto girare. Conti in
`calcoli/conta.py` (uso: `cd calcoli; python3 -I conta.py aziende.csv`), rifatti a parte in `calcoli/conta.awk` e `calcoli/parendi.awk` (stessi numeri, formato un po' diverso:
`risultato_conta.txt`, `risultato_conta_awk.txt`, `risultato_parendi_awk.txt`); ore delle prove in `calcoli/ore.py`
e `calcoli/ore.awk`; conti piccoli in `conta.py` punto 4 e `calcoli/piccoli.awk`. Etichette: MISURATO (l'ho contato io sulle fonti), DICHIARATO (lo dice l'azienda o il
venditore di strumenti), RIPORTATO (lo dice una fonte terza o un altro file del repo), STIMATO (ragionamento mio).

**Cosa vendiamo e a chi (riga di riferimento, `PIANO-v4.md` §2):** ore di simulazione RTL più veloci di Verilator,
dentro la CI, a startup di chip (RISC-V, IA) che usano Verilator e non comprano emulatori. Qui si guarda solo come
queste 13 aziende fanno i chip e li verificano.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (letto il 17/12/2026):** le pagine citate in ogni scheda (annunci di lavoro, articoli tecnici, articoli
  di stampa, comunicati, storie dei venditori di strumenti, GitHub di Tenstorrent). I conteggi della tabella §2 sono
  fatti da un programma sul file `calcoli/aziende.csv` e rifatti con awk. Per le 7 aziende già nel file
  `lab/rtl-fpga/testbench-clienti/aziende.csv` ho riletto l'annuncio o ne ho letto uno nuovo.
- **NON verificato (dati che non esistono in pubblico o che non ho trovato):** quanto pesa davvero ogni chip in porte
  logiche (nessuna delle 13 lo pubblica); le velocità e i tempi di compilazione degli emulatori di queste aziende
  (l'unico numero pubblico è di Samsung, §3); il flusso di verifica interno completo (un annuncio dice cosa si chiede a
  chi entra, non tutto il flusso); RISC-V trovato solo in Tenstorrent; Positron usa core Armv9 (0); per le altre 11 non trovato ("n" nel CSV, non vuol
  dire "no"; FuriosaAI nomina sottosistemi "ARM/RISC-V" nell'annuncio DV, senza dire quale).
- **Tutte le idee della §5 sono da provare.** Nessuna è stata provata sul motore in questo lavoro (regola: niente
  prove senza il sì di Mirco al passo preciso).

## 1. In breve

1. **Undici aziende su tredici nominano un emulatore, dodici su tredici un emulatore o un prototipo su FPGA**
   (MISURATO, `risultato_conta.txt`; 10 su 13 senza il "potentially" di Taalas). ZeBu o Palladium per nome: 8 su 13
   (Etched, SambaNova, Tenstorrent, Positron, Cerebras, FuriosaAI, Celestial AI, Enfabrica). Che l'azienda **possieda**
   l'emulatore è provato solo per Etched (16 unità di ZeBu Server 5, DICHIARATO da Synopsys): un annuncio chiede
   un'esperienza, non dice cosa c'è in casa. Nessun emulatore nominato: **Fractile** ("Cocotb (used for all our
   testbench collateral), Verilator, Icarus Verilog") e **Olix** (cocotb e UVM, solo prototipo su FPGA). Verilator
   compare in 2 su 13 (Fractile e Tenstorrent, quest'ultima nel codice pubblico su GitHub). UVM nominato in 12 su 13,
   richiesto davvero in 9 su 13 (senza Fractile ed Enfabrica, dove è desiderabile o preferito, e Groq, dove è "not
   required"; Positron: annuncio DV non letto).
2. **Da CEO, non sono d'accordo con il cliente del piano come è scritto oggi, per questo gruppo.** "Startup di chip
   IA che usano Verilator e non comprano emulatori", fra queste 13, sono Fractile e, in parte, Olix. Attenzione al
   campione: sono 13 aziende scelte da Mirco e quasi tutte molto finanziate (Fractile 720 M$ di serie C, Etched 800 M$
   raccolti); il campione più largo di `../testbench-clienti/STIMA.md` ha 5 aziende su 19 senza
   emulazione né prototipi. Non è un motivo per fermare niente: cambia **dove** ci mettiamo con chi ha l'emulatore.
   Il posto possibile è **in mezzo**, fra il simulatore (lento) e l'emulatore (veloce, ma si compila in ore e si
   divide fra molti): blocchi e sottosistemi, regressioni che ripartono a ogni modifica dell'RTL. **Oggi però non
   posso dire se lì vinciamo**: dipende da tre numeri che non ci sono (punto 3), quindi è un'ipotesi da misurare, non
   una conclusione.
3. **Cosa sappiamo e cosa no sul confronto con emulatore e Verilator.**
   - **Velocità di corsa: l'emulatore vince di molto,** 21,6-50,4 volte il nostro traguardo (Palladium Z2 a 600-1.400
     kHz nell'articolo Samsung, contro 27,8 kHz su lr10; 71,9 volte con l'emulatore su FPGA a 2.000 kHz; STIMATO con
     `conta.py`).
   - **Compilazione dell'emulatore: le fonti si contraddicono.** Samsung (RIPORTATO, a livello di porte) misura 8-18 h
     su SoC da 1-2 miliardi di porte e 42:36 h su un flusso RTL; Cadence dichiara "Up to 140 million gates per hour
     with a single workstation for RTL" per Palladium Z1 ([scheda](https://newstaging.cadence.com/content/dam/cadence-www/global/en_US/documents/tools/system-design-verification/palladium-z1-ds.pdf))
     e "compiling 10 billion gates in under 10 hours" per Palladium Z2 (DICHIARATO, [annuncio 06/04/2021](https://eejournal.com/industry_news/cadence-unveils-next-generation-palladium-z2-and-protium-x2-systems-to-dramatically-accelerate-pre-silicon-hardware-debug-and-software-validation)).
     E la compilazione cresce con la taglia: su un **blocco** (il nostro posto) può essere molto più corta che su un chip
     intero. Nel tempo del nostro flusso misurato (2.202-2.711 s) Palladium Z1, con 140 milioni di porte all'ora, compila
     circa 86-105 milioni di porte; Palladium Z2, con circa 1 miliardo di porte all'ora (10 miliardi in 10 h), ne compila
     circa 612-753 milioni (conto in `conta.py` punto 3, STIMATO dai numeri DICHIARATI). Con i numeri di Cadence, quindi,
     sotto qualche centinaio di milioni di porte l'emulatore attuale compila già più in fretta di noi; con quelli di
     Samsung no. Per questo il punto resta aperto.
   - **Compilazione nostra: una sola misura.** Sul Rocket a 64 core: elaborazione 54 s, conversione 144-298 s,
     compilazione per 8 FPGA 2.004-2.359 s, in tutto 0,61-0,75 h (MISURATO nel repo:
     `lab/rtl-fpga/fase1/risultati/misura-core-64.txt`, `lab/rtl-fpga/fase2/risultati/catene-mux.txt`,
     `../fase2/SPOSTA.md`; le parti vengono da corse diverse, quindi vale l'ordine di grandezza). Verilator sullo stesso
     chip: 754,9 s per **due** compilazioni di fila (`lab/rtl-fpga/fase1/prova_rocket.py`, con `x_assign` 0 e 1), circa
     377 s per una (STIMATO): Verilator si compila prima di noi. Per il SoC grande il piano mette 60 h di macchina
     r7i.8xlarge (256 GB) e 2,5 giorni di calendario (`../PIANO-v4.md`, fase 4): è un budget del piano, non una misura.
   - **Velocità nostra con i banchi dei clienti:** scende da 3 a 1,4-2,1 volte Verilator con UVM e 1,25-2,3 con cocotb
     (STIMATO in `../testbench-clienti/STIMA.md`); UVM nel piano viene dopo la fase 4 e dopo il lavoro sui più clock.
   - **La taglia conta anche contro Verilator:** il metodo "molti core" perde sui design piccoli e vince su quelli
     grandi. Nei dati di Parendi (RIPORTATO, `lab/rtl-fpga/dati/parendi_tab3.csv`; rapporti in `conta.py` e
     `parendi.awk`; nei design srN e lrN di Parendi N è il lato della maglia e i core Rocket sono N × N − 3, come in
     `../fase2/PROGETTO-fase2.md`) Parendi diviso il miglior Verilator vale 0,49-0,52 a 1 core (sr2, lr2), 0,96-1,08 a
     6 core (sr3, lr3), 1,31-1,55 a 13 core, 2,10-2,13 a 22 core, e supera 3 da sr7 (46 core piccoli) e lr8 (61 core
     grandi), fino a 4,13 su lr10 (97 core). Il nostro motore punta a 3,0 su lr10, sotto Parendi:
     la soglia per noi è più alta, e non è misurata.
   - **Conclusione da CEO:** il posto "in mezzo" esiste solo per blocchi abbastanza grandi da battere Verilator con il
     banco del cliente, e abbastanza piccoli da entrare nelle nostre FPGA, **e** solo se l'emulatore su quei blocchi
     si compila più lentamente di noi. Nessuna delle tre cose è dimostrata. Non è un motivo per chiudere niente: sono
     tre misure, due delle quali (la nostra compilazione al crescere della taglia, I1, e la nostra velocità sui chip
     del banco) sono già nelle prove proposte o nel piano.
4. **Il chip intero di queste aziende non entra nelle nostre 8 FPGA** (STIMATO: Etched usa 16 emulatori per Sohu
   intero; noi puntiamo a lr10 su 8 FPGA). Quindi l'offerta per loro è a livello di **tile, cluster e sottosistema**,
   non di chip intero. Questo è un limite da dire, non da nascondere.
5. **Sei idee concrete e provabili a 0 € sul motore** (§5), tutte nate dalle fonti (una settima, I4, scartata dopo
   la revisione: il motore oggi non la può fare). Le tre che consiglio di provare per prime: **I1 una tile compilata
   una volta** (8 aziende su 13 hanno blocchi ripetuti; attacca proprio il tempo di compilazione del punto 3), **I5
   divisione sul confine fra die** (tocca il punto aperto tecnico più grande di `../HANDOFF.md` §3, lo scambio fra le
   8 FPGA), **I7 un banco cocotb vero di Tenstorrent** (codice pubblico Apache 2.0, gira già su Verilator).
6. **Dove Fenvix non serve, detto chiaro:** parti analogiche e fotoniche (Lightmatter, con modelli RNM/AMS, e Celestial AI,
   il motore è solo digitale a due stati); avvio di sistemi operativi sul chip intero prima del silicio (lì
   l'emulatore va 21,6-50,4 volte più veloce del nostro traguardo, 71,9 su FPGA).

## 2. Tabella delle 13 aziende

1 = trovato nelle fonti lette; 0 = la fonte dice di no o non lo nomina; n = non trovato. Le colonne della verifica
contano lo strumento nominato in almeno una fonte. MISURATO su `calcoli/aziende.csv`.

| Azienda | Stato (dic. 2026) | Tile ripetute | Memoria impilata o HBM | Più chip/die | UVM | cocotb | Verilator | Emulatore | Prototipo FPGA |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Etched | indipendente | 1 (brevetto) | 1 | 1 | 1 | 0 | 0 | 1 ZeBu | 1 HAPS |
| SambaNova | indipendente | 1 | 1 | 1 | 1 | 0 | 0 | 1 Palladium | 1 |
| Fractile | indipendente | n | 1 | n | desiderabile | 1 | 1 | 0 | 0 |
| Tenstorrent | indipendente | 1 | n | 1 | 1 | 1 | 1 | 1 | 1 |
| Positron | indipendente | 1 (matrice sistolica) | 0 (LPDDR5x) | 1 | n | 0 | 0 | 1 Palladium | 0 |
| Olix | indipendente | n | 1 | 1 | 1 | 1 | 0 | 0 | 1 |
| Cerebras | indipendente | 1 | 0 (SRAM sul wafer) | n | 1 | 0 | 0 | 1 | 0 |
| Groq | licenza a Nvidia | 1 | 0 (solo SRAM) | 1 (moduli C2C) | non richiesto | 0 | 0 | 1 | 0 |
| FuriosaAI | indipendente | 1 | 1 | n | 1 | 0 | 0 | 1 ZeBu, Palladium | 0 |
| Taalas | indipendente | n | n | n | 1 | 0 | 0 | "potentially" | 0 |
| Lightmatter | indipendente | 1 | 0 (interposer, non memoria) | 1 | 1 | 0 | 0 | 1 | 0 |
| Celestial AI | comprata da Marvell | n | 0 (chiplet ottico, non memoria) | 1 | 1 | 0 | 0 | 1 | 1 Protium |
| Enfabrica | comprata da Nvidia | n | n | n | preferito | 0 | 0 | 1 | 0 |

Totali (MISURATO, `risultato_conta.txt`, uguale a `risultato_conta_awk.txt`): tile ripetute 8/13 (una matrice
sistolica conta come blocchi ripetuti, quindi anche Positron); memoria impilata o HBM 5/13; più chip o die 8/13;
UVM nominato 12/13, richiesto davvero 9/13; cocotb 3/13; Verilator 2/13; simulatore commerciale nominato 3/13;
emulatore 11/13 (10 senza il "potentially" di Taalas); ZeBu o Palladium per nome 8/13; emulatore o prototipo FPGA
12/13; RISC-V trovato 1/13 (Tenstorrent); indipendenti 10/13 (Groq è contata a parte per la licenza a Nvidia, ma la fonte dice
che resta una società indipendente: con Groq sono 11/13).
Nota sul file vecchio `lab/rtl-fpga/testbench-clienti/aziende.csv`: lì Olix ha emulazione = 1, ed è giusto, perché
quella colonna vuol dire "emulazione o prototipo FPGA" (`mappa.py`); qui le due cose sono in colonne separate.

## 3. Dove soffrono nella verifica (cosa dicono le fonti)

Le frasi sono citate dagli annunci e dalle storie dei venditori; i dolori sono quelli scritti, non inventati.

| Dolore | Chi lo scrive | Citazione e fonte |
| --- | --- | --- |
| La simulazione non arriva dove serve | SambaNova | "scenarios that simulation cannot reach in useful time" ([annuncio emulazione](https://jobs.abven.com/companies/sambanova-systems-2/jobs/90329119-senior-principal-hardware-emulation-engineer)) |
| Il software aspetta il modello | SambaNova | "When the model is fast, accurate, and available, three organizations move faster; when it is not, they wait." (stesso annuncio) |
| Tempi di giro | SambaNova | "profile and remove bottlenecks in models, transactors, and testbench collateral so turnaround stays fast" (stesso annuncio) |
| Compilazione dell'emulatore a miliardi di porte | Positron | partizione e compilazione su Palladium multi-rack, prevedibilità dei tempi e "compile efficiency at multi-billion-gate scale" (parafrasi della pagina [Lead Emulation Engineer](https://builtin.com/job/lead-emulation-engineer/8431701), tolta il 24/04/2026) |
| Costruire il modello costa macchine | Etched | 48 server attorno ai 16 ZeBu: 16 per l'esecuzione, **32 per la costruzione del modello** ("model build"); iterazione del software da 6 a 2 minuti; 40 sviluppatori, più di 30 corse di validazione all'ora (DICHIARATO, [Synopsys](https://www.synopsys.com/blogs/chip-design/bumblebee-moment-ai-silicon.html)) |
| Dividere su più FPGA | Etched | "partitioning, multi-FPGA timing closure, clocking, memory mapping, and full-chip assembly"; "Close timing on a partition that doesn't want to close"; "Trace issues across FPGA boundaries" ([Emulation Engineer HAPS](https://jobs.primary.vc/companies/etched/jobs/81280202-emulation-engineer)) |
| Pezzi di chip pronti per il software prima | Etched | "Stand up new subsystem configurations so more of the chip is available to software earlier" (stesso annuncio) |
| Bug nascosti negli angoli | Etched | "deep corner-case bugs", "proof convergence" ([Formal Verification DV](https://jobs.primary.vc/companies/etched/jobs/82249255-formal-verification-dv)) |
| La verifica è il grosso del lavoro | Tenstorrent (dato di Cadence) | "over 60% of the engineering hours spent developing a chip go toward design verification" (DICHIARATO, [Cadence](https://www.cadence.com/en_US/home/resources/success-stories/how-tenstorrent-accelerates-its-ai-chip-development.html)) |
| Il simulatore interno non mostra niente | Tenstorrent (dato di terzi) | il simulatore C++ interno `ttsim` non ha "trace, dump, or timeline entry point" (RIPORTATO, [EPCC, arXiv 2611.04740](https://arxiv.org/pdf/2611.04740)); è un modello del software, non dell'RTL |
| Rigiocare i guasti del silicio | SambaNova, Enfabrica | "reproduce post-silicon issues on emulation when lab debug needs a controllable, fully visible model" (SambaNova); riprodurre "failures seen in real silicon on the emulator" ([Enfabrica](https://builtin.com/job/hardware-emulation-engineer/2722018)) |
| Stessi stimoli fra simulazione ed emulazione | Enfabrica | "correlate stimulus between simulation and emulation" (stesso annuncio) |
| Clock e domini diversi | Olix, Taalas, SambaNova | "verifying designs operating in GHz-class clock domains, including CDC/RDC analysis" ([Olix](https://olix.com/careersatolix/digital-design-verification-engineer)); "clock domain crossing" ([Taalas](https://taalas.com/position/digital-design-verification-engineer/)); "clocking, and recovery across multiple subsystems" ([SambaNova DV](https://jobs.abven.com/companies/sambanova-systems-2/jobs/90433780-design-verification-engineer)) |
| Analogico e fotonico | Lightmatter | "Real Number Modeling (RNM) and AMS verification methods", "strong emphasis on emulation" ([annuncio](https://job-boards.greenhouse.io/lightmatter/jobs/5026014008)) |

**Numeri di riferimento sugli emulatori (RIPORTATO, unica fonte pubblica trovata con numeri misurati da un utente; i numeri DICHIARATI da Cadence sono nel §1 punto 3):** Samsung, "Expedited
Gate Level Verification", [DVCon India 2024](https://dvcon-proceedings.org/wp-content/uploads/5B1-DVCon_India_2024_Final_Paper_3974.pdf):
tabella I ("FPGA vs ASIC Emulators Comparison", SoC di circa 1,5 miliardi di porte): emulatore "ASIC" (Palladium Z2
per deduzione: l'articolo dice di lavorare su Palladium Z2, la tabella dice solo ASIC)
18 h di compilazione e 600 kHz, emulatore FPGA 24 h e 2.000 kHz; tabella IV, flusso "ASIC": SoC da 1 miliardo di
porte 12 h a 1.100 kHz e 8 h a 1.400 kHz (con le loro ottimizzazioni), SoC da 2 miliardi 18 h a 780 kHz e 13 h a
1.050 kHz (coppie lette come nella tabella). Sono SoC Samsung, non chip IA, e **tutti questi numeri sono di
emulazione a livello di porte (netlist)**, non di RTL: la stessa tabella II dà 42:36 h per il flusso RTL e 4:57 h per
quello netlist, su un design non detto. Uso solo l'ordine di grandezza della velocità.

**Perché non c'è più un conto "noi contro l'emulatore" sul tempo al risultato.** Le versioni precedenti di questo
file lo facevano con i tempi di Samsung (chip interi, a livello di porte); la revisione (giri 2-4) ha mostrato che
sui blocchi non vale: la compilazione dell'emulatore cresce con la taglia e Cadence dichiara tempi molto più corti.
Senza un numero di compilazione dell'emulatore sui blocchi, il conto sarebbe solo una scelta di ipotesi. Resta la
domanda, scritta nel §1 punto 3 con le tre misure che servono.

## 4. Schede delle aziende

Formato: chip (com'è fatto) · verifica (strumenti nominati) · dolori · cosa potrebbe fare Fenvix (rimando alle idee
della §5). Numeri DICHIARATI dall'azienda salvo dove scritto.

### 4.1 Etched (Sohu, solo transformer)
- **Chip:** ASIC per soli transformer; prima versione A0 funzionante al primo giro su TSMC N4P, più di 400 persone,
  oltre 1 miliardo $ di contratti (DICHIARATO, [TNW 30/06/2026](https://thenextweb.com/news/etched-800-million-jane-street-tsmc-inference-chip));
  144 GB per chip, server da 8 chip, "500,000+ tokens per second" su Llama 70B (DICHIARATO, riportato in
  [wafer.substack](https://wafer.substack.com/p/breaking-down-etcheds-sohu)). Brevetti: matrice sistolica più un
  circuito per l'attenzione con HBM dedicata (US20240419516A1) e chip identici affiancati che formano una matrice più
  grande, per esempio 4 chip 100×100 → 100×400 (US20240378175A1) (RIPORTATO dallo stesso articolo; è un brevetto, non
  la scheda tecnica di Sohu).
- **Verifica:** UVM e SystemVerilog ([annuncio DV](https://builtin.com/job/design-verification-engineer/6461601));
  formale con JasperGold, VC Formal o Questa Formal; emulazione ZeBu Server 5 (16 unità, chip intero, Llama 8B con un
  milione di token, confronto bit per bit con un modello C di riferimento) e prototipo HAPS su più FPGA.
- **Dolori:** costruzione del modello (32 server solo per quello), divisione su più FPGA e timing delle partizioni,
  pezzi del chip da dare al software prima.
- **Fenvix:** I1 (matrici ripetute), I5 (chip identici affiancati = confine naturale), I6 (confronto bit per bit con
  il modello C, ma su blocchi e senza costruire l'emulatore).

### 4.2 SambaNova (RDU, SN40L e SN50)
- **Chip:** SN40L su TSMC 5 nm, 2 die per socket, **1.040 PCU e 1.040 PMU** per socket (tile di calcolo e di
  memoria ripetute), 520 MiB di SRAM, 64 GiB di HBM, fino a 1,5 TiB di DDR; nodo da 8 socket
  (DICHIARATO, [arXiv 2405.07518](https://arxiv.org/html/2405.07518v2)). SN50 annunciato il 24/02/2026: memoria a
  tre livelli, fino a 256 acceleratori collegati, 350 M$ raccolti, collaborazione con Intel (DICHIARATO,
  [SiliconANGLE](https://siliconangle.com/2026/02/24/sambanova-steps-challenge-nvidia-new-chip-350m-funding-powerful-ally-intel/)).
- **Verifica:** SystemVerilog e UVM per il controllo e l'avvio del chip; emulazione Palladium, Veloce o ZeBu
  ("Depth on Cadence Palladium"), co-emulazione, prototipi su FPGA.
- **Dolori:** i più espliciti di tutti (§3): simulazione troppo lenta, software che aspetta, tempi di giro,
  guasti del silicio da rigiocare con visibilità piena.
- **Fenvix:** I1 (PCU e PMU ripetute), I5 (2 die per socket), I6 (rigioco con visibilità: il nostro debug a
  fotografia, `../debug-e-luce/memo-debug-v4.md`).

### 4.3 Fractile (calcolo vicino alla memoria)
- **Chip:** calcolo in memoria; nel 2026 "DRAM impilata sopra ogni chip", cambio di strada ("pivot"); primi chip e
  sistemi nel 2027; 720 M$ di serie C (RIPORTATO, [TechCrunch 11/11/2026](https://techcrunch.com/2026/11/11/with-720m-round-britains-fractile-gets-a-leg-up-in-the-race-for-ai-chips/));
  23 persone a ottobre 2024 (RIPORTATO, [DCD](https://www.datacenterdynamics.com/en/analysis/fractile-ai-chip-startup-inference-pat-gelsinger/)).
- **Verifica:** "Cocotb (used for all our testbench collateral), Verilator, Icarus Verilog"; UVM o SystemC solo
  desiderabili; Bazel; formale e SVA ([annuncio](https://job-boards.eu.greenhouse.io/fractile/jobs/4874020101)).
  Nessun emulatore nominato.
- **Dolori:** l'annuncio parla di qualità dei rilasci RTL e di costi del tape-out, non di velocità.
- **Fenvix:** è **la più vicina al cliente del piano** fra le 13 (l'altra è Olix, che però usa anche UVM e prototipi su FPGA). I7 (cocotb sul motore, `../testbench-clienti/STIMA.md`)
  e la velocità pura contro Verilator sono esattamente quello che chiede. Con un chip con DRAM impilata, servirà un
  modello della DRAM accanto al motore (come FireSim fa con la memoria): non studiato qui.

### 4.4 Tenstorrent (Wormhole, Blackhole, chiplet)
- **Chip:** Blackhole con 768 core RISC-V (DICHIARATO, titolo del
  [Register/RISC-V International](https://riscv.org/blog/tenstorrents-blackhole-chips-boast-768-risc-v-cores-and-almost-as-many-flops/));
  ogni tile Tensix ha SRAM L1, cinque piccoli core RISC-V e un coprocessore; la scheda p150 usata da EPCC ha 120 tile
  funzionanti (RIPORTATO, [arXiv 2611.04740](https://arxiv.org/pdf/2611.04740)). Guida l'ecosistema di chiplet Open
  Chiplet Atlas: il "Harness" (RTL) è pubblico in beta dal 22/10/2026, Apache 2.0
  ([GitHub tt-oca-harness](https://github.com/tenstorrent/tt-oca-harness)).
- **Verifica:** UVM, Python e C/C++ ([annuncio](https://job-boards.greenhouse.io/tenstorrent/jobs/5004671007));
  emulazione "Palladium, Veloce, ZeBu, HAPS, custom FPGA emulation solutions" e "commercial and open-source emulation
  platforms" ([annuncio emulazione](https://jobs.entrepreneurs.utoronto.ca/companies/tenstorrent/jobs/51112239-sr-staff-engineer-emulation-validation-lead));
  ISS Whisper in passo con l'RTL ([kit 2022](https://tenstorrent.com/newsroom/tenstorrent-announces-riscv-core-verification-kit)).
  **Nel codice pubblico (MISURATO, letto il 17/12):** `hw/sys/smc/dv/smc_sim_cfg.toml` dice
  `default_framework = "cocotb"` (cocotb/PyUVM), `default_tool = "verilator"`, `tools = ["vcs", "verilator", "xcelium"]`;
  il flusso SV-UVM (`--framework uvm`) parte da VCS ma ha `tools = ["vcs", "verilator"]` ("runs on VCS and
  Verilator", revisore esterno giro 1); la ricerca su GitHub trova anche `uvm_dpi_verilator.cc` (UVM su Verilator) e i flussi CI di
  `tt-riscv-dbg` su Verilator.
- **Dolori:** il README dei sostituti per Verilator spiega che un sincronizzatore a 3 stadi va rimpiazzato perché "the
  product cell shows X there on a four-state simulator" (stessa cartella, `verilator_stubs/README.md`): domini di
  clock e valori X sono la parte faticosa anche per loro.
- **Fenvix:** I7 (il loro banco cocotb pubblico come prova vera), I1 (tile Tensix), I5 (chiplet), I6 (passo con
  l'ISS).

### 4.5 Positron AI (Atlas su FPGA, Asimov ASIC)
- **Chip:** Atlas di prima generazione = 4 FPGA Altera Agilex-7M con 32 GB di HBM2e ciascuna (RIPORTATO,
  [EE Times Asia 26/02/2025](https://www.eetasia.com/startup-takes-on-nvidia-with-fpga-based-ai/)); Asimov: una
  matrice sistolica 512×512 a 2 GHz con core Armv9 (non RISC-V), LPDDR5x da 864 GB a 2,3 TB per chip, 400 W,
  "Titan" da 4 chip, spedizioni nel 2027 (DICHIARATO, [The Register 04/02/2026](https://www.theregister.com/2026/02/04/positron_hbm_no_need/)).
- **Verifica:** Palladium Z1/Z2/Z3, SCE-MI e DPI per co-simulazione, Verdi e SimVision (pagina del Lead Emulation
  Engineer). L'annuncio DV non l'ho potuto leggere (il link porta alla pagina generale delle offerte): UVM "n".
- **Dolori:** compilazione e divisione su Palladium a miliardi di porte; firmware e sistema operativo mesi prima del
  tape-out.
- **Fenvix:** poco a livello di chip intero; la matrice sistolica 512×512 è fatta di elementi uguali (per questo
  conta fra le tile ripetute, I1), ma non sappiamo come è divisa dentro. I5 sulla Titan a 4 chip.
  Da notare: Positron conosce bene le FPGA (il primo prodotto è su FPGA), quindi capirebbe il nostro metodo.

### 4.6 Olix (DX-1 e AX-1, SRAM e ottica)
- **Chip:** il sistema X-1 ha due chip, DX-1 (mixture of experts) e AX-1 (attenzione); SRAM impilata,
  interconnessione ottica, compilatore deterministico ([annuncio DV](https://olix.com/careersatolix/digital-design-verification-engineer));
  modello tenuto in SRAM, ottica "slow and wide", più di 10.000 token/s su 100 miliardi di parametri, spedizioni nella
  prima metà del 2027, 312 M$ a 3,3 miliardi di valutazione (DICHIARATO, [SiliconANGLE 03/08/2026](https://siliconangle.com/2026/08/03/netflix-co-founder-backs-312m-round-optical-inference-appliance-maker-olix/)).
- **Verifica:** SystemVerilog/UVM e CocoTB, simulazione RTL e a porte, SVA, formale (Jasper gradito), CDC/RDC, UPF,
  prototipo su FPGA. Nessun emulatore nominato.
- **Dolori:** ingressi a più miliardi di campioni al secondo, flussi di dati continui, progetti in domini di clock
  a GHz con analisi CDC/RDC (parafrasi dell'annuncio; testo: "verifying designs operating in GHz-class clock domains,
  including CDC/RDC analysis").
- **Fenvix:** I7 (cocotb), I5 (due chip), I6 (compilatore deterministico: confronto ciclo per ciclo). Limite: i
  domini di clock a GHz sono proprio quello che il motore oggi non fa (un solo clock).

### 4.7 Cerebras (wafer intero)
- **Chip:** WSE-3, 4.000 miliardi di transistor, TSMC 5 nm, 900.000 core attivi, 44 GB di SRAM (DICHIARATO,
  [comunicato 13/03/2024](https://www.cerebras.ai/press-release/cerebras-announces-third-generation-wafer-scale-engine));
  970.000 core fisici, ciascuno circa 0,05 mm², core di riserva e strade ridondanti attorno ai difetti (DICHIARATO,
  [blog 13/01/2025](https://cerebras.ai/blog/100x-defect-tolerance-how-cerebras-solved-the-yield-problem)).
- **Verifica:** "SystemVerilog testbench, DPI and UVM", simulazione, emulazione e silicio
  ([annuncio DV](https://builtin.com/job/design-verification-engineer/9617530)); ZeBu/Palladium/Veloce in modo TBA e
  ICE, "loading bin and elf in CPU memory and execution with self checking"
  ([annuncio emulazione](https://builtin.com/job/emulation-engineer/3966589), tolto il 15/03/2025).
- **Dolori:** nessuno scritto in modo esplicito.
- **Fenvix:** I1 è il caso estremo (un core ripetuto quasi un milione di volte), I3 (core di riserva). Ricordo che
  WaferSim (solo simulato, mai su un Cerebras vero) simula l'RTL su un modello di Cerebras: 11,2 volte il miglior Verilator su un design, 29,4 con 4 copie dello stesso
  design (RIPORTATO in `docs/memos/rtl-fpga-verifica-14-12.md`): le copie identiche aiutano anche loro.

### 4.8 Groq (LPU)
- **Chip:** 14 nm, 25×29 mm, 26,8 miliardi di transistor, 220 MiB di SRAM, 900 MHz; 20 "superlane" da 16 corsie,
  88 fette di memoria, 4 piani MXM 320×320, moduli C2C per lo scambio fra chip; prestazioni "deterministic and
  precisely predictable"; gli autori scrivono "we can project the performance ... to the cycle" (DICHIARATO,
  [ISCA 2020](https://groq.com/wp-content/uploads/2024/02/2020-Isca.pdf)).
- **Stato:** licenza non esclusiva a Nvidia per circa 20 miliardi $ e assunzione del fondatore (RIPORTATO,
  [Tom's Hardware 29/12/2025](https://www.tomshardware.com/tech-industry/semiconductors/nvidia-confirms-20-billion-groq-deal-to-bolster-ai-inference-dominance));
  la LPU 3 la presenta Nvidia; Groq resta come cloud (650 M$, giugno 2026, RIPORTATO,
  [SiliconANGLE](https://siliconangle.com/2026/06/22/inference-chip-startup-groq-raises-650m-grow-cloud-platform/)).
  Non ho trovato se Groq progetti ancora chip suoi.
- **Verifica:** UVM "Highly valued, not required", formale, netlist, UPF, "simulation, emulation and silicon"
  ([annuncio](https://job-boards.greenhouse.io/groq/jobs/6623938003)).
- **Fenvix:** oggi probabilmente non è un cliente (STIMATO dallo stato). Sulla carta valgono I1 (superlane e fette
  ripetute), I5 (moduli C2C) e I6 (determinismo).

### 4.9 FuriosaAI (RNGD)
- **Chip:** TSMC 5 nm, 48 GB di HBM3 in 2 pile, 1,5 TB/s, 150 W; ogni elemento ha un core scalare e una Tensor Unit
  con **64 fette attive più una di riserva** (65 fisiche), 512 KB per fetta, 256 MB in tutto il chip (DICHIARATO,
  riportato da [Chips and Cheese, Hot Chips 2024](https://chipsandcheese.com/p/furiosaais-rngd-at-hot-chips-2024-accelerating-ai-with-a-more-flexible-primitive)).
- **Verifica:** UVM da zero, Python, Chisel come plus, PCIe, UCIe, DDR, sottosistemi ARM o RISC-V
  ([annuncio DV](https://furiosa.ai/jobs/design-verification-engineer)); ZeBu e Palladium per il prossimo NPU
  ([annuncio emulazione](https://furiosa.ai/careers/hardware---senior-emulation-engineer)).
- **Fenvix:** I1 (fette ripetute), I3 (la fetta di riserva: ogni scelta della fetta spenta è una configurazione da
  provare). Chisel in casa: il nostro convertitore legge già FIRRTL (Rocket e Gemmini, fase 1).

### 4.10 Taalas (modello scritto nel silicio)
- **Chip:** HC1, TSMC N6, 815 mm², 53 miliardi di transistor (RIPORTATO dall'autore); pesi di Llama 3.1 8B in una ROM
  di maschera, SRAM per la cache KV; per cambiare modello si cambiano "two layers of metal"; dai pesi alle schede "in
  two months"; 25 persone; 17.000 token/s (DICHIARATO, [Next Platform 19/02/2026](https://www.nextplatform.com/2026/02/19/taalas-etches-ai-models-onto-transistors-to-rocket-boost-inference/4092140)).
- **Verifica:** "Create UVM, C and python testbenches"; formale ed emulazione "potentially"; CDC
  ([annuncio](https://taalas.com/position/digital-design-verification-engineer/)).
- **Dolori:** non scritti; STIMATO: ogni modello è un chip nuovo, da verificare in due mesi, con quasi tutta l'area in
  una ROM.
- **Fenvix:** poco oggi. L'idea naturale (pesi come memoria caricata, non come logica) il motore non la può fare e
  Verilator la fa già con `$readmemh`: vedi I4 in "Cosa non propongo" (§5).

### 4.11 Lightmatter (fotonica)
- **Chip:** Passage M1000, interposer attivo 3D a 8 tile, 114 Tbps ottici, 256 fibre (DICHIARATO,
  [comunicato 31/03/2025](https://www.businesswire.com/news/home/20250331220170/en/Lightmatter-Unveils-Passage-M1000-Photonic-Superchip-Worlds-Fastest-AI-Interconnect)).
- **Verifica:** UVM, Xcelium/ModelSim/Questa/VCS, emulazione, RNM e AMS per digitale, analogico e fotonico.
- **Fenvix:** **poco.** La parte che li fa soffrire (analogico e fotonico) il motore non la tratta. Solo la parte
  digitale di controllo, che è piccola (STIMATO). Lo scrivo per non vendere quello che non abbiamo. Sulla carta: I1
  (8 tile dell'interposer) e I5 (più chip) solo per la parte digitale.

### 4.12 Celestial AI (Photonic Fabric, ora Marvell)
- **Chip:** chiplet ottico da 16 Tbps impilato in 3D con lo XPU; comprata da Marvell per circa 3,25 miliardi $
  (annuncio 02/12/2025, DICHIARATO, [Marvell](https://investor.marvell.com/news-events/press-releases/detail/1000/marvell-to-acquire-celestial-ai));
  acquisto chiuso il 02/02/2026 ([Marvell](https://investor.marvell.com/news-events/press-releases/detail/1005/marvell-completes-acquisition-of-celestial-ai)).
- **Verifica:** UVM, Xcelium/VCS/Questa, Palladium/Protium, ZeBu, Veloce, CI e "compute farm"
  ([annuncio](https://jobs.engine.xyz/companies/celestial-ai/jobs/58262876-verification-emulation-methodology-engineer)).
- **Fenvix:** come Lightmatter, poco (sulla carta I5, solo per la parte digitale); in più oggi è dentro una grande
  azienda con tutti gli strumenti commerciali.

### 4.13 Enfabrica (ACF-S, ora Nvidia)
- **Chip:** fabric di rete che unisce PCIe, CXL e NIC RDMA; Nvidia ha comprato team e proprietà intellettuale per
  oltre 900 M$ (RIPORTATO, [Blocks & Files 19/09/2025](https://www.blocksandfiles.com/ai-ml/2025/09/19/nvidia-bids-900m-for-server-fabric-startup-enfabrica/1604709)).
- **Verifica:** Palladium/ZeBu/Veloce, "correlate stimulus between simulation and emulation", guasti del silicio
  rigiocati sull'emulatore, UVM e C/C++ ([annuncio](https://builtin.com/job/hardware-emulation-engineer/2722018), circa 77 persone allora).
- **Fenvix:** oggi non è un cliente (dentro Nvidia, STIMATO).

## 5. Idee concrete e provabili sul nostro motore

Regole valide per tutte: costo 0 €, su questa macchina; file nuovi solo in una cartella propria (per esempio
`lab/rtl-fpga/aziende-ai/`); motore, compilatore e interprete usati **da fuori**, così come sono; ogni prova ha una
prova che fallirebbe se il risultato fosse sbagliato; ogni prova parte solo con il sì di Mirco. Le ore sono ore di lavoro di Claude, STIMATE da
senior, lavoro per lavoro, con il motivo. Controllato nei memo e nel repo (`grep` su `docs/`): I2 riusa un metodo già
provato (knock-out, `../idee-fable/`), I6 si appoggia al debug a fotografia (`../debug-e-luce/`, parte A già fatta e
misurata in `../fase2/DEBUG-A.md`); le altre non ci sono. I4 è stata tolta dopo il giro 1 della revisione (in fondo
alla sezione, con il motivo).

### I1. Una tile compilata una volta, copiata N volte (8 aziende su 13)
- **Per chi:** Etched, SambaNova, Tenstorrent, Positron, Cerebras, Groq, FuriosaAI, Lightmatter (tile ripetute, §2).
- **Cosa non fanno gli altri:** Verilator ha la modalità gerarchica, che compila a parte i blocchi segnati e ricompila
  solo quelli cambiati (RIPORTATO, [Antmicro 27/05/2025](https://antmicro.com/blog/2025/05/improving-verilator-hierarchical-mode));
  la pagina non dice che le copie dello stesso modulo si compilano una volta sola. Il nostro compilatore oggi
  appiattisce tutto e divide con KaHyPar (S8l in `../REGISTRO-GSTACK.md`). Con N tile uguali possiamo compilare **una**
  tile in un programma per k core e mettere lo stesso programma su N gruppi di core: tempo di compilazione quasi
  fermo al crescere di N, e carico uguale fra i core per costruzione (STIMATO). Resta da compilare a parte la rete che
  collega le tile (bus o NoC), che non è ripetuta: il passo 2 la deve contare. Dati già nel repo, da prendere con
  cautela perché le impostazioni sono diverse: Rocket grande a 1 core su una FPGA 107 s (`../fase2/COMPILATORE.md`),
  Rocket a 64 core su 8 FPGA 2.004-2.359 s (un solo k, 256 per FPGA); con il compilatore di oggi e le catene il
  Rocket grande a 1 core fa 168,1 s (`lab/rtl-fpga/fase2/risultati/catene-mux.txt`), ma quel tempo comprende la
  compilazione di cinque valori di k (16-256) e la scelta del migliore. Il rapporto 64 core / 1 core è quindi **almeno**
  11,9-14,0 volte (conto in `conta.py` punto 4 e `piccoli.awk`: 2.004/168,1 e 2.359/168,1, tutti e due con le catene);
  il vero rapporto è più alto e oggi non si sa di quanto. In operazioni FNX-IR il 64 core è circa 45 volte il 1 core
  (1.470.854 contro 32.565 in `catene-mux.txt`). Non si può dire se la crescita sia meno o più che lineare: il passo 1
  serve proprio a misurarla con le stesse impostazioni.
- **Prova (passo 1, solo misura):** Rocket con N core (N = 1, 2, 4, 8, con k fisso e lo stesso spostamento a ogni N; configurazione nostra `FnxRocket`, come il
  Rocket a 64 core già misurato) e Gemmini piccolo (8×8 PE, già nel banco, `../gemmini/PIANO-GEMMINI.md`): misurare
  tempo di compilazione e VCPL del compilatore di oggi al crescere di N. **Passo 2:** compilare la sola tile come
  FNX-IR a parte e confrontare con il pezzo corrispondente del chip appiattito (operazioni e VCPL).
- **Criterio:** il passo 1 misura il tempo di compilazione a N = 1, 2, 4, 8 con lo stesso compilatore e le stesse
  impostazioni. Il passo 2 vale se compilare una tile più la rete che collega le tile (che non è ripetuta) costa al
  massimo un terzo del chip intero a N = 8, e se il VCPL della tile compilata da sola non è peggiore del 5% di quello
  del suo pezzo nel chip intero. Quanto risparmio aspettarsi a N = 8 non si può stimare dai dati di oggi (impostazioni
  diverse, vedi sopra): lo dice il passo 1. Questo è anche il modo più
  diretto di tenere corta la nostra compilazione sui chip dei clienti (§1 punto 3).
- **Ore:** 8-14 in tutto: passo 1 5-7 h (configurazione `FnxMultiProvaConfig` già scritta, con il numero di core da
  `FNX_CORE`: 2 h; 4 compilazioni e misure: 3-5 h); passo 2 3-7 h (taglio della tile da fuori, la parte incerta è
  collegare le porte della tile).
- **Piano B:** se la tile non si taglia da fuori, misurare solo il passo 1 e scrivere il pezzo di compilatore nel
  piano della fase giusta, con il sì di Mirco.

### I2. Spegnere le tile che il test non usa (il knock-out sulle tile)
- **Per chi:** chi ha tile ripetute e regressioni sul singolo kernel (STIMATO: un test di un kernel tocca poche tile;
  nessuna fonte lo dice per questi chip).
- **Cosa non fanno gli altri:** nei simulatori generici una tile ferma costa comunque calcolo se i suoi ingressi
  cambiano; il nostro knock-out mette a costante i moduli fermi e li toglie dal programma. Misurato già su Rocket:
  -16% di istruzioni, 1,19 volte con gli stessi core, 1,095 dopo i risvegli (RIPORTATO da `../idee-fable/RISULTATI-TEST3-DUE-ROCKET.md`
  e `RISULTATI-RISVEGLIO.md`).
- **Prova:** Rocket a N core (`FnxMultiProvaConfig`, che oggi fa girare lo stesso programma su tutti i core: serve
  un programma nostro che fermi in `wfi` gli hart diversi da 0); con lo stesso metodo di `../idee-fable/`
  misurare la parte di istruzioni tolte spegnendo gli N−1 core fermi, a N = 2, 4, 8. Controllo: stato e uscite uguali
  all'originale a ogni ciclo, come nel test 3.
- **Criterio:** utile se a N = 8 si toglie almeno il 50% delle istruzioni (contro il 16% di oggi su un core solo):
  vorrebbe dire che il guadagno cresce con il numero di tile ferme; se resta vicino al 16%, l'idea su chip IA non
  porta di più che su Rocket.
- **Ore:** 5-10 (metodo già scritto nel test 3; programma che usa solo l'hart 0: 1-2 h; configurazioni e corse).
- **Piano B:** se gli hart fermi si svegliano (interruzioni, come in `RISULTATI-RISVEGLIO.md`), spegnere solo le
  parti che restano ferme e dichiarare il guadagno più basso.

### I3. Tile di riserva e mappa dei difetti come ingresso, non come costante (FuriosaAI, Cerebras)
- **Per chi:** FuriosaAI (65 fette per 64 attive), Cerebras (970.000 core fisici per 900.000 attivi).
- **Cosa non fanno gli altri:** ogni scelta della fetta spenta è una configurazione da provare con gli stessi test.
  Con un emulatore si fa con una sola costruzione se la scelta è un registro; il punto per noi è **quanto costa** in
  velocità tenere la scelta come ingresso del programma invece che come costante. Se costa poco, una compilazione serve
  tutte le configurazioni.
- **Prova:** su Gemmini piccolo, il modo di calcolo (WS o OS) è una scelta di configurazione: compilare (a) con la
  scelta come ingresso e (b) con la scelta messa a costante (stesso trucco del knock-out), confrontare istruzioni e
  VCPL.
- **Criterio:** utile se (a) costa meno del 10% di VCPL in più di (b).
- **Ore:** su Gemmini 8-14: Gemmini piccolo è configurato "solo WS" (`../gemmini/PIANO-GEMMINI.md`), quindi serve
  il Gemmini di serie, che nel convertitore non è ancora provato (4-8 h) più la prova (4-6 h).
- **Piano B (da provare per primo se si vuole spendere meno, 4-6 h):** un registro di configurazione di Rocket letto
  dal programma come scelta, con lo stesso confronto ingresso contro costante.

### I5. Dividere sul confine fra die e chip (8 aziende su 13 hanno più chip o die)
- **Per chi:** Etched (chip affiancati, brevetto), SambaNova (2 die per socket), Positron (Titan a 4 chip),
  Tenstorrent (chiplet OCA), Olix (X-1 a 2 chip), Groq (moduli C2C fra chip), Lightmatter, Celestial AI.
- **Cosa non fanno gli altri:** i prototipi su FPGA soffrono proprio la divisione ("partitioning, multi-FPGA timing
  closure", Etched). STIMATO: fra due die passano meno fili, in proporzione, che dentro un die (l'interfaccia è
  progettata per essere stretta rispetto alla logica, per esempio AXI su UCIe nel Harness di Tenstorrent); non è
  sempre "poco" in assoluto: Positron dichiara 16 Tbps fra chip, cioè circa 8.000 bit per ciclo a 2 GHz (conto
  16.000 / 2). Per noi lo scambio fra le 8 FPGA è il punto aperto tecnico più grande (`../HANDOFF.md` §3; il rischio
  esterno più grosso del piano resta la quota F2, `../PIANO-v4.md` fase 0).
- **Prova:** il Rocket a N = 8 core su F = 8 FPGA (una tile per FPGA), dove il confine è la porta TileLink di ogni tile, scritta da rocket-chip e non da
  noi (così la prova non vince per costruzione); con `dividi_fpga` usato da fuori (accetta già una divisione data con
  il parametro `fissa`, revisore esterno giro 1), confrontare i bit scambiati per ciclo e il VCPL fra (a) KaHyPar di
  oggi e (b) divisione fissata sul confine delle tile, con lo stesso seme di KaHyPar nelle due corse.
- **Criterio:** utile se (b) scambia almeno il 30% di bit in meno di (a) a VCPL non peggiore del 5%.
- **Ore:** 5-8 (configurazione e compilazioni 2-3 h; divisione fissata con `fissa` e misure 3-5 h).
- **Piano B:** se KaHyPar trova già il confine da solo (risultato possibile e buono), scriverlo come prova che il
  compilatore di oggi va bene per i sistemi a più die.

### I6. Primo ciclo diverso dal modello di riferimento (Etched, SambaNova, Tenstorrent, Groq, Olix)
- **Per chi:** Etched (confronto bit per bit con un modello C), Tenstorrent (ISS in passo con l'RTL), Groq e Olix
  (esecuzione e compilatore deterministici), SambaNova (guasti del silicio da rigiocare con visibilità piena).
- **Cosa non fanno gli altri:** quando un confronto bit per bit fallisce dopo milioni di cicli, bisogna trovare il
  primo ciclo sbagliato e vedere i segnali lì. Il nostro motore ha già l'impronta dello stato per nome a ogni ciclo e
  la fotografia nel modello C++; il debug a fotografia è già proposto in `../debug-e-luce/memo-debug-v4.md` e la parte
  A è già fatta e misurata (`../fase2/DEBUG-A.md`, `lab/rtl-fpga/fase2/debug/debug_a.py`; la parte B è in
  `../fase2/DEBUG-B.md`). Qui non è un'idea nuova, è un caso d'uso nuovo.
- **Prova:** Gemmini che moltiplica matrici con il risultato atteso rifatto in Python (è il criterio del piano
  Gemmini, già approvato); si inietta un guasto in un PE e si misura quanto tempo serve per arrivare al primo ciclo
  diverso con fotografie ogni M cicli e ricerca a metà, contro la corsa intera con forme d'onda in Verilator.
- **Criterio:** utile se il tempo per arrivare al ciclo sbagliato scende di almeno 5 volte.
- **Ore:** 4-7, **dopo** che il piano Gemmini ha fatto girare la moltiplicazione (dipendenza: senza Gemmini che
  lavora non c'è il caso). Meno che nella prima stima perché fotografie periodiche e rigioco sono già fatti e
  misurati (`../fase2/DEBUG-B.md` §9): resta la ricerca a metà sulle impronte e la misura.
- **Piano B:** stessa prova su Rocket con il programma di prova di oggi e un guasto nell'ALU.

### I7. Un banco cocotb vero di Tenstorrent sul motore (Fractile, Tenstorrent, Olix)
- **Per chi:** le 3 aziende su 13 che usano cocotb; Fractile lo usa per tutto.
- **Cosa non fanno gli altri:** niente di nuovo come funzione; il punto è **la prova con un banco vero di un'azienda
  vera**, invece dei nostri programmi di prova. Il Harness OCA di Tenstorrent è pubblico (Apache 2.0) con banchi
  cocotb/PyUVM su Verilator (§4.4).
- **Prova, passo 0 (solo lettura, 1-2 h):** contare nel sottosistema SMC i clock, i reset, i moduli esterni e i
  costrutti che il convertitore non accetta, leggendo i file. **Passo 1:** convertire SMC con il convertitore di oggi
  e confrontarlo con Verilator con il banco della fase 1. **Passo 2:** il guscio cocotb di `../testbench-clienti/STIMA.md`
  (G0) sui loro test.
- **Criterio:** passo 1 riuscito se SMC (o un suo blocco con un solo clock) è uguale a Verilator a ogni ciclo.
- **Ore:** passo 0 1-2; passo 1 8-15 (il rischio è noto: più domini di clock e valori X, li vedo già nei loro file
  `verilator_stubs`); passo 2 è G0-K2 della stima cocotb (42-67 h), già stimato lì.
- **Rischio da dire:** l'Harness è un sottosistema di controllo (sicurezza, avvio, gestione), non la parte di
  calcolo: prova che leggiamo il loro RTL e i loro banchi, non che andiamo veloci sui loro chip.
- **Piano B:** se SMC ha troppi clock, prendere il blocco con un solo clock più grande (per esempio una IP di
  `hw/ip/`) o `rv_tester` di Tenstorrent.

### Cosa non propongo, e perché
- **I4, pesi come memoria caricata invece che come logica (Taalas): tolta dopo il giro 1.** Il motore oggi non
  accetta memorie con contenuto iniziale da file (`../contratti/FNX-IR.md` §5; `lab/rtl-fpga/fase1/fnxir/converti.py`
  ferma la conversione con "non supportato in v0"), e la ROM di avvio di Rocket è messa dentro l'RTL
  (`WithBootROMFile`, S8h), non caricata dal banco. In più Verilator carica già una memoria da file all'avvio
  (`$readmemh`): anche se la facessimo, non sarebbe un vantaggio nostro sui simulatori. Resta solo come nota per il
  giorno in cui il convertitore accetterà le memorie da file.
- **Avvio del software sul chip intero prima del silicio** (SambaNova, Positron, Cerebras, Etched): serve il chip
  intero e milioni di cicli al secondo. L'emulatore va 21,6-50,4 volte il nostro traguardo (§1): non è il nostro posto.
- **Analogico e fotonico** (Lightmatter, Celestial AI): fuori dal motore (due stati, digitale).
- **Più domini di clock** (Olix, Taalas, SambaNova, Tenstorrent): è un limite vero del motore oggi (`../contratti/FNX-IR.md`,
  un solo clock) e torna in 4 aziende su 13. Non è un'idea nuova, è un lavoro già noto (STIMA.md §4); lo segnalo
  come il prerequisito che pesa di più per questi clienti.

## 6. Cosa propongo a Mirco

1. **Una scelta (decide Mirco):** tenere il cliente del piano com'è ("non comprano emulatori") oppure aggiungere il
   posto "in mezzo" (blocchi grandi, regressioni che ripartono a ogni modifica, per chi ha già l'emulatore). Io
   consiglio di **tenere il cliente del piano come primo** (Fractile, e in parte Olix, sono l'esempio in questo
   gruppo) e di scrivere il posto "in mezzo" **solo come ipotesi**, da confermare con tre misure: la nostra
   compilazione al crescere della taglia (I1), la nostra velocità con il banco del cliente (fase 5 e STIMA.md: il vantaggio su Verilator scende a 1,4-2,1 volte con un banco UVM e a 1,25-2,3 volte con un banco cocotb, STIMATO) e la
   compilazione dell'emulatore sui blocchi (non pubblica: fonti in contraddizione, §1 punto 3). Per questo I1 viene
   prima.
2. **Prove, in quest'ordine (ognuna con il suo sì):** I7 passo 0 (1-2 h, solo lettura) → I1 passo 1 (5-7 h) → I5
   (5-8 h). Poi il resto di I1 (3-7 h), I2 (5-10 h), I3 (4-6 h sul piano B, 8-14 h su Gemmini); I6 (4-7 h) dopo il
   piano Gemmini; I7 passo 1 (8-15 h). Totale STIMATO 35-62 h di lavoro di Claude (con I3 sul piano B; senza I7 passo 2, che è il guscio cocotb già
   stimato a 42-67 h in `../testbench-clienti/STIMA.md`) (conto in `calcoli/ore.py`, rifatto con `calcoli/ore.awk` su `ore.dati`: stesso risultato), a 0 €, senza
   toccare il motore.
3. **Niente contatti con le aziende:** regola del progetto, rispettata.

## 7. Revisione (gstack e revisore esterno)

gstack 1.112.1.0 (commit `2f35fe3`, installato non modificato in `~/.claude/skills/gstack`), skill `plan-ceo-review`
HOLD SCOPE, sezioni lette e seguite da un'altra istanza di Claude. Revisore esterno: un'altra istanza di Claude con
solo i file e la domanda. Verdetti salvati in `gstack/revisore-esterno.md`, rapporti gstack in `gstack/`.

| Giro | Skill gstack | Rilievi gstack | Revisore esterno |
| --- | --- | --- | --- |
| 1 | `plan-ceo-review` HOLD SCOPE, avvio 13:47 UTC (`gstack/01-plan-ceo-review.md`) | 0 CRITICO, 1 ALTO (12/13 "hanno l'emulatore"), 9 MEDIO, 12 BASSO: corretti (M4, M5, B8 e il 20-70 volte solo in parte, finiti al giro 2) (M1 campione, M2 nostra compilazione 60 h, M3 2.000 kHz, M4-M5 celle del CSV, M6 criterio I1, M7 ore I3, M8 bit fra die, M9 `$readmemh`) | **NON PULITO**: 0 CRITICO, 2 ALTO (I4 non fattibile; 2.000 kHz non è Palladium), 2 MEDIO, 4 BASSO: corretti tutti |
| 2 | `plan-ceo-review` HOLD SCOPE, avvio 14:00 UTC (`gstack/02-plan-ceo-review-giro2.md`) | 0 CRITICO, 2 ALTO (le 60 h erano un budget di macchina e c'era già una nostra misura: 0,61-0,75 h sul Rocket a 64 core; il posto "in mezzo" non diceva la soglia di taglia), 4 MEDIO, 10 BASSO: corretti, tranne B6 (fonte per ogni cella del CSV: le fonti sono per azienda in FONTI-GREZZE.md e nelle schede, scelta tenuta) | **NON PULITO**: 0 CRITICO, 1 ALTO (stesse 60 h), 3 MEDIO (I5 Cerebras al posto di Groq; Samsung tutto netlist; secondo calcolo delle ore mancante), 2 BASSO: corretti tutti |
| 3 | `plan-ceo-review` HOLD SCOPE, avvio 14:10 UTC (`gstack/03-plan-ceo-review-giro3.md`) | 0 CRITICO, 2 ALTO (il posto "in mezzo" non aveva il bordo contro Verilator; il 3× non vale con i banchi dei clienti), 2 MEDIO, 7 BASSO: corretti al giro 3 con un conto "finestra" che il giro 4 ha mostrato non provabile: tolto al giro 4 (fonti aggiunte in FONTI-GREZZE.md) | **PULITO**: 0 CRITICO, 0 ALTO, 2 MEDIO (nota su Olix nel file vecchio sbagliata; 755 s sono due compilazioni Verilator), 3 BASSO (12-15 volte invece di 19-22; somma da corse diverse; schede e liste "Per chi"): corretti tutti |
| 4 | `plan-ceo-review` HOLD SCOPE (`gstack/04-plan-ceo-review-giro4.md`) | 0 CRITICO, 2 ALTO (taglia e banco UVM insieme possono lasciare vuoto il posto "in mezzo"; "test corti" in contraddizione), 2 MEDIO (criterio 4× di I1 non raggiungibile coi conti attesi; "corretti tutti" del giro 3 non vero), 7 BASSO: corretti (tolto il conto "finestra"; §1 punto 3 riscritto come tre misure che mancano; criterio I1 con la rete; programma `piccoli.awk`; titolo I6; intestazioni) | **NON PULITO**: 0 CRITICO, 1 ALTO (la finestra usava la compilazione dell'emulatore su un chip intero per dei blocchi, e ometteva i numeri pubblici Cadence), 1 MEDIO (le 60 h sono budget e 2,5 giorni di calendario), 2 BASSO (titolo I6; caso cocotb nel §6): corretti tutti |
| 5 | `plan-ceo-review` HOLD SCOPE (`gstack/05-plan-ceo-review-giro5.md`) | 0 CRITICO, 1 ALTO (nei dati di Parendi srN/lrN ha N × N − 3 core, non N: soglie di taglia sbagliate di 2-4 volte), 1 MEDIO (12-15 volte confrontava 5 compilazioni a 1 core con una a 64 core), 3 BASSO (2.359/157,3 con impostazioni diverse; numerazione e uso dei programmi; I5 senza N, F e seme): corretti tutti, **non ancora riletti da un revisore nuovo** | **PULITO**: 0 CRITICO, 0 ALTO, 1 MEDIO (soglia solo con Palladium Z1, non Z2: aggiunta 612-753 milioni di porte), 1 BASSO (Groq resta indipendente secondo la fonte): corretti |
