# Una JVM che separa i dati caldi da quelli freddi
### Spiegazione del prodotto per investitori — versione 2, 11 dicembre 2026. Stato: pre-prodotto

Ogni numero è marcato: **[misurato]** = misurato da noi in laboratorio; **[verificato]** = fonte pubblica citata; **[stima]** = ipotesi nostra.

**Cosa è cambiato dalla versione 1**, dopo una prima valutazione esterna ("KEEP condizionato"):
- corretto un errore di calcolo sul risparmio;
- la stima di mercato dall'alto è sostituita da un calcolo per cliente;
- il modello "cloud nostro" è abbandonato;
- aggiunti un primo traguardo tecnico misurabile e una matrice di confronto più ampia;
- la sezione finale risponde una per una alle obiezioni ricevute.

## In una frase

Una JVM che fa girare gli stessi programmi Java, senza modificarli, con meno RAM fisica. Il garbage collector riconosce da solo gli oggetti vivi che nessuno legge e li mette in memoria compressa (e in futuro su NVMe). È pensata per i programmi che tengono enormi quantità di dati in memoria ma ne usano solo una parte.

## Il problema

1. **La memoria è diventata la voce principale del costo di un server.**
   - Memoria al 59% del costo di un server (Gartner, maggio 2026); quasi 40% per un server CPU con 1 TB (SemiAnalysis). [verificato]
   - Moduli da 64 GB a contratto: 927 $ nel primo trimestre 2026, 1.586 $ previsti da Citi per il quarto. [verificato]
   - SK Hynix dichiara la produzione esaurita fino al 2029. [verificato]
   - Il prodotto deve comunque convenire anche se i prezzi scendono: il beneficio è fare lo stesso lavoro con meno memoria fisica.
2. **I programmi Java con molti dati tengono in RAM oggetti vivi che non leggono quasi mai,** e il garbage collector li tocca periodicamente.
   - Il problema è così noto che diversi produttori hanno costruito a mano soluzioni fuori dall'heap per sfuggire al garbage collector: Ehcache BigMemory, IBM WebSphere eXtremeScale, Ignite/GridGain, opzione fuori dall'heap di Red Hat Data Grid. [verificato]
   - Ognuna funziona solo per il proprio prodotto e ha dei costi: per esempio i dati fuori dall'heap non compaiono nei dump della memoria.
3. **Gli strumenti che spostano le pagine poco usate su memoria più economica non funzionano con Java,** perché il garbage collector riporta in RAM quelle pagine. Gli strumenti sono zram/zswap, VMware Memory Tiering e AMD Mext. Nel nostro laboratorio, una JVM normale con il 75% della RAM necessaria arriva a 20-30 ms sul ritardo "1 richiesta su 1.000"; con tutta la RAM, a 1,8-2,2 ms. [misurato]

## La soluzione

Modifichiamo ZGC, il garbage collector generazionale di OpenJDK (HotSpot JDK 21). È lo stesso disegno diventato predefinito in JDK 23 e unico da JDK 24.

1. **Misura la temperatura.** ZGC controlla già ogni lettura di un oggetto: usiamo quel controllo per sapere cosa viene letto.
2. **Separa.** Gli oggetti non letti da un certo numero di cicli vanno in pagine fredde. Le pagine sono di due tipi:
   - **chiuse:** i freddi puntano solo ad altri freddi; queste vengono compresse;
   - **aperte:** contengono riferimenti verso oggetti non freddi; restano in RAM.
3. **Smette di toccarle.** Il garbage collector considera vive le pagine fredde e non le ripercorre.
4. **Fa comprimere.** Il sistema operativo comprime le pagine chiuse.
5. **Gestisce le riletture e le scritture.** Una lettura isolata la serve il sistema operativo, in 30-60 µs in 99 casi su 100 [misurato con zram; NVMe da misurare a parte]. Una pagina fredda riletta in buona parte, o scritta, torna pagina normale.

**Sicurezza.**
- **Interruttore all'avvio:** spento, la JVM è uno ZGC normale.
- **Verifica nei test, su tre livelli:**
  - i controlli di HotSpot estesi alle pagine fredde;
  - una modalità stress che rende freddi oggetti a caso;
  - una doppia marcatura che confronta il risultato con quello del garbage collector normale.
- **Test:** la suite di OpenJDK con la funzione accesa.

## Cosa abbiamo già dimostrato e cosa no

Il banco di prova: un servizio cache in Java con 12 milioni di record, 20.000 richieste al secondo, su una macchina con 4 CPU e 16 GB. La RAM mancante è compressa con zram. Ogni prova è stata ripetuta 2-3 volte. [misurato]

| Configurazione | RAM | "1 su 100" | "1 su 1.000" |
|---|---|---|---|
| JVM normale (G1) | 100% | 46-67 µs | 1,8-2,2 ms |
| JVM normale (G1) | 75% | 1,7-1,8 ms | 20-30 ms |
| G1 con i dati freddi tenuti fuori dall'heap (classificazione nota) | 70% | 0,6-0,67 ms | 2,6-2,9 ms |

**Cosa dice:** se i dati freddi sono separati e il garbage collector non li tocca, con meno RAM il ritardo "1 su 1.000" resta vicino a quello con RAM piena. È circa 10 volte meglio della JVM normale con poca RAM, e solo il 18-61% peggio che con RAM piena.

**Cosa non dice:**
- In questa prova i dati freddi erano noti in anticipo: è una simulazione del meccanismo, non il prodotto. La classificazione automatica non è dimostrata, ed è il rischio principale.
- Il confronto è con il 75% di RAM, non con il 70%.
- Il valore "1 su 100" con il 70% di RAM è 9-14 volte quello con RAM piena. Viene soprattutto da rari blocchi lunghi, su cui si può lavorare. Il prodotto è per programmi che tollerano qualche millisecondo sul "1 su 1.000".

## Traguardi tecnici

1. **Primo traguardo (data indicativa: 31 gennaio 2027).** La classificazione automatica dentro la JVM ottiene almeno l'80% del risparmio della classificazione nota, sul servizio di prova. Se non ci riesce, ci si ferma.
2. **Secondo traguardo (15 marzo 2027).** Matrice di confronto:
   - RAM al 100%, 90%, 80% e 70%;
   - ZGC normale, G1 normale, la nostra versione e Azul Prime (solo test interni: le versioni Stream di Azul sono gratuite per la valutazione, i confronti non si pubblicano senza permesso);
   - ritardi tipico, "1 su 100" e "1 su 1.000"; throughput, CPU e memoria fisica reale;
   - zram e NVMe separati; passaggio a JDK 25.

   Obiettivo: almeno il 20-30% di memoria fisica in meno, CPU in più sotto il 5%, ritardi entro i limiti del programma. Soglia di stop: se non siamo almeno 2 volte meglio di ZGC e G1 normali a parità di RAM, l'idea torna in discussione.
3. **Terzo traguardo.** Programmi reali (Cassandra, Kafka, Spring, H2 della suite DaCapo), poi i primi clienti pilota.

## Il cliente e il valore per lui

Il cliente è chi **possiede o affitta server con molta memoria** e ci fa girare programmi Java con grandi quantità di dati: cache, data grid, motori di analisi, applicazioni aziendali con grandi dataset in memoria. Non i normali microservizi.

**Quanto vale per lui (calcolo nostro su prezzi verificati):**
- **Server di proprietà con 1 TB di RAM:** −30% sono 300 GB, a 14-25 $/GB a contratto. Fanno 4.300-7.400 $ di memoria evitata per server, e 4-7 milioni $ per un parco di 1.000 server a ogni rinnovo dell'hardware. [stima]
- **Peso sul costo del server:** con la memoria al 40-59% del costo, −30% di RAM vale al massimo −12-18%. Il valore reale è minore, perché l'heap Java non è tutta la RAM del server. [stima]
- **Su AWS:** nelle macchine con molta memoria la RAM è circa il 43% del prezzo (r7i.xlarge 0,2646 $/h con 32 GB contro c7i.xlarge 0,1785 $/h con 8 GB), quindi −30% di RAM vale fino al −13% circa. Nelle macchine generiche (circa 23% di RAM) solo il 6-7%: non sono il nostro bersaglio. [verificato sui prezzi; il risparmio è una stima]
- **La memoria risparmiata diventa un risparmio vero solo se il cliente** compra server con meno RAM al rinnovo, ci mette più programmi, oppure sceglie macchine più piccole nel cloud. L'agente sul server misura la memoria effettivamente liberata.

**Cosa resta aperto:** quante organizzazioni adatte esistono. Non abbiamo ancora un elenco con nomi e prove pubbliche.

## Modello di business

- **JVM installata dal cliente**, sui suoi server.
- **Prezzo:** una percentuale del risparmio verificato dall'agente, con un minimo annuo. Niente licenza per core o per server.
- **Il cloud nostro è abbandonato:** capitale, gestione dei server e margini da hosting non servono a un vantaggio che sta nel software. Anche Olix vende i suoi rack ai data center e non gestisce un cloud.
- **Licenza:** HotSpot è GPLv2 con Classpath Exception. Chi riceve la JVM modificata ha diritto al sorgente delle modifiche. Il valore non si basa sul codice segreto, ma su affidabilità, supporto, versioni certificate e specializzazione. *Da far confermare a un avvocato.*

## Concorrenza

Una ricerca approfondita non ha trovato aziende che vendano la separazione caldo/freddo dentro la JVM; non si escludono startup che lavorano senza farsi vedere.

| Chi | Cosa fa | Differenza |
|---|---|---|
| Azul Prime | JVM commerciale; heap elastico | L'heap elastico restituisce la memoria **non usata** quando il garbage collector ha poco lavoro; non tocca gli oggetti vivi ma freddi |
| TeraHeap (FORTH) | Secondo heap non scansionato, fino a 4,6 volte meno DRAM in prove con Spark | Servono indicazioni dall'applicazione; ricerca |
| HCSGC (Uppsala con Oracle) e lavoro del 2024 | Classificazione caldo/freddo in ZGC | Per la località, non per la RAM; ricerca. È una base da cui partire |
| OBASE (Google/Wisconsin, 2026) | Fino al 70% di memoria in meno con 2-5% di costo | Solo C/C++; ricerca |
| Ehcache BigMemory, IBM eXtremeScale, Ignite | Dati fuori dall'heap | A mano, ognuno per il proprio prodotto |
| zram/zswap, VMware Memory Tiering, AMD Mext | Memoria a livelli per pagine | Con Java il garbage collector riporta in RAM le pagine |
| Ridimensionare le macchine (Google Cloud e altri) | Togliere la memoria in eccesso | Non aiuta quando la memoria è piena di oggetti vivi |

**Minacce:** OpenJDK e Oracle, Azul, Google, Amazon potrebbero farlo internamente.

## Difendibilità

- **Oggi è bassa:** la ricerca esiste e un team esperto potrebbe replicare il lavoro.
- **Dove si costruisce:**
  1. affidabilità dimostrata in produzione: chi ha una JVM che funziona da mesi non la cambia volentieri;
  2. specializzazione sui programmi con enormi dati vivi poco letti;
  3. arrivare primi a un risultato misurato su quel segmento.
- Non ci affidiamo a un "cervello" segreto.

## Squadra

- Il fondatore guida le decisioni; il prototipo lo costruisce Claude, un agente AI di programmazione.
- Per andare in produzione serve una persona esperta di garbage collector: è un traguardo esplicito dopo il primo traguardo tecnico. Il numero misurato è ciò che serve per attirarla.

## Contatti con i clienti

- Fino al primo traguardo, solo ricerca su dati pubblici.
- Dopo il primo traguardo: tre organizzazioni con programmi Java ad alto consumo di memoria, dati reali sulle loro bollette, e un pilota a pagamento oppure un accordo subordinato ai risultati tecnici.

## Rischi principali

1. **Classificazione automatica:** non ancora dimostrata. È il rischio maggiore.
2. **Correttezza:** saltare le pagine fredde senza perdere riferimenti; scritture negli oggetti freddi.
3. **Numero di clienti adatti:** non ancora provato con nomi.
4. **Risparmio reale:** la memoria risparmiata va trasformata in una spesa più bassa.
5. **Squadra:** serve un esperto di garbage collector per la produzione.
6. **Grandi concorrenti:** potrebbero arrivare prima.
7. **Licenza:** da confermare con un avvocato.
8. **Prova tecnica da fare:** verificare che il sistema operativo comprima davvero la memoria di ZGC.

## Risposte alla prima valutazione

D = difesa, C = cambiamento.

| Obiezione | Risposta |
|---|---|
| Classificazione non dimostrata | **C.** Primo traguardo: almeno l'80% del risparmio della classificazione nota; altrimenti stop. |
| Manca il confronto con ZGC | **D.** Già previsto. **C:** matrice allargata (vedi Traguardi). |
| Errore di calcolo (6-7,5%, non 10-15%) | **C.** Corretto. **D:** vale per le macchine generiche; con molta memoria −12-18% al massimo. |
| Mercato sovrastimato | **C.** Stima dall'alto abbandonata; calcolo per cliente. |
| Latenza peggiore che con RAM piena | **D.** Il confronto giusto è a parità di RAM (circa 10 volte meglio sul "1 su 1.000"). **C:** segmento che tollera qualche ms. |
| Scritture negli oggetti freddi | **C.** Una scrittura riporta la pagina a normale. |
| zram e NVMe diversi | **C.** Misurati separatamente; oggi si promette solo zram. |
| JDK 25 | **D.** Già su ZGC generazionale; JDK 21 è il 40% della produzione (Datadog). **C:** porting a JDK 25 nel secondo traguardo. |
| Azul | **D.** L'heap elastico risolve un altro problema. **C:** Azul nei test interni. |
| Cloud nostro | **C.** Abbandonato. |
| "Cervello segreto" debole | **C.** Tolto dalle difese. |
| Serve un esperto di garbage collector | **D.** Prima il numero, poi l'esperto. **C:** traguardo esplicito. |
| Contatti con i clienti subito | **D.** Anche nei traguardi proposti dall'investitore la prova tecnica viene prima. **C:** ricerca pubblica subito, contatti dopo il primo traguardo. |
| Specializzazione | **D.** Era già il cuneo. **C:** posizionamento più stretto. |

## Domande per chi valuta

1. Le risposte sopra reggono? Quale è ancora debole?
2. Il segmento (programmi Java con enormi dati vivi poco letti) è abbastanza grande da sostenere un'azienda?
3. Il prezzo a percentuale del risparmio verificato, con un minimo annuo, è credibile per questi clienti?
4. Mancano rischi?

## Fonti principali

- OBASE: https://arxiv.org/abs/2603.00378
- TeraHeap: https://github.com/jackkolokasis/teraheap
- HCSGC: https://pldi20.sigplan.org/details/pldi-2020-papers/17/Improving-Program-Locality-in-the-GC-using-Hotness
- Azul, heap elastico: https://docs.azul.com/prime/Heap-Size · versioni Stream: https://www.azul.com/blog/azul-platform-prime-stream-builds-are-now-free-for-evaluation-development-and-testing/
- ZGC: https://openjdk.org/jeps/474 · https://openjdk.org/jeps/490
- Versioni di Java in produzione: https://www.datadoghq.com/state-of-java/
- Prezzi AWS: https://www.devzero.io/instances/aws/r7i.xlarge · https://www.doit.com/compute/spot/us-east-1/c7i.xlarge
- Memoria sul costo dei server: https://newsletter.semianalysis.com/p/ai-server-cost-analysis-memory-is · https://www.shi.com/campaign/server-memory
- Prezzi dei moduli: https://counterpointresearch.com/de/reports/memory-price-tracker-april-2026
- Dati fuori dall'heap: https://www.ehcache.org/documentation/2.7/bigmemory/ · https://www.ibm.com/support/knowledgecenter/SSTVLU_8.6.1/com.ibm.websphere.extremescale.doc/cxsjvmtune.html · https://www.gridgain.com/docs/8.7.6/perf-troubleshooting-guide/memory-tuning
- Carenza di memoria: https://9to5google.com/2026/10/28/ramageddon-sk-hynix-earnings-call-2030/
- DaCapo: https://dacapobench.org/
