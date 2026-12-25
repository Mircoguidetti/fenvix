# Pacchetti UVM attaccati al motore, nel modello: risultati (25/12/2026)

**Sì, i pacchetti UVM sono attaccati al motore, nel modello, e UVM trova gli stessi errori del banco di oggi.** Il chip e la parte veloce del banco girano nel modello del motore; UVM gira in un programma a parte.

| Domanda | Risposta |
| --- | --- |
| Il motore fa le stesse cose di Verilator? | **Sì**, tutti i registri e le uscite a ogni ciclo: 11 corse intere sul 3×3, una sul 5×5 |
| Gli errori sono gli stessi del banco di oggi? | **Sì**, 43 corse su 43, 28 con i 7 guasti del chip, più una chiusa da UVM al limite di 50 errori |
| Fermarsi e ripartire cambia qualcosa? | **No**, neanche fermandosi a ogni ciclo |
| I guasti nel collegamento si vedono? | **Non tutti:** 104 su 128. Gli altri 24 sono dati sbagliati, o pacchetti scambiati fra due core (sezione 4) |
| Quanto costa UVM da solo? | con 22 agenti **1,29 µs per ciclo** qui, **2,29** riportati alla macchina di ieri, contro i 10,5 della regola prudente di ieri |
| Con un motore a 5,5× si arriva a 4×, banco compreso? | **Sì sulla carta** fino a 14 agenti. **Con 22 è in bilico:** 4,06-5,87, ma scende a 3,9-4,0 nei casi più sfavorevoli (sezione 6) |
| E con il motore di oggi? | **Non è provato con nessuna stima.** Con la vecchia (2,7-3,4 volte Verilator) è no anche con un agente; con la più alta delle nuove (4,8) resta aperto. Il motore deve fare almeno 4,89× con un agente e 5,40× con 22 |

**Questo lavoro da solo non prova il 4×:** toglie il dubbio più grosso sul costo di UVM, ma il motore qui è un modello. Il conto usa la velocità vera di Verilator su lr10, 19,96 kHz, misurata il 25/12.

Piano: `PIANO.md`. Codice: `lab/rtl-fpga/uvm-attach/`. Tutto nel container, 0 €, nessuna macchina GitHub.

## Cosa ha verificato / cosa NON ha verificato
- **MISURATO qui:** le prove delle sezioni 2, 3 e 4 e i tempi della sezione 5. Le righe complete, solo conteggi e impronte, sono in `lab/rtl-fpga/uvm-attach/results/`.
- **Calcolato due volte:** la tabella a 4× (sezione 6), con due programmi senza codice in comune (`table4.py`, `table4.sh`), uguali (`compare4.sh`).
- **RIPORTATO dal repository:** il costo del banco di oggi e della logica (`../uvm-packets/RISULTATI.md` §4); Verilator su lr10 a 19,96 kHz (`../verilator-lr10/RISULTATI-MISURA.md`, server a 64 core, 25/12); 9,27 kHz, dall'articolo di Parendi.
- **STIMATO, non nostro lavoro:** quanto fa oggi il motore sulla carta, 2,8× e 3,37× (stesso foglio di Verilator) e 4,8× (`../lavori-lanciabili/STRADA-5.5x-25-12.md`); 5,5× è l'obiettivo. Un viaggio da 10 µs e il 15% in più per la logica sono ipotesi di `uvm-packets`.
- **NON verificato:**
  - **che il prodotto arrivi a 4×.** Qui il motore è un modello: la sua velocità non è quella della FPGA e non la riportiamo;
  - il guscio e la FPGA vera: qui i due programmi si parlano con un socket sulla stessa macchina;
  - lr10 intero (97 core): non sta nel container, e aspetta la strada nuova del motore. Il costo di UVM è misurato sul 5×5 e portato su lr10 come stima;
  - UVM e il banco di oggi sul server dove Verilator fa 19,96 kHz: il conto somma tempi di macchine diverse;
  - un banco diverso dal nostro: il traffico è quello del nostro programma di prova.

## 1. Che cosa c'è adesso
- **`attach_engine`**: il programma compilato per 8 FPGA, tradotto in C++, con dentro il chip e la parte veloce del banco. Sa fare "vai fino a `stop`", leggere e scrivere per nome. Non sa niente di UVM.
- **`Vtb`**: UVM da solo, senza chip e senza clock. Scoreboard, agenti e test sono i file di `uvm-packets`, non cambiati. Il pezzo nuovo è `pk_attach.cpp`: legge gli anelli dei pacchetti e controlla il collegamento.
- **`stop_next`** (`lookahead.py`): un'uscita in più, 123 operazioni sul 3×3, che dice un ciclo prima che il chip si deve fermare. Serve perché il motore dà le uscite prima del fronte del clock.
- **`shadow.cpp`**: lo stesso chip in Verilator dentro il programma del motore, per confrontarli a ogni ciclo.

| Chip | Operazioni | Registri | Memorie | Istruzioni | Ciclo del programma | Errori del controllo |
| --- | --- | --- | --- | --- | --- | --- |
| 3×3, 6 core, con la logica dei pacchetti | 188.840 | 14.507 | 831 | 336.212 | 3.315 | 0 |
| 5×5, 22 core, con la logica dei pacchetti | 607.846 | 46.776 | 2.495 | 1.068.959 | 8.560 | 0 |

`uvm-packets` aveva convertito chip e logica separati; qui sono convertiti e compilati **insieme**. Il compilatore legge in anticipo 153 memorie sul 3×3 (141 sul chip guasto) e 395 sul 5×5: nessuna è della logica dei
pacchetti, quindi UVM può scriverci a chip fermo (`early_reads.py`; va rilanciato su ogni programma nuovo).

## 2. Il motore fa le stesse cose di Verilator, a ogni ciclo
Il motore e Verilator ricevono gli stessi ingressi e le stesse scritture. Si confrontano tutte le uscite e tutti i registri **a ogni ciclo**, e tutte le memorie parola per parola a ogni ciclo per i primi 3.000 e poi ogni 1.000.

| Chip | Corse | Cicli | Registri confrontati | Memorie | Esito |
| --- | --- | --- | --- | --- | --- |
| 3×3 buono, agenti 1, 2, 4, 8 | 4 intere | circa 171.000 l'una | 14.507 | 831, circa 3.169 volte a corsa | **uguali** |
| 3×3 con i 7 guasti, 8 agenti | 7 intere | da 105.728 a 300.001 | 14.508 | 831, da 3.103 a 3.298 volte | **uguali** |
| 5×5, 22 agenti | 1 intera | 133.635 | 46.776 | 2.495 | **uguali** |

- Restano fuori i registri che il compilatore aggiunge per leggere in anticipo (153 sul 3×3), che in Verilator non esistono, e 4 registri che valgono sempre 0 e che il convertitore toglie: si controlla in Verilator che siano 0.
- **Il confronto vede gli errori:** un bit cambiato apposta nel motore al ciclo 4.000 ferma la corsa in quel ciclo, su quel registro.
- **La traduzione in C++ è il modello di sempre:** per 2.000 cicli con traffico dà lo stesso stato di `Macchina::vcycle()`, compreso quello che passa fra le FPGA.

## 3. Stessi errori del banco di oggi
Prima gira il banco di oggi in Verilator, poi motore e UVM separati con le stesse attese. `compare.py` di `uvm-packets`, non cambiato, vuole uguali: i messaggi, i riassunti, il ciclo finale e **la lista delle operazioni riga per riga**.

| Chip | Corse | Uguali |
| --- | --- | --- |
| 3×3 buono, agenti 1, 2, 4, 8, semi 1-3 | 12 | **12** |
| 3×3 con i 7 guasti, agenti 1, 2, 4, 8 | 28 | **28** (dove il banco di oggi non vede il guasto, non lo vede neanche questo) |
| 5×5, agenti 14, 22, 24, seme 1 | 3 | **3** |
| guasto 2 con 8 agenti, chiusa da UVM al cinquantesimo errore | 1 | **1**, 50 errori e 6.281 operazioni |

- **Il chip guasto** è lo stesso di `uvm-reference-bench`, riscritto in quattro punti perché il convertitore lo accetti: un programma solo vale per tutti e 7 i guasti. Con il banco di oggi dà 32 righe su 32 uguali a quelle registrate il 24/12.
  Nel programma convertito manca il contatore di quante volte il guasto agisce: che il resto non cambi lo dicono le 28 corse qui sopra (contatore solo dalla parte di oggi) e il confronto a ogni ciclo, che usa la copia senza contatore.
- **Chi legge gli anelli** (`pk_attach.cpp`) è scritto a mano, e i guasti del chip accendono pochi tipi di errore. `taps_test` riempie la logica di valori a caso e confronta con il lettore di `uvm-packets`: 1.000 prove, 321.331 pacchetti, tutti uguali, **tutti i 52 tipi di errore** accesi.

## 4. Fermate e collegamento
**Fermate.** Con 8 agenti: una fermata a ogni ciclo (171.064 fermate), una ogni 1-37 cicli a caso (8.971), una ogni 1-500 (700); con 1 agente ogni 1-200 (1.704). Sempre le stesse operazioni della corsa normale.
Nelle prove sono capitati tutti i motivi di fermata: anello pieno, tabella quasi piena, errore, mmio, fine con 1 agente, svuotamento finito, attese finite, limite di cicli.

**Guasti messi apposta nel collegamento**, con 8 agenti:

| Guasto | Casi | Visti dal collegamento | Scoperti, e anche UVM non dice niente |
| --- | --- | --- | --- |
| messaggio perso, doppio, vecchio, rovinato (somma accesa) | 13 | **13** | – |
| motore che muore, UVM ucciso, UVM congelato, ognuno in 3 momenti | 9 | **9** | – |
| pacchetto perso o di troppo all'ultima fermata (somma accesa) | 8 | **8** | – |
| pacchetto perso o di troppo in un anello, somma spenta | 24 | **24** | – |
| testata scambiata, doppia o spostata nel suo anello, somma spenta | 45 | **45** | – |
| letto prima che sia pronto, somma spenta | 3 | **3** | – |
| testata scambiata con quella di un altro core, somma spenta | 8 | 2, gli altri 6 **scoperti** | 1 |
| parole di dati scambiate, doppie o spostate, somma spenta | 18 | 0, gli altri 18 **scoperti** | 2 |
| **Totale** | 128 | **104**, 24 scoperti | 3 |

Le difese sono tre: un tempo massimo di attesa dai due lati; numero, ciclo e somma di controllo in ogni messaggio; e, senza la somma, ogni pacchetto deve avere un ciclo fra la fermata prima e questa, crescente nel suo anello. La terza si prova con la somma spenta, perché sulla FPGA la somma dell'anello non c'è.

**Restano scoperti, con la somma spenta.** In 3 casi su 24 non lo dice neanche UVM: sono letture sbagliate del computer, non errori del chip, e passerebbero in silenzio.
- una parola di **dati** sbagliata con il ciclo giusto: la vede solo UVM, se quel dato lo controlla;
- un pacchetto di un core letto **al posto di quello di un altro core**, quando i cicli tornano. L'ha trovato il revisore esterno. Le operazioni cambiano, ma il collegamento non lo dice, e se UVM dà un errore lo dà al chip. Vale anche con la somma accesa se lo scambio nasce prima della somma.

**Per il guscio:** una somma per anello, calcolata dove si legge la memoria della FPGA, coprirebbe il primo caso; con dentro anche il nome dell'anello coprirebbe il secondo. È una proposta, non l'abbiamo provata.

## 5. Quanto costa UVM da solo
5×5, 22 core, chip acceso nel programma del motore sui processori 0-2, UVM da solo sul processore 3. 5 ripetizioni a ordine alternato, µs per ciclo del chip: mediana, e fra parentesi il più basso e il più alto.
(a) è il tempo da quando arriva una risposta a quando è pronta la domanda dopo; (d) è il tempo di processore di **tutto** il programma UVM, dalla fine del reset alla fine.

| Agenti | (a) lavoro alle fermate | (d) tutto il programma UVM | (d) corretto con l'orologio di paragone (entra nel conto) | UVM da solo in `uvm-packets` §4: (a); (c) |
| --- | --- | --- | --- | --- |
| 1 | 0,47 [0,45-0,52] | 0,53 [0,51-0,55] | **0,93** [0,91-0,97] | 0,74; 0,32 |
| 4 | 0,65 [0,62-0,71] | 0,72 [0,71-0,77] | **1,28** [1,25-1,36] | 1,03; 0,43 |
| 8 | 0,82 [0,77-0,95] | 0,87 [0,85-0,89] | **1,53** [1,50-1,57] | 1,18; 0,53 |
| 14 | 1,01 [0,96-1,04] | 1,06 [1,02-1,11] | **1,88** [1,81-1,96] | 1,37; 0,67 |
| 22 | 1,25 [1,12-1,31] | 1,29 [1,18-1,34] | **2,29** [2,08-2,38] | 1,79; 0,83 |

- **(b), il costo che faceva paura, non c'è.** In `uvm-packets`, con chip e UVM nello stesso programma, la differenza fra due corse dava 10,5 µs con 22 agenti, contro 1,8 di lavoro vero: Verilator risvegliava processi di UVM a ogni passo. Qui il chip gira fuori, e tutto il programma UVM costa solo il 4-13% più del lavoro alle fermate (mediane).
- **La correzione.** Il costo del banco di oggi e della logica l'abbiamo misurato ieri su un'altra macchina. Lo stesso programma ("UVM da solo", 22 agenti) lì costava 0,83 µs per ciclo e qui 0,47 (mediane): questa macchina è 1,77 volte più veloce. La regola scritta nel piano prima di misurare dice di moltiplicare i nostri tempi per 1,77, ed è quella che entra nel conto.
  Sono 20 ripetizioni, metà prima e metà dopo le corse: le prime 10 davano 1,81, le altre 1,74. Con 1,81 il caso a 22 agenti sarebbe 4,03-4,05 invece di 4,04-4,06.
  La registrazione rifatta qui è lunga 506.137 cicli e 57.799 operazioni, quella di ieri 506.580 e 57.863: differiscono dello 0,1%.
- Il tempo del modello non dice niente sulla velocità del motore e non lo riportiamo.

**Byte e viaggi, contati a ogni fermata** (sempre uguali in ogni ripetizione):

| Agenti | Fermate | Cicli fra due fermate | Viaggi per fermata | Byte letti per fermata (il più alto) | Byte scritti per fermata | Byte per ciclo, letti; scritti | Leggere tutti gli anelli interi: byte per fermata |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | 108 | 1.237 | 2,03 | 8.173 (8.344) | 6.923 | 6,6; 5,6 | 8.628 |
| 4 | 131 | 1.020 | 2,02 | 7.494 (10.348) | 6.210 | 7,3; 6,1 | 20.944 |
| 8 | 131 | 1.020 | 2,02 | 8.469 (13.572) | 7.135 | 8,3; 7,0 | 30.672 |
| 14 | 131 | 1.020 | 2,02 | 9.929 (16.916) | 8.518 | 9,7; 8,4 | 45.264 |
| 22 | 131 | 1.020 | 2,02 | 11.890 (24.140) | 10.376 | 11,7; 10,2 | 64.720 |

- Un viaggio a fermata porta lo stato, un altro solo i posti nuovi degli anelli. Un terzo viaggio serve solo quando c'è un errore. Sulla FPGA il ciclo con `ack` = 1 può costarne uno in più: il conto qui sotto lo mette sempre.
- Quasi tutti i byte scritti sono l'elenco dei posti da leggere, 8 byte l'uno. Un elenco più corto è facile, ma non sposta il conto: a 1.900 MB/s sono 0,005 µs per ciclo.
- Il traffico è il programma corto (3 giri), con meno cicli fra due fermate di quello lungo di `uvm-packets`: 1.020 contro 1.140.

## 6. Il conto a 4×
Formula, costo del banco di oggi e della logica: quelli di `uvm-packets`, non cambiati. Nuovi: il costo di UVM (d), i viaggi e i byte misurati qui, e **Verilator su lr10 a 19,96 kHz**. "Mezzo" usa le mediane; "peggiore" la ripetizione più alta di UVM con il banco di oggi alla sua più bassa.
Ogni casella ha un numero basso, dove anche Verilator può usare i pacchetti con la logica a costo zero, e uno alto. **sì**: anche il più basso arriva a 4×. **no**: neanche il più alto del caso di mezzo ci arriva.

| Agenti | Motore a 5,5× (l'obiettivo): mezzo; peggiore fra le ripetizioni | Quanto può costare UVM al massimo, con il motore a 5,5× | Motore più lento che basta per 4× | Con il vecchio 9,27 kHz, motore a 5,5× |
| --- | --- | --- | --- | --- |
| 1 | **sì** 4,46-5,20; 4,45-5,19 | 2,68 µs | 4,89× | **sì** 4,62-5,36; 4,62-5,35 |
| 4 | **sì** 4,35-5,25; 4,33-5,22 | 2,66 µs | 5,01× | **sì** 4,56-5,38; 4,55-5,36 |
| 8 | **sì** 4,27-5,53; 4,26-5,51 | 2,63 µs | 5,10× | **sì** 4,52-5,51; 4,51-5,50 |
| 14 | **sì** 4,17-5,99; 4,15-5,75 | 2,59 µs | 5,24× | **sì** 4,46-5,75; 4,45-5,63 |
| 22 | **sì** 4,06-5,87; 4,04-5,54 | 2,54 µs | 5,40× | **sì** 4,39-5,69; 4,38-5,52 |

| Agenti | 2,8× (stima vecchia, 210 MHz) | 3× | 3,37× (stima vecchia, 250 MHz) | 4,8× (stima nuova più alta, 250 MHz) |
| --- | --- | --- | --- | --- |
| 1 | 2,37-2,78; 4×: no, 2,45×: aperto | 2,53-2,97; 4×: no, 2,45×: sì | 2,82-3,31; 4×: no, 2,45×: sì | 3,93-4,60; 4×: aperto, 2,45×: sì |
| 4 | 2,34-2,85; 4×: no, 2,45×: aperto | 2,50-3,04; 4×: no, 2,45×: sì | 2,79-3,38; 4×: no, 2,45×: sì | 3,85-4,66; 4×: aperto, 2,45×: sì |
| 8 | 2,32-3,03; 4×: no, 2,45×: aperto | 2,48-3,23; 4×: no, 2,45×: sì | 2,76-3,59; 4×: no, 2,45×: sì | 3,79-4,91; 4×: aperto, 2,45×: sì |
| 14 | 2,30-3,33; 4×: no, 2,45×: aperto | 2,45-3,55; 4×: no, 2,45×: aperto | 2,72-3,93; 4×: no, 2,45×: sì | 3,71-5,34; 4×: aperto, 2,45×: sì |
| 22 | 2,27-3,32; 4×: no, 2,45×: aperto | 2,41-3,53; 4×: no, 2,45×: aperto | 2,67-3,90; 4×: no, 2,45×: sì | 3,63-5,26; 4×: aperto, 2,45×: sì |

Nella seconda tabella c'è il numero di mezzo, e se si arriva a 4× e a 2,45× (il pareggio chiesto a `uvm-packets`).

- **A 5,5× il 4× c'è, ma con 22 agenti è in bilico.** UVM costa 2,29 µs e può costarne al massimo 2,54. Il rapporto fra le due macchine è 1,77 sulle mediane, ma sulle singole ripetizioni va da 1,50 a 1,92: con 1,92 e la ripetizione più alta di UVM viene **3,99**. Con il vecchio 9,27 kHz il limite era circa 5,5 µs.
- **Le macchine sono tre.** I 19,96 kHz sono di un server AWS, il banco di oggi è della macchina di ieri, UVM è di questa. Quanto costerebbero UVM e il banco su quel server non è misurato. Senza correzione, cioè con UVM veloce come qui, con 22 agenti il numero più basso è 4,31; se però Verilator pagasse i pacchetti come qui e noi come ieri, sarebbe 3,98. Le due cose insieme darebbero 3,89.
- **Il motore più lento che basta** è 4,89× con un agente e 5,40× con 22. Contiene il 15% di rallentamento che `uvm-packets` stima per la logica, non misurato.
- **Dove siamo con il motore, tutto STIMATO** (`../lavori-lanciabili/STRADA-5.5x-25-12.md`): oggi 3,1-3,4× con la stima vecchia dello scambio e 3,7-4,8× con la nuova. La strada consigliata dà 4,3-5,4× a 229,9 MHz, il clock più alto ottenuto, e 4,7-5,6× a 250 MHz, **mai ottenuto**. Quindi con 22 agenti il 4× chiede quasi tutto quello che quella strada promette nel caso migliore.
- **Dove guadagnare in UVM, se servirà:** quasi tutto il tempo è lavoro alle fermate, cioè leggere per nome i posti degli anelli, controllarli e dare le operazioni allo scoreboard. Non l'abbiamo ancora alleggerito.

## 7. Che cosa vale con qualunque motore, e che cosa solo con quello di oggi
| Vale con qualunque motore | Da rifare se il motore cambia forma |
| --- | --- |
| il programma di UVM, `pk_attach.cpp`, i messaggi (`link.h`) e i controlli del collegamento | `native_gen.cpp`, che traduce il programma compilato di oggi |
| il tempo di UVM da solo, i byte e i viaggi: dipendono dal chip e dai pacchetti | `stop_next` un ciclo prima: vale per un motore che dà le uscite prima del fronte |
| i 7 guasti, il confronto a ogni ciclo con Verilator, `taps_test` | l'elenco delle letture anticipate |
| il modo di fare il conto (`table4.py`) | quanto può costare UVM e quanto deve essere veloce il motore (sezione 6): dipendono dalla sua velocità e dal 15% stimato per la logica |

## 8. Limiti
- **Il conto porta il banco del 5×5 su lr10.** Il chip grande ha 97 core, e qui i core osservati sono al massimo 22.
- **Il conto regge finché UVM costa meno di 2,54 µs per ciclo** con 22 agenti e il motore a 5,5×. L'abbiamo misurato solo con il nostro banco: uno scoreboard più pesante ha un costo suo.
- **Il conto somma tempi di macchine diverse** (sezione 6).
- **I 24 casi scoperti** della sezione 4.
- **Le corse con Verilator accanto** con 1 e 8 agenti sul 3×3 buono sono della versione del programma prima delle correzioni della revisione, che non hanno toccato il motore; quelle con 2 e 4 agenti, i 7 guasti e il 5×5 sono di quella dopo.
- **Il 5×5 ha un seme solo** e nessun guasto del chip: i guasti sono provati sul 3×3.
- Il chip non ha licenza: Verilog, programmi compilati e registrazioni non sono nel repository. Qui ci sono solo conteggi e impronte.

## 9. Che cosa resta
- **Il guscio vero:** le tre richieste di `../uvm-packets/RISULTATI.md` §7 restano (fermarsi su `stop`, leggere tutti gli anelli in un viaggio, scrivere per nome). Si aggiunge `stop_next`, e un ciclo con `ack` = 1 alla ripartenza.
- **lr10 intero:** aspetta la strada nuova del motore e poi macchine GitHub.
- **Il 4× vero:** si vede solo con il motore su FPGA (fase 4).

## 10. Revisione
| Giro | gstack `review`, tutti gli specialisti | Revisore esterno nuovo | Che cosa è cambiato |
| --- | --- | --- | --- |
| piano, 1 e 2 | `PIANO.md` §8 | `PIANO.md` §8 | – |
| 1, codice | NON pulito: 0 critici, 1 alto, 2 medi, 4 bassi (`gstack/04`) | pulito: 0 critici, 0 alti, 3 medi, 3 bassi (`gstack/05`) | l'alto: il controllo delle letture anticipate non poteva mai scattare; riscritto. Un pacchetto perso all'ultima fermata adesso si vede |
| 2, correzioni | NON pulito: 0 critici, 1 alto, 2 medi, 3 bassi (`gstack/06`) | pulito: 0 critici, 0 alti, 2 medi, 2 bassi (`gstack/07`) | l'alto: la prova con UVM congelato restava appesa. I pacchetti scambiati fra due core sono provati e scritti come scoperti |
| 3, correzioni | **pulito**: 0 critici, 0 alti, 1 medio, 2 bassi (`gstack/08`) | lo stesso, revisore nuovo che riceve solo file e domanda | il confronto con il modello guarda anche i registri che nessuno scrive; la stima di oggi del motore è 3,37 e non 3,4 |
| 4, risultati | **pulito**: 0 critici, 0 alti, 2 medi, 3 bassi (`gstack/09`) | **pulito**: 0 critici, 0 alti, 4 medi, 5 bassi (`gstack/10`) | il conto a 4× è scritto più prudente (con 22 agenti è in bilico, tre macchine diverse, stime nuove del motore, pareggio a 2,45×); guasti del collegamento e prova con il modello rifatti con il programma corretto |
| 5, correzioni e numeri finali | **pulito**: 0 critici, 0 alti, 0 medi, 3 bassi (`gstack/11`) | lo stesso, revisore nuovo che riceve solo file e domanda | tre frasi, con il testo proposto dal revisore |
