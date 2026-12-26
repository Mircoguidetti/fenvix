# Prova su chip diversi, prima di vendere (24/12/2026, seconda versione)

**Date rifatte il 26/12.** Il circuito della corsia è partito con il sì di Mirco. Le date valgono se il controllo di gennaio sul 5,5× passa (`TABELLA-DI-MARCIA.md`, in cima). Quelle dei primi 25 chip aspettano solo il traduttore, in un altro account.

**La condizione di Mirco (24/12):** si vende solo dopo aver fatto girare il prodotto su tanti chip diversi, trovato dove sbaglia, corretto, e rifatto finché gli errori sono quasi zero: "ce ne possono essere 1 o 2".
**Cambiata lo stesso giorno, con il suo "va bene":** prima solo 25 chip; gli altri dopo il controllo di gennaio sul 5,5×; esame e FPGA solo dopo il 5,5× misurato. Pochi chip piccoli, più medi e grandi, soprattutto nell'esame. Il file ha ancora il nome di prima per non rompere i collegamenti.

**È un piano. Finora è fatto solo il passo C0.** I numeri qui sotto sono decisi da Claude, da rivedere.

## In breve
- **210 chip invece di 400:** 150 per trovare e correggere gli errori, 60 per l'esame. Più 60 di riserva se l'esame va male.
- **Si parte da 25.** Dicono presto se i chip veri funzionano o se se ne ferma uno su tre.
- **Si vende solo se** nell'esame, su 60 chip mai visti (48 medi e 12 grandi, nessuno piccolo), ci sono **zero risultati sbagliati** e **al massimo 1 chip che si ferma**. Quello si corregge prima di vendere.
- **Le date:** prodotto pronto il 9 marzo se l'esame passa al primo colpo, il 20 aprile con intoppi e se passa al secondo (STIMATO). Quanto è probabile che passi oggi non lo sa nessuno.
- **Costo:** gratis fino a metà febbraio. Poi le FPGA: circa 246 €, 369 € con un secondo esame, tetto 591 € (STIMATO).
- **Il punto debole:** i chip grandi pubblici sono pochi. Al 25/12 ne contiamo 29 e per due esami ne servono 28: bastano di poco, e solo se girano tutti in Verilator e stanno nelle FPGA. Altri se ne dovrebbero trovare su GitHub (proposta sotto).

## Aggiornamento del 24/12: passo C0 (MISURATO)
Dettagli in `lab/rtl-fpga/chip-campaign/README.md`. Quattordici giri di revisione, gli ultimi "puliti".
- **I primi 25 sono pronti in Verilator** (3 piccoli, 18 medi, 4 grandi), con il programma che li lancia e quello che confronta due corse. C1 può partire appena il traduttore è pulito.
- **I grandi: 29, ne servono 28 più 4 di scorta** (25/12). 24 li abbiamo contati noi, 5 hanno solo la taglia pubblicata. Ne mancano 3 per la scorta. Caliptra resta senza numero: la misura non finisce in 5 ore.
- **I medi: probabilmente bastano** (25/12). Con i due elenchi di prima ce ne aspettavamo meno di 80, e ne servono 222. La fonte nuova, i progetti pubblici su GitHub con almeno 20 stelle, ne ha circa 204 (fra 123 e 315, STIMATO da 240 presi a sorte).

## Proposta del 25/12: dove prendere i chip che mancano
Decisa da Claude, da rivedere. È gratis e **non cambia i numeri del piano**: 150 di lavoro, 60 di esame, 60 di riserva.

1. **I medi si prendono da GitHub e da OpenCores.** Ne servono altri 204, più fino a 120 di scorta. Ce ne aspettiamo circa 275: bastano per il lavoro e gli esami, non per tutta la scorta. Nel caso peggiore sono circa 160 e ne mancano una cinquantina.
2. **L'esame si fa più severo:** i 48 medi dell'esame e i 52 della riserva devono avere almeno 10.000 celle di **logica vera**, senza contare le memorie, neanche quelle scritte come registri. Senza questa regola quasi metà sarebbe media solo grazie alle memorie. Ne servono 100 e ce ne aspettiamo circa 160 (113 da GitHub e 49 da OpenCores); nel caso peggiore 75.
3. **Al massimo un quarto dei medi, in ognuno dei due esami, può essere un processore piccolo,** cioè con meno di 30.000 celle di logica. Su GitHub sono tanti e si somigliano: un esame pieno di quelli direbbe poco sui chip dei clienti. E al massimo 5 chip con la stessa funzione, processori esclusi: in OpenCores 4 dei 7 trovati sono cifratori AES.
4. **I 3 grandi di scorta** escono dalla stessa misura: su GitHub ne aspettiamo circa 36 nuovi, ma nel caso peggiore solo 3.
5. **Se non bastano,** in quest'ordine: si guardano i 2.413 progetti con 10-19 stelle; si riduce la scorta; si riduce il lavoro. L'esame non si tocca. Se i 100 dell'esame non ci sono neanche così, decide Mirco.
6. **Quando:** con il passo CL, quindi solo se il controllo di gennaio sul 5,5× passa. **Prima** si preparano in Verilator i 18 già trovati: dice quanti se ne perdono, e costa poco. Poi si misurano gli altri 2.480 di GitHub e i 715 di OpenCores mai guardati, circa 6 ore sulle macchine gratuite (STIMATO dalla corsa dei 240, 27 minuti con 12 macchine). Circa 700 vanno poi guardati uno per uno, per dire se sono progetti interi: questo tempo non è stimato.

**Che cosa può ancora andare male:** un chip della taglia giusta può non girare in Verilator, muoversi troppo poco, o non stare nelle 8 FPGA. Quanti se ne perdono così non lo sappiamo: è l'incertezza più grande, anche per i 9 grandi nuovi, che non hanno mai girato. Nei primi 25 ne abbiamo sostituiti 4 su 18 medi, tutti per la taglia.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** cosa abbiamo già provato; date, costi e percentuali rifatti in due modi (`lab/rtl-fpga/tabella-di-marcia/`, `campaign.py` e `campaign.awk`, `calendar.py` e `calendar.awk`); che esistono elenchi pubblici con questi chip (fonti sotto).
- **NON verificato:** quanti si compilano con Verilator e quanti stanno nelle 8 FPGA; la taglia dei chip senza un numero qui sotto (quelle pubblicate vengono da un altro studio, C0 le rifà); quanti errori troveremo; quanto ci vuole a correggerli. È l'incertezza più grande: il traduttore ha già fatto 11 giri di revisione e l'undicesimo ha trovato ancora 5 errori critici.

## Da dove partiamo (MISURATO)
| Cosa | Quanto |
| --- | --- |
| Chip interi passati dal traduttore nuovo | **1** (PicoRV32). Altri 22 sono scelti e mai provati |
| Pezzi di chip scritti da altri, confrontati con Verilator (corsa 4) | circa 11.700 uguali, 0 sbagliati |
| Circuiti a caso (corsa 4) | 90.408, **1 sbagliato** |
| Banchi UVM pubblici provati | 3, uno solo passa il convertitore |

L'obiettivo già scritto per i 22 era farne passare almeno 15: vuol dire aspettarsi all'inizio circa un chip su tre che si ferma.

## Quali chip
Conta come chip un progetto intero con una sua funzione. Non contano un pezzo, una copia con altri parametri, o lo stesso progetto con più core.

| Gruppo | Primi 25 | Lavoro (150, con i primi 25) | Esame (60) | Riserva (60) |
| --- | --- | --- | --- | --- |
| Piccoli, sotto 10.000 celle | 3 | 20 | **0** | 0 |
| Medi, da 10.000 a 150.000 celle | 18 | 122 | 48 | 52 |
| Grandi, oltre 150.000 celle | 4 | 8 | **12** | 8 |
| *di questi, con un banco UVM* | 0 | 10 | 10 | 5 |

- Le celle si contano con Yosys 0.60, gratis: `synth -top`, poi `stat`, uguale per tutti. Un revisore ha misurato così 10 chip: con la soglia a 20.000 celle che avevo scritto prima, 6 erano piccoli. L'ho messa a 10.000 **prima** di provare qualsiasi chip con il nostro prodotto, e ora non si cambia più.
- **Perché così:** un chip piccolo si prova in minuti e fa vedere subito un errore di traduzione, ma non somiglia a quello di un cliente. I grandi fanno vedere gli errori di memoria e di scambio fra FPGA. Un grande su cinque nell'esame è quanto ci permettono oggi i chip pubblici; se ne troviamo di più, i posti in più vanno all'esame.
- **Test lunghi:** nell'esame ogni chip grande gira 20 minuti su otto FPGA. Su un chip come lr10, a 5,5×, sono circa 2 ore di Verilator. Su un grande più piccolo il vantaggio è minore, quindi sono meno ore: si scrive quanti cicli ha coperto ognuno. Il test UVM da 8 ore resta nella tappa 7.
- Fra tutti i 210: almeno 60 con reset asincrono, 40 con più clock, 70 in SystemVerilog, 25 con memorie riempite da file, 20 generati da Chisel. Al massimo 5 dello stesso autore.

**Ci sono abbastanza chip?**
- **Medi: probabilmente sì** (25/12, proposta in cima). Quello che segue era scritto prima di misurare. Ne servono 222, e fino a 120 di scorta. Dei 10 misurati, 9 sono medi, ma li avevamo scelti noi. C0 ne misura 40 presi a caso dagli elenchi; se non bastano si riduce prima la scorta, poi il lavoro, mai l'esame. Uno studio ha usato 247 progetti Verilog e SystemVerilog e 48 Chisel ([MHRC-Bench](https://arxiv.org/html/2601.03708v1)); Open MPW di Google ne ha circa 250 ([Google](https://opensource.googleblog.com/2022/05/Build+Open+Silicon+with+Google.html)).
- **Grandi: al 25/12 sono 29, ne servono 28 più 4 di scorta** (in cima). Quello che segue era scritto prima di misurare. Ne servono 20 fino al primo esame e 28 con la riserva. Ho 31 nomi. Dal 24/12 OpenTitan serve come misura (`../opentitan/PIANO.md`): occupa uno degli 8 posti di lavoro e non può stare in un esame. Restano 30 nomi per gli altri 27 posti:
  - 9 con la taglia pubblicata: Snitch (1,5 milioni di celle), Gemmini, NVDLA (500.000, solo alcune parti), BlackParrot, Nyuzi, Eyeriss v2, una rete neurale di NNgen, Coral NPU, Vortex ([HighTide](https://arxiv.org/pdf/2606.04126));
  - 22 da misurare: Rocket a 64 core (nostro), CVA6, OpenPiton, OpenTitan, Caliptra, Ara, VeeR, bsg_manycore, ESP, HERO, PULPissimo, X-HEEP, VeriGPU, vroom, garnet, VTA, openwifi, XiangShan ([elenco](https://github.com/apsarras/awesome-opensource-hardware)); BOOM, MemPool, OpenC910 e Tenstorrent, che in quell'elenco non ci sono. lr10 non conta: è un Rocket con più core;
  - XiangShan forse non ci sta: ha 6,2 milioni di nodi ([GSIM](https://arxiv.org/html/2508.02236v1)) e noi ne reggiamo circa 5-6 milioni. Altri cadranno.
- **C0 li misura tutti.** Poi ne cerca altri: ne servono almeno 32, cioè i 28 più 4 di scorta, perché qualcuno si muoverà troppo poco per contare. Il 24/12, con 31 nomi, non ci eravamo; il 25/12 ne mancano 3 di scorta. Quanti bit si muovono si controlla in Verilator prima dell'esame. Si riempie prima l'esame, poi la riserva. Se la riserva ne ha meno di 8, o l'esame meno di 12, **decide Mirco prima di aprire l'esame**. Non si abbassa la regola di nascosto.
- **UVM: 25 banchi.** Quelli pubblici sono pochi: conto 10 trovati (mezza giornata l'uno) e 15 scritti da noi per chip medi (un giorno e mezzo l'uno), e si dichiara quali sono nostri. Ne è già passato 1 su 3. Se costano il doppio ci vogliono circa altri 14 giorni con due thread, e c'è posto per circa 35 senza spostare il lancio.

I file degli altri non entrano nel nostro ramo: solo nome, indirizzo ed esito.

**I primi 25:**
- 3 piccoli: SERV, I2C, rete Ethernet (952 celle, ma con due clock);
- 11 medi già scelti per il traduttore: sette processori (ultraembedded, biRISC-V, DarkRISCV, tinyriscv, FemtoRV32, ZipCPU, Ibex), CV32E40P, AES, SHA-256, DMA AXI. Otto sono misurati, fra 10.136 e 56.797 celle; ZipCPU, Ibex e CV32E40P no. Se uno è sotto la soglia si sostituisce;
- 7 medi nuovi, da scegliere con la lista: per esempio LitePCIe, Ternip e LiteDRAM (taglia pubblicata), più altri quattro;
- 4 grandi: Rocket a 64 core e Gemmini, che abbiamo già, più Snitch e BlackParrot.

Gli altri 8 dei 22 (tre FIFO e una quarta a due versi, switch, arbitro, crossbar, UART) sono pezzi, o doppi, o troppo piccoli: restano nella prova del traduttore, ma qui non contano.

**Regole per non barare:**
- ogni lista si scrive e si salva **prima** di provare i suoi chip: quella dei 25 subito, quella degli altri 245 più 120 di scorta dopo il controllo di gennaio;
- entra solo un chip che gira in Verilator e che sta nelle 8 FPGA secondo una misura scritta prima. Chi non ci sta si conta a parte e si dichiara al cliente come limite;
- esame e riserva si estraggono a sorte dentro ogni gruppo, e passano solo da Verilator e da Yosys. Il nostro prodotto li vede il giorno dell'esame. Nessun progetto già visto nel lavoro ci può entrare.

## Come si conta un errore
Ogni chip gira in Verilator e da noi con gli stessi ingressi: il suo banco di prova o il suo programma, e in più ingressi a caso, 3 volte, almeno 2.000 cicli. **Il reset segue la regola già scritta per i 22** (`PIANO-v1-due-lettori.md` §5.3): in una delle tre volte parte spento, perché un reset acceso dall'inizio nasconde i valori iniziali sbagliati. **Sui grandi il modello gratis è troppo lento** per un programma intero (circa 4 cicli al secondo su 64 core): lì si fanno i primi cicli dal reset e alcune finestre più avanti, e il programma lungo gira solo sulla FPGA. Si confrontano uscite, registri e memorie a ogni ciclo; nelle corse lunghe le uscite a ogni ciclo e lo stato intero alla fine. Con UVM si confrontano anche esito, errori e copertura del banco.

| Esito | Cos'è | Quanti sono ammessi nell'esame |
| --- | --- | --- |
| **Sbagliato** | da noi un valore è diverso da Verilator e il prodotto non lo dice | **zero, sempre** |
| **Fermo** | gira in Verilator ma da noi no: rifiutato, bloccato, o troppo lento da preparare (oltre 30 minuti, 3 ore per i grandi: lr10 ha preso 68 minuti, MISURATO) | al massimo 1, da correggere prima di vendere |
| **Uguale** | tutto uguale, e almeno metà dei bit si è mossa | tutti gli altri |
| **Poco provato** | tutto uguale, ma si è mossa meno di metà dei bit | non conta: si danno ingressi migliori o si prende il chip dopo |
| **Non si può dire** | Verilator stesso dà due risposte | non conta: si elenca e si prende il chip dopo |

L'esame vale solo con **60 chip con un esito vero** (uguale, sbagliato o fermo), di cui 12 grandi e 10 con UVM (nel secondo 8 e 5). Un errore si corregge **alla causa**, non per quel chip. Poi si rifanno tutti i chip già passati.

## I passi
| Passo | Fine (STIMATO), con intoppi | Che cosa deve essere vero prima |
| --- | --- | --- |
| **C0.** Regole, taglia di tutti i grandi, i primi 25 pronti in Verilator, programma che li lancia | **fatto il 25/12** | – |
| **C1. I primi 25** dal traduttore al modello, con le correzioni | **06/01, 14/01** (gli esiti della prima corsa qualche giorno prima) | traduttore pulito (30/12, 04/01), in un altro account |
| **Controllo di gennaio sul 5,5×** (tappa 4: sintesi alla taglia di lr10) | 07/01, 16/01 | se dice no **ci si ferma qui** e si lavora solo su quello |
| **CL.** Lista degli altri 245, più 120 di scorta | 10/01, 20/01 | controllo di gennaio passato e C1 finito |
| **CP, CQ.** Preparare gli altri 125 di lavoro, poi i 120 di esame e riserva (solo Verilator) | 21/01, 07/02 | CL |
| **C2.** Chip 26-100, anche dal compilatore e dal modello del motore | 22/01, 14/02 | memorie riempite da file (03/01, o 10/01) nei file veri; le memorie più grandi di 64 KiB ci sono dal 25/12 |
| **CG. Chip 101-150 e cancello:** l'esame si apre solo se questi 50, **alla prima corsa**, danno 0 sbagliati e al massimo 1 fermo. Se no altri 50 nuovi, dalla scorta | 27/01, 05/03 | C2 |
| **CU, CV.** Prima la lista dei banchi UVM, poi 10 di lavoro, poi 15 messi via per esame e riserva | 21/01, 19/02 | controllo di gennaio passato |
| **C4.** I 150 sulla FPGA vera. I loro 10 banchi UVM ci girano subito dopo, durante la tappa 7 | 18/02, 26/03 | **5,5× misurato e rivisto** (15/02, 18/03), programma host che carica le memorie da file e quelle grandi, e sì ai soldi |
| **C5. Esame** | **02/03, 12/04** | C4, CG, CV e la tappa 7 |

I 4 grandi che restano nel lavoro vanno tutti nel cancello CG. Sono pochi: **il cancello dice molto sui medi e poco sui grandi.**
Fino a CV tutto è gratis, sul modello.

**Che cosa decidiamo dopo i primi 25:**
- 0 sbagliati e fino a 12 fermi: è quello che può succedere se se ne ferma uno su tre (circa 8). Si correggono e si va avanti;
- anche 1 solo sbagliato: si trova la causa prima di ogni altro chip;
- più di 12 fermi: se la quota vera fosse uno su tre succederebbe solo 4 volte su 100. Vuol dire che il traduttore non è pronto per chip veri. Prima si lavora su quello, le date si rifanno, e lo dico a Mirco.

**Se l'esame va male:** ogni risultato sbagliato, o più di 1 fermo, vuol dire esame non passato. Si corregge, si rifà tutto, e si fa un secondo esame con i 60 di riserva (circa 10 giorni, già contati "con intoppi", **se i grandi della riserva ci sono**). Se non passa neanche il secondo servono altri 60 chip nuovi, e i grandi quasi di sicuro non ci sono: decide Mirco come andare avanti. **Non si vende finché non passa.**

**Costo delle FPGA:** un chip grande gira al massimo 20 minuti su otto FPGA, gli altri al massimo 10 minuti su una. È un tetto di tempo, non una stima della velocità. Dopo una correzione si rifà tutto sul modello, gratis, e sulla FPGA solo 30 chip. **Se l'errore è nel circuito del motore** servono sintesi nuove: costo e giorni non sono nel conto, e chiederei un altro sì.

## Che cosa possiamo dire se l'esame passa
| Esame passato con | Che cosa possiamo dire, al 95% |
| --- | --- |
| 0 sbagliati su 60 | su chip come questi, sbaglia al massimo circa 5 chip su 100 (6 se è servito il secondo esame) |
| 1 fermo su 60 | se ne fermano al massimo circa 8 su 100 (9 con il secondo esame) |
| 0 sbagliati sui 12 grandi, da soli | al massimo 22 su 100: **sui soli grandi l'esame dice poco**. Dopo un secondo esame, con 8 grandi: 37 su 100 |

- **Al cliente si può dire:** "Abbiamo provato 60 chip pubblici mai visti prima, 12 dei quali grandi. Nessun risultato diverso da Verilator." Se uno si è fermato si scrive "59 uguali, 1 si è fermato ed è stato corretto dopo". Se è servito il secondo esame si scrive anche quello, e i grandi sono 8, non 12.
- **Non si può dire:** "non sbaglia mai", né "meno di 1 su 100". Per quello servono 300 chip mai visti. "Chip come questi" vuol dire chip pubblici: quelli dei clienti possono essere diversi.
- **Il confronto con il piano di prima:** 100 chip facevano dire 3 su 100, 60 fanno dire 5 su 100. Il numero è un po' più debole, ma i chip somigliano di più a quelli dei clienti: prima molti erano piccoli.
- **Due cose coprono il resto:** ogni nuovo cliente confronta prima il **suo** chip con Verilator, e dopo il lancio si aggiungono chip nuovi ogni mese.

**L'esame è difficile, apposta:** contando solo i fermi, se il prodotto ferma ancora 1 chip su 100 passa 88 volte su 100, con 2 su 100 passa 66 volte, con 5 su 100 solo 19. Il cancello CG con 2 su 100 passa 74 volte: un'ondata in più è normale e nel caso liscio c'è lo spazio.

## Date e 4 mesi
| | Prima versione | 24/12 | Adesso (26/12) |
| --- | --- | --- | --- |
| Primi 25 chip | 02/01, con intoppi 11/01 | 06/01, con intoppi 14/01 | 06/01, con intoppi 14/01, correzioni comprese |
| Numero del 5,5× | 10/02, con intoppi 18/03 | 11/02, con intoppi 12/03 | 13/02, con intoppi 16/03 |
| Esame | 27/02, con intoppi 14/04 | 28/02, con intoppi 08/04 | 02/03, con intoppi 12/04 |
| Prodotto pronto | 06/03, con intoppi 21/04 | 07/03, con intoppi 15/04 | **09/03, con intoppi 20/04**; il 20/04 vale solo se ci sono i grandi per il secondo esame |

- Aspettare il controllo di gennaio non sposta il lancio, perché l'esame aspettava comunque il 5,5× e la prova UVM. Il cancello finisce il 27/01 e C4 parte il 15/02: 19 giorni liberi.
- Con intoppi si passano i 4 mesi (16 aprile) di 4 giorni. La regola di Mirco dice che non ci si ferma prima, non che si lancia entro quel giorno (`PIANO-v4.md` §8). **Non si salta l'esame per stare nella data.**
- Il conto suppone 18 chip fermi alla prima corsa nel caso liscio (12 giorni di correzioni) e 40 con intoppi (26 giorni), senza contare le due ondate in più, che hanno i loro 14 giorni. Se le correzioni chiedono tanti giri come nel traduttore, ci vuole di più.

## Che cosa è partito
Solo **C0**, **fatto il 25/12**, gratis, senza FPGA e senza toccare i lavori in corso:
1. scrivere le regole e la lista dei 25, con indirizzo e versione di ognuno;
2. misurare la taglia dei 31 grandi e di 40 medi a caso, cercare altri grandi, poi scaricare i 25 e farli girare in Verilator, con file, clock, reset e ingressi scritti;
3. scrivere il programma che li lancia tutti e confronta.

Scrive solo in una cartella nuova, `lab/rtl-fpga/chip-campaign/`. Legge la lista dei 22 del traduttore e non la cambia. Passare i 25 dal nostro traduttore (C1) aspetta che sia pulito; se il thread del traduttore ne ha già provati alcuni si usano i suoi esiti.

## Cosa serve da Mirco
1. Fatto: sì a preparare i primi 25 chip (24/12). Il passo C1 è gratis e non chiede un altro sì.
2. Riaprire le memorie riempite da file, dentro il lavoro fermato il 22/12: **sì di Mirco, 24/12**. Le memorie oltre 64 KiB sono nei file veri dal 25/12, di queste manca la terza parte (traduttore). Prima dei chip sulla FPGA (C4) anche il programma host deve saperle caricare: oggi rifiuta tutte e due. È un lavoro nuovo a 0 €, circa 3 giorni (stima di Claude), che può tardare 45 giorni.
3. Solo dopo il 5,5× misurato, un sì ai 246 € delle FPGA (tetto 591 €).
