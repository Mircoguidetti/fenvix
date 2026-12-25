# Memorie riempite da file: chi le innesta, quando e che cosa si sblocca (25/12/2026, 06:15 in Italia)

**Le modifiche 1-6 non si innestano oggi. Le prepara subito un thread solo e le porta in due volte, quando gli altri hanno chiuso.** Entrano tutte senza conflitti nel ramo comune, ma le ho provate anche sui lavori in corso e ne fermerebbero tre.

**Le tre risposte:**
1. **Chi:** un thread solo, quello che le ha scritte, "Accettare le memorie riempite da file". Comincia adesso, nella sua copia. Nel ramo comune entrano così:
   - **1, 2 e 3** quando il compilatore ha chiuso i lotti. L'altra condizione, K1, è già a posto: ha chiuso stamattina;
   - **4, 5 e 6** quando hanno chiuso UVM G4, il programma che comanda le FPGA e l'innesto dell'orologio;
   - **7** per ultima.
2. **Il traduttore:** non deve fare niente e **non gli si scrive niente**. La modifica 1 non tocca i suoi file. La 7 entra quando il suo lavoro è chiuso e salvato.
3. **Che cosa si sblocca:** un lavoro nuovo può partire adesso, a 0 €: **le memorie più grandi di 64 KiB**, in copia. OpenTitan e i chip dal 26 in poi aspettano ancora.

Parole usate: **innesto** è portare nei file veri una modifica già provata in copia; **ramo comune** è `claude/agenti`; **impronta** è un codice che cambia se il file cambia; **lotti** sono i gruppi di invii del compilatore v4; **K1** è il secondo lavoro sulla memoria della FPGA; **immagine** è il contenuto iniziale di una memoria.

## Cosa ha verificato / cosa NON ha verificato
- **MISURATO qui, in una copia** (`lab/rtl-fpga/lavori-lanciabili/graft_check.sh`, risultati in `lab/rtl-fpga/lavori-lanciabili/graft_check.txt`): le modifiche messe una dopo l'altra sul ramo comune, unite ai cinque rami con lavori in corso, con le prove veloci del programma che comanda le FPGA. In più le prove di `lab/rtl-fpga/f2-exchange-prep/` che fanno girare i programmi: passano anche con tutte e sei.
- **Verificato leggendo:** a che punto sono i thread (liste dalle 04:56 in poi, senza scrivere a nessuno); chi tiene le impronte dei file da cambiare; dove il compilatore rifiuta le memorie grandi.
- **NON verificato:** le durate; se il compilatore cambierà ancora i suoi file dopo il giro 21; se i lavori nuovi sul formato v4 (A3) toccheranno i file della modifica 5; le prove di G4 con le modifiche 2 e 3, che cambiano compilatore e modelli che G4 usa; quanto rallenta un chip con una memoria divisa.

## Che cosa succede se si innesta oggi
| Modifica | Entra nel ramo comune? | Che cosa ferma |
| --- | --- | --- |
| 1 contratti e lettori | sì | niente di trovato |
| 2 compilatore | sì | **il thread del compilatore:** quattro suoi file vanno in conflitto (`compila4.py`, `fronte.py`, `coverage_check.py`, `mutants.txt`) |
| 3 modelli | sì | **le prove dello scambio:** controllano le impronte di 4 di questi file e si fermano al primo passo |
| 4 UVM | sì | niente di trovato, ma cambia il guscio mentre G4 lo sta provando, e **le prove di G4 non le ho rifatte** |
| 5 core v4 e corsia | sì | le prove dello scambio (altri 5 file) e **il programma che comanda le FPGA:** il suo caricatore accetta programmi che il nostro ora rifiuta, 46 differenze |
| 6 host | sì | il programma che comanda le FPGA: tutte le 1.000 sequenze a caso si fermano. E l'impronta di `docs/rtl-fpga/contratti/CL.md` nelle prove dello scambio |
| 7 traduttore | no | va riportata a mano |

Con **le sole 1, 2 e 3** il programma che comanda le FPGA passa tutte e due le prove, e l'orologio si unisce senza conflitti. Restano da sistemare i quattro file del compilatore e l'elenco delle impronte dello scambio. Per questo le divido lì.

## Perché un thread solo
- La consegna le dà a sei padroni. Tre di quei lavori sono chiusi (corsia, compilatore della corsia, formato v4) e nessuno li ha in mano. Gli altri padroni stanno lavorando ad altro, e ognuno dovrebbe fermarsi.
- L'ordine conta: la 2 vuole la 1, la 4 vuole la 2 e la 3. Sei thread in fila si aspettano a vicenda.
- Due elenchi di impronte (`lab/rtl-fpga/cl-v4-exchange/sources.txt` e `lab/rtl-fpga/lane-compiler/sources.txt`) si riscrivono dopo aver rifatto le prove. Con una mano sola si fa due volte, non sei.
- Chi le ha scritte ha già tutte le prove, ed è fermo.

**Cambia la proposta di ieri** (`CONTROLLO-24-12-memorie.md`): lì la 1 e la 7 erano del thread del traduttore. Deciso da Claude, da rivedere.

## 1. PUÒ PARTIRE: preparare l'innesto adesso, portarlo in due volte
**Scrive subito solo in:** `lab/rtl-fpga/memory-images/` e `docs/rtl-fpga/memory-images/`, e nel ramo del suo thread; `.github/workflows/memory-images.yml` se serve. I file degli altri li cambia sul ramo comune solo ai cancelli qui sotto.

**Adesso, nella sua copia:**
- parte dal ramo comune (62112e95 o dopo, con K1 dentro) unito al ramo del compilatore (commit 33cb4d88);
- riporta a mano la modifica 2 sul compilatore con i lotti. Nel frattempo quel codice può cambiare: alla fine si rifà sul commit che è entrato davvero;
- le modifiche riportate vanno in una cartella nuova, `lab/rtl-fpga/memory-images/ported/`. **`patches/` non si cambia:** `build_tree.py` la usa sui commit vecchi, e serve ai cancelli;
- prepara, per il programma che comanda le FPGA, le correzioni di `lab/rtl-fpga/host-v4/` che servono con la 5 e la 6: il caricatore in C con la regola di `loadable`, i programmi con immagini rifiutati, gli strumenti delle prove;
- rifà le sue prove su quell'albero. **`prefixes.py` oggi non lo guarda:** ricostruisce sempre tutto dal vecchio commit c63cefc3. Va cambiato perché prenda l'albero innestato, se no passa anche con la modifica 2 riportata male. Guasto apposta: un errore nella 2 riportata, e la prova deve fermarsi.

**I cancelli.** Ogni volta si parte dal ramo comune di quel momento.
| Innesto | Si fa quando sul ramo comune ci sono | Che cosa deve passare |
| --- | --- | --- |
| **A: 1, 2, 3 insieme** | i lotti del compilatore, chiusi (K1 c'è già). **E nessun altro sta innestando in quel momento**, né l'orologio (E3) né la forma con meno Block RAM (`CONTROLLO-25-12-k1-sintesi.md`): lo conferma il coordinatore | prove del compilatore, compresi i lotti e `coverage_check.py mutants` sulle righe cambiate; `rom_values.py` e `stops.py ALBERO BASE WORK --graft 3`, con la cartella WORK preparata prima dall'albero intero, cioè `build_tree.py` senza `--at`: `prove_circuits.py`, `uvm.py` con 1 e con 2, `lane.py`, `stops.py` intero; la tappa 3 di `prefixes.py`, **sull'albero innestato**; prove dello scambio, poi il nuovo elenco di impronte; prove della corsia, poi il suo elenco |
| **B: 4, 5, 6 insieme, con le correzioni di `host-v4`** | UVM G4, il programma che comanda le FPGA e l'innesto dell'orologio, tutti e tre chiusi | `uvm.py`, `lane.py`, `host.py`, dopo `prove_circuits.py` che prepara la loro cartella; le tappe 4, 5 e 6, sull'albero innestato; **tutte le prove di `host-v4`**; di nuovo scambio e corsia con i loro elenchi |
| **C: 7** | il traduttore chiuso: lettura pulita, corsa intera a zero, esame ChiBench, chip interi, tutto salvato. E gli innesti A e B | la 7 riportata sul codice finale; tutti i suoi casi noti prima e dopo, senza file di memoria: 0 diversi; `opening.py`; una corsa |

**Prove che lo chiudono, a ogni innesto:**
0. **la più importante: `prove_circuits.py` sull'albero innestato, 0 sbagliati.** È l'unica che guarda davvero la modifica 2 riportata a mano. Il revisore ha messo tre errori nel compilatore, e `rom_values.py` e `stops.py --graft 3` li hanno lasciati passare tutti e tre; lei li ha visti. Le serve il traduttore: si fanno **due copie estratte** dall'albero innestato e da quello di confronto, ci si mette il traduttore del commit 30076969, e in quella innestata anche la modifica 7, che lì entra. Il traduttore va solo nelle copie, **mai nel commit dell'innesto**. Guasti apposta, tutti e tre da vedere: tenuta solo la prima immagine; valore iniziale della lettura anticipata tagliato a 8 bit; compilatore che si ferma con parole più larghe di 16 bit. Due strade del compilatore con i lotti `prove_circuits.py` non le tocca: si aggiungono circuiti con immagine compilati con `--exchange` maggiore di zero, compreso il secondo tentativo, e con la seconda divisione fra FPGA, in memoria e su disco.
   **Questa forma vale per A e B. All'innesto C** non si sostituisce nessun traduttore, se no la 7 riportata non la prova nessuno: `prove_circuits.py` con tutti i 40 circuiti gira sull'albero innestato vero, `opening.py` usa la sua cartella, e si devono vedere i due guasti del traduttore che sono già in `faults.py` ("range of the call" e "`if` around the call");
1. le prove della tabella, sul ramo comune già unito e non sulla preparazione;
2. chi lavora senza immagini non vede differenze: `same.py`, byte per byte. **Lanciato così com'è sul ramo comune passa sempre**, anche con il compilatore rotto: il traduttore che c'è lì si chiama in un altro modo, si ferma uguale nei due alberi e i compilatori non partono (provato dal revisore). Quindi, fino all'innesto C:
   - si usano le due copie della prova 0, con il traduttore del commit 30076969 in tutte e due;
   - l'albero di confronto è il ramo comune un attimo prima dell'innesto, lotti compresi, e non `build_tree.py --base`;
   - Python deve avere `kahypar`, se no si ferma tutto uguale;
   - i circuiti "uguali" devono essere più di zero per il v4 con 1 FPGA, con 2 FPGA e per la corsia;
   - guasto apposta: il compilatore che si ferma sempre, e la prova deve fallire. Lo stesso vale per `prefixes.py`, che la usa;
3. le impronte si riscrivono **solo dopo** che le prove sono passate con i file nuovi, mai per farle passare. Guasto apposta: un file cambiato dopo, e il controllo deve fermarsi;
4. ogni ramo con un lavoro in corso si unisce al risultato in una copia, **e lì si fanno girare le sue prove brevi**: per A almeno `loader.py` e `runs.py` di `host-v4` e un caso di `lab/rtl-fpga/g4/prova_g4.sh`. Unirsi non basta: con le modifiche 1-5 `host-v4` si unisce, e il suo caricatore dà 46 differenze. Un conflitto nuovo o una prova rotta ferma l'innesto. Si usa `graft_check.sh`, con i commit di quel giorno in `COMMON`, `HOST` e `BRANCHES` le modifiche riportate in `PATCHES`, e `APPLY` e `STEPS` secondo il cancello: A `APPLY="1 2 3" STEPS="0 3"`, B `APPLY="4 5 6" STEPS="6"`, C `APPLY="7" STEPS="7"`. Se una modifica non entra, un passo o un commit manca, o una prova si rompe, finisce con errore;
5. gstack e revisore esterno puliti. L'innesto entra tutto in un solo push, mai a metà. Se il `git pull` prima del push porta cambi sotto `lab/rtl-fpga/` o `docs/rtl-fpga/`, anche senza conflitti, si rifanno prima le prove 0, 2 e 4.

**Trappole:**
- **"entra senza conflitti" non vuol dire "funziona":** è l'errore che questa pagina evita. La prova è far girare i lavori degli altri;
- il compilatore comincia il formato v4 (A3) dopo i lotti, e cambierà gli stessi file. **Quindi l'innesto A va prima di A3.** Se un giorno dopo la chiusura dei lotti A non è pronto, A3 parte lo stesso e la modifica 2 si riporta dopo;
- l'orologio (E3) si innesta in questi giorni, accanto ad A. Cambiano tutti e due `lab/rtl-fpga/cl-v4-exchange/sources.txt`. **E3 ha la precedenza**, perché lo aspetta la sintesi. Chi arriva secondo riscrive l'elenco con `make_rtl.py` e rifà quelle prove;
- `lane-compiler/sources.txt` è già indietro oggi: `lab/rtl-fpga/compilatore-v4/prove.py` è cambiato dopo quelle prove;
- se A3 deve cambiare un file della modifica 5, prima entra la 5;
- il sì di Mirco per innestare il traduttore nuovo in `converti.py` è un'altra cosa e resta com'è.

**Fretta:** la preparazione è alta, perché l'innesto A deve entrare fra i lotti e A3. Il resto è media.

## 2. PUÒ PARTIRE: le memorie più grandi di 64 KiB, in copia
**Perché adesso.** In tabella di marcia aspetta le memorie da file in copia, che ora ci sono, e il formato v4 (A3). Ma del formato v4 non usa niente: la memoria si divide in pezzi **prima** del compilatore, dentro il circuito, e ogni pezzo sta in un core. Il rifiuto di oggi, sopra 32.768 parole, è in due file di `lab/rtl-fpga/fase2/compilatore/`: `legalizza.py`, e `in_fila.py` per la compilazione su un core solo. `lab/rtl-fpga/compilatore-v4/prove.py` ha una prova che se lo aspetta. Se ne costruisce la copia adesso; l'innesto nei file veri aspetta, come per le memorie da file.

**Obiettivo:** un circuito con una memoria più grande di 64 KiB, con o senza immagine, dà gli stessi valori di Verilator con 1 e con 2 FPGA. Serve a OpenTitan (1 MiB di flash, 128 KiB di SRAM) e ai chip grandi.

**Legge, senza cambiarli:** al commit 62112e95 tutto il ramo comune; l'albero con le modifiche si costruisce con `lab/rtl-fpga/memory-images/build_tree.py CARTELLA`, **senza `--at`**: così usa i commit su cui le modifiche sono provate. Con `--at 62112e95` si ferma, perché la 7 lì non entra.

**Scrive solo in:** `lab/rtl-fpga/big-memories/` e `docs/rtl-fpga/big-memories/`, cartelle nuove, più `.github/workflows/big-memories.yml` se serve.

**Prove che lo chiudono:**
1. la prova già scritta nella tabella di marcia: una memoria da 131.072 × 76 bit con un'immagine, uguale a Verilator dal ciclo 0, con 1 e con 2 FPGA, leggendo e scrivendo ai due lati di ogni confine fra i pezzi;
2. circuiti piccoli, uno per forma: profondità che non è una potenza di 2, più letture e più scritture nello stesso ciclo, scritture a byte, indirizzo fuori dalla memoria, parola più larga di 16 bit, una memoria solo letta. Contro Verilator: 0 diversi, o fermi con un messaggio;
3. chi guarda il chip da fuori non se ne accorge: la memoria resta **una**, con il suo nome, per l'host, per UVM e per chi carica un'immagine o deposita un valore. Dove non si riesce, ci si ferma con un messaggio;
4. un secondo file senza ricompilare, come nelle memorie da file, con le stesse regole per le letture anticipate;
5. quanto rallenta il chip, misurato: divisione prima e dopo le letture anticipate, sullo stesso circuito;
6. circuiti senza memorie grandi: programmi uguali a prima, byte per byte;
7. guasti messi apposta, tutti visti: pezzo sbagliato, confine spostato di uno, immagine messa nel pezzo accanto, bit alto dell'indirizzo perso;
8. la consegna: modifiche divise per file, con la prova di ognuna, provate anche sui rami in corso come fa `graft_check.sh`. Non si applicano;
9. gstack e revisore esterno puliti.

**Trappole:**
- alzare solo il limite di `legalizza.py` fa perdere i bit alti dell'indirizzo **senza avviso**;
- il compilatore cambia ancora (lotti, innesto A, A3): la divisione sta in un file suo, con pochi agganci nei file degli altri;
- la velocità va rimisurata dopo A3: si scrive così.

**Fretta:** media. Serve ai chip 26-100 e a O2 di OpenTitan. In tabella: 3 giorni, 6 con intoppi (STIMATO).

## Che cosa aspetta ancora
| Lavoro | Che cosa aspetta |
| --- | --- |
| Compilatore, formato v4 (A3) | i lotti chiusi, poi l'innesto A, al massimo un giorno |
| Chip con `$readmemh` in un file, dal 26 in poi (C2) | l'innesto C, il traduttore nel convertitore vero (R2), le memorie grandi nei file veri, A3 |
| I primi 25 chip (C1) | il traduttore pulito (R1). Non risulta che l'innesto delle memorie li fermi |
| OpenTitan, traduzione intera (O1b) | il traduttore pulito, e che legga l'albero con meno memoria |
| OpenTitan, i due programmi (O2) | O1b, le memorie grandi, la lettura dell'esito. Per cominciare bastano le copie |
| Stampa e fine del test (D1) | il programma host e un altro sì di Mirco |

**A chi si scrive adesso:** solo ai due thread qui sotto. A compilatore, traduttore, UVM, orologio e programma che comanda le FPGA **niente**: nessuno di loro deve cambiare quello che sta facendo. Quando il compilatore chiude i lotti, il coordinatore sveglia il thread dell'innesto e fa partire A3 dopo l'innesto A. **Testo per quel giorno, dentro l'incarico di A3:** "Parti dal ramo comune dopo l'innesto A delle memorie da file. Se devi cambiare un file della modifica 5 (`lab/rtl-fpga/memory-images/patches/`), fermati e chiedi prima al coordinatore."

**Per la tabella di marcia:** MF è chiuso; BM non aspetta più A3 per la copia, solo per l'innesto; MJ si divide nei tre innesti A, B e C, con una mano sola invece di un padrone alla volta. La aggiorna il suo thread, se il coordinatore glielo dice.

## Testi di incarico pronti
> **1.** (per il thread "Accettare le memorie riempite da file") Le tue sette modifiche le innesti tu, in tre volte, e cominci adesso preparandole nella tua copia. Non innestare oggi: entrano senza conflitti, ma la 2 va in conflitto con il ramo del compilatore, la 3, la 5 e la 6 fermano le prove dello scambio, la 5 e la 6 quelle del programma che comanda le FPGA. Repository Mircoguidetti/fenvix: aggiorna il ramo `claude/agenti` e leggi `CLAUDE.md` e il paragrafo 1 di `docs/rtl-fpga/lavori-lanciabili/CONTROLLO-25-12-memorie.md`, con cancelli, prove e trappole; la prova sui rami in corso è `lab/rtl-fpga/lavori-lanciabili/graft_check.sh`, da lanciare con i commit di quel giorno. Prima di tutto sistema le prove che oggi passerebbero anche con un innesto rotto: `prefixes.py` ricostruisce l'albero vecchio, `same.py` sul ramo comune non arriva ai compilatori, e solo `prove_circuits.py` vede un errore nella 2 riportata a mano (prova 0). Per ora scrivi solo in `lab/rtl-fpga/memory-images/`, in `docs/rtl-fpga/memory-images/` e nel ramo del tuo thread. Quando la preparazione è pulita controlla il cancello A sul ramo comune: se manca qualcosa scrivi che cosa e fermati; se c'è tutto, chiedi al coordinatore se qualcun altro sta innestando (l'orologio, o la forma con meno Block RAM), e innesta 1, 2 e 3 dopo la sua risposta. Lo stesso per B e C. Strumenti: `bash lab/rtl-fpga/installa.sh`, poi `numpy==2.2.6` nello stesso Python, e `make` in `lab/rtl-fpga/runtime-host` di ogni albero prima di `stops.py`. Per le prove lunghe vale la regola 4 di Mirco del 24/12 (istruzioni del progetto), che prevale su quello che `CLAUDE.md` dice di GitHub Actions: se fa finire prima una prova si usa, e per le macchine standard gratuite non serve un altro sì; mai macchine a pagamento, mai chiavi o dati privati nei log, al massimo 4 macchine insieme, `fetch-depth: 0`, lancio dal ramo del tuo thread, file `.github/workflows/memory-images.yml`. Niente spese, niente cancellazioni, nessun server acceso, nessun messaggio agli altri thread. gstack e revisore esterno a ogni innesto, fino a zero critici e alti. `git pull` prima del push, mai `--force`; se c'è un conflitto fuori dai file delle tue modifiche, fermati.

> **2.** Costruisci e prova, in copia, le memorie più grandi di 64 KiB divise fra più core del motore, con e senza immagine. Repository Mircoguidetti/fenvix: passa subito al ramo `claude/agenti` (quello di partenza è vecchio) e leggi `CLAUDE.md` e il paragrafo 2 di `docs/rtl-fpga/lavori-lanciabili/CONTROLLO-25-12-memorie.md`, che contiene obiettivo, file permessi, trappole e prove di chiusura; poi `docs/rtl-fpga/memory-images/PIANO.md`, `docs/rtl-fpga/memory-images/RISULTATI.md`, `lab/rtl-fpga/memory-images/README.md` e la riga delle memorie grandi in `docs/rtl-fpga/tabella-di-marcia/TABELLA-DI-MARCIA.md`. Scrivi solo in `lab/rtl-fpga/big-memories/` e `docs/rtl-fpga/big-memories/`, cartelle nuove. Prima il piano, con la forma scelta e quelle scartate, rivisto; poi il codice. Per le prove lunghe vale la regola 4 di Mirco del 24/12 (istruzioni del progetto), che prevale su quello che `CLAUDE.md` dice di GitHub Actions: se fa finire prima una prova si usa, e per le macchine standard gratuite non serve un altro sì; mai macchine a pagamento, mai chiavi o dati privati nei log, al massimo 4 macchine insieme, comincia nel container; il file è `.github/workflows/big-memories.yml`, nel checkout serve `fetch-depth: 0` e parte da un push che cambia un file apposta, sul ramo del tuo thread: sul ramo comune va solo il risultato pulito. Strumenti: `bash lab/rtl-fpga/installa.sh` per primo, e `numpy==2.2.6` nello stesso Python; `build_tree.py` vuole la storia intera del repository. Codice e commit in inglese, documenti per Mirco in italiano semplice. Niente spese, niente cancellazioni, nessun server acceso. Nessuna misura già fatta da rifare, nessun messaggio agli altri thread. gstack e revisore esterno a ogni passo, fino a zero critici e alti. `git pull` prima del push, mai `--force`; se c'è un conflitto fuori dai tuoi file, fermati.

## Revisione
| Giro | Chi | Critici / alti / medi / bassi |
| --- | --- | --- |
| 1 | gstack `plan-eng-review` (`gstack/19-plan-eng-review-innesto-memorie.md`) | 0 / 0 / 0 / 0 aperti |
| 2 | revisore esterno nuovo (`gstack/20-revisore-esterno-giro1-lr10-e-memorie.md`) | 0 / 1 / 2 / 3, corretti tutti |
| 3 | revisore esterno nuovo, solo le correzioni (`gstack/21-revisore-esterno-giri2-4-lr10-e-memorie.md`) | 0 / 1 / 1 / 1, corretti tutti |
| 4 | un altro revisore nuovo, solo le correzioni (stesso file) | 0 / 1 / 0 / 4, corretti tutti. Terza prova che passava con l'innesto rotto: **cambiato metodo**, tre guasti nel compilatore riportato che la prova 0 deve vedere |
| 5 | un altro revisore nuovo (stesso file) | 0 / 1 / 3 / 2, corretti tutti. L'alto: all'innesto C la prova 0 metteva il traduttore vecchio al posto di quello da provare |
| 6 | un altro revisore nuovo, solo le correzioni (stesso file) | 0 / 0 / 2 / 0, corretti. **Pulito** |
