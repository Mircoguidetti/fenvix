## Gruppo 16-teraheap

Sintesi (tutto il gruppo è la cartella `lab/exp19-teraheap/`, tutto datato 14/12/2026, 4 commit fra 16:57 e 18:54 UTC: 94b623f piano, a1c8747 passo 1 e script, d6fc9a4 misure e calcoli, a88b622 rilievi del revisore).
- Domanda (PIANO.md): con metà della RAM, TeraHeap (JVM di ricerca che sposta gli oggetti "freddi" della cache di Spark in un file mappato H2) fa girare un lavoro Spark entro +10% del tempo del Java normale (G1) con tutta la RAM, mentre G1 a metà RAM no? È la prova dell'idea attiva "Java con oggetti caldi/freddi separati".
- Autorizzata da Mirco il 14/12 alle 16:18 ("avvia", €0); Azul tolto perché Mirco ha detto no alla richiesta di prova (16:24); cgroup di memoria approvato (16:23). Piano rivisto con gstack plan-eng-review + 5 giri di revisore esterno (Claude, tipo Plan), l'ultimo pulito.
- Montaggio: una sola macchina (4 CPU, 15 GiB, niente swap, disco virtuale non NVMe, cgroup v1), Spark 3.3.0 standalone degli autori di TeraHeap, ogni giro in un cgroup nuovo con tetto T. JVM TeraHeap compilata con gcc 13 (gli autori chiedono ≤ 8.5) e allocatore modificato `MAX_PARTITIONS = 32` (necessario per H2 da 16 GiB + 32 MiB).
- Passo 1: i test degli autori passano con la JVM gcc 13 (16/17 al primo giro, 17/17 dopo correzioni) e l'H2 viene davvero usato.
- Passo 3: dati scelti = grafo PageRank da 100.000 nodi (177 MB); 300.000 nodi non finiva nemmeno con G1 a 6 GiB. Differenza dal piano: G1 a metà RAM finisce comunque, la differenza è nel tempo.
- Misure: 56 giri in 5 campagne (51 finiti, somma ranghi 100000,000000 identica in tutti). A (G1, 6 GiB, heap 4,5 GB) mediana 28,782 s su 5 giri, rumore max/min 1,149.
- Risultato (MISURATO): TeraHeap a 3,0 GiB (metà) = 1,030 × A (3/3 giri); G1 a 3,0 GiB al meglio 1,128 ×; RAM minima entro +10%: G1 4,5 GiB, TeraHeap 3,0 GiB → risparmio 33,3% (calcolato in Python e in awk, stesso numero).
- Punti deboli dichiarati nel file: G1 a 3,375 GiB = 1,104 × (un soffio sopra la soglia: se dentro il risparmio sarebbe 11%); G1 a 3,75 GiB un solo giro (1,139 ×; se dentro 20%); rumore della macchina grande quanto la soglia; 3 ripetizioni invece delle 5 chieste dal piano; un solo carico (regressione logistica non fatta); dati piccoli.
- Esito con la regola fissata prima (coordinatore, vista da Mirco): "Java vive" → sì, 1,03 ×; il numero va confermato su dati più grandi e macchina più stabile prima di usarlo con un cliente.
- Mirco (14/12, 17:17) ha deciso un solo giro di revisore esterno sul risultato e nessuna revisione esterna sul codice degli script dopo il terzo giro; revisore: 0 critici, 0 alti, 2 medi, 3 bassi, "pulito".
- Osservazione mia dai dati grezzi (non scritta in RISULTATI.md): i giri G1 falliti sono executor uccisi dal tetto 7-8 volte (fino a 9 PID di executor per giro), con molti ricaricamenti di pagine (workingset_refault_file 360-416 mila contro < 30 mila nei giri buoni). TeraHeap a 3 GiB tocca il tetto e scrive ~1 GB su disco (pagine H2 sporche fino a ~640-735 MiB), ma non viene ucciso.

---

### `lab/exp19-teraheap/PIANO.md` (319 righe) — LETTO TUTTO
- Cosa contiene: piano della prova 19 scritto prima delle misure: domanda, carichi (PageRank poi regressione logistica), configurazioni A (G1, oops compressi, tutta la RAM), A' (JVM TeraHeap, Parallel, oops non compressi, TeraHeap spento), B (G1 a metà, MEMORY_AND_DISK), C (TeraHeap a metà, MEMORY_ONLY in H2); B' (zswap) e D (Azul) esclusi. Parametri TeraHeap con riferimenti precisi al codice degli autori (ordine delle opzioni, `-XX:-UseCompressedClassPointers`, `UseParallelGC`, H2 = 16 GiB + 32 MiB, `MAX_PARTITIONS = 32`), regola dell'heap per ogni tetto, misure, soglie, rischi. In fondo: rapporto gstack plan-eng-review (11 rilievi) e 5 giri di revisore esterno con correzioni.
- Decisioni con data (tutte 14/12/2026):
  - Mirco: autorizza la prova ("avvia", 16:18, €0); no ad Azul (16:24); sì al cgroup di memoria (16:23).
  - Claude ("deciso da Claude, da rivedere"): carichi da Spark-Bench o script spark-shell; standalone, `local` come riserva; `DynamicHeapResizing`/`TeraDRAMLimit` spenti (sono di FlexHeap, non del paper ASPLOS 2023); intestazioni C prese da pacchetti Ubuntu senza installarle.
  - Dalla revisione (Claude + revisori): L da 12 → 8 → 6 GiB, X = 4,5 GB; controllo uso + T ≤ 80% del tetto sessione prima di ogni giro; `MAX_PARTITIONS = 32`; H2 = 17.213.423.616 B; cgroup nuovo per giro; fadvise DONTNEED sui dati; definizione di "non finisce"; cartella rinominata da exp11 a exp19.
  - Soglie fissate prima: TeraHeap regge se C ≤ 1,10 × A e B > 1,10 × A; "vicino" fra 1,10 e 1,30; "non regge" > 1,30 o C non finisce con nessuno dei tre H1.
- Numeri: tetto sessione 14.338.293.760 B = 13,35 GiB, 80% = 10,68 GiB (MISURATO); 4 CPU, 15 GiB RAM, 55 GB liberi (MISURATO); uso sessione durante la compilazione 2,36 GiB (MISURATO); vm.dirty_ratio 20 / dirty_background_ratio 10 ≈ 3,1 / 1,5 GiB (MISURATO); memoria unificata Spark con heap 4,5 GB ≈ 2,5 GB, obiettivo ~1,8 GB di cache (STIMATO); 72 giri × 5-10 min = 6-12 ore (STIMATO); 4-8 ore di misure (STIMATO, "NON VERIFICATO"); paper con 256 GB di RAM (RIPORTATO); revisori: 3 critici, 4 alti, 9 medi, 5 bassi in totale.
- Domande aperte: confronto con Azul "manca e va scritto"; regressione logistica (passo 6) se c'è tempo; gcc 13, compilazione Spark e durata erano NON VERIFICATI al momento del piano.
- Collegamenti: `lab/exp11-costo-macchina`, `lab/exp3-spark` (ramo `claude/memo-e-laboratorio`, commit ad7267d, `gcstats.py`), codice esterno in `/home/user/lab-th/` (teraheap commit e3fa6d48, tera_applications: `Platform.java`, `Unsafe.java`, `MemoryStore.scala`, `arguments.cpp`, `regions.c`, `segments.c`, `update_conf_th.sh`, `tests/run.sh`, `pagerankApp.scala`...).

### `lab/exp19-teraheap/RISULTATI.md` (112 righe) — LETTO TUTTO
- Cosa contiene: risultati della prova 19: cosa è verificato/non verificato, passo 1 (test TeraHeap), passo 2 (prova di fumo), passo 3 (scelta dati e O), tabella delle misure per tetto, esito con la regola fissata, revisione.
- Decisioni con data (14/12/2026): dati scelti 100.000 nodi (Claude); 300.000 nodi scartati; Mirco (17:17) decide un solo giro di revisore esterno sul risultato finale e niente revisione esterna sul codice degli script dopo il terzo giro; esito "Java vive: sì" con la regola del coordinatore vista da Mirco.
- Numeri (MISURATO salvo dove scritto):
  - A: mediana 28,782 s su 5 giri, da 27,2 a 31,2 s, max/min 1,149.
  - C 3,0 GiB (H1 1,19 GB) 1,030 × (3/3); B 3,0 GiB migliore 1,128 × (heap 1,37 GB); B 4,5 GiB 1,041 × (heap 2,58 GB); B 3,375 GiB 1,104 ×; B 3,75 GiB 1,139 × (1 giro); 2,7 GiB: G1 1,221 / TH 1,181; 2,4 GiB: G1 1,357 / TH 1,230; A' 0,989 ×.
  - RAM minima: G1 4,5 GiB, TeraHeap 3,0 GiB → 33% in meno (alternative se G1 3,375 o 3,75 fossero dentro: 11% o 20%, STIMATO).
  - O = 1,3 GiB (picco rss cgroup 4.970.029.056 B − heap impegnato 3384 MiB); L − O = 4,7 GiB.
  - H2 usato in C a metà RAM: 340-429 MiB residenti; passo 1: H2 fino a 10.264.432 kB (MultiHashMap), H2 > 0 in 10 test su 17.
  - 300.000 nodi = 579 MB; 100.000 nodi = 177 MB, A in 26 s, picco 5,23 GB, heap vivo ~1,2 GB.
  - Prova di fumo 20.000 nodi: somma 20000,000000, nodo 19993 rango 108,745955; H2 73.624 kB.
- Domande aperte: livelli fra 3,0 e 3,375 GiB e fra 2,7 e 3,0 GiB non provati; G1 3,75 GiB con un giro solo; ripetizioni insufficienti rispetto al piano; giri G1 falliti non classificati per pagine sporche; regressione logistica non fatta; Azul non fatto; conferma su dati più grandi e macchina più stabile prima di un cliente.
- Errore di procedura dichiarato: giro 1 del passo 1 nel cgroup della sessione senza controllo dell'80% (MultiHashMap 9,8 GiB di H2 residente), corretto nello script ma MultiHashMap non rifatto.
- Collegamenti: `passo1_test.sh`, `risultati/passo1/*`, `risultati/analisi_py.out`, `risultati/analisi_awk.out`, `risultati/campagna*.log`, `risultati/campagna/`, `tests/java/ClassInstance.java`, `tests/run.sh` degli autori.

### `lab/exp19-teraheap/calcoli/analisi.awk` (28 righe) — LETTO TUTTO
- Cosa contiene: secondo modo di calcolo (awk), indipendente dal Python: legge `esito.txt` e `driver.out` di ogni giro, mediana dei tempi per variante (conf/T/H) solo se tutti i giri sono "ok", rapporto con la mediana di A, tetto minimo entro +10% per famiglia G1 (A, B), TeraHeap (C) e A1, risparmio %.
- Decisioni con data: nessuna nel testo (file del 14/12/2026). Regola: una variante vale solo se tutti i suoi giri finiscono.
- Numeri: soglia 1,10; 1073741824 B per GiB.
- Domande aperte: nessuna. Nota mia: non legge i conteggi di oom_kill, quindi conta "ok" giri con executor uccisi e rifatti (lo dice anche RISULTATI.md).
- Collegamenti: `risultati/analisi_awk.out`, `calcoli/analisi.py`.

### `lab/exp19-teraheap/calcoli/analisi.py` (76 righe) — LETTO TUTTO
- Cosa contiene: primo modo di calcolo (Python): per ogni giro legge esito, oom_kill, max_usage, tempo `PR_TEMPO_S`, tempo esterno, picco H2 da `campioni.tsv` (colonna 11); stampa tabella per giro, mediana di A e max/min, tabella per variante, RAM minima entro +10% per G1 e TeraHeap, risparmio.
- Decisioni con data: nessuna (14/12/2026). Stessa regola "tutti i giri devono finire".
- Numeri: soglia 1,10.
- Domande aperte: nessuna.
- Collegamenti: `risultati/analisi_py.out`.

### `lab/exp19-teraheap/campagna.sh` (22 righe) — LETTO TUTTO
- Cosa contiene: campagna 1: 3 giri A e A1 a 6 GiB con heap 4,5 GiB (4608 MiB); a T = 3 GiB 3 giri B (heap T − O) e C (H1 = (T − O)/2); a 4,5 e 2,4 GiB un giro ciascuno. TMAX 300 s.
- Decisioni con data: O = 1,3 GiB fissato dal "giro di taglia" (14/12/2026).
- Numeri: O = 1,3 GiB, L = 6 GiB, X = 4608 MiB (MISURATO/da piano); picco rss 4.970.029.056 B − heap 3384 MiB.
- Domande aperte: nessuna; la campagna si è fermata presto (vedi `campagna.log`).
- Collegamenti: `lancia_giro.sh`, dati `/home/user/lab-th/dati/pr_100k`.

### `lab/exp19-teraheap/campagna2.sh` (16 righe) — LETTO TUTTO
- Cosa contiene: campagna 2 dopo il primo tentativo (C non partiva per `-Xms > -Xmx` in MB, B ucciso con heap = T − O): per T = 3, 4,5, 2,4 GiB, B con heap 1; 0,75; 0,5 × (T − O) e C con H1 0,5; 0,35; 0,65 × (T − O), un giro per variante.
- Decisioni con data: varianti di heap anche per B "per equità" (Claude, 14/12/2026).
- Numeri: nessun numero nuovo.
- Domande aperte: il commento dice "poi 3 giri per la variante migliore a L/2" ma lo script non li fa (fatti in campagna 3-4).
- Collegamenti: `lancia_giro.sh`, PIANO.md.

### `lab/exp19-teraheap/campagna3.sh` (15 righe) — LETTO TUTTO
- Cosa contiene: campagna 3: A rep 4-5 (perché A aveva max/min 1,079 > 1,05), B 3 GiB heap 1,37 GB e C 3 GiB H1 0,91 GB rep 2-3, nuovo livello 2,7 GiB con le stesse varianti.
- Decisioni con data: 5 giri per A; livello 2,7 GiB fra 3,0 (dentro) e 2,4 (fuori) (14/12/2026).
- Numeri: A max/min 1,079 sui primi 3 giri (MISURATO; diventa 1,149 con 5 giri).
- Domande aperte: nessuna.
- Collegamenti: `lancia_giro.sh`.

### `lab/exp19-teraheap/campagna4.sh` (14 righe) — LETTO TUTTO
- Cosa contiene: campagna 4: rep 2-3 per B 4,5 GiB (heap 3,44 e 2,58 GB), B 3 GiB heap 1,82 GB, C 3 GiB H1 1,19 GB.
- Decisioni con data: 3 giri per le varianti che decidono il confine (14/12/2026).
- Numeri: A max/min 1,149 su 5 giri (MISURATO).
- Domande aperte: nessuna.
- Collegamenti: `lancia_giro.sh`.

### `lab/exp19-teraheap/campagna5.sh` (22 righe) — LETTO TUTTO
- Cosa contiene: campagna 5: livelli G1 intermedi 3,75 e 3,375 GiB, heap 1; 0,75; 0,5 × (T − O); 2 giri in più solo se il primo è entro +10% di A.
- Decisioni con data: stringere il confine di G1 fra 3,0 e 4,5 GiB (14/12/2026).
- Numeri: A_MED = 28,782 s scritto fisso nello script (MISURATO prima).
- Domande aperte: la regola "ripeti solo se il primo giro è dentro" spiega perché G1 3,75 GiB (1,139 al primo giro) ha un solo giro.
- Collegamenti: `lancia_giro.sh`.

### `lab/exp19-teraheap/carichi/gen_pagerank.scala` (9 righe) — LETTO TUTTO
- Cosa contiene: genera il grafo con `GraphGenerators.logNormalGraph` (stessa logica di spark-bench `pageRankDataGen.scala`), righe "src dst attr", parametri da variabili d'ambiente (mu 4,0, sigma 1,3 di default).
- Decisioni con data: nessuna (14/12/2026).
- Numeri: mu = 4,0, sigma = 1,3 (default).
- Domande aperte: nessuna.
- Collegamenti: `genera_dati.sh`.

### `lab/exp19-teraheap/carichi/pagerank.scala` (25 righe) — LETTO TUTTO
- Cosa contiene: PageRank come spark-bench `pagerankApp.scala` (edgeListFile con livello di cache, EdgePartition2D, staticPageRank) con aggiunte: tempo misurato dentro il programma (`PR_TEMPO_S`), somma dei ranghi (`PR_SOMMA`), nodo con rango più alto (`PR_TOP`), uscita 1 in caso di errore.
- Decisioni con data: scelta la riserva "script per spark-shell" invece di Spark-Bench compilato (Claude, 14/12/2026).
- Numeri: 6 iterazioni, reset 0,15, minEdge 32 di default.
- Domande aperte: nessuna.
- Collegamenti: `lancia_giro.sh`, PIANO.md passo 2.

### `lab/exp19-teraheap/genera_dati.sh` (15 righe) — LETTO TUTTO
- Cosa contiene: lancia `gen_pagerank.scala` con Spark `local[4]`, JVM Zulu, conf vuota, driver 3 GB; rifiuta se la cartella di uscita esiste; stampa la dimensione.
- Decisioni con data: nessuna (14/12/2026).
- Numeri: 32 partizioni di default.
- Domande aperte: nessuna.
- Collegamenti: `carichi/gen_pagerank.scala`, `/home/user/lab-th/`.

### `lab/exp19-teraheap/lancia_giro.sh` (138 righe) — LETTO TUTTO
- Cosa contiene: un giro completo: arrotonda T e heap a MiB, controllo uso sessione + T ≤ 80%, stop se master/worker già vivi, opzioni per A/B/A1/C (G1 o Parallel, oops, flag TeraHeap, H2 = 17.213.423.616 B, stripe 32768, storageFraction 0,9 per C), fadvise DONTNEED sui dati, cgroup nuovo con tetto, conf Spark vuota, avvio master+worker+spark-shell nel cgroup, campionatore ogni secondo (usage, memory.stat, /proc/meminfo, PID executor, Rss H2, io, CPU), tempo massimo, esito (ok solo se c'è `PR_SOMMA`; "configurazione_non_valida"; "fallito"; "tempo_massimo"; "executor_assente" dopo 180 s), contatori del cgroup, pulizia.
- Decisioni con data: correzioni dopo la prova di fumo (14/12/2026): pulizia che uccide davvero i processi (i file dei cgroup hanno dimensione 0), stop se master/worker attivi; arrotondamento in MiB (dopo il C "nonpartito").
- Numeri: SPARK_WORKER_MEMORY 24g, 4 core, driver 1g, daemon 256m; timeout executor 180 s; TMAX default 3600 s.
- Domande aperte: nessuna.
- Collegamenti: `carichi/pagerank.scala`, `campagna*.sh`, PIANO.md.

### `lab/exp19-teraheap/passo1_test.sh` (48 righe) — LETTO TUTTO
- Cosa contiene: passo 1: lancia i test Java degli autori di TeraHeap con la JVM gcc 13, H2 16 GiB + 32 MiB, Xms 1/2/3 GB come `tests/run.sh`, ogni test in un cgroup suo (tetto TT = 6 GiB) con controllo 80%; picco di Rss H2 campionato ogni 50 ms; riepilogo TSV.
- Decisioni con data: correzione dopo la revisione (14/12/2026): cgroup per test e controllo 80% (il giro 1 non li aveva).
- Numeri: H2 17.213.423.616 B; TeraStripeSize = 256 MiB / 8 KiB = 32768; XMS Array_List 3, ClassInstance 2, altri 1 GB.
- Domande aperte: nessuna.
- Collegamenti: `risultati/passo1/*`, `tests/run.sh:254-261` degli autori.

### `lab/exp19-teraheap/risultati/analisi_awk.out` (39 righe) — LETTO TUTTO
- Cosa contiene: uscita di `analisi.awk`: 34 varianti con giri ok/giri, mediana, rapporto, entro/fuori; `A_mediana 28.782`; MIN A1 6,00, G1 4,50, TeraHeap 3,00 GiB; RISPARMIO 33,3%.
- Decisioni con data: nessuna (14/12/2026).
- Numeri (MISURATO): come nella tabella di RISULTATI.md; C 4,5 GiB H1 1,72 GB 1,090 e H1 2,23 GB 1,030 (entro), H1 1,20 GB 1,111 (fuori); B 4,5 GiB heap 3,44 GB 1,743.
- Domande aperte: nessuna. Coincide con `analisi_py.out` (controllato a occhio sulle righe chiave).
- Collegamenti: `calcoli/analisi.awk`.

### `lab/exp19-teraheap/risultati/analisi_py.out` (99 righe) — LETTO TUTTO
- Cosa contiene: uscita di `analisi.py`: 56 righe per giro (conf, T, heap, rep, esito, tempo, esterno, oom_kill, max_usage, picco H2), riepilogo A (mediana 28,782 s su 5, max/min 1,149), 34 varianti, RAM minima G1 4,50 GiB e TeraHeap 3,00 GiB, risparmio 33,3%.
- Decisioni con data: nessuna (14/12/2026).
- Numeri (MISURATO): tempo esterno ~17-19 s più lungo del tempo nel programma (avvio Spark); A1 usa meno memoria di A (max_usage 3,93-4,23 contro 4,87-5,56 GiB); B 4,5 GiB heap 3,44 GB rep2 67,5 s e rep3 50,2 s con 1 oom_kill ciascuno; C nonpartito 302,7 s "tempo_massimo".
- Domande aperte: nessuna.
- Collegamenti: `calcoli/analisi.py`.

### `lab/exp19-teraheap/risultati/campagna.log` (15 righe) — LETTO TUTTO
- Cosa contiene: log della campagna 1: A e A1 rep 1-3 ok; B 3 GiB heap 1.825.361.101 fallito (rc 1); messaggio "Killed" della shell; C 3 GiB H1 912.680.550 "tempo_massimo" (rc 137); poi `syntax error near unexpected token fi` alla riga 118 di `lancia_giro.sh` (lo script è stato cambiato mentre la campagna girava) e la campagna si ferma.
- Decisioni con data: nessuna (14/12/2026).
- Numeri: nessuno oltre agli esiti.
- Domande aperte: nessuna; spiega perché la campagna 2 rifà tutto e perché c'è la cartella `_nonpartito`.
- Collegamenti: `campagna.sh`, `lancia_giro.sh`.

### `lab/exp19-teraheap/risultati/campagna2.log` (19 righe) — LETTO TUTTO
- Cosa contiene: 18 giri della campagna 2, tutti "esito=ok", poi CAMPAGNA2_FINITA. Gli heap scritti nel log non sono arrotondati (es. 1825361101); le cartelle usano il valore arrotondato in MiB (es. H1824522240).
- Decisioni con data: nessuna. Numeri: nessuno. Domande aperte: nessuna. Collegamenti: `campagna2.sh`.

### `lab/exp19-teraheap/risultati/campagna3.log` (13 righe) — LETTO TUTTO
- Cosa contiene: 12 giri della campagna 3 (A rep 4-5, B/C 3 GiB rep 2-3, sei varianti a 2,7 GiB = 2.899.102.924 B), tutti ok; CAMPAGNA3_FINITA.
- Decisioni con data: nessuna. Numeri: nessuno. Domande aperte: nessuna. Collegamenti: `campagna3.sh`.

### `lab/exp19-teraheap/risultati/campagna4.log` (9 righe) — LETTO TUTTO
- Cosa contiene: 8 giri della campagna 4; B 3 GiB heap 1,82 GB rep 2 e rep 3 "fallito" (rc 1), gli altri ok; CAMPAGNA4_FINITA.
- Decisioni con data: nessuna. Numeri: nessuno. Domande aperte: nessuna. Collegamenti: `campagna4.sh`.

### `lab/exp19-teraheap/risultati/campagna5.log` (11 righe) — LETTO TUTTO
- Cosa contiene: 10 giri della campagna 5: B 3,75 GiB heap 2,63 GB fallito; B 3,75 GiB heap 1,97 e 1,32 GB ok (un giro ciascuno: fuori dal +10%, quindi non ripetuti); B 3,375 GiB heap 2,23 e 1,67 GB ok con 3 giri; heap 1,11 GB un giro; CAMPAGNA5_FINITA.
- Decisioni con data: nessuna. Numeri: nessuno. Domande aperte: nessuna. Collegamenti: `campagna5.sh`.

### `lab/exp19-teraheap/risultati/passo1/giro2/Array.tsv`, `.../giro2/ClassInstance.tsv`, `.../giro2/List_Large.tsv`, `.../giro2/MultiList.tsv` (2 righe ciascuno) — LETTO TUTTO
Percorsi: `lab/exp19-teraheap/risultati/passo1/giro2/Array.tsv`, `lab/exp19-teraheap/risultati/passo1/giro2/ClassInstance.tsv`, `lab/exp19-teraheap/risultati/passo1/giro2/List_Large.tsv`, `lab/exp19-teraheap/risultati/passo1/giro2/MultiList.tsv`.
- Cosa contiene: giro 2 del passo 1, un test per file, ognuno nel suo cgroup da 6 GiB: test, rc, secondi, picco H2 kB, max_usage cgroup, oom_kill.
- Decisioni con data: nessuna (14/12/2026).
- Numeri (MISURATO): Array rc 0, 0,81 s, H2 0, 30.896.128 B; ClassInstance rc 0, 12,21 s, H2 1.536 kB, 4.795.854.848 B; List_Large rc 0, 27,55 s, H2 9.692 kB, 103.288.832 B; MultiList rc 0, 49,76 s, H2 14.080 kB, 117.010.432 B; oom_kill 0 in tutti.
- Domande aperte: nessuna. Collegamenti: `passo1_test.sh`, RISULTATI.md passo 1.

### `lab/exp19-teraheap/risultati/passo1/riepilogo_classinstance.tsv` (2 righe) — LETTO TUTTO
- Cosa contiene: primo rifacimento di ClassInstance con 2 GB: rc 0, 9,20 s, picco H2 0 kB.
- Decisioni con data: nessuna. Numeri: come sopra (MISURATO). Domande aperte: il picco 0 è spiegato in RISULTATI.md con il campionamento ogni 50 ms. Collegamenti: RISULTATI.md.

### `lab/exp19-teraheap/risultati/passo1/riepilogo_giro1.tsv` (18 righe) — LETTO TUTTO
- Cosa contiene: giro 1 del passo 1, 17 test: rc, secondi, picco H2 kB.
- Decisioni con data: nessuna (14/12/2026).
- Numeri (MISURATO): 16 rc 0, ClassInstance rc 1 (17,09 s, 1 GB invece di 2); H2 > 0 in 10 test: Array_List 2.327.452 kB, Array_List_Int 810.300, Clone 409.048, Extend_Lambda 6.060, Groupping 316.624, HashMap 1.301.260, List_Large 11.904, MultiHashMap 10.264.432, MultiList 9.360, Rehashing 329.252; 0 in Array, PrimitiveObjects, Simple_Lambda, Test_Reference, Test_Reflection, Test_WeakHashMap (0,11-0,17 s), ClassInstance.
- Domande aperte: MultiHashMap non rifatto con il controllo dell'80%. Collegamenti: RISULTATI.md.

### Cartelle dei giri `lab/exp19-teraheap/risultati/campagna/<conf>/T<tetto>/H<heap>/rep<n>/` — 56 giri, voce unica
Formato uguale per ogni giro (prodotto da `lancia_giro.sh`):
- `driver.out` (LETTO TUTTO, 2-43 righe): avvio di spark-shell; nei giri ok 3 righe `PR_TEMPO_S`, `PR_SOMMA 100000.000000`, `PR_TOP 99962 631.928577` (uguali in tutti i 51 giri ok); nei 4 giri G1 falliti `PR_ERRORE ... MetadataFetchFailedException: Missing an output location for shuffle 5` (stage fallito 4 volte) con stack Java; nel giro C nonpartito solo le 2 righe di avvio.
- `esito.txt` (LETTO TUTTO, 4 righe): conf, T, heap, xmem (per C = H1 + H2), rep, livello di cache; esito/stato/rc; max_usage e failcnt del cgroup; oom_kill.
- `memory.stat.fine` (LETTO TUTTO, 42 righe): `memory.stat` del cgroup alla fine del giro (dopo che i processi sono finiti o uccisi: valori di coda, non di picco). Controllato con programma che le 21 righe `total_*` sono uguali alle 21 righe base in tutti i 56 file. Fatto notevole: nei giri G1 falliti `workingset_refault_file` 359.797-416.086 e `pgpgin` 4,4-6,4 milioni, contro < 30.000 e ~1 milione nei giri ok (MISURATO); B 4,5 GiB heap 3,44 GB rep2: refault 1.317.268, pgmajfault 50.228.
- `t_inizio_esterno`, `t_fine_esterno` (LETTO TUTTO, 1 riga): orologio Unix prima e dopo il giro (1797270366 … 1797274193, cioè 14/12/2026 17:46-18:49 UTC circa).
- `campioni.tsv` (48 LETTO TUTTO riga per riga, 8 CATALOGATO): un campione al secondo con 14 colonne (t, usage, cache, rss, mapped_file, dirty, writeback del cgroup; Dirty/Writeback di /proc/meminfo; PID executor; Rss H2 kB; byte letti/scritti e tick CPU dell'executor). Letti tutti (in forma ridotta in MiB, ogni riga). Fatti: l'executor legge 169-178 MiB (i dati); A scrive ~405 MiB e ha dirty fino a ~183 MiB; G1 con heap piccolo scrive 1-2 GB (spill) e tocca il tetto; C tocca il tetto a 3,0 GiB, scrive 0,9-1,2 GB, dirty fino a 540-820 MiB, Rss H2 che sale nella seconda metà del lavoro fino a 340-524 MiB. A, A1 e B hanno Rss H2 sempre 0 (controllato con programma).
- `gc_executor_<pid>.log.gz` (CATALOGATO, 87 file): log GC dell'executor (`-Xlog:gc*`). Letti con programma (tipo di GC, heap massimo, numero e somma delle pause, ultimo istante). Più file nella stessa cartella = executor uccisi e riavviati.
- `NOTA.txt` (LETTO TUTTO, 1 riga, solo in C/…/H912680550_nonpartito/rep1): "Tolti i log del GC dei ~14.000 executor che non partivano (-Xms > -Xmx): non servono al calcolo." (decisione di Claude, 14/12/2026).
- Decisioni con data: nessuna nei file dei giri oltre alla NOTA. Data dei giri: 14/12/2026 (app id 20261214174619 … 20261214184910).
- Domande aperte: nessuna nei file. Nota mia: il conteggio "scritti" è dell'ultimo executor, non somma gli executor uccisi.

Tabella dei valori chiave per giro (MISURATO; "dirty max" e "scritti" dai campioni ogni secondo; "n. executor" = PID diversi visti):

| A/T6442450944/H4831838208/rep1 | ok | 27.197 | 45.3 | 5570 | 0 | 0 | 0 | 183 | 406 | 1 |
| A/T6442450944/H4831838208/rep2 | ok | 27.954 | 46.5 | 5689 | 0 | 0 | 0 | 182 | 405 | 1 |
| A/T6442450944/H4831838208/rep3 | ok | 29.336 | 46.7 | 5053 | 0 | 0 | 0 | 183 | 406 | 1 |
| A/T6442450944/H4831838208/rep4 | ok | 28.782 | 46.7 | 4988 | 0 | 0 | 0 | 182 | 405 | 1 |
| A/T6442450944/H4831838208/rep5 | ok | 31.236 | 48.9 | 5150 | 0 | 0 | 0 | 182 | 406 | 1 |
| A1/T6442450944/H4831838208/rep1 | ok | 26.784 | 43.9 | 4021 | 0 | 0 | 0 | 181 | 403 | 1 |
| A1/T6442450944/H4831838208/rep2 | ok | 28.456 | 46.3 | 4083 | 0 | 0 | 0 | 183 | 404 | 1 |
| A1/T6442450944/H4831838208/rep3 | ok | 29.246 | 47.4 | 4327 | 0 | 0 | 0 | 182 | 407 | 1 |
| B/T2576351232/H1180696576/rep1 | ok | 39.052 | 57.9 | 2457 | 0 | 223352 | 0 | 124 | 1086 | 1 |
| B/T2576351232/H590348288/rep1 | ok | 39.913 | 58.6 | 2457 | 0 | 16226 | 0 | 471 | 2070 | 1 |
| B/T2576351232/H884998144/rep1 | ok | 40.860 | 58.8 | 2457 | 0 | 149038 | 0 | 364 | 1993 | 1 |
| B/T2898264064/H1127219200/rep1 | ok | 35.132 | 53.6 | 2764 | 0 | 80885 | 0 | 252 | 1241 | 1 |
| B/T2898264064/H1502609408/rep1 | ok | 35.950 | 53.9 | 2764 | 0 | 156706 | 0 | 94 | 678 | 1 |
| B/T2898264064/H750780416/rep1 | ok | 39.066 | 57.6 | 2764 | 0 | 54532 | 0 | 520 | 2031 | 1 |
| B/T3221225472/H1368391680/rep1 | ok | 30.504 | 48.0 | 3072 | 0 | 81960 | 0 | 315 | 761 | 1 |
| B/T3221225472/H1368391680/rep2 | ok | 32.454 | 51.4 | 3072 | 0 | 21986 | 0 | 385 | 769 | 1 |
| B/T3221225472/H1368391680/rep3 | ok | 32.669 | 52.7 | 3072 | 0 | 58188 | 0 | 469 | 768 | 1 |
| B/T3221225472/H1824522240/rep1 | ok | 32.296 | 52.5 | 3072 | 0 | 180728 | 0 | 79 | 598 | 1 |
| B/T3221225472/H1824522240/rep2 | fallito | - | 153.6 | 3072 | 8 | 462111 | 0 | 94 | 476 | 9 |
| B/T3221225472/H1824522240/rep3 | fallito | - | 151.8 | 3072 | 8 | 460707 | 0 | 79 | 596 | 9 |
| B/T3221225472/H1825361101/rep1 | fallito | - | 127.3 | 3072 | 7 | 421888 | 0 | 90 | 464 | 7 |
| B/T3221225472/H912261120/rep1 | ok | 38.183 | 55.5 | 3072 | 0 | 15518 | 0 | 670 | 1970 | 1 |
| B/T3623878656/H1113587712/rep1 | ok | 37.058 | 56.8 | 3265 | 0 | 0 | 0 | 623 | 1320 | 1 |
| B/T3623878656/H1670381568/rep1 | ok | 29.476 | 46.9 | 3456 | 0 | 5797 | 0 | 397 | 623 | 1 |
| B/T3623878656/H1670381568/rep2 | ok | 34.773 | 51.6 | 3456 | 0 | 9217 | 0 | 396 | 626 | 1 |
| B/T3623878656/H1670381568/rep3 | ok | 31.767 | 52.9 | 3456 | 0 | 7979 | 0 | 338 | 625 | 1 |
| B/T3623878656/H2227175424/rep1 | ok | 31.604 | 50.6 | 3456 | 0 | 112115 | 0 | 79 | 485 | 1 |
| B/T3623878656/H2227175424/rep2 | ok | 35.888 | 55.1 | 3456 | 0 | 114397 | 0 | 61 | 493 | 1 |
| B/T3623878656/H2227175424/rep3 | ok | 32.757 | 52.8 | 3456 | 0 | 108901 | 0 | 85 | 497 | 1 |
| B/T4026531840/H1314914304/rep1 | ok | 34.617 | 53.9 | 3330 | 0 | 0 | 0 | 500 | 811 | 1 |
| B/T4026531840/H1972371456/rep1 | ok | 32.797 | 51.7 | 3827 | 0 | 0 | 0 | 317 | 542 | 1 |
| B/T4026531840/H2629828608/rep1 | fallito | - | 182.9 | 3840 | 8 | 501886 | 0 | 79 | 384 | 9 |
| B/T4831838208/H1717567488/rep1 | ok | 31.893 | 50.3 | 3602 | 0 | 0 | 0 | 412 | 635 | 1 |
| B/T4831838208/H2576351232/rep1 | ok | 29.724 | 48.2 | 4319 | 0 | 0 | 0 | 183 | 405 | 1 |
| B/T4831838208/H2576351232/rep2 | ok | 30.520 | 47.4 | 4454 | 0 | 0 | 0 | 182 | 408 | 1 |
| B/T4831838208/H2576351232/rep3 | ok | 29.963 | 48.4 | 4177 | 0 | 0 | 0 | 182 | 409 | 1 |
| B/T4831838208/H3435134976/rep1 | ok | 27.362 | 46.3 | 4608 | 0 | 82903 | 0 | 117 | 404 | 1 |
| B/T4831838208/H3435134976/rep2 | ok | 67.482 | 85.7 | 4608 | 1 | 1134113 | 0 | 98 | 403 | 2 |
| B/T4831838208/H3435134976/rep3 | ok | 50.172 | 84.2 | 4608 | 1 | 167785 | 0 | 101 | 409 | 2 |
| C/T2576351232/H413138944/rep1 | ok | 41.281 | 60.8 | 2457 | 0 | 41279 | 508 | 628 | 1200 | 1 |
| C/T2576351232/H590348288/rep1 | ok | 35.439 | 55.4 | 2457 | 0 | 65517 | 433 | 366 | 1081 | 1 |
| C/T2576351232/H767557632/rep1 | ok | 35.394 | 53.7 | 2457 | 0 | 53470 | 274 | 342 | 916 | 1 |
| C/T2898264064/H525336576/rep1 | ok | 36.809 | 56.6 | 2764 | 0 | 26159 | 524 | 820 | 1115 | 1 |
| C/T2898264064/H750780416/rep1 | ok | 33.995 | 52.4 | 2764 | 0 | 43448 | 427 | 515 | 1053 | 1 |
| C/T2898264064/H976224256/rep1 | ok | 34.793 | 52.6 | 2764 | 0 | 10465 | 398 | 570 | 1017 | 1 |
| C/T3221225472/H1185939456/rep1 | ok | 29.640 | 48.0 | 3072 | 0 | 20547 | 429 | 538 | 1029 | 1 |
| C/T3221225472/H1185939456/rep2 | ok | 27.168 | 46.0 | 3072 | 0 | 38990 | 377 | 639 | 920 | 1 |
| C/T3221225472/H1185939456/rep3 | ok | 30.360 | 49.3 | 3072 | 0 | 28681 | 340 | 542 | 913 | 1 |
| C/T3221225472/H638582784/rep1 | ok | 33.389 | 51.2 | 3046 | 0 | 0 | 443 | 729 | 988 | 1 |
| C/T3221225472/H912261120/rep1 | ok | 29.433 | 49.0 | 3072 | 0 | 45966 | 452 | 735 | 1041 | 1 |
| C/T3221225472/H912261120/rep2 | ok | 33.586 | 52.3 | 3072 | 0 | 37545 | 457 | 558 | 1006 | 1 |
| C/T3221225472/H912261120/rep3 | ok | 34.621 | 54.7 | 3070 | 0 | 0 | 438 | 718 | 979 | 1 |
| C/T3221225472/H912680550_nonpartito/rep1 | tempo_massimo | - | 302.7 | 1438 | 0 | 0 | 0 | 24 | 0 | 59 |
| C/T4831838208/H1201668096/rep1 | ok | 31.975 | 49.3 | 3145 | 0 | 0 | 382 | 654 | 929 | 1 |
| C/T4831838208/H1717567488/rep1 | ok | 31.369 | 51.8 | 3708 | 0 | 0 | 354 | 615 | 894 | 1 |
| C/T4831838208/H2232418304/rep1 | ok | 29.639 | 48.2 | 4185 | 0 | 0 | 188 | 519 | 760 | 1 |

Catalogo dei log GC (CATALOGATO, letti con programma zcat+awk; "pausa tot" = somma delle durate delle righe Pause; "troncato" = il file non finisce con il riepilogo dell'heap, succede in tutti i log Parallel, anche A1 ok, e nei G1 di executor uccisi):

| file | righe | GC | heap max | pause (full) | pausa tot s | ultimo t s | fine |
|---|---|---|---|---|---|---|---|
| A/T6442450944/H4831838208/rep1/gc_executor_13151.log.gz | 933 | G1 | 4608M | 62 (0) | 1.5 | 31.025 | chiuso |
| A/T6442450944/H4831838208/rep2/gc_executor_16389.log.gz | 948 | G1 | 4608M | 63 (0) | 1.6 | 32.153 | chiuso |
| A/T6442450944/H4831838208/rep3/gc_executor_19729.log.gz | 978 | G1 | 4608M | 65 (0) | 1.4 | 33.043 | chiuso |
| A/T6442450944/H4831838208/rep4/gc_executor_9193.log.gz | 993 | G1 | 4608M | 66 (0) | 1.5 | 32.642 | chiuso |
| A/T6442450944/H4831838208/rep5/gc_executor_10859.log.gz | 978 | G1 | 4608M | 65 (0) | 1.5 | 34.988 | chiuso |
| A1/T6442450944/H4831838208/rep1/gc_executor_14766.log.gz | 661 | Parallel | 4608M | 85 (13) | 2.9 | 30.286 | troncato |
| A1/T6442450944/H4831838208/rep2/gc_executor_18064.log.gz | 661 | Parallel | 4608M | 85 (13) | 2.9 | 32.014 | troncato |
| A1/T6442450944/H4831838208/rep3/gc_executor_21398.log.gz | 649 | Parallel | 4608M | 83 (13) | 3.1 | 32.954 | troncato |
| B/T2576351232/H1180696576/rep1/gc_executor_30112.log.gz | 5273 | G1 | 1126M | 376 (0) | 3.4 | 43.587 | chiuso |
| B/T2576351232/H590348288/rep1/gc_executor_1610.log.gz | 10760 | G1 | 564M | 761 (0) | 4.4 | 43.559 | chiuso |
| B/T2576351232/H884998144/rep1/gc_executor_32029.log.gz | 7268 | G1 | 844M | 511 (0) | 4.0 | 45.286 | chiuso |
| B/T2898264064/H1127219200/rep1/gc_executor_21592.log.gz | 5021 | G1 | 1076M | 353 (0) | 3.1 | 39.317 | chiuso |
| B/T2898264064/H1502609408/rep1/gc_executor_19759.log.gz | 3103 | G1 | 1434M | 218 (0) | 2.7 | 40.022 | chiuso |
| B/T2898264064/H750780416/rep1/gc_executor_23429.log.gz | 9585 | G1 | 716M | 674 (2) | 4.3 | 43.470 | chiuso |
| B/T3221225472/H1368391680/rep1/gc_executor_11003.log.gz | 3480 | G1 | 1306M | 246 (0) | 2.6 | 34.316 | chiuso |
| B/T3221225472/H1368391680/rep2/gc_executor_12582.log.gz | 3574 | G1 | 1306M | 253 (0) | 2.8 | 36.280 | chiuso |
| B/T3221225472/H1368391680/rep3/gc_executor_16138.log.gz | 3514 | G1 | 1306M | 246 (0) | 2.7 | 37.349 | chiuso |
| B/T3221225472/H1824522240/rep1/gc_executor_9238.log.gz | 2231 | G1 | 1740M | 155 (0) | 2.6 | 36.776 | chiuso |
| B/T3221225472/H1824522240/rep2/gc_executor_2759.log.gz | 2280 | G1 | 1740M | 160 (0) | 2.4 | 32.689 | troncato |
| B/T3221225472/H1824522240/rep2/gc_executor_3719.log.gz | 1846 | G1 | 1740M | 128 (0) | 2.3 | 20.308 | troncato |
| B/T3221225472/H1824522240/rep2/gc_executor_4224.log.gz | 1099 | G1 | 1740M | 74 (0) | 1.5 | 12.322 | troncato |
| B/T3221225472/H1824522240/rep2/gc_executor_4615.log.gz | 968 | G1 | 1740M | 64 (0) | 1.1 | 10.419 | troncato |
| B/T3221225472/H1824522240/rep2/gc_executor_4901.log.gz | 1623 | G1 | 1740M | 113 (0) | 1.7 | 15.292 | troncato |
| B/T3221225472/H1824522240/rep2/gc_executor_5304.log.gz | 1333 | G1 | 1740M | 91 (0) | 1.5 | 13.085 | troncato |
| B/T3221225472/H1824522240/rep2/gc_executor_5643.log.gz | 1174 | G1 | 1740M | 78 (0) | 1.4 | 11.554 | troncato |
| B/T3221225472/H1824522240/rep2/gc_executor_5958.log.gz | 1178 | G1 | 1740M | 80 (0) | 1.6 | 14.784 | troncato |
| B/T3221225472/H1824522240/rep2/gc_executor_6435.log.gz | 220 | G1 | 1740M | 14 (0) | 0.1 | 2.761 | chiuso |
| B/T3221225472/H1824522240/rep3/gc_executor_12970.log.gz | 2681 | G1 | 1740M | 190 (0) | 2.9 | 36.249 | troncato |
| B/T3221225472/H1824522240/rep3/gc_executor_14194.log.gz | 1408 | G1 | 1740M | 95 (0) | 2.0 | 16.854 | troncato |
| B/T3221225472/H1824522240/rep3/gc_executor_14632.log.gz | 1348 | G1 | 1740M | 92 (0) | 1.7 | 15.688 | troncato |
| B/T3221225472/H1824522240/rep3/gc_executor_15068.log.gz | 1371 | G1 | 1740M | 93 (0) | 1.7 | 14.414 | troncato |
| B/T3221225472/H1824522240/rep3/gc_executor_15462.log.gz | 1106 | G1 | 1740M | 75 (0) | 1.2 | 10.022 | troncato |
| B/T3221225472/H1824522240/rep3/gc_executor_15734.log.gz | 960 | G1 | 1740M | 63 (0) | 1.2 | 10.931 | troncato |
| B/T3221225472/H1824522240/rep3/gc_executor_16044.log.gz | 967 | G1 | 1740M | 65 (0) | 1.2 | 10.729 | troncato |
| B/T3221225472/H1824522240/rep3/gc_executor_16332.log.gz | 1627 | G1 | 1740M | 112 (0) | 2.2 | 17.687 | troncato |
| B/T3221225472/H1824522240/rep3/gc_executor_16771.log.gz | 235 | G1 | 1740M | 15 (0) | 0.1 | 3.179 | chiuso |
| B/T3221225472/H1825361101/rep1/gc_executor_23086.log.gz | 2095 | G1 | 1740M | 146 (0) | 2.2 | 28.346 | troncato |
| B/T3221225472/H1825361101/rep1/gc_executor_23944.log.gz | 1801 | G1 | 1740M | 125 (0) | 2.0 | 16.811 | troncato |
| B/T3221225472/H1825361101/rep1/gc_executor_24403.log.gz | 1483 | G1 | 1740M | 102 (0) | 2.1 | 17.920 | troncato |
| B/T3221225472/H1825361101/rep1/gc_executor_24983.log.gz | 1428 | G1 | 1740M | 99 (0) | 1.4 | 12.429 | troncato |
| B/T3221225472/H1825361101/rep1/gc_executor_25317.log.gz | 1816 | G1 | 1740M | 126 (0) | 2.0 | 15.784 | troncato |
| B/T3221225472/H1825361101/rep1/gc_executor_25720.log.gz | 1024 | G1 | 1740M | 69 (0) | 1.0 | 8.122 | troncato |
| B/T3221225472/H1825361101/rep1/gc_executor_25943.log.gz | 1058 | G1 | 1740M | 71 (0) | 1.2 | 8.842 | troncato |
| B/T3221225472/H912261120/rep1/gc_executor_12727.log.gz | 6666 | G1 | 870M | 470 (0) | 3.5 | 41.673 | chiuso |
| B/T3623878656/H1113587712/rep1/gc_executor_6127.log.gz | 5366 | G1 | 1062M | 381 (0) | 3.4 | 41.570 | chiuso |
| B/T3623878656/H1670381568/rep1/gc_executor_828.log.gz | 2715 | G1 | 1594M | 191 (0) | 2.4 | 33.448 | chiuso |
| B/T3623878656/H1670381568/rep2/gc_executor_2525.log.gz | 2514 | G1 | 1594M | 176 (0) | 2.7 | 38.044 | chiuso |
| B/T3623878656/H1670381568/rep3/gc_executor_4335.log.gz | 2533 | G1 | 1594M | 178 (0) | 2.6 | 36.722 | chiuso |
| B/T3623878656/H2227175424/rep1/gc_executor_27875.log.gz | 1865 | G1 | 2124M | 129 (0) | 2.1 | 35.722 | chiuso |
| B/T3623878656/H2227175424/rep2/gc_executor_29598.log.gz | 2123 | G1 | 2124M | 149 (0) | 2.4 | 40.197 | chiuso |
| B/T3623878656/H2227175424/rep3/gc_executor_31454.log.gz | 1801 | G1 | 2124M | 123 (0) | 2.2 | 36.793 | chiuso |
| B/T4026531840/H1314914304/rep1/gc_executor_26019.log.gz | 4006 | G1 | 1254M | 285 (0) | 3.0 | 38.847 | chiuso |
| B/T4026531840/H1972371456/rep1/gc_executor_24233.log.gz | 2426 | G1 | 1882M | 172 (0) | 2.8 | 36.732 | chiuso |
| B/T4026531840/H2629828608/rep1/gc_executor_19197.log.gz | 1589 | G1 | 2508M | 109 (0) | 2.2 | 36.670 | troncato |
| B/T4026531840/H2629828608/rep1/gc_executor_20265.log.gz | 1193 | G1 | 2508M | 81 (0) | 1.9 | 19.031 | troncato |
| B/T4026531840/H2629828608/rep1/gc_executor_20755.log.gz | 1087 | G1 | 2508M | 74 (0) | 1.8 | 17.151 | troncato |
| B/T4026531840/H2629828608/rep1/gc_executor_21374.log.gz | 1310 | G1 | 2508M | 89 (0) | 1.8 | 21.307 | troncato |
| B/T4026531840/H2629828608/rep1/gc_executor_21896.log.gz | 1189 | G1 | 2508M | 81 (0) | 1.9 | 17.478 | troncato |
| B/T4026531840/H2629828608/rep1/gc_executor_22327.log.gz | 1085 | G1 | 2508M | 74 (0) | 1.8 | 16.310 | troncato |
| B/T4026531840/H2629828608/rep1/gc_executor_22736.log.gz | 1103 | G1 | 2508M | 72 (0) | 1.7 | 16.620 | troncato |
| B/T4026531840/H2629828608/rep1/gc_executor_23146.log.gz | 1142 | G1 | 2508M | 77 (0) | 1.9 | 17.968 | troncato |
| B/T4026531840/H2629828608/rep1/gc_executor_23592.log.gz | 205 | G1 | 2508M | 13 (0) | 0.1 | 2.377 | chiuso |
| B/T4831838208/H1717567488/rep1/gc_executor_23162.log.gz | 2436 | G1 | 1638M | 169 (0) | 2.5 | 36.385 | chiuso |
| B/T4831838208/H2576351232/rep1/gc_executor_21463.log.gz | 1935 | G1 | 2458M | 136 (0) | 2.2 | 33.441 | chiuso |
| B/T4831838208/H2576351232/rep2/gc_executor_1048.log.gz | 1601 | G1 | 2458M | 110 (0) | 2.1 | 33.841 | chiuso |
| B/T4831838208/H2576351232/rep3/gc_executor_11245.log.gz | 1620 | G1 | 2458M | 112 (0) | 2.0 | 34.724 | chiuso |
| B/T4831838208/H3435134976/rep1/gc_executor_19803.log.gz | 1349 | G1 | 3276M | 92 (0) | 2.0 | 31.510 | chiuso |
| B/T4831838208/H3435134976/rep2/gc_executor_30851.log.gz | 1276 | G1 | 3276M | 87 (0) | 2.0 | 30.631 | troncato |
| B/T4831838208/H3435134976/rep2/gc_executor_31954.log.gz | 1576 | G1 | 3276M | 102 (0) | 2.2 | 33.198 | chiuso |
| B/T4831838208/H3435134976/rep3/gc_executor_8709.log.gz | 1355 | G1 | 3276M | 92 (0) | 2.1 | 31.296 | troncato |
| B/T4831838208/H3435134976/rep3/gc_executor_9800.log.gz | 1564 | G1 | 3276M | 104 (0) | 2.2 | 37.776 | chiuso |
| C/T2576351232/H413138944/rep1/gc_executor_5399.log.gz | 5328 | Parallel+TeraHeap | 394M | 846 (23) | 11.9 | 45.594 | troncato |
| C/T2576351232/H590348288/rep1/gc_executor_3543.log.gz | 3312 | Parallel+TeraHeap | 564M | 525 (14) | 7.9 | 39.599 | troncato |
| C/T2576351232/H767557632/rep1/gc_executor_7358.log.gz | 2582 | Parallel+TeraHeap | 732M | 410 (10) | 6.8 | 39.612 | troncato |
| C/T2898264064/H525336576/rep1/gc_executor_27155.log.gz | 3794 | Parallel+TeraHeap | 502M | 602 (16) | 8.9 | 40.709 | troncato |
| C/T2898264064/H750780416/rep1/gc_executor_25347.log.gz | 2562 | Parallel+TeraHeap | 716M | 405 (11) | 6.9 | 38.103 | troncato |
| C/T2898264064/H976224256/rep1/gc_executor_29018.log.gz | 1974 | Parallel+TeraHeap | 932M | 312 (8) | 6.3 | 39.111 | troncato |
| C/T3221225472/H1185939456/rep1/gc_executor_18108.log.gz | 1640 | Parallel+TeraHeap | 1132M | 258 (7) | 5.3 | 33.326 | troncato |
| C/T3221225472/H1185939456/rep2/gc_executor_7068.log.gz | 1604 | Parallel+TeraHeap | 1132M | 252 (7) | 4.4 | 32.177 | troncato |
| C/T3221225472/H1185939456/rep3/gc_executor_17433.log.gz | 1622 | Parallel+TeraHeap | 1132M | 255 (7) | 5.1 | 34.375 | troncato |
| C/T3221225472/H638582784/rep1/gc_executor_16326.log.gz | 3170 | Parallel+TeraHeap | 610M | 503 (13) | 7.3 | 36.780 | troncato |
| C/T3221225472/H912261120/rep1/gc_executor_14615.log.gz | 2146 | Parallel+TeraHeap | 870M | 339 (9) | 5.9 | 33.809 | troncato |
| C/T3221225472/H912261120/rep2/gc_executor_14341.log.gz | 2170 | Parallel+TeraHeap | 870M | 343 (9) | 6.6 | 37.569 | troncato |
| C/T3221225472/H912261120/rep3/gc_executor_17959.log.gz | 2092 | Parallel+TeraHeap | 870M | 330 (9) | 6.6 | 39.474 | troncato |
| C/T4831838208/H1201668096/rep1/gc_executor_26655.log.gz | 1586 | Parallel+TeraHeap | 1146M | 249 (7) | 4.9 | 36.146 | troncato |
| C/T4831838208/H1717567488/rep1/gc_executor_24936.log.gz | 1086 | Parallel+TeraHeap | 1638M | 169 (5) | 4.2 | 35.815 | troncato |
| C/T4831838208/H2232418304/rep1/gc_executor_28406.log.gz | 814 | Parallel+TeraHeap | 2130M | 127 (3) | 3.1 | 33.860 | troncato |

Fatti dai log GC (MISURATO): A (G1) 62-66 pause, 1,4-1,6 s in totale, nessuna Full; A1 (Parallel, oops non compressi) 83-85 pause di cui 13 Full, 2,9-3,1 s; B ok 1,9-4,4 s; C (Parallel + TeraHeap) più pause e più Full: a 3,0 GiB con H1 1,13 GB 252-258 pause (7 Full), 4,4-5,3 s; a 2,4 GiB con H1 394 MB 846 pause (23 Full), 11,9 s. TeraHeap passa più tempo in GC di G1 ma finisce prima a pari RAM: il guadagno non viene dalle pause (osservazione mia, non verificata oltre questi conteggi).

Elenco completo dei percorsi delle cartelle dei giri (classe dall'elenco del gruppo):

- LEGGI `lab/exp19-teraheap/risultati/campagna/A/T6442450944/H4831838208/rep1/campioni.tsv`
- LEGGI `lab/exp19-teraheap/risultati/campagna/A/T6442450944/H4831838208/rep1/driver.out`
- LEGGI `lab/exp19-teraheap/risultati/campagna/A/T6442450944/H4831838208/rep1/esito.txt`
- DATI `lab/exp19-teraheap/risultati/campagna/A/T6442450944/H4831838208/rep1/gc_executor_13151.log.gz`
- LEGGI `lab/exp19-teraheap/risultati/campagna/A/T6442450944/H4831838208/rep1/memory.stat.fine`
- LEGGI `lab/exp19-teraheap/risultati/campagna/A/T6442450944/H4831838208/rep1/t_fine_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/A/T6442450944/H4831838208/rep1/t_inizio_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/A/T6442450944/H4831838208/rep2/campioni.tsv`
- LEGGI `lab/exp19-teraheap/risultati/campagna/A/T6442450944/H4831838208/rep2/driver.out`
- LEGGI `lab/exp19-teraheap/risultati/campagna/A/T6442450944/H4831838208/rep2/esito.txt`
- DATI `lab/exp19-teraheap/risultati/campagna/A/T6442450944/H4831838208/rep2/gc_executor_16389.log.gz`
- LEGGI `lab/exp19-teraheap/risultati/campagna/A/T6442450944/H4831838208/rep2/memory.stat.fine`
- LEGGI `lab/exp19-teraheap/risultati/campagna/A/T6442450944/H4831838208/rep2/t_fine_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/A/T6442450944/H4831838208/rep2/t_inizio_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/A/T6442450944/H4831838208/rep3/campioni.tsv`
- LEGGI `lab/exp19-teraheap/risultati/campagna/A/T6442450944/H4831838208/rep3/driver.out`
- LEGGI `lab/exp19-teraheap/risultati/campagna/A/T6442450944/H4831838208/rep3/esito.txt`
- DATI `lab/exp19-teraheap/risultati/campagna/A/T6442450944/H4831838208/rep3/gc_executor_19729.log.gz`
- LEGGI `lab/exp19-teraheap/risultati/campagna/A/T6442450944/H4831838208/rep3/memory.stat.fine`
- LEGGI `lab/exp19-teraheap/risultati/campagna/A/T6442450944/H4831838208/rep3/t_fine_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/A/T6442450944/H4831838208/rep3/t_inizio_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/A/T6442450944/H4831838208/rep4/campioni.tsv`
- LEGGI `lab/exp19-teraheap/risultati/campagna/A/T6442450944/H4831838208/rep4/driver.out`
- LEGGI `lab/exp19-teraheap/risultati/campagna/A/T6442450944/H4831838208/rep4/esito.txt`
- DATI `lab/exp19-teraheap/risultati/campagna/A/T6442450944/H4831838208/rep4/gc_executor_9193.log.gz`
- LEGGI `lab/exp19-teraheap/risultati/campagna/A/T6442450944/H4831838208/rep4/memory.stat.fine`
- LEGGI `lab/exp19-teraheap/risultati/campagna/A/T6442450944/H4831838208/rep4/t_fine_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/A/T6442450944/H4831838208/rep4/t_inizio_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/A/T6442450944/H4831838208/rep5/campioni.tsv`
- LEGGI `lab/exp19-teraheap/risultati/campagna/A/T6442450944/H4831838208/rep5/driver.out`
- LEGGI `lab/exp19-teraheap/risultati/campagna/A/T6442450944/H4831838208/rep5/esito.txt`
- DATI `lab/exp19-teraheap/risultati/campagna/A/T6442450944/H4831838208/rep5/gc_executor_10859.log.gz`
- LEGGI `lab/exp19-teraheap/risultati/campagna/A/T6442450944/H4831838208/rep5/memory.stat.fine`
- LEGGI `lab/exp19-teraheap/risultati/campagna/A/T6442450944/H4831838208/rep5/t_fine_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/A/T6442450944/H4831838208/rep5/t_inizio_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/A1/T6442450944/H4831838208/rep1/campioni.tsv`
- LEGGI `lab/exp19-teraheap/risultati/campagna/A1/T6442450944/H4831838208/rep1/driver.out`
- LEGGI `lab/exp19-teraheap/risultati/campagna/A1/T6442450944/H4831838208/rep1/esito.txt`
- DATI `lab/exp19-teraheap/risultati/campagna/A1/T6442450944/H4831838208/rep1/gc_executor_14766.log.gz`
- LEGGI `lab/exp19-teraheap/risultati/campagna/A1/T6442450944/H4831838208/rep1/memory.stat.fine`
- LEGGI `lab/exp19-teraheap/risultati/campagna/A1/T6442450944/H4831838208/rep1/t_fine_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/A1/T6442450944/H4831838208/rep1/t_inizio_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/A1/T6442450944/H4831838208/rep2/campioni.tsv`
- LEGGI `lab/exp19-teraheap/risultati/campagna/A1/T6442450944/H4831838208/rep2/driver.out`
- LEGGI `lab/exp19-teraheap/risultati/campagna/A1/T6442450944/H4831838208/rep2/esito.txt`
- DATI `lab/exp19-teraheap/risultati/campagna/A1/T6442450944/H4831838208/rep2/gc_executor_18064.log.gz`
- LEGGI `lab/exp19-teraheap/risultati/campagna/A1/T6442450944/H4831838208/rep2/memory.stat.fine`
- LEGGI `lab/exp19-teraheap/risultati/campagna/A1/T6442450944/H4831838208/rep2/t_fine_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/A1/T6442450944/H4831838208/rep2/t_inizio_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/A1/T6442450944/H4831838208/rep3/campioni.tsv`
- LEGGI `lab/exp19-teraheap/risultati/campagna/A1/T6442450944/H4831838208/rep3/driver.out`
- LEGGI `lab/exp19-teraheap/risultati/campagna/A1/T6442450944/H4831838208/rep3/esito.txt`
- DATI `lab/exp19-teraheap/risultati/campagna/A1/T6442450944/H4831838208/rep3/gc_executor_21398.log.gz`
- LEGGI `lab/exp19-teraheap/risultati/campagna/A1/T6442450944/H4831838208/rep3/memory.stat.fine`
- LEGGI `lab/exp19-teraheap/risultati/campagna/A1/T6442450944/H4831838208/rep3/t_fine_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/A1/T6442450944/H4831838208/rep3/t_inizio_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T2576351232/H1180696576/rep1/campioni.tsv`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T2576351232/H1180696576/rep1/driver.out`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T2576351232/H1180696576/rep1/esito.txt`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T2576351232/H1180696576/rep1/gc_executor_30112.log.gz`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T2576351232/H1180696576/rep1/memory.stat.fine`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T2576351232/H1180696576/rep1/t_fine_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T2576351232/H1180696576/rep1/t_inizio_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T2576351232/H590348288/rep1/campioni.tsv`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T2576351232/H590348288/rep1/driver.out`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T2576351232/H590348288/rep1/esito.txt`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T2576351232/H590348288/rep1/gc_executor_1610.log.gz`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T2576351232/H590348288/rep1/memory.stat.fine`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T2576351232/H590348288/rep1/t_fine_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T2576351232/H590348288/rep1/t_inizio_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T2576351232/H884998144/rep1/campioni.tsv`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T2576351232/H884998144/rep1/driver.out`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T2576351232/H884998144/rep1/esito.txt`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T2576351232/H884998144/rep1/gc_executor_32029.log.gz`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T2576351232/H884998144/rep1/memory.stat.fine`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T2576351232/H884998144/rep1/t_fine_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T2576351232/H884998144/rep1/t_inizio_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T2898264064/H1127219200/rep1/campioni.tsv`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T2898264064/H1127219200/rep1/driver.out`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T2898264064/H1127219200/rep1/esito.txt`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T2898264064/H1127219200/rep1/gc_executor_21592.log.gz`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T2898264064/H1127219200/rep1/memory.stat.fine`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T2898264064/H1127219200/rep1/t_fine_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T2898264064/H1127219200/rep1/t_inizio_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T2898264064/H1502609408/rep1/campioni.tsv`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T2898264064/H1502609408/rep1/driver.out`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T2898264064/H1502609408/rep1/esito.txt`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T2898264064/H1502609408/rep1/gc_executor_19759.log.gz`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T2898264064/H1502609408/rep1/memory.stat.fine`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T2898264064/H1502609408/rep1/t_fine_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T2898264064/H1502609408/rep1/t_inizio_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T2898264064/H750780416/rep1/campioni.tsv`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T2898264064/H750780416/rep1/driver.out`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T2898264064/H750780416/rep1/esito.txt`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T2898264064/H750780416/rep1/gc_executor_23429.log.gz`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T2898264064/H750780416/rep1/memory.stat.fine`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T2898264064/H750780416/rep1/t_fine_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T2898264064/H750780416/rep1/t_inizio_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1368391680/rep1/campioni.tsv`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1368391680/rep1/driver.out`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1368391680/rep1/esito.txt`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1368391680/rep1/gc_executor_11003.log.gz`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1368391680/rep1/memory.stat.fine`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1368391680/rep1/t_fine_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1368391680/rep1/t_inizio_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1368391680/rep2/campioni.tsv`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1368391680/rep2/driver.out`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1368391680/rep2/esito.txt`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1368391680/rep2/gc_executor_12582.log.gz`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1368391680/rep2/memory.stat.fine`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1368391680/rep2/t_fine_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1368391680/rep2/t_inizio_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1368391680/rep3/campioni.tsv`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1368391680/rep3/driver.out`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1368391680/rep3/esito.txt`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1368391680/rep3/gc_executor_16138.log.gz`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1368391680/rep3/memory.stat.fine`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1368391680/rep3/t_fine_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1368391680/rep3/t_inizio_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1824522240/rep1/campioni.tsv`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1824522240/rep1/driver.out`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1824522240/rep1/esito.txt`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1824522240/rep1/gc_executor_9238.log.gz`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1824522240/rep1/memory.stat.fine`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1824522240/rep1/t_fine_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1824522240/rep1/t_inizio_esterno`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1824522240/rep2/campioni.tsv`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1824522240/rep2/driver.out`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1824522240/rep2/esito.txt`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1824522240/rep2/gc_executor_2759.log.gz`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1824522240/rep2/gc_executor_3719.log.gz`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1824522240/rep2/gc_executor_4224.log.gz`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1824522240/rep2/gc_executor_4615.log.gz`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1824522240/rep2/gc_executor_4901.log.gz`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1824522240/rep2/gc_executor_5304.log.gz`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1824522240/rep2/gc_executor_5643.log.gz`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1824522240/rep2/gc_executor_5958.log.gz`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1824522240/rep2/gc_executor_6435.log.gz`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1824522240/rep2/memory.stat.fine`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1824522240/rep2/t_fine_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1824522240/rep2/t_inizio_esterno`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1824522240/rep3/campioni.tsv`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1824522240/rep3/driver.out`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1824522240/rep3/esito.txt`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1824522240/rep3/gc_executor_12970.log.gz`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1824522240/rep3/gc_executor_14194.log.gz`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1824522240/rep3/gc_executor_14632.log.gz`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1824522240/rep3/gc_executor_15068.log.gz`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1824522240/rep3/gc_executor_15462.log.gz`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1824522240/rep3/gc_executor_15734.log.gz`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1824522240/rep3/gc_executor_16044.log.gz`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1824522240/rep3/gc_executor_16332.log.gz`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1824522240/rep3/gc_executor_16771.log.gz`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1824522240/rep3/memory.stat.fine`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1824522240/rep3/t_fine_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1824522240/rep3/t_inizio_esterno`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1825361101/rep1/campioni.tsv`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1825361101/rep1/driver.out`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1825361101/rep1/esito.txt`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1825361101/rep1/gc_executor_23086.log.gz`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1825361101/rep1/gc_executor_23944.log.gz`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1825361101/rep1/gc_executor_24403.log.gz`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1825361101/rep1/gc_executor_24983.log.gz`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1825361101/rep1/gc_executor_25317.log.gz`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1825361101/rep1/gc_executor_25720.log.gz`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1825361101/rep1/gc_executor_25943.log.gz`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1825361101/rep1/memory.stat.fine`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1825361101/rep1/t_fine_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H1825361101/rep1/t_inizio_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H912261120/rep1/campioni.tsv`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H912261120/rep1/driver.out`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H912261120/rep1/esito.txt`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H912261120/rep1/gc_executor_12727.log.gz`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H912261120/rep1/memory.stat.fine`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H912261120/rep1/t_fine_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3221225472/H912261120/rep1/t_inizio_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3623878656/H1113587712/rep1/campioni.tsv`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3623878656/H1113587712/rep1/driver.out`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3623878656/H1113587712/rep1/esito.txt`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T3623878656/H1113587712/rep1/gc_executor_6127.log.gz`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3623878656/H1113587712/rep1/memory.stat.fine`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3623878656/H1113587712/rep1/t_fine_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3623878656/H1113587712/rep1/t_inizio_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3623878656/H1670381568/rep1/campioni.tsv`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3623878656/H1670381568/rep1/driver.out`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3623878656/H1670381568/rep1/esito.txt`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T3623878656/H1670381568/rep1/gc_executor_828.log.gz`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3623878656/H1670381568/rep1/memory.stat.fine`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3623878656/H1670381568/rep1/t_fine_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3623878656/H1670381568/rep1/t_inizio_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3623878656/H1670381568/rep2/campioni.tsv`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3623878656/H1670381568/rep2/driver.out`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3623878656/H1670381568/rep2/esito.txt`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T3623878656/H1670381568/rep2/gc_executor_2525.log.gz`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3623878656/H1670381568/rep2/memory.stat.fine`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3623878656/H1670381568/rep2/t_fine_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3623878656/H1670381568/rep2/t_inizio_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3623878656/H1670381568/rep3/campioni.tsv`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3623878656/H1670381568/rep3/driver.out`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3623878656/H1670381568/rep3/esito.txt`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T3623878656/H1670381568/rep3/gc_executor_4335.log.gz`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3623878656/H1670381568/rep3/memory.stat.fine`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3623878656/H1670381568/rep3/t_fine_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3623878656/H1670381568/rep3/t_inizio_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3623878656/H2227175424/rep1/campioni.tsv`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3623878656/H2227175424/rep1/driver.out`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3623878656/H2227175424/rep1/esito.txt`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T3623878656/H2227175424/rep1/gc_executor_27875.log.gz`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3623878656/H2227175424/rep1/memory.stat.fine`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3623878656/H2227175424/rep1/t_fine_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3623878656/H2227175424/rep1/t_inizio_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3623878656/H2227175424/rep2/campioni.tsv`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3623878656/H2227175424/rep2/driver.out`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3623878656/H2227175424/rep2/esito.txt`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T3623878656/H2227175424/rep2/gc_executor_29598.log.gz`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3623878656/H2227175424/rep2/memory.stat.fine`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3623878656/H2227175424/rep2/t_fine_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3623878656/H2227175424/rep2/t_inizio_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3623878656/H2227175424/rep3/campioni.tsv`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3623878656/H2227175424/rep3/driver.out`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3623878656/H2227175424/rep3/esito.txt`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T3623878656/H2227175424/rep3/gc_executor_31454.log.gz`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3623878656/H2227175424/rep3/memory.stat.fine`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3623878656/H2227175424/rep3/t_fine_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T3623878656/H2227175424/rep3/t_inizio_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T4026531840/H1314914304/rep1/campioni.tsv`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T4026531840/H1314914304/rep1/driver.out`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T4026531840/H1314914304/rep1/esito.txt`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T4026531840/H1314914304/rep1/gc_executor_26019.log.gz`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T4026531840/H1314914304/rep1/memory.stat.fine`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T4026531840/H1314914304/rep1/t_fine_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T4026531840/H1314914304/rep1/t_inizio_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T4026531840/H1972371456/rep1/campioni.tsv`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T4026531840/H1972371456/rep1/driver.out`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T4026531840/H1972371456/rep1/esito.txt`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T4026531840/H1972371456/rep1/gc_executor_24233.log.gz`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T4026531840/H1972371456/rep1/memory.stat.fine`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T4026531840/H1972371456/rep1/t_fine_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T4026531840/H1972371456/rep1/t_inizio_esterno`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T4026531840/H2629828608/rep1/campioni.tsv`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T4026531840/H2629828608/rep1/driver.out`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T4026531840/H2629828608/rep1/esito.txt`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T4026531840/H2629828608/rep1/gc_executor_19197.log.gz`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T4026531840/H2629828608/rep1/gc_executor_20265.log.gz`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T4026531840/H2629828608/rep1/gc_executor_20755.log.gz`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T4026531840/H2629828608/rep1/gc_executor_21374.log.gz`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T4026531840/H2629828608/rep1/gc_executor_21896.log.gz`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T4026531840/H2629828608/rep1/gc_executor_22327.log.gz`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T4026531840/H2629828608/rep1/gc_executor_22736.log.gz`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T4026531840/H2629828608/rep1/gc_executor_23146.log.gz`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T4026531840/H2629828608/rep1/gc_executor_23592.log.gz`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T4026531840/H2629828608/rep1/memory.stat.fine`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T4026531840/H2629828608/rep1/t_fine_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T4026531840/H2629828608/rep1/t_inizio_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T4831838208/H1717567488/rep1/campioni.tsv`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T4831838208/H1717567488/rep1/driver.out`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T4831838208/H1717567488/rep1/esito.txt`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T4831838208/H1717567488/rep1/gc_executor_23162.log.gz`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T4831838208/H1717567488/rep1/memory.stat.fine`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T4831838208/H1717567488/rep1/t_fine_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T4831838208/H1717567488/rep1/t_inizio_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T4831838208/H2576351232/rep1/campioni.tsv`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T4831838208/H2576351232/rep1/driver.out`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T4831838208/H2576351232/rep1/esito.txt`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T4831838208/H2576351232/rep1/gc_executor_21463.log.gz`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T4831838208/H2576351232/rep1/memory.stat.fine`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T4831838208/H2576351232/rep1/t_fine_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T4831838208/H2576351232/rep1/t_inizio_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T4831838208/H2576351232/rep2/campioni.tsv`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T4831838208/H2576351232/rep2/driver.out`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T4831838208/H2576351232/rep2/esito.txt`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T4831838208/H2576351232/rep2/gc_executor_1048.log.gz`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T4831838208/H2576351232/rep2/memory.stat.fine`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T4831838208/H2576351232/rep2/t_fine_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T4831838208/H2576351232/rep2/t_inizio_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T4831838208/H2576351232/rep3/campioni.tsv`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T4831838208/H2576351232/rep3/driver.out`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T4831838208/H2576351232/rep3/esito.txt`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T4831838208/H2576351232/rep3/gc_executor_11245.log.gz`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T4831838208/H2576351232/rep3/memory.stat.fine`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T4831838208/H2576351232/rep3/t_fine_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T4831838208/H2576351232/rep3/t_inizio_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T4831838208/H3435134976/rep1/campioni.tsv`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T4831838208/H3435134976/rep1/driver.out`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T4831838208/H3435134976/rep1/esito.txt`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T4831838208/H3435134976/rep1/gc_executor_19803.log.gz`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T4831838208/H3435134976/rep1/memory.stat.fine`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T4831838208/H3435134976/rep1/t_fine_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T4831838208/H3435134976/rep1/t_inizio_esterno`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T4831838208/H3435134976/rep2/campioni.tsv`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T4831838208/H3435134976/rep2/driver.out`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T4831838208/H3435134976/rep2/esito.txt`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T4831838208/H3435134976/rep2/gc_executor_30851.log.gz`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T4831838208/H3435134976/rep2/gc_executor_31954.log.gz`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T4831838208/H3435134976/rep2/memory.stat.fine`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T4831838208/H3435134976/rep2/t_fine_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T4831838208/H3435134976/rep2/t_inizio_esterno`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T4831838208/H3435134976/rep3/campioni.tsv`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T4831838208/H3435134976/rep3/driver.out`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T4831838208/H3435134976/rep3/esito.txt`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T4831838208/H3435134976/rep3/gc_executor_8709.log.gz`
- DATI `lab/exp19-teraheap/risultati/campagna/B/T4831838208/H3435134976/rep3/gc_executor_9800.log.gz`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T4831838208/H3435134976/rep3/memory.stat.fine`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T4831838208/H3435134976/rep3/t_fine_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/B/T4831838208/H3435134976/rep3/t_inizio_esterno`
- DATI `lab/exp19-teraheap/risultati/campagna/C/T2576351232/H413138944/rep1/campioni.tsv`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T2576351232/H413138944/rep1/driver.out`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T2576351232/H413138944/rep1/esito.txt`
- DATI `lab/exp19-teraheap/risultati/campagna/C/T2576351232/H413138944/rep1/gc_executor_5399.log.gz`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T2576351232/H413138944/rep1/memory.stat.fine`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T2576351232/H413138944/rep1/t_fine_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T2576351232/H413138944/rep1/t_inizio_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T2576351232/H590348288/rep1/campioni.tsv`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T2576351232/H590348288/rep1/driver.out`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T2576351232/H590348288/rep1/esito.txt`
- DATI `lab/exp19-teraheap/risultati/campagna/C/T2576351232/H590348288/rep1/gc_executor_3543.log.gz`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T2576351232/H590348288/rep1/memory.stat.fine`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T2576351232/H590348288/rep1/t_fine_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T2576351232/H590348288/rep1/t_inizio_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T2576351232/H767557632/rep1/campioni.tsv`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T2576351232/H767557632/rep1/driver.out`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T2576351232/H767557632/rep1/esito.txt`
- DATI `lab/exp19-teraheap/risultati/campagna/C/T2576351232/H767557632/rep1/gc_executor_7358.log.gz`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T2576351232/H767557632/rep1/memory.stat.fine`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T2576351232/H767557632/rep1/t_fine_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T2576351232/H767557632/rep1/t_inizio_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T2898264064/H525336576/rep1/campioni.tsv`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T2898264064/H525336576/rep1/driver.out`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T2898264064/H525336576/rep1/esito.txt`
- DATI `lab/exp19-teraheap/risultati/campagna/C/T2898264064/H525336576/rep1/gc_executor_27155.log.gz`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T2898264064/H525336576/rep1/memory.stat.fine`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T2898264064/H525336576/rep1/t_fine_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T2898264064/H525336576/rep1/t_inizio_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T2898264064/H750780416/rep1/campioni.tsv`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T2898264064/H750780416/rep1/driver.out`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T2898264064/H750780416/rep1/esito.txt`
- DATI `lab/exp19-teraheap/risultati/campagna/C/T2898264064/H750780416/rep1/gc_executor_25347.log.gz`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T2898264064/H750780416/rep1/memory.stat.fine`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T2898264064/H750780416/rep1/t_fine_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T2898264064/H750780416/rep1/t_inizio_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T2898264064/H976224256/rep1/campioni.tsv`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T2898264064/H976224256/rep1/driver.out`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T2898264064/H976224256/rep1/esito.txt`
- DATI `lab/exp19-teraheap/risultati/campagna/C/T2898264064/H976224256/rep1/gc_executor_29018.log.gz`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T2898264064/H976224256/rep1/memory.stat.fine`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T2898264064/H976224256/rep1/t_fine_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T2898264064/H976224256/rep1/t_inizio_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T3221225472/H1185939456/rep1/campioni.tsv`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T3221225472/H1185939456/rep1/driver.out`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T3221225472/H1185939456/rep1/esito.txt`
- DATI `lab/exp19-teraheap/risultati/campagna/C/T3221225472/H1185939456/rep1/gc_executor_18108.log.gz`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T3221225472/H1185939456/rep1/memory.stat.fine`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T3221225472/H1185939456/rep1/t_fine_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T3221225472/H1185939456/rep1/t_inizio_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T3221225472/H1185939456/rep2/campioni.tsv`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T3221225472/H1185939456/rep2/driver.out`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T3221225472/H1185939456/rep2/esito.txt`
- DATI `lab/exp19-teraheap/risultati/campagna/C/T3221225472/H1185939456/rep2/gc_executor_7068.log.gz`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T3221225472/H1185939456/rep2/memory.stat.fine`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T3221225472/H1185939456/rep2/t_fine_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T3221225472/H1185939456/rep2/t_inizio_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T3221225472/H1185939456/rep3/campioni.tsv`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T3221225472/H1185939456/rep3/driver.out`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T3221225472/H1185939456/rep3/esito.txt`
- DATI `lab/exp19-teraheap/risultati/campagna/C/T3221225472/H1185939456/rep3/gc_executor_17433.log.gz`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T3221225472/H1185939456/rep3/memory.stat.fine`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T3221225472/H1185939456/rep3/t_fine_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T3221225472/H1185939456/rep3/t_inizio_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T3221225472/H638582784/rep1/campioni.tsv`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T3221225472/H638582784/rep1/driver.out`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T3221225472/H638582784/rep1/esito.txt`
- DATI `lab/exp19-teraheap/risultati/campagna/C/T3221225472/H638582784/rep1/gc_executor_16326.log.gz`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T3221225472/H638582784/rep1/memory.stat.fine`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T3221225472/H638582784/rep1/t_fine_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T3221225472/H638582784/rep1/t_inizio_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T3221225472/H912261120/rep1/campioni.tsv`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T3221225472/H912261120/rep1/driver.out`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T3221225472/H912261120/rep1/esito.txt`
- DATI `lab/exp19-teraheap/risultati/campagna/C/T3221225472/H912261120/rep1/gc_executor_14615.log.gz`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T3221225472/H912261120/rep1/memory.stat.fine`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T3221225472/H912261120/rep1/t_fine_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T3221225472/H912261120/rep1/t_inizio_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T3221225472/H912261120/rep2/campioni.tsv`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T3221225472/H912261120/rep2/driver.out`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T3221225472/H912261120/rep2/esito.txt`
- DATI `lab/exp19-teraheap/risultati/campagna/C/T3221225472/H912261120/rep2/gc_executor_14341.log.gz`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T3221225472/H912261120/rep2/memory.stat.fine`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T3221225472/H912261120/rep2/t_fine_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T3221225472/H912261120/rep2/t_inizio_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T3221225472/H912261120/rep3/campioni.tsv`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T3221225472/H912261120/rep3/driver.out`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T3221225472/H912261120/rep3/esito.txt`
- DATI `lab/exp19-teraheap/risultati/campagna/C/T3221225472/H912261120/rep3/gc_executor_17959.log.gz`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T3221225472/H912261120/rep3/memory.stat.fine`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T3221225472/H912261120/rep3/t_fine_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T3221225472/H912261120/rep3/t_inizio_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T3221225472/H912680550_nonpartito/rep1/NOTA.txt`
- DATI `lab/exp19-teraheap/risultati/campagna/C/T3221225472/H912680550_nonpartito/rep1/campioni.tsv`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T3221225472/H912680550_nonpartito/rep1/driver.out`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T3221225472/H912680550_nonpartito/rep1/esito.txt`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T3221225472/H912680550_nonpartito/rep1/memory.stat.fine`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T3221225472/H912680550_nonpartito/rep1/t_fine_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T3221225472/H912680550_nonpartito/rep1/t_inizio_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T4831838208/H1201668096/rep1/campioni.tsv`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T4831838208/H1201668096/rep1/driver.out`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T4831838208/H1201668096/rep1/esito.txt`
- DATI `lab/exp19-teraheap/risultati/campagna/C/T4831838208/H1201668096/rep1/gc_executor_26655.log.gz`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T4831838208/H1201668096/rep1/memory.stat.fine`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T4831838208/H1201668096/rep1/t_fine_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T4831838208/H1201668096/rep1/t_inizio_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T4831838208/H1717567488/rep1/campioni.tsv`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T4831838208/H1717567488/rep1/driver.out`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T4831838208/H1717567488/rep1/esito.txt`
- DATI `lab/exp19-teraheap/risultati/campagna/C/T4831838208/H1717567488/rep1/gc_executor_24936.log.gz`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T4831838208/H1717567488/rep1/memory.stat.fine`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T4831838208/H1717567488/rep1/t_fine_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T4831838208/H1717567488/rep1/t_inizio_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T4831838208/H2232418304/rep1/campioni.tsv`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T4831838208/H2232418304/rep1/driver.out`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T4831838208/H2232418304/rep1/esito.txt`
- DATI `lab/exp19-teraheap/risultati/campagna/C/T4831838208/H2232418304/rep1/gc_executor_28406.log.gz`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T4831838208/H2232418304/rep1/memory.stat.fine`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T4831838208/H2232418304/rep1/t_fine_esterno`
- LEGGI `lab/exp19-teraheap/risultati/campagna/C/T4831838208/H2232418304/rep1/t_inizio_esterno`

Campioni.tsv CATALOGATI (DATI) letti con programma (durata, picchi): B/T3221225472/H1824522240/rep2 142 righe, 152 s, usage max 3072 MiB, 9 executor; rep3 140 righe, 150 s, 9 executor; B/T3221225472/H1825361101/rep1 118 righe, 125 s, 7 executor; B/T4026531840/H2629828608/rep1 167 righe, 181 s, usage max 3840 MiB, 9 executor; B/T4831838208/H3435134976/rep2 79 righe, 84 s, 2 executor; rep3 77 righe, 82 s, 2 executor; C/T2576351232/H413138944/rep1 57 righe, 59 s, usage max 2457 MiB, dirty max 628 MiB, H2 max 508 MiB, 1 executor; C/T3221225472/H912680550_nonpartito/rep1 295 righe, 301 s, usage max 1437 MiB, H2 0, 59 PID di executor diversi visti (executor che morivano subito).

Conteggio: 356 file LEGGI letti per intero su 356; 95 file DATI catalogati su 95; non letti: nessuno. Nota onesta: i 48 campioni.tsv LEGGI li ho letti riga per riga ma convertiti in MiB e secondi relativi (non i byte originali); per alcuni giri B ho guardato le colonne meminfo e Rss H2 in un passaggio separato (Rss H2 di A/A1/B controllato con programma: sempre 0). I 56 memory.stat.fine: righe base lette per tutti, righe total_* lette per circa i primi 33 (fino a B/T4831838208/H1717567488) e per gli altri controllate con programma (uguali alle righe base).

## Altre voci sull'idea Java (spostate qui il 23/12/2026 da `04-memo-c.md` e `17-calc1.md`)

### `docs/memos/java-12-domande-14-12.md` (287 righe) — LETTO TUTTO
- Cosa contiene: l'idea Java (fenvix-java: OpenJDK modificata che tiene gli oggetti freddi fuori dal lavoro del GC, così
  Linux li comprime o li sposta su NVMe) alle 12 domande, con gstack `/office-hours` (lavoro autonomo autorizzato da
  Mirko con "avvia") e 5 giri di revisore esterno. Solo ricerca, niente esperimenti. Concorrenti (Azul, Oracle,
  OpenJDK, rightsizing K8s, MEXT/VMware/TMO, Hitachi uCosminexus, ricerca TeraHeap/Clove/FlexHeap), mercato, prova
  più piccola, coerenza con il passato.
- Decisioni con data (14/12/2026, Claude, "mia responsabilità"): verdetto "Va avanti, ma con l'angolo cambiato": NameNode
  non è un mercato ma solo banco di prova; angolo giusto Spark con cache nell'heap su server propri/hosting (cache Java
  tipo Ehcache vengono dopo). Prova successiva: prova TeraHeap del giro W1 a 0 €, serve sì di Mirko. Nota: il CLAUDE.md
  del ramo `claude/agenti` dice "Idea attiva: agenti AI"; il memo non cambia l'idea attiva (decide Mirko). Registro notte
  14/12: Mirko ha detto "Java non serve", la prova TeraHeap resta ferma.
- Numeri: NameNode LinkedIn 380 GB di heap per 1,1 miliardi di oggetti; cluster 3 volumi, 1,6 miliardi di oggetti
  (RIPORTATO, J15). Valore RAM liberabile su tutte le NameNode (12 nodi, caso generoso) 6-22 mila $/anno, nostra quota
  1.900-6.500 $/anno; anche raddoppiando la quota fredda sotto 13 mila $ (12.981 e 8.703) (STIMATO, `J_namenode_valore.*`).
  Modo 1: ~2,8 TB × 21,3% = 596 GB; modo 2: 55,8 B × 8,1 miliardi = 421 GiB (STIMATO; 55,8 B MISURATO in exp2b).
  TeraHeap 1,3-4,6× meno DRAM, +21-48% più veloce di G1 a pari DRAM, fino a 73% più veloce di Spark con cache su disco
  (RIPORTATO, W4002). Spark (MISURATO, `lab/exp3-spark`): off-heap −45% RAM su RDD (−43% DataFrame) ma query 2,1-2,4×
  più lente e ~2,8× CPU; nostro −24% RDD, −10% DataFrame (stima/calcolo); SoftMaxHeapSize −25% RSS senza rallentare
  (0,094 s vs 0,103 s); prodotto + SoftMax −48% (STIMATO); 23,7-26,3% RSS liberabile con RDD letti al 10%. Azul 58,5 M$
  /anno (stima GetLatka, non verificata); Ausgrid licenze −80% (DICHIARATO). Oracle listino −94% sotto 3.000 dipendenti
  (RIPORTATO). Compact Object Headers −22% heap SPECjbb (RIPORTATO). G1 restituzione a tempo −15-45% (RIPORTATO). RAM
  45-48% del prezzo istanza cloud (STIMATO, W1). Per 1 TB di RAM executor: on-prem 3,4-22,1 mila $ una tantum, cloud
  2,5-17,7 mila $/anno, nostra quota 30% 0,8-5,3 mila $/anno (STIMATO, riduzione DRAM ipotesi 17-50%). OVH +28-87%,
  Hetzner AX102 +149% (RIPORTATO, "prima" da aggregatore). MEXT 3,99 $/GB/anno (una fonte, non verificato). Databricks
  7 mld $ ricavi annualizzati, >1.000 clienti sopra 1 M$ (DICHIARATO). JEP 546 in JDK 28, uscita 9/3/2027. Tempo
  prototipo 3-6 mesi, produzione 12+ mesi (STIMATO, non verificato). Revisione: 0/1/4/3, 0/0/5/4, 0/0/2/1, 0/0/1/2,
  0/0/0/2; ultimo pulito.
- Domande aperte: ricavi di Azul; prezzo MEXT; quanta parte dei job Spark tiene oggetti nell'heap; tempo/costo per
  costruire la JVM; se un cliente paga; se TeraHeap con metà DRAM batte G1 (prova proposta); che il prodotto non
  rallenti; nessuna misura pubblica della quota fredda di una NameNode.
- Collegamenti: `idee-stile-olix.md`, `confronto-java-pagine.md` (ramo memo-e-laboratorio), `W1-shock-ram.md` (ramo
  `claude/festive-planck-nqs3n9`), `lab/exp1-pageout/RISULTATI.md`, `lab/exp2b-namenode-20/`, `lab/exp3-spark/README.md`,
  calcoli `J_namenode_valore.*`, `W1_risparmio_A_v2.*`, fonti J01-J23, W4002, W1032, W1049, W4022, W4023, W4010,
  W1027, W1029, W1019, U1001, RB001, RB003, RB004, D042, D043.

### `docs/memos/java-red-flag-14-12.md` (166 righe) — LETTO TUTTO
- Cosa contiene: seguito del memo java-12-domande: "nessuno lo vende" è un red flag? Passo autorizzato da Mirko
  ("avvia", 14/12 15:59), solo verifiche su carta, non la prova TeraHeap. (a) incassi di chi vende JVM migliori,
  (b) perché nessuno ha fatto un prodotto da TeraHeap, (c) quota di Spark dove la JVM non si cambia; 4 giri di revisore.
- Decisioni con data (14/12/2026, Claude): "No, il red flag non uccide l'idea": il bisogno (meno RAM su Java) si vende
  già (Azul Prime, Terracotta, Hitachi, ScaleOps/CloudBolt), è vuoto solo il metodo. Azul diventa concorrente diretto da
  battere sui GB; la prova TeraHeap deve confrontarsi anche con Azul Prime; resta ferma fino a un nuovo sì di Mirko.
  Riga di vendita ristretta a chi "può scegliere la JVM" (EMR, Kubernetes, server propri/hosting).
- Numeri: Azul Prime "−20% e oltre di costo cloud" (DICHIARATO, K02); con ActiveViam "−50% di costo" (DICHIARATO, J01);
  azionisti Azul ~340 M$ nel 2020 (RIPORTATO, K01); Thoma Bravo maggioranza dic. 2025 (RIPORTATO); stima 58,5 M$/anno
  non verificata; Terracotta 55 dipendenti nel 2011, "oltre 100 GB" (RIPORTATO). OVH DDR5 "sei volte" (DICHIARATO);
  TrendForce +58-63% 2Q26, +13-18% 3Q26 (RIPORTATO, previsioni). Quota Databricks tra le aziende con Spark: modo 1
  49-62%, modo 2 62-77% (STIMATO, `J_spark_gestito.py/.awk`); fuori Databricks 12-21 mila organizzazioni (modo 1) o
  ~18 mila domini (modo 2). Shock DDR5 da settembre 2025 (RIPORTATO, W4008). Revisione: 0/2/1/1, 0/1/3/3, 0/0/2/3,
  0/0/0/0.
- Domande aperte: ricavi veri di Azul; se una JVM modificata funziona in container Databricks o immagine EMR Serverless;
  quanto riduce Azul su carichi con molti oggetti freddi; quota Databricks su serverless/ML/Graviton; perché i
  ricercatori TeraHeap non hanno fondato un'azienda; quota di RAM (non di aziende) fuori da Databricks.
- Collegamenti: `java-12-domande-14-12.md`, `idee-stile-olix.md` (r.304), `Q5-spark-spesa.md`, `W1-shock-ram.md`, calcoli
  `J_spark_gestito.*`, fonti K01-K16, J01, J08, J13, J22, W4002, W4008, W1030, W1019, U1001, U1002, D042, D043.

### `docs/ricerca-idee/calcoli/J_namenode_valore.awk` (21 righe) — LETTO TUTTO
- Cosa contiene: secondo modo per il valore della RAM liberata dalla JVM modificata sulle NameNode Hadoop (idea Java attiva). Indipendente nei prezzi e nel peso per oggetto, NON nella misura dei byte freddi. Usa la nostra misura di laboratorio (lab/exp2b-namenode-20, ramo memo-e-laboratorio, caso Yahoo 8M file): 1.121.310.856 byte freddi su 8 M file + 12 M blocchi + ~84.000 cartelle (IPOTESI).
- Decisioni con data: nessuna; 2026-12-14.
- Numeri: 1.121.310.856 byte freddi (MISURATO, lab); 55,8 byte liberabili per oggetto (MISURATO/STIMATO); oggetti contati 8,1e9 (STIMATO: 1,6e9 x 3 + 1,1e9 x 3, observer IPOTESI); 421 GiB liberabili; prezzi AWS on-demand 2,74-2,87 e riservata 1,23-1,32 $/GiB-mese (DICHIARATO, da W1_valore_gb_v2.out).
- Domande aperte: numero di observer non noto.
- Collegamenti: J15 (LinkedIn), W1_valore_gb_v2.out (altro ramo), lab/exp2b-namenode-20 README.

### `docs/ricerca-idee/calcoli/J_namenode_valore.out` (4 righe) — LETTO TUTTO
- Cosa contiene: uscita del modo 1: valore massimo ("caso generoso") della RAM liberabile su tutte le NameNode del cluster Hadoop più grande pubblicato (LinkedIn fine 2020).
- Decisioni con data: nessuna; 2026-12-14.
- Numeri (STIMATO): heap totale 2.798 GB, liberabili 596 GB; acquisto una tantum 11.801-25.748 $; noleggio 14.602-21.635 $/anno; nostra quota 30% 4.381-6.491 $/anno; con quota fredda raddoppiata max 12.981 $/anno.
- Domande aperte: valore molto piccolo anche sul cluster più grande del mondo pubblicato.
- Collegamenti: J_namenode_valore.py.

### `docs/ricerca-idee/calcoli/J_namenode_valore.py` (16 righe) — LETTO TUTTO
- Cosa contiene: "Cosa si conta": valore in $ della RAM che la JVM modificata libererebbe su TUTTE le NameNode di LinkedIn; "caso generoso, per vedere il massimo".
- Decisioni con data: nel file nessuna; dai messaggi di commit del 2026-12-14: dopo il giro 1 del revisore esterno il calcolo passa a "NameNode su tutto il cluster" e viene aggiunto il secondo modo "con prezzi indipendenti" (il .awk); dopo il giro 4 "raddoppio della quota nei programmi" (riga "quota fredda raddoppiata"). Chi ha deciso: revisore esterno chiede, Claude corregge.
- Numeri: heap 380 GB per 1,1e9 oggetti, cluster 1,6e9 oggetti in 3 volumi, satellite della stessa dimensione (RIPORTATO, J15 r.28/42/66); 3 nodi per volume (IPOTESI); quota liberabile 21,3% (MISURATO, lab/exp2b caso Yahoo, applicata all'heap come approssimazione); noleggio Hetzner 24,5-36,3 $/GB-anno, acquisto 19,8-43,2 $/GB (STIMATO, W1_valore_gb_v2.out ramo festive).
- Domande aperte: observer per volume non dichiarati da LinkedIn.
- Collegamenti: J15, lab/exp2b, W1_valore_gb_v2.out.

### `docs/ricerca-idee/calcoli/J_namenode_valore_awk.out` (5 righe) — LETTO TUTTO
- Cosa contiene: uscita del modo 2.
- Decisioni con data: nessuna; 2026-12-14.
- Numeri (STIMATO): 55,8 byte per oggetto; 8,10e9 oggetti; 421 GiB liberabili (contro 596 GB del modo 1); AWS on-demand 13.848-14.505 $/anno; riservata 6.217-6.671 $/anno; nostra quota 30% 1.865-4.352 $/anno; raddoppiata max 8.703 $/anno.
- Domande aperte: i due modi danno lo stesso ordine di grandezza (migliaia di $/anno), non lo stesso numero.
- Collegamenti: J_namenode_valore.awk.

### `docs/ricerca-idee/calcoli/J_spark_gestito.awk` (9 righe) — LETTO TUTTO
- Cosa contiene: secondo modo, nessun ingresso in comune: classifica "Big Data Analytics" di 6sense (K13): Databricks 30.374 domini, Azure Databricks 29.711, Hadoop 12.174, Spark SQL 6.155.
- Decisioni con data: nessuna; 2026-12-14.
- Numeri: domini (RIPORTATO, 6sense); limiti: domini non RAM, sovrapposti.
- Domande aperte: nessuna.
- Collegamenti: K13.

### `docs/ricerca-idee/calcoli/J_spark_gestito.out` (2 righe) — LETTO TUTTO
- Cosa contiene: uscita modo 1: quota Databricks fra le organizzazioni Spark.
- Decisioni con data: nessuna; 2026-12-14.
- Numeri (STIMATO): Databricks 49-62% del totale contato; fuori da Databricks 12.392-21.138 organizzazioni (con doppioni).
- Domande aperte: unità diverse e sovrapposte, "solo un ordine di grandezza".
- Collegamenti: J_spark_gestito.py.

### `docs/ricerca-idee/calcoli/J_spark_gestito.py` (11 righe) — LETTO TUTTO
- Cosa contiene: quale parte di chi usa Spark sta su Databricks (dove cambiare la JVM è più difficile: solo con container personalizzati, non su serverless/ML/Graviton) e quale su piattaforme dove la JVM si cambia (EMR via JAVA_HOME, Dataproc, Cloudera/Kubernetes).
- Decisioni con data: nessuna; 2026-12-14.
- Numeri: Databricks >20.000 organizzazioni (DICHIARATO, Q5024); EMR 3.525-9.813, Dataproc 190-2.648, Cloudera 8.677 domini (RIPORTATO, Enlyft/Sumble/6sense).
- Domande aperte: sovrapposizioni.
- Collegamenti: Q5-spark-spesa.md (ramo festive-planck-nqs3n9, r.101-108), Q5024.

### `docs/ricerca-idee/calcoli/J_spark_gestito_awk.out` (2 righe) — LETTO TUTTO
- Cosa contiene: uscita modo 2.
- Decisioni con data: nessuna; 2026-12-14.
- Numeri (STIMATO): quota Databricks 62-77%; 18.329 domini Hadoop + Spark SQL fuori da Databricks.
- Domande aperte: nessuna.
- Collegamenti: J_spark_gestito.awk.

## Fonti web dell'idea Java (spostate qui il 23/12/2026 da `fonti-agenti.md`)

- `docs/ricerca-idee/fonti/D042-scaleops-java.txt` | 6985 B | 194 righe | https://scaleops.com/blog/introducing-java-resource-management/ | 2026-12-13 19:09 UTC | Smarter JVM Resource Management on Kubernetes / ScaleOps | citato da: docs/memos/copia-prodotto-angolo-14-12.md, docs/memos/java-12-domande-14-12.md, docs/memos/java-red-flag-14-12.md, docs/memos/piattaforma-costi-alla-bumble.md (+4)
- `docs/ricerca-idee/fonti/D043-stormforge-java.txt` | 6279 B | 212 righe | https://www.cloudbolt.io/solution-guides/java-heap-optimization/ | 2026-12-13 19:09 UTC | Java Heap Optimization / CloudBolt | citato da: docs/memos/copia-prodotto-angolo-14-12.md, docs/memos/java-12-domande-14-12.md, docs/memos/java-red-flag-14-12.md, docs/ricerca-idee/temi/D-risparmio-percentuale.md (+2)
- `docs/ricerca-idee/fonti/java-12-domande/J01-azul-fy26.txt` | 8344 B | 78 righe | - | - | Azul Delivers Strong FY26 Momentum Fueled by Java Platform Innovation, Channel Expansion and a Growing Enterpr | citato da: docs/memos/java-12-domande-14-12.md, docs/memos/java-red-flag-14-12.md
- `docs/ricerca-idee/fonti/java-12-domande/J02-jep546.txt` | 4833 B | 119 righe | - | - | JEP 546 Lets ZGC Size its Own Heap in JDK 28, behind an Opt-In Flag - InfoQ | citato da: docs/memos/java-12-domande-14-12.md
- `docs/ricerca-idee/fonti/java-12-domande/J03-jep-g1-ahs.txt` | 13936 B | 241 righe | - | - | JEP draft: Automatic Heap Sizing for G1 | citato da: docs/memos/java-12-domande-14-12.md
- `docs/ricerca-idee/fonti/java-12-domande/J04-jep545.txt` | 7412 B | 161 righe | - | - | JEP 545 Moves ZGC Memory Preparation off the Startup Path in JDK 28 - InfoQ | citato da: docs/memos/java-12-domande-14-12.md
- `docs/ricerca-idee/fonti/java-12-domande/J05-g1-idle-uncommit.txt` | 10224 B | 292 righe | - | - | JEP draft: G1: Time-Based Heap Uncommit During Idle Periods | citato da: docs/memos/java-12-domande-14-12.md
- `docs/ricerca-idee/fonti/java-12-domande/J06-clove.txt` | 87421 B | 1753 righe | - | - | Clove: Object-Level CXL Memory Management in Managed Runtimes | citato da: docs/memos/java-12-domande-14-12.md
- `docs/ricerca-idee/fonti/java-12-domande/J08-infotech-oracle.txt` | 2169 B | 75 righe | - | - | Oracle Cut the Java Price and Sharpened the Audit in the Same Quarter / Infotech | citato da: docs/memos/java-12-domande-14-12.md, docs/memos/java-red-flag-14-12.md
- `docs/ricerca-idee/fonti/java-12-domande/J10-thoma-azul.txt` | 7054 B | 48 righe | - | - | Azul Announces Strategic Investment from Thoma Bravo / Thoma Bravo | citato da: docs/memos/java-12-domande-14-12.md
- `docs/ricerca-idee/fonti/java-12-domande/J11-itbrief-azul.txt` | 4843 B | 64 righe | - | - | Thoma Bravo backs Azul to accelerate global Java platform growth | citato da: docs/memos/java-12-domande-14-12.md
- `docs/ricerca-idee/fonti/java-12-domande/J13-latka-azul.txt` | 1802 B | 91 righe | - | - | Azul Revenue 2025: $58.5M Est. | citato da: docs/memos/java-12-domande-14-12.md, docs/memos/java-red-flag-14-12.md
- `docs/ricerca-idee/fonti/java-12-domande/J15-linkedin-exabyte.txt` | 36080 B | 230 righe | - | - | The exabyte club: LinkedIn’s journey of scaling the Hadoop Distributed File System | citato da: docs/memos/java-12-domande-14-12.md, docs/ricerca-idee/calcoli/J_namenode_valore.awk, docs/ricerca-idee/calcoli/J_namenode_valore.py
- `docs/ricerca-idee/fonti/java-12-domande/J16-cloudera-fy26.txt` | 6833 B | 74 righe | - | - | Cloudera rides hybrid AI surge with strong FY26 gains | citato da: docs/memos/java-12-domande-14-12.md
- `docs/ricerca-idee/fonti/java-12-domande/J19-obase.txt` | 93020 B | 3927 righe | - | - | OBASE: Object-Based Address-Space Engineering to Improve Memory Tiering | citato da: docs/memos/java-12-domande-14-12.md
- `docs/ricerca-idee/fonti/java-12-domande/J21-jep439.txt` | 28933 B | 373 righe | - | - | JEP 439: Generational ZGC | citato da: docs/memos/java-12-domande-14-12.md
- `docs/ricerca-idee/fonti/java-12-domande/J22-hitachi-HJ080201.txt` | 11819 B | 161 righe | - | - | 7.2.2 Mechanism of suppressing Full GC by using the Explicit Memory Management functionality : Expansion Guide | citato da: docs/memos/java-12-domande-14-12.md, docs/memos/java-red-flag-14-12.md
- `docs/ricerca-idee/fonti/java-12-domande/J22-hitachi-HJ080214.txt` | 7781 B | 111 righe | - | - | 7.6.5 Moving the objects from the Java heap to the Explicit memory block based on a reference relation : Expan | citato da: docs/memos/java-12-domande-14-12.md, docs/memos/java-red-flag-14-12.md
- `docs/ricerca-idee/fonti/java-12-domande/J23-ehcache-tiering.txt` | 15941 B | 416 righe | - | - | Ehcache Tiering Options | citato da: docs/memos/java-12-domande-14-12.md
- `docs/ricerca-idee/fonti/java-red-flag/K01-wiki-azul.txt` | 10519 B | 466 righe | - | - | Azul Systems - Wikipedia | citato da: docs/memos/java-red-flag-14-12.md
- `docs/ricerca-idee/fonti/java-red-flag/K02-aisoftware-azul.txt` | 19865 B | 161 righe | - | - | Azul - The AI & Software Report | citato da: docs/memos/java-red-flag-14-12.md
- `docs/ricerca-idee/fonti/java-red-flag/K03-azul-close-tb.txt` | 5939 B | 51 righe | - | - | Azul Closes Strategic Investment from Thoma Bravo - Azul / Better Java Performance, Superior Java Support | citato da: docs/memos/java-red-flag-14-12.md
- `docs/ricerca-idee/fonti/java-red-flag/K04-reg-sag-terracotta.txt` | 7966 B | 119 righe | - | - | Software AG chomps Terracotta | citato da: docs/memos/java-red-flag-14-12.md
- `docs/ricerca-idee/fonti/java-red-flag/K05-infoq-bigmemory.txt` | 6647 B | 94 righe | - | - | Terracotta's BigMemory Aiming to Eliminate Garbage Collection for Java Caches - InfoQ | citato da: docs/memos/java-red-flag-14-12.md
- `docs/ricerca-idee/fonti/java-red-flag/K06-emr-jvm.txt` | 11434 B | 395 righe | - | - | Configure applications to use a specific Java Virtual Machine - Amazon EMR | citato da: docs/memos/java-red-flag-14-12.md
- `docs/ricerca-idee/fonti/java-red-flag/K07-emr-serverless-java.txt` | 2667 B | 81 righe | - | - | Using Java 17 with Amazon EMR Serverless - Amazon EMR | citato da: docs/memos/java-red-flag-14-12.md
- `docs/ricerca-idee/fonti/java-red-flag/K10-kolokasis-cv.txt` | 10373 B | 374 righe | - | - | Iacovos G. Kolokasis | citato da: docs/memos/java-red-flag-14-12.md
- `docs/ricerca-idee/fonti/java-red-flag/K11-dbx-rt18.txt` | 108948 B | 6302 righe | - | - | Databricks Runtime 18.0 (EoS) / Databricks on AWS | citato da: docs/memos/java-red-flag-14-12.md
- `docs/ricerca-idee/fonti/java-red-flag/K12-dbx-custom-containers.txt` | 15672 B | 281 righe | - | - | --- | citato da: docs/memos/java-red-flag-14-12.md
- `docs/ricerca-idee/fonti/java-red-flag/K13-6sense-databricks.txt` | 7350 B | 340 righe | - | - | Databricks - Market Share, Competitor Insights in Big Data Analytics | citato da: docs/memos/java-red-flag-14-12.md, docs/ricerca-idee/calcoli/J_spark_gestito.awk
- `docs/ricerca-idee/fonti/java-red-flag/K14-6sense-azure-dbx.txt` | 7896 B | 340 righe | - | - | Azure Databricks - Market Share, Competitor Insights in Big Data Analytics | citato da: docs/memos/java-red-flag-14-12.md
- `docs/ricerca-idee/fonti/java-red-flag/K15-dbx-serverless-limits.txt` | 11234 B | 352 righe | - | - | Serverless compute limitations / Databricks on AWS | citato da: docs/memos/java-red-flag-14-12.md
- `docs/ricerca-idee/fonti/java-red-flag/K16-emr-serverless-custom-image.txt` | 10965 B | 371 righe | - | - | Customizing an EMR Serverless image - Amazon EMR | citato da: docs/memos/java-red-flag-14-12.md, lab/exp9-densita-vera/PIANO.md
