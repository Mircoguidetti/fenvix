# E2 è chiuso: chi riporta le modifiche e che cosa si sblocca (24/12/2026, 23:03 in Italia)

**Sì, partono adesso tre lavori, a 0 €, in tre thread nuovi.**
1. **Riporto e memoria:** un thread solo porta le modifiche di E2 nelle cartelle vere, corregge i comandi AWS e poi fa K1, il secondo lavoro sulla memoria. Nella stessa mano, in fila, perché sono gli stessi file.
2. **Orologio più lento (E3):** si costruisce in una cartella nuova. I file comuni li tocca per ultimo, quando il lavoro 1 ha chiuso.
3. **Programma host per la v4 (H1):** in una cartella nuova. È il più lungo fra quelli che possono partire adesso.

**Non serve aspettare i thread in corso.** E2 consigliava di aspettare chi legge quelle cartelle. Ne resta uno solo, "Preparare lo scambio su FPGA vera": gli ho provato il core nuovo in una copia e le sue prove passano.

**324 core per FPGA:** con E2 le Block RAM sono al 102 %, cioè quasi. Con K1 si scende al 92 % e ci stanno (STIMATO).

Parole usate: **CL** è la parte nostra dentro la FPGA di AWS; **top** è il file più esterno del circuito; **riporto** è copiare nei file veri le modifiche provate in una cartella a parte; **Block RAM** e **URAM** sono le memorie della FPGA, piccole e grandi; **maschera delle memorie** è l'elenco dei core che hanno la memoria dati.

## Cosa ha verificato / cosa NON ha verificato
- **MISURATO qui, in una copia:** con il core di E2 al posto di quello di oggi, le prove veloci di ripetizione di `lab/rtl-fpga/f2-exchange-prep/run_tests.py` passano tutte, 7 su 7, comprese quelle con un circuito rotto apposta (168 secondi).
- **Verificato leggendo:** chi usa i file da cambiare, sul ramo comune e sugli altri rami con lavori in corso; dove sta la coda degli invii (`lab/rtl-fpga/core-v4/rtl/fnx4_core.sv`, lo stesso file che E2 cambia); che i comandi AWS puntano ancora al top vecchio; che cosa offre AWS per gli orologi (guida del kit F2, commit c0671419).
- **NON verificato:** le durate; il clock vero con le memorie nelle URAM, che solo una sintesi a pagamento può dire; il file intero della sintesi del 24/12 non è ancora arrivato.

## Chi usa quei file
| Chi | Che cosa legge | Il riporto lo disturba? |
| --- | --- | --- |
| "Preparare lo scambio su FPGA vera", in corso | il core v4 vero; cambia a testo `fnx4_passo.sv`, `fnx4_raccolta.sv` e `fnx4_consegna.sv`, e prende i loro guasti dalla lista di `guasti4.py` | **no:** quei tre file non si toccano, i loro guasti restano nella lista con gli stessi nomi, e il core nuovo fa le stesse cose allo stesso ciclo (2.042 programmi affiancati, 0 differenze, E2) |
| Prove formali sullo scambio, altro account | `fnx4_raccolta.sv`, `fnx4_consegna.sv`, `fnx4_passo.sv` | no, non si toccano |
| Compilatore v4 e memorie da file, in corso | `core-v4/modello/`, e le memorie da file a un commit fissato | no, non si tocca |
| Traduttore, UVM, OpenTitan, tabella di marcia, in corso | niente di questo | no |

Ogni thread lavora nella sua copia del repository: vede il riporto solo quando prende il ramo comune.

**Una regola per le prove di tutti e tre i lavori:** due revisori hanno trovato prove che passavano anche con l'errore. Quindi ogni prova guarda **il circuito costruito**, non il testo di un file, e per ognuna si mette l'errore apposta e si vede che fallisce.

## 1. PUÒ PARTIRE: il riporto di E2, poi K1
**Obiettivo, in quest'ordine, con un salvataggio sul ramo dopo ognuno:**
1. **Il riporto.** Tutta la lista del §3 di `docs/rtl-fpga/cl-v4-exchange/RISULTATI.md`: circuito, comandi AWS, prove e strumenti, registri; tranne `fnx_cl_mappa.h`, perché la mappa della v4 la fa il lavoro 3. Il top nuovo è una copia per la v4 dentro `lab/rtl-fpga/core-v4-shell/rtl/`; quello in `lab/rtl-fpga/fase3/f2/` non cambia.
2. **K1.** La coda degli invii (`XSEND`) nelle LUT invece che in una Block RAM; i comandi della sintesi ricevono numero di core, parole di memoria per core e maschera delle memorie, invece di avere i valori fissi di oggi.

**Scrive solo in:** `lab/rtl-fpga/core-v4/rtl/fnx4_core.sv`, `lab/rtl-fpga/core-v4/guasti4.py`, `lab/rtl-fpga/core-v4/LEGGIMI.md`, `lab/rtl-fpga/core-v4-shell/`, `lab/rtl-fpga/cl-v4-exchange/`, `docs/rtl-fpga/contratti/CL.md` (solo §2), `docs/rtl-fpga/cl-v4-exchange/RISULTATI.md` (solo il §3, per scrivere che il riporto è fatto), `docs/rtl-fpga/core-v4/PIANO-sintesi-v4.md` (solo il §4, i pezzi dei rapporti), `.github/workflows/cl-v4-exchange.yml`, e le cartelle nuove `lab/rtl-fpga/cl-v4-merge/` e `docs/rtl-fpga/cl-v4-merge/`. Non tocca `lab/rtl-fpga/fase3/`, `lab/rtl-fpga/exchange-shell/`, `lab/rtl-fpga/scambio-pcim/`, `lab/rtl-fpga/core-v4/modello/`, `lab/rtl-fpga/core-v4/banco/` e gli altri file di `lab/rtl-fpga/core-v4/rtl/`.

**Prove che lo chiudono:**
1. i quattro file del circuito nelle cartelle vere, tolti i commenti, sono uguali a quelli provati da E2 (`lab/rtl-fpga/cl-v4-exchange/rtl/` al commit b1b6b9a1): lo dice un programma, non un'occhiata. In più `fai_ponte.py --controlla` passa: il ponte lo scrive lui, e se i cambi non sono lì dentro il primo che lo rilancia toglie il registro 0x30 senza avvisi (provato dal revisore);
2. le prove di E2, lanciate sui file veri: i 271 programmi dalla CL intera, i 2.022 di `lab/rtl-fpga/core-v4/prove4.py`, il ponte, il `rst` dei core, i 174 guasti. In più la lista dei guasti del core, `lab/rtl-fpga/core-v4/guasti4.py`, intera: tutti presi. Oggi con il core di E2 si ferma prima di cominciare, per il testo della riga 164 (visto dal revisore). **Un guasto messo nel file vero deve farle fallire:** è la prova che non guardano più la copia;
3. comandi AWS: `fai_aws.py --controlla`, `prova_rapporti.py`, `test_aws_finto.sh`, `test_macchina.sh` e `test_collect.py` passano. L'elenco dei file che la macchina scarica contiene lo scambio e non l'anello. Con il top vecchio messo apposta **si ferma prima di accendere la macchina**. Dopo K1 si aggiunge la taglia: si chiede una misura diversa da quella di serie (per esempio 4 × 2 core, memoria in 1 su 4) e **si apre con Yosys la cartella del circuito lasciata da `test_macchina.sh` (caso `passa`, con `FNX_TIENI=1`, se no la cancella), senza passargli parametri**: core, parole di memoria e core con memoria contati nella rete sono quelli chiesti. Il kit di AWS non passa parametri a Vivado, quindi vale solo quello che il top usa davvero. Guasto apposta: il valore c'è nel file ma il top non lo usa (provato dal revisore: i core restano 64), e la prova deve fallire. Nel rapporto il numero di core è contato nel circuito, non copiato dal comando. Valore mancante, scritto male, o maschera più larga dei core: ci si ferma prima di accendere, se no L2 si pagherebbe a 64 core;
4. `regola.py` legge ancora le righe della sintesi già pagata del 24/12, scritte dai rapporti di prima. Il file intero deve ancora arrivare: si prova con righe finte nel formato vecchio, e sul file vero quando c'è. `regola.py --prova` passa: confronta le sue frasi con quattro documenti, compreso `lab/rtl-fpga/core-v4-shell/LEGGIMI.md`: quelle frasi non si toccano;
5. le prove di chi usa il core da fuori passano senza cambiare i loro file: `lab/rtl-fpga/exchange-shell/run_tests.py`, i programmi sui core veri di `lab/rtl-fpga/scambio-pcim/`, le prove veloci di `lab/rtl-fpga/f2-exchange-prep/`, e `prova_mappa` di `lab/rtl-fpga/fase3/banco/test_cl.py`, che legge la tabella di `docs/rtl-fpga/contratti/CL.md`;
6. K1: gli stessi 2.022 programmi giusti, e il core affiancato a quello di E2 senza differenze a nessun ciclo; la lista di `guasti4.py` di nuovo intera, perché ha guasti sulla coda. Yosys conta al più **4,5 Block RAM** per core (oggi 5) e 2 URAM. Si può: il revisore l'ha provato in una copia, e la coda costa 24 blocchi di LUT in più per core; il percorso più lungo si confronta con quello di E2 e si scrive di quanto cambia: al revisore Yosys ha dato 6-8 % in più, su un percorso che non passa dalla coda, quindi va capito;
7. maschera: con 8 × 8 core e memoria in 1 core su 4, le URAM contate da Yosys sono quelle attese dal conto a mano. La maschera è quella di `memory_mask.py`, rifatta in un secondo modo. Il caricatore rifiuta un programma che usa la memoria di un core che non ce l'ha. Con 32.768 parole per core (64 KiB) i programmi restano giusti;
8. il conto delle memorie **e delle LUT** a 256, 266 e 324 core rifatto con i numeri nuovi, contro il 92 % di qui;
9. gstack e revisore esterno puliti, per il riporto e per K1 separatamente.

**Trappole:**
- **niente si cancella** (regola 5). E2 dice di togliere la sua cartella `rtl/`: invece si sposta con `git mv` in una cartella con un altro nome, con scritto che è una copia ferma. Così chi la cercasse ancora si ferma con un errore, e non prova la copia vecchia credendola vera. Lì va anche il core di prima, che serve al confronto affiancato e a `space.py`;
- `prove_cl4.py`, `guasti_cl4.py` e `fnx4_anello.sv` restano, ma le prove vecchie si fermano subito e dicono quale lanciare al loro posto;
- circuito, `sources.txt` e `make_rtl.py` cambiano nello stesso commit, se no le prove si fermano a metà strada;
- la memoria nei rapporti: **deciso qui, da rivedere:** diventa un pezzo a parte con il suo numero, fuori dal confronto con la strada B. Se è il pezzo più lento di tutti, il rapporto deve dirlo;
- i valori di serie (8 × 8 core, memoria ovunque) restano solo nel circuito e nelle prove. **`lancia.sh` non ne ha: senza le misure scritte si ferma.** La taglia vera la decide L1, quando lr10 è compilato nella forma finale;
- `memory_mask.py` è in `lab/rtl-fpga/compilatore-v4/unfinished/part2/compilatore-v4/`, non ancora rivisto, e il thread del compilatore può spostarlo: si legge al commit b1b6b9a1 e non si cambia. Da dove sta non parte (manca il modulo `isa`): si copia la sua cartella accanto a copie di `fase1/`, `fase2/`, `fase3/`, `quota-scambio/` e `o8-memorie/`;
- Rocket e lr10 finora non hanno usato più di 85 posti della coda, che ne ha 512 (MISURATO: 85 il Rocket, 60 lr10). Una coda più corta costerebbe ancora meno, ma vale solo per i chip provati: si scrive come possibilità, il valore resta 512;
- in `guasti4.py` la forma della lista `GUASTI`, i nomi degli altri guasti e le costanti dei file (`A C S R K M`) restano: li legge un thread in corso;
- il workflow di E2 parte solo dal ramo comune e dal ramo del thread di E2: si aggiunge il ramo del proprio thread, se no per provare si finirebbe a salvare sul ramo comune un lavoro a metà. Ogni lancio ferma il precedente.

**Fretta:** alta. La prossima sintesi a pagamento non si lancia prima del punto 1. K1 è stimato 1 giorno in W, il riporto non è in W.

## 2. PUÒ PARTIRE: l'orologio più lento per i core (E3)
**Perché serve:** le porte di AWS vanno a 250 MHz fissi. Il circuito di prova fa 229,9 MHz (RIPORTATO), e a 324 core ne bastano 190-198 per il 5,5× (STIMATO, `docs/rtl-fpga/lavori-lanciabili/CONTROLLO-24-12-sintesi.md`). Quindi i core devono poter girare più piano delle porte.

**Perché adesso:** il controllo di oggi pomeriggio lo faceva aspettare, perché il confine fra i due orologi dipendeva da dove finiva lo scambio. Ora si sa. Il file intero della sintesi non serve per costruirlo: la frequenza è un parametro.

**Obiettivo:** i core e il ponte a una frequenza scelta quando si costruisce il circuito, le porte di AWS a 250 MHz.

**Legge, senza cambiarli:** al commit b1b6b9a1 `lab/rtl-fpga/cl-v4-exchange/`, `lab/rtl-fpga/exchange-shell/`, `lab/rtl-fpga/scambio-pcim/`, `lab/rtl-fpga/core-v4/`, `lab/rtl-fpga/core-v4-shell/`, `lab/rtl-fpga/fase3/`.

**Scrive solo in:** `lab/rtl-fpga/cl-v4-clock/` e `docs/rtl-fpga/cl-v4-clock/`, cartelle nuove, più `.github/workflows/cl-v4-clock.yml` se serve. **Ultimo passo, solo quando il lavoro 1 ha chiuso il punto 2** (lo dice la sua pagina dei risultati in `docs/rtl-fpga/cl-v4-merge/`): porta le modifiche nel top della v4 e nei comandi AWS in `lab/rtl-fpga/core-v4-shell/`, nelle prove in `lab/rtl-fpga/cl-v4-exchange/`, nel suo workflow `.github/workflows/cl-v4-exchange.yml`, in `docs/rtl-fpga/contratti/CL.md` §2 e nel §4 di `docs/rtl-fpga/core-v4/PIANO-sintesi-v4.md`. Se il lavoro 1 non ha ancora chiuso, consegna le modifiche pronte e lo scrive a Mirco: l'innesto lo fa **lo stesso thread**, riaperto quando il lavoro 1 chiude. E3 non è finito prima dell'innesto.

**Prove che lo chiudono:**
1. i 271 programmi dalla CL intera con due orologi veri nel banco: core a 250, 225, 200 e 187,5 MHz e a rapporti a caso, con fasi a caso: 0 sbagliati;
2. il passaggio fra i due orologi da solo: file piene e vuote, rapporti a caso, almeno 100 milioni di cicli, e ogni segnale che attraversa arriva a caso un ciclo prima o dopo. Niente perso, doppio o fuori ordine;
3. **ogni filo che passa da un orologio all'altro** è in un elenco fatto da un programma sulla rete di Yosys, e passa solo dai moduli scritti per questo. Un filo messo apposta fuori da lì deve farlo fallire;
4. spegnimento, `rst` dei core e sessione nuova, a scambio pieno, con i due orologi: i 32 casi di E2, e senza il `rst` devono fallire come là. Anche il reset della shell a metà di un trasferimento;
5. i vincoli di tempo per Vivado, e un controllo che si ferma se l'orologio dei core non ne ha uno;
6. il top con le porte vere di AWS passa `lint.sh`; Yosys conta quanto costa in LUT e memorie;
7. quanti cicli in più costa uno scambio, misurati: servono al compilatore;
8. guasti messi apposta nei file nuovi, tutti visti;
9. **dopo l'innesto, sui file veri, con K1 dentro:** di nuovo le prove 1, 3, 4, 6 e 8. I comandi AWS passano (`fai_aws.py --controlla`, `prova_rapporti.py`, `test_aws_finto.sh`, `test_macchina.sh`). I file nuovi sono nell'elenco che la macchina scarica. I vincoli stanno in uno dei file che gli script del kit leggono **per nome**, e la prova prende quei nomi dagli script veri: in un file con un altro nome Vivado li ignorerebbe, e la prova deve fallire. **Senza vincoli ci si ferma prima di accendere.** La frequenza chiesta è quella scritta nel circuito costruito. Ogni IP che il circuito usa è letta dallo script di sintesi: tolta una, ci si ferma prima di accendere. Passa anche `regola.py --prova`, che confronta alla lettera la tabella del §4 di `docs/rtl-fpga/core-v4/PIANO-sintesi-v4.md`. I rapporti misurano tutti e due gli orologi;
10. gstack e revisore esterno puliti, per il circuito e di nuovo per l'innesto.

**Trappole:**
- i comandi AWS di oggi non sanno niente di un secondo orologio: `sulla_macchina.sh` copia solo nella cartella del circuito, nessuno script nomina i vincoli, e `rapporti.tcl` guarda solo `clk_main_a0`. Lasciandoli così si pagherebbe una sintesi che non misura i core;
- `clk_main_a0` su F2 è fisso a 250 MHz. AWS dà un generatore (AWS_CLK_GEN) che vicino a noi ha 187,5, 200 e 225 MHz; in alternativa un MMCM nostro, con la frequenza che si vuole. La scelta va scritta nel piano, con il perché. Con il generatore di AWS il programma host deve togliere il reset dopo aver caricato l'immagine, e il blocco deve chiamarsi proprio AWS_CLK_GEN e stare nel top. Servono anche la porta SDA, che oggi nel top è fissa a zero, le righe che leggono le sue IP nello script di sintesi, che nel modello di AWS sono commentate, e le IP scaricate davvero: oggi `sulla_macchina.sh` va avanti anche se mancano;
- **dove passa il confine:** si parte da lo scambio a 250 MHz e tutto il resto più lento, così il PCIe non rallenta. L'altra forma, tutto lento, va confrontata nel piano;
- le file asincrone di Xilinx non girano in Verilator: o si scrivono nostre, o si prova un modello, e lo si dice;
- con la stessa frequenza dalle due parti e il passaggio spento, il circuito deve essere quello di E2, ciclo per ciclo;
- il registro 0x30 tiene fermi i core mentre lo scambio va avanti: è il caso più delicato con due orologi;
- il clock vero non si può sapere gratis: qui si prova che funziona, non quanto va veloce.

**Fretta:** alta. Serve alla sintesi alla taglia di lr10 (L2) e alla CL piccola con lo scambio (QK). In W: 3 giorni.

## 3. PUÒ PARTIRE: il programma host per la v4 (H1)
**Perché adesso:** aspettava E2 per sapere registri e modo di azzerare i core. Ora ci sono. Non aspetta il formato finale del compilatore: legge i programmi ISA v4 che ci sono già.

**Obiettivo:** i tre pezzi di `docs/rtl-fpga/runtime-host/DOPO-parte-v4.md`, sotto il nucleo già fatto: posti alternati, caricatore in C, corsa e lotti. In più la porta verso la CL vera di E2: registri, DMA e scambio.

**Legge, senza cambiarli:** al commit b1b6b9a1 `lab/rtl-fpga/runtime-host/`, `lab/rtl-fpga/core-v4/`, `lab/rtl-fpga/isa-v4/`, `lab/rtl-fpga/cl-v4-exchange/`, `lab/rtl-fpga/exchange-shell/`, `lab/rtl-fpga/scambio-pcim/`, `lab/rtl-fpga/fase3/`.

**Scrive solo in:** `lab/rtl-fpga/host-v4/` e `docs/rtl-fpga/host-v4/`, cartelle nuove, più `.github/workflows/host-v4.yml` se serve. Se il nucleo deve cambiare, consegna la modifica pronta: nessun altro lo sta toccando, ma lo leggono in due.

**Prove che lo chiudono:**
1. caricatore: stessa immagine della macchina, bit per bit, di `lab/rtl-fpga/core-v4/modello/carica4.py`; stessi programmi accettati e rifiutati, anche rotti apposta e con misure del core diverse, una alla volta;
2. sequenze a caso di corse, depositi, fotografie, ripristini e caricamenti, 1-3 FPGA: stato uguale al modello C++ dopo ogni azione;
3. **sulla CL intera di E2 in Verilator, passando solo dalle porte della shell**, 1-3 FPGA: gli stessi risultati del modello, nessun blocco, anche con host lento e con un altro programma caricato dopo una fermata e dopo un errore a metà corsa;
4. azzeramento: la sequenza di 5 passi del §3 di `docs/rtl-fpga/cl-v4-exchange/RISULTATI.md`, a scambio pieno. Saltando uno alla volta l'attesa di `fermo`, il `rst` dei core, l'azzeramento degli anelli o la lettura di 0x08, la prova deve fallire, oppure si scrive perché quel salto lì non fa danno. L'attesa di 1 ms si controlla solo che ci sia;
5. PicoRV32 con una FPGA (`lab/rtl-fpga/core-v4/chip/chip4.py`): nomi, larghezze e memorie vere;
6. la mappa dei registri della v4, un file suo: un programma la confronta con il circuito, non solo con la carta;
7. AddressSanitizer e UBSan puliti; guasti messi apposta, tutti visti;
8. prima di chiudere, le prove 3, 4 e 6 rifatte sul circuito che sta sul ramo quel giorno. L'elenco dei file si prende da `lab/rtl-fpga/cl-v4-exchange/sources.txt`, mai scritto a mano: il riporto sposta le cartelle. Se E3 è già sul ramo si usa il suo banco a due orologi, e se il circuito chiede all'host di togliere il reset, quel passo entra in H1;
9. gstack e revisore esterno puliti.

**Trappole:**
- la porta di `docs/rtl-fpga/runtime-host/DOPO-parte-v4.md` è di prima dello scambio vero: si adatta al contratto `docs/rtl-fpga/scambio-pcim/SCAMBIO.md`, usando `lab/rtl-fpga/exchange-shell/host/`, che c'è già;
- `fnx_cl_mappa.h` della fase 3 non si tocca: una sua prova vuole gli stessi nomi nel circuito vecchio;
- `xs_open` va chiamata prima di riservare molta memoria;
- gli errori della CL non si spengono da soli, nemmeno ricaricando: si leggono e si spengono prima di ripartire;
- le misure (core, posti, lotti) si leggono dai registri, mai scritte nel codice: K1 ed E3 le cambieranno;
- restano fuori le memorie riempite da file (hanno un thread loro: qui la memoria parte da 0). Il pezzo dell'host di `docs/rtl-fpga/lavori-lanciabili/CONTROLLO-24-12-memorie.md` si innesta dopo H1, con un incarico a parte. Fuori anche la stampa, la fine del test, l'accensione su AWS e il reset dell'orologio di E3, tranne il caso della prova 8.

**Fretta:** alta. In W sono 9,5 giorni: è il più lungo dei tre, e le prove su una FPGA vera (T2) lo aspettano. Si salva sul ramo pezzo per pezzo.

## Che cosa aspetta ancora
| Lavoro | Che cosa aspetta |
| --- | --- |
| Sintesi alla taglia di lr10 (L2) | il riporto, K1, E3, lr10 compilato nella forma finale (L1), la misura di Verilator (V1) e la scelta di Mirco sulla corsia. La lancia Mirco |
| CL piccola con lo scambio per 1 FPGA (QK) | E3. Le quattro righe che servono per fare l'immagine AWS (`docs/rtl-fpga/f2-exchange-prep/RISULTATI.md` §4) entrano qui, quando quel thread ha chiuso |
| Stampa e fine del test (D1) | H1 e un altro sì di Mirco |
| Prove su FPGA vera (T2) | H1 e le sintesi; si pagano |

**Per la tabella di marcia:** il riporto non è una riga di `works.csv`, e L2 deve aspettarlo. La aggiunge il thread della tabella di marcia, se il coordinatore glielo dice.

**GitHub Actions è pieno:** alle 22:20 c'erano 19 macchine al lavoro su 20 e circa 50 lavori in coda. I tre lavori cominciano con le prove nel container e usano Actions solo per quelle lunghe.

## Testi di incarico pronti
> **1.** Porta nelle cartelle vere le modifiche provate da E2 e correggi i comandi AWS; poi fai K1, il secondo lavoro sulla memoria (coda degli invii nelle LUT, maschera delle memorie nei comandi della sintesi). Repository Mircoguidetti/fenvix: passa subito al ramo `claude/agenti` (quello di partenza è vecchio) e leggi `CLAUDE.md`, la regola per le prove e il paragrafo 1 di `docs/rtl-fpga/lavori-lanciabili/CONTROLLO-24-12-e2.md`, che contiene obiettivo, file permessi, trappole e prove di chiusura; poi tutto `docs/rtl-fpga/cl-v4-exchange/RISULTATI.md`, soprattutto il §3, e `lab/rtl-fpga/cl-v4-exchange/README.md`. Scrivi solo nei file elencati nel paragrafo 1, più le cartelle nuove `lab/rtl-fpga/cl-v4-merge/` e `docs/rtl-fpga/cl-v4-merge/` per piano, prove e risultati. Mentre lavori sei il solo a cambiare quei file; altri thread però li leggono, quindi sul ramo comune arrivano solo pezzi finiti e rivisti, mai a metà. Per le prove lunghe c'è il workflow di E2, `.github/workflows/cl-v4-exchange.yml`. Lì vale la regola 4 di Mirco del 24/12 (istruzioni del progetto), che prevale su quello che `CLAUDE.md` dice di GitHub Actions: se fa finire prima una prova si usa, e per le macchine standard gratuite non serve un altro sì; mai macchine a pagamento, mai chiavi o dati privati nei log, al massimo 6 macchine insieme, perché le 20 sono di tutti e adesso c'è coda: comincia nel container; nel checkout serve `fetch-depth: 0` e il workflow parte da un push che cambia un file apposta, sul ramo del tuo thread: sul ramo comune va solo il risultato pulito. Prima il riporto, intero, in un solo salvataggio con circuito, elenchi e prove; quando è pulito e sul ramo, K1. Alla fine scrivi in `docs/rtl-fpga/cl-v4-merge/RISULTATI.md`, in cima, se riporto e K1 sono chiusi: il lavoro sull'orologio aspetta quella riga. Strumenti: `bash lab/rtl-fpga/installa.sh` per primo; Yosys a parte, `yowasp-yosys==0.72.0.0.post1310` in `/home/claude/strumenti/venv-yosys`; i file di AWS per il top con `lab/rtl-fpga/fase3/f2/prendi_aws_cl.sh`; `sdk/userspace` di aws-fpga al commit c0671419, con `AWS_FPGA` che lo indica (i comandi sono in `.github/workflows/exchange-shell.yml`); `tclsh` 8.6 si compila dai sorgenti pubblici tcltk/tcl, etichetta core-8-6-15, in `/home/claude/strumenti/inst-tcl`, senza pacchetti di sistema. I programmi di prova degli altri si lanciano da una copia fuori dal repository, perché alcuni riscrivono i loro risultati: prima di ogni commit `git status` deve mostrare solo i file permessi. Codice e commit in inglese, documenti per Mirco in italiano semplice. Niente spese, niente cancellazioni, nessun server acceso, nessuna sintesi lanciata. Nessuna misura già fatta da rifare, nessun messaggio agli altri thread. gstack e revisore esterno a ogni passo, fino a zero critici e alti. `git pull` prima del push, mai `--force`; se c'è un conflitto fuori dai tuoi file, fermati.

> **2.** Fai E3: i core v4 devono poter girare a un orologio più lento dei 250 MHz fissi delle porte di AWS. Repository Mircoguidetti/fenvix: passa subito al ramo `claude/agenti` (quello di partenza è vecchio) e leggi `CLAUDE.md`, la regola per le prove e il paragrafo 2 di `docs/rtl-fpga/lavori-lanciabili/CONTROLLO-24-12-e2.md`, che contiene obiettivo, file permessi, trappole e prove di chiusura; poi `docs/rtl-fpga/cl-v4-exchange/RISULTATI.md`, `docs/rtl-fpga/scambio-pcim/SCAMBIO.md`, `docs/rtl-fpga/exchange-shell/RISULTATI.md` §4 e le guide degli orologi nel kit di AWS (cartella hdk/docs al commit c0671419, si scarica con `lab/rtl-fpga/fase3/f2/prendi_aws_cl.sh`). Il circuito si legge al commit b1b6b9a1, senza cambiarlo. Scrivi solo in `lab/rtl-fpga/cl-v4-clock/` e `docs/rtl-fpga/cl-v4-clock/`, più il file nuovo `.github/workflows/cl-v4-clock.yml` se usi GitHub Actions. I file comuni si toccano solo all'ultimo passo, come dice il paragrafo 2: quando `docs/rtl-fpga/cl-v4-merge/RISULTATI.md` sul ramo dice che riporto e K1 sono chiusi. Se non lo dice ancora, consegna le modifiche pronte e scrivilo a Mirco. Lì vale la regola 4 di Mirco del 24/12 (istruzioni del progetto), che prevale su quello che `CLAUDE.md` dice di GitHub Actions: se fa finire prima una prova si usa, e per le macchine standard gratuite non serve un altro sì; mai macchine a pagamento, mai chiavi o dati privati nei log, al massimo 6 macchine insieme, perché le 20 sono di tutti e adesso c'è coda: comincia nel container; nel checkout serve `fetch-depth: 0` e il workflow parte da un push che cambia un file apposta, sul ramo del tuo thread: sul ramo comune va solo il risultato pulito. Comincia da un piano corto, rivisto prima del codice, che sceglie dove passa il confine fra i due orologi e chi genera quello lento. Strumenti: `bash lab/rtl-fpga/installa.sh` per primo; Yosys a parte, `yowasp-yosys==0.72.0.0.post1310` in `/home/claude/strumenti/venv-yosys`; i file di AWS per il top con `lab/rtl-fpga/fase3/f2/prendi_aws_cl.sh`; `sdk/userspace` di aws-fpga al commit c0671419, con `AWS_FPGA` che lo indica (i comandi sono in `.github/workflows/exchange-shell.yml`); `tclsh` 8.6 si compila dai sorgenti pubblici tcltk/tcl, etichetta core-8-6-15, in `/home/claude/strumenti/inst-tcl`, senza pacchetti di sistema. I programmi di prova degli altri si lanciano da una copia fuori dal repository, perché alcuni riscrivono i loro risultati: prima di ogni commit `git status` deve mostrare solo i file permessi. Codice e commit in inglese, documenti per Mirco in italiano semplice. Niente spese, niente cancellazioni, nessun server acceso, nessuna sintesi lanciata. Nessuna misura già fatta da rifare, nessun messaggio agli altri thread. gstack e revisore esterno a ogni passo, fino a zero critici e alti. `git pull` prima del push, mai `--force`; se c'è un conflitto fuori dai tuoi file, fermati.

> **3.** Fai H1: il programma host per il core v4, cioè posti alternati, caricatore in C, corsa e lotti, e la porta verso la CL vera. Repository Mircoguidetti/fenvix: passa subito al ramo `claude/agenti` (quello di partenza è vecchio) e leggi `CLAUDE.md`, la regola per le prove e il paragrafo 3 di `docs/rtl-fpga/lavori-lanciabili/CONTROLLO-24-12-e2.md`, che contiene obiettivo, file permessi, trappole e prove di chiusura; poi `docs/rtl-fpga/runtime-host/DOPO-parte-v4.md` (il disegno), `docs/rtl-fpga/runtime-host/PROGETTO-runtime.md`, `lab/rtl-fpga/runtime-host/README.md`, `docs/rtl-fpga/isa-v4/ISA-v4.md`, `docs/rtl-fpga/scambio-pcim/SCAMBIO.md` e `docs/rtl-fpga/cl-v4-exchange/RISULTATI.md` §3. I file degli altri si leggono al commit b1b6b9a1, senza cambiarli; solo la prova 8 usa il circuito che sta sul ramo quel giorno. Scrivi solo in `lab/rtl-fpga/host-v4/` e `docs/rtl-fpga/host-v4/`, più il file nuovo `.github/workflows/host-v4.yml` se usi GitHub Actions. Lì vale la regola 4 di Mirco del 24/12 (istruzioni del progetto), che prevale su quello che `CLAUDE.md` dice di GitHub Actions: se fa finire prima una prova si usa, e per le macchine standard gratuite non serve un altro sì; mai macchine a pagamento, mai chiavi o dati privati nei log, al massimo 6 macchine insieme, perché le 20 sono di tutti e adesso c'è coda: comincia nel container; nel checkout serve `fetch-depth: 0` e il workflow parte da un push che cambia un file apposta, sul ramo del tuo thread: sul ramo comune va solo il risultato pulito. Comincia da un piano corto, rivisto prima del codice, che aggiorna il disegno allo scambio vero. Poi un pezzo alla volta, ognuno provato, rivisto e salvato sul ramo: caricatore, posti alternati, corsa e lotti sul modello, CL intera in Verilator. Strumenti: `bash lab/rtl-fpga/installa.sh` per primo; i file di AWS per il top con `lab/rtl-fpga/fase3/f2/prendi_aws_cl.sh`; `sdk/userspace` di aws-fpga al commit c0671419, con `AWS_FPGA` che lo indica (i comandi sono in `.github/workflows/exchange-shell.yml`). I programmi di prova degli altri si lanciano da una copia fuori dal repository, perché alcuni riscrivono i loro risultati: prima di ogni commit `git status` deve mostrare solo i file permessi. Codice e commit in inglese, documenti per Mirco in italiano semplice. Niente spese, niente cancellazioni, nessun server acceso, nessuna sintesi lanciata. Nessuna misura già fatta da rifare, nessun messaggio agli altri thread. gstack e revisore esterno a ogni passo, fino a zero critici e alti. `git pull` prima del push, mai `--force`; se c'è un conflitto fuori dai tuoi file, fermati.

## Revisione
Skill gstack: `plan-eng-review` (`gstack/16-plan-eng-review-e2.md`). Revisore esterno nuovo, solo file e domanda (`gstack/17-revisore-esterno-e2.md`).

| Giro | Critici / alti / medi / bassi | Esito |
| --- | --- | --- |
| 1 | 0 / 2 / 4 / 7 | non pulito; corretti tutti: mancavano le prove dopo l'innesto dell'orologio e quella che la taglia chiesta arrivi a Vivado |
| 2 | 0 / 1 / 3 / 6 | non pulito; corretti tutti: la prova sulla taglia guardava il testo e non il circuito. Aggiunta una regola per tutte le prove |
| 3 | 0 / 0 / 2 / 3 | **pulito**; corretti tutti: le IP del generatore di AWS, H1 se E3 arriva prima |

Tutti e tre i revisori confermano che i tre lavori possono partire adesso, insieme. Le ultime correzioni, solo dettagli, non le ha rilette nessuno.
