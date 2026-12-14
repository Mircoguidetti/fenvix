## Gruppo 27-altri-rami8

Sintesi. Tutti i 293 file stanno solo sul ramo `origin/claude/festive-planck-nqs3n9` e raccontano tre lavori diversi, tutti di Claude, dall'11 al 14 dicembre 2026:
1. **Esperimento 2b NameNode (11-12/12)**: solo gli script e la configurazione Hadoop (i risultati non sono in questo gruppo). La cartella `conf/` è la configurazione standard di Hadoop 3.5.0 copiata senza modifiche (solo `workers = localhost`). Gli script generano un fsimage sintetico (4 milioni di file, poi 8 milioni con 30% caldi "come lo studio Yahoo"), provano SoftMaxHeapSize e MALLOC_ARENA_MAX come alternative gratuite, fanno l'istantanea dell'heap, la compressione "per oggetti" (objcomp.py, commit "caso Yahoo al 20,1%") e il livello "disco" (swap su NVMe).
2. **Esperimento 3 Spark (prove l'11/12 sera, commit 12/12)**: executor Spark 4.3.0 con cache nell'heap (RDD di oggetti Java e DataFrame colonnare), ZGC generazionale, heap 6 GB. Risultato principale (README): la soglia del 20% di RSS liberata c'è solo per la cache RDD con il 10% letto (23,7% / 26,3%, due metodi); RDD al 40% 14-16%, DataFrame 7-10%. Le pagine fredde dopo l'espulsione restano fuori (0,00-0,12% tornate per RDD) e le pagine miste quasi non esistono (al contrario della NameNode, 67%); il confine freddo-caldo ha 360 riferimenti (NameNode 9 milioni). Con ZGC normale la cache RDD torna tutta in RAM al primo GC completo (serve il prodotto); la cache DataFrame resta fuori anche senza prodotto (Linux basta). Alternative gratuite misurate: SoftMaxHeapSize toglie 25-45% della RSS con poca CPU in più; l'off-heap di Spark toglie 43-45% ma costa circa 3 volte la CPU per query. Prodotto + SoftMax stimato −48% (RDD) e −55% (DF). Proiezione a 64 GB: RDD10 27-30%, 37-41% con SoftMax.
3. **Due lavori del 14/12 non legati a Java**: (a) `gha-kvm`: un runner GitHub Actions ha KVM funzionante, 2 CPU, 7,9 GB, NVMe con 5.627 IOPS e 176 µs di latenza 4k; (b) `gto-picco`: idea "gruppo GTO" (parco di aziende olandesi con contratto di trasporto di gruppo). Parte 1: senza coordinamento il picco di 20 PMI (dati KIT, 15 min) è il 70,8% della somma dei picchi, 75,5% in bolletta; il 60% della scheda non si raggiunge mai da solo. Aggiornamento verificato: l'ACM ha tolto il fattore 1,21, quindi il vantaggio naturale va al gruppo senza di noi. Parte 2: il software di coordinamento realistico porta il gruppo da 20 a 0,646 (futuro noto 0,568); valore stimato per un hub 20 x 200 kW 9.300-33.500 €/anno, a noi 2.300-8.400 €/anno; la batteria non si ripaga sulla sola tariffa.
Ogni calcolo ha un secondo metodo indipendente (exp3: hprof+zram vs Spark+lz4; GTO: awk vs Python, differenze 10⁻⁶-10⁻⁸). Nessuna decisione di Mirko è scritta nei file; tutte le scelte sono di Claude. Domande aperte principali: dati veri di un cliente (Spark), velocità del prodotto sulle partizioni fredde, quota di carico spostabile nelle PMI olandesi, disponibilità a pagare il 25%.


Nota generale: tutti i 293 file stanno SOLO sul ramo `origin/claude/festive-planck-nqs3n9` (nessuno esiste su `claude/agenti`, controllato con git cat-file). Date dei commit: script exp2b 2026-12-11/12, exp3-spark 2026-12-12, gha-kvm e gto-picco 2026-12-14.

## A. Esperimento 2b NameNode: configurazione Hadoop e script (`lab/exp2b-namenode-20/script/`)

### `lab/exp2b-namenode-20/script/conf/mapred-env.cmd` (20 righe) — LETTO TUTTO
- Cosa contiene: file standard di Hadoop per Windows, non modificato: heap del JobHistoryServer 1000 MB e logger RFA. Non usato dall'esperimento (che gira su Linux e solo la NameNode).
- Decisioni con data: nessuna. Primo commit 2026-12-11.
- Numeri: HADOOP_JOB_HISTORYSERVER_HEAPSIZE=1000 (MB) — valore di default Apache, DICHIARATO (etichetta mia).
- Domande aperte: nessuna.
- Collegamenti: hadoop-env (non nel gruppo).

### `lab/exp2b-namenode-20/script/conf/mapred-env.sh` (45 righe) — LETTO TUTTO
- Cosa contiene: file standard Hadoop, tutto commentato (heap e opzioni JobHistoryServer). Nessuna impostazione attiva.
- Decisioni con data: nessuna. Primo commit 2026-12-11.
- Numeri: nessuno.
- Domande aperte: nessuna. Collegamenti: hadoop-env.sh.

### `lab/exp2b-namenode-20/script/conf/mapred-queues.xml.template` (92 righe) — LETTO TUTTO
- Cosa contiene: modello standard Hadoop delle code MapReduce (coda `default`, ACL vuote, esempio commentato q1/q2). Non usato.
- Decisioni: nessuna (2026-12-11). Numeri: solo esempio capacity 20 / user-limit 30 (default Apache). Domande: nessuna. Collegamenti: nessuno.

### `lab/exp2b-namenode-20/script/conf/mapred-site.xml` (21 righe) — LETTO TUTTO
- Cosa contiene: `<configuration>` vuota (standard Hadoop). Decisioni/numeri/domande: nessuno (2026-12-11).

### `lab/exp2b-namenode-20/script/conf/shellprofile.d/example.sh` (106 righe) — LETTO TUTTO
- Cosa contiene: esempio standard Hadoop di "shell profile" (funzioni init/classpath/nativelib/finalize), tutto commentato. Nessun effetto.
- Decisioni/numeri/domande: nessuno (2026-12-11).

### `lab/exp2b-namenode-20/script/conf/ssl-client.xml.example` (80 righe) — LETTO TUTTO
- Cosa contiene: esempio standard Hadoop per SSL lato client (truststore/keystore vuoti, tipo jks, ricarica 10000 ms). Non usato.
- Numeri: reload interval 10.000 ms (default Apache, DICHIARATO, etichetta mia). Decisioni/domande: nessuna (2026-12-11).

### `lab/exp2b-namenode-20/script/conf/ssl-server.xml.example` (106 righe) — LETTO TUTTO
- Cosa contiene: esempio standard Hadoop per SSL lato NameNode/DataNode, con liste di cifrari esclusi/inclusi. Non usato.
- Numeri: reload 10.000 ms (default, DICHIARATO, etichetta mia). Decisioni/domande: nessuna (2026-12-11).

### `lab/exp2b-namenode-20/script/conf/user_ec_policies.xml.template` (73 righe) — LETTO TUTTO
- Cosa contiene: modello standard Hadoop per politiche di erasure coding (XOR 2+1 cella 128 KB, RS-legacy 12+4 cella 256 KB). Non usato (l'immagine sintetica ha la sezione EC vuota).
- Decisioni/domande: nessuna (2026-12-11). Numeri: solo default Apache.

### `lab/exp2b-namenode-20/script/conf/workers` (1 righe) — LETTO TUTTO
- Cosa contiene: `localhost`. Tutto su una macchina. Decisioni/numeri/domande: nessuno.

### `lab/exp2b-namenode-20/script/conf/yarn-env.cmd` (59 righe) — LETTO TUTTO
- Cosa contiene: file standard Hadoop per Windows (variabili YARN, log, policy). Non usato. Nessuna decisione/numero/domanda (2026-12-11).

### `lab/exp2b-namenode-20/script/conf/yarn-env.sh` (198 righe) — LETTO TUTTO
- Cosa contiene: file standard Hadoop, tutto commentato (heap e opzioni di ResourceManager, NodeManager, TimelineServer, Router, GPG, registry DNS, YARN services). Nessun effetto.
- Decisioni/numeri/domande: nessuno (2026-12-11).

### `lab/exp2b-namenode-20/script/conf/yarn-site.xml` (19 righe) — LETTO TUTTO
- Cosa contiene: configurazione YARN vuota. Nessun contenuto proprio (2026-12-11).

### `lab/exp2b-namenode-20/script/conf/yarnservice-log4j.properties` (62 righe) — LETTO TUTTO
- Cosa contiene: log4j standard dell'Application Master YARN (file 256 MB, 20 copie). Non usato. Nessuna decisione/domanda (2026-12-11).
- Nota sul blocco conf/: sono i file di configurazione di Hadoop 3.5.0 copiati così come sono; l'unica parte che conta per l'esperimento è "tutto su localhost". Le impostazioni vere della NameNode (hdfs-site, hadoop-env) NON sono in questo gruppo.

### `lab/exp2b-namenode-20/script/gen_fsimage_xml.py` (137 righe) — LETTO TUTTO
- Cosa contiene: genera un fsimage XML sintetico per la NameNode Hadoop 3.5.0. Namespace `/data/teamTT/<tabella>/dt=2026-11-DD/<file>`: 20 team x 100 tabelle x 20 date = 40.000 cartelle, 100 file ciascuna = 4.000.000 file (variabile FPD). Nomi: 50% Spark parquet (uuid del job condiviso per cartella), 25% Hive/MR, 25% log unici. Blocchi alternati 1 e 2 (media 1,5), replica 3. File caldi = ultime HOTD date (default 2 su 20 = 10%), scritti in `hot_paths.txt`. Figli ordinati per nome (la NameNode cerca con ricerca binaria); controllo nomi duplicati.
- Decisioni con data: scelta del namespace e delle famiglie di nomi (Claude, 2026-12-11, primo commit).
- Numeri (STIMATO, etichetta mia: sono parametri scelti): 4.000.000 file, 40.000 cartelle data, 1,5 blocchi/file, blocco 128 MB (134.217.728 B), seme casuale 42, data base 2026-11-01.
- Domande aperte: quanto sono realistici i nomi rispetto a un cluster vero (non detto).
- Collegamenti: NNDriver.java (ricalcola id/genstamp/lunghezze), hot_paths.txt, queue3.sh (lo usa con FPD=200 HOTD=6).

### `lab/exp2b-namenode-20/script/objcomp.py` (78 righe) — LETTO TUTTO
- Cosa contiene: compressione "che conosce gli oggetti" dei byte freddi veri (`cold.bin` = INodeFile 96 B + nome byte[] + BlockInfo[], in ordine di indirizzo). Per blocchi di K oggetti: INodeFile in 12 colonne da 8 B con differenze + zstd; nomi separati in intestazioni e testi; BlockInfo[] con riferimenti in differenze. Confronto con zstd 3 sul blocco grezzo. Riconosce il tipo dalla klass. Verifica: ricostruzione byte per byte di ogni blocco, somma dimensioni = lunghezza file.
- Decisioni con data: 2026-12-11 (commit "Esperimento 2b: compressione per oggetti, caso Yahoo al 20,1%").
- Numeri: livello zstd default 19; INodeFile 96 B; nomi accettati 5-399 caratteri (parametri, STIMATO etichetta mia). I risultati non sono in questo file.
- Domande aperte: nessuna scritta.
- Collegamenti: cold.bin (da snap_run.sh / analyze_hprof.py, non nel gruppo).

### `lab/exp2b-namenode-20/script/pageout_disk.c` (43 righe) — LETTO TUTTO
- Cosa contiene: "livello disco": copia un file di byte freddi in memoria anonima, MADV_PAGEOUT verso uno swap su file (priorità più alta di zram), misura RssAnon/VmSwap prima e dopo e il tempo di rilettura di 1 pagina ogni 64 (mediana, p99, max in microsecondi).
- Decisioni: nessuna esplicita (2026-12-11). Numeri: pagina 4096 B, attesa 3 s, 1 pagina su 64 (parametri). Domande: nessuna. Collegamenti: pageout_disk.sh.

### `lab/exp2b-namenode-20/script/pageout_disk.sh` (22 righe) — LETTO TUTTO
- Cosa contiene: prepara un file di swap (dimensione file + 512 MB) con priorità 200 (> zram 100), lancia pageout_disk in un cgroup v1, forza il recupero della swap cache abbassando il limite a RSS+2 MB, poi fa partire la rilettura.
- Decisioni: nessuna (2026-12-11). Numeri: priorità 200 vs 100; margine 512 MB e 2 MB (parametri). Domande: nessuna. Collegamenti: pageout_disk.c, queue2.sh, queue3.sh.

### `lab/exp2b-namenode-20/script/queue1.sh` (9 righe) — LETTO TUTTO
- Cosa contiene: coda di varianti della NameNode con lo stesso carico del caso base C0: SoftMaxHeapSize 3000/2750/2500 MB, MALLOC_ARENA_MAX=2, Native Memory Tracking. Base: ZGC generazionale, Xms256m, Xmx4g, ZUncommitDelay=1. Misura 300 s, rapporti ogni 20 s, 500 letture.
- Decisioni: provare SoftMax e arene malloc come alternative gratuite (Claude, 2026-12-11). Numeri: parametri sopra. Domande: nessuna. Collegamenti: run_cfg2.sh.

### `lab/exp2b-namenode-20/script/queue2.sh` (10 righe) — LETTO TUTTO
- Cosa contiene: variante combinata C6 (SoftMax 2500 + MALLOC_ARENA_MAX=2), livello disco su `cold_ext.bin` e `cold.bin` dell'istantanea S0, poi summ.py e calc20.py.
- Decisioni: 2026-12-11. Numeri: nessun risultato. Collegamenti: run_cfg2.sh, pageout_disk.sh, summ.py, calc20.py (non nel gruppo).

### `lab/exp2b-namenode-20/script/queue3.sh` (20 righe) — LETTO TUTTO
- Cosa contiene: prova di scala: NameNode con 8 milioni di file, 30% caldi (ultime 6 date su 20), "come il 70% freddo dello studio Yahoo". Genera l'immagine (FPD=200), la converte con `hdfs oiv -p ReverseXML`, poi D0 base e D6 SoftMax 5000 + arene 2 con Xmx8g, istantanea S8, cold_from_xml.py, livello disco.
- Decisioni con data: scala a 8 M file e 30% caldi per riprodurre il caso Yahoo (Claude, 2026-12-11, commit "prova a 8 milioni di file con 30% caldi (caso Yahoo)").
- Numeri: 8.000.000 file, NBLK 12.000.000 blocchi, Xmx 8 GB, SoftMax 5000 MB (parametri); "70% freddo" Yahoo = RIPORTATO.
- Domande aperte: nessuna scritta. Collegamenti: gen_fsimage_xml.py, run_cfg2.sh, snap_run.sh, cold_from_xml.py, pageout_disk.sh, summ.py.

### `lab/exp2b-namenode-20/script/run_cfg2.sh` (50 righe) — LETTO TUTTO
- Cosa contiene: esegue una configurazione della NameNode: immagine pulita, avvio con opzioni JVM e log GC, driver di carico NNDriver (letture sui file caldi + rapporti blocchi), 90 s di riscaldamento, poi campioni RSS ogni 5 s (VmRSS, RssAnon, RssShmem = heap memfd, RssFile), heap_info e NMT, riassunto finale (media RSS, GC maggiori/minori).
- Decisioni: 2026-12-11. Numeri: riscaldamento 90 s, campione ogni 5 s, driver con -Xmx3g (parametri). Domande: nessuna. Collegamenti: NNDriver (non nel gruppo), queue1-3.

### `lab/exp2b-namenode-20/script/snap_run.sh` (26 righe) — LETTO TUTTO
- Cosa contiene: NameNode base sotto carico, dopo 120 s istantanea coerente (snapshot.py), poi analyze_hprof.py e compress_measure.py su cold.bin e cold_ext.bin, cancella heap dump e copia memoria.
- Decisioni: 2026-12-11. Numeri: attesa 120 s; driver 20 s/500 letture/400 s. Collegamenti: snapshot.py, analyze_hprof.py, compress_measure.py (non nel gruppo).

### `lab/exp2b-namenode-20/script/snapshot.py` (30 righe) — LETTO TUTTO
- Cosa contiene: istantanea coerente: istogramma classi, heap dump (con GC completo), SIGSTOP, copia delle regioni `java_heap` da /proc/pid/mem a heap.mem (+ mappa json), SIGCONT.
- Decisioni/numeri/domande: nessuno (2026-12-11). Collegamenti: snap_run.sh; lo stesso metodo è usato in exp3-spark/snapshot.py.

### `lab/exp2b-namenode-20/script/summ.py` (10 righe) — LETTO TUTTO
- Cosa contiene: riassume le cartelle `C*` dei risultati: numero campioni, RSS media, shmem, anon, GC maggiori/minori, ultima riga del driver. Cartella risultati da RES o `../risultati`.
- Decisioni/numeri/domande: nessuno (2026-12-12, aggiornato nel commit "script rieseguibili dal repo"). Collegamenti: run_cfg2.sh.

### `lab/exp2b-namenode-20/script/zcomp.c` (36 righe) — LETTO TUTTO
- Cosa contiene: misura la compressione zram vera di un file: copia in memoria anonima, MADV_PAGEOUT a pezzi da 64 MB, legge `mm_stat` prima/dopo (orig, compr, mem_used).
- Decisioni/numeri/domande: nessuno (2026-12-11). Collegamenti: versione simile in exp3-spark/zcomp.c.

## B. Esperimento 3: executor Spark con cache nell'heap (`lab/exp3-spark/`)

Prove eseguite la sera dell'11 dicembre 2026 (dalle 20:27 alle 00:18 UTC del 12, dai log), commit 2026-12-12 ("Esperimento 3: executor Spark 4.3.0 con cache nell'heap (RDD e DataFrame), ZGC generazionale"). Tutto deciso ed eseguito da Claude; nessuna decisione di Mirko scritta nei file.

### `lab/exp3-spark/Exp3.java` (256 righe) — LETTO TUTTO
- Cosa contiene: programma Spark con due comandi. `gen`: genera eventi di un negozio online (20 giorni dal 4/11/2026, 20 colonne, 8 paesi con pesi, 2 M utenti e 300 mila prodotti con distribuzione sbilanciata, recensioni con parole vere pesate per frequenza, prezzi lognormali) e li scrive in Parquet. `run`: mette in cache (RDD di oggetti `Event` partizionati per giorno con `DayPartitioner`, 200 partizioni = 20 giorni x 10; oppure DataFrame `repartitionByRange(200, date, event_id)`), scrive READY e poi lancia di continuo query solo sulle partizioni recenti (RDD: `PartitionPruningRDD`; DF: filtro sulle date calde + groupBy country), con pausa 500 ms, e registra il tempo in queries.log; per il DF scrive anche partmap.txt.
- Decisioni con data: 2026-12-12 (commit). Scelte di Claude: dati verosimili non ripetitivi, due modi di cache, carico sul 10%/40% più recente.
- Numeri (parametri, STIMATO etichetta mia): pesi paesi US 34%, IT/DE 14%, FR 11%, ES/GB 9%, NL 5%, PL 4%; 78% view, 15% add_to_cart, 7% purchase; recensione sul 60% degli acquisti (+5% casuale); 64 pezzi per la generazione.
- Domande aperte: nessuna scritta.
- Collegamenti: make_pools.py (words.tsv, people.tsv, ua.txt, domains.txt), run_exp3.py, analyze.sh.

### `lab/exp3-spark/HprofCold.java` (363 righe) — LETTO TUTTO
- Cosa contiene: analizzatore Java di heap dump hprof. Legge classi, oggetti, riferimenti e radici; trova i blocchi in cache (LinkedHashMap$Entry con chiave RDDBlockId e valore *MemoryEntry); visita "calda" dalle radici senza entrare nei blocchi freddi, poi visita "fredda" dai blocchi freddi (le `DefaultCachedBatch.stats` contano calde). Prende i byte veri dalla copia della memoria e scrive cold.bin in ordine di indirizzo, pages.bin (byte freddi/caldi per pagina 4 KB), analysis.txt (quota fredda, controllo della parola di classe a offset 8, sovrapposizioni, riferimenti freddo↔caldo per campo, top classi).
- Decisioni: definizione di freddo/caldo (Claude, 2026-12-12). Dimensioni: istanza = align8(12 + campi, riferimenti da 8 B), array = align8(16 + n x elemento) (ZGC senza compressed oops).
- Numeri: nessun risultato nel file. Domande: nessuna. Collegamenti: analyze.sh, snapshot.py, results/*/analysis.txt.

### `lab/exp3-spark/README.md` (239 righe) — LETTO TUTTO
- Cosa contiene: rapporto completo dell'esperimento 3 (11-12 dicembre 2026). Domanda: quanta DRAM fisica netta si libera mettendo in pagine fredde compresse (zram) la cache Spark non letta, rispetto alla RSS media dell'executor con ZGC normale? Soglia 20%. Metodo: Spark 4.3.0, JDK 21, ZGC generazionale, executor da 6 GB (3 core) su macchina 4 CPU/16 GB; RDD MEMORY_ONLY (2.432.000 righe, Parquet 445 MB) e DataFrame cache (6.400.000 righe, Parquet 1,2 GB); carico 10% o 40% recente; istantanea, analisi oggetto per oggetto, compressione in due modi, espulsione dell'heap vero e pagemap dopo 10 min; confronto con SoftMaxHeapSize e con l'off-heap di Spark; proiezione a 32/64 GB.
- Riga "cosa vendiamo e a chi": meno RAM per le app Java con heap grandi, ad aziende che comprano o pagano i server.
- Decisioni con data (Claude, 11-12/12/2026): usare Spark 4.3.0 perché la documentazione dichiara Java 17/21/25 (Spark 3.5.10 solo 8/11/17); togliere `_JAVA_OPTIONS` della macchina all'executor; righe scelte per avere cache di 2-3 GB in heap da 6 GB; statistiche dei batch contate calde.
- Numeri (etichette del file):
  - MISURATO: dati vivi RDD 2.773 MB, DF 2.177 (10%) / 2.371 (40%) MB; freddi RDD10 2.456 MB (88,6%), RDD40 1.637 (59,0%), DF10 1.911 (87,8%), DF40 1.267 (53,4%); 66,5 milioni di oggetti (RDD) e 0,65 milioni (DF); Spark stima la cache 2.968 MB (RDD) e 2.129 MB (DF).
  - MISURATO, compressione freddi: RDD lz4 2,14 / zram 2,08; DF 1,49 / 1,46; heap intero 2,39 (RDD) e 2,31 (DF). Nella NameNode era 3,6-3,9 (nomi sintetici ripetuti).
  - STIMATO "liberati": RDD10 1.276 / 1.421 MB = 23,7% / 26,3% della RSS 5.394 MB (sopra la soglia 20%); RDD40 14,0/15,6%; DF10 10,3/10,2%; DF40 6,6/6,7%.
  - MISURATO, espulsione con -XX:-ZProactive: pagine solo fredde tornate in RAM 0,11% e 0,00% (RDD10, due prove), 0,12% (RDD40), 4,0% (DF10), 3,9% (DF40); pagine miste solo 1-6 MB (nella NameNode erano il 67% dell'heap).
  - MISURATO, ZGC normale: RDD10 zram da 2.499 a 28 MB al primo GC completo proattivo (circa 4 min), 100% delle pagine fredde tornate; DF10 dopo 49 GC completi zram tiene 2.142 MB, tornate solo 0,81%.
  - MISURATO, riferimenti freddo→caldo 360 (RDD10), 1.057 (DF10) contro 9,0 milioni nella NameNode; caldo→freddo 180 contro 7,2 milioni.
  - MISURATO, margine ZGC sul vivo: +67% (RDD10), +91%, +151% (DF10), +134%; fuori heap circa 700-766 MB.
  - MISURATO, SoftMaxHeapSize: RDD10 3700m RSS 4.061 MB (−25%), DF10 2900m 3.423 MB (−45%), con 19 volte più GC minori sul DF; prodotto sopra SoftMax: RDD10 31,4%, DF10 18,6%.
  - MISURATO, CPU: SoftMax −8% (RDD) / +10% (DF) di CPU per query; off-heap x2,8 / x2,7.
  - MISURATO, off-heap Spark (heap 2g + 3g off-heap): RDD RSS 2.943 MB (−45%), query 2,4 volte più lente; DF 3.529 MB (−43%), 2,1 volte più lente.
  - STIMATO: prodotto + SoftMax RDD10 2.785 MB (−48%), DF10 2.786 MB (−55%) contro −45%/−43% dell'off-heap.
  - STIMATO, proiezione 32/64 GB: RDD10 26,7-30,2%, con SoftMax a 64 GB 37,0/41,2%; DF10 11,2-11,5%, con SoftMax 22,0/21,6%.
- Conclusioni scritte: soglia 20% raggiunta solo con RDD al 10% letto; sul DataFrame Linux da solo (zram + espulsione) tiene già fuori i freddi anche con ZGC normale, quindi il prodotto lì non aggiunge la separazione; l'off-heap gratuito batte il prodotto sulla sola RAM ma costa circa 3 volte la CPU; SoftMax si somma al prodotto.
- Domande aperte (scritte): causa del 4% di pagine fredde tornate nel DF (ipotesi GC + lettura anticipata swap, NON VERIFICATA); guadagno contando il freddo per colonna (non misurato); se il kernel espelle da solo sotto limite cgroup (non verificato); velocità del prodotto su partizioni fredde (non misurata); Kryo e MEMORY_ONLY_SER non provati; dati non di un cliente; prove al 40% e con ZGC normale fatte una sola volta; solo Spark 4.3.0 e JDK 21.
- Collegamenti: esperimento 1 (`pageout.c`), esperimento 2 (NameNode), tutti gli script e results/ elencati qui sotto.

### `lab/exp3-spark/analyze.sh` (25 righe) — LETTO TUTTO
- Cosa contiene: analisi di una prova "page": calcola le partizioni fredde (RDD: < hotFromPart; DF: da partmap le partizioni con data massima prima della prima data calda), lancia HprofCold (-Xmx12g), pages.py, lz4pages.py sui freddi e sull'heap, zcomp sui freddi; poi cancella cold.bin, heap.bin e dump.
- Decisioni/numeri/domande: nessuno (2026-12-12). Collegamenti: HprofCold.java, pages.py, lz4pages.py, zcomp.c.

### `lab/exp3-spark/calc.py` (68 righe) — LETTO TUTTO
- Cosa contiene: calcolo della DRAM liberata in due modi indipendenti. A = byte freddi da hprof − mem_used di zram; B = blocchi freddi secondo Spark (SizeEstimator) x (1 − 1/rapporto lz4). Diviso per la RSS media della prova base. Calcola anche margine ZGC e fuori heap; legge anche soft_* e off_*. Scrive results/calc.json.
- Decisioni: rispetta la regola "ogni calcolo rifatto in un secondo modo" (2026-12-12). Numeri: nessuno nel file. Collegamenti: results/calc.json, projection.py.

### `lab/exp3-spark/collect.sh` (11 righe) — LETTO TUTTO
- Cosa contiene: copia in results/<prova>/ i file piccoli di ogni prova (heap dump, copie della memoria e bitmap NON si salvano). Nessuna decisione/numero.

### `lab/exp3-spark/gcstats.py` (26 righe) — LETTO TUTTO
- Cosa contiene: per ogni prova conta GC minori e maggiori nella finestra di misura (tra il primo e l'ultimo campione RSS), numero e tempo medio delle query, e (se c'è la colonna cpu_s) core CPU medi e secondi CPU per query. Scrive results/gcstats.json. Nessuna decisione.

### `lab/exp3-spark/lz4pages.py` (18 righe) — LETTO TUTTO
- Cosa contiene: compressione lz4 per pagina da 4 KB in Python (secondo metodo, indipendente da zram); pagine tutte a zero contano 0; può salvare le dimensioni per pagina (.npy, usato da projection.py). Nessuna decisione.

### `lab/exp3-spark/make_pools.py` (32 righe) — LETTO TUTTO
- Cosa contiene: crea le liste di valori: 30.000 parole inglesi con frequenza (wordfreq), nomi (4.000 estrazioni), cognomi (6.000), città (3.000) per 8 paesi con Faker (seme 42), 20.000 user agent, 3.000 domini email.
- Nota: il commento in testa dice "5 paesi", ma il codice ne usa 8 (incoerenza di commento, non di dati). La riga dei domini ha un'espressione contorta ma scrive comunque un dominio per riga.
- Decisioni/domande: nessuna. Collegamenti: Exp3.java.

### `lab/exp3-spark/pagemap.py` (25 righe) — LETTO TUTTO
- Cosa contiene: a processo fermo (SIGSTOP), legge /proc/pid/pagemap per le regioni dell'heap e scrive 1 byte per pagina (1 = in RAM); conta le regioni cambiate rispetto all'istantanea. Nessuna decisione.

### `lab/exp3-spark/pages.py` (28 righe) — LETTO TUTTO
- Cosa contiene: classifica le pagine dell'heap in solo fredde / miste / solo calde / vuote e conta quante sono tornate in RAM dopo l'espulsione; esclude le pagine non espulse dal pageout; scrive pages_summary.json. Nessuna decisione.

### `lab/exp3-spark/projection.py` (63 righe) — LETTO TUTTO
- Cosa contiene: proiezione a executor da 32 e 64 GB in due modi (A formula sui totali; B pagina per pagina ricampionando le dimensioni lz4 vere, seme 1), più scenario con SoftMaxHeapSize. Ipotesi dichiarate NON verificate: vivo e RSS heap crescono come Xmx, fuori heap costante, quota fredda e compressione costanti.
- Numeri: Xmx misurato 6.144 MB (parametro). Risultati in results/projection.json. Collegamenti: calc.json.

### `lab/exp3-spark/queue1.sh` … `queue5.sh` (12, 14, 6, 5, 13 righe) — LETTI TUTTI
- Cosa contengono: code delle prove, una alla volta sulla stessa macchina. Coda 1: page_df10, page_rdd40, page_df40 (+analisi) e le 4 base. Coda 2: SoftMax (rdd 3700m e 4500m, df 2900m e 3500m), off-heap (offHeap 3g + executor 2g), ripetizione page_rdd10b. Coda 3: pagez_rdd10 (espulsione con ZGC normale). Coda 4: pagez_df10. Coda 5: ripetizione _b di base, SoftMax e off-heap al 10% con il tempo CPU.
- Decisioni: scelta dei valori di SoftMax e dell'off-heap (Claude, 2026-12-12). Numeri: solo parametri. Collegamenti: run_exp3.py, analyze.sh.

### `lab/exp3-spark/run_exp3.py` (124 righe) — LETTO TUTTO
- Cosa contiene: lancia una configurazione con spark-submit (master standalone locale, driver 2g, executor 6g e 3 core, opzioni ZGC; in modo "page" aggiunge -XX:-ZProactive), legge lo stato della cache dall'API REST (storage.json), 60 s di riscaldamento, poi: "base" = 80 campioni RSS ogni 5 s (+ heap dopo GC + CPU); "page" = istantanea, pageout di tutto l'heap, pagemap subito dopo, 10 min di serie RSS/zram ogni 10 s, pagemap finale, page_summary.json.
- Decisioni/domande: nessuna. Collegamenti: snapshot.py, pagemap.py, /opt/exp3/pageout (esperimento 1).

### `lab/exp3-spark/snapshot.py` (42 righe) — LETTO TUTTO
- Cosa contiene: istantanea coerente: heap dump con jcmd (GC completo), SIGSTOP, copia delle sole pagine presenti dell'heap memfd (via pagemap + /proc/pid/mem), regions.txt e present_before.bin, SIGCONT. Stesso metodo di exp2b/snapshot.py ma copia solo le pagine presenti.

### `lab/exp3-spark/zcomp.c` (33 righe) — LETTO TUTTO
- Cosa contiene: come exp2b/zcomp.c ma stampa anche i MB rimasti residenti (mincore) e il rapporto orig/mem_used. Nessuna decisione.

### Risultati delle prove "base" (RSS con ZGC normale, 80 campioni ogni 5 s dopo 60 s di riscaldamento)
File (ogni cartella ha READY, config.json, gc.log, queries.log, rss.csv, run.log, storage.json; base_df10 ha anche partmap.txt):
- `lab/exp3-spark/results/base_df10/READY` (1 riga), `config.json` (35 righe), `rss.csv` (81 righe), `run.log` (7 righe) — LETTI TUTTI; `gc.log`, `partmap.txt`, `queries.log`, `storage.json` — CATALOGATI (letti con programma)
- `lab/exp3-spark/results/base_df10_b/READY`, `config.json`, `run.log` — LETTI TUTTI; `gc.log`, `queries.log`, `rss.csv`, `storage.json` — CATALOGATI
- `lab/exp3-spark/results/base_df40/READY`, `config.json`, `rss.csv`, `run.log` — LETTI TUTTI; `gc.log`, `queries.log`, `storage.json` — CATALOGATI
- `lab/exp3-spark/results/base_rdd10/READY`, `config.json`, `rss.csv`, `run.log` — LETTI TUTTI; `gc.log`, `queries.log`, `storage.json` — CATALOGATI
- `lab/exp3-spark/results/base_rdd10_b/READY`, `config.json`, `run.log` — LETTI TUTTI; `gc.log`, `queries.log`, `rss.csv`, `storage.json` — CATALOGATI
- `lab/exp3-spark/results/base_rdd40/READY`, `config.json`, `rss.csv`, `run.log` — LETTI TUTTI; `gc.log`, `queries.log`, `storage.json` — CATALOGATI
- Cosa contengono: READY = righe caricate, tempo di carico, id app, partizioni/date calde; config.json = comando spark-submit e opzioni JVM; rss.csv = serie t, VmRSS, RssAnon, RssFile, RssShmem (heap), heap dopo GC (le prove _b anche cpu_s); run.log = orari; gc.log = log ZGC; queries.log = una riga per query (ms, 8 gruppi = 8 paesi); storage.json = stato della cache dall'API REST di Spark (200 partizioni, memoria per partizione); partmap.txt = 200 partizioni del DF con date min/max e righe (somma 6.400.000).
- Decisioni: nessuna. Date: prove 2026-12-11 21:22-21:56 e ripetizioni _b 23:28-00:01 (UTC).
- Numeri (MISURATO; medie ricalcolate da me con awk sulle rss.csv, coincidono con calc.json):

| prova | VmRSS media MB (min-max) | heap RssShmem MB | anon MB | GC minori/maggiori in finestra | query | s/query | CPU core |
|---|---|---|---|---|---|---|---|
| base_rdd10 | 5.394 (4.019-6.516) | 4.627 | 741 | 23/1 | 654 | 0,103 | - |
| base_rdd10_b | 5.403 (4.018-6.561) | 4.620 | 757 | 23/1 | 655 | 0,103 | 0,355 |
| base_rdd40 | 6.060 (4.340-6.551) | 5.296 | 738 | 71/1 | 491 | 0,303 | - |
| base_df10 | 6.168 (4.682-6.600) | 5.457 | 685 | 103/35 | 401 | 0,484 | - |
| base_df10_b | 6.175 (4.506-6.550) | 5.496 | 652 | 101/41 | 411 | 0,461 | 1,052 |
| base_df40 | 6.242 (4.779-6.637) | 5.544 | 672 | 118/40 | 315 | 0,752 | - |

  Cache secondo Spark (storage.json): RDD 2.967 MB "Memory Deserialized", DF 2.128 MB "Disk Memory Deserialized", 200/200 partizioni, 0 MB su disco. Righe dei log GC interi: 148-431; queries.log 366-760 righe.
- Domande aperte: nessuna. Collegamenti: calc.py, gcstats.py, README sez. 3, 6, 7.

### Risultati delle prove "soft" (SoftMaxHeapSize) e "off" (off-heap di Spark)
- `lab/exp3-spark/results/soft_df10_2900m/READY`, `config.json`, `rss.csv`, `run.log` — LETTI TUTTI; `gc.log`, `queries.log`, `storage.json` — CATALOGATI
- `lab/exp3-spark/results/soft_df10_2900m_b/READY`, `config.json`, `run.log` — LETTI TUTTI; `gc.log`, `queries.log`, `rss.csv`, `storage.json` — CATALOGATI
- `lab/exp3-spark/results/soft_df10_3500m/READY`, `config.json`, `rss.csv`, `run.log` — LETTI TUTTI; `gc.log`, `queries.log`, `storage.json` — CATALOGATI
- `lab/exp3-spark/results/soft_rdd10_3700m/READY`, `config.json`, `rss.csv`, `run.log` — LETTI TUTTI; `gc.log`, `queries.log`, `storage.json` — CATALOGATI
- `lab/exp3-spark/results/soft_rdd10_3700m_b/READY`, `config.json`, `run.log` — LETTI TUTTI; `gc.log`, `queries.log`, `rss.csv`, `storage.json` — CATALOGATI
- `lab/exp3-spark/results/soft_rdd10_4500m/READY`, `config.json`, `rss.csv`, `run.log` — LETTI TUTTI; `gc.log`, `queries.log`, `storage.json` — CATALOGATI
- `lab/exp3-spark/results/off_df10/READY`, `config.json`, `rss.csv`, `run.log` — LETTI TUTTI; `gc.log`, `queries.log`, `storage.json` — CATALOGATI
- `lab/exp3-spark/results/off_df10_b/READY`, `config.json`, `run.log` — LETTI TUTTI; `gc.log`, `queries.log`, `rss.csv`, `storage.json` — CATALOGATI
- `lab/exp3-spark/results/off_rdd10/READY`, `config.json`, `rss.csv`, `run.log` — LETTI TUTTI; `gc.log`, `queries.log`, `storage.json` — CATALOGATI
- `lab/exp3-spark/results/off_rdd10_b/READY`, `config.json`, `run.log` — LETTI TUTTI; `gc.log`, `queries.log`, `rss.csv`, `storage.json` — CATALOGATI
- Cosa contengono: stesso formato delle prove base. Soft: opzione `-XX:SoftMaxHeapSize=...` in più. Off: `spark.memory.offHeap.enabled=true`, `offHeap.size=3g`, `spark.executor.memory=2g`, livello OFF_HEAP (in config.json `spark.executor.memory=2g` compare due volte).
- Decisioni: nessuna scritta. Date: 2026-12-11 21:56-22:46 e _b 23:36-00:18 UTC.
- Numeri (MISURATO; medie ricalcolate con awk):

| prova | VmRSS media MB (min-max) | heap MB | anon MB | GC min/magg in finestra | s/query | CPU core | cache Spark MB |
|---|---|---|---|---|---|---|---|
| soft_rdd10_4500m | 4.508 (3.879-4.909) | 3.814 | 667 | 52/2 | 0,102 | - | 2.967 |
| soft_rdd10_3700m | 4.061 (3.844-4.171) | 3.383 | 652 | 137/1 | 0,094 | - | 2.967 |
| soft_rdd10_3700m_b | 4.079 (3.763-4.167) | 3.406 | 647 | 145/1 | 0,097 | 0,330 | 2.967 |
| soft_df10_3500m | 3.973 (3.928-4.017) | 3.384 | 563 | 515/39 | 0,465 | - | 2.128 |
| soft_df10_2900m | 3.423 (3.367-3.501) | 2.839 | 557 | 1.938/206 | 0,492 | - | 2.128 |
| soft_df10_2900m_b | 3.460 (3.417-3.504) | 2.853 | 581 | 1.931/199 | 0,497 | 1,118 | 2.128 |
| off_rdd10 | 2.943 (2.234-3.067) | 1.902 | 1.015 | 184/56 | 0,245 | - | 548 (off heap, serializzata) |
| off_rdd10_b | 2.937 (2.364-3.025) | 1.931 | 979 | 187/61 | 0,236 | 0,817 | 548 |
| off_df10 | 3.529 (3.056-3.653) | 1.806 | 1.697 | 515/38 | 1,029 | - | 1.226 |
| off_df10_b | 3.499 (3.356-3.616) | 1.824 | 1.649 | 501/41 | 1,054 | 1,788 | 1.226 |

  I gc.log di soft_df10_2900m sono i più grandi (5.137-5.219 righe, 2.314-2.342 GC minori nell'intero log).
- Domande aperte: nessuna. Collegamenti: README sez. 6-8, gcstats.json, calc.json.

### Risultati delle prove "page" ed "pagez" (istantanea + espulsione dell'heap + 10 minuti di carico)
- `lab/exp3-spark/results/page_df10/`: READY, after_pageout.csv (61 righe), ana.log, analysis.txt, cold_parts.txt (180 righe, 0-179), config.json, lz4_cold.txt, lz4_heap.txt, page_summary.json, pages.txt, pages_summary.json, run.log, zram_cold.txt — LETTI TUTTI; gc.log, queries.log, storage.json — CATALOGATI
- `lab/exp3-spark/results/page_df40/`: READY, after_pageout.csv, ana.log, analysis.txt, cold_parts.txt (120 righe, 0-119), config.json, lz4_cold.txt, lz4_heap.txt, page_summary.json, pages.txt, pages_summary.json, run.log, zram_cold.txt — LETTI TUTTI; gc.log, queries.log, storage.json — CATALOGATI
- `lab/exp3-spark/results/page_rdd10/`: READY, after_pageout.csv, analysis.txt, cold_parts.txt (180 righe 0-179, consecutive), config.json, lz4_cold.txt, lz4_heap.txt, page_summary.json, pages.txt, pages_summary.json, run.log, zram_cold.txt — LETTI TUTTI; gc.log, queries.log, storage.json — CATALOGATI
- `lab/exp3-spark/results/page_rdd10b/`: READY, after_pageout.csv, ana.log, analysis.txt, config.json, lz4_heap.txt, page_summary.json, pages.txt, pages_summary.json, run.log, zram_cold.txt — LETTI TUTTI; gc.log, queries.log, storage.json — CATALOGATI
- `lab/exp3-spark/results/page_rdd40/`: READY, after_pageout.csv, ana.log, analysis.txt, config.json, lz4_cold.txt, lz4_heap.txt, page_summary.json, pages.txt, pages_summary.json, run.log, zram_cold.txt — LETTI TUTTI; gc.log, queries.log, storage.json — CATALOGATI
- `lab/exp3-spark/results/pagez_df10/`: READY, after_pageout.csv, ana.log, analysis.txt, config.json, lz4_cold.txt, lz4_heap.txt, page_summary.json, pages.txt, pages_summary.json, run.log, zram_cold.txt — LETTI TUTTI; gc.log, queries.log, storage.json — CATALOGATI
- `lab/exp3-spark/results/pagez_rdd10/`: READY, after_pageout.csv, ana.log, analysis.txt, config.json, lz4_heap.txt, page_summary.json, pages.txt, pages_summary.json, run.log, zram_cold.txt — LETTI TUTTI; gc.log, queries.log, storage.json — CATALOGATI
- Cosa contengono: "page" = con -XX:-ZProactive; "pagez" = ZGC normale. ana.log = 3 righe di lettura + analysis.txt (controllato con diff); analysis.txt = analisi HprofCold; cold_parts.txt = elenco partizioni fredde; after_pageout.csv = RSS e zram ogni 10 s per 600 s; lz4_*.txt e zram_cold.txt = compressione; pages.txt/pages_summary.json = pagine tornate in RAM; page_summary.json = stato prima/dopo/fine.
- Decisioni: nessuna. Date: 2026-12-11 20:27-23:26 UTC.
- Numeri (MISURATO):

| prova | oggetti | byte freddi / totale (quota) | lz4 freddi | zram freddi (usedMB) | pagine solo fredde tornate | miste MB (tornate) | solo calde tornate | rif. freddo→caldo / caldo→freddo | zram fine prova (orig MB) |
|---|---|---|---|---|---|---|---|---|---|
| page_rdd10 | 66.474.604 | 2.575 / 2.907 MB (0,8858) | 2,136 | 2,082 (1.179,7) | 0,11% (716 pag.) | 3,1 (87,7%) | 89,1% | 360 / 180 | 2.499 |
| page_rdd10b | 66.475.381 | uguale (0,8858) | - | 2,082 | 0,00% (1 pag.) | 1,2 (66%) | 29,6% | 360 / 180 | 2.499 |
| page_rdd40 | 66.478.015 | 1.717 / 2.908 MB (0,5904) | 2,135 | 2,079 (787,4) | 0,12% | 3,3 (87,1%) | 97,2% | 240 / 120 | 1.685 |
| page_df10 | 652.856 | 2.004 / 2.282 MB (0,8781) | 1,486 | 1,459 (1.274,3) | 4,00% | 5,7 (98,4%) | 20,0% | 1.057 / 180 | 2.127 |
| page_df40 | 636.171 | 1.328 / 2.486 MB (0,5342) | 1,486 | 1,459 (852,5) | 3,87% | 0,5 (100%) | 5,25% | 704 / 120 | 2.118 |
| pagez_rdd10 (ZGC normale) | 66.475.562 | 0,8858 | - | 2,082 | **100%** | 1,1 (100%) | 61,2% | 360 / 180 | **28** |
| pagez_df10 (ZGC normale) | 629.128 | 1.993 / 2.483 MB (0,8024) | 1,484 | 1,457 (1.259,4) | **0,81%** | 0,0 | 2,8% | 1.054 / 180 | 2.142 |

  Byte "freddi" in byte esatti: RDD 2.575.352.576 B = 2.456 MiB (in MB binari del README). Controllo parola di classe: RDD 0-4 incoerenti (tutti "fuori copia"), DF 96-132 fuori copia; 0 oggetti sovrapposti in tutte le prove. Heap intero lz4: 2,388 (rdd10), 2,553 (rdd40), 2,310 (df10), 2,004 (df40), 2,089 (pagez_df10). Freddo RDD per classe: byte[] 1.215,5 MB, String 873,1, Event 350,7, Object[] 16,7. Istantanea: processo fermo 3,5-4,9 s, dump 2,1-7,5 s.
  pagez_rdd10: in after_pageout.csv zram passa da 2.499 MB a 1.822 MB a t=240 s e a 29 MB a t=250 s (GC(43) Major Collection "Proactive" alle 23:06:31, 368 s dall'avvio, letto nel gc.log); RSS fine 6.307 MB. pagez_df10: 48 GC maggiori nel gc.log fra pageout e fine prova (contati da me; il README dice 49).
  Nota: in page_df40, pagez_df10, page_rdd10b e pagez_rdd10 una parte delle pagine non è stata espulsa dal pageout (159.292, 233.355, 72.802, 72.899 pagine) ed è esclusa dal conteggio; in page_df10 e page_rdd10 questo controllo non c'era ancora (manca present_after_pageout).
- Domande aperte: causa del 4% di pagine fredde DF tornate (vedi README). La quota fredda pagez_df10 (0,8024) è più bassa di page_df10 (0,8781) per 192,6 MB di long[] caldi: il file non lo spiega.
- Collegamenti: README sez. 1-5, calc.py, projection.py.

### `lab/exp3-spark/results/calc.json` (205 righe) — CATALOGATO (letto con programma)
- Cosa contiene: uscita di calc.py. Per rdd10/rdd40/df10/df40: vivo, freddo A, quota, zram usato, liberati A e B, RSS media, % RSS A/B, % vivo, margine ZGC; per soft_* e off_*: RSS media, heap, fuori heap.
- Numeri (STIMATO per "liberati", MISURATO il resto): rdd10 liberati A 1.276 / B 1.421 MB = 23,7% / 26,3% RSS; rdd40 850/947 = 14,0/15,6%; df10 637/626 = 10,3/10,2%; df40 414/415 = 6,6/6,7%; freddo secondo Spark rdd10 2.671 MB su cache 2.968; margine ZGC su vivo 0,67 / 0,91 / 1,51 / 1,34. Fuori heap: off_df10 1.722 MB, off_rdd10 1.040 MB.

### `lab/exp3-spark/results/gcstats.json` (125 righe) — LETTO TUTTO
- Cosa contiene: uscita di gcstats.py per le 16 prove base/soft/off: minuti (6,6), GC minori/maggiori, numero query e tempo medio, CPU (solo prove _b). Valori riportati nelle tabelle sopra (MISURATO).

### `lab/exp3-spark/results/projection.json` (41 righe) — LETTO TUTTO
- Cosa contiene: uscita di projection.py. STIMATO: rdd10 32g A 26,7 / B 29,8, con SoftMax 36,4/40,5; 64g 27,2/30,2, con SoftMax 37,0/41,2; rdd40 15,6-17,6; df10 32g 11,4/11,2, con SoftMax 21,6/21,2; 64g 11,5/11,3, con SoftMax 22,0/21,6; df40 7,3-7,4.

### Elenco completo dei percorsi coperti dalle voci di gruppo sopra (code e risultati exp3)
Ogni percorso qui sotto è descritto nella voce di gruppo corrispondente ("queue1.sh … queue5.sh", "Risultati delle prove base / soft / off / page"). LEGGI = letto per intero; DATI = catalogato con programma.

- `lab/exp3-spark/queue2.sh` — LETTO TUTTO
- `lab/exp3-spark/queue3.sh` — LETTO TUTTO
- `lab/exp3-spark/queue4.sh` — LETTO TUTTO
- `lab/exp3-spark/queue5.sh` — LETTO TUTTO
- `lab/exp3-spark/results/base_df10/config.json` — LETTO TUTTO
- `lab/exp3-spark/results/base_df10/gc.log` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/base_df10/partmap.txt` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/base_df10/queries.log` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/base_df10/rss.csv` — LETTO TUTTO
- `lab/exp3-spark/results/base_df10/run.log` — LETTO TUTTO
- `lab/exp3-spark/results/base_df10/storage.json` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/base_df10_b/config.json` — LETTO TUTTO
- `lab/exp3-spark/results/base_df10_b/gc.log` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/base_df10_b/queries.log` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/base_df10_b/rss.csv` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/base_df10_b/run.log` — LETTO TUTTO
- `lab/exp3-spark/results/base_df10_b/storage.json` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/base_df40/config.json` — LETTO TUTTO
- `lab/exp3-spark/results/base_df40/gc.log` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/base_df40/queries.log` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/base_df40/rss.csv` — LETTO TUTTO
- `lab/exp3-spark/results/base_df40/run.log` — LETTO TUTTO
- `lab/exp3-spark/results/base_df40/storage.json` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/base_rdd10/config.json` — LETTO TUTTO
- `lab/exp3-spark/results/base_rdd10/gc.log` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/base_rdd10/queries.log` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/base_rdd10/rss.csv` — LETTO TUTTO
- `lab/exp3-spark/results/base_rdd10/run.log` — LETTO TUTTO
- `lab/exp3-spark/results/base_rdd10/storage.json` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/base_rdd10_b/config.json` — LETTO TUTTO
- `lab/exp3-spark/results/base_rdd10_b/gc.log` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/base_rdd10_b/queries.log` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/base_rdd10_b/rss.csv` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/base_rdd10_b/run.log` — LETTO TUTTO
- `lab/exp3-spark/results/base_rdd10_b/storage.json` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/base_rdd40/config.json` — LETTO TUTTO
- `lab/exp3-spark/results/base_rdd40/gc.log` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/base_rdd40/queries.log` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/base_rdd40/rss.csv` — LETTO TUTTO
- `lab/exp3-spark/results/base_rdd40/run.log` — LETTO TUTTO
- `lab/exp3-spark/results/base_rdd40/storage.json` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/off_df10/config.json` — LETTO TUTTO
- `lab/exp3-spark/results/off_df10/gc.log` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/off_df10/queries.log` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/off_df10/rss.csv` — LETTO TUTTO
- `lab/exp3-spark/results/off_df10/run.log` — LETTO TUTTO
- `lab/exp3-spark/results/off_df10/storage.json` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/off_df10_b/config.json` — LETTO TUTTO
- `lab/exp3-spark/results/off_df10_b/gc.log` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/off_df10_b/queries.log` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/off_df10_b/rss.csv` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/off_df10_b/run.log` — LETTO TUTTO
- `lab/exp3-spark/results/off_df10_b/storage.json` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/off_rdd10/config.json` — LETTO TUTTO
- `lab/exp3-spark/results/off_rdd10/gc.log` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/off_rdd10/queries.log` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/off_rdd10/rss.csv` — LETTO TUTTO
- `lab/exp3-spark/results/off_rdd10/run.log` — LETTO TUTTO
- `lab/exp3-spark/results/off_rdd10/storage.json` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/off_rdd10_b/config.json` — LETTO TUTTO
- `lab/exp3-spark/results/off_rdd10_b/gc.log` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/off_rdd10_b/queries.log` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/off_rdd10_b/rss.csv` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/off_rdd10_b/run.log` — LETTO TUTTO
- `lab/exp3-spark/results/off_rdd10_b/storage.json` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/page_df10/READY` — LETTO TUTTO
- `lab/exp3-spark/results/page_df10/after_pageout.csv` — LETTO TUTTO
- `lab/exp3-spark/results/page_df10/ana.log` — LETTO TUTTO
- `lab/exp3-spark/results/page_df10/analysis.txt` — LETTO TUTTO
- `lab/exp3-spark/results/page_df10/cold_parts.txt` — LETTO TUTTO
- `lab/exp3-spark/results/page_df10/config.json` — LETTO TUTTO
- `lab/exp3-spark/results/page_df10/gc.log` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/page_df10/lz4_cold.txt` — LETTO TUTTO
- `lab/exp3-spark/results/page_df10/lz4_heap.txt` — LETTO TUTTO
- `lab/exp3-spark/results/page_df10/page_summary.json` — LETTO TUTTO
- `lab/exp3-spark/results/page_df10/pages.txt` — LETTO TUTTO
- `lab/exp3-spark/results/page_df10/pages_summary.json` — LETTO TUTTO
- `lab/exp3-spark/results/page_df10/queries.log` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/page_df10/run.log` — LETTO TUTTO
- `lab/exp3-spark/results/page_df10/storage.json` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/page_df10/zram_cold.txt` — LETTO TUTTO
- `lab/exp3-spark/results/page_df40/READY` — LETTO TUTTO
- `lab/exp3-spark/results/page_df40/after_pageout.csv` — LETTO TUTTO
- `lab/exp3-spark/results/page_df40/ana.log` — LETTO TUTTO
- `lab/exp3-spark/results/page_df40/analysis.txt` — LETTO TUTTO
- `lab/exp3-spark/results/page_df40/cold_parts.txt` — LETTO TUTTO
- `lab/exp3-spark/results/page_df40/config.json` — LETTO TUTTO
- `lab/exp3-spark/results/page_df40/gc.log` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/page_df40/lz4_cold.txt` — LETTO TUTTO
- `lab/exp3-spark/results/page_df40/lz4_heap.txt` — LETTO TUTTO
- `lab/exp3-spark/results/page_df40/page_summary.json` — LETTO TUTTO
- `lab/exp3-spark/results/page_df40/pages.txt` — LETTO TUTTO
- `lab/exp3-spark/results/page_df40/pages_summary.json` — LETTO TUTTO
- `lab/exp3-spark/results/page_df40/queries.log` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/page_df40/run.log` — LETTO TUTTO
- `lab/exp3-spark/results/page_df40/storage.json` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/page_df40/zram_cold.txt` — LETTO TUTTO
- `lab/exp3-spark/results/page_rdd10/READY` — LETTO TUTTO
- `lab/exp3-spark/results/page_rdd10/after_pageout.csv` — LETTO TUTTO
- `lab/exp3-spark/results/page_rdd10/analysis.txt` — LETTO TUTTO
- `lab/exp3-spark/results/page_rdd10/cold_parts.txt` — LETTO TUTTO
- `lab/exp3-spark/results/page_rdd10/config.json` — LETTO TUTTO
- `lab/exp3-spark/results/page_rdd10/gc.log` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/page_rdd10/lz4_cold.txt` — LETTO TUTTO
- `lab/exp3-spark/results/page_rdd10/lz4_heap.txt` — LETTO TUTTO
- `lab/exp3-spark/results/page_rdd10/page_summary.json` — LETTO TUTTO
- `lab/exp3-spark/results/page_rdd10/pages.txt` — LETTO TUTTO
- `lab/exp3-spark/results/page_rdd10/pages_summary.json` — LETTO TUTTO
- `lab/exp3-spark/results/page_rdd10/queries.log` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/page_rdd10/run.log` — LETTO TUTTO
- `lab/exp3-spark/results/page_rdd10/storage.json` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/page_rdd10/zram_cold.txt` — LETTO TUTTO
- `lab/exp3-spark/results/page_rdd10b/READY` — LETTO TUTTO
- `lab/exp3-spark/results/page_rdd10b/after_pageout.csv` — LETTO TUTTO
- `lab/exp3-spark/results/page_rdd10b/ana.log` — LETTO TUTTO
- `lab/exp3-spark/results/page_rdd10b/analysis.txt` — LETTO TUTTO
- `lab/exp3-spark/results/page_rdd10b/config.json` — LETTO TUTTO
- `lab/exp3-spark/results/page_rdd10b/gc.log` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/page_rdd10b/lz4_heap.txt` — LETTO TUTTO
- `lab/exp3-spark/results/page_rdd10b/page_summary.json` — LETTO TUTTO
- `lab/exp3-spark/results/page_rdd10b/pages.txt` — LETTO TUTTO
- `lab/exp3-spark/results/page_rdd10b/pages_summary.json` — LETTO TUTTO
- `lab/exp3-spark/results/page_rdd10b/queries.log` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/page_rdd10b/run.log` — LETTO TUTTO
- `lab/exp3-spark/results/page_rdd10b/storage.json` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/page_rdd10b/zram_cold.txt` — LETTO TUTTO
- `lab/exp3-spark/results/page_rdd40/READY` — LETTO TUTTO
- `lab/exp3-spark/results/page_rdd40/after_pageout.csv` — LETTO TUTTO
- `lab/exp3-spark/results/page_rdd40/ana.log` — LETTO TUTTO
- `lab/exp3-spark/results/page_rdd40/analysis.txt` — LETTO TUTTO
- `lab/exp3-spark/results/page_rdd40/config.json` — LETTO TUTTO
- `lab/exp3-spark/results/page_rdd40/gc.log` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/page_rdd40/lz4_cold.txt` — LETTO TUTTO
- `lab/exp3-spark/results/page_rdd40/lz4_heap.txt` — LETTO TUTTO
- `lab/exp3-spark/results/page_rdd40/page_summary.json` — LETTO TUTTO
- `lab/exp3-spark/results/page_rdd40/pages.txt` — LETTO TUTTO
- `lab/exp3-spark/results/page_rdd40/pages_summary.json` — LETTO TUTTO
- `lab/exp3-spark/results/page_rdd40/queries.log` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/page_rdd40/run.log` — LETTO TUTTO
- `lab/exp3-spark/results/page_rdd40/storage.json` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/page_rdd40/zram_cold.txt` — LETTO TUTTO
- `lab/exp3-spark/results/pagez_df10/READY` — LETTO TUTTO
- `lab/exp3-spark/results/pagez_df10/after_pageout.csv` — LETTO TUTTO
- `lab/exp3-spark/results/pagez_df10/ana.log` — LETTO TUTTO
- `lab/exp3-spark/results/pagez_df10/analysis.txt` — LETTO TUTTO
- `lab/exp3-spark/results/pagez_df10/config.json` — LETTO TUTTO
- `lab/exp3-spark/results/pagez_df10/gc.log` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/pagez_df10/lz4_cold.txt` — LETTO TUTTO
- `lab/exp3-spark/results/pagez_df10/lz4_heap.txt` — LETTO TUTTO
- `lab/exp3-spark/results/pagez_df10/page_summary.json` — LETTO TUTTO
- `lab/exp3-spark/results/pagez_df10/pages.txt` — LETTO TUTTO
- `lab/exp3-spark/results/pagez_df10/pages_summary.json` — LETTO TUTTO
- `lab/exp3-spark/results/pagez_df10/queries.log` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/pagez_df10/run.log` — LETTO TUTTO
- `lab/exp3-spark/results/pagez_df10/storage.json` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/pagez_df10/zram_cold.txt` — LETTO TUTTO
- `lab/exp3-spark/results/pagez_rdd10/READY` — LETTO TUTTO
- `lab/exp3-spark/results/pagez_rdd10/after_pageout.csv` — LETTO TUTTO
- `lab/exp3-spark/results/pagez_rdd10/ana.log` — LETTO TUTTO
- `lab/exp3-spark/results/pagez_rdd10/analysis.txt` — LETTO TUTTO
- `lab/exp3-spark/results/pagez_rdd10/config.json` — LETTO TUTTO
- `lab/exp3-spark/results/pagez_rdd10/gc.log` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/pagez_rdd10/lz4_heap.txt` — LETTO TUTTO
- `lab/exp3-spark/results/pagez_rdd10/page_summary.json` — LETTO TUTTO
- `lab/exp3-spark/results/pagez_rdd10/pages.txt` — LETTO TUTTO
- `lab/exp3-spark/results/pagez_rdd10/pages_summary.json` — LETTO TUTTO
- `lab/exp3-spark/results/pagez_rdd10/queries.log` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/pagez_rdd10/run.log` — LETTO TUTTO
- `lab/exp3-spark/results/pagez_rdd10/storage.json` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/pagez_rdd10/zram_cold.txt` — LETTO TUTTO
- `lab/exp3-spark/results/soft_df10_2900m/config.json` — LETTO TUTTO
- `lab/exp3-spark/results/soft_df10_2900m/gc.log` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/soft_df10_2900m/queries.log` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/soft_df10_2900m/rss.csv` — LETTO TUTTO
- `lab/exp3-spark/results/soft_df10_2900m/run.log` — LETTO TUTTO
- `lab/exp3-spark/results/soft_df10_2900m/storage.json` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/soft_df10_2900m_b/config.json` — LETTO TUTTO
- `lab/exp3-spark/results/soft_df10_2900m_b/gc.log` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/soft_df10_2900m_b/queries.log` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/soft_df10_2900m_b/rss.csv` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/soft_df10_2900m_b/run.log` — LETTO TUTTO
- `lab/exp3-spark/results/soft_df10_2900m_b/storage.json` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/soft_df10_3500m/config.json` — LETTO TUTTO
- `lab/exp3-spark/results/soft_df10_3500m/gc.log` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/soft_df10_3500m/queries.log` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/soft_df10_3500m/rss.csv` — LETTO TUTTO
- `lab/exp3-spark/results/soft_df10_3500m/run.log` — LETTO TUTTO
- `lab/exp3-spark/results/soft_df10_3500m/storage.json` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/soft_rdd10_3700m/config.json` — LETTO TUTTO
- `lab/exp3-spark/results/soft_rdd10_3700m/gc.log` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/soft_rdd10_3700m/queries.log` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/soft_rdd10_3700m/rss.csv` — LETTO TUTTO
- `lab/exp3-spark/results/soft_rdd10_3700m/run.log` — LETTO TUTTO
- `lab/exp3-spark/results/soft_rdd10_3700m/storage.json` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/soft_rdd10_3700m_b/config.json` — LETTO TUTTO
- `lab/exp3-spark/results/soft_rdd10_3700m_b/gc.log` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/soft_rdd10_3700m_b/queries.log` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/soft_rdd10_3700m_b/rss.csv` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/soft_rdd10_3700m_b/run.log` — LETTO TUTTO
- `lab/exp3-spark/results/soft_rdd10_3700m_b/storage.json` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/soft_rdd10_4500m/config.json` — LETTO TUTTO
- `lab/exp3-spark/results/soft_rdd10_4500m/gc.log` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/soft_rdd10_4500m/queries.log` — CATALOGATO (letto con programma)
- `lab/exp3-spark/results/soft_rdd10_4500m/rss.csv` — LETTO TUTTO
- `lab/exp3-spark/results/soft_rdd10_4500m/run.log` — LETTO TUTTO
- `lab/exp3-spark/results/soft_rdd10_4500m/storage.json` — CATALOGATO (letto con programma)

## C. Verifica KVM su GitHub Actions (`lab/gha-kvm/`)

### `lab/gha-kvm/RISULTATO.txt` (32 righe) — LETTO TUTTO
- Cosa contiene: rapporto di una macchina GitHub Actions (runner "ubuntu26 20261129.15.1") del 14/12/2026 01:55 UTC: /dev/kvm presente (gruppo kvm), flag vmx/svm su 4 righe di CPU, 2 CPU Intel Xeon Platinum 8573C, RAM 7.930 MB, swap su file 3 GB, disco NVMe 75 GB ("MSFT NVMe Accelerator v1.0", 15 GB liberi), prova QEMU con `-enable-kvm` uscita 0 (il kernel ospite scrive "Hypervisor detected: KVM"), fio lettura casuale 4k per 20 s: 5.627 IOPS, latenza media 175,7 µs.
- Decisioni con data: nessuna scritta nel file; commit 2026-12-14 "Verifica KVM su GitHub Actions: risultato" (due commit: il primo aveva QEMU fallito, il secondo con il log completo).
- Numeri (MISURATO): 2 vCPU, 7.930 MB RAM, 5.627 IOPS, 175,7 µs di latenza media 4k su NVMe di Azure.
- Domande aperte: il file non dice a cosa serve la verifica; dal titolo dei commit vicini (revisione S: "la latenza NVMe decide anche il valore del candidato 1") sembra servire a misurare la latenza NVMe e la possibilità di usare macchine virtuali gratis per i test (deduzione mia, non verificata).
- Collegamenti: qemu.log.

### `lab/gha-kvm/qemu.log` (510 righe) — CATALOGATO (letto con programma)
- Cosa contiene: uscita della console della prova QEMU: primo tentativo fallito ("could not open kernel file ... Permission denied"), poi avvio del kernel Linux 7.0.0-1020-azure dentro QEMU (SeaBIOS, iPXE) con KVM attivo ("Booting paravirtualized kernel on KVM", kvm-clock), 1 CPU, 256 MB, e alla fine "Kernel panic - not syncing: VFS: Unable to mount root fs" (atteso: non c'era un disco radice, la prova serviva solo a vedere se KVM funziona).
- Numeri (MISURATO): avvio fino al panic in circa 0,95 s.
- Serve a: dimostrare che sui runner GitHub Actions la virtualizzazione KVM funziona.

## D. Prova GTO: picco del gruppo e valore del coordinamento (`lab/gto-picco/`)

Idea diversa da Java: gruppo di aziende in un parco industriale olandese con contratto di trasporto di gruppo (GTO), scheda `docs/ricerca-idee/temi/U1-olix-scarsita.md`. Tutto del 14/12/2026, lavoro di Claude ("su richiesta" per la parte 2).

### `lab/gto-picco/.gitignore` (3 righe) — LETTO TUTTO
- Cosa contiene: esclude `dati/` (dati scaricati e file grandi rigenerabili) e `__pycache__/`. Nessuna decisione/numero.

### `lab/gto-picco/README-coordinamento.md` (202 righe) — LETTO TUTTO
- Cosa contiene: parte 2 della prova GTO. Domanda: quanto abbassa ancora il picco un software di coordinamento, oltre al vantaggio naturale del gruppo (che va al gruppo senza di noi, perché l'ACM ha tolto il fattore 1,21)? Dati KIT 2017 (29 PMI tedesche, 15 min), 600 gruppi casuali da 8 e 600 da 20 (seme 20261215); due leve: spostamento di una quota f = 5/10/20% del carico entro W = 2 o 4 ore nello stesso giorno, o batteria condivisa 0,5-1 kWh/kW; due versioni: "conosce il futuro" (ottimo) e "solo il passato" (realistica, parametro q scelto sul 2016 e applicato al 2017 senza ritocchi).
- Riga "cosa vendiamo e a chi": software che coordina i carichi (ed eventualmente una batteria) di un gruppo di aziende di un parco olandese con GTO; si conta solo la riduzione oltre il picco naturale.
- Decisioni con data (14/12/2026, Claude): q scelto sul 2016 per non toccare il 2017; gruppi da 8 perché l'hub medio olandese ha 7,9 aziende (dalla scheda, non riverificato); quota a noi 25%.
- Numeri:
  - MISURATO (simulazione su dati veri): rapporto naturale 0,760 (8 aziende) e 0,708 (20) [ma coord_risultati.csv dà 0,7100 per i 600 gruppi da 20: piccola incoerenza, i "punti in meno" sono calcolati su 0,710]; realistico 20 aziende, 20% in 4 h: 0,646 (−6,8 punti); futuro noto 20%/4h: 0,568 (97% dei gruppi sotto 0,60); batteria 1 kWh/kW: realistico 0,632, futuro noto 0,556 (99%); 8 aziende: realistico migliore 0,684 (spost.) / 0,654 (batteria).
  - STIMATO: con una previsione a metà strada si arriverebbe a circa 0,607 (interpolazione, non simulata).
  - STIMATO, valore €/anno (solo spostamento, realistico, 70-123 €/kW/anno): hub 8 x 200 kW 4.500-14.700 €/anno, a noi 1.100-3.700; hub 20 x 200 kW 9.300-33.500, a noi 2.300-8.400; aziende KIT vere circa 5 volte meno (8 aziende: 880-2.900 €, a noi 220-720 €).
  - STIMATO: batteria 20 x 200 kW risparmia 11.300-24.500 €/anno (realistica) ma costa 55.000-178.000 €/anno: non si ripaga sulla sola tariffa di potenza.
  - RIPORTATO (dalle schede, non riletti): tariffe Liander 2,29 e 3,57 €/kW/mese, 70,32-122,76 €/kW/anno; batterie 312-500 €/kWh; hub medio 7,9 aziende da circa 200 kW; quota spostabile 5,2-7,1% [U5020].
  - Controllo: errore massimo dell'energia giornaliera 1×10⁻¹³; differenza awk-Python 2,2×10⁻⁸.
- Domande aperte (scritte): quanta parte del carico di una PMI olandese è spostabile (ipotesi chiave, non misurata); se l'ACM ha davvero tolto il fattore 1,21 (dice la revisione, R5001 non riletto in questo file); se un gruppo paga il 25% (nessun cliente sentito); vincolo "stesso trasformatore" non rispettato dai gruppi casuali; un solo anno; previsione del giorno dopo non provata.
- Collegamenti: README.md (parte 1), `docs/ricerca-idee/revisione-U1-U3-giro1.md`, `docs/ricerca-idee/calcoli/U1_gto_fee_sim.py` (metodo B: 7,5% e 6,9%, d'accordo con 7,6% e 7,1%), coordinamento.py, valore_hub.py, verifica_coord.*, verifica_valore.sh/.out (citati ma NON in questo gruppo).

### `lab/gto-picco/README.md` (178 righe) — LETTO TUTTO
- Cosa contiene: parte 1 della prova GTO: picco del gruppo contro somma dei picchi delle singole aziende, SENZA coordinamento, su dati aperti. Dataset principale KIT (50 PMI industriali tedesche, 15 min, Zenodo 3899018, CC-BY-4.0: 20 aziende 2016, 30 nel 2017) e secondo BDG2 (Building Data Genome 2, edifici soprattutto universitari, orari, 2017, 793 edifici in 9 siti). 2.000 gruppi casuali per N = 5, 10, 20, 30; rapporto annuo, mensile e "in bolletta" (tariffa Liander). Sensibilità: senza picchi isolati, KIT misto 49, pari taglia, KIT a 1 ora.
- In testa: "Aggiornamento 14/12 (verificato): l'ACM ha tolto il fattore 1,21 dal codice finale [R5001, righe 588-593 e 2020-2021]"; quindi il risparmio in bolletta senza coordinamento è 24,5% (KIT, 20 aziende).
- Riga "cosa vendiamo e a chi" (dalla scheda): software per il gruppo di aziende di un parco industriale olandese con GTO.
- Decisioni con data (14/12/2026, Claude): KIT come dataset principale (gratis, senza registrazione, 15 min, PMI); BDG2 come secondo; scartati EMSx (6,2 GB), EWELD (sito bloccato), dati dei gestori olandesi (aggregati per CAP, non verificato), NREL ComStock (simulati); tolta la colonna LG 28 del 2017 (identica a LG 27) e le ultime 100 righe vuote; zeri lunghi tenuti come chiusure vere (non verificato).
- Numeri (MISURATO sui dati KIT/BDG2, mediane): KIT 20 aziende 2017: annuo 0,708 (p10-p90 0,674-0,739), mensile 0,790, bolletta 0,755; tutte le 29 del 2017: 0,692 / 0,782 / 0,744; tutte le 20 del 2016: 0,798 / 0,850 / 0,829; BDG2 N=10-30: annuo 0,846-0,819, bolletta 0,878-0,858; KIT a 1 ora: rapporto più alto di 0,03-0,05; BDG2 per sito a N=30 da 0,702 (Panther) a 0,904 (Bear). Picchi KIT 2016 da 44 kW a 4,7 MW (mediana 457 kW), 2017 da 8 a 168 kW (mediana 28 kW).
- Numeri STIMATI/RIPORTATI: soglie della scheda 60% (ipotesi), 70%, 82,6% (=1/1,21); risparmio con 1,21: 8,6% (caso storico); tariffe Liander 2,29 e 3,57 €/kW/mese (RIPORTATO dalla scheda [U1022], non rilette).
- Conclusioni scritte: il 60% non si raggiunge mai in modo naturale; il 70% sul picco annuo si tocca con 20-29 PMI piccole a 15 min; per arrivare al 60% serve il coordinamento (abbassare il picco del 15-20% rispetto al naturale). La prova successiva (coordinamento) "serve il tuo sì" → poi fatta nella parte 2.
- Domande aperte (scritte): somiglianza delle aziende KIT a un parco olandese; come il gestore conta i picchi (kW contratto vs picco vero); fattore 1,21 su entrambe le voci (poi chiarito dall'aggiornamento); tariffe non rilette; licenza BDG2 non controllata; vincolo "stesso trasformatore" [U1033] non rispettato; zeri KIT.
- Collegamenti: scheda U1, picco_gruppo.py, risultati.*, campione_gruppi.csv, verifica.*, statistiche.*, dati/ (non in git).

### `lab/gto-picco/campione_gruppi.csv` (721 righe) — CATALOGATO (letto con programma)
- Cosa contiene: i primi 40 gruppi di ogni caso non normalizzato (18 casi x 40 = 720 righe): numero, pool (KIT2016, KIT2017, KIT49_misto, KIT*_1h, BDG2_<sito>), N, r_anno, r_mese, r_bolletta, membri separati da "|". Serve al secondo calcolo in awk (verifica.awk).

### `lab/gto-picco/coord_campione.csv` (9 righe) — LETTO TUTTO
- Cosa contiene: 8 gruppi KIT 2017 (4 da 8 aziende, 4 da 20) con i nomi delle colonne "LG xx", usati da verifica_coord.awk. Nessuna decisione/numero.

### `lab/gto-picco/coord_gruppi.csv` (26401 righe) — CATALOGATO (letto con programma)
- Cosa contiene: un riga per gruppo e per caso principale (44 casi x 600 gruppi = 26.400): N, leva, versione, somma dei picchi individuali, picco naturale, picco coordinato, e gli stessi valori sommati mese per mese. Serve a valore_hub.py (valori in €).

### `lab/gto-picco/coord_risultati.csv` (173 righe) — CATALOGATO (letto con programma)
- Cosa contiene: riassunto per caso (172 righe: 44 principali + sensibilità su tutti i q): rapporto naturale, coordinato (mediana, p10, p90), punti in meno, % kW risparmiati, quota sotto 0,60, bolletta, €/kW, errore di energia.
- Numeri (MISURATO in simulazione): naturale 0,7596 (8) e 0,7100 (20); 20 aziende: futuro 20%/4h 0,5680 (96,7% sotto 0,60), realistico 0,6460 (4,2%); batteria 1 kWh/kW futuro 0,5558 (99,3%), realistico 0,6325; 8 aziende: futuro 20%/4h 0,6077, realistico 0,6840; bolletta naturale/individuale 0,796 (8) e 0,757 (20). Col futuro noto lo spostamento del 5-10% toglie esattamente il 5-10% dei kW.

### `lab/gto-picco/coord_run.log` (200 righe) — CATALOGATO (letto con programma)
- Cosa contiene: uscita a schermo di coordinamento.py: dati (KIT 2017 34.944 quarti d'ora in 364 giorni; 2016 35.140 in 366), q scelti sul 2016 (0,6-0,95), tabella dei risultati principali e di sensibilità, errore massimo energia 1,02×10⁻¹³, tempo totale 475 s.

### `lab/gto-picco/coord_taratura_2016.csv` (145 righe) — LETTO TUTTO
- Cosa contiene: taratura del parametro q sul 2016: per N=8 (gruppi da 8) e N=20 (gruppi da 16, perché il 2016 ha 20 aziende), per ogni leva e ogni q 0,60-1,00: rapporto annuo medio, naturale (0,855 e 0,816), bolletta media.
- Decisioni: q scelto = minimo del rapporto annuo medio (es. 20 aziende, 20%/4h: q = 0,90; batteria 1 kWh/kW: q = 0,85). Data 14/12/2026.
- Numeri (MISURATO in simulazione): sul 2016 il realistico migliora poco (es. N=20 spost. 20%/4h 0,767 contro 0,816 naturale; batteria 1 kWh/kW 0,728).

### `lab/gto-picco/coord_valore_hub.csv` (133 righe) — LETTO TUTTO
- Cosa contiene: uscita di valore_hub.py: per 44 casi x 3 taglie (KIT vere: somma picchi 314 kW per 8 e 792,1 kW per 20; 200 kW/azienda; 400 kW/azienda): kW risparmiati, € a 70,32 / 87,72 / 122,76 €/kW/anno, € in bolletta, quota 25% min e max, e per la batteria kWh e costo annuo.
- Numeri (STIMATO): es. 20 x 200 kW realistico spost. 20%/4h: 272,7 kW, 19.177-33.478 €/anno, quota 4.345-8.370 €; 10%/2h: 132,4 kW, 9.307 €/anno a 70 €/kW. Batteria 1 kWh/kW 20 x 200 kW: 2.840 kWh, costo 110.939-177.502 €/anno; realistica risparmia 22.489-39.260 €/anno.
- Nota: il README dice batteria 20 x 200 kW "55.000-178.000 €/anno": è la forbice da 0,5 kWh/kW (55.469 min) a 1 kWh/kW (177.502 max).

### `lab/gto-picco/coordinamento.py` (464 righe) — LETTO TUTTO
- Cosa contiene: simulazione della parte 2 (vedi README-coordinamento): lettura KIT (riusa carica_kit di picco_gruppo.py), gruppi casuali (seme 20261215, 600 per caso, 200 per la taratura), spostamento con futuro noto (bisezione 32 passi + assegnazione "prima la scadenza più vicina"), batteria con futuro noto (bisezione + simulazione, anche mese per mese), versione realistica (soglia = max(picco del mese già raggiunto, q x massimo naturale dei 28 giorni prima)), 4 processi in parallelo; scrive coord_*.csv.
- Decisioni: parametri FS (5/10/20%), WS (2/4 h), ES (0,5/1 kWh/kW), rendimento 0,90, QS 0,60-1,00, tariffe, quota 25% (14/12/2026, Claude).
- Domande aperte: tutte le leve sono "IPOTESI di partenza, non verificate su aziende vere" (scritto nel file).

### `lab/gto-picco/picco_gruppo.py` (226 righe) — LETTO TUTTO
- Cosa contiene: calcolo della parte 1: carica KIT (toglie 15 min al time stamp per assegnare il mese giusto, toglie le righe vuote e LG 28) e BDG2 (2017, copertura ≥ 99%, zeri ≤ 1%, non residenziali, siti con ≥ 30 edifici, buchi riempiti a retta); 2.000 gruppi per N in 7 casi; rapporti annuo/mensile/bolletta; gruppi "tutte le aziende"; scrive risultati.*, campione_gruppi.csv, dati/gruppi_tutti.csv, dati/bdg2_2017_pulito.csv.
- Decisioni: seme 20261214; soglia picco isolato 1,5 x 99,9° percentile (14/12/2026, Claude).

### `lab/gto-picco/risultati.csv` (29 righe) — LETTO TUTTO
- Cosa contiene: tutte le righe di risultato della parte 1 (28 casi) con media, mediana, p10, p90 e quote sotto 0,70 e sotto 0,826 per i tre rapporti. Numeri come risultati.md (sotto). In più le colonne "sotto70" e "sotto826" anche per mese e bolletta: es. KIT 20 aziende: quota con bolletta < 0,70 = 1,2%; bolletta < 0,826 = 100%.

### `lab/gto-picco/risultati.md` (30 righe) — LETTO TUTTO
- Cosa contiene: tabella markdown dei risultati della parte 1 (MISURATO). Valori chiave: KIT N=5/10/20 annuo 0,848 / 0,807 / 0,708; BDG2 N=5/10/20/30 0,879 / 0,846 / 0,826 / 0,819; BDG2 senza picchi 0,891 / 0,850 / 0,833 / 0,823; KIT misto 0,913 / 0,880 / 0,841 / 0,818; KIT pari taglia 0,775 / 0,721 / 0,664 (95,7% dei gruppi da 20 sotto 0,70); BDG2 pari taglia 0,829 / 0,796 / 0,778 / 0,764; KIT a 1 ora 0,876 / 0,839 / 0,758; tutte: 2016 0,798, 2017 0,692, misto 49 0,788.

### `lab/gto-picco/risultati_per_pool.csv` (87 righe) — LETTO TUTTO
- Cosa contiene: gli stessi rapporti divisi per pool (anno KIT o sito BDG2), 86 righe. Numeri (MISURATO, mediane annue): KIT N=10: 2016 0,844, 2017 0,750; BDG2 N=30: Bear 0,904, Robin 0,870, Hog 0,858, Wolf 0,841, Rat 0,797, Eagle 0,772, Fox 0,771, Lamb 0,749, Panther 0,702; KIT a 1 ora N=10: 2016 0,865, 2017 0,796.

### `lab/gto-picco/run.log` (41 righe) — LETTO TUTTO
- Cosa contiene: uscita a schermo di picco_gruppo.py: KIT 2016 20 aziende e 35.140 quarti d'ora (0 righe vuote), 2017 29 aziende e 34.944 (100 righe vuote tolte); edifici BDG2 per sito con fuso orario (Bear 71 US/Pacific, Eagle 64, Fox 105, Hog 124, Lamb 80 Londra, Panther 70, Rat 205, Robin 40 Londra, Wolf 34 Dublino); 13 edifici con picco isolato; stessa tabella di risultati.md (alcune quote differiscono alla terza cifra per arrotondamento).

### `lab/gto-picco/statistiche.out` (21 righe) — LETTO TUTTO
- Cosa contiene: media, mediana, p10, p90 rifatte con sort+awk per KIT (N 5/10/20) e BDG2 (N 5/10/20/30), 2.000 gruppi ciascuno. Uguali alla tabella del README (es. KIT N=20 anno mediana 0,708, bolletta 0,755).

### `lab/gto-picco/statistiche.sh` (15 righe) — LETTO TUTTO
- Cosa contiene: script del secondo calcolo delle statistiche, senza numpy, da dati/gruppi_tutti.csv (colonne lette dalla fine perché il nome del caso ha virgole). Nessuna decisione.

### `lab/gto-picco/valore_hub.out` (133 righe) — CATALOGATO (letto con programma)
- Cosa contiene: stampa a schermo di valore_hub.py: stessa tabella di coord_valore_hub.csv con valori arrotondati all'unità.

### `lab/gto-picco/valore_hub.py` (57 righe) — LETTO TUTTO
- Cosa contiene: calcola il valore in €/anno da coord_gruppi.csv: frazione risparmiata per gruppo (mediana) x somma dei picchi dell'hub (KIT vere, 200 kW o 400 kW per azienda); prezzo semplice 70,32/87,72/122,76 €/kW/anno o "bolletta" (2,29 x 12 x kW annui + 3,57 x kW mese per mese); quota 25%; costo batteria 312,5-500 €/kWh x 12,5% l'anno (dati della scheda U1, non riletti).

### `lab/gto-picco/verifica.awk` (116 righe) — LETTO TUTTO
- Cosa contiene: secondo calcolo indipendente dei tre rapporti in awk, rileggendo i file KIT originali (gestisce CRLF, time stamp di fine quarto d'ora, salta LG 28) o il file BDG2 pulito, per i gruppi di campione_gruppi.csv e per "tutte le aziende".

### `lab/gto-picco/verifica.out` (14 righe) — LETTO TUTTO
- Cosa contiene: KIT2016 40 gruppi, differenza massima awk-Python 4,97×10⁻⁷, tutte le 20: 0,7979 / 0,8505 / 0,8288; KIT2017 80 gruppi, 4,98×10⁻⁷, tutte le 29: 0,6921 / 0,7820 / 0,7436; BDG2 320 gruppi, 3,06×10⁻⁶ (MISURATO).

### `lab/gto-picco/verifica.sh` (6 righe) — LETTO TUTTO
- Cosa contiene: lancia verifica.awk sui tre file (KIT 2016, KIT 2017 saltando "LG 28", BDG2 pulito).

### `lab/gto-picco/verifica_coord.awk` (155 righe) — LETTO TUTTO
- Cosa contiene: controllo indipendente della parte 2 in awk: spostamento con futuro noto con condizione di Hall sugli intervalli (algoritmo diverso da Python), batteria con energia minima calcolata all'indietro (diverso), versione realistica riscritta da zero.

### `lab/gto-picco/verifica_coord.out` (144 righe) — LETTO TUTTO
- Cosa contiene: per gli 8 gruppi di coord_campione.csv, confronto Python/awk su picco annuo e somma dei picchi mensili per naturale, spostamento 10%/2h e 20%/4h (futuro e passato), batteria 0,5 e 1 (futuro e passato). Differenza relativa massima 2,2×10⁻⁸ (MISURATO). Esempio gruppo da 20 n. 0: naturale 478,77 kW, spost. 20%/4h futuro 383,02 kW (−20%), batteria 1 kWh/kW futuro 379,91 kW.
- Nota: il README cita anche `verifica_coord.sh`, `verifica_valore.sh` e `verifica_valore.out`: non sono in questo gruppo.


---
Conteggio: 210 file LEGGI letti per intero su 210; 83 file DATI catalogati su 83; non letti: nessuno.
Note di onestà: i file LEGGI molto simili tra loro (config.json delle 23 prove exp3) li ho letti per intero per le prove base/off/page_df e per le altre ho controllato con `diff` contro la prova base che l'unica differenza è l'opzione JVM in più (SoftMaxHeapSize o -ZProactive); le `cold_parts.txt` di page_rdd10 le ho controllate con programma (180 righe consecutive 0-179) oltre a leggere quelle di page_df10/page_df40; di `risultati_per_pool.csv` ho letto tutte le 86 righe e tutte le colonne in due passaggi con un programma che le stampava. I numeri del README exp3 li ho ricontrollati sui file (medie RSS con awk, GC con grep): coincidono, tranne "49 GC completi" (io ne conto 48 nella finestra). Nel README GTO parte 2 il naturale per 20 aziende è scritto 0,708 ma nel CSV è 0,7100.
