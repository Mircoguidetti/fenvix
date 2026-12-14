# Prova 19 — TeraHeap contro il Java normale, su Spark con metà della RAM

Autorizzata da Mirco il 14/12/2026 ("avvia", 16:18, sul test TeraHeap contro Java normale e Azul, su Spark con metà
della RAM, €0). Azul tolto: Mirco ha detto no alla richiesta di prova ad Azul (14/12, 16:24). Cgroup di memoria
mio approvato da Mirco (14/12, 16:23). Piano scritto prima delle misure; rivisto con gstack `plan-eng-review`
(rapporto in fondo) e con il revisore esterno. Cartella rinominata da `exp11-teraheap` perché `exp11` esiste già
(`lab/exp11-costo-macchina`).

## Cosa ha verificato / cosa NON ha verificato (questo piano)

- Verificato sulla macchina (14/12): 4 CPU, 15 GiB di RAM, niente swap, disco virtuale `/dev/vda` (non NVMe, 55 GB
  liberi), gcc 13, Maven presente, cgroup di memoria solo v1. **Tetto di memoria della sessione: 14.338.293.760 byte
  (13,35 GiB)** in `memory.limit_in_bytes` del mio cgroup; l'80% è 10,68 GiB.
- Verificato nel codice: la Spark modificata chiama `_UNSAFE.h2TagAndMoveRoot(...)` (`common/unsafe/.../Platform.java:246`),
  che esiste solo nel `sun.misc.Unsafe` della JVM di TeraHeap (`jdk17u067/.../sun/misc/Unsafe.java:1270`): Spark va
  compilata con quella JVM; la chiamata parte solo se `spark.teraheap.enabled` è vero (`MemoryStore.scala:695`).
  Gli autori usano sempre `-XX:-UseCompressedOops` con TeraHeap (`teraheap/tests/run.sh:47`,
  `tera_applications/spark/scripts/configs/teraheap/spark-defaults.conf`) e girano in modalità standalone
  (`spark://...`), con cgroup `memlim` (`scripts/run.sh:64`).
- NON verificato (si verifica nei passi 1-3 qui sotto): che la JVM compilata con gcc 13 funzioni (il README chiede
  gcc ≤ 8.5: lo stiamo violando); che la Spark modificata si compili; che TeraHeap regga con poca RAM su questa
  macchina; quanto dura un giro.

## Domanda

Con **metà della RAM**, TeraHeap fa girare un lavoro Spark con dati in cache **entro il 10% del tempo** del Java
normale (G1) con tutta la RAM, mentre il Java normale con metà RAM no?
**Numero da dare a Mirco:** la RAM minima (tetto del cgroup) con cui ogni configurazione resta entro +10% del tempo di
riferimento A, e quindi quanta RAM in meno serve a TeraHeap rispetto a G1. Il confronto con Azul manca e va scritto.

## Carichi

1. **PageRank** (grafo, RDD in cache, iterativo): il carico dove il paper vede il guadagno più grande. Si fa per primo.
2. **Regressione logistica** (ML, RDD in cache): solo dopo che PageRank ha un risultato.
Entrambi da Spark-Bench di `tera_applications` o, se Spark-Bench non si compila, come script per `spark-shell` con
`persist(MEMORY_ONLY)` [deciso da Claude, da rivedere].
Dimensione dei dati: scelta perché in A la cache entri **tutta** in memoria (controllo nel log dell'executor:
nessun "Not enough space to cache", nessun "selected for dropping" e nessun "Dropping block" — un blocco tolto con
MEMORY_ONLY viene ricalcolato senza avviso, `MemoryStore.scala:505`, `BlockManager.scala:1860`; se c'è, si riduce il dato e si rifà A) e in B **non** entri. Con heap 4,5 GB la memoria
unificata di Spark è (4,5 GB − 300 MB) × 0,6 ≈ 2,5 GB: obiettivo ~1,8 GB di cache come oggetti.
Spark in **modalità standalone su questa macchina** (master + 1 worker + 1 executor, avviati senza ssh e senza sudo),
come gli autori; driver con 1 GB. Se non parte, modalità `local` [deciso da Claude, da rivedere].

## Configurazioni (stessa Spark modificata per tutte; cambia solo la JVM e i suoi parametri)

Tetto di partenza **L = 6 GiB**, heap di riferimento **X = 4,5 GB**. Il cgroup della prova è figlio di quello della
sessione, quindi conta tutto insieme: **prima di ogni giro** si legge `memory.usage_in_bytes` della sessione (senza la
prova) e il giro parte solo se uso + T ≤ 10,68 GiB (80% di 13,35 GiB); altrimenti si ferma e si scrive. Misurato il
14/12 durante la compilazione: 2,36 GiB → 2,36 + 6 = 8,36 GiB, margine 2,3 GiB.

| Nome | JVM | Heap | Tetto RAM (cgroup) | Cache Spark |
|---|---|---|---|---|
| A, riferimento | OpenJDK 17 (Zulu), G1, oops compressi (come in produzione) | X | L | MEMORY_ONLY |
| A', controllo | JVM di TeraHeap, Parallel, `-XX:-UseCompressedOops -XX:-UseCompressedClassPointers`, TeraHeap spento | X | L | MEMORY_ONLY |
| B, G1 a metà | OpenJDK 17, G1 | T − O (regola sotto) | L/2 | MEMORY_AND_DISK (spill su disco, come "Spark-SD" del paper) |
| B', G1 a metà con zswap | — | — | — | non si fa: cambiare lo swap richiede il sì di Mirco (regola 4) |
| C, TeraHeap a metà | JVM TeraHeap, Parallel, `-XX:-UseCompressedOops -XX:-UseCompressedClassPointers`, H2 su file in `/home/user/lab-th/h2/` | H1 (regola sotto) | L/2 | MEMORY_ONLY (va in H2) |
| D, Azul | — | — | — | non si fa: Mirco ha detto no (14/12, 16:24) |

Parametri di TeraHeap, come negli script degli autori (`update_conf_th.sh:48,52,104`) e come li legge la JVM
(`arguments.cpp:2526-2528`: mentre legge `-Xms`, e solo se `EnableTeraHeap` è già acceso, fa
`MaxHeapSize = MaxHeapSize − TeraHeapSize`; le opzioni si leggono in ordine, quindi **l'ordine conta**):
`spark.executor.memory=<H1+H2>` (diventa `-Xmx`, `WorkerCommandBuilder.scala:40`; `-Xmx` non è ammesso in
`extraJavaOptions`, `SparkConf.scala:527-530`) e in `spark.executor.extraJavaOptions`, in quest'ordine:
`-XX:+UseParallelGC -XX:ParallelGCThreads=4 -XX:-ClassUnloading -XX:+EnableTeraHeap -XX:TeraHeapSize=<H2>
-XX:-UseCompressedOops -XX:-UseCompressedClassPointers -XX:AllocateH2At=/home/user/lab-th/h2/ -XX:H2FileSize=<H2>
-XX:TeraHeapPolicy=DefaultPolicy -XX:TeraStripeSize=32768 -Xms<H1>` (`TeraStripeSize` come `conf.sh:50-54` e
`update_conf_th.sh:73`; A' uguale ma senza le opzioni di
TeraHeap). Senza `-XX:+UseParallelGC` la JVM sceglie G1 da sola (4 CPU) e TeraHeap, che sposta oggetti solo nel codice
di Parallel (`gc/parallel/*`), non farebbe niente. **Ogni giro C vale solo se** `PrintFlagsFinal` mostra
`UseParallelGC = true` e l'H2 è davvero usato: nelle `/proc/<pid>/smaps` dell'executor la mappatura del file H2
cancellato (`/home/user/lab-th/h2/... (deleted)`) ha `Rss` > 0 durante il lavoro (campionata ogni secondo); altrimenti
il giro si butta. Le statistiche interne di TeraHeap non servono: in questa versione sono spente alla compilazione
(`TERA_STATS` commentato in `memory/sharedDefines.h:98`).
Le variabili `_JAVA_OPTIONS` e `JAVA_TOOL_OPTIONS` della macchina si tolgono in tutti i giri (aggiungono opzioni). Senza
`-XX:-UseCompressedClassPointers` (su x86 resta acceso da solo, `globalDefinitions_x86.hpp:75`) il campo di TeraHeap
(`_tera_flag`, byte 16-23) si sovrappone alla lunghezza degli array (`oop.hpp:392-394`) e la scrittura
`init_obj_state` (`memAllocator.cpp:393-395`) li rovina: gli autori lo mettono sempre (`tests/run.sh:48`).
`SPARK_WORKER_MEMORY` ≥ H1+H2 (24g), altrimenti il master non assegna l'executor (`Master.scala:673`) e il lavoro
aspetta per sempre; il tetto vero resta il cgroup. Nella prova di fumo si controlla con `-XX:+PrintFlagsFinal` che
`MaxHeapSize` = H1. `spark.teraheap.enabled=true`, `spark.teraheap.heap.size=<H1+H2>`,
`spark.memory.storageFraction=0.9`. **H2 = 16 GiB + 32 MiB = 17.213.423.616 byte** (`H2FileSize`; `TeraHeapSize`
uguale): l'inizio delle regioni è allineato a 32 MiB (`regions.c:84`, `cardTable.cpp:532-533`) e con 16 GiB esatti
la 64ª regione uscirebbe dalla mappatura; con 32 MiB in più le regioni restano 64 e `max_rdd_id` resta 2. Il file H2 è preso tutto con `posix_fallocate`
(`allocator/src/regions.c:61`): 16 GiB entrano nei 54 GB liberi.
**Modifica all'allocatore di TeraHeap (necessaria):** con `MAX_PARTITIONS = 256` e regioni da 256 MiB, un H2 sotto
64 GiB dà `max_rdd_id = 0` (`regions.c:55`) e la prima mossa in H2 divide per zero (`segments.c:157`; il controllo di
`regions.c:52` è spento perché `ASSERT` è commentato in `sharedDefines.h:15`); 64 GiB non entrano nel disco. Si
ricompila solo `libregions.so` con `MAX_PARTITIONS = 32` (`allocator/include/sharedDefines.h:49`): 16 GiB → 64
regioni → `max_rdd_id = 2`; Spark con al massimo 32 partizioni per RDD. È una differenza dal codice degli autori e va
scritta nel risultato. `DynamicHeapResizing` e
`TeraDRAMLimit` spenti: sono del lavoro successivo (FlexHeap), non del paper ASPLOS 2023 [deciso da Claude, da rivedere].

**Regola dell'heap a ogni tetto T:** O = memoria fuori heap misurata nel giro A al picco di RSS: RSS totale dei processi
della prova − heap **impegnato** (committed, dal log del GC) dell'executor nello stesso istante. Controllo: L − O deve
essere vicino a X (entro 10%); se no, si scrive e si usa X a T = L. G1: heap = T − O. TeraHeap: H1 = 0,5 × (T − O), il resto resta per le pagine dell'H2. Se C è "vicino" **o non finisce**, si prova
anche H1 = 0,35 e 0,65 × (T − O) prima di concludere; si registra il picco dell'heap H1 (log del GC). Con TeraHeap Spark
dimensiona la sua memoria su H1+H2 (`UnifiedMemoryManager.scala:219-222`), non sull'H1 vero.

Scansione del tetto: L, 0,75 L, 0,5 L, 0,4 L per B e per C, per trovare la RAM minima entro +10%.
Il tetto include la cache dei file (pagine dell'H2 e spill di Spark): è il punto che rende onesto il confronto.
Cgroup: **uno nuovo per ogni giro**, figlio del mio in `/sys/fs/cgroup/memory/.../claude-code-bash/`, creato da me, con
solo i processi della prova (si entra scrivendo il PID della shell di avvio in `cgroup.procs` prima di `exec`), letto
alla fine del giro e tolto subito dopo. Così `oom_control`, `max_usage_in_bytes` e `failcnt` (contatori che in v1 si
sommano nel tempo) valgono per un solo giro.

## Passi in ordine (ognuno con il suo controllo)

1. JVM di TeraHeap compilata (`build-jdk3.log` finisce con `rc=0`: fatto il 14/12) e allocatore ricompilato con `MAX_PARTITIONS = 32`
   → **test di TeraHeap** (programmi in `tests/java`) lanciati da una copia di `tests/run.sh` con i parametri di
   questa macchina (l'originale ha `/mnt/fmap/`, H2 da 700 GiB e heap da 100 GB, righe 51-52 e 264, che qui non
   esistono). Almeno un test deve usare l'H2 (`Rss` > 0 della mappatura H2 in `smaps`). Se falliscono per gcc 13, ci
   si ferma e si riporta.
2. Spark modificata compilata con la JVM di TeraHeap; prova di fumo su dati piccoli in A, A' e C (finisce e dà lo stesso
   risultato numerico). Il PageRank di Spark-Bench non scrive i ranghi (`pagerankApp.scala:74-76`, salvataggio
   commentato): nella nostra copia si aggiunge la stampa della somma dei ranghi e del nodo con rango più alto (un
   passaggio in più, uguale per tutte le configurazioni). Se TeraHeap fallisce qui, si guarda il motivo nel log prima
   di dare la colpa a gcc 13.
3. Generazione dei dati; un giro A per misurare durata e O. **Ricalcolo del tempo totale** con quella durata; se supera
   8 ore, si riduce prima la scansione (vedi passo 5) e lo si scrive.
4. A, A', B, C: 3 ripetizioni ciascuna. Se in A max/min del tempo supera 1,05, si passa a 5 ripetizioni (la soglia del
   10% non ha senso con un rumore simile).
5. Scansione: 1 ripetizione per livello; 3 ripetizioni solo ai due livelli intorno al confine "entro +10%".
6. Regressione logistica con lo stesso schema, se c'è tempo.

## Misure

Per ogni giro: tempo totale del lavoro misurato nella nostra copia di `pagerankApp` (orologio prima e dopo il calcolo,
stampato con la somma dei ranghi: il programma abbassa i log di Spark a WARN, `pagerankApp.scala:43`) e, come
secondo dato, il tempo da fuori (avvio-fine di `spark-submit`), tempo di GC (log del GC), picco e media della memoria del
cgroup (`memory.usage_in_bytes` ogni secondo, `memory.max_usage_in_bytes`, `memory.stat` con `dirty` e `writeback`
ogni secondo, `memory.failcnt`; `Dirty`/`Writeback` di `/proc/meminfo` ogni secondo),
letture/scritture su disco (`/proc/<pid>/io`), CPU (`/proc/<pid>/stat`), codice d'uscita.
**Prima di ogni giro:** cgroup nuovo (vedi sopra) e `posix_fadvise(DONTNEED)` sui file dei dati
(file miei), perché le pagine dei dati già in cache fuori dal cgroup darebbero un vantaggio non contato. Il file H2
non ha nome (`mkstemp` + `unlink`, `regions.c:58-59`): le sue pagine spariscono quando il processo finisce.
**Giro fallito:** uscita del lavoro ≠ 0, processo ucciso (137), `memory.oom_control` con uccisioni, o più di 3 × il tempo
mediano di A (tempo massimo, poi si chiude tutto) → "non finisce" a quel tetto. Eccezione: se Spark rifiuta di
partire per heap troppo piccolo ("System memory ... must be at least", `UnifiedMemoryManager.scala`) il giro è
"configurazione non valida", non "non finisce" (C salta quel controllo perché usa H1+H2). (niente swap: oltre il tetto il kernel uccide).

## Soglie (fissate prima)

- **TeraHeap regge** se C (metà RAM) ha tempo mediano ≤ 1,10 × A e B (metà RAM) > 1,10 × A, su almeno uno dei due carichi.
- **Risultato vicino:** C tra 1,10 e 1,30 × A → si dice che è buono e si cerca come arrivarci (H1, dimensione dell'H2),
  con i numeri.
- **Non regge** se C > 1,30 × A su tutti i carichi provati, o se C non finisce con nessuno dei tre H1.
- Si riporta anche C contro A' (stesso GC Parallel e stessi oops), per separare l'effetto di TeraHeap da quello del GC.

## Calcoli

Programma Python che legge i log grezzi e calcola mediane, rapporti e RAM minima; secondo modo indipendente in awk, che
legge gli stessi file grezzi (non le uscite del primo). Uscite in `lab/exp19-teraheap/risultati/`; dati grezzi salvati.

## Cosa può rendere sbagliato il risultato (da riportare con i numeri)

- disco virtuale e non NVMe (sfavorisce TeraHeap e lo spill di B);
- una sola macchina piccola, dati piccoli rispetto al paper (256 GB di RAM);
- JVM di TeraHeap compilata con gcc 13 invece di gcc ≤ 8.5;
- TeraHeap richiede `-XX:-UseCompressedOops`: oggetti più grandi; A' lo misura;
- TeraHeap su Parallel GC contro G1: A' separa l'effetto del GC;
- rumore di una macchina virtuale condivisa: si riporta max/min di A;
- pagine sporche: con cgroup v1 non c'è limite di pagine sporche per cgroup, e i limiti della macchina
  (`vm.dirty_ratio` 20, `vm.dirty_background_ratio` 10, misurati) valgono ~3,1 e ~1,5 GiB, sopra o vicino al tetto
  a metà. L'H2 è un file mappato condiviso (`regions.c:79`): C può riempire il cgroup di pagine sporche e venire ucciso
  per un motivo che non è TeraHeap. Non si può cambiare (regola 4). Ogni giro C o B fallito si classifica "fermato con
  pagine sporche alte" o "basse" prima di qualsiasi conclusione.

## Costi e tempi

€0. Solo questa macchina. NON VERIFICATO (si misura al passo 3): ~1 ora di compilazione rimasta, 4-8 ore di misure.

## Stato della preparazione (fatta prima del piano, reversibile)

- Scaricati in `/home/user/lab-th/` (fuori dal repo): `teraheap` (commit `e3fa6d48`), `tera_applications`, JDK 17 Zulu.
- Intestazioni C mancanti (cups, alsa, fontconfig, X11) prese dai pacchetti Ubuntu ed estratte in una cartella mia,
  senza installarle nel sistema [deciso da Claude, da rivedere].
- JVM di TeraHeap compilata il 14/12 (`/home/user/lab-th/build-jdk3.log`, `rc=0`; i tentativi 1 e 2 fallivano per
  `raster.h` e `libasound.so` mancanti nella cartella delle intestazioni, aggiunti dallo stesso archivio Ubuntu).

---

## Revisione gstack `plan-eng-review` (14/12/2026, giro 1)

Bersaglio: questo file (piano). Modalità: lavoro autonomo autorizzato; le scelte sono "deciso da Claude, da rivedere".
Prima versione del piano: commit di questo stesso file, sezione sopra prima di questa revisione (in `exp11-teraheap`).

### Scope Challenge
- Cosa esiste già: script degli autori (`tera_applications/spark/scripts`: `run.sh`, `conf.sh`, `configs/*`,
  `gen_dataset.sh`) da riusare per flag e dati; `lab/exp3-spark` (ramo `claude/memo-e-laboratorio`, commit `ad7267d`)
  ha un executor Spark con cache nell'heap e `gcstats.py`, riusabile per i tempi di GC.
- Complessità: 1 file di piano + script di prova (stima: 4-6 file, 0 servizi nuovi) → sotto la soglia di 8 file:
  domande di complessità saltate. Esito: **scope accepted as-is** (Azul tolto per decisione di Mirco, non per riduzione).
- Ricerca: cercati sul web problemi noti di TeraHeap (compressed oops, JDK 17, Spark): nessun risultato utile.
- TODOS.md: non esiste nel repo.

### Rilievi (formato gstack) e decisioni
1. [CRITICAL] (9/10) piano v1 riga 35 "L = 12 GiB": il tetto della sessione è 13,35 GiB (misurato), l'80% è 10,68 GiB;
   12 GiB viola la regola di CLAUDE.md. → **Accettato** (D1, deciso da Claude): L = 8 GiB, X = 6 GB; dopo il
   revisore esterno L = 6 GiB, X = 4,5 GB e controllo prima di ogni giro.
2. [CRITICAL] (8/10) piano v1 riga 12 "NON verificato: che la JVM compilata con gcc 13 funzioni": nessun passo lo
   verificava prima delle misure. → **Accettato** (D2): passo 1 con i test di TeraHeap.
3. [INFORMATIONAL] (9/10) `Platform.java:246`: la Spark modificata si compila solo con la JVM di TeraHeap. → Accettato (D3):
   ordine dei passi e prova di fumo di A su Zulu.
4. [INFORMATIONAL] (9/10) `tests/run.sh:47`: TeraHeap usa `-XX:-UseCompressedOops`; il piano v1 non lo diceva. →
   Accettato (D4): scritto in tabella; A resta con oops compressi (realistico), A' misura l'effetto.
5. [INFORMATIONAL] (8/10) piano v1 riga 29 "modalità local": gli autori usano standalone; la v1 non era il percorso
   provato. → Accettato (D5): standalone, local come riserva.
6. [CRITICAL] (7/10) piano v1 riga 50: `force_empty` non toglie le pagine dei dati già caricate fuori dal cgroup (non
   sono addebitate al cgroup): vantaggio non contato. → Accettato (D6): `posix_fadvise(DONTNEED)` prima di ogni giro.
7. [INFORMATIONAL] (8/10) piano v1 righe 42 e 75: scansione 4 livelli × 2 configurazioni × 2 carichi × 3 ripetizioni +
   24 giri base = 72 giri; con 5-10 minuti a giro sono 6-12 ore, non 3-6. → Accettato (D7): passo 3 misura la durata,
   scansione con 1 ripetizione, PageRank per primo.
8. [INFORMATIONAL] (7/10) piano v1 riga 50: 3 ripetizioni senza controllo del rumore; la soglia è 10%. → Accettato (D8).
9. [INFORMATIONAL] (8/10) piano v1 riga 42: la scansione non diceva quale heap usare a ogni tetto. → Accettato (D9):
   regola dell'heap.
10. [INFORMATIONAL] (7/10) piano v1: niente definizione di "non finisce" senza swap. → Accettato (D10).
11. [INFORMATIONAL] (9/10) `lab/exp11-costo-macchina` esiste già. → Accettato (D11): cartella `exp19-teraheap`.

Sezione 1 Architettura: flusso della prova
```
dati (gen_dataset) ─► fadvise DONTNEED + cgroup nuovo ─► [cgroup T] master+worker+executor(+driver)
     ─► log Spark (tempo) + log GC + campionatore 1 s (usage, stat, failcnt, io, cpu) ─► risultati/<conf>/<T>/<rep>/
     ─► calcolo.py  ┐
     ─► calcolo.awk ┘─► confronto dei due modi ─► RISULTATI.md
```
Rilievi 1, 5, 6. Un solo modulo: niente "design twice" (nessun confine nuovo).
Sezione 2 Qualità: rilievi 9, 10. Sezione 3 Test: rilievi 2, 3 (prove di fumo e test di TeraHeap sono i "test" di questa
prova; controllo della cache tutta in memoria in A). Sezione 4 Prestazioni: rilievi 7, 8.

### Failure modes
- JVM gcc 13 sbagliata → test di TeraHeap (passo 1), errore visibile.
- Cache che non entra in A → controllo nel log, si rifà A.
- Processo ucciso dal tetto → codice 137 / `oom_control`, scritto come "non finisce".
- Pagine dei dati fuori dal cgroup → fadvise. Nessun caso silenzioso senza controllo: 0 critical gaps.

### NOT in scope
- Azul (no di Mirco); zswap/swap (serve il sì di Mirco); Spark su cluster vero; carichi oltre PageRank e regressione logistica.

### Implementation Tasks
- [ ] T1 (P1) passo 1, test di TeraHeap · [ ] T2 (P1) compilare Spark + prova di fumo · [ ] T3 (P1) dati + giro A di
  misura · [ ] T4 (P1) campionatore e script di avvio nel cgroup · [ ] T5 (P1) giri A, A', B, C · [ ] T6 (P2) scansione
  · [ ] T7 (P1) calcolo Python + awk · [ ] T8 (P2) regressione logistica.
Sequential implementation, no parallelization opportunity.

Reality rows: premise-table pass (premesse con riga di codice citata, unverified=3: gcc 13, compilazione Spark, durata);
already-done pass (nessuna prova TeraHeap nel repo); surface-check pass (flag letti in `gc_globals.hpp:712-745`);
binding-decisions pass (no ad Azul, sì al cgroup); numbers finding→corretto (rilievi 1 e 7); deferred-asks pass
(Azul scritto come mancante); pr-count n/a (niente PR).

### Revisore esterno, giro 1 (istanza nuova di Claude, tipo Plan, solo file e domanda; Codex non installato)
Rilievi: 1 CRITICO, 1 ALTO, 1 MEDIO, 1 BASSO, più un rischio senza voto. Tutti controllati nel codice prima di accettarli.
- CRITICO: H2 da ~5 GB → `max_rdd_id = 0` → divisione per zero (`regions.c:55`, `segments.c:157`, `ASSERT` spento);
  64 GiB non entrano nel disco. Verificato. Corretto: `MAX_PARTITIONS = 32`, H2 = 16 GiB, test al passo 1.
- ALTO: parametri di dimensione di TeraHeap sbagliati (`TeraHeapSize` è solo H2, serve `-Xms`=H1, `-Xmx`=H1+H2,
  `spark.teraheap.heap.size`=H1+H2). Verificato in `arguments.cpp:2527-2528` e `update_conf_th.sh`. Corretto.
- MEDIO: 8 GiB + uso della sessione supera l'80%. Verificato (calcolo). Corretto: L = 6 GiB e controllo prima di ogni giro.
- BASSO: fadvise sull'H2 impossibile (file senza nome); heap di B definito due volte. Corretti.
- Rischio: `tests/run.sh` ha percorsi e dimensioni fissi degli autori. Corretto al passo 1.
Esito del giro 1: non pulito. Le correzioni passano a un revisore nuovo (giro 2).

### Revisore esterno, giro 2 (istanza nuova di Claude, tipo Plan, solo file e domanda)
Rilievi: 1 CRITICO, 1 ALTO, 2 MEDI. Controllati nel codice prima di accettarli.
- CRITICO: manca `-XX:-UseCompressedClassPointers`; senza, `_tera_flag` si sovrappone alla lunghezza degli array.
  Verificato (`oop.hpp:392-394`, `globalDefinitions_x86.hpp:75`, `memAllocator.cpp:390-429`). Corretto.
- ALTO: ordine delle opzioni: `EnableTeraHeap` deve venire prima di `-Xms`. Verificato (`arguments.cpp:2526`). Corretto,
  con controllo `PrintFlagsFinal`.
- MEDIO: in standalone serve `SPARK_WORKER_MEMORY` ≥ H1+H2 e `-Xmx` passa da `spark.executor.memory`; giro fallito
  senza tempo massimo. Corretto.
- MEDIO: il PageRank di Spark-Bench non scrive i ranghi. Verificato (`pagerankApp.scala:74-76`). Corretto.
Esito del giro 2: non pulito. Le correzioni passano a un revisore nuovo (giro 3).

### Revisore esterno, giro 3 (istanza nuova di Claude, tipo Plan, solo file e domanda)
Rilievi: 0 CRITICI, 1 ALTO, 2 MEDI. Controllati prima di accettarli.
- ALTO: manca `-XX:+UseParallelGC` nell'elenco delle opzioni di C: con 4 CPU la JVM sceglierebbe G1 e TeraHeap non
  sposterebbe niente. Verificato (elenco del piano; `update_conf_th.sh:65`). Corretto, con condizione di validità del giro.
- MEDIO: il controllo "cache tutta in memoria" non vede i blocchi tolti. Verificato (`MemoryStore.scala:505`). Corretto.
- MEDIO: pagine sporche senza limite per cgroup in v1. Verificato (`/proc/sys/vm/dirty_ratio` = 20,
  `dirty_background_ratio` = 10). Corretto: misurato e scritto tra i rischi.
Esito del giro 3: non pulito. Le correzioni passano a un revisore nuovo (giro 4).

### Revisore esterno, giro 4 (istanza nuova di Claude, tipo Plan, solo file e domanda)
Rilievi: 0 CRITICI, 1 ALTO, 2 MEDI, 2 BASSI. Controllati prima di accettarli.
- ALTO: le statistiche di TeraHeap sono spente alla compilazione, la condizione "oggetti spostati > 0" non si poteva
  verificare. Verificato (`memory/sharedDefines.h:98`). Corretto: prova con `Rss` della mappatura H2 in `smaps`.
- MEDIO: O contava l'heap impegnato ma non usato. Corretto: O = RSS − heap impegnato, al picco, con controllo L − O ≈ X.
- MEDIO: un C fallito con H1 piccolo diventava "non regge" senza provare H1 più grande. Corretto.
- BASSO: nome sbagliato del log di compilazione. Corretto. BASSO: mancava `TeraStripeSize`. Verificato
  (`update_conf_th.sh:73`). Corretto.
Esito del giro 4: non pulito. Le correzioni passano a un revisore nuovo (giro 5, ultimo prima di fermarsi).

### Revisore esterno, giro 5 (istanza nuova di Claude, tipo Plan, solo file e domanda)
Rilievi: 0 CRITICI, 0 ALTI, 2 MEDI, 2 BASSI → giro **pulito** secondo la regola (zero critici o alti provati).
- MEDIO: con H2 = 16 GiB esatti la 64ª regione esce dalla mappatura (allineamento 32 MiB). Verificato
  (`regions.c:84,93`). Corretto: H2 = 16 GiB + 32 MiB.
- MEDIO: contatori del cgroup v1 cumulativi in un cgroup che durava più giri. Corretto: cgroup nuovo per ogni giro.
- BASSO: B al tetto più basso può fallire per il controllo di Spark sulla memoria minima. Corretto: "configurazione
  non valida". BASSO: `pagerankApp` abbassa i log a WARN, il tempo non si leggeva dal log. Verificato
  (`pagerankApp.scala:43`). Corretto: tempo misurato nel programma e da fuori.
Rilettura delle correzioni del giro 5 (revisore nuovo): **VERDICT: CLEAN**, nessun errore provato.

**Riepilogo dei giri (critici/alti/medi/bassi):** giro 1: 1/1/1/1 (+ il revisione gstack: 3 critici interni, 8
informativi); giro 2: 1/1/2/0; giro 3: 0/1/2/0; giro 4: 0/1/2/2; giro 5: 0/0/2/2 (pulito).

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | Claude subagent (Plan), Codex non installato | Independent 2nd opinion | 5 | issues_found → giro 5 senza critici/alti | 3 critici, 4 alti, 9 medi, 5 bassi in totale, tutti corretti |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 1 | issues_open (tutti corretti nel piano) | 11 issues, 0 critical gaps |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** fallback nativo (Claude, tipo Plan), 5 giri completati; nessuna copertura Codex.
- **VERDICT:** ENG rivista; rilievi accettati e corretti; ultimo giro e rilettura puliti: piano pronto per i passi 1-6.

NO UNRESOLVED DECISIONS

