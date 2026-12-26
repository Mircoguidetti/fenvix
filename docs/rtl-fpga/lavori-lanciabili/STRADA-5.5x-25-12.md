# Quale strada porta a 5,5× contro il Verilator vero (25/12/2026)

> **Superato in parte, 25/12 sera:** la prova su lr10 è fatta, vedi `RISULTATO-MENO-STADI-25-12.md`. Le scadenze valgono molto più di quanto stimato qui: nascondono lo scambio anche a 2.288 cicli, dove questo documento diceva "non bastano mai".

**Sì, sulla carta una strada arriva a 5,5×, ma non è sicura.** Il Verilator vero fa 19,96 kHz su lr10, quindi servono 109,8 kHz. Tutte le velocità del motore qui sono STIMATE:

| Velocità contro Verilator | a 229,9 MHz, il clock più alto ottenuto (con 64 core, non 324) | a 250 MHz, mai ottenuto |
| --- | --- | --- |
| Oggi, con la stima **vecchia** dello scambio fra le FPGA (§1) | 3,1× | 3,4× |
| Oggi, con la stima **nuova** e sei tentativi del compilatore | 3,7-4,4× | 4,1-4,8× |
| Strada consigliata, stima vecchia (2.288 cicli) | 4,0-4,5× | 4,2-4,6× |
| **Strada consigliata, stima nuova**, restando in ciò che il circuito ha già provato | 4,3-5,4× | **4,7-5,6×** |
| Come sopra, nel caso migliore, mai provato | fino a 5,9× | fino a 6,1× |

**Servono quindi tre cose insieme:** l'attesa corta, un clock di almeno 242 MHz circa (restando in ciò che è già provato) e uno scambio veloce fra le otto FPGA. Se lo scambio costa davvero 2.288 cicli, la stima vecchia, **a 250 MHz nessuna leva di questo documento arriva a 5,5×**: prima va accorciato lui.

**La strada: accorciare l'attesa dei risultati dentro i core.** Oggi un'istruzione aspetta 14 cicli il risultato di quella prima, ma nel nostro circuito il lavoro è finito dopo 3: gli altri 11 sono stadi vuoti. Prima il modo che non costa sviluppo, 5-7 stadi. Poi istruzioni più ricche. Se non basta, la corsia veloce, che chiede un altro pezzo di circuito.

**La prima prova, gratis, 1-2 giorni:** compilare lr10 con 5 e 7 stadi al posto di 14. **Ci fa cambiare strada** se a 5 stadi, contando 250 MHz, il ciclo resta sopra 2.524 anche cercando il programma più corto, o se l'ultimo dato parte dopo il ciclo 700 circa anche tolte le scadenze: allora si prepara la corsia. **Mi aspetto un esito in bilico:** è possibile che uno dei due limiti venga superato, e lo scambio si decide solo con il ritardo vero fra le FPGA (§7). **Niente è partito: decide Mirco (§8).**

**Entro il 16 aprile?** Possibile, non sicuro. I passi già stimati sono almeno 10-16 giorni; altri pezzi non sono stimati. Nel calendario senza intoppi il margine era di 40 giorni. Con intoppi non ci stanno, se non si fanno insieme ad altri lavori.

**Che cosa vendiamo e a chi:** ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di chip. Qui non ci sono numeri di mercato.

## Cosa ha verificato / cosa NON ha verificato
- **MISURATO, oggi e gratis:** quanto scende il ciclo con meno stadi, su un chip a 6 core, con il compilatore vero su 8 FPGA e con quello della corsia su una e su 8; ogni calendario è stato ricontrollato, zero errori. Quante istruzioni toglie un formato più ricco, sullo stesso chip.
- **Una cosa da sapere:** quasi tutte le stime partono da lr10 **senza** memoria, sei tentativi (2.556 cicli). Con la memoria c'è un solo tentativo (2.862). La prima prova si fa con la memoria.
- **Dalla sintesi gratuita (Yosys, tempi STIMATI):** con 5 o 7 stadi il percorso più lento del core non si allunga.
- **RIPORTATO dal repository:** Verilator 19,96 kHz (misurato, `../verilator-lr10/RISULTATI-MISURA.md`); il calendario di lr10 a 14 stadi; 229,9 MHz, da una sintesi con 64 core.
- **STIMATO:** tutte le velocità del motore. Non ha mai girato con lr10 su 8 FPGA.
- **NON verificato:** il ciclo di lr10 con meno di 14 stadi (è la prima prova); che 324 core stiano in una FPGA; i 250 MHz; qual è il percorso che oggi ferma il core a 229,9 MHz; i ritardi veri fra 8 FPGA; di quanto possono arrivare tardi i dati su lr10; il guadagno delle istruzioni ricche con un compilatore vero.
- **Calcoli:** `lab/rtl-fpga/lavori-lanciabili/road/`: `road.py`, rifatto da capo in `road.awk`. `compare_road.sh` controlla che siano uguali, anche muovendo 50 ingressi del 3%, uno alla volta. Questo prova che i conti sono giusti, non che il modello lo sia.

## 1. Dove vanno i cicli oggi
lr10, 324 core per FPGA, un tentativo del compilatore, scambio con la stima più vecchia (2.288 cicli). A 250 MHz per 5,5× servono al massimo **2.277** cicli. Con questi numeri oggi sono **3.717**.

| Voce | Cicli | Parte | Quanto può scendere |
| --- | --- | --- | --- |
| Lavoro medio di un core | 1.563 | 42% | circa −13-15% con istruzioni più ricche |
| Core più pieno, oltre la media (contiene anche qualche attesa) | 354 | 10% | in parte, con più tentativi (non misurato da solo) |
| Attesa dei risultati | 945 | 25% | **dal 17 al 75%** con meno stadi (6 core); è la voce meno certa. Con più tentativi l'attesa è già più bassa, circa 700, e la percentuale si applica a quella |
| Ricezione | 69 | 2% | niente |
| Scambio fra FPGA non nascosto | 787 | 21% | **in gran parte**, se i dati partono prima. Con la stima più nuova (1.636-1.919 cicli) è già molto meno |

Con lo scambio gratis restano 2.931 cicli, cioè 4,27×. Su lr10 senza memoria e con sei tentativi circa 2.617, cioè 4,79×. Da soli, quindi, né lo scambio né i tentativi bastano.

## 2. I cambi possibili, uno per uno
"Calcolo" vuol dire: a 250 MHz, come se lo scambio fosse tutto nascosto. Il punto di partenza da confrontare è 4,79×. I giorni sono STIMATI da me, senza una misura dietro.

| Cambio | Primo modo | Secondo modo | Prova gratis più piccola | Giorni | Rischio |
| --- | --- | --- | --- | --- | --- |
| **Da 14 a 5 stadi** | compilatore vero, 6 core su 8 FPGA: ciclo da 2.551 a 2.414 (−5%). Portato su lr10: **4,95×** | stesso chip in una FPGA, 160 core: da 3.756 a 2.441 (−35%). Portato su lr10: **5,92×** | lr10 con `--L 5` e `--L 7` | 1, più 2-4 per il clock | medio: i due modi sono lontani |
| **Istruzioni più ricche** (spostare e tagliare bit dentro la stessa istruzione) | istruzioni −14% su tutto il chip a 6 core (contando invii e copie), da −15 a −18% su due suoi ottavi. È un conto, non un compilatore, e il suo controllo ha visto 10-15 guasti messi apposta su 20 | core più pieno −13%. Da sole: 5,23×. Con 5 stadi: **5,50-6,74×** | compilare lr10 con il formato nuovo, solo nel modello | 8-12 per modello e compilatore; contratto, circuito e sue prove **non stimati** | medio: cambia il formato, e il passo in più cade nello stadio più lento del core |
| **Scadenze** (i dati che non servono subito possono arrivare dopo l'inizio del ciclo) | ogni ciclo di ritardo permesso ne toglie uno allo scambio (`../isa-v4/ISA-v4.md` §5.4) | servono 335 cicli per stare a 5,5× nel caso peggiore dello scambio. Se lo scambio costa 2.288 cicli non bastano mai: da solo, con 5 di attesa, fa 2.293 su 2.277 | contare nel calendario di lr10 quando serve ogni dato ricevuto: il programma va adattato, oggi ha 14 stadi fissi | 1-2 per la misura; il resto è già dentro A3 | medio: su lr10 non è misurato |
| **Corsia veloce** (pochi core con attesa corta) | lr10, 315 core: 2.200, cioè **5,56×**; con istruzioni ricche circa 6,3× | 6 core su 8 FPGA con lo scambio: il ciclo più lungo da 4.598 a 3.501, ma con un programma che tratta male lo scambio (§3) | calendario di lr10 con la corsia e lo scambio | 8, più la parte per otto FPGA, mai stimata | medio-alto: circuito nuovo, 17-22 core in meno, su lr10 mai provata con lo scambio |
| Clock, da 229,9 a 250 MHz | +9% sul calcolo | +4% sul conto dello scambio, perché il viaggio dei dati non accelera | sintesi gratuita con il lavoro diviso su due stadi | 2-4 solo per il core | alto: anche raccolta e consegna (232,9) e porta dell'host (230,5) sono vicine al limite. Sopra 250 il generatore di clock di oggi non va |
| Più core, 354 invece di 324 | lavoro per core −8% | conto con 5 stadi e istruzioni ricche: +7-8% | nessuna gratis | dentro la sintesi | alto: 324 core non sono ancora provati |
| Scambio più veloce | da 3.717 a 2.931 al massimo | §3 | la corsa breve su FPGA vera | già in corso | medio: i ritardi veri fra 8 FPGA non si conoscono |
| Due cicli del chip in volo | toglie l'obbligo di mandare presto i dati, **non** lo scambio (`../isa-v4/ISA-v4.md` §9) | a 14 stadi non basta da sola; lo studio `../sovrapposizione/` vale per cicli di 25 µs, qui sono 9 | misurare su lr10 il cammino più lungo da un dato ricevuto a uno mandato | circa 14 | alto: serve una seconda copia dello stato, costo non misurato |
| Tenere ferme le parti che non cambiano | 1,08-1,44× su chip piccoli (`../esecuzione-selettiva/`) | circa 1,10× contando il risveglio (`../idee-fable/`) | contare su lr10 quante parti stanno ferme | non stimati | alto: con un calendario fisso il guadagno si perde in fretta |

**Perché meno stadi non rallenta il core.** Lo studio del 18/12 (`../luce-giro4/RISULTATO.md` §3) aveva già misurato che l'attesa corta dimezza il ciclo sui chip in una FPGA. La mise da parte perché "un core con meno stadi gira più piano". È vero in generale, ma non per il circuito che abbiamo scritto dopo: lì tutto il calcolo sta in uno stadio solo, e gli stadi dal quarto in poi sono solo ritardo (letto in `core-v4/rtl/fnx4_core.sv`). La sintesi gratuita dà il percorso più lento a 5,0 ns con 14 stadi e 4,7 con 7 e con 5. Il circuito ha già passato le sue prove con 3, 4, 7 e 14 stadi su griglie piccole; con 5 stadi ci sono solo due programmi piccoli, e le griglie grandi sono provate solo a 14.

**Che cosa resta aperto su questo punto.** Gli stadi vuoti possono anche servire a Vivado per i fili lunghi, con la FPGA piena. Lo dice solo la sintesi vera. E per le istruzioni ricche uno stadio in più serve: per questo si prova anche 7, che con core pieni come quelli di lr10 allunga il calcolo solo dell'1-2% rispetto a 5, ma fa partire l'ultimo dato dal 6 al 29% più tardi.

## 3. Come si sommano davvero
Non si sommano. Il ciclo dura quanto **il più lento** fra due conti: il calcolo, e la strada "ultimo dato spedito, viaggio, uso dentro l'altra FPGA".

- **Il viaggio non accelera con il clock:** circa 4,9 µs dei 9,1 disponibili, STIMATI per 8 FPGA.
- **Con meno stadi l'ultimo dato parte prima.** Sul chip a 6 core l'ultimo invio scende fra il 27 e il 57%. Portato su lr10: da 940 a 408-688. È il compilatore vero. Il programma della corsia, più semplice, dà meno: su tre FPGA su otto non scende affatto. Se su lr10 restasse a 940, il caso peggiore sarebbe 4,4×, sotto il 4,7 della tabella.
- **Meno stadi o corsia?** Con lo stesso programma di calendario la corsia rende di più, sul chip a 6 core (MISURATO):

| Ciclo più lungo | 14 stadi | 5 stadi | Corsia, 14 stadi | Corsia, 5 stadi |
| --- | --- | --- | --- | --- |
| Programma della corsia: 1 FPGA, 160 core | 3.756 | 2.441 | 2.225 | non provato |
| Programma della corsia: 1 FPGA, 324 core | 4.103 | 1.915 | 1.664 | non provato |
| Programma della corsia: 8 FPGA, 24 core ciascuna, scambio 1.933 | 4.598 | 4.351 | 3.501 | 3.215 |
| **Compilatore vero**: 8 FPGA, 24 core ciascuna, scambio 1.919 | 3.607 | **3.150** | non esiste ancora | non esiste ancora |

- **Quindi non è provato quale delle due vinca con lo scambio.** Il compilatore vero, che fa partire prima i dati urgenti, con i soli 5 stadi batte già la corsia fatta con il programma più semplice. E con 24 core per FPGA la corsia pesa molto di più che con 315.
- **Si parte dai meno stadi** perché si provano subito e il circuito c'è già. Le istruzioni ricche e la corsia chiedono tutte e due circuito nuovo; la corsia ha già contratto e compilatore per una FPGA.
- **Più core servono solo se l'attesa è corta:** sul chip a 6 core, passando da 160 a 324, a 14 stadi si va più piano (3.756 → 4.103), a 5 stadi più veloci (2.441 → 1.915).

| Velocità a 250 MHz | Peggiore | Migliore, dentro la zona provata | Migliore |
| --- | --- | --- | --- |
| Oggi, 14 stadi, sei tentativi | 4,06 | 4,76 | 4,76 |
| 5 stadi | 4,20 | 5,58 | 5,89 |
| 7 stadi e istruzioni ricche | 4,61 | 5,57 | 5,78 |
| **5 stadi e istruzioni ricche** | **4,67** | **5,58** | **6,11** |
| Corsia | 4,72 | 5,53 | 5,53 |
| Corsia e istruzioni ricche | 4,94 | 5,58 | 6,24 |

- **Peggiore:** l'attesa scende solo del 17%, le parole ricevute allungano il programma del 7%, dentro l'altra FPGA servono 693 cicli. **Migliore:** 75%, 2,4% e 410 cicli. **L'estremo basso è più probabile:** in lr10 l'attesa pesa il 38% del core più pieno, vicino al 29% del chip a 6 core su otto FPGA (dove è scesa solo del 17%) e lontano dall'87% di quello su una FPGA.
- **"Dentro la zona provata":** nel circuito l'ultimo dato non è mai stato fatto partire prima del ciclo 614. Il 6,11 lo fa partire al 408: per questo è meno sicuro. Fermandosi al 614 servono circa 242 MHz per 5,5×.
- **Due aiuti che non sono nel conto:** le scadenze, e il fatto che con le istruzioni ricche i dati partono dal 7 al 22% prima (chip a 6 core, 14 stadi). Tutti e due abbassano solo il conto dello scambio, che è il freno quasi in ogni caso migliore.
- **Restando a 14 stadi** il conto dello scambio si ferma a 4,8× a 250 MHz. Scadenze e istruzioni ricche lo alzerebbero anche lì, ma il calcolo resterebbe a 5,2× al massimo: serve accorciare l'attesa in ogni caso.

## 4. Chip più grandi di lr10
**No, non sono la strada.** Il rapporto resta più o meno lo stesso, e può anche scendere.

- **Quanto rallenta Verilator (RIPORTATO, Parendi, tab. 3, `lab/rtl-fpga/dati/parendi_tab3.csv`):** da 33 a 97 core passa da 17,86 a 9,27 kHz: quando il chip cresce di 3 volte, rallenta di 1,9. Non ho trovato nel repository misure di chip più grandi di lr10.
- **Quanto ci sta:** contando le istruzioni, il più grande che entra in otto FPGA è circa **2,1 volte lr10** (2,5 con le istruzioni ricche). Registri e memorie potrebbero fermarlo prima: non contati.
- **Contro lo stesso server:**

| Chip | Noi rallentiamo di | Verilator di | Il nostro rapporto si moltiplica per |
| --- | --- | --- | --- |
| 1,5 volte lr10 | 1,37-1,43 | 1,28-1,50 | 0,89-1,10 |
| 2,1 volte lr10 | 1,83-1,99 | 1,59-2,14 | 0,80-1,17 |

- **La cache:** non ho misurato quando un chip esce dalla cache del server (256 MB). Se succede sotto le 2,1 volte, Verilator può rallentare più di così e il rapporto migliorare: è un aiuto possibile, non una base per il piano.
- Il conto guarda solo il nostro calcolo e suppone che le attese non crescano con il chip: è a nostro favore.

## 5. Il confronto contro VCS
**Contro VCS non cambia niente, cambia il conto con UVM.**

- Le nostre stime di VCS non partono dal Verilator a 64 thread: vengono dai tempi pubblici di OpenTitan (276-425 cicli al secondo, con banco e copertura) e da confronti pubblicati con Verilator a un thread. **Quei rapporti non vanno moltiplicati per 19,96.** Un numero di VCS su lr10 non c'è.
- **Il traguardo "4× il miglior Verilator, banco UVM compreso" diventa più stretto.** Un ciclo di Verilator ora dura 50 µs e non 108, quindi il tempo speso in UVM pesa il doppio. Con il motore a 5,5×, UVM può costare **al massimo 2,6 µs per ciclo** (prima 5,6). L'orologio ne ha misurati 1,8: con 22 agenti passa, di poco (4,1× nel caso peggiore). Con la regola prudente del piano non passa (2,3× nel caso peggiore). **Sotto 5,2× il motore non regge il 4× nemmeno con la misura dell'orologio.** Rifatto con i due programmi del lavoro sui pacchetti (`road/uvm_again.sh`).

## 6. Quali lavori servono ancora
Nessun file di questi lavori è stato toccato.

| Lavoro | Serve? | Che cosa cambia |
| --- | --- | --- |
| Formato v4 (A3) | **Sì** | il numero di stadi deve restare un parametro, e le scadenze diventano una parte importante. Prima di chiudere il formato si decide sulle istruzioni ricche: dopo costerebbe rifarlo |
| 324 core con meno memoria | **Sì, più di prima** | con l'attesa corta i core in più servono davvero |
| Sintesi a 324 core (circa 8 €, massimo 17), già sospesa | **Sì, ma dopo la prima prova** | farla con 5-7 stadi e chiedendo 250 MHz, non 14 e 210. I comandi di lancio oggi non passano il numero di stadi: va aggiunto. Fatta oggi andrebbe probabilmente rifatta |
| Scambio su FPGA vera, e kit della corsa breve AWS | **Sì, il più utile dei lavori in corso** | misura il freno del §3. La corsa breve usa una FPGA: non dice il ritardo fra otto |
| Circuito piccolo per una FPGA | **Sì** | va bene a 14 stadi: prova il funzionamento, non la velocità |
| Traduttore | **Sì** | niente |
| UVM (registri, pacchetti attaccati al motore, banco di riferimento) | **Sì** | il limite è 2,6 µs per ciclo: i pacchetti attaccati al motore diventano la misura che decide il 4× |
| Corsia veloce | **Non ancora** | la tabella di marcia (§6) chiede di deciderla prima della sintesi di lr10, se manca poco al 5,5×. Si decide dopo la prima prova. Il passo che manca è il suo compilatore per otto FPGA (C5b in `../PIANO-v4.md`) |
| Le 30 sintesi per lr10 su otto FPGA | **Non ancora** | la regola c'è già: sotto 5,5× sulla carta non partono. Conviene avere prima il ritardo misurato fra le FPGA |

## 7. La strada consigliata, passo per passo
1. **Prima prova** (gratis, 1-2 giorni): qui sotto.
2. **Istruzioni ricche** nel modello e nel compilatore, prima di chiudere A3 (gratis, 8-12 giorni STIMATI, più contratto e circuito, non stimati).
3. **Clock a 250:** prima serve sapere qual è il percorso lento vero, con il file intero della sintesi del 24/12, che è sul computer di Mirco (0 €). Se è quello che indica la sintesi gratuita, si divide il lavoro del core su due stadi (2-4 giorni). Raccolta, consegna e porta dell'host vanno guardate insieme: i loro giorni non sono stimati.
4. **Scambio:** scadenze dentro A3, e nel conto i ritardi misurati sulla FPGA vera.

**Se i meno stadi non bastano:** la corsia, decisa prima della sintesi di lr10, dopo aver misurato le scadenze se il problema è l'ultimo dato. **Se è lo scambio vero a costare 2.288 cicli:** va accorciato lui, e finché non succede la strada non arriva a 5,5×.

**Il calendario.** Le date della tabella di marcia sono sospese e qui non ne scrivo di nuove. I passi 2 e 3 sono almeno 10-16 giorni in fila, più il circuito delle istruzioni ricche. La corsia ne aggiunge almeno 8, più il compilatore per otto FPGA. Prima della misura di oggi il lancio era previsto il 07/03, 40 giorni prima del limite del 16/04, o il 15/04 con intoppi: nel secondo caso questi giorni **non ci stanno**, se non si fanno insieme ad altri lavori.

### La prima prova
- **Che cosa:** lr10 con memoria, 324 core, 8 FPGA, compilatore vero, a 14, 7 e 5 stadi, sei tentativi ciascuno, con lo scambio a **1.919 cicli** (la stessa corsa calcola anche il ciclo senza scambio). Un tentativo dura circa 30 minuti: in parallelo su GitHub Actions, se la memoria basta (qui il picco della macchina è stato 10,4 GB).
- **Da preparare prima:** `real_compiler.sh` fa due tentativi e va portato a sei; con 16 GB conviene usare 2 processi e non 4; se si divide fra più macchine, tutte devono partire dalla stessa divisione del chip.
- **Insieme, gratis:** le prove del circuito con 5 stadi, anche su una griglia grande.
- **A che cosa servono i tre casi:** 14 dà il punto di partenza, che con la memoria e sei tentativi oggi manca. Si decide sul 5. Il 7 si scrive accanto, perché le istruzioni ricche possono volere uno stadio in più.
- **I due numeri si leggono nello stesso programma,** quello con lo scambio. Il ciclo senza scambio serve da controllo quando il primo è troppo lungo.
- **Se le due letture danno esiti diversi** vale la più severa.

| Che cosa si legge | A 250 MHz: **decide questa colonna** | Se il clock resta 229,9 | Che cosa si fa |
| --- | --- | --- | --- |
| Ciclo (VCPL) | fino a 2.224 | fino a 2.045 | il calcolo basta anche senza istruzioni ricche |
| | da 2.225 a 2.424 | da 2.046 a 2.245 | si continua con le istruzioni ricche |
| | da 2.425 a 2.524 | da 2.246 a 2.345 | **non deciso** (la soglia è 2.474): si continua, e si rifà il conto con le istruzioni ricche |
| | **oltre 2.524** | **oltre 2.345** | se il ciclo senza scambio è fino a 2.474, **non deciso**: si cerca un programma più corto fra quelli già calcolati. **Altrimenti si prepara la corsia** |
| Ultimo dato | fino a 353 | fino a 269 | lo scambio basta, se è come nella stima nuova |
| | da 354 a 700 circa | da 270 a 610 circa | **non deciso:** si continua, e decidono le scadenze e il ritardo vero |
| | **oltre 700 circa** | **oltre 610 circa** | **prima si misurano le scadenze.** Se l'invio meno il ritardo permesso resta sopra 700, **si prepara la corsia** |

- **Che cosa mi aspetto, scritto prima** (stima da lr10 senza memoria): ciclo a 5 stadi fra 2.065 e 2.472, più probabile in alto; ultimo dato fra 408 e 688. Il ciclo previsto non conta il prezzo degli invii anticipati, che su lr10 è fra lo 0,6 e il 13%: quindi il ciclo letto può stare fra circa 2.080 e 2.790. Anche l'ultimo dato può superare 700: il 408-688 parte da un programma fatto per lo scambio a 2.288. Un esito "oltre" non sarebbe una sorpresa.
- **Nel caso "non deciso"** la strada continua con i passi gratis: istruzioni ricche e misura delle scadenze. Il ritardo vero arriva dalle FPGA: la corsa breve lo dà su una, quello fra otto aspetta la quota AWS. **La corsia la decide Mirco, prima della sintesi di lr10**, con quei numeri.
- **Le soglie del ciclo** contano le parole ricevute al 2,4%. Se fossero il 7% scenderebbero di circa 100.
- **Le scadenze contano lotto per lotto:** di ogni lotto si prende l'invio meno il ritardo permesso, e vale il più alto.
- **Il 700** è il limite di 636 (410 cicli dentro l'altra FPGA) alzato del 10% che le istruzioni ricche tolgono alla FPGA che manda più tardi. Con la FPGA che ci guadagna di più sarebbe 820.
- **La corsia si giudica con la regola già scritta** (C5b): stesso programma con e senza corsia, almeno il 5% di velocità in più come mediana di 3 semi, e più veloce in tutti e tre; se non decide, altri 3 semi. Se non passa con il programma di oggi non è bocciata: quel programma non sa mandare presto i dati.

## 8. Che cosa decide Mirco
**Una domanda: parte la prima prova su lr10 con meno stadi?** Costa 0 € e 1-2 giorni. **Consiglio: sì.** Fino al risultato conviene tenere ferma la sintesi a 324 core: con 14 stadi andrebbe probabilmente rifatta.

## Revisioni
gstack: `gstack/28-plan-ceo-eng-review-strada-5.5x.md`. Revisori esterni, uno nuovo a ogni giro (`gstack/29-revisore-esterno-strada-5.5x.md`), critici / alti / medi / bassi: 0/4/5/4, 0/3/7/7, 0/2/6/4, **0/0/6/4**, **0/0/3/5**. Corretti tutti.
