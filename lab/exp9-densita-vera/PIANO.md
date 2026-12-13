# Prova 6: densità vera, molte sandbox su un server, con il prototipo fenvixd

Deciso da Claude, da rivedere. Segue la revisione CEO del 13/12 (`docs/memos/agenti-revisione-ceo-13-12.md`) e la prova 5 (`lab/exp8-tracce`).

## Cosa vendiamo e a chi (una riga)
Liberare la RAM delle sandbox degli agenti AI mentre aspettano (il modello o l'utente), ad aziende che fanno girare quelle sandbox sui propri server.

## Domanda
Con la stessa RAM, quante sandbox stanno su un server senza che le risposte peggiorino oltre la soglia? Si confronta:
- **N**: niente;
- **K**: swap del kernel sotto pressione, come lo swap dei nodi Kubernetes;
- **F**: il prototipo fenvixd, che congela, manda in swap e svuota durante le attese e scongela al segnale.

## Banco
- Macchina: 4 vCPU, 15 GiB, swap su file nel disco virtio (2 GiB, si allarga a 8 GiB), cgroup v1.
- **Limite noto:** cgroup v2 qui non si può provare. La memoria è legata a v1 dall'ambiente stesso.
- Tutte le sandbox stanno sotto un cgroup padre con limite di memoria L = 3 GiB. È il "server" in piccolo.
- Ogni sandbox è un container `exp3app:1` con il dev server Vite: circa 350 MiB a regime (prove 1-3). L'agente sta fuori dalla sandbox, come nella prova 3.
- Con K sandbox servono circa K × 350 MiB a riposo: con L = 3 GiB, N regge circa 8 sandbox.

## Carico (rigiocato dalle tracce vere)
- Ogni sandbox riceve una sessione Claude di TraceLab, scelta a caso con seme fisso tra quelle con almeno 30 giri.
- La sessione diventa una sequenza di stati: **strumento** (la sandbox lavora), **attesa del modello**, **attesa dell'umano**.
  - Le attese dell'umano sono tagliate a 5 min (spegnimento).
  - Tutte le durate sono compresse di un fattore 10, così una prova dura circa 10 minuti.
  - Il preavviso non è compresso: è il tempo vero tra il segnale e il bisogno. Dopo un messaggio dell'utente è il tempo fino alla prima chiamata; dopo uno strumento è la durata degli argomenti, stimata dai caratteri a 47 token/s.
- **Lavoro di uno strumento:** scaricare tutti i file dell'anteprima, cioè la stessa misura di "pronto" delle prove 1-4. Si misura il tempo dal momento del bisogno al momento in cui tutto è servito.
- Durante l'attesa dell'umano, con probabilità 0,3 arriva una richiesta all'anteprima (l'utente guarda la pagina). Con F la richiesta passa da un piccolo proxy che sveglia la sandbox, e se ne misura il tempo.

## Il prototipo fenvixd (prima versione, solo per il banco)
- Programma Python con un'interfaccia locale:
  - `attesa(sandbox)`: congela il container (freezer), manda in swap la memoria anonima (`process_madvise`) e svuota il cgroup (`force_empty` su v1; su v2 sarebbe `memory.reclaim`, scritto ma non provato);
  - `sveglia(sandbox)`: scongela e rilegge le pagine in parallelo al lavoro.
- Il segnale `sveglia` arriva dal rigiocatore con il preavviso della traccia, oppure dal proxy dell'anteprima.
- Per le attese del modello si congela solo se la durata prevista supera 2 s. Il rigiocatore non conosce la durata: usa la regola "congela subito, sveglia al segnale".

## Misure
- Tempo di ogni lavoro: p50, p95, p99.
- Tempo delle richieste all'anteprima durante l'attesa dell'umano.
- Errori.
- RAM del padre, swap letto e scritto al secondo, CPU della macchina.

## Regola (fissata prima)
- Una condizione "regge" K sandbox se:
  - il p99 del lavoro è al massimo quello di N con 4 sandbox + 0,5 s;
  - il p99 dell'anteprima è sotto 1 s;
  - nessun errore.
- Si prova K = 4, 8, 12, 16, 24, 32, finché la condizione regge.
- **F vale** se regge almeno 1,3 volte le sandbox di K (soglia della voce esterna).

## Previsioni (scritte prima)
- N regge circa 8.
- K regge 12-16; oltre, i rientri dallo swap rallentano il lavoro.
- F regge 24-32.

## Limiti noti
- cgroup v1;
- 4 vCPU;
- disco virtio, non NVMe;
- tempi compressi di 10 volte;
- una sola app (Vite);
- agente fuori dalla sandbox;
- tracce di sviluppatori, non di un app builder.

## Revisione del piano (revisore esterno) e piano corretto

Correzioni accettate:
1. **Condizione S** (segnali + uscita in swap + svuotamento, **senza** congelare): serve a separare il valore del congelamento da quello dei segnali.
2. **K più forte:**
   - stesso swap di F;
   - `memory.swappiness` del padre scelto tra 60 e 100 su un punto;
   - `memsw` illimitato verificato;
   - si dichiara: MGLRU assente, zswap spento.
3. **Curva "N senza limite di RAM"** a ogni K, per vedere dove il collo è la CPU. Si registrano anche PSI (cpu, memory, io) e la CPU di kswapd.
4. **Tempo:**
   - compressione 3x invece di 10x, preavviso tagliato alla durata dell'attesa;
   - il punto decisivo (il K al limite) si rifà in tempo reale (1x);
   - una regola sola: si congela 1 s dopo l'inizio di ogni attesa, se nel frattempo non è arrivata la sveglia, uguale per S e F.
5. **Lavoro per tipo di strumento**, con le frequenze delle tracce Claude:
   - Edit/Write: modifica di un file sorgente scritta dall'host in `/proc/<pid>/root`, poi scaricamento del modulo modificato;
   - Bash: scaricamento di tutta l'anteprima;
   - Read/Grep/Glob e gli altri: scaricamento di 5 moduli sorgente.

   La sandbox resta "in lavoro" per tutta la durata dello strumento nella traccia.
6. **Regola:**
   - griglia con passo 4 fino a 48;
   - p99 solo con almeno 200 campioni, altrimenti si usa il p95 e lo si dice;
   - "regge K" deve valere anche per tutti i K più piccoli;
   - errori = timeout di 30 s, OOM (`failcnt`, `oom_control`) e risposte diverse da 200.
7. **Prototipo:**
   - `attesa` e `sveglia` per sandbox, senza bloccare (un thread per sandbox, la sveglia annulla un'attesa in corso);
   - nessuna attesa del Writeback globale;
   - rilettura a quote: al massimo 2 riletture insieme.
8. **Rigiocatore a orario fisso** (open-loop): il ritardo si misura dall'orario previsto. La sandbox i ha la stessa sessione a ogni K e in ogni condizione. Avvio scaglionato, escluso dalla misura.
9. **Anteprima:** le richieste durante l'attesa passano da `sveglia(sandbox)` e poi dallo scaricamento, uguale in tutte le condizioni (in N e K la sveglia non fa niente).

Non accettata: niente. Un limite resta dichiarato: `force_empty` toglie anche page cache condivisa che le sandbox attive stanno usando. È un costo vero di F e S e si misura (pgmajfault, letture dal disco).

## Scostamenti dopo il collaudo (deciso da Claude, da rivedere)
- **L = 1 GiB invece di 3 GiB.** Al collaudo, sotto pressione ogni sandbox occupa circa 200 MiB e non 350: con 3 GiB la griglia andrebbe oltre 48 sandbox, più di quanto regge la CPU della macchina. Conta il rapporto tra condizioni, non il valore assoluto.
- **N senza swap** (`memsw = L`): è il "niente" vero; oltre la RAM i processi vengono uccisi e si conta come errore.
- Il limite vale già durante l'avvio; in F e S ogni sandbox si addormenta appena scaldata.
- Durata 300 s (compressi 3x) + 60 s di assestamento non contati.
- La lista dei file si cattura per ogni container: i nomi dei pezzi delle dipendenze di Vite cambiano da un container all'altro (al collaudo questo dava richieste fallite in tutte le condizioni).
- `failcnt` non è un errore (sotto pressione lo tocca anche K per lavorare); sono errori i processi uccisi per memoria.
- Corretto `segmenti.py`: il tipo di strumento si perdeva (quasi tutti i lavori risultavano "read").

## Seconda revisione esterna (del codice del banco) e correzioni
Accettate tutte, perché i difetti sono veri e li ho verificati sul codice:
1. Dopo un'anteprima il banco riaddormentava la sandbox anche se la sveglia dell'attesa era già passata: ora si riaddormenta solo se la sveglia è ancora futura.
2. Una sveglia non fermava lo svuotamento già partito: ora il pageout va a pezzi e controlla la sveglia tra un pezzo e l'altro, lo svuotamento gira in un processo figlio che si interrompe con un segnale, e la rilettura parte solo quando il dormi si è fermato.
3. Con il passo 4 la soglia 1,3 diventava 1,5: si rifinisce a passo 1 sopra l'ultimo punto che regge (migliore dei due K, F e S); F vale se regge almeno ceil(1,3 x Kmax).
4. La soglia ora viene da **Nlib a 4** (nessun limite), perché N a 4 lavora già sotto pressione. N a 4 si misura comunque e si confronta.
5. I lavori previsti e mai finiti contano come errori.
6. Le uccisioni per memoria si sommano anche dai cgroup dei container e da Docker.
7. Pochi campioni di anteprima: con meno di 100 la regola usa il massimo. Dichiarato.
8. Con meno di 200 lavori la regola usa il p95, la soglia sempre il p99 di Nlib a 4. Dichiarato.
9. fenvixd ora è un processo a sé, su socket unix, usato da tutte le condizioni (in N e K non fa niente): stesso costo di chiamata per tutti.
10. Il punto decisivo si rifà a 1x (F a ceil(1,3 x Kmax), K a Kmax).
11. `segmenti.py`: il tempo tra due chiamate consecutive non si aggiunge al lavoro. Vale per tutte le condizioni; lasciato così e dichiarato.

## Terza revisione (gstack `review` + revisore esterno indipendente), 13/12 mattina
Fatte durante la griglia, senza cambiare il comportamento di fenvixd a metà misura:
1. **CRITICO, corretto:** la rifinitura a passo 1 di K si fa con tutte e due le swappiness (60 e 100) e si prende il massimo; a K=20 swappiness 100 va molto meglio di 60 (p99 0,75 contro 1,30 s).
7. Il punto a 1x dura 900 s (stesso tratto di sessione dei punti a 3x); il verdetto "vale" va confermato a 1x.
8. Le medie di RAM, CPU e PSI escludono l'assestamento.
4. Se l'OOM uccide il pid 1 di un container, il punto si registra lo stesso e conta come OOM.

Dichiarati, non corretti a metà misura (valgono per S e F, si correggono nella versione in Go):
2. La rilettura legge un tratto in swap in un colpo solo: il buffer sta in fenvixd, fuori dal limite di 1 GiB. È RAM che S e F usano in più e non è misurata (al massimo 2 riletture insieme, circa 120-190 MiB l'una). Va contro la correttezza del confronto a favore di S e F: nella versione in Go si legge a pezzi da 1 MiB.
3. La rilettura non si ferma se arriva un nuovo "dormi": va contro S e F.
5. Coda di connessioni del socket di fenvixd = 5: può rallentare S e F, va contro di loro. Se il campionatore muore, sparisce in silenzio (non è successo: nessun traceback nei log).
6. Le anteprime previste e mai fatte non contano come errori (sono 1-11 per punto).
9. Le attese uniscono umano e modello senza tetto complessivo (la più lunga 7367 s compressa a 2456 s); uguale per tutte le condizioni.
- K con swappiness 100 non è stato misurato sotto 16 sandbox: si assume che regga dove regge 60.

## Quarta revisione: gstack `plan-eng-review` del piano (retroattiva) con voce esterna indipendente, 13/12
Risponde alla domanda? In buona parte sì: il carico è identico tra le condizioni (stessa sessione per sandbox, orario fisso, stesso costo di chiamata a fenvixd). Il verdetto però poteva essere sbagliato per quattro motivi. Decisioni (deciso da Claude, da rivedere):
1. **Un solo giro per punto, margini piccoli** (K16 p99 0,60 s, S28 0,66 s, soglia 0,69 s): **accettato.** Due ripetizioni con altri tratti di sessione (`SEME=1,2`) su K al Kmax e al Kmax+1, S e F all'obiettivo ceil(1,3 x Kmax) e al loro massimo.
2. **Rifinitura di K con le due swappiness:** già corretta dalla terza revisione.
3. **RAM di fenvixd fuori dal limite** (buffer della rilettura). Difesa: il buffer è temporaneo (un `bytes` liberato subito), non RAM tenuta occupata. Non basta come prova: **accettato** di misurarlo. fenvixd ora riporta il proprio picco di RAM (`rss_max_mib`, solo misura, nessun cambio di comportamento), e il picco si somma alla RAM di S e F nel confronto finale. Nella versione in Go la rilettura va a pezzi da 1 MiB.
4. **CPU di fenvixd** (0,43 vCPU a S28): è un costo vero e resta dentro la CPU della macchina, quindi è già nel confronto. Si dichiara. Nlib a 16, 20, 24, 28 e 32 separa il limite di CPU da quello di memoria.
- **"Connection refused" non contati:** respinto, con prova. Vengono dall'attesa di avvio di Vite in `avvia()` (6 con 3 sandbox nel collaudo, con zero lavori falliti). Un lavoro che fallisce dà `ok=False` e conta come errore.
- Compressione 3x, criterio dell'anteprima quasi vuoto, swap su file virtio, 4 vCPU, una sola app: dichiarati.
- Verificato: i cgroup figli ereditano la swappiness del padre alla creazione (prova: padre 100, figlio letto 100).

Cosa si potrà dire: "su questo banco, a parità di RAM, i segnali delle attese con swap e svuotamento reggono X sandbox contro Y dello swap del kernel". Cosa no: il guadagno in produzione, cgroup v2, NVMe, altre app.

REALITY: premise-table pass unverified=1 (interruzione di force_empty col segnale: il ramo gira, `svuota_interrotti`>0, ma che il kernel si fermi prima non è provato) PIANO.md
REALITY: already-done pass nessun lavoro uguale nel registro del ramo (git log -- lab/exp9-densita-vera)
REALITY: surface-check pass comandi e file del kernel provati al collaudo (freezer.state, force_empty, memsw, swappiness) script/banco.py
REALITY: binding-decisions pass prodotto e cliente fissi (Mirco); nessuna decisione ribaltata
REALITY: numbers pass ogni numero dai JSON in /home/user/exp3/ris9 [measured], ricalcolato da analisi.py e analisi2.sh
REALITY: deferred-asks pass nessuna richiesta collegata lasciata fuori
REALITY: pr-count pass nessuna PR: lavoro sul ramo claude/agenti

## Giro 2: scostamenti dal piano (13/12, dopo la quinta e la sesta revisione; deciso da Claude, da rivedere)
- Solo le 49 sessioni che durano almeno quanto la prova (a 3x), senza ripartire da capo; 3 ordini (SEME 0, 1, 2), ognuno con la sua soglia da Nlib a 4.
- K misurato con swappiness 60 e 100, si prende il migliore. S, F e Nlib solo a 60: questo va contro S, quindi il confronto è prudente.
- K100 e S partono dal massimo di K60 (stessa partenza: il controllo "nessun fallimento sotto" vale solo per i punti misurati). Tetto 48.
- F solo a Kmax (non a ceil(1,3×Kmax)): nel giro 1 F non reggeva oltre K, si guarda solo se resta pari.
- Niente punto a 1x e niente ripetizioni a Kmax+1 in questo giro: le ripetizioni sono i 3 ordini. Da dichiarare nei risultati.
- Thread del banco morti o ancora vivi a fine prova contano come errori; errori del demone non spariscono più; un punto di un'altra versione del codice ferma tutto.
- Settima revisione (13/12): i thread del banco aspettavano sveglie dopo la fine della prova e restavano vivi; ora escono alla fine (prima contare i thread vivi come errore avrebbe fatto fallire punti sani). Il campionatore non muore più in silenzio. Il giro 2 è ripartito da zero.
- Ottava revisione (13/12): nessun critico. Corretti due minori (liste di file diverse = avvio fallito invece di fermare tutto; sveglia prima di leggere i log). Dichiarati: l'anteprima gira nello stesso thread dei lavori (pesa di più su S, quindi prudente); l'avvio sotto pressione costa più a K; con pochi lavori la soglia Nlib è il massimo + 0,5.
