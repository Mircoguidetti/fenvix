# Scambio e programma host: possono partire adesso? (26/12/2026, sera)

**Sì, tutti e due, a 0 €, un thread ciascuno e senza macchine GitHub.** Li ha chiesti Mirco il 26/12 alle 20:39 (ora italiana). Nessuno dei due deve aspettare l'altro account, e nessuno tocca i suoi file.

| # | Lavoro | Approvato? | Giorni (stima mia) | Che cosa cambia rispetto alla richiesta |
| --- | --- | --- | --- | --- |
| 1 | **Guasti nascosti dello scambio** (106 su 305) | **sì** | 3, 5 con intoppi | non tutti i 106 potranno diventare visibili su una FPGA vera: per quelli si scrive il motivo, provato |
| 2 | **Programma host per i programmi con la corsia** | **sì** | 3, 5 con intoppi | serve anche `runtime-host/`, non solo `host-v4/`: è lì che oggi il programma viene rifiutato |
| – | Istruzioni più ricche, programma host | **dopo**, non nel lavoro 2 | – | il loro circuito non c'è: non si potrebbe provare |
| – | Istruzioni più ricche, circuito | **no, adesso non può partire** | – | cambia `fnx4_core.sv`, che ha l'altro account |

## Cosa ha verificato / cosa NON ha verificato
- **MISURATO qui, lavoro 1** (`lab/rtl-fpga/lavori-lanciabili/probes/hidden_exchange.txt`): quattro dei 106 guasti, provati con i programmi a caso che il core ha già. Uno (`raccolta: copie oltre Q`) manda un **valore sbagliato**, 1415 al posto di 771, senza che la riga dica altro. Uno manda le copie al ciclo sbagliato, uno blocca la macchina, uno accende un errore. Quindi il dubbio di Mirco è giusto: una parte dei 106 fa danni con altri programmi.
- **MISURATO qui, lavoro 2** (`lab/rtl-fpga/lavori-lanciabili/probes/lane_host.py`, esito in `lane_host.txt`): un programma con la corsia viene rifiutato da `lab/rtl-fpga/runtime-host/src/program.c`, prima che `lab/rtl-fpga/host-v4/src/check.c` lo veda. Anche il secondo lo rifiuterebbe.
- **LETTO:** i file cambiati da tutti i rami aperti alle 19:39 UTC. Nessuno tocca `lab/rtl-fpga/host-v4/` o `lab/rtl-fpga/runtime-host/`. Il ramo del clock (`2mzare`) cambia `lab/rtl-fpga/f2-exchange-prep/tests/circuit_faults.py` e i file del core dove stanno molti dei guasti.
- **STIMATO da me:** i giorni.
- **NON verificato:** quanti dei 106 fanno danni in tutto (è il lavoro 1), e i loro gruppi, che sono una lettura e non una prova (lo dice `lab/rtl-fpga/f2-exchange-prep/tests/not_shown.txt`). Niente è stato provato su una FPGA vera.

## 1. Guasti nascosti dello scambio
**Che cosa vuol dire "non si vedono".** Sono sbagli messi apposta nel circuito. Il circuito vero non li ha, e le prove simulate del core e dello scambio li vedono tutti. Non li vede la prova pensata per **una FPGA vera**: una registrazione ripetuta, con le altre FPGA finte. Se la FPGA vera avesse uno di quei difetti, quella prova direbbe "tutto bene".

**I 106 per gruppo:** 36 vogliono che sbagli qualcun altro (un'altra FPGA, l'host, il bus), 19 una fermata con qualcosa in viaggio, 14 non sono mai usati, 14 cambiano solo i tempi, 9 vogliono code piene, 7 una coincidenza, 7 altro. Per pezzo: 43 del core, 62 dello scambio, 1 aggiunto dai revisori.

**Si fa in tre pezzi:**
- **A. Che cosa fanno davvero.** Ognuno dei 106 va in una di queste classi, con una corsa e non con una lettura: *valore sbagliato in silenzio*; *si blocca o accende un errore*; *tace quando dovrebbe dare un errore*; *cambia solo i tempi*; *non cambia niente che si possa vedere*. Si parte da chi li vede già: `guasti4.py` e `faults.py` dicono quale prova e che cosa è cambiato.
- **B. Prove nuove** per la FPGA vera, prima per i valori sbagliati in silenzio: programmi nuovi, fermate a metà, FPGA finte che sbagliano in altri modi, comandi vietati dati dall'host.
- **C. L'elenco di quello che resta,** con il motivo provato.

**Regola scritta prima.** Alla fine nessun guasto della classe *valore sbagliato in silenzio* o *tace* resta senza una prova che lo veda con una FPGA sola fra le finte. L'unica eccezione: su una FPGA vera nessuno può provocarlo, per esempio un errore del bus che solo la shell di AWS può dare. Lì si dice quale prova simulata lo vede, e si scrive nei limiti.

**La corsa di `small-cl` non si aspetta.** È la corsa GitHub 51953681777: gli stessi 305 guasti con la forma di `small-cl`. Alle 19:45 UTC non aveva ancora cominciato la parte dei 305 guasti, e ci vorrà più di un giorno. Usa gli stessi 24 programmi più quelli dei suoi limiti, quindi non risponde alla domanda di Mirco. Può però vedere qualcuno dei 106: quando finisce, le sue righe `STALE` si leggono e quei guasti si tolgono. **I 199 già visti non si rifanno.**

**Scrive solo in:** `lab/rtl-fpga/exchange-hidden-faults/` e `docs/rtl-fpga/exchange-hidden-faults/`, nuove. Legge e importa `f2-exchange-prep/`, `scambio-pcim/`, `core-v4/`, `core-v4-shell/`, `exchange-shell/` senza cambiarli. I guasti si mettono in copie del circuito, come fa già `circuit_faults.py`. Se serve cambiare un pezzo di `f2-exchange-prep/host/`, si copia nella cartella nuova.

**Prove che lo chiudono:**
1. la tabella dei 106: classe, corsa che lo dimostra, seme, prova nuova che lo vede oppure motivo;
2. la regola qui sopra rispettata, controllata da un programma che si ferma se un guasto non ha una riga;
3. il circuito giusto passa tutte le prove nuove, con ogni FPGA al posto di quella vera e dalle due partenze (corsa 65527 e 32759);
4. per "cambia solo i tempi" e "non cambia niente": non basta che i programmi passino. Si dà il motivo dal circuito e almeno una prova fatta apposta per smentirlo. Se resta il dubbio, si scrive "dubbio";
5. un controllo delle prove: per ogni gruppo, la prova nuova senza il suo ingrediente (la fermata, la coda piena, la finta che sbaglia) non deve più vedere il guasto;
6. alla fine, sul circuito che c'è allora su `claude/agenti`: i guasti si applicano ancora e le prove nuove passano;
7. gstack e revisore esterno puliti.

**Trappole:**
- **il testo dei guasti cambia.** Si prende sempre da `all_faults()`, mai ricopiato. Si lavora sul circuito del commit 7a02d4fb7 (i file `core-v4/rtl` e `scambio-pcim/rtl` di quel commit); il ramo di lavoro parte da `claude/agenti` di oggi. Quando il lavoro del clock arriva su `claude/agenti` si rifanno solo i guasti cambiati;
- **`not_shown.txt` non si tocca.** `small-cl` ne ha una copia, usata dalla sua corsa. Il passaggio delle prove nuove in `f2-exchange-prep` è un innesto a parte, dopo il clock e la corsa di `small-cl`;
- "le prove del core lo vedono" non vuol dire "fa danni": spesso confrontano ogni ciclo con il modello, e un ritardo innocuo basta a farle fermare. La classe si decide sui valori che arrivano, non sul primo segnale diverso;
- le registrazioni sono fatte per forme piccole del circuito. Per ogni programma nuovo si scrive quali misure gli servono, così `small-cl` può rifarlo sulla sua forma;
- i due guasti "oltre 65.536 cicli del chip" vogliono un programma corto con periodo piccolo, altrimenti la corsa dura ore;
- **un difetto del circuito vero** trovato per strada: si riproduce, si scrive e si dice subito. Non si corregge qui, quei file li ha l'altro account;
- le altre trappole dello strumento sono in `docs/rtl-fpga/f2-exchange-prep/PASSAGGIO.md` §5.

**Da leggere e riusare:** il ramo `claude/extra-exchange-formal` (non unito, provato sul commit 48655716) ha le prove matematiche dei moduli dello scambio e di tre del core. Per "cambia solo i tempi" e "non cambia niente" si mette il guasto in quelle prove. Se passano è un argomento forte, dentro le ipotesi e le misure piccole scritte lì; da solo non basta per le misure vere. Si copia nella cartella nuova, non si unisce il ramo. Nessuno dei 106 compare lì per nome: il lavoro non è già fatto.

**Macchine GitHub: nessuna per partire.** Un guasto con un programma scelto costa da mezzo minuto a qualche minuto. Le corse lunghe finali si fanno nel container, a parti; se il coordinatore ha macchine libere, al massimo 4.

## 2. Programma host per i programmi con la corsia
**Perché adesso.** Il circuito della corsia è su `claude/agenti` e provato. L'unico caricatore che lo conosce è in Python (`lab/rtl-fpga/lane-circuit/loader5.py`); su una FPGA vera serve quello in C. Lo aspettano la sintesi grande e le prove sulla FPGA (`L2` e `T2` nella tabella di marcia).

**Che cosa si fa:**
- `runtime-host/`: accetta `isa` 5; legge il terzo file, `.fnxc.bin`, e ne controlla l'impronta; accetta i registri della corsia (il core numero NX · NY, posti 0-4.095) nella mappa dei nomi, nelle letture, nel deposito e nelle fotografie;
- `host-v4/`: i 13 controlli K1-K13 del contratto (`docs/rtl-fpga/corsia-v4/CORSIA-v4.md` §9) in `check.c`; le parole della corsia e il registro 21 in `image.c`; la mappa in `fnx_v4_map.h`; la macchina di prova `model.cpp`;
- **un programma senza corsia su una macchina con la corsia:** le otto lunghezze si scrivono sempre, a zero. Altrimenti la corsia va avanti con il programma di prima, e nessuno vede un errore (lo dice `loader5.py`);
- **un programma con la corsia su una macchina senza:** rifiutato, con un testo chiaro, prima di scrivere una sola parola.

**Il formato delle istruzioni ricche (`isa` 6) resta fuori.** Il circuito non c'è, quindi il caricatore non si potrebbe provare dove conta, e quando il circuito sarà fatto il formato può ancora cambiare. Oggi è rifiutato e deve restarlo. Restano rifiutate anche le memorie già piene (`isa` 104 e 105): sono il lavoro `HM` della tabella di marcia.

**Scrive solo in:**
- `lab/rtl-fpga/host-v4/` e `lab/rtl-fpga/runtime-host/`;
- `lab/rtl-fpga/host-lane/` e `docs/rtl-fpga/host-lane/`, nuove: prova con lr10, piano, risultati, rapporti;
- `.github/workflows/host-lane.yml`, solo se servono macchine;
- `lab/rtl-fpga/memory-images/ported/paths.txt`: solo righe nuove, per i file di questo lavoro che `opening.py --scan` chiede;
- `docs/rtl-fpga/host-v4/RISULTATI.md` e `docs/rtl-fpga/runtime-host/`: solo le frasi e i numeri che questo lavoro supera, nello stesso commit.

**`runtime-host/` non era nella richiesta.** È la metà di sopra dello stesso programma: senza, la corsia non passa. Non è fra le cartelle vietate e nessun ramo la tocca.

**Prove che lo chiudono:**
1. **parola per parola:** le scritture in C uguali a quelle di `loader5.py`, con programmi di `genera_v5.py` e di `multi-fpga/`, da 1 a 8 FPGA, con la corsia in tutte, in alcune o in nessuna; almeno 1.000 buoni e 3.000 rotti apposta, stessi sì e stessi no. Dove i due rispondono diverso, l'elenco con il motivo;
2. **niente di cambiato per chi non ha la corsia:** su una macchina senza corsia le parole scritte sono identiche a quelle di oggi, e tutte le prove che ci sono passano (`run_tests.py` di `runtime-host`, e `loader.py`, `runs.py`, `cl.py`, `reset.py`, `pico.py`, `map.py`, `credits.py` di `host-v4`);
3. sequenze a caso sul modello con la corsia: corse, letture, scritture, depositi e fotografie anche dei registri della corsia;
4. **la CL intera con la corsia accesa** (come fa `lab/rtl-fpga/lane-circuit/cl5.py`), solo dalle porte della shell, 1-3 FPGA; e, senza `reset` dimenticati, un programma con la corsia, poi uno senza, poi ancora uno con;
5. ogni numero nuovo della mappa provato sul circuito e cambiato apposta (`map.py`, `map.py --change`);
6. **lr10 con la corsia caricato dal programma host in C**, 8 FPGA, sulla macchina di prova `model.cpp`: almeno 10.000 cicli dal reset, uscite uguali a ogni ciclo a quelle dell'esecutore del compilatore (`lab/rtl-fpga/multi-fpga/fast_multi.py`, o `run_v4.cpp` se è già su `claude/agenti`), registri e memorie uguali alla fine;
7. guasti messi apposta nel codice nuovo, uno per ogni controllo K e per ogni scrittura nuova: tutti visti. Quelli di prima si applicano ancora e restano visti;
8. ASan e UBSan, 0 errori;
9. le prove di altri che usano questi file, prima e dopo, **sugli alberi giusti**. Quello di serie di `memory-images/build_tree.py` è il commit c63cefc3 e non contiene queste modifiche: passerebbe sempre. Prima il commit, poi due alberi con `memory-images/build_tree.py CARTELLA --at COMMIT --front --only 7`, uno al commit di partenza e uno a quello finito; in quello finito si controlla che `program.c` accetti `isa` 5. Su tutti e due, stesso esito e nessun errore nuovo:
   - `memory-images/proofs/host.py`, `stops.py`, `host_faults.py`; `big-memories/proofs/outside.py`, `faults.py`. Le cartelle di lavoro si fanno come dicono `docs/rtl-fpga/memory-images/PASSAGGIO.md` §3 e `lab/rtl-fpga/big-memories/README.md`;
   - `owners_faults.py` solo con `DEST=/home/claude/strumenti SCRATCH=CARTELLA_NUOVA big-memories/github/run.sh "graft host-faults K/N"`, per tutte le parti K. Si lancia da un checkout del repository con tutta la storia e con il commit già fatto, **non** dai due alberi: prende da solo `HEAD` e lo confronta con il commit fisso df25dcc4. Per il "prima", un worktree al commit di partenza. Lanciato da solo dopo un commit non guarda le righe nuove;
   - `memory-images/proofs/opening.py --scan --more ported/paths.txt` **oggi fallisce già** (13 righe mancanti su quell'albero, di altri lavori). Alla fine non ne deve mancare nessuna per `host-v4/`, `runtime-host/` e `host-lane/`;
10. gstack e revisore esterno puliti.

**Trappole:**
- **la funzione `program` di `fnx_backend.h` non cambia forma.** Il file della corsia passa da un campo nuovo in fondo alla struttura, facoltativo: così chi la usa già non si rompe. Un backend che non lo ha rifiuta `isa` 5;
- alcune prove dei guasti cercano una riga del sorgente che deve comparire una volta sola, e `runtime-host/tests/fault-choices.txt` riconosce le righe di `program.c` dall'impronta: si guardano prima di cambiare una riga che c'è già;
- `small-cl` ha una sua copia di `aws.c`, `aws.h` e `fnx_v4_map.h`, con le impronte: non si aggiorna da qui;
- `loader5.py`, `cl5.py` e il circuito si leggono e basta. Per la CL con la corsia si scrive un `fnx4_sizes.vh` fuori dal repository, come fa `cl5.py`;
- la corsia conta come un core in più nella raccolta (un `XSEND` vale s + L) e allunga la pausa minima: l'avviso "può fermarsi" e l'attesa vanno rifatti con quella;
- quando il lavoro del clock arriva su `claude/agenti` cambia il ponte della CL: si rifanno `map.py` e un gruppo di `cl.py`;
- lr10 non ha licenza: chip, programmi e registrazioni restano fuori dal repository e dai log. Una compilazione alla volta: 8 GB, circa 37 minuti.

**Macchine GitHub: nessuna per partire.** Le prove 1, 2, 3, 6 e 8 stanno nel container. Per la 4, la 5 e la 7, alla fine, aiutano fino a 4 macchine, se il coordinatore le ha; altrimenti container, a parti.

## 3. Istruzioni più ricche: il circuito può partire?
**No.** Cambia `fnx4_core.sv`, che oggi sta cambiando il ramo del clock (`2mzare`, lo stesso file, con gli stessi stadi). Si riguarda quando quel lavoro è su `claude/agenti`; poi serve il sì di Mirco, perché non era nell'incarico. Il programma host per quel formato va con lui.

## 4. Macchine GitHub e ordine
Alle 19:45 UTC del nostro account: `small-cl` 4 macchine in uso e 91 lavori in coda, traduttore 3 e 18. Siamo a 7 su 8, più quelle dell'altro account e la sua coda. Per questo i due lavori partono con zero.
**I thread si aprono solo dopo che questo foglio è su `claude/agenti`.**
**Ordine, se se ne può aprire uno solo: prima il 2.** È sulla strada della sintesi grande. Il lavoro 1 rende più sicura la prova sulla FPGA vera, che aspetta comunque un sì di Mirco alla spesa. I due non hanno file in comune.

## 5. Testi di incarico pronti

> **1.** Scopri quali dei 106 guasti dello scambio che la prova per la FPGA vera non vede possono fare danni con altri programmi, e aggiungi prove che li vedano. Prima la classe di ognuno, con una corsa e non con una lettura; poi le prove, cominciando dai valori sbagliati in silenzio; poi l'elenco motivato di quello che resta. Repository Mircoguidetti/fenvix: passa subito al ramo `claude/agenti` (quello di partenza è vecchio) e leggi `CLAUDE.md` e il paragrafo 1 di `docs/rtl-fpga/lavori-lanciabili/CONTROLLO-26-12-scambio-host.md`, che contiene file permessi, regola, trappole e prove di chiusura; poi `docs/rtl-fpga/f2-exchange-prep/PASSAGGIO.md` e `docs/rtl-fpga/f2-exchange-prep/RISULTATI.md`, `lab/rtl-fpga/f2-exchange-prep/tests/not_shown.txt` e `lab/rtl-fpga/f2-exchange-prep/tests/circuit_faults.py`. Scrivi solo in `lab/rtl-fpga/exchange-hidden-faults/` e `docs/rtl-fpga/exchange-hidden-faults/`, cartelle nuove. Non toccare `fnx4_core.sv`, `fnx4_macchina.sv` e le cartelle `clock-250`, `lane-circuit`, `lr10-v4-run`, `more-splits`: li usa l'altro account. Primo comando: `bash lab/rtl-fpga/installa.sh`. Non rifare i 199 guasti già visti e non aspettare la corsa di small-cl. Zero macchine GitHub per partire. Codice e commit in inglese, documenti e messaggi in italiano semplice. Prima un piano breve, rivisto, poi il codice. Salva spesso: push normali sul tuo ramo, dopo un controllo del diff; su `claude/agenti` solo a lavoro finito e revisionato, con git pull prima. Niente spese, niente cancellazioni, mai `--force`, nessun messaggio agli altri thread. Ogni passo passa da gstack e revisore esterno, finché è pulito. Chiudi con `RISULTATI.md`: prima la risposta, che cosa è verificato e che cosa no, e i limiti.

> **2.** Fai accettare al programma host i programmi con la corsia (formato 5), che oggi rifiuta, senza cambiare niente per quelli senza corsia, e carica lr10 con la corsia attraverso il caricatore vero, in simulazione. Repository Mircoguidetti/fenvix: passa subito al ramo `claude/agenti` (quello di partenza è vecchio) e leggi `CLAUDE.md` e il paragrafo 2 di `docs/rtl-fpga/lavori-lanciabili/CONTROLLO-26-12-scambio-host.md`, che contiene file permessi, trappole e prove di chiusura; poi `docs/rtl-fpga/corsia-v4/CORSIA-v4.md` (§6-§9), `docs/rtl-fpga/host-v4/RISULTATI.md`, `lab/rtl-fpga/host-v4/README.md`, `lab/rtl-fpga/runtime-host/README.md`, `docs/rtl-fpga/lane-circuit/RISULTATI.md` e `lab/rtl-fpga/lane-circuit/loader5.py`, che è il riferimento parola per parola. Scrivi solo in `lab/rtl-fpga/host-v4/`, `lab/rtl-fpga/runtime-host/`, e nelle cartelle nuove `lab/rtl-fpga/host-lane/` e `docs/rtl-fpga/host-lane/`; un workflow nuovo solo se servono macchine; più le poche righe di `lab/rtl-fpga/memory-images/ported/paths.txt`, `docs/rtl-fpga/host-v4/RISULTATI.md` e `docs/rtl-fpga/runtime-host/` dette nel foglio. Non toccare `fnx4_core.sv`, `fnx4_macchina.sv` e le cartelle `clock-250`, `lane-circuit`, `lr10-v4-run`, `more-splits`: li usa l'altro account. Le istruzioni più ricche (formato 6) e le memorie già piene restano rifiutate. Primo comando: `bash lab/rtl-fpga/installa.sh`. Zero macchine GitHub per partire. Il chip lr10 e i suoi programmi non hanno licenza: mai nel repository o nei log. Codice e commit in inglese, documenti e messaggi in italiano semplice. Prima un piano breve, rivisto, poi il codice. Salva spesso: push normali sul tuo ramo, dopo un controllo del diff; su `claude/agenti` solo a lavoro finito e revisionato, con git pull prima. Niente spese, niente cancellazioni, mai `--force`, nessun messaggio agli altri thread. Ogni passo passa da gstack e revisore esterno, finché è pulito. Chiudi con `RISULTATI.md`: prima la risposta, che cosa è verificato e che cosa no, e i limiti.

## Revisione
| Giro | Chi | Critici / alti / medi / bassi |
| --- | --- | --- |
| 1 | gstack `plan-eng-review` (`gstack/37-plan-eng-review-26-12-scambio-host.md`) | 0 / 0 / 0 / 0 aperti: 7 punti decisi, dentro il foglio |
| 1 | revisore esterno nuovo (`gstack/38-revisore-esterno-26-12-scambio-host.md`) | **non pulito**: 0 / 1 / 1 / 3. I due sì reggono. L'alto: la prova 9 del lavoro 2 in parte non poteva passare e in parte passava senza guardare le modifiche. Corretti tutti |
| 2 | revisore esterno nuovo, sulle correzioni | **pulito**: 0 / 0 / 0 / 1. Il basso, un comando che si fermava con un errore, corretto con le parole del revisore |
