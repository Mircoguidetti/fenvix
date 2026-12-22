# Banco UVM con 1, 2, 4 e 8 agenti: quanto costa e cosa vuol dire per la velocità su lr10 (21/12/2026)

Richiesta: Mirco (21/12, "lavora autonomo") tramite il coordinatore: "parti con la misura dello stesso banco con 1, 2,
4 e 8 agenti (0 €), poi U5". È il punto debole lasciato aperto da G0 (`../RISULTATI.md`: il banco di G0 ha un solo
agente, mentre il piano supponeva un banco pesante il 20-50% del tempo di Verilator).

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO, su questa macchina, un thread):** il banco UVM con N agenti gira con UVM 2017-1.0 e UVM
  2020.3.1 per N = 1, 2, 4, 8, con il chip in Verilator (modo 1) e con il chip dietro il guscio a mano (modo 2), e per
  N = 1 e 8 con il guscio senza motore sulla CPU (modo 3, uscite registrate dal motore e rilette da un file); tutte le
  231 corse (156 del giro 1, 15 in più del modo 2 con 8 copie, 60 del modo 3; più 60 e 120 corse alternate modo 1 / modo 3 sulla
  seconda CPU in `risultati/misure_alterna.csv` e `misure_alterna2.csv`) danno 621.533 cicli, `UVM_ERROR 0` (o "G0 base: OK") e l'impronta attesa per quel N (controllata nel banco, in
  `analisi_agenti.py` e in `analisi_agenti.awk`, che la ricava con un altro calcolo); il guscio rotto (uscite
  dell'ultima copia in ritardo di un ciclo) è preso per ogni N e solo sull'agente di quella copia; il costo del banco
  per ciclo con N agenti, in due modi.
- **NON verificato:** il meccanismo preciso per cui il banco costa di più quando il modello C++ del motore gira
  sulla stessa CPU (modo 2), e perché con UVM 2020 in più che con UVM 2017: il modo 3 mostra che senza il modello
  sulla CPU il tempo in più sparisce (sezione "Il modo 2 più caro"), ma non dice se viene dalla cache, dal TLB o da
  altro; che il programma dell'host vero (fase 4, oggi non esiste) pesi sul banco quanto il guscio del modo 3; che il costo di un agente sia lo stesso su un bus più attivo di quello di PicoRV32 (qui un accesso
  ogni 4 cicli circa: 153.693 accessi in 621.533 cicli per copia, MISURATO dallo scoreboard); che un banco UVM di lr10
  abbia un numero di agenti fra 1 e 8 (nessun dato pubblico trovato su quanti agenti ha un banco di un SoC come lr10);
  il costo della copertura funzionale: il banco di G0 non ha covergroup. Verilator li esegue dalla 5.050 ("Support
  covergroups, coverpoints, and bins", file `Changes` di Verilator, RIPORTATO; un covergroup di prova del revisore
  esterno del giro 1 stampa la copertura, MISURATO), quindi il loro costo si può misurare, ma non l'ho misurato;
  il costo di un agente con sequencer e sequenze: l'agente di G0 è reattivo, con il driver che risponde da solo senza
  sequencer (ogni corsa stampa un avviso `DRVCONNECT` per agente), mentre molti banchi veri passano ogni risposta da
  una sequenza: costerebbe di più per transazione, NON misurato.

## Risposta in breve

**Il costo del banco cresce di circa 4,5 µs per ogni agente in più** (MISURATO sulla prima CPU, chip in Verilator:
4,51 e 4,55 µs con le mediane, UVM 2017 e 2020; 4,74 e 4,42 µs con la retta delle medie), partendo da 11-16 µs con un
agente. Con 8 agenti il banco costa 43-46 µs per ciclo. Sulla seconda CPU (paragrafo qui sotto) costa il 29-66% in
più secondo la sessione (due sessioni di corse alternate, giri 3 e 4): 18-24 µs con un agente, 59-68 con 8, 5,1-6,8
µs per agente in più (dai due punti, N = 1 e 8).

Portato su lr10 con la formula del piano (STIMATO, perché il banco è misurato su PicoRV32; prima CPU):

| Agenti | Costo del banco B (µs per ciclo, mediane, UVM 2017 / 2020) | Quota del banco nel tempo di Verilator | Velocità su lr10, RT 0 / 2 / 10 µs |
| --- | --- | --- | --- |
| 1 | 11,29 / 14,41 | 9,5-11,8% | 2,43-2,52 / 2,33-2,42 / 2,03-2,08 |
| 2 | 14,60 / 18,37 | 11,9-14,6% | 2,32-2,42 / 2,24-2,33 / 1,96-2,02 |
| 4 | 26,42 / 28,98 | 19,7-21,2% | 2,11-2,15 / 2,04-2,09 / 1,83-1,86 |
| 8 | 42,89 / 46,26 | 28,4-30,0% | 1,87-1,91 / 1,83-1,86 / 1,67-1,70 |

(da `risultati/analisi_agenti_awk.txt`; con le medie, `risultati/analisi_agenti.txt`, B cambia fino a 1,5 µs:
per esempio 44,36 invece di 42,89 con 8 agenti e UVM 2017).

**Su un'altra CPU il banco costa di più.** Il 22/12 alle 02:53 la macchina del progetto è ripartita con un processore
diverso (Xeon 2,8 GHz, L2 1 MiB per core, L3 33 MiB, `risultati/lscpu-22-12.txt`; prima Xeon 2,1 GHz, L2 2 MiB per
core, L3 260 MiB, da `lscpu` del 21/12 non salvato in un file). Lì, con 10 ripetizioni alternate con l'ordine
bilanciato a macchina ferma (`risultati/misure_alterna2.csv`, `alterna_agenti.sh`, `analisi_alterna.py`, rifatto in
`analisi_alterna.awk`), B con il chip in Verilator è 17,86 / 20,57 µs con 1 agente e 63,04 / 68,40 µs con 8 (MISURATO,
mediane, UVM 2017 / 2020). Con la formula **tenendo fisso il tempo di Verilator su lr10** (9.270 cicli al secondo,
RIPORTATO, mai misurato su nessuna delle due CPU), 8 agenti danno 1,69-1,73× con RT 0 e 1,54-1,57× con RT 10 µs, e 1
agente 2,27-2,34× con RT 0 (STIMATO). Questo è il caso prudente: sulla seconda CPU anche Verilator da solo è più lento
(rtl-base con 8 copie 6,506 contro 4,464 µs per ciclo, 1,46 volte; con 1 copia 1,15 o 1,42 volte secondo la sessione, MISURATO), e se Verilator
su lr10 rallentasse allo stesso modo, 8 agenti darebbero 2,16-2,22× con RT 0 (STIMATO, `risultati/analisi_alterna2.txt`).
**Quindi con 8 agenti il numero è 1,7-1,9× con RT 0 (da 1,69 a 1,91) e 1,5-1,7× con RT 10 µs, con il tempo di
Verilator tenuto fisso; più alto se Verilator rallenta con la CPU come il nostro banco.**

Cosa vuol dire:
- **La stima del piano regge, e ora sappiamo a cosa corrisponde.** Il piano diceva 1,4-2,1× su lr10 per un banco
  pesante il 20-50% (STIMATO, `testbench-clienti/velocita.py`). Con questo banco la quota del 20% arriva con circa 4
  agenti (3,6-4,5 nelle due analisi) e quella del 50% con circa 21-22 agenti (dalla retta), sulla prima CPU; sulla
  seconda con 8 agenti la quota è 36,9-38,8% con il tempo di Verilator tenuto fisso (28,6-30,3%, come sulla prima, se
  Verilator rallenta come rtl-base). Quindi con 8 agenti attivi
  a ogni ciclo siamo a 1,87-1,91× con RT 0 e 1,67-1,70× con RT 10 µs sulla prima CPU, 1,69-1,73× e 1,54-1,57× sulla
  seconda con il tempo di Verilator tenuto fisso; verso i 20 agenti si scende al 1,4-1,5× del piano
  (quota 50%).
- **Il prodotto resta più veloce di Verilator con un banco UVM vero, ma il 3× non c'è più quando il banco tocca il
  chip a ogni ciclo.** Era già scritto nel piano; ora è misurato.
- **Condizione, ora misurata:** la tabella usa il modo 1 (chip in Verilator). Dietro il guscio con il modello C++ del
  motore sulla stessa CPU (modo 2) il banco costa di più, ma con molto rumore. Il modo 3 è come il prodotto dal lato
  della CPU: stesso guscio, stesse chiamate DPI, ma il motore non gira sulla CPU (le uscite si rileggono da un file).
  Lì il banco costa **come nel modo 1** (MISURATO, seconda CPU, 10 ripetizioni alternate con l'ordine bilanciato:
  rapporto delle mediane B modo 3 / B modo 1 0,96 e 0,92 con 8 agenti, 0,98 e 0,92 con 1 agente, UVM 2017 e 2020;
  mediana dei rapporti per ripetizione 0,92-1,00), mentre il modo 2 costa fino a 2,25 volte il modo 1 (prima CPU, mediane, 104,09
  contro 46,26 µs con UVM 2020 e 8 agenti). Quindi il tempo in più del modo 2 viene dal modello C++ che gira accanto al banco, che nel prodotto
  è sulla FPGA. Con il modo 3 dal nostro lato, 8 agenti sulla seconda CPU danno 1,77-1,79× con RT 0 e 1,61-1,62× con
  RT 10 µs, contro 1,69-1,73× e 1,54-1,57× con il modo 1: modo 1 e modo 3 sono uguali entro il rumore (con
  8 agenti il modo 3 costa meno in 5 ripetizioni su 10; la mediana dei rapporti per ripetizione, 0,988 e 0,991, vale
  0,6-0,8% sulla velocità con RT 0; intervallo al 95% del guadagno di velocità da circa −4% a +13%, bootstrap sulle
  ripetizioni; tutti in `risultati/analisi_alterna2.txt` e, rifatti, in `analisi_alterna2_awk.txt`).
  Resta da rifare con il programma dell'host vero (fase 4).
- **Soluzione già nel piano per il caso con molti agenti** (`docs/rtl-fpga/testbench-clienti/STIMA.md` §4): la "strada
  B a transazioni", dove driver e monitor girano dentro il motore e UVM parla solo a ogni transazione; con PicoRV32 una
  transazione ogni 4 cicli vuol dire circa un quarto dei passaggi del banco (STIMATO, conto semplice, non misurato).
  E per il "test lungo" il 3× resta (il banco interviene di rado). Nessuna delle due si fa ora: sono già decise per
  dopo i numeri della fase 4.

## Come è fatto

- **Chip:** `multi.py` scrive `multi_N.v`, un modulo con N copie indipendenti di PicoRV32 (gli ingressi `pcpi_*` e
  `irq` legati a 0 come nel banco di G0). Nel motore: stessa strada di G0 (`prepara_multi.py`): 1 copia 8 core e VCPL
  575 (G0: 587, perché lì `pcpi_*` e `irq` erano ingressi); 2 copie 16 core, VCPL 596; 4 copie 16 core, VCPL 638;
  8 copie 64 core, VCPL 627 (MISURATO, `risultati/chip.txt`).
- **Banco UVM con N agenti** (`multi_pkg.sv`): usa le classi del banco di G0 così come sono (`../uvm-pico/pico_pkg.sv`:
  item, memoria, driver, monitor, agente, scoreboard). Cambiano solo l'ambiente, che crea N agenti e N scoreboard, e il
  test, che controlla ogni agente come il test di G0 (testo, fine, cicli, impronta della sua copia) e stampa
  l'impronta delle N impronte in fila. Ogni agente ha la sua memoria e la sua interfaccia (`tb_uvm_N.sv`, scritto da
  `genera.py`).
- **Banco senza UVM** (`banco1.sv`, uno per copia in `tb_base_N.sv`): la stessa logica di `../uvm-pico/tb_base.sv`.
- **Guscio** (`guscio_N.sv` da `genera.py`, `guscio_multi.cpp`): come quello di G0, per N copie; a ogni fronte passa
  gli ingressi di tutte le copie, fa un Vcycle e mette sulle porte i registri dopo il fronte.
- **Costo del banco B(N)** (`analisi_agenti.py`, rifatto in `analisi_agenti.awk`): modo 1 = t(rtl-uvm) − t(rtl-base),
  chip in Verilator; modo 2 = t(gus-uvm) − t(gus-base), chip dietro il guscio. Python usa le medie e la retta dei
  minimi quadrati; awk usa le mediane e la pendenza fra N = 1 e N = 8. Formula per lr10 come in G0:
  rel = (T_VER + B) / (T_NOI + B + RT), T_VER = 1/9,27 kHz (RIPORTATO), T_NOI = 1/27,8 kHz (STIMATO), RT 0/2/10 µs
  (STIMATO).
- **Corse:** 10 ripetizioni delle varianti con il chip in Verilator, 3 di quelle dietro il guscio (una corsa con 8
  copie dietro il guscio dura 5-7 minuti), una dopo l'altra, niente altro in esecuzione (`misura_agenti.sh`); nel giro
  2, 5 ripetizioni in più alternate di gus-base, gus-uvm17 e gus-uvm20 con 8 copie e 10 di ogni variante del modo 3
  con 1 e 8 copie.
- **Versioni:** Verilator 5.054, UVM 2017-1.0 (copia nel sorgente di Verilator), UVM 2020.3.1 (uvm-core 78c06547),
  come G0. `rifai_agenti.sh CARTELLA_NUOVA` rifà tutto da zero con lo stesso schema (3 ripetizioni con il guscio, 10
  senza, 5 in più alternate dietro il guscio con 8 copie, modo 3 con 1 e 8 copie): circa 6-8 GB e 2,5 ore per la parte
  del giro 1 (una ripetizione completa dura 31-34 minuti: somma dei secondi del CSV, 1854, 2042 e 1976 s), più circa
  1,4 ore per le 5 ripetizioni con 8 copie (si saltano con `GUS8=0`) e circa 22 minuti per il modo 3 (si salta con
  `MODO3=`).

## Misure (MISURATO, `risultati/misure_agenti.csv`)

Tempo per ciclo, medie (`risultati/analisi_agenti.txt`):

| N | rtl-base | rtl-uvm17 | rtl-uvm20 | gus-base | gus-uvm17 | gus-uvm20 |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | 0,896 | 12,761 | 16,493 | 53,244 | 68,952 | 68,753 |
| 2 | 1,303 | 16,260 | 20,615 | 103,504 | 124,796 | 134,318 |
| 4 | 2,244 | 28,297 | 31,612 | 188,465 | 222,690 | 234,894 |
| 8 | 4,613 | 48,973 | 50,824 | 517,156 | 582,009 | 604,791 |

(gus con 8 copie: 8 corse, 3 del giro 1 e 5 alternate del giro 2; le altre gus 3 corse, le rtl 10. Modo 3, mediane di
10 corse, µs per ciclo: 1 copia rip-base 0,692, rip-uvm17 11,505, rip-uvm20 14,207; 8 copie 2,931, 39,399, 43,098; le
10 corse di ogni variante stanno entro il 17%.)

**Rumore della macchina:** fra una ripetizione e l'altra la stessa corsa breve cambia fino al 52% (per esempio
rtl-uvm20 con un agente: da 14,29 a 21,78 µs per ciclo; rtl-uvm17 con 8 agenti: da 41,5 a 58,0). Per questo le varianti brevi hanno 10 ripetizioni e la tabella
in cima usa le mediane. Anche con un agente il banco oggi costa un po' di più che nella misura di G0 (mediane 11,3 e 14,4
µs contro 9,0-12,6 di G0): il chip da solo con il banco semplice va a 0,76-1,12 µs per ciclo contro 0,62 di G0.
Non sono gli stessi eseguibili (qui `pcpi_*` e `irq` sono legati a 0 dentro `multi_1.v`), quindi il confronto dice
solo che la macchina oggi era probabilmente più lenta (NON VERIFICATO: G0 non è stato rifatto oggi).

**Modo 2 contro modo 1:** vedi la sezione qui sotto.

## Il modo 2 più caro: prova con cachegrind (giro 2, rilievo ALTO 1 della revisione gstack del giro 1)

**Il fatto (MISURATO, mediane, `risultati/analisi_agenti_awk.txt`).** Dietro il guscio, con il modello C++ sulla
stessa CPU, il banco costa quasi sempre di più che con il chip in Verilator: con UVM 2017 16,21 contro 11,29 µs con 1
agente, 22,88 contro 14,60 con 2, 34,87 contro 26,42 con 4, 62,96 contro 42,89 con 8; con UVM 2020 28,82 contro 18,37
con 2, 51,87 contro 28,98 con 4, 104,09 contro 46,26 con 8. Fa eccezione UVM 2020 con 1 agente: 12,73 contro 14,41,
cioè meno. Con 8 copie le corse dietro il guscio durano 5-7 minuti e il rumore è grande: nelle 8 ripetizioni (3 del
giro 1, 5 alternate del giro 2) il costo del banco preso a coppie (corsa UVM meno corsa base della stessa ripetizione)
va da 20,25 a 123,26 µs con UVM 2017 (mediana 49,84) e da −7,81 a 175,68 µs con UVM 2020 (mediana 94,38): nella
ripetizione 6 la corsa con UVM 2020 è durata meno di quella senza banco (340,0 s contro 344,9).

**La domanda.** Se dietro il guscio il banco fa più lavoro, quel costo ci sarebbe anche nel prodotto, e il caso meno
favorevole (modo 1 dal lato di Verilator, modo 2 dal nostro) con UVM 2020 e 8 agenti è 1,10 / 1,08 / 1,03× con RT
0 / 2 / 10 µs (mediane; 1,25 / 1,23 / 1,15 con le medie; `risultati/analisi_agenti*.txt`; nel giro 1, con 3 corse,
era 0,94-1,01×). Se invece il banco fa lo stesso lavoro e il tempo in più viene dal modello C++ del motore (64 core
simulati sulla stessa CPU), nel prodotto quel costo non c'è, perché lì il motore è sulla FPGA.

**La prova (MISURATO, `profilo.sh`, `profilo.py`, rifatto in `profilo.awk`, `risultati/profilo*.txt` e i log in
`risultati/profilo-10000/` e `profilo-20000/`).** Le 6 varianti con 8 copie sotto `valgrind --tool=cachegrind`, con
una cache simulata come quella di un core della prima CPU (L1d 48 KiB, L2 2 MiB), fermate a 10.000 e a 20.000 cicli
(`+FERMA`, aggiunto a `tb_uvm_N.sv` e `tb_base_N.sv` da `genera.py`; senza il parametro non fa niente). La
differenza fra le due lunghezze toglie l'avvio di UVM. Per ciclo, banco = variante UVM meno variante base:

| | istruzioni del banco per ciclo | miss L2 del banco per ciclo |
| --- | --- | --- |
| UVM 2017, chip in Verilator | 330.268 | 0 |
| UVM 2017, dietro il guscio | 323.857 | 4.780 |
| UVM 2020, chip in Verilator | 346.584 | 0 |
| UVM 2020, dietro il guscio | 339.866 | 4.231 |

**Cosa dice.** Dietro il guscio il banco **non fa lavoro in più**: esegue l'1,9% di istruzioni in meno, con tutte e due
le versioni di UVM. Fa circa 4.200-4.800 miss della L2 per ciclo che con il chip in Verilator non fa; divisi per funzione
(revisione gstack del giro 2), l'86-88% dei miss in più dietro il guscio è del modello C++, che fa esattamente le stesse
istruzioni (2.968.721 per ciclo) in tutte e tre le varianti. Questi miss da soli non bastano a spiegare il tempo in più (con le mediane di oggi meno di un terzo per UVM 2020 con 8 agenti: se ogni miss costa quanto con UVM 2017, 20,07 µs /
4.779,6 = 4,20 ns, i 4.230,6 miss di UVM 2020 fanno 17,8 µs su 57,83 µs, il 31%; revisioni gstack dei giri 2 e 3), non spiegano la differenza fra
UVM 2017 e 2020 (UVM 2020 ha meno miss in più, 4.231 contro 4.780) e nella finestra profilata (cicli 10.000-20.000) le
corse senza valgrind del revisore esterno del giro 2 danno a UVM 2020 lo stesso costo di UVM 2017. Quindi cachegrind
spiega solo la parte comune: il banco non lavora di più. Da dove venga il tempo lo dice il modo 3, qui sotto.

**La prova decisiva: il modo 3 (MISURATO, giro 2; `guscio_multi.cpp` con `-DGUSCIO_REGISTRA` e `-DGUSCIO_RIPETI`,
varianti `reg-*` e `rip-*` di `costruisci_agenti.sh`, analisi in `analisi_agenti.py` e rifatta in `analisi_agenti.awk`).**
Il guscio `reg` gira con il motore e scrive in un file le uscite del chip di ogni ciclo (1 copia 14,9 MB, 8 copie
119,3 MB; la corsa di registrazione finisce con "G0 base: OK" e l'impronta attesa). Il guscio `rip` è lo stesso guscio
con le stesse chiamate DPI, ma non carica il motore: a ogni ciclo rilegge le uscite dal file. Il banco vede le stesse
risposte (tutte le 60 corse danno l'impronta attesa e `UVM_ERROR 0`), ma sulla CPU non gira il modello C++: dal lato
della CPU è come il prodotto, dove il motore è sulla FPGA. Prima misura (prima CPU, 22/12 dalle 02:35 alle 02:52; il
modo 1 è del 21/12, quindi non nelle stesse ore), mediane di 10 corse:

| Agenti | UVM | modo 1 (chip in Verilator) | modo 2 (con il modello C++) | modo 3 (senza motore sulla CPU) | velocità su lr10 con il modo 3, RT 0 / 2 / 10 µs |
| --- | --- | --- | --- | --- | --- |
| 1 | 2017 | 11,29 | 16,21 | 10,81 | 2,55 / 2,44 / 2,10 |
| 1 | 2020 | 14,41 | 12,73 | 13,51 | 2,47 / 2,38 / 2,06 |
| 8 | 2017 | 42,89 | 62,96 | 36,47 | 2,08 / 2,03 / 1,83 |
| 8 | 2020 | 46,26 | 104,09 | 40,17 | 2,02 / 1,97 / 1,79 |

(velocità = (T_VER + B modo 1) / (T_NOI + B modo 3 + RT), stessa formula di sopra.) Le corse del modo 3 sono stabili
(fra la corsa più lenta e la più veloce di ogni variante al massimo il 17%), mentre nel modo 2 con 8 copie il costo
del banco preso a coppie va da −7,81 a 175,68 µs.

Il modo 3 più basso del modo 1 in questa tabella non si ripete nelle stesse ore (revisore esterno del giro 3: corse
alternate con rapporto 0,89-1,06; anche quelle sono sulla seconda CPU, dalle 02:57 alle 03:15, con un altro programma
che girava sulla macchina). Il modo 3 non è mai stato rifatto alternato sulla prima CPU, che dopo il riavvio non c'è
più. Sulla seconda CPU ci sono due misure alternate a macchina ferma:
- **Giro 3, ordine fisso** (`risultati/misure_alterna.csv`, 5 ripetizioni, 60 corse, sempre rtl-base, rtl-uvm17,
  rtl-uvm20, rip-base, rip-uvm17, rip-uvm20): rapporto delle mediane 0,96 e 1,16 con 8 agenti, 1,11 e 1,00 con 1
  (`risultati/analisi_alterna.txt`). Il revisore gstack del giro 4 ha mostrato che il rapporto cambia con l'ordine (con
  UVM 2020 e 8 agenti 0,907 con l'ordine inverso e 1,151 con questo, 5 + 5 ripetizioni sue): questa misura non basta.
- **Giro 4, ordine bilanciato** (`alterna_agenti.sh`: ordine diretto nelle ripetizioni dispari e inverso nelle pari;
  `risultati/misure_alterna2.csv`, 10 ripetizioni, 120 corse, tutte con l'impronta attesa; `risultati/analisi_alterna2.txt`
  e `analisi_alterna2_awk.txt`, che danno gli stessi valori). Questa è la misura che conta:

| Agenti | UVM | B modo 1, mediana (da-a) | B modo 3, mediana (da-a) | rapporto delle mediane | B3 / B1 per ripetizione, mediana (da-a; dispari / pari) | velocità su lr10 RT 0 / 2 / 10 µs, modo 3 | stessa, modo 1 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | 2017 | 17,86 (16,26-23,18) | 17,52 (15,02-21,06) | 0,981 | 0,997 (0,847-1,216; 1,025 / 0,968) | 2,35 / 2,27 / 1,98 | 2,34 / 2,25 / 1,97 |
| 1 | 2020 | 20,57 (18,25-26,18) | 18,82 (17,62-29,61) | 0,915 | 0,919 (0,791-1,622; 0,910 / 0,927) | 2,34 / 2,26 / 1,98 | 2,27 / 2,19 / 1,93 |
| 8 | 2017 | 63,04 (52,99-72,09) | 60,35 (55,17-74,71) | 0,957 | 0,988 (0,765-1,165; 0,950 / 1,078) | 1,77 / 1,74 / 1,61 | 1,73 / 1,69 / 1,57 |
| 8 | 2020 | 68,40 (51,03-84,32) | 62,60 (58,33-74,84) | 0,915 | 0,991 (0,727-1,232; 0,935 / 1,012) | 1,79 / 1,75 / 1,62 | 1,69 / 1,66 / 1,54 |

(velocità con il tempo di Verilator su lr10 tenuto fisso; con T_VER cresciuto come rtl-base, 1,46 volte con 8 copie,
il modo 3 dà 2,29× con RT 0, `risultati/analisi_alterna2.txt`.)

**Conclusione: il tempo in più del modo 2 viene dal modello C++ che gira accanto al banco, non dal banco né dal
guscio.** Senza il modello sulla CPU il banco costa come nel modo 1 (rapporto delle mediane 0,92-0,98, mediana dei
rapporti per ripetizione 0,92-1,00), mentre con il modello costa fino a 2,25 volte (prima CPU, UVM 2020, 8 agenti).
Nel prodotto quindi il numero giusto è quello del modo 1: con 8 agenti modo 3 e modo 1 sono uguali entro il rumore
(il modo 3 costa meno in 5 ripetizioni su 10; il 2-6% di velocità in più che viene dal rapporto delle mediane non è
dimostrato, perché la mediana dei rapporti dà 0,6-0,8% e l'intervallo al 95% va da circa −4% a +13%). I conti sono
in `risultati/analisi_alterna2.txt` (intervallo da −3,8% a +9,4% con UVM 2017 e da −3,8% a +12,8% con UVM 2020; con
1 agente da −3,8% a +4,6% e da −3,0% a +5,3%) e rifatti in `analisi_alterna2_awk.txt` (bootstrap con un altro
generatore, Park-Miller con seme fisso: da −4,2% a +9,5% e da −3,6% a +12,8%). La posizione nella ripetizione pesa ancora sul rapporto: con 8
agenti dispari e pari differiscono dell'8-13% (dispari 0,950 e 0,935, pari 1,078 e 1,012), con
il segno opposto alle corse del revisore gstack del giro 4: per questo serve l'ordine bilanciato. Il caso meno
favorevole del modo 2 non vale per il prodotto.

**Cosa resta NON verificato.** Il meccanismo del modo 2 (cache, TLB o altro) e perché pesi di più su UVM 2020: per il
prodotto non serve, perché nel modo 3 sparisce. Che il programma dell'host vero (guscio, DPI e scambi con la FPGA,
fase 4) pesi sul banco quanto il guscio del modo 3, che legge solo un file: oggi quel programma non esiste. Prova per
quando esiste: la stessa misura con il programma dell'host al posto di `rip`. Il modo 3 è misurato solo con 1 e 8
copie (gli estremi; 2 e 4 non sono state fatte per tempo di macchina, circa 10 minuti in più). Su quale CPU girerà il
cliente: le due CPU di questa macchina danno B diversi del 43-58% (mediane del modo 1 del giro 4: 17,86 / 20,57 contro 11,29 /
14,41 µs con 1 agente, 63,04 / 68,40 contro 42,89 / 46,26 con 8; con le corse del giro 3 sulla stessa seconda CPU
29-66%, perché B cambia fino al 14% fra due sessioni sulla stessa CPU, e rtl-base con 1 copia è 1,15 o 1,42 volte più
lento secondo la sessione), e la velocità cambia di conseguenza (sopra). Quanto rallenti
Verilator su lr10 passando da una CPU all'altra: non misurato (lr10 non è nostro).

## Prove rotte (MISURATO, `risultati/prove_rotte.txt`, `prove_rotte_agenti.sh`)

Il guscio rotto mette le uscite dell'ultima copia in ritardo di un ciclo. Per N = 1, 2, 4, 8: il banco senza UVM esce
con 1 dal banco1 di quella copia (`tb.b<N-1>.banco`); il banco UVM 2017 dà 5 `UVM_ERROR`, tutti dell'agente N-1, e
nessuno degli altri agenti. Quindi ogni agente controlla la sua copia e un errore su una copia non si nasconde fra le
altre.

## Stima contro tempo vero

- Stima (21/12): 4,5-5,5 h di lavoro più 1-1,5 h di corse. Tempo vero: circa 1,2 h di lavoro (codice, script,
  analisi) e circa 2 h di macchina (costruzioni, prove rotte, 156 corse), dalle 20:02 alle 23:10 UTC.
- Giro 2 (22/12): circa 0,5 h di lavoro (modo 3, analisi, relazione) e circa 2 h di macchina (15 corse con 8 copie
  dietro il guscio, costruzioni e 60 corse del modo 3). Il modo 3 non era nella stima: è nato dal rilievo ALTO.
- Giro 3 (22/12): circa 0,3 h di lavoro e circa 0,32 h di macchina (60 corse alternate, 1.163 s, dalle 03:18 alle 03:37).
- Giro 4 (22/12): circa 0,3 h di lavoro e circa 0,65 h di macchina (120 corse alternate con l'ordine bilanciato, dalle
  04:22 alle 05:01).
- Il lavoro è finito molto prima della stima: per la regola del progetto il codice si rivede da capo (revisione
  gstack completa e revisore esterno, sotto). La stima aveva contato il guscio con N copie come lavoro nuovo; è venuto
  quasi uguale a quello di G0.

## File

`multi.py`, `genera.py`, `prepara_multi.py`, `multi_pkg.sv`, `banco1.sv`, `guscio_multi.cpp`, `costruisci_agenti.sh`,
`misura_agenti.sh`, `prove_rotte_agenti.sh`, `analisi_agenti.py`, `analisi_agenti.awk`, `rifai_agenti.sh`, `profilo.sh`,
`profilo.py`, `profilo.awk`, `alterna_agenti.sh`, `analisi_alterna.py`, `analisi_alterna.awk` (il modo 3 è in `guscio_multi.cpp`, `costruisci_agenti.sh` e `rifai_agenti.sh`); `risultati/`: `misure_agenti.csv`, `analisi_agenti.txt`, `analisi_agenti_awk.txt`,
`prove_rotte.txt`, `chip.txt`, `misure_alterna.csv`, `analisi_alterna.txt`, `analisi_alterna_awk.txt`, `misure_alterna2.csv`, `analisi_alterna2.txt`,
`analisi_alterna2_awk.txt`,
`lscpu-22-12.txt`, `profilo.txt`, `profilo_awk.txt`, `profilo-10000/`, `profilo-20000/` (righe di
riepilogo di cachegrind). `+FERMA` è stato aggiunto a `genera.py` dopo le 156 corse: le cime usate per le misure non
lo avevano (senza il parametro il blocco non fa niente); i profili vengono da una costruzione nuova con 8 copie.
Nessun file di G0, del motore, del compilatore o di altri lavori è cambiato.

## Revisioni

Skill gstack `review` completa con `--all-specialists` (seguita a mano dal revisore, gstack è clonato e non
installato) più un revisore esterno nuovo a ogni giro (un'altra istanza di Claude con solo i file e la domanda).

| Giro | Bersaglio | gstack `review` | Revisore esterno |
| --- | --- | --- | --- |
| 1 | commit `dd3df4ed` | NON PULITO: 0 CRITICO, 1 ALTO, 2 MEDIO, 2 BASSO (`docs/rtl-fpga/g0-u0/gstack/17-review-agenti-giro1.md`) | PULITO: 0 CRITICO, 0 ALTO, 2 MEDIO, 5 BASSO (`18-revisore-esterno-agenti-giro1.md`) |
| 2 | commit `55169eab` | PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO, 2 BASSO (`19-review-agenti-giro2.md`) | NON PULITO: 0 CRITICO, 1 ALTO, 0 MEDIO, 3 BASSO (`20-revisore-esterno-agenti-giro2.md`) |
| 3 | commit `699edbd7` | PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 5 BASSO (`21-review-agenti-giro3.md`) | PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO, 2 BASSO (`22-revisore-esterno-agenti-giro3.md`) |
| 4 | commit `8dfd70e7` | PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO, 4 BASSO (`23-review-agenti-giro4.md`) | PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO, 2 BASSO (`24-revisore-esterno-agenti-giro4.md`) |
| 5 | commit `47e76e88` | PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO, 3 BASSO (`25-review-agenti-giro5.md`) | PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO, 2 BASSO (`26-revisore-esterno-agenti-giro5.md`) |
| 6 | commit `72f31847` | PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 2 BASSO (`27-review-agenti-giro6.md`) | PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO, 1 BASSO (`28-revisore-esterno-agenti-giro6.md`) |
| 7 | commit `aac19990` | PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO, 0 BASSO (`29-review-agenti-giro7.md`) | PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO (`30-revisore-esterno-agenti-giro7.md`) |
| 8 | commit `aed4d5ff` | PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO (`31-review-agenti-giro8.md`) | PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 0 BASSO (`32-revisore-esterno-agenti-giro8.md`) |

Correzioni del giro 1:
- ALTO (gstack): la risposta in breve usava solo il modo 1 senza dirlo, con il motivo non verificato. Ora la condizione
  e il caso meno favorevole (0,94-1,01× con UVM 2020 e 8 agenti) sono nella risposta in breve, e la prova con
  cachegrind (sezione "Il modo 2 più caro") dice che dietro il guscio il banco fa le stesse istruzioni (-1,94%) con più
  miss della cache. Resta aperta la differenza fra UVM 2017 e 2020, scritta.
- MEDIO (gstack e esterno, lo stesso): l'esempio di Antmicro non ha un chip suo (`reg_dut` è nostro). Corretto in
  `../u5/RICOGNIZIONE.md`: banchi pubblici usabili oggi 0; reset asincrono in 3 dei 4 chip veri.
- MEDIO (gstack): per il banco di Tenstorrent il modello privato non si salta scegliendo un test (il Makefile lo
  collega sempre). Corretto: due strade, aspettare che diventi pubblico o una libreria finta nostra, con il limite scritto.
- MEDIO (esterno): Verilator 5.054 esegue i covergroup (dalla 5.050). Corretto in "NON verificato".
- BASSI: rumore fino al 52% (non 40%); durata di una ripetizione 31-34 minuti e schema 3 + 10 ripetizioni in
  `rifai_agenti.sh`; con UVM 2017 anche il modo 2 è più alto a ogni N (ora i valori sono tutti nella sezione); Ibex_dv
  non ha ancora il banco; l'agente non ha sequencer (aggiunto ai limiti); fonte del 2023 per `mem-tb`.

Correzioni del giro 2:
- ALTO (esterno): la prova con cachegrind non conteneva il costo in più di UVM 2020 dietro il guscio, che nelle corse
  del revisore non si era ripetuto. Fatto: 15 corse intere in più con 8 copie, alternate (gus-base, gus-uvm17,
  gus-uvm20, ripetizioni 4-8): il costo in più c'è con tutte e due le versioni ma con un rumore enorme (a coppie da
  −7,81 a 175,68 µs con UVM 2020), e "non è rumore" è tolto. Poi la prova che decide, il modo 3 (guscio senza motore
  sulla CPU, 60 corse): il banco costa come nel modo 1 o meno, quindi il tempo in più del modo 2 viene dal modello C++
  accanto al banco. Il caso meno favorevole del modo 2 resta scritto (ora 1,03-1,10× con le mediane) ma non vale per
  il prodotto. Sezione "Il modo 2 più caro" e punto "Condizione" della risposta in breve riscritti.
- MEDIO (gstack): "il tempo in più viene dalla cache" andava troppo in là. Ora: il banco fa le stesse istruzioni,
  l'86-88% dei miss in più è del modello, i miss spiegano solo la parte comune; il meccanismo NON è verificato e per il
  prodotto non serve, perché nel modo 3 sparisce.
- BASSO (gstack e esterno): `rifai_agenti.sh`, 2,2-2,7 minuti per ogni ripetizione in più senza guscio; aggiunto il
  modo 3 (variabile `MODO3`).
- BASSO (esterno): UVM 2020 con 1 agente dietro il guscio costa meno (12,73 contro 14,41): ora è scritto come eccezione.
- BASSO (gstack e esterno): per il banco di Tenstorrent serve una copia finta di tutta la cartella privata, non solo la
  libreria (`../u5/RICOGNIZIONE.md`).

Correzioni del giro 3:
- MEDIO (esterno) e BASSO 2 (gstack), lo stesso: "il modo 3 costa come il modo 1 o meno" confrontava corse di giorni
  diversi. Rifatto con 60 corse alternate modo 1 / modo 3 nelle stesse ripetizioni, a macchina ferma: rapporto 0,93-1,20
  (mediane), quindi "come il modo 1 entro circa il ±20%"; tolti "o meno" e "più prudente". La macchina era ripartita
  con un'altra CPU, e lì il banco costa di più: la velocità con 8 agenti è ora data come 1,6-1,9× secondo la CPU.
- BASSO (gstack e esterno): "meno del 10%" era fatto con le mediane del giro 2; con quelle di oggi è il 31%.
- BASSO (gstack e esterno): `rifai_agenti.sh` ora rifà anche le 5 ripetizioni alternate dietro il guscio con 8 copie
  (`GUS8`), e i tempi del modo 3 sono quelli misurati (circa 22 minuti).
- BASSO (gstack): `rifai_agenti.sh` con N senza 1 o 8 si fermava nel modo 3; ora il modo 3 prende solo gli N fra 1 e 8
  che ci sono.

Correzioni del giro 4:
- MEDIO (gstack): nelle corse alternate del giro 3 l'ordine era sempre lo stesso, e il rapporto modo 3 / modo 1 cambia
  con l'ordine. Rifatto con `alterna_agenti.sh` (ordine inverso nelle ripetizioni pari), 10 ripetizioni con 1 e 8 copie,
  120 corse: rapporto delle mediane 0,92-0,98. Tolti "in più o in meno secondo la versione di UVM" e l'1,59×.
- MEDIO (esterno): la velocità sulla seconda CPU teneva fisso il tempo di Verilator su lr10 senza dirlo. Ora è scritto
  come caso prudente, con accanto il caso con Verilator rallentato come rtl-base (2,16-2,29× con 8 agenti).
- BASSO (gstack e esterno): "rapporto delle mediane" era la mediana dei rapporti; ora ci sono tutti e due, con il nome
  giusto.
- BASSO (gstack): i numeri della risposta in breve e la cache di cachegrind sono della prima CPU: ora lo dicono, con i
  valori della seconda accanto.
- BASSO (gstack): tempo di macchina del giro 3, 0,32 h e non 0,5.
- BASSO (gstack): `analisi_alterna.awk` leggeva 0 al posto di una corsa non valida; ora toglie la ripetizione e lo
  scrive, e lo stesso fa `analisi_alterna.py` (provato con un CSV con una corsa segnata ERRORE).
- BASSO (esterno): anche le corse del revisore del giro 3 sono sulla seconda CPU, e il modo 3 non è mai stato rifatto
  alternato sulla prima: ora è scritto.

Correzioni del giro 5 (solo testo e codice, nessuna corsa nuova):
- MEDIO (gstack ed esterno, lo stesso): "usare il modo 1 è un po' prudente (2-6%)" non era dimostrato: il 2-6% viene
  dal rapporto delle mediane, la mediana dei rapporti dà 0,6-0,8%, il modo 3 costa meno in 5 ripetizioni su 10.
  Ora: modo 1 e modo 3 uguali entro il rumore, con l'intervallo al 95% dei revisori; scritto l'effetto della posizione.
- BASSO (gstack): la quota del 36,9-38,8% sulla seconda CPU tiene fisso il tempo di Verilator; ora è scritto, con il
  28,6-30,3% del caso con Verilator rallentato.
- BASSO (esterno): il 43-58% fra le due CPU viene da una sola sessione; ora c'è anche il 29-66% del giro 3.
- BASSO (gstack ed esterno): i minuti in `alterna_agenti.sh` sono quelli misurati (3,0 e 0,87 per ripetizione).
- BASSO (gstack): se tutte le ripetizioni di un N sono tolte, le due analisi lo scrivono e saltano quell'N.

Correzioni del giro 6:
- MEDIO (esterno) e BASSO 2 (gstack), lo stesso: "5 su 10", lo 0,6-0,8% e l'intervallo al 95% venivano da programmi
  dei revisori in `/tmp`. Ora li calcolano `analisi_alterna.py` (bootstrap con seme 1) e `analisi_alterna.awk`, e i
  file in `risultati/` sono rifatti.
- BASSO (gstack ed esterno): la risposta in breve e "Su un'altra CPU" davano i numeri di una sola sessione; ora quelli
  delle due (29-66%, 18-24 e 59-68 µs, 5,1-6,8 µs per agente, 1,15 o 1,42 volte).
- Nota dei due revisori, fuori conteggio: "circa ±10%" per la posizione è ora "8-13% fra dispari e pari".

Correzioni del giro 7:
- MEDIO (gstack) e BASSO (esterno), lo stesso: in mawk 1.3.4 `srand(1)` non fissa i numeri, quindi il bootstrap di
  `analisi_alterna.awk` cambiava a ogni corsa e il file salvato non si rifaceva. Ora usa un generatore Park-Miller
  scritto nel file, con seme 1: tre corse danno lo stesso file. Rifatti `analisi_alterna_awk.txt` e
  `analisi_alterna2_awk.txt`; nella relazione −4,2% al posto di −4,1%.

Giro 8, BASSO (gstack), scritto con il motivo e non corretto: `analisi_alterna.awk` visita le ripetizioni con
`for (k in r)`, il cui ordine POSIX lascia libero; con mawk 1.3.4 (l'awk di questa macchina, l'unico presente) l'ordine
è sempre lo stesso e i file salvati si rifanno uguali (md5 controllati da tutti e due i revisori del giro 8). Con un
altro awk l'intervallo del bootstrap può cambiare di qualche decimo (per esempio −3,8% invece di −4,2% con 8 agenti e
UVM 2017, conto del revisore). I numeri della relazione vengono da `analisi_alterna.py`; il file awk è il secondo
modo, e la conclusione (intervallo che contiene lo 0, circa −4% / +13%) non cambia.
