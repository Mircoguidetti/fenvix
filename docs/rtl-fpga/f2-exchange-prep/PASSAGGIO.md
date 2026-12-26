# Passaggio: preparare lo scambio su una FPGA vera (25/12/2026)

Per la sessione di Claude che continua il lavoro e vede solo questo repository.

**Il lavoro è finito (26/12/2026).** Lo stato e i numeri sono in `RISULTATI.md`. Questo foglio serve a chi deve toccare il codice o rifare le prove. La versione di prima, con i passi per chiudere il lavoro, è nella storia di git.

## Cosa ha verificato / cosa NON ha verificato
Vale quello che è scritto in cima a `RISULTATI.md`: provato qui e su GitHub con un AWS finto e circuiti simulati; niente su AWS vero e niente su una FPGA vera.

## 1. Dove sta tutto
- Ramo `claude/agenti`.
- Codice, in inglese: `lab/rtl-fpga/f2-exchange-prep/`. Si parte da `README.md`, che dice anche come installare gli strumenti.
- Documenti per Mirco, in italiano: `docs/rtl-fpga/f2-exchange-prep/`, cioè `PIANO.md`, `RISULTATI.md`, i rapporti dei revisori in `gstack/`.
- Prove su GitHub: `.github/workflows/f2-exchange-prep.yml`.
- `PASSAGGIO-giro12.patch`: correzioni del giro 12, già applicate. Resta come storia, non va applicata di nuovo.
- Si scrive solo lì. Il resto (`scambio-pcim/`, `core-v4/`, `exchange-shell/`) si legge e non si cambia. Se una correzione chiede di toccarlo, ci si ferma e si chiede.

L'incarico: `docs/rtl-fpga/tabella-di-marcia/QUOTA-AWS.md` (parte di QK) e, per le sei prove che lo chiudono, il file `CONTROLLO-24-12-scambio.md` (si trova con `git ls-files | grep CONTROLLO-24-12-scambio`).

## 2. Che cosa resta da fare, e chi lo decide
- **La corsa vera di 20 ore** (45,36 €, al massimo 50,84 €) e **il ruolo IAM**: solo con il sì di Mirco, uno per volta. Nessuna macchina, nessun deposito e nessuna sintesi senza il suo sì.
- **Quando è decisa la forma dell'immagine vera:** rifare le registrazioni per quella forma, poi `circuit_faults.py --sizes`, `stuck.py` e l'elenco `not_seen.txt`.

## 3. Come si rifanno le prove
- Qui: `run_tests.py` intero, circa 30 minuti con 4 processi; `run_faults.py` intero, 25 minuti. Le righe stampate vanno in `results/`.
- Su GitHub, in fila e con 4 macchine: comandi AWS, 12 parti `held` (da 1 a 4 ore l'una), 20 parti `circuit` (da 1 a 5 ore l'una). In tutto circa 20 ore.
- L'elenco `not_seen.txt` si fa dalle righe delle 12 parti: `stuck.py --merge <i 12 log> --write`. Senza l'elenco le parti `held` finiscono rosse: è voluto.
- Come leggere le parti `circuit`: `HOLE` è un difetto vero, si corregge. `UNDECLARED` e `STALE` dicono quali nomi devono entrare o uscire da `tests/not_shown.txt`.
```
gh api "repos/mircoguidetti/fenvix/actions/runs/<corsa>/jobs?per_page=100" --jq '.jobs[]|[.name,.status,.conclusion,.id]|@tsv'
gh api repos/mircoguidetti/fenvix/actions/jobs/<id>/logs | sed 's/^[^ ]* //' | grep -E "^(HOLE|UNDECLARED|STALE)|faults, part|N\\||done:"
```

## 4. Il metodo, se una revisione trova un altro difetto che passa
Per nove giri gli alti sono stati quasi sempre dello stesso tipo, "manca una misura". Non si aggiunge più un programma alla volta: quello che la ripetizione non vede lo scrive la macchina, in `not_seen.txt` (bit dei registri) e `not_shown.txt` (difetti delle liste). Un rilievo che è già in uno dei due elenchi è un limite dichiarato, e il voto lo dà il revisore. Il ragionamento è in `PIANO-metodo.md`.

## 5. Trappole
- **`small-cl` impacchetta i nostri file.** Dopo ogni cambio in `host/`, anche di un commento, `python3 lab/rtl-fpga/small-cl/aws/pack.py --check` deve dire ancora di sì, altrimenti chi segue `small-cl` rifà l'archivio. Le registrazioni nel suo archivio sono quelle di prima di questa chiusura: le rifà quel lavoro (`../small-cl/PASSAGGIO.md`, paragrafo 3).
- **Strumenti.** Verilator 5.054 da `lab/rtl-fpga/installa.sh`: in ogni comando va caricato il suo `ambiente.sh`, altrimenti `peers` e `replay` falliscono con "No such file verilator". Il kit AWS serve al commit `c0671419`, la CLI è `awscli==1.46.3` in una cartella isolata.
- **AWS finto.** Le prove passano da `aws/tests/bin/aws`. Non lanciare mai a mano i comandi di `aws/` fuori dalle prove: due letture sono finite per sbaglio sull'AWS vero (paragrafo 6 di `RISULTATI.md`), adesso ci sono due blocchi.
- **Numeri delle rotture nel workflow.** Le parti `run_faults.py 37-50 …` sono posizioni in una lista: una rottura nuova va in fondo, altrimenti i numeri scorrono. Lo stesso vale per `BROKEN` in `record_replay.py`, usato per numero da `run_tests.py`.
- **Il testo da cambiare di una rottura deve esserci una volta sola** nel file: `run_faults.py` lo dice, ma solo quando la lancia.
- **Quando parte il workflow.** Parte a ogni push che tocca i file elencati in `paths`. `[skip ci]` vale solo se sta nel messaggio del commit in cima, anche quando è una merge. Le parti AWS partono solo se cambia `aws/`.
- **Macchine di GitHub.** Sono 20 per tutto l'account, divise fra tutti i lavori: la coda può durare ore. Annullare solo le proprie corse superate.
- **Un secondo `Replay` creato prima di liberare il primo** cancella i contatori dei bit.
- **Il circuito simulato va creato dopo il sorteggio**, altrimenti i registri senza reset partono sempre da zero e certe rotture sembrano innocue.
- **Una FPGA senza lotti** (la seconda in quasi tutti i programmi `l-…`) non può fare la vera: si usa `rec.busy`.
- **Periodi di 65.535 cicli.** Il banco del core si arrende prima: per questo c'è `v_longer` in `record_replay.py`.
- **Le registrazioni non si caricano su un'immagine vera di forma diversa** da quella con cui sono fatte: vanno rifatte (paragrafo 5 di `RISULTATI.md`).
- **Tempi, con 4 processori:** `run_tests.py --quick lint platform peers` un minuto; una rottura che nessun programma fa vedere, 20-30 minuti o più. Una alla volta: `circuit_faults.py --replayed "<nome>" <numero del programma>`.
- **gstack** può non esserci sulla macchina nuova: si clona da `github.com/garrytan/gstack` e si seguono i file della skill.
- **Disco.** Servono almeno alcuni GB liberi: poche forme del circuito occupano già 1,2 GB. Tenere `F2X_BUILD` fuori dal repository e svuotare le cartelle vecchie.
- **Revisori.** Ricevono i file, la domanda e quali limiti sono già dichiarati nei documenti, non le nostre conclusioni. Lavorano su copie e scrivono solo il loro rapporto in `gstack/`.
- **Regole di lavoro:** `CLAUDE.md` nella radice. Il repository è pubblico: niente chiavi né dati privati. Push normali su `claude/agenti`, dopo un controllo del diff, mai `--force`.
