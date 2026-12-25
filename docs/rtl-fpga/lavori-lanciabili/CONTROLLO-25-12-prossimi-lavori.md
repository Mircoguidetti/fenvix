# I prossimi lavori (25/12/2026)

> **Aggiornamento, 25/12 sera:** i lavori 1, 3, 4 e 5 sono finiti, il 2 aspetta lo scambio. Che cosa parte adesso è in `CONTROLLO-25-12-sera.md`.

**Sì: cinque lavori a 0 € possono partire adesso, tutti insieme, ognuno in un thread nuovo.** Lavorano nel loro container e scrivono in cartelle diverse. Nessuno usa GitHub Actions per cominciare: le 8 macchine di questo progetto sono già assegnate.

| # | Lavoro | Fretta | Foglio |
| --- | --- | --- | --- |
| 1 | **Kit della seconda corsa breve su AWS**, solo preparazione | alta: in tabella la corsa è il 27/12 | `CONTROLLO-25-12-orologio.md`, paragrafo 2 |
| 2 | **Circuito piccolo per una FPGA**, solo preparazione e in copia | media: 01/01 | `CONTROLLO-25-12-orologio.md`, paragrafo 1 |
| 3 | **UVM che legge e scrive i registri del chip** (U3, U4, U5b) | media: tiene fermi altri due lavori UVM | qui, paragrafo 1 |
| 4 | **Pacchetti UVM attaccati al nostro motore**, nel modello, 0 € | media: dà il primo numero vero di quanto costa UVM con il chip fuori | qui, paragrafo 2 |
| 5 | **Banco UVM di riferimento sul nostro guscio**, chip a 6 core | bassa: prova il guscio con un banco grande, non sposta date | qui, paragrafo 3 |

**Il reset troppo corto si corregge dopo**, quando i 324 core sono nei file veri. Con il nostro ponte l'errore non può succedere: il perché e la data sono più sotto.

Parole usate: **UVM** è il metodo di prova che usano i clienti; **banco** è il programma di prova; **guscio** è il pezzo che collega un banco al nostro motore; **innesto** è mettere nei file veri le modifiche provate in copia; **guasto** è un errore messo apposta per vedere se una prova lo trova; **modello** è il nostro motore simulato in un programma C++, senza FPGA.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** `claude/agenti` al commit 73e28dc2, i rami dei thread aperti e i file che cambiano; nessun ramo ha già una cartella per questi lavori.
- **MISURATO qui**, script ed esiti in `lab/rtl-fpga/lavori-lanciabili/probes/`:
  - **pacchetti:** il chip a 6 core e la logica dei pacchetti, insieme, passano dal convertitore (188.842 operazioni, 63 s) e dal compilatore per 8 FPGA (programma controllato, 0 errori, circa 100 s). È una prova che si può fare, **non** che i valori siano giusti: il confronto con Verilator è il lavoro 4;
  - **registri dal banco:** Verilator 5.054 accetta UVM 2020.3.2 con le nostre funzioni `uvm_hdl_*`: un registro scritto e riletto "da dietro" torna uguale, un nome sbagliato e un `force` si fermano. Il piano lo dava come non verificato. Provato su un registro finto, non sul guscio;
  - **reset:** il ponte vero (`fnx4_cl.sv`) tiene il reset dei core per almeno 3 cicli anche con l'host più veloce possibile, 6 se segue il contratto. Lo stesso con la modifica dei 324 core, che cambia il ponte (copia del 25/12);
  - **banco di riferimento:** `genera.py` rifiuta il chip a 6 core com'è, perché 6 fili interni non usati valgono `z` (tre stati). In una copia con quei 6 fili a 0 va oltre e il guscio si genera tutto in 26 minuti, senza il confronto con Verilator a ingressi a caso (`lab/rtl-fpga/lavori-lanciabili/probes/wrapper.txt`). Che la copia si comporti come l'originale non è provato: è la prima prova del lavoro 5.
- **NON verificato:** quante macchine di GitHub si liberano e quando; le stime in giorni vengono dalla tabella di marcia, non sono rifatte; se l'altro account ha in programma uno di questi lavori: lo dice Mirco.

## 1. PUÒ PARTIRE: registri, asserzioni e prove dei casi difficili (U3, U4, U5b)
**Perché adesso.** È il passo dopo scritto in `docs/rtl-fpga/g3-g4/CONSEGNA.md`; G3 e G4 sono chiusi. Lo aspettano i banchi pubblici (U5) e il reset asincrono (RA).

**Obiettivo:** un banco UVM legge e scrive i registri del chip per nome, come fa oggi con Verilator; le asserzioni legate alle porte funzionano; ogni caso di G3 ha la sua prova UVM. Quello che non si può fare si ferma con un messaggio, mai un valore sbagliato in silenzio.

**Scrive solo in:** `lab/rtl-fpga/uvm-registers/` e `docs/rtl-fpga/uvm-registers/`, cartelle nuove, per prove e documenti; il codice del guscio in `lab/rtl-fpga/g1-g2/`, che oggi non cambia nessun altro thread. Legge al commit 73e28dc2.

**Non tocca** `lab/rtl-fpga/fase2/modello/` e `lab/rtl-fpga/fase3/modello/`: li cambia l'innesto A delle memorie da file, dell'altro account. Al modello manca una funzione per scrivere una **memoria** da fuori: fino a quell'innesto, scrivere una memoria si ferma con un messaggio. Leggere le memorie e leggere e scrivere i registri si fanno adesso.

**Prove che lo chiudono:**
1. lettura e scrittura "da dietro" di registri, e lettura di memorie, dal guscio e dal chip in Verilator, con lo stesso banco: stessi valori a ogni ciclo dopo la scrittura, su PicoRV32 e sul Rocket piccolo. Scritture a caso di registri, nomi e momenti;
2. un registro tolto o copiato dal compilatore: la scrittura arriva a tutte le copie, o ci si ferma. Nome che non c'è, parte di registro, misura sbagliata, valori X e Z, scrittura a metà ciclo, `force` e `release`: per ognuno il valore giusto o un messaggio;
3. le uscite che sono logica (G3) si ricalcolano dopo una scrittura da dietro;
4. asserzioni con `bind`: quelle sulle porte danno lo stesso esito del chip in Verilator, le altre sono **tutte** nell'elenco che esce;
5. una prova UVM per ogni caso di `docs/rtl-fpga/g3-g4/RISULTATI-g3.md`, limiti compresi;
6. guasti messi apposta nel codice nuovo, tutti visti;
7. il lato C usa solo `svdpi.h`: le prove P0 e P1 passano ancora;
8. tutte le prove di G1-G3 rifatte alla fine: `lab/rtl-fpga/g1-g2/rifai_g12.sh`, meno di un'ora nel container, divise in parti;
9. gstack e revisore esterno puliti.

**Trappole:**
- con UVM 2017, quello delle prove di oggi, l'accesso con le funzioni proprie non è provato: qui si è provato 2020.3.2. Primo passo, tutte e due;
- `UVM_REGEX_NO_DPI` e `UVM_CMDLINE_NO_DPI` non hanno effetto sul file UVM già pronto che sta con Verilator: si collegano i suoi file C (`lab/rtl-fpga/lavori-lanciabili/probes/backdoor.sh`);
- su FPGA vera scrivere un registro da fuori non è ancora previsto: vale solo nel modello, e va scritto nei limiti;
- la modifica 4 delle memorie da file (innesto B, altro account) cambia `guscio_comune.cpp`, `nomi.cpp` e `programma.py`: chi entra secondo rifà la sua parte. Se il conflitto arriva, il thread si ferma e lo dice al coordinatore.

**GitHub Actions:** zero macchine. **Stima:** 4 giorni, 6 con intoppi (tabella).

## 2. PUÒ PARTIRE: i pacchetti UVM attaccati al motore
**Perché adesso.** `docs/rtl-fpga/uvm-packets/RISULTATI.md` §6 dice che i pacchetti bastano per il 4× **se** il motore arriva a 5,5× e se UVM costa poco con il chip fuori. Il secondo "se" non è mai stato misurato. Il piano metteva questo passo dopo U3 perché avrebbe toccato gli stessi file: non serve, `pk_logic.sv` ha già le porte per leggere, scrivere e fermare.

**Obiettivo:** il chip e la parte veloce del banco girano nel modello del motore; UVM sta in un programma a parte e scambia pacchetti. Si vede che trova gli stessi errori del banco di oggi, e si misura quanto costa UVM da solo. **Non prova da solo il 4×.**

**Scrive solo in:** `lab/rtl-fpga/uvm-attach/` e `docs/rtl-fpga/uvm-attach/`, cartelle nuove. Legge al commit 73e28dc2, senza cambiarli: `lab/rtl-fpga/uvm-packets/`, `lab/rtl-fpga/uvm-reference-bench/`, `lab/rtl-fpga/lr10-program/`, `lab/rtl-fpga/lr10-fnxir/`. Convertitore e compilatore sono quelli fissati lì dentro (commit 8581e1fc e a5e90ee0).

**Prove che lo chiudono:**
1. chip con la logica nel modello uguale a Verilator: stati e uscite a ogni ciclo sul 3×3, poi sul 5×5 se sta nel container;
2. stessi pacchetti, stessi errori e stessa fine del banco di `uvm-packets`, con `compare.py`: 3×3, 1, 2, 4 e 8 agenti, 3 semi; e i 7 guasti del chip di `uvm-reference-bench`, che si devono vedere dove si vedono oggi;
3. fermata e ripartenza: anello pieno, `stop` a ogni posto, fine del test, limite di cicli. Guasti nel collegamento (pacchetto perso, doppio, fuori ordine, letto prima che sia pronto): tutti visti;
4. **il tempo di UVM da solo**, misurato nel suo processo mentre il chip gira nell'altro, a corse alternate; accanto, il numero di oggi di §6, e la tabella del 4× rifatta con quello. Il tempo del modello non conta e non si riporta come velocità del motore;
5. che cosa si leggerebbe e scriverebbe a ogni fermata, in byte: serve per la prova su FPGA vera;
6. gstack e revisore esterno puliti.

**Trappole:**
- il convertitore si ferma se si collega solo un pezzo di un filo: `mmio_a_address` va unito con un filo da 31 bit (`lab/rtl-fpga/lavori-lanciabili/probes/pk_top.py` lo fa già);
- `lr10-program/compile.sh` prende dalla storia solo `lab/`: in una cartella vuota il compilatore non trova `docs/rtl-fpga/contratti/isa.csv`. `pk_feasible.sh` prende tutti e due;
- il Verilog del chip non ha licenza: chip, programmi compilati e registrazioni restano fuori dal repository e dai log;
- **i 7 guasti del chip non passano così come sono:** il convertitore rifiuta il chip guasto, perché `faults.py` usa un filo prima di dichiararlo, il guasto si sceglie con una variabile di package che il banco scrive da fuori, e il chip conta i guasti in `hits`, scritto in `always` e in `initial #1`. Il contatore va tolto dalla copia da convertire. Si riscrivono in una copia nella cartella del lavoro, con la scelta come ingresso del chip o fissata nel sorgente; prima si prova in Verilator che la copia, con il contatore ancora dentro, dà lo stesso esito, ciclo di fine, numero e tipo di errori e volte che il guasto agisce di `lab/rtl-fpga/uvm-reference-bench/results/3x3-faults.txt`; poi che senza contatore non cambia altro; poi si converte. Tempo e memoria di quelle righe non si confrontano;
- la logica cambia con il numero di agenti: si compila una volta per il massimo e si sceglie con `agents`;
- il compilatore vuole un Python con `numpy`, che `installa.sh` non prepara: il comando è nel testo di incarico.

**GitHub Actions:** zero macchine. lr10 intero non sta nel container: aspetta un turno di macchine, chiesto al coordinatore. **Stima:** 20-40 ore (`uvm-packets/RISULTATI.md` §9).

## 3. PUÒ PARTIRE: il banco di riferimento sul guscio
**Perché adesso.** È la seconda metà di BR e aspettava solo G4, che è chiuso (`CONTROLLO-24-12-banco-uvm.md`). Finora un banco UVM vero e grande non è mai girato sul guscio generato da noi.

**Obiettivo:** lo stesso banco UVM, senza cambiarlo, gira sul chip in Verilator e sul nostro guscio, e dà lo stesso esito. È la strada di chi non vuole dividere il banco: serve a sapere se funziona, non se è veloce.

**Scrive solo in:** `lab/rtl-fpga/uvm-bench-wrapper/` e `docs/rtl-fpga/uvm-bench-wrapper/`, cartelle nuove. Legge al commit 73e28dc2, senza cambiarli: `lab/rtl-fpga/g1-g2/`, `lab/rtl-fpga/uvm-reference-bench/`, `lab/rtl-fpga/lr10-fnxir/`. **`genera.py` non si tocca:** lo cambia il lavoro 3. Se serve una correzione lì, si scrive e si manda al coordinatore.

**Prove che lo chiudono:**
1. la copia con i 6 fili `z` messi a 0 è uguale all'originale in Verilator: tutte le uscite, a ogni ciclo, con il banco e con ingressi a caso;
2. il guscio si genera **con** il confronto a ingressi a caso, non con `--senza-confronto` come qui;
3. banco sul chip e sul guscio: stessi messaggi, conteggi e fine, 1, 2, 4 e 8 agenti, 3 semi;
4. i 7 guasti del chip: visti sul guscio dove si vedono in Verilator;
5. un guasto messo nel guscio, visto;
6. il tempo per ciclo delle due corse, scritto come costo del guscio e mai come velocità del motore;
7. gstack e revisore esterno puliti.

**Trappole:**
- **i 7 guasti del chip non passano così come sono:** il convertitore rifiuta il chip guasto, perché `faults.py` usa un filo prima di dichiararlo, il guasto si sceglie con una variabile di package che il banco scrive da fuori, e il chip conta i guasti in `hits`, scritto in `always` e in `initial #1`. Il contatore va tolto dalla copia da convertire. Si riscrivono in una copia nella cartella del lavoro, con la scelta fissata nel sorgente (se si usa un ingresso, va collegato in una copia di `tb.sv` e scritto: sarebbe l'unica riga del banco che cambia); prima si prova in Verilator che la copia, con il contatore ancora dentro, dà lo stesso esito, ciclo di fine, numero e tipo di errori e volte che il guasto agisce di `lab/rtl-fpga/uvm-reference-bench/results/3x3-faults.txt`; poi che senza contatore non cambia altro; poi si converte. Tempo e memoria di quelle righe non si confrontano. Per il chip guasto serve almeno un'altra generazione del guscio, 7 se ogni guasto è fissato nel sorgente;
- generare il guscio dura circa 26 minuti (MISURATO): si lancia in fondo e si tiene;
- il chip non ha licenza e resta fuori dal repository;
- con `--accetta-rapporto` gli `assert` del chip non ci sono, e il resoconto li elenca.

**GitHub Actions:** zero macchine. **Stima:** la tabella non divide BR; a occhio 3 giorni con le generazioni in più, non verificato.

## Il reset troppo corto: quando si corregge
**Dopo l'innesto dei 324 core, e prima della sintesi a pagamento che viene dopo, se non la ritarda.** È un errore vero ma di gravità bassa, trovato dalla prova matematica (ramo `claude/extra-exchange-formal`, `docs/rtl-fpga/extra-exchange-formal/RISULTATI.md`, errore 1): due registri di `lab/rtl-fpga/core-v4/rtl/fnx4_consegna.sv` non si azzerano con il reset, e con un reset di 1 o 2 cicli scrivono ancora. Con 3 cicli o più, niente.

**Perché può aspettare:** il reset dei core arriva dal registro 0x30 del ponte, o dal reset della shell, che dura molto di più (LETTO: 63 cicli, `lab/rtl-fpga/core-v4-shell/rtl/fnxk_control.sv`). MISURATO per il registro: con l'host più veloce possibile dura 3 cicli, con il contratto (`docs/rtl-fpga/contratti/CL.md`: scrivi, rileggi, scrivi) 6. L'errore quindi non può succedere nella macchina di oggi. Provato in simulazione con il ponte del commit 73e28dc2, non su FPGA.

**Che cosa deve essere finito prima:**
1. l'innesto dei 324 core (`fewer-bram`, altro account): cambia `fnx4_core.sv`, `fnx4_macchina.sv` e `lab/rtl-fpga/cl-v4-exchange/sources.txt`, dove c'è anche l'impronta di `fnx4_consegna.sv`. Prima di lui sarebbe un conflitto sicuro;
2. la prova matematica chiusa: i suoi risultati valgono per il file com'è adesso;
3. nessun altro innesto aperto sui file del core (memorie A e B).

**Come si chiude:** `rst` sui due registri `e2_cv` ed `e3_cv`; la prova che trovò l'errore con reset da 1, 2, 3 e 4 cicli, sempre 0 scritture; le proprietà di `fnx4_consegna` con il reset da 1 ciclo; prove e guasti del core e dello scambio; `sources.txt` aggiornato. È un lavoro di poche ore: lo fa il thread che in quel momento ha i file del core, non uno nuovo. **Se nel frattempo cambia il ponte**, si rifà `probes/reset_length.sh`: sotto i 3 cicli diventa urgente.

## Che cosa aspetta, e perché
| Lavoro | Che cosa aspetta |
| --- | --- |
| Reset asincrono e più orologi (RA) | il lavoro 3: cambiano tutti e due `genera.py`, mai insieme |
| Banchi UVM pubblici (U5) | il lavoro 3 e RA |
| Guscio in un secondo simulatore (P2) | Mirco: un account AMD gratis, oppure 4-7 € su AWS |
| Stampa e fine del test (D1, D2) | il programma host, dell'altro account, e un sì di Mirco |
| Compilatore, formato v4 (A3) | l'innesto A delle memorie da file. I lotti sono chiusi. Lo dice Mirco |
| Innesto del circuito piccolo | tre condizioni, nel suo foglio |
| Corsa breve vera (Q1), circa 2,27 €, massimo 5,10 € | il lavoro 1 e il sì di Mirco |
| Circa 20 ore su una FPGA (Q2) | il lavoro 2, la misura di Verilator e il sì di Mirco |
| Sintesi a 324 core | l'innesto dei 324 core, la misura di Verilator e il sì di Mirco |
| Sintesi di lr10, corsia, otto FPGA | A3 e i passi prima, come in tabella di marcia |
| Tutto quello che chiede lr10 su GitHub Actions | macchine libere |

**Non parte, perché è già di altri:** la campagna di prove sui chip (la fa il thread della tabella di marcia); correggere il convertitore per i chip dati solo in Verilog. Su quest'ultimo: togliere solo la stampa che riempie la memoria non basta, i due chip provati si fermano lo stesso (`APPUNTI-25-12-uvm.md`); la strada è chiudere il traduttore nuovo e unirlo. Il traduttore nuovo ha usato 4,91 GB per 6 core: con lr10, che ne ha 97, va misurato presto.

## Limiti per tutti
- **GitHub Actions:** zero macchine all'inizio. Quando si liberano, le dà il coordinatore. Prime in fila: tutti i guasti e Rocky 8 del circuito piccolo, poi lr10 con i pacchetti.
- **Niente spese:** nessun server, deposito, ruolo o immagine AWS.
- **Non si toccano** `host-v4`, `fewer-bram`, `big-memories`, `unseen-faults`, `memory-images`, `verilator-lr10`, `tabella-di-marcia`.
- **L'altro account va avvisato da Mirco:** questi lavori si fanno qui. Il kit della corsa breve l'aveva preso il suo thread della tabella di marcia.

## Testi di incarico pronti
I testi dei lavori 1 e 2 sono in `CONTROLLO-25-12-orologio.md`: il numero **2** è il kit della corsa breve, il numero **1** il circuito piccolo.

> **1.** Fai leggere e scrivere per nome i registri del chip a un banco UVM attraverso il nostro guscio, fai funzionare le asserzioni legate alle porte e scrivi una prova UVM per ogni caso di G3 (U3, U4 e U5b di `docs/rtl-fpga/PIANO-v4.md`, fase 5). Repository Mircoguidetti/fenvix: passa subito al ramo `claude/agenti` (quello di partenza è vecchio) e leggi `CLAUDE.md` e il paragrafo 1 di `docs/rtl-fpga/lavori-lanciabili/CONTROLLO-25-12-prossimi-lavori.md`, che contiene file permessi, trappole e prove di chiusura; poi `docs/rtl-fpga/g3-g4/CONSEGNA.md`, `docs/rtl-fpga/g3-g4/RISULTATI-g3.md` e `docs/rtl-fpga/g1-g2/CONSEGNA-chiusura.md`. Leggi al commit 73e28dc2. Prove e documenti in `lab/rtl-fpga/uvm-registers/` e `docs/rtl-fpga/uvm-registers/`, cartelle nuove; il codice del guscio in `lab/rtl-fpga/g1-g2/`. Non toccare `lab/rtl-fpga/fase2/modello/` e `lab/rtl-fpga/fase3/modello/`: scrivere una memoria da fuori resta una fermata con un messaggio. Punto di partenza già provato: `lab/rtl-fpga/lavori-lanciabili/probes/backdoor.sh`. Primo comando: `bash lab/rtl-fpga/installa.sh`; per il Rocket piccolo serve anche `lab/rtl-fpga/installa-rocket.sh`, e per P0 `python3 -m venv /home/claude/venv-slang && /home/claude/venv-slang/bin/pip install --only-binary :all: pyslang==9.1.0`. Piano corto rivisto prima del codice. Le prove stanno nel container, divise in parti brevi; hai zero macchine su GitHub Actions: se ne serve una, chiedi prima al coordinatore. Codice e commit in inglese, documenti per Mirco in italiano semplice. Niente spese, niente cancellazioni, nessuna misura già fatta da rifare, nessun messaggio agli altri thread. Mai chiavi o dati privati nei file, che sono pubblici. gstack e revisore esterno a ogni passo, fino a zero critici e alti. `git pull` prima del push, mai `--force`; se c'è un conflitto fuori dai tuoi file, fermati e dillo.

> **2.** Attacca i pacchetti UVM al nostro motore, nel modello e senza spendere: chip e parte veloce del banco nel modello, UVM in un programma a parte, stessi errori del banco di oggi, e la misura di quanto costa UVM da solo (il primo pezzo del resto di PK in `lab/rtl-fpga/tabella-di-marcia/works.csv`). Repository Mircoguidetti/fenvix: passa subito al ramo `claude/agenti` (quello di partenza è vecchio) e leggi `CLAUDE.md` e il paragrafo 2 di `docs/rtl-fpga/lavori-lanciabili/CONTROLLO-25-12-prossimi-lavori.md`, che contiene file permessi, trappole e prove di chiusura; poi `docs/rtl-fpga/uvm-packets/RISULTATI.md`, `docs/rtl-fpga/uvm-reference-bench/RISULTATI.md` e `docs/rtl-fpga/lr10-program/RISULTATI.md`. Leggi al commit 73e28dc2. Scrivi solo in `lab/rtl-fpga/uvm-attach/` e `docs/rtl-fpga/uvm-attach/`, cartelle nuove; guscio, motore, convertitore e compilatore si leggono e non si cambiano. Punto di partenza già provato: `lab/rtl-fpga/lavori-lanciabili/probes/pk_feasible.sh`. Primi comandi: `bash lab/rtl-fpga/installa.sh`, poi `python3 -m venv /home/claude/strumenti/venv-o8 && /home/claude/strumenti/venv-o8/bin/pip install --only-binary :all: kahypar==1.3.7 numpy==2.2.6`. Piano corto rivisto prima del codice. Le prove stanno nel container; hai zero macchine su GitHub Actions: lr10 intero aspetta, e per averne chiedi prima al coordinatore. Il Verilog del chip non ha licenza: chip, programmi compilati e registrazioni restano fuori dal repository, che è pubblico, e fuori dai log. Codice e commit in inglese, documenti per Mirco in italiano semplice. Niente spese, niente cancellazioni, nessuna misura già fatta da rifare (il banco con i pacchetti in Verilator si rifà solo dove serve per il confronto nella stessa sessione), nessun messaggio agli altri thread. gstack e revisore esterno a ogni passo, fino a zero critici e alti. `git pull` prima del push, mai `--force`; se c'è un conflitto fuori dalle tue cartelle, fermati e dillo.

> **3.** Fai girare il banco UVM di riferimento, senza cambiarlo, sul guscio generato da noi per il chip a 6 core, e confrontalo con lo stesso banco sul chip in Verilator (la seconda metà di BR in `lab/rtl-fpga/tabella-di-marcia/works.csv`). Repository Mircoguidetti/fenvix: passa subito al ramo `claude/agenti` (quello di partenza è vecchio) e leggi `CLAUDE.md` e il paragrafo 3 di `docs/rtl-fpga/lavori-lanciabili/CONTROLLO-25-12-prossimi-lavori.md`, che contiene file permessi, trappole e prove di chiusura; poi `docs/rtl-fpga/uvm-reference-bench/RISULTATI.md`, `docs/rtl-fpga/g3-g4/CONSEGNA.md` e `docs/rtl-fpga/g3-g4/RISULTATI-g4.md`. Leggi al commit 73e28dc2. Scrivi solo in `lab/rtl-fpga/uvm-bench-wrapper/` e `docs/rtl-fpga/uvm-bench-wrapper/`, cartelle nuove; `lab/rtl-fpga/g1-g2/` si legge e non si cambia, perché la cambia un altro thread. Punto di partenza già provato: `lab/rtl-fpga/lavori-lanciabili/probes/wrapper.sh`. Primo comando: `bash lab/rtl-fpga/installa.sh`. Piano corto rivisto prima del codice. Le prove stanno nel container; hai zero macchine su GitHub Actions: se ne serve una, chiedi prima al coordinatore. Il Verilog del chip non ha licenza: chip, programmi compilati e registrazioni restano fuori dal repository, che è pubblico, e fuori dai log. Codice e commit in inglese, documenti per Mirco in italiano semplice. Niente spese, niente cancellazioni, nessuna misura già fatta da rifare, nessun messaggio agli altri thread. gstack e revisore esterno a ogni passo, fino a zero critici e alti. `git pull` prima del push, mai `--force`; se c'è un conflitto fuori dalle tue cartelle, fermati e dillo.

## Revisione
| Giro | Chi | Critici / alti / medi / bassi |
| --- | --- | --- |
| 1 | gstack `plan-eng-review` (`gstack/26-plan-eng-review-prossimi-lavori.md`) | corretto prima del revisore esterno |
| 1 | revisore esterno nuovo (`gstack/27-revisore-esterno-prossimi-lavori.md`) | **pulito**: 0 / 0 / 2 / 2. Corretti tutti e quattro |
| 2 | revisore esterno nuovo, sulle correzioni | **pulito**: 0 / 0 / 1 / 1. Corretti tutti e due |
| 3 | revisore esterno nuovo, sulle due correzioni | **pulito**: 0 / 0 / 0 / 1. Corretto con le parole del revisore |
