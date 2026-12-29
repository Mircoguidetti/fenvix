# Pacchetti UVM su lr10 intero: risultati (29/12/2026)

**Sì. Con 22 agenti UVM il 4× regge sulla carta anche a 229,9 MHz.** Regola del foglio (mediana di 3 semi, scambio 1.919, sotto 2.447 cicli): 2.286 con la corsia, 2.360 senza.
**Con la seconda divisione del chip e la corsia regge anche con lo scambio più lungo:** 2.132 cicli a 1.919, 2.173 a 2.240, 2.442 a 2.700. Senza corsia: 2.359, 2.439, 2.486; nell'ultimo caso serve un clock di 233,5 MHz.
**UVM attaccato al motore (la forma a 5 stadi) fa le stesse cose di Verilator su lr10 intero:** 316.253 cicli, 9.019 operazioni, 0 errori, con la corsia e senza. È una prova sola (seme 1) su un chip senza guasti: i guasti sono provati solo sul chip a 6 core.

Piano e regole scritte prima: `PIANO.md`. Codice e numeri: `lab/rtl-fpga/uvm-lr10/`. 0 €: container e 4 macchine gratuite di GitHub.
**Cosa vendiamo e a chi:** ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di chip. È la riga di quando il lavoro è partito; dal 29/12/2026 la direzione è un'altra (§6).

**Parole:** *lr10* = il chip di prova con 97 core; *agente* = il pezzo del banco UVM che guarda un core o un bus; *scambio* = quanti cicli servono alle 8 FPGA per passarsi i dati a ogni ciclo del chip; *corsia* = un'unità di calcolo in più dentro ogni FPGA, per i calcoli urgenti; *divisione* = come il chip è tagliato fra le 8 FPGA.

## Cosa ha verificato / cosa NON ha verificato
- **MISURATO:** i cicli di ogni programma, che escono dal compilatore; ogni programma confrontato con il chip da stati a caso (§3); le corse intere con UVM attaccato al motore (§4).
- **DIMOSTRATO per ogni stato:** che il chip ridotto dato al compilatore è il chip intero (`same_circuit.py`, §3).
- **Calcolato due volte:** il 4×, con `cost_lr10.py` e `cost_lr10.sh`, senza codice in comune.
- **RIPORTATO:** il costo di UVM (`../uvm-light-stops/`, `../uvm-ring-sum/`, `../uvm-attach/`), Verilator su lr10 a 19,96 kHz, lo scambio di 2.240 cicli visto dal circuito della corsia in simulazione (`../lane-circuit/RISULTATI.md` §1).
- **NON verificato:**
  - **il clock.** 250 MHz non è mai stato ottenuto. 229,9 MHz è di Vivado, ma con 64 core e 14 stadi, non con 306 core e 5 stadi;
  - **quanto dura lo scambio su FPGA vere.** 1.919 è una stima, 2.240 viene da una simulazione con un viaggio fisso di 2.032 cicli. Per questo i cicli sono dati per tre scambi;
  - il limite prudente dello scambio (`exchange_bound`): per la seconda divisione sta fra 2.610 e 2.830 cicli secondo il programma. Nessun programma delle tabelle è garantito al suo limite;
  - fermare tutte le FPGA nello stesso ciclo (`stop_next`): sulla FPGA può allungare il ciclo, e il compilatore non lo conta;
  - UVM su lr10: il suo costo è misurato sul chip a 22 core. Il motore è un modello, non una FPGA.

## 1. I cicli con lo scambio previsto (1.919)
Mediana dei semi 1, 2, 3; fra parentesi i tre numeri. 8 FPGA, core a 5 stadi, istruzioni di oggi. MISURATO (`results/cycles.csv`).

| Agenti | Con la corsia (306 core) | Senza (324 core) |
| --- | --- | --- |
| 0 (già misurato) | 2.065 (2.064, 2.065, 2.080) | 2.239 (2.228, 2.239, 2.414) |
| 1 | 2.155 (2.146, 2.155, 2.197) | 2.355 (2.331, 2.355, 2.405) |
| 8 | 2.185 (2.182, 2.185, 2.188) | 2.489 (2.320, 2.489, 2.606) |
| **22** | **2.286** (2.262, 2.286, 2.311) | **2.360** (2.338, 2.360, 2.718) |

- **La regola, applicata com'era scritta:** 22 agenti stanno sotto 2.447, con la corsia e senza. Il 4× regge sulla carta anche a 229,9 MHz.
- **Il rallentamento vero** con 22 agenti è +10,7% con la corsia e +5,4% senza. Il conto di prima metteva il 15% e l'1% di operazioni.
- **Lo strumento è giusto:** con 0 agenti ridà 2.064 (corsia, seme 3) e 2.228 (senza, seme 2), i numeri già pubblicati.
- Senza corsia i semi ballano molto: 8 agenti fanno peggio di 22. È la divisione del chip, non la logica.

## 2. Con lo scambio più lungo la prima divisione non bastava
Mediana di 22 agenti; fra parentesi i tre numeri. MISURATO (`results/first-*.csv`, `second-*.csv`).

| Scambio | Prima divisione, corsia | **Seconda, corsia** | **Seconda, senza corsia** |
| --- | --- | --- | --- |
| 1.919, stima | 2.286 | **2.132** (2.100, 2.132, 2.140) | **2.359** (2.311, 2.359, 2.559) |
| 2.240, circuito della corsia in simulazione | 2.602 (solo il seme 2) | **2.173** (2.166, 2.173, 2.190) | **2.439** (2.424, 2.439, 2.575) |
| 2.700, il più lento provato | 3.092 e 3.052 (semi 1 e 2) | **2.442** (2.405, 2.442, 2.472) | **2.486** (2.360, 2.486, 2.583) |

La prima divisione senza corsia, a 2.700, fa 3.070 (solo il seme 1). A 2.700 i semi provati sono sopra ogni soglia. A 2.240 l'unico seme (2.602) è sopra 2.447 ma sotto 2.661: reggerebbe solo con un clock più alto, e la mediana manca.
Con 8 agenti la seconda divisione dà, a 1.919 e a 2.240: 2.100 e 2.160 con la corsia, 2.443 e 2.469 senza.


- **Perché saliva.** Un giro di registri che passa da due FPGA non può essere più corto dello scambio più il suo calcolo. Con la prima divisione il compilatore tagliava proprio lì: tutta la logica dei pacchetti stava in un pezzo solo.
- **Che cosa la teneva insieme:** la porta di lettura `hr_*`, che nessuno usa (UVM legge per nome); la memoria `u_mmio/head`, letta da tutti gli agenti; `stop_next`, che chiede gli errori di tutti nello stesso ciclo.
- **Il rimedio (`near.py`, `split_like.py`):** via la porta; una copia di `head` per ogni core; `stop_next` in un pezzo per agente, messi insieme dal motore. Poi si prende la divisione già misurata del chip senza UVM, e la logica di ogni agente va nella FPGA di quello che guarda. Le parole fra le FPGA scendono da 3.965 a 3.264.
- **Lo stesso rimedio con KaHyPar non basta** (3.101 cicli con lo scambio a 2.700): metteva la logica del bus mmio e la porta di quel bus in due FPGA diverse.
- **Che cosa chiede al guscio:** ogni FPGA dice alle altre i suoi pezzi di `stop_next`. Prima una FPGA diceva a tutte il risultato: un viaggio in tutti e due i casi.
- **Deciso da Claude, da rivedere.** La regola è applicata sulla prima divisione, scritta prima. La seconda è venuta dopo aver visto i numeri: sta accanto.

## 3. I programmi fanno quello che fa il chip
- **Il chip ridotto è il chip intero:** `same_circuit.py` confronta le espressioni di ogni registro, memoria e uscita. Su lr10 con 22 agenti: 184.674 uguali, 12.631 tolti e nessuno della logica dei pacchetti.
- **Ogni programma è uguale al chip** da stati a caso, letture anticipate comprese (`run_early.py`). Nessuna lettura anticipata tocca le memorie dove UVM scrive.
- **La prova è diventata più severa due volte,** perché due revisori hanno trovato cose che in 30 cicli non succedevano mai (`gstack/07`, `08`). Adesso le memorie partono piene di parole a caso, e `reach.py` cerca gli stati in cui **ogni scrittura di ogni memoria** cambia ogni suo pezzo di 16 bit (un pezzo = un'istruzione): su lr10 32.046 pezzi su 32.046, di 10.002 scritture (27.299 nei 30 cicli, gli altri in 8 stati fatti apposta).
- **Chi ha passato la prova più severa:** con 22 agenti tutti e 18 i programmi della seconda divisione, e 4 dei 10 della prima (con la corsia il seme 1 a 1.919 e i semi 1 e 2 a 2.700; senza, seme 3 a 1.919). Tutti uguali: 22 su 22. Gli altri 6 della prima divisione e quelli con 0, 1 e 8 agenti hanno passato solo la prova di prima: il lavoro si è fermato lì (§8).
- **Che cosa questa prova non vede sempre:** un'istruzione di calcolo sbagliata che conta solo in stati rari. Il revisore ha rotto un'istruzione alla volta nel chip a 6 core: circa metà delle rotture non cambia niente nei 39 stati (tante sono innocue), e 21 di 205 si vedono solo con altri 158 stati. Le corse intere del §4 aggiungono 316.253 cicli veri, ma solo per tre programmi di lr10. Una prova con più stati su lr10 costa circa 7 secondi a stato per programma: non fatta.
- Guasti scelti apposta, tutti visti: lettura anticipata vecchia, un bit girato, una scrittura di memoria persa, copie non scritte, un pezzo di `stop_next` fermo.

## 4. UVM attaccato al motore nuovo
MISURATO, solo conteggi e impronte in `results/runs.txt` (cicli finali, bit girato e prova delle scritture compresi).

| Prova | Esito |
| --- | --- |
| 6 core, chip buono, con e senza corsia | 24 corse su 24 uguali al banco di oggi |
| 6 core, 7 guasti con 1, 2, 4, 8 agenti, con e senza corsia | 56 su 56 uguali |
| 6 core, Verilator accanto, 171.084 cicli | registri e uscite uguali a ogni ciclo: programma buono e guasto, con e senza corsia, e il chip di `near.py` con la corsia. Un bit girato è visto |
| Guasti del collegamento | 128 su 128 visti con la corsia, 128 su 128 senza; le 95 nuove, con la corsia, 95 su 95 |
| **lr10 intero, 22 agenti, corsia** | **uguale a Verilator: 316.253 cicli, 9.019 operazioni, 0 errori** |
| lr10 intero, 22 agenti, corsia, seconda divisione | **uguale:** gli stessi numeri |
| lr10 intero, 22 agenti, senza corsia, seconda divisione | **uguale:** gli stessi numeri |

lr10 intero senza corsia con la prima divisione non è stato fatto girare con UVM.

## 5. Il 4×
CALCOLATO su un modello, 22 agenti, numero basso con il caso peggiore del costo di UVM. «Vecchio» è il costo di UVM della regola; «nuovo» quello più leggero di `uvm-light-stops`, che è quello di oggi.

| Programma | Cicli | Volte Verilator a 229,9 MHz (vecchio; nuovo) | A 250 MHz | Clock che basta per 4× |
| --- | --- | --- | --- | --- |
| Prima divisione, corsia, 1.919 | 2.286 | 4,23; 4,36 | 4,52; 4,67 | 214,7; 207,7 |
| Prima divisione, senza, 1.919 | 2.360 | 4,12; 4,24 | 4,41; 4,55 | 221,7; 214,5 |
| Seconda, corsia, 1.919 | 2.132 | 4,47; 4,61 | 4,77; 4,94 | 200,3; 193,7 |
| **Seconda, corsia, 2.240** | 2.173 | **4,40; 4,54** | 4,70; 4,87 | 204,1; 197,5 |
| Seconda, corsia, 2.700 | 2.442 | 4,01; 4,12 | 4,29; 4,42 | 229,4; 221,9 |
| Seconda, senza, 1.919 | 2.359 | 4,12; 4,24 | 4,41; 4,55 | 221,6; 214,4 |
| Seconda, senza, 2.240 | 2.439 | 4,01; 4,13 | 4,29; 4,43 | 229,1; 221,6 |
| Seconda, senza, 2.700 | 2.486 | **3,95**; 4,06 | 4,23; 4,36 | 233,5; 225,9 |

- `cost_lr10.py` e `cost_lr10.sh` danno gli stessi numeri in tutti i 64 casi (24 della prima divisione, 40 della seconda, 8 agenti compresi).
- Due righe stanno sul filo a 229,9 MHz (4,01): lì un clock poco più basso basta a perdere il 4×. Con la corsia e lo scambio di 2.700 il margine sulla regola è di 5 cicli (2.442 contro 2.447).

## 6. Che cosa resta valido con un motore diverso
Aggiunto il 29/12/2026: Mirco ha cambiato direzione (emulatore per chip AI grandi, con un motore nuovo). Questa parte riunisce quello che è già provato qui e negli altri fogli; **nessuna prova nuova.**

**Resta valido, qualunque sia il motore**
| Che cosa | Provato dove |
| --- | --- |
| il programma UVM a pacchetti: controllore dei risultati (scoreboard), modello e configurazione del nostro banco, agenti nuovi con gli stessi nomi, `pk_attach.cpp` | `../uvm-packets/` §1, `../uvm-attach/` §7, qui §4 |
| i messaggi fra computer e motore (vai fino a uno stop, leggi gli anelli dei pacchetti, scrivi per nome) e la somma di controllo | 128 guasti su 128 e 95 su 95 (§4) |
| la logica dei pacchetti accanto al chip: è Verilog, la compila qualunque motore che compila il chip. Risponde al chip senza passare dal computer | `../uvm-packets/` §1 |
| come misurare quanto costa UVM da solo. Il numero dipende soprattutto dal banco, ma anche dalle attese a ogni fermata, dal collegamento e dalla macchina: con un motore nuovo va rimisurato | `../uvm-light-stops/` §1 e §4 |
| le lezioni sulla divisione: una copia dei dati letti da tutti, lo stop in un pezzo per agente, la logica nella stessa FPGA di quello che guarda. Dovrebbero servire anche ad altri motori con più FPGA: provato solo con quello di oggi | §2 |
| il modo di provare: registrare una corsa in Verilator e chiedere al motore gli stessi messaggi e le stesse operazioni; `reach.py`, che trova gli stati in cui ogni scrittura avviene | §3, §4 |

**Vale solo per il motore di oggi, e va rifatto:** i cicli dei §1 e §2, le volte Verilator e i clock del §5, i programmi compilati, `names.py` ed `engine_v4.cpp` (le due parti che conoscono il formato del motore), `stop_next` detto un ciclo prima.
**Verilator come confronto:** la nuova promessa si misura contro Palladium. In questo foglio non c'è nessun numero contro Palladium.

## 7. Come si collegano i test dei clienti senza riscriverli
**Sì con i due banchi provati (il nostro e un piccolo sommatore pubblico), ma così sono lenti. Con il banco di un cliente non è provato. Per farli andare veloci una parte del banco va riscritta.** Le strade provate sono due.

| | Strada 1: il guscio | Strada 2: i pacchetti |
| --- | --- | --- |
| Che cosa fa il cliente | mette il nostro modulo al posto del chip e compila con il suo simulatore | tiene il controllore dei risultati; il resto del banco si adatta |
| Che cosa non cambia | nei due banchi provati, tutto: test, sequenze, agenti, controlli | controllore dei risultati, modello, configurazione, messaggi di errore |
| Che cosa va scritto | il guscio lo genera un programma. Alcuni banchi vanno ritoccati, alcuni chip sono rifiutati (sotto). Le asserzioni che guardano dentro il chip vanno tolte: escono in un elenco | gli agenti, le sequenze che rispondono al chip e il ciclo principale del test; e per ogni protocollo (per esempio AXI) un circuito accanto al chip che parla sui fili |
| Velocità | bassa: computer e motore si parlano a ogni ciclo. STIMATO con il motore di oggi e il banco dentro il conto: 1,4-1,7 volte Verilator a 229,9 MHz, fino a 1,8 a 250, mai ottenuti | alta: si parlano solo alle fermate. Nella corsa di lr10 del §4, 213 fermate in 316.351 cicli |
| Provato | banco UVM nostro, chip a 6 core: 44 corse su 44 uguali. Registri e memorie letti e scritti per nome, su altri chip (due processori piccoli) | banco UVM nostro, a 6 core 80 corse su 80, e lr10 intero (seme 1, chip senza guasti) |
| Fogli | `../uvm-bench-wrapper/`, `../uvm-registers/`, `../uvm-memory-write/`, `../multi-clock-wrapper/` | `../uvm-packets/`, `../uvm-attach/`, questo |

- **Il percorso per un cliente:** si parte dalla strada 1, che punta a far girare i suoi test con pochi ritocchi (quanti ne servono si vede sul suo banco), e si passa alla 2 dove serve velocità. Il guadagno grande arriva solo quando nessun pilota ferma più il motore a ogni ciclo (`../reactive-bench/` §4). Un banco a metà fra le due strade non è provato.
- **Quando la strada 1 non basta da sola** (`../multi-clock-wrapper/`, limiti): un banco che cambia un ingresso proprio sul fronte del clock va ritoccato (`<=` al posto di `=`), così come certi rapporti fra più orologi e un reset dato e tolto prima del primo fronte; alcune forme di chip, anche comuni, sono rifiutate. In questi casi il guscio si ferma o non si genera, con un messaggio. In alcuni casi non si ferma e può dare un valore diverso dal chip, a volte con un avviso, a volte senza. Quanto spesso succede non è misurato: su un processore Rocket piccolo l'avviso vale per 632 nomi su 672 (`../multi-clock-wrapper/` limiti 7 e 8, `../uvm-memory-write/` limiti 3 e 4).
- **Quanti piloti possono usare la 2:** letti 204 piloti (i pezzi che muovono i fili) in banchi pubblici, 131 rispondono al chip a ogni ciclo. Per una parte fra il 55% e il 79% di quei 131 la risposta può stare in un circuito accanto al chip (`../reactive-bench/`). È una lettura del codice, non una prova, e il campione non è il mercato.
- **Il guscio parla al motore con chiamate C standard** (`svdpi.h`). Per un motore nuovo si riscrive quello che sta sotto, non il banco del cliente.

## 8. Che cosa manca
1. **Che cosa deve saper fare il motore nuovo.** Per la strada 1: ricevere gli ingressi e dare le uscite a ogni ciclo, e leggere e scrivere per nome. Per la strada 2, quattro cose: andare avanti fino a N cicli o fino a uno stop, e dare il segnale di ripartenza (`ack`); fermare tutte le FPGA nello stesso ciclo; leggere tutti gli anelli in un viaggio solo, con le somme; leggere e scrivere registri e memorie per nome a chip fermo.
2. **I circuiti dei protocolli dei chip AI.** Oggi c'è solo quello dei due bus del nostro banco. Quali protocolli usano i chip AI dei clienti non l'abbiamo studiato qui.
3. **Un banco di un cliente vero.** Quasi tutto è provato con banchi nostri; di pubblici, uno piccolo (un sommatore, strada 1). Nessun banco di un'azienda.
4. **Altri simulatori:** provato solo Verilator. VCS, Xcelium e Questa non sono provati.
5. **Una FPGA vera:** motore, collegamento e fermate sono un modello in C++. Scrivere un registro per nome da fuori sulla FPGA vera oggi non è previsto (`../uvm-registers/`).
6. **Ripartire in minuti dopo una modifica:** niente in questo lavoro lo misura. Con la strada 2 anche il circuito dei pacchetti va ricompilato quando cambia.
7. **Quanto costa UVM con un motore molto più veloce:** con 22 agenti il banco leggero è già una parte del tempo. Più il motore è veloce, più il banco diventa il limite.

**Prove in programma e non fatte,** perché il lavoro si ferma qui: la prova più severa sui programmi elencati nel §3; la prima divisione con lo scambio più lungo per i semi che mancano; lr10 con UVM sulla prima divisione senza corsia; più stati a caso su lr10 (§3).

## 9. Revisione
La tabella dei giri è in `PIANO.md` §9, i fogli in `gstack/`. Undici giri. Codice e numeri: ultimo giro pulito (7). Foglio con la parte nuova (§6-8): letto nei giri 8-11, ultimo giro pulito per tutti e due (11). gstack completa nei giri 1, 2, 4, 6 e 11.
