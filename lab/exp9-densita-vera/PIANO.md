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
