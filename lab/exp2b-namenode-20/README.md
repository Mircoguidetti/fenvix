# Esperimento 2b: NameNode HDFS, si arriva al 20%?

**Cosa vendiamo e a chi:** una JVM (HotSpot 21, ZGC generazionale) che separa gli oggetti caldi da quelli freddi e toglie dalla DRAM i freddi. La vendiamo ad aziende che pagano i server di app Java con heap grandi, qui la NameNode di HDFS.

**Domanda:** l'esperimento 2 ha dato 15,3% di DRAM netta liberata sulla RSS totale (soglia 20%). Che cosa serve per arrivare al 20%?

**Risposta: sì, 23,0% con compressione e 27,2% con disco, entrambi sopra il 20%.** Le due leve sono la configurazione della JVM (SoftMaxHeapSize + MALLOC_ARENA_MAX) e una compressione migliore (zstd) oppure il disco.
- Il 23,0% è sulla stessa configurazione da entrambi i lati: SoftMaxHeapSize=2500m + MALLOC_ARENA_MAX=2, più zstd sui dati freddi.
- Il 27,2% è con le pagine fredde su disco.
- Il 15,3% dell'esperimento 2 era con zram lz4 e la JVM non regolata.

## Come (tutto in `script/`)

Rifare i conti (aggiunto il 12 dicembre): `calc20.py`, `calc_obj.py`, `calc_open.py` e `summ.py` leggono `risultati/` (o la cartella nella variabile `RES`). Esempio: `python3 script/calc_open.py`. Rieseguiti dal repo il 12 dicembre: stesso risultato. Gli script di misura in shell (`run_cfg2.sh`, `snap_run.sh`, `queue*.sh`, `pageout_disk.sh`) vogliono `G` = cartella di lavoro con Hadoop 3.5.0 scaricata in `$G/hadoop/hadoop-3.5.0`.

1. **Catalogo realistico:** 4.000.000 di file, 6.000.000 di blocchi, 42.021 cartelle.
   - Struttura: `/data/teamTT/<tabella>/dt=2026-11-DD/`, con 20 date.
   - Nomi veri: 50% Spark parquet, 25% Hive/MR, 25% log (`gen_fsimage_xml.py`).
   - Caldi: le ultime 2 date, cioè il 10% dei file.
2. **NameNode Hadoop 3.5.0 vera**, JDK 21, ZGC generazionale, Xmx4g. Il carico è `NNDriver.java`:
   - 20 DataNode finte, con heartbeat ogni 3 s;
   - un block report completo ogni 20 s, a rotazione: molto più spesso del valore di default di HDFS, 6 ore;
   - 500 letture al secondo (getBlockLocations) sui file caldi.
3. **RSS** campionata ogni 5 s per 300 s, dopo 90 s di riscaldamento (`run_cfg2.sh`). C0 per 400 s, C5 per 120 s.
4. **Byte freddi in due modi indipendenti:**
   - A: byte veri copiati dall'heap vivo (heap dump + /proc/pid/mem, `snapshot.py`, `analyze_hprof.py`);
   - B: calcolati dal catalogo XML con le dimensioni degli oggetti dall'istogramma (`cold_from_xml.py`).
5. **Compressione** misurata sugli stessi byte veri (`compress_measure.py`):
   - zram lz4 vero nel kernel;
   - zstd in Python, perché il kernel di questa macchina non ha zstd per zram.
6. **Disco:** i byte freddi veri vanno in swap su un file del disco virtuale. Si misura la DRAM liberata dopo il recupero della swap cache e il tempo di rilettura di una pagina ogni 64 (`pageout_disk.sh`).
7. **Calcolo** fatto in due modi: `calc20.py`, e un ricalcolo separato in awk/python dai kB grezzi. Le cifre sono uguali.

## Risultati

### Varianti della JVM (MISURATO)

RSS media in MiB. Tutte con 0 errori di lettura e 0 blocchi di allocazione dopo l'avvio.

| Config | RSS | Heap (shmem) | Fuori heap | Block report medio |
|---|---|---|---|---|
| C0 base | 3538 | 2951 | 563 | 502 ms |
| C1 SoftMaxHeapSize=3000m | 3043 | 2471 | 547 | 497 ms |
| C2 SoftMax 2750m | 2844 | 2310 | 510 | 501 ms |
| C3 SoftMax 2500m | 2748 | 2196 | 527 | 504 ms |
| C4 MALLOC_ARENA_MAX=2 | 3354 | 2877 | 451 | 544 ms |
| **C6 SoftMax 2500m + ARENA 2** | **2571** | 2123 | 423 | 494 ms |

Le letture sono identiche in tutte le varianti: circa 210.000 in 420 s, cioè 500 al secondo come chiesto. Il costo è che il GC lavora di più: le raccolte minori nel log passano da 90 a 262. Il costo in CPU non l'ho misurato.

### Byte freddi (MISURATO, due modi)

- File freddi (3,6 milioni): **687.435.320 byte**, con A = B al byte.
  - INodeFile 345,6 MB;
  - nomi 241,0 MB;
  - BlockInfo[] 100,8 MB.
- Con le 36.000 cartelle data fredde (oggetto, nome, ArrayList dei figli): **734.091.320 byte**, con A = B al byte.
- Controlli: klass coerente su 3.600.000 file su 3.600.000; 0 lunghezze di array sbagliate; 0 byte fuori dalla copia.
- I blocchi (BlockInfoContiguous e le loro triplette) **non sono contati**. Il block report li riscrive (`BlockManager.reportDiff` → `moveBlockToHead`, riga 3381 di BlockManager.java in Hadoop 3.5.0), quindi sono caldi.

### Compressione dei byte freddi (file + cartelle)

| Metodo | Rapporto | Tipo |
|---|---|---|
| zram lz4, memoria usata vera | 2,80 | MISURATO nel kernel |
| zstd livello 3, pagina 4 KB | 4,81 | MISURATO in Python |
| zstd 3, 4 KB, con dizionario | 5,62 | MISURATO in Python |
| zstd 3, blocchi 64 KB nel prodotto | 6,57 | MISURATO in Python |

Note sulla compressione:
- **Dizionario:** è addestrato sulla prima metà delle pagine e misurato solo sulla seconda metà.
- **zram e zstd:** la documentazione del kernel (docs.kernel.org, zram) riporta zstd e i dizionari (`algorithm_params algo=zstd dict=...`). Il kernel di questa macchina non li ha.
- **Spesa di zram:** a zstd ho aggiunto la stessa spesa di zram misurata con lz4 (+1,9%).

### Disco (MISURATO, disco virtuale della macchina, non NVMe)

- **RAM liberata:** 716.888 kB su 717.000 kB di dati freddi. Il cgroup passa da 558 MB a 2 MB dopo il recupero della swap cache.
- **Rilettura di una pagina fredda:** mediana 40 µs, p99 98 µs, massimo 5,2 ms.

### DRAM netta liberata in % della RSS

La configurazione è la stessa da entrambi i lati. Il calcolo combina le misure sopra (CALCOLO da misure, rifatto in due modi).

| Leva sui dati freddi | C0 base | C3 SoftMax 2500 | **C6 SoftMax 2500 + ARENA 2** |
|---|---|---|---|
| zram lz4 (questo kernel) | 12,7% | 16,4% | 17,5% |
| zstd 4 KB con dizionario (zram) | 16,2% | 20,9% | **22,3%** |
| zstd 64 KB nel prodotto | 16,7% | 21,5% | **23,0%** |
| Disco | 19,8% | 25,5% | **27,2%** |

Il cliente che oggi gira con la JVM non regolata (C0) e passa al prodotto più la regolazione risparmia il 44%. Questo numero include la regolazione, che il cliente può fare anche da solo: **non è il numero da vendere**.

## Cosa non dimostra

1. **Non è una JVM modificata che gira da sola.** È lo stesso metodo dell'esperimento 2: byte freddi veri, compressione o disco misurati su quei byte, RSS vera. La prova completa è il prototipo (traguardo 2).
2. **zstd non è misurato dentro il kernel**, ma in Python sugli stessi byte. Su questa macchina zram ha solo lz4: con lz4 si arriva al 17,5%.
3. **Quota di file caldi:** nel test sono il 10%. Lo studio Yahoo GreenHDFS (Kaushik e altri, HotPower 2010, 34 milioni di file, testo in `risultati/fonte_greenhdfs_kaushik2010.txt`) trova il 70% dei file non toccati in 20 giorni.
   - Con il 70% di file freddi, C6 scende a circa 17,9% con zstd 64 KB e a circa 21,2% con il disco.
   - Questa stima scala i byte freddi di 0,7/0,9 e non è misurata.
   - Una soglia di temperatura più corta di 20 giorni darebbe più file freddi. Non l'ho verificato.
4. **Disco virtuale, non NVMe:** i tempi di rilettura su NVMe vero non li ho misurati.
5. **Scala:** 4 milioni di file e 4 GB di heap. Le NameNode vere sono più grandi. Il fuori heap (circa 420–560 MB) pesa meno a scala grande, quindi la percentuale dovrebbe salire. Non l'ho misurato.
6. **CPU del GC:** con SoftMax le raccolte minori sono 2,9 volte di più. Il costo in CPU non l'ho misurato.

## Prova dura: 8 milioni di file, 30% caldi (caso Yahoo)

**Come:** stesso metodo, ma con 8.000.000 di file e 12.000.000 di blocchi, Xmx8g. I caldi sono le ultime 6 date su 20, cioè il 30%: è il 70% di file freddi dello studio Yahoo. Script: `queue3.sh`.

| Config (MISURATO) | RSS MiB | Heap | Fuori heap | Errori | Blocchi GC |
|---|---|---|---|---|---|
| D0 base | 6038 | 5171 | 848 | 0 | 0 |
| D6 SoftMax 5000m + ARENA 2 | 5018 | 4293 | 700 | 0 | 0 |

- **Byte freddi** (file + cartelle): 1.121.310.856, con A = B al byte.
- **Compressione:** zram lz4 2,77; zstd 64 KB 6,26.
- **Disco:** liberati 1.095.032 kB; rilettura con mediana 20 µs e p99 122 µs.

| Leva (stessa config) | D0 base | **D6 regolata** |
|---|---|---|
| zram lz4 | 11,3% | 13,6% |
| zstd 64 KB nel prodotto | 14,8% | **17,8%** |
| Disco | 17,7% | **21,3%** |

Il calcolo è rifatto in due modi (calc20.py e il ricalcolo separato), con lo stesso risultato.

**Cosa dice:**
1. **Nel caso Yahoo il disco resta sopra il 20%** (21,3%). La compressione da sola arriva al 17,8%.
2. **La scala non aiuta** (MISURATO). Il fuori heap cresce con l'heap: da 563 a 848 MiB. Con lo stesso 30% di file caldi, il catalogo da 4 milioni dà circa 17,9% con zstd (calcolato con il metodo B) e quello da 8 milioni dà 17,8%.
   - Il fuori heap cresce per i dati del GC: NMT a 4 milioni di file dà "GC committed" 344 MB.
3. **La strada per portare anche la compressione sopra il 20% nel caso Yahoo:**
   - I dati del GC per le pagine fredde chiuse potrebbero essere tolti, perché il GC non le visita. È un'ipotesi di progetto, non l'ho verificata.
   - Oppure una soglia di temperatura più corta di 20 giorni. Non l'ho verificato.

## Caso Yahoo anche con la compressione: compressione "per oggetti"

**Idea:** il prodotto conosce gli oggetti freddi, quindi li comprime meglio di zram. Script: `objcomp.py`.
- Dentro ogni blocco di K oggetti consecutivi mette insieme i campi uguali degli INodeFile (12 colonne da 8 byte) e ci salva le differenze tra un oggetto e il successivo.
- Separa intestazioni e testi dei nomi, e salva in differenze i riferimenti dei BlockInfo[].
- Poi applica zstd.
- Conta anche la tabella dei tipi, che serve per ricostruire l'ordine.

**Verifica:** ogni blocco viene ricostruito dai soli dati compressi e confrontato byte per byte con l'originale. Risultato: 16.407 blocchi su 16.407 identici (K=1024), 4.102 su 4.102 (K=4096).

Byte freddi veri del NameNode da 8 milioni di file, 30% caldi (MISURATO):

| Blocco | zstd normale | Per oggetti, liv. 3 | Per oggetti, liv. 19 |
|---|---|---|---|
| 64 KB (K=1024) | 6,46 | 13,37 | 16,35 |
| 255 KB (K=4096) | 6,44 | 15,18 | **19,04** |

**DRAM liberata, configurazione D6 regolata, caso Yahoo:**
- **20,1%** (CALCOLO da misure) con i blocchi da 255 KB e livello 19.
- Il calcolo è rifatto in due modi: `calc_obj.py` dà 20,1%, il ricalcolo in awk dà 20,06%.
- Restano le cartelle fredde con zstd 6,26 e la spesa di +1,9% misurata con zram.
- Con i blocchi da 64 KB: 19,9%.

**In più (STIMA dal codice di ZGC 21, non misurata):** togliendo il remembered set dalle pagine fredde chiuse si arriva al 20,7%. Il remembered set sono 2 bitmap da 1 bit ogni 8 byte (`zRememberedSet.cpp`, `to_bit_size = size / oopSize`), cioè il 3,1% delle pagine.

**Costo:** leggere un file freddo richiede di decomprimere il suo blocco da 255 KB. Con zstd 19 ci vogliono 168 µs di mediana (p99 279 µs, misurato in Python con la libreria zstd in C). La ricostruzione degli oggetti non è misurata in C: non l'ho verificato.

**Riassunto caso Yahoo (30% caldi):**
- disco 21,3%;
- compressione per oggetti 20,1%;
- con le mappe del GC, circa 20,7% (stima).
