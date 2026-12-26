# Somma di controllo sui pacchetti UVM: risultati (26/12/2026)

**Sì, funziona, e il 4× sulla carta regge ancora.** Ogni anello di pacchetti ha ora una somma di controllo, con dentro il suo nome.
- **I 24 guasti che passavano in silenzio si vedono tutti.** Ora se ne vedono 128 su 128, più 95 su 95 nuovi. In altri 480.000 guasti a caso nessuno perso, tranne 1.089 dentro messaggi vietati dove UVM ha già dato l'errore del chip (sezione 2).
- **Nessun falso allarme** in tutte le corse finite, anche con il chip guasto.
- **Costa poco:** con 22 agenti UVM rallenta di circa il 2%, e il chip ha lo 0,13% di operazioni in più di lr10.
- **Con 22 agenti e motore a 5,5× il numero basso passa da 4,06 a 4,04** (caso peggiore: da 4,04 a 4,02). Era già in bilico e lo resta: il motore deve arrivare ad almeno 5,43×, prima 5,40×. È un conto su un modello, non una prova del 4×. **Se il rapporto fra le macchine fosse il più alto che abbiamo visto (1,92 invece di 1,77), sarebbe 3,99, e 3,97 nel caso peggiore:** sotto 4×. Prima della somma erano 4,01 e 3,99.

Piano: `PIANO.md`. Codice: `lab/rtl-fpga/uvm-ring-sum/`. Tutto nel container, 0 €, nessuna macchina GitHub.

## Cosa ha verificato / cosa NON ha verificato
- **MISURATO qui:** le prove delle sezioni 2, 3 e 4, operazioni, byte e tempi della sezione 5. Le righe complete, solo conteggi e impronte, sono in `lab/rtl-fpga/uvm-ring-sum/results/`.
- **DIMOSTRATO con un conto, rifatto da un programma** (`check_sum.py`): le garanzie della sezione 2.
- **Calcolato due volte:** il margine sul 4×, con due programmi senza codice in comune (`cost4.py`, `cost4.sh`), uguali.
- **RIPORTATO dal repository:** il costo di UVM e il rapporto 1,768 fra le macchine (`../uvm-attach/RISULTATI.md` §5), il costo del banco e della logica (`../uvm-packets/RISULTATI.md`), Verilator su lr10 a 19,96 kHz.
- **NON verificato:**
  - **che il prodotto arrivi a 4×:** il motore qui è un modello. Il margine vale per la forma del motore di oggi e si rifà con quella nuova;
  - il guscio e la FPGA vera, e quanto spazio e quanto clock prende la somma lì;
  - lr10 intero (97 core), che resta fermo.

## 1. Che cosa c'è di nuovo
- **Nel chip, accanto a ogni anello:** un CRC a 64 bit, che parte dal nome dell'anello e non riparte mai. Prende ogni parola quando passa e la testata quando il pacchetto è finito.
- **In chi legge** (`pk_attach.cpp`): rifà il conto sui pacchetti letti e lo confronta **a ogni fermata**, anche senza pacchetti nuovi. Se non torna, `UVM_FATAL [LINK]` prima che UVM veda i pacchetti di quella fermata.
- Una somma in più per anello, e un bit per bus, escono con i puntatori. Nessun viaggio in più.

## 2. Che cosa vede la somma, e che cosa no
| Guasto | Si vede? |
| --- | --- |
| una parola di dati di un core sbagliata, in qualunque modo | **sempre** |
| bit sbagliati tutti entro 64 di fila, nella stessa testata o nella stessa parola con la sua maschera | **sempre** * |
| due bit di dati sbagliati, ovunque, anche in due pacchetti diversi | **sempre** |
| due parole di dati di un core scambiate di posto | **sempre** |
| la somma stessa rovinata | **sempre** |
| un anello intero, somma compresa, al posto di un altro dall'inizio della corsa | **sempre** |
| un pacchetto intero al posto di un altro; un anello intero scambiato a metà corsa; più parole sbagliate insieme; un bit sbagliato nei campi che dicono quante parole ci sono | non visto **1 volta su 2^64**, circa 1 su 18 miliardi di miliardi, se i dati sono come a caso |
| certe combinazioni fisse di almeno 3 bit in posti precisi: la più stretta sono 5 bit su 65 di fila | **mai**. Ogni somma a 64 bit ne ha |

\* Quando le parole che la testata dice di leggere restano le stesse; se cambiano, vale la riga da 1 su 2^64.

**Restano fuori dalla somma:**
- un errore della logica **prima** che scriva il pacchetto: la somma prende il dato già sbagliato;
- le parole dei messaggi vietati più lunghi di 8 parole: UVM ha già dato l'errore del chip;
- un bus dove il chip, molto guasto, ha coperto una richiesta ancora da leggere. Lì chi legge trova un misto di due richieste anche con il collegamento sano. Lo dice la logica con un bit (`mixed`): se in quella fermata la somma non torna, il log lo scrive e quel bus non si controlla più. UVM ha già dato l'errore del chip. Lo stesso se in una fermata arrivano più di 64 risposte, cioè più dei posti: succede solo dopo almeno 128 richieste senza risposta, e lo si riconosce dai pacchetti stessi. Con esattamente 64 risposte e un puntatore rovinato proprio lì, il lettore dà la colpa al chip invece che al collegamento: rarissimo, lasciato così;
- un messaggio intero di una fermata prima, coerente con se stesso: le risposte arrivano solo una fermata dopo. Tocca alla somma e al numero di ogni messaggio;
- i registri di stato e quello che UVM manda al chip: li copre la somma di ogni messaggio, che sulla FPGA dovrà fare il guscio.

## 3. Guasti messi apposta
**Nel programma del motore, chip a 6 core, 8 agenti:**

| | Provati | Visti senza somma | Visti con la somma |
| --- | --- | --- | --- |
| i 128 guasti di `../uvm-attach/RISULTATI.md` §4 | 128 | 104 | **128** |
| guasti nuovi: parole scambiate, pacchetto di un altro anello con lo stesso ciclo, pacchetto del giro prima | 70 | 20 | **70** |
| guasti nuovi: la somma stessa rovinata | 25 | non esiste | **25** |

- I 24 che prima passavano si vedono tutti, e tutti grazie alla somma. Altri 16 li vede ora la somma, prima degli altri controlli.
- Dei 50 guasti nuovi che senza somma passano, 45 davano errori UVM che **incolpavano il chip**, 5 non dicevano niente.
- Alcune righe ripetono lo stesso pacchetto: i guasti diversi sono 125 su 128 e 89 su 95.

**Nella logica da sola, con traffico a caso** (`sum_test`): 12 corse, 36 milioni di cicli, **480.000 guasti di 18 specie: nessuno perso** fra quelli che la somma copre. Circa 118.000 non cambiano niente per UVM (per esempio un byte che la maschera dice di non leggere). 1.089 sono in un messaggio vietato lungo, fuori dalla somma (sezione 2).

**La prova sa fallire:** 19 sbagli messi apposta nella somma e nel lettore (nome tolto, ordine tolto, maschera o dati saltati, messaggi lunghi, bus lasciati senza controllo troppo presto o mai…), **19 trovati** (`sum_mutants.sh`).

## 4. Nessun falso allarme
| Prova | Esito |
| --- | --- |
| 12 corse buone, chip a 6 core (1, 2, 4, 8 agenti, 3 semi) | 12 su 12: stesse operazioni ed errori del banco di oggi in Verilator |
| 28 corse con i 7 guasti del chip | 28 su 28: stessi errori di prima |
| fermate a ogni ciclo, 1-37, 1-500 (8 agenti), 1-200 (1 agente) | 4 su 4 uguali |
| 3 corse sul chip a 22 core (1, 8, 22 agenti) | 3 su 3 uguali |
| 2 corse con Verilator accanto a ogni ciclo, chip buono e chip guasto | 2 su 2: registri uguali a ogni ciclo, memorie ogni ciclo all'inizio e poi ogni 1.000 |
| `taps_test`, 1.000 prove | uguale; con uno sbaglio messo apposta, 418 prove se ne accorgono |
| traffico a caso nella logica, 36 milioni di cicli, anche con messaggi vietati | nessun falso allarme |
| 2.042 storie di un chip che sbaglia i numeri o non aspetta le risposte | nessun falso allarme; 70 volte un bus resta senza controllo, sempre con ragione |

- **Fermarsi a metà di un messaggio, anello pieno, ripartenza:** contati. Traffico a caso: più di 10.000 fermate a metà messaggio in ognuna delle 12 corse, e circa 10.700 con un anello pieno in ognuna delle 3 con soli messaggi buoni. Con messaggi vietati e anello pieno insieme, solo 2 volte. Corse vere: l'anello si riempie in 6 delle 12 buone, 14 delle 28 con il chip guasto, 2 delle 3 sul chip a 22 core.
- **Le 28 corse con il chip guasto sono state fatte due volte.** La prima volta due code di prove avevano scritto negli stessi file, e una corsa risultava diversa. Quel risultato è stato buttato.
- **Quale versione del lettore.** Dopo queste corse il lettore è cambiato in un solo caso: più di 64 risposte di un bus in una fermata, dopo un errore 11. In nessuna corsa vera è successo: avrebbe scritto una riga nel log o fermato la corsa. Con il lettore finale abbiamo rifatto `sum_test`, gli sbagli messi apposta, `taps_test`, e un campione di 6 corse vere: uguali (`3x3-good-again.txt`, `3x3-faults-again.txt`).

## 5. Quanto costa
5×5, 22 core. Stesso programma con la somma letta e controllata, o no, alternate, 5 ripetizioni, UVM da solo su un processore.

| Agenti | Operazioni in più nel chip | Registri in più | Byte letti in più a ogni fermata | Tempo UVM per ciclo, senza → con (mediane) | Differenza, mediana [min; max] | Nel conto (×1,768) |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | 358 (0,01% di lr10) | 8 | 12 (8.173 → 8.185) | 0,614 → 0,623 µs | +0,008 [-0,012; +0,019] | +0,014 µs |
| 8 | 1.222 (0,05%) | 32 | 122 (8.469 → 8.591) | 0,983 → 0,988 µs | +0,006 [-0,006; +0,045] | +0,011 µs |
| 22 | 3.238 (0,13%) | 88 | 350 (11.890 → 12.240) | 1,398 → 1,427 µs | +0,024 [-0,067; +0,031] | +0,042 µs |

- Due memorie piccole in più in tutto, una per bus. Nessun viaggio in più.
- Le operazioni sono della logica convertita da sola. Nel chip intero sono un po' di più: 1.333 invece di 1.222 sul 3×3 con 8 agenti; 3.862 sul 5×5, che ha 24 agenti (0,16% di lr10).
- **Lunghezza del programma del motore** (cicli per ogni ciclo del chip): 3×3 da 3.315 a 3.503 (+6%), 5×5 da 8.560 a 8.201 (−4%). Cambia nei due sensi per come il compilatore dispone i pezzi, quindi da sola non dice quanto rallenta la somma. Nel conto del 4× entrano le operazioni, come in `uvm-attach`.
- **La differenza è piccola quanto il disturbo della misura:** due ripetizioni su cinque con 22 agenti danno meno tempo con la somma. Il segno dice "poco", la seconda cifra non è sicura.
- Oggi questa macchina era l'8% più lenta che nelle misure di `uvm-attach` (1,40 µs contro 1,29 con 22 agenti). Per la regola del piano il conto parte dalle misure di là e aggiunge solo la differenza: più è lenta la macchina, più la differenza è grande e il conto prudente.

## 6. Il margine sul 4×
Motore a 5,5×, numero basso e alto come in `../uvm-attach/RISULTATI.md` §6. Senza somme il programma ridà gli stessi numeri di là.

| Agenti | Prima, mezzo; peggiore | Con la somma, mezzo; peggiore | Motore più lento che basta, mezzo; peggiore | Quanto spazio resta a UVM, mezzo; peggiore |
| --- | --- | --- | --- | --- |
| 1 | 4,46-5,20; 4,45-5,19 | **4,45**-5,20; **4,43**-5,17 | 4,89× → 4,90×; 4,90× → 4,92× | 1,30; 1,24 µs |
| 8 | 4,27-5,53; 4,26-5,51 | **4,27**-5,52; **4,23**-5,47 | 5,10× → 5,11×; 5,11× → 5,15× | 0,81; 0,71 µs |
| 22 | 4,06-5,87; 4,04-5,54 | **4,04**-5,85; **4,02**-5,52 | 5,40× → 5,43×; 5,44× → 5,47× | 0,13; **0,05** µs |

- **Con 22 agenti il 4× regge, ma quasi tutto lo spazio è finito.** Era in bilico già prima, e valgono le stesse riserve: il rapporto 1,768 fra le macchine da solo sposta il numero di più della somma. Con 1,81 viene 4,03 nel mezzo e 4,00 nel peggiore. Con 1,92, il più alto visto in una ripetizione, viene **3,99 e 3,97**; senza somma 4,01 e 3,99.
- La somma più piccola, a 32 bit, non serve: la regola era provarla sotto 4,00.
- **Se servirà spazio,** conviene alleggerire il lavoro di UVM alle fermate, non togliere la somma: tutta la somma vale 0,04 µs su 2,33.

## 7. Limiti
- Il margine è **provvisorio**: vale per il motore di oggi, che è un modello, e somma tempi di macchine diverse (`../uvm-attach/RISULTATI.md` §6).
- Il conto di operazioni è quello del convertitore: spazio e clock sulla FPGA si vedranno solo con una sintesi.
- I guasti nel programma del motore sono provati sul chip a 6 core. Su quello a 22 ci sono le corse buone e le misure.
- Il chip non ha licenza: Verilog, programmi compilati e registrazioni non sono nel repository.

## 8. Che cosa resta
- **Il guscio vero** deve portare a UVM anche le somme, nello stesso messaggio dei puntatori. La richiesta si aggiunge a quelle di `../uvm-attach/RISULTATI.md` §9.
- **Con la forma nuova del motore** si rifà il margine: `cost4.py` con i numeri nuovi. Prove dei guasti e falsi allarmi restano buone.

## 9. Revisione
Ogni giro: gstack `review` completa, e un revisore esterno nuovo (un'altra istanza di Claude, che riceve solo i file e la domanda). I rapporti sono in `gstack/`. Il piano: `PIANO.md` §7.

| Giro | Che cosa | gstack: critici / alti / medi / bassi | Esterno: critici / alti / medi / bassi | Che cosa è cambiato |
| --- | --- | --- | --- | --- |
| 1 | codice | 0 / 0 / 2 / 4 | 0 / 0 / 3 / 3 | le prove |
| 2 | codice | 0 / **1** / 0 / 2 | 0 / **1** / 1 / 1 | sui bus due bit sbagliati in due richieste vicine si annullavano sempre: la somma avanza di 1.024 bit per richiesta |
| 3 | codice | 0 / 0 / 2 / 1 | 0 / **1** / 3 / 0 | un falso allarme con un chip molto guasto |
| 4 | codice | 0 / **1** / 2 / 0 | 0 / **1** / 0 / 0 | di nuovo lo stesso tipo: **cambiato metodo**, lo dice la logica (`mixed`) e una prova lo conta a parte |
| 5 | codice | **pulito** 0 / 0 / 1 / 1 | **pulito** 0 / 0 / 0 / 2 | almeno 128 richieste senza risposta; le prove |
| 6 | correzioni del 5 | (nel giro 7) | **pulito** 0 / 0 / 2 / 0 | puntatori vecchi scusati per sbaglio; una prova troppo buona |
| 7 | correzioni del 6 e risultati | **pulito** 0 / 0 / 5 / 2 | **pulito** 0 / 0 / 2 / 4 | puntatori vecchi ancora scusati in un caso raro: era il secondo giro con lo stesso tipo, quindi **cambiato metodo**, ora lo dicono i pacchetti; frasi troppo larghe in questo foglio |
| 8 | correzioni del 7 | **pulito** 0 / 0 / 0 / 3 | **pulito** 0 / 0 / 0 / 3 | un caso limite rarissimo, scritto qui e nel piano e non corretto; frasi |
