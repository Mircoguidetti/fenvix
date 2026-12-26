# UVM più leggero alle fermate: risultati (26/12/2026)

**Sì, si tiene.** Con 22 agenti il programma UVM attaccato al motore usa il **21% di tempo in meno** (la regola scritta prima chiedeva più del 15%). Nessun controllo tolto, e scoreboard, modello, agenti e test non sono cambiati.
- **Il 4× sulla carta respira un po':** con 22 agenti e motore a 5,5× il numero basso passa da 4,04 a **4,16** (caso peggiore da 4,02 a 4,13). Il motore più lento che basta scende da 5,43× a **5,25×**.
- **Regge anche con il rapporto fra le macchine più alto visto (1,92):** 4,12, e 4,09 nel caso peggiore. Prima erano 3,99 e 3,97, sotto 4.
- È un conto su un modello, **non una prova del 4×**.
- **L'ipotesi di partenza era sbagliata a metà.** Si pensava che due terzi del tempo fossero nostri. Sono quasi quattro decimi. Il resto è UVM, che costa quasi il doppio quando deve aspettare il motore a ogni fermata.

Piano: `PIANO.md`. Codice: `lab/rtl-fpga/uvm-light-stops/`. Tutto nel container, 0 €, nessuna macchina GitHub.

## Cosa ha verificato / cosa NON ha verificato
- **MISURATO qui:** dove va il tempo (§1), le prove (§3), il tempo vecchio e nuovo (§4). Le righe complete, solo conteggi, tempi e impronte, sono in `lab/rtl-fpga/uvm-light-stops/results/`.
- **Calcolato due volte:** il 4× (§5), con due programmi senza codice in comune (`light4.py`, `light4.sh`), uguali. Senza guadagno ridanno i numeri di `../uvm-ring-sum/RISULTATI.md` §6.
- **RIPORTATO dal repository:** il costo di partenza di UVM e il rapporto 1,768 (`../uvm-attach/RISULTATI.md` §5), il costo della somma (`../uvm-ring-sum/RISULTATI.md` §5), banco e logica (`../uvm-packets/RISULTATI.md`), Verilator su lr10 a 19,96 kHz.
- **NON verificato:**
  - **che il prodotto arrivi a 4×:** il motore qui è un modello. Il margine si rifà con la forma nuova;
  - il guscio e la FPGA vera: lì UVM parlerà con una scheda, non con un socket. Il costo di spedire e aspettare sarà un altro;
  - lr10 intero, e uno scoreboard diverso dal nostro.

## 1. Dove andava il tempo
Chip a 22 core, 22 agenti. Una corsa vera registrata su un nastro e ridata a UVM, con 30 millesimi di secondo di attesa a ogni domanda che fa girare il chip. Con il motore modello le attese vere sono di circa 2 secondi: un revisore ha provato 300 millesimi e il totale resta quello (163-176 contro 162-177). Millesimi di secondo di processore, mediane di 5.

| Voce | Prima | Dopo |
| --- | --- | --- |
| **UVM** (scoreboard, modello, agenti: del cliente) | 117,4 | 118,0 |
| registri di stato, cercati per nome | 21,3 | 0,9 |
| elenco dei posti da leggere, cercati per nome | 17,3 | 2,7 |
| attesa e risveglio (sistema operativo) | 9,5 | 10,0 |
| spedire e ricevere (sistema operativo) | 7,1 | 8,9 |
| preparare la domanda | 4,6 | 0,8 |
| somma degli anelli | 3,5 | 0,6 |
| consegnare i pacchetti | 3,0 | 2,1 |
| il resto del collegamento | 5,4 | 3,3 |
| **Tutto il nostro** | **71,6** | **29,3** |

- **Nostro: 38% prima, 20% dopo.** Di quello che resta, quasi due terzi sono chiamate al sistema operativo.
- **Perché UVM attaccato costa 2,8 volte UVM da solo.** Per operazione consegnata, UVM senza attese costa 4,2 µs, come quando legge i pacchetti da un file (4,1). Con le attese sale a 8,0. Il resto del totale (12,0) è il nostro collegamento, circa 4. Le due cose insieme spiegano tutto lo scarto.
- **Le voci non tornano perfette:** senza attese la loro somma supera il totale al massimo del 2% (mediane), con le attese del 3-8%. Il piano chiedeva il 5%: con le attese non è sempre rispettato. Le voci si misurano con un orologio che corre sempre, il totale con il tempo di processore, che non conta le interruzioni. Le percentuali qui sopra vanno lette con questo margine; il risultato del §4 non le usa.
- **Perché le attese pesano così, è solo in parte chiaro.** Dopo un'attesa un conto che non usa la memoria rallenta solo del 3%: quindi pesa soprattutto la memoria veloce del processore, che si svuota. È dedotto, non misurato direttamente. Un revisore ha tenuto occupato il processore durante le attese, senza toccare la memoria: UVM è sceso da 105 a 79 millesimi (60 senza attese). Un secondo revisore ha trovato 109 e 85. Quindi circa metà di questo costo viene dal processore che si addormenta, e dipende dalla macchina.
- **I contatori pesano un po' sul lettore nuovo:** accesi, il totale sale del 6% senza attese e del 3% con le attese, più del disturbo; sul vecchio circa 1-2%. Il piano li voleva uguali. La colonna "Dopo" è quindi un po' gonfiata, contro di noi.
- **La prima e l'ultima fermata, chiusura compresa,** sono dentro la tabella: insieme 2-4 millesimi, quasi tutti di UVM (`parts-ends.txt`).
- **L'ordine del lavoro:** il lettore nuovo era già scritto, e finito, quando si è fatta la misura della tabella. Il piano diceva il contrario. "Prima" è misurato sul lettore vecchio, non cambiato, e la regola del 15% era già scritta.
- **Secondo strumento** (`callgrind`, conta le istruzioni): il nostro lavoro alle fermate passa da 251 a 56 milioni di istruzioni, −78%.

## 2. Che cosa è cambiato
Un solo file: `pk_attach.cpp`, il lettore dei pacchetti dalla parte di UVM.
- **I nomi si cercano una volta sola, alla partenza.** Prima, a ogni fermata, ogni registro e ogni posto si cercava per nome in un elenco di parole. Ora è un numero in una tabella.
- **La memoria si riusa** invece di chiederla di nuovo a ogni fermata.
- **I messaggi verso il motore sono uguali byte per byte.** Motore, logica nel chip, ordine dei controlli e frasi di errore non cambiano.
- Le tabelle si fanno prima dell'inizio della misura: mezzo milione di istruzioni in più, una volta sola per corsa, contro 195 milioni in meno alle fermate. Il piano chiedeva la durata della partenza: qui ci sono le istruzioni, più precise per una differenza così piccola.

## 3. Le prove che non si è perso niente
| Prova | Esito |
| --- | --- |
| stesse domande al motore: 8 corse registrate, 3 sul chip a 22 core (1, 8, 22 agenti) e 5 su quello a 6 (buono e con 4 guasti che danno errori) | 8 su 8 uguali byte per byte; con un solo bit cambiato la prova se ne accorge |
| 12 corse buone, chip a 6 core | 12 su 12: stesse operazioni ed errori del banco di oggi |
| 28 corse con i 7 guasti del chip | 28 su 28 |
| fermate a ogni ciclo e a caso | 4 su 4 |
| 3 corse sul chip a 22 core (1, 8, 22 agenti) | 3 su 3 |
| guasti del collegamento | **128 su 128 e 95 su 95 visti**, file identici a quelli di prima, riga per riga |
| `sum_test`: 480.000 guasti a caso, 36 milioni di cicli | uscita identica a prima, byte per byte |
| `taps_test`, 1.000 prove | uguale; con uno sbaglio messo apposta se ne accorgono 418, come prima |
| 19 sbagli messi apposta nella somma e nel lettore | 19 trovati |

- Uno dei 19 sbagli sta in una riga che ora è scritta in un altro modo: è cambiato il testo cercato, non lo sbaglio (`stage.sh`).
- I chip sono stati rifatti e hanno le stesse impronte di `uvm-ring-sum`.

## 4. Il tempo
Motore vero, chip a 22 core, 5 coppie alternate, UVM da solo su un processore. Tempo di processore di tutto il programma UVM dopo il reset.

| Agenti | Prima, µs per ciclo | Dopo | Guadagno, mediana [min; max] |
| --- | --- | --- | --- |
| 1 | 0,534 | 0,471 | 13,2% [8,6; 13,4] |
| 8 | 0,845 | 0,688 | 18,3% [16,8; 20,5] |
| **22 (decide)** | 1,232 | 0,975 | **21,0% [19,5; 21,3]** |

- Tutte e 15 le coppie danno un guadagno. Con 1 agente resta sotto il 15%: lì il nostro lavoro era meno. La regola decide sul caso a 22.
- Il nastro, misura separata, dice lo stesso con 22 agenti: 21,6%.

## 5. Il conto del 4×
Motore a 5,5×, regole di `uvm-ring-sum` §6. Il costo di UVM di prima si moltiplica per nuovo/vecchio misurato qui: la mediana nel caso di mezzo, la coppia peggiore nel caso peggiore. Anche Verilator, dalla sua parte, riceve l'UVM più leggero: è la scelta contro di noi.

| Agenti | Numero basso-alto prima, mezzo; peggiore | Dopo, mezzo; peggiore | Motore più lento che basta, mezzo; peggiore | Spazio che resta a UVM, mezzo; peggiore |
| --- | --- | --- | --- | --- |
| 1 | 4,45-5,20; 4,43-5,17 | **4,49**-5,25; **4,46**-5,21 | 4,90× → 4,86×; 4,92× → 4,89× | 1,39; 1,31 µs |
| 8 | 4,27-5,52; 4,23-5,47 | **4,35**-5,64; **4,31**-5,59 | 5,11× → 5,01×; 5,15× → 5,06× | 1,02; 0,92 µs |
| 22 | 4,04-5,85; 4,02-5,52 | **4,16**-6,11; **4,13**-5,75 | 5,43× → 5,25×; 5,47× → 5,29× | 0,50; 0,41 µs (prima 0,13; 0,05) |

Con il rapporto 1,92 e 22 agenti: da 3,99 e 3,97 a **4,12 e 4,09**; motore più lento che basta 5,31× e 5,36×.

## 6. Limiti
- Il margine è **provvisorio**: motore modello, tempi di tre macchine diverse (`../uvm-attach/RISULTATI.md` §6).
- Il guadagno è misurato su questa macchina e si porta sull'altra come percentuale. Se là la memoria pesa in modo diverso, la percentuale cambia un po'.
- Vale per il nostro banco: uno scoreboard del cliente più pesante ha un costo suo, che qui non si tocca, e il guadagno in percentuale sarebbe più piccolo.
- Verilog, programmi compilati e nastri non sono nel repository.

## 7. Che cosa resta
- **Chi attacca UVM al motore da adesso** usa `uvm-light-stops/pk_attach.cpp` al posto di quello di `uvm-ring-sum`: per il motore non cambia niente.
- **Con la forma nuova del motore** si rifà solo il conto: `light4.py` e `light4.sh`.
- **Il pezzo più grosso rimasto è quello che le attese costano a UVM,** circa 55 millesimi su 138. Due strade possibili, non provate con il motore vero: meno fermate, oppure tenere sveglio il processore mentre aspetta (nella prova del revisore toglie circa 25 millesimi, ma occupa un processore). Se servono, lo decide gstack.

## 8. Revisione
Ogni giro: gstack completa, e un revisore esterno nuovo (un'altra istanza di Claude, che riceve solo i file e la domanda). I rapporti sono in `gstack/`.

| Giro | Che cosa | gstack: critici / alti / medi / bassi | Esterno: critici / alti / medi / bassi | Che cosa è cambiato |
| --- | --- | --- | --- | --- |
| 1 | piano | **pulito** 0 / 0 / 2 / 3 | **pulito** 0 / 0 / 1 / 5 | quando si chiude; i nomi interni che le prove usano restano |
| 2 | codice | **pulito** 0 / 0 / 0 / 3 | **pulito** 0 / 0 / 0 / 3 | solo gli script di prova: il nastro non aspetta più per sempre e dice se il motore fallisce |
| 3 | risultati, conti, correzioni agli script | **pulito** 0 / 0 / 2 / 4 | **pulito** 0 / 0 / 0 / 2 | solo questo foglio: l'ordine del lavoro, il peso dei contatori, la causa delle attese, la prima e l'ultima fermata |
| 4 | correzioni del 3 | (nello stesso rapporto) | **pulito** 0 / 0 / 0 / 1 | due frasi di questo foglio, con il testo e i numeri del revisore |
