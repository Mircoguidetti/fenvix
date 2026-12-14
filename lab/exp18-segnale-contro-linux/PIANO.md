# Prova 18: il segnale dell'agente libera più RAM di Linux da solo e di un regolatore esterno? (piano)

Richiesta di Mirco del 14/12/2026 ("fai la misura", thread del progetto). Scelte di dettaglio: decise da Claude, da
rivedere. Etichette come in `docs/handoff.md`.

## Cosa vendiamo e a chi (una riga)
Liberiamo la RAM delle sandbox degli agenti AI mentre aspettano (il modello o l'utente), ad aziende che fanno girare
quelle sandbox sui propri server.

## Domanda
A parità di rallentamento del lavoro dell'agente, quanta RAM libera in più il **segnale dell'agente** ("sto aspettando
il modello" / "sta arrivando un tool") rispetto a:
- **(a) Linux da solo:** limite di memoria fisso sul cgroup della sandbox, più swap. Nessun regolatore.
- **(b) un regolatore esterno**, che guarda la sandbox da fuori senza segnali, come dice di fare ScaleOps. Due versioni:
  - **B-inattività:** se la sandbox non usa CPU per T secondi, la svuota;
  - **B-pressione (stile senpai):** stringe il limite piano piano finché non vede rallentamenti, poi lo allarga.

Per la richiesta di Mirco del 14/12 ("non sono d'accordo" con un verdetto basato solo sulla RAM), si misurano anche:
- a parità di RAM liberata, il rallentamento: mediana, p95 e p99 del ritardo aggiunto a ogni passo;
- quante volte un passo parte con la sandbox ancora svuotata (ripristino d'urgenza);
- processi uccisi per memoria (OOM), comandi falliti in più rispetto alla prova senza niente.

Il verdetto guarda tutti questi assi insieme, non solo la RAM. Nessun esito chiude l'idea da solo (regola di Mirko).

## Il carico: tracce vere di OpenHands
- Tracce: `/mnt/project-files/agenti/tracce/openhands/deepseek_v4_flash_0731/swe-rebench-v2/` (parquet). Contengono i
  messaggi, il ragionamento e le chiamate ai tool, **ma nessun tempo**. Le cartelle di SWE-agent sono vuote: niente
  SWE-agent in questa prova (lo dico nei limiti).
- Scelta: 10 traiettorie a caso (seme 18) tra quelle con 30-70 passi del primo file parquet: 3 Python, 2 Go,
  2 TypeScript, 3 JavaScript (12 estratte, 3 per linguaggio; ne restano 10 per i limiti di Docker Hub e di tempo),
  con l'immagine Docker disponibile. Si usano quelle la cui immagine si scarica (Docker Hub limita gli
  scaricamenti anonimi). Estrazione: `script/estrai.py` → `dati/traiettorie.json`.
- **Ambiente vero:** ogni sandbox è un container Docker dell'immagine ufficiale SWE-rebench-V2 di quella issue
  (`image_name` del dataset `nebius/SWE-rebench-V2`), senza rete. La cartella della traccia
  (`/workspace/<repo>__1.0`) è un collegamento alla cartella del repo nell'immagine.
- **Il runtime vero di OpenHands è dentro ogni sandbox** (correzione del giro 3: senza, durante le attese la
  sandbox avrebbe tenuto solo cache dei file). `openhands-ai` 0.62.0 (l'ultima versione con il server delle azioni
  "CodeAct", che usa gli stessi tool delle tracce: `execute_bash`, `str_replace_editor`, `think`, `finish`), in un
  ambiente Python 3.12 di conda-forge montato in sola lettura in `/opt/ohrt`. In ogni container gira
  `python -m openhands.runtime.action_execution_server 8000 --plugins agent_skills jupyter --no-enable-browser`
  (i plugin del CodeActAgent; browser spento come nelle tracce, che non hanno tool del browser), con
  `LOCAL_RUNTIME_MODE=1` per far partire il kernel Jupyter senza i percorsi `/openhands` delle immagini ufficiali.
  Sonda: a riposo il server occupa circa 390 MiB, il kernel IPython 340 MiB e il gateway Jupyter 80 MiB (RSS);
  il cgroup della sandbox ha 656 MiB anonimi e 53 MiB di cache, e usa lo 0,4% di un core da fermo.
- **I tool si eseguono davvero, per la stessa strada di OpenHands:** le chiamate ai tool della traccia diventano azioni
  con la funzione di OpenHands `response_to_actions` (CodeActAgent) e si mandano al server con `POST /execute_action`,
  come fa il client di OpenHands. `think` e `finish` non fanno niente. Limite di 180 s per azione.
- La rete esce solo verso il banco: rete Docker `--internal` (niente Internet; il banco parla con il server).
- **I tempi del modello sono una stima** (le tracce non li hanno). Attesa di un passo = TTFT + token prodotti / velocità.
  - token = caratteri (ragionamento + testo + argomenti) / 4 [stima: rapporto medio caratteri/token per inglese e
    codice, non misurato su questo tokenizer];
  - DeepSeek V4 Flash sul servizio di DeepSeek: 98,8 token/s e TTFT 1,29 s. Le tracce hanno molto ragionamento
    (67% dei caratteri, revisore esterno): i token di ragionamento si generano alla stessa velocità, quindi sono
    contati nei token prodotti. La pagina della versione "Reasoning" non si è aperta (errore del sito, 14/12): (mediana delle ultime 72 ore,
    artificialanalysis.ai, pagina "DeepSeek V4 Flash (Non-reasoning) providers", letta il 14/12/2026) [fonte];
  - controllo di sensibilità: il servizio più veloce della stessa pagina (256,2 token/s, 0,96 s).
  - Il TTFT fisso ignora che il contesto cresce: le attese vere sono probabilmente più lunghe. Attese più corte
    sfavoriscono i regolatori che devono indovinare l'attesa (B-inatt), quindi questa scelta favorisce C: va
    compensata con il controllo a attese più lunghe (vedi "Rischi del piano").
- Le attese dell'umano **non ci sono**: SWE-rebench gira senza umano. La prova copre solo le attese del modello, che
  sono quelle corte e difficili (le attese dell'umano, lunghe, favoriscono tutti i regolatori).

## Le condizioni (stesse sandbox, stesso ordine dei passi)
| Sigla | Cosa fa | Manopola provata |
|---|---|---|
| N | niente: nessun limite (riferimento, 3 ripetizioni per misurare il rumore) | — |
| A | limite fisso `memory.limit_in_bytes` = f × picco della sandbox in N, swap libero, swappiness 60 | f = 0,75 / 0,5 / 0,35 / 0,25 / 0,15 |
| A-padre | limite fisso sul cgroup padre `docker` = f × somma delle RAM medie delle sandbox in N, nessun limite per sandbox: il kernel sceglie da quale sandbox ferma togliere (come un server con le sandbox in sovrannumero) | f = 0,75 / 0,5 / 0,35 / 0,25 |
| B-inatt | ogni 100 ms legge la CPU del cgroup (`cpuacct.usage`); dopo T s sotto l'1% di un core svuota la sandbox (stessa azione di C) | T = 0,2 / 0,5 / 1 / 3 s (T piccolo fa scattare lo svuotamento anche nelle pause dentro i comandi: è proprio il costo da misurare) |
| B-press | logica di `tick()` di senpai (`facebookincubator/senpai`, `senpai.py`, copiata) sul `memory.limit_in_bytes` di ogni sandbox; la pressione (µs di attesa) si stima come (fault maggiori + refault dei file) × 77 µs, la latenza media di un fault casuale misurata su questa macchina (cgroup v1: niente PSI per cgroup) | predefiniti senpai (intervallo 6, probe 1%, pressione 10 ms) e veloce (intervallo 1, probe 5%), con `min_size` = 1 MiB (il predefinito di senpai, 100 MiB, impedirebbe di scendere sotto 100 MiB per sandbox e limiterebbe B-press per costruzione), ciascuno con costo per fault 13 µs (rilettura in sequenza, sonda 2) e 77 µs (fault casuale, sonda 3) |
| C | segnale: dopo d secondi dall'inizio di un'attesa del modello svuota la sandbox (se l'attesa non è già finita); alla fine non fa niente (i dati tornano quando servono) | d = 0 / 1 / 2 s |
| C+pre | come C, più "sveglia" mentre il modello scrive gli argomenti del tool (preavviso = token degli argomenti / velocità): rilegge la memoria della sandbox prima del tool | d = quello del C migliore |

- **Svuotare** = la stessa azione per B-inatt, C e C+pre, così cambia solo il *momento*. È l'azione della variante S
  della prova 6: `pageout` (process_madvise MADV_PAGEOUT sulle aree anonime di ogni processo della sandbox) e poi
  `memory.force_empty`, con le funzioni di `lab/exp9-densita-vera/script/fenvixd.py` importate e non cambiate.
  Sonda del 14/12 (`risultati/sonde.txt`): una sandbox con 212 MiB anonimi e 63 MiB di cache scende a 1,5 MiB in
  0,2 s [misurato].
- **Rileggere** (C+pre) = `rilettura` di `fenvixd.py` (legge da `/proc/<pid>/mem` le pagine anonime in swap). Sonda:
  200 MiB in 0,68 s [misurato]. La cache dei file buttata non si rilegge (non si sa quali file serviranno).
- Il preavviso è corto (mediana 0,37 s; il 75% sotto 0,68 s, revisore giro 4) e la memoria anonima da rileggere con il
  runtime è circa 650 MiB (circa 2 s): C+pre finirà la rilettura in pochi passi. È una proprietà vera del segnale
  "tool annunciato", non del banco; a scala 3 il preavviso è 3 volte più lungo.
- Il comando di sveglia di C+pre **non blocca** il tool: se la rilettura non ha finito, il tool parte lo stesso e paga
  i fault che restano (scelta più severa per C+pre di "aspettare la rilettura", che sposterebbe il costo nel tempo).

## Cosa si misura
- **RAM**, ogni 200 ms: `memory.usage_in_bytes` del cgroup padre `docker` (somma gerarchica di tutte le sandbox,
  comprese le pagine di cache attribuite a una sandbox ma usate da un'altra: le immagini condividono gli strati di
  base, vedi revisione F1) e, per ogni sandbox, `memory.usage_in_bytes`, `total_rss`, `total_cache`, `total_swap`.
  Numero principale: **integrale della RAM nel tempo** (GiB·s) del padre, dall'avvio delle sandbox alla fine di tutte
  le traiettorie. Ogni sandbox viene fermata e cancellata appena finisce la sua traiettoria (passo `finish` o ultimo
  passo), così una sandbox finita non pesa su nessuna condizione e una condizione che rallenta paga la RAM del tempo
  in più. RAM liberata = 1 − integrale della condizione / integrale di N (mediana delle 3 ripetizioni di N). Si
  riportano anche gli integrali per sandbox.
- **Lavoro:** tempo di ogni passo di tool, dall'invio alla risposta. La rilettura di C+pre non blocca il tool: il suo costo compare come fault durante il tool.
  Rallentamento = somma dei tempi dei tool / somma in N − 1. Poi ritardo aggiunto per passo (stesso passo, condizione
  meno N, con N = mediana delle 3 ripetizioni): mediana, p95, p99.
- **Ripristini d'urgenza:** passi di tool durante i quali il cgroup della sandbox rilegge memoria buttata:
  `total_pgmajfault` + `total_workingset_refault_file` (la cache dei file buttata si rilegge senza fault maggiori;
  `workingset_refault_anon` si scrive a parte perché uno swap-in conta già come fault maggiore), oltre a quelli dello stesso passo in N: conteggio dei passi con più di 0 e con più di 1.000
  fault in più, e fault totali. Per C+pre anche i passi in cui la rilettura non aveva finito.
- **Errori:** OOM (`memory.oom_control`, `oom_kill`), comandi con codice d'uscita diverso da N, comandi andati oltre 180 s.
- CPU della macchina, swap letto e scritto (`/proc/vmstat`), CPU del regolatore.

## Regola per il verdetto (fissata prima di misurare)
1. Per ogni condizione si prende il punto (valore della manopola) che libera più RAM con rallentamento totale ≤ 5%
   **e** p99 del ritardo per passo ≤ 1 s. Il 5% viene dalla soglia del memo (KILL/CONTINUE). Ogni condizione ha una
   manopola (anche C: il ritardo d), quindi nessuna ha più tentativi per arrivare sotto soglia di un'altra in modo
   sproporzionato; il numero di valori provati si scrive accanto.
   Se una condizione non ha nessun punto sotto soglia, si scrive "nessun punto sotto soglia", si riporta il suo punto
   più vicino con i numeri e si confrontano le curve (punto 4). Se è C a non averlo, si dice quanto manca e cosa
   servirebbe per arrivarci (regola di Mirco sui risultati vicini), senza chiudere niente.
   I punti scelti (il migliore di ogni condizione) si ripetono 3 volte; il p99 si stima anche con un bootstrap sulle
   traiettorie (1.000 ricampionamenti), perché su 425 passi (circa 410 senza think e finish) il p99 dipende da 4 passi.
2. Si confronta la RAM liberata di C (o C+pre) con il migliore di A e con il migliore di B. Rapporto e differenza.
3. A parità di RAM: per A e B si interpola (linearmente tra due valori vicini della manopola) il rallentamento al
   livello di RAM liberata di C, e si confrontano rallentamento totale, mediana, p95 e p99 del ritardo per passo,
   ripristini d'urgenza e OOM. Senza interpolazione si confrontano i punti misurati più vicini (±5 punti di RAM).
4. Si scrivono anche le curve intere (RAM liberata contro rallentamento) di ogni condizione, non solo il punto
   scelto, così si vede se il verdetto dipende dalla soglia del 5%.
5. Il rumore si legge dalle 3 ripetizioni di N: un rallentamento sotto il doppio della differenza tra le ripetizioni
   si scrive "dentro il rumore".
6. Ogni numero esce da `script/analisi.py` ed è rifatto in un secondo modo indipendente (`script/analisi.sh`, awk).

Previsioni scritte prima (per vedere se il banco sorprende):
- A con f basso rallenta molto nei passi di test e build (picchi di memoria), quindi A si ferma a f alto: RAM liberata
  bassa (10-35%).
- B-press con i predefiniti di senpai è troppo lento per traiettorie di 5-10 minuti: libera poco.
- B-inatt con T = 1 s si avvicina a C: perde il primo secondo di ogni attesa e svuota anche durante pause dei comandi.
- C libera di più di B-inatt di 1,1-1,5 volte.

## Rischi del piano (detti prima)
- **Attese corte.** Con 98,8 token/s la mediana delle attese sarà di pochi secondi. I regolatori che aspettano T secondi
  perdono gran parte dell'attesa: un modello più lento (o contesti lunghi, TTFT più alto) li favorirebbe. Per questo
  c'è il controllo di sensibilità e, se il tempo basta, uno con attese più lunghe.
- **Cache dei file condivisa:** una pagina già in cache, caricata da un'altra sandbox o dallo scaricamento
  dell'immagine, non viene contata nella sandbox che la rilegge. Prima di ogni prova si svuota la cache della macchina
  (`/proc/sys/vm/drop_caches`), come nella prova 1 (exp3). Le immagini sono diverse ma condividono strati di base
  (sistema, Python, Node, Go): una pagina di quegli strati è attribuita alla prima sandbox che la legge. Per questo il
  numero principale è la RAM del cgroup padre `docker`, che le conta tutte una volta sola. Lo svuotamento di una
  sandbox non butta le pagine attribuite a un'altra: vale uguale per tutte le condizioni.
- **Comandi non deterministici** (test con tempi, ordine dei file): si vedono nelle 3 ripetizioni di N. Un passo il
  cui codice d'uscita cambia tra le ripetizioni di N viene escluso dalle statistiche per passo (non dai totali), e
  il numero dei passi esclusi si scrive.
- **Attese lunghe (obbligatorio):** le attese stimate sono corte (mediana 2,5 s, 58% sotto 3 s, revisore esterno) e
  dipendono da un modello di tempi non misurato. Si rifà la griglia di C, C+pre, B-inatt, B-press, A-padre e i 2 valori migliori di A con le attese × 3
  (contesti lunghi, modello lento). Il verdetto si scrive per tutte e due le scale.
- **Stima a tavolino prima del banco:** dal file delle traiettorie si calcola quanta parte del tempo d'attesa perde
  B-inatt con T = 1, 3, 10 s rispetto a C (somma di min(attesa, T) / somma delle attese), per le due scale. È un
  numero senza RAM e senza rallentamento: serve a sapere prima il massimo vantaggio possibile di C su B-inatt.
- **CPU condivisa:** 10 sandbox su 4 vCPU. La contesa è uguale per tutte le condizioni, ma il regolatore usa CPU in più.
- **cgroup v1:** niente `memory.high` né PSI per cgroup. A usa `memory.limit_in_bytes` (con lo swap libero si comporta
  come un tetto che manda in swap, non uccide finché c'è swap). B-press usa una pressione stimata. In produzione (v2)
  senpai avrebbe la PSI vera.
- **Il runtime di OpenHands è una versione vicina, non quella delle tracce:** le tracce non dicono la versione;
  0.62.0 ha gli stessi tool. Si riporta la divisione tra memoria anonima e cache durante le attese in N.

## Banco
- Questa macchina: 4 vCPU, 16 GB, kernel 6.18, cgroup v1 (memory, freezer, cpuacct), Docker 29.9 (cgroupfs), swap su
  file di 16 GiB in `/var/swapfile16` sul disco virtio. zswap spento, THP madvise. Container usa e getta della sessione.
- **Permessi (CLAUDE.md, Autorizzazione punto 4):** lo swap su file, `drop_caches` e le scritture nei cgroup di
  memoria v1 dei container Docker (creati da Docker avviato da me, fuori dalle cartelle che la regola dà per libere)
  e del loro padre `docker` richiedono un sì esplicito di Mirco a questo passo preciso. **Lo swap è stato acceso il
  14/12 per le sonde prima di chiedere: è un errore di procedura, detto a Mirco.** La misura non parte finché Mirco non
  dice sì (domanda posta nel thread). Se dice no, si spegne lo swap e la prova non si fa: senza swap `MADV_PAGEOUT`
  non sposta la memoria anonima e A diventa un tetto che uccide, quindi la misura non risponderebbe alla domanda.
- Nessuna spesa e nessun minuto di GitHub Actions. Il banco KVM su GitHub Actions del ramo
  `claude/festive-planck-nqs3n9` non serve: lì si misura Redis in VM, qui servono le sandbox con le tracce.
- Prove del codice prima della misura: test di `str_replace_editor` rigiocato (view, create, str_replace con 0, 1 e
  2 occorrenze, insert, undo_edit) contro la stessa logica di OpenHands; test della funzione tempi; test della scelta
  del punto migliore su dati finti; prova di fumo con 1 sandbox e 5 passi per ogni condizione.
- Script: `script/rigioca.py` (rigioco di una traiettoria in una sandbox), `script/regolatori.py` (A, B, C),
  `script/banco.py` (avvia le sandbox, le condizioni e il campionatore), `script/analisi.py`, `script/analisi.sh`.
- Tempo stimato [stima]: una prova dura quanto la traiettoria più lunga, circa 8-12 minuti a scala 1 e 15-25 a
  scala 3. Scala 1: 3 N + 5 A + 4 A-padre + 4 B-inatt + 4 B-press + 3 C + 1 C+pre = 24 prove; scala 3: 3 N + i 2 valori migliori di A +
  4 A-padre + 4 B-inatt + 4 B-press + 3 C + 1 C+pre = 21 prove; ripetizioni dei punti migliori: circa 12. In tutto circa 10-12 ore di macchina.

## Cosa si potrà dire e cosa no
- Si potrà dire: "su sandbox SWE-rebench vere, rigiocando tracce OpenHands con attese del modello stimate, il segnale
  libera X% della RAM contro Y% di Linux da solo e Z% di un regolatore esterno, con questi rallentamenti".
- Non si potrà dire: cosa succede con l'umano nel giro, su cgroup v2 con PSI vera, su microVM, con
  la versione esatta del runtime usata nelle tracce, oltre il limite fisso sul padre (A-padre) per la pressione di
  memoria della macchina, o con il prodotto vero di ScaleOps.
