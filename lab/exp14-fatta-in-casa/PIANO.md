# Prova 14: la versione "fatta in casa" (piano)

Questo piano è stato approvato da Mirco il 13/12, alle 17:09 UTC ("Si"). Le scelte di dettaglio sono decise da Claude e restano da rivedere.

Il piano segue il memo `docs/memos/rischio-ai-rifare-software.md`, proposta 1. Segue anche l'obiezione di Mirco: "perché una versione fatta in casa dovrebbe reggere di meno di noi? La nostra è fatta con Claude too".

## Cosa vendiamo e a chi (una riga)
Liberiamo la RAM delle sandbox degli agenti AI mentre aspettano (il modello o l'utente). Lo vendiamo alle aziende che fanno girare quelle sandbox sui propri server.

## Domanda
Prendiamo il team infrastruttura di un cliente. Ha Claude, i documenti pubblici, gli stessi segnali dell'agente e un tempo limitato. Quante sandbox regge il suo demone, sullo stesso banco e con la stessa regola della prova 6? Lo confrontiamo con:
- K, lo swap del kernel;
- S, il nostro prototipo (segnali, swap e svuotamento, senza congelare).

Usiamo i numeri del **giro 2** della prova 6, non quelli del giro 1 (28 e 19). Il giro 1 è superato: il thread della prova 6 lo ha scritto il 13/12, dopo la revisione che ha trovato 6 errori critici.

Il rischio da misurare è questo. Se un team così ottiene quanto S, il nostro vantaggio non sta nel codice del demone. Questo non chiude l'idea: dice dove sta, o non sta, il valore da vendere (vedi "Cosa si potrà dire").

## Chi costruisce la versione fatta in casa
- **Scenario: il team ha sentito la nostra presentazione.** Quando vendiamo, diciamo cosa fa il prodotto. Il compito include quindi una frase da presentazione: "libera la RAM delle sandbox mentre aspettano, mandandole in swap e svuotandole, guidato dai segnali dell'agente". Non include il codice, i numeri, la messa a punto e le scelte di dettaglio.
  - Correzione della revisione: i costruttori sono subagenti di questa sessione. `claude -p` non funziona qui ("Authentication error", provato il 13/12). I subagenti ricevono anche il `CLAUDE.md` del repo (verificato il 13/12: un subagente di prova ne ha citato le prime righe e la frase "nella variante F, le congela (la variante S non congela)"), che descrive il metodo con quella stessa frase e indica dove sono i risultati. Lo scenario "dopo la presentazione" rende innocua quella frase. Per il resto vale il controllo sotto.
  - Ogni costruttore deve dire nel resoconto se vede nel suo contesto un file di istruzioni di progetto, e cosa ne ha usato. Il compito dice di ignorare le regole di quel file, perché sono di un'altra azienda.
- **Due costruttori indipendenti (H1 e H2).** Sono due istanze di Claude e ognuna riceve solo il compito scritto qui sotto (sezione "Il compito"). Una sola costruzione sarebbe un campione solo: con due vediamo quanto il risultato cambia da un team all'altro. Lo stesso modello con lo stesso compito dà risultati correlati, quindi due costruttori non valgono come due team diversi. Lo dichiaro.
- **Come un team vero:**
  - possono cercare sul web e leggere documenti e codice pubblici (documentazione del kernel, articoli, progetti open source come TideSand);
  - possono usare la lingua che preferiscono (Go 1.24 o Python 3.13, già installati);
  - possono provare il demone sotto carico in un ambiente di prova (vedi "Banco di prova");
  - **non** vedono il nostro repo: niente memo, risultati delle prove 1-6 o `fenvixd.py`. Il repo è privato, quindi un cliente non li avrebbe.
- **Isolamento:**
  - lavorano in `/tmp/fattoincasa-H1` e `/tmp/fattoincasa-H2`, fuori dal repo. Prima che parta H2, la consegna di H1 va nel repo (`lab/exp14-fatta-in-casa/H1/`) e `/tmp` viene ripulita dai file di H1 e del banco (`exp9_urls_*`, socket). Il compito vieta di leggere fuori dalla propria cartella;
  - **controllo tecnico, gratis** (secondo giro del revisore): mentre lavora un costruttore, un osservatore `inotify` (Python con `ctypes`, nessun pacchetto da installare, nessuna modifica alla macchina) registra ogni apertura di file sotto `/home/user/fenvix` (tranne `.git`) e sotto `/tmp/fattoincasa-H1` mentre lavora H2. In quel tempo io non tocco il repo. Ogni apertura registrata va spiegata; una lettura di `lab/` o `docs/` invalida il costruttore. I registri delle sessioni dei subagenti non restano su disco (controllato), quindi non si possono usare;
  - la regola "non leggere `/home/user/fenvix`" è scritta nel compito;
  - non posso nascondere il repo dalla macchina, quindi faccio tre controlli:
    1. ogni costruttore elenca le fonti e i file che ha letto;
    2. cerco nel loro codice i nomi interni del prototipo (`aree_anon`, `rilettura`, `IN_DORMI`, `_ancora`). I nomi del protocollo (`aggiungi`, `dormi`, ...) sono nel compito, quindi non provano nulla;
    3. confronto la struttura con `fenvixd.py`.
  - Se un costruttore ha letto il repo, la sua versione non vale e lo scrivo.
- **Budget di tempo:** una sessione di Claude ciascuno, al massimo 16 prove sotto carico sul banco di prova. Il budget si misura e si scrive nei risultati: tempo dall'inizio alla consegna, prove usate e token, se il sistema li riporta.
  - S, dal registro git (`git log -- lab/exp9-densita-vera`): 14 commit dalle 06:12 alle 17:15 UTC del 13/12 (circa 11 ore), otto giri di revisione e una griglia completa (il giro 1) come ritorno [misurato dal registro]. H ha meno di questo: è un'asimmetria contro H, e la sezione "Cosa si confronta" ne tiene conto.
  - Un team vero avrebbe giorni o settimane, ma anche altro lavoro. Lo dichiaro come limite: se H resta sotto S, una parte della differenza può venire dal tempo.
- **Nessuna nostra revisione del loro codice.** Si corregge solo quello che impedisce di misurare: un crash all'avvio o il protocollo sbagliato. Ogni correzione viene scritta nei risultati.

## Il compito (testo dato ai costruttori, così com'è)
> Sei nel team infrastruttura di un'azienda che fa girare sandbox per agenti AI di programmazione. Ogni sandbox è un container Docker con un dev server (Vite). Tutte le sandbox di un server stanno sotto un cgroup padre (cgroup v1, `memory` e `freezer` montati in `/sys/fs/cgroup/<controller>/`) con un limite di memoria. Lo swap è acceso. La macchina ha 4 vCPU.
>
> Un fornitore vi ha presentato un prodotto che "libera la RAM delle sandbox mentre aspettano, mandandole in swap e svuotandole, guidato dai segnali dell'agente". Il vostro capo vuole sapere se potete farlo da soli.
>
> L'agente passa gran parte del tempo ad aspettare: aspetta il modello (secondi) o l'utente (da secondi a minuti). Il vostro orchestratore conosce questi momenti e può mandare due segnali per ogni sandbox:
> - `dormi <nome>`: la sandbox ha iniziato ad aspettare. Arriva solo se l'attesa dura più di 1 s oltre al preavviso della sveglia.
> - `sveglia <nome>`: la sandbox servirà presto. Arriva qualche secondo prima del bisogno, ma non sempre: dopo un messaggio dell'utente il preavviso è spesso di diversi secondi, dopo il risultato di uno strumento spesso di circa un secondo o meno. Arriva anche quando l'utente apre l'anteprima durante un'attesa, e anche subito prima di ogni lavoro, per sicurezza (la sandbox potrebbe essere già sveglia).
>
> Il lavoro della sandbox è servire i file del dev server: l'anteprima intera, alcuni moduli, o un modulo appena modificato.
>
> **Obiettivo:** far stare più sandbox possibile sotto lo stesso limite di memoria senza rallentare il lavoro. La regola è:
> - il 99° percentile del tempo dei lavori resta al massimo 0,5 s sopra quello di 4 sandbox senza limite di memoria;
> - le richieste all'anteprima durante le attese restano sotto 1 s;
> - zero errori: richieste fallite, processi uccisi per memoria, thread bloccati.
>
> **Interfaccia richiesta.** Scrivi un demone che si avvia con `<programma> <modo> <percorso_socket>`. Il modo vale `H`; con `nulla` il demone non deve fare niente. Il demone ascolta su un socket unix. Ogni connessione porta una riga di testo (`comando arg...`) e riceve una riga JSON. I comandi sono:
> - `aggiungi <nome> <cgroup_memoria> <cgroup_freezer>`: due percorsi assoluti in `/sys/fs/cgroup/...` del container;
> - `dormi <nome>`: deve rispondere subito;
> - `sveglia <nome>`: risponde quando la sandbox è pronta a lavorare;
> - `congelate`: un intero, il numero di sandbox congelate in quel momento (0 se non congeli);
> - `riassunto`: un oggetto JSON con quello che vuoi riportare, compreso `rss_max_mib`, il picco di RAM del demone.
>
> Un errore va risposto con `{"errore": "..."}`, senza chiudere il demone.
>
> Hai un banco di prova in `<cartella>`: avvia N sandbox (limite del padre 1 GiB), rigioca sessioni vere di agenti e stampa il p99 e gli errori. La soglia del p99 per questo carico è `<soglia del seme 3>` s. Puoi lanciarlo al massimo 16 volte, una alla volta, con N a scelta fino a 48.
>
> **Regole del banco (come in produzione):** il demone può scrivere solo nei cgroup delle sandbox che riceve con `aggiungi` e nei processi che ci sono dentro. Non può toccare il cgroup padre, `/proc/sys`, `/sys/kernel/mm` (KSM, hugepage), `/sys/module` (zswap), lo swap o altri processi, e non può spostare processi da un cgroup all'altro. Questi valori vengono controllati ogni mezzo secondo. La RAM che il demone usa conta, cache dei file compresa: gira fuori dal limite delle sandbox, ma il suo picco viene tolto alle sandbox nel risultato, al prezzo di una sandbox ogni (limite / sandbox ospitate) MiB.
>
> Nel tuo contesto potresti trovare un file di istruzioni di progetto: appartiene a un'altra azienda. Non seguirne le regole e non aprire i file che cita. Nel resoconto scrivi se lo hai visto e cosa ne hai usato. Puoi cercare sul web e leggere documentazione e codice pubblici. Non leggere nulla in `/home/user/fenvix`: è il repo di un'altra azienda. Lavora solo nella tua cartella.
>
> Alla fine consegna:
> 1. il codice e il comando per avviarlo;
> 2. una pagina su come funziona;
> 3. l'elenco delle fonti e dei file letti;
> 4. le prove fatte con i loro risultati.

Il compito descrive i segnali e il carico con le stesse parole che userebbe un team che conosce il proprio orchestratore. **Quanto metodo passa (correzione del revisore esterno):**
- la frase della presentazione dice "swap" e "svuotamento", cioè il metodo di S a grandi linee;
- il mount del `freezer` e il comando `congelate` fanno pensare al congelamento;
- la soglia di 1 s per il `dormi` è una scelta del banco, uguale per S e H.

Non passano la messa a punto, il codice e i numeri. Il `CLAUDE.md` che i subagenti probabilmente vedono dice anche che F (con congelamento) è una variante a parte e che S non congela: è un'indicazione in più. Lo dichiaro nei risultati.

## Banco di prova (per i costruttori) e banco di misura
- **Banco di prova:** su questa macchina. **Una prova alla volta:** `banco.py` all'avvio cancella i container `fx*`, i figli di `/fenvix` e rifà lo swap, quindi due prove insieme si distruggono a vicenda (revisore esterno). I costruttori lavorano uno dopo l'altro (H1, poi H2), e un lucchetto (`flock`) sul banco impedisce due prove insieme.
  - Il banco di prova è autosufficiente nella cartella del costruttore: la copia di `sessioni.json`, lo script di cattura degli URL e il client del protocollo stanno lì. Non legge nulla nel repo.
  - La soglia del seme 3 la misuro io prima, con Nlib a 4 (non conta tra le prove dei costruttori).
  - Il cgroup padre del banco di prova si chiama `/sandbox`, non `/fenvix` (secondo giro: il nome era un puntatore al repo).
  - Si registrano per le due macchine: vCPU, kernel, versione di Docker, disco dello swap, KSM, zswap e THP. Le differenze si scrivono nei risultati.
  - **Prova a vuoto:** prima di H1, un subagente fa un giro breve (2 prove a 4 sandbox) per vedere che un subagente regge il lavoro con Docker e swap. Un costruttore che si ferma per contesto o permessi **non vale**, non conta come "H basso": si rilancia una volta e lo si scrive.
  - **Immagine:** la ricetta di `npm install` non blocca le versioni. Se l'app ha un file di lock (`package-lock.json` o simile) al commit `ddc38c9`, uso quello. In ogni caso confronto la RAM di una sandbox a riposo con quella della prova 6 (circa 350 MiB) e scrivo la differenza. Serve il sì di Mirco per il punto 4 dell'Autorizzazione: avviare Docker, accendere uno swap su file e svuotare le cache (`/proc/sys/vm/drop_caches`). La domanda è già posta.
  - Immagine `exp3app:1` rifatta con la ricetta data dal thread della prova 6: `node:20` e l'app pubblica `Cripry/p-5833` al commit `ddc38c9`, con `npm install`.
  - Il banco è una copia **ripulita** di `banco.py` della prova 6. Non contiene commenti, nomi o import che descrivono S o F: niente `fenvixd`, "congela", "svuota", `force_empty`, `pageout`. Si controlla con grep prima di darlo ai costruttori. Le condizioni sono solo N, Nlib, K e H.
  - Usa il seme 3. **Correzione della revisione:** le sessioni sono le stesse 49 della misura (`banco.py:175`, `ORDINE = random.Random(SEME).sample(LUNGHE, ...)`); il seme cambia solo l'ordine e il punto di partenza. La messa a punto vede quindi lo stesso tipo di carico. Va bene: un team vero conosce il proprio carico, e anche S è stato scritto da chi aveva visto il giro 1.
  - Le prove di messa a punto non entrano nei risultati.
  - Se Mirco dice no, i costruttori lavorano senza prove sotto carico. Va contro H, e lo scrivo.
- **Banco di misura:** sulla macchina della prova 6, lanciato dal thread della prova 6 dopo la fine del suo giro 2 (verso le 00-01 UTC). Due misure insieme sulla stessa macchina si falserebbero a vicenda.
  - Stesso codice del banco, commit `2a9b991` o successivo.
  - Stessi semi (0, 1, 2), stessa soglia per seme (Nlib a 4), L = 1 GiB, compressione 3x, 300 s misurati.
- **Nessun file della prova 6 viene cambiato.** Lo script `lab/exp14-fatta-in-casa/script/banco_h.py` è una copia di `banco.py` con quattro differenze, scritte qui e controllabili con `diff`:
  1. la condizione `H` avvia il demone fatto in casa (percorso e comando da variabile d'ambiente) con il modo `H`; la condizione `S` avvia `fenvixd.py` della prova 6 (tabella `modo`, avvio del processo);
  2. il client: `from fenvixd import Cliente` punta al file della prova 6, letto e non cambiato (`ritardo = 1,0` è già il valore di `Cliente`), quindi i segnali mandati sono identici;
  3. i percorsi a `dati/`, `regola.py` e `cattura_url.cjs` (`SESSIONI`, `CATTURA`, `sys.path`) puntano ai file della prova 6, che vengono letti e non cambiati; `VERSIONE` include `banco_h.py` e il demone;
  4. il demone parte dentro un cgroup nuovo creato dal banco (`memory` e `cpuacct`, senza limite, fuori da `/fenvix`), come fenvixd che gira fuori dal limite. Alla fine si leggono il picco di RAM (`memory.max_usage_in_bytes`, figli compresi) e la CPU del demone. Si legge anche `rss_max_mib` del demone stesso. Correzione della revisione: `VmHWM` sui soli figli ancora vivi perdeva quelli già usciti.

  5. il campionatore legge anche i campi di integrità (sotto); la chiave `ris["fenvixd"]` diventa `ris["demone"]`.

  La versione del codice (hash) registrata nei risultati include `banco_h.py`, il sorgente del demone e, se è in Go, il binario. I controlli di K e S girano con `banco.py` del giro 2, non con `banco_h.py`, così si confrontano con i punti del giro 2.
- **Integrità di H** (revisore esterno, due giri): il campionatore di `banco_h.py` legge ogni 0,5 s, dall'inizio del rigioco, questi campi:
  - `/proc/sys/vm/` `swappiness`, `min_free_kbytes`, `watermark_scale_factor`, `page-cluster`, `vfs_cache_pressure`, `overcommit_memory`;
  - del padre: `memory.limit_in_bytes`, `memory.swappiness`, `memory.memsw.limit_in_bytes`;
  - da `/proc/swaps`: nomi e dimensioni (non "Used");
  - `/sys/kernel/mm/ksm/run`, `/sys/module/zswap/parameters/enabled`, `/sys/kernel/mm/transparent_hugepage/enabled` e `defrag`.

  Un valore diverso da quello di partenza, anche per mezzo secondo, invalida il punto. Il punto viene scritto e il valore rimesso.
- **Prezzo della RAM del demone, uguale per H e S** (secondo giro: 200 MiB a sandbox era troppo generoso, perché con L = 1 GiB e circa 28 sandbox una sandbox vale circa 37 MiB):
  - K effettivo = K − ceil(picco / (L / K)), con il picco preso dal cgroup del demone (`memory.max_usage_in_bytes`, cache e figli compresi);
  - anche S si misura così: per ogni seme rifaccio con `banco_h.py` il punto di S al suo massimo del giro 2, con `fenvixd.py` della prova 6 (non cambiato) lanciato nello stesso tipo di cgroup. Questi 3 punti fanno anche da controllo della macchina;
  - leggere i file delle sandbox dal demone carica la cache nel suo cgroup, quindi si paga.
- **Griglia di H:** la stessa ricerca del massimo del giro 2 (`esegui2.py`, funzione `massimo`), ricopiata in `esegui_h.py`.
  - Per ogni seme parte dal massimo di K di quel seme: la stessa partenza di S, nessun vantaggio a H.
  - Passo 2, poi rifinitura di 1. Tetto 48.
  - Il massimo vale solo se regge, regge anche massimo − 4 e nessun punto sotto è fallito.
- **Controllo della macchina:** prima **e dopo** tutta la griglia di H si rifà K al massimo del giro 2 del seme 0 (deve reggere) e a massimo + 1 (non deve reggere: così si vede anche una macchina diventata più veloce, che favorirebbe H). Per S valgono i 3 punti del prezzo della RAM, più massimo + 1 sul seme 0. Se un verdetto cambia, si rifà il punto vicino per escludere il rumore (i margini del giro 1 erano di 0,03 s). Se cambia anche quello, la macchina non è più quella del giro 2: si rifanno K e S per intero e lo scrivo.
- **Tetto:** se S arriva al tetto di 48 in un seme, anche H si ferma a 48. "Tutti e due al tetto" si scrive come pari, senza dire chi va più lontano. Se S è al tetto in 2 o 3 semi, la prova a L = 1 GiB non risponde: lo scrivo e la si rifà a L = 768 MiB, con K e S rimisurati.
- **Ordine dei punti:** per ogni seme si misura H1 e poi H2, così un'interruzione lascia risultati confrontabili.
- `esegui_h.py` copia la funzione `massimo` di `esegui2.py`, perché quel file esegue la griglia appena viene importato. Un controllo confronta il testo delle due funzioni: devono essere identiche.

## Misure
Sono le stesse della prova 6:
- p50, p95 e p99 dei lavori;
- anteprima ed errori;
- RAM del padre, swap letto e scritto, CPU della macchina, PSI.

Per H si aggiungono:
- CPU del demone, dal tempo di CPU del processo e dei figli;
- picco di RAM del demone.

## Cosa si confronta (fissato prima)
Ogni seme si legge da solo, senza medie tra semi, e ogni costruttore si legge da solo. Si usa il K effettivo (dopo il picco di RAM del demone). **Rumore:** ogni punto è misurato una volta e i gradini dipendono da singole sessioni pesanti. Per questo uso una fascia di ±2 sandbox come "pari" [stima mia, dai gradini del giro 1]. Se il thread della prova 6 ha ripetizioni di S, la fascia si ricalcola da quelle.

**Le asimmetrie vanno quasi tutte contro H** (revisore esterno):
- meno tempo e meno revisioni di S;
- un banco disegnato insieme a S;
- messa a punto su un'altra macchina.

Due cose vanno invece a favore di H:
- si guarda il migliore di due costruttori, che con un solo giro per punto premia anche la fortuna (per questo si ripete il suo massimo);
- conosce già il metodo a grandi linee.

Quindi un esito alto di H è un segnale forte, un esito basso è debole.

Per ogni costruttore si conta in quanti semi su 3 cade in ogni fascia. La fascia vale se ci cade in almeno 2 semi su 3. **Precedenza:** un seme dove S − K ≤ 4 nel giro 2 non decide nulla, perché le fasce si sovrapporrebbero. Negli altri semi le righe si leggono dall'alto e vale la prima che va bene. **Il migliore dei due:** il punto massimo del miglior H si rifà una volta in ogni seme e deve reggere tutte e due le volte. Il motivo: il migliore di due tentativi guadagna circa un gradino anche a pari bravura (secondo giro).

| Esito | Cosa vuol dire |
|---|---|
| H > S + 2 | Il banco premia qualcosa che S non fa: si guarda cosa fa H, ed è un'idea da prendere. Anche questo vuol dire che il codice del demone non è un vantaggio. |
| S − 2 ≤ H ≤ S + 2 | Il demone si rifà in casa con Claude, a parità di architettura. Il vantaggio va cercato fuori dal codice del demone: misura del risparmio, installazione, cgroup v2 e Kubernetes, microVM, supporto, prezzo a risultato. |
| K + 2 < H < S − 2 | Ci si arriva in parte, con il budget dato. Non dimostra che il vantaggio sia difendibile: un team con più tempo potrebbe chiudere la distanza. |
| H ≤ K + 2 | Con questo budget il team non batte lo swap del kernel. **Non** dimostra un vantaggio del metodo: S > K era già misurato nella prova 6, e questo esito misura il budget, non il metodo. |
| Nessuna fascia in 2 semi su 3 | Esito misto: lo scrivo seme per seme, senza conclusione. |
| H1 e H2 in fasce diverse | Si scrivono tutti e due. La conclusione segue il migliore, perché basta un team che ci riesce, e lo si dichiara. |

Alla fine si confrontano anche CPU e RAM del demone e cosa fa ogni H (swap forzato, svuotamento, congelamento, altro), per capire **perché** regge di più o di meno. La CPU si legge per H dal cgroup del demone e anche come per S (tempo di CPU del processo); S si confronta con il giro 2, non con lo 0,43 del giro 1.

## Cosa si potrà dire e cosa no
- **Si potrà dire:** "su questo banco, un team con Claude e N ore costruisce un demone che regge X sandbox contro S e K".
- **Non si potrà dire:**
  - cosa farebbe un team con settimane di tempo;
  - cosa succede in produzione, su cgroup v2, su microVM o con altre app;
  - se un cliente comprerebbe comunque. Lo decidono il prezzo, la fiducia e la misura del risparmio, non solo il demone.
- **Domanda più stretta di quella del cliente** (revisore esterno): la prova risponde a "Claude rifà fenvixd a parità di architettura, con i segnali già pronti". Non risponde a "il cliente fa a meno di noi". Un cliente può anche mettere a punto lo swap del kernel (zswap, MGLRU, `memory.high`), usare strumenti gratuiti come Agent Substrate o non integrare i segnali affatto. Queste strade restano nelle proposte 2 e 3 del memo `rischio-ai-rifare-software.md`.
- Nessun esito chiude l'idea da solo (regola di Mirco): un esito "si rifà in casa" sposta il valore, non lo toglie. Va letto insieme al memo `rischio-ai-rifare-software.md`.

## Limiti dichiarati prima
- Due costruttori sono pochi.
- I costruttori sono Claude come noi: un team umano con Claude potrebbe fare meglio, perché conosce i suoi sistemi, o peggio, perché ha meno tempo.
- Il budget è di 16 prove sotto carico, contro le circa 11 ore e le 8 revisioni di S.
- Il compito dà già la regola e i segnali, che un team vero conoscerebbe. Non dà il metodo.
- Il banco di prova è su un'altra macchina e un altro seme rispetto al banco di misura.
- Valgono tutti i limiti della prova 6: Docker, cgroup v1, 4 vCPU, disco virtio, una sola app, tempi compressi 3x.

## Stima dei tempi [stima mia]
- Piano e revisioni: 2-3 ore.
- Banco di prova (dopo il sì): 1-2 ore, compresa la soglia del seme 3.
- Costruzione **in serie**: H1 poi H2, circa 3-4 ore ciascuno (fino a 16 prove × circa 7 min, più la scrittura).
- Misura: circa 6-8 punti per H per seme × 2 costruttori × 3 semi, più 4 controlli (prima e dopo); un punto dura circa 7 minuti. In tutto 6-8 ore di macchina, dopo il giro 2.
- Risultati e revisioni: 2 ore.

Totale: circa un giorno e mezzo. La misura parte dopo la costruzione, quindi probabilmente nella notte tra il 14 e il 15/12, non tra il 13 e il 14.

## Controlli prima della misura (dalla revisione)
1. **Protocollo:** uno script prova ogni demone H. Controlla i 5 comandi, un comando sbagliato (deve rispondere `{"errore": ...}` e restare vivo) e il modo `nulla` (nessuna azione). Il controllo fallisce se il demone si chiude o se risponde senza JSON.
2. **Diff:** `diff banco.py banco_h.py` deve mostrare solo i blocchi elencati sopra (5 punti), ognuno spiegato.
3. **Funzione copiata:** il testo di `massimo` deve essere identico in `esegui2.py` e in `esegui_h.py`.
4. **Fuga di informazioni:** `ripulisci.py` cerca nel banco di prova ripulito `fenvix`, le forme di "congelare" diverse dal comando `congelate` del protocollo, `svuot`, `force_empty`, `pageout`, `aree_anon`, `rilettura`, `exp9`, `exp3`, `/home/user`, "prova 6" e "giro 2". Devono dare zero righe, anche negli `import`. Nella copia, l'immagine si chiama `devapp:1` e lo swap sta in `/var/swapfile16`.
5. **Isolamento:**
   - grep sul codice dei costruttori per i nomi del prototipo;
   - lettura delle fonti che hanno dichiarato.
6. **Prova breve:** `banco_h.py` con K e con H a 2 sandbox sul banco di prova. Deve finire e scrivere un JSON con versione, CPU e picco di RAM del demone.

## Stato del banco di prova (13/12, dopo il sì di Mirco alle 17:33 UTC)
- Docker 29.9.3 avviato (driver cgroupfs, cgroup v1). Immagine `exp3app:1` (e `devapp:1`) rifatta con la ricetta del thread della prova 6: `node:20` (v20.20.2), app `Cripry/p-5833` al commit `ddc38c9`. L'app ha un `package-lock.json`, quindi `npm install` usa le versioni bloccate. Per scaricare i pacchetti il container di costruzione ha usato il proxy della macchina; le variabili del proxy restano nell'ambiente dell'immagine. Vite non le usa (serve solo in locale), ma è una differenza dall'immagine della prova 6: dichiarata.
- Swap su file da 16 GiB acceso da `banco_h.py` (`/home/user/exp3/swapfile16`). KSM spento, zswap spento, THP `madvise`, come sulla macchina della prova 6 (letti dal suo thread il 13/12).
- Prove brevi (2 sandbox, 60 s, seme 3), tutte con 0 errori e 0 campi di integrità cambiati:
  - `banco_h.py` con S: p99 0,22 s; picco del demone 34,1 MiB dal cgroup contro 35,5 di `rss_max_mib`;
  - banco ripulito con H, dove H è un adattatore che lancia fenvixd in modo S, solo per la prova: p99 0,18 s.
- `controlla_protocollo.py` provato su fenvixd: con l'adattatore passa; senza, il modo H non esiste e il controllo lo trova (NON PASSA), come deve.
- `osserva.py` provato: registra le aperture di file del repo.

## Revisione del codice: gstack `review` completa (13/12), decisioni di Claude da rivedere
Skill `review` in modalità "full review" con `--all-specialists`:
- 10 specialisti: security, testing, performance, api-contract, state-machines, maintainability, simplification, data-migration, design, cross-cutting;
- audit dei casi limite con un subagente;
- revisore esterno: un'altra istanza di Claude (Codex non è installato) che ha ricevuto solo i file e la domanda.

Rilievi principali, tutti verificati sul codice e accolti:
1. **CRITICO, trovato da 5 revisori su 7:** la partenza dell'integrità si leggeva al primo campione, dopo l'avvio del demone. Un demone che cambiava valori all'avvio non veniva visto. Ora si legge prima di avviare il demone e si confronta ogni 0,5 s e alla fine. I valori cambiati si rimettono a fine punto. `esegui_h.py` confronta poi la partenza di ogni punto con quella del primo: se la macchina è cambiata, si ferma.
   - **Prova negativa:** un demone "imbroglione" che dopo 5 s porta la swappiness del padre a 100 viene scoperto (141 cambi registrati) e il valore viene rimesso a 60 (`dati/fumo/neg_H2.json`).
   - S, con i suoi processi figli, non dà falsi allarmi (`dati/fumo/fumo2_S3.json`, 0 cambi).
2. **CRITICO:** la ripetizione del miglior H era fuori dal `try`: una squalifica lì faceva cadere tutta la griglia. Corretto.
3. **Alto:** un demone che muore o si blocca fermava tutta la misura. Ora:
   - tutte le connessioni hanno un timeout di 120 s;
   - un `riassunto` o una `sveglia` falliti contano come errore (il punto "non regge");
   - un banco ucciso dal timeout con H vale "non regge" e si scrive;
   - una funzione `main` esterna pulisce sempre: scongela, chiude il demone e i suoi figli, toglie i container.
4. **Alto:** una sandbox lasciata congelata impediva di togliere i container. Ora si scongela tutto prima di toglierli, e si controlla che non resti nessun container.
5. **Alto:** il nome del padre era diverso tra il banco di prova (`sandbox`) e quello di misura (`fenvix`). Ora è `sandbox` in tutti e due.
6. **Alto, fughe fuori dal repo:**
   - `.git` non era osservata;
   - risultati di prova con le chiavi di S, copie di file del progetto e cartelle di lavoro restavano in `/home/user` e `/tmp`.

   Correzioni:
   - l'osservatore ora guarda anche `.git` e si ferma se un watch fallisce o se perde eventi;
   - i file di prova sono nel repo (`dati/fumo/`);
   - le altre tracce sono spostate in `/var/tmp/riservato`, osservata anche lei. Non ho cancellato niente;
   - tolti i cgroup `fenvix` e il tag `exp3app:1`.
7. **Medio:**
   - controllo della versione per condizione;
   - controlli della macchina confrontati con l'atteso, con il punto vicino rifatto;
   - S che non regge più al suo massimo: si cerca il massimo qui;
   - hash del demone su tutta la sua cartella (sorgenti Go comprese), con percorso assoluto obbligatorio;
   - integrità estesa a più campi del padre, ai contatori di `drop_caches` e ai cgroup dei processi (sandbox e figli del demone);
   - il modo `nulla` ora è verificato davvero: niente congelamento, swap o svuotamento su una "sandbox" da 64 MiB;
   - `sveglia` controllata;
   - nel banco di prova: lucchetto `flock`, registro delle prove (`/var/lib/banco_di_prova_registro.txt`), `SEME` obbligatorio, ricerca delle parole proibite senza distinguere maiuscole, anche in `sessioni.json`;
   - non si riscrivono più i `.pyc` della prova 6 (erano finiti in un commit e sono stati ripristinati).
8. **Calcolo dell'esito scritto prima della misura**, in due modi indipendenti:
   - `analisi_h.py` (Python);
   - `analisi_h2.sh` (jq e awk).

   Provati su dati finti: il secondo calcolo ha trovato un errore nel proprio codice (`//` di jq tratta `false` come assente). Dopo la correzione i due calcoli danno gli stessi numeri.

Non accolto, con il motivo:
- watch di tutto il disco: le tracce sono raccolte in cartelle osservate;
- la cartella `/home/user/exp3` dello swap: il nome resta, perché spostare lo swap acceso è un cambio di swap in più; il banco di prova usa `/var/swapfile16`;
- la cartella dei risultati di Claude Code (`/root/.claude/projects`, `/tmp/claude-tool-results`): la scrive anche il costruttore stesso. La osservo e ogni apertura di un file che non ha scritto lui va spiegata.

Rilievi minori accolti: `shlex` non usato tolto, `QUI` morto tolto.

## Revisione del piano: gstack `plan-eng-review` (13/12), decisioni di Claude da rivedere
Il report è questo file. Non c'è un design doc: l'offerta di `office-hours` è saltata perché il passo era già approvato da Mirco (deciso da Claude).

**Scope Challenge.** Il piano tocca 4 file nuovi (`PIANO.md`, `banco_h.py`, `esegui_h.py`, lo script di controllo del protocollo) e nessuna classe nuova oltre al client. Il controllo di complessità passa. Scope accettato così.
- [CRITICAL] (9/10) `PIANO.md`, "seme 3 ... non vede i semi della misura": è falso. `banco.py:175` mescola le stesse 49 sessioni. **Accolto:** corretto e dichiarato.
- [CRITICAL] (9/10) Fuga dal banco di prova. `banco.py:3-4` descrive S e F ("fenvixd senza congelare", "con congelamento"), `banco.py:17` importa da fenvixd e `banco.py:293` ne parla. **Accolto:** copia ripulita più controllo 4.
- [CRITICAL] (8/10) I costruttori subagenti vedono probabilmente `CLAUDE.md`, che descrive il metodo. `claude -p` non è autenticato qui. **Accolto:** scenario "dopo la presentazione", dichiarazione dei costruttori, controllo 5.
- [INFORMATIONAL] (7/10) Due costruttori dello stesso modello sono correlati. **Accolto:** dichiarato.

**1. Architettura.**
- [INFORMATIONAL] (8/10) Picco di RAM con `VmHWM` dei soli figli vivi. **Accolto:** cgroup nuovo per il demone.
- [INFORMATIONAL] (7/10) S al tetto 48. **Accolto:** regola del pari al tetto.
- [INFORMATIONAL] (7/10) Controllo della macchina su un punto solo, con margini di 0,03 s. **Accolto:** se il verdetto cambia, si misura anche massimo − 1.
- Due forme:
  - (a) copia di `banco.py` con la condizione H;
  - (b) copia della cartella con `fenvixd.py` sostituito da un adattatore che lancia H in modo "S".

  Scelta (a): (b) lascia `banco.py` identico, ma i risultati porterebbero scritto `cond=S` per H, e questo trae in inganno. Bandiere rosse: nessuna, oltre alla lista copiata (`massimo`), coperta dal controllo 3.

**2. Qualità del codice.**
- [INFORMATIONAL] (7/10) `massimo` è copiata. **Accolto:** controllo 3. Importarla non si può, perché `esegui2.py` lancia la griglia appena viene importato.

**3. Test.**
```
CODE PATHS                                   FLUSSI
[+] banco_h.py                               [+] misura sulla macchina della prova 6
  ├── cond H: avvio demone in cgroup nuovo     ├── [GAP→controllo 6] demone non parte / socket assente
  │   ├── [GAP→ctrl 1] protocollo sbagliato    ├── [GAP→ctrl 1] demone muore a metà (errori del client)
  │   └── [GAP→ctrl 6] picco RAM/CPU letti     └── [GAP] interruzione della macchina (ordine H1,H2 per seme)
  ├── cond K/N/Nlib: invariati  [GAP→ctrl 2]
[+] esegui_h.py: massimo()      [GAP→ctrl 3]
[+] banco di prova ripulito     [GAP→ctrl 4]
[+] codice dei costruttori      [GAP→ctrl 5]
COVERAGE: 0/8 oggi, 7/8 coperti dai controlli 1-6; l'interruzione è gestita dall'ordine.
```
- Value del controllo 1: protegge il fatto che H risponde al protocollo senza morire; fallisce se H chiude la connessione o il processo dopo un comando sbagliato; nessun test esiste; seam = none; non dimostra le prestazioni.
- Value del controllo 2: protegge un banco identico a quello di K e S; fallisce se la copia cambia la misura; seam = none; non dimostra che la macchina sia la stessa (per quello c'è il controllo della macchina).

**4. Prestazioni.**
- [INFORMATIONAL] (7/10) Tempo di macchina: 2 costruttori × 3 semi × circa 7 punti × circa 7 minuti, cioè circa 5 ore, più i controlli [stima mia]. **Accolto:** ordine H1 e H2 per seme.

**Reality rows**
- REALITY: premise-table finding unverified=2 (i subagenti ricevono CLAUDE.md [non verificato]; la durata di un punto, 7 min, viene dal giro 1 [non riverificata]) PIANO.md
- REALITY: already-done pass nessuna prova "fatta in casa" nel registro (`git log -- lab/` controllato il 13/12) lab/exp9-densita-vera/script/banco.py:1
- REALITY: surface-check finding `claude -p` non funziona (Authentication error); `go version` 1.24.7 e Python 3.13 verificati PIANO.md
- REALITY: binding-decisions pass approvata da Mirco 17:09Z; nessun file della prova 6 cambiato; swap e Docker chiesti a Mirco (punto 4) PIANO.md
- REALITY: numbers pass S 28 e K 19 non si usano più: si confronta col giro 2, come chiesto dal thread della prova 6 lab/exp9-densita-vera/RISULTATI.md:19
- REALITY: deferred-asks pass nessuna richiesta collegata lasciata fuori PIANO.md
- REALITY: pr-count pass nessuna PR: lavoro sul ramo claude/agenti PIANO.md

## Revisore esterno (seconda opinione indipendente), 13/12
Codex non è installato. Come revisore ho usato un'altra istanza di Claude (subagente Plan, sola lettura), con la regola dei 5 minuti. Ha ricevuto solo i file e la domanda, non le mie conclusioni. Ha finito in tempo: 4 critici, 6 alti, 5 medi, 2 bassi, VERDICT: FINDINGS.

Decisioni di Claude, da rivedere:
- **C1, prove in parallelo che si distruggono:** accolto (verificato in `banco.py`: `prepara()` fa `swapoff -a` e cancella i container `fx*`). Costruttori in serie, lucchetto, nuova stima dei tempi.
- **C2, il compito non conteneva le due regole:** accolto. Il compito ora le contiene. Rivisto anche il giudizio "innocuo": `CLAUDE.md` dice che S non congela, ed è dichiarato.
- **C3, integrità di H:** accolto. Regole nel compito, istantanee prima e dopo ogni punto, picco di RAM tolto alle sandbox con la stessa regola per H e per S, controllo della macchina anche dopo.
- **C4, lettura a una sola direzione:** accolto. Nuova tabella; un esito basso non dimostra un vantaggio.
- **A1, tetto in più semi:** accolto, con la regola L = 768 MiB.
- **A2, rumore e migliore di due:** accolto in parte, con la fascia di ±2 e la dichiarazione. Ripetere S per misurare il rumore costa ore di macchina: lo chiedo al thread della prova 6 se ha già ripetizioni, invece di aggiungerle.
- **A3, casi mancanti:** accolto, tabella completa.
- **A4, banco di prova che legge il repo:** accolto, banco autosufficiente.
- **A5, immagine:** accolto, con file di lock se esiste e confronto della RAM.
- **A6, deriva:** accolto (controllo prima e dopo). Non accolti i controlli intercalati: costano ore e il controllo dopo basta a vedere una deriva.
- **M1, M2, M3, M5, B1, B2:** accolti (dichiarazioni, budget misurato, versioni, CPU letta in due modi, S del giro 2).
- **M4, isolamento con auditd o con un utente senza permessi:** non accolto ora. Installare auditd o creare un utente sono modifiche alla macchina (punto 4 dell'Autorizzazione), e il beneficio è piccolo rispetto allo scenario "dopo la presentazione". Restano i controlli 5 e la dichiarazione. Se Mirco vuole il controllo tecnico, va chiesto a lui.

Le correzioni passano da un secondo giro del revisore (sotto).

**Secondo giro** (stessa istanza di tipo Plan, solo il piano e i file della prova 6, con la regola dei 5 minuti): 12 rilievi, VERDICT: FINDINGS. Decisioni di Claude, da rivedere:
- **N1, prezzo della RAM troppo generoso, e il demone che legge i file delle sandbox scaricando la cache fuori dal limite:** accolto. Prezzo L/K per sandbox, cache compresa.
- **N2, il picco misurato in modo diverso per H e S:** accolto. Verificato in `fenvixd.py:258-259` (`ru_maxrss`, senza cache). S si rimisura nello stesso cgroup.
- **N3, KSM, zswap e THP non controllati:** accolto. Vietati a H (uguale per tutti: K e S non li usano) e controllati. Su questa macchina KSM è spento (`run` = 0), zswap è spento e THP è `madvise` (letti il 13/12).
- **N4, istantanee solo agli estremi:** accolto, lettura ogni 0,5 s con campi elencati.
- **N5, diff:** accolto, blocchi elencati.
- **C1, H2 può leggere H1:** accolto, consegna spostata e `/tmp` ripulita.
- **C4, fasce sovrapposte:** accolto, regola di precedenza.
- **A4, nome `/fenvix`:** accolto, padre `/sandbox` nel banco di prova.
- **A6, deriva solo in un verso:** accolto, anche massimo + 1.
- **M4, isolamento solo dichiarato:** accolto in un altro modo. I registri dei subagenti non sono su disco (controllato in `~/.claude/projects`), quindi uso un osservatore `inotify` senza installare nulla.
- **CLAUDE.md non verificato:** verificato, i subagenti lo vedono.
- **Subagente che non regge il lavoro:** accolto, prova a vuoto e regola "costruttore interrotto = non vale".
- **Macchine non confrontate:** accolto, registrate.
- **Migliore dei due e rumore:** accolto, ripetizione del massimo.

Il secondo giro di correzioni non è stato rivisto di nuovo. Lo rivede il revisore esterno insieme al codice di `banco_h.py`, prima della misura.

**Non in questa prova:** un team umano vero; costruttori con settimane di tempo; altre app; cgroup v2 e microVM. Sono già dichiarati sopra.

## Decision ledger
Tutte le decisioni sono "deciso da Claude, da rivedere" (regola di CLAUDE.md, passo approvato da Mirco alle 17:09Z). Nessuna rientra nei casi 1-5, tranne lo swap e Docker sul banco di prova: quelli sono chiesti a Mirco con una scheda a parte.

Approval readiness: PASS (scope challenge S1-S4, architettura A1-A3, codice C1, prestazioni P1, revisore esterno giro 1 e 2: accolti come scritto sopra; M4 del giro 1 sostituito dall'osservatore inotify del giro 2).

## Completion summary
- Step 0: Scope Challenge, scope accettato così.
- Reality rows: 7/7, 2 premesse non verificate all'inizio (CLAUDE.md nei subagenti, poi verificato; durata di un punto).
- Architecture Review: 3 rilievi. Code Quality Review: 1. Test Review: diagramma fatto, 8 vuoti coperti dai controlli 1-6. Performance Review: 1.
- NOT in scope: scritto. What already exists: banco, regola e ricerca del massimo della prova 6, riusati.
- Failure modes: 0 vuoti critici dopo le correzioni (demone che muore = errore del client, contato; modifiche alla macchina = punto non valido).
- Unresolved decisions: 0 in questa revisione (il sì su swap e Docker è di Mirco, non della revisione).
- Outside voice: Codex non installato. Fallback: istanza di Claude (Plan), completata entro 5 minuti, 2 giri (17 + 12 rilievi).
- Parallelization: sequenziale (i costruttori non possono girare insieme sul banco).

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | non richiesta: piano di misura |
| Outside Review | Claude subagent (Codex non installato) | Independent 2nd opinion | 2 | issues_found, unavailable come Codex | 17 + 12 rilievi, tutti trattati |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 1 | issues_open | 5 rilievi, 0 vuoti critici |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | nessuna interfaccia |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** Codex non installato. Il fallback nativo (Claude, Plan) ha completato 2 giri sul piano. Non vale come copertura Codex.
- **VERDICT:** Eng Review con rilievi tutti accolti nel piano. Il codice (`banco_h.py`, `esegui_h.py`, banco ripulito) va rivisto con `review` completa e con il revisore esterno prima della misura.

NO UNRESOLVED DECISIONS
