# A quante aziende serve Fenvix, e quante hanno un motivo per passare a noi (18/12/2026)

Richiesta di Mirco (18/12/2026, 15:51 UTC, thread "Stimare il mercato di Fenvix", sì alle 15:52). Solo fonti
pubbliche, 0 €, nessun contatto con le aziende. Scrivo solo in `docs/rtl-fpga/mercato/` e `lab/rtl-fpga/mercato/`.
Etichette: MISURATO (contato o fatto girare da me), RIPORTATO (lo dice una fonte terza o un altro file del repo),
DICHIARATO (lo dice chi vende o chi ha scritto lo strumento), STIMATO (ragionamento o conto mio su dati non misurati).

**Cosa vendiamo e a chi (riga di riferimento):** ore di simulazione RTL su FPGA di AWS (f2.48xlarge, 8 FPGA,
15,84 $/h in Virginia, RIPORTATO), nell'account del cliente e dentro la sua CI, più veloci del simulatore che usa oggi,
ad aziende che progettano chip. Oggi gira i test scritti per Verilator; dopo la fase 5 anche UVM e cocotb; si vende solo
a prodotto finito (fase 6, fine 12/03/2027 nel calendario di `PIANO-v4.md` §4, che non è aggiornato: le aggiunte
del 18/12 la spostano di 3-5,5 giorni del piano (`PIANO-v4.md` §11); quelle del 17/12, scritte nella fase 5 del piano,
di altre 18-33 ore di lavoro al massimo sul cammino critico, cioè fino a 2,25-4,1 giorni con 8 ore al giorno e fino a 9-17 giorni con il
ritmo della fase 2). Ogni numero fuori da questa riga non entra.
**Scostamento dal piano, voluto:** `PIANO-v4.md` §2 dice "a startup di chip (RISC-V, AI) che usano Verilator e non
comprano emulatori". Questa riga è più larga perché la domanda di Mirco chiede tutte le aziende e chi potrebbe passare
a noi (anche chi ha un emulatore o usa UVM, dopo la fase 5). Con la riga del piano restano da 1 a 4 aziende, tutte
fuori dalla Cina: Fractile (startup di IA); Morphing Machines e Morse Micro se si conta ogni startup del gruppo A
(fanno un SoC riconfigurabile e chip Wi-Fi, non RISC-V o IA); Tachyum, startup del gruppo B che non nomina emulatori
comprati ma un suo sistema FPGA, che chiama "emulation" (caso di confine). Le altre 3 del gruppo A non sono startup:
T-Head (Alibaba), BOSC (un istituto) e Loongson (`dati/aziende-tutte.csv`, colonna del segmento). Western Digital, che
non è una startup, era in A fino al ricontrollo del 19/12: un suo annuncio nomina gli emulatori ed è passata in B (§2, R4).

## Cosa ha verificato / cosa NON ha verificato

- **Verificato:** l'elenco di 280 aziende (`lab/rtl-fpga/mercato/dati/aziende-tutte.csv`: le 169 del censimento IA,
  17 trovate nel lavoro sugli emulatori, 94 nuove con fonte); per 124 di loro almeno una fonte pubblica sugli strumenti,
  con indirizzo e citazione; la data è quella della fonte quando c'è, altrimenti è scritto "senza data" (o "n") con il
  giorno di lettura. Fonti: annunci di lavoro, codice su GitHub controllato a mano, pagina degli sponsor di Verilator,
  comunicati. I conteggi dei gruppi (programma `gruppi.py`, rifatto in awk: stessi numeri); i rapporti di velocità
  commerciale/Verilator da due articoli (programma e awk: stessi numeri); il costo all'ora (formula chiusa e, in awk,
  conto per singolo test con bisezione: stessi numeri); i conti piccoli (`piccoli.py` e `piccoli.awk`); la prova UVM su
  OpenTitan (rifatta da zero in una cartella nuova con gli script: stessi errori).
- **NON verificato:** quante aziende di chip esistono nel mondo fuori dalla Cina (cercato: Statista, GSA, gitnux,
  rapporti di mercato; nessun conteggio pubblico che si possa leggere; la Cina ne ha 3.901, RIPORTATO da TechNode, già
  in `../aziende-ai-revisione/REVISIONE.md`). Per 156 aziende su 280 (D1) non ho trovato o non ho cercato nessuna fonte
  sugli strumenti. Un annuncio dice cosa si chiede a chi entra, non tutto quello che l'azienda usa: "non nominato" non
  vuol dire "non usato". La velocità di un simulatore a pagamento contro il nostro: nessuna misura nostra (serve una
  licenza); le fonti pubblicate si contraddicono di molto (§4). La prova UVM l'ho fatta su un banco solo (OpenTitan);
  CORE-V-VERIF no. Il prezzo e il modo di vendita delle licenze VCS/Xcelium/Questa: non pubblici.

- **Aggiornamento del 24/12/2026:** quanto spende un cliente per un test UVM e quanto dobbiamo essere veloci si legge in `../obiettivo-uvm/COSTO-CLIENTE.md`, che supera il §6 per queste due domande.

## In breve (risposta a Mirco)

1. **Su 280 aziende di chip censite, 18 nominano Verilator: 6 senza emulatore né FPGA nominati (gruppo A: 3 fuori dalla
   Cina, 3 in Cina) e 12 con un emulatore o prototipi FPGA (gruppo B, tutte fuori dalla Cina; il ricontrollo del 19/12 ha tolto FuriosaAI, passata in C1, e aggiunto Western Digital, venuta da A, §2).** Sono le aziende che
   oggi, fra le 124 con una fonte, possono avere il problema che risolviamo (test Verilator lunghi); per 7 delle 15
   fuori dalla Cina la prova è debole (sponsor passato o progetto di un altro gruppo, §2). 83 nominano UVM o un
   simulatore a pagamento senza Verilator (C1), 17 solo un emulatore, FPGA o cocotb (C2), **162 sono nel gruppo D**:
   156 senza nessuna fonte (D1) e 6 con una fonte che non nomina nessuno di questi strumenti (D2). D pesa il 48,4%
   fuori dalla Cina e il 90,5% in Cina (MISURATO, `lab/rtl-fpga/mercato/calcoli/uscita_gruppi.txt`).
2. **Motivo concreto per passare a noi, con il prodotto della fase 6 (test Verilator): solo nei test in cui qualcuno
   aspetta.** Gruppi A e B: con S = 3 (traguardo) e w = 0,25 il cliente può pagarci fino a 46,84 $/h sopra la f2, e al
   prezzo medio di 23 $/h guadagna 23,84 $/h; con la stima della fase 2 (S 1,94-2,32) il prezzo medio regge solo da
   S 2,2 (2,203, `calcoli/uscita_piccoli.txt`). Nelle regressioni notturne (nessuno aspetta) perde sempre sotto S = 5,55 (STIMATO, `calcoli/uscita_costo.txt`,
   formula di `studi/prezzi/PREZZI.md`).
3. **Il gruppo grande (C1, 83 aziende) oggi non può usarci. Dopo la fase 5, per banchi UVM come quello di OpenTitan,
   ci arriva solo con il Piano B della fase 5.** Quel banco non compila su Verilator così com'è (MISURATO, §5). La
   strada principale del piano fa girare il banco del cliente su Verilator così com'è; il Piano B già scritto
   (`PIANO-v4.md`, fase 5, paragrafo "Piano B (UVM)"; era la riga 498 il 18/12) lo fa girare nel simulatore a pagamento del cliente, con le licenze in un servizio cloud NON
   VERIFICATE. Sulla velocità, con i numeri di GEM (fra GEM, ESSENT e Snyder, la fonte più recente e la meno favorevole a
   noi; BSG PR 797 è più recente e meno favorevole, 39,6, ma è un solo test con un banco scritto per VCS, §4), il conto è a nostro
   favore solo se valgono due condizioni: il chip del cliente scala con i thread di Verilator come lr10, e il
   simulatore a pagamento non va molto più veloce di Verilator a 1 thread (media di GEM). Allora andremmo 5,2-11,5 volte
   il simulatore a pagamento a 1 core (4,6-9,8 con la stima di fase 2; STIMATO, §6). Sui design grandi di GEM
   (OpenPiton8, 5,5 milioni di porte) il simulatore a pagamento va 12 volte Verilator a 1 thread: con G di lr10 noi
   andremmo 1,9-3,4 volte lui (a cavallo del prezzo medio), con il G che GEM misura su OpenPiton8 (3,37) 0,9 volte, e il
   cliente perderebbe. Su chip che scalano poco (come i design di GEM a 8 thread) andremmo 1,1-1,7 volte, e il cliente
   perderebbe. Con i numeri di ESSENT e Snyder saremmo sempre molto avanti, ma sono gonfiati (§6).
4. **Giudizio da CEO: con i soli test Verilator il mercato che si vede oggi è piccolo** (18 aziende nominano
   Verilator, di cui 3 senza emulatore né FPGA nominati fuori dalla Cina, e da 1 a 4 sulla riga del piano; per 7 delle 15 fuori dalla
   Cina la prova è debole, §2, e Loongson non può comprare su AWS, vedi §7). Se tutte e 18 comprassero 1-3 macchine a
   23 $/h per 2.000 ore l'anno, l'incasso, dopo il 3% ad AWS, sarebbe 0,80-2,4 M$ l'anno (0,76-2,28 senza Loongson,
   §7; STIMATO, `calcoli/uscita_piccoli.txt`): è un
   ordine di grandezza, non un minimo né un massimo. Un massimo del numero di aziende non lo abbiamo: il gruppo D e le
   aziende fuori dall'elenco possono contenerne altre con Verilator (§1, §3 e `ricontrollo/RICONTROLLO.md` §4). Nel
   campione il gruppo C1 (83) è più di 4 volte A+B (18); fuori dalla Cina, con le classi di oggi, il rapporto scende sotto 2 solo se almeno 27
   delle 99 aziende D1 usano Verilator (possibile, ma lontano dal 12,7% di chi ha una fonte; `RICONTROLLO.md` §4). **La soluzione concreta è anticipare il Piano B della fase 5:
   il nostro guscio dentro il simulatore a pagamento del cliente** (il guscio è SystemVerilog con DPI-C, che VCS,
   Xcelium e Questa leggono). Il 18/12 il Piano B scattava solo se le prove G0, U0 o U5 fallivano; questa prova dice già che
   per banchi come OpenTitan serve. Così il gruppo C tiene il suo banco UVM e la sua licenza, e noi acceleriamo il chip.
   Anticiparlo è una decisione di Mirco; le prove a 0 € e quella che costa sono in §7. Aggiornamento del 19/12: Mirco
   l'ha deciso ("Sì, anticiparlo") ed è scritto in `PIANO-v4.md`, fase 5 (voci P0-P3 e U5c).

## 1. Il censimento allargato (punto 1)

- **Elenco unico: 280 aziende, 217 fuori dalla Cina e 63 in Cina** (MISURATO, `calcoli/elenco_aziende.py`). Nuove in
  questo lavoro: 94 (`dati/censimento-nuovo.csv`), fra cui reti (Xsight Labs, Ethernovia, Cornelis Networks, Kandou AI),
  auto (Mobileye, Infineon, NXP, Renesas, Telechips), IoT e wireless (Nordic, Silicon Labs, Morse Micro, Espressif,
  u-blox, Sequans, Ambiq), RISC-V (SiFive, Andes, StarFive, SpacemiT, Codasip, MIPS, Akeana), chiplet e interconnessione
  (Eliyan, Baya, Point2, AttoTude), sicurezza (Axiado, SCI Semiconductor), Realtek, OmniVision e Novatek fra i dieci
  maggiori fabless del 2025 (TrendForce; gli altri sei c'erano già; esclusa MPS, che fa soprattutto chip di potenza
  analogici: deciso da Claude, da rivedere) e Western Digital fra gli sponsor di Verilator (gli altri quattro c'erano
  già). Fonti: elenchi di SemiEngineering (startup finanziate, 5 trimestri), TrendForce, Wikipedia, riscv.org,
  WikiChip, elenchi di settore (ogni riga ha `fonte_censimento`).
- **Cadence e Synopsys** sono nell'elenco (vengono dal censimento delle 169) e stanno in D1: vendono i simulatori e gli
  emulatori, quindi non sono clienti. Le lascio per non cambiare l'elenco del 17/12; togliendole D fuori dalla Cina
  passa da 48,4% a 47,9% (103 su 215, `calcoli/uscita_piccoli.txt`).
- **Nomi doppi:** unificati con un normalizzatore e una tabella di alias (Sapeon dentro Rebellions, come in
  `REVISIONE.md`).
- **Quante esistono nel mondo:** Cina 3.901 aziende di progetto di chip nel 2025 (RIPORTATO, TechNode). Fuori dalla
  Cina **non ho trovato un conteggio pubblico** (cercato il 18/12/2026; le pagine di Statista e dei rapporti di mercato
  sono a pagamento). Le 217 aziende fuori dalla Cina sono quindi un **campione dei nomi noti**, non tutto il mercato:
  mancano soprattutto le piccole aziende di servizi di progetto e i reparti chip di aziende non di semiconduttori.

## 2. Dove ho cercato gli strumenti (punto 2)

| Fonte | Aziende | Cosa conta come "sì" |
|---|---|---|
| Lavoro del 17/12 (`../aziende-ai-revisione/dati/emulatore-*.csv`, 98 righe) | 67 con classe P, A, F o N (le classe X non contano) | come scritto lì (P o A = emulatore; F = FPGA) |
| Annunci di lavoro nuovi, letti oggi (`dati/strumenti-annunci-nuovi.csv`) | 56 | lo strumento è scritto nell'annuncio (citazione nel file) |
| Codice su GitHub (`calcoli/github_codice.py`, 594 ricerche; controllo a mano in `dati/github-controllo.md`) | 175 cercate, 16 con un "sì" | file nel repo dell'azienda che usa lo strumento per il suo RTL; copie di codice altrui, esempi, strumenti di stile e menzioni nei documenti non contano |
| Sponsor passati di Verilator (verilator.org) e comunicati sugli emulatori (`dati/strumenti-altre-fonti.csv`, 7 righe) | 6 | la pagina lo dice |

Programma che unisce tutto in un formato solo: `calcoli/prove.py` (una riga = azienda, strumento, valore, fonte,
data). Si ferma se un nome non è nell'elenco unico o se manca un file di prove.

**Quante nominano ogni strumento** (MISURATO, `calcoli/uscita_gruppi.txt`; "con fonte" = almeno una fonte letta):

| Strumento | Fuori Cina: nominato / con fonte | Cina: nominato / con fonte |
|---|---|---|
| Verilator | 15 / 118 | 3 / 6 |
| cocotb | 8 / 116 | 1 / 4 |
| UVM | 89 / 116 | 2 / 4 |
| VCS, Xcelium, Questa o ModelSim per nome | 24 / 116 | 0 / 3 |
| Emulatore (Palladium, ZeBu, Veloce o "emulation") | 69 / 117 | 2 / 3 |
| Prototipi su FPGA | 34 / 116 | 1 / 3 |

Per i prototipi FPGA, dai giri 3 e 4 conta anche chi nel lavoro del 17/12 (classe P o A) nomina HAPS, Protium o FPGA
(regola in `calcoli/prove.py`; i gruppi non cambiano, perché quelle aziende avevano già un emulatore).
Ricontrollo del 19/12/2026 (`ricontrollo/RICONTROLLO.md` §3, R3): per FuriosaAI il "sì" a Verilator (e a VCS e Questa)
veniva solo dagli esempi di una sua libreria cocotb (`cocotbext-fcov`), che per la regola qui sopra non contano, e i
suoi annunci non nominano Verilator. Applicata la regola (`dati/github-esito.csv`, resta cocotb): FuriosaAI passa da B a
C1. Tutti i numeri di questo documento sono quelli dopo la correzione (prima: Verilator 16 fuori dalla Cina, B 12, C1
82, aziende con Verilator 19).
Ricontrollo del 19/12/2026 (`ricontrollo/RICONTROLLO.md`, R1): la pagina citata per Efficient Computer nomina anche
"FPGA prototyping flows", ma la riga del 17/12 no; i prototipi FPGA fuori dalla Cina sono quindi almeno 35, non 34
(gruppo invariato: ha già un emulatore).
Ricontrollo del 19/12/2026, seconda passata (`ricontrollo/RICONTROLLO.md` §3-bis, R4): Western Digital era in A perché
l'unico annuncio letto (verifica del SoC) non nomina emulatori; un altro suo annuncio, "Emulation Engineer" (Longmont,
scaduto, senza data), chiede "Expertise with Cadence, Siemens and/or Synopsys emulators". Con la stessa regola degli altri
annunci passa in B: A 6 (3 fuori dalla Cina), B 12, emulatore nominato da 69 aziende fuori dalla Cina. A+B resta 18, quindi
l'incasso e le soglie non cambiano.

Attenzione: per 7 delle 15 aziende fuori dalla Cina il "sì" a Verilator viene da un progetto aperto di un gruppo
diverso da quello del chip (Intel ROHD, Google CFU-Playground, Microsoft CHERIoT-Ibex, AMD mini-isp, NVIDIA NVDLA del
2017-2018) o dalla sola pagina degli sponsor (Marvell, Western Digital): dicono che **qualcuno nell'azienda** usa
Verilator, non che il gruppo che fa il chip lo usa per i suoi test (dettaglio in `dati/github-esito.csv`).

## 3. I gruppi (punto 3)

Definizioni (decise da Claude, da rivedere): **A** Verilator nominato, nessun emulatore né FPGA nominato; **B**
Verilator e anche un emulatore o FPGA; **C1** Verilator non nominato, UVM o un simulatore a pagamento nominato (UVM da
solo vuol dire quasi sempre un simulatore a pagamento: STIMATO); **C2** Verilator non nominato, solo emulatore, FPGA o
cocotb: il simulatore non è detto; **D1** nessuna fonte; **D2** fonte letta, nessuno di questi strumenti nominato.

| Gruppo | Fuori Cina | Cina | Totale |
|---|---|---|---|
| A (Verilator senza emulatore) | 3 | 3 | 6 |
| B (Verilator con emulatore o FPGA) | 12 | 0 | 12 |
| C1 (UVM o simulatore a pagamento) | 82 | 1 | 83 |
| C2 (solo emulatore, FPGA o cocotb) | 15 | 2 | 17 |
| D1 (nessuna fonte) | 99 | 57 | 156 |
| D2 (fonte letta, niente di questo) | 6 | 0 | 6 |
| **Totale** | **217** | **63** | **280** |

(MISURATO: `calcoli/gruppi.py` e `calcoli/gruppi.awk` danno gli stessi numeri.)

- **Gruppo A:** Fractile, Morphing Machines, Morse Micro; in Cina BOSC (XiangShan), Loongson e T-Head (Alibaba).
- **Gruppo B:** Tenstorrent, Enfabrica, Axelera AI, SiFive, AMD, Intel, Marvell, Google, Microsoft, Western Digital
  (con un emulatore nominato); Tachyum e NVIDIA (solo prototipi FPGA nominati).
- **Quanto pesa D (D1 + D2):** 105 su 217 fuori dalla Cina (48,4%; senza nessuna fonte 99, il 45,6%, `calcoli/uscita_piccoli.txt`), 57 su 63 in Cina
  (90,5%), 162 su 280 in tutto (57,9%). Per la Cina il dato non c'è quasi mai: gli annunci sono su siti cinesi che
  questa macchina non legge bene, e vendere lì è difficile (regola del compito). Fuori dalla Cina, D è quasi metà: i
  gruppi A e B sono un **minimo** rispetto al gruppo D, non una stima (le prove deboli, che vanno nell'altro
  verso, sono al punto qui sotto).
- **Quanto cambia con le fonti deboli:** togliendo la sola pagina degli sponsor (`gruppi.py --senza-sponsor`,
  `calcoli/uscita_gruppi_senza_sponsor.txt`) A non cambia e B scende di 2: Western Digital passa in C1, Marvell in C2.
  Un "sì" in A non vuol dire che l'azienda non abbia un emulatore: vuol dire che le fonti lette non lo nominano.
- **Confronto con il lavoro del 17/12:** lì, su 92 aziende di IA, Verilator in 2 e cocotb in 3 (solo annunci). Con
  GitHub e i nuovi annunci: Verilator in 18 su 280 (124 con almeno una fonte).

## 4. Velocità: simulatore a pagamento contro Verilator, sugli stessi chip (punto 4)

Le licenze dei simulatori a pagamento vietano di solito di pubblicare confronti con il nome ("we are prohibited from
reporting data for commercial simulators in a meaningful way", Laeufer, ASPLOS 2023, RIPORTATO); i numeri pubblici
sono quindi pochi e anonimi. Rapporto = velocità del commerciale / velocità di Verilator (sopra 1: il commerciale è
più veloce). MISURATO = calcolato da me (`calcoli/uscita_velocita.txt`, rifatto in awk) sui numeri RIPORTATI.

| Fonte | Chip e test | Commerciale / Verilator 1 thread | Commerciale / Verilator 8 thread |
|---|---|---|---|
| GEM, DAC 2025 (NVIDIA), tab. II | RocketChip, Gemmini, OpenPiton 1 e 8 core, NVDLA (18 test), stessa macchina | 1,09-24,3 (media geometrica 3,20) | 0,54-7,10 (media 1,44; 13 test) |
| ESSENT, DAC 2020, tab. III | Rocket r16, r18, BOOM (9 test), 2 stati | 0,095-0,92 (media 0,28); thread non detti nell'articolo (trattati come 1, STIMATO) | |
| Snyder, OSDA 2020 (autore di Verilator) | SweRV EH1, cmark | 0,23-0,42 (DICHIARATO; thread non detti nella slide, trattati come 1, STIMATO) | |
| bsg_manycore PR 797 (26/11/2026) | banco scritto per VCS, fatto girare su Verilator | 39,6 (un test; compilazione VCS 3 min contro Verilator 55 min) | |

- Il commerciale di GEM gira a **1 core** perché la versione a più thread "is unstable and crashes during some
  simulations" (RIPORTATO, GEM).
- **Quanto scala Verilator con i thread cambia molto da chip a chip:** nei design di GEM 8 thread valgono 1,57-4,16
  volte 1 thread (media 2,30, MISURATO sui numeri di GEM); su lr10 il miglior Verilator (28 thread) vale 20,6 volte 1
  thread (9,27 contro 0,45 kHz, RIPORTATO, Parendi tab. 3, `lab/rtl-fpga/dati/parendi_tab3.csv`). La nostra S (traguardo o
  stima, non ancora misurata su FPGA) è definita proprio contro quel Verilator di lr10: per confrontarci con il commerciale bisogna passare da 1 thread (§6).
- **Le fonti non sono d'accordo di un fattore 10 e più** (GEM 3,20; ESSENT 0,28; Snyder 0,23-0,42). GEM è il più
  recente fra queste tre (BSG PR 797, del 26/11/2026, è più recente ma è un solo test) e usa design grandi (fino a 5,5 milioni di porte); ESSENT ha 2 stati e opzioni "per la massima velocità".
  Un banco scritto per VCS su Verilator può andare 40 volte più piano (BSG): il banco conta quanto il simulatore.
- La compilazione è dove il commerciale vince nelle fonti: 5,9-25 volte più veloce di Verilator (Snyder, DICHIARATO) e
  18 volte (BSG, RIPORTATO). Il nostro flusso compila in 2.202-2.711 s contro circa 377 s di Verilator (MISURATO nel
  repo e STIMATO per Verilator, `../aziende-ai/ANALISI.md`): 5,84-7,19 volte (`calcoli/uscita_piccoli.txt`).

## 5. Un banco UVM pubblico gira su Verilator così com'è? (punto 5)

**No** (MISURATO, `lab/rtl-fpga/mercato/uvm/RISULTATI-UVM.md`). Il banco UVM della UART di OpenTitan (commit
77efd231, scritto per VCS) con Verilator 5.054:
- con UVM 2020.3.1: 29 errori; con UVM 1.2: 26 errori; togliendo la definizione `VERILATOR` (che fa saltare a
  OpenTitan le sue macro): **3 errori di sintassi** (`automatic` nei prototipi dei metodi), che fermano tutto. VCS li
  accetta (OpenTitan usa VCS), ma lo standard no (slang: "lifetime specifier is not allowed on prototype declaration",
  `guscio-slang/automatic_prototipo.sv`): il cliente li correggerebbe in pochi minuti, gli errori dopo restano;
- correggendo a mano quei file (solo diagnosi, non "così com'è"): un **errore interno di Verilator** e poi un limite
  (parametro di tipo ereditato dalla classe base, usato in un metodo scritto fuori dalla classe) che scende dentro la
  libreria UVM. Lo stile delle classi base parametriche è in 127 file del banco.
- Il controllo dell'impianto è pulito: l'esempio UVM di Antmicro compila e gira (UVM_ERROR 0; con z3 nel PATH, dal 19/12,
  lo scoreboard fa 10 confronti uguali; MISURATO, `uvm/RISULTATI-UVM.md`).

**Cosa vuol dire:** il gruppo C non può portare un banco come questo su Verilator senza riscriverlo. **La strada
principale della fase 5 ha questo limite:** il guscio "si compila con Verilator così com'è, e il banco UVM o cocotb del cliente gira
con Verilator così com'è" e U5 prova "2-3 banchi UVM pubblici che girano in Verilator" (`PIANO-v4.md`, aggiunta del
17/12). Le fonti dicono lo stesso: Antmicro (28/10/2025) dichiara UVM 2017 senza patch su esempi piccoli, con UVM 2020
fra i lavori futuri (RIPORTATO); PlanV (DVCon Europe 2025) ha provato 3 banchi UVM in Verilator: 1 passa, 1 si ferma
nella compilazione, 1 nella corsa (RIPORTATO,
[articolo](https://dvcon-proceedings.org/wp-content/uploads/DVConEU_2025_paper_107.pdf)). **Il piano ha già la
risposta, il Piano B (UVM)** (`PIANO-v4.md`, fase 5, paragrafo "Piano B (UVM)"; era la riga 498 il 18/12; testo del 18/12, riscritto il 19/12 come Piano B anticipato): "se Verilator non regge i banchi UVM (G0, U0 o U5), la stessa
strada con il simulatore commerciale del cliente (VCS, Xcelium, Questa)", licenze in un servizio cloud NON VERIFICATE.
Questa prova dice che per banchi come OpenTitan il Piano B serve: non è un caso raro da tenere di riserva.

## 6. Quanto spende oggi il cliente contro quanto spenderebbe con noi (punto 6)

Conto per **un'ora della nostra f2.48xlarge** (15,84 $/h): quanto costerebbe al cliente fare gli stessi cicli con lo
strumento di oggi, più il tempo perso ad aspettare. Ingressi e formule in `calcoli/costo.py` (rifatto per singolo test
in `calcoli/costo.awk`, stessi numeri). w = parte dell'attesa che è lavoro perso (0,25 di riferimento, STIMATO in
PREZZI.md); ingegnere 108,22 $/h (STIMATO, PREZZI.md); c7i.16xlarge 2,856 $/h (RIPORTATO).

**Gruppi A e B (oggi Verilator multithread).** Prezzo massimo che il cliente può pagarci, sopra la f2 (STIMATO):

| S (nostra velocità / miglior Verilator) | w = 0 (regressione notturna) | w = 0,1 | w = 0,25 | w = 0,5 |
|---|---|---|---|---|
| 1,25 (cocotb, basso) | −12,27 | −9,56 | −5,51 | 1,26 |
| 1,94 (fase 2, basso) | −10,30 | −0,13 | 15,13 | 40,56 |
| 2,32 (fase 2, alto) | −9,21 | 5,07 | 26,50 | 62,21 |
| 3 (traguardo) | −7,27 | 14,37 | 46,84 | 100,95 |

- **Ci guadagna** quando qualcuno aspetta il test (debug, test lunghi): al prezzo medio di 23 $/h con w = 0,25 serve
  S ≥ 2,2 (2,203, `calcoli/uscita_piccoli.txt`); al traguardo S = 3 guadagna 23,84 $/h.
- **Non ci guadagna** nelle regressioni dove nessuno aspetta: perde anche a prezzo 0 sotto S = 5,55 (16,86 con la
  macchina più economica per Verilator a 1 thread, PREZZI.md).
- Il gruppo B ha anche un emulatore o prototipi FPGA: l'emulatore va 21,6-50,4 volte il nostro traguardo (STIMATO in
  `../aziende-ai/ANALISI.md`). Per loro il conto vale solo per i test che oggi stanno su Verilator (blocchi,
  sottosistemi).

**Gruppo C (oggi simulatore a pagamento a 1 core, con licenza): solo dopo la fase 5 e solo se il banco gira (§5).**
Il confronto giusto non è Verilator. S_c = nostra velocità / commerciale a 1 core, ciclo per ciclo, con lo stesso
modello di `../testbench-clienti/STIMA.md` §2: tempo di un ciclo oggi = chip nel commerciale + banco UVM; con noi =
chip nel motore + banco UVM + viaggio host-FPGA. Il chip nel commerciale = Verilator a 1 thread / q1, e Verilator a 1
thread = miglior Verilator × G. G = miglior Verilator / Verilator a 1 thread (20,6 su lr10, coerente con S; 2,30 come
prova di sensibilità per chip che scalano come quelli di GEM); q1 = commerciale / Verilator a 1 thread (§4; anche 12,05,
media del solo OpenPiton8 di GEM, il design più grande). Il motore è al traguardo di 27,8 kHz su lr10 (3×); con la
stima della fase 2 (1,94-2,32×) i numeri sono nella riga sotto la tabella. Il banco UVM è il 50% (con viaggio 10 µs) o
il 20% (viaggio 0) del tempo di Verilator multithread, come in STIMA.md: contro Verilator questi due casi danno S = 1,40
e 2,14. Il banco costa uguale nel simulatore a pagamento e da noi (STIMATO: nessuna fonte pubblica misura lo stesso
banco UVM nei due; con il banco veloce quanto il chip, S_c con GEM media sale a 9,1-15,8). **Licenza:** con il Piano B
il banco gira nel simulatore del cliente, che tiene accesa una licenza anche mentre usa noi; il risparmio di licenze è
quindi (S_c − 1) × L, non S_c × L. Licenza per ora di lavoro L: 0 (il cliente non risparmia licenze), 0,27-0,45 $/h
(rapporto "3-5 volte il calcolo" di AWS applicato al core, STIMATO), 2,40 $/h (DSim in cloud 2018, DICHIARATO). Prezzo
massimo con w = 0,25 (STIMATO, `calcoli/uscita_costo.txt`):

| G | Fonte di q1 | S_c (banco 20-50%, dal minimo al massimo) | Prezzo massimo, L = 0 | L = 2,40 $/h |
|---|---|---|---|---|
| 20,6 (lr10) | GEM media 3,20 | 5,22-11,46 | 98,66-268,23 | 108,78-293,34 |
| 20,6 (lr10) | GEM OpenPiton8 12,05 | 1,90-3,36 | 8,69-48,30 | 10,85-53,96 |
| 20,6 (lr10) | GEM peggiore 24,26 | 1,30-1,88 | −7,70 / 8,24 | −6,99 / 10,36 |
| 20,6 (lr10) | ESSENT e Snyder (0,23-0,42) | 35-152 | oltre 900 | oltre 990 |
| 2,30 (come GEM) | GEM media 3,20 | 1,20-1,66 | −10,21 / 2,12 | −9,72 / 3,70 |
| 2,30 (come GEM) | GEM OpenPiton8 12,05 | 0,76-0,83 | −22,40 / −20,23 | sotto −20 |
| 2,30 (come GEM) | ESSENT e Snyder | 4,6-17,3 | 81-427 | 89-466 |

Con il motore della stima di fase 2 (1,94-2,32×): G 20,6 e GEM media S_c 4,62-9,82 (prezzo massimo 82,64-223,65);
GEM OpenPiton8 1,69-2,88 (2,85-35,23); G 2,30 e GEM media 1,07-1,42 (−13,91 / −4,33), sotto il pareggio anche a prezzo
0 (STIMATO, `calcoli/uscita_costo.txt`). OpenPiton8 con il G che GEM misura proprio su quel design (8 thread / 1
thread = 3,37, `calcoli/uscita_velocita.txt`): S_c 0,90-0,91, prezzo massimo −18,53 / −18,24: il cliente perde anche a
prezzo 0.

(Il giro 1 di revisione usava S_c = S × G / q1, che moltiplicava per G anche il banco: corretto al giro 2. Il giro 3
ha aggiunto la licenza accesa nel Piano B, OpenPiton8 e il motore di fase 2.)

- Il pareggio, con w = 0,25 e L = 0, è a S_c = 1,58 a prezzo 0 e a S_c = 2,43 al prezzo medio.
- **Con i numeri di GEM, il cliente C ci guadagna molto solo se il suo chip scala con i thread di Verilator come lr10 e
  il suo simulatore a pagamento sta vicino alla media di GEM** (S_c 5,2-11,5). Con un design grande come OpenPiton8 (S_c 1,9-3,4) è a
  cavallo del prezzo medio; con il caso peggiore di GEM o con un chip che scala poco, è intorno al pareggio a prezzo 0 e
  perde al prezzo medio. I numeri che decidono sono G e q1 sui chip dei clienti, che non abbiamo.
- I valori di ESSENT e Snyder con G = 20,6 sono il conto aritmetico, non una previsione: le due fonti non dicono quanti
  thread usava Verilator, e trattarli come 1 thread li gonfia.
- **In regressione** (w = 0) il cliente C ci guadagna solo se una licenza gli costa, per ora di lavoro, più di L*. Con
  il Piano B e G = 20,6: GEM media 1,42-3,65 $/h a prezzo 0 e 3,61-9,10 $/h al prezzo medio di 23; OpenPiton8
  6,59-17,41 e 16,33-42,95; GEM peggiore 17,73-53,01 e 43,75-130,55 (con la strada Verilator, senza licenza accesa,
  GEM media 1,29-2,95 e 3,30-7,36). **Al prezzo medio** i due riferimenti pubblici (0,27-0,45 e 2,40 $/h) stanno sotto
  L*: in regressione il cliente C perde, a meno che le licenze costino più di quanto dicono le fonti pubbliche. A
  prezzo 0, con DSim (2,40 $/h), GEM media e il banco al 20%, ci guadagnerebbe (L* 1,42). Un terzo riferimento, in
  `studi/prezzi/PREZZI.md` §2.2, è il contratto mediano con Synopsys (Vendr, RIPORTATO): 28.000 $ l'anno per tutti i
  prodotti, non per una licenza. Diviso sulle ore (STIMATO, `calcoli/uscita_piccoli.txt`) fa 3,20 $/h su 8.760 ore e 14 $/h su 2.000 ore:
  nel secondo caso supera L* con GEM media anche al prezzo medio. Quindi "in regressione perde" vale con i due
  riferimenti per posto; se il cliente paga le licenze a contratto e le usa poche ore, potrebbe guadagnare.
- Il risparmio di licenze c'è solo se il cliente ne compra meno. Come si vendono (a posti, per anno o a ore) non è
  pubblico: l'unica fonte dice solo che si porta la propria licenza (BYOL) e che costano "3–5× or more than the
  underlying compute" (RIPORTATO, AWS Builder Center 19/05/2026). Che il cliente non risparmi licenze usando noi è
  quindi STIMATO.
- Il simulatore a pagamento potrebbe girare a più thread (GEM dice che la versione a più thread è instabile): non
  verificato.

**Gruppi C2 e D:** non si può fare il conto (simulatore non noto).

## 7. Giudizio da CEO (punto 7)

**Quante aziende, per quale problema.** Il problema che risolviamo oggi è "il test RTL lungo su Verilator è lento e
l'ingegnere aspetta". Nominano Verilator 18 aziende su 280 (6 senza emulatore né FPGA nominati, 3 delle quali in Cina; 8 senza emulatore nominato, con Tachyum e NVIDIA che nominano solo prototipi FPGA). Il
problema più grande del settore è un altro: fuori dalla Cina 89 aziende su 116 con fonte nominano UVM (9 di queste sono
anche nei gruppi A e B), che in pratica gira su un simulatore a pagamento (STIMATO; per nome lo nominano 24); e 69
nominano un emulatore.

**Cosa usano oggi al posto nostro:** Verilator multithread (gratis) per A e B; VCS, Xcelium, Questa con UVM per C;
emulatori Palladium, ZeBu, Veloce e prototipi FPGA (HAPS, Protium) per B, C2 e molte di C.

**Perché NON passerebbero a noi (ognuno con la fonte):**

| # | Motivo | Chi | Fonte |
|---|---|---|---|
| N1 | Le regressioni notturne costano meno su CPU: sotto S = 5,55 il cliente perde anche a prezzo 0 | A, B | `studi/prezzi/PREZZI.md` §3.3; qui §6 |
| N2 | Il loro banco UVM non gira su Verilator; la strada principale della fase 5 lo fa girare su Verilator così com'è, e il Piano B (simulatore del cliente) ha le licenze in cloud NON VERIFICATE | C1 | MISURATO, §5 e `uvm/RISULTATI-UVM.md`; `PIANO-v4.md` (guscio, U5, Piano B: riga 498 il 18/12, paragrafo "Piano B (UVM), anticipato" dal 19/12) |
| N3 | Su chip che scalano poco con i thread, o sui design grandi dove il simulatore a pagamento va 12 volte Verilator a 1 thread, il simulatore a 1 core va circa come noi con un banco UVM (G 2,30: S_c 1,20-1,66 al traguardo, 1,07-1,42 con la stima di fase 2; OpenPiton8: 1,90-3,36; pareggio 1,58 a prezzo 0 e 2,43 al prezzo medio) | C1 | GEM DAC 2025; §6 |
| N4 | Hanno già un emulatore 21-50 volte più veloce del nostro traguardo, o prototipi FPGA | B, C2 | `../aziende-ai/ANALISI.md` §1 punto 3 (STIMATO lì) |
| N5 | La nostra compilazione (2.202-2.711 s) è 5,84-7,19 volte quella di Verilator (circa 377 s) e più lunga ancora di quella dei simulatori a pagamento | tutti, nei test corti | `../aziende-ai/ANALISI.md`; BSG PR 797; Snyder OSDA 2020 |
| N6 | Più clock: il lavoro N5 è provato sul modello contro Verilator su 4 chip (18/12/2026), non ancora su FPGA né su chip dei clienti | chip con più clock | `../n5-clock/RISULTATI-n5.md` |
| N7 | Usare noi non fa risparmiare licenze finché il cliente non ne compra meno (STIMATO: il modo di vendita non è pubblico; si porta la propria, BYOL) | C1 | AWS Builder Center 19/05/2026, PREZZI.md §2.2 |
| N8 | In Cina vendere è difficile e i dati non ci sono (90,5% in D) | Cina | regola del compito; §3 |

**Il mercato è troppo piccolo? Con i soli test Verilator, quello che si vede oggi è piccolo; un massimo non lo
abbiamo.** 6 aziende in A e 12 in B, contate da fonti pubbliche, sono un minimo rispetto al gruppo D (ma 7 delle 15 fuori
dalla Cina hanno una prova debole, §2: senza la pagina degli sponsor A 6 e B 10, `calcoli/uscita_gruppi_senza_sponsor.txt`) (il 48,4% fuori dalla Cina è nel gruppo
D, e le 217 aziende fuori dalla Cina sono un campione dei nomi noti, non tutto il mercato). Il conto dell'incasso (STIMATO, prezzo medio, PREZZI.md §4.2:
44.620 $ l'anno per cliente con 1 macchina, 133.860 $ con 3; `calcoli/uscita_piccoli.txt`): se tutte e 18 comprassero
2.000 ore l'anno al prezzo medio, 0,80 M$ l'anno a 1 macchina e 2,4 M$ a 3 macchine (non è un minimo: con le regressioni
notturne, e con la parte bassa della S stimata in fase 2, sotto S 2,2, il prezzo che il cliente può pagare è sotto quello
medio, §6; il conto è già al netto del 3% ad AWS); raddoppiando il numero per il gruppo D, circa 4,8 M$ a 3
macchine (4,55 senza Loongson), sempre dentro le 280 aziende dell'elenco. E 7 delle
12 in B sono grandi aziende (NVIDIA, AMD, Intel, Marvell, Google, Microsoft, Western Digital) dove il "sì" a Verilator viene da un altro
gruppo o dalla pagina degli sponsor; delle 6 in A, 3 sono in Cina, e una di queste, Loongson, è nella Entity List degli Stati Uniti dal 2/3/2023
(RIPORTATO, Federal Register 2023-04558, pubblicato il 6/3/2023), mentre il contratto di AWS (Customer Agreement §11.6, RIPORTATO) chiede al
cliente di non essere in quella lista: su AWS non può essere nostra cliente (17 aziende, 0,76-2,28 M$ con lo stesso conto). Fuori dalla Cina, senza emulatore né FPGA nominati,
restano 3 aziende (Fractile, Morphing Machines, Morse Micro); sulla riga del piano (startup
RISC-V o IA, senza emulatori comprati) da 1 a 4, con Tachyum. Non è un motivo per fermare il prodotto:
è un motivo per arrivare al gruppo C: per banchi UVM come quello di OpenTitan la strada principale della fase 5
(Verilator) non basta, e serve il Piano B già scritto.

**Soluzione concreta (catena dalla meno cara alla più cara):**
1. **Anticipare il Piano B della fase 5: guscio dentro il simulatore a pagamento del cliente.** È già scritto
   (`PIANO-v4.md`, fase 5, paragrafo "Piano B (UVM)"; era la riga 498 il 18/12, anche U8 in `../testbench-clienti/STIMA.md`), ma il 18/12 scattava solo se G0, U0 o U5
   fallivano. Cosa aggiunge questo lavoro: per un banco come quello di OpenTitan la strada Verilator fallisce già
   (§5). È un banco solo (PlanV ne ha fatto passare 1 su 3), ma i banchi scritti per VCS come quello di OpenTitan non
   entrano senza il Piano B. Anticiparlo è da decidere con Mirco (deciso il 19/12, vedi "In breve" punto 4). Il guscio è un modulo SystemVerilog che parlerà con
   il motore via DPI-C (`PIANO-v4.md`, G0-G2: non esiste ancora); DPI-C è nello standard SystemVerilog (IEEE 1800) e lo
   leggono VCS, Xcelium e Questa. Il cliente C tiene il suo banco UVM, il suo simulatore e la sua licenza; noi togliamo
   al simulatore il chip, che è la parte lenta. NON provato: per provarlo serve un simulatore a pagamento (licenza o
   account: sì di Mirco). Controllo a 0 € appena il guscio esiste: compilarlo con Verilator non basta (Verilator accetta
   anche costrutti suoi, come `$c`), ma slang, un compilatore SystemVerilog aperto, segnala le funzioni di sistema
   proprie di Verilator con un avviso (`unknown-sys-name`); `guscio-slang/prova.py` conta quell'avviso ed esce con 1
   (MISURATO su 3 esempi, anche uno misto con DPI-C e `$c`, `lab/rtl-fpga/mercato/guscio-slang/LEGGIMI.md`).
2. **Collaudo della fase 5 su un banco UVM vero** (0 €): il banco UART di OpenTitan di questa prova, con gli script già
   scritti (`uvm/prepara.sh`, `uvm/esegui.sh`), accanto ai 2-3 banchi di U5. Oggi fallisce (§5): serve a sapere quanti
   banchi dei clienti restano fuori, prima della fase 5.
3. **Misurare il simulatore a pagamento contro di noi, una volta** (serve il sì di Mirco: licenza o account). Il
   numero che decide il gruppo C è S_c sui nostri design (§6). DSim gratis non c'è più: la licenza individuale gratuita
   era supportata fino al 1/9/2026 (RIPORTATO, [forum Altair](https://community.altair.com/discussion/66837/)). Si può fare insieme alla prova del punto 1.
4. **Per il gruppo B, il posto "in mezzo"** fra simulatore ed emulatore (blocchi e sottosistemi, compilazione breve),
   già scritto come ipotesi da misurare in `../aziende-ai/ANALISI.md`.
5. **Ridurre D fuori dalla Cina** prima di vendere (0 €): stesse ricerche sulle 99 aziende D1 fuori dalla Cina.

## 8. Punti aperti e come si chiudono

| Punto | Come si chiude (misura) |
|---|---|
| Il guscio gira dentro un simulatore a pagamento (Piano B)? | prova con VCS, Xcelium o Questa (licenza: sì di Mirco); prima, a 0 € e appena il guscio esiste (G0), controllo con slang (avviso `unknown-sys-name`, contato da `guscio-slang/prova.py`) che non usi costrutti propri di Verilator |
| G sui chip dei clienti (quanto scala Verilator con i thread) e velocità del simulatore a pagamento contro la nostra | una corsa dello stesso design con il simulatore a pagamento e con il nostro flusso (licenza: sì di Mirco); G si misura a 0 € su design pubblici con Verilator |
| UVM su un secondo banco | `uvm/prepara.sh` adattato a CORE-V-VERIF (0 €) |
| Gruppo D (162 aziende) | stesse ricerche (annunci e GitHub) sulle aziende D1 (0 €) |
| Numero di aziende di chip nel mondo fuori dalla Cina | nessuna fonte pubblica trovata; resta non noto |

## 9. File e come rifare i conti

Tutto in `lab/rtl-fpga/mercato/` (da lì):
```
python3 -I calcoli/elenco_aziende.py > dati/aziende-tutte.csv
python3 -I calcoli/prove.py > dati/prove.csv
python3 -I calcoli/gruppi.py --per-azienda dati/gruppi-per-azienda.csv > calcoli/uscita_gruppi.txt
python3 -I calcoli/gruppi.py --senza-sponsor > calcoli/uscita_gruppi_senza_sponsor.txt
awk -F';' -v SENZA_SPONSOR=0 -f calcoli/gruppi.awk dati/prove.csv dati/aziende-tutte.csv > calcoli/uscita_gruppi_awk.txt
python3 -I calcoli/velocita.py > calcoli/uscita_velocita.txt
awk -F';' -f calcoli/velocita.awk dati/velocita-commerciale-verilator.csv dati/tempi-commerciale-verilator.csv > calcoli/uscita_velocita_awk.txt
python3 -I calcoli/costo.py > calcoli/uscita_costo.txt
awk -v PARENDI=../dati/parendi_tab3.csv -f calcoli/costo.awk > calcoli/uscita_costo_awk.txt
python3 -I calcoli/piccoli.py > calcoli/uscita_piccoli.txt
awk -F';' -f calcoli/piccoli.awk dati/gruppi-per-azienda.csv > calcoli/uscita_piccoli_awk.txt
python3 -I calcoli/github_codice.py dati/github-org.csv > dati/github-codice.csv     # rete, circa 45 minuti
python3 -I calcoli/github_codice.py dati/github-org-2.csv > dati/github-codice-2.csv
bash uvm/prepara.sh /home/claude/uvmprova && bash uvm/esegui.sh /home/claude/uvmprova   # riscrive uvm/log/
cd guscio-slang && /home/claude/venv-slang/bin/python -I prova.py solo_verilator.sv standard.sv misto.sv > uscita.txt   # pyslang==9.1.0, --only-binary :all:
```

## 10. Revisione

Skill gstack usate a ogni giro, ognuna in un'istanza nuova: `plan-ceo-review` completa (modo HOLD SCOPE) sul
documento, `review` in modalità full con tutti gli specialisti su programmi, dati e documento. Revisore esterno: a
ogni giro un'istanza nuova di Claude con solo i file e la domanda (Codex non è installato). Rapporti in
`gstack/01-…` - `gstack/10-…`; esiti del revisore esterno e correzioni in `gstack/revisore-esterno.md`. Le istanze
gstack non hanno lanciato telemetria né Codex; il preambolo delle skill ha però scritto righe nei registri locali di
gstack fuori dal repo (`/root/.gstack/projects/Mircoguidetti-fenvix/timeline.jsonl`, `egress.jsonl`: avvio della
sessione e controllo di versione verso raw.githubusercontent.com), come rilevato al giro 5.

| Giro | plan-ceo-review (C/A/M/B) | review (C/A/M/B) | Revisore esterno (C/A/M/B) |
|---|---|---|---|
| 1 | NON PULITO 0/1/4/4 | PULITO 0/0/3/6 | NON PULITO 0/2/2/4 |
| 2 | NON PULITO 0/1/1/4 | PULITO 0/0/2/4 | NON PULITO 0/1/1/1 |
| 3 | PULITO 0/0/2/2 | PULITO 0/0/1/3 | PULITO 0/0/2/0 |
| 4 | PULITO 0/0/2/2 | PULITO 0/0/0/2 | PULITO 0/0/1/4 |
| 5 | PULITO 0/0/0/5 | PULITO 0/0/0/3 | PULITO 0/0/0/2 |

Gli ALTI dei giri 1-2 (base di S diversa da quella dei confronti di velocità; banco UVM che non compila su Verilator
mentre il piano lo dà per buono; Piano B della fase 5 non citato) sono corretti. Tutti i medi e i bassi provati sono
corretti; ogni correzione è stata riletta al giro dopo da istanze nuove, e quelle del giro 5 (bassi) da un revisore
esterno nuovo: PULITO, 0/0/0/2 (`gstack/revisore-esterno.md`, "Rilettura").

## 10-bis. Ricontrollo da capo (19/12/2026)

Per la regola del progetto (lavoro finito molto prima della stima) lo studio è stato ricontrollato da capo il
19/12/2026: conti rifatti (i gruppi in tre modi), prove di Verilator di A e B e un campione di C1 rilette, un campione di D1
cercato di nuovo, prova UVM rifatta da zero. Il ricontrollo ha spostato FuriosaAI da B a C1 (la sua sola prova di
Verilator erano esempi di una libreria, che per la regola di §2 non contano): i numeri di questo documento sono già
quelli dopo lo spostamento. La conclusione regge (il mercato dei soli test Verilator che si vede oggi è piccolo; l'incasso è un ordine di grandezza e un massimo del numero di aziende non lo abbiamo); dettagli, numeri nuovi (fuori dalla Cina, 36 aziende
C1 non nominano né un emulatore né prototipi FPGA: è un massimo di quelle che non ne usano uno, per esempio Arm usa
Palladium) e revisioni in `ricontrollo/RICONTROLLO.md`.
Una seconda passata lo stesso giorno (chiesta da Mirco, `ricontrollo/RICONTROLLO.md` §3-bis) ha riletto le prove di
emulatore e FPGA di B, cercato un emulatore per le aziende di A, ricercato il campione di D1 e riletto 8 delle 36 C1:
Western Digital passa da A a B (R4); A+B resta 18, quindi incasso e soglie non cambiano.

## 11. Tempo contro la stima

Stima (`STIMA-LAVORO.md`, scritta alle 16:10 UTC): 23-31 ore. Tempo reale, da orologio: dal sì di Mirco alle 15:52 UTC
(le prime fonti sono salvate alle 15:57, prima della stima scritta) alla fine dei 5 giri e della rilettura, alle 18:19 UTC
(MISURATO con `date -u` prima del commit): circa 147 minuti (le ricerche e i revisori sono girati in parallelo). È molto meno della stima:
per la regola del progetto la stima va trattata come da junior e il lavoro rivisto da capo; i 5 giri di revisione con
istanze nuove, che hanno rifatto ogni conto e la prova UVM, servono a questo. La parte che ha preso meno del previsto è
il punto 2 (strumenti per azienda): 56 annunci letti e 594 ricerche su GitHub, non un annuncio per ognuna delle 280
aziende; il resto è nel gruppo D (D1 = 156), detto in §3.
