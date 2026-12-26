# Togliere alla radice gli errori silenziosi del traduttore: piano, seconda strada (24/12/2026)

Avviata da Mirco il 23/12/2026 ("fai partire"). Scopo: capire **con una misura** se si può togliere la causa delle forme Verilog che il
convertitore (`lab/rtl-fpga/fase1/fnxir/converti.py`) traduce sbagliate senza avvisare. Il chip deve passare a velocità piena con il
risultato giusto: non bastano né fermarsi con un messaggio né ripiegare su Verilator. 0 €. Non si toccano `converti.py`, `n5-clock/`,
`g1-g2/`, `g0-u0/`, `fase1/`: il traduttore nuovo sta in `lab/rtl-fpga/traduttore-radice/front/`. L'innesto è un passo dopo, con il sì di Mirco.

> **Stato al 26/12/2026: manca un giro di revisione pulito.** Le prime venti letture del giro 12 non erano pulite; i loro rilievi, e quelli di una ricerca a parte, sono corretti. La ventunesima lettura e la corsa su GitHub devono ancora dire se è pulito.
> A che punto è ogni cosa: `CONSEGNA.md`. Finché il giro 12 non è pulito gli "0 sbagliati in silenzio" qui sotto valgono per i circuiti provati, non per il Verilog in generale.

## Cosa ha verificato / cosa NON ha verificato

Verificato (MISURATO il 24/12/2026 su GitHub, corsa 51513467307, commit `3b92586d`, tutte e 16 le parti finite, Verilator 5.054 non modificato; "uguale" = 0 differenze su uscite,
registri e memorie, bit per bit, in 3 corse da 150 tick, due delle quali rimettono **stati a caso** in tutti i registri a ogni tick):

| Prova | Circuiti | Uguali | Fermati con messaggio | **Sbagliati in silenzio** | Il traduttore muore | Verilator con due risposte | In parte, senza riferimento o saltati |
| --- | --- | --- | --- | --- | --- | --- | --- |
| File scritti da altri, 9 raccolte (gli stessi 1.651 della prima strada) | 1.651 | 1.388 | 153 | **0** | 0 | 0 | 110 |
| Raccolte intere, file mai provati prima | 18.422 | 8.910 | 290 | **0** | 0 | 1 | 9.221 (9.205 senza ingressi e uscite, cioè banchi di prova) |
| Codice vero, 4.000 file di ChiBench (il lotto di lavoro) | 4.000 | 1.452 | 86 | **0** | 0 | 1 | 2.461 (2.433 senza un modulo con ingressi e uscite, o doppioni) |
| Casi noti, tutti (forme, costrutti, 9 giri di revisori) | 3.338 | 3.224 | 63 | **0** | 0 | 2 | 49 |
| Circuiti a caso, nove generatori | 84.000 | 77.481 | 4.961 | **6** | **2** | 395 | 1.155 |
| Prove a caso di N5 che oggi passano o si fermano | 8.700 | | | **0 perse rispetto a oggi** | | | |

- **Quella corsa non è pulita: 6 diversi e 2 guasti, il criterio 5.1 non era raggiunto.** Dei 6 diversi, 4 hanno una causa vera (la condizione `iff` che passa da un anello di logica), uno era un
  falso allarme del banco (`2 ** n` oltre 32 bit) e uno un circuito a due risposte. I 2 guasti: un clock rimasto senza registri. Un settimo sbagliato, della stessa causa, era uscito nella
  corsa prima (51507030077, circuito `6011560`) in una parte non finita, e qui non era scritto. Il giro 10 di revisione ha trovato le stesse cause e un'altra (`$past`, `$rose` e `$sampled` in un
  processo che parte da un clock fatto dentro). **Sono tutte corrette** e sono fra i casi noti (`casi/round10/`, 62 circuiti).
- **Quarta corsa, con quel codice** (51530703716, commit `52ee9a48`, 16 parti su 16 finite): 90.408 circuiti a caso: 78.872 uguali, 8.554 fermati, **1 diverso**, 0 guasti, 2.248 due risposte,
  733 senza riferimento. Raccolte 18.422: 8.878 uguali, 288 fermati, 0 diversi. ChiBench 4.000: 1.449 uguali, 85 fermati, 0 diversi. Casi noti 3.403: 1 esito inatteso (uno che prima passava ora si ferma).
  8.700 prove di N5: 0 perse. Errori messi apposta, 760: 684 visti, 5 rari, 7 non visti, 64 che non cambiano niente. Le due risposte sono di più perché 28.204 circuiti a caso e tutte le raccolte
  si confrontano anche con il Verilator di un cliente. **Non è pulita**: il circuito diverso e il caso inatteso sono in `CONSEGNA.md`.
- **Quinta e sesta corsa** (51563996605, commit `ca172406`; 51583075820, commit `312ce890`; tutte le parti finite). Sesta: 110.204 circuiti a caso, 3 diversi, 5 senza avviso, 0 guasti; raccolte 18.422 e ChiBench
  4.000: 0 diversi, 1 guasto, 1 troppo lento; casi noti 3.768: 0 esiti inattesi; 8.700 prove di N5: 0 perse; errori messi apposta 776: 680 visti, 6 rari, 11 non visti, 79 che non cambiano niente. I 3 diversi erano falsi
  allarmi del banco, i 5 un avviso che mancava: corretti. La **settima** (51601031906, commit `1502b58d`) è stata fermata a 8 parti su 17 perché il codice era cambiato: 10 senza avviso e 1 guasto, corretti.
  L'**ottava** (51617964605, commit `02f90194`) è stata fermata per lo stesso motivo: nelle prime 14 parti su 28 ha segnalato 92 circuiti. La causa più seria era un valore sbagliato in silenzio: un latch che aggiunge al suo
  valore vecchio (`y = y | t`) e che può prendere un valore di passaggio. Tutti corretti. I totali sono in `casi/round12/github_runs/totals.txt`.
- Le 395 "due risposte": 388 vengono dai 9.000 circuiti confrontati anche con il Verilator che userebbe un cliente (sezione 4).
- Per confronto, sugli stessi 1.651 file il convertitore di oggi ne fa passare 424, ne sbaglia 8 in silenzio e ne ferma 879
  (`PIANO-v1-due-lettori.md`, sezione 5.4). Sul codice vero: 102 su 300 oggi, 278 su 300 con questo.
- Il banco vede gli errori: 776 errori messi apposta, uno alla volta, in circuiti a caso (stessa corsa): 676 visti, 6 visti solo con più tick, 8 non visti, 86 che non cambiano niente in nessuno
  stato provato (98% visti fra quelli che cambiano qualcosa). Il revisore esterno del giro 10, con errori suoi: 259 visti su 261 visibili. Su due PicoRV32: 65 visti, 3 non visti (casi molto rari), 8 che
  non cambiano niente.
- PicoRV32 intero (155 registri, 1 memoria, 1.104 operazioni): 0 differenze. Due PicoRV32 con due clock: 0 differenze su 310 registri e 2 memorie.
- **Il circuito che esce è più piccolo di quello di oggi** (`front/cost.py`, istruzioni FNX-W contate con il compilatore della fase 2): PicoRV32 1.620 istruzioni contro 2.362 (-31%),
  due PicoRV32 con due clock 3.526 contro 4.975 (-29%), `tre.v` 76 contro 82, porte di clock (`cg2.fir`) 37 contro 37. Su 187 file di altri con clock che passano da tutti e due: 16.867 contro 20.458 (-17,6%);
  99 ne hanno meno, 15 da 1 a 6 in più. Su 117 senza clock: 5.775 contro 6.399 (-9,8%).
- Grandezza: 64 PicoRV32 insieme (11.905 registri, 90.608 operazioni): Verilator 31 s, traduttore 13 s (con il misuratore acceso), 359 MB. Con 16 (2.977 registri) 7 s e 0,9 s: cresce
  un po' più che in proporzione. Quando i pezzi con un clock loro sono tanti cresce di più (dalla settima lettura): 4.000 istanze di un registro 9 s (misurato il 25/12 con altri lavori sulla macchina; prima 32), 8.000 istanze 62 s (prima 224); una tabella di 128 x 128 bit con un processo per riga 17 s (prima 234).
  Reti a stadi con una tabella in un solo processo (dalla nona lettura): ordinamento di 96 valori 3,5 s (prima 95,7), farfalla di 1.024 punti 3,9 s (prima 103,4). `axis_baser_rx_64` di verilog-ethernet 20 s (prima 121,5).
  Un processo per bit o per riga (dall'ottava lettura): vettore di 2.048 bit 3,4 s (prima 248), array di 1.024 righe 1,6 s (prima 28), banco di 256 registri con 4 byte ciascuno circa 2 s (prima 54), tabella 64 x 64 con un processo per bit 15 s (prima non finiva). Un solo processo che scrive un bit alla volta (dalla decima lettura): array 64 x 64 0,6 s (prima 17,4), 256 x 16 1 s (prima oltre 100), vettore di 2.048 bit 3 s (prima 14), di 4.096 bit 14 s (prima 70), sommatore a prefissi da 128 bit 0,4 s (prima 24,5). Resta lenta una tabella **in logica** con un `always_comb` per colonna: 64 x 64 in 57 s.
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
| `tree.py` | lancia Verilator, legge l'albero, forme dei tipi, quali cicli restano nel Verilator di un cliente | 266 |
| `cxx.py` | dove il C++ di Verilator non vale quello che dice il suo albero (dall'ottava lettura) | 306 |
| `standard.py` | dove Verilator, e noi con lui, non fa quello che dice lo standard (dalla dodicesima lettura) | 1.036 |
| `early.py` | quali divisioni della sorgente Verilator ha tolto, processo per processo (dall'undicesima lettura) | 105 |
| `execute.py` | un processo eseguito con i simboli: assegnamenti, `if`, cicli, funzioni, indici | 762 |
| `graph.py` | le operazioni, con le semplificazioni (anche quelle che fanno costare meno il circuito nel motore) | 553 |
| `schedule.py` | in che ordine Verilator fa partire i processi, letto dal suo albero | 132 |
| `moment.py` | quanto valgono i fili in un momento del tick | 255 |
| `netlist.py` | registri, latch, memorie, clock, reset, ordine dei fronti, scrittura del FNX-IR | 2.066 |
| `bench.py`, `check.py` | il giudice: modello di Verilator e FNX-IR fianco a fianco | 712 |
| `by_hand.py`, `cost.py`, `covered.py`, `exam.py`, `fuzz.py`, `gen_chain.py`, `gen_clocks.py`, `gen_corners.py`, `gen_init.py`, `gen_mix.py`, `gen_moments.py`, `gen_order.py`, `gen_rare.py`, `gen_twice.py`, `gen_zero.py`, `guarded.py`, `known.py`, `mutants.py`, `other_simulator.py`, `past_end.py`, `public.py`, `regress.py`, `sample.py`, `scale.py`, `standard_check.py`, `test_graph.py`, `typed_check.py`, `variants.py` | le prove | 2.980 |

**Regole.**
- R1. **Mai indovinare.** Un nodo dell'albero che il traduttore non conosce ferma con riga e motivo. Non c'è un ramo "altrimenti".
- R2. **L'ordine fra i processi si legge, non si indovina.** Quando un processo con clock scrive con `=` un filo che un altro legge sullo stesso fronte, o due processi scrivono gli stessi
  bit, lo standard non dice chi viene prima, ma Verilator un ordine lo sceglie sempre. Lo leggiamo dal suo albero del passo `sched`, della stessa corsa (`schedule.py`), e facciamo lo stesso.
  Se nell'albero le istruzioni di un processo non si trovano, o due processi sono mescolati, ci si ferma. Quanti valori dipendono da quest'ordine è scritto accanto al risultato.
- R2b. **Valori di passaggio.** Quando la logica gira in tondo (anche solo per Verilator, che guarda le variabili intere e non i bit) il suo modello la ripassa più volte e i fili hanno per un
  attimo un valore sbagliato. Se quel filo fa partire un processo (anche solo nella sua condizione `iff`), chiude un latch, entra in un altro giro o è letto da un processo che parte a metà dell'istante, il valore di passaggio può restare dentro: ci si ferma. MISURATO: spegnendo questo controllo,
  su 880 circuiti a caso del generatore dell'ordine 15 danno un valore diverso da Verilator, e il controllo li aveva segnalati tutti e 15. Ne ferma anche altri che sarebbero giusti (sui
  152 file TransFuzz riprovati: 10).
- R2c. **`$sampled`, `$past`, `$rose`, `$fell`, `$stable`, `$changed`.** Verilator copia quei valori all'inizio della sua valutazione, prima di ogni processo. Facciamo lo stesso, anche quando il processo
  parte da un clock o da un reset fatto dentro il circuito (il valore di prima sta in un registro aggiunto). Se il filo cambia insieme a un ingresso, il risultato dipende da quali fili Verilator ha
  tenuto: ci si ferma.
- R3. Più clock: prima si prova il modo in cui ogni clock va per conto suo (circuito più piccolo); se una sola condizione non è **dimostrata** si rifà da capo con il modo generale,
  dove ogni fronte di ogni clock è un tick. Nessuna condizione si dà per buona perché "di solito è così": uno degli errori trovati con i circuiti a caso era una di queste.
- R4. Dove il C++ di Verilator non ha un valore suo (bit oltre la fine di un vettore largo, spostamenti più larghi del tipo C++) il traduttore dà il valore dello standard. Questi valori si riconoscono **per costruzione**: una seconda traduzione mette lì
  un numero diverso, e solo se le nostre due traduzioni non sono d'accordo la differenza si conta a parte, con il numero di circuiti scritto accanto al risultato.
- R5. **Se Verilator può dare due risposte, il traduttore lo dice** (dal giro 11). Le opzioni di Verilator cambiano l'ordine di qualche processo e il primo istante: noi diamo di regola i valori del Verilator con le
  variabili pubbliche (non sempre: quando una funzione non dà un valore su ogni strada, o Verilator perde un valore, diamo quello dello standard, che è anche quello di `-O0`), e per ognuna di queste forme esce un avviso accanto al circuito (`Netlist.notes`): ordine fra processi che scrivono e leggono sullo stesso fronte; processi che partono prima del
  primo fronte; reset attivi alti che devono partire da 0; registri oltre 64 bit scritti a pezzi che dipendono da sé stessi; `initial` che legge quello che un altro scrive dopo; variabili di funzione lette
  prima di avere un valore; letture e scritture oltre la fine; spostamenti troppo larghi; `0 / 0`; un latch nello stesso vettore di ciò che lo chiude; un latch in un vettore di cui lo stesso processo scrive sempre altri bit (il passo `dfg` di Verilator lo perde);
  un vettore scritto e poi riletto nello stesso processo anche in bit di altri; un salto (`return`, `break`...) da dentro un `if`; un processo con una lista di segnali incompleta che Verilator prende per logica;
  un registro scritto con `<=` e riletto in un ciclo che Verilator tiene come ciclo (il passo `life-post` lo scrive subito); un filo letto in un processo con clock dopo aver scritto con `=` ciò di cui è fatto; l'`output` di un task che richiama sé stesso (sbaglia solo `-O0`); uno spostamento `>>>` di una quantità più larga di 32 bit; una variabile letta su una strada e scritta prima, nel testo, su un'altra; una variabile con un valore da un `initial` e un altro da logica diventata costante; un filo letto fra due scritture della variabile di cui è fatto; un pezzo di un campo preso oltre la fine; un filo letto in un processo con clock **prima** di scrivere con `=` ciò di cui è fatto (il passo `split` può tagliare il processo in due e far partire prima la seconda parte); un processo che parte dallo stesso clock con due nomi e due `iff` diversi; un processo che con `-O0` parte prima del primo fronte e che gli altri Verilator hanno tolto, perché il suo segnale non cambia mai; un `initial` che legge un filo che non cambia mai (con `-O0` può partire prima che il filo abbia il suo valore); un registro scritto con `<=` da un `initial` e, in un ciclo che Verilator tiene come ciclo, da un processo con clock o dall'`initial` stesso (scrive solo l'ultimo giro); un latch chiuso da un filo fatto nello stesso processo che legge il latch (con `-O0` il processo resta intero e il latch può essere guardato una volta di più, ancora aperto). Una differenza con il Verilator di un cliente **senza** avviso conta come errore (sezione 5).
  **Dall'ottava lettura c'è un controllo solo per gli errori del C++** (`cxx.py`), al posto di un avviso per ogni forma: legge l'ultimo albero di Verilator (passo `cast`), da cui il C++ esce operatore per operatore, e segue le regole del C++ sui tipi. Trova: un `int` negativo spostato a
  destra o portato a 64 bit (`{op, diff[31]}` con `diff` differenza di due elementi piccoli di un array); un conto fatto su 32 bit dove ne servono 64 (`base ** n` con la base che vale 2); una parola di un vettore letta prima di averla scritta. Dalla nona lettura anche: il riporto di un conto oltre 64 bit che Verilator non pulisce. Lo fa su tre modelli: quello di un cliente, lo stesso con `-O0`, quello con le variabili pubbliche; l'avviso dice quale sbaglia. Dalla dodicesima corsa anche: una variabile di servizio scritta a pezzi, che Verilator non pulisce mai oltre la sua larghezza (con `-O0`). Vede solo gli errori che si leggono dall'ultimo albero.
  Il numero più piccolo di 32 o 64 bit diviso -1, con i due numeri costanti: il valore è quello dello standard, con un avviso. Con numeri che cambiano il C++ di Verilator dà 0, e noi con lui; ma in un processo con pochi bit d'ingresso, che Verilator trasforma in una tabella, il suo cliente vede il numero più piccolo: l'avviso lo dice (dalla decima lettura; prima qui era scritto "0 in ogni modo", ed era falso). Una divisione che Verilator ha già risolto da solo (`x / x`, `(a + k) / a` con `k` che vale 0, due registri sempre uguali): l'avviso c'è, perché `-O0` per 0 / 0 dà 0. **Dall'undicesima lettura** non si riconosce più la forma: `early.py` conta, processo per processo e copia per copia del modulo, quali divisioni della sorgente mancano dall'albero finale.
  **Dalla dodicesima lettura c'è un altro tipo di avviso** (`standard.py`): forme dove Verilator non fa quello che dice lo standard e noi facciamo come lui, perché è con lui che il cliente ci confronta. Nessun confronto con Verilator le può vedere: le ha trovate un'altra ricerca, usando un secondo simulatore. Sono: un `always @*` che chiama una funzione che legge altre variabili; un processo che parte da un pezzo di un segnale, o da un conto fatto con un segnale, se Verilator ne fa logica; due `iff` diversi sullo stesso segnale; un ingresso di un modulo lasciato scollegato, un filo, un'uscita o un `logic` che non è un registro, che nessuno guida, anche solo in qualche bit; cifre `z` e porte a tre stati; una guida con una forza (`pull1`, `weak0`); un ritardo (`#1`), che per noi, come per Verilator con `--no-timing`, non fa passare tempo (non esce per `q <= #1 d` se tutto parte dallo stesso clock: lì nessuno se ne accorge); un parametro senza tipo; un indice con più bit di quelli che servono, in scrittura (anche calcolato, `m[i + 1]`, che per lo standard ha 32 bit; convertito, `m[int'(a)]`; con un campo dopo, `m[i + 1].valid`; e costante, `m[20]`); un segnale scritto più volte con `=` nello stesso processo, che può salire e scendere nello stesso istante. Dalla quindicesima lettura anche: un confronto `=== 1'bz` con un segnale che non può essere `z` (0 risulta uguale a `z`); un confronto `==` con un numero che ha cifre `x`; una variabile che un processo di logica legge prima, nel testo, di scriverla (per lo standard vale quella della volta prima); un assegnamento che aspetta un fronte (`q <= @(posedge clk) d`); due `assign` sullo stesso filo; una scrittura con `<=` in un processo di logica, se la rilegge lui stesso o se fa partire altri processi; un blocco `specify`. Le ultime due vengono dall'elenco che Verilator stesso fa di ciò che può dare un risultato diverso da un altro simulatore (`docs/guide/warnings.rst` e `languages.rst`), letto tutto dopo quella lettura. Dalla diciassettesima lettura, dove c'è il confronto automatico con un secondo simulatore (`other_simulator.py`, Icarus 12): `case ... inside` con il segno e una voce senza; bit girati (`{<<{x}}`) dentro una conversione di misura; `x**2` con il segno in una somma senza segno; il numero di giri di `repeat` calcolato sul posto (`repeat (a * a)` con `a` di 4 bit: per lo standard il conto resta di 4 bit); l'uscita di un `task` con il segno data a qualcosa di più largo, o data a un pezzo di una variabile più largo di lei (lì Verilator 5.054 scrive i bit sbagliati); una posizione con il segno più stretta di quella che serve; un processo di logica che legge solo variabili con un valore nella dichiarazione. Dalla diciottesima lettura, con le prove di `standard_check.py` e la lettura di tutte le correzioni fatte a Verilator dopo la 5.054: `case (...) inside` con un'espressione, con intervalli o con voci di larghezze diverse; un elenco senza indici (`'{a, b}`) dato a un vettore crescente, e `'{default: ...}` in un vettore a più livelli; un array riscritto con `=` leggendo sé stesso; `$past` e simili su variabili con lo stesso nome; `assert (c);` seguito da `else`; la potenza con il segno sotto `~`, `-` o uno spostamento; una scrittura a una posizione con il segno, in qualunque forma; una funzione che cambia una variabile, o un `++`, dove il risultato non conta (`0 & f(a)`: Verilator non la chiama); la stessa istruzione che legge e cambia una variabile (somma, condizione di un `if`, voci di un `case`, valori dati a un `task`); un `defparam` con un nome nel valore su un modulo dentro un altro; un `always_comb` che chiama un `task` che legge altre variabili. Dalla diciannovesima lettura: `$past`, `$rose` e simili su `a[i]` dentro un ciclo (Verilator guarda sempre lo stesso bit); `v.sum()` e `v.product()` dati a qualcosa di più largo di un elemento; un elenco senza indici, o bit girati (`{<<{x}}`), dati a una porta, a un argomento, a un parametro o a un elemento di un altro elenco; un'uscita collegata a bit girati; un parametro con il tipo a cui si dà un conto più stretto (`#(.P(8'd200 + 8'd100))` con `P` di 16 bit); `case (x >>> 1) inside`; un array riscritto da sé stesso attraverso una funzione; `f(a) ** 0`; un numero scritto come posizione che esce in parte dal vettore. Dalla ventesima lettura: `unique if` o `unique0 if` con due condizioni che possono essere vere insieme (lo standard esegue la prima, Verilator nessuna); un'uscita di un `task` o di una funzione statici che su una strada non viene scritta (per lo standard resta il valore della chiamata prima, per Verilator è 0); un parametro senza tipo a cui si dà un valore uguale al suo default ma con altri bit o un altro segno (Verilator tiene il default). Le regole sui parametri valgono anche per le interfacce, e quando la costante viene da un package, da una struct, da un `enum`, da un elemento o da una funzione. Un `package` che il circuito non usa dà i suoi avvisi lo stesso: toglierli vorrebbe dire indovinare chi lo usa, e un avviso in più non scusa niente. Le stesse forme hanno l'avviso anche con sole costanti. Questi avvisi non scusano nessuna differenza con Verilator.
- R6. **Asserzioni.** Sono accese, come le ha un cliente: se l'azione di un `assert` scrive una variabile, la scrittura c'è. Quella di un `cover` no: Verilator la fa solo con `--coverage-user`, e c'è un avviso. L'azione di un `assert property` legge i valori di prima del fronte, come in Verilator; per lo standard legge quelli nuovi, e c'è un avviso. Quelle che solo stampano o fermano la simulazione (`$display`, `$error`, `$stop`,
  `$fatal`, `$finish`) non entrano nel circuito. Se il circuito le accende e le spegne da solo (`$asserton`, `$assertoff`, `$assertcontrol`) ci si ferma.
- R7. **Un pezzo del traduttore che nessun circuito ha mai usato non traduce: si ferma.** `covered.py` elenca i pezzi mai eseguiti; quelli che Verilator non produce mai sono stati tolti o sono diventati una fermata.

## 3. Cosa resta fuori

Fermate dei 1.651 file di altri (MISURATO, 164): quasi tutte sono cose che non diventano un circuito, scritte nei test dei simulatori (classi 32 e simili, numeri con la virgola
e testi circa 25, `$random` 5, `$time`, code). Quelle che possono capitare in un chip vero, dalle 12 su 300 di ChiBench:

| Forma | Quante (su 300 di codice vero) | Cosa serve |
| --- | --- | --- |
| porta `inout` sul modulo più alto | 4 | separare la porta in tre (entra, esce, abilita): Verilator ha già l'opzione |
| `=` in un processo con clock, letto da un altro sullo stesso fronte | 3 | **fatto** il 24/12: l'ordine si legge dall'albero (R2) |
| anello di registri che si fanno partire a vicenda | 1 | niente: va guardato caso per caso |
| memoria scritta a pezzi in troppi modi, `assign` dentro un `always`, confronto fra numeri con la virgola, costante con la virgola | 1 l'una | lavoro normale |

Fermate su forme comuni (dal giro 11, rifatte il 24/12): struct non impacchettate, memorie grandi con un reset o con un primo contenuto diverso da 0, tabelle costanti sopra 65.536 bit in tutto (2.048 x 32 passa, 1.024 x 72 no) lette con un indice
che cambia, clock che passano da una catena dentro un array o un vettore, `force`, eventi (`->`), `clocking`, array passati a funzioni che restano funzioni, due processi che scrivono lo stesso registro o
memoria sullo stesso segnale con condizioni `iff` diverse (Verilator perde una delle scritture: errore suo, letto in `V3Const.cpp`), un latch, o una variabile che su una strada non è ancora stata scritta, letti e poi riscritti nello stesso processo.
Un registro (struct, vettore o array) di cui una parte la fa un `assign` e un'altra un processo con clock, per esempio il primo posto di una catena `p[0] = d`: per noi una variabile è tutta registro o tutta filo.
Si può fare, ma tocca tutto il traduttore: va dopo l'esame. Una porta di clock scritta con il latch e il clock nello stesso vettore: per Verilator la variabile è una sola e gira in tondo, il messaggio dice "loop".
Un latch chiuso da sé stesso (`if (y[1]) y = a`), o che aggiunge al suo valore vecchio qualcosa che passa da un giro di logica (`y = y | t`, con `t` riscritto dopo). I metodi degli array (`reverse()`, `sum() with`, `xor()`),
`$countbits`, una funzione che richiama sé stessa dentro `?:`, un ciclo di cui solo i valori dicono quando finisce (`while (t != 0) t &= t - 1`), un calcolo fatto di migliaia di passi uno dentro l'altro.
Dalla quarta lettura: lo stesso array scritto nello stesso processo con `=` e, in un bit a posizione variabile, con `<=`; due processi sui due fronti di un segnale che sale e scende nello stesso tick (un filo fatto di due registri di una
catena), dove uno legge quello che l'altro scrive con `<=`; processi fatti con un `generate for`, o che chiamano lo stesso task, che scrivono con `=` una variabile che altri leggono sullo stesso fronte o che rileggono loro stessi: stanno
nello stesso punto del testo e l'albero non dice quale è partito; una funzione di un'interfaccia con `no_inline_task` che legge i segnali dell'interfaccia (Verilator non la ricalcola); `$value$plusargs` e `$test$plusargs`; una funzione
con un array suo, `continue` e `return` insieme (il messaggio parla di un latch).
**Funzioni che restano funzioni** (richiamano sé stesse, o hanno `no_inline_task`): possono usare solo i loro argomenti, le loro variabili e le tabelle riempite da un `initial`. Se leggono un segnale che cambia, se scrivono un segnale qualsiasi, o se hanno un argomento `ref`, ci si ferma sempre. Fino alla sesta lettura c'erano delle eccezioni, e tre letture di fila ne hanno trovata una che dava un valore sbagliato.
Dalla quinta lettura: un processo che scrive alcuni bit di un vettore e ne legge altri, scritti da un altro processo (`t[7:0] = a; y = t[15:8];`): Verilator crede che siano tutti suoi e può leggere il valore di prima, in ogni sua versione.
Dalla sesta lettura e dalla decima corsa: una funzione o un `n++` che cambia un segnale dentro un'espressione (`'{f(a), f(b)}` con `f` che conta: il C++ non dice quale parte viene prima, e Verilator può perdere il cambiamento), e ogni funzione con delle istruzioni dentro `?:`; una scrittura che può
finire oltre la fine di un elemento di array più largo di 64 bit (Verilator scrive nell'elemento dopo); un registro scritto con `=` e con `<=` sotto una condizione che un altro processo scrive con `=` sullo stesso fronte; un filo letto prima di
essere scritto in un latch, o in un processo con clock che parte prima degli altri; una variabile `const` (l'albero di Verilator non ne dice il tipo; `localparam` e `parameter` passano); un `initial` che riempie più di 131.072 posti con un
ciclo (troppi passi); `$monitor`.
Dalla settima lettura: una funzione che non dà mai il suo risultato, letta da qualcuno (in Verilator resta quello che c'era in memoria); due latch in fila nello stesso vettore o array (`lat[0]` aperto da `!clk`, `lat[1]` da `clk`): il messaggio dice "loop";
un blocco di logica che scrive una riga di una tabella fatta di un vettore solo e la rilegge (`n[g] = d; if (n[g][7]) n[g][j] = 1;`). Un `specparam` che nessuno legge si traduce (letto in un'espressione è un numero con la virgola, e ci si ferma), ma con le variabili pubbliche il C++ di Verilator non si compila e il banco dice "senza riferimento".
Dall'ottava lettura: `{>>{...}}` fra un array e un vettore; `wand` e `wor`, e le primitive (`primitive`) con memoria (il messaggio dice "driven by 2 processes"); `$strobe`; `.next()` e `.prev()` su un `enum` con valori grandi, e un ciclo che va avanti con `.next` ed esce con `break`; una tabella
in un vettore solo, scritta da un processo per colonna, se l'indice della riga può andare oltre la fine (3 righe con un indice di 2 bit): l'indirizzo ricomincia da capo e può finire in un'altra colonna.
Dalla nona lettura: bit diversi dello stesso registro scritti con `=` da un processo e con `<=` da un altro, anche se nessun processo lo legge. Una funzione costante lunga (la maschera di un CRC o di uno scrambler, rifatta per ogni bit) si calcola ma costa: 20 s di traduzione per 64 bit.
Dalla decima lettura: due variabili con lo stesso nome completo (`\s.t ` e la `t` dell'istanza `s`), se conta l'ordine dei processi. Non è una fermata: una scrittura che può finire oltre l'ultima parola di un vettore largo rovina in Verilator anche altre sue variabili; il nostro valore è giusto, l'avviso lo dice, e il giudice può dire "diverso" o "senza avviso" su quelle. Nei casi noti sono segnati "written over": `guarded.py` li rifà con una copia della libreria di Verilator dove quelle scritture si perdono, e lì devono essere uguali. Il giudice è lento (più di 100 s) su un vettore di 1.024 bit scritto in posizioni che possono andare oltre la fine.
Un avviso di troppo che resta: "a function that never gives its result" su una funzione che richiama sé stessa, chiamata sotto un `if` in un latch.
Dall'undicesima lettura, avvisi e tempi, non fermate: l'avviso "bits that may be written past the end" esce anche se l'indice è protetto da `if (i < N)` (prudente: il valore è giusto). Un circuito di logica grande tutto in un modulo piatto (moltiplicatore 32 x 32 fatto di 1.024 sommatori): la traduzione prende 11 s, il giudizio 138 s, quasi tutti di Verilator con le variabili pubbliche e di g++: è il banco che è lento, non il traduttore.
Dalla dodicesima lettura: un `initial` che cambia una variabile con `<=` (dopo un `=`, o partendo da 0), se la guarda un latch o un processo che può partire all'inizio (il valore di mezzo può restare dentro); un filo con più guide, se una è una costante (`wire [7:0] w = 0; assign w = a & b;`): Verilator ne toglie una prima del passo che leggiamo. Ci si ferma anche se le due guide danno la stessa costante. Un `initial` che legge una porta legata a una costante: è una corsa al tempo zero. Un ciclo che non finisce mai si ferma con un messaggio, ma dopo qualche minuto.
Dalla quattordicesima lettura: `{w, w} = 1` si ferma ("assignment to a REPLICATE"). Un processo solo che scrive un vettore grande un bit alla volta: il tempo cresce con il quadrato, 4.096 bit in circa 15-20 s, 8.000 in più di un minuto, e sopra i 9.000 può non bastare la memoria (3 GB). Un indice con il segno e largo giusto (`m[$signed(a[3:0])]`, con 16 posti) non ha l'avviso che per lo standard i numeri negativi sono fuori.
Dalla ventesima lettura: `$past`, `$rose`, `$changed` e simili di un **ingresso**, in un processo con il reset asincrono, si ferma ("$sampled, $past or $rose of an input that also starts a process, or of a wire that changes together with an input or a clock"): con il reset sincrono, o su un registro, si traduce.
**Vale per ogni circuito, e non c'è un avviso per ognuno** (scritto dopo la quindicesima lettura): Verilator ha solo 0 e 1, e noi con lui. Dove lo standard dà `x` (un registro mai scritto, una divisione per 0, una lettura fuori da un array, una cifra `x` assegnata) qui c'è di solito 0. Fa eccezione un indice più largo di quello che serve: Verilator ne tiene solo i bit bassi, quindi `v[i + 1]` con 8 posti e `i = 7` legge `v[0]`, e così facciamo noi (in scrittura c'è l'avviso, in lettura no); un segnale che all'inizio passa da `x` a 0 per lo standard è un fronte in discesa, qui no (un registro con il reset attivo basso, prima del primo fronte di clock, qui vale 0 e per lo standard può valere già il suo valore di reset). E Verilator calcola la logica una volta per istante: un valore di passaggio, che un filo ha solo finché i registri non sono cambiati, qui non si vede, e un latch che per lo standard lo terrebbe qui non lo tiene. Infine, dove una funzione, o un `++`, cambia una variabile letta nella stessa espressione (`g + f(a)`, con `f` che cambia `g`) lo standard lascia libero l'ordine: facciamo come Verilator, che di solito chiama prima la funzione, e c'è un avviso. Un pezzo di vettore scritto alla rovescia (`v[2:5]` di un `[7:0]`) lo standard non lo permette, e Verilator 5.054 lo accetta con un suo significato: facciamo come lui.
Il segnale che fa partire un processo e che dipende da più di 10 fili ancora vuoti all'inizio, o per cui servono più di 6.000 conti: non si prova tutto, l'avviso "start before the first clock edge" esce per prudenza.
Avvisi prudenti, dalla tredicesima lettura: "start before the first clock edge with -O0" esce anche su `wire t = 1; always @(posedge t)`, dove nemmeno `-O0` parte.
**`--public-flat-rw`:** con questa opzione Verilator non apre nessun ciclo e il suo passo `life-post` sbaglia i registri scritti con `<=` e riletti in **ogni** ciclo, anche `for (int i...)`. Il traduttore non dà un avviso per questo: chi usa quell'opzione
deve aggiungere `-fno-life-post`. Il riferimento del banco la aggiunge.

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
- **Ingressi che stanno fermi (dal giro 12, seconda lettura):** due tick su tre ogni ingresso resta com'è con probabilità 0,7. Quando cambiano tutti insieme, un valore vecchio che resta dentro non si vede.
- **Quando un altro Verilator può scusare una differenza:** una variabile alla volta. Vale se quel modello si può mettere in tutti gli stati da cui la variabile dipende; altrimenti solo per una differenza che esce anche senza stati
  a caso, su una variabile che quel modello mostra. Una variabile che nessun altro modello spiega resta "diversa". Un errore messo apposta (`mutants.py`) e scusato come "due risposte" conta fra i non visti; con un errore
  messo apposta non si usa la scusa "valore che il C++ non definisce". **Dalla quarta lettura** ogni modello riceve gli stessi ingressi e gli stessi stati (un numero a caso per tick e per nome): prima, con un registro in meno, provava altri
  valori e un errore raro passava per "due risposte". E se la differenza esce solo con il Verilator di un cliente, si rifà con il riferimento: se c'è anche lì è nostra.
- **Senza testimone (dalla nona lettura):** se tutti i modelli di Verilator sono diversi da noi e tutti hanno lì lo stesso errore del loro C++, l'esito è "no witness": non è una prova, né a favore né contro, e il circuito si rifà a mano. **Dalla decima lettura** questo esito conta come errore finché il conto a mano non c'è (`front/by_hand.py`: `known.py` lo rifà ogni volta), e vale solo per le variabili in cui finisce il valore sbagliato, non per tutto quello che scrive lo stesso processo. Un avviso che parla di una sola versione di Verilator spiega solo le differenze con quella; un valore che il C++ non definisce vuole un avviso che lo riguardi. **Dalla nona lettura** il modello del cliente si confronta sempre, anche quando il primo è già diverso per una ragione scritta. Con i generatori che cercano apposta gli errori del C++ (`xa`) ne esce circa uno ogni mille circuiti. Regola fissata prima della corsa intera: una corsa conta come "a zero" solo se non ha nessun altro esito di errore e se ogni "no witness" è stato rifatto a mano, uno per uno, e dà il nostro valore.
- I nomi non confrontati si stampano, `NOT COMPARED`, e il circuito va in una colonna a parte ("in parte"), non fra gli uguali.
- **Verilator che dà due risposte.** Per confrontare i registri il riferimento li tiene tutti pubblici, e questo cambia l'ordine di qualche processo. Quando c'è una differenza si rifà il confronto con Verilator
  senza ottimizzazioni e senza variabili pubbliche: se una delle due dà i nostri valori, il circuito non ha un risultato solo e si conta a parte. Al contrario, ogni circuito uguale si confronta anche
  con il Verilator che userebbe un cliente, solo sulle uscite (dal giro 11 sempre). Prima, con `FRONT_PLAIN` acceso a mano: MISURATO su 826 file di altri, 0 differenze; su 200 circuiti a caso 9: 7 con una
  corsa fra processi, 1 con `0 / 0`, 1 con un clock fatto da un ingresso che vale già 1 al primo istante.
  Se il modello di Verilator lascia bit accesi oltre la fine di un registro (succede con le scritture oltre la fine) il confronto con il Verilator di un cliente si fa sempre.
- **Limiti dichiarati del banco:** gli ingressi partono da 0: se un cliente comincia con un reset attivo alto già a 1 e dietro c'è un registro con un clock diviso, il primo valore di quel registro
  può essere un altro (contratto del FNX-IR); la prima valutazione, prima di ogni fronte, si confronta solo con le variabili pubbliche accese; un'uscita che è il clock stesso si confronta solo al livello che ha prima del fronte (ed è scritto accanto al risultato); un registro scritto
  sia con il clock sia fuori non si confronta (il circuito va in "in parte").
- Se in una stessa uscita si mescolano due differenze di Verilator, ognuna in un modello diverso, nessun modello da solo dà il nostro valore e l'esito è "diverso": falso allarme, si guarda a mano.
- Un circuito che supera 60 secondi o 3 GB si rifà da solo con 4 volte il tempo e 6 GB; se non basta è "lento" e la prova non è superata.
- **Limite dichiarato:** lettore e riferimento sono lo stesso programma. Se Verilator legge male un file, noi lo leggiamo male allo stesso modo e la prova non lo vede. Per Mirco è la
  scelta giusta: chi passa da Verilator a noi vuole **lo stesso risultato di Verilator**. Gli errori noti di Verilator sono pubblici e li corregge chi lo mantiene.

## 5. Prove e criteri, fissati prima di misurare

Conta come errore: *diverso* e *guasto* (il traduttore muore). "Senza riferimento" = Verilator rifiuta il file o il suo modello si ferma. Un modulo uguale in cui meno di metà dei
bit di uscite e registri si muove è "poco provato" e non entra fra i confrontati.

### 5.1 Casi noti e circuiti a caso
`known.py`: tutti i circuiti noti, con l'esito scritto in `casi/known.tsv`. `fuzz.py`: **almeno 45.000 circuiti a caso mai usati**, nove generatori a turno (gli ultimi due: `gen_order.py`, dove l'ordine
dei processi conta, e `gen_chain.py`, che collega fra loro da 2 a 4 circuiti degli altri), più quelli di `gen_corners.py` (le forme trovate dai revisori e che gli altri non scrivevano: `$past`, divisioni
negli indici, blocchi spenti da un parametro, tre clock, nomi strani, contatori a onda).
**Tutte le combinazioni (dal giro 10).** `gen_moments.py`: 18 modi di scrivere un segnale (con `=` e `<=`, da un clock fatto dentro, da un reset, da un latch, da una memoria...), 6 percorsi, 18 modi di
leggerlo (fronte, `iff`, reset, `$sampled`, latch, porta di clock, indirizzo di memoria...), 5 clock: **12.204 circuiti, uno per combinazione, non a caso**. Serve perché gli errori rimasti erano tutti
dello stesso tipo: quale valore si vede a metà dell'istante. Si rifà con due semi, che cambiano le funzioni e l'ordine del testo.
**Righe provate.** `covered.py`: traduce i casi noti e circuiti a caso e stampa i pezzi mai eseguiti. Ogni pezzo che decide un valore ha almeno un caso noto (`casi/round11/pieces/`).
**Criterio:** 0 diversi, 0 guasti e **0 "senza avviso"** (`unwarned`: Verilator dà due risposte e il traduttore non lo dice). Uno diverso: si trova la causa, si corregge, e si rifanno tutti con semi nuovi. `mutants.py`: 200 circuiti con 4 errori ciascuno, almeno 95%
visti fra quelli che cambiano qualcosa. **Tutti** i circuiti si confrontano anche con il Verilator di un cliente (è la regola; `FRONT_PLAIN=0` lo spegne solo per le prove di N5), e quanti hanno due risposte si scrive.
Dal giro 11 tre generatori in più: `gen_rare.py` (asserzioni con un'azione, più scrittori con `iff`, latch aperti da un clock loro, clock dietro a logica profonda), `gen_init.py` e `gen_zero.py` (tempo zero).

Dal giro 12: i 83 generatori scritti dai revisori (`casi/round12/generators/`; `e_std.py` viene dallo standard, non dal nostro codice), `d_part.py`, `p_div.py`, `p_mem.py` e `p_mid.py`, nostri (vettori larghi scritti a pezzi, divisioni, memorie larghe, fili letti fra due scritture), e `gen_twice.py`. Il difetto critico trovato nelle prime due letture era lo stesso:
una variabile letta prima che ogni strada l'abbia scritta. **Cambiato metodo:** `gen_twice.py` scrive tutti i processi di due istruzioni (più altri a caso di tre e quattro) e li esegue due volte con tutti i valori: sa senza
chiedere al traduttore quali hanno un risultato solo. La terza lettura ha mostrato che le condizioni erano solo ingressi: ora sono anche le variabili del processo stesso, e i processi passano **da 16.900 a 136.900**. Nessuno può dare un
valore diverso da Verilator senza avviso: quelli con un risultato solo (37.088) devono essere uguali o fermarsi (si fermano i latch che si chiudono da soli), gli altri (99.812) quasi sempre si fermano.
**Cambiato metodo di nuovo dopo la quarta lettura:** i difetti critici stavano sempre dove si incontrano due modi di scrivere che nessun generatore metteva insieme. `gen_mix.py` mette nello stesso processo tutti i modi di scrivere (variabile
intera, bit, pezzo, elemento, campo, più parti insieme; posizione fissa o variabile; `=` e `<=`) e tutti i modi di uscire (`if`, `case`, cicli, `break`, `continue`, `disable`, `return`). Sul codice di prima trova da solo uno dei difetti
critici in 200 circuiti; su quello corretto 0 diversi.

### 5.2 Le raccolte intere (lotto di lavoro)
Tutti i file di Yosys, Verilator, ivtest, sv-tests, VTR, VlogHammer, Verismith e TransFuzz (19.041 dopo aver tolto quelli già visti e i doppioni), più 4.000 file di ChiBench: posti 0-4.000 dell'ordine a caso con seme 20261223
(`sample.py`), confrontati anche con il Verilator di un cliente. Si guarda, si corregge, si rifà finché è a 0.

### 5.3 L'esame: codice vero mai aperto
Posti da 4.000 in poi dello stesso ordine, quindi mai visti da nessuno, un modulo a caso per file, finché i confrontati sono almeno **3.000** (circa 10.000 file dei 42.866 di ChiBench con testo diverso: STIMATO, il 43% dei file ha un
modulo utile e circa l'85% passa). Si apre **una volta sola**, quando 5.1 e 5.2 sono a 0. **Vale la prima corsa.** 0 errori su 3.000 vuol dire, con sicurezza al 95%, meno di 1 modulo
sbagliato su 1.000 fra quelli come ChiBench. Il confronto si fa anche con il Verilator di un cliente. **Tetto ai fermati:** al massimo 10% dei moduli tradotti o fermati (nel lotto di lavoro 5,6%: 86 su
1.543); se sono di più l'esame è riuscito solo in parte. Anche un solo errore: si toglie la causa, si rifà tutto, e serve un secondo esame con i posti dopo (il limite diventa 1,23 su 1.000). I
doppioni si tolgono con l'impronta del file e del modulo; i file di ivtest dentro ChiBench non si usano.

### 5.4 Chip interi
I 22 chip scelti e scaricati **prima** (tabella in `PIANO-v1-due-lettori.md`, sezione 5.3 A: SERV, tre RISC-V, Ibex, CV32E40P, AES, SHA-256, UART, Ethernet, FIFO a due clock, crossbar e DMA
AXI...), mai passati da nessun traduttore, più i tre del progetto (PicoRV32 con il firmware, due PicoRV32, `async_fifo`). Reset come scritto là. **Criterio:** 0 diversi; quelli fermati si
elencano con il motivo, che è la lista del lavoro dopo. Anche qui si confronta con il Verilator di un cliente. Obiettivo dichiarato: almeno 15 su 22 passano (la prima strada ne avrebbe fermati 18-19).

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
| Traduttore, banco, generatori | fatto, circa 11 h | righe: tabella della sezione 2 |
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
| Tutte le combinazioni, 12.204 | circa 50 min | circa 4 min | **GitHub** |
| Casi noti, 3.403 | circa 13 min | circa 1 min più strumenti | qui i toccati, GitHub tutti |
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
| 10 | `gstack/19`: 2 critici, 2 alti, 4 medi, 5 bassi | `gstack/20`: 2 alti, 3 medi, 6 bassi; 0 sbagliati su 4.124 circuiti uguali provati da lui | non pulito. Le due cause critiche sono dello stesso tipo del giro 9 (quale valore si vede a metà dell'istante): **cambiato metodo**, dal caso a tutte le combinazioni (`gen_moments.py`). Gli altri generatori non scrivevano `$past`, divisioni negli indici e blocchi spenti: ora li scrive `gen_corners.py`. Tutti i rilievi corretti, nessuno respinto |
| 11 | `gstack/21`: 2 critici, 0 alti, 5 medi, 5 bassi | `gstack/22`: 3 critici, 1 alto, 8 medi, 3 bassi; 4.257 circuiti suoi, 4.141 uguali, 112 due risposte, 4 diversi | non pulito, di tipi nuovi (tabelle costanti al tempo zero, asserzioni con un'azione, più scrittori con `iff`, un clock che comanda solo latch, tempo che esplode). Tutti corretti |
| 12, prima lettura | `gstack/23`: 2 critici, 3 alti, 1 medio, 2 bassi | `gstack/24`: 1 alto, 3 medi; 4.504 circuiti a caso suoi, 0 sbagliati in silenzio | non pulito. Corretti in `1502b58d` |
| 12, seconda lettura | `gstack/25`: 1 critico, 3 alti, 5 medi, 3 bassi; `gstack/27` (lettore a parte della skill): 2 critici, 3 informativi | `gstack/26`: 1 alto, 4 medi, 2 bassi | non pulito. Il critico è dello stesso tipo di quello della prima lettura: **cambiato metodo**, tutti i processi di due istruzioni (`gen_twice.py`). Corretti in `60e0f115` |
| 12, terza lettura | `gstack/28`: 2 critici, 2 alti, 1 medio, 2 bassi; `gstack/30` (lettore a parte): 3 critici, 3 alti, 1 basso | `gstack/29`: 2 alti, 4 medi, 5 bassi; circa 2.500 circuiti a caso suoi, 0 sbagliati in silenzio | non pulito: 3 critici diversi (2 nati con le correzioni della seconda lettura) e 5 alti diversi. Corretti; prova di `gen_twice.py` allargata, 9 generatori nuovi |
| 12, quarta lettura | `gstack/31`: 2 alti, 3 medi, 2 bassi; `gstack/33` (lettore a parte): 2 critici, 3 alti, 2 medi | `gstack/32`: 1 critico, 2 alti, 3 medi, 1 basso; circa 2.000 circuiti suoi | non pulito: 3 critici diversi (nessuno nato con le ultime correzioni) e 5 alti diversi (2 nati lì in tutto o in parte). Corretti. **Cambiato metodo**: `gen_mix.py`; 15 generatori nuovi |
| 12, quinta lettura | `gstack/34`: 1 alto, 2 medi, 2 bassi; `gstack/36` (lettore a parte): 2 alti, 4 medi, 2 bassi | `gstack/35`: 1 alto, 4 medi | non pulito: 0 critici, 2 alti diversi (uno, trovato da tutti e tre, nato con la correzione della quarta). Corretti. **Cambiato metodo** per l'avviso sui cicli: prima il traduttore indovinava quali cicli Verilator lascia, ora glielo chiede; 6 generatori nuovi |
| 12, sesta lettura | `gstack/37`: 1 alto, 2 medi, 2 bassi; `gstack/39` (lettore a parte): 3 alti, 3 medi, 1 basso | `gstack/38`: 2 alti, 3 medi, 5 bassi | non pulito: 0 critici, 6 alti diversi, uno nato con la correzione della quinta. Il solo valore nostro sbagliato era la funzione che cambia un segnale dentro `'{...}`. Corretti. `mutants.py` dall'ottava corsa non contava gli errori non visti: quei numeri non valgono e si rifanno. 9 generatori nuovi |
| 12, settima lettura | `gstack/40`: 1 critico, 5 alti, 3 medi, 2 bassi; `gstack/42` (lettore a parte): 1 critico, 5 alti, 2 bassi | `gstack/41`: 2 alti, 3 bassi; circa 2.000 circuiti suoi, nessun valore sbagliato rispetto allo standard | non pulito: 2 critici e 10 alti diversi. I 2 critici e 3 alti sono ancora le funzioni che restano funzioni o che cambiano un segnale dentro un'espressione, come nella quinta e nella sesta: **cambiato metodo**, invece di un controllo per ogni forma una regola sola senza eccezioni (sezione 3). Sui casi noti ferma in più solo 18 circuiti, tutti scritti dai revisori per quel difetto. Corretti; 9 generatori nuovi |
| 12, ottava lettura | `gstack/43`: 3 alti, 2 medi, 2 bassi; `gstack/45` (lettore a parte): 1 alto, 1 medio, 7 bassi | `gstack/44`: 4 alti, 2 medi; circa 1.750 circuiti suoi, nessun valore sbagliato rispetto allo standard | non pulito: 0 critici e 7 alti diversi. Quattro alti sono errori del C++ di Verilator di cui mancava l'avviso, e uno (il giudice che scusava troppo) era nato da un avviso della settima: ogni lettura trovava una forma nuova. **Cambiato metodo**: non più un avviso per ogni forma, ma un controllo solo (`cxx.py`) sull'ultimo albero di Verilator. Dà l'avviso su tutti i circuiti dei revisori che ne avevano bisogno, e ha tolto anche avvisi falsi. Due alti erano tempo: corretti |
| 12, nona lettura | `gstack/46`: 2 alti, 1 basso; `gstack/48` (lettore a parte): 1 alto, 3 medi | `gstack/47`: 3 alti, 1 medio; 5 alti diversi in tutto |
| 12, decima lettura | `gstack/49`: 3 alti, 1 medio, 2 bassi; `gstack/51` (lettore a parte): 2 alti, 4 medi, 1 basso | `gstack/50`: 1 alto, 1 medio; 4 alti diversi in tutto | non pulito: 0 critici e 4 alti diversi. Corretti |
| 12, undicesima lettura | `gstack/52`: 3 alti, 2 bassi; `gstack/54` (lettore a parte): 2 alti, 5 medi, 1 basso | `gstack/53`: 1 alto, 3 medi, 2 bassi; 5 alti diversi in tutto | non pulito: 0 critici e 5 alti diversi, 3 sugli avvisi delle divisioni come nelle due letture prima. **Cambiato metodo**: una regola sola letta dagli alberi (`early.py`) al posto di una per forma, e un generatore per tutta la famiglia (`p_div`) |
| 12, dodicesima lettura | `gstack/55`: 1 critico, 3 alti, 3 medi, 1 basso; `gstack/57` (lettore a parte): 2 alti, 2 medi, 1 basso | `gstack/56`: 2 alti, 1 medio; 1 critico e 7 alti diversi in tutto | non pulito: 1 critico e 7 alti diversi, più una ricerca a parte (`docs/rtl-fpga/extra-translator-hunt/` sul ramo `claude/extra-translator-hunt`): dei suoi 11 errori ne restavano 3. Corretti. **Cambiato metodo**: l'avviso sui processi che partono all'inizio si legge confrontando il nostro albero con quello di `-O0`, non dalla forma; generatore nuovo per queste famiglie (`p_begin`) |
| 12, tredicesima lettura | `gstack/58`: 4 alti, 3 bassi; `gstack/60` (lettore a parte): 3 alti, 1 medio, 3 bassi | `gstack/59`: 3 alti, 1 medio, 2 bassi; circa 1.700 circuiti a caso suoi, nessun valore sbagliato | non pulito: 0 critici e 6 alti diversi (4 nati con le correzioni della dodicesima: un guasto e tre tempi). Corretti |
| 12, quattordicesima lettura | `gstack/61`: 2 alti, 2 medi, 2 bassi; `gstack/63` (lettore a parte): 2 alti, 1 medio, 2 bassi | `gstack/62`: 1 alto, 2 medi, 2 bassi; circa 1.200 circuiti a caso suoi e 680 conti rifatti da un programma a parte, nessun valore sbagliato | non pulito: 0 critici e 4 alti diversi (due tempi, uno nato con le correzioni della tredicesima; due avvisi che mancavano). Corretti; un medio (un vettore grande scritto un bit alla volta) scritto fra i limiti |
| 12, quindicesima lettura | `gstack/64`: 4 alti, 1 medio, 1 basso; `gstack/66` (lettore a parte): 2 alti, 2 medi, 1 basso | `gstack/65`: 1 alto, 3 medi, 2 bassi; circa 1.000 circuiti a caso suoi, nessun valore sbagliato | non pulito: 0 critici e 7 alti diversi (un guasto e due avvisi sbagliati nati con le correzioni della quattordicesima, un tempo, tre avvisi che mancavano). Corretti. **Cambiato metodo**, perché tre letture di fila hanno trovato soprattutto avvisi che mancano: una prova che conta da sola gli avvisi sulle scritture fuori misura (`past_end.py`), i generatori dei revisori (`p_start`, `p_same`, `p_soc`, `p_odd`), 8 famiglie di tempi in più, e l'elenco di Verilator delle sue differenze dallo standard letto tutto |
| 12, sedicesima lettura | `gstack/67`: 4 alti, 1 medio, 5 bassi; `gstack/69` (lettore a parte): 4 alti, 1 medio, 3 bassi | `gstack/68`: 2 alti, 4 medi, 1 basso; oltre 130 circuiti a caso confrontati con un calcolatore dello standard scritto da zero, nessun valore diverso da Verilator | non pulito: 0 critici e 7 alti diversi (un tempo e un avviso perso nati con le correzioni della quindicesima, cinque avvisi che mancavano). Corretti. **Cambiato metodo** sui conti costanti: invece di leggere forma per forma quanto vale un'espressione, il traduttore esegue anche l'albero di `-O0` e chiede al suo calcolo quanto vale ogni filo; `past_end.py` prova anche numeri con il segno e scritture dentro un `task`; tre generatori dei revisori e tre misure di tempo in più |
| 12, diciassettesima lettura | `gstack/70`: 3 alti, 3 medi, 4 bassi; `gstack/72` (lettore a parte): 1 alto, 3 medi, 1 basso | `gstack/71`: 3 alti, 2 medi; circa 3.800 espressioni a caso contro un calcolatore dello standard e 405 moduli contro un interprete, scritti da zero: nessun valore diverso da Verilator | non pulito: 0 critici e 7 alti diversi, tutti avvisi che mancavano (quattro da correzioni chiuse a metà). Corretti. **Cambiato metodo**, perché per la terza volta di fila le letture trovano solo avvisi che mancano, e sempre su una variante di una forma già vista. Tre prove automatiche nuove: `other_simulator.py` confronta il circuito tradotto con Icarus 12, che segue lo standard per conto suo, su tutti i casi noti e su `r_forms` (una forma di SystemVerilog alla volta), e ha trovato quattro forme che nessun lettore aveva visto; `variants.py` rimette ogni caso noto con due risposte dentro un altro circuito (due copie, una con gli ingressi fermi, accanto a qualcosa che ferma l'albero di `-O0`, dentro un `generate`) e chiede che l'avviso ci sia ancora; `r_whole` fa a caso le forme dei rilievi di questa lettura |
| 12, diciottesima lettura | `gstack/73`: 4 alti, 4 medi; `gstack/75` (lettore a parte): **pulito**, 2 medi, 1 basso | `gstack/74`: 4 alti, 2 medi, 1 basso | non pulito: 0 critici e 8 alti, tutti avvisi che mancavano; nessun valore diverso da Verilator. Corretti. **Cambiato metodo di nuovo**, perché i lettori trovano ancora solo avvisi che mancano. Due strade che non dipendono da che cosa viene in mente a un lettore: `standard_check.py` scrive a caso la stessa cosa due volte, la seconda in un modo che non lascia dubbi, e chiede l'avviso ovunque le due non coincidono (otto famiglie); e sono state lette tutte le 699 modifiche fatte a Verilator dopo la 5.054: ogni errore che Verilator si è corretto da solo è un errore che la 5.054 ha ancora. Hanno trovato sei forme senza avviso che nessun lettore aveva visto |
| 12, diciannovesima lettura | `gstack/76`: 1 alto, 7 medi, 2 bassi; `gstack/78` (lettore a parte): 2 alti, 3 medi, 2 bassi | `gstack/77`: 2 alti, 5 medi, 1 basso | non pulito: 0 critici e 4 alti distinti (tre avvisi che mancavano, un tempo); nessun valore diverso da Verilator. Corretti. **Cambiato metodo**: quasi tutti i rilievi erano una regola giusta, controllata in un punto solo (in un `assign` sì, in una porta no). Ora `standard_check.py` scrive ogni forma in **tutti** i punti dove si può dare un valore (tipo `place`): ha trovato altre 7 forme senza avviso, chiuse. E `typed_check.py`, scritto dal revisore esterno, calcola da sé i valori giusti con le regole dello standard, senza nessun simulatore |
| 12, ventesima lettura | `gstack/79`: 2 alti, 1 basso; `gstack/81` (lettore a parte): 1 alto, 4 medi, 1 basso | `gstack/80`: 1 alto, 3 medi, 2 bassi | non pulito: 0 critici e 4 alti distinti, tutti avvisi che mancavano; nessun valore diverso da Verilator. Corretti. **Cambiato metodo**, perché tre rilievi su quattro sono la stessa regola giusta che non vede da dove viene una costante. Due tipi nuovi in `standard_check.py`: `name` (una costante presa da un package, da una struct, da un `enum`, da un elemento, da una funzione, da sola o in un conto, data a un parametro con o senza tipo, di un modulo o di un'interfaccia, in tutti i modi) e `path` (`unique if` con condizioni vere insieme, uscite di un `task` statico non scritte su una strada). Hanno trovato altri 5 casi, chiusi |
