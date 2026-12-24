# Togliere alla radice gli errori silenziosi del traduttore: piano, seconda strada (24/12/2026)

Avviata da Mirco il 23/12/2026 ("fai partire"). Scopo: capire **con una misura** se si può togliere la causa delle forme Verilog che il
convertitore (`lab/rtl-fpga/fase1/fnxir/converti.py`) traduce sbagliate senza avvisare. Il chip deve passare a velocità piena con il
risultato giusto: non bastano né fermarsi con un messaggio né ripiegare su Verilator. 0 €. Non si toccano `converti.py`, `n5-clock/`,
`g1-g2/`, `g0-u0/`, `fase1/`: il traduttore nuovo sta in `lab/rtl-fpga/traduttore-radice/front/`. L'innesto è un passo dopo, con il sì di Mirco.

## Cosa ha verificato / cosa NON ha verificato

Verificato (MISURATO il 24/12/2026 su GitHub, corsa 51507030077, commit `fb983846`, Verilator 5.054 non modificato; "uguale" = 0 differenze su uscite, registri e
memorie, bit per bit, in 3 corse da 150 tick, due delle quali rimettono **stati a caso** in tutti i registri a ogni tick). Una delle 16 parti non è arrivata alla fine e quattro si sono
fermate durante le raccolte (un file di prova di Verilator lo fa girare senza fine: ora ha un limite), quindi i totali sono di 15 e 11 parti:

| Prova | Circuiti | Uguali | Fermati con messaggio | **Sbagliati in silenzio** | Verilator con due risposte | In parte, senza riferimento o saltati |
| --- | --- | --- | --- | --- | --- | --- |
| File scritti da altri, 9 raccolte (gli stessi 1.651 della prima strada) | 1.549 | 1.301 | 144 | **0** | 0 | 104 |
| Raccolte intere, file mai provati prima | 16.856 | 8.150 | 252 | **0** | 1 | 8.453 (8.438 senza ingressi e uscite, cioè banchi di prova) |
| Casi noti, tutti (forme, costrutti, 9 giri di revisori) | 3.119 | 3.016 | 56 | **0** | 0 | 47 |
| Circuiti a caso, nove generatori | 42.188 | 40.337 | 1.112 | **6, corretti** | 1 | 732 |
| Prove a caso di N5 che oggi passano o si fermano | 8.156 | | | **0 perse rispetto a oggi** | | |

- I 6 sbagliati avevano 3 cause, tutte nel tempo in cui le cose succedono dentro lo stesso istante o in una divisione: un segnale scritto con `=` che fa partire un registro e ricade prima che
  quello parta (4), un anello di logica letto a metà istante da un altro processo (1), `0 / x` preso per `x / x` (1). Sono fra i casi noti. **La corsa con il codice corretto e semi nuovi è
  la 51513467307** (75.000 circuiti a caso, raccolte intere, 4.000 file di ChiBench): i suoi numeri vanno qui sopra appena finisce.
- Per confronto, sugli stessi 1.651 file il convertitore di oggi ne fa passare 424, ne sbaglia 8 in silenzio e ne ferma 879
  (`PIANO-v1-due-lettori.md`, sezione 5.4). Sul codice vero: 102 su 300 oggi, 278 su 300 con questo.
- Il banco vede gli errori: 732 errori messi apposta, uno alla volta, in 183 circuiti a caso (stessa corsa): 629 visti, 79 che non cambiano niente in nessuno stato provato, 24 non visti (96% visti
  fra quelli che cambiano qualcosa). Dei 24 ne ho guardati 16: 5 si vedono con 16 volte più tick, 11 non si vedono nemmeno in 10.000 tick, perché toccano valori che nessuno legge.
  Da allora il banco punta metà dei valori a caso su quelli con cui il circuito fa i confronti (stati, istruzioni). Su due PicoRV32: 65 visti, 3 non visti (casi molto rari), 8 che non cambiano niente.
- PicoRV32 intero (155 registri, 1 memoria, 1.104 operazioni): 0 differenze. Due PicoRV32 con due clock: 0 differenze su 310 registri e 2 memorie.
- **Il circuito che esce è più piccolo di quello di oggi** (`front/cost.py`, istruzioni FNX-W contate con il compilatore della fase 2): PicoRV32 1.620 istruzioni contro 2.362 (-31%),
  due PicoRV32 con due clock 3.526 contro 4.975 (-29%), `tre.v` 76 contro 82, porte di clock (`cg2.fir`) 37 contro 37. Su 187 file di altri con clock che passano da tutti e due: 16.867 contro 20.458 (-17,6%);
  99 ne hanno meno, 15 da 1 a 6 in più. Su 117 senza clock: 5.775 contro 6.399 (-9,8%).
- Grandezza: 64 PicoRV32 insieme (11.905 registri, 90.608 operazioni): Verilator 31 s, traduttore 13 s (con il misuratore acceso), 359 MB. Con 16 (2.977 registri) 7 s e 0,9 s: cresce
  un po' più che in proporzione.
- Dove si è cercato se esiste già: `docs/rtl-fpga/`, `lab/rtl-fpga/`, git log del ramo. Nessun altro lavoro del progetto legge l'albero di Verilator.

NON verificato (lo misura questa prova): chip interi oltre a PicoRV32; codice scritto da altri mai aperto (l'esame, sezione 5.3); quanto è veloce
il traduttore su chip da centinaia di migliaia di registri; quanto si guadagna nel motore vero con meno istruzioni (qui sono contate, non cronometrate: 5.5).

## 1. Perché si cambia strada

La prima strada teneva **due lettori** del Verilog: circt-verilog fa il circuito, Verilator è il riferimento, e un nostro programma cerca i punti
in cui non sono d'accordo. Otto giri di revisione e le prove automatiche hanno trovato 28 forme diverse, e il giro 8 altre 5 cause (rapporti
`gstack/15` e `16`). Non finivano perché la causa è una sola: **due programmi leggono lo stesso testo e ogni regola del Verilog può essere letta in due
modi**. Si può mettere una toppa per ogni regola che si conosce, non per quelle che non si conoscono. È la risposta alla domanda di Mirco "se ce ne
sono altri 200 gravi?": con due lettori sì, potevano esserci. La regola del progetto dice di cambiare metodo quando i giri trovano sempre lo stesso
tipo di problema: qui si cambia.

Era il piano B3 della prima strada: **un lettore solo, Verilator**, lo stesso che fa da riferimento.

## 2. La strada

Verilator legge il Verilog e, prima di scrivere il C++, può stampare il suo albero interno (`--dumpi-tree-json`, opzione sua: non si modifica niente).
Prendiamo l'albero **dopo il passo `active`**, dalla **stessa corsa** che scrive il C++ del riferimento. A quel punto moduli, `generate`, parametri, larghezze,
segno, `case`, funzioni, cifre X, tre stati e valori iniziali sono già decisi da Verilator, e ogni processo sta sotto i segnali che lo fanno partire.
Le forme 1-28 nascevano tutte **prima** di quel punto.

A noi resta: eseguire ogni processo con i simboli al posto dei numeri (`execute.py`), capire cosa è registro, filo, latch o memoria (`netlist.py`), seguire un tick
nello stesso ordine in cui lo segue il modello di Verilator (`moment.py`) e scrivere FNX-IR v2, che `n5-clock/fnxir2/abbassa.py` porta già alla versione 0 del motore.

| File di `front/` | Cosa fa | Righe |
| --- | --- | --- |
| `tree.py` | lancia Verilator, legge l'albero, forme dei tipi | 147 |
| `execute.py` | un processo eseguito con i simboli: assegnamenti, `if`, cicli, funzioni, indici | 542 |
| `graph.py` | le operazioni, con le semplificazioni (anche quelle che fanno costare meno il circuito nel motore) | 299 |
| `schedule.py` | in che ordine Verilator fa partire i processi, letto dal suo albero | 139 |
| `moment.py` | quanto valgono i fili in un momento del tick | 218 |
| `netlist.py` | registri, latch, memorie, clock, reset, ordine dei fronti, scrittura del FNX-IR | 1.037 |
| `bench.py`, `check.py` | il giudice: modello di Verilator e FNX-IR fianco a fianco | 583 |
| `known.py`, `public.py`, `fuzz.py`, `gen_clocks.py`, `gen_order.py`, `gen_chain.py`, `mutants.py`, `regress.py`, `sample.py`, `exam.py`, `cost.py`, `test_graph.py` | le prove | 842 |

**Regole.**
- R1. **Mai indovinare.** Un nodo dell'albero che il traduttore non conosce ferma con riga e motivo. Non c'è un ramo "altrimenti".
- R2. **L'ordine fra i processi si legge, non si indovina.** Quando un processo con clock scrive con `=` un filo che un altro legge sullo stesso fronte, o due processi scrivono gli stessi
  bit, lo standard non dice chi viene prima, ma Verilator un ordine lo sceglie sempre. Lo leggiamo dal suo albero del passo `sched`, della stessa corsa (`schedule.py`), e facciamo lo stesso.
  Se nell'albero le istruzioni di un processo non si trovano, o due processi sono mescolati, ci si ferma. Quanti valori dipendono da quest'ordine è scritto accanto al risultato.
- R2b. **Valori di passaggio.** Quando la logica gira in tondo (anche solo per Verilator, che guarda le variabili intere e non i bit) il suo modello la ripassa più volte e i fili hanno per un
  attimo un valore sbagliato. Se quel filo fa partire un processo, chiude un latch, entra in un altro giro o è letto da un processo che parte a metà dell'istante, il valore di passaggio può restare dentro: ci si ferma. MISURATO: spegnendo questo controllo,
  su 880 circuiti a caso del generatore dell'ordine 15 danno un valore diverso da Verilator, e il controllo li aveva segnalati tutti e 15. Ne ferma anche altri che sarebbero giusti (sui
  152 file TransFuzz riprovati: 10).
- R3. Più clock: prima si prova il modo in cui ogni clock va per conto suo (circuito più piccolo); se una sola condizione non è **dimostrata** si rifà da capo con il modo generale,
  dove ogni fronte di ogni clock è un tick. Nessuna condizione si dà per buona perché "di solito è così": uno degli errori trovati con i circuiti a caso era una di queste.
- R4. Dove il C++ di Verilator non ha un valore suo (bit oltre la fine di un vettore largo, spostamenti più larghi del tipo C++) o ha un errore provato (`~(a != b) >> n` a 32 bit: il
  suo C++ fa entrare degli uno, lo standard vuole zeri) il traduttore dà il valore dello standard. Questi valori si riconoscono **per costruzione**: una seconda traduzione mette lì
  un numero diverso, e solo se le nostre due traduzioni non sono d'accordo la differenza si conta a parte, con il numero di circuiti scritto accanto al risultato.

## 3. Cosa resta fuori

Fermate dei 1.651 file di altri (MISURATO, 164): quasi tutte sono cose che non diventano un circuito, scritte nei test dei simulatori (classi 32 e simili, numeri con la virgola
e testi circa 25, `$random` 5, `$time`, code). Quelle che possono capitare in un chip vero, dalle 12 su 300 di ChiBench:

| Forma | Quante (su 300 di codice vero) | Cosa serve |
| --- | --- | --- |
| porta `inout` sul modulo più alto | 4 | separare la porta in tre (entra, esce, abilita): Verilator ha già l'opzione |
| `=` in un processo con clock, letto da un altro sullo stesso fronte | 3 | **fatto** il 24/12: l'ordine si legge dall'albero (R2) |
| anello di registri che si fanno partire a vicenda | 1 | niente: va guardato caso per caso |
| memoria scritta a pezzi in troppi modi, `assign` dentro un `always`, confronto fra numeri con la virgola, costante con la virgola | 1 l'una | lavoro normale |

Fermate nuove, aggiunte dopo il giro 9 perché lì il risultato dipende da come Verilator è fatto dentro (contate sui circuiti a caso, che ne sono pieni apposta; quante nel codice vero lo dice la
tabella in cima): un registro scritto in un punto con `=` e in un altro con `<=` e letto da un altro processo; gli anelli di logica della regola R2b; una memoria scritta prima del primo fronte di
clock; una divisione `x / x` che Verilator ha fuso con un'altra uguale.

In più: caricare la memoria da file (`$readmemh`) non è nei conti, perché i file che toccano il computer si saltano per sicurezza. Per i chip veri serve ed è nella sezione 5.4.

## 4. Il giudice

- Riferimento: i file **originali** compilati da Verilator con le opzioni del progetto; il C++ viene dalla stessa corsa dell'albero, ma lo esegue il C++, non noi.
- Ingressi e stati a caso, ma metà delle volte con i valori che il circuito cerca (`bench.aimed`: i numeri con cui fa un confronto, seguiti all'indietro fino a ingressi e registri): uno stato
  con un bit acceso su otto, o un'istruzione, a caso non uscirebbe quasi mai.
- A ogni tick si confrontano tutte le uscite prima del fronte e tutti i registri e le memorie dopo. Una differenza si annota e poi si rimette il valore di Verilator, così un errore
  non ne nasconde un altro.
- Tre corse: ingressi a caso; stato a caso in tutti i registri e le memorie a ogni tick; stato a caso passando anche da `abbassa.py` (la strada vera fino al motore).
- I nomi non confrontati si stampano, `NOT COMPARED`, e il circuito va in una colonna a parte ("in parte"), non fra gli uguali.
- **Verilator che dà due risposte.** Per confrontare i registri il riferimento li tiene tutti pubblici, e questo cambia l'ordine di qualche processo. Quando c'è una differenza si rifà il confronto con Verilator
  senza ottimizzazioni e senza variabili pubbliche: se una delle due dà i nostri valori, il circuito non ha un risultato solo e si conta a parte. Al contrario, `FRONT_PLAIN` confronta anche un circuito uguale
  con il Verilator che userebbe un cliente, solo sulle uscite: MISURATO su 826 file di altri, 0 differenze; su 200 circuiti a caso 9: 7 con una
  corsa fra processi, 1 con `0 / 0`, 1 con un clock fatto da un ingresso che vale già 1 al primo istante.
- **Limiti dichiarati del banco:** la prima valutazione, prima di ogni fronte, si confronta solo con le variabili pubbliche accese; un'uscita che è il clock stesso non si confronta; un registro scritto
  sia con il clock sia fuori non si confronta (il circuito va in "in parte").
- Un circuito che supera 60 secondi o 3 GB si rifà da solo con 4 volte il tempo e 6 GB; se non basta è "lento" e la prova non è superata.
- **Limite dichiarato:** lettore e riferimento sono lo stesso programma. Se Verilator legge male un file, noi lo leggiamo male allo stesso modo e la prova non lo vede. Per Mirco è la
  scelta giusta: chi passa da Verilator a noi vuole **lo stesso risultato di Verilator**. Gli errori noti di Verilator sono pubblici e li corregge chi lo mantiene.

## 5. Prove e criteri, fissati prima di misurare

Conta come errore: *diverso* e *guasto* (il traduttore muore). "Senza riferimento" = Verilator rifiuta il file o il suo modello si ferma. Un modulo uguale in cui meno di metà dei
bit di uscite e registri si muove è "poco provato" e non entra fra i confrontati.

### 5.1 Casi noti e circuiti a caso
`known.py`: tutti i circuiti noti, con l'esito scritto in `casi/known.tsv`. `fuzz.py`: **45.000 circuiti a caso mai usati**, nove generatori a turno (gli ultimi due: `gen_order.py`, dove l'ordine dei
processi conta, e `gen_chain.py`, che collega fra loro da 2 a 4 circuiti degli altri).
**Criterio:** 0 diversi e 0 guasti. Uno diverso: si trova la causa, si corregge, e si rifanno tutti con semi nuovi. `mutants.py`: 200 circuiti con 4 errori ciascuno, almeno 95%
visti fra quelli che cambiano qualcosa.

### 5.2 Le raccolte intere (lotto di lavoro)
Tutti i file di Yosys, Verilator, ivtest, sv-tests, VTR, VlogHammer, Verismith e TransFuzz (19.041 dopo aver tolto quelli già visti e i doppioni), più 4.000 file di ChiBench: posti 0-4.000 dell'ordine a caso con seme 20261223
(`sample.py`). Si guarda, si corregge, si rifà finché è a 0.

### 5.3 L'esame: codice vero mai aperto
Posti da 4.000 in poi dello stesso ordine, quindi mai visti da nessuno, un modulo a caso per file, finché i confrontati sono almeno **3.000** (circa 10.000 file dei 42.866 di ChiBench con testo diverso: STIMATO, il 43% dei file ha un
modulo utile e circa l'85% passa). Si apre **una volta sola**, quando 5.1 e 5.2 sono a 0. **Vale la prima corsa.** 0 errori su 3.000 vuol dire, con sicurezza al 95%, meno di 1 modulo
sbagliato su 1.000 fra quelli come ChiBench. Anche un solo errore: si toglie la causa, si rifà tutto, e serve un secondo esame con i posti dopo (il limite diventa 1,23 su 1.000). I
doppioni si tolgono con l'impronta del file e del modulo; i file di ivtest dentro ChiBench non si usano.

### 5.4 Chip interi
I 22 chip scelti e scaricati **prima** (tabella in `PIANO-v1-due-lettori.md`, sezione 5.3 A: SERV, tre RISC-V, Ibex, CV32E40P, AES, SHA-256, UART, Ethernet, FIFO a due clock, crossbar e DMA
AXI...), mai passati da nessun traduttore, più i tre del progetto (PicoRV32 con il firmware, due PicoRV32, `async_fifo`). Reset come scritto là. **Criterio:** 0 diversi; quelli fermati si
elencano con il motivo, che è la lista del lavoro dopo. Obiettivo dichiarato: almeno 15 su 22 passano (la prima strada ne avrebbe fermati 18-19).

### 5.5 Nessuna regressione e velocità
- I controesempi e i test di N5 e le sue 2.200 prove a caso già salvate (`n5-clock/fuzz/esiti/`): quello che oggi passa deve passare. Si ammette solo la fermata per una corsa (R2), elencata per nome.
- La porta di clock (`ICG` / `EICG_wrapper`): oggi FNX-IR v2 la tiene come porta (`D12`), per non far girare la logica ferma; il traduttore nuovo la traduce in un "se" dentro il registro.
  MISURATO su `cg2.fir` con la cella di rocket-chip: 37 istruzioni contro 37, 0 differenze (prima della correzione del 24/12 erano 118: non si accorgeva che un latch chiuso non può più cambiare).
- Istruzioni FNX-W (`front/cost.py`) del circuito nuovo contro quello di oggi, su PicoRV32, `async_fifo` e i chip che passano da tutti e due. **Criterio:** mai più di oggi; se un chip ne ha di
  più si trova dove e si toglie. La velocità del motore dipende da questo conto.
- Tempo del traduttore su un chip grande (Gemmini o Rocket, già nel progetto): si riporta; se supera 30 minuti o 12 GB si scrive cosa va cambiato.

### 5.6 Esito
**Riesce:** 5.1, 5.3 e 5.4 a 0 errori e 5.5 vera. Si propone a Mirco l'innesto. **Riesce in parte:** 0 errori ma 5.5 non vera o meno di 15 chip: si dice cosa manca, con la stima. **Non
riesce:** l'esame trova errori due volte di fila. Allora si dice a Mirco quanti, e si passa alla sezione 7.

## 6. Lavori, stime e dove girano

| Lavoro | Stima | Motivo |
| --- | --- | --- |
| Traduttore, banco, generatori | fatto, circa 9 h | 2.900 righe |
| Raccolte ed esame (`sample.py`, `exam.py`, workflow) e correzioni | 6 h | 3-4 forme nuove da 1 h l'una (finora circa 1 ogni 1.000 circuiti nuovi, tutte nei clock e nei reset) |
| Chip interi: elenchi dei file, `inout`, `$readmemh`, correzioni | 6 h | i 22 chip hanno cartelle diverse |
| Regressioni N5 e conto delle operazioni | 3 h | i programmi di N5 ci sono, cambia solo il traduttore |
| Revisioni e risultati | 4 h | |

Totale che manca: circa 19 h (STIMATO).

**Dove gira.** Costo MISURATO qui: 0,7 s di processore a circuito confrontato (12,5 s con la prima strada), 1.651 file in 287 s con 4 processori.

| Prova | Qui (4 processori) | Su GitHub (16 macchine gratuite) | Scelta |
| --- | --- | --- | --- |
| 45.000 circuiti a caso | circa 100 min | circa 7 min più 1-6 di strumenti | **GitHub** |
| Raccolte intere, 23.000 file | circa 60 min | circa 5 min più strumenti e file | **GitHub** |
| Esame, 10.000 file | circa 25 min | circa 3 min più strumenti | **GitHub**, così resta il registro pubblico della prima corsa |
| Casi noti, 3.340 | circa 13 min | circa 1 min più strumenti | qui i toccati, GitHub tutti |
| Chip interi, N5, velocità | 1 h | nessun guadagno: pochi casi grandi | qui |

Il risultato è uguale o diverso e non dipende dalla macchina; prima di fidarsi si rifanno nei due posti i 1.651 file già misurati e gli esiti devono essere gli stessi. Workflow
`.github/workflows/traduttore-radice.yml`: parte solo quando cambia `github/corsa.txt` o `github/parti.json`; risultati letti dalle righe stampate; memoria sotto 1 GB a caso su 16.
I file degli altri sono dati: si danno a Verilator, non si eseguono; quelli che chiamano il sistema (`$fopen`, `$system`, DPI) si saltano; il workflow ha solo il permesso di leggere.

## 7. Piano B

| Piano | Quando | Cosa | Stima |
| --- | --- | --- | --- |
| B1 | l'ordine dei processi torna sbagliato in un altro giro di revisione | non ricostruire più il tick: eseguire con i simboli direttamente le funzioni `_eval*` dell'albero `sched`, cioè il programma stesso di Verilator. L'ordine è giusto per costruzione, anelli compresi. Costa un circuito più grande e più lavoro per le memorie | 3-5 g |
| B2 | il FNX-IR nuovo costa troppe operazioni | passare le operazioni dal semplificatore del compilatore del motore prima di contarle, o tenere le porte di clock come oggi | 2-4 g |
| B3 | Verilator cambia il formato dell'albero | si resta su 5.054, che è la versione del riferimento; si aggiorna quando serve, rifacendo le prove | 1-2 g a versione |

Tutte STIMATE.

## 8. Cosa si consegna
`front/` con le prove, `casi/known.tsv`, gli elenchi con gli esiti delle raccolte (nomi, senza i loro file), `RISULTATI.md` con passa, fermato, diverso e i motivi, i rapporti in `gstack/`.

## 9. Revisioni

| Giro | gstack `plan-eng-review` | Revisore esterno | Esito |
| --- | --- | --- | --- |
| 1-7 | vedi `PIANO-v1-due-lettori.md` | | prima strada |
| 8 | `gstack/15`: 5 critici, 3 alti, 4 medi, 4 bassi | `gstack/16`: 5 cause di valore sbagliato e 2 falsi allarmi del banco | non pulito, sempre lo stesso tipo di problema: **cambiato metodo**. I 2.055 file dei due revisori sono in `casi/giro8/` e con la strada nuova nessuno è sbagliato |
| 9 | `gstack/17`: 5 critici, 1 alto, 6 medi, 4 bassi | `gstack/18`: 5 critici, 3 medi, 5 bassi | non pulito. Quattro cause vere, tutte sull'**ordine** fra processi (clock fatti con `=`, due scritture della stessa memoria, anelli di logica, un latch), e tre punti ciechi del banco (moduli tenuti separati, registri mai scritti, clock che non salivano mai insieme). **Cambiato metodo:** l'ordine non si deduce più, si legge da Verilator; un generatore apposta per l'ordine e uno che unisce i circuiti; il banco conta a parte quello che non confronta |
