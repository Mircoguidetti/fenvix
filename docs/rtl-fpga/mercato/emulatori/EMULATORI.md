# Gli emulatori sono sempre occupati, quindi molti test vanno in simulazione nel cloud? (19/12/2026)

Domanda di Mirco (thread "Verificare se gli emulatori sono sempre occupati", 19/12): le aziende di chip comprano
emulatori da milioni, ma gli emulatori sono lenti da avere e sempre occupati, quindi molti test devono girare in
simulazione nel cloud, anche nelle startup con 300-700 M$ raccolti. Se è così, il prodotto è molto vendibile? Mirco
chiede un'opinione da CEO, non una conferma.

**Cosa vendiamo e a chi (da `../MERCATO.md`):** un servizio a ore che fa girare la simulazione RTL di un chip più
veloce di Verilator su FPGA AWS F2, dentro la CI; con il Piano B UVM anche alle aziende che oggi usano un simulatore a
pagamento (VCS, Xcelium, Questa). Qui conta solo il lavoro di verifica che gira in simulazione su CPU: i numeri sugli
emulatori servono a capire quanto di quel lavoro esiste e perché.

**Partito da quello che c'era (non rifatto):** `../MERCATO.md` (§6 prezzo massimo, §7 punto 3 e 4, gruppi A, B, C1),
`../ricontrollo/RICONTROLLO.md`, `../../aziende-ai/ANALISI.md` (emulatore 21,6-50,4 volte il nostro traguardo; Etched
16 ZeBu), `../../aziende-ai-revisione/REVISIONE.md` §3.2 (ZeBu Cloud e Palladium Cloud usati da startup; C8 "un emulatore
costa milioni" lasciato non verificato), `../../testbench-clienti/STIMA.md` (UVM metodo principale per 15 aziende su 19;
nostra velocità con UVM 1,4-2,1× Verilator), `../../../../studi/prezzi/PREZZI.md` §2.2-2.3 (nessun prezzo pubblico di
licenze ed emulatori; costo per porta; Metrics 2,40 $/h), `../../vendita/COME-VENDERE.md` §4. Nuovo qui: le fonti del §3
sulla condivisione degli emulatori, il costo per ora, l'accelerazione UVM misurata e le correzioni al primo giro del
coordinatore.

Etichette: MISURATO = conto fatto da me con un programma salvato; RIPORTATO = scritto in una fonte terza; DICHIARATO =
detto da un venditore (o da chi lavora per lui) su sé stesso; STIMATO = mio ragionamento sui numeri delle fonti. Le
pagine sono state lette con uno strumento che riassume: le frasi fra virgolette sono quelle che lo strumento dà come
testo esatto, e i revisori esterni dei giri 1-7 le hanno rilette con lo stesso strumento; i giri 4 e 5 hanno trovato un
titolo non esatto e una citazione attribuita alla fonte sbagliata (corretti); al giro 7 le frasi erano uguali alle fonti. Due siti
(cadence.com, dvcon-proceedings.org) non si scaricano con curl da questa macchina: i due PDF non sono stati confrontati
byte per byte.

Conti: `lab/rtl-fpga/mercato/emulatori/conti.py` e `costo_test.py`, rifatti nei rispettivi `.awk`;
uscite uguali (MISURATO, `diff` vuoto).

## 1. Risposta breve

**In parte sì.** La tesi ha quattro pezzi: uno regge, due reggono a metà, uno non si può decidere con le fonti. E la
conclusione "quindi il prodotto è molto vendibile" non segue da sola.

| Pezzo della tesi | Esito | Prova principale |
|---|---|---|
| Gli emulatori costano milioni | **Vero** | 2-3 M$ all'anno di licenze software per ogni sistema Palladium (3-5 M$ in un altro punto, chiamati "software/maintenance"; la fonte non dice come le due cifre stanno insieme) (RIPORTATO, SemiAnalysis 2026); circa 1 M$ per una configurazione di partenza (RIPORTATO, Arteris 2020); sotto 10 M$ fino a 50 M$ per 1 miliardo di porte secondo la fonte (STIMATO, §2) |
| Sono sempre occupati | **Vero a metà: condivisi, in coda e tenuti pieni apposta, e i lavori piccoli vengono spostati quando arriva un chip grande; "sempre" non è misurato** | chi li possiede li riempie di regressioni per ripagarli ("You have to keep the emulator busy", HPE 2020, RIPORTATO); AMD e SiFive (clienti, 2021, RIPORTATO): "When a 5 billion-gate design comes on, it scatters the smaller ones", "You will never have enough emulators"; Cadence vende il suo cloud per quando la capacità in casa non basta (DICHIARATO, 2019); nessuna fonte pubblica dà un tempo di attesa |
| Per questo molti test vanno in simulazione nel cloud | **Vero a metà** | molti test vanno in simulazione, ma soprattutto **per scelta** (test di blocco, decine di migliaia di lavori in parallelo, banchi UVM non riscritti per l'emulatore); il picco che spinge verso il cloud è sulle licenze dei simulatori. Quando l'emulatore è pieno, i venditori vendono **emulatore in affitto** (§3) |
| Le startup da 300-700 M$ hanno un emulatore solo | **Non deciso dalle fonti** | nel repo: Olix (round da 312 M$, DICHIARATO) negli annunci letti non nomina emulatori, solo un prototipo su FPGA; Fractile (720 M$ di serie C, appena sopra l'intervallo) nomina cocotb e Verilator, nessun emulatore (`../../aziende-ai/ANALISI.md` §1, §4.3 e §4.6; un annuncio non prova cosa c'è in casa). L'unico esempio con il numero di emulatori è Etched (800 M$, fuori dall'intervallo): 16 unità ZeBu Server 5 "for complete Sohu chip emulation" e 40 sviluppatori software (DICHIARATO da Synopsys); la fonte non dice se le 16 unità lavorano insieme sul chip intero (come le legge `ANALISI.md`) o separate. Altre startup affittano emulazione nel cloud (NeuReality, SiMa.ai, Akeana) |

**Da CEO, quello che penso:**

1. **Mirco ha ragione sulla cosa che conta:** anche dove c'è un emulatore resta un mucchio grande di lavoro che gira in
   simulazione su CPU, con licenze, anche nel cloud (decine di migliaia di nodi che "may be needed" per le regressioni,
   Cadence, DICHIARATO; "thousands of simulations in parallel" come obiettivo di un utente anonimo che stava valutando Metrics, RIPORTATO; quanto
   spesso si vada nel cloud nessuna fonte lo misura). E chi ha l'emulatore lo tiene pieno apposta per ripagarlo (HPE, Arteris), e quando arriva un chip grande i
   lavori piccoli (fra cui, STIMATO, quelli della nostra taglia) vengono spostati ("You need to displace the smaller jobs to make way",
   Alex Starr di AMD; "You will never have enough emulators", Nasr Ullah di SiFive; RIPORTATO, panel DVCon Europe 2021,
   §3.1). La stessa fonte dice che i lavori piccoli possono aspettare il loro turno sull'emulatore ("Smaller jobs may be on a batch
   schedule to get on the system when they can"): quanto aspettano non è misurato, e che vadano in simulazione nessuna
   fonte lo dice (§3.2). Quell'attesa è la porta del punto 3. Questo allarga il nostro cliente oltre "chi non
   compra emulatori" (gruppi B e C1 di `../MERCATO.md`), come già diceva il Piano B UVM.
2. **Non sono d'accordo che questo renda il prodotto "molto vendibile".** Con i numeri:
   - quel mucchio è fatto soprattutto di **regressioni**: tanti test corti dove nessuno aspetta il singolo test, conta
     il costo per test. Contro Verilator lì **perdiamo** anche a prezzo 0 sotto S = 5,55 (`../MERCATO.md` §6). Contro
     il simulatore a pagamento, in regressione, `../MERCATO.md` §6 dice già "in regressione il cliente C perde, a meno
     che le licenze costino più di quanto dicono le fonti pubbliche": lì decide **il costo della licenza per ora** (deve
     superare L*, 3,61-9,10 $/h al prezzo medio con il Piano B, G = 20,6 e GEM media; con G = 2,30 sale a 58,78-189,60,
     `calcoli/uscita_costo.txt`), e quel prezzo non è pubblico;
   - S_c (nostra velocità contro il simulatore a pagamento) va **da 0,76 a 11,5** nella tabella di `../MERCATO.md` §6 (fino a 0,58-0,59 in altre
     combinazioni di `calcoli/uscita_costo.txt`; 1,3-11,5 solo con G = 20,6; senza i valori di ESSENT e Snyder, che lo stesso §6 tratta a parte) e **non è
     misurato**; sotto 1 il cliente perde anche a prezzo 0;
   - **"costiamo meno dell'emulatore per test" non è un argomento che possiamo usare: sui test della nostra taglia
     l'emulatore costa meno di noi.** Un test della taglia di lr10 (circa 20 M porte) usa circa il 2% di un emulatore
     da 1 miliardo di porte, che gira pieno di altri lavori (Palladium Z1: "4MG job-size granularity", "up to 2304
     simultaneous users", DICHIARATO,
     [scheda Cadence](https://newstaging.cadence.com/content/dam/cadence-www/global/en_US/documents/tools/system-design-verification/palladium-z1-ds.pdf)):
     per lo stesso test costa 0,002-0,04 volte noi al prezzo medio (`costo_test.py` caso B, STIMATO). Anche il caso
     peggiore per l'emulatore, un test che lo occupa tutto (un chip che nelle nostre 8 FPGA non entra), dà 0,12-0,68
     con il solo software e 0,14-2,04 con l'hardware da pagare (caso A). L'unica eccezione possibile è un banco UVM
     non portato sull'emulatore, che resta sulla CPU e lo frena (§4): quanto, non è misurato.
3. **Dove la tesi di Mirco apre davvero una porta: il tempo e il banco non riscritto.** Un test lungo di sottosistema che oggi
   aspetta il suo turno sull'emulatore, o la sua compilazione, o un banco UVM da riscrivere per l'acceleratore, e
   intanto gira per ore nel simulatore (che i lavori piccoli possano aspettare in coda è RIPORTATO da AMD, §3.1; che intanto
   girino nel simulatore è STIMATO). Lì vendiamo "lo hai adesso, con lo stesso banco". È il "posto in mezzo" già
   scritto come ipotesi in `../MERCATO.md` §7 punto 4 e `../../aziende-ai/ANALISI.md` §1 punto 3.
4. **Soluzione concreta (niente lavoro nuovo, è tutto nel piano):** "è vendibile?" si chiude con le misure che il piano
   ha già, non con una sola:
   - **per chi usa un simulatore a pagamento (gruppo C): S_c** sullo stesso banco (`../MERCATO.md` §7 punto 3, P3 in
     `../../PIANO-v4.md` §9 voce 10, licenza con il sì di Mirco). Decide due cose insieme: i test in cui qualcuno
     aspetta (soglia 2,43 al prezzo medio di 23 $/h, 1,58 a prezzo 0, con w = 0,25,
     `lab/rtl-fpga/mercato/calcoli/uscita_costo.txt`) e una delle tre misure del posto in mezzo (la nostra velocità con
     il banco del cliente). Per questo la metterei prima. Per le **regressioni** del gruppo C serve
     in più il prezzo della licenza per ora, che non è pubblico (`../../../../studi/prezzi/PREZZI.md` §2.2). Prima della
     licenza non c'è un modo gratuito di avere S_c: DSim gratis è finito il 1/9/2026 (RIPORTATO in `../MERCATO.md` §7);
   - **per il posto in mezzo (gruppo B): le tre misure di `../../aziende-ai/ANALISI.md` §1 punto 3** (nostra
     compilazione al crescere della taglia, nostra velocità con il banco del cliente, compilazione dell'emulatore sui
     blocchi). Oggi nessuna delle tre è dimostrata; la nostra compilazione risulta già più lenta di Verilator (5,84-7,19
     volte, `../MERCATO.md` riga N5; parti da corse diverse e Verilator stimato, quindi ordine di grandezza), quindi è
     la prima da guardare.

## 2. Quanto costano (pezzo 1)

| Cosa | Numero | Etichetta e fonte |
|---|---|---|
| Software e manutenzione per sistema all'anno | "Every Palladium system pulls $2-3M in annual software licensing"; in un altro punto "$3-5M annual software/maintenance fees per system" (la fonte non dice come le due cifre stanno insieme; la seconda si chiama "software/maintenance"; in questo documento "solo software" vuol dire software e manutenzione, senza hardware) | RIPORTATO, [SemiAnalysis, EDA Market Primer, 21/05/2026](https://newsletter.semianalysis.com/p/eda-market-primer); la stessa fonte usa "$50M of Palladium systems" solo come esempio ("Once a customer installs…"), non come un cliente vero |
| Spesa del mercato | "Hardware-assisted verification spending in Q4 2018 was larger than RTL simulation, according to Siemens EDA"; simulazione RTL "a bit less than $140 million per quarter"; emulazione e prototipi "growing at a 14% to 15% CAGR" | RIPORTATO, [Semiconductor Engineering, 27/05/2021](https://semiengineering.com/pushing-the-limits-of-hardware-assisted-verification) |
| Configurazione di partenza | "about a million dollars for an average starting configuration" | RIPORTATO, Khaled Labib (Arteris IP), [Semiconductor Engineering, 29/10/2020](https://semiengineering.com/is-hardware-assisted-verification-avoidable) |
| Mercato degli emulatori | "Hardware emulation alone is a $1.5B+ market"; Palladium 55-60%, ZeBu 35-40% | RIPORTATO, SemiAnalysis, EDA Market Primer (Lotus dice circa 2 miliardi, `PREZZI.md` §2.3) |
| Costo per porta | ZeBu 0,0025-0,01 $, Veloce 0,005-0,02 $, Palladium 0,02-0,05 $ | RIPORTATO, fonte debole (ACL Digital 2025, già in `PREZZI.md`) |
| Costo per porta, 2013 | "1-5 cents-per-gate" | RIPORTATO, [Jim Hogan, deepchip ESNUG 522, 18/04/2013](https://www.deepchip.com/items/0522-03.html) |
| Costo per porta, pubblicato il 24/02/2023 (il testo parla dei budget "for 2020", forse scritto prima) | "below one 'penny per gate'" | RIPORTATO, [Lauro Rizzatti, GSA](https://www.gsaglobal.org/forums/budgeting-for-hardware-emulation-platforms/) |
| Capacità per 1 miliardo di porte (sopra 1 miliardo l'emulazione cresce di più, Wilson 2024) | ZeBu 2,5-10 M$; Veloce 5-20 M$; Palladium 20-50 M$; Hogan 10-50 M$; Rizzatti sotto 10 M$: le fonti non sono d'accordo | STIMATO, `conti.py` punto 1 |
| Un'ora di un sistema Palladium, solo software (con la manutenzione nel tetto), acceso 24 ore su 24 | 228-571 $/h, cioè 14,4-36 volte una f2.48xlarge (15,84 $/h) | STIMATO, `conti.py` punto 2. Non è il costo di un test: più lavori girano insieme sulla stessa macchina (Arteris: "many configurations simultaneously emulating on the same hardware"), e per chi l'ha già comprato un test in più costa quasi zero |
| Lo stesso test, emulatore diviso noi, **caso A: un test che occupa tutto l'emulatore da 1 miliardo di porte (un chip che non entra nelle nostre FPGA: solo come limite), banco già portato sull'emulatore** | 0,12-0,68 al nostro prezzo medio (f2 + 23 $/h); 0,29-1,67 con la sola f2; con l'hardware ammortizzato in 5-7 anni ("The 5-7 year depreciation schedule", SemiAnalysis, RIPORTATO) 0,14-2,04 e 0,34-5,0 | STIMATO, `costo_test.py`: costo orario diviso la velocità (emulatore 21,6-50,4 volte il nostro traguardo, `ANALISI.md`). Il caso basso unisce l'hardware ZeBu (2,5 M$) al software Palladium (2 M$/anno): mescola due prodotti |
| Lo stesso test, emulatore diviso noi, **caso B: un test della taglia di lr10 (circa 20 M porte, 2% della macchina piena di altri lavori)** | 0,0023-0,0136 al prezzo medio con il solo software; 0,0027-0,041 con l'hardware; con la sola f2 al massimo 0,10 | STIMATO, `costo_test.py` caso B (granularità di 4 M porte, Palladium Z1, DICHIARATO). Con un banco UVM non portato sull'emulatore il conto cambia, di quanto non è misurato |

"Un emulatore costa milioni" (C8 di `REVISIONE.md`, prima non verificato) ora ha una fonte: **vero**.

## 3. Sono sempre occupati? (pezzi 2 e 3)

### 3.1 Cosa dicono le fonti

| Fonte | Cosa dice | Etichetta |
|---|---|---|
| Cadence, [white paper sul cloud per la verifica](https://newstaging.cadence.com/content/dam/cadence-www/global/en_US/documents/solutions/cadence-cloud/cadence-cloud-verification-wp.pdf) (stampato "08/19", 2019) | Palladium Cloud: "Existing customers with on-premise emulation hardware use it when peak project needs exceed available emulation capacity, thereby avoiding project schedule delays." | DICHIARATO (venditore che vende il cloud) |
| Rahman e altri, Università della Florida, [arXiv 2604.15073, 16/04/2026](https://arxiv.org/html/2604.15073v1), §6.1 | "emulator slots are often shared across multiple projects and teams", "so emulation must be scheduled and prioritized carefully", "emulator capacity is often reserved for tape-out–critical functional regressions" | RIPORTATO (articolo accademico, non dà numeri) |
| Lauro Rizzatti, [GSA, pubblicato il 24/02/2023](https://www.gsaglobal.org/forums/budgeting-for-hardware-emulation-platforms/) | "multiple emulation jobs submitted simultaneously through a queuing process that prioritizes jobs for maximum utilization" | RIPORTATO (consulente che ha lavorato per i venditori) |
| Mentor, [Semiconductor Engineering, 10/11/2016](https://semiengineering.com/need-emulation-now-youve-got-it/) | prima l'emulatore era legato a un progetto e **stava spesso fermo**; la cura venduta è code, priorità e sospendi-riprendi (+20% di capacità "typically") | DICHIARATO (parafrasi dello strumento) |
| [Semiconductor Engineering, 29/10/2020](https://semiengineering.com/is-hardware-assisted-verification-avoidable) | Alan Pippin (HPE): "You have to keep the emulator busy." "Unless you are constantly feeding jobs into the emulator, you're certainly not going to get good ROI." Khaled Labib (Arteris IP): "the box can be kept busy 24 x 7 running regressions"; "I can have many configurations simultaneously emulating on the same hardware" | RIPORTATO (clienti, non venditori) |
| [Tech Design Forums, "Emulation's scheduling challenge", 28/10/2021](https://www.techdesignforums.com/?p=10441), panel DVCon Europe del 26/10/2021 | Alex Starr (AMD): "Smaller jobs may be on a batch schedule to get on the system when they can." "When a 5 billion-gate design comes on, it scatters the smaller ones." "You need to displace the smaller jobs to make way." "A cloud or burst model is something the industry clearly needs." Nasr Ullah (SiFive): "You will never have enough emulators." | RIPORTATO (clienti, non venditori); nessun tempo di attesa |
| Synopsys, [26/08/2024](https://synopsys.com/blogs/chip-design/ai-chip-design-hot-chips-2024) | ZeBu Cloud "To meet increasing demand", 3 volte più capacità nel data center USA | DICHIARATO |
| Etched, [Synopsys](https://www.synopsys.com/blogs/chip-design/bumblebee-moment-ai-silicon.html) (già in `ANALISI.md`) | 16 unità ZeBu Server 5 "for complete Sohu chip emulation", 40 sviluppatori software, più di 30 corse all'ora; 32 server solo per costruire il modello | DICHIARATO; se le unità lavorassero separate sarebbero 2,5 sviluppatori per unità (`conti.py` punto 5), ma la fonte non lo dice |

**Cosa ne esce:** gli emulatori sono condivisi, messi in coda, dati prima ai lavori critici per il tape-out, e chi li
possiede li tiene pieni apposta per ripagarli, anche con regressioni di blocco (HPE, Arteris); quando arriva un chip
grande, i lavori piccoli vengono spostati, e "You will never have enough emulators" (AMD, SiFive). Questo è vero (più
fonti, di tipo diverso, anche clienti) e va nella direzione di Mirco. La risposta che chiedono i clienti è "a cloud or
burst model" (AMD), cioè più emulatore a richiesta, non più simulazione. **"Sempre" non è misurato:** nessuna fonte pubblica trovata dà
un tempo di attesa o una percentuale di uso. Ho cercato con circa 15 ricerche (code, "oversubscribed", "emulator
availability", "waiting for emulation", deepchip, SemiEngineering, SemiAnalysis, Wilson 2024), e il revisore esterno
con altre (SemiEngineering 2016, 2020, 2024, blog Siemens del 12/01/2026, blog Cadence del 5/7/2026): niente. Mentor
2016 dice che prima, con le prenotazioni rigide, gli emulatori stavano spesso fermi.

### 3.2 Perché i test girano in simulazione

Le fonti danno tre motivi, e nessuno di questi è "l'emulatore è pieno":

1. **Il banco UVM e la compilazione.** Per andare veloce sull'emulatore il banco UVM va riscritto (§4, Mentor), e
   l'emulatore va compilato a ogni modifica (ore sui chip interi secondo Samsung; sui blocchi le fonti si contraddicono e
   resta aperto, `ANALISI.md` §1 punto 3). Un lavoro di simulazione nel cloud costava 2,40 $/h nel
   2018 (Metrics, RIPORTATO da un utente anonimo che lo stava valutando, "not running production projects with the simulator today", [deepchip ESNUG 580](https://www.deepchip.com/items/0580-02.html)). Per un
   test di blocco che cambia spesso, la simulazione parte subito (STIMATO). Chi ha già l'emulatore, però, ci mette
   anche regressioni di blocco per tenerlo pieno (§3.1).
2. **Il tipo di lavoro.** Cadence (DICHIARATO, stesso white paper): a metà progetto le regressioni chiedono "decine di
   migliaia" di nodi piccoli o medi; vicino al tape-out le simulazioni del SoC intero chiedono meno nodi ma più grandi.
   "Approximately 59% of all ASICs designed today are verified using constrained-random simulation" (dato 2016).
   Wilson 2024 (RIPORTATO, [PDF del rapporto Siemens](https://static.sw.cdn.siemens.com/siemens-disw-assets/public/1NyfMZJ3nuPhMGQCGFDITG/en-US/ic-asic-functional-verification-trend-report-wp-86424-d3.pdf), letto con lo strumento che riassume: "the Accellera UVM is currently the predominant standard", "a significant increase in emulation adoption for designs exceeding 1B gates"):
   UVM è "the predominant standard" per i banchi; l'emulazione cresce soprattutto sopra 1 miliardo di porte.
3. **I picchi di simulazione.** Il problema dei picchi c'è, ma è sulle **licenze dei simulatori**, non sull'emulatore:
   "you must have these 100's of licenses ready to go to support your 'peak' usage needs" (stesso utente, 2018,
   RIPORTATO). Per questo esistono la simulazione nel cloud a consumo (Metrics, poi Altair, §4) e il "cloud bursting"
   di Cadence.

**Quando l'emulatore è pieno**, la risposta che i venditori vendono è più emulatore: Palladium Cloud ("when peak project
needs exceed available emulation capacity"), ZeBu Cloud (webinar "Cloud-Scale Emulation for Fast-Moving Startups", "consumption-based model", senza unità né prezzo pubblico). Non ho
trovato nessuna fonte che dica "quando l'emulatore è pieno spostiamo i test lunghi in simulazione". Non vuol dire che
non succeda: vuol dire che non è scritto da nessuna parte che ho letto.

## 4. Correzioni al primo giro del coordinatore

| Punto del primo giro | Esito | Prova |
|---|---|---|
| Ci sono code sugli emulatori | **Confermato in parte**: code e priorità sì, tempo di attesa non noto | §3.1 |
| Synopsys vende ZeBu Cloud alle startup | **Confermato** | [webinar "Cloud-Scale Emulation for Fast-Moving Startups"](https://www.synopsys.com/webinars/cloud-scale-emulation-for-startups.html) ("enables startups to access emulation on demand", DICHIARATO); NeuReality e SiMa.ai in `REVISIONE.md` §3.2; capacità ×3 nel 2024 |
| L'UVM gira in simulazione perché l'accelerazione si ferma a circa 10-50× (Amdahl) | **Corretto: non è un tetto fisso.** | Mentor ha misurato 60-491× su 9 design con banco UVM riscritto per l'acceleratore (DICHIARATO, [articolo DVCon](https://dvcon-proceedings.org/wp-content/uploads/uvm-and-emulation-how-to-get-your-ultimate-testbench-acceleration-speed-up.pdf), anno non stampato, riferimenti fino al 2015). Il metodo divide sempre il banco in due parti ("demands two separate hierarchies"), e il tetto è 1 diviso il peso della parte che resta sulla CPU: nell'esempio dell'articolo DPI, asserzioni e vincoli pesano circa il 10% e "Unless reduced, this overhead prevents overall testbench acceleration speed-up from reaching even a factor of 10"; con il banco al 20% "a 5X speed-up". Per avere 60-491× la parte sulla CPU deve pesare al più lo 0,2-1,7% del tempo di simulazione di partenza (`conti.py` punto 4). Quindi il freno vero è **il lavoro per riscrivere il banco e l'accesso all'emulatore (coda, compilazione)**, non Amdahl in sé. Nota: una riga della tabella non torna (Face Recognition: ½ h / 6,58 s = 274×, la tabella dice 128×, `conti.py` punto 3); le altre 8 tornano entro il 2,7% |
| Il concorrente vero sono flotte VCS/Xcelium/Verilator in cloud | **Confermato come direzione** | Cadence (decine di migliaia di nodi), un utente che valutava Metrics ("thousands of simulations in parallel", come obiettivo); quanto pesa ciascuno non è pubblico |
| Metrics acquisita da Altair nel 2023 | **Corretto: accordo firmato il 1/7/2024** | [comunicato Altair](https://news.siemens.com/en-us/altair-signs-agreement-to-acquire-metrics-design-automation-inc/) (oggi sul sito Siemens: Siemens ha comprato Altair per circa 10 miliardi $, [NAFEMS](https://www.nafems.org/about-us/media/news/industrynews1003/siemens-completes-10-billion-acquisition-of-altair-engineering/), data di chiusura non letta). Metrics vendeva simulazione SystemVerilog e VHDL come servizio nel cloud, a consumo |
| Precedenti FireSim e Parendi | **Confermati** (già nel repo) | `../../HANDOFF.md` §2-3, `../../CONCORRENTI-16-12.md`, `docs/memos/rtl-fpga-verifica-14-12.md` |

## 5. Punti aperti e come si chiudono

| Punto | Come si chiude |
|---|---|
| Quanto aspettano davvero le startup per l'emulatore | Nessuna fonte pubblica. Senza parlare con i clienti (regola del progetto) **resta non noto**; le misure qui sotto dicono se vinciamo quando il test arriva a noi |
| Le 16 unità ZeBu di Etched: insieme o separate | non scritto nella fonte; resta non noto |
| Prezzo dell'ora di emulatore in affitto (Palladium Cloud, ZeBu Cloud), il concorrente vero quando l'emulatore in casa è pieno | non pubblico (`../../../../studi/prezzi/PREZZI.md` §2.3, `../../aziende-ai-revisione/REVISIONE.md` S3); resta non noto |
| Prezzo della licenza del simulatore per ora (decide le regressioni del gruppo C) | non pubblico (`PREZZI.md` §2.2); resta non noto finché P3 non dà un prezzo vero |
| S_c (gruppo C): nostra velocità contro un simulatore a pagamento sullo stesso banco; soglia 2,43 al prezzo medio, 1,58 a prezzo 0, con w = 0,25 (qualcuno aspetta il test) | misura già nel piano: `../MERCATO.md` §7 punto 3, P3 in `../../PIANO-v4.md` §9 voce 10 (licenza: sì di Mirco) |
| Il "posto in mezzo" (sottosistemi) esiste? | le tre misure di `../../aziende-ai/ANALISI.md` punto 3 (nostra compilazione al crescere della taglia, velocità con il banco del cliente, compilazione dell'emulatore sui blocchi) |
| Le frasi di cadence.com e dvcon-proceedings.org | lette con lo strumento che riassume da due istanze diverse (uguali); da confrontare con il PDF prima di metterle in un documento per soldi (curl non li raggiunge da questa macchina) |

## 6. File

- Questo documento; conti in `lab/rtl-fpga/mercato/emulatori/` (`conti.py` e `conti.awk` → `uscita.txt`,
  `uscita_awk.txt`; `costo_test.py` e `costo_test.awk` → `uscita_costo_test.txt`, `uscita_costo_test_awk.txt`). Per
  rifarli: `cd lab/rtl-fpga/mercato/emulatori && python3 conti.py > /tmp/a && awk -f conti.awk > /tmp/b && diff /tmp/a /tmp/b`
  (uguale con `costo_test`).
- Revisioni: `gstack/` (skill gstack e revisore esterno).
- Nessun file del motore, del compilatore, dell'interprete o della fase in corso è stato toccato.
