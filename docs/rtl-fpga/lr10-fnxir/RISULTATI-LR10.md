# lr10 nel nostro FNX-IR: operazioni, traffico fra le 8 FPGA e velocità (22/12/2026)

**In breve.** lr10, il chip dell'obiettivo 1, sta nel nostro motore e arriva al 3× con spazio: il margine è **2,3-2,7 con 266 core per
FPGA (due divisioni diverse) e 2,8-3,2 con 320 (una)**, a 250 MHz su 8 FPGA con lo scambio diretto fra loro (STIMATO; sopra 1 si arriva; passando dall'host serve una
barriera attiva, non ancora misurata, §4). Ma solo dopo aver tolto lo stato che non arriva alle
uscite del chip: com'è, lr10 **non** ci arriva (0,19-0,25), per colpa di due contatori di debug della rete. Prima si temeva
0,56-0,74 (`../fase3a/a2/RISULTATI-A2.md` §3). I contatori stretti di A2 in lr10 non esistono, e impacchettare altri valori non conviene. Le FPGA vere non sono state usate.

**Cosa vendiamo e a chi** (`PIANO-v4.md`): ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di chip
che usano Verilator. Qui non ci sono numeri di mercato.

lr10 = il SoC di riferimento dell'obiettivo 1 (`BigRocket10x10CoreMeshConfig`, 97 core Rocket grandi su una rete a maglia,
Verilog pubblicato da Parendi). È il punto aperto A3 di `../n4-memoria/N4-MEMORIA.md` §5.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO, questa macchina, 22/12):** le operazioni, i registri e le memorie di lr10; la divisione su 8 FPGA e le
  parole che si scambiano (semi 1 e 2); il VCPL di ogni FPGA a 266 e a 320 core, senza lo stato morto (16 compilazioni con il seme 1, 8 con il seme 2).
- **La conversione è giusta sul 3x3** (stesso codice, 6 core invece di 97), contro Verilator 5.054 sullo stesso Verilog
  (`prova_verilator.py`, `risultati/prova-verilator-3x3.txt`): tutto lo stato uguale bit per bit per 100 cicli partendo da zero; e per 300 passi, ognuno da uno
  stato tutto a caso (5 semi): 4.316.202 confronti, 0 diversi, 4.398 saltati perché leggono oltre la fine di una memoria (un chip
  vero non lo fa). Con lo stesso confronto, 3 guasti su 8 (una `and` cambiata in `or` a caso) si vedono in 20
  passi; gli altri 5 non cambiano niente in quei passi. Verilator legge il Verilog con `SYNTHESIS` definita e il convertitore senza:
  nel 3x3 cambia solo stampe, controlli e valori iniziali a caso.
- **Il programma compilato fa le stesse cose del chip, sul 3x3 senza lo stato morto:** compilato per 8 FPGA con lo stesso compilatore ed eseguito nel modello
  C++ del motore, a ogni ciclo uguale all'interprete del FNX-IR: 700 cicli in 4 corse (3 da stati a caso), 9.286.900
  confronti, 0 diversi, con 32, 64 e 128 core per FPGA (a 266 la prova è stata fermata dal
  tetto di memoria mentre compilava, a 320 non provata); un guasto messo apposta nell'interprete si vede subito. Limiti: i registri partono da valori a caso ma le memorie da 0, e in ogni
  corsa cambia il 20-41% dello stato (`esegui_motore.py`,
  `risultati/esegui-motore-3x3.txt`).
- **Togliere lo stato morto non cambia il chip, sul 3x3:** 796.020 confronti da stati a caso fra intero e senza, 0 diversi
  (`risultati/prova-togli-morti-3x3.txt`).
- **Controlli:** conteggi, parole e pacchi rifatti in un secondo modo (awk, stessi numeri); memorie uguali al bit con il conto di
  N4; `pezzi_lr10.py` (una FPGA per processo) dà sul 3x3 gli stessi VCPL della compilazione intera a k 12 e a k 32
  (`risultati/prova-pezzi-3x3.txt`); sul nostro 64 core la
  stessa strada ridà i numeri di A2: 34.865 parole, 15.694 di contatori, e la stessa matrice 8 × 8 casella per casella
  (`risultati/divisione-64core-s1.txt`).
- **STIMATO:** t_x (formula della fase 3a con i viaggi MISURATI su 1 FPGA vera il 21/12) e quindi i margini; le parole dei
  valori impacchettati.
- **NON verificato:**
  - lr10 intero contro Verilator: provato solo il 3x3 (i file dei moduli e la strada sono gli stessi);
  - i programmi compilati di lr10 intero non sono stati eseguiti: se ne tiene solo il VCPL (eseguito solo il 3x3, qui sopra);
  - 8 FPGA insieme e il clock (250 o 375 MHz): come nella fase 3a, servono le FPGA;
  - **quanti core stanno davvero in una FPGA.** 266 / 320 valgono con il banco dei registri diviso (ISA v2); con il contratto v1 e un
    clock solo sono 210 / 252 (`../n4-memoria/RISULTATI-A4-A2.md`). Il compilatore usato qui non rispetta ancora la regola del banco
    diviso, e il VCPL con quella regola non è misurato. Se restassero 210 core il margine pesante sarebbe circa 1,9 (STIMATO, VCPL in
    proporzione ai core), quindi ancora sopra 1;
  - altri semi della divisione di lr10 oltre a due (a 266 core per FPGA i due danno VCPL 3.074 e 3.164, §4; a 320 provato solo il primo);
  - la memoria del banco di prova, che qui non c'è: deve stare nel motore o arrivare dall'host (fase 5).

**Limiti della conversione (valgono per tutti i numeri qui sotto):**
- il reset asincrono di 3 file è reso sincrono; c'è un clock solo; `plusarg_reader` è sostituito da un modulo vuoto;
- **le stampe e i controlli del Verilog sono spenti** (`PRINTF_COND=0`, `STOP_COND=0`, `ASSERT_VERBOSE_COND=0` in `prepara.sh`): in lr10 ci sono
  3.713 righe con `$fatal` e 933 con `$fwrite`, e nel FNX-IR non ci sono. Anche il Makefile di Parendi le spegne, quindi il
  confronto di velocità è alla pari; ma un test che si ferma su un `$fatal` qui non si fermerebbe. Quanto costi tenerle come uscite
  non è misurato: serve una conversione che le tenga;
- è il `DigitalTop` (il chip) **senza la memoria del banco di prova**: la memoria esterna e il programma restano fuori;
- il codice è fissato: Verilog di Parendi al commit 46cb8a7, convertitore al commit 8581e1fc (18/12, quello di luce-giro4).
  Il convertitore di oggi rifiuta questi Verilog: il controllo Q5 aggiunto da N5 il 20/12 si ferma sulle memorie piccole
  senza valore iniziale. Per usare lr10 nel flusso di oggi quel controllo va guardato (sotto, §6).

## 1. I contatori stretti di A2 in lr10 non ci sono (punto 1)

Nei 1.568 file di lr10 la parola "axi" compare 0 volte e i registri `count*` da 1 bit sono 0 (MISURATO,
`risultati/contatori-verilog.txt`). Lo stesso programma, sul nostro 64 core, trova i 2.240 contatori da 1 bit e i 2 da 4 bit
di A2, quindi la ricerca funziona. Il motivo: nel nostro 64 core stanno nei convertitori TileLink → AXI4, lr10 porta fuori
TileLink e quei convertitori non li ha. **A2 da sola, in lr10, toglie 0 parole.**

Ma anche il numero da cui partiva la preoccupazione era sbagliato: il margine 0,56-0,74 di `../fase3a/a2/RISULTATI-A2.md` §3
prendeva i byte del 64 core × 3,32, e il 45% di quei byte (15.694 parole su 34.865) sono proprio i contatori che lr10 non ha.

## 2. Quanto è grande lr10 (punto 2)

MISURATO, `risultati/conta-10x10.txt` (rifatto in un secondo modo, `conta.awk`: stessi numeri).

| | lr10 | Stima di prima (`CAPACITA.md` §5) |
| --- | --- | --- |
| Operazioni FNX-IR | **2.454.447** | 4,1-4,9 M, oppure circa 2,0 M: **vicina era la seconda** |
| Operazioni per core a 266 / 320 core per FPGA | **1.153 / 959** (STIMATO: divisione semplice) | 1.934-2.296 / 1.608-1.908 |
| Porte per operazione (20 M porte, RIPORTATO) | 8,15 | 3,7-4,9, oppure 9,8 |
| Registri | 184.767 (1.685.120 bit); 155.895 sotto i 16 bit, 88.020 da 1 bit | - |
| Memorie | 9.770, di cui 5.005 code e memorie piccole (meno di 64 posti) | - |
| Memoria più grande | 8.192 parole da 16 bit (16 KiB): sta nei 64 KiB di un core | "non nota" |

lr10 è quindi circa **la metà** di quello che si temeva: a 266 core per FPGA ogni core ha 1.153 operazioni, non 2.296. Il
conto delle memorie torna con quello di N4, fatto sul Verilog: 5.592 memorie logiche uguali al bit; le 8 che mancano (698 bit)
sono code del canale B della rete che nessuno scrive mai (nel Verilog il loro `valid` è fisso a 0) e CIRCT le toglie
(`risultati/confronto-n4.txt`).

**Un errore trovato nella strada di conversione.** Il passo `--hw-aggregate-to-comb` di `luce-giro4/rocket/converti_leggero.py`
trasforma ogni memoria con due o più porte (banchi dei registri dei core, code della rete) in un registro solo largo migliaia
di bit. Prova piccola: 11 operazioni e 1 memoria senza quel passo, 202 operazioni e 0 memorie con il passo
(`risultati/prova-memorie.txt`). Qui il passo è tolto (`converti_lr10.py`); sul 3x3 le due conversioni si comportano
in modo uguale (431.619 confronti, 0 diversi, `risultati/uguali-strade-3x3.txt`). **Conseguenza per altri:** il VCPL 3.889
del 6 core in `../luce-giro4/RISULTATO.md` è fermato dalla sua catena più lunga (3.871), e quella catena sono i contatori di debug
del §3: 204 istruzioni in fila con il passo e senza, 106 senza lo stato morto (misurato dal revisore esterno, `gstack/01b`).
Rifatto qui sulla nuova
conversione senza lo stato morto, stesso programma e stesse opzioni (1 FPGA, 256 core): **2.187 invece di 3.889** (MISURATO,
`risultati/sei-core-senza-morti-k256.txt`). Quei file non li ho toccati.

## 3. Quanto si scambiano le 8 FPGA (punti 2 e 3)

Divisione vera di lr10 su 8 FPGA, con il programma della fase 2 com'è (KaHyPar, seme 1). MISURATO.

| | lr10 com'è | lr10 senza lo stato che non arriva alle uscite |
| --- | --- | --- |
| Operazioni / registri | 2.454.447 / 184.767 | 2.415.167 / 172.138 |
| **Parole da 16 bit scambiate a ogni ciclo** | **22.233** | **3.239** |
| Contro la stima di prima (64 core × 3,32 = 115.794, STIMATO) | 5,2 volte meno | **36 volte meno** |
| Valori che attraversano (di cui sotto i 16 bit) | 17.083 (16.149) | 2.399 (2.192) |
| Lettore più carico | 37.824 byte, FPGA 0 (85% delle parole) | 2.112 byte, FPGA 5 (29%) |
| Operazioni in più per le copie fra FPGA | 3% (76.188) | 0,2% (4.399) |
| Valori stretti impacchettati (STIMATO, solo conto) | 8.256 parole (−63%) | 1.547 parole (−52%) |
| Il minimo se i registri viaggiano interi (STIMATO) | 7.672 | 1.454 |

File: `risultati/divisione-10x10-s1.txt`, `risultati/divisione-10x10-senza-morti-s1.txt`; i conti sono rifatti in awk
(`pacchi.awk`, `conti_lr10.awk`) con gli stessi numeri.

**Cosa frenava: due contatori di debug.** Nella rete di lr10 (`NoC.sv` r. 9.639-9.697) i registri `debug_va_stall_ctr` e
`debug_sa_stall_ctr` sommano a ogni ciclo un piccolo conto da **tutti i router**, in fila, uno dopo l'altro: 437 somme una dietro l'altra
per il primo e 833 per il secondo. Il risultato va in un filo che nessuno usa. Per calcolarli una sola FPGA deve ricevere lo stato di tutta la rete: 14.650 delle 22.233
parole (il 66%) ci sono solo per i due contatori (ne leggono circa 11.450; le altre 3.198 le aggiunge il nostro compilatore e non le legge
nessuno, §4). Vanno tutte alla FPGA 0, che in tutto ne riceve 18.806 (85%) e diventa lentissima (§4). Il convertitore toglie solo quello che nessuno legge, e un contatore che legge
soltanto se stesso per lui è ancora letto.

**La soluzione:** `togli_morti.py` toglie i registri e le memorie che non arrivano, nemmeno passando per altro stato, a
un'uscita del chip: 12.629 registri e 2 memorie, l'1,6% delle operazioni. Non cambia nessuna operazione: ogni riga rimasta è uguale a
prima (controllato dal programma), e sul 3x3 il chip si comporta allo stesso modo (sopra). **Il prezzo:** quei registri non si
possono più guardare nel debug, e fra loro ce ne sono alcuni che il Verilog stampa quando le stampe sono accese (`debug_tsc` e
`util_ctr` in `Router.sv`, `coreMonitorBundle_*` in `Rocket.sv`). Chi li vuole vedere usa la versione intera, più lenta. Verso Verilator il vantaggio è
piccolo: anche lui, se li togliesse, farebbe solo l'1,6% di operazioni in meno; pesano da noi perché sono in fila e fra FPGA.

**Impacchettare i valori stretti (punto 3): non conviene più.** Senza lo stato morto quello che attraversa è il traffico vero fra router
vicini (`buffer_x#_flit`, crediti, canali liberi). Impacchettarlo si può (voce B3 di `../fase3a/a2/PIANO-A2.md`, +1 giorno
STIMATO, bastano 28 gruppi) e dimezza le parole, ma il tempo di scambio scende solo da 6,38 a 6,14 µs nel caso pesante (STIMATO):
ormai comanda il viaggio, non i byte. Consiglio di non farlo per lr10. Il primo lavoro da fare è togliere lo stato morto.

## 4. Compilazione su 8 FPGA e margine (punto 4)

Compilatore della fase 2 com'è (ISA v1, 14 stadi), una FPGA per processo (`pezzi_lr10.py`), per stare nel tetto di memoria. Margine =
clock × (35,96 µs − t_x) / VCPL: **sopra 1 lr10 arriva all'obiettivo** (27,8 kHz, 3 × il miglior Verilator su più core).

**lr10 com'è: no.** A 320 core per FPGA (`risultati/compila-10x10-intero-k320.txt`):
- la FPGA 0 si ferma: riceve 3.206 parole che nessuna sua istruzione legge (vengono tutte dai registri `anticipa/...`
  che aggiunge il nostro compilatore, non dal chip), `calendario.pianifica` le mette tutte nel
  primo core e quello supera i 2.048 registri (3.284). Togliendole (da fuori) compila;
- ma compila con un **VCPL di 31.918**, contro 2.198 della FPGA 1: è la fila di 833 somme dei contatori di debug. Il margine sarebbe
  0,19-0,25 a 250 MHz (STIMATO). Compilate solo le FPGA 0 e 1: le altre possono solo abbassarlo, non alzarlo.

**lr10 senza lo stato morto: sì.**

| Core per FPGA | VCPL per FPGA (MISURATO) | VCPL della macchina | Margine a 250 MHz (STIMATO) | A 375 MHz (STIMATO) |
| --- | --- | --- | --- | --- |
| 266 | 2796 2813 2437 2801 2779 2823 **3074** 2811 | **3.074** | **2,41-2,70** | 3,61-4,05 |
| 320 | 2535 2553 2340 2553 2560 **2607** 2592 2559 | **2.607** | **2,84-3,19** | 4,25-4,78 |

Il primo numero di ogni margine è il caso pesante (t_x 6,38 µs), il secondo il leggero (2,74 µs), con lo scambio diretto fra FPGA. Con
i valori impacchettati il caso pesante passa da 2,41 a 2,42 e da 2,84 a 2,86. Nel caso pesante a 266 core bastano 104-107 MHz (le due
divisioni) per arrivare al 3×. Se invece lo scambio passa dall'host con i tempi misurati (BAR4, senza barriera attiva) il margine a 250 MHz scende a
0,76-0,86 (266) e 0,89-1,02 (320), cioè non basta; con una barriera attiva da 1-2 µs, che nessuno ha ancora misurato sulla F2,
risale a 2,40-2,64 (266, le due divisioni) e 2,89-3,11 (320). Quindi serve lo scambio diretto, **oppure** (piano B) l'host con la barriera attiva.

**Con un'altra divisione (seme 2) il risultato regge.** Sempre senza lo stato morto, a 266 core: 2.827 parole invece di 3.239, VCPL
**3.164** (per FPGA 2768 3164 2727 2781 2863 2808 2959 2820), t_x 2,70-6,29 µs, margine **2,34-2,63** a 250 MHz, contro 2,41-2,70 del seme 1, e 3,52-3,94 a 375 (STIMATO).
File: `risultati/divisione-10x10-senza-morti-s2.txt`, `risultati/compila-10x10-senza-morti-s2-k266.txt`, `risultati/otto-senza-morti-s2-k266-coppie.txt`.

Il VCPL è senza lo spostamento degli alberi (che la fase 2 fa solo sulla FPGA più lenta e che può solo abbassarlo): è il numero
prudente. File: `risultati/compila-10x10-senza-morti-k*.txt` e `risultati/otto-*.txt` (`otto.py` della fase 3a, rifatto con
`otto.awk`).

## 5. Memoria e tempi

| Passo (lr10 intero) | Tempo | Picco di tutta la macchina |
| --- | --- | --- |
| Conversione | 532 s | 5,65 GB |
| Divisione su 8 FPGA e conteggio | 1.126 s | 9,45 GB |
| Divisione senza stato morto | 1.063 s | 10,22 GB, di cui 8,60 della divisione (il resto era un'altra prova accanto) |
| Preparazione delle 8 parti | 352 s | 6,31 GB |
| Compilazione di una FPGA | da 3,5 a 8 minuti, 10-11 con lo spostamento | 5,78 GB dei soli processi della compilazione (la più grande) |

**La memoria basta**, al contrario di quanto si temeva (limite del compito: circa 2,3 M operazioni): divisione e compilazione di lr10
stanno sotto il tetto di 10,7 GB, 0 € e nessuna macchina più grande. Due compilazioni insieme invece lo superano (con 3 insieme:
10,72 GB, fermate dal tetto, `risultati/compila-10x10-intero-k320.txt`; con 2 insieme fermate due volte, ma quelle uscite non le ho
conservate): una alla volta le 8 FPGA richiedono 32-47 minuti. Una macchina con 64 GB le farebbe tutte insieme nel tempo della
più lenta, circa 8-9 minuti (STIMATO): non serve adesso.

## 6. Cosa segue

Niente di questo è stato fatto qui: sono cambi in file di altri lavori. In ordine di quanto valgono:

1. **Togliere lo stato morto nel compilatore** (chi ha il compilatore): `togli_morti.py` è già scritto, 50 righe. 0,5-1 giorno STIMATO
   con le prove e un'opzione per tenere tutto quando si fa debug. Senza, lr10 non arriva al 3×; con, ci arriva.
2. **Le parole che nessuno legge** (stesso lavoro): `calendario.pianifica` le mette tutte nel primo core; per lo scambio fra FPGA basta non
   portarle. Poche righe, `togli_non_lette` in `pezzi_lr10.py` è la prova. 0,5 giorni STIMATO.
3. **Somme in fila** (`add` uno dietro l'altro): ribilanciarle ad albero come si fa già con `and` e `or`, per i chip dove quel
   contatore serve davvero. 0,5-1 giorno STIMATO; non misurato qui.
4. **Il convertitore di oggi rifiuta lr10** (controllo Q5; provato sul 3x3, `risultati/convertitore-di-oggi-3x3.txt`): decidere come trattare le memorie senza valore iniziale. A chi ha N5.
5. **Aggiungere in `luce-giro4` il VCPL del 6 core senza stato morto** (2.187; il 3.889 è del chip intero e resta, §2) e rifare gli altri Rocket di Parendi (1 core). Anche il guadagno della
   corsia sul 6 core (da 3.889 a **1.851**, `../corsia-calendario/registri/RISULTATI.md` §5, tabella Lf 2 / Lf 4) parte da quel numero: va riletto.
6. **Aggiornare `PIANO-v4.md` r. 69-71**, dove il margine di lr10 va ancora da 0,56 a 1,63. Al coordinatore.

## 7. Revisioni

Un giro = skill gstack `review` completa (`--all-specialists`) più un revisore esterno nuovo (un'altra istanza di Claude: Codex non è
installato), tutti e due senza le mie conclusioni. Contano solo i rilievi provati. Rapporti in `gstack/`.

| Giro | gstack `review` | Revisore esterno | Cosa è cambiato |
| --- | --- | --- | --- |
| 1 (`01-review.md`, `01b-…`) | 0 critici, 0 alti, 3 medi, 5 bassi | 0 critici, 0 alti, 2 medi, 2 bassi | limiti dichiarati (stampe e `$fatal` spenti, programmi mai eseguiti), causa del 3.889, quota dei contatori; aggiunte `esegui_motore.py` e `prova_togli_morti.py`, controllo in `riassumi` |
| 2 (`02-review.md`, `02b-…`) | 0 critici, 0 alti, 1 medio, 7 bassi | 0 critici, 0 alti, 1 medio, 4 bassi | il piano B dall'host con la barriera attiva era tralasciato; precisati limiti delle prove e numeri piccoli |
| 3 (`03-review.md`, `03b-…`) | PULITO: 0 critici, 0 alti, 0 medi, 3 bassi | PULITO: 0 critici, 0 alti, 0 medi, 3 bassi | precisazioni nella sintesi e nei numeri del seme 2, un percorso, la nota di `matrice_otto.sh`; dichiarato il punto aperto sui 210 / 252 core |

Il terzo giro è pulito e aveva solo rilievi bassi: corretti, prove automatiche rifatte, revisione chiusa. **Restano aperti:** il VCPL con il
banco diviso e i core per FPGA (lo decide una compilazione di lr10 con il compilatore che rispetta la regola); lr10 intero eseguito nel motore;
la barriera attiva sulla F2.
