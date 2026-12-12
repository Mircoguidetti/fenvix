# Esperimento 3: quanta RAM di un executor Spark può stare in pagine fredde?

11-12 dicembre 2026. Spark 4.3.0, OpenJDK 21.0.13, ZGC generazionale. Stesso metodo dell'esperimento 2 (NameNode).

## Cosa vendiamo e a chi

Meno RAM per le app Java con heap grandi, ad aziende che comprano o pagano i server. Qui misuriamo un executor Spark con dati in cache nell'heap. Ogni numero che non riguarda questo si butta.

## Domanda

In un executor Spark con dati in cache, la parte della cache che nessuno legge (partizioni vecchie) potrebbe stare in pagine chiuse e compresse in zram. Quanta DRAM fisica netta si libera, rispetto alla RSS totale media dell'executor con ZGC normale? La soglia è il 20%.

## Come

- **Spark 4.3.0** (`spark-4.3.0-bin-hadoop3.tgz` da dlcdn.apache.org; lo sha512 coincide con quello pubblicato su downloads.apache.org).
  - JDK 21 è supportato: la documentazione ufficiale di Spark 4.3.0 (`docs/index.md` nel tag `v4.3.0` del repository apache/spark) dice "Spark runs on Java 17/21/25". Spark 3.5.10 invece dice "Java 8/11/17", quindi non l'ho usato. Il sito spark.apache.org non è raggiungibile da questa macchina: ho letto lo stesso file dal repository ufficiale su GitHub.
- **Cluster standalone su una macchina** (4 CPU, 16 GB): master, worker e **un executor** separato (3 core, `spark.executor.memory=6g`, cioè `-Xmx6g`). Il driver gira in un altro processo. Misuro solo il processo dell'executor.
- **Opzioni dell'executor come nell'esperimento 2**: `-XX:+UseZGC -XX:+ZGenerational -Xms256m -XX:ZUncommitDelay=1` (più il log del GC). La macchina mette di suo `_JAVA_OPTIONS` (disattiva due intrinsics base64): per l'executor l'ho tolta.
- **Dati** (`make_pools.py`, `Exp3.java gen`): registro di eventi di un negozio online, 20 giorni (4-23 novembre 2026), 20 colonne.
  - Valori verosimili e non ripetitivi: nomi, cognomi e città di 8 paesi e user agent da Faker; testo delle recensioni con parole inglesi vere pescate secondo la loro frequenza reale (wordfreq, 30.000 parole); prezzi lognormali; 2 milioni di utenti e 300.000 prodotti con distribuzione sbilanciata; id evento, sessione e IP diversi per ogni evento o sessione.
  - Controllo su 10.000 righe: 9.988 sessioni diverse, 9.988 IP diversi, 9.762 utenti diversi.
  - Scritti in Parquet e riletti dall'executor: ogni stringa in cache è un oggetto nuovo, come in un caso vero.
  - RDD: 2.432.000 righe (Parquet 445 MB). DataFrame: 6.400.000 righe (Parquet 1,2 GB). Ho scelto le righe perché le due cache abbiano dimensioni simili (circa 2-3 GB) dentro un heap da 6 GB.
- **Due modi di cache, misurati separatamente**:
  1. **RDD `MEMORY_ONLY`** (oggetti Java): `Dataset.javaRDD()` → oggetti `Event` (20 campi, 14 stringhe) → `partitionBy` per giorno (200 partizioni, 10 per giorno) → `persist(MEMORY_ONLY)`.
  2. **DataFrame `cache()`** (blocchi colonnari): `repartitionByRange(200, date, event_id)` → `persist(MEMORY_AND_DISK)`, che è il livello di `cache()`.
- **Carico** (nel driver, di continuo, una query ogni 0,5 s più il tempo della query):
  - 10%: si leggono solo gli ultimi 2 giorni su 20 (le partizioni recenti). Ripetuto con il 40% (ultimi 8 giorni).
  - RDD: somma di prezzo × quantità per paese, solo sulle partizioni recenti (`PartitionPruningRDD`, la stessa classe che Spark usa per saltare partizioni).
  - DataFrame: `filter(date in giorni recenti).groupBy(country).agg(sum(price*quantity), count)`. Spark salta i batch vecchi leggendo le loro statistiche (min/max per colonna).
- **Istantanea coerente** (`snapshot.py`): heap dump con jcmd (prima fa un GC completo), poi SIGSTOP, copia delle pagine presenti dell'heap (memfd `java_heap`) da `/proc/pid/mem`, poi SIGCONT.
- **Analisi oggetto per oggetto** (`HprofCold.java`, in Java perché gli oggetti sono 66 milioni):
  - trova i blocchi in cache nel `MemoryStore` (chiave `RDDBlockId`, valore `DeserializedMemoryEntry`);
  - **freddo** = tutto ciò che si raggiunge dai blocchi delle partizioni non lette e non si raggiunge dal resto dell'heap. Le statistiche dei batch colonnari (`DefaultCachedBatch.stats`) sono lette da ogni query, quindi le conto calde;
  - **caldo** = tutto il resto;
  - prende i byte veri di ogni oggetto dalla copia della memoria e scrive gli oggetti freddi in fila, in ordine di indirizzo, come farebbe il prodotto.
  - Controllo: la parola di classe in memoria è coerente per 66.461.318 oggetti su 66.461.318 (RDD) e 638.598 su 638.711 (DataFrame: 113 fuori dalla copia). Nessun oggetto si sovrappone a un altro.
- **Compressione** dei dati freddi in due modi indipendenti: lz4 per pagina da 4 KB in Python (`lz4pages.py`) e zram vero lz4 (`zcomp.c`: MADV_PAGEOUT, poi `mm_stat`).
- **Espulsione dell'heap reale, così com'è** (`pageout.c` dell'esperimento 1): poi 10 minuti di carico e lettura da `/proc/pid/pagemap` delle pagine tornate in RAM. Come nell'esperimento 2 con `-XX:-ZProactive` (niente GC completi proattivi); poi rifatto con ZGC normale.
- **RSS di base** (`run_exp3.py ... base`): RSS dell'executor ogni 5 s, 80 campioni (6,6 minuti), dopo 60 s di riscaldamento, ZGC normale.
- **Calcoli**: `calc.py` (due modi), `projection.py` (due modi), `gcstats.py`.
- Una sola macchina. Alcune prove sono state ripetute 2 volte (vedi "Cosa non dimostra").

## Risultati

### 1. Cosa c'è nell'heap (MISURATO, dopo un GC completo)

| | RDD 10% | RDD 40% | DataFrame 10% | DataFrame 40% |
|---|---|---|---|---|
| Oggetti vivi | 66,5 milioni | 66,5 milioni | 0,65 milioni | 0,64 milioni |
| Dati vivi (MB) | 2.773 | 2.773 | 2.177 | 2.371 |
| di cui freddi (MB) | **2.456** | 1.637 | **1.911** | 1.267 |
| Quota fredda dei dati vivi | **88,6%** | 59,0% | **87,8%** | 53,4% |

Di cosa è fatto il freddo:
- **RDD**: `byte[]` delle stringhe 1.216 MB, `String` 873 MB, oggetti `Event` 351 MB, array dei blocchi 17 MB. Quasi metà è "contorno" Java (intestazioni, oggetti `String`), non dati.
- **DataFrame**: solo `byte[]` (i buffer delle colonne), 1.911 MB.

Spark per la sua contabilità stima la cache in 2.968 MB (RDD) e 2.129 MB (DataFrame).

### 2. Compressione dei dati freddi (MISURATO, due metodi)

| | Da (MB) | lz4 per pagina | zram vero (`mem_used`) |
|---|---|---|---|
| RDD (oggetti Java) | 2.456 | 1.150 MB, **2,14** | 1.180 MB, **2,08** |
| DataFrame (colonnare) | 1.859 | 1.251 MB, **1,49** | 1.274 MB, **1,46** |

Per confronto, l'heap intero compresso così com'è: 2,39 (RDD) e 2,31 (DataFrame).

- Nella NameNode (esperimento 2) il rapporto era 3,6-3,9, ma con nomi sintetici molto ripetuti. Qui i dati sono più vicini al vero e si comprimono meno.
- Il DataFrame si comprime poco perché Spark lo ha già codificato per colonna (dizionari, ecc.).

### 3. DRAM liberata rispetto alla RSS totale con ZGC normale

"Liberati" = byte freddi − memoria che zram usa per tenerli compressi.
- **A**: heap dump + zram vero.
- **B**: dimensione dei blocchi freddi secondo Spark (SizeEstimator, API REST) + lz4 per pagina.

| | Liberati A (MB) | Liberati B (MB) | RSS totale media, ZGC normale (MB) | **% RSS (A / B)** | % dati vivi (A) | Soglia 20% |
|---|---|---|---|---|---|---|
| RDD 10% | 1.276 | 1.421 | 5.394 | **23,7% / 26,3%** | 46,0% | **sì** |
| RDD 40% | 850 | 947 | 6.060 | 14,0% / 15,6% | 30,6% | no |
| DataFrame 10% | 637 | 626 | 6.168 | 10,3% / 10,2% | 29,3% | no |
| DataFrame 40% | 414 | 415 | 6.242 | 6,6% / 6,7% | 17,5% | no |

Che tipo di numero è:
- Quota fredda e compressione: MISURATE.
- "Liberati": STIMATO, perché il prodotto non esiste. Però nell'heap vero, così com'è, le pagine fredde sono rimaste in zram per 10 minuti (sezione 4): qui la separazione non è simulata, la fa già Spark.
- RSS: MISURATA, 80 campioni ciascuna.

**Lettura:**
- RDD con il 10% letto: il 20% c'è, sulla RSS totale.
- Con il 40% letto, o con la cache DataFrame, no.
- Il DataFrame perde per due motivi: si comprime solo 1,46 volte, e la RSS è molto più grande dei dati vivi (sezione 6).

### 4. Pagine dell'heap vero dopo l'espulsione (MISURATO)

Heap espulso tutto con MADV_PAGEOUT, poi 10 minuti di carico, poi lettura di `/proc/pid/pagemap`. Le pagine sono classificate con l'istantanea.

**Con `-XX:-ZProactive`** (nessun GC completo proattivo; RDD: 0 GC completi nella finestra; DataFrame: 3-4 GC completi per "Allocation Rate"):

| Pagine | RDD 10% | RDD 10% ripetuta | RDD 40% | DataFrame 10% | DataFrame 40% |
|---|---|---|---|---|---|
| Solo oggetti freddi | 2.455 MB, tornate **0,11%** | 2.453 MB, **0,00%** | 1.636 MB, **0,12%** | 1.860 MB, **4,0%** | 1.245 MB, **3,9%** |
| Miste | 3,1 MB, tornate 88% | 1,2 MB, 66% | 3,3 MB, 87% | 5,7 MB, 98% | 0,5 MB, 100% |
| Solo oggetti caldi | 326 MB, tornate 89% | 43 MB, 30% | 1.146 MB, 97% | 257 MB, 20% | 834 MB, 5% |

- **Le pagine miste quasi non esistono** (1-6 MB su 2-3 GB). Nella NameNode erano il 67% dell'heap. In Spark ogni blocco della cache viene costruito da un solo task, tutto di fila, e quindi finisce in pagine sue.
- Controllo con zram: a fine prova zram conteneva ancora 2.499 MB (RDD 10%), 1.685 (RDD 40%), 2.127 (DataFrame 10%) e 2.118 (DataFrame 40%) di pagine originali. Cioè almeno quanto le pagine fredde. Quindi i dati freddi non sono stati spostati né riletti.
- DataFrame, pagine fredde tornate al 4%: la causa non l'ho verificata. Ipotesi: il GC completo legge l'intestazione di ogni `byte[]`, più la lettura anticipata della swap (`page-cluster=3`, cioè 8 pagine).
- DataFrame, pagine calde tornate solo al 5-20%: le query leggono 4 colonne su 20, e ogni colonna ha i suoi `byte[]`. Anche nelle partizioni "calde" la maggior parte dei byte resta ferma. Il mio conteggio del freddo (per partizione) è quindi prudente. Quanto si guadagnerebbe contando per colonna non l'ho misurato.

**Con ZGC normale** (GC completi proattivi attivi), cioè Linux da solo, senza il nostro prodotto:
- **RDD 10%**: zram scende da 2.499 MB a 28 MB al primo GC completo proattivo (circa 4 minuti dopo l'espulsione). Tornano in RAM il **100%** delle pagine fredde. Come negli esperimenti 1 e 2: il GC completo visita ogni oggetto.
- **DataFrame 10%**: dopo 49 GC completi in 10 minuti, zram tiene ancora 2.142 MB. Delle pagine fredde ne tornano solo lo **0,81%**. I buffer colonnari sono `byte[]`, e il GC non legge il loro contenuto.
- **Cosa vuol dire.** Per la cache RDD (oggetti Java) serve un GC che non entri nelle pagine fredde: è proprio il prodotto. Per la cache DataFrame, Linux da solo (zram + espulsione) tiene già fuori i dati freddi, anche con ZGC normale. Lì il nostro prodotto non aggiunge la separazione, perché c'è già gratis. Ho provato solo l'espulsione comandata (MADV_PAGEOUT). Se il kernel lo faccia da solo sotto un limite di memoria (cgroup) non l'ho verificato.

### 5. Riferimenti tra freddo e caldo (MISURATO, nell'heap dump)

| | Da freddo a caldo | Da caldo a freddo |
|---|---|---|
| RDD 10% | 360 (2 per blocco: `classTag`, `memoryMode`) | 180 (la mappa del `MemoryStore` → blocco) |
| DataFrame 10% | 1.057 (697 `DefaultCachedBatch.stats` + 2 per blocco) | 180 |
| NameNode (esperimento 2) | 9,0 milioni | 7,2 milioni |

Un blocco della cache Spark è un albero chiuso: dentro i suoi oggetti puntano solo tra loro. Il confine tra freddo e caldo è quasi vuoto. Il problema di progetto della NameNode (aggiornare milioni di puntatori nelle pagine fredde) qui non c'è.

### 6. Margine di ZGC e SoftMaxHeapSize (MISURATO)

Con ZGC normale e `-Xmx6g`, ZGC lascia crescere l'heap quasi fino a Xmx prima di ogni GC minore: le query allocano molto, e il log del GC mostra cicli da 5,8 GB a 2,9 GB ogni 16 s circa.

| | Dati vivi (MB) | RSS dell'heap, media (MB) | Margine sui dati vivi | Fuori heap (MB) |
|---|---|---|---|---|
| RDD 10% | 2.773 | 4.627 | +67% | 766 |
| RDD 40% | 2.773 | 5.296 | +91% | 763 |
| DataFrame 10% | 2.177 | 5.457 | +151% | 710 |
| DataFrame 40% | 2.371 | 5.544 | +134% | 697 |

Con `-XX:SoftMaxHeapSize` (un'opzione di ZGC, gratuita):

| | RSS totale media (MB) | Rispetto a ZGC normale | GC minori / completi in 6,6 min | Tempo medio query (s) | Prodotto sopra (A) |
|---|---|---|---|---|---|
| RDD 10%, normale | 5.394 | | 23 / 1 | 0,103 | 23,7% |
| RDD 10%, SoftMax 4500m | 4.508 | −16% | 52 / 2 | 0,102 | 28,3% |
| RDD 10%, SoftMax 3700m | 4.061 | **−25%** | 137 / 1 | 0,094 | **31,4%** |
| DataFrame 10%, normale | 6.168 | | 103 / 35 | 0,484 | 10,3% |
| DataFrame 10%, SoftMax 3500m | 3.973 | −36% | 515 / 39 | 0,465 | 16,0% |
| DataFrame 10%, SoftMax 2900m | 3.423 | **−45%** | 1.938 / 206 | 0,492 | **18,6%** |

- **Sì, il margine scende con SoftMaxHeapSize.** Il prezzo sono molti più GC: con 2900m il DataFrame fa 19 volte più GC minori. Il tempo delle query non cambia, la CPU sale del 10% al massimo (sezione 7).
- SoftMaxHeapSize è gratis e da solo toglie il 25-45% della RSS. Sul DataFrame toglie più RAM del prodotto (45% contro 10%).
- Però si somma al prodotto, non lo sostituisce: con la RSS più piccola la quota liberata dal prodotto sale (RDD 10%: dal 23,7% al 31,4%).

### 7. Costo in CPU (MISURATO, prove ripetute)

Le prove di base, SoftMax e off-heap (solo 10%) sono state rifatte una seconda volta, leggendo anche il tempo CPU dell'executor (utente + sistema, da `/proc/pid/stat`).

| | RSS media, prova 1 / prova 2 (MB) | CPU medio (core) | CPU per query (s) | Rispetto a ZGC normale |
|---|---|---|---|---|
| RDD 10%, normale | 5.394 / 5.403 | 0,36 | 0,21 | |
| RDD 10%, SoftMax 3700m | 4.061 / 4.079 | 0,33 | 0,20 | CPU per query −8% |
| RDD 10%, off-heap | 2.943 / 2.937 | 0,82 | 0,60 | CPU per query **×2,8** |
| DataFrame 10%, normale | 6.168 / 6.175 | 1,05 | 1,01 | |
| DataFrame 10%, SoftMax 2900m | 3.423 / 3.460 | 1,12 | 1,12 | CPU per query **+10%** |
| DataFrame 10%, off-heap | 3.529 / 3.499 | 1,79 | 2,77 | CPU per query **×2,7** |

- La RSS si ripete bene: tra le due prove la differenza è sotto l'1,1%.
- **SoftMaxHeapSize costa poco**: niente in più sull'RDD, +10% di CPU sul DataFrame.
- **L'off-heap costa caro**: quasi 3 volte la CPU per ogni query, perché ogni lettura deserializza. Chi paga i server paga anche la CPU: per un cliente che legge spesso la cache, l'off-heap non è gratis.

### 8. Concorrente gratis: la memoria off-heap di Spark (MISURATO)

Configurazione: `spark.memory.offHeap.enabled=true`, `spark.memory.offHeap.size=3g`, livello `OFF_HEAP`, e heap ridotto a `spark.executor.memory=2g`, perché la cache non sta più nell'heap. Serializzatore predefinito (Java). Stessi dati e stesso carico (10%).

| | Cache (MB) | RSS totale media (MB) | Risparmio sulla RSS | Tempo medio query (s) |
|---|---|---|---|---|
| RDD, nell'heap | 2.968 | 5.394 | | 0,103 |
| RDD, off-heap | 548 (serializzata) | 2.943 | **−2.451 MB (−45%)** | 0,245 (**2,4 volte più lenta**) |
| Prodotto su RDD nell'heap (A) | | | −1.276 MB (−24%) | non misurato |
| DataFrame, nell'heap | 2.129 | 6.168 | | 0,484 |
| DataFrame, off-heap | 1.226 (serializzata) | 3.529 | **−2.639 MB (−43%)** | 1,029 (**2,1 volte più lenta**) |
| Prodotto su DataFrame nell'heap (A) | | | −637 MB (−10%) | non misurato |

**Lettura:**
- Sulla sola RAM, l'off-heap gratuito batte il prodotto: −45% contro −24% (RDD), −43% contro −10% (DataFrame).
- Il risparmio dell'off-heap viene da due cose:
  1. la cache serializzata è molto più piccola (RDD: 548 MB invece di 2.968);
  2. l'heap passa da 6 a 2 GB, e ZGC riempie quello che ha (sezione 6).
- Il prezzo: le query sono più lente di 2,1-2,4 volte e usano circa 2,8 volte la CPU (sezione 7), perché ogni lettura deserializza.
- Il prodotto, per come è pensato, lascia i dati caldi come oggetti Java, quindi non dovrebbe rallentare le query calde. NON VERIFICATO: il prodotto non esiste.
- Il confronto "prodotto + SoftMaxHeapSize" contro "off-heap" è un calcolo, non una misura. È STIMATO:
  - RDD 10%: 4.061 − 1.276 = 2.785 MB, cioè **−48%** rispetto a 5.394 MB, contro −45% dell'off-heap;
  - DataFrame 10%: 3.423 − 637 = 2.786 MB, cioè **−55%** rispetto a 6.168 MB, contro −43% dell'off-heap.

### 9. Proiezione a scala grande (STIMATO, `projection.py`, due modi)

Executor con heap da 32 e 64 GB, cache cresciuta in proporzione.

Ipotesi, NON verificate a quella scala:
- dati vivi e RSS dell'heap crescono come Xmx;
- la memoria fuori heap resta quella misurata;
- quota fredda e compressione restano quelle misurate.

I due modi:
- **A**: formula sui totali (heap dump + zram);
- **B**: pagina per pagina, ricampionando le dimensioni lz4 vere delle pagine fredde, con quota fredda presa da Spark e RSS presa campione per campione.

| % della RSS totale liberata | 32 GB, A / B | 64 GB, A / B | 64 GB con SoftMax, A / B |
|---|---|---|---|
| RDD 10% | 26,7 / 29,8 | 27,2 / 30,2 | 37,0 / 41,2 |
| RDD 40% | 15,6 / 17,4 | 15,8 / 17,6 | non misurato |
| DataFrame 10% | 11,4 / 11,2 | 11,5 / 11,3 | 22,0 / 21,6 |
| DataFrame 40% | 7,3 / 7,3 | 7,4 / 7,4 | non misurato |

A scala grande cresce poco, perché qui la parte fuori heap (circa 700 MB) pesa già poco. Molto più della scala conta il margine di ZGC.

## Cosa non dimostra

- **Dati veri.** I dati sono generati: verosimili, non ripetitivi, ma non di un cliente. La compressione con dati veri può essere diversa in tutte e due le direzioni. Il carico (10% o 40% letto, una query ogni 0,5 s, 4 colonne) è una scelta nostra.
- **Il prodotto.** Nessun GC è stato modificato. "Liberati" assume un GC che non entra mai nelle pagine fredde. Con ZGC normale la cache RDD torna tutta in RAM al primo GC completo (sezione 4).
- **Velocità.** Non ho misurato quanto rallenterebbe il prodotto quando si legge una partizione fredda (decompressione) o se il GC al confine costa.
- **Scelta di Xmx.** Con `-Xmx6g` il margine di ZGC è grande. Con un Xmx più stretto la RSS di base scende e la % liberata cambia. La sezione 6 lo mostra in parte.
- **Off-heap.** Provato solo con il serializzatore Java predefinito e un solo valore di heap (2g). Con Kryo la cache sarebbe probabilmente più piccola e la query più veloce (NON VERIFICATO). `MEMORY_ONLY_SER` (serializzata ma nell'heap), altra alternativa gratuita, non l'ho misurato.
- **Linux da solo sul DataFrame.** Ho mostrato che le pagine fredde restano fuori dopo un'espulsione comandata. Se il kernel le espelle da solo sotto un limite di memoria non l'ho provato.
- **La scala.** Un executor da 6 GB su una macchina da 16 GB, non un cluster. La proiezione è un calcolo con ipotesi dichiarate.
- **Ripetibilità.** Ripetute 2 volte: l'espulsione RDD 10% (0,11% e 0,00% di pagine fredde tornate, stessa compressione) e le prove di base, SoftMax e off-heap al 10% (RSS entro l'1,1%). Le prove al 40% e l'espulsione con ZGC normale sono state eseguite una volta sola.
- **Versioni.** Solo Spark 4.3.0 e JDK 21.

## File

- Codice:
  - generazione e carico: `make_pools.py`, `Exp3.java`;
  - misura: `run_exp3.py`, `snapshot.py`, `pagemap.py`, `pageout.c` (dall'esperimento 1);
  - analisi: `HprofCold.java`, `pages.py`, `lz4pages.py`, `zcomp.c`, `analyze.sh`;
  - calcoli: `calc.py`, `projection.py`, `gcstats.py`;
  - code delle prove: `queue1.sh` … `queue5.sh`.
- In `results/<prova>/`: analisi dell'heap, pagine, compressione, serie RSS e zram, log del GC, tempi delle query, stato della cache da Spark.
- In `results/`: `calc.json`, `projection.json`, `gcstats.json`.
- Non salvati: heap dump e copie della memoria (3-4 GB ciascuno) e dati Parquet. Si rigenerano con `make_pools.py` e `Exp3 gen` (semi 2 e 3).
