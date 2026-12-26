# Che cosa può partire qui il 26/12/2026, dopo i quattro lavori chiusi oggi

**Sì, tre lavori possono partire adesso, a 0 € e con zero macchine GitHub.** Due sono nostri senza dubbi. Il terzo, il più importante, chiede prima una risposta di Mirco: quale account lo fa.

| # | Lavoro | Può partire? | Giorni (stima mia) | Rischio che lo faccia l'altro account |
| --- | --- | --- | --- | --- |
| 1 | **Pacchetti UVM su lr10 intero** (PL) | **sì, appena Mirco dice quale account** | 3, 6 con intoppi | **sì**: sta nel suo foglio e nella sua tabella. Oggi non l'ha cominciato |
| 2 | **UVM più leggero alle fermate** | **sì** | 2, 4 con intoppi | basso: nessun foglio lo assegna, i file sono nostri |
| 3 | **Scrivere una memoria per nome dal banco**, e il reset già acceso all'inizio | **sì** | 2, 3 con intoppi | basso: aspettava il nostro guscio, ma aggiunge una funzione al modello del motore |

Completa `CONTROLLO-26-12.md`, dell'altro account, e non cambia niente di quello che ha deciso. I lavori 1, 2 e 3 di quel foglio e il circuito della corsia restano suoi: **i numeri qui sopra sono di questo foglio.** Nessun lavoro è stato avviato da qui.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** i quattro fogli dei lavori chiusi oggi, `lab/rtl-fpga/tabella-di-marcia/works.csv`, i file cambiati da ogni ramo aperto alle 12:35 UTC del 26/12 (traduttore `txxx7j`, istruzioni ricche `vemcq3`, e quelli dell'altro account: corsia `xdbvsr`, clock `2mzare`, lr10 dal reset `jg0mhu`, divisioni `e2lbqd`). Nessuno tocca `lab/rtl-fpga/g1-g2/`, `lab/rtl-fpga/fase2/modello/`, `lab/rtl-fpga/fase3/modello/` o le cartelle dei pacchetti.
- **MISURATO qui,** `lab/rtl-fpga/lavori-lanciabili/probes/pl_packets_new_compiler.sh`, esito in `pl_packets_new_compiler.txt`: il compilatore nuovo per 8 FPGA accetta il chip a 6 core con dentro i pacchetti e la somma, senza e con la corsia. **Il programma non è stato eseguito:** `run_chip.py` lo rifiuta, perché il compilatore anticipa 127 letture di memoria.
- **CALCOLATO qui** con la formula di `lab/rtl-fpga/uvm-ring-sum/cost4.py`: le soglie dei paragrafi 1 e 2.
- **STIMATO da me:** i giorni.
- **NON verificato:** che lr10 con i pacchetti si compili in questo container. lr10 senza pacchetti sì (`docs/rtl-fpga/multi-fpga/RISULTATI.md`), e i pacchetti aggiungono circa l'1% di operazioni. NON verificato neanche dove va il tempo di UVM alle fermate (paragrafo 2).

## 1. Pacchetti UVM su lr10 intero
**Che cosa decide:** se con gli agenti dentro il motore resta abbastanza veloce per il 4× con UVM. Oggi il conto usa un rallentamento del 15% che nessuno ha misurato.

**Perché adesso:** aspettava la somma dei pacchetti e il compilatore nuovo. Ci sono tutti e due su `claude/agenti`. Le macchine GitHub non servono: la compilazione di lr10 sta nel container (circa 37 minuti e 8 GB, dal lavoro delle istruzioni ricche) e una corsa intera dura circa 2 ore (316.253 cicli, a 51 al secondo, `lr10-v4-run/PIANO.md` del ramo `jg0mhu`).

**Che cosa non aspetta:** la divisione che sceglierà il lavoro delle divisioni e le istruzioni ricche. Se cambiano, si rifà solo la compilazione.

**Chi lo fa: consiglio di farlo qui.** `uvm-packets`, `uvm-attach` e `uvm-ring-sum`, da cui parte, li abbiamo finiti qui negli ultimi due giorni, tranne il primo; l'altro account ha già clock, corsia, lr10 dal reset e divisioni. Ma il suo foglio dice "è il primo da far partire dopo questi", quindi senza una parola di Mirco si rischia di farlo due volte.

**Si fa in due pezzi. Il primo dà già la risposta sulla velocità.**
- **A, i cicli (circa 1 giorno).** lr10 con 0, 1, 8 e 22 agenti, compilato per 8 FPGA con la corsia (306 core) e senza (324), divisione `words-1`, stessi 3 semi. Il 15% si sostituisce con il numero misurato.
- **B, la corsa.** Il motore del formato nuovo attaccato a UVM: prima il chip a 6 core, poi lr10 intero con 22 agenti.

**Regola scritta prima.** Con 22 agenti e la somma, per il 4× un ciclo di lr10 può durare al massimo **10,72 µs** (10,65 nel caso peggiore): **2.681 cicli a 250 MHz, 2.465 a 229,9**. Peggiore: 2.661 e 2.447. Si guarda la mediana dei tre semi, con lo scambio a 1.919 cicli. La regola si applica due volte, al programma con la corsia e a quello senza, e si scrivono tutti e due gli esiti; quello con la corsia vale solo quando il suo circuito c'è.
- Sotto 2.447: il 4× sulla carta regge anche al clock più alto visto finora.
- Fra 2.447 e 2.661: regge solo con un clock più alto, e si scrive quale.
- Sopra 2.661: non regge con 22 agenti, e si dice con quanti sì.

Il numero basso del conto dà a Verilator gli stessi pacchetti, con la logica gratis: resta così.

**Scrive solo in:** `lab/rtl-fpga/uvm-lr10/` e `docs/rtl-fpga/uvm-lr10/`, nuove. Legge e copia: `uvm-packets/`, `uvm-attach/`, `uvm-ring-sum/`, `multi-fpga/`, e `run_v4.cpp` dal ramo `claude/project-thread-jg0mhu` finché non è su `claude/agenti` (si scrive il commit).

**Prove che lo chiudono:**
1. la tabella dei cicli del pezzo A, con lo stesso strumento che senza pacchetti ridà i cicli già misurati;
2. i programmi danno gli stessi valori del chip, da stati a caso, almeno 30 cicli, letture anticipate comprese;
3. chip a 6 core sul motore nuovo, con e senza corsia: 12 corse buone e 28 con i guasti uguali al banco di oggi; i 128 guasti del collegamento ancora tutti visti;
4. lr10 intero con 22 agenti: stesse operazioni, stessi errori e stesso ciclo finale della corsa di Verilator (`docs/rtl-fpga/uvm-packets/RISULTATI.md` §2: 316.253 cicli, 9.019 operazioni). Il confronto per riga chiede di rifare la registrazione, che non è nel repository;
5. il conto del 4× rifatto con i cicli veri, con due programmi;
6. gstack e revisore esterno puliti.

**Trappole:**
- **letture anticipate.** Sul chip a 6 core sono 127, e chi scrive una memoria a motore fermo deve riscrivere anche quelle (`docs/rtl-fpga/isa-v4/ISA-v4.md` §6.3). UVM scrive proprio a motore fermo. Si controlla con `early_reads.py`, da riportare sul compilatore nuovo, che nessuna tocchi una memoria scritta da UVM; per la prova 2 serve un confronto che le conosca;
- **registri tolti.** Il compilatore toglie lo stato che non arriva alle uscite, ma UVM legge gli anelli per nome. Con `--keep-dead-state` restano tutti, anche i 12.634 di lr10 che oggi si tolgono, e i cicli possono salire. Si confronta con 0 agenti compilato nello stesso modo, e si dice quanto costa;
- il modello di `uvm-attach` è quello del formato vecchio: `native_gen.cpp` si riscrive o si usa `run_v4.cpp`;
- la fermata (`stop_next`) è un'uscita: sulla FPGA vera fermarsi da dentro il chip può allungare il ciclo, e il compilatore non lo conta (`stop_word` è falso nel rapporto). Si scrive nei limiti;
- una compilazione di lr10 alla volta: due insieme finiscono la memoria;
- il chip non ha licenza: Verilog, programmi e registrazioni restano fuori dal repository e dai log.

## 2. UVM più leggero alle fermate
**Perché vale.** Con 22 agenti il 4× è in bilico: 4,04 volte, e serve un motore da 5,43×. Il programma UVM attaccato al motore costa 1,29 µs per ciclo; lo stesso UVM, che legge i pacchetti da un file, 0,47 sulla stessa macchina (`docs/rtl-fpga/uvm-attach/RISULTATI.md` §5). Quindi **circa due terzi del costo sembrano essere il nostro collegamento, non UVM.** È una deduzione da due misure, su due registrazioni diverse: il primo passo è misurare dove va il tempo.

| Costo di UVM alle fermate | Numero basso, motore a 5,5× | Motore più lento che basta |
| --- | --- | --- |
| oggi | 4,04 | 5,43× |
| −30% | 4,21 | 5,18× |
| −35% | 4,24 | 5,14× |
| come UVM da solo (−64%, il massimo) | 4,43 | 4,93× |

Tolto il 35%, il 4× reggerebbe anche con un motore da 5,17×, cioè senza la corsia al clock più alto visto finora. Non dipende dalla forma del motore, quindi non aspetta il lavoro 1.

**Regola scritta prima:** si misura il tempo di tutto il programma UVM come in `uvm-attach`, 5 ripetizioni alternate, vecchio e nuovo insieme. Guadagno sopra il 15% come mediana: si tiene. Sotto: si scrive dove va il tempo e si chiude.

**Scrive solo in:** `lab/rtl-fpga/uvm-light-stops/` e `docs/rtl-fpga/uvm-light-stops/`, nuove. Copia `pk_attach.cpp` da `uvm-ring-sum/`. Non cambia scoreboard, modello e agenti UVM: sono quelli del cliente.

**Prove che lo chiudono:**
1. la misura di dove va il tempo, prima di cambiare qualcosa;
2. stesse operazioni ed errori: 12 corse buone, 28 con i guasti, 3 sul chip a 22 core, fermate a ogni ciclo;
3. **nessun controllo tolto per guadagnare tempo:** i 223 guasti di `uvm-ring-sum` §3 ancora visti tutti (128 e 95), `taps_test` uguale, i 19 sbagli messi apposta ancora trovati;
4. tempo con 1, 8 e 22 agenti, e il conto del 4× rifatto con due programmi;
5. gstack e revisore esterno puliti.

**Trappola:** il modello del motore e i programmi del chip si prendono ai commit fissati di `uvm-ring-sum/base.sh`.

## 3. Scrivere una memoria per nome, e il reset già acceso
**Perché.** Oggi dal banco si scrivono i registri e non le memorie: un banco che carica il programma nella memoria del chip per nome si ferma con un messaggio. Lo chiede anche il guscio dei pacchetti (`docs/rtl-fpga/uvm-packets/RISULTATI.md` §7, punto 3). Aspettava il guscio con più orologi e le memorie grandi: sono tutti e due su `claude/agenti`.
Con lui il limite 3 di `docs/rtl-fpga/multi-clock-wrapper/RISULTATI.md`: `rst_n` che parte da 1 e scende prima del primo fronte, o `reg rst = 1;`, oggi fermano il guscio. Sono forme comuni e il lavoro è negli stessi file.

**Scrive solo in:**
- `lab/rtl-fpga/g1-g2/`;
- `lab/rtl-fpga/fase2/modello/motore.cpp`, il motore che usano il guscio e tutte le sue prove: **una funzione nuova e basta**, `fnxm_scrivi_m`; quelle di oggi non cambiano. `fase3/modello/motore.cpp` non si tocca: il guscio non lo usa, e legge un altro formato (versione 2, non 1);
- `lab/rtl-fpga/uvm-memory-write/` e `docs/rtl-fpga/uvm-memory-write/`, nuove;
- solo le prove che oggi si aspettano il rifiuto: `lab/rtl-fpga/uvm-registers/prova_errors.py` (riga `memory_write`), `lab/rtl-fpga/uvm-registers/reg_model/prova_reg_model.py` con il suo `tb.sv`, `lab/rtl-fpga/multi-clock-wrapper/prova_forms.py` (`declared_1`, `falls_early`, e `l` e `n1` in `STOPPED`, che sono le stesse due forme) e i due guasti di `lab/rtl-fpga/multi-clock-wrapper/prova_faults.py` che toccano quelle due fermate.

**Prove che lo chiudono:**
1. scritture a caso di memorie per nome, chip contro guscio: PicoRV32 con 1 e 2 FPGA e Rocket piccolo; dopo ogni scrittura tutte le memorie rilette, uguali;
2. un banco UVM che carica un programma per nome e lo fa girare: stesso esito del chip;
3. scrittura con il chip fermo e con il chip che sta usando quella parola: valore giusto o messaggio, mai silenzio;
4. memorie divise fra più core, e memorie lette in anticipo dal compilatore;
5. chip con reset asincrono e più orologi;
6. le due forme di reset: uguali al chip, a ogni istante. Le altre fermate restano;
7. senza `--backdoor` e senza reset asincrono il guscio è identico a prima, byte per byte (`prova_same.py`, le righe senza `--backdoor`; nelle altre le differenze si elencano e si spiegano). Con il reset asincrono cambiano solo le righe delle due forme di reset, elencate una per una;
8. guasti messi apposta, tutti visti; `rifai_g12.sh`, `rifai_uvm.sh` e le prove di `multi-clock-wrapper/` ancora giuste; `memory-images/proofs/uvm.py`, `big-memories/proofs/outside.py` con `uvm` e `big-memories/proofs/by_name.sh` passano senza cambiarle;
9. gstack e revisore esterno puliti.

**Trappole:**
- **una lettura anticipata tiene la parola di prima.** Se la memoria scritta è fra quelle, il guscio aggiorna anche il registro della lettura, o si ferma con un messaggio;
- **`fnxn_scrivi` in `nomi.cpp` non cambia, e continua a rifiutare tutte le memorie.** La scrittura passa da una funzione nuova, `fnxn_scrivi_parola`, che chiama solo il guscio. Così restano vere, senza toccarle, le due prove dell'altro account che pretendono il rifiuto: `lab/rtl-fpga/memory-images/proofs/uvm.py` e `lab/rtl-fpga/big-memories/proofs/outside.py`. Le prove che pretendono quel rifiuto sono tre: queste due e la nostra `lab/rtl-fpga/g1-g2/prova_nomi.py`;
- **niente nomi con `scrivi_mem…(`:** `memory-images/proofs/opening.py --scan` li cerca. Prima e dopo il lavoro deve dare gli stessi errori sui file che c'erano già (oggi 12);
- alcune prove dei guasti cercano una riga del sorgente che deve comparire una volta sola (per esempio `if (n->anticipate) {` in `nomi.cpp`): il codice nuovo non la ripete;
- una memoria riempita da file continua a rifiutare la scrittura, con un messaggio;
- cambia `motore.cpp`, e alcune prove ne controllano l'impronta: si guarda chi la usa prima di toccarlo;
- `rifai_g12.sh` dura circa 4 ore: si divide in gruppi.

## 4. Che cosa aspetta, e perché
| Lavoro | Che cosa aspetta | Altro account? |
| --- | --- | --- |
| **Banchi UVM pubblici (U5)** | il traduttore chiuso e unito al convertitore. Il guscio con più orologi adesso c'è, e il primo dei tre, il sommatore, è già passato (`multi-clock-wrapper`, prova 2). Gli altri due il convertitore di oggi li rifiuta. La versione NON FINITO del traduttore non basta: ogni correzione farebbe rifare le prove | basso: nel suo foglio aspettano le stesse due cose. Da dire a Mirco quando si sbloccano |
| Traduttore unito al convertitore (R2) | il traduttore **chiuso**, non la versione NON FINITO | basso |
| Memorie da file nel traduttore (innesto C) | il traduttore chiuso | **suo** |
| **Risposte dei banchi dentro la FPGA** (proposta di `reactive-bench`) | la direzione è giusta: porta da 1,4-1,8 a 3,9-5,2 volte, tutto stimato. Ma il guscio dei pacchetti su FPGA non esiste, e quanto pesa la logica lo dice il lavoro 1. È una parte nuova del prodotto: parte solo con un sì di Mirco. Le prime da fare: ready/valid, AXI e AXI-Lite con memoria, APB e AHB | da decidere allora |
| Istruzioni più ricche, lavoro intero | la fine della prova e la sua revisione, poi il circuito della corsia, poi Mirco. Tocca core, compilatore e formato | **sì, alto:** sono i suoi file |
| Circuito per una FPGA | niente, è ripartito con 4 macchine. Corsa e sintesi vogliono un sì di Mirco | no |
| Orologi con un rapporto qualsiasi, o che si fermano (limite 5 del guscio) | un motore che non segue un disegno fisso: lavoro grande, prima serve un cliente che lo chieda | no |
| Reset troppo corto del core | è già nel lavoro sul clock dell'altro account | **suo** |
| Memoria che perde il reset asincrono in silenzio | non serve un lavoro: il guscio si ferma con un messaggio, e il traduttore nuovo quelle celle le tiene come registri (provato qui su un caso, a 3ee90d10) | no |
| **Stampa e fine del test (D1, D2)** | **solo il sì di Mirco.** Sono 14 giorni, a 0 €, e la tabella li vuole entro il 01/02. Il compilatore che aspettavano è finito. Prima di cominciare si decide con l'altro account chi tocca il programma host | da decidere |
| Secondo simulatore (P2) | Mirco: account AMD gratis, oppure 4-7 € | no |
| Corsa breve, corsa di 20 ore, sintesi | il sì di Mirco alla spesa | no |

## 5. Macchine GitHub e ordine
Zero macchine per tutti e tre. Alle 12:35 UTC erano tutte occupate e c'era coda.
**Ordine se non si possono aprire tutti: 1, 2, 3.** Nessuno dei tre scrive nelle cartelle di un altro. Il lavoro 1 non aspetta il 2: se il 2 finisce prima, il conto finale usa il suo numero.

## 6. Testi di incarico pronti
Il testo 1 si usa solo dopo la risposta di Mirco su quale account lo fa.

> **1.** Porta i pacchetti UVM su lr10 intero con il compilatore nuovo per 8 FPGA, con e senza corsia. Prima il pezzo A: quanti cicli costa lr10 con 0, 1, 8 e 22 agenti, con la regola già scritta nel foglio, e di' l'esito appena c'è. Poi il pezzo B: motore del formato nuovo attaccato a UVM, prima sul chip a 6 core e poi su lr10 con 22 agenti. Repository Mircoguidetti/fenvix: passa subito al ramo `claude/agenti` (quello di partenza è vecchio) e leggi `CLAUDE.md` e il paragrafo 1 di `docs/rtl-fpga/lavori-lanciabili/CONTROLLO-26-12-sera-uvm.md`, che contiene file permessi, regola, trappole e prove di chiusura; poi `docs/rtl-fpga/multi-fpga/RISULTATI.md`, `docs/rtl-fpga/uvm-attach/RISULTATI.md` (§6 e §7), `docs/rtl-fpga/uvm-ring-sum/RISULTATI.md` e `docs/rtl-fpga/isa-v4/ISA-v4.md` §6.3. Parti dalla prova `lab/rtl-fpga/lavori-lanciabili/probes/pl_packets_new_compiler.sh`. Scrivi solo in `lab/rtl-fpga/uvm-lr10/` e `docs/rtl-fpga/uvm-lr10/`, cartelle nuove. Primi comandi: `bash lab/rtl-fpga/installa.sh`, poi `python3 -m venv /home/claude/strumenti/venv-o8 && /home/claude/strumenti/venv-o8/bin/pip install --only-binary :all: kahypar==1.3.7 numpy==2.2.6`. Piano corto rivisto prima del codice. Le prove stanno nel container; hai zero macchine su GitHub Actions. Codice e commit in inglese, documenti per Mirco in italiano semplice. Niente spese, niente cancellazioni, nessuna misura già fatta da rifare, nessun messaggio agli altri thread. Mai chiavi, dati privati, Verilog senza licenza, programmi compilati o registrazioni nel repository, che è pubblico, né nei log. gstack e revisore esterno a ogni passo, fino a zero critici e alti. `git pull` prima del push, mai `--force`; se c'è un conflitto fuori dai tuoi file, fermati e dillo.

> **2.** Alleggerisci il lavoro che il programma UVM fa a ogni fermata, senza togliere nessun controllo e senza cambiare scoreboard, modello e agenti. Prima misura dove va il tempo, poi cambia. Repository Mircoguidetti/fenvix: passa subito al ramo `claude/agenti` (quello di partenza è vecchio) e leggi `CLAUDE.md` e il paragrafo 2 di `docs/rtl-fpga/lavori-lanciabili/CONTROLLO-26-12-sera-uvm.md`, che contiene file permessi, regola, trappole e prove di chiusura; poi `docs/rtl-fpga/uvm-attach/RISULTATI.md` (§5 e §6) e `docs/rtl-fpga/uvm-ring-sum/RISULTATI.md`. Chip e modello del motore si prendono ai commit fissati di `lab/rtl-fpga/uvm-ring-sum/base.sh`. Scrivi solo in `lab/rtl-fpga/uvm-light-stops/` e `docs/rtl-fpga/uvm-light-stops/`, cartelle nuove. Primi comandi: `bash lab/rtl-fpga/installa.sh`, poi `python3 -m venv /home/claude/strumenti/venv-o8 && /home/claude/strumenti/venv-o8/bin/pip install --only-binary :all: kahypar==1.3.7 numpy==2.2.6`. Piano corto rivisto prima del codice. Le prove stanno nel container; hai zero macchine su GitHub Actions. Codice e commit in inglese, documenti per Mirco in italiano semplice. Niente spese, niente cancellazioni, nessuna misura già fatta da rifare, nessun messaggio agli altri thread. Mai chiavi, dati privati, Verilog senza licenza, programmi compilati o registrazioni nel repository, che è pubblico, né nei log. gstack e revisore esterno a ogni passo, fino a zero critici e alti. `git pull` prima del push, mai `--force`; se c'è un conflitto fuori dai tuoi file, fermati e dillo.

> **3.** Fai scrivere al banco una memoria del chip per nome attraverso il guscio, e accetta le due forme comuni di reset già acceso all'inizio che oggi fermano il guscio. Repository Mircoguidetti/fenvix: passa subito al ramo `claude/agenti` (quello di partenza è vecchio) e leggi `CLAUDE.md` e il paragrafo 3 di `docs/rtl-fpga/lavori-lanciabili/CONTROLLO-26-12-sera-uvm.md`, che contiene file permessi, regola, trappole e prove di chiusura; poi `docs/rtl-fpga/uvm-registers/RISULTATI.md` e il suo `PIANO.md`, `docs/rtl-fpga/multi-clock-wrapper/RISULTATI.md` e il suo `PIANO.md`, `docs/rtl-fpga/big-memories/RISULTATI.md`. Scrivi solo in `lab/rtl-fpga/uvm-memory-write/` e `docs/rtl-fpga/uvm-memory-write/`, cartelle nuove, in `lab/rtl-fpga/g1-g2/`, nelle poche prove di `lab/rtl-fpga/uvm-registers/` e `lab/rtl-fpga/multi-clock-wrapper/` dette nel foglio, e in `lab/rtl-fpga/fase2/modello/motore.cpp` solo per la funzione nuova, dopo aver guardato che nessun ramo aperto lo stia cambiando. Primi comandi: `bash lab/rtl-fpga/installa.sh`, poi `python3 -m venv /home/claude/strumenti/venv-o8 && /home/claude/strumenti/venv-o8/bin/pip install --only-binary :all: kahypar==1.3.7 numpy==2.2.6`; per il Rocket piccolo anche `bash lab/rtl-fpga/installa-rocket.sh`. Piano corto rivisto prima del codice. Le prove stanno nel container; hai zero macchine su GitHub Actions. Codice e commit in inglese, documenti per Mirco in italiano semplice. Niente spese, niente cancellazioni, nessuna misura già fatta da rifare, nessun messaggio agli altri thread. Mai chiavi, dati privati, Verilog senza licenza, programmi compilati o registrazioni nel repository, che è pubblico, né nei log. gstack e revisore esterno a ogni passo, fino a zero critici e alti. `git pull` prima del push, mai `--force`; se c'è un conflitto fuori dai tuoi file, fermati e dillo.

## Revisione
| Giro | Chi | Critici / alti / medi / bassi |
| --- | --- | --- |
| 1 | gstack `plan-eng-review` (`gstack/35-plan-eng-review-26-12-uvm.md`) | 0 / 0 / 0 / 0 aperti: 6 punti decisi, dentro il foglio |
| 1 | revisore esterno nuovo (`gstack/36-revisore-esterno-26-12-uvm.md`) | **non pulito**: 0 / 1 / 2 / 1. L'alto: il lavoro 3 indicava il motore sbagliato. Corretti tutti |
| 2 | revisore esterno nuovo, sulle correzioni | **non pulito**: 0 / 1 / 0 / 2. L'alto è dello stesso tipo: una prova di un'altra cartella che il lavoro 3 avrebbe rotto. **Cambiato metodo:** la funzione di oggi non cambia più, e le chiamate sono state cercate tutte con un comando |
| 3 | revisore esterno nuovo, breve | **pulito**: 0 / 0 / 1 / 2. Corretti con le parole del revisore |
