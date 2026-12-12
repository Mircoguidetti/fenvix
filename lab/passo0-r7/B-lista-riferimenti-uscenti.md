# Passo 0 (R7), parte B: lista dei riferimenti uscenti sulla NameNode a 8M file

Data: 12 dicembre 2026. Metodo: gstack `plan-eng-review` seguito a mano (lo script di avvio di gstack è bloccato dalla modalità automatica di questa sessione).

**Cosa vendiamo e a chi:** meno RAM per le applicazioni Java con heap grandi (qui la NameNode di HDFS), ad aziende che pagano i server.

## Risposta breve

1. **La lista ha 8,40 milioni di voci.** Quasi tutte puntano ai BlockInfo (i blocchi, caldi). Costa 67,2 MB a 8 byte per voce, 33,6 MB a 4 byte, **8,4 MB** se ogni pagina tiene i bersagli in ordine e scrive solo la distanza dal precedente (1,0 byte per voce) [misurato + calcolo, due modi].
2. **Il 96,1% delle pagine dell'heap contiene almeno un bersaglio** (1.626 pagine su 1.692) [misurato, due modi]. Con R6-A ("i bersagli non si spostano") quasi tutto l'heap resterebbe fermo. È un rischio serio per R6-A, da guardare nel passo 1.
3. **Scoperta in più: la misura vecchia contava due volte 39,2 MB di nomi.** Molti file hanno lo stesso nome (per esempio `part-m-00196`), e la NameNode tiene un solo array per quel nome. Il freddo vero del caso Yahoo è 1.082,1 MB, non 1.121,3 MB [misurato, due modi].

Effetto sul caso Yahoo (configurazione D6, RSS 5.261,8 MB, soglia 20% = 1.052,4 MB) [calcolo, due modi]:

| Caso | Senza lista | Con lista ordinata (8,4 MB) |
|---|---|---|
| Disco, conto vecchio | 21,31% | 21,15% |
| **Disco, conto corretto** | **20,57%** (+29,7 MB) | **20,41%** (+21,3 MB) |
| Compressione per oggetti, conto vecchio | 20,06% | 19,90% |
| **Compressione per oggetti, conto corretto** [stima: rapporto non rimisurato] | **19,36%** | **19,20%** (−42,2 MB) |

Il disco resta sopra il 20% anche con la lista. La compressione per oggetti scende al 19,2%: è un buon risultato, vicino alla soglia (mancano 42 MB, lo 0,8% della RSS). Come arrivarci è nella sezione "Come arrivare al 20%".

## Come è stato misurato

La copia della memoria vecchia non era nel repo (era stata cancellata dopo l'analisi), quindi l'ho rifatta con lo stesso metodo:
- Hadoop 3.5.0 ufficiale (controllo SHA-512 uguale a quello di Apache), JDK 21, ZGC generazionale, Xmx8g;
- catalogo sintetico da 8.000.000 di file e 12.000.000 di blocchi, il 30% caldo (`gen_fsimage_xml.py`, `FPD=200 HOTD=6`, come `queue3.sh`);
- carico di `NNDriver.java`: 20 DataNode finte, block report ogni 20 s, 500 letture al secondo, 0 errori;
- istantanea con `snapshot.py` dopo 120 s di carico.

**Controllo che sia la stessa istantanea:** `analyze_hprof.py` dà gli stessi byte freddi della misura vecchia, uguali al byte (1.069.342.856), e gli stessi conteggi (5,6 M file freddi, 28.000 cartelle). Il totale vivo è diverso (3,73 GB contro 4,44 GB) perché dipende dal momento del GC; il freddo no. File: `risultati/analysis_S8_rifatto.json`.

### Programmi (in `script/`)

| Programma | Cosa fa |
|---|---|
| `outrefs.py` | dall'heap dump: per ogni oggetto freddo, i campi che puntano fuori dal freddo; i freddi messi in fila per indirizzo e tagliati in pagine da 2 MB; bersagli distinti per pagina e in tutto; classe e pagina vera dei bersagli |
| `check_pages.sh` | **secondo modo** (awk e sort, non Python) sugli stessi dati: rifà pagine, voci e pagine con bersaglio |
| `xml_refs.py` | **secondo modo** indipendente dall'heap: dal catalogo XML prevede i riferimenti a genitori e blocchi |
| `list_size.py`, `list_size.sh` | dimensione della lista in tre codifiche (Python e awk) |
| `names_shared.py` | quanti nomi sono condivisi tra file |
| `calc_margine.py`, `calc_margine.awk.sh` | percentuali e margini (Python e awk) |

Definizioni del freddo, uguali a quelle di `analyze_hprof.py`:
- **L2** = per ogni file freddo: INodeFile + nome + array dei blocchi;
- **L3** = L2 + le cartelle data fredde (oggetto, nome, ArrayList dei figli e il suo array). È il "tutto il freddo" del passaggio di consegne.

## Risultati in dettaglio

### Riferimenti uscenti (L3) [misurato]

| Campo | Riferimenti | Bersagli |
|---|---|---|
| `BlockInfo[]` → BlockInfo | 8.400.000 | 8.400.000 BlockInfoContiguous |
| `INodeFile.features` | 5.600.000 | **1** (array condiviso, sempre lo stesso) |
| `INodeDirectory.features` | 28.000 | lo stesso array |
| `INodeDirectory.parent` | 28.000 | 2.000 cartelle delle tabelle |
| **Totale** | **14.056.000** | **8.402.001 distinti** |

- Bersagli distinti sommati pagina per pagina (517 pagine fredde): **8.402.539**. È la dimensione della lista.
- `INodeFile.next` (la catena della tabella degli INode) è **sempre null** in questa istantanea, quindi non punta fuori. Motivo probabile: gli id sono consecutivi e la tabella è abbastanza grande da non avere collisioni [non verificato nel codice]. Con le cancellazioni può cambiare: è una delle misure del passo 1.
- Con L2 (senza le cartelle) i riferimenti uscenti sono 19,6 milioni: si aggiungono 5,6 milioni di `parent` verso le cartelle data. Mettere via anche le cartelle (L3) li fa sparire.

**Controllo con il catalogo XML** (`xml_refs.py`, non legge l'heap): prevede 8.400.000 riferimenti ai blocchi, 5.600.000 ai genitori (L2) e 28.000 dalle cartelle (L3). Sono **uguali** a quelli trovati nell'heap.

**Controllo in awk** (`check_pages.sh`): 14.056.000 riferimenti, 517 pagine, 8.402.539 voci, 8.402.001 bersagli, 1.626 pagine con bersaglio. **Uguali** al Python. Per L2: 19.600.000, 492, 8.438.760, 8.428.001, 1.626, anche questi uguali.

### Dimensione della lista (L3) [calcolo, due modi]

| Codifica | Byte |
|---|---|
| 8 byte per voce (indirizzo intero) | 67.220.312 |
| 4 byte per voce (basta fino a 32 GB di heap) | 33.610.156 |
| Ordinata, distanza dal precedente a lunghezza variabile | **8.420.361** (1,002 byte per voce) |

Attenzione: la codifica ordinata è così piccola perché i BlockInfo di file vicini stanno vicini in memoria. Succede perché il catalogo è caricato tutto insieme all'avvio. Su una NameNode vera, dopo anni di file creati e cancellati, i blocchi possono essere più sparsi e la lista più grande. **Non verificato.** Al peggio si torna a 4 byte per voce (33,6 MB).

### Pagine dell'heap con un bersaglio [misurato, due modi]

Sono **1.626 su 1.692** le pagine da 2 MB con oggetti vivi (96,1%). Questo vale per la disposizione di oggi, con caldo e freddo mescolati. Nel prodotto il freddo va nelle sue pagine, ma i BlockInfo restano sparsi nelle pagine calde. Quindi con R6-A quasi nessuna pagina calda potrebbe essere compattata. Le pagine vive sono contate dall'indirizzo degli oggetti nell'heap dump; giovani e vecchie non si distinguono: l'heap dump fa prima un GC completo.

Una strada alternativa, da valutare nel passo 1 (**non verificata**): i BlockInfo sono già tenuti vivi dalla mappa dei blocchi (calda). Allora la lista non serve per tenerli vivi, ma solo per aggiornare i campi quando un BlockInfo si sposta. Si potrebbe lasciarli spostare e correggere i campi della pagina chiusa solo quando la pagina si riapre. Va controllato nel codice di ZGC.

### Nomi contati due volte [misurato, due modi]

- 5.600.000 file freddi usano **4.200.800 nomi distinti**. 800 nomi (per esempio `part-m-00196`) sono condivisi da molti file.
- `analyze_hprof.py` contava il nome una volta per file: **39.202.000 byte di troppo**. Il freddo distinto L2 è 1.030.140.856 byte (non 1.069.342.856). Il freddo L3 è 1.082.108.856 byte (non 1.121.310.856).
- Il secondo modo, `cold_from_xml.py`, faceva lo stesso errore, perché conta un nome per file. Per questo i due modi coincidevano al byte.
- 750 nomi (20.800 byte) sono usati anche da file caldi: li ho tolti dal freddo.
- La compressione per oggetti (rapporto 19,04) è stata misurata su byte che contenevano questi doppioni. I doppioni si comprimono molto bene, quindi il rapporto vero può essere un po' più basso. **Da rimisurare** (serve `zstandard` in Python).

## Come arrivare al 20% con la compressione per oggetti

Ci mancano 42,2 MB. Leve, con i numeri:
1. **Togliere il remembered set dalle pagine fredde:** +0,6 punti [stima dal codice di ZGC, passaggio di consegne]. Porta a circa 19,8%.
2. **Rimisurare il rapporto per oggetti sui byte senza doppioni**, con il dizionario di zstd: può salire o scendere, non è misurato.
3. **Disco veloce per le pagine meno lette, compressione per le altre:** il disco da solo dà 20,41% con la lista.
4. **Lista più piccola:** se la strada alternativa sopra funziona, la lista non serve (fino a +8,4 MB).

## Cosa resta da fare (non in questo passo)

- Aggiornare il memo con questi numeri: si fa solo con gstack office-hours, quando Mirco lo decide.
- Le tre misure del passo 1 (frammentazione con R6-A, `next` con le cancellazioni, pagine riaperte).
- Rimisurare la compressione per oggetti sui byte senza doppioni.
