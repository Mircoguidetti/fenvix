# Passaggio di consegne (12 dicembre 2026, aggiornato la sera)

Ci sono **due linee di lavoro**, tutte e due aperte:
1. **Java**: una JVM che separa gli oggetti caldi dai freddi (sezioni 1-6). Il traguardo 2 è misurato; il prossimo
   passo è il passo 0 dell'ordine dei lavori R7 (sezione 6).
2. **Agenti AI**: liberare la RAM delle sandbox degli agenti mentre aspettano il modello, con il metodo "ricalcolare
   invece di conservare" (sezione 9). È l'ultima direzione chiesta da Mirko il 12 dicembre.

**Priorità e autorizzazioni:** Mirko non ha detto quale linea viene prima. La riga "Idea attiva: Java" di `CLAUDE.md`
è stata scritta prima della sera del 12 dicembre. Nessun passo nuovo è autorizzato: il passo 0 Java e la prova 1 agenti
aspettano tutti e due un suo "sì". La prima cosa da fare è chiedergli, con una sola domanda, da quale dei due partire.

Il repository è stato rinominato in `Mircoguidetti/fenvix`. Il vecchio nome `Mircoguidetti/fenvix-java` viene ancora
inoltrato da GitHub.

Per chi riprende il lavoro (il Project o una nuova sessione di Claude). Leggi tutto prima di fare qualsiasi cosa. Poi leggi `CLAUDE.md` (regole del fondatore, valgono sempre).

Etichette usate su ogni numero o affermazione:
- **[misurato]**: misurato su questa macchina; file e programma indicati.
- **[calcolo]**: calcolato da misure con un programma salvato, rifatto in un secondo modo.
- **[codice]**: letto nel codice sorgente o nel bytecode; file e riga indicati.
- **[fonte]**: fonte pubblica, non verificata da noi oltre la lettura.
- **[stima]**: conto a mano da numeri noti, senza programma; da misurare.
- **[non verificato]**: detto così, senza prova. Lo stesso vale per "non misurato".

Percorsi: tutti relativi alla radice del repo `Mircoguidetti/fenvix` (prima `fenvix-java`), ramo `claude/memo-e-laboratorio`.

Unità: per la NameNode le RSS sono in MiB nel testo e in MB (milioni di byte) negli script: 5018 MiB = 5262 MB. Per gli
agenti (`lab/exp0-agenti/`) gli script dividono per 1048576: lì "MB" vuol dire MiB.

Glossario:
- **traguardo 2**: misurare sulla NameNode quanta RAM si libera (soglia 20%);
- **il Project**: il thread di Claude dove il fondatore porta avanti il lavoro;
- **C0-C6**: configurazioni della NameNode a 4M file; **D0, D6**: a 8M file; C6 e D6 sono quelle regolate (SoftMaxHeapSize + MALLOC_ARENA_MAX=2);
- **premesse v5**: le premesse del memo aggiornate il 12 dicembre (sezione "Premesse v5" di `docs/memos/idee-stile-olix.md`);
- **R1-R7**: decisioni del piano, nel memo `docs/memos/idee-stile-olix.md`, sezione "Registro delle decisioni"; "R3-A" vuol dire decisione R3, opzione A;
- **freddo chiuso / aperto**: oggetto freddo che punta solo ad altri freddi (chiuso) o anche a oggetti non freddi (aperto);
- **lista dei riferimenti uscenti** (o lista fuori pagina): per ogni pagina fredda, l'elenco, tenuto in RAM, degli oggetti fuori dalla pagina a cui punta; serve alla marcatura per non entrare nella pagina;
- **L1 / L2 / L3**: quanto freddo si mette via: solo i nomi dei file (L1), più gli INodeFile (L2), tutto il freddo (L3);
- **Olix**: startup di Londra che costruisce un chip per l'inferenza senza memoria HBM; Mirko la usa come modello ("stile
  Olix": un mercato già validato, attaccato in un modo diverso da quello dei grandi, come Olix rispetto a Nvidia). Fonte
  nel memo `docs/memos/idee-stile-olix-2026-12-10.md`;
- **MEXT**: software comprato da AMD che sposta le pagine fredde della RAM su disco NVMe (`docs/memos/confronto-java-pagine.md`);
- **seconda opinione del 12 dicembre**: revisione fatta da un'altra istanza di Claude dentro gstack;
- i termini degli agenti (sandbox, harness, app builder, language server, zram, cgroup) sono nel glossario in fondo a
  `docs/memos/agenti-ricalcolo.md`.

## 1. Cosa costruiamo e per chi

Una versione della JVM (HotSpot JDK 21, garbage collector ZGC generazionale) che riconosce gli oggetti che nessuno legge più ("freddi"), li mette in pagine separate e smette di toccarli. Linux può così comprimerle (zram) o spostarle su disco veloce. Lo stesso programma Java gira con meno RAM.

**Cosa vendiamo e a chi:** meno RAM per le applicazioni Java con heap grandi, ad aziende che comprano o pagano i server. Niente licenze: pilot a prezzo fisso, poi una percentuale del risparmio verificato.

Primo programma di prova: la **NameNode di HDFS** (il catalogo dei file di Hadoop, tutto in memoria Java). Secondo: **Spark** con cache RDD.

## 2. Dove siamo

Il Java modificato **non esiste ancora**. Abbiamo misurato quanta RAM si libererebbe, con byte veri della memoria e la compressione vera.

**Soglia:** almeno il 20% della RAM del processo (RSS), confrontando sempre la stessa configurazione dai due lati.

### NameNode (esperimento 2b) — `lab/exp2b-namenode-20/README.md`

Banco di prova [misurato]: Hadoop 3.5.0 vera, JDK 21, ZGC generazionale, 20 DataNode finte, block report ogni 20 s, 500 letture al secondo.

| Caso | zram lz4 | zstd 64 KB | Compressione per oggetti | Disco |
|---|---|---|---|---|
| 4M file, 10% caldi | 17,5% | 23,0% | non misurata | 27,2% |
| 8M file, 30% caldi ("caso Yahoo") | 13,6% | 17,8% | **20,1%** | 21,3% |

- Tipo: **[calcolo]** = byte freddi veri × compressione misurata ÷ RSS media misurata. Programmi: `lab/exp2b-namenode-20/script/calc20.py`, `.../calc_obj.py` (rifatti in awk; rieseguiti dal repo il 12 dicembre, stesso risultato).
- **Margine sopra il 20% nel caso Yahoo** [calcolo, RSS D6 = 5.262 MB, soglia 1.052,4 MB]: disco 1.121,3 MB liberati → **69 MB** di margine; compressione per oggetti 1.056 MB liberati → **3,6 MB** di margine (`lab/exp2b-namenode-20/risultati/calc_obj_8M.txt`; 20,1% è la migliore di 4 varianti, che vanno da 19,6% a 20,1%). È sopra la soglia ma di poco. Leve per allargare il margine, da misurare: togliere il remembered set dalle pagine fredde (+0,6 punti, 20,7% [stima dal codice di ZGC]); zstd con dizionario nel kernel; NVMe.
- Configurazione: SoftMaxHeapSize + MALLOC_ARENA_MAX=2 su entrambi i lati [misurato, `lab/exp2b-namenode-20/README.md`]: RSS 3538 → 2571 MiB a 4M file (C0 → C6); 6038 → 5018 MiB a 8M file (D0 → D6). 0 errori di lettura.
- Byte freddi contati in due modi indipendenti (copia della memoria viva e calcolo dal catalogo): coincidono al byte [misurato].
- Caso Yahoo: studio GreenHDFS (Kaushik et al., 2010): il 70% dei file non viene toccato in 20 giorni [fonte]; copia in `lab/exp2b-namenode-20/risultati/fonte_greenhdfs_kaushik2010.txt`.
- Rilettura di una pagina dal disco: mediana 40 µs (4M) e 20 µs (8M) [misurato, `lab/exp2b-namenode-20/README.md`], su disco virtuale, non NVMe.
- Compressione per oggetti (`lab/exp2b-namenode-20/script/objcomp.py`): 19,04× contro 6,44× di zstd normale **sugli stessi blocchi da 255 KB**, verificata senza perdite su 4.102 blocchi su 4.102 [misurato, stesso README]. Nella tabella sopra la colonna "zstd 64 KB" usa blocchi da 64 KB (rapporto 6,26 a 8M, 6,57 a 4M). Decomprimere un blocco: 168 µs di mediana [misurato in Python]. Ricostruire gli oggetti in C: [non verificato].

### Spark (esperimento 3) — `lab/exp3-spark/README.md`

Numeri del thread del Project; i programmi sono in `lab/exp3-spark/` (`calc.py` e altri). L'etichetta [calcolo] è quella del Project: in questa sessione non li ho rifatti in un secondo modo.
- RDD con il 10% dei dati letti: 23,7-26,3%; con SoftMax in più: 31,4% [calcolo].
- RDD con il 40% letti: 14,0-15,6% [calcolo]. Vicino alla soglia: leve da provare SoftMax e compressione per oggetti.
- DataFrame: 10,3% e 6,6% [calcolo]. Linux tiene già fuori il freddo da solo: qui il prodotto non serve.
- Off-heap di Spark: −43/−45% di RSS, ma 2,1-2,4 volte più lento e 2,8 volte la CPU [misurato].

### Esperimento 1 — `lab/exp1-pageout/RISULTATI.md`

- Con freddi separati e dati comprimibili la RAM netta scende del 37% [misurato].
- Il GC normale annulla tutto (0%): la marcatura legge ogni oggetto vivo e riporta in RAM le pagine (`src/hotspot/share/gc/z/zMark.cpp:447`, `454`) [codice; l'effetto è misurato]. È il motivo per cui serve la modifica al GC.

### Esperimento 2 (prima misura NameNode, 15,3%)

Fatto nel Project, **non è su GitHub**. Il numero viene dal testo incollato dal fondatore [non verificato].

## 3. Cosa è dimostrato e cosa no

**Dimostrato (con misure):**
- Sulla NameNode il freddo **vale** il 21-27% della RAM (misura dei byte). Che si possa **mettere via** tutto dipende da R6: non è dimostrato.
- Il caso Yahoo supera il 20% con il disco (21,3%) o con la compressione per oggetti (20,1%), **se si mette via tutto il freddo** (serve R6, sezione 6).
- Linux comprime e restituisce la memoria di ZGC con `MADV_PAGEOUT` (esperimento 1).

**Non dimostrato:**
- Che riusciamo a scrivere la modifica del GC in modo solido. Il codice non esiste.
- Che si possa mettere via **tutto** il freddo della NameNode: quasi tutto è "aperto" (sezione 4, punto 6). Mettendo via solo il freddo "chiuso" (i nomi) si libera l'8,9% / 7,1% [calcolo, `lab/exp2b-namenode-20/script/calc_open.py`]. Con nomi + INodeFile (L2): 21,8% / 17,3%.
- zstd e dizionari dentro zram: la macchina ha solo lz4; la documentazione del kernel li prevede [fonte].
- Velocità su NVMe vero, costo in CPU del prodotto, risultati su altri programmi.
- Che un cliente paghi [non verificato: oggi non si può verificare].

## 4. Cose imparate (verificate)

1. **I blocchi sono caldi.** Il block report riscrive ogni BlockInfo: `BlockManager.reportDiff` → `moveBlockToHead`, riga 3381 in Hadoop 3.5.0 [codice: tabella delle righe del jar, `javap -l`].
2. **La scala non aiuta.** La parte fuori dall'heap cresce con l'heap: 563 → 848 MiB da 4 a 8 milioni di file (C0 → D0) [misurato, `lab/exp2b-namenode-20/README.md`].
3. **Le mappe di ZGC costano il 6,25% di ogni pagina vecchia** (remembered set 3,125% + livemap 3,125%) [codice: `src/hotspot/share/gc/z/zRememberedSet.cpp`, `zLiveMap.cpp`].
4. **Compressione per oggetti: 19×** sul freddo della NameNode contro 6,4× di zstd normale, stessi blocchi da 255 KB [misurato, `lab/exp2b-namenode-20/README.md`].
5. **In Spark le pagine miste (caldo e freddo insieme) quasi non esistono** (1-6 MB su 2-3 GB) [misurato, `lab/exp3-spark/README.md`]. Nella NameNode sarebbero il 67% dell'heap: il numero viene dall'esperimento 2, che non è su GitHub [non verificato].
6. **Freddi "aperti":** quasi tutto il freddo della NameNode punta anche a oggetti non freddi [codice, jar 3.5.0]:
   - INodeFile → `next` (catena della tabella degli INode, `hadoop-hdfs-project/hadoop-hdfs/src/main/java/org/apache/hadoop/hdfs/server/namenode/INodeWithAdditionalFields.java` riga 121) e `features` (array statico condiviso, stesso file, riga 124);
   - INodeFile → `blocks` (BlockInfo caldi);
   - cartelle vecchie → genitore caldo (`hadoop-hdfs-project/hadoop-hdfs/src/main/java/org/apache/hadoop/hdfs/server/namenode/INode.java` riga 64);
   - una **cancellazione** di file scrive nel vicino della catena, che può essere freddo (`LightWeightGSet.remove`, `setNext` a offset 133 di `hadoop-common-3.5.0.jar`).
7. **I colori dei puntatori di ZGC generazionale** per lo stato "rimappato" sono 2 bit che si alternano (`src/hotspot/share/gc/z/zAddress.hpp`) [codice]. Rimandare la correzione di un riferimento per più cicli non è sicuro senza un meccanismo in più.
8. **ZGC sa già escludere una pagina dallo spostamento** (`src/hotspot/share/gc/z/zGeneration.cpp:196`) e ha un percorso lento sulle scritture (`src/hotspot/share/gc/z/zBarrier.cpp:266`) [codice]. Sono i punti di aggancio per R6.
9. **Saltare la marcatura di una pagina non basta** (seconda opinione del 12 dicembre, verificata nel codice) [codice]. Tre motivi:
   - i campi delle pagine saltate tengono colori vecchi, che dopo alcuni cicli sembrano di nuovo buoni; allora una scrittura salta il percorso lento (`zBarrier.inline.hpp:385`);
   - anche il GC scrive nei campi, per ripararli (`zBarrier.inline.hpp:97`);
   - la marcatura tiene vive le classi (`zMark.cpp:355`) e scopre i Reference (weak, soft).

   I file di ZGC citati qui sono tutti in `src/hotspot/share/gc/z/` del JDK 21.

   Difesa proposta, **non verificata**: le pagine chiuse in sola lettura (`mprotect`). Ogni scrittura provoca un'eccezione che riapre la pagina. Le classi vanno nella lista fuori pagina, e i Reference non diventano mai freddi.

## 5. Concorrenti e rischi

**Concorrenti** (dettagli nel memo, sezione "Concorrenza"):
- Azul Platform Prime: vende una JVM sostitutiva ("cambiare JAVA_HOME") [fonte: materiale di Azul, citato nel memo `docs/memos/idee-stile-olix.md`, sezione "Domande del fondatore"].
- Strumenti a pagine (TMO di Meta, zswap, VMware): con Java non bastano perché caldo e freddo stanno nelle stesse pagine e il GC le riscalda. Misurato solo con zram [misurato, `lab/exp1-pageout/RISULTATI.md`]; TMO e VMware non li abbiamo provati [non verificato].
- Ricerca: HCSGC (PLDI 2020), TeraHeap. Non sono prodotti [fonte].
- Rischio: Oracle, Azul, Google o Amazon potrebbero farlo; se lo fanno in segreto non è verificabile.

**Rischi principali** (elenco completo nel memo, "Rischi aperti"):
- Bug sottili nel GC (riferimenti persi). Difesa approvata: verifica a tre livelli (R2), interruttore all'avvio.
- Freddi aperti (R6): decisione presa (sotto), da misurare.
- Frammentazione delle pagine calde con la soluzione R6-A [non misurato].
- Colori vecchi nelle pagine saltate dalla marcatura (punto 9 della sezione 4): difesa proposta, non verificata.
- Margine piccolo nel caso Yahoo: 69 MB con il disco, 3,6 MB con la compressione per oggetti [calcolo, sezione 2].

## 6. Prossimo passo

Il piano è stato rivisto con gstack `plan-eng-review` il 12 dicembre. Decisioni e prove: `docs/memos/idee-stile-olix.md`, sezioni "Registro delle decisioni" (R1-R7) e "Revisione del 12 dicembre". Le versioni valide di R6 e R7 sono quelle sotto "Revisione del 12 dicembre", con i titoli "R6 (versione valida dopo la seconda opinione...)" e "R7 (versione valida dopo la seconda opinione...)"; quelle nel registro sono superate.

- **R1-R4:** approvate dal fondatore l'11 dicembre (ZGC; verifica a tre livelli; due tipi di pagina fredda; rilettura per pagina).
- **R5:** DaCapo come test su applicazioni vere. *Deciso da Claude, da rivedere.*
- **R6:** freddi aperti. Opzione A, "bersagli fermi": gli oggetti puntati dalle pagine chiuse non si spostano. In più, pagine chiuse in sola lettura (vale anche per R3-A, approvata dal fondatore: da mostrargli). *Deciso da Claude, da rivedere.*
- **R7:** ordine dei lavori. *Deciso da Claude, da rivedere.*

**Ordine dei lavori (R7):**
0. Prima di tutto, senza codice del prodotto:
   - verifica scritta, nel codice di HotSpot 21, della difesa con le pagine in sola lettura (gestore dei segnali, riparazione in lettura, remembered set);
   - dalla copia della memoria della NameNode a 8M file, la dimensione della lista dei riferimenti uscenti e la quota di pagine old che contengono un bersaglio.

   Perché subito: nel caso Yahoo il margine sopra il 20% è di **69 MB** con il disco e **3,6 MB** con la compressione per oggetti [calcolo, sezione 2]. La lista può costare 34-67 MB [stima]: circa 8,4 milioni di riferimenti ai BlockInfo, a 4 o 8 byte l'uno. I riferimenti sono 1,5 per file freddo [calcolo: 156.800.000 byte di array ÷ 5,6 milioni di file freddi = 28 byte = 16 + 8 × 1,5, da `lab/exp2b-namenode-20/risultati/S8_snapshot/analysis.json`]. Il costo vero della lista non è misurato.
1. Tre misure per R6 sulla NameNode 3.5.0 con ZGC normale, con un carico che cancella file:
   - frammentazione delle pagine dei bersagli fermi;
   - quanti INodeFile freddi hanno `next` verso un INode caldo;
   - quante pagine fredde riapre una cancellazione.
2. Compilare OpenJDK 21 non modificato e rifare la misura C6/D6: deve dare gli stessi numeri.
3. DaCapo con ZGC normale.
4. Verifiche a tre livelli (R2) e interruttore.
5. Il codice: mappa della temperatura → classificatore → pagine fredde → salto della marcatura → R6-A → R4-A.

**Ogni passo, anche il passo 0, parte solo con un "sì" esplicito del fondatore a quel passo** (regola di `CLAUDE.md`). Per il passo 5 (codice del prodotto) c'è in più la sua regola dell'11 dicembre, scritta nell'intestazione del memo: "Il documento per gli investitori torna al revisore esterno (un'altra AI) e si ripete finché il revisore non riesce più a demolirlo. Niente codice prima." Gli esperimenti di misura sono ammessi (stesso memo). Il passo 4 (verifiche) è codice di test: chiedere se rientra.

**Data e numero:** entro il 31 dicembre 2026, risposta scritta e verificata a R6, con la percentuale della RAM della NameNode che si mette via in modo sicuro. Il caso Yahoo deve restare sopra il 20%.

**Come rifare i conti:** gli script di calcolo in `lab/exp2b-namenode-20/script/` leggono `lab/exp2b-namenode-20/risultati/` (o la cartella nella variabile `RES`). Esempio, dalla radice del repo: `python3 lab/exp2b-namenode-20/script/calc_open.py`. Gli script di misura in shell vogliono `G` = cartella di lavoro con Hadoop 3.5.0 scaricata in `$G/hadoop/hadoop-3.5.0`.

**Sorgenti da riscaricare** (non sono nel repo; in questa sessione stavano in una cartella temporanea che sparisce):
- JDK 21: repository OpenJDK `openjdk/jdk21u` su GitHub; i file di ZGC sono in `src/hotspot/share/gc/z/`. I numeri di riga citati vengono dalla copia letta l'11-12 dicembre; su un'altra versione possono spostarsi di poco.
- Hadoop 3.5.0: la distribuzione binaria ufficiale di Apache Hadoop (per i jar `hadoop-hdfs-3.5.0.jar` e `hadoop-common-3.5.0.jar`, leggibili con `javap -c -l`) e il sorgente del tag 3.5.0 (il trunk ha righe diverse: la chiamata a `moveBlockToHead` è alla riga 3400 invece di 3381 [codice, trunk 3.6.0-SNAPSHOT letto il 12 dicembre]).

Il testo da incollare nel Project è alla fine di questo file (sezione 10).

## 7. Cose aperte

- Documento per gli investitori versione 4 (`docs/memos/prodotto-per-investitori.md`): da mandare al revisore esterno quando il fondatore lo decide.
- Spark RDD 40% (14,0-15,6%): vicino al 20%; leve da provare SoftMax e compressione per oggetti.
- DaCapo: non ancora scaricato né provato [non verificato].
- Report dell'esperimento 2 non su GitHub.
- Confronto con l'idea "pagine" (tipo MEXT): `docs/memos/confronto-java-pagine.md`. Quel memo metteva Java prima e
  "pagine" in panchina, con un piano di misura su Redis e PostgreSQL (deciso da Claude, da rivedere). Dopo, Mirko ha
  chiesto di cercare il modo diverso sugli agenti: vedi la sezione 9.
- Le decisioni R5, R6, R7 e le premesse v5 sono "decise da Claude, da rivedere" con il fondatore.

## 8. Come lavorare con Mirko

Le regole sono in `CLAUDE.md` e valgono sempre. In breve:
- Italiano, semplice, frasi brevi. Alle domande sì/no si risponde prima "Sì" o "No". Una domanda alla volta.
- Non si parte con un lavoro senza un "sì" esplicito al passo preciso. Ci si ferma dopo ogni passo e si mostrano i risultati.
- Lavoro autonomo: gstack per ogni passo; ai punti di approvazione si sceglie la raccomandazione e la si segna "deciso da Claude, da rivedere".
- Ogni numero: programma salvato con i dati, rifatto in un secondo modo. Etichette come in testa a questo file.
- Mai ritirare o "chiudere" un'idea senza dati verificati mostrati prima. Un risultato vicino alla soglia non è un fallimento: si dice che è buono e si propone come arrivare all'obiettivo, con i numeri.
- Davanti a un revisore: prima si difende con prove (codice, esperimenti, fonti).
- Niente esperti pagati.
- Cose che Mirko ha chiesto il 12 dicembre:
  - spiegazioni semplici, con i nomi chiari delle cose (Spark, NameNode);
  - niente tono "positivo all'inizio e in ginocchio alla fine": la difficoltà fa parte del lavoro, non è un limite;
  - lavori lunghi (come questo passaggio di consegne) si fanno con gstack, non a mano.
- Cose che Mirko ha chiesto la sera del 12 dicembre (con molta forza: per lui sono regole, non preferenze):
  - **Mai ritirarsi.** Prima di mollare qualsiasi cosa, chiedersi: "ho davvero finito tutte le strade, o sto prendendo
    la via facile?". Si molla solo quando non c'è più niente da provare, e lo si mostra con i dati.
  - **Una prova non basta per chiudere niente.** Il 12 dicembre Claude ha messo in panchina gli agenti dopo una sola
    prova della "pulizia" (garbage collector, solo su Node, memo `docs/memos/agenti-pulizia-runtime.md`). Mirko l'ha
    chiamata "la via più facile". Più strade, più ambienti, poi si decide.
  - **Non dargli ragione senza verificare.** Mirko si definisce incompetente: anche quando insiste o si arrabbia, quello
    che dice si controlla con codice, misure o fonti prima di accettarlo. "Hai ragione" solo con il dato in mano.
  - **Un risultato "wow" dopo poche misure va sospettato.** I risultati seri richiedono mesi. Ogni risultato grande va
    presentato con l'elenco concreto di cosa potrebbe essere sbagliato.
  - **I concorrenti sono un buon segno.** Vuole un mercato già validato e un modo diverso, più furbo, di fare la stessa
    cosa (il suo esempio: Olix rispetto a Nvidia). Un campo vuoto lo insospettisce.
  - **Teme le idee legate a un solo linguaggio di programmazione.** Per gli agenti preferisce metodi che valgano per
    tutti i programmi.
  - **Non girare in tondo e non fare troppe domande.** Portare una direzione decisa e spingerla fino in fondo. Quando dà
    un mandato preciso ("trova il modo diverso"), si lavora fino alla risposta con i numeri, dando aggiornamenti brevi.
    Il mandato vale per il lavoro che ha chiesto; un passo nuovo (come la prova 1 agenti o il passo 0 Java) vuole
    comunque il suo "sì".
  - **Non proporre di scrivere regole in CLAUDE.md al posto di lavorare.** Le regole nuove stanno qui.
  - Spiegazioni con esempi semplici (la "cantina" per la memoria spostata su disco) e nomi chiari dei concorrenti.

## 9. Agenti AI: il metodo "ricalcolare invece di conservare"

**Cosa vendiamo e a chi:** un componente software che libera la RAM delle sandbox degli agenti AI mentre l'agente
aspetta il modello. Primo cliente: app builder e agenti di codice, perché le loro sandbox tengono accesi dev server,
language server e watcher. Secondo: le piattaforme che li ospitano (E2B, Daytona, Modal). Niente licenze: pilot a
prezzo fisso, poi percentuale. Non è per le app web con un assistente che chiama solo API (non hanno sandbox), né per
gli agenti che analizzano dati in Jupyter (i dati caricati non si ricostruiscono dai file).

**Il percorso del 12 dicembre** (per non rifarlo):
1. `docs/memos/confronto-java-pagine.md`: idea "pagine" (tipo MEXT di AMD) contro Java.
2. `docs/memos/agenti-modo-diverso.md`: i concorrenti (TideSand, Ambar, AgentZip, TenonAgent, SpecBox, Blaxel, E2B...).
   Il segnale del modello e la condivisione delle pagine li fanno già.
3. `docs/memos/agenti-pulizia-runtime.md`: "pulire prima di comprimere" con il garbage collector. Misurato su Node:
   nessun guadagno (0-1%). Tolta per Node, Python non provato.
4. `docs/memos/agenti-ricalcolo.md`: **il metodo attuale.** È il memo da leggere per intero.

**Il metodo:** i programmi della sandbox che si ricostruiscono dai file (language server, test watcher, dev server) si
spengono mentre l'agente aspetta il modello. Si riaccendono, già scaldati, quando il modello annuncia il tool che li
usa. Il resto si comprime come fanno i concorrenti. Si paga con la CPU, che sui server degli agenti è quasi tutta ferma.
Vale per qualsiasi linguaggio.

**Misure** (esperimento 0, agente simulato, 3 prove per tipo [misurato, rifatto con awk];
`lab/exp0-agenti/README.md`, sezione "Misura del ricalcolo"):

| | Memoria nelle attese | Lavoro | CPU |
|---|---|---|---|
| Nessun prodotto | 377,6 MB | — | — |
| Solo compressione | 181,3 MB (−52%) | −3,7% | +1% |
| Ricalcolo + compressione (versione 2) | 81,2 MB (−78,5%; −55% rispetto alla sola compressione) | −0,2% | +36% |

**Cosa non è dimostrato:** ambiente costruito da noi, progetto piccolo, confronto contro la compressione semplice e non
contro i concorrenti migliori o lo spegnimento a timer, annuncio del tool 1,5 s prima solo ipotizzato. Le prove da fare
sono nel memo `docs/memos/agenti-ricalcolo.md`, sezione "Le prove da fare".

**Prossimo passo agenti** (serve il "sì" di Mirko, non ancora dato): prova 1 del memo, descritta lì per intero.
Misurare in 3 sandbox vere open source (OpenHands, SWE-agent, un template di app builder con dev server) quanta memoria
durante le attese sta in programmi ricostruibili. Serve un modello vero (chiave API e budget) o tracce registrate: da
chiedere a Mirko.

**KILL/CONTINUE agenti** (memo, sezione "KILL/CONTINUE"): entro il 31 gennaio 2027 si continua se la parte
ricostruibile è almeno il 25% della memoria nelle attese e il metodo usa almeno il 20% di memoria in meno (in relativo)
sia della sola compressione sia dello spegnimento a timer, senza rallentare il lavoro più del 5%. Il tempo di lavoro
deve comprendere l'attesa delle risposte dei programmi riaccesi: quello misurato oggi (−0,2%) non la comprende, quindi
non vale come prova. Se la parte ricostruibile è piccola, si prova l'idea del language server condiviso tra agenti prima
di decidere.

**Come rifare le misure:** `lab/exp0-agenti/README.md`, sezione "Come rifare le misure da zero" (progetto date-fns non
nel repo, cgroup v1, zram; il giro si lancia con `lab/exp0-agenti/script/run_ricalcolo2.sh`). Il secondo modo di fare i
conti è `lab/exp0-agenti/script/verifica_awk.sh`. Le misure di giorni diversi non si confrontano: la cache dei file
cambia (stesso README, "Attenzione ai confronti tra giorni diversi"). Il 12 dicembre la macchina si è riavviata due
volte e la zram andava ricreata.

## 10. Testo da incollare nel Project

> Leggi prima `docs/handoff.md` sul ramo `claude/memo-e-laboratorio` di `Mircoguidetti/fenvix`, poi `CLAUDE.md`.
> Le linee aperte sono due: Java (sezione 6, passo 0 dell'ordine dei lavori R7) e agenti (sezione 9, prova 1 del memo
> `docs/memos/agenti-ricalcolo.md`). L'ultima direzione che ho dato è sugli agenti.
> La riga "Idea attiva: Java" di `CLAUDE.md` è di prima: vale la sezione "Priorità e autorizzazioni" in testa al
> passaggio. Chiedimi da quale linea partire.
> Rispetta le regole della sezione 8, comprese quelle della sera del 12 dicembre. Usa gstack per ogni passo.
