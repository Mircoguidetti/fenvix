# Prova 19 — TeraHeap contro il Java normale (G1), su Spark con metà della RAM: risultati

## Cosa ha verificato / cosa NON ha verificato
- **Verificato (misurato, 14/12/2026, questa macchina):** PageRank di Spark su un grafo da 100.000 nodi
  (177 MB di testo), Spark standalone con tutti i processi in un cgroup di memoria con tetto T. Tempo misurato nel
  programma; giro valido solo se stampa la somma dei ranghi (100000,000000, uguale nei 51 giri finiti). 56 giri (righe di `risultati/analisi_py.out`).
- **Risultato:** con **3,0 GiB** (metà dei 6 GiB di riferimento) TeraHeap fa il lavoro in **1,03 ×** il tempo del Java
  normale con tutta la RAM (3 giri su 3). Il Java normale (G1) con 3,0 GiB fa al meglio **1,13 ×**; il suo tetto più
  basso entro +10% fra quelli provati è **4,5 GiB** (1,04 ×). RAM minima entro +10%: G1 4,5 GiB, TeraHeap 3,0 GiB →
  **33% di RAM in meno**. Calcolo rifatto in due modi (Python e awk sui file grezzi): stesso risultato.
- **NON verificato / limiti (pesano sul numero):**
  - il rumore della macchina è grande quanto la soglia: 5 giri di A vanno da 27,2 a 31,2 s (max/min 1,149);
  - G1 a 3,375 GiB fa 1,104 × (3 giri): un soffio sopra la soglia. Se si contasse dentro, il risparmio di TeraHeap
    sarebbe 11% invece di 33%. Fra 3,0 e 3,375 GiB e fra 2,7 e 3,0 GiB non ho provato livelli;
  - G1 a 3,75 GiB ha **un solo giro** (1,139): il piano chiedeva 3 giri ai livelli intorno al confine. Con il rumore di
    A un giro solo non basta a dire che 3,75 è fuori; se fosse dentro, il risparmio sarebbe **20%**, proprio sulla soglia;
  - il piano chiedeva 5 ripetizioni se il rumore di A superava 1,05 (è 1,149): ne ho fatte 5 solo per A, 3 per B e C ai
    livelli che decidono. Meno di quanto chiedeva il piano;
  - dati piccoli (heap vivo ~1,2 GB), una macchina sola da 4 CPU, disco virtuale e non NVMe;
  - JVM di TeraHeap compilata con gcc 13 (gli autori chiedono ≤ 8.5) e allocatore con `MAX_PARTITIONS = 32` invece
    di 256 (necessario per un H2 da 16 GiB);
  - un solo carico (PageRank); la regressione logistica non è stata fatta;
  - confronto con Azul non fatto (Mirco ha detto no alla richiesta di prova);
  - nessuna revisione esterna sul codice degli script dopo il terzo giro (decisione di Mirco del 14/12, 17:17): un
    solo giro di revisore esterno su questo risultato.

## Passo 1 — test di TeraHeap con la JVM compilata con gcc 13 (14/12/2026)
Script: `passo1_test.sh` (opzioni come `teraheap/tests/run.sh`, `run_tests`; H2 da 16 GiB + 32 MiB in
`/home/user/lab-th/h2/`; allocatore ricompilato con `MAX_PARTITIONS = 32`). Dati: `risultati/passo1/`.
- Giro 1 (`riepilogo_giro1.tsv`): 16 test su 17 finiscono con codice 0. `ClassInstance` esce con
  `OutOfMemoryError: GC overhead limit exceeded` perché lo script gli dava 1 GB di H1 invece dei 2 GB degli autori
  (`tests/run.sh:254-255`); nel giro 1 anche `Array`, `MultiList`, `List_Large` avevano 2 GB invece di 1 GB (errore di
  copiatura, corretto nello script).
- `ClassInstance` rifatto con 2 GB (`riepilogo_classinstance.tsv`): codice 0.
- Uso dell'H2 (picco di `Rss` della mappatura del file H2 in `smaps`, campionato ogni 50 ms): > 0 in 10 test su 17
  nel giro 1, fino a 10.264.432 kB (`MultiHashMap`). Dei 7 con 0, 6 durano 0,1-0,2 s (troppo brevi per il
  campionamento: non provano né smentiscono l'uso dell'H2) e uno è `ClassInstance`, che nel codice sposta oggetti in H2
  (`tests/java/ClassInstance.java:29,32,39,50`): nel primo rifacimento con 2 GB (`riepilogo_classinstance.tsv`) il
  picco misurato è 0, nel giro 2 è 1.536 kB, quindi > 0: il campionamento ogni 50 ms può non vedere un uso piccolo.
- Giro 2 dopo la revisione del codice (`risultati/passo1/giro2/`): `Array`, `MultiList`, `List_Large` con 1 GB come
  gli autori e `ClassInstance` con 2 GB, ognuno in un cgroup suo con tetto 6 GiB: tutti codice 0, nessuna uccisione
  per memoria; H2 > 0 in `MultiList` (14.080 kB), `List_Large` (9.692 kB), `ClassInstance` (1.536 kB); `Array` 0
  (0,8 s).
- **Errore di procedura nel giro 1, da dichiarare:** i test del giro 1 giravano nel cgroup della sessione, senza un
  cgroup loro e senza il controllo dell'80%. `MultiHashMap` ha avuto 10.264.432 kB (9,8 GiB) di pagine H2 residenti:
  con l'uso della sessione in quel momento (non misurato; 2,4 GiB poco prima) il totale può aver superato l'80% del
  tetto (10,68 GiB). Non ci sono state uccisioni né errori, ma la regola non era rispettata. Corretto nello script
  (cgroup per test con tetto e controllo); `MultiHashMap` non è stato rifatto.
- I test controllano solo che il programma finisca senza errori (codice d'uscita), come fa `tests/run.sh`; non
  controllano i valori. Il controllo dei valori è nel passo 2 (stesso risultato di PageRank in A, A' e C).
**Esito:** la JVM compilata con gcc 13 passa i test degli autori e scrive davvero nell'H2. Si va al passo 2.

## Passo 2 — prova di fumo (grafo da 20.000 nodi, tetto 6 GiB)
A, A', B, C finiscono tutti con lo stesso risultato (somma 20000,000000, nodo 19993 con rango 108,745955). C ha
`UseParallelGC = true`, `EnableTeraHeap = true`, `MaxHeapSize` = H1 = 2 GiB e usa l'H2 (73.624 kB residenti).
Durante la prova di fumo ho trovato e corretto due errori degli script: (1) la pulizia non uccideva i processi
(`-s` sui file dei cgroup è sempre falso), quindi master e worker dei giri precedenti restavano vivi e un executor di C
partiva dal worker Zulu di A (errore `NoSuchMethodError h2TagAndMoveRoot`); corretto, e lo script ora si ferma se
trova master o worker già attivi; (2) i file Scala con lettere accentate non si leggevano (codifica): tolte. I giri
di fumo fatti prima della correzione (1) sono stati buttati.

## Passo 3 — scelta dei dati
- 300.000 nodi (579 MB): il Java normale con tutta la RAM (6 GiB) non finisce (executor uccisi dal tetto): scartato.
- 100.000 nodi (177 MB): A finisce in 26 s, nessun blocco tolto dalla cache ("Dropping block" 0 volte), picco
  5,23 GB. Scelto.
- O (memoria fuori heap di tutti i processi) = 1,3 GiB: picco rss del cgroup 4.970.029.056 B − heap impegnato
  3384 MiB (log del GC). L − O = 4,7 GiB, entro 10% di X = 4,5 GiB.
- **Differenza dal piano:** il piano chiedeva dati per cui la cache di B non entra a metà RAM. Con 100.000 nodi il
  lavoro sta in poca memoria (heap vivo ~1,2 GB) e il G1 a metà RAM finisce: la differenza si vede nel tempo e nel
  tetto minimo, non nel "finisce / non finisce".

## Misure (campagne 1-5, `risultati/campagna/`, log `risultati/campagna*.log`)
Tabella completa: `risultati/analisi_py.out` (Python) e `risultati/analisi_awk.out` (awk). Varianti principali
(rapporto = mediana / mediana di A, 28,782 s su 5 giri):

| Tetto | G1 (A/B): migliore variante | TeraHeap (C): migliore variante |
|---|---|---|
| 6,0 GiB | A, heap 4,5 GB: 1,000 (5/5) | A' (JVM TeraHeap, Parallel, spento): 0,989 (3/3) |
| 4,5 GiB | heap 2,58 GB: **1,041** (3/3) | H1 2,23 GB: 1,030 (1/1) |
| 3,75 GiB | heap 1,97 GB: 1,139 (1/1); heap 2,63 GB: non finisce | — |
| 3,375 GiB | heap 1,67 GB: 1,104 (3/3) | — |
| **3,0 GiB (metà)** | heap 1,37 GB: **1,128** (3/3); heap 1,82 GB: 3 giri su 4 uccisi (uno con heap 1,83 GB) | H1 1,19 GB: **1,030** (3/3) |
| 2,7 GiB | heap 1,13 GB: 1,221 (1/1) | H1 0,75 GB: 1,181 (1/1) |
| 2,4 GiB | heap 1,18 GB: 1,357 (1/1) | H1 0,77 GB: 1,230 (1/1) |

- TeraHeap a metà RAM usa davvero l'H2: 340-429 MiB residenti della mappatura H2 nei 3 giri.
- Sotto il minimo di G1, a pari RAM TeraHeap è sempre più veloce di G1 (3,0: 1,03 contro 1,13; 2,7: 1,18 contro 1,22;
  2,4: 1,23 contro 1,36).
- Giri falliti (tutti contati come "non finisce" per quella variante): G1 heap 1,82 GB a 3,0 GiB (3 su 4 uccisi, 7-8
  uccisioni per giro); G1 heap 2,63 GB a 3,75 GiB (1/1). Un giro C a 3,0 GiB della campagna 1 non partiva per un errore
  dello script (`-Xms` più grande di `-Xmx` arrotondato in MB), corretto: escluso come "nonpartito".
- I calcoli contano "ok" un giro che finisce anche se un executor è stato ucciso e rifatto (il piano li chiamava
  falliti): succede solo a G1 4,5 GiB con heap 3,44 GB, che resta comunque fuori (1,74 ×). Tutte le varianti entro
  +10% hanno zero uccisioni.
- Non ho classificato i giri G1 falliti per pagine sporche alte o basse come chiedeva il piano: non cambia il
  risultato, perché a ogni tetto dove una variante G1 fallisce un'altra finisce.
- Con heap troppo grandi rispetto al tetto G1 viene ucciso (G1 4,5 GiB con heap 3,44 GB: un executor ucciso in 2 giri su 3, 1,74 ×).

## Esito con la regola fissata prima del numero (coordinatore, 14/12, vista da Mirco)
"Java vive se TeraHeap, con metà della RAM, resta entro il 10% del tempo del Java normale": **sì, 1,03 × (3 giri su
3)**. Risparmio di RAM rispetto al Java normale entro +10%: **33%** sui livelli provati (G1 4,5 GiB, TeraHeap 3,0 GiB),
sopra la soglia del 20%. Il punto debole: G1 a 3,75 GiB (1 giro, 1,139 ×) e a 3,375 GiB (3 giri, 1,104 ×) è vicino
al limite; se uno dei due fosse dentro, il risparmio sarebbe 20% o 11%. Con il rumore di questa macchina (max/min di A 1,149) il numero va confermato su dati più grandi
e su una macchina più stabile prima di usarlo con un cliente.

## Revisione
Mirco (14/12, 17:17) ha deciso un solo giro di revisore esterno sul risultato finale. Revisore esterno (un'altra
istanza di Claude, solo file e domanda): ha rieseguito i due calcoli (uscita identica), controllato i 51 giri finiti,
i flag della JVM nei giri C e il GC usato in ogni giro. Nessun numero contraddice i dati. Rilievi: 0 critici, 0 alti,
2 medi (G1 a 3,75 GiB con un giro solo; 3 ripetizioni invece di 5), 3 bassi (giri "ok" con uccisioni, giri falliti non
classificati, conteggio incoerente a 3,0 GiB). **Verdetto: pulito.** I 5 rilievi sono scritti sopra; le correzioni sono
solo di testo e, per la decisione di Mirco, non ripassano dal revisore.
