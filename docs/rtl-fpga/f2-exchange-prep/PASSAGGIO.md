# Passaggio: preparare lo scambio su una FPGA vera (25/12/2026)

Per la sessione di Claude che continua il lavoro e vede solo questo repository.

**Aggiornamento (25/12, sera): i paragrafi 3, 4 e 5 sono superati.** Le correzioni del giro 12 sono applicate e il file della patch non c'è più. Il giro 13 ha trovato altri 2 alti, corretti, e il metodo è cambiato: `PIANO-metodo.md`. Lo stato vero è in `RISULTATI.md`. Restano validi i paragrafi 1, 6 e 7.

## Cosa ha verificato / cosa NON ha verificato
**Verificato:**
- `PASSAGGIO-giro12.patch` si applica al commit `9265ca10`. Su una copia, i tre difetti del giro 12 si vedono e il circuito giusto passa i tre programmi cambiati o nuovi;
- lo stato delle prove su GitHub, letto alle 08:52 UTC del 25/12;
- un revisore nuovo, con il solo repository, è riuscito a ripartire: 0 critici, 0 alti, 1 medio e 4 bassi, corretti qui e nel `README.md`. Un secondo revisore ha riletto le correzioni: 0 critici, 0 alti, 2 medi, 1 basso, corretti anche questi; quest'ultima correzione non è stata riletta. I due esiti sono in `gstack/13-passaggio.md`.

**NON verificato:**
- l'elenco dei bit rifatto con la patch: `moved.py` corretto lo hanno fatto girare i due revisori, ognuno sulla sua copia, non io;
- la prova larga con tutte le 304 rotture e i 23 programmi;
- niente su AWS vero e niente su una FPGA vera.

## 1. Dove sta tutto
- Ramo `claude/agenti`. Il codice di questo lavoro è quello del commit `9265ca10`; dopo sono cambiati solo i documenti, il `README.md` e un commento di `run_tests.py`.
- Codice, in inglese: `lab/rtl-fpga/f2-exchange-prep/`. Si parte da `README.md`, che dice anche come installare gli strumenti.
- Documenti per Mirco, in italiano: `docs/rtl-fpga/f2-exchange-prep/`, cioè `PIANO.md`, `RISULTATI.md`, i rapporti dei revisori in `gstack/`.
- Prove su GitHub: `.github/workflows/f2-exchange-prep.yml`.
- Si scrive solo lì. Il resto (`scambio-pcim/`, `core-v4/`, `exchange-shell/`) si legge e non si cambia. Se una correzione chiede di toccarlo, ci si ferma e si chiede.

L'incarico: `docs/rtl-fpga/tabella-di-marcia/QUOTA-AWS.md` (parte di QK) e, per le sei prove che lo chiudono, il file `CONTROLLO-24-12-scambio.md` (si trova con `git ls-files | grep CONTROLLO-24-12-scambio`).

## 2. Che cosa è fatto
| Pezzo | Stato |
| --- | --- |
| 1. Comandi AWS (deposito, ruolo, immagine, cancellazione) | finiti, provati sull'AWS finto. Nessun errore nei comandi negli ultimi quattro giri |
| 2. Freni di spesa | finiti: 45,36 € per 20 ore, 50,84 € al tetto, uguale in due modi |
| 3. Programma che fa le altre 1-7 FPGA | finito. Il circuito giusto non viene mai fermato |
| Prove che dicono se la ripetizione vede una FPGA sbagliata | **da correggere**: vedi sotto |

## 3. Che cosa stavo facendo
Il giro 12 (`gstack/12` e `gstack/12b`) ha trovato, sul codice di adesso:
1. **ALTO, trovato da tutti e due:** `tests/not_moved.txt`, l'elenco dei bit del circuito che nessuna prova muove, è sbagliato. `moved.py` conta come movimento il salto dell'accensione (i registri partono a caso) e conta solo la prima FPGA di ogni programma. I bit che non vanno su e giù sono circa 24.400, non 9.483. Anche i numeri in `RISULTATI.md` paragrafo 7 sono sbagliati: lì c'è un avviso.
2. **ALTO:** un contatore dei Vcycle della corsa tagliato a 8 bit passa tutti i 21 programmi.
3. **Dentro l'ALTO del revisore esterno:** due bit bloccati a 0 passano tutti i 21 programmi, il bit 11 della lunghezza del programma di un core e il bit 9 del numero del lotto.
4. **BASSI:** `circuit_faults.py` con un nome sbagliato esce con 0; la seconda riga di `not_moved.txt` spiega un segno `[*]` che nessuno usa; `RISULTATI.md` non dice che le memorie oltre 4.096 bit non sono nel conto dei bit.

`PASSAGGIO-giro12.patch` corregge 1, 2 e 3: conta dopo il reset, libera ogni FPGA prima della successiva, porta `early` a 300 Vcycle, aggiunge i programmi `code` (3.000 parole) e `host` (520 lotti) e le tre rotture. Esito sulla copia:

| Rottura | Programma | Vista |
| --- | --- | --- |
| 8 bit dei Vcycle della corsa | `early` | 4 su 4 |
| bit 11 della lunghezza del programma | `code` | 2 su 4 |
| bit 9 del numero del lotto | `host` | 2 su 16 |

I BASSI non sono nella patch.

## 4. Corse su GitHub
**51730452251**, sul commit `30b18749` (il codice di prima dell'ultima modifica a `long`): ancora in giro. Le parti AWS e le pagine grandi sono tutte verdi. La parte `moved` è rossa come previsto, perché l'elenco era vuoto. Le parti `circuit (0)`…`(19)` provano le 301 rotture, circa due ore l'una: alle 08:52 UTC tre finite, otto in corso, nove in coda. **Non serve aspettarla:** prova i programmi di prima della patch, quindi i suoi esiti sono provvisori e valgono quelli della prova larga nuova. Se è ancora in giro quando parte quella nuova, si annulla (è di questo lavoro e a quel punto è superata).

Le parti rosse di `circuit` **non sono guasti del codice**: dicono quali nomi devono entrare o uscire da `tests/not_shown.txt`. Finora (parti 6, 7, 8):
- da togliere, perché adesso si vede (`STALE`): `core, raccolta: fila dei lotti corta`;
- da mettere, perché nessun programma le fa vedere e la macchina intera non sbaglia (`UNDECLARED`): `core, host: errori della prima riga di core muti`, `core, host: fermo un ciclo prima dei core`, `core, core senza memoria che dice di averla`, `core, copie: attivo un ciclo dopo`;
- nessun `HOLE`, cioè nessuna rottura che fa danni e che la ripetizione non vede.

Come leggerle (le corse sono pubbliche; serve solo `gh api`):
```
gh api "repos/mircoguidetti/fenvix/actions/runs/51730452251/jobs?per_page=100" --jq '.jobs[]|[.name,.status,.conclusion,.id]|@tsv'
gh api repos/mircoguidetti/fenvix/actions/jobs/<id>/logs | sed 's/^[^ ]* //' | grep -E "^(HOLE|UNDECLARED|STALE)|faults, part"
```
`HOLE` è un difetto vero: si corregge. Le altre corse di questo workflow sono vecchie o annullate da me perché superate.

## 5. I prossimi passi, in ordine
1. `git apply docs/rtl-fpga/f2-exchange-prep/PASSAGGIO-giro12.patch`, poi togliere la patch dal ramo.
2. Correggere i BASSI (paragrafo 3, punto 4).
3. Aggiungere le misure che mancavano. I valori si calcolano in `sizes` della classe `Recorded` (`tests/record_replay.py`), quanto si pretende sta in `WANTED` (`tests/circuit_faults.py`): servono tutti e due. Le misure sono: Vcycle di una corsa che finisce con il numero (separata da quella che finisce con la fermata), parole del programma di un core, lotti in tutto. Aggiungere i programmi `code` e `host` alle prove `matrix` di `run_tests.py`.
4. Aggiornare `not_shown.txt` con gli esiti già usciti della corsa 51730452251 (provvisori: i programmi nuovi possono far vedere altre rotture).
5. Rifare l'elenco: `tests/moved.py --write --processes 4` (circa 25 minuti; senza opzione usa 3 processi). Un registro scritto una volta sola per corsa risulta "mai mosso" anche se prende valori diversi: va scritto nel documento, oppure contato fra un programma e l'altro.
6. Aggiornare i numeri: 304 rotture, 18 trovate dai revisori, 23 programmi nella prova larga e 27 in `matrix`, i bit del paragrafo 7, la riga dei Vcycle della tabella. I posti: `README.md`, `PIANO.md` (prove 7 e 8), `RISULTATI.md`, i commenti del workflow.
7. Commit e push: GitHub fa partire da solo la prova larga (il workflow a mano rifà anche le prove AWS).
8. Giro 13: skill gstack `review` completa con `--all-specialists`, più un revisore esterno nuovo. Si va avanti fino a zero critici e zero alti.
9. Prove finali, segnaposto e documenti (paragrafo 6).

**Un consiglio, da far decidere a gstack:** per cinque giri di fila gli alti sono stati dello stesso tipo, "manca una misura". Se anche il giro 13 ne trova, non conviene aggiungere un altro programma. L'elenco dei bit corretto è il limite onesto: quello che non si muove è scritto, e per il resto valgono le prove simulate del core (179 rotture su 179) e dello scambio (137 su 137). La ripetizione serve a sapere se la FPGA vera si comporta come il circuito simulato.

Una strada possibile, da portare a gstack: se il bit è scritto in `not_moved.txt` (o la rottura in `not_shown.txt`) e le prove simulate del core o dello scambio lo vedono, si chiede a un revisore nuovo se il rilievo è ancora un alto o è un limite dichiarato. Il voto lo abbassa solo lui, con la prova. Se per lui resta un alto, si corregge o decide Mirco: gstack non può cambiare la regola di `CLAUDE.md`, con un alto aperto il lavoro non si chiude.

## 6. Come si chiude
Il lavoro è chiuso quando tutte queste cose sono vere:
- un giro intero (gstack e revisore esterno nuovo) senza critici né alti;
- `run_tests.py` e `run_faults.py` interi passano sul codice finale, e i loro `results/tests.txt` e `results/faults.txt` sono nel repository (oggi non ci sono);
- la prova larga su GitHub è verde sul codice finale;
- in `RISULTATI.md` non resta nessun `@@…@@`. Quelli di adesso: `PEERS`, `REPLAY`, `LONG`, `SWEEP`, `COVER` (quanti cicli copre una registrazione ripetuta e quanta memoria usa: lo stampa la prova `long`), `BROKEN` (quante delle 304 rotture si vedono), `HOLES` (quelle che fanno danni e non si vedono: devono essere zero), `HARMLESS` (quelle che nessun programma fa vedere, contate per motivo), `RUN` (numero della corsa su GitHub), `ROUND13`;
- Mirco riceve `RISULTATI.md` con un messaggio breve. Il lavoro resta aperto finché non dice che va bene.

Mirco non ha ancora deciso le 20 ore di prova vera. Il ruolo IAM chiede un sì a parte. Nessuna macchina, nessun deposito e nessuna sintesi senza il suo sì.

## 7. Trappole
- **Strumenti.** Verilator 5.054 da `lab/rtl-fpga/installa.sh`: in ogni comando va caricato il suo `ambiente.sh`, altrimenti `peers` e `replay` falliscono con "No such file verilator". Il kit AWS serve al commit `c0671419`, la CLI è `awscli==1.46.3` in una cartella isolata.
- **AWS finto.** Le prove passano da `aws/tests/bin/aws`. Non lanciare mai a mano i comandi di `aws/` fuori dalle prove: due letture sono finite per sbaglio sull'AWS vero (paragrafo 6 di `RISULTATI.md`), adesso ci sono due blocchi.
- **Numeri delle rotture nel workflow.** Le parti `run_faults.py 37-50 …` sono posizioni in una lista: una rottura nuova va in fondo, altrimenti i numeri scorrono. Lo stesso vale per `BROKEN` in `record_replay.py`, usato per numero da `run_tests.py`.
- **Il testo da cambiare di una rottura deve esserci una volta sola** nel file: `run_faults.py` lo dice, ma solo quando la lancia.
- **Quando parte il workflow.** Parte a ogni push che tocca i file elencati in `paths`. Un `[skip ci]` non vale se in cima c'è un commit di merge. Le parti AWS partono solo se cambia `aws/`.
- **Macchine di GitHub.** Sono 20 per tutto l'account, divise fra tutti i lavori: la coda può durare ore. Annullare solo le proprie corse superate.
- **Un secondo `Replay` creato prima di liberare il primo** cancella i contatori dei bit (era l'errore 1).
- **Il circuito simulato va creato dopo il sorteggio**, altrimenti i registri senza reset partono sempre da zero e certe rotture sembrano innocue.
- **Una FPGA senza lotti** (la seconda in quasi tutti i programmi `l-…`) non può fare la vera: si usa `rec.busy`.
- **Periodi di 65.535 cicli.** Il banco del core si arrende prima: per questo c'è `v_longer` in `record_replay.py`.
- **Le registrazioni non si caricano su un'immagine vera di forma diversa** da quella con cui sono fatte: vanno rifatte (paragrafo 5 di `RISULTATI.md`).
- **Tempi, con 4 processori:** `run_tests.py --quick lint platform peers` un minuto; una rottura che nessun programma fa vedere, 20-30 minuti o più. Una alla volta: `circuit_faults.py --replayed "<nome>" <numero del programma>`.
- **Tempi interi di `run_tests.py` e `run_faults.py`:** sul codice di adesso non li ho misurati. A gruppi vanno bene per provare, ma `results/tests.txt` e `results/faults.txt` li scrive solo la corsa intera, senza argomenti: per chiudere serve quella, in sottofondo.
- **gstack** può non esserci sulla macchina nuova: si clona da `github.com/garrytan/gstack` e si seguono i file della skill.
- **Disco.** Servono almeno alcuni GB liberi: poche forme del circuito occupano già 1,2 GB. Tenere `F2X_BUILD` fuori dal repository e svuotare le cartelle vecchie.
- **Revisori.** Ricevono i file, la domanda e quali limiti sono già dichiarati nei documenti, non le nostre conclusioni. Lavorano su copie e scrivono solo il loro rapporto in `gstack/`.
- **Regole di lavoro:** `CLAUDE.md` nella radice. Il repository è pubblico: niente chiavi né dati privati. Push normali su `claude/agenti`, dopo un controllo del diff, mai `--force`.
