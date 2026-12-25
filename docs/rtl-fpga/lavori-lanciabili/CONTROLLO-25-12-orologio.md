# L'orologio è innestato: che cosa parte adesso (25/12/2026, 09:05 in Italia)

> **SOSPESO, e revisione non finita.** Mirco, 25/12 alle 09:05: per ora non parte niente di nuovo. I due lavori qui sotto **non sono partiti** e i testi di incarico non si usano finché Mirco non riapre.
> Un revisore esterno ha dato **non pulito** (0 critici, 3 alti, 8 medi, 1 basso). Le correzioni sono scritte, ma **nessuno le ha rilette**: prima di usare questi testi serve un revisore nuovo, e vanno rifatti i controlli su commit e file, che nel frattempo cambiano.

**Sì: due lavori a 0 € possono partire adesso, in due thread nuovi.**
1. **Circuito piccolo per 1 FPGA (il resto di QK).** È quello che aspettava l'orologio. Parte in copia: l'innesto nei comandi veri aspetta altri due lavori.
2. **Kit della seconda corsa breve (la parte gratis di Q1).** Non aspettava l'orologio: è rimasto indietro dal 24/12.

**Si apre anche una porta:** il lavoro "Far stare 324 core nella FPGA" può innestare appena la sua copia è pulita. Prima della sintesi a 324 core restano quell'innesto, la misura di Verilator e il sì di Mirco.

Parole usate: **sintesi** è la costruzione del circuito per la FPGA vera, su un server a pagamento; **AFI** è la nostra immagine per la FPGA, quella che AWS carica; **innesto** è mettere nei file veri le modifiche provate in copia; **corsa registrata** è il traffico di una corsa simulata, che i programmi ripetono attorno a una FPGA sola facendo la parte delle altre; **guasto** è un errore messo apposta per vedere se una prova lo trova; **forma** sono le misure del circuito (quanti core, quanto lunghe le code).

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** `claude/agenti` al commit c09ba66b, con i risultati dell'orologio; i 9 thread che lavorano sul codice e i file che cambiano; nessun ramo ha già una cartella per i due lavori nuovi.
- **MISURATO qui:** le corse registrate, che oggi usano quattro forme, si rifanno per una forma sola, 4 × 3 core, con 17 programmi su 21: 24 giri giusti su 24 per ogni FPGA vera provata, le prime tre al massimo (`lab/rtl-fpga/lavori-lanciabili/one_shape.py`, esito in `one_shape.txt`). Gli altri 4 non si possono rifare così come sono: `l-agenda`, `l-long` e `l-period` hanno cicli scritti a mano per un circuito più corto, e un programma a caso vuole 512 registri invece di 256. I comandi della sintesi accettano 4 × 3 core con 32.768 parole a 210 MHz, e la cartella che Vivado leggerebbe è giusta (`prova_design.py --taglia "4 3 32768 fff"`). Tutto senza AWS.
- **LETTO:** la guida di AMD dice che in un circuito cifrato i nomi dei pezzi interni sono nascosti, se la chiave non dà un permesso apposta ([UG1118, diritti](https://docs.amd.com/r/en-US/ug1118-vivado-creating-packaging-custom-ip/AMD-Tool-Rights)). La chiave del kit di AWS quel permesso non lo nomina. Quanto si nasconde davvero in Vivado non è verificato: due pagine di AMD non dicono la stessa cosa.
- **NON verificato, fonti in contraddizione:** se su F2 l'AFI vuole un progetto cifrato. Una risposta di AWS per F1 dice che cifrare è [facoltativo](https://repost.aws/questions/QU2xno6l9lS7ixQj7SNBhnRg/tradeoffs-of-enabling-amp-disabling-source-encryption-in-encrypt-tcl), un'altra, citata in `docs/rtl-fpga/f2-exchange-prep/RISULTATI.md`, che senza non riesce. Il kit cifra di serie.
- **NON verificabile gratis:** se il controllo dell'orologio dentro Vivado riesce a leggere i nomi in un circuito cifrato; tutto quello che riguarda la FPGA vera.
- **NON verificato:** se Mirco ha risposto alla scheda sulle 32 vCPU. Nei documenti il sì alla spesa di Q1 e Q2 non c'è. Per questi due lavori non serve: preparano e basta.

## 1. PUÒ PARTIRE: il circuito piccolo per 1 FPGA
**Perché adesso.** La sintesi per l'AFI deve avere l'orologio dentro, e ora c'è. Un altro thread ("Preparare lo scambio su FPGA vera") ha già quasi finito i comandi per l'AFI, i freni di spesa e le FPGA finte. Mancano i pezzi che uniscono tutto, e nessuno li ha.

**Obiettivo:** con il sì di Mirco alla spesa, Q2 parte con pochi comandi: una sintesi, l'AFI, circa 20 ore su una f2.6xlarge. Alla fine si sa se il nostro core e il nostro scambio, su una FPGA vera, danno gli stessi valori della simulazione.

**I cinque pezzi:**
| Pezzo | Che cosa |
| --- | --- |
| A. Una forma sola | una AFI ha una forma sola, le corse registrate di oggi ne hanno quattro. Si parte da 4 × 3 core, 32.768 parole con la memoria in tutti (36 URAM su 800), tutto il resto come nel circuito vero |
| B. Le corse registrate per quella forma | si rifanno con i programmi di `f2-exchange-prep`, più un elenco delle parole che caricano i core |
| C. Il caricatore ridotto | scrive quell'elenco nella FPGA vera, lo rilegge, fa partire, controlla lo stato alla fine. **Niente caricatore nuovo:** le parole le calcola prima `carica4.py`, già provato; l'accesso alla scheda è quello del programma host (`src/aws.c`) |
| D. Il programma delle 20 ore | quello che `f2-exchange-prep` lancia sulla macchina: prepara, installa il driver XDMA, carica l'AFI, ripete le corse, scrive i progressi, spegne lo scambio quando lo fermano. L'accesso alla scheda (`src/aws.c`) passa dal driver XDMA e oggi `f2-exchange-prep` non lo installa: `lab/rtl-fpga/fase3a/` sì, ma per il numero dell'immagine pubblica; qui serve quello della nostra |
| E. La sintesi che diventa AFI | un'opzione in più nei comandi di oggi: la strada scelta per la cifratura (prima trappola) e il file salvato prima dello spegnimento |

**Legge, senza cambiarli:** al commit c09ba66b `lab/rtl-fpga/f2-exchange-prep/`, `lab/rtl-fpga/core-v4-shell/`, `lab/rtl-fpga/cl-v4-clock/`, `lab/rtl-fpga/cl-v4-exchange/`, `lab/rtl-fpga/exchange-shell/`, `docs/rtl-fpga/contratti/CL.md` §2 e `docs/rtl-fpga/f2-exchange-prep/RISULTATI.md` §4-5. Il programma host non è ancora sul ramo comune: ramo `claude/project-thread-zat7kr`, commit 484d4f48, `lab/rtl-fpga/host-v4/`.

**Scrive solo in:** `lab/rtl-fpga/small-cl/` e `docs/rtl-fpga/small-cl/`, cartelle nuove, più `.github/workflows/small-cl.yml` se serve. I comandi AWS si cambiano in una copia.

**L'innesto** è solo il pezzo E, e tocca `lab/rtl-fpga/core-v4-shell/aws/`. Entra quando sono vere **tutte e tre**, e lo conferma il coordinatore:
- "Far stare 324 core nella FPGA" ha innestato: cambia gli stessi comandi;
- "Preparare lo scambio su FPGA vera" ha chiuso: i suoi programmi cambiano ancora;
- nessun innesto delle memorie da file è aperto.

Prima dell'innesto si rifanno le prove da 1 a 7 sui file di quel giorno, con il programma host chiuso. **Dopo l'innesto dei 324 core** la forma delle code non ha più un valore di serie: si scelgono `FNX_CODA` e `FNX_CASSETTA`, di norma quelle dei 324 core, e le corse si registrano di nuovo per quella. Il caricatore rifiuta una registrazione fatta per una coda più lunga.

**Prove che lo chiudono:**
1. **una forma per tutte:** 4 × 3 core, 32.768 parole, 14 stadi. Ogni programma di `programs.py`, più quelli a caso e densi, da 2 a 8 FPGA, registrato per quella forma e uguale al modello; poi ripetuto con la FPGA vera a ogni numero, almeno 24 giri, partendo una volta dalla corsa 65527 e una dalla 32759. I 4 che oggi non si possono rifare si riscrivono con la durata vera delle istruzioni; se uno non ci sta lo stesso si scrive, con che cosa resta scoperto. Guasti: una registrazione di un'altra forma, e una con una parola cambiata: tutte e due rifiutate;
2. **la copertura non cala:** `sizes` e `moved.py` rifatti per la forma nuova. **Ogni programma figlio** riceve la forma e la stampa, e la prova rifiuta ogni riga che non dice 4 × 3 e 14 stadi: oggi `circuit_faults.py` e `moved.py` ne lanciano di nuovi, che tornano da soli alla forma vecchia e passano. Guasto: un figlio lasciato sulla forma vecchia, rifiutato. Ogni bit che prima si muoveva e adesso no va in un elenco, con il motivo. I 301 guasti di `circuit_faults.py` una volta sola, alla fine: nessuno che prima si vedeva deve sparire senza un motivo scritto;
3. **il caricatore sul circuito vero:** il top `fnx_cl_f2` con **due orologi** a 210 MHz, solo dalle porte di AWS, e le FPGA finte attorno. Non basta `cores_top`, che ha un orologio solo e non è il top. Guasti, tutti visti: una scrittura persa, un indirizzo sbagliato, l'orologio dei core perso a metà corsa (registro 0x34), l'AFI sbagliata, 0x34 mai letto dopo un DMA, driver XDMA assente;
4. **il programma delle 20 ore** dentro `on_machine.sh` com'è, con macchina finta: corsa intera accorciata; AFI che non si carica; driver XDMA che non si installa; corsa ferma; stop a metà, con lo scambio spento davvero; risultati sotto i 5 GB; riletture e `replay_positions` scritti accanto al risultato. Si calcola in due modi quante ripetizioni stanno in 20 ore e se si superano 16.777.216 righe;
5. **i file che la macchina scarica:** user-data sotto i 16 KB, impronte controllate, e tutto si compila su Rocky 8.10 con il gcc della macchina, provato con una corsa breve su GitHub, in un contenitore Rocky 8: qui Docker non gira e il sito di Rocky è chiuso;
6. **la sintesi per l'AFI, con Vivado e AWS finti:** senza l'opzione i comandi restano quelli di oggi e non chiedono né deposito né ruolo IAM. Con l'opzione: il deposito si controlla prima di spendere; la cifratura è quella della strada scelta, e il risultato dice quale; il file si salva prima dello spegnimento. Guasti, tutti visti: cifratura diversa da quella scelta, deposito che non risponde, tempi violati, **nomi nascosti**, orologio di un'altra frequenza;
7. `prova_design.py --taglia` passa sulla forma scelta;
8. **che cosa vuol dire ogni risultato di Q2, scritto prima di pagare:** quando passa, che cosa si misura, che cosa si fa per ogni modo di fallire. Costo in due modi, dentro il tetto di `docs/rtl-fpga/tabella-di-marcia/QUOTA-AWS.md`. **I comandi non si danno a Mirco dal thread:** vanno al coordinatore, che li riporta qui;
9. dopo l'innesto: di nuovo 3, 6 e 7 sui file veri, e le prove dei comandi di chi li ha scritti;
10. gstack e revisore esterno puliti.

**Trappole:**
- **la cifratura può fermare la sintesi.** I vincoli dell'orologio, il controllo che ferma Vivado (`check_crossings.tcl`) e i rapporti cercano i pezzi **per nome**. Se i nomi sono nascosti, nel caso buono Vivado si ferma e si è pagato per niente; nel caso cattivo un vincolo non si applica e nessuno lo dice. Le strade, in quest'ordine: **(a)** costruire in chiaro con tutti i controlli, salvare il file e chiedere l'AFI con quello (`make_afi.sh` lo accetta con `FNX_FORZA=si`); **(b)** solo se AWS la rifiuta, cifrare, con il permesso di vedere i nomi (`xilinx_schematic_visibility`) aggiunto alla copia della chiave sulla macchina. Che basti non è provato. In tutti e due i casi un messaggio apposta per "nomi nascosti", e mai un'AFI senza la prova che i vincoli ci sono. Il rifiuto di AWS non costa una sintesi se il file di (a) è salvo, ma (b) ne chiede un'altra: il conto va scritto prima;
- `lancia.sh` e `sulla_macchina.sh` **non si cambiano a mano:** li scrive `fai_aws.py`. Le quattro righe di §4 vanno lì, e con loro il numero dei file attesi;
- la sintesi a 324 core è una misura e resta in chiaro: l'opzione nuova non la deve toccare;
- `fnx_cl_open` del programma host apre solo FPGA vere: con le finte si passa da `mx_open`;
- nove programmi sono scritti per una forma sola (`limite_*` di `lab/rtl-fpga/core-v4/prove4.py`) e `programs.py` rifiuta le altre. `one_shape.py` gliene dà un'altra senza cambiare i file, tranne a `l-agenda`, `l-long` e `l-period`: si parte da lì, e si controlla che ognuno arrivi ancora al limite per cui è nato;
- **un programma può passare e non provare più niente.** Con la forma nuova `pauses` è giusto, ma due guasti che prima si vedevano in 2 giri su 4 non si vedono più ("core, pausa di un ciclo solo", "il conto non si carica"). Va riscritto per 4 × 3 core finché si rivedono tutti e due. Si ricontrolla anche `long`, scritto per 6 core;
- uno di loro (`l-index`) vuole 32.768 parole per core: per questo la forma non è più piccola. Gli altri ne usano 64: che cosa della memoria resta non provato si scrive nei limiti;
- la richiesta più lunga alla scheda dura 4,6 µs a 250 MHz e 5,7 a 200; AWS chiude a 8. Niente frequenze sotto 170;
- le registrazioni sono traffico di programmi di prova nostri: si possono pubblicare, ma in un archivio solo e piccolo. Il nome di ogni file scaricato deve essere diverso.

**GitHub Actions:** alle 08:14 c'erano 9 corse in coda. Le prove stanno nel container; su GitHub solo Rocky 8 (una corsa breve) e, alla fine, i 301 guasti: al massimo 4 macchine.

**Fretta:** media. In tabella di marcia QK finisce il 01/01 e Q2 comincia dopo la misura di Verilator. Stima: 3 giorni, 5 con intoppi (dalla tabella, non rifatta).

## 2. PUÒ PARTIRE: il kit della seconda corsa breve
**Perché adesso.** Non aspetta niente dal 24/12 (`LAVORI-24-12.md`, paragrafo 4). L'aveva preso il thread della tabella di marcia, "appena Mirco risponde alla scheda sulle 32 vCPU"; da allora ha fatto altro, e in nessun ramo c'è la cartella. Prepararlo non spende: aspettare la risposta non serve. **Lo fa un thread nuovo;** il coordinatore lo dice a quello della tabella di marcia, così non lo comincia anche lui.

**Obiettivo:** con il sì di Mirco a circa 2,27 €, massimo 5,10 € (STIMATI, con IVA), la corsa parte con un comando.

**Che cosa misura, oltre a quello già scritto il 24/12:**
| Misura | Perché |
| --- | --- |
| barriera veloce fra i programmi dell'host, con 8 thread, accanto a quella lenta | mai misurata su F2: oggi è stimata 1-2 µs contro 22,8 µs |
| i numeri del 21/12 ripetuti | dice se un'altra macchina dà gli stessi tempi |
| **nuovo:** il comando `aws` c'è nel disco della macchina? | senza, Q2 si fermerebbe subito (`docs/rtl-fpga/f2-exchange-prep/RISULTATI.md`, "NON verificato") |
| **nuovo:** `prepare_machine.sh` riserva le pagine grandi sulla macchina vera, e i programmi delle FPGA finte si compilano lì | se manca un pezzo, meglio scoprirlo in 2 minuti qui che in Q2 |
| **nuovo:** l'allarme di AWS spegne davvero la macchina? | nessuno l'ha mai visto scattare, ed è l'ultimo freno delle 20 ore. Si prova alla fine, dopo aver raccolto i risultati, con `set-alarm-state`; se non spegne, si termina come sempre |

**Legge, senza cambiarli:** al commit c09ba66b `lab/rtl-fpga/fase3a/`, `lab/rtl-fpga/exchange-shell/host/`, `lab/rtl-fpga/f2-exchange-prep/`, `docs/rtl-fpga/tabella-di-marcia/QUOTA-AWS.md`.

**Scrive solo in:** `lab/rtl-fpga/f2-short-run/` e `docs/rtl-fpga/f2-short-run/`, cartelle nuove. Nessun innesto: i comandi sono una copia.

**Prove che lo chiudono:**
1. `barriera.c` compilata e provata qui con 8 thread: senza argomenti ne usa 4. Guasto: lanciata senza argomenti, e il controllo del risultato la rifiuta;
2. giro completo con AWS finto e macchina finta: corsa buona, macchina che non parte, misura che si blocca, zona senza posto, risultati persi, file cambiato dopo il commit. Alla fine sull'AWS finto non resta niente, tranne quello che i comandi dichiarano;
3. **la prova dell'allarme:** prima i risultati salvi; poi si guarda che l'allarme sia in stato OK, con misure vere di quella macchina e la soglia giusta; poi lo si fa scattare; poi il controllo. È riuscita solo se la storia dell'allarme dice che l'azione è andata a buon fine **e** la macchina risulta terminata entro pochi minuti, con quel motivo. **Lo spegnimento da sola della macchina va spostato molto più in là:** oggi scatta 15 minuti dopo la fine, e farebbe passare la prova anche con un allarme morto. Se non termina, la terminazione normale. Guasti, tutti visti: allarme morto con la macchina che si spegne da sola, allarme senza misure, allarme fatto scattare prima di raccogliere. Si scrive che cosa resta non provato: far scattare a mano prova l'azione, non che la misura superi la soglia da sola;
4. una misura nuova che fallisce non fa perdere le altre: ognuna ha il suo tempo massimo;
5. **i numeri da confrontare con il 21/12 e quanto possono scostarsi, scritti prima**, dai numeri di quel giorno e non a occhio;
6. costo rifatto in due modi con i minuti in più: tipico e massimo restano 2,27 € e 5,10 €, se no si scrive il numero nuovo;
7. nessun deposito, nessun ruolo IAM nuovo, nessuna AFI nostra: si usa l'immagine pubblica di AWS. I comandi vanno al coordinatore, non a Mirco;
8. gstack e revisore esterno puliti.

**Trappole:**
- `fase3a/aws/lancia.sh` manda sei file, e le impronte ne controllano quattro per nome: ogni file nuovo va in tutti e due gli elenchi;
- user-data sotto i 16 KB: i file si scaricano, non si incollano;
- `set-alarm-state` lo lancia Mirco da CloudShell con i suoi permessi, non la macchina;
- la corsa dà poche ore di uso: da sola forse non basta ad AWS per le 192 vCPU. Non si promette.

**GitHub Actions:** non serve, le prove sono brevi.

**Fretta:** alta fra i due: in tabella la corsa è il 27/12, e può partire appena c'è il sì. Stima: 2 giorni, 3 con intoppi, per tutta Q1 (dalla tabella).

## I lavori in corso e gli innesti sugli stessi file
| Thread | Che cosa cambia per lui adesso |
| --- | --- |
| Far stare 324 core nella FPGA | **può innestare quando la copia è pulita**, dopo la conferma del coordinatore. La sua modifica, com'è salvata adesso, non entra più: due file sono cambiati (`lab/rtl-fpga/cl-v4-exchange/sources.txt` e `lab/rtl-fpga/core-v4-shell/LEGGIMI.md`). Va rifatta sul ramo di oggi, con le prove: il suo piano lo prevede già |
| Accettare le memorie riempite da file | l'innesto A aspetta ancora i lotti del compilatore. Al B resta da aspettare il programma host: orologio e UVM (G4) sono fatti |
| Scrivere il programma che comanda le FPGA | la sua prova 8 adesso vale con l'orologio: vedi il messaggio qui sotto |
| Preparare lo scambio su FPGA vera | niente: finisce il suo giro. Il lavoro 1 prende le sue righe di §4 |
| Compilatore, traduttore, UVM, lr10, memorie oltre 64 KiB, orologio | niente |

**Chi innesta prima fra 324 core e memorie A:** chi è pronto per primo, mai insieme. La 5 delle memorie (innesto B) e i 324 core cambiano due file uguali, `carica4.py` e `prove4.py`: chi arriva secondo rifà la sua modifica.

**File in più che i 324 core possono cambiare.** Il loro piano ne chiede altri rispetto a quelli scritti in `CONTROLLO-25-12-k1-sintesi.md`. **Va bene, sono necessari** (letta la modifica, nessun ramo in corso li cambia): `fnx4_macchina.sv`, `fai_ponte.py`, `carica4.py`, `prove4.py`, `macchina_finta.sv`, `prove_ponte.py`, `regola.py`, `LEGGIMI.md` e, in `lab/rtl-fpga/cl-v4-merge/`, `space_large.py`, `fault_in_real_file.py`, `memory_mask_check.py`. Il caricatore in C del programma host conta già i posti come la modifica: non va cambiato.

## Che cosa aspetta ancora
| Lavoro | Che cosa aspetta |
| --- | --- |
| Sintesi a 324 core | l'innesto dei 324 core con i suoi comandi, il controllo qui, la misura di Verilator finita, poi Mirco |
| Corsa breve (Q1) | il lavoro 2 e il sì di Mirco alla spesa |
| Circa 20 ore su una FPGA (Q2) | il lavoro 1, la misura di Verilator e il sì di Mirco alla spesa |
| Sintesi di lr10 (L2) | il compilatore (A3, L1) e la misura di Verilator |
| Stampa e fine del test (D1) | il programma host e un altro sì di Mirco |
| Lavori UVM | appunti, non revisionati, in `APPUNTI-25-12-uvm.md` |
| Compilatore, formato v4 (A3) | i lotti chiusi, poi l'innesto A |

**A chi si scrive adesso:**
- **Programma host**, perché serve al suo lavoro: "L'orologio è sul ramo comune, commit c09ba66b. La tua prova 8 si fa lì, con il banco a due orologi `lab/rtl-fpga/cl-v4-clock/bench/clock_cores.py`. Il contratto è `docs/rtl-fpga/contratti/CL.md` §2: registro 0x34 da leggere prima di usare la macchina e dopo ogni DMA, un tempo massimo su ogni lettura, e che cosa fare se l'orologio si perde. In `fnx_v4_map.h` il registro non c'è ancora, e la macchina di prova ha un orologio solo."
- **Tabella di marcia:** "Il kit della corsa breve lo fa un thread nuovo: non cominciarlo. Righe da aggiornare: EG è chiuso; QK è partito, in copia, e il suo innesto aspetta FG e la chiusura dello scambio su FPGA vera; Q1 ha la parte gratis partita; GB non aspetta più EG né U2. FG (324 core) può entrare prima di GA: in tabella è scritto il contrario, ma basta che non siano insieme. SY aspetta ancora FG e la misura di Verilator, com'è scritto."
- **324 core:** "I file in più del tuo piano vanno bene: `CONTROLLO-25-12-orologio.md`."

## Testi di incarico pronti
> **1.** Prepara, senza spendere, tutto quello che manca per provare il nostro core e il nostro scambio su una sola FPGA vera (il resto di QK): una forma sola del circuito, le corse registrate per quella forma, un caricatore ridotto, il programma delle circa 20 ore e la sintesi che diventa la nostra immagine per la FPGA (AFI). Repository Mircoguidetti/fenvix: passa subito al ramo `claude/agenti` (quello di partenza è vecchio) e leggi `CLAUDE.md` e il paragrafo 1 di `docs/rtl-fpga/lavori-lanciabili/CONTROLLO-25-12-orologio.md`, che contiene i cinque pezzi, i file permessi, le trappole e le prove di chiusura; poi `docs/rtl-fpga/f2-exchange-prep/RISULTATI.md`, `lab/rtl-fpga/f2-exchange-prep/README.md`, `docs/rtl-fpga/cl-v4-clock/RISULTATI.md`, `docs/rtl-fpga/contratti/CL.md` §2 e `lab/rtl-fpga/core-v4-shell/LEGGIMI.md`. Punto di partenza già provato: `lab/rtl-fpga/lavori-lanciabili/one_shape.py`. Leggi al commit c09ba66b; il programma host al ramo `claude/project-thread-zat7kr`, commit 484d4f48. Scrivi solo in `lab/rtl-fpga/small-cl/` e `docs/rtl-fpga/small-cl/`, cartelle nuove. Primo passo: il piano corto, con le due strade sulla cifratura (trappola 1), rivisto prima del codice. Quando la copia è pulita chiedi al coordinatore se le tre condizioni dell'innesto sono vere, e innesta solo dopo la sua risposta. Non accendere server, non creare depositi, ruoli o immagini, e non dare comandi a Mirco: vanno al coordinatore. Le prove stanno nel container; per Rocky 8 e i 301 guasti vale la regola 4 di Mirco del 24/12 (istruzioni del progetto), che prevale su quello che `CLAUDE.md` dice di GitHub Actions: per le macchine standard gratuite non serve un altro sì; mai macchine a pagamento, mai chiavi o dati privati nei log, al massimo 4 macchine insieme; il file è `.github/workflows/small-cl.yml`, nel checkout serve `fetch-depth: 0` e parte da un push che cambia un file apposta, sul ramo del tuo thread: sul ramo comune va solo il risultato pulito. Strumenti: `bash lab/rtl-fpga/installa.sh` per primo (Verilator 5.054); il kit AWS intero al commit c0671419 (`AWS_FPGA`, `AWS_FPGA_CL`, `FNX_KIT_BASE`); Yosys è `yowasp-yosys==0.72.0.0.post1310` in un ambiente Python a parte (`FNX_YOSYS`); tclsh 8.6 (`FNX_TCLSH`); la AWS CLI `awscli==1.46.3` in un ambiente a parte (`FNX_AWSCLI`), che nelle prove non esce mai in rete. File scaricati e programmi compilati restano fuori dal repository, che è pubblico: si salvano script, log, impronte e l'archivio piccolo delle corse registrate. Codice e commit in inglese, documenti per Mirco in italiano semplice. Niente spese, niente cancellazioni, nessuna misura già fatta da rifare, nessun messaggio agli altri thread. gstack e revisore esterno a ogni passo, fino a zero critici e alti. `git pull` prima del push, mai `--force`; se c'è un conflitto fuori dalle tue cartelle, fermati.

> **2.** Prepara, senza spendere, la seconda corsa breve su una f2.6xlarge con l'immagine pubblica di AWS (Q1 di `docs/rtl-fpga/tabella-di-marcia/QUOTA-AWS.md`). Copia i comandi e il programma di misura da `lab/rtl-fpga/fase3a/`, senza cambiarla, aggiungi `barriera.c` lanciata con 8 thread (senza argomenti ne usa 4) e le tre verifiche nuove che servono alle 20 ore: il comando `aws` sulla macchina, le pagine grandi con i programmi delle FPGA finte compilati lì, e l'allarme di AWS che spegne davvero. Repository Mircoguidetti/fenvix: passa subito al ramo `claude/agenti` (quello di partenza è vecchio) e leggi `CLAUDE.md` e il paragrafo 2 di `docs/rtl-fpga/lavori-lanciabili/CONTROLLO-25-12-orologio.md`, che contiene misure, file permessi, trappole e prove di chiusura; poi `lab/rtl-fpga/fase3a/RISULTATI.md` e `docs/rtl-fpga/f2-exchange-prep/RISULTATI.md`. Leggi al commit c09ba66b. Scrivi solo in `lab/rtl-fpga/f2-short-run/` e `docs/rtl-fpga/f2-short-run/`, cartelle nuove. Fissa prima quali numeri del 21/12 si confrontano e quanto possono scostarsi. Prova tutto con AWS finto. Non accendere server, non creare depositi o ruoli, e non dare comandi a Mirco: vanno al coordinatore, perché serve il sì di Mirco a Q1. Le prove sono brevi e stanno nel container. Primo comando: `bash lab/rtl-fpga/installa.sh`; la AWS CLI è `awscli==1.46.3` in un ambiente Python a parte, e nelle prove non esce mai in rete. File scaricati e programmi compilati restano fuori dal repository, che è pubblico: si salvano solo script, log e impronte. Piano corto rivisto prima del codice. Codice e commit in inglese, documenti per Mirco in italiano semplice. Niente spese, niente cancellazioni, nessuna misura già fatta da rifare, nessun messaggio agli altri thread. gstack e revisore esterno a ogni passo, fino a zero critici e alti. `git pull` prima del push, mai `--force`; se c'è un conflitto fuori dalle tue cartelle, fermati.

## Revisione
| Giro | Chi | Critici / alti / medi / bassi |
| --- | --- | --- |
| 1 | gstack `plan-eng-review` (`gstack/24-plan-eng-review-orologio.md`) | corretto prima del revisore esterno |
| 1 | revisore esterno nuovo (`gstack/25-revisore-esterno-orologio.md`) | **non pulito**: 0 / 3 / 8 / 1. La decisione regge. Corretti tutti: programmi figli sulla forma vecchia, cifratura data per certa, prova dell'allarme che passava con un allarme morto |
| 2 | revisore esterno sulle correzioni | **non fatto**: lavoro sospeso |
