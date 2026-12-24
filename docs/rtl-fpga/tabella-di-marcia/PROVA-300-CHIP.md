# Prova su 300 chip diversi, prima di vendere (24/12/2026)

**La condizione di Mirco (24/12):** si vende solo dopo aver fatto girare il prodotto su 100, 200, 300 chip diversi, trovato dove sbaglia, corretto, e rifatto finché gli errori sono quasi zero: "ce ne possono essere 1 o 2". Un cliente non compra una cosa che "può funzionare o non può funzionare".

**È un piano. Niente è partito.** Le scelte qui sotto sono decise da Claude, da rivedere.

## In breve
- **500 chip pubblici:** 300 per trovare e correggere gli errori, 100 per l'esame finale, 100 di riserva se l'esame va male. Se non bastano se ne aggiungono altri.
- **Si vende solo se** nell'esame, su 100 chip mai visti dal nostro prodotto, ci sono **zero risultati sbagliati** e **al massimo 2 chip che si fermano**. Quei 2 si correggono prima di vendere.
- **Quasi tutto è gratis.** Le FPGA vere servono solo alla fine: circa 295 €, tetto 630 € con un secondo esame (STIMATO).
- **Le date di lancio di prima non valgono più:** da 1 marzo a **6 marzo se l'esame passa al primo colpo**, e con intoppi da 6 aprile a **21 aprile se passa al secondo**, 5 giorni dopo i 4 mesi (16 aprile). **Quanto è probabile che passi, oggi non lo sa nessuno.**

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** cosa abbiamo già provato (sotto); date, costi e percentuali rifatti in due modi (`lab/rtl-fpga/tabella-di-marcia/`, `campaign.py` e `campaign.awk`); che i chip pubblici ci sono (sotto, con le fonti).
- **NON verificato:** quanti dei 500 si compilano con Verilator; quanti errori troveremo; quanto ci vuole a correggerli. È l'incertezza più grande: il traduttore ha già fatto 11 giri di revisione e l'undicesimo ha trovato ancora 5 errori critici.

## Da dove partiamo (MISURATO)
| Cosa | Quanto |
| --- | --- |
| Chip interi passati dal traduttore nuovo | **1** (PicoRV32). Altri 22 sono scelti e mai provati |
| Pezzi di chip scritti da altri, confrontati con Verilator (corsa 4) | circa 11.700 uguali, 0 sbagliati |
| Circuiti a caso (corsa 4) | 90.408, **1 sbagliato** |
| Banchi UVM pubblici provati | 3, uno solo passa il convertitore |

Quindi oggi **non sappiamo** quanti chip interi funzionano. L'obiettivo già scritto per i 22 era farne passare almeno 15: vuol dire aspettarsi all'inizio circa un chip su tre che si ferma.

## Quali chip
Conta come chip un progetto intero con una sua funzione, non un pezzo e non una copia con altri parametri.

| Gruppo | Quanti su 400 (lavoro ed esame) | Esempi |
| --- | --- | --- |
| Piccoli | 110 | chip di Tiny Tapeout già fabbricati, UART, I2C, timer |
| Medi | 200 | processori RISC-V, crittografia, rete, memoria, audio e video |
| Grandi | 60 | sistemi interi, più core, acceleratori per l'AI, fino a lr10 |
| Con un banco UVM | 30: 20 di lavoro e **10 tenuti per l'esame** (più altri 10 nella riserva) | pubblici; se non bastano il banco lo scriviamo noi e si dichiara |

Fra tutti: almeno 100 con reset asincrono, 60 con più clock, 100 in SystemVerilog, 40 con memorie riempite da file, 30 generati da Chisel. Al massimo 5 dello stesso autore. Sono le cose che oggi ci fermano.

**Ci sono abbastanza chip?** Sì, sulla carta: Tiny Tapeout elenca almeno 350 righe di progetti già provati su silicio, con dentro qualche ripetizione e qualche circuito analogico ([elenco](https://tinytapeout.com/runs/silicon-proven)); il programma Open MPW di Google ha permesso circa 250 progetti aperti ([Google](https://opensource.googleblog.com/2022/05/Build+Open+Silicon+with+Google.html)); uno studio ha usato 247 progetti Verilog e SystemVerilog e 48 Chisel ([MHRC-Bench](https://arxiv.org/html/2601.03708v1)). I grandi e gli UVM sono i più difficili da trovare. I file degli altri non entrano nel nostro ramo: solo nome, indirizzo ed esito.

**Regole per non barare:**
- la lista si scrive e si salva **prima** di provare il primo chip;
- entra solo un chip che gira in Verilator, e che sta nelle 8 FPGA secondo una misura scritta prima. Chi non ci sta si conta a parte e si dichiara al cliente come limite;
- i 100 dell'esame e i 100 di riserva si estraggono a sorte, dopo aver tolto i primi 25 e i 20 UVM di lavoro, e passano solo da Verilator. Il nostro prodotto li vede il giorno dell'esame;
- dei primi 25, quelli che sono solo un pezzo o una copia si provano lo stesso ma non contano nei 300: si sostituiscono.

## Come si conta un errore
Ogni chip gira in Verilator e da noi con gli stessi ingressi: il suo banco di prova fino alla fine quando c'è, e in più ingressi a caso, 3 volte, almeno 2.000 cicli. Si confrontano uscite, registri e memorie a ogni ciclo. Con UVM si confrontano anche esito, errori e copertura del banco.

| Esito | Cos'è | Quanti sono ammessi nell'esame |
| --- | --- | --- |
| **Sbagliato** | da noi un valore è diverso da Verilator e il prodotto non lo dice | **zero, sempre** |
| **Fermo** | gira in Verilator ma da noi no: rifiutato, bloccato, o troppo lento da preparare (oltre 30 minuti, 3 ore per i grandi: lr10 ha preso 68 minuti, MISURATO) | al massimo 2, da correggere prima di vendere |
| **Uguale** | tutto uguale, e almeno metà dei bit si è mossa | tutti gli altri |
| **Poco provato** | tutto uguale, ma si è mossa meno di metà dei bit | non conta: si danno ingressi migliori o si prende il chip dopo |
| **Non si può dire** | Verilator stesso dà due risposte | non conta: si elenca e si prende il chip dopo |

L'esame vale solo con **100 chip con un esito vero** (uguale, sbagliato o fermo), di cui 10 con UVM.

Un errore trovato si corregge **alla causa**, non per quel chip. Poi si rifanno tutti i chip già passati.

## I passi
| Passo | Quando (STIMATO), con intoppi | Dove | Costo |
| --- | --- | --- | --- |
| **C0.** Regole, lista dei 500, programma che li lancia in Verilator | 29/12, 31/12 | qui, gratis. **Può partire subito** | 0 € |
| **CP.** Preparare gli altri 275 chip di lavoro: file, clock, reset, ingressi | 07/01, 12/01 | gratis, dopo C0 | 0 € |
| **CQ.** Preparare i 200 di esame e riserva, solo in Verilator | 13/01, 20/01 | gratis | 0 € |
| **C1.** Primi 25 chip: i 22 già scelti più 3 nostri | 02/01, 11/01 | gratis, quando il traduttore è pulito | 0 € |
| **C2.** Fino a 100 chip | 14/01, 31/01 | gratis, sul modello | 0 € |
| **C3.** Fino a 200 chip, passando anche dal compilatore e dal modello del motore; più 200 versioni passate di 20 di loro | 21/01, 17/02 | gratis. Vuole le memorie riempite da file (il lavoro fermato il 22/12) | 0 € |
| **CG. Chip 201-300 e cancello:** l'esame si apre solo se questi 100, **alla prima corsa**, danno 0 sbagliati e al massimo 1 fermo | 28/01, 13/03 | gratis. Se no, altri 100 chip nuovi e si riprova. **Un'ondata in più è probabile:** il conto suppone 2 fermi qui, e così il cancello passa 40 volte su 100. Lo spazio c'è già | 0 € |
| **CU, CV.** 20 chip con un banco UVM, e altri 20 messi via per l'esame e la riserva | 28/01, 26/02 | gratis, sul modello | 0 € |
| **C4.** I 300 sulla FPGA vera | 15/02, 28/03 | dopo il numero del 5,5× | con C5: 295 €, tetto 630 € |
| **C5. Esame:** 100 chip mai visti, sul modello e sulla FPGA | **27/02, 14/04** | dopo C4, CV e la tappa 7 | nella riga sopra |

Le versioni passate (C3) sono un'idea del coordinatore, non di Mirco: provano che il prodotto regge le modifiche di ogni giorno.
C4 e C5 non vogliono sintesi nuove: il motore resta lo stesso e cambia il programma caricato. Un chip su 20 gira su otto FPGA per 20 minuti, gli altri su una per 10 minuti (STIMATO). Dopo una correzione si rifà tutto sul modello, gratis, e sulla FPGA solo 50 chip. **Se l'errore è nel circuito del motore** servono sintesi nuove, e si rifà tutto anche sulla FPGA: costo e giorni non sono nel conto, e chiederei un altro sì.

**Se va male:**
- ogni risultato sbagliato nell'esame, o più di 2 fermi, vuol dire esame non passato: si corregge, si rifà tutto, e si fa un secondo esame con i 100 di riserva (circa 10 giorni, già contati "con intoppi");
- se non passa neanche il secondo, servono altri 100 chip nuovi e circa 10 giorni ogni volta. **Non si vende finché non passa.** Nessuna data vale più di questa regola.

## Quanto è sicuro un esame passato
| Esame | Che cosa possiamo dire, al 95% |
| --- | --- |
| 0 sbagliati su 100 | sbaglia al massimo circa 3 chip su 100 (quasi 4 se è servito il secondo esame) |
| 2 fermi su 100 | se ne fermano al massimo circa 6 su 100 |
| 0 sbagliati su 300 mai visti | sbaglia meno di 1 chip su 100 |

**L'esame è difficile, apposta:** se il prodotto ferma ancora 2 chip su 100 passa 68 volte su 100; se ne ferma 5 su 100, solo 12 volte su 100. Per questo c'è il cancello CG prima.

Per dire "meno di 1 su 100" servono 300 chip mai visti, non 100. Per questo l'esame non finisce con il lancio: **dopo si continua con chip nuovi ogni mese**, e a ogni versione del prodotto si rifanno tutti quelli già passati. In più resta l'esame del traduttore su 3.000 pezzi di codice vero, già nel suo piano.

## Date e 4 mesi
| | Prima | Adesso |
| --- | --- | --- |
| Numero del 5,5× | 10/02, con intoppi 18/03 | uguale |
| Prodotto pronto | 01/03, con intoppi 06/04 | **06/03, con intoppi 21/04** |

- Le date valgono **se l'esame passa** al primo colpo, o al secondo con intoppi. Ogni esame non passato in più costa circa 10 giorni.
- Cambia poco solo perché quasi tutta la prova va avanti accanto al motore, da subito. Nel caso liscio c'è posto anche per altre due ondate da 100 chip (7 giorni l'una) senza spostare niente. Se C0 parte tardi, si sposta tutto.
- Con intoppi si passano i 4 mesi di 5 giorni. La tua regola dice che a 4 mesi ci si può fermare solo se siamo bloccati sulle FPGA (fasi 3 e 4), non che si deve lanciare entro quel giorno (`PIANO-v4.md` §8). Quindi **non si salta l'esame per stare nella data.**
- Il conto suppone 29 chip fermi alla prima corsa nel caso liscio e 60 con intoppi (senza le due ondate in più), e mezza giornata per correggere ognuno. Se le correzioni chiedono tanti giri come nel traduttore, ci vuole di più.

## Cosa serve da Mirco
1. Un sì a questa prova. Con il sì parte C0, gratis.
2. Entro il 7 gennaio, un sì a riaprire le memorie riempite da file, dentro il lavoro fermato il 22/12: senza, almeno 40 chip restano fermi.
3. A febbraio, un sì ai 295 € delle FPGA (tetto 630 €).
