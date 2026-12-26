# Piano: preparare la prova dello scambio su una sola FPGA vera (24/12/2026)

Incarico: `../lavori-lanciabili/CONTROLLO-24-12-scambio.md`, "PUÒ PARTIRE" (parte gratis di QK, `../tabella-di-marcia/QUOTA-AWS.md`). Contratto: `../scambio-pcim/SCAMBIO.md`.
Codice in `lab/rtl-fpga/f2-exchange-prep/`, in inglese; i messaggi che legge Mirco in italiano. Costo di questo lavoro: 0 €. Niente server, depositi o ruoli veri: solo AWS finto. Le scelte sono "decise da Claude, da rivedere".

**Che cosa si fa, in ordine:** (1) comandi per salvare la sintesi e creare l'immagine FPGA (AFI); (2) freni di spesa per una corsa di circa 20 ore; (3) le altre 1-7 FPGA finte.
**Che cosa non si fa:** circuito piccolo, caricatore, corsa Q1, lancio di qualunque cosa. Le cartelle degli altri si leggono al commit 81d57f47 e non si cambiano.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato, la cifratura:** l'AFI vuole un progetto cifrato. La guida del comando `create-fpga-image` dice "The location of the encrypted design checkpoint in Amazon S3" ([AWS CLI](https://docs.aws.amazon.com/cli/latest/reference/ec2/create-fpga-image.html)), e un dipendente AWS, a chi chiede se senza cifratura l'AFI si crea, risponde che la creazione fallisce ([re:Post](https://repost.aws/questions/QUmvv4pJxeRiuzkXuzKW9ebg/error-generated-from-encrypted-envelope), 2020, scritto per la F1). Nei file del kit F2 (commit c0671419) l'obbligo non è scritto: il file è solo chiamato "encrypted" (`AFI_Manifest.md` r. 3, `AWS_CLI_FPGA_Commands.md` r. 80, guida AFI r. 5 e 18). Quindi la sintesi per l'AFI si fa **senza `--no-encrypt`**. La sintesi di prova del 25/12 usa `--no-encrypt` e non salva il file: resta una misura, non un'immagine.
- **Verificato, l'allarme di AWS:** con periodi sotto l'ora arriva a 24 ore; con periodi da un'ora in su arriva a 7 giorni ([PutMetricAlarm](https://docs.aws.amazon.com/AmazonCloudWatch/latest/APIReference/API_PutMetricAlarm.html)). Per 20 ore basta il primo. **Il 21/12 è stato creato, ma nessuno l'ha mai visto scattare:** la macchina si è spenta prima. Si può provare gratis alla fine di Q1 o di Q2 con `set-alarm-state`.
- **Verificato, i permessi:** chi crea l'AFI deve poter leggere e scrivere nel deposito; AWS non chiede una regola sul deposito ([guida IAM del kit](https://awsdocs-fpga-f2.readthedocs-hosted.com/latest/developer-resources/Setting-up-IAM-roles-for-devkit-use.html)).
- **Verificato, il file:** il kit impacchetta anche una sintesi con i tempi violati (`aws_build_dcp_from_cl.py`, `generate_dcp_tarball`), avvisando soltanto.
- **NON verificabile gratis:** che AWS accetti il nostro file; quanto dura la creazione ("can take hours", guida AFI); se tenere un'AFI costa (cercato nella pagina F2 e nella guida AFI: non c'è scritto un prezzo). Tutto quello che riguarda la shell vera.

## 1. Comandi per l'AFI (`aws/`)
Si lanciano da CloudShell come gli altri, tranne `save_dcp.sh` che gira sulla macchina della sintesi.

| File | Cosa fa |
| --- | --- |
| `storage.sh create` | deposito S3 `fnx-afi-<12 lettere a caso>`, privato, con scadenza automatica a 30 giorni solo per `dcp/`; ruolo IAM `fnx-afi-writer` che può **solo scrivere** sotto `dcp/` e `results/` di quel deposito, con il suo profilo. Rilanciabile. Chiede di scrivere `si` in `FNX_SI`: è il sì a parte per il ruolo |
| `save_dcp.sh` | dopo la build, prima dello spegnimento: controlla che il pacchetto ci sia, che il manifesto e l'impronta tornino, dice se i tempi sono violati e se è cifrato (`pragma protect` nei `.v .sv .vh .inc` che il kit lascia in `src_post_encryption`; i `.svh` il kit non li cifra, `encrypt.tcl` r. 38). Il pacchetto queste due cose non le dice (il kit cambia nome al file con i tempi violati), quindi le scrive in un file accanto; carica con SHA-256 controllato da S3 (`put-object --checksum-sha256`, fino a 5 GB) e rilancia 3 volte; scrive righe `FNX\|`. Tempo massimo 15 minuti (nella sintesi del core v4 ne restano 43 liberi) |
| `make_afi.sh` | controlla il file, chiama `create-fpga-image` con un `client-token` fatto da impronta, deposito, nomi delle immagini già fallite e, con `FNX_RIPROVA=si`, l'ora (rilanciarlo non crea un doppione, e dopo un fallimento si può riprovare: con lo stesso token AWS non fa niente), aspetta al più 15 minuti per volta e si rilancia finché l'immagine è pronta; se fallisce scarica i log. Rifiuta un file non cifrato, con i tempi violati o senza il file accanto, se non lo si forza |
| `storage.sh delete` | cancella file, deposito, ruolo e profilo. Si ferma se una nostra AFI è ancora in preparazione (AWS sta leggendo il file), se una macchina con quel ruolo è accesa, o se ci sono risultati di una corsa che `collect.sh` non ha scaricato. Alla fine rilegge da AWS che non resti niente |
| `delete_afi.sh` | a parte, dopo Q2: vuole l'identificativo scritto a mano, controlla che l'AFI sia nostra e con la nostra etichetta |

**Perché un ruolo e non un indirizzo firmato:** la sintesi dura fino a 16 ore e un indirizzo firmato da CloudShell muore con le credenziali della sessione. Le righe da aggiungere ai comandi della sintesi (profilo nel lancio, `save_dcp.sh` dopo la build, niente `--no-encrypt`) si scrivono nei risultati: quei file sono di altri.

## 2. Freni per 20 ore (`aws/`)
Meccanismo di `fase3a/aws/` e `core-v4-shell/aws/`, tempi nuovi in un posto solo, `limits.sh`:

| Passo | Minuti al massimo |
| --- | --- |
| avvio, contato dall'accensione | 15 |
| preparazione (file, driver, immagine) | 45 |
| corsa | 1.200 |
| salvataggio dei risultati | 10 |
| spegnimento dopo il salvataggio | 10 (60 se il salvataggio non è riuscito, mai oltre il tetto) |
| **tetto dall'avvio** (`CAP_MIN`) | **1.330**: 45 + 1.200 + 10 + 60, più 15 di margine |

Freni, dal più vicino al più lontano:
1. tempo massimo di ogni passo;
2. **corsa ferma:** se il programma non scrive avanzamento per 20 minuti si chiude, si salvano i risultati e la macchina si spegne (nuovo: 20 ore a vuoto costano 45 €);
3. **spegnimento a fine lavoro** (nuovo: prima la macchina restava accesa fino a `raccogli`; qui i risultati vanno su S3);
4. `shutdown` programmato e `poweroff -f` di riserva, al tetto;
5. allarme CloudWatch che la termina da fuori, 266 periodi da 5 minuti;
6. `launch.sh` non accende se ce n'è già una, e la termina se non parte o se l'allarme non si crea; `collect.sh` la termina se è oltre il tetto o se non è mai partita: vuol dire nessun segno né sulla console né su S3 (`on_machine.sh` ci scrive `STARTED` appena parte), con AWS che ha risposto a tutte e due le domande. I segni li cerca nel deposito scritto sull'etichetta della macchina. **`collect.sh` scarica i risultati da S3, ne controlla le impronte e segna sul deposito che ci sono:** sono 20 ore pagate e sulla macchina non resta niente.

`launch.sh` accende una f2.6xlarge con un programma da lanciare dato per nome (`FNX_PAYLOAD`), perché quello di Q2 non c'è ancora: qui si prova con uno finto. Costo in due modi (`cost.py`, `cost.awk`), con i prezzi di `fase3a/costo.py`: atteso circa 45 € per 20 ore, sotto i 68 € di QA anche al tetto.

## 3. Le altre FPGA finte (`host/`, C11)
```
programma host ── fnxs_host.h (com'è) ── mixed_platform ─┬─ xs_open/xs_close (com'è) ── la FPGA vera, numero R
                                                         └─ peers: 1-7 FPGA finte (registri + anelli)
recording ── replay: per ogni finta e per l'host manda i lotti registrati, confronta quelli della vera
```
- **`mixed_platform.{h,c}`:** chiama `xs_open` per la sola FPGA vera, così lucchetto, spegnimento e bus master restano quelli già provati; poi mappa una pagina grande per ogni finta, stessa cartella (`fake-1`, `fake-2`... in ordine, non con il numero del partecipante: così cambiare il numero della vera non chiede una decima pagina, e `prepare_machine.sh` ne riserva 9), controlla che gli indirizzi fisici siano tutti diversi e riempie un `fnxs_host` da N partecipanti dove la vera ha il numero scelto. Se la macchina ha più di una FPGA con lo scambio, si ferma. Alla chiusura spegne prima la vera, poi lascia la memoria; i file non si cancellano mai (regola 8).
- **`peers.{h,c}`:** ogni finta è un modello in C del modulo visto da fuori: 128 registri con le regole di §5 (scritture rifiutate da accesa, sessione, stato), e invio e ricezione scritti nuovi da §2-4, firmati con il suo numero. Gli indirizzi degli anelli li prende **dai suoi registri**, tradotti da fisici a virtuali: se `fnxs_turn_on` scrive un indirizzo sbagliato, si vede.
- **`recording` e `replay.{h,c}`:** il file tiene la tabella dei lotti, l'ordine per coppia e le parole di ogni ciclo. Una finta manda i lotti del ciclo k appena una FPGA vera potrebbe farlo: ha i crediti, i lotti di stato della vera fino al ciclo k − 2 e quelli di fermata fino a k − 1 (ISA v4 §5.2). Così il lotto di k può arrivare quando la vera è ancora in k − 1. I lotti della vera si confrontano parola per parola (solo le voci che contano, contratto §2). A ogni giro: trasporto vuoto, core ricaricati da una funzione data da fuori, `corsa` nuova, scambio sempre acceso. I lotti fra due finte non viaggiano: la vera non li vede.
- **Guasti apposta** dentro `peers`, spenti di norma: CRC sbagliato (che poi si aggiusta, o per sempre), sessione vecchia, credito perso, finta lenta, campanello prima delle righe. `replay` dice sempre chi aspetta cosa.
- **Errori della vera che non sono valori sbagliati:** più copie di un lotto di quante i crediti permettono, un campanello impossibile, una testata per un'altra FPGA con qualcosa dove il contratto vuole 0, un messaggio di troppo o illeggibile dopo l'ultimo giro, qualcosa scritto nei campanelli o negli anelli che non sono suoi (i campanelli a ogni passo, gli anelli nei giri di prova, ogni 64 e all'ultimo), le copie di un lotto in un altro ordine, un errore nel registro 4 della vera a fine giro. `replay` si ferma e lo dice. Per i crediti non basta guardare: le finte li ridanno subito e nessuno si accorge di chi non li aspetta. Lo stesso vale per i lotti. Perciò in ognuno dei primi 24 giri, e poi in uno ogni 64, un partecipante a turno trattiene i crediti e uno, di solito un altro, smette di mandare lotti (da metà corsa o dall'ultimo ciclo, a turno da un lotto diverso) finché non si muove più niente (1,25 ms); nei giri dispari i primi lotti arrivano prima della partenza; in uno su tre le finte mandano **all'ultimo momento**, cioè solo dopo aver ricevuto dalla vera tutto quello che può mandare prima di averne bisogno; in quelli pari dei primi 24 una finta manda un messaggio con CRC, sessione o posizione sbagliati (negli ultimi tre un messaggio di soli crediti) e lo corregge quando non si muove più niente (1 ms). Dopo, mai: se in quel momento il computer si ferma 1 ms esce l'errore 6, e a corsa avanzata costerebbe tutto.

## 4. Prove

| # | Prova | Che cosa prende |
| --- | --- | --- |
| 1 | un `fnxs_exchange` vero in Verilator e 1-7 finte più l'host, lotti e crediti a caso, memoria e arbitro di `scambio-pcim/bench/memory.h`; diretto e dietro `exchange_shell`; anche vicino al giro di `pos` | lotto o credito perso, doppio, fuori ordine, sbagliato |
| 2 | si registra una corsa con 2-8 FPGA tutte simulate (copia di `real_cores.cpp` con una spia in più, controllata dal modello); poi ogni FPGA a turno fa la vera e le altre sono finte. Ogni parola di ogni ciclo uguale, stato finale dei core uguale al modello. Una registrazione ripetuta 100 volte con `corsa` nuova, passando anche dal giro dei 16 bit. Si scrive quanti cicli copre e quanta memoria usa | la FPGA vera che si accorge di essere sola |
| 3 | `mixed_platform.c` sopra l'SDK finto di `exchange-shell`, 1 FPGA elencata e 1-7 finte: accende, scambia, spegne; ogni errore; programma ucciso a metà; con ASan e UBSan. La prova 2 passa dalla stessa piattaforma sopra l'OCL simulato | indirizzi, numeri, ordine spegni e mappa |
| 4 | i cinque guasti dell'incarico (CRC, sessione vecchia, credito perso, finta lenta, spegnimento a metà) nel banco 1 e nel 2 | guasti che passano zitti |
| 5 | AWS finto che tiene lo stato: alla fine l'elenco di quello che resta deve essere vuoto, tranne quello che i comandi dichiarano di lasciare (l'AFI e il ruolo di servizio degli allarmi, con scritto come si tolgono; un avviso di spesa AWS, "budget", questi comandi non lo creano); ogni errore di AWS nel punto peggiore; il pacchetto lo fa il **vero** script del kit con un Vivado finto; davanti al finto c'è la **vera** AWS CLI (gli argomenti, le attese e le risposte li tratta lei; si sostituisce solo la chiamata in rete), e il finto controlla anche i valori che la CLI lascia passare: nomi ammessi, politiche IAM, limiti dell'allarme; freni provati con i minuti accorciati | comandi scritti male, cose dimenticate accese |
| 6 | un guasto alla volta nel nostro codice (`run_faults.py`) | prove che non provano niente |
| 7 | il circuito vero rotto apposta: 18 modi nostri (`replay_tests.py broken`) e 305 (`circuit_faults.py`, su GitHub), cioè i 286 delle liste del core e dello scambio che stanno dentro la FPGA e 19 trovati dai revisori (altri 30 delle liste stanno nel programma del computer: li provano i banchi dello scambio). Ogni difetto si prova con 24 programmi, 11 dei quali sono quelli con cui il core prova i propri limiti, e con ogni FPGA a turno al posto della vera. Se la ripetizione non se ne accorge, la stessa corsa si rifà con tutte le FPGA simulate: se la macchina intera sbaglia, la prova fallisce; se non sbaglia nemmeno lei, il difetto deve essere nell'elenco `not_shown.txt`, altrimenti fallisce lo stesso. L'arbitro del bus simulato tace, perché su una macchina vera non c'è. La prova `sizes` fallisce se i programmi non arrivano al massimo del circuito. Il circuito giusto non deve mai essere fermato | una ripetizione che dà per buona una FPGA sbagliata |
| 8 | ogni bit di ogni registro del circuito tenuto a 0, uno alla volta (`stuck.py`, su GitHub, 12 parti): quelli che nessuna ripetizione vede li scrive la macchina in `not_seen.txt`, e la prova fallisce se l'elenco cambia. `stuck.py --check` prova lo strumento con tagli di esito noto. La ripetizione non sostituisce le prove simulate del core e dello scambio: per quei bit, e per i difetti di `not_shown.txt`, valgono solo quelle | un limite che nessuno ha scritto |

**Dove girano:** le prove con Verilator qui, 4 processi (su GitHub ogni macchina rifarebbe l'installazione: qui è durata 5 minuti, MISURATO). Le prove lunghe dei comandi AWS su GitHub, divise in 10 parti che girano insieme: non vogliono Verilator, l'AWS è finto e non ci sono chiavi. Le pagine grandi vere si possono provare solo lì: le lancia `tests/huge_pages.sh` con `.github/workflows/f2-exchange-prep.yml`, l'unico file fuori dalle due cartelle (via libera del coordinatore, regola 4 del progetto).

## 5. Limiti dichiarati
- Le finte ripetono, non calcolano. Venti ore vere si coprono ripetendo una corsa corta: errori che nascono solo dopo milioni di cicli diversi non si vedono.
- Le finte sono più veloci e più vicine di FPGA vere: la prova dice se lo scambio è giusto, non quanto è veloce con 8.
- L'ordine delle scritture di una FPGA vista da un'altra FPGA (contratto §7) qui si vede solo dal processore.
- La regola su quando una finta può mandare (§3) vale con un Vcycle in volo, l'unico modo che il core v4 accetta (`carica4.py` r. 67). Con due va ripensata.
- Con la strada B si rifanno la registrazione e la prova 2.

## 6. Stima e piano B
Comandi AFI 0,3 g; freni 0,3 g; finte 0,8 g; revisioni 0,3 g: **1,7 g** (STIMATO). Piano B: se la registrazione pesa troppo, meno cicli per giro; se `xs_open` non bastasse, una copia sua nella cartella nuova.

## 7. Revisione
Un giro = skill gstack fatta da un'altra istanza di Claude, più un revisore esterno nuovo (solo file e domanda; Codex non è installato). Rapporti in `gstack/`.

| Giro | Skill | Revisore esterno | Dopo |
| --- | --- | --- | --- |
| 1 (piano) | `plan-eng-review`: 0 / 0 / 6 / 6 PULITO (`gstack/01`) | 0 / 0 / 4 / 5 PULITO (`gstack/01b`) | corretti tutti (14 diversi). Le correzioni le rilegge il giro sul codice, che ha come bersaglio anche il piano |
| 2 (codice) | `review` completa: 0 / 2 / 4 / 3 NON PULITO (`gstack/02`) | 1 / 1 / 5 / 1 NON PULITO (`gstack/02b`) | corretti tutti, ognuno con una prova nuova |
| 3 (codice) | `review` completa: 0 / 0 / 4 / 4 PULITO (`gstack/03`) | 0 / 3 / 1 / 4 NON PULITO (`gstack/03b`) | corretti tutti, ognuno con una prova nuova |
| 4 (codice) | `review` completa: 0 / 0 / 1 / 4 PULITO (`gstack/04`) | 0 / 1 / 0 / 2 NON PULITO (`gstack/04b`) | corretti tutti, ognuno con una prova nuova |
| 5 (codice) | `review` completa: 0 / 0 / 0 / 2 PULITO (`gstack/05`) | 0 / 1 / 1 / 1 NON PULITO (`gstack/05b`) | corretti tutti, ognuno con una prova nuova. Terzo giro con lo stesso tipo di alto: cambiato metodo, prova 7 |
| 6 (codice) | `review` completa: 0 / 0 / 1 / 2 PULITO (`gstack/06`) | 0 / 1 / 3 / 1 NON PULITO (`gstack/06b`) | corretti tutti, ognuno con una prova nuova. Prova 7 allargata a 207 rotture, con la macchina intera come giudice |
| 7 (codice) | `review` completa: 0 / 2 / 0 / 4 NON PULITO (`gstack/07`) | 0 / 1 / 1 / 0 NON PULITO (`gstack/07b`) | corretti tutti, ognuno con una prova nuova. Prova 7 rifatta senza l'arbitro del bus e con un programma da 8 FPGA |
| 8 (codice) | `review` completa: 0 / 0 / 1 / 2 PULITO (`gstack/08`) | 0 / 1 / 0 / 3 NON PULITO (`gstack/08b`) | corretti tutti, ognuno con una prova nuova. Prova 7 con un programma in più, con lotti lunghi, e con l'elenco di quello che nessun programma fa vedere |
| 9 (codice) | `review` completa: 0 / 1 / 0 / 2 NON PULITO (`gstack/09`) | 0 / 2 / 1 / 0 NON PULITO (`gstack/09b`) | corretti tutti, ognuno con una prova nuova. Secondo giro con programmi troppo piccoli: cambiato metodo, le misure dei programmi hanno una prova loro |
| 10 (codice) | `review` completa: 0 / 2 / 2 / 1 NON PULITO (`gstack/10`) | 0 / 3 / 0 / 1 NON PULITO (`gstack/10b`) | corretti tutti, ognuno con una prova nuova. Tre programmi in più; scritto fin dove arriva la ripetizione e che cosa resta alle prove simulate |
| 11 (codice) | `review` completa: 0 / 1 / 2 / 1 NON PULITO (`gstack/11`) | 0 / 2 / 0 / 4 NON PULITO (`gstack/11b`) | corretti tutti, ognuno con una prova nuova. Quarto giro con una misura che manca: cambiato metodo, prova 8, e i programmi dei limiti del core nella prova 7 |
| 12 (codice) | `review` completa: 0 / 2 / 0 / 2 NON PULITO (`gstack/12`) | 0 / 1 / 1 / 1 NON PULITO (`gstack/12b`) | corretti tutti, ognuno con una prova nuova |
| 13 (codice) | `review` completa: 0 / 1 / 0 / 2 NON PULITO (`gstack/13`) | 0 / 1 / 0 / 4 NON PULITO (`gstack/13b`) | corretti tutti, ognuno con una prova nuova. Cambiato metodo, prova 8 rifatta (`PIANO-metodo.md`, `gstack/14-plan-eng-review-metodo.md`) |

I giri dal 14 in poi sono nella tabella di `RISULTATI.md`.
