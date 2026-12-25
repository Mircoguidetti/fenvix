# lr10 con tutti i 97 core è chiuso: che cosa parte adesso (25/12/2026, 06:15 in Italia)

**Sì, partono due lavori, a 0 €.**
1. **I guasti che nessuna prova vede:** thread nuovo. Ne resta da capire più o meno la metà.
2. **La misura di Verilator con tutti i core al lavoro:** la prepara il thread del kit, che oggi è fermo in attesa del lancio. La spesa la decide Mirco.

**Le tre risposte:**
- **Che cosa sblocca il risultato?** Nella tabella di marcia niente che possa partire subito. Chiude M1 (lr10 con memoria e programma dentro il motore). I lavori che aspettavano M1 aspettano ancora altro (tabella in fondo).
- **Conviene aggiungere le corse a Verilator?** Sì. Costa circa **1,20 € in più** (da 12 a 13 €) e **il massimo resta 22,39 €** (STIMATI, IVA compresa).
- **I 33 guasti mai visti?** Sì, un lavoro a parte, e **adesso**. Una prova veloce fatta qui dice che **14 non cambiano niente nel chip, 18 possono cambiarlo e 1 non si sa ancora**.

Parole usate: **guasto** è un'istruzione del programma compilato cambiata apposta, per vedere se le prove se ne accorgono; **stato** è il contenuto di tutti i registri e le memorie del chip in un certo momento; **3x3** è il chip di prova con 6 core; **coppia** è una corsa del programma vecchio e una di quello nuovo, una dopo l'altra.

## Cosa ha verificato / cosa NON ha verificato
- **MISURATO qui:** i 112 guasti rifatti uguali e passati a un risolutore di formule (`lab/rtl-fpga/lavori-lanciabili/faults_probe.sh`, risposte in `faults_probe.txt`). Nessuno dei 79 già visti dalle prove risulta "senza effetto": se fosse successo, il metodo sarebbe sbagliato.
- **STIMATO:** la spesa in più, contata in due modi con lo stesso risultato (`allcores_cost.py` e `allcores_cost.awk`).
- **Verificato leggendo:** chi lavora adesso e su quali file; che la misura di Verilator non risulta ancora lanciata (ultimo messaggio di quel thread: 24/12, 15:51); che `lab/rtl-fpga/unseen-faults/` non esiste.
- **NON verificato:** se il chip può arrivare davvero, partendo dal reset, agli stati in cui i 18 guasti si vedono; le durate; se il +6 % di Verilator è vero.

## 1. PUÒ PARTIRE: i guasti che nessuna prova vede
**Perché serve.** Nessuno di questi guasti è un errore trovato nel compilatore. Dicono quanto sono buone le nostre prove. Se una prova non vede un guasto messo apposta, potrebbe non vedere un errore vero dello stesso tipo.

**A che punto siamo, ed è già buono:**
| | Guasti |
| --- | --- |
| messi | 112 |
| non cambiano niente nel chip, da qualunque stato | 14 |
| **possono cambiare qualcosa, o non si sa** | **98** |
| di questi, visti dalle prove | **79 (81 %)** |
| di questi, mai visti | 19 (18 con effetto, 1 da capire) |

7 dei 14 sono facili da capire: l'istruzione è `OR` di un registro con se stesso, cioè una copia, e `AND` di un registro con se stesso fa la stessa copia.

**Perché adesso.** Queste prove servono di nuovo quando lr10 sarà compilato nella forma finale (L1), dopo il compilatore v4. Vanno migliorate prima. Nessuno sta toccando quei file.

**Obiettivo:** sapere di ogni guasto se cambia qualcosa, e avere prove che vedono quasi tutti quelli che contano. Poi passarci lr10.

**Legge, senza cambiarli:** al commit 460904c7 `lab/rtl-fpga/lr10-all-cores/` e `lab/rtl-fpga/lr10-program/`; il compilatore al commit a5e90ee0, come fanno già i loro script; la prova veloce di qui.

**Scrive solo in:** `lab/rtl-fpga/unseen-faults/` e `docs/rtl-fpga/unseen-faults/`, cartelle nuove; `.github/workflows/unseen-faults.yml` se serve; e una riga di `lab/rtl-fpga/lr10-program/compile.sh` (prova 6).

**Prove che lo chiudono:**
1. **Ogni guasto ha una risposta, per i 112.** "Non cambia niente" vale solo se lo dicono due strade diverse: il risolutore di qui e una seconda scritta da capo, con un altro risolutore. I 79 già visti non devono mai uscire "senza effetto". Il risolutore ne ha lasciati 7 senza risposta (1 mai visto e 6 già visti): si riprovano con più tempo;
2. **"Cambia qualcosa" si fa vedere.** Lo stato trovato dal risolutore si carica nel modello del motore: il programma buono dà lo stesso risultato dell'interprete, quello guasto no. `run_states` oggi carica solo registri e ingressi, e le memorie restano a zero: quindi al risolutore si chiedono stati **con le memorie a zero** (`faults_probe.py` con `--zero`: tutti e 18 cambiano ancora qualcosa), oppure si estende la propria copia di `run_states`. Serve anche un programma che scriva lo stato, perché `states.py` prende solo numeri di partenza. Se con lo stesso identico stato il motore non cambia risultato, è sbagliata la formula;
3. **Il chip ci può arrivare?** Per ognuno dei 19: sì, con una corsa dal reset o da uno stato preso da una corsa vera; no, con una dimostrazione; oppure "non stabilito", scritto così. Al massimo un giorno di lavoro su questo punto;
4. **Prove migliori.** Si guarda perché i 19 sfuggono (l'istruzione non fa mai la differenza, oppure la fa e si perde per strada) e si cambiano gli stati a caso di conseguenza. Poi si misura su **almeno 100 guasti nuovi**, scelti con numeri di partenza scritti nel piano prima di cominciare e con le copie scartate. **Traguardo: visto almeno il 90 % di quelli che cambiano qualcosa** (oggi 81 %, sui vecchi). I guasti senza risposta contano come "cambiano qualcosa": così non si scartano quelli difficili. Sotto il 90 % si scrive quanto manca e che cosa servirebbe;
5. **Le prove nuove su lr10, senza guasti:** 0 differenze dall'interprete. Una differenza vera è un errore nostro: si riduce al caso più piccolo e si scrive subito a Mirco. Resta un comando solo, pronto per lr10 nella forma finale;
6. **Un difetto piccolo da chiudere:** `lab/rtl-fpga/lr10-program/compile.sh` prende da git solo `lab/rtl-fpga`, e in una cartella vuota si ferma alla fine perché manca `docs/rtl-fpga/contratti/isa.csv`. Si aggiunge `docs/rtl-fpga/contratti` a quella riga e si prova con `V4=` due cartelle nuove e vuote, una per la riga di prima e una per quella corretta (`setup.sh` riempie quella solita, e lì passerebbe anche senza la correzione). Con la riga di prima deve fermarsi; con quella nuova le impronte del 3x3 devono restare le stesse;
7. gstack e revisore esterno puliti.

**Trappole:**
- il risolutore parte da **qualunque** stato, anche da stati che il chip non avrà mai. Per esempio 132 registri contengono una lettura di memoria fatta un ciclo prima, e valgono sempre quanto la memoria. Quindi "cambia qualcosa" qui è un limite alto, "non cambia niente" invece è sicuro;
- migliorare le prove guardando i 19 guasti e poi contarle sugli stessi 19 non vale: per questo la prova 4 usa guasti nuovi;
- quasi metà delle `OR` del 3x3 sono copie (18.599 su 39.404): se restano nel sorteggio, i guasti finti fanno sembrare le prove peggiori di quello che sono;
- gli stati a caso di oggi partono con le memorie a zero, e due valori a caso di 16 bit non sono quasi mai uguali: sono le prime due cose da guardare;
- la prova veloce non guarda se una lettura esce dalla memoria: lì il motore si ferma, e lei direbbe "non cambia niente". Nei 14 di oggi non succede, ma lo ha guardato solo il revisore, senza un programma salvato: è il primo passo del lavoro, prima dei 100 nuovi;
- lr10 compilato chiede 10,4 GB e circa 36 minuti (MISURATO da `lr10-all-cores`): un solo processo per macchina.

**Fretta:** media. Va chiuso prima di L1, che aspetta il compilatore. Stima: 2-3 giorni, **non verificata**.

## 2. PUÒ PARTIRE: le corse in più nella misura di Verilator
**Perché conviene.**
- Il motore ci mette sempre lo stesso tempo a fare un ciclo del chip, qualunque programma giri. Verilator no.
- Con tutti i core al lavoro Verilator è andato il 6 % più veloce (4 thread, mediana di 4 coppie), ma le corse uguali fra loro ballavano del 18,8 %. Quindi **non è ancora un risultato**.
- Se fosse vero, il 5,5× con tutti i core al lavoro sarebbe **5,2×**. È un buon numero, ed è vicino. Per tornare a 5,5× servirebbe un clock del 6 % più alto: a 324 core **201-210 MHz invece di 190-198** (STIMATO, dal conto di `CONTROLLO-24-12-sintesi.md`). La sintesi di prova, a 64 core, ne ha dati 229,9 (RIPORTATO).
- È la prima domanda che farebbe un cliente. Con la macchina già accesa costa poco. Rifarla dopo vuol dire accendere un altro server.

**Quanto cambia la spesa** (c8a.16xlarge, 10 coppie, STIMATO):
| Velocità di Verilator | Tempo in più | Spesa in più |
| --- | --- | --- |
| 6 kHz | 28 minuti | 1,81 € |
| 9,27 kHz (quella dell'articolo) | 19 minuti | **1,21 €** |
| 12 kHz | 15 minuti | 0,96 € |

La misura tipica passa da 11,68 a circa 12,90 €. Il massimo resta 22,39 €, perché le corse nuove entrano solo nel tempo già previsto: finirebbero verso il minuto 200, e il limite è il 283.

**Che cosa ha già approvato Mirco:** una misura sola su questa macchina, circa 12 €, massimo 22,39 €. Il kit nuovo resta dentro il massimo, ma cambia che cosa si misura e costa un po' di più. Quindi quel thread lo scrive a Mirco insieme ai comandi nuovi, e decide Mirco.

**Se Mirco lancia prima con i comandi di oggi, va bene lo stesso:** quella misura resta valida. In quel caso il lavoro si ferma, e il caso con tutti i core si scrive come "non misurato su un server grande".

**Lo fa il thread "Preparare la misura di Verilator su lr10"**, che ha scritto quei file. Non è un thread nuovo.

**Scrive solo in:** `lab/rtl-fpga/verilator-lr10/` e `docs/rtl-fpga/verilator-lr10/`; `.github/workflows/verilator-lr10.yml` se serve.

**Che cosa si aggiunge:** una tappa dopo le 5 corse finali. 5 coppie con la configurazione che ha vinto e 5 con la migliore senza profili, in ordine alternato (vecchio-nuovo, nuovo-vecchio). Se ha vinto una senza profili, bastano le prime 5.

**Prove che lo chiudono:**
1. **il numero di prima non cambia:** con e senza la tappa nuova, a parità di corse, le righe `NUMBER`, `REFERENCE`, `NO_PROFILES`, `PAPER`, `UNSTEADY` e `MISSING` sono identiche. Guasto apposta: le corse nuove scritte insieme alle altre, e la prova deve vederlo;
2. la tappa nuova che sbaglia impronta, cade, non trova il programma o finisce il tempo: il numero di prima arriva intero, e il rapporto dice che manca solo il caso con tutti i core;
3. ogni corsa nuova finisce al ciclo 491.403 con le impronte di `lab/rtl-fpga/lr10-all-cores/results/expected.txt`. Una impronta cambiata apposta si vede;
4. la corsa intera di prova sul 3x3 qui (`expected.txt` ha solo lr10: programma, ultimo ciclo e impronte del 3x3 sono in `results/3x3-size.txt` e `results/3x3-short.txt` di `lab/rtl-fpga/lr10-all-cores/`), con AWS e server finti, come nelle prove di oggi: `test_bench.sh`, `test_machine.sh`, `test_fake_aws.py`;
5. tempi: nessuna tappa di prima perde minuti, il tetto non cambia, una coppia parte solo se ci sta. Spesa tipica rifatta in due modi;
6. la regola di lettura è scritta nel piano **prima** di misurare: quando il rapporto conta come vero e quando è rumore. E quale velocità vale per il 5,5×: **raccomandazione, da rivedere:** la più alta fra i due programmi, che è la più dura per noi;
7. comandi nuovi fissati a un commit e scaricati per prova, gstack e revisore esterno puliti.

**Trappole:**
- `choose.py` prende la mediana più alta di **tutte** le corse e segnala come disturbo due corse uguali lontane più del 10 %. Se le corse nuove finiscono nello stesso file, un programma diverso sembra un disturbo. Servono un file e un nome a parte;
- i profili si allenano sul programma vecchio: per questo si prova anche la configurazione senza profili;
- sul server mancano i programmi per costruire quello nuovo: si salva già pronto nel repository, con la sua impronta. `on_machine.sh` si aspetta 6 file e `launch.sh` ne elenca 6: vanno cambiati insieme;
- la riga finale conta tutti gli errori: quelli della tappa nuova vanno distinti, se no una misura buona sembra rotta;
- **due coppie di comandi in giro:** il lancio rifiuta una seconda macchina solo mentre la prima è accesa. Dopo la raccolta, un secondo lancio farebbe **pagare due volte**, fino ad altri 22,39 €, e il sì di Mirco è per una misura sola. Quindi: i comandi nuovi si fermano da soli se nella cartella di AWS c'è già una misura (`$HOME/fnx-vl-*/machine.txt`), con la sua prova. Quel file resta anche se il lancio è fallito subito: quindi il messaggio di stop dice di incollarlo in chat, e c'è un modo scritto per ripartire; il messaggio nuovo e `docs/rtl-fpga/verilator-lr10/COME-SI-LANCIA.md` cominciano con "se hai già lanciato i comandi vecchi, non lanciare questi"; e quel thread corregge il messaggio vecchio, così ne resta uno. Fino ad allora valgono i vecchi.

**Fretta:** alta. Mirco può lanciare quando torna al computer. Prima di cominciare, e di nuovo prima di dare i comandi, si controlla se la misura è già partita.

## Che cosa aspetta ancora
| Lavoro | Che cosa aspetta |
| --- | --- |
| lr10 nella forma finale (L1) | il compilatore v4 (A3) |
| Misura di Verilator (V1) | che la lanci Mirco. Mai con una sintesi accesa |
| Sintesi alla taglia di lr10 (L2) | L1, V1 e l'orologio più lento nei file veri (EG); K1 è chiuso. La lancia Mirco |
| Memorie oltre 64 KiB (BM), innesto nei file veri | A3 e l'innesto delle memorie da file. La copia parte adesso: `CONTROLLO-25-12-memorie.md` |
| CL piccola per 1 FPGA (QK) | EG |
| Quello che era già fermo nei controlli del 24/12 | non cambia |

**Per la tabella di marcia:** M1 è chiuso. I due lavori di qui non sono righe di `works.csv`: partono per la regola 3 di Mirco (24/12: "se qualcosa può girare si fa girare"), che lascia la scelta a questa sessione gstack. Lo aggiorna il thread della tabella di marcia, se il coordinatore glielo dice.

## Testi di incarico pronti
> **1.** Scopri quali dei guasti che nessuna prova vede cambiano davvero qualcosa nel chip, migliora le prove da stati a caso finché ne vedono quasi tutti, e passaci lr10. Repository Mircoguidetti/fenvix: passa subito al ramo `claude/agenti` (quello di partenza è vecchio) e leggi `CLAUDE.md` e il paragrafo 1 di `docs/rtl-fpga/lavori-lanciabili/CONTROLLO-25-12-lr10-97-core.md`, che contiene obiettivo, file permessi, trappole e prove di chiusura; poi `docs/rtl-fpga/lr10-all-cores/RISULTATI.md` §4, `lab/rtl-fpga/lr10-all-cores/README.md` e la prova veloce in `lab/rtl-fpga/lavori-lanciabili/` (`faults_probe.py`, `faults_probe.sh`, `faults_probe.txt`): è il punto di partenza, copiala nella tua cartella e non cambiarla lì. Scrivi solo in `lab/rtl-fpga/unseen-faults/` e `docs/rtl-fpga/unseen-faults/`, cartelle nuove, più la riga di `compile.sh` della prova 6. Ogni prova deve fallire con un errore messo apposta. Per le prove lunghe vale la regola 4 di Mirco del 24/12 (istruzioni del progetto), che prevale su quello che `CLAUDE.md` dice di GitHub Actions: se fa finire prima una prova si usa, e per le macchine standard gratuite non serve un altro sì; mai macchine a pagamento, mai chiavi o dati privati nei log, al massimo 4 macchine insieme, perché le 20 sono di tutti e adesso c'è coda: comincia nel container; il file è `.github/workflows/unseen-faults.yml`, nel checkout serve `fetch-depth: 0` e parte da un push che cambia un file apposta, sul ramo del tuo thread: sul ramo comune va solo il risultato pulito. Strumenti: `bash lab/rtl-fpga/installa.sh` per primo; poi `setup.sh` e `build_3x3.sh` di `lab/rtl-fpga/lr10-all-cores/` (circa 8 minuti qui); `z3-solver==5.5.0` in un ambiente Python a parte, fuori dal repository. Codice e commit in inglese, documenti per Mirco in italiano semplice, con il risultato nella prima riga. Niente spese, niente cancellazioni, nessun server acceso. Nessuna misura già fatta da rifare, nessun messaggio agli altri thread. gstack e revisore esterno a ogni passo, fino a zero critici e alti. `git pull` prima del push, mai `--force`; se c'è un conflitto fuori dai tuoi file, fermati.

> **2.** (per il thread "Preparare la misura di Verilator su lr10") Prima controlla se Mirco ha già lanciato la misura: se sì, non cambiare niente e scrivilo. Se no, aggiungi al kit una tappa finale con il programma che fa lavorare tutti i 97 core, senza toccare il numero di prima e senza alzare il massimo di 22,39 €. Repository Mircoguidetti/fenvix: aggiorna il ramo `claude/agenti` e rileggi `CLAUDE.md` e il paragrafo 2 di `docs/rtl-fpga/lavori-lanciabili/CONTROLLO-25-12-lr10-97-core.md`, che contiene che cosa aggiungere, trappole e prove di chiusura; il programma nuovo è in `lab/rtl-fpga/lr10-all-cores/` (`make_program.py`, `results/expected.txt`, `speed.sh`), da leggere al commit 460904c7 senza cambiarlo. Scrivi solo in `lab/rtl-fpga/verilator-lr10/` e `docs/rtl-fpga/verilator-lr10/`. Strumenti: `bash lab/rtl-fpga/installa.sh` se mancano. Le prove brevi restano nel container; per quelle lunghe vale la regola 4 di Mirco su GitHub Actions, al massimo 4 macchine gratuite insieme. Quando è pulito, controlla di nuovo che la misura non sia partita, poi scrivi a Mirco una volta sola, cominciando con "se hai già lanciato i comandi vecchi, non lanciare questi": i comandi nuovi, che si fermano da soli se una misura c'è già stata, quanto costa in più (circa 1,20 €, massimo invariato, STIMATI) e che decide Mirco se usarli; correggi il messaggio con i comandi vecchi, così ne resta una coppia sola. Niente spese, niente cancellazioni, nessun server acceso: la misura la lancia Mirco. Per il resto nessun messaggio agli altri thread. gstack e revisore esterno a ogni passo, fino a zero critici e alti. `git pull` prima del push, mai `--force`; se c'è un conflitto fuori dai tuoi file, fermati.

## Revisione
| Giro | Chi | Critici / alti / medi / bassi |
| --- | --- | --- |
| 1 | gstack `plan-eng-review` (`gstack/18-plan-eng-review-lr10-97-core.md`) | 0 / 0 / 0 / 0 aperti |
| 2 | revisore esterno nuovo (`gstack/20-revisore-esterno-giro1-lr10-e-memorie.md`) | 0 / 0 / 2 / 4, corretti tutti |
| 3 | revisore esterno nuovo, solo le correzioni (`gstack/21-revisore-esterno-giri2-4-lr10-e-memorie.md`) | 0 / 0 / 1 / 3, corretti tutti |
| 4 | un altro revisore nuovo, solo le correzioni (stesso file) | 0 / 0 / 0 / 2, corretti. **Pulito** |
