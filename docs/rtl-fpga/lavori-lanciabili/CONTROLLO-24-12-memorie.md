# Memorie riempite da file: quando si parte e chi lo fa (24/12/2026, 22:11 in Italia)

> **Aggiornato il 25/12 alle 06:15:** il lavoro è finito. Per l'innesto (chi e quando) vale `CONTROLLO-25-12-memorie.md`: un thread solo, in tre volte.

**Sì, parte adesso, in un thread nuovo e a 0 €. L'innesto nei file veri si fa dopo, un pezzo per padrone. Il traduttore comincia ad accettare questi file per ultimo.**
Il lavoro si divide in due. La parte grande si costruisce e si prova in una cartella nuova, senza toccare i file di nessuno. La parte piccola è portare le modifiche nei file veri: arrivano già pronte e provate.

Parole usate: **immagine** è il file con il contenuto iniziale di una memoria (il programma nella ROM, per esempio); **contratto** (FNX-IR) è il formato con cui il traduttore passa il circuito al compilatore. Ce ne sono due: il traduttore scrive la versione 2, poi un passo la porta alla versione 0; **innesto** è portare le modifiche nei file veri.

Il sì di Mirco (24/12) vale solo per le memorie riempite da file. Stampa, fine del test e prove RISC-V restano ferme.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato, provato qui** (`lab/rtl-fpga/lavori-lanciabili/memory_check/run.sh`, risultati in `lab/rtl-fpga/lavori-lanciabili/memory_check/results.txt`): dove si fermano oggi i due traduttori, e un errore silenzioso più avanti nella catena. Traduttore nuovo al commit 30076969 del suo ramo.
- **Verificato leggendo il codice:** come Verilator 5.054 legge questi file; che il circuito permette già all'host di scrivere le memorie prima del via; chi usa i file da cambiare.
- **NON verificato:** la durata; quanti chip dei 300 usano ognuna delle forme; OpenTitan intero.

## Che cosa succede oggi
| Circuito provato | Traduttore nuovo | Convertitore di oggi |
| --- | --- | --- |
| memoria riempita con `$readmemh`, scritta o solo letta | si ferma con un messaggio | si ferma con un messaggio |
| contenuto iniziale messo da un ciclo, 32.768 bit | giusto, ma la memoria diventa 1.024 registri: 5.129 operazioni invece di 1 | si ferma |
| lo stesso, 131.072 bit | si ferma: "FNX-IR has no place for them" | si ferma |
| memoria che nessuno scrive, senza contenuto | giusto (vale sempre 0), ma la memoria **sparisce**: non si può più riempire da fuori | si ferma |

- **La buona notizia:** nessuno dei due sbaglia in silenzio, e **il circuito non va cambiato.** L'host sa già scrivere ogni parola di memoria a motore fermo (`docs/rtl-fpga/contratti/CL.md`, tabella degli spazi); oggi ci scrive 0.
- **Il pericolo vero è più avanti, e qui l'errore sarebbe silenzioso.** Con più FPGA il compilatore legge alcune memorie un ciclo prima (`lab/rtl-fpga/fase2/compilatore/anticipa.py`) e dà per scontato che partano da 0. MISURATO su un circuito piccolo: con un'immagine nella memoria il primo valore esce 0 invece di 68, senza nessun avviso. Compilato davvero: con 1 FPGA giusto, con 2 sbagliato. In più quattro passi ricreano le memorie e perderebbero il contenuto senza dirlo. Per questo non basta cambiare il traduttore.

## Perché diviso in due
| | Tutto adesso in un thread nuovo | Tutto al thread del traduttore, dopo | **Diviso** |
| --- | --- | --- | --- |
| Tocca file in uso | sì, cambiano ogni ora | no | no |
| Quando si comincia | subito | 30/12-04/01, quando il traduttore è pulito (STIMATO, tabella di marcia) | **subito** |
| Rischio | la revisione del traduttore ricomincia | un solo thread con troppi pezzi: compilatore e modello non sono suoi | l'innesto va riadattato a quello che nel frattempo è cambiato |

## PUÒ PARTIRE: le memorie riempite da file, provate da un capo all'altro in copia
- **Perché non tocca nessuno:** scrive solo in cartelle nuove. Il file del traduttore, il convertitore, il contratto, il compilatore e i modelli si leggono a un commit fissato; quelli da cambiare si copiano.
- **Obiettivo, in quest'ordine:**
  1. **la regola:** come viaggia il contenuto iniziale dal circuito al motore. Quattro vincoli: un programma vecchio che non conosce la novità si deve **fermare**, mai ignorarla; cambiare solo il programma non deve far rifare la compilazione; una memoria che nessuno scrive non deve sparire se va riempita da fuori; ogni valore calcolato dal contenuto prima della corsa (un registro riempito in un `initial` successivo, una lettura diventata costante, una memoria diventata registri, una lettura anticipata) **o si rifà quando cambia l'immagine, o il programma dichiara fissa quell'immagine e rifiuta di cambiarla**. Va anche scritto se l'immagine da fuori entra prima o dopo gli `initial`: Verilator dà risultati diversi. È una proposta per il contratto, non un cambio;
  2. **il lettore dei file** `$readmemh` e `$readmemb`, uguale a Verilator 5.054;
  3. **il traduttore, in copia:** accetta `$readmemh` e i contenuti iniziali non a zero, e li tiene come memoria;
  4. **il resto della catena, in copia:** lettori e interpreti delle versioni 0 e 2, il passo dalla 2 alla 0 (`abbassa.py`), `catene_mux.py`, letture anticipate, divisione in pezzi (`compila_fpga.py`), compilatore, e tutti i lettori del programma compilato: il modello in `lab/rtl-fpga/fase3/modello/`, quello che usa UVM (`lab/rtl-fpga/fase2/motore/` e `lab/rtl-fpga/fase2/modello/`) il lettore in C dell'host, `lab/rtl-fpga/runtime-host/src/program.c`, e quelli del core v4, `lab/rtl-fpga/isa-v4/modello_v4.py` e `lab/rtl-fpga/core-v4/modello/carica4.py`;
  5. **le due modalità:** file scritto nel circuito, e immagine data da fuori per nome della memoria. OpenTitan usa la seconda (`--meminit=rom,FILE`).
- **Legge, senza cambiarli:** al commit c63cefc3 `lab/rtl-fpga/fase1/`, `lab/rtl-fpga/n5-clock/`, `lab/rtl-fpga/fase2/`, `lab/rtl-fpga/fase3/`, `lab/rtl-fpga/compilatore-v4/`, `lab/rtl-fpga/quota-scambio/`, `lab/rtl-fpga/o8-memorie/`, `lab/rtl-fpga/runtime-host/`, `lab/rtl-fpga/isa-v4/`, `lab/rtl-fpga/core-v4/`, `lab/rtl-fpga/corsia-v4/`, `lab/rtl-fpga/corsia-calendario/`, `lab/rtl-fpga/corsia-lr10/`, `lab/rtl-fpga/luce-giro4/`, `lab/rtl-fpga/lane-compiler/`, `lab/rtl-fpga/g1-g2/`, `docs/rtl-fpga/corsia-v4/`, `docs/rtl-fpga/isa-v4/` e `docs/rtl-fpga/contratti/`; il traduttore, `lab/rtl-fpga/traduttore-radice/front/`, al commit 30076969 del ramo `claude/project-thread-onealv`.
- **Scrive solo in:** `lab/rtl-fpga/memory-images/` e `docs/rtl-fpga/memory-images/`, cartelle nuove, più `.github/workflows/memory-images.yml` se serve.
- **Prove che lo chiudono:**
  1. lettore contro Verilator su almeno 2.000 file a caso (esadecimali e binari, `@indirizzo`, commenti, `_`, intervalli, ordine al contrario, larghezze da 1 a 128 bit e oltre, file troppo lunghi o fuori misura): 0 diversi, e dove Verilator si ferma ci fermiamo;
  2. circuiti piccoli, uno per forma: memoria scritta, memoria solo letta, oltre 65.536 bit, due memorie, nome del file in un parametro, `if (FILE != "")`, dentro un `generate`, con intervallo, una memoria larga 40 bit con cifre diverse in ogni parola, più una lettura del contenuto dentro un `initial` successivo. Contro Verilator a ogni ciclo: 0 diversi, oppure fermi con un messaggio. Gli stessi circuiti, compilati con 1 e con 2 FPGA, uguali nel modello C++ dal ciclo 0. In più `romfree.sv` di `memory_check/`, una memoria mai scritta e senza contenuto nel sorgente, riempita da fuori per nome: resta una memoria ed è uguale a Verilator con la stessa immagine. Se il nome è sbagliato, o il compilatore ha tolto quella memoria perché non serve a nessuna uscita, ci si ferma;
  3. un chip vero: PicoRV32 con la sua memoria dentro, riempita con `$readmemh` dal firmware della fase 1. Uguale a Verilator fino alla fine del programma, nell'interprete e, compilato con 1 e con 2 FPGA, nel modello C++. La memoria si legge **senza un registro in mezzo**, e con 2 FPGA deve essere anticipata almeno una lettura **della memoria con l'immagine**, non solo dei registri della CPU. Registri, memorie e uscite si confrontano a ogni ciclo **dal ciclo 0** per almeno 1.000 cicli, poi le uscite e lo stato finale: con l'errore di oggi il programma finisce giusto lo stesso (visto dal revisore);
  4. lo stesso programma compilato, **con 1 e con 2 FPGA**, gira con due immagini diverse senza ricompilare: registri, memorie e uscite uguali a Verilator dal ciclo 0. Nelle due immagini deve essere **diversa la parola letta al ciclo 0** da una lettura anticipata: due firmware con lo stesso avvio non bastano. Vale anche per `rom_reg.sv`. Guasto da mettere apposta: il registro anticipato tiene il valore dell'immagine di prima, e la prova deve fallire. Lo stesso, con guasto, per altri due circuiti: `first = mem[0]` dopo `$readmemh` nello stesso `initial`, e una memoria mai scritta letta a un indirizzo costante. Con la seconda immagine sono uguali a Verilator rilanciato con quel file, oppure fermi con un messaggio;
  5. con `anticipa.py` di oggi devono **fallire** sia la prova 3 sia `rom_reg.sv` di `memory_check/` compilato con 2 FPGA (qui dà 0 invece di 68); con quello corretto passano tutti e due. Il guasto si mette anche da solo: `anticipa.py` che porta il contenuto ma con il registro anticipato che parte da 0. In `rom_reg.sv` deve uscire sbagliato **solo il primo valore** (0, 51, 34, 17): se escono tutti 0 si è perso il contenuto, che è un altro errore;
  6. chi non conosce la novità si ferma con un errore: i lettori di oggi delle versioni 0 e 2 (`fnx.leggi_testo`, `fnx2.leggi_testo`) davanti a un circuito con contenuti iniziali, e **ogni** lettore di oggi del programma compilato (`lab/rtl-fpga/fase3/modello/modello_rif.py`, `lab/rtl-fpga/fase2/motore/modello_rif.py`, `lab/rtl-fpga/runtime-host/src/program.c`, `lab/rtl-fpga/isa-v4/modello_v4.py`, `lab/rtl-fpga/corsia-v4/modello_v5.py`) davanti a un programma che vuole un'immagine. Oggi i primi tre ignorano in silenzio i campi che non conoscono. I primi quattro rifiutano però un numero `isa` che non è il loro (il quinto va provato): un numero nuovo per i programmi con immagini è la prima strada da provare (1, 2 e 4 sono in uso, il 5 è già della corsia). E al contrario: ogni caricatore, nuovo o già esistente, davanti a un programma compilato con i file di oggi (`rom_reg.sv`, 2 FPGA) e a un'immagine data per nome, si ferma. Guasto apposta: senza quel controllo il primo valore esce 0 invece di 68, e la prova deve fallire. Per la v4 con 2 FPGA, che nessun compilatore scrive ancora, si usa un programma di `lab/rtl-fpga/isa-v4/genera_v4.py` con letture anticipate e senza `derivati`: oggi 5 su 33 danno valori sbagliati senza avviso (misurato dal revisore);
  7. ogni passo che ricrea le memorie (`abbassa.py`, `catene_mux.py`, `anticipa.py`, `compila_fpga.py`, `lab/rtl-fpga/compilatore-v4/morti.py`) dà lo stesso contenuto prima e dopo; guasti messi apposta nei file nuovi, tutti visti; i circuiti senza immagini danno lo stesso risultato di prima;
  8. **la consegna per l'innesto:** una modifica per ogni padrone (tabella sotto), con i suoi circuiti di prova e l'esito atteso, senza applicarla. In più la **prova d'apertura**, un programma solo da lanciare prima dell'ultimo pezzo: cerca nel codice ogni strada che legge un circuito o scrive o esegue un programma, e scrive l'elenco: una strada senza prova è un errore. Su ognuna fa passare `rom_reg` con il contenuto nel sorgente e con l'immagine data per nome, da file e da oggetto in memoria, con 1 e con 2 FPGA, anche su un programma compilato prima dell'innesto. Ogni strada dà 68, 51, 34, 17 oppure si ferma con il messaggio previsto per le immagini; la strada del compilatore deve dare i valori giusti. La parte per nome si lancia già con il pezzo 3. Lanciata sui file di oggi deve fallire;
  9. gstack e revisore esterno puliti.
- **Trappole:**
  - che cosa fa Verilator con i file strani: file mancante, solo un avviso e va avanti; file corto, avviso soltanto se è data la fine e non ci sono `@`, se no niente; indirizzo fuori dalla memoria, si ferma; parole oltre la fine dell'intervallo, le scrive se stanno nella memoria; cifre `x` e `z`, un valore a caso o 0 secondo le opzioni di lancio. File mancante e cifre `x`/`z` non hanno una risposta giusta sola: ci fermiamo con un messaggio. File corto: passa, con un avviso nostro;
  - una parola più larga della memoria perde le cifre alte, senza errore (visto qui: `123` in 8 bit diventa `23`);
  - Verilator cerca il file dalla cartella in cui gira, noi da quella in cui si traduce: il percorso va scritto nel risultato, con l'impronta del file;
  - il compilatore ha due strade per gli stessi file: `percorsi.py` di `compilatore-v4/` li prende dalle cartelle vere. Le copie vanno messe prima, e si controlla quale file è stato caricato;
  - il modello C++ non ha una funzione che scrive una memoria: manca `fnxm_scrivi_m`, 3 righe, e manca in due modelli: `lab/rtl-fpga/fase3/modello/motore.cpp`, quello del compilatore, e `lab/rtl-fpga/fase2/modello/motore.cpp`, dove l'ha già chiesta UVM (`lab/rtl-fpga/g1-g2/RISULTATI.md`). Si aggiunge nelle copie di tutti e due;
  - se l'immagine cambia dopo la compilazione, anche i registri delle letture anticipate cambiano valore iniziale. `fnxrt_deposit` li rifà già dalla memoria (`docs/rtl-fpga/runtime-host/PROGETTO-runtime.md`), ma nessun compilatore scrive ancora i dati che gli servono;
  - un core tiene al più 64 KiB di memoria. Con il firmware della fase 1 servono 64 KiB esatti, perché la pila parte da `0x10000`: riempie un core intero e ci sta (provato dal revisore). Dividere le memorie più grandi (OpenTitan ha 1 MiB di flash) è un altro lavoro: tabella sotto;
  - il compilatore vuole anche `numpy==2.2.6`, che `installa.sh` non mette (`lab/rtl-fpga/lr10-program/README.md`).
- **Fretta:** media. Serve prima di R2 (05/01) e prima che comincino i chip 26-100 (14/01, STIMATO) e prima di O2 di OpenTitan. Durata 1-2 giorni, STIMATO senza una misura dietro.

## Chi fa l'innesto, e quando
Questa è la proposta di partenza. L'ordine definitivo lo consegna il lavoro (prova 8), con la sua revisione, prima che qualcuno tocchi un file vero.

**Due cancelli chiusi tolgono gli errori silenziosi a metà strada:**
- **immagine scritta nel circuito:** il traduttore apre per ultimo. Finché rifiuta `$readmemh` e i contenuti grandi, come oggi, nessun circuito così entra nella catena;
- **immagine data da fuori per nome:** il traduttore non la vede. La ferma chi la carica (modelli, UVM, host): la accetta solo se il programma dichiara di saperla ricevere e porta i dati per rifare i valori già calcolati. Se no, si ferma con un messaggio. Questo controllo entra **nello stesso commit** di `fnxm_scrivi_m` e di ogni caricatore. Vale anche per i due che esistono già e oggi accettano senza controllare: `deposita` in `lab/rtl-fpga/isa-v4/modello_v4.py` e `fnxrt_deposit` in `lab/rtl-fpga/runtime-host/src/state.c`. Il loro entra prima che un compilatore scriva programmi v4 con letture anticipate.

| Ordine | Pezzo | Chi e quando |
| --- | --- | --- |
| 1 | Contratti `docs/rtl-fpga/contratti/FNX-IR.md` (r. 28 e 134) e `docs/rtl-fpga/contratti/FNX-IR-v2.md`; lettori e interpreti in `fase1/fnxir/`; `n5-clock/fnxir2/` con `abbassa.py` | thread del traduttore, dentro R2 (05-08/01, STIMATO): prima UVM usa `fase1/` |
| 2 | Compilatore: letture anticipate, `catene_mux.py`, `compila_fpga.py`, `morti.py`, e chi scrive il programma e il suo numero `isa` (`compila.py`, `compila_fpga.py`, `lab/rtl-fpga/compilatore-v4/documento.py`, `lab/rtl-fpga/fase3/programmi/compila_v2.py`) | thread del compilatore, dopo l'1 |
| 3 | Modelli: `fnxm_scrivi_m` e caricatori, con il controllo del secondo cancello, in `fase3/modello/` e in `fase2/motore/` con `fase2/modello/` | thread del compilatore, insieme al 2 |
| 4 | Strada di UVM: `lab/rtl-fpga/g1-g2/programma.py`, `lab/rtl-fpga/g1-g2/genera.py` e `lab/rtl-fpga/g1-g2/nomi.cpp` (`fnxn_scrivi` su una memoria: resta fermo finché il programma non dichiara di accettare un'immagine) | thread di UVM, o chi fa R2 se UVM ha chiuso |
| 5 | Strada del core v4: `lab/rtl-fpga/lane-compiler/emit_v5.py`, `lab/rtl-fpga/core-v4/chip/chip4.py`, `isa-v4/modello_v4.py`, `core-v4/modello/carica4.py` (r. 311 scrive 0 ovunque) e `corsia-v4/modello_v5.py`; `docs/rtl-fpga/isa-v4/ISA-v4.md` r. 332 | chi fa il formato v4 nel compilatore (A3); se ha chiuso, chi fa il 2 e il 3 |
| 6 | Host: `runtime-host/`, `docs/rtl-fpga/contratti/ISA.md` r. 58 e `docs/rtl-fpga/contratti/CL.md` r. 115 ("memoria a 0" diventa "memoria con il suo contenuto iniziale") | chi fa il programma host (H1); se ha chiuso, chi fa il 5 |
| **7** | **Apertura:** prova d'apertura passata, poi `$readmemh` e contenuti iniziali nel traduttore nuovo, casi noti e una corsa | thread del traduttore |

- Una strada non ancora pronta può restare chiusa, ma deve **fermarsi** nella prova d'apertura: così un pezzo in ritardo non blocca gli altri.
- **Non si perdono giorni:** i chip 26-100 aspettano già R2 e A3.
- Dopo ogni pezzo che tocca un file di `lab/rtl-fpga/lane-compiler/sources.txt` le prove della corsia si rifanno.
- **L'esame ChiBench non cambia:** salta già i file con `$readmemh`, quindi il traduttore non deve aspettare questo lavoro per farlo.
- Per l'innesto del traduttore la sua consegna chiede ancora il sì di Mirco; la tabella di marcia propone di toglierlo. Vale quello che c'è scritto finché Mirco non risponde.
- Il convertitore di oggi (`converti.py`) **non si tocca:** lo usa UVM e verrà sostituito.

## Che cosa aspetta ancora
| Lavoro | Che cosa aspetta |
| --- | --- |
| O2 di OpenTitan | per cominciare bastano le copie di questo lavoro. Poi: il traduttore che legge l'albero con meno memoria, e **le memorie più grandi di 64 KiB divise fra più core: nella tabella di marcia non c'è un lavoro con questo nome**. Va aggiunto dal suo thread |
| Chip 26-100 (C2) | R2, l'apertura (pezzo 7) per i chip con `$readmemh`, A3, i 125 chip preparati (CP), e il resto di D1 se serve ai loro test |
| Stampa, fine del test, prove RISC-V (resto di D1, e D2) | un altro sì di Mirco, e il programma host (H1) |

In `lab/rtl-fpga/tabella-di-marcia/works.csv` D1 tiene insieme stampa, fine del test e memorie, e aspetta H1. Le memorie non aspettano H1: conviene dividere la riga. Lo fa il thread della tabella di marcia.

## Testo per il thread del traduttore
**Non adesso:** è a metà di una lettura e un pezzo nuovo la farebbe ricominciare. Quando comincia R2 (fino ad allora il traduttore continua a rifiutare `$readmemh`, ed è giusto così):

> Mirco ha detto sì il 24/12 alle memorie riempite da file. I pezzi 1 (dentro R2) e 7 (per ultimo) dell'innesto sono tuoi; le modifiche pronte, con le prove, sono in `docs/rtl-fpga/memory-images/` (se manca, il lavoro è ancora in corso). L'ordine e il perché sono in `docs/rtl-fpga/lavori-lanciabili/CONTROLLO-24-12-memorie.md`.

## Testo di incarico pronto
> Prepara e prova, in copia e senza spendere, le memorie riempite da file (`$readmemh`, `$readmemb` e immagini date da fuori) da un capo all'altro: traduttore, contratto, interprete, compilatore, modello. Mirco ha detto sì il 24/12 a riaprire solo questo: stampa, fine del test e prove RISC-V restano ferme. Repository Mircoguidetti/fenvix: passa subito al ramo `claude/agenti` (quello di partenza è vecchio) e leggi `CLAUDE.md` e `docs/rtl-fpga/lavori-lanciabili/CONTROLLO-24-12-memorie.md`, che contiene obiettivo, trappole e prove di chiusura; poi `docs/rtl-fpga/contratti/FNX-IR.md`, `docs/rtl-fpga/contratti/FNX-IR-v2.md`, `lab/rtl-fpga/fase2/compilatore/anticipa.py` e `lab/rtl-fpga/compilatore-v4/LEGGIMI.md`. Leggi al commit c63cefc3, senza cambiarli, `lab/rtl-fpga/fase1/`, `lab/rtl-fpga/n5-clock/`, `lab/rtl-fpga/fase2/`, `lab/rtl-fpga/fase3/`, `lab/rtl-fpga/compilatore-v4/`, `lab/rtl-fpga/quota-scambio/`, `lab/rtl-fpga/o8-memorie/`, `lab/rtl-fpga/runtime-host/`, `lab/rtl-fpga/isa-v4/`, `lab/rtl-fpga/core-v4/`, `lab/rtl-fpga/corsia-v4/`, `lab/rtl-fpga/corsia-calendario/`, `lab/rtl-fpga/corsia-lr10/`, `lab/rtl-fpga/luce-giro4/`, `lab/rtl-fpga/lane-compiler/`, `lab/rtl-fpga/g1-g2/`, `docs/rtl-fpga/corsia-v4/`, `docs/rtl-fpga/isa-v4/` e `docs/rtl-fpga/contratti/`; il traduttore (`lab/rtl-fpga/traduttore-radice/front/`) al commit 30076969 del ramo `claude/project-thread-onealv`: li usano altri thread e il traduttore cambia ogni ora. I file da cambiare si copiano nella tua cartella, e le modifiche per i file veri si consegnano pronte, una per padrone, senza applicarle. Scrivi solo in `lab/rtl-fpga/memory-images/` e `docs/rtl-fpga/memory-images/`, più il file nuovo `.github/workflows/memory-images.yml` se usi GitHub Actions. Lì vale la regola 4 di Mirco del 24/12 (istruzioni del progetto), che prevale su quello che `CLAUDE.md` dice di GitHub Actions: se fa finire prima una prova si usa, e per le macchine standard gratuite non serve un altro sì; mai macchine a pagamento, mai chiavi o dati privati nei log, al massimo 6 macchine insieme, perché le 20 sono di tutti; nel checkout serve `fetch-depth: 0` e il workflow parte da un push che cambia un file della tua cartella. Comincia dalla regola con cui viaggia il contenuto iniziale, con un piano corto rivisto prima del codice. Un errore silenzioso è peggio di una fermata: nel dubbio ci si ferma con un messaggio. Primo comando: `bash lab/rtl-fpga/installa.sh`; per il compilatore serve anche `numpy==2.2.6` nello stesso ambiente Python. I programmi di prova degli altri si lanciano da una copia fuori dal repository, perché alcuni riscrivono i loro risultati: prima di ogni commit `git status` deve mostrare solo le tue cartelle. File scaricati, firmware e programmi compilati restano fuori dal repository, che è pubblico. Codice e commit in inglese, documenti per Mirco in italiano semplice. Niente spese, niente cancellazioni, nessun server acceso. Nessuna misura già fatta da rifare, nessun messaggio agli altri thread. gstack e revisore esterno a ogni passo, fino a zero critici e alti. `git pull` prima del push, mai `--force`; se c'è un conflitto fuori dalle tue cartelle, fermati.

## Revisione
Skill gstack: `plan-eng-review` (`gstack/14-plan-eng-review-memorie.md`). Revisore esterno nuovo, solo file e domanda (`gstack/15-revisore-esterno-memorie.md`).

| Giro | Critici / alti / medi / bassi | Esito |
| --- | --- | --- |
| 1 | 0 / 2 / 1 / 3 | non pulito; corretti tutti: mancava la versione 2 del contratto e l'ordine dell'innesto era circolare; la prova 3 passava anche con l'errore |
| 2 | 0 / 2 / 2 / 2 | non pulito; corretti tutti: la prova con due immagini passava anche con valori vecchi; due lettori del programma compilato erano fuori |
| 3 | 0 / 1 / 1 / 2 | non pulito; corretti tutti: con una seconda immagine restavano fermi i valori già calcolati dal traduttore; mancavano i lettori del core v4 |
| 4 | 0 / 0 / 2 / 1 | **pulito**; corretti tutti: guasto della prova 5 separato, compilatore con la corsia |
| 5 | 0 / 1 / 1 / 1 | non pulito; corretti tutti: durante l'innesto un circuito passato in memoria aggirava il blocco; la strada di UVM non aveva un padrone |
| 6 | 0 / 1 / 1 / 1 | non pulito. Terza volta con lo stesso tipo di errore nell'innesto: **cambiato metodo**, il traduttore apre per ultimo e c'è una prova d'apertura |
| 7 | 0 / 1 / 1 / 1 | non pulito; corretti tutti: le immagini date da fuori non passano dal traduttore, quindi serve un secondo cancello in chi le carica |
| 8 | 0 / 0 / 1 / 2 | **pulito**; corretti tutti: due caricatori che esistono già, quattro cartelle da leggere, un sostituto per il pezzo 5 |

Tutti gli otto revisori confermano che il lavoro può partire adesso e che non tocca i file di nessuno. I difetti alti stavano nelle prove di chiusura e nell'innesto di gennaio. Le ultime correzioni, solo dettagli, non le ha rilette nessuno: il lavoro comincia con un piano rivisto, che le ricontrolla.
