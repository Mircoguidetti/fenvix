# Banco UVM con 1, 2, 4 e 8 agenti: quanto costa e cosa vuol dire per la velocità su lr10 (21/12/2026)

Richiesta: Mirco (21/12, "lavora autonomo") tramite il coordinatore: "parti con la misura dello stesso banco con 1, 2,
4 e 8 agenti (0 €), poi U5". È il punto debole lasciato aperto da G0 (`../RISULTATI.md`: il banco di G0 ha un solo
agente, mentre il piano supponeva un banco pesante il 20-50% del tempo di Verilator).

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO, su questa macchina, un thread):** il banco UVM con N agenti gira con UVM 2017-1.0 e UVM
  2020.3.1 per N = 1, 2, 4, 8, con il chip in Verilator e con il chip dietro il guscio a mano; tutte le 156 corse
  danno 621.533 cicli, `UVM_ERROR 0` (o "G0 base: OK") e l'impronta attesa per quel N (controllata nel banco, in
  `analisi_agenti.py` e in `analisi_agenti.awk`, che la ricava con un altro calcolo); il guscio rotto (uscite
  dell'ultima copia in ritardo di un ciclo) è preso per ogni N e solo sull'agente di quella copia; il costo del banco
  per ciclo con N agenti, in due modi.
- **NON verificato:** perché, dietro il guscio, con UVM 2020 il tempo in più è maggiore che con UVM 2017 (la prova
  con cachegrind dice che il banco fa le stesse istruzioni e ha più miss della cache, ma i miss non spiegano la
  differenza fra le due versioni: sezione "Il modo 2 più caro"); che il costo di un agente sia lo stesso su un bus più attivo di quello di PicoRV32 (qui un accesso
  ogni 4 cicli circa: 153.693 accessi in 621.533 cicli per copia, MISURATO dallo scoreboard); che un banco UVM di lr10
  abbia un numero di agenti fra 1 e 8 (nessun dato pubblico trovato su quanti agenti ha un banco di un SoC come lr10);
  il costo della copertura funzionale: il banco di G0 non ha covergroup. Verilator li esegue dalla 5.050 ("Support
  covergroups, coverpoints, and bins", file `Changes` di Verilator, RIPORTATO; un covergroup di prova del revisore
  esterno del giro 1 stampa la copertura, MISURATO), quindi il loro costo si può misurare, ma non l'ho misurato;
  il costo di un agente con sequencer e sequenze: l'agente di G0 è reattivo, con il driver che risponde da solo senza
  sequencer (ogni corsa stampa un avviso `DRVCONNECT` per agente), mentre molti banchi veri passano ogni risposta da
  una sequenza: costerebbe di più per transazione, NON misurato.

## Risposta in breve

**Il costo del banco cresce di circa 4,5 µs per ogni agente in più** (MISURATO, chip in Verilator: 4,51 e 4,55 µs con
le mediane, UVM 2017 e 2020; 4,74 e 4,42 µs con la retta delle medie), partendo da 11-16 µs con un agente. Con 8
agenti il banco costa 43-46 µs per ciclo.

Portato su lr10 con la formula del piano (STIMATO, perché il banco è misurato su PicoRV32):

| Agenti | Costo del banco B (µs per ciclo, mediane, UVM 2017 / 2020) | Quota del banco nel tempo di Verilator | Velocità su lr10, RT 0 / 2 / 10 µs |
| --- | --- | --- | --- |
| 1 | 11,29 / 14,41 | 9,5-11,8% | 2,43-2,52 / 2,33-2,42 / 2,03-2,08 |
| 2 | 14,60 / 18,37 | 11,9-14,6% | 2,32-2,42 / 2,24-2,33 / 1,96-2,02 |
| 4 | 26,42 / 28,98 | 19,7-21,2% | 2,11-2,15 / 2,04-2,09 / 1,83-1,86 |
| 8 | 42,89 / 46,26 | 28,4-30,0% | 1,87-1,91 / 1,83-1,86 / 1,67-1,70 |

(da `risultati/analisi_agenti_awk.txt`; con le medie, `risultati/analisi_agenti.txt`, B cambia fino a 1,5 µs:
per esempio 44,36 invece di 42,89 con 8 agenti e UVM 2017).

Cosa vuol dire:
- **La stima del piano regge, e ora sappiamo a cosa corrisponde.** Il piano diceva 1,4-2,1× su lr10 per un banco
  pesante il 20-50% (STIMATO, `testbench-clienti/velocita.py`). Con questo banco la quota del 20% arriva con circa 4
  agenti (3,6-4,5 nelle due analisi) e quella del 50% con circa 21-22 agenti (dalla retta). Quindi con 8 agenti attivi
  a ogni ciclo siamo a 1,87-1,91× con RT 0 e 1,67-1,70× con RT 10 µs; verso i 20 agenti si scende al 1,4-1,5× del piano
  (quota 50%).
- **Il prodotto resta più veloce di Verilator con un banco UVM vero, ma il 3× non c'è più quando il banco tocca il
  chip a ogni ciclo.** Era già scritto nel piano; ora è misurato.
- **Condizione:** la tabella usa il modo 1 (chip in Verilator). Dietro il guscio il banco costa di più, e con UVM 2020
  e 8 agenti il caso meno favorevole sarebbe 0,94-1,01× (mediane). La prova con cachegrind (sezione "Il modo 2 più
  caro") dice che dietro il guscio il banco fa le stesse istruzioni e il tempo in più viene dalla cache divisa con il
  modello C++ del motore, che nel prodotto non gira sulla CPU. Resta da rifare la prova con il programma dell'host
  vero (fase 4).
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
  copie dietro il guscio dura 5-7 minuti), una dopo l'altra, niente altro in esecuzione (`misura_agenti.sh`).
- **Versioni:** Verilator 5.054, UVM 2017-1.0 (copia nel sorgente di Verilator), UVM 2020.3.1 (uvm-core 78c06547),
  come G0. `rifai_agenti.sh CARTELLA_NUOVA` rifà tutto da zero con lo stesso schema (3 ripetizioni con il guscio, 10
  senza): circa 6-8 GB e 2,5 ore (una ripetizione completa dura 31-34 minuti: somma dei secondi del CSV, 1854, 2042 e
  1976 s).

## Misure (MISURATO, `risultati/misure_agenti.csv`)

Tempo per ciclo, medie (`risultati/analisi_agenti.txt`):

| N | rtl-base | rtl-uvm17 | rtl-uvm20 | gus-base | gus-uvm17 | gus-uvm20 |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | 0,896 | 12,761 | 16,493 | 53,244 | 68,952 | 68,753 |
| 2 | 1,303 | 16,260 | 20,615 | 103,504 | 124,796 | 134,318 |
| 4 | 2,244 | 28,297 | 31,612 | 188,465 | 222,690 | 234,894 |
| 8 | 4,613 | 48,973 | 50,824 | 501,120 | 575,435 | 634,651 |

**Rumore della macchina:** fra una ripetizione e l'altra la stessa corsa breve cambia fino al 52% (per esempio
rtl-uvm20 con un agente: da 14,29 a 21,78 µs per ciclo; rtl-uvm17 con 8 agenti: da 41,5 a 58,0). Per questo le varianti brevi hanno 10 ripetizioni e la tabella
in cima usa le mediane. Anche con un agente il banco oggi costa un po' di più che nella misura di G0 (mediane 11,3 e 14,4
µs contro 9,0-12,6 di G0): il chip da solo con il banco semplice va a 0,76-1,12 µs per ciclo contro 0,62 di G0.
Non sono gli stessi eseguibili (qui `pcpi_*` e `irq` sono legati a 0 dentro `multi_1.v`), quindi il confronto dice
solo che la macchina oggi era probabilmente più lenta (NON VERIFICATO: G0 non è stato rifatto oggi).

**Modo 2 contro modo 1:** vedi la sezione qui sotto.

## Il modo 2 più caro: prova con cachegrind (giro 2, rilievo ALTO 1 della revisione gstack del giro 1)

**Il fatto (MISURATO, mediane, `risultati/analisi_agenti_awk.txt`).** Dietro il guscio il banco costa di più che con il
chip in Verilator: con UVM 2017 16,21 contro 11,29 µs con 1 agente, 22,88 contro 14,60 con 2, 34,87 contro 26,42 con 4,
49,57 contro 42,89 con 8; con UVM 2020 12,73 contro 14,41 con 1, 28,82 contro 18,37 con 2, 51,87 contro 28,98 con 4,
117,26 contro 46,26 con 8. Non è rumore: le 3 corse di gus-uvm20 con 8 copie sono tutte sopra (377-422 s contro
309-312 s di gus-base, che è stabile).

**La domanda.** Se dietro il guscio il banco fa più lavoro, quel costo ci sarebbe anche nel prodotto, e il caso meno
favorevole (modo 1 dal lato di Verilator, modo 2 dal nostro) con UVM 2020 e 8 agenti è 1,01 / 0,99 / 0,94× con RT
0 / 2 / 10 µs (mediane; 0,91 / 0,90 / 0,86 con le medie; `risultati/analisi_agenti*.txt`): nessun vantaggio. Se invece
il banco fa lo stesso lavoro e il tempo in più viene dalla memoria che il banco divide con il modello C++ del motore
(64 core simulati sulla stessa CPU), nel prodotto quel costo non c'è, perché lì il motore è sulla FPGA.

**La prova (MISURATO, `profilo.sh`, `profilo.py`, rifatto in `profilo.awk`, `risultati/profilo*.txt` e i log in
`risultati/profilo-10000/` e `profilo-20000/`).** Le 6 varianti con 8 copie sotto `valgrind --tool=cachegrind`, con
una cache simulata come quella di un core di questa macchina (L1d 48 KiB, L2 2 MiB), fermate a 10.000 e a 20.000 cicli
(`+FERMA`, aggiunto a `tb_uvm_N.sv` e `tb_base_N.sv` da `genera.py`; senza il parametro non fa niente). La
differenza fra le due lunghezze toglie l'avvio di UVM. Per ciclo, banco = variante UVM meno variante base:

| | istruzioni del banco per ciclo | miss L2 del banco per ciclo |
| --- | --- | --- |
| UVM 2017, chip in Verilator | 330.268 | 0 |
| UVM 2017, dietro il guscio | 323.857 | 4.780 |
| UVM 2020, chip in Verilator | 346.584 | 0 |
| UVM 2020, dietro il guscio | 339.866 | 4.231 |

**Cosa dice.** Dietro il guscio il banco **non fa lavoro in più**: esegue l'1,9% di istruzioni in meno, con tutte e due
le versioni di UVM. Fa però circa 4.200-4.800 miss della L2 per ciclo che con il chip in Verilator non fa: il banco e il
modello C++ si tolgono la cache a vicenda. Nel prodotto il modello C++ non c'è (il motore è sulla FPGA), quindi **il
numero che conta per lr10 è il modo 1** e la tabella in cima resta quella.

**Cosa resta NON verificato.** I miss non spiegano la differenza fra UVM 2017 e 2020: UVM 2020 ha meno miss in più
(4.231 contro 4.780) ma costa più tempo in più. Cachegrind non simula tutto (prefetch, TLB, la L3 divisa fra i core),
e le due finestre sono all'inizio del firmware (cicli 10.000-20.000), non su tutta la corsa. Non è verificato nemmeno
che nel prodotto il programma dell'host (guscio, DPI e scambi con la FPGA) non divida la cache con il banco in modo
simile: oggi quel programma non esiste (fase 4). Prova per quando esiste: la stessa misura con il programma dell'host
al posto del modello C++.

## Prove rotte (MISURATO, `risultati/prove_rotte.txt`, `prove_rotte_agenti.sh`)

Il guscio rotto mette le uscite dell'ultima copia in ritardo di un ciclo. Per N = 1, 2, 4, 8: il banco senza UVM esce
con 1 dal banco1 di quella copia (`tb.b<N-1>.banco`); il banco UVM 2017 dà 5 `UVM_ERROR`, tutti dell'agente N-1, e
nessuno degli altri agenti. Quindi ogni agente controlla la sua copia e un errore su una copia non si nasconde fra le
altre.

## Stima contro tempo vero

- Stima (21/12): 4,5-5,5 h di lavoro più 1-1,5 h di corse. Tempo vero: circa 1,2 h di lavoro (codice, script,
  analisi) e circa 2 h di macchina (costruzioni, prove rotte, 156 corse), dalle 20:02 alle 23:10 UTC.
- Il lavoro è finito molto prima della stima: per la regola del progetto il codice si rivede da capo (revisione
  gstack completa e revisore esterno, sotto). La stima aveva contato il guscio con N copie come lavoro nuovo; è venuto
  quasi uguale a quello di G0.

## File

`multi.py`, `genera.py`, `prepara_multi.py`, `multi_pkg.sv`, `banco1.sv`, `guscio_multi.cpp`, `costruisci_agenti.sh`,
`misura_agenti.sh`, `prove_rotte_agenti.sh`, `analisi_agenti.py`, `analisi_agenti.awk`, `rifai_agenti.sh`, `profilo.sh`,
`profilo.py`, `profilo.awk`; `risultati/`: `misure_agenti.csv`, `analisi_agenti.txt`, `analisi_agenti_awk.txt`,
`prove_rotte.txt`, `chip.txt`, `profilo.txt`, `profilo_awk.txt`, `profilo-10000/`, `profilo-20000/` (righe di
riepilogo di cachegrind). `+FERMA` è stato aggiunto a `genera.py` dopo le 156 corse: le cime usate per le misure non
lo avevano (senza il parametro il blocco non fa niente); i profili vengono da una costruzione nuova con 8 copie.
Nessun file di G0, del motore, del compilatore o di altri lavori è cambiato.

## Revisioni

Skill gstack `review` completa con `--all-specialists` (seguita a mano dal revisore, gstack è clonato e non
installato) più un revisore esterno nuovo a ogni giro (un'altra istanza di Claude con solo i file e la domanda).

| Giro | Bersaglio | gstack `review` | Revisore esterno |
| --- | --- | --- | --- |
| 1 | commit `dd3df4ed` | NON PULITO: 0 CRITICO, 1 ALTO, 2 MEDIO, 2 BASSO (`docs/rtl-fpga/g0-u0/gstack/17-review-agenti-giro1.md`) | PULITO: 0 CRITICO, 0 ALTO, 2 MEDIO, 5 BASSO (`18-revisore-esterno-agenti-giro1.md`) |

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
