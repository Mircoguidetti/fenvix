# Piano simulatore di chip su FPGA, versione 4 (rifatto da zero)

15/12/2026 · scritto da Claude su ordine di Mirco. Sostituisce `PIANO-v3.md` (che resta nel repo, non cancellato).

> **Avviso del 25/12/2026: Verilator misurato da noi su lr10 fa 19,96 kHz, non 9,27** (`verilator-lr10/RISULTATI-MISURA.md`). Le "volte Verilator" su lr10 scritte in questo piano e nei documenti di prima si dividono per 2,15. I clock che servono salgono di più, perché lo scambio fra le FPGA dura gli stessi microsecondi: vanno rifatti. I conti con un banco (UVM, cocotb) non si dividono e basta: vanno rifatti. Dove il testo parte da "motore al 3×" o "al 5,5×" come ipotesi, l'ipotesi resta. Il 25/12 la stima del motore era 3,5 volte a 250 MHz; dal 26/12, con il compilatore nuovo, è 6,1 con la corsia e 5,6 senza (a 229,9 MHz 5,6 e 5,2: `multi-fpga/RISULTATI.md`). L'obiettivo di 5,5× e la regola dei 4 mesi non cambiano. Le date nuove sono in `tabella-di-marcia/TABELLA-DI-MARCIA.md`.

## 1. Le risposte, prima di tutto

**Ordine delle fasi.** La fase 0 e la fase 1 partono lo stesso giorno. La fase 2 parte quando la fase 1 ha
consegnato il formato FNX-IR con il suo interprete (traguardo M1, giorno 6). La misura dello scambio tra le 8 FPGA
(fase 3a) si prepara dal giorno 1 e si misura appena AWS concede la quota F2. La fase 3 parte quando il generatore di
istruzioni della fase 2 ha compilato un chip vero (giorno 17). Le fasi 4, 5 e 6 partono ciascuna quando esiste il
pezzo che usano (tabella 3). Ogni dipendenza ha un motivo tecnico scritto. Dove non c'è un motivo tecnico, si lavora in
parallelo.

**Quando arriva il numero vero (fase 4):** giorno 72,5, cioè il 26/02/2027 (STIMATO, calcolato da
`lab/rtl-fpga/piano-v4/calendario.py`, rifatto in `calendario_awk.sh`: stesso risultato). Prodotto pronto da
mostrare: 12/03/2027, 12,4 settimane (STIMATO). Fatto tutto in fila, una fase dopo l'altra, sarebbero 151,5 giorni,
21,6 settimane (STIMATO, stesso programma, senza le installazioni che servono solo ai thread paralleli). Il parallelo
fa risparmiare 9,3 settimane senza spendere un euro in più: si spendono gli stessi soldi, solo prima.
**Queste date non sono aggiornate:** mancano le aggiunte dal 17/12 in poi, il core v4 e la corsia (sezione 4, "Margini"). La data
nuova non è calcolata.

**Quanto costa:** 1.752,40 € con IVA stimati nelle fasi 3a-6, tetto bloccato 3.818,16 € (STIMATO,
`lab/rtl-fpga/piano-v4/costi_v4.py`, rifatto in `costi_v4_awk.sh`: stesso risultato). Le aggiunte del 17/12, del 19/12 (Piano B UVM anticipato), del 22/12 e del 23/12 hanno voci a pagamento fuori
da questo tetto, ciascuna con un sì a parte, in parte già dato (sezione 7, sotto la tabella). Il v3 diceva 1.548,48 €: era
basso, perché contava le sintesi a 6 ore (fase 3) e a 8 ore (fase 4) quando lo stesso piano dice 6-16 ore, e non contava la simulazione con il
kit AWS (sezione 7). Fasi 0, 1 e 2: 0 €.

**Due obiettivi (dal 22/12/2026, sì di Mirco):** il 3× su Verilator sul SoC grande resta; accanto c'è il secondo, con
un banco UVM vero battere sia Verilator sia VCS su più core, in tempo e in costo (sezione 2). La strada sono i
pacchetti UVM (fase 5), che vengono prima di G5, U5c parte 2, P2 e cocotb.

**Cosa decide Mirco:** solo le cose elencate nella sezione 9 (sì per partire e per le spese, l'account AWS che può
creare solo lui, una domanda sulla società, e i sì per ciò che esce dal progetto). Tutto il resto lo decido io e lo scrivo.

**Questo piano è sicuro?** Sì, nelle dipendenze e nell'ordine: ogni dipendenza è un fatto tecnico (un pezzo usa
l'uscita di un altro). Le durate e i costi sono stime con il loro motivo, etichettate STIMATO. Il rischio esterno più
grosso è la quota F2 di AWS: ha una catena di alternative propria (sezione 6, fase 0) e 10 giorni di margine prima di
spostare la fine del progetto (STIMATO: calcolato dal programma su durate stimate).

## 2. Cosa vendiamo e a chi, e l'obiettivo

**Cosa vendiamo e a chi:** ore di simulazione RTL (Verilog/SystemVerilog) più veloci di Verilator, dentro la CI, a
startup di chip (RISC-V, AI) che usano Verilator e non comprano emulatori. Nessun colloquio con clienti finché il
prodotto non è pronto.

**Obiettivo 1, misurabile:** sul SoC Rocket grande di riferimento (lr10) almeno 3 volte il miglior Verilator
multithread, cioè 3 × 19,96 kHz = 59,9 kHz (MISURATO da noi il 25/12/2026; prima erano 27,8 kHz, dai 9,27 di Parendi tab. 3, `lab/rtl-fpga/dati/parendi_tab3.csv`).

**Dove siamo sull'obiettivo 1 (23/12/2026):** lr10 vero, compilato per 8 FPGA con 266 core l'una, era stimato **da 4,9 a 8,6
volte** i 9,27 kHz, cioè **da 2,3 a 4,0 volte** il Verilator misurato, con il core v4 a 250 MHz (STIMATO da VCPL MISURATI, 3.074 e 3.164 con due divisioni;
`core-v4/CONFRONTO-D4.md` §3). Non è ancora provato su FPGA. Vale a queste condizioni:
- **si toglie dal chip lo stato morto,** cioè i registri che non arrivano a nessuna uscita (due contatori di debug fanno quasi
  tutto il danno). Senza toglierlo lr10 **non** ci arriva: margine 0,19-0,25, dove 1 è il traguardo (STIMATO con i 9,27 kHz, oggi ancora meno,
  `lr10-fnxir/RISULTATI-LR10.md` §4). Quei registri non si possono più guardare nel debug. Il lavoro è nella fase 3, passo 3;
- **le FPGA si scambiano i valori da sole** attraverso la memoria dell'host (PCIM: il modulo è fatto e provato
  in simulazione, manca l'innesto nella CL: fase 3). Piano B: li sposta l'host con una barriera attiva da 1-2 µs, da misurare;
- **il circuito regge il clock** (STIMATO, `core-v4/conti-d4/lr10_vero.py` rifatto con 19,96 kHz, scambio lento): da 204 MHz, se l'ultimo invio parte al 40% del programma, a 382-397, se parte alla fine (erano 131-138). Il motore non passa i 250, quindi con lo scambio lento il 3× c'è solo se gli invii partono presto;
- **il banco di prova non interviene a ogni ciclo.** Se lo fa, si scambia due volte per ciclo e si va più piano.

Non verificato: 8 FPGA insieme, il clock, i programmi di lr10 intero eseguiti (eseguito solo il 3x3, 6 core), e il VCPL con la regola del
banco dei registri diviso. In `RISULTATI-LR10.md` §4 c'è un altro numero, il margine (VCPL ammesso diviso VCPL): 2,34-2,70 a
266 core e 2,84-3,19 a 320 (STIMATO, con i 9,27 kHz). Lì il traguardo è 1, non 3. Rifatto con 19,96 kHz, a 266 core è 0,82-1,14: non è sempre raggiunto. Non conta lo scambio dentro la macchina, quindi
qui vale il numero di `CONFRONTO-D4.md`.

**Obiettivo 2 (sì di Mirco, 22/12/2026): con un banco UVM vero, battere sia Verilator sia VCS su più core, in tempo e
in costo.** L'obiettivo 1 misura il chip da solo; questo misura il lavoro intero del cliente, banco compreso. Conti, fonti
e motivi: `obiettivo-uvm/OBIETTIVO.md`.

- **Per chi:** aziende con chip grandi e test UVM che durano ore o giorni. I blocchi piccoli con test corti no: la nostra
  compilazione non si ripaga.
- **Il freno è il banco, non il motore:** se pesa il 20% del tempo nessuno supera 5×, se pesa il 50% nessuno supera 2×.
  Senza pacchetti, se il motore arriva al 3×, faremmo 2,14× e 1,50× (STIMATO, viaggio host-FPGA a 0). Per questo la strada
  sono i pacchetti UVM (fase 5).
- **In tempo:** stesso chip, stesse transazioni, stesso esito, banco già scritto bene. Bisogna battere il più veloce fra
  Verilator con il banco di oggi e Verilator con gli stessi pacchetti, e il più veloce fra VCS a 1 core e su più core con
  HyperSim (annunciato da Synopsys il 12/11/2026, senza numeri di velocità; DICHIARATO).
- **In costo:** tutto compreso (macchine, compilazione, attesa dell'ingegnere, nostro prezzo medio di 23 $/h), scrivendo
  durata, ora di lancio e corse per compilazione. Contro Verilator, per un test da 8 ore su lr10 con una corsa per compilazione, serve banco compreso circa **4×** (3,98, `obiettivo-uvm/COSTO-CLIENTE.md`, STIMATO). Contro VCS si aggiunge la licenza: la soglia è 4,3-4,8×, cioè **5×** per stare sicuri (STIMATO).
- **Cosa ci aspettiamo contro Verilator, con il motore al 3×** (STIMATO, da misurare): con i pacchetti circa 2,4-2,7× se il
  banco oggi pesa il 20% e circa 2,0-2,1× se pesa il 50%. **In tempo vinciamo** (senza contare la compilazione: con una corsa
  sola su lr10, contandola, sotto circa 2-4 ore si perde). **In costo, a 23 $/h, solo in un caso stretto:** banco al
  20%, test da circa 3-5 a 8-9 ore lanciati alle 9, 3 corse per compilazione su lr10; con una corsa sola quasi mai. Sui test
  di giorni no, perché di notte nessuno aspetta; sulle regressioni notturne nemmeno regalando il nostro prezzo (servono
  16,86×, `studi/prezzi/PREZZI.md` §3.3). **Quanto deve fare il motore per dare 4× con i pacchetti:** 4,92-6,53× se il banco pesa il 20%, da 16× a 79× se pesa il 50% (STIMATO, rifatto con 19,96 kHz). lr10 vero è stimato a 2,3-4,0×, alle condizioni scritte nell'obiettivo 1: oggi non ci si arriva in nessuno dei due casi. Su FPGA non è provato. Con il motore al 3× il 4× non si raggiunge. (Fino al
  22/12 qui c'era un margine da 0,56 a 1,63, stimato dal Rocket a 64 core: lr10 vero scambia molto meno.) I conti di
  questa voce restano con il motore al 3×, il caso prudente: con un motore più veloce il caso in cui si vince in costo si
  allarga, di quanto non è calcolato. Il prezzo lo decide Mirco dopo la fase 4. Contro VCS non si sa.
- **Raggiunto quando:** su FPGA vera, tempo e costo sono migliori di tutti i confronti qui sopra sul test di riferimento: 8 ore
  in Verilator, lr10 o un chip della stessa taglia, una corsa per compilazione, lancio alle 9. **Soglie decise da Mirco il
  24/12/2026, al posto del 2,45× (che era il pareggio):** almeno 4× il miglior Verilator, banco compreso, misurato da noi, per andare
  da un cliente; almeno 5× VCS sulla corsa, banco compreso, per vendere sul chip grande, misurato dal cliente se la sua
  licenza lo permette (`obiettivo-uvm/COSTO-CLIENTE.md`, `obiettivo-uvm/VELOCITA-SIMULATORI-A-PAGAMENTO.md`). Accanto si scrive sempre la media sulle ore di lancio. Senza una licenza si
  può dire solo "battuto Verilator", mai "battuto VCS": quanto va VCS con UVM è pubblico solo su un chip (OpenTitan), e noi lì non siamo misurati.
- **Se i pacchetti non rendono:** si vende prima a chi fa girare software lungo sul chip, dove il banco pesa poco e il
  3× resta, e UVM viene dopo.

Architettura, concorrenti, vincolo F2 (le 8 FPGA si parlano solo tramite la memoria dell'host, issue 819) e prezzi
restano quelli del piano v3, sezioni "Cosa costruiamo", "Concorrenti", "Vincolo F2" e "Prezzi": sono fatti
verificati in 4 giri di revisore e non cambiano. Cambiano i costi (sezione 7).
Aggiunta del 16/12/2026: Lotus (MIT, stesso metodo nostro su 8 FPGA) e FireAxe in `CONCORRENTI-16-12.md`.
Nota del 19/12/2026: sulla riga "cosa vendiamo e a chi" di questa sezione lo studio di mercato trova da 1 a 4
aziende (`mercato/MERCATO.md`, ricontrollato); il Piano B UVM anticipato (fase 5) serve ad arrivare alle aziende con
UVM e simulatore a pagamento. La riga resta questa: cambiarla è una decisione grande di Mirco (sezione 9 voce 8).
Nota del 22/12/2026: il sì di Mirco all'obiettivo 2 aggiunge un secondo cliente, scritto lì sopra; la riga vale per
l'obiettivo 1 e non cambia.

## 3. Cosa dipende da cosa, e perché

Regola: un lavoro aspetta un altro solo se usa la sua uscita. Altrimenti va in parallelo.

| Lavoro | Aspetta | Motivo tecnico |
| --- | --- | --- |
| Fase 0 (crediti, account, quote) | niente | è solo carta: nessun lavoro di fase 1 o 2 usa quello che produce |
| Fase 1 | niente | gira su questa macchina a 0 €, non usa AWS |
| Fase 2 | M1 della fase 1 (FNX-IR v1 + interprete, giorno 6) | la fase 2 compila FNX-IR in istruzioni del motore e confronta il risultato con l'interprete: senza i due pezzi non ha né l'ingresso né il riferimento |
| Generatore di istruzioni (fase 2) | Rocket piccolo diviso (fase 1, giorno 10) | il generatore si prova su un chip vero, non solo su PicoRV32 |
| Programma degli scambi (fase 2) | fine fase 1 (Rocket grande, giorno 12,5) | gli scambi tra 8 FPGA si dimensionano sul chip grande |
| Numeri finali della fase 2 | misura 3a (giorno 19) | il traguardo di efficienza dipende dal tempo dello scambio (≤ 4,81 con 2 µs, ≤ 4,22 con 10 µs, STIMATO, piano v3): con la misura il numero è uno, senza è un intervallo |
| Fase 3a, parte gratis (circuito di misura in Verilator) | account AWS (fase 0) e `installa.sh` (fase 1, giorno 1,5) | le protezioni di spesa vivono nell'account; gli strumenti vengono dallo script della fase 1 |
| Fase 3a, simulazione con il kit AWS e sintesi | quota Standard (fase 0) | Vivado per la VU47P esiste solo nell'immagine AWS e gira su m7i.4xlarge (16 vCPU), più delle 5 vCPU di un account nuovo |
| Fase 3a, misura | quota F2 a 192 vCPU | la misura usa una f2.48xlarge, che ha 192 vCPU |
| Fase 3, parte gratis (core RTL in Verilator) | generatore di istruzioni (fase 2, giorno 17) | l'insieme di istruzioni è provato solo quando il generatore ha compilato un chip vero con esso: partire prima vuol dire rifare il core se l'insieme cambia |
| Fase 3, integrazione con la shell | fine 3a | si riprende il codice DMA della 3a, già provato su FPGA vera |
| Fase 3, sintesi di prova del core v4 (D4, 23/12) | attacco della v4 alla shell e comandi AWS (3 g, 0 €); **risultato della sintesi in corso sul core di oggi** | quella in corso dà uno dei due numeri per il clock della B e dice dove sta il percorso peggiore: se è nella parte che emette le istruzioni si corregge prima di lanciare; senza quella correzione si rischia di pagare due sintesi della v4 invece di una. Il risultato di questa dice se si fa la v4 o la strada B |
| Corsia, prova gratis su PicoRV32 e Rocket piccolo (C1-C5a, fase 3, 23/12). **Finita il 24/12:** C1 (`corsia-v4/CORSIA-v4.md`), C3 (`corsia-v4/interprete/RISULTATI.md`), C2, C4 e C5a (`lane-compiler/RISULTATI.md`) | contratto ISA v4 (scritto); prima parte del compilatore v4 sul ramo. La nota sui riporti spezzati c'è già (`riporti-corsia/RISULTATI.md`, 23/12) | il compilatore con la corsia usa quello della v4 da fuori: partire prima vuol dire inseguire file che cambiano. Non aspetta la sintesi di prova: i due chip stanno in una FPGA |
| Corsia, calendario di lr10 (C5b) e domanda a Mirco | C1-C5a (fatti, gli ultimi il 24/12), scelta fra v4 e B, compilatore per 8 FPGA della strada scelta, **e la corsia con più FPGA in `lane-compiler`** (oggi si ferma con più di una) | lr10 sta su 8 FPGA |
| Corsia, circuito (C7) | sì di Mirco dopo C5b | prima non si sa se serve |
| Fase 3, sintesi alla taglia di lr10 | scelta fra v4 e B; PCIM nella CL; programma e memoria nelle URAM; O8; lr10 compilato per la strada scelta e controllato nei limiti del core; con la B, anche lo scambio veloce dentro il core (5 g); **decisione di Mirco sulla corsia e, se è sì, il suo circuito (C7)** | la corsia cambia il circuito in ogni strada: deciderla dopo vuol dire rifare questa sintesi, o le 30 |
| Fase 3, 30 sintesi a pagamento | fine fase 2 (giorno 33); dal 23/12 anche la sintesi alla taglia di lr10, con il clock che basta (fase 3, passo 5) | si spende per sintetizzare solo dopo che il modello dice quanti core e che frequenza servono, e una volta sola, sul core giusto |
| Fase 4, runtime host | fine simulazione della CL (fase 3, giorno 32,5); dal 23/12, per la parte che parla con la CL, anche la scelta fra v4 e B e l'interfaccia del PCIM scritta in `CL.md` | il runtime parla con l'interfaccia della CL, che la v4 e il PCIM cambiano. La parte sul modello software può partire prima |
| Fase 4, SoC grande su r7i.8xlarge (**per lr10 non serve più:** si compila su questa macchina a 0 €, prima della sintesi alla sua taglia; nota nella fase 4) | fine fase 2 e fine delle sintesi della fase 3 | il SoC grande lo compila il nostro compilatore (finito con la fase 2); la r7i (32 vCPU) parte dopo le 3 m7i della fase 3 (48 vCPU) perché insieme farebbero 80 vCPU, più delle 64 chieste |
| Fase 4, sintesi e misura | fine fase 3 | le 8 FPGA usano il core già provato su 1 FPGA |
| Fase 5, parte gratis | runtime host (fase 4, giorno 44) | $display e $finish passano dal runtime host |
| Fase 5, prova finale | fine fase 4 | la prova è sul SoC grande sulle 8 FPGA |
| Giro "corri da solo", parte 1 (fase 4) | regola nell'ISA (padrone dell'ISA, aggiunta del 17/12); solo con la strada B: con la v4 la regola è già nel contratto (`isa-v4/ISA-v4.md` §5.5) | il giro tiene fermi gli ingressi, che l'ISA v1 oggi vieta (§6) |
| UVM (fase 5, U0 e U3-U5b) | U0: guscio a mano di G0; U3-U5b: guscio generato (G1-G4); stesso thread | UVM gira sul guscio; come tutto il motore oggi vale solo per chip con un clock (FNX-IR §1); per i chip con più clock serve prima il lavoro sui più clock (U6, sezione 9 voce 9) |
| Piano B anticipato (fase 5: P0, P1, U5c parte 1) | P0: guscio a mano di G0 e guscio generato (G1-G4); P1: G1-G2; U5c parte 1: solo un Verilator all'ultimo tag | P0 e P1 controllano il guscio, quindi lo aspettano; U5c parte 1 usa il banco di OpenTitan e Verilator, non il guscio |
| U5c parte 2 (5b) | G4, G5, N5 (FNX-IR v2) e una correzione del convertitore | il chip della UART ha il reset asincrono attivo basso, che FNX-IR v0 ferma e FNX-IR v2 accetta; il banco legge segnali interni (G5); il convertitore oggi finisce la memoria su quel chip |
| Pacchetti UVM (fase 5, obiettivo 2) | chiusura del lavoro UVM in corso; per la tecnica bastano G1-G4 e U3; N5 solo se il chip scelto ha più clock o il reset asincrono | usano il guscio e gli stessi file del lavoro in corso: insieme si pesterebbero i piedi. Se U5 resta fermo ad aspettare N5, i pacchetti partono lo stesso, su un chip che il convertitore già accetta. La prova su FPGA aspetta anche la fase 4 |
| G5 (5b) | G1-G2 (ricerca dei nomi), G4 e, per i fili, la sonda nel convertitore e nel FNX-IR (sì di Mirco) | i registri interni si leggono con la ricerca dei nomi; i fili solo con la sonda |
| P2 (xsim, nella 5b) e P3 (simulatore a pagamento) | G4, un banco di U5 e un sì di Mirco; per il banco della UART anche U5c parte 2; per l'obiettivo 2 anche i pacchetti, il chip di riferimento e la fase 4 | provano il guscio in un simulatore che non è Verilator; P2 chiede un account e la rete verso AMD (voce A) o ore di m7i (voce B), P3 una licenza |
| Fase 5b (cocotb, K0-K2) | guscio della fase 5 (G1-G4); per ordine, UVM finita e prova finale della fase 5 | il motivo tecnico è il guscio, che cocotb usa così com'è; il resto è un ordine, non un fatto tecnico: Mirco ha deciso il 17/12/2026 prima UVM e poi cocotb, e dopo la prova finale cocotb non sta né nel margine della fase 5 né sul cammino critico (sezione 6, fase 5b) |
| Fase 6, riga di comando e CI | sintesi della fase 4 (giorno 63,5) | la riga di comando avvia l'immagine FPGA finale |
| Fase 6, prova di un estraneo | fine fase 5 | l'estraneo usa i testbench veri |
| Lavori dello stesso thread | il lavoro prima | un thread fa un lavoro alla volta: per esempio Chipyard aspetta M1 non perché usi FNX-IR, ma perché M1 sblocca la fase 2 e va fatto prima |

**Perché la 3a si anticipa (rispetto al piano v3, dove veniva dopo la fase 2):** il tempo dello scambio tra le FPGA
è il dato mancante più grosso del progetto. Con la misura in mano al giorno 19 (STIMATO), il primo numero della fase 2
(giorno 33) è un numero solo invece di un intervallo da 0 a 10 µs, e la fase 3 dimensiona il core sul dato vero prima
di pagare 30 sintesi. Il programma degli scambi della fase 2 si scrive comunque con il tempo dello scambio come
parametro, quindi non aspetta la misura e non si butta nulla se la misura arriva tardi. La spesa è la stessa: cambia
solo quando si fa. Chiede il sì di Mirco.

## 4. Calendario

Giorno 0 = 16/12/2026, se Mirco dà il sì entro il 16. Giorni di calendario, fine settimana compresi, come nel piano
v3. Tutte le durate sono STIMATE; il calendario è calcolato da `calendario.py` e rifatto in `calendario_awk.sh`
(stesso risultato, file `risultato_calendario*.txt`).

| Thread | Inizio | Fine | Lavoro (giorni) |
| --- | --- | --- | --- |
| Fase 0 | 16/12/2026 | 16/12/2026 | 1 |
| Attesa quota F2 (non è lavoro) | 17/12/2026 | 30/12/2026 | 14 |
| Attesa quota Standard (non è lavoro) | 17/12/2026 | 23/12/2026 | 7 |
| Fase 1 | 16/12/2026 | 28/12/2026 | 12,5 |
| Fase 2 | 22/12/2026 | 17/01/2027 | 26 |
| Fase 3a | 17/12/2026 | 03/01/2027 | 8 |
| Fase 3 | 02/01/2027 | 10/02/2027 | 38,5 |
| Fase 4 | 18/01/2027 | 26/02/2027 | 29,5 |
| Fase 5 | 29/01/2027 | 05/03/2027 | 21,5 |
| Fase 6 | 18/02/2027 | 12/03/2027 | 14,5 |

Ogni thread parte dopo mezza giornata di attesa del sì di Mirco (nel calendario). Le attese delle quote sono STIMATE:
nessun tempo è pubblicato.

**Cammino critico** (i lavori che, se ritardano, spostano la fine): fase 1 fino al Rocket piccolo → fase 2 →
sintesi e prove della fase 3 → fase 4 → prova finale della fase 5 → prova dell'estraneo in fase 6. Calcolato in due
modi (visita ricorsiva in Python, rilassamento avanti e indietro in awk): stesso elenco.

**Margini (STIMATI, giorni che un'attesa può durare in più senza spostare la fine):** quota F2 10 g (può arrivare
fino al 09/01/2027); quota Standard 15,5 g; sì di Mirco alla fase 2 e alla fase 3: 0,5 g ciascuno, quindi su quei due
sì ogni giorno di ritardo oltre la mezza giornata sposta la fine di un giorno; sì alla 3a 19,5 g, alla fase 4 10 g,
alla fase 5 13,5 g, alla fase 6 8 g. Le aggiunte del 17/12 ("corri da solo", cocotb, UVM) e del 19/12
(Piano B anticipato: P0, P1, U5c parte 1 nel margine della fase 5, +3-6 h; G5, U5c parte 2 e P2 nella 5b) non sono in questo calendario: il loro
effetto è scritto nella fase 5, sotto la tabella del banco del cliente (UVM, poi cocotb). Non ci sono nemmeno il core v4 e
la corsia (23/12): i loro giorni di lavoro sono nella fase 3, ma di quanto spostano la fine non è calcolato. Quindi il
26/02/2027 e il 12/03/2027 non valgono più come date.

**Quanti thread insieme:** al massimo 3 thread di costruzione nello stesso momento, in tre periodi: 24-25/12/2026
(fasi 1, 2, 3a), 02-03/01/2027 (fasi 2, 3a, 3) e 01-03/02/2027 (fasi 3, 4, 5).

## 5. Organizzazione del lavoro

- **Un thread per fase:** fase 0, 1, 2, 3a, 3, 4, 5, 6, e 5b (cocotb, dopo UVM: ordine deciso da Mirco il 17/12/2026). Ogni thread lavora solo sulla sua fase. Il thread lo apre il
  coordinatore quando Mirco dà il sì alla fase.
- **Il coordinatore non scrive ai thread di costruzione.** Mirco parla con ogni thread direttamente. I thread si
  scrivono tra loro solo quando uno aspetta l'altro (tabella 3): chi consegna un traguardo lo dice a chi lo aspetta.
- **Push dopo ogni passo:** ogni riga delle tabelle della sezione 6 finisce con un commit e un push sul ramo
  `claude/agenti`. Motivo tecnico: ogni thread ha la sua macchina, che si cancella dopo un periodo senza uso; quello
  che non è sul ramo si perde. Prima di ogni push: `git fetch` e merge, mai force-push.
- **Ogni fase scrive solo nelle sue cartelle** (`lab/rtl-fpga/faseN/`, `docs/rtl-fpga/faseN/`), così più thread
  sullo stesso ramo non si pestano. I tre file di contratto tra fasi hanno un solo padrone:
  `docs/rtl-fpga/contratti/FNX-IR.md` (fase 1), `ISA.md` (fase 2), `CL.md` (fase 3). Ogni modifica alza la versione
  e il padrone avvisa i thread che li usano. Quando il thread padrone ha finito, il contratto passa al thread che ha
  bisogno di cambiarlo (per esempio la fase 5 per $display nell'ISA): alza la versione, scrive il cambio in fondo al
  file e avvisa tutti i thread aperti che lo usano. Nessun cambio a un contratto senza versione nuova.
- **Strumenti uguali ovunque:** la fase 1 scrive `lab/rtl-fpga/installa.sh` con le versioni fissate; ogni thread
  nuovo lo lancia come primo passo (mezza giornata nella stima di ogni fase). Motivo: le macchine dei thread sono
  separate, gli strumenti compilati in un thread non esistono negli altri.
- **File grossi** (Verilog di Rocket, FNX-IR dei chip grandi): non vanno nel repo. A: allegati a una release GitHub
  del repo. Il repo è pubblico (dal 15/12/2026), quindi gli allegati sono pubblici: sono chip open source e il nostro
  formato è già nel repo pubblico, ma pubblicare chiede il sì di Mirco (sezione 9). B, se Mirco dice no: rigenerati da
  `installa.sh` in ogni thread che li usa (+2 g per thread, fuori dal cammino critico per le fasi 3, 4 e 5; +2 g sulla
  fine se serve alla fase 2); C: compressi nel repo solo se sotto 10 MB.
- **Credenziali AWS:** Mirco crea un utente con permessi limitati e le sue chiavi; vanno nei segreti dell'ambiente
  dei thread a pagamento (3a, 3, 4, 5, 5b, 6), mai nel repo. Ogni thread a pagamento controlla prima le quattro
  protezioni di spesa.
- **Ogni passo passa da gstack e dal revisore esterno** prima di dirsi finito (righe "gstack e revisore" nelle
  tabelle). Ai punti di approvazione decido io e scrivo "deciso da Claude, da rivedere".
- **Ogni numero ha l'etichetta** MISURATO, STIMATO, DICHIARATO o RIPORTATO.
- **Controllo delle stime:** se una fase finisce fuori dal ±30% della sua stima, il codice si considera da junior: si
  rivede da capo e, se manca qualcosa, si butta e si rifà. Il ±30% è la mia soglia per "molto prima o molto dopo".

## 6. Le fasi, lavoro per lavoro

Tutte le durate sono STIMATE, in giorni di calendario. Base: il ritmo di Claude nel repo (1-13 ore per esperimento
completo, RIPORTATO dal piano v3) e i tempi di sintesi della VU47P (6-16 ore l'una, STIMATO, piano v3). Ogni catena
di alternative va dalla meno cara alla più cara; fermarsi è solo l'ultima voce e segue la regola dei 4 mesi
(sezione 8).

### Fase 0. Crediti e quote (1 giorno, 0 €)

Il documento `docs/rtl-fpga/FASE0-crediti-quota.md` è scritto e ha passato un giro di gstack e revisore. Rivisto qui,
ha quattro punti da correggere:

1. **Manca la quota per le macchine normali.** Su un account nuovo la quota "Running On-Demand Standard" vale 5 vCPU
   e conta le famiglie A, C, D, H, I, M, R, T, Z (RIPORTATO, [quote EC2](https://docs.aws.amazon.com/ec2/latest/instancetypes/ec2-instance-quotas.html),
   letta oggi). Una m7i.4xlarge per Vivado ne usa 16: senza aumento non parte nemmeno la prima simulazione. **Si
   chiedono 64 vCPU:** il massimo del calendario è 4 m7i.4xlarge in parallelo nella fase 4 (64); la r7i.8xlarge (32)
   è messa dopo le sintesi della fase 3 apposta, così non si superano mai le 64.
2. **I 1.200 $ di crediti non sono sicuri.** Sicuri: 100 $ all'iscrizione (RIPORTATO, FAQ Free Tier). Altri 100 $
   con le attività guidate. I 1.000 $ di Activate Founders solo se c'è una società con un sito web funzionante. In più
   i termini dei crediti dicono che un credito "may not be used in conjunction with any other promotional or
   incentive offer" (RIPORTATO, [termini AWS](https://aws.amazon.com/awscredits/), sez. 6): che i 200 $ e i 1.000 $ si
   sommino non è garantito. La sez. 1 non esclude le istanze F2 né EC2 (RIPORTATO); lascia però ad AWS il diritto di escludere altri servizi, quindi la conferma vera è il primo addebito coperto. Da pagare
   sulle fasi 3a-6 (STIMATO, `costi_v4.py`, IVA su tutto il consumo): 1.660,27 € con 100 $; 1.568,15 € con 200 $;
   646,92 € con 1.200 $.
3. **L'account lo crea Mirco.** AWS non fa finire l'iscrizione senza un metodo di pagamento valido e un telefono
   che riceve SMS (RIPORTATO, [Create an AWS account](https://docs.aws.amazon.com/accounts/latest/reference/manage-acct-creating.html)).
   Io preparo la guida passo per passo e i testi delle domande; Mirco crea l'account e le chiavi.
4. **La quota F2 è il rischio più grosso.** L'unico caso pubblico trovato: a un utente servivano 24 vCPU e ha avuto
   solo 8, dopo 2 giorni senza risposta da Sales (RIPORTATO, [re:Post](https://www.repost.aws/questions/QU8gFl099BSQ65D1_eUlj1qQ)).
   Per questo la domanda parte il giorno 1, non dopo la fase 2.

| Lavoro | Stima | Motivo |
| --- | --- | --- |
| Correggere il documento della fase 0 con i quattro punti sopra, guida per l'account; gstack e revisore | 0,5 g | testo breve, fonti già lette oggi |
| Mirco crea l'account (paid plan) e le chiavi; invio delle due domande di quota (F 192 vCPU, Standard 64 vCPU) | 0,5 g | moduli standard; il tempo dipende da Mirco |

**Risposta di AWS (19/12/2026), chiusa: 32 vCPU F, cioè una FPGA; le 192 solo dopo aver usato le 32 (Mirco). Non si chiede più a
Mirco. Vale la strada di `tabella-di-marcia/QUOTA-AWS.md`; la catena qui sotto resta come elenco di alternative.**

**Catena se la quota F2 arriva più bassa o tardi (dalla meno cara alla più cara):**
- B: domanda in parallelo in us-west-2, con il sì di Mirco (Oregon ha le F2, RIPORTATO, [AWS 11/2025](https://aws.amazon.com/about-aws/whats-new/2025/11/amazon-ec2-f2-instances-four-additional-aws-regions/)),
  stessi passi; 0 €, +0 g;
- C: con 24 vCPU, la 3a misura il giro FPGA → memoria host → stessa FPGA su una f2.6xlarge (4 h, 8,90 €, nella
  riserva): è lo stesso percorso DMA dello scambio, manca solo il passaggio tra i due socket, che si misura prima della
  fase 4 con la quota piena; +0 g sul cammino critico (la 3a ha 10 g di margine);
- D: con 48 vCPU, la misura su f2.12xlarge (2 FPGA, 4 h, 17,80 €, nella riserva); +0 g;
- E: piano Business Support+ per un mese, minimo 29 $/mese (RIPORTATO, [listino supporto AWS](https://aws.amazon.com/premiumsupport/pricing)),
  32,59 € con IVA, nella riserva, sì di Mirco; +7 g;
- F: ultima voce: si continua con le fasi gratis (1, 2, parte gratis della 3) e si ripete la richiesta ogni 7 giorni,
  ogni volta con il sì di Mirco.

**Catena se la quota Standard arriva più bassa (stesse ore di macchina, quindi 0 € in più; cambia solo il tempo):**
- B: con 48-63 vCPU, 3 m7i.4xlarge ci stanno: la fase 3 non cambia, la fase 4 sintetizza su 3 macchine invece di 4
  (220 h / 3 = 3,1 giorni di macchina invece di 2,3); +0,8 g sulla fine (STIMATO, `quota_standard.py`);
- B2: con 32-47 vCPU, sintesi su 2 m7i.4xlarge (fase 3: 330 h / 2 = 6,9 giorni di macchina invece di 4,6; fase 4:
  220 h / 2 = 4,6 invece di 2,3); la r7i.8xlarge (32 vCPU) gira da sola; +4,6 g sulla fine (STIMATO);
- C: con 16-31 vCPU, una m7i.4xlarge alla volta: +9,2 g in fase 3 e +6,9 g in fase 4, +16,0 g sulla fine (STIMATO, `quota_standard.py`).
  La r7i.8xlarge non parte: il SoC grande (256 GiB) aspetta la nuova richiesta, che si fa con lo storico d'uso delle
  sintesi; il SoC grande ha 7 g di margine prima di spostare la fine (STIMATO, `calendario.py`);
- D: con 8-15 vCPU, la simulazione con il kit AWS su una r7a.2xlarge da 8 vCPU ("AMD recommends an r7a.2xlarge for
  use with Vivado", RIPORTATO dal team F2 su [re:Post](https://www.repost.aws/questions/QU8gFl099BSQ65D1_eUlj1qQ));
  simulazione e sintesi una alla volta lì. Costa meno all'ora della m7i.4xlarge (0,6086 $/h contro 0,8064 $/h,
  RIPORTATO da [instances.vantage.sh](https://instances.vantage.sh/aws/ec2/r7a.2xlarge) e MISURATO dal nostro
  listino), quindi 0 € in più; tempo: almeno +16,0 g come la voce C, di più perché ha metà delle vCPU; il SoC grande
  aspetta la nuova richiesta. Con meno di 8 vCPU (le 5 di partenza) Vivado non parte: si passa a E;
- E: piano Business Support+ (la stessa voce della catena F2, non si paga due volte);
- F: ultima voce: si continua con le fasi gratis e si ripete la richiesta ogni 7 giorni, ogni volta con il sì di Mirco.

**Catena crediti:** A Activate 1.000 $ (se c'è la società); B 200 $ dell'account nuovo; C 100 $ sicuri. Nessuna voce
blocca: i tetti del piano non contano i crediti.

### Fase 1. Banco di prova (12,5 giorni, 0 €, questa macchina: 4 core, 15 GB)

**Alla fine esiste:** PicoRV32, Rocket piccolo e il Rocket più grande che sta in 15 GB, letti da circt-verilog/firtool
non modificati, convertiti in FNX-IR, divisi in pezzi, eseguiti dal nostro interprete con lo stesso hash dello stato
di Verilator a ogni ciclo.

| Lavoro | Stima | Motivo |
| --- | --- | --- |
| Strumenti a versione fissa e `installa.sh` per gli altri thread; prova della release GitHub per i file grossi solo dopo il sì della sezione 9 (voce 2), che serve entro il giorno 6,5, quando parte la fase 2; senza sì si usa la voce B | 1,5 g | CIRCT precompilato (MISURATO: si scarica, 145 MB); Verilator e flex da sorgente; +0,5 g rispetto al v3 per lo script che serve ai thread paralleli |
| PicoRV32 di riferimento con Verilator e hash dello stato a ogni ciclo | 1 g | banco nostro che legge i registri senza modificare Verilator |
| Convertitore IR CIRCT → FNX-IR e documento del formato (`contratti/FNX-IR.md`) | 2 g | **il v3 diceva 1 g, è sbagliato:** memorie, registri con reset e larghezze diverse sono le parti che si rompono più spesso |
| Interprete di FNX-IR, stesso hash di Verilator su PicoRV32 | 1 g | **mancava nel v3:** senza un programma che esegue il nostro formato non c'è il confronto ciclo per ciclo; la fase 2 lo usa come riferimento |
| gstack e revisore: traguardo M1 | 0,5 g | sblocca la fase 2 |
| Chipyard per generare Rocket | 2 g | Scala/sbt, installazione lenta |
| Divisore v0 (grafo → KaHyPar → pezzi) e prova del chip diviso | 1 g | formato file standard di KaHyPar |
| Rocket piccolo diviso | 1 g | stessa catena, design più grande |
| Rocket grande in 15 GB e numeri per la fase 2 | 1 g | limite di memoria da misurare |
| gstack e revisore finale | 1,5 g | 4 passi dopo M1 |

**Catena (a parità di costo, dalla più breve):**
- B: fase 2 sui soli chip che passano, il Rocket grande si aggiunge in fase 4, +0 g, 0 €;
- C: l'interprete è troppo lento sul Rocket grande: FNX-IR tradotto in C++ e compilato invece che interpretato,
  +1 g, 0 €;
- D: Chipyard non si installa: rocket-chip da solo con il suo generatore, +1 g, 0 €;
- E: firtool (CIRCT, non modificato) per i chip in Chisel, +2 g, 0 €;
- F: Yosys non modificato scrive una netlist, nostro lettore verso FNX-IR, +7-14 g, 0 €;
- G: manca solo memoria per il Rocket grande: 10 h di r7i.8xlarge (23,79 €, nella riserva), sì di Mirco, +1 g;
- H: ultima voce: si continua con la catena (regola dei 4 mesi).

### Fase 2. Compilatore e modello software: primo numero (26 giorni, 0 €)

**Alla fine esiste:** compilatore nostro, modello C++ del motore ciclo per ciclo, stesso risultato di Verilator sui
3 chip, e il primo numero: efficienza del compilatore e velocità stimata su 1 e 8 FPGA con lo scambio misurato in 3a.

| Lavoro | Stima | Motivo |
| --- | --- | --- |
| Installazione dal nostro script | 0,5 g | macchina nuova |
| Insieme di istruzioni del core (`contratti/ISA.md` v1) | 2 g | come v3 |
| gstack e revisore sull'ISA | 0,5 g | la fase 3 costruirà il core su questo contratto |
| Generatore di istruzioni; Rocket piccolo compilato (traguardo M-GEN) | 7 g | come v3; sblocca la fase 3 |
| Programma degli scambi tra core e tra FPGA via memoria host | 7 g | come v3 |
| Modello C++ del motore ciclo per ciclo | 3 g | riusa l'interprete come riferimento |
| Confronto con Verilator sui 3 chip | 3 g | come v3 |
| Numeri con lo scambio misurato; gstack e revisore | 3 g | come v3 |
| Su richiesta della fase 3 (aggiunta del 17/12, vedi fase 3): regola del giro di N Vcycle nell'ISA; logica della parte 2 nel modello C++ con un'opzione spenta | 2-3 h di lavoro; la logica del modello dentro le 6-10 h della parte 2 | la fase 2 è padrone dell'ISA e del modello (sezione 5) |

**Catena (stima sotto 3×):**
- B: clock extra della shell (375-500 MHz): l'efficienza ammessa sale da 4,81 a 6,20 (STIMATO, piano v3), +1 g, 0 €;
- C: ottimizzare il compilatore, +14 g, 0 €;
- D: copiare un po' di logica nei pezzi per avere un solo scambio piccolo per ciclo (metodo RepCut, 3,81% di logica
  copiata su un SoC grande, RIPORTATO), +14-21 g, 0 € **fatta** (controllo del 18/12: è il compilatore della fase 2, `fase2/FRA-FPGA.md` r. 85);
- E: obiettivo sui SoC medi su 1 FPGA e sulla regressione, +0 g, 0 € (a 3× le regressioni notturne non si vendono, `studi/prezzi/PREZZI.md` r. 60-66: vale come numero tecnico, non come prodotto). Viene dopo B, C e D anche se è la più breve,
  perché cambia l'obiettivo di vendita: è una decisione di Mirco, e prima si provano le strade che tengono l'obiettivo;
- F: ultima voce: si continua con la catena (regola dei 4 mesi).

**Primo passo dopo la fase 2: scambio sovrapposto al calcolo (sì di Mirco, 16/12/2026).** La misura S3 Parte 1
(`docs/rtl-fpga/sovrapposizione/RISULTATO.md`) dice che, nel modello, uno scambio fino a circa 23 µs si nasconde
tutto dietro il calcolo: 4,30× invece di 3,08× con 10 µs (STIMATO, limite alto). Per averlo davvero il compilatore deve
tenere due cicli RTL in volo (schedule modulare) con lo stato in doppia copia, e ogni valore deve partire appena è
pronto invece che in un blocco solo a fine ciclo. Si fa subito dopo la fine della fase 2, non prima, e non tocca i
lavori della fase 2.

**Cambia il contratto ISA (certo, non eventuale).** L'ISA v1 vieta due cicli in volo: "al Vcycle dopo non resta
niente in volo" e l'host consegna gli scambi "fra due Vcycle" (`contratti/ISA.md` r. 65-67 e 153-154, versione 2 del
19/12; le stesse regole erano alle r. 54-56 e 135-136 della versione 1). Serve un'ISA nuova, che nel piano si chiama
**ISA v4** (fino al 19/12 "ISA v2"): il numero 2 l'ha preso il banco dei registri diviso e il 3 la regola degli ingressi
nel giro di N Vcycle (`contratti/ISA.md` §9), con la regola dei contratti della sezione 5: il thread della fase 2 ha finito, quindi il contratto passa a questo
lavoro, che alza la versione e avvisa i thread che lo usano. Il cambio tocca anche il core della fase 3 (costruito
sull'ISA v1) e il runtime host della fase 4 (consegna degli scambi): quei due costi non sono in questa tabella, si
stimano quando l'ISA v4 è scritta.

| Lavoro | Stima | Motivo |
| --- | --- | --- |
| Installazione nel thread nuovo | 0,5 g | come ogni fase (sezione 5) |
| ISA v4: due Vcycle in volo, stato in doppia copia, consegna dell'host valore per valore; gstack e revisore | 2,5 g | come l'ISA v1 in fase 2 (2 g + 0,5 g di revisione) |
| Schedule modulare a due cicli nel generatore di istruzioni | 5 g | algoritmo noto (modulo scheduling iterativo), meno dei 7 g del generatore intero; il limite RecMII di `lab/rtl-fpga/sovrapposizione/ricorrenze.py` fa da controllo |
| Stato in doppia copia (registri che attraversano le FPGA) | 2 g | indirizzi alternati per ciclo pari e dispari |
| Programma degli scambi: un messaggio per valore pronto invece di un blocco a fine ciclo | 4 g | si cambia il momento dell'invio, non il trasporto (il programma degli scambi intero in fase 2: 7 g) |
| Modello C++ con due cicli in volo, confronto con Verilator sui 3 chip | 3 g | riusa modello e confronto della fase 2 |
| Numeri con lo scambio misurato in 3a; gstack e revisore | 3 g | come la stessa riga della fase 2 |
| **Totale** | **20 g, 0 €** | più core (fase 3) e runtime (fase 4) da stimare con l'ISA v4 |

**Chi e dove.** Lo fa un thread nuovo, dopo che il thread della fase 2 ha chiuso. Scrive in
`lab/rtl-fpga/sovrapposizione/` e `docs/rtl-fpga/sovrapposizione/`; il generatore e il modello della fase 2
(`lab/rtl-fpga/fase2/compilatore/`, `lab/rtl-fpga/fase2/modello/`) si cambiano solo con un'opzione nuova, spenta per
difetto, così i numeri della fase 2 restano rifacibili uguali. È un'eccezione dichiarata alla regola "ogni fase
scrive solo nelle sue cartelle" (sezione 5): vale solo perché il thread della fase 2 ha chiuso; la fase 4 (F4.2), che
usa lo stesso compilatore negli stessi giorni, lo usa con l'opzione spenta. Anche la fase 5 (F5.0-F5.1, giorni
44,5-52) cambia l'ISA e il modello software ($display, $finish, memorie da file): nei giorni in cui i due lavori
sono aperti insieme il padrone dell'ISA è questo lavoro, la fase 5 gli chiede i cambi e ciascuno alza la versione
solo con l'altro avvisato (regola dei contratti, sezione 5).

**Calendario (decisione di Mirco alla fine della fase 2).** Il lavoro parte al giorno 33, lo stesso giorno delle 30
sintesi a pagamento della fase 3 (`lab/rtl-fpga/piano-v4/risultato_calendario.txt`: F2.7 finisce al giorno 33, F3.4
va dal 33 al 47), che stanno sul cammino critico. Due strade: (1) aspettare l'ISA v4 (2,5 g) e il cambio del core prima
delle sintesi: la fine si sposta di almeno 3 g (0,5 g di installazione e 2,5 g di ISA v4: pronta al giorno
36) più il cambio del core; (2) sintetizzare il core v1 come da piano e
rifare dopo le sintesi del core v2: niente ritardo ora, ma sintesi in più a pagamento. Thread insieme, contati come la
sezione 4: con la strada (2), fra il giorno 47 e il 49,5 girerebbero 4 thread (F3.5, F4.2, F5.1 e questo), uno più
del massimo di 3; con la strada (1) F3.4, F3.5 e F4.2 si spostano di 3 g più il cambio del core, e i 4 thread ci sono
solo se il cambio del core dura meno di 3 g. Anche questo si decide con Mirco. (Scelto il 23/12, qui sotto.) Il calendario della sezione 4 non è aggiornato.

**Aggiornamento del 23/12/2026: Mirco ha scelto il core v4 (D4, sezione 11), quindi la strada (1): il core si cambia prima
delle 30 sintesi.** Come va avanti è nella fase 3. Dei lavori della tabella qui sopra:
- il contratto ISA v4 è scritto (`isa-v4/ISA-v4.md`, versione 4.2), con le risposte ai punti che il piano gli lasciava (§11 di quel
  file) e i costi di core e runtime (oggi in `core-v4/CONFRONTO-D4.md` §4). Diventa il contratto del motore se la sintesi di prova va
  bene; fino ad allora è una proposta, e il padrone è il thread del core v4 (deciso da Claude, da rivedere);
- il core v4 costruito fa **un ciclo del chip alla volta**, e manda e riceve mentre calcola. Nella catena qui sotto è la voce B, che
  non è la "strada B" della fase 3;
- i due cicli in volo (schedule modulare, doppia copia) non si fanno adesso: lr10 arriva all'obiettivo senza (STIMATO). Restano
  come passo dopo, se serve: 14 g in più, core e runtime compresi (STIMATO, `core-v4/CONFRONTO-D4-stime.md` §4).

**Catena (se lo schedule a due cicli non arriva vicino al limite):**
- B: niente due cicli in volo, solo l'invio valore per valore dentro lo stesso ciclo: nasconde una parte dello scambio;
  +0 g, perché usa l'ISA v4 e il programma degli scambi già fatti sopra;
- C: doppia copia solo per i registri dei cicli che decidono (le ricorrenze più lunghe), +2 g;
- D: rimettere i registri dei cicli che decidono sulla stessa FPGA (ripartizione guidata dalle ricorrenze), +3 g;
- E: si continua con la catena della fase 2 (regola dei 4 mesi).

### Fase 3a. Misura dello scambio tra le 8 FPGA (8 giorni di lavoro, primo passo a pagamento)

**Alla fine esiste:** il tempo misurato di uno scambio FPGA → memoria host → FPGA fra tutte e 8, anche tra i due
socket, con un piccolo circuito nostro.

| Lavoro | Stima | Motivo |
| --- | --- | --- |
| Installazione dal nostro script | 0,5 g | macchina nuova |
| Circuito di misura provato in Verilator e protezioni di spesa (spegnimento automatico, allarme, script del tetto, budget) | 2 g | come v3; parte gratis |
| Simulazione con il kit AWS (5 h), 2 sintesi brevi da 1,5 h e immagine AFI su m7i.4xlarge | 1,5 g | **corretto:** la prima versione di questo piano diceva "in simulazione 0 €", ma Vivado gratuito non ha la VU47P (sotto); serve la quota Standard |
| Misura sulla f2.48xlarge (4 h) | 2 g | serve la quota F a 192 vCPU |
| gstack e revisore | 2 g | come v3 |

**Perché non gratis:** serve una f2.48xlarge vera; nessuna offerta gratuita di 8 FPGA attaccate a un host è stata
trovata (fase 0: AMD non dà FPGA, EPCC non ha F2). La simulazione con il modello della shell AWS richiede Vivado con
la VU47P: il livello gratuito di Vivado (BASIC) non ha nessuna Virtex UltraScale+ con HBM (RIPORTATO, [AMD UG973](https://docs.amd.com/r/en-US/ug973-vivado-release-notes-install-license/Device-Availability-by-Subscription-Tier)),
la licenza completa per la XCVU47P c'è solo nell'immagine AWS (RIPORTATO, team F2 su re:Post). Il nostro circuito
da solo si prova gratis in Verilator. **Costo:** 78,46 € stimato, tetto 129,46 € (`costi_v4.py`).

**Catena (scambio troppo lento):** come v3. B: regressione con 8 test in parallelo, uno per FPGA, senza scambi, +0 g,
0 € (a 3× le regressioni notturne non si vendono, `studi/prezzi/PREZZI.md` r. 60-66: vale come numero tecnico, non come prodotto); C: solo le 4 FPGA dello stesso socket, misurate nella stessa sessione, +2 g, 0 € in più; D: scambiare solo i
segnali che cambiano, compressi, un solo DMA per FPGA per ciclo, +14 g, 0 €; E: Open Cloud Testbed, 0 € se l'accesso
viene concesso (contatto esterno: sì di Mirco), +21-28 g; F: f2.12xlarge 4 h, 17,80 € nella riserva, +7 g; G:
ultima voce: si continua (regola dei 4 mesi).

### Fase 3. Core in RTL su 1 FPGA (38,5 giorni)

**Alla fine esiste:** il core del motore in RTL per la VU47P; PicoRV32 e Rocket piccolo sulla FPGA con lo stesso
risultato di Verilator; numero di core e frequenza dentro il traguardo di `soglia_fase3.py` con efficienza e scambio
misurati.

| Lavoro | Stima | Motivo |
| --- | --- | --- |
| Installazione nel thread nuovo | 0,5 g | macchina nuova |
| Core in RTL provato con Verilator | 10,5 g | come v3 (1,5 settimane), 0 € |
| Integrazione con la shell F2: CL, DMA, caricamento delle istruzioni | 3 g | **mancava nel v3:** il core da solo non parla con l'host; si riprende il codice DMA della 3a |
| Simulazione della CL con il kit AWS su m7i.4xlarge (10 h) | 1 g | **mancava nel v3:** prima di pagare 30 sintesi si prova la CL con il modello della shell; non si può fare gratis (vedi 3a) |
| 30 sintesi in 3 macchine parallele, AFI comprese | 14 g | 30 × 11 h / 3 macchine = 110 h di macchina (4,6 giorni); il resto è correggere tra un giro e l'altro |
| Prove su 1 FPGA (60 h di f2.6xlarge) | 7 g | come v3 |
| gstack e revisore | 2,5 g | come v3 |

**Perché non gratis:** sintesi e simulazione per la VU47P e FPGA vera. **Costo:** 441,67 € stimato, tetto 713,80 €
(senza la 3a, `costi_v4.py`; sintesi a 11 h, tetto a 16 h).

**Catena:** come v3, con le sintesi contate a 16 h come il tetto. B: meno core e SoC medi su 1 FPGA, +7 g, 0 € in più;
C: clock extra fino a 450-500 MHz, 5 sintesi, 72,51 €, +7 g; D: istruzioni in parte nella HBM, 5 sintesi, 72,51 €,
+14 g; E: core con registri in LUT, 10 sintesi, 145,01 €, +7-14 g; F: ultima voce: dopo 4 mesi bloccati qui, decide
Mirco.

**Aggiunta (scelta di Mirco, 23/12/2026): si passa al core v4, con una sintesi di prova (D4).** Base:
`core-v4/CONFRONTO-D4.md` (29 giri di revisione, ultimo PULITO). Le strade erano tre: **A**, il core di oggi che prima calcola
e poi scambia; **B**, il core di oggi che manda i valori mentre calcola; **v4**, che manda e riceve mentre calcola. A 3 volte
Verilator arrivano tutte e tre (STIMATO): la v4 serve per andare più veloce. Sul Rocket a 64 core, a pari clock, va 1,33-1,57
volte la A e 1,06-1,09 volte la B (calendari della v4 MISURATI; trasporto, A e B STIMATI). Il core v4 è scritto e provato in
Verilator (2.009 casi, 0 errori, MISURATO, `core-v4/RISULTATI-core-v4.md`); clock e spazio veri non si sanno.

| Passo | Stima e costo | Regola |
| --- | --- | --- |
| 1. Attacco della v4 alla shell, comandi AWS, spazio con Yosys | 3 g, 0 € | i rapporti danno il percorso peggiore pezzo per pezzo; raccolta e consegna collegate fra loro, se no il clock esce troppo bello. **Se nella sintesi in corso (core di oggi) il percorso peggiore è nella parte che emette le istruzioni, si corregge prima di lanciare la v4,** che lì aggiunge logica. Se quella sintesi non dà un clock, per la B si usano solo i pezzi della v4 |
| 2. Sintesi di prova della v4, 64 core | 9-20 €, dentro le 5 già approvate; la lancia Mirco | **se il clock della v4 è sotto il 95 % di quello della strada B si fa la B.** Un clock sopra 250 MHz conta 250. Il clock della B è STIMATO: quello dei pezzi della v4 che la B avrebbe uguali. La sintesi del core di oggi ha dato 112,9 MHz (MISURATO, RIPORTATO dal coordinatore il 23/12), ma il suo percorso peggiore è il filo fra il ponte dell'host e i core, che si corregge con un registro in tutte le strade: non conta, come il buffer degli `XSEND`. Il percorso dopo quello non si conosce (i rapporti ne danno uno solo), quindi quel numero non entra nel conto. Se la v4 passa ma il conto è dubbio (raccolta o consegna lente, o pezzi di oggi più lenti dentro la v4), decide Claude con gstack (`core-v4/PIANO-sintesi-v4.md` §4). Sotto 140 MHz (passo 5) non si cambia strada: si corregge prima il punto lento. Prima di passare alla B, se la v4 è sotto il 95 %, non sta nella FPGA o supera le 16 ore, si prova una correzione sola: 1-2 g e un'altra delle 5 sintesi, sempre lanciata da Mirco (viene da `CONFRONTO-D4.md` §5; sulla scheda non c'era). Una sola eccezione: se dopo la correzione la v4 è ancora sotto, ma il pezzo più lento di tutti è la porta dell'host, si corregge lei e si chiede a Mirco un'altra sintesi, dentro le 5; se è sotto anche lì, B. Il tentativo si conta dalla prima sintesi andata male, cioè sotto il 95 % o non riuscita (tabella in `PIANO-sintesi-v4.md` §4). |
| 3. Scambio avviato dalle FPGA nella CL (PCIM) 5 g, solo il modulo, fatto il 23/12 (l'innesto è di altri 2 g: nota sotto la tabella); programma e memoria nelle URAM 1 g; O8 2,5-3 g; compilatore per 8 FPGA 10 g (B: 6); **togliere lo stato morto** e le parole che nessuno legge, divisione in due passi, 2 g | 0 € | servono a tutte le strade. La prima parte del compilatore v4 è già in lavoro in un suo thread: registri in due parti con più FPGA, divisione in due passi, stato morto e parole non lette, memorie in 1 core su 4. È sul ramo dal 23/12, con la revisione ancora aperta (`compilatore-v4/RISULTATI-compilatore-v4.md`). Con la B si aggiungono 5 g per lo scambio veloce dentro il core. lr10 si converte con la versione fissata del convertitore (commit 8581e1fc): quella di oggi lo rifiuta (`lr10-fnxir/RISULTATI-LR10.md` §6) |
| 4. **Prima si compila lr10** per la strada scelta (0 €, questa macchina) e si controlla che stia in tutti i limiti del core, anche nei 256 registri della rete. Poi la sintesi alla sua taglia, con la CL completa | 9-20 €, dentro le 5; **se contiene la corsia chiede un altro sì** | 331 core per FPGA con O8; con la corsia circa 309-314 (vedi sotto); se non ci stanno, 266. A 331 core la v4 vuole 1.743 BRAM su 1.680: prima si sposta la coda degli `XSEND` nelle LUT. Se i registri della rete non bastano si provano altri semi, poi il banco da 512: +1 g e 266 core. Su lr10 il massimo visto è 253 su 256 (con la corsia, programmi dell'ISA v1); sul Rocket a 64 core un seme ne ha voluti 331 (MISURATO, `divisione-urgenti/RISULTATI.md`) |
| 5. Le 30 sintesi della tabella qui sopra | già nel costo della fase | partono solo se lr10 ci sta e il clock del passo 4 basta: **140 MHz** con i numeri di prima. **Dal 25/12 questa soglia non vale più** (usava i 9,27 kHz): si rifà con la strada nuova, e fino ad allora le 30 sintesi non partono. Con il compilatore finito la soglia si rifà: (VCPL + 707) / 29,6 MHz (10,3 al posto di 29,6 con i 19,96 kHz). Se manca una delle due cose, decide Mirco. Sotto 250 MHz servono altri 3 g per un clock più lento nella CL |

Lavoro che manca con la v4: 35,5 g, contro 31 della B e 28 della A (STIMATI, compilatore e runtime compresi, O8 escluso). Contro
la B la fine si sposta di circa 4,5 g, che comprendono i 3 g in più del runtime host; contro il calendario della sezione 4 non è
calcolato. **Nota sullo scambio (23/12):** questi totali sono la stima del giorno del confronto e non si toccano. Contano 5 g per lo
scambio, che sono il solo modulo, già fatto (`scambio-pcim/RISULTATI-scambio.md` §5). Manca l'innesto nella CL, altri 2 g (STIMATO,
`scambio-pcim/PROGETTO-scambio.md` §6): 1 g è la parte che non dipende dalla sintesi, già scritta in `exchange-shell/` (a che punto è: il suo
`RISULTATI.md`), 1 g si fa dopo la sintesi di prova. I 2 g sono uguali nelle tre strade, quindi il confronto non cambia.
**Soldi:** il sì di Mirco copre 5 sintesi e circa 75 € in tutto (`fase3/P10-kit-sintesi-piano.md`); se finiscono le 5 o i 75 €, serve
un altro sì. Le 30 sul core di oggi così com'è non si fanno: andrebbero rifatte (299 € e 14 g).
**Piano B:** la strada B, che arriva all'obiettivo lo stesso; tornarci dopo la sintesi di prova costa 3 g e 9-20 €, il doppio degli euro e 1-2 g in più se si è fatta anche la correzione, il triplo degli euro
se si è usata anche l'eccezione della porta dell'host (passo 2). In quel caso, con la sintesi del core di oggi, già fatta, e quella alla
taglia di lr10, le 5 sono finite. I 75 € bastano ai costi attesi, circa 45 €, ma non se tutte arrivano al massimo: 19,90 + 3 × 17,40 + 20 =
circa 92 € (STIMATI, `costo.py` di `lab/rtl-fpga/fase3/aws` e di `lab/rtl-fpga/core-v4-shell/aws`; per lr10 9,97 € e 20 €).

**Aggiunta (sì di Mirco, 23/12/2026): la corsia nel piano del motore.** Base: `corsia-lr10/RISULTATI.md`. La corsia è un core
speciale, uno per FPGA, per le istruzioni che si aspettano una con l'altra. **Forma:** un gruppo solo da 8 posti (8 istruzioni per
ciclo), risultato pronto dopo 4 cicli invece di 14 (Lf 4). **Quanto vale:** su lr10 il VCPL scende da 2.570 (331 core senza
corsia) a 2.200 (315 core con la corsia; MISURATO sul calendario, mediana di 3 semi), cioè 1,10-1,13 volte più veloce (STIMATO); circa 1,08-1,10 contando anche lo scambio dentro la macchina
(STIMATO: (2.570 + 707 + t) / (2.200 + 707 + t), con t 685 o 1.595 cicli di trasporto).
Da sola regge 250 MHz (MISURATO, Vivado); insieme ai core normali non è provato. **Non misurato:** il guadagno con la v4. Questi
numeri vengono dal compilatore dell'ISA v1, con lo scambio in coda al calcolo.

*Prima la prova gratis: il programma vero con la corsia, non solo il calendario.*

| Lavoro | Stima | Motivo |
| --- | --- | --- |
| C1. La corsia nel contratto ISA v4, con versione nuova: posti, ritardi, banchi dei registri, codifica, passaggio dei valori fra corsia e core normali, regola dei riporti. **Fatto il 23/12** (`corsia-v4/CORSIA-v4.md`) | 2 g | come l'ISA v1 in fase 2 |
| C2. La corsia nel compilatore, in file separati che lo usano da fuori (diventa un'opzione del compilatore, spenta per difetto, solo dopo il sì di Mirco); **le catene di riporto entrano intere** (`con_catene`, `lab/rtl-fpga/corsia-lr10/corsia_lr10.py`). **Fatto il 24/12, per una FPGA** (`lane-compiler/RISULTATI.md`) | 5 g | il calendario c'era già, da fuori, in due programmi uguali (Python e C++); mancavano le istruzioni codificate e il collegamento con il compilatore v4 |
| C3. La corsia nell'interprete del motore. **Fatto il 23/12** (`corsia-v4/interprete/RISULTATI.md`) | 2 g | le regole sono già scritte per la prova del Verilog (`corsia-calendario/registri/prova_corsia.py`) |
| C4. **Controllo dei riporti spezzati**, su ogni calendario e sul programma finito (sotto). **Fatto il 24/12:** 0 spezzati (MISURATO, `lane-compiler/RISULTATI.md` §2) | 0,5 g | per lr10 c'è già |
| C5a. PicoRV32 e Rocket piccolo eseguiti e confrontati con Verilator; VCPL della forma scelta (un gruppo, Lf 4) rimisurato con le catene intere su Rocket piccolo, Rocket grande e Rocket a 6 core. **Fatto:** i due chip il 24/12, 0 differenze (MISURATO, `lane-compiler/RISULTATI.md` §1); la rimisura il 23/12 (`riporti-corsia/RIMISURA.md`), non si rifà | 1 g | corse già automatiche; la rimisura si è fatta prima, da fuori |
| C5b. Il calendario di lr10 con il compilatore della strada scelta, 3 semi: con la corsia, e senza a 331 core con la stessa priorità corretta | 0,5 g | senza quel confronto si darebbe alla corsia un merito del calendario. La ricerca c'è già (la volta scorsa meno di 5 ore in tutto, revisioni comprese); con la v4 non è mai stata fatta. **Nota del 24/12:** prima serve la corsia con più FPGA in `lane-compiler`, che oggi si ferma con più di una. I 13 g qui sotto non la contano: i giorni li stima chi scrive il suo piano |
| C6. gstack e revisore | 2 g | come le altre fasi |
| **Totale della prova gratis** | **13 g, 0 €** | STIMATO, deciso da Claude, da rivedere: chi prende il lavoro rifà la stima nel suo piano. **Non comprende il circuito (C7)** |
| C7. Il circuito, solo dopo il sì di Mirco: memorie di programma della corsia, incroci con i core normali, caricamento, pausa della v4 (4 g); prove in Verilator contro l'interprete e guasti (3 g); gstack e revisore (1 g) | 8 g, 0 € | STIMATO, da rifare come sopra. Oggi `corsia.v` è solo la corsia da sola: gli incroci non sono nel Verilog (`corsia-calendario/registri/RISULTATI.md`). La codifica è scritta (`corsia-v4/corsia-v4.csv`). Base: la raccolta e la consegna della v4 erano stimate 3 g, le prove di tutto il core v4 altri 3 (`isa-v4/ISA-v4.md` §10) |

**Il controllo dei riporti (C4).** Un `SEND` azzera il riporto (ISA §4): se una somma con riporto sta nella corsia e quella che le
dà il riporto sta in un core normale, il programma sbaglia i conti. `divisione_con_corsia` può farlo, e le verifiche di
`corsia-calendario` (`verifica`, `verifica_banchi`) non guardano dove nasce il riporto. Quindi:
- ogni `ADDC`, `SUBB` e `GETC` deve stare nello stesso core, o nella stessa corsia, dell'istruzione che gli dà il riporto. Un solo
  caso fuori posto ferma la compilazione. La regola è già in `lab/rtl-fpga/corsia-lr10/ricontrolla.py`, voce `riporto`;
- il controllo si prova con guasti messi apposta, e nelle corse contro Verilator si usano anche valori che fanno nascere il
  riporto: se il riporto vale 0, l'errore non si vede;
- i numeri di lr10 sono a posto: 0 errori al ricontrollo (MISURATO, `corsia-lr10/RISULTATI.md` §5). **I calendari già pubblicati con la
  corsia no, per una parte dei chip** (MISURATO, `riporti-corsia/RISULTATI.md` §1 e §2): il Rocket piccolo ha 6 legami spezzati su 108
  con 8 posti, e sbaglia 26 cicli su 200 con stati a caso; sono colpiti anche il Rocket grande, il Rocket a 6 core con Lf 2 e PicoRV32 k 4
  (1 legame su 16). PicoRV32 k 16 ne ha 0; il Rocket a 64 core non è contato. Quei VCPL non si usano per decidere: è stata rifatta solo la forma
  scelta (Lf 4) sui tre Rocket (`riporti-corsia/RIMISURA.md`, 23/12), gli altri restano segnati come colpiti. La scelta della corsia non cambia: viene da lr10.

**Poi, con un altro sì di Mirco:** il circuito (C7, 8 g, 0 €) e la sintesi con la corsia, gli incroci e i core normali insieme
(9-20 €). È la sintesi alla taglia di lr10 (passo 4 qui sopra) con la corsia dentro, non una in più. La domanda va a Mirco, con giorni e euro, se la
prova gratis è uguale a Verilator, ha 0 riporti spezzati e su lr10, con la strada scelta, il guadagno di velocità è almeno del 5 % come
mediana e la corsia è più veloce in tutti e tre i semi. È la regola della misura (`corsia-lr10/PIANO.md`), con il trasporto leggero (2,74 µs) e in
più lo scambio dentro la macchina; il numero con quello pesante si scrive accanto (deciso da Claude, da rivedere). Se i tre semi non bastano a decidere se ne
provano altri tre, come al punto 3 di quella regola. Accanto alla corsia restano 314 core per FPGA con gli incroci su
misura, 309 con un circuito solo (STIMATO); la misura è a 315. Se il passo 4 è pronto e la corsia no, si chiede a Mirco: aspettare, o
fare la sintesi senza corsia e forse rifarla (9-20 €).

**Se la sintesi di prova dice strada B:** la corsia resta valida, ma C1, C2 e C3 si portano sull'ISA v2, quella del core di oggi,
C5a si rifà e C7 si ristima. Le parole delle istruzioni sono le stesse, i file dei programmi no (`isa-v4/ISA-v4.md` §8); quanto costa si stima lì.

**Piano B della corsia:** se non regge i 250 MHz con i core accanto, un registro in più sugli incroci, provato prima nel calendario;
poi due gruppi da 4 posti. Ma con due gruppi `con_catene` non basta: `assegna_separati` divide le istruzioni fra i gruppi una a
una e spezza di nuovo la catena (1 legame sul Rocket piccolo, MISURATO, `riporti-corsia/RISULTATI.md`), quindi va corretta prima. Se la corsia non conviene, il motore resta a 331 core senza: l'obiettivo si raggiunge lo stesso (STIMATO).

**Aggiunta (sì di Mirco, 17/12/2026): "corri da solo per N cicli o finché un segnale cambia".** Base:
`docs/rtl-fpga/testbench-clienti/STIMA.md` §2 (7 giri di revisione, ultimo PULITO). Quando il banco di prova del
cliente (cocotb o UVM) gira sulla CPU, ogni suo intervento costa un viaggio host-FPGA e il tempo del banco. Se il banco
interviene ogni 100 cicli o più, il 3× su lr10 resta 2,9-3,0×, ma solo se fra due interventi il motore va avanti
senza Python e senza fermarsi (STIMATO, `velocita.py`); con il banco a ogni ciclo si scende a 1,25-2,3× (cocotb, senza il banco che dà solo
il clock, che resta a 2,2-2,8×) e 1,4-2,1× (UVM), e questo il comando non lo cambia. Il calendario della sezione 4 non è stato ricalcolato: Mirco ha
detto nel progetto (17/12/2026) che conta l'ordine dei passi, non la data.

**Su 8 FPGA il comando sta nel runtime host, non solo nel core** (revisione gstack, `testbench-clienti/gstack/08-...`):
con l'ISA v1 l'host consegna gli `XSEND` e scrive gli ingressi fra ogni Vcycle (`contratti/ISA.md` §2 punto 4, §5,
§6). Quindi:
- **parte 1, runtime host in C (fase 4, insieme al runtime):** un giro di N Vcycle con gli scambi consegnati a ogni
  Vcycle come oggi e gli ingressi tenuti fermi, che si ferma prima se un segnale scelto cambia; nessun Python nel giro.
  Su lr10 tiene il 2,9-3,0× se il controllo del segnale viaggia con lo scambio che c'è già a ogni Vcycle (NON
  VERIFICATO, dipende dalla CL); se costa un viaggio in più per ciclo, 2,35-2,84× (STIMATO, `velocita.py`);
- **parte 2, core (solo per 1 FPGA, ottimizzazione):** contatore di cicli e confronto su un segnale nel core, così su
  1 FPGA il giro non passa dall'host.

| Lavoro | Stima | Motivo |
| --- | --- | --- |
| Regola nell'ISA: con il giro di N Vcycle gli ingressi restano quelli dell'ultimo ciclo scritto (oggi "un ingresso non scritto per un ciclo è un errore", ISA §6); la fermata su un segnale | 2-3 h di lavoro | il cambio lo fa il padrone dell'ISA (la fase 2 finché è aperta, regola dei contratti della sezione 5), su richiesta: chi fa la fase 3 non tocca l'ISA né il modello della fase 2. Il cambio alza la versione (campo `isa` = 3: ISA.md r. 7 e r. 194, e `lab/rtl-fpga/fase2/motore/modello_rif.py` r. 59 accetta solo interi; `isa` = 2 dal 19/12 è il banco dei registri diviso, ISA.md §9); lo scambio sovrapposto prende il numero dopo, "ISA v4" nel piano |
| Parte 1: giro nel runtime host in C, con prove (N cicli uguali a N Vcycle chiamati uno alla volta; fermata al ciclo giusto; segnale che non cambia mai; N = 0 e N = 1; segnale che cambia al primo ciclo; segnale letto dal padrone e non da una copia; segnale di più parole; fuori dal giro un ingresso non scritto resta un errore; non regressione: stessi hash dei 3 chip con il giro spento) | 6-10 h di lavoro, il resto da stimare con la CL | dentro il runtime host della fase 4; quanto costa la parte che parla con la CL si sa quando la CL è fissata |
| Parte 2: contatore e confronto nel core RTL, stesse prove su 1 FPGA; la stessa logica nel modello C++ la scrive il padrone del modello su richiesta, con un'opzione spenta per difetto: la fase 2 finché è aperta; se la parte 2 arriva dopo (piano B qui sotto), il lavoro dello scambio sovrapposto, che dopo la fase 2 cambia il modello con la stessa regola; se anche quel lavoro ha chiuso (giorno 53), la fase 3 stessa, con la stessa opzione spenta e avvisando i thread aperti, come eccezione dichiarata alla regola delle cartelle | 6-10 h di lavoro | logica piccola, dentro il "Core in RTL provato con Verilator", 0 €; passa nelle 30 sintesi già in piano |
| Con lo scambio sovrapposto (ISA v4, due cicli in volo): la fermata arriva al ciclo k+1; il runtime deve tornare al ciclo k (o dirlo al banco) | da stimare con l'ISA v4 | senza questa regola il banco vedrebbe un ciclo in più senza errore |

**Con il core v4 (23/12)** la corsa di N cicli con la fermata è già nel core (`isa-v4/ISA-v4.md` §10). La regola nell'ISA (`isa` = 3), la parte 2
e il piano B qui sotto servono solo se si fa la strada B: per la v4 la regola è in `isa-v4/ISA-v4.md` §5.5. La riga sulla fermata non serve più in
nessuna strada: la B non ha due cicli in volo, e per la v4 non c'è da tornare indietro (`isa-v4/ISA-v4.md` §11).

**Piano B:** se la parte 2 non entra nel core (tempi della sintesi o spazio), su 8 FPGA non cambia niente (il giro è
già nella parte 1); su 1 FPGA il giro passa dall'host a ogni ciclo, senza Python (velocità per 1 FPGA non stimata).
Se la parte 2 va aggiunta dopo le sintesi della fase 3: 1-2 sintesi sue, 14,50-29 € (72,51 € per 5 sintesi, come
sopra), da chiedere a Mirco. Con la stima (441,67 € contro 713,80 € di tetto) sta nel tetto della fase 3; nel caso peggiore su cui è fatto il tetto no: allora è una voce della riserva con il suo sì (sezione 9, voce 7), contata come le altre voci della riserva (16 h a sintesi, senza il +10%). Non è ancora sommata nella tabella della sezione 7: con questa voce il tetto bloccato sale da 3.818,16 € a 3.847,16 € (STIMATO, `lab/rtl-fpga/testbench-clienti/costo_parte2.py`, rifatto in awk). Restano fuori dal tetto, e si chiedono a parte, anche le prove su FPGA della fase 5b e le ore in più di C6.

### Fase 4. 8 FPGA e SoC grande: il numero vero (29,5 giorni)

| Lavoro | Stima | Motivo |
| --- | --- | --- |
| Installazione nel thread nuovo | 0,5 g | macchina nuova |
| Runtime host per 8 FPGA, provato sul modello software | 10,5 g; con la v4 14,5 g, compreso 1 g di "corri da solo" (fase 3, D4) | come v3; parte gratis, mentre la fase 3 sintetizza |
| SoC grande compilato su r7i.8xlarge (60 h) | 2,5 g | questa macchina ha 15 GB, ne servono 256; 60 h di macchina sono 2,5 giorni. **Superato per lr10 (23/12):** diviso e compilato qui, una FPGA alla volta, sotto 10,7 GB e a 0 € (MISURATO, `lr10-fnxir/RISULTATI-LR10.md` §5). La spesa resta nel tetto della sezione 7 e si chiede solo se il compilatore nuovo supera la memoria di questa macchina |
| 20 sintesi in 4 macchine parallele | 7 g | 20 × 11 h / 4 macchine = 55 h di macchina (2,3 giorni); il resto è correggere |
| Misura e confronto con Verilator, GEM e Parendi (30 h di f2.48xlarge); Lotus e FireAxe con i numeri pubblicati | 7 g | come v3; Lotus aggiunto il 16/12 (`CONCORRENTI-16-12.md`), nessuna ora in più per i numeri pubblicati; il confronto sullo stesso design è da stimare |
| gstack e revisore | 2 g | **mancava nel v3** come riga a sé |
| Giro "corri da solo" nel runtime host (parte 1, vedi fase 3) | 6-10 h di lavoro, il resto con la CL | aggiunta del 17/12 (sì di Mirco), dentro il runtime host |

**Costo:** 876,22 € stimato, tetto 1.435,79 € (`costi_v4.py`). **Catena (dal v3, con costo e tempo):**
- B: regressione con 8 test in parallelo, uno per FPGA, senza scambi: si misura con le ore già previste, 0 € in più,
  +0 g (a 3× le regressioni notturne non si vendono, `studi/prezzi/PREZZI.md` r. 60-66: vale come numero tecnico, non come prodotto);
- C: SoC medi su 1 FPGA, 0 € in più, +0 g;
- D: solo le 4 FPGA dello stesso socket per il SoC grande, dentro le ore della fase, +7 g;
- E: un risultato vicino (2-3×) è già buono: si mostra così e si lavora sul compilatore per arrivare a 3×, 15 h di
  f2.48xlarge 267,04 € nella riserva, +14-21 g;
- F: ultima voce: dopo 4 mesi bloccati qui, decide Mirco.

### Fase 5. Testbench veri (21,5 giorni)

| Lavoro | Stima | Motivo |
| --- | --- | --- |
| Installazione nel thread nuovo | 0,5 g | macchina nuova |
| Primitive ($display, $finish, memorie da file) nel modello software | 7 g | 0 € |
| riscv-tests e benchmark sul modello | 7 g | 0 € |
| DPI, prova finale sul SoC grande in FPGA (40 h di f2.6xlarge e 5 h di f2.48xlarge), revisione | 7 g | aspetta la fine della fase 4 |

**Costo:** 178,03 € stimato, tetto 293,74 € (`costi_v4.py`). **Catena (dal v3, con costo e tempo):**
- B: prima versione solo per test sintetizzabili, come Parendi, 0 €, +0 g;
- C: nostro traduttore delle chiamate DPI semplici in Verilog sintetizzabile, 0 €, +14 g;
- D: la parte C++/DPI gira sulla CPU e parla con le FPGA come i "bridge" di FireSim, 45 h di f2.6xlarge 100,14 € nella
  riserva, +21 g;
- E: ultima voce: il prodotto non si ferma per i testbench; si spedisce con B e si continua.

**Aggiunta (sì di Mirco, 17/12/2026): il banco del cliente con il "guscio", prima UVM e poi cocotb.** Base:
`docs/rtl-fpga/testbench-clienti/STIMA.md` §3 e §4. Il guscio è un modulo SystemVerilog generato da noi con le stesse
porte del chip: a ogni fronte di clock passa gli ingressi al motore e prende le uscite via DPI-C. Si compila con
Verilator così com'è, e il banco UVM o cocotb del cliente gira con Verilator così com'è (nessuno strumento esterno
modificato). È lo stesso meccanismo della voce D qui sopra: se si attiva D, il guscio è in buona parte dentro D e non
si conta due volte. Vale solo per chip con un clock, come tutto il motore oggi (per i chip con più clock: U6 qui
sotto).

**Ordine (deciso da Mirco il 17/12/2026): prima UVM, in questa fase; poi cocotb, nella fase 5b.** Motivo: UVM è lo
strumento chiesto da 10 delle 14 aziende di chip IA che negli annunci letti non nominano un emulatore (il gruppo
vicino al cliente della sezione 2, non uguale: di queste solo Fractile nomina Verilator; MISURATO negli annunci, `docs/rtl-fpga/aziende-ai-revisione/REVISIONE.md` §3.3, conteggio di
`calcoli/conta_emu.py`, proposta S2 dello stesso file), e il metodo principale in 15 aziende su 19 del primo campione
(MISURATO, `STIMA.md` §1); cocotb lo usano 2 su 19 (`STIMA.md` §1) e 3 su 92 nel campione largo (`REVISIONE.md` §3.2).
Così il primo prodotto va bene per la maggior parte dei clienti, e la velocità con un banco UVM, che scende a 1,4-2,1×
su lr10 quando il banco tocca il chip a ogni ciclo (STIMATO, `lab/rtl-fpga/testbench-clienti/velocita.py`, rifatto in
`velocita.awk`), si misura in questa fase e non in una fase 5b facoltativa dopo i numeri della fase 4.

| Lavoro | Stima | Motivo |
| --- | --- | --- |
| G0: prova di fattibilità (Verilator da sorgente, guscio a mano su PicoRV32, misura del costo del banco per ciclo) | 6-10 h | toglie il rischio più grande prima di scrivere codice; il banco della prova è quello di U0 (UVM), non più cocotb |
| U0: prova con Verilator 5 e UVM 2017 (gratis), esempio Antmicro, prima tutto in Verilator poi con il guscio | 6-10 h | Antmicro dichiara che UVM 2017 si elabora, non che ogni banco funziona; ore tenute intere anche se in parte si sovrappone a G0 (prudente) |
| G1-G2: generatore del guscio dal FNX-IR, DPI-C sopra `libmotore.so`, ricerca dei nomi in C++ | 11-17 h | le porte sono già nel FNX-IR; oggi i nomi si risolvono solo in Python |
| G3: tempi intorno al fronte e uscite che dipendono da ingressi dello stesso ciclo (fotografia, `vcycle`, ripristino) | 10-15 h | la parte dove si sbaglia in silenzio |
| G4: prove del guscio contro Verilator sui 3 chip della fase 1 | 6-10 h | hash per ciclo uguale |
| U3: accesso "da dietro" ai registri (`uvm_hdl_*`): UVM compilato senza `UVM_NO_DPI`, con le funzioni C `uvm_hdl_*` scritte da noi sopra la ricerca dei nomi; `force` e `release` fermati con un messaggio | 5-8 h | i banchi UVM usano spesso il backdoor; NON VERIFICATO che Verilator accetti questa variante; vale sul modello C++: su FPGA l'host scrive solo ingressi e scambi (ISA §2 punto 4 e §6, "Posti dell'host"), quindi lì il deposito si ferma con un messaggio finché l'ISA non lo permette (stimato nel frattempo da N1, sezione 11: scrittura dello stato 0-0,5 g più la regola nell'ISA, `controllo-piano/CONTROLLO.md` §N1) |
| U4: asserzioni legate al chip con `bind`: restano solo quelle sulle porte, le altre si elencano | 3-5 h | metterle nel motore è un lavoro grande (40-80 h), dopo |
| U5: prove su 2-3 banchi UVM pubblici che girano in Verilator, su chip con un clock | 12-20 h | stesso esito e stessa copertura con e senza guscio |
| U5c, parte 1 (Piano B anticipato, 19/12): collaudo sul banco UVM della UART di OpenTitan con l'ultimo rilascio di Verilator, all'inizio accanto a U0: `lab/rtl-fpga/mercato/uvm/prepara.sh` ed `esegui.sh`, con un Verilator compilato a parte all'ultimo tag (`git ls-remote`) e passato con `LOG=<cartella nuova> FNX_VERILATOR_DIR=<cartella>/bin` (opzione aggiunta il 19/12: la cartella va davanti nel PATH dopo `ambiente.sh`; se la cartella non c'è o non contiene `verilator`, o se la cartella di lavoro non c'è, lo script esce con 2 prima di compilare; le cartelle possono essere relative e la versione usata finisce in `versione.txt` dentro `LOG`; il nome non è `VERILATOR_BIN`, che Verilator legge già come nome del suo programma; provato il 19/12 con un `verilator` finto, che viene usato da tutte e 5 le compilazioni, e con il Verilator vero passato per una cartella relativa: stessi esiti 29/26/3 e `UVM_ERROR 0`, MISURATO; dal 19/12 lo script mette z3 nel PATH per l'esempio di Antmicro, che senza z3 non confrontava nulla, ed esce con 2 anche se z3 manca: 10 confronti uguali, MISURATO), senza cambiare `installa.sh`; se l'ultimo tag è ancora 5.054 (oggi sì) non si rifà, il risultato c'è già | 1-2 h | è un banco scritto per VCS che il 18/12 non compila con Verilator 5.054 (29 errori con UVM 2020.3.1, 26 con UVM 1.2, 3 senza la definizione `VERILATOR`; MISURATO, `mercato/uvm/RISULTATI-UVM.md`); `installa.sh` fissa la 5.054 con il suo hash, quindi solo una versione più nuova può dare un dato nuovo. Se compila e gira, il banco entra fra quelli di U5 (dopo N5, vedi parte 2); se no, si scrive dove si ferma. La parte 2 (guscio della UART per P2 e P3) è nella 5b |
| P0 (Piano B anticipato): controllo slang sul guscio a mano di G0 e su ogni guscio generato in G4 | 1-2 h | il Piano B compila il guscio nel simulatore del cliente, e Verilator accetta anche costrutti suoi (`$c` compila con uscita 0); slang (`pyslang==9.1.0`, `--only-binary :all:`, cartella isolata) segnala le funzioni di sistema proprie di Verilator con l'avviso `unknown-sys-name`, che `lab/rtl-fpga/mercato/guscio-slang/prova.py` conta ed esce con 1 (MISURATO su 3 esempi, `guscio-slang/LEGGIMI.md`). Il guscio passa G4 solo con 0 errori e 0 funzioni sconosciute |
| P1 (Piano B anticipato): il lato C del guscio usa solo `svdpi.h` (lo standard IEEE 1800) e nessuna funzione di Verilator; prova: `nm -D --undefined-only` sulla libreria del guscio non deve nominare simboli di Verilator (il controllo vede le funzioni usate, non i file inclusi: una libreria che include `verilated.h` senza usarlo passa, ed è giusto, perché per il simulatore del cliente contano i simboli); il controllo si prova prima su due librerie, una con solo `svdpi.h` (passa) e una che chiama una funzione di Verilator, per esempio `Verilated::time()` (deve fermarsi), come P0 su `$c` | 1-2 h | il simulatore del cliente carica la stessa libreria con `-sv_lib` (VCS, Xcelium, Questa; per xsim RIPORTATO in AMD UG900) e lì le funzioni di Verilator non esistono |
| U5b: prove UVM scritte apposta per ogni caso di G3 (attese di fronte, uscite dello stesso ciclo) | 6-10 h | le prove che prima faceva K2 con cocotb (`STIMA.md` §3, K2: 6-10 h); K2 resta nella 5b per cocotb |
| C6: su FPGA, il guscio usa il giro "corri da solo" (fase 3 e 4) | 10-20 h | prove su 1 FPGA (PicoRV32, Rocket, SoC medi): 5-10 h di f2.6xlarge dentro le 40 h già previste (sezione 7); prova sul SoC grande sulle 8 FPGA: il test UVM fa da banco della prova finale, dentro le sue 5 h di f2.48xlarge. 0 € in più, deciso da Claude, da rivedere; se servono ore in più, 2,23 €/h su f2.6xlarge e 17,80 €/h su f2.48xlarge, con il sì di Mirco. Nessuna sintesi in più. Su FPGA la fotografia di G3 non si può ripristinare: l'host scrive solo le parole degli ingressi e le destinazioni degli scambi (ISA §2 punto 4 e §6, "Posti dell'host"); quindi su FPGA vale il piano B di G3 (uscite solo al fronte) finché il padrone dell'ISA non aggiunge la scrittura dello stato (stimata nel frattempo da N1, sezione 11: 0-0,5 g più la regola nell'ISA, `controllo-piano/CONTROLLO.md` §N1) |
| **Totale** | **78-131 h di lavoro, 0 € in più** | 68-111 h sul modello C++ (guscio 33-52 h più UVM 26-43 h, come "UVM da solo, con il guscio" in `STIMA.md` §4, più U5b 6-10 h, più P0, P1 e U5c 3-6 h del Piano B anticipato), il resto su FPGA dentro le ore della prova finale |

**Ordine nel thread della fase 5** (un lavoro alla volta): G0 e U0 all'inizio, dopo l'installazione (dicono subito se
la strada regge con UVM), con U5c parte 1 e il primo P0 sul guscio a mano di G0; G1-G4 (con P0 e P1 dentro G4) e U3-U5b dopo le primitive e i riscv-tests sul modello, prima della prova finale; C6
dentro la prova finale. Calendario non ricalcolato (STIMATO, `lab/rtl-fpga/ordine-uvm/margine.py`, rifatto in
`margine.awk` con lo stesso risultato): guscio e UVM (65-105 h, senza le voci del 19/12 scritte nel paragrafo dopo) e la parte 1 nel runtime host (6-10 h; F4.1 ha 3 g prima
di spostare F4.2 e 10 g prima di spostare la fine, e la fase 5 la aspetta) usano il margine della fase 5: con 8 h al
giorno sono 8,9-14,4 giorni: nel caso basso stanno nei 13,5 giorni (restano 4,6 giorni), nel caso alto li superano di
0,9 giorni senza il rimedio qui sotto, e con il rimedio sono 12,1-12,5 giorni e restano 1,0-1,4 giorni (U5 su 3 o 2 banchi) (con cocotb al posto di
UVM erano 6-9,6 giorni e restavano 3,9-7,5 giorni; sezione 4 non aggiornata); con il ritmo della fase 2 (66 h per 33,5
giorni del piano) sarebbero 36-58 giorni e sposterebbero la fine. Sul cammino critico stanno invece regola ISA (2-3 h), parte
2 (6-10 h, F3.1 ha 0,5 g di margine) e C6 (10-20 h, dentro F5.3): 18-33 h, cioè fino a 2,25-4,1 giorni in più sulla
fine del progetto con 8 h al giorno, fino a 9-17 giorni con il ritmo della fase 2 (`lab/rtl-fpga/testbench-clienti/calendario_tre_passi.py`,
non cambiato dall'ordine nuovo). Questo vale con la strada B: con il core v4 di quelle tre voci resta solo C6 (10-20 h, cioè 1,25-2,5 giorni, STIMATO). Rimedio se il margine non basta (caso alto, o ritmo più lento): U4 e la parte di U5 oltre il
primo banco pubblico passano nella fase 5b, prima di cocotb (3-5 h più 6-13,3 h, cioè 9-18,3 h fuori dal margine, STIMATO: U5
diviso in parti uguali fra 2 o 3 banchi), deciso da Claude, da rivedere.

**Con il Piano B anticipato (19/12/2026)** P0, P1 e U5c parte 1 aggiungono 3-6 h al margine della fase 5: in tutto 74-121 h,
9,25-15,1 giorni con 8 h al giorno; nel caso basso restano 4,25 giorni, nel caso alto si supera di 1,6 giorni senza il
rimedio, e con il rimedio sono 12,8-13,3 giorni e restano 0,25-0,67 giorni (U5 su 2 o 3 banchi). Con il ritmo della
fase 2 sarebbero 37,6-61,4 giorni (STIMATO, `lab/rtl-fpga/piano-b-uvm/margine.py`, rifatto in `margine.awk`: stesso
risultato). Il cammino critico non cambia: le voci nuove sono tutte sul modello C++, prima della prova finale. U5c
parte 2, G5 e P2 sono nella 5b, fuori dal margine.

Le ore sono di lavoro (8 h = un giorno di lavoro), non giorni di calendario del piano, che contano con un altro ritmo
(fase 2: 26 g del piano più 7,5 g di un memo per circa 66 h, `fase2/PROGETTO-fase2.md` r. 231).

**Più clock (U6, prima di vendere UVM su chip con più clock).** Il motore ha un solo clock (FNX-IR §1), e lo stesso
limite vale per UVM e per cocotb. Prima dell'ordine nuovo era un prerequisito della 5b; ora UVM si fa e si prova su chip
con un clock (i 3 chip della fase 1 e banchi UVM pubblici a un clock), e il lavoro sui più clock serve prima di
offrire UVM o cocotb su un chip del cliente con più clock. Non ha ancora fase né padrone: si stima e si chiede a Mirco
(sezione 9, voce 9). Deciso da Claude, da rivedere.

**Piano B (UVM), anticipato (decisione di Mirco del 19/12/2026, "Sì, anticiparlo"):** la stessa strada con il
simulatore a pagamento del cliente (VCS, Xcelium, Questa): il guscio è SystemVerilog con DPI-C, che quei simulatori
leggono, e il cliente tiene il suo banco UVM e la sua licenza. Prima scattava solo se G0, U0 o U5 fallivano; ora si
prepara da subito, perché la prova del 18/12 dice già che un banco UVM vero scritto per VCS (OpenTitan UART) non compila
con Verilator così com'è (MISURATO, `mercato/uvm/RISULTATI-UVM.md`), e lo studio di mercato dice che le aziende con
UVM o un simulatore a pagamento e senza Verilator (gruppo C1, 83 su 280: 81 con UVM, 21 con un simulatore a pagamento
nominato) sono molte più di quelle con Verilator (18) (`mercato/MERCATO.md`, ricontrollato in
`mercato/ricontrollo/RICONTROLLO.md`). Questo numero è fuori dalla riga "cosa vendiamo e a chi" della sezione 2 (che
dice startup con Verilator): lo uso solo come motivo per preparare il Piano B, non come mercato del piano (nota in
sezione 2). La strada principale resta Verilator per i banchi che ci girano
(U0, U5). Cosa cambia nel lavoro, a 0 €: P0, P1 e U5c parte 1 nella tabella qui sopra, così il guscio nasce già adatto al
simulatore del cliente. Cosa resta da provare, e costa o chiede un sì:
- **P2, xsim (simulatore di Vivado), 4-8 h, nella 5b prima di cocotb:** primo simulatore non Verilator su cui provare
  guscio e DPI-C (UVM 1.2 di serie e `-sv_lib`, RIPORTATO da AMD UG900), prima su un chip con un clock e un banco di U5.
  Voce A, 0 €: Vivado con la licenza BASIC, 0 $ con rinnovo annuale gratuito (RIPORTATO, pagina delle licenze di AMD);
  UG973 dice per BASIC "XSIM Simulation: Limited (50 K instance max)" e che le funzioni non elencate ci sono in tutti i
  livelli (UVM e DPI non sono elencati; RIPORTATO); per un guscio e un banco piccoli 50 mila istanze bastano
  (STIMATO). Servono un account AMD e la rete verso AMD, oggi bloccata da questa macchina (403 dal proxy, MISURATO):
  sì di Mirco, sezione 9 voce 10. Voce B, se Mirco dice no ad A: l'immagine FPGA di AWS, che "comes with pre-installed
  Vivado tools and license" e simula con XSIM di serie (RIPORTATO, guida RTL di AWS F2), sulla m7i.4xlarge già usata
  nelle fasi 3a e 3: 4-8 h, 3,63-7,25 € con IVA, tetto 5,98-11,96 € (STIMATO, `lab/rtl-fpga/piano-b-uvm/margine.py`,
  rifatto in `margine.awk`), con il sì di Mirco e la quota Standard.
- **U5c parte 2, 4-8 h, nella 5b, dopo G4 e dopo N5:** il chip della UART di OpenTitan ha il reset asincrono attivo
  basso (`negedge rst_ni`, 14 volte nei file di `hw/ip/uart/rtl/`, MISURATO), che FNX-IR v0 ferma (FNX-IR §5) e che
  FNX-IR v2 di N5 accetta nella forma `negedge porta` (`contratti/FNX-IR-v2.md`). Quindi il guscio della UART si fa
  solo dopo N5 (sezione 11; il codice di N5 è in revisione): conversione con FNX-IR v2, guscio con le fermate del reset
  asincrono di FNX-IR v2 §5 (il banco di OpenTitan mette il reset fra due fronti, `clk_rst_if.sv`), P0 e P1 (STIMATO;
  prima erano 2-4 h, senza le fermate). Il convertitore oggi non ci arriva: la revisione del 19/12 ha lanciato
  `converti2.py` sui 49 file della UART ed è stato fermato per memoria dopo 497 s su questa macchina (15 GB), per il passo
  che stampa l'IR prima di ogni passaggio di CIRCT, mentre `circt-verilog` da solo finisce in meno di 1 s (MISURATO,
  `docs/rtl-fpga/piano-b-uvm/gstack/03-plan-eng-review-giro2.md`). Serve una correzione del convertitore (file del
  thread N5, lavoro nuovo: da stimare e da chiedere a Mirco, sezione 9 voce 10). Se non si fa, o se la conversione si
  ferma su altro, P3 usa solo un banco di U5. Per lo stesso motivo, quando si scelgono i banchi di U5 il loro chip si
  passa prima dal convertitore, guardando la memoria.
- **G5, 4-8 h, nella 5b, prima di U5c parte 2:** riferimenti del banco dentro il chip. Il banco della UART legge 4
  segnali interni (`dut.uart_core.rx_sync`, `rx_sync_q1`, `rx_sync_q2`, `rx_enable`, `tb.sv` r. 84-87): con un guscio
  fatto solo di porte l'elaborazione si ferma in ogni simulatore (prova del revisore del 19/12 con Verilator:
  "Can't find definition of 'uart_core'", MISURATO). G5: il guscio genera anche i sotto-moduli e i segnali che il banco
  nomina, con i valori presi a ogni ciclo dalla ricerca dei nomi (G1-G2). La ricerca dei nomi conosce solo `in`,
  `reg`, `mem` e `out` (FNX-IR §2): `rx_sync_q1` e `rx_sync_q2` sono registri, ma `rx_enable` e `rx_sync` sono fili
  (`uart_core.sv` r. 78 e 242, MISURATO dalla revisione del giro 3). Per i fili serve una "sonda" nel convertitore: una
  `out` in più per ogni nome interno che il banco legge. Non è gratis per il contratto: il banco della fase 1 vuole che le
  porte di Verilator siano esattamente `in` e `out` del FNX-IR (`fase1/banco/verilator.py`, `controlla_porte`; una sonda
  `out` senza porta vera lo ferma, MISURATO dalla revisione del giro 4), quindi serve un segno "sonda" nel FNX-IR (cambio
  di contratto con versione nuova e padrone, sezione 5), più `controlla_porte` e il generatore del guscio che lo
  rispettano. È lavoro sul convertitore e sul contratto, da stimare e chiedere insieme alla correzione del
  convertitore (sezione 9 voce 10), fuori dalle 4-8 h. Sul modello
  C++ basta, su FPGA serve leggere
  lo stato dall'host (N1, sezione 11). STIMATO, deciso da Claude, da rivedere: nella 5b e non nel margine della fase 5,
  perché U3 e U4 non lo coprono e il margine è già a 0,25-0,67 giorni nel caso alto; fino ad allora i banchi di U5 si
  scelgono e si contano anche per questo (quanti leggono dentro il chip).
- **P3, VCS, Xcelium o Questa, una volta:** prima su un banco di U5 (chip con un clock e reset che FNX-IR v0 accetta),
  poi sul banco della UART se U5c parte 2 è riuscita. È la prova vera del Piano B e dà S_c sui nostri design
  (`mercato/MERCATO.md` §6). Per l'obiettivo 2 (22/12) VCS si misura a 1 core e su più core con HyperSim, con e senza
  pacchetti; se la licenza comprende HyperSim va chiesto prima. Quella misura, su un blocco, non basta per dire "battuto VCS":
  serve anche il test di riferimento (sezione 2) con gli stessi pacchetti, quando pacchetti, chip e fase 4 ci sono. Meglio una
  licenza sola che copra le due misure, chiesta sapendo che su lr10 una corsa di VCS a 1 core può durare circa 52 ore
  con la media di GEM, da 7 a 151 ai suoi estremi, di solo chip (STIMATO, `obiettivo-uvm/OBIETTIVO.md` §2). Serve una licenza o un account: costo e sì di Mirco a parte. DSim gratuito non c'è più
  (supportato fino al 1/9/2026, RIPORTATO, forum Altair).
- Le licenze del cliente in un servizio cloud restano NON VERIFICATE: sulle FPGA il simulatore del cliente dovrebbe
  girare sull'host della f2, con il suo server delle licenze. P3 come è scritta gira sul modello C++ e non lo
  verifica; verificarlo vuol dire fare girare P3 anche sull'host di una f2 (ore di f2 a pagamento, da stimare con P3,
  sì di Mirco, sezione 9 voce 10 e sezione 7).
- Se G0, U0 o U5 falliscono anche sui banchi che oggi girano in Verilator, la fase 5b (cocotb) si anticipa e parte
  subito dopo G4, come prima, così il primo prodotto ha comunque un banco del cliente. Deciso da Claude, da rivedere: la
  5b non si anticipa solo per U5c, perché la strada Verilator va ancora misurata sui banchi che ci girano.

Altri piani B della fase 5: se U3 non va, il banco usa l'accesso "dal davanti" (bus del chip)
e si dichiarano i registri non visibili (+2-4 h). Se G3 non va, v1 aggiorna le uscite solo al fronte e ferma con un
messaggio i test che le leggono prima. Se 1,4-2,1× è troppo poco, la risposta sono i pacchetti UVM qui sotto (fino al
22/12 si valutavano dopo la fase 6) e intanto si vende il test lungo (3×). Con lo scambio sovrapposto (ISA v4) lo stato è in doppia copia: la fotografia di G3
va rifatta su quella forma, **anche con il core v4 scelto, che fa un ciclo alla volta**: si salva e si rimette anche il numero del ciclo, e i
valori ricevuti dalle altre FPGA hanno due copie. Come si fa è in `isa-v4/ISA-v4.md` §6, punti 3 e 4. Con due cicli in volo si aggiungono i registri in doppia copia.

**Pacchetti UVM (obiettivo 2, sì di Mirco del 22/12/2026).** È la strada B "a transazioni" di
`testbench-clienti/STIMA.md` §4: la parte del banco che tocca il chip a ogni ciclo (driver e monitor) diventa logica
sintetizzabile nel motore, e il banco UVM sulla CPU manda e riceve un pacchetto per transazione. Il cliente deve dividere
quella parte del banco in due.
- **Quando:** in un lavoro suo, appena si chiude il lavoro UVM in corso; non più dopo la fase 6. Se un thread deve
  scegliere, vengono prima di G5, U5c parte 2, P2 e cocotb.
- **Prima domanda:** con un banco pesante, quanto guadagniamo su Verilator? Si risponde a 0 €, prima della FPGA: costo del
  banco sulla CPU con e senza pacchetti, 1, 4, 8 agenti e il numero che porta il banco al 50% sulla CPU
  della misura (circa 14-22), **nella stessa sessione, a corse alternate con ordine
  bilanciato**, senza il modello del motore sulla stessa CPU (il "modo 3" di `lab/rtl-fpga/g0-u0/agenti/`; Verilator nel
  modo 1). Il caso senza pacchetti si rifà insieme: quello già misurato viene da altre CPU, che spostano il costo del
  43-58% (MISURATO, stesso file), abbastanza da coprire gran parte dell'effetto da vedere (circa 2-3 volte con il banco
  al 20%). Il risultato si confronta con la soglia del 4× (`obiettivo-uvm/OBIETTIVO.md`, nota in cima), rifatta sulla quota misurata.
- **Chip e banco di riferimento:** da scegliere come primo passo di quel lavoro; i banchi pubblici di U5 sono su blocchi,
  non su chip interi. Se non c'è un banco UVM pubblico su un chip grande che si possa usare, si scrive il nostro su un
  chip grande che abbiamo già e si dichiara che è nostro. Per la misura a 0 € va bene il Rocket a 64 core; il test di
  riferimento chiede lr10 o un chip della stessa taglia (3,2 volte più grande), quindi il banco si scrive perché valga su
  tutti e due.
- **Stima:** 80-160 h più il lavoro del cliente, 0 € fino alla prova su FPGA (STIMATO, molto incerto: si rifà nel piano
  dei pacchetti). Non è nel calendario della sezione 4. Ha un thread suo, quindi non usa il margine della fase 5.
- **Piano B:** se un driver non si riesce a rendere sintetizzabile resta sulla CPU e passano solo gli altri; se nemmeno
  così si arriva alle soglie, si vende prima il software lungo (obiettivo 2, ultima voce).

### Fase 5b. cocotb (dopo UVM; aggiunta con il sì di Mirco, 17/12/2026; ordine deciso da Mirco il 17/12/2026)

Base: `docs/rtl-fpga/testbench-clienti/STIMA.md` §3. cocotb gira con Verilator così com'è sullo stesso guscio della
fase 5. Chi lo usa subito: aziende che lavorano già con cocotb (2 su 19 negli annunci letti, MISURATO in `STIMA.md`
§1), per esempio Fractile, che nomina anche Verilator (`REVISIONE.md` §3.3). Parte dopo la prova finale della fase 5,
con un thread suo o nello stesso thread se la fase 5 ha chiuso; fuori dal margine della fase 5 e fuori dal cammino
critico: nessun lavoro della fase 6 usa cocotb.

| Lavoro | Stima | Motivo |
| --- | --- | --- |
| K0: cocotb 2.0 a versione fissa, un test su PicoRV32 sul guscio già fatto, misura del costo di cocotb per ciclo (la parte cocotb della vecchia G0) | 2-3 h | Verilator e guscio esistono già dalla fase 5; resta solo l'installazione di cocotb e un test (STIMATO, stima nuova del 17/12) |
| K1-K2: cocotb sul guscio e prove per ogni caso di G3 | 9-15 h | flusso normale di cocotb con Verilator |
| P2 (Piano B anticipato, fase 5): guscio e DPI-C in xsim, con un banco UVM 1.2; solo con il sì di Mirco | 4-8 h | prima di K0: è il primo simulatore non Verilator su cui gira il guscio; voce B 3,63-7,25 € (fase 5, Piano B); fuori dal cammino critico come il resto della 5b |
| G5 (Piano B anticipato, fase 5): sotto-moduli e segnali interni che il banco nomina, nel guscio | 4-8 h | il banco della UART legge `dut.uart_core.*` (fase 5, Piano B) |
| U5c parte 2 (Piano B anticipato, fase 5): guscio della UART di OpenTitan, dopo N5 e dopo una correzione del convertitore | 4-8 h | serve FNX-IR v2 per il reset attivo basso, con le sue fermate (fase 5, Piano B) |
| **Totale** | **11-18 h di lavoro, 0 € con Verilator; 23-42 h con G5, U5c parte 2 e P2** | con il Piano B: 2,9-5,3 giorni con 8 h al giorno, 11,7-21,3 con il ritmo della fase 2 (`lab/rtl-fpga/piano-b-uvm/margine.py`); non contano la correzione del convertitore e la sonda di G5 (da stimare), N2 (sezione 11, 5,5-7,5 giorni del piano, con il suo sì) né, se si usa, il rimedio della fase 5 (U4 e parte di U5: 9-18,3 h in più); senza il Piano B: sopra la fase 5 (guscio già fatto): 1,4-2,3 giorni con 8 h al giorno, 5,6-9,1 giorni con il ritmo della fase 2 (`lab/rtl-fpga/ordine-uvm/margine.py`) |
| In più, su FPGA: giro "corri da solo" già fatto in fase 3-5, solo prove | 0-4 h: su 1 FPGA fino a 8,90 € (f2.6xlarge), sul SoC grande fino a 71,21 € (f2.48xlarge) | da chiedere con la 5b |

**Piano B:** se K0 mostra che cocotb non regge il guscio, una libreria VPI nostra che carica la libreria VPI di cocotb
così com'è (+30-45 h, 0 €); se anche quella non va, un adattatore Python sopra `veloce.Macchina` con la forma dei
driver di cocotb, dichiarato come ripiego e non come supporto a cocotb.

### Fase 6. Prodotto pronto da mostrare (14,5 giorni)

| Lavoro | Stima | Motivo |
| --- | --- | --- |
| Installazione nel thread nuovo | 0,5 g | macchina nuova |
| Riga di comando e azione CI | 7 g | 0 €; l'azione CI gira sui minuti di GitHub Actions: sì di Mirco |
| Pagina con i numeri e prova di un estraneo con un design pubblico (10 h di f2.48xlarge); revisione | 7 g | aspetta la fine della fase 5 |

**Costo:** 178,03 € stimato, tetto 293,74 € (`costi_v4.py`). **Catena (dal v3, con costo e tempo):**
- B: demo con design pubblici preparati prima (PicoRV32, Rocket, BOOM), dentro il tetto della fase, +3 g;
- C: correggere i casi che falliscono, 10 h di f2.48xlarge 178,03 € nella riserva, +14 g;
- D: ultima voce: il prodotto non si ferma qui; si torna a B con un altro design pubblico, dentro il tetto, +3 g. Solo dopo questa fase si parla con i clienti.

## 7. Soldi

Tutto calcolato da `lab/rtl-fpga/piano-v4/costi_v4.py` e rifatto in `costi_v4_awk.sh` (stesso risultato). Prezzi
MISURATI dal listino ufficiale (Price List API, 11/12/2026), tranne la f2.12xlarge (3,96 $/h, RIPORTATO dal listino
letto il 14/12, non presente nel file della Price List API), cambio 1,0855 RIPORTATO, ore STIMATE. Sintesi a 11 h
l'una per il costo stimato (centro di 6-16 h), a 16 h per il tetto e per le voci delle catene; il tetto conta anche
tutte le altre ore × 1,5 (simulazione, sintesi brevi della 3a, FPGA, compilazione su r7i) e il 10% per disco,
indirizzi IPv4 e S3.

| Fase | Costo stimato (€ con IVA) | Tetto bloccato (€ con IVA) |
| --- | --- | --- |
| 0, 1, 2 | 0 | 0 |
| 3a | 78,46 | 129,46 |
| 3 | 441,67 | 713,80 |
| 4 | 876,22 | 1.435,79 |
| 5 | 178,03 | 293,74 |
| 6 | 178,03 | 293,74 |
| Riserva per le catene (somma delle voci a pagamento, supporto AWS compreso) | 0 | 936,12 |
| S3, 12 mesi | - | 15,51 (v3) |
| **Totale** | **1.752,40** | **3.818,16** |

Fuori da questa tabella, ciascuna con un sì a parte: il piano B della parte 2 del "corri da solo" (fino a 29,00 €,
fase 3), le prove su FPGA della fase 5b (cocotb), le ore in più di C6 (fase 5) e, nel piano B di UVM (fase 5), le licenze del simulatore
commerciale (non stimate), aggiunte del 17/12; P2 voce B del Piano B UVM anticipato (3,63-7,25 €, tetto 5,98-11,96 €,
`lab/rtl-fpga/piano-b-uvm/margine.py`), la licenza di P3 e le ore di f2 per P3 sull'host (tutte e due da stimare con
P3), aggiunte del 19/12; la prova dei pacchetti UVM su FPGA (fase 5, da stimare nel loro piano), aggiunta del 22/12. Le 5
sintesi prima delle 30 (fase 3: core di oggi, prova della v4, taglia di lr10) sono già approvate fino a circa 75 € e non hanno
una riga nella tabella: qui si contano in più delle 30 (`fase3/P10-kit-sintesi-piano.md` contava la prima fra le 30). Quella con la corsia chiede un altro sì (9-20 €), aggiunta del 23/12.

**Con i crediti (STIMATO, ipotesi prudente: l'IVA si paga su tutto il consumo):** da pagare 1.660,27 € con 100 $;
1.568,15 € con 200 $; 646,92 € con 1.200 $.

Ogni spesa chiede prima il sì di Mirco, con scritto perché non si può fare gratis. Proposta: il sì all'apertura di
una fase a pagamento copre le sue spese fino al suo tetto; le voci della riserva chiedono un sì a parte. Le quattro
protezioni del tetto (spegnimento automatico, allarme, script nel repo, budget AWS) restano quelle del piano v3 e si
montano nella 3a, prima della prima macchina accesa.

## 8. Regola dei 4 mesi

Il prodotto non si ferma prima di 4 mesi di lavoro (121 giorni, 17,3 settimane dal 16/12/2026, cioè fino al 16/04/2027).
Se una fase si blocca prima, si continua con la sua catena e si riparte dall'inizio della catena con le misure nuove.
Fermarsi è possibile solo dopo 4 mesi bloccati in fase 3 o 4, e lo decide Mirco. In fase 1 o 2 a 4 mesi non ci si
ferma: si continua e si dice a Mirco dove siamo, con i numeri e il motivo. In fase 5 o 6 non ci si ferma mai: il
numero vero esiste già. Con il calendario della sezione 4 il numero vero arrivava il 26/02/2027, 7 settimane prima della scadenza
(STIMATO); la data con le aggiunte dal 17/12 in poi non è calcolata.

## 9. Cosa serve da Mirco, nell'ordine

1. **Sì alla fase 0 e alla fase 1**, insieme (giorno 0).
2. **Sì a pubblicare i file grossi come allegati di una release** del repo pubblico (chip open source), entro il
   22/12, quando parte la fase 2; se no, voce B (rigenerarli in ogni thread).
3. **Una risposta:** c'è una società con un sito web funzionante? Vale 1.000 $ di crediti Activate.
4. **Creare l'account AWS (paid plan) e le chiavi**, con la mia guida; sì alle due domande di quota (nessuna spesa
   finché non si accende una macchina).
5. **Sì alla fase 3a**, che copre la sua spesa (78,46 € stimati, tetto 129,46 €), verso il giorno 1. **Dato da Mirco il
   21/12/2026 (D3, sezione 11).** Il giorno in cui si accende la prima macchina pagata della 3a si chiede comunque un sì a
   quella spesa.
6. **Sì alla fase 2** quando la fase 1 arriva a M1 (verso il 22/12) e a ogni fase dopo, quando il suo thread lo
   chiede. I sì alla fase 2 e alla fase 3 hanno solo mezza giornata di margine.
7. **Sì a parte, quando servono:** ogni voce a pagamento della riserva (catene); le voci a pagamento delle aggiunte
   del 17/12 fuori dal tetto (sezione 7, sotto la tabella); ogni contatto con terzi (Open Cloud
   Testbed, EPCC, l'estraneo della fase 6); ogni nuova domanda ad AWS (quota in un'altra regione, richieste
   ripetute); l'uso dei minuti di GitHub Actions per l'azione CI (fase 6); la pagina
   pubblica con i numeri (fase 6).
8. **Decisioni grandi, quando arrivano:** cambiare l'obiettivo di vendita (fase 2, voce E; l'obiettivo 2 è già deciso, sì
   di Mirco del 22/12/2026) o la riga "cosa vendiamo e a chi" (sezione 2, nota del 19/12); fermarsi dopo 4 mesi
   bloccati in fase 3 o 4 (sezione 8); approvare la proposta "il sì a una fase a pagamento copre la sua spesa fino al
   tetto" (sezione 7), da decidere insieme al sì alla 3a.
   Aggiunte del controllo del 18/12, dopo i numeri della fase 4: forma della prima vendita (Marketplace con offerta
   privata, `vendita/COME-VENDERE.md` r. 190), prezzo (`studi/prezzi/PREZZI.md`) e prova gratuita per il cliente
   (`vendita/COME-VENDERE.md` r. 227-232).
9. **Sì al lavoro sui più clock nel motore (U6: stimato e collocato come N5 nella sezione 11)**, prima di offrire UVM o cocotb su un chip con
   più clock; sì alle prove su FPGA della fase 5b (cocotb). Ordine già deciso da Mirco il 17/12/2026: UVM in fase 5,
   cocotb dopo, nella 5b. Voce precedente: sì alla 5b (UVM) dopo i numeri della fase 4, e prima il sì al lavoro sui
   più clock nel motore.
10. **Piano B UVM anticipato (deciso da Mirco il 19/12/2026), quando servono:** sì a P2 (voce A: account AMD per Vivado BASIC e
   rete verso AMD da aprire nell'ambiente, 0 €; voce B: 4-8 h di m7i.4xlarge, 3,63-7,25 €); sì alla correzione del convertitore
   per la UART di OpenTitan e alla sonda per i fili letti dal banco (U5c parte 2 e G5: file del convertitore e, per la
   sonda, anche il contratto FNX-IR con versione nuova, `controlla_porte` e il generatore del guscio; da stimare); a parte, sì a P3 (licenza o account di VCS,
   Xcelium o Questa, con il costo davanti) e alle ore di f2 per far girare P3 sull'host (da stimare con P3).
11. **Pacchetti UVM (obiettivo 2):** sì alle ore di f2 per la loro prova su FPGA, dopo la fase 4, con il costo davanti (da
   stimare nel loro piano). Il resto è a 0 €. Per dire "battuto VCS" serve la misura del cliente (§2), oppure
   il sì a P3 (voce 10) con il permesso scritto del venditore, con la misura sul test di riferimento.
12. **Core v4 e corsia (fase 3, 23/12):** la sintesi di prova della v4 è **fatta il 24/12**: 229,9 MHz, si tiene la v4
   (`lavori-lanciabili/SINTESI-V4-24-12.md`); dopo il calendario di lr10 con la corsia (C5b), sì o no a costruirne il circuito (8 g, 0 €, STIMATO) e a metterlo nella sintesi
   alla taglia di lr10 (9-20 €), **prima** di quella sintesi. Le sintesi le lancia sempre Mirco, e nessuna prima del riporto di E2 nei file veri:
   la prossima è quella alla taglia di lr10 o quella del circuito piccolo (Q2). Decide lui anche se lr10 non sta nella FPGA o se il clock non basta (fase 3, passo 5).

## 10. Revisione gstack e revisore esterno

Skill gstack usate: `plan-ceo-review` (modo HOLD SCOPE) e `plan-eng-review`, complete, eseguite da istanze di Claude
separate; gli script di gstack non sono installati e quei passi sono stati fatti a mano. Rapporti completi:
`PIANO-v4-revisione-ceo.md` e `PIANO-v4-revisione-eng.md`. Il revisore esterno è un'altra istanza di Claude con solo
i file e la domanda (Codex non è installato).

| Giro | CRITICO | ALTO | MEDIO | BASSO | Rilievi principali | Esito |
| --- | --- | --- | --- | --- | --- | --- |
| plan-ceo-review | 0 | 0 | 5 | 2 | quota Standard 64 < 80 vCPU nei giorni 43-45; motivo dell'anticipo della 3a; sì di Mirco a 0 giorni; release pubblica senza sì; account da creare da Mirco; Vivado gratuito senza VU47P; etichetta del margine | corretti tutti |
| plan-eng-review | 0 | 3 | 3 | 5 | anticipo 3a non legato al grafo; simulazione "gratis" impossibile (Vivado); sintesi a 6 h nel costo; quota Standard; padrone dei contratti dopo la fine del thread; chiavi AWS e release; picco dei thread; F4.2 2 g con 60 h; margine in un solo modo; installazione 3a; 9 settimane | corretti tutti |
| Revisore esterno, giro 1 (sulla prima versione) | 0 | 0 | 5 | 2 | quota Standard; F4.2; ordine della catena quota; voce C impossibile; etichetta del margine; prezzo del supporto; motivo di F4.2 | corretti tutti |
| Revisore esterno, giro 2 (revisore nuovo, dopo le correzioni) | 0 | 0 | 2 | 5 | catena della quota Standard (r7i impossibile con 16 vCPU, tempi mancanti); sì per azione CI, pagina pubblica e contatti con terzi; 8,92 → 8,90 €; giorni di 3a e fase 4 nei titoli; giorni 32,5 e 44; 8 h di sintesi del v3 in fase 4; ore di FPGA non scritte nel testo | corretti tutti |
| Revisore esterno, giro 3 (revisore nuovo) | 0 | 0 | 2 | 5 | prova della release prima del sì; tetti delle fasi 5 e 6 sotto la regola; voce f2.12xlarge contata una volta sola nella riserva; fonte r7a (è AMD, taglia 2xlarge); 4 mesi = 17,3 settimane; riferimento del 27,8 kHz; etichetta del prezzo f2.12xlarge | corretti tutti |
| Revisore esterno, giro 4 (revisore nuovo) | 0 | 0 | 2 | 4 | margine del SoC grande 7 g, non 10; sintesi delle catene a 12 h invece di 16; regola del tetto non scritta per sintesi brevi e r7i; caso re:Post citato troppo preciso; catene delle fasi 4-6 senza costo e tempo; ordine della catena della fase 1 | corretti tutti |
| Revisore esterno, giro 5 (revisore nuovo) | 0 | 0 | 2 | 2 | voce D della catena quota Standard senza costo e tempo; voce E della fase 2 fuori ordine senza motivo; secondo calcolo di `quota_standard.py` senza script salvato; decisioni grandi non elencate nella sezione 9 | corretti tutti |
| Revisore esterno, giro 6 (revisore nuovo) | 0 | 0 | 1 | 2 | nuove domande di quota senza sì di Mirco; voce B della catena Standard da dividere (48-63 vCPU: +0,8 g); riga del giro 6 mancante | corretti, non riletti (correzioni di testo; i numeri nuovi sono in `quota_standard.py`) |

Decisioni prese da Claude ai punti di approvazione, da rivedere: fase 0 e fase 1 insieme; 3a anticipata; sintesi a
11 h nel costo e 16 h nel tetto; simulazione con il kit AWS a 5 + 10 h; quota Standard a 64 vCPU con la r7i dopo le
sintesi della fase 3; soglia ±30% per "molto prima o molto dopo"; un sì per fase che copre la spesa fino al tetto
(questa ultima è una proposta: decide Mirco).

## 11. Controllo del 18/12/2026: aggiunte (0 €, tranne fino a 8,90 € di FPGA per N2)

Rapporto completo, con la tabella di 60 idee e decisioni e dove sta ognuna: `controllo-piano/CONTROLLO.md`. Le aggiunte
qui sotto sono in quel rapporto lavoro per lavoro, con motivo e piano B. Durate STIMATE, giorni del piano. Sul
calendario della sezione 4 spostano la fine della fase 6 di 3-5,5 giorni (`lab/rtl-fpga/controllo-piano/`, rifatto in awk; nel caso alto N2,
nella 5b, finisce mezza giornata dopo; senza N2 e N7, se Mirco dice no, +2,5-4,5 giorni); la
sezione 4 non è aggiornata (Mirco: conta l'ordine, non la data).

| Voce | Fase | Cosa | Stima |
| --- | --- | --- | --- |
| N1 | 3 | lettura e scrittura dello stato dei core dall'host, nel core e in `CL.md`, prima delle 30 sintesi | 2,5-4 g |
| N2 | 5b | debug a fotografia sul motore vero (A, poi B), registrazione degli ingressi, comando `debug`; dopo la prova finale; sì di Mirco | 5,5-7,5 g |
| N3 | 3a | conto del carico 8 × 8; secondo modo di scambio avviato dalla FPGA (PCIM, attesa attiva); catena voce E in ordine E1-E4 | 1,5-2 g |
| N4 | prima di F3.1 | tre misure per la forma del core: memoria più grande di lr10, memoria dati per core, programma condiviso (le ultime due le decide Mirco con i numeri) | 1-1,5 g |
| N5 | thread suo, dopo la fase 2 | più clock e reset asincrono (U6, sezione 9 voce 9), solo clock che arrivano da fuori | 8,5-11,5 g |
| N6 | ora e fase 3 | Gemmini rimisurato col compilatore di fine fase 2; Gemmini sulla FPGA dentro le 60 h; limiti del compilatore condizionati | 1-1,5 g |
| N7 | 4 | Lotus sullo stesso design (Vl-NTT, Vl-Chronos); la prova sulle FPGA dopo le 20 sintesi; sì di Mirco | 2-3,75 g |
| N8 | 4 | numero "da modifica dell'RTL a test finito" | 1 g |
| N9 | 4 e 6 | nessuna chiamata a noi; pacchetto chiuso | 1-2 g |

Riserva delle leve di velocità (nessun lavoro finché la 3a non misura t_x, tranne R2 per la D2 qui sotto):
`controllo-piano/CONTROLLO.md` §2.

### Decisioni D1-D6 di Mirco (D5 il 18/12/2026, le altre il 21/12/2026; D4 completata il 23/12/2026)

Testo delle domande e dati: `controllo-piano/CONTROLLO.md` §3. D5: Mirco, 18/12 12:59 UTC, "O8 sì, O5 no per ora"
(`n4-memoria/N4-MEMORIA.md` r. 90-91). D1-D4 e D6: Mirco, 21/12 11:51 UTC, "Sì a tutto" alle raccomandazioni del
coordinatore (messaggio delle 11:45 UTC), che sono quelle di `CONTROLLO.md` §3. D4, seconda parte: Mirco, 23/12 07:28 UTC,
scheda "Passiamo al core v4 e gli diamo una delle 5 sintesi già approvate?", risposta "Sì, core v4 con sintesi di prova".

| # | Decisione | Cosa cambia nel piano |
| --- | --- | --- |
| D1 | **No** all'esecuzione selettiva | non entra nel piano né nella riserva: sul compilatore che abbiamo (D) vale 1,0001 (MISURATO, `esecuzione-selettiva/RISULTATO.md` r. 255). Al suo posto lo spento (D2) |
| D2 | **Sì** al knock-out più fine (R2), circa 3 h, 0 € (STIMATO); **no** alla misura di selettiva e spento insieme | R2 si fa ora, prima della 3a (unica eccezione alla regola "riserva ferma fino a t_x", perché è gratis e già stimata); risultato in `idee-fable/RISULTATI-KO-FINE.md`. Soglia: 1,15 con 266 core. **Fatto il 21/12: 1,119 (MISURATO, +1,3% su S' con la stessa pulizia), sotto la soglia; R2 resta nella riserva con questo numero** |
| D3 | **Sì** alla spesa della fase 3a: 78,46 € stimati, tetto 129,46 € (STIMATO, `costi_v4.py`) | sezione 9 voce 5 fatta. La 3a non parte prima della quota F2 di AWS; il giorno in cui si accende la prima macchina pagata si chiede comunque a Mirco un sì a quella spesa |
| D4 | 21/12: core della fase 3 sull'ISA v1 subito, ISA v4 in parallelo. **23/12: si passa al core v4, con una sintesi di prova** | il confronto dei costi chiesto il 21/12 è fatto (`core-v4/CONFRONTO-D4.md`). Preparazione 3 giorni a 0 €, poi, visto il risultato della sintesi in corso sul core di oggi, la sintesi la lancia Mirco (9-20 €, dentro le 5 già approvate). **Se il clock della v4 è sotto il 95 % di quello della strada B, si fa la B.** Passi, regole e piano B: fase 3 |
| D5 | **Sì a O8** (memoria dati solo in alcuni core, forma "1 core su N con 2 URAM di dati"), **no a O5** per ora (programma condiviso) | il core della fase 3 si disegna con O8; O5 resta fuori finché Mirco non lo riapre (in N4-MEMORIA r. 84-86 c'è il caso, 2 BRAM per core o meno, in cui O5 darebbe core in più) |
| D6 | **Sì a N2** (debug sul motore vero, nella 5b) e **sì a N7** strada (a) (i design di Lotus nel nostro motore) | N2: fino a 8,90 € di FPGA, chiesti a Mirco quando si arriva alla 5b. N7 (a): 0 €. Strada (b) (lr10 nel compilatore di Lotus) solo se la (a) non si può fare, con un nuovo sì. Il calendario resta quello con N2 e N7 (+3-5,5 g sulla fine della fase 6, sopra) |

**Corsia nel piano.** Mirco, 23/12/2026 07:28 UTC, scheda "Mettere la corsia nel piano del motore?", risposta "Sì, nel piano":
prima la prova gratis con il programma vero, poi un altro sì per la sintesi a pagamento. Lavori, controllo dei riporti e piano B:
fase 3.

**Revisioni delle modifiche del 23/12** (D4, corsia, margine di lr10). gstack `plan-eng-review` 1.113.3.0 (commit 1496096e, solo
clonato) più un revisore esterno nuovo a ogni giro. Voti: critici / alti / medi / bassi.

| Giro | gstack | Revisore esterno | Esito |
| --- | --- | --- | --- |
| 1 | 0 / 2 / 7 / 6 | 0 / 0 / 5 / 6 | corretti |
| 2 | 0 / 0 / 0 / 7 | 0 / 0 / 1 / 5 | corretti |
| 3 | 0 / 0 / 1 / 4 | 0 / 0 / 0 / 2 | corretti |
| 4 | 0 / 0 / 0 / 3 | 0 / 0 / 0 / 2 | **pulito per tutti e due**; bassi corretti, conti e controlli automatici rifatti, chiuso senza un altro giro (regola del 22/12) |

## Rapporto con `PARALLELO-fasi.md`

Un'altra analisi scritta oggi (`docs/rtl-fpga/PARALLELO-fasi.md`) arriva a 83,8 giorni invece di 86,5 (STIMATO in
tutti e due). La differenza di 2,7 giorni viene da due scelte che qui sono più prudenti, e le tengo: (1) Chipyard non
gira in sottofondo mentre si scrive il convertitore, perché un comando lungo in sottofondo si ferma quando il thread
aspetta; (2) il core in RTL della fase 3 parte dopo che il generatore ha compilato un chip vero, non appena scritta
l'ISA, per non rifare il core se l'ISA cambia. Vale questo piano.

## Fonti

- Obiettivo 2: fonti web con i link in `docs/rtl-fpga/obiettivo-uvm/OBIETTIVO.md`, lette il 22/12/2026 con uno strumento che
  riassume le pagine (da ricontrollare sull'originale prima di usarle fuori dal progetto); revisioni in
  `docs/rtl-fpga/obiettivo-uvm/REVISIONI.md`.
- Piano v3 `docs/rtl-fpga/PIANO-v3.md` (architettura, concorrenti, prezzi, tetti, catene) e stima
  `docs/rtl-fpga/STIMA-fasi-0-1.md` (fasi 0-1).
- [Quote EC2](https://docs.aws.amazon.com/ec2/latest/instancetypes/ec2-instance-quotas.html): Standard 5 vCPU, F 0
  vCPU di default, letta il 15/12/2026.
- [Termini dei crediti AWS](https://aws.amazon.com/awscredits/), sez. 1, 6 e 7, letti il 15/12/2026.
- [re:Post, quota F2 e licenza XCVU47P](https://www.repost.aws/questions/QU8gFl099BSQ65D1_eUlj1qQ), letto il
  15/12/2026.
- Programmi: `lab/rtl-fpga/piano-v4/` (`lavori.csv`, `calendario.py`, `calendario_awk.sh`, `costi_v4.py`,
  `costi_v4_awk.sh` e i risultati).
