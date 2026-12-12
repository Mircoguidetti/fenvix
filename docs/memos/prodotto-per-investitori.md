# Una JVM che separa i dati caldi da quelli freddi
### Spiegazione del prodotto per investitori — versione 4, 12 dicembre 2026. Stato: pre-prodotto, nessuna riga del prodotto scritta; misure su programmi veri (NameNode di HDFS, Spark)

Ogni numero è marcato: **[misurato]** = misurato da noi in laboratorio; **[verificato]** = fonte pubblica citata; **[codice]** = letto nel codice sorgente; **[stima]** = ipotesi nostra; **[non verificato]** = da controllare.

## Prima di tutto: i nostri errori

Dopo la versione 2 abbiamo trovato due errori nelle nostre prove di laboratorio. Il revisore non li aveva segnalati.

1. **Dati di prova troppo facili da comprimere.** I record del servizio di prova erano quasi tutti zeri: solo il primo byte era diverso. zram li comprimeva molto più dei dati veri.
2. **Memoria di zram non conteggiata.** Il limite di RAM delle prove (cgroup v1) non includeva la memoria usata da zram per tenere i dati compressi. La "RAM al 70%" era quindi un po' più del 70%.

**Conseguenza:** il risparmio di memoria e i tempi di rilettura dei dati freddi (30-60 µs) misurati finora sono **ottimistici**. Le prove si rifanno con dati realistici e misurando la RAM fisica netta, zram compresa, prima del primo traguardo. I risultati sotto restano solo come prova del meccanismo, non come misura del risparmio.

## Cosa è cambiato dalla versione 3

- **Misurato il traguardo chiesto dal revisore (20% di DRAM fisica netta).** Abbiamo usato la NameNode vera di Hadoop 3.5.0 e un executor Spark 4.3.0, con i byte freddi presi dalla memoria viva. Risultati qui sotto, in "Traguardo 2".
- **Errori della versione 3 rimediati:** dati realistici (nomi di file e dati Spark verosimili, non zeri) e RAM misurata come RSS totale del processo, zram compresa.
- **Nuovo punto tecnico dichiarato:** i dati freddi della NameNode puntano quasi tutti anche a dati caldi. Il prototipo deve gestirli, altrimenti il risparmio scende molto (sezione "Rischi").

## Cosa è cambiato dalla versione 2

Dopo la seconda valutazione ("KEEP, pre-seed non ancora investibile"):
- **Errori dichiarati:** quelli sopra.
- **Posizionamento:** quello proposto dal revisore.
- **La carenza di RAM è documentata, non solo il prezzo.** Ha la stessa causa del caso Olix.
- **Cliente più stretto:** applicazioni Java esistenti con più di 100 GB di dati dentro l'heap. In più, tre profili pubblici e un elenco di chi non è cliente.
- **Programma di prova rappresentativo:** la NameNode di HDFS, con l'analisi del codice di Hadoop. È utile su circa metà della sua memoria, non su tutta.
- **Valore per anno, non per rinnovo.** Prima i server propri, l'hosting e il bare metal; il cloud pubblico dopo.
- **Nuovo criterio di successo per il secondo traguardo.**
- **Risposte una per una alle 10 obiezioni**, in fondo al documento.

## In una frase

**Far girare applicazioni Java che usano molta memoria con meno DRAM fisica, senza cambiare il codice dell'applicazione.**

Il garbage collector riconosce da solo gli oggetti vivi che nessuno legge, li raccoglie in pagine separate e smette di toccarle. Il sistema operativo può così comprimerle: oggi in RAM con zram, in futuro su disco NVMe.

## Il problema

1. **La RAM dei server è scarsa, non solo cara.**
   - TrendForce (30 luglio 2026): nel 2026 l'offerta di DRAM non copre la domanda, e il divario si allarga nel 2027. La nuova capacità arriva in quantità utile solo dalla seconda metà del 2027, e in modo sostanziale dal 2028. [verificato]
   - **La causa:** le fabbriche spostano la produzione sulla HBM per i chip di intelligenza artificiale, che consuma molto più silicio per bit. È la stessa scarsità da cui parte Olix. Olix toglie la HBM dai chip; noi facciamo lavorare i server con meno della DRAM che la HBM porta via. [verificato sulla causa; il collegamento è nostro]
   - SHI, febbraio 2026:
     - consegne oltre le 40 settimane per ordini grandi di DRAM;
     - i produttori di server limitano la vendita di memoria sfusa;
     - il consiglio ai clienti è comprare server con metà memoria e usare il memory tiering di VMware "per ridurre la domanda di memoria". [verificato]
   - Prezzi: un modulo da 64 GB a contratto costava 927 $ nel primo trimestre 2026, e Citi ne prevede 1.586 $ nel quarto. La memoria vale il 59% del costo di un server (Gartner, maggio 2026). [verificato]
   - Le percentuali di ordini evasi (dal 40% all'80% secondo diverse fonti) vengono da broker e analisti e non concordano. [non verificato]
2. **Le applicazioni Java con molti dati tengono in RAM oggetti vivi che leggono raramente,** e il garbage collector li tocca periodicamente.
3. **Gli strumenti che comprimono o spostano le pagine poco usate non funzionano bene con Java,** perché il garbage collector riporta in RAM proprio quelle pagine. Parliamo di zram/zswap, VMware Memory Tiering e AMD Mext. Nel nostro laboratorio una JVM normale con il 75% della RAM necessaria arriva a 20-30 ms sul ritardo "1 su 1.000"; con tutta la RAM, a 1,8-2,2 ms. [misurato, con i limiti dichiarati sopra]

## La soluzione

Modifichiamo ZGC, il garbage collector generazionale di OpenJDK (HotSpot JDK 21). È il disegno predefinito da JDK 23 e l'unico da JDK 24.

1. **Misura la temperatura.** Due segnali:
   - ZGC controlla già ogni caricamento di un riferimento a un oggetto (load barrier), e usiamo quel controllo;
   - a ogni ciclo ZGC esamina gli stack di tutti i thread [codice: `zMark.cpp:1056`]. Ai punti di sincronizzazione della JVM anche i riferimenti tenuti nei registri finiscono negli stack, quindi un oggetto in uso da un ciclo lungo risulta caldo.
2. **Separa.** Gli oggetti non letti per un certo numero di cicli vanno in pagine fredde, di due tipi:
   - **chiuse:** gli oggetti freddi puntano solo ad altri freddi, e queste pagine vengono compresse;
   - **aperte:** contengono riferimenti verso oggetti non freddi, e restano in RAM.
3. **Smette di toccarle.** Il garbage collector considera vive le pagine fredde e non le ripercorre.
4. **Fa comprimere.** Il sistema operativo comprime le pagine chiuse.
5. **Gestisce riletture e scritture.** Una lettura isolata la serve il sistema operativo. Una pagina fredda riletta in buona parte, o scritta, torna normale.
6. **Recupera gli oggetti morti.** Un oggetto che muore dentro una pagina fredda resta lì fino a una pulizia completa periodica, che ripercorre anche le pagine fredde.

**Sicurezza:**
- interruttore all'avvio: spento, la JVM è uno ZGC normale;
- verifica nei test su tre livelli: controlli di HotSpot estesi alle pagine fredde, modalità stress che raffredda oggetti a caso, doppia marcatura confrontata con il garbage collector normale;
- suite di test di OpenJDK con la funzione accesa.

## Cosa abbiamo dimostrato e cosa no

**Banco di prova:**
- un servizio cache in Java con 12 milioni di record e 20.000 richieste al secondo;
- una macchina con 4 CPU e 16 GB, con la RAM mancante compressa da zram;
- ogni prova ripetuta 2-3 volte. [misurato]

| Configurazione | RAM | "1 su 100" | "1 su 1.000" |
|---|---|---|---|
| JVM normale (G1) | 100% | 46-67 µs | 1,8-2,2 ms |
| JVM normale (G1) | 75% | 1,7-1,8 ms | 20-30 ms |
| G1 con i dati freddi fuori dall'heap (classificazione nota) | 70%* | 0,6-0,67 ms | 2,6-2,9 ms |

\* Senza contare la memoria di zram, e con dati quasi tutti zeri: vedi "I nostri errori".

**Cosa dice:** se i dati freddi sono separati e il garbage collector non li tocca, il meccanismo funziona. Con meno RAM il ritardo "1 su 1.000" resta vicino a quello con RAM piena, mentre la JVM normale peggiora di circa 10 volte.

**Cosa non dice:**
- **Quanto si risparmia davvero:** dati troppo comprimibili, zram non conteggiato.
- **Se la classificazione automatica funziona:** in questa prova i dati freddi erano noti in anticipo. È il rischio tecnico principale.
- **Come si comporta ZGC:** la prova è stata fatta con G1; il prodotto usa ZGC.

## Traguardo 2: risultati (11-12 dicembre)

Come sono fatti i numeri:
- sono calcoli da misure: byte freddi veri × compressione misurata ÷ RAM totale misurata; il Java modificato non esiste ancora;
- la JVM è regolata nello stesso modo dai due lati, quindi la regolazione non è contata come nostro risparmio [misurato];
- report: `lab/exp2b-namenode-20/README.md` e `lab/exp3-spark/README.md`.

| Programma | Caso | RAM liberata |
|---|---|---|
| NameNode HDFS | 4 milioni di file, 10% letti | 23,0% compresso, 27,2% su disco [misurato] |
| NameNode HDFS | 8 milioni di file, 30% letti (studio Yahoo [verificato]) | 20,1% con compressione per oggetti, 21,3% su disco [misurato] |
| Spark, cache RDD | 10% dei dati letti | 23,7-26,3% [misurato] |
| Spark, cache RDD | 40% dei dati letti | 14,0-15,6% [misurato] |
| Spark, DataFrame | — | 6,6-10,3%: Linux lo fa già da solo, non è un nostro mercato [misurato] |

Altri risultati e condizioni:
- **Compressione fatta dal prodotto:** comprime 19 volte il freddo della NameNode, contro 2,8 di zram lz4 [misurato, ricostruzione verificata byte per byte].
- **Condizione:** i numeri della NameNode richiedono di mettere via anche i dati freddi che puntano a dati caldi. Senza questa soluzione si scende al 17-22% (solo i file) o al 7-9% (solo i nomi) [misurato]. È il primo problema del prototipo.
- **Concorrente gratuito su Spark:** la cache off-heap toglie il 43-45% della RAM, ma rende le query 2,1-2,4 volte più lente, con 2,8 volte la CPU [misurato].

## Traguardi tecnici

1. **Primo traguardo (31 gennaio 2027).** La classificazione automatica dentro la JVM ottiene almeno l'80% del risparmio della classificazione nota. Il risparmio si misura come RAM fisica netta, zram compresa, con dati realistici. Se non ci riesce, ci si ferma.
2. **Secondo traguardo (15 marzo 2027).** Criterio proposto dal revisore e accettato. Su **due programmi diversi**:
   - almeno il **20% di DRAM fisica netta in meno** (zram compresa), rispetto a ZGC normale;
   - throughput peggiore al massimo del **5%**;
   - ritardi entro i limiti di servizio del programma;
   - **nessun accumulo incontrollato** di oggetti morti nelle pagine fredde, verificato con prove in cui i dati nascono e muoiono di continuo;
   - confronto alla stessa RAM con ZGC normale, G1 normale e Azul Prime (solo test interni);
   - zram e NVMe misurati separatamente, passaggio a JDK 25, CPU aggiuntiva misurata.

   Se il criterio non è raggiunto, l'idea torna sul banco.
3. **Terzo traguardo.** Primi clienti pilota.

## Il cliente

**Chi è:** aziende che possiedono o affittano server con molta memoria e ci fanno girare **applicazioni Java esistenti con più di 100 GB di dati dentro l'heap**, di cui solo una parte viene letta spesso.

**Tre profili pubblici:**

| Profilo | Prove pubbliche | Perché è adatto | Limite |
|---|---|---|---|
| **NameNode di HDFS (Hadoop)** | Uber: heap da 120-160 GB, oltre 200 GB in alcuni cluster, pause sopra 1 s (2020). eBay: 200 GB, GC completi frequenti. Anche Taboola la usa su JVM Azul. [verificato] | Il catalogo di tutti i file è nell'heap per costruzione. Yahoo: 60% dei dati non letto da 20 giorni. Facebook: due terzi non toccati in 8 giorni. Esiste un programma di prova pubblico, Dynamometer. [verificato] | Vale per i dati dei file, non per quelli dei blocchi (vedi sotto). |
| **Spark con dati in cache nell'heap** | La cache dentro l'heap evita la serializzazione ma costa molto garbage collector; è il caso studiato da TeraHeap. [verificato] | Benchmark pubblici, e confronto diretto con TeraHeap. | Spark permette già di tenere la cache fuori dall'heap, al costo della serializzazione. |
| **Grandi applicazioni monolitiche** | Taboola: fatturazione su un server con 1 TB di heap e pause di 15 minuti. Uber: coordinatore Presto con 200 GB di heap. [verificato] | Mostrano che heap da centinaia di GB esistono in produzione. | Non sappiamo quanta parte sia fredda, e manca un programma di prova pubblico. |

**Il programma di prova rappresentativo è la NameNode di HDFS con Dynamometer.** Abbiamo letto il codice di Hadoop (versione di sviluppo del 10 dicembre 2026; le versioni precedenti non sono verificate):
- **Dati dei blocchi: non freddi.** Ogni DataNode manda un rapporto completo ogni 6 ore (valore predefinito), e la NameNode legge e scrive l'oggetto di ogni blocco riportato. Con 3 copie per blocco e rapporti sfasati, le pagine dei blocchi vengono toccate di continuo. Lì non si risparmia. [codice: `BlockManager.java:3363-3409`, `BlockInfo.java:329-343`]
- **Dati dei file: freddi sulla NameNode attiva.** I processi periodici (riparazione, replica, cache, dismissione dei nodi) lavorano su liste di casi, non su tutto il catalogo. L'unico che percorre tutti i file è il salvataggio del catalogo, che nei cluster ad alta disponibilità gira sulla NameNode di riserva, ogni ora. [codice: `StandbyCheckpointer.java:226`, `FSImageFormatPBINode.java:809`]
- **Quanto pesano i file rispetto ai blocchi nell'heap:** da misurare con Dynamometer prima del secondo traguardo. [non verificato]

**Chi non è cliente:** i sistemi che il problema l'hanno già aggirato tenendo heap piccoli o dati fuori dall'heap.
- Oracle Coherence consiglia heap fino a 8 GB.
- Hazelcast offre memoria fuori dall'heap nella versione Enterprise.
- Cassandra ed Elasticsearch tengono i dati fuori dall'heap.
- Ehcache BigMemory e Ignite fanno lo stesso. [verificato]

## Il valore per il cliente

- **Server di proprietà con 1 TB di RAM.** Se si libera il 30% della RAM, sono 300 GB a 14-25 $/GB: 4.300-7.400 $ di memoria evitata per server a ogni rinnovo. Su una vita di 4 anni fanno circa **1.100-1.850 $ per server all'anno**. È un tetto: l'heap non è tutta la RAM, e nella NameNode solo una parte dell'heap è fredda. [stima su prezzi verificati]
- **Durante la carenza (2026-2027 secondo TrendForce)** il valore non è solo il prezzo: con la stessa RAM si fa girare di più, o si accende un server che altrimenti aspetterebbe la memoria. [stima]
- **Dopo la carenza** il prodotto deve reggere con il solo risparmio normale. [stima]
- **Cloud pubblico:** le taglie delle macchine sono a scalini (r7i.2xlarge → r7i.xlarge dimezza la RAM). Liberare il 30% di RAM fa risparmiare solo se permette di scendere di taglia, quindi il cloud viene dopo i server propri, l'hosting e il bare metal. [verificato sui prezzi; il ragionamento è nostro]
- **Il risparmio diventa vero solo se il cliente** compra server con meno RAM, ci mette più programmi o sceglie macchine più piccole. L'agente sul server misura la memoria effettivamente liberata.

**Prove che i clienti pagano per risparmiare hardware con una JVM diversa.** Taboola ha circa 8.500 server e usa la JVM commerciale di Azul. Dichiara oltre il 30% di server front-end in meno e circa il 50% di server database in meno, per "milioni di dollari" di risparmio. È un caso studio di Azul, del 2021. [verificato] **Che paghino noi non è dimostrato:** è il rischio commerciale principale.

## Modello di business

- **JVM installata dal cliente,** sui suoi server.
- **Prezzo:**
  - un **pilota a prezzo fisso**;
  - poi una **percentuale del risparmio verificato** dall'agente, con un **minimo annuo** che dà prevedibilità a entrambi;
  - niente licenza per server o per core: il cliente paga in proporzione a quello che risparmia.

  Le cifre si fissano nei piloti.
- **Licenza del codice:** HotSpot è GPLv2 con Classpath Exception, quindi chi riceve la JVM modificata ha diritto al sorgente delle modifiche. Il valore non sta nel codice segreto, ma in affidabilità, supporto, versioni certificate e specializzazione. *Da far confermare a un avvocato.*

## Concorrenza

Una ricerca approfondita non ha trovato aziende che vendano la separazione caldo/freddo dentro la JVM. Non si escludono startup che lavorano senza farsi vedere.

| Chi | Cosa fa | Differenza |
|---|---|---|
| Azul Prime | JVM commerciale; heap elastico | Restituisce la memoria **non usata**; non tocca gli oggetti vivi ma freddi |
| TeraHeap (FORTH) | Secondo heap non scansionato; fino a 4,6 volte meno DRAM in prove con Spark | Servono indicazioni dall'applicazione; ricerca |
| HCSGC (Uppsala con Oracle) | Classificazione caldo/freddo in ZGC | Per la località, non per la RAM; ricerca |
| OBASE (Google/Wisconsin, 2026) | Fino al 70% di memoria in meno con 2-5% di costo | Solo C/C++; ricerca |
| Federazione HDFS | Divide il catalogo su più NameNode; eBay ha dimezzato la memoria per NameNode | Va riorganizzato il cluster; non riduce la RAM totale |
| Dati fuori dall'heap (Ehcache, Ignite, Hazelcast) | Spostano i dati a mano | Ognuno per il suo prodotto |
| zram/zswap, VMware Memory Tiering, AMD Mext | Memoria a livelli per pagine | Con Java il garbage collector riporta in RAM le pagine |

**Minacce:** OpenJDK e Oracle, Azul, Google, Amazon potrebbero farlo internamente.

## Difendibilità

- **Oggi è bassa:** la ricerca esiste e un team esperto potrebbe replicare il lavoro.
- **Dove si costruisce:**
  1. affidabilità dimostrata in produzione;
  2. specializzazione sulle applicazioni con enormi dati vivi poco letti;
  3. arrivare primi a un risultato misurato su quel segmento, nella finestra della carenza.

## Squadra

- Il fondatore guida le decisioni; il prototipo lo costruisce Claude, un agente AI di programmazione.
- **Esperto di garbage collector:** non previsto prima del pilot, perché non c'è budget. I rischi tecnici si verificano nel codice e con test: tre livelli di verifica, test ufficiali di Java (TCK), applicazioni reali. Un esperto si valuta con i primi ricavi.

## Contatti con i clienti

- **Fino al primo traguardo:** solo dati pubblici. I tre profili sopra sostituiscono le interviste per costruire il programma di prova.
- **Dopo il primo traguardo:** interviste sulla disponibilità a pagare, con un numero misurato da mostrare. Obiettivo: un pilota a prezzo fisso.

## Rischi principali

1. **Classificazione automatica:** non dimostrata. È il rischio tecnico maggiore.
2. **Risparmio netto reale:** misurato sopra il 20% sulla NameNode (dati realistici, RAM totale), ma solo se il prototipo mette via anche i dati freddi che puntano a dati caldi. Le soluzioni sono in studio; nel codice di ZGC una delle tre è già esclusa [codice].
3. **Disponibilità a pagare:** non verificata. È il rischio commerciale maggiore.
4. **Passaggi periodici su tutta la memoria,** come i rapporti dei blocchi e i salvataggi del catalogo in HDFS: possono riscaldare tutto. Il classificatore deve resistere.
5. **Correttezza:** saltare le pagine fredde senza perdere riferimenti; scritture negli oggetti freddi; oggetti morti trattenuti. Revisione del 12 dicembre: i campi delle pagine saltate tengono colori vecchi, e dopo alcuni cicli ZGC li scambia per buoni [codice]. Bisogna quindi intercettare ogni scrittura nelle pagine chiuse. La difesa proposta è tenerle in sola lettura (`mprotect`), ma non è ancora verificata.
6. **Fine della carenza dal 2028:** il dolore del cliente si riduce. Il prodotto deve reggere con il solo risparmio normale.
7. **Grandi concorrenti:** potrebbero arrivare prima.
8. **Licenza:** da confermare con un avvocato.
9. **Prova tecnica fatta:** il sistema operativo comprime la memoria di ZGC (`MADV_PAGEOUT` sulla memoria condivisa, esperimento 1) [misurato].
10. **Compressione nel kernel:** zstd misurato in Python; la macchina di prova ha solo lz4. La documentazione del kernel riporta zram con zstd e dizionari [verificato], ma non l'abbiamo provato.

## Risposte alla seconda valutazione

Valutazione: **KEEP, pre-seed non ancora investibile.** Problema 8, tempismo 8, architettura 8, prove 3, differenziazione 8, mercato iniziale 4, difendibilità 3, potenziale 7. D = difesa, C = cambiamento.

| # | Obiezione | Risposta |
|---|---|---|
| 1 | La load barrier vede solo i caricamenti di riferimenti, non ogni accesso (riferimento in un registro, campi primitivi, array) | **D.** Per leggere un campo primitivo o un elemento di array bisogna prima avere il riferimento all'oggetto. Quel riferimento arriva da un altro campo (passa dalla barrier) oppure da registri e stack, che ZGC esamina a ogni ciclo [codice: `zMark.cpp:1056`]: anche l'oggetto usato da un ciclo lungo risulta caldo. Un errore di classificazione costa velocità, non correttezza: la pagina riletta torna normale. Lo stesso segnale è usato da HCSGC (PLDI 2020). **C:** misuriamo quanti oggetti classificati freddi vengono poi riletti. |
| 2 | Oggetti che muoiono nelle pagine fredde restano trattenuti | **D.** La pulizia completa periodica era già nell'architettura. **C:** prove con dati che nascono e muoiono di continuo; il criterio del secondo traguardo vieta l'accumulo incontrollato. |
| 3 | zram non è memoria esterna: va misurata la DRAM netta | **C.** Accettato. Abbiamo anche trovato due errori nostri (vedi la prima sezione). |
| 4 | Il segmento: Ignite ed Ehcache sono già fuori dall'heap. Proposto come cliente le app Java esistenti con heap oltre i 100 GB. DaCapo non basta | **C.** Accettato. Tre profili pubblici, un elenco di chi non è cliente e un programma rappresentativo (NameNode con Dynamometer), con il suo limite dichiarato. |
| 5 | Risparmio una tantum; taglie AWS a scalini | **C.** Accettato: circa 1.100-1.850 $ per server all'anno come tetto. Prima server propri, hosting e bare metal. **D:** nella carenza il valore include la capacità, non solo il prezzo. |
| 6 | Prezzo: pilota fisso + licenza per nodo + bonus sul risparmio | **C.** Pilota a prezzo fisso accettato. **D:** niente licenza per nodo, ma percentuale del risparmio misurato con minimo annuo. Il cliente paga quello che risparmia, e il minimo dà prevedibilità. Il prezzo si verifica nei piloti. |
| 7 | Sostituire il criterio del 15 marzo | **C.** Accettato così com'è (vedi Traguardi). |
| 8 | Esperto di HotSpot subito | **D.** Ogni rischio tecnico ha un esperimento che lo verifica entro il primo traguardo, e la correttezza è protetta da tre livelli di verifica. L'esperto controlla codice e misure, non ipotesi. **C:** entra dopo il primo traguardo, prima della produzione. |
| 9 | 10 interviste e 3 profili prima di finire il prototipo | **C:** 3 profili costruiti subito, da fonti pubbliche verificate. **D:** per costruire il programma di prova le interviste non servono. Per la disponibilità a pagare servono, ma dopo il primo traguardo, quando c'è qualcosa di concreto da valutare. Prova indiretta già trovata: Taboola paga una JVM commerciale per avere meno server. |
| 10 | Posizionamento | **C.** Adottato: "Run memory-intensive Java applications with less physical DRAM, without changing application code." |

## Domande per chi valuta

1. Le risposte sopra reggono? Quale è ancora debole?
2. La NameNode di HDFS, utile su circa metà della sua memoria, è un programma di prova abbastanza rappresentativo, o serve un secondo profilo prima del secondo traguardo?
3. La carenza di DRAM cambia il giudizio su tempismo e mercato iniziale?
4. Mancano rischi?

## Fonti principali

- Carenza di DRAM: https://www.trendforce.com/presscenter/news/20260730-13158.html · https://blog.shi.com/strategic-insights/2026-memory-shortage/ · https://www.techtimes.com/articles/322399/20260731/dram-buyers-face-two-more-years-scarcity-nand-tilts-toward-surplus.htm
- Prezzi e quota della memoria: https://counterpointresearch.com/de/reports/memory-price-tracker-april-2026 · https://www.shi.com/campaign/server-memory · https://newsletter.semianalysis.com/p/ai-server-cost-analysis-memory-is
- NameNode: https://www.uber.com/us/en/blog/jvm-tuning-garbage-collection/ · https://innovation.ebayinc.com/stories/enabling-hdfs-federation-having-1b-file-system-objects/
- Dati freddi in HDFS: https://www.usenix.org/legacy/events/hotpower/tech/full_papers/Kaushik.pdf · https://www.usenix.org/system/files/conference/fast14/fast14-paper_harter.pdf
- Codice di Hadoop: https://github.com/apache/hadoop (commit 1a708ebd, 10 dicembre 2026)
- Taboola e Azul: https://azul.com/resources-hub/case-studies/cs-taboola
- Spark e TeraHeap: https://arxiv.org/pdf/2111.10589 · https://github.com/jackkolokasis/teraheap
- Chi tiene heap piccoli: https://docs.oracle.com/middleware/1221/coherence/administer/tune_perftune.htm · https://docs.hazelcast.com/hazelcast/5.5/storage/high-density-memory
- OBASE: https://arxiv.org/abs/2603.00378 · HCSGC: https://pldi20.sigplan.org/details/pldi-2020-papers/17/Improving-Program-Locality-in-the-GC-using-Hotness
- Azul, heap elastico: https://docs.azul.com/prime/Heap-Size
- ZGC: https://openjdk.org/jeps/474 · https://openjdk.org/jeps/490 · Versioni di Java: https://www.datadoghq.com/state-of-java/
- Prezzi AWS: https://www.devzero.io/instances/aws/r7i.xlarge · https://www.doit.com/compute/spot/us-east-1/c7i.xlarge
