# Una JVM che separa i dati caldi da quelli freddi
### Spiegazione del prodotto per investitori. Stato: pre-prodotto, 11 dicembre 2026

Ogni numero è marcato:
- **[misurato]**: misurato da noi in laboratorio;
- **[verificato]**: preso da una fonte pubblica citata;
- **[stima]**: un'ipotesi nostra.

## In una frase

Una versione della macchina virtuale Java (JVM) che fa girare gli stessi programmi Java, senza modificarli, con circa il 30% di RAM in meno. Il garbage collector riconosce da solo i dati che nessuno legge più e li mette in memoria compressa o su disco NVMe, che costano meno.

## Il problema

1. **La RAM dei server è diventata cara e scarsa.**
   - I prezzi della DRAM sono raddoppiati nel 2026.
   - Hetzner ha alzato i prezzi più volte (un server negli USA è passato da 38,99 a 120,49 €/mese).
   - OVH ha annunciato aumenti fino all'87%.
   - SK Hynix dichiara la produzione esaurita fino al 2029. [verificato]
2. **Java è il linguaggio più diffuso nei server aziendali.** In un sondaggio Azul 2026 su 2.039 aziende, il 41% usa già una JVM più efficiente per ridurre i costi del cloud. Secondo una fonte secondaria, il 43% dice che Java pesa più di metà della propria spesa di calcolo nel cloud. [verificato; il secondo dato è da fonte secondaria]
3. **Le applicazioni grandi tengono in RAM molti dati che non leggono quasi mai.** Una ricerca di Google e dell'Università del Wisconsin (OBASE, OSDI 2026) misura fino al 97% di byte freddi dentro le pagine di memoria attive. [verificato]
4. **Con Java gli strumenti esistenti non riescono a recuperare questi dati.** Sistemi come zswap, VMware Memory Tiering e AMD Mext spostano le pagine poco usate su memoria più economica. Il garbage collector di Java, però, ripassa periodicamente tutti gli oggetti vivi e riporta in RAM proprio quelle pagine, rallentando l'applicazione.
   - Nel nostro laboratorio, una JVM normale con il 75% della RAM necessaria ha ritardi "1 richiesta su 1.000" di 20-30 ms. Con tutta la RAM sono 1,8-2,2 ms. [misurato]

## La soluzione

Modifichiamo il garbage collector ZGC di OpenJDK (HotSpot, JDK 21). Il funzionamento:
1. **Misura la temperatura.** ZGC controlla già ogni lettura di un oggetto. Noi usiamo quel controllo per sapere quali oggetti vengono letti.
2. **Separa.** Gli oggetti non letti da un certo numero di cicli vengono spostati in pagine "fredde".
3. **Smette di toccarli.** Il garbage collector considera vive le pagine fredde e non le ripercorre.
4. **Fa comprimere.** Chiede al sistema operativo di comprimere le pagine fredde (oggi in RAM con zram, poi su disco NVMe).
5. **Gestisce le riletture.** Una lettura isolata la serve il sistema operativo, in 30-60 µs in 99 casi su 100 [misurato]. Una pagina fredda che torna a essere molto usata ridiventa normale.

**Sicurezza.**
- **Interruttore all'avvio:** spento, la JVM è uno ZGC normale.
- **Verifica a tre livelli nei test:**
  - i controlli di HotSpot estesi alle pagine fredde;
  - una modalità stress che rende freddi oggetti a caso;
  - una doppia marcatura che confronta il risultato con quello del garbage collector normale.
- **Test:** la suite di OpenJDK con la funzione accesa.

## Cosa abbiamo già dimostrato

Il banco di prova: un servizio cache in Java con 12 milioni di record e 20.000 richieste al secondo, su una macchina con 4 CPU e 16 GB. La RAM viene limitata e quella mancante è compressa con zram. Ogni prova è stata ripetuta 2-3 volte. [misurato]

| Configurazione | RAM | Ritardo "1 su 100" | Ritardo "1 su 1.000" |
|---|---|---|---|
| JVM normale (G1) | 100% | 46-67 µs | 1,8-2,2 ms |
| JVM normale (G1) | 75% | 1,7-1,8 ms | 20-30 ms |
| Dati freddi separati e non scansionati | 70% | 0,6-0,67 ms | **2,6-2,9 ms** |

**Limite importante.** In questa prova il programma sapeva già quali dati erano freddi: era una simulazione del meccanismo, non il prodotto. La classificazione automatica dentro la JVM non è ancora dimostrata, ed è il rischio principale. Inoltre il confronto è con il 75%, non con il 70%, e la prova va completata.

## Perché adesso

- **Il prezzo della memoria è alto:** la carenza è prevista fino al 2029. [verificato]
- **Ci sono clienti costretti a cambiare piattaforma:** Azure Spring Apps chiude il 31 marzo 2028, e i clienti di Tanzu sono scontenti dei prezzi Broadcom. [verificato]
- **I grandi cercano soluzioni:** Amazon sta riscrivendo servizi da Java a Rust per risparmiare memoria. [verificato, fonte secondaria]

## Mercato (stima, non misura)

| Passaggio | Valore | Tipo |
|---|---|---|
| DRAM dei server nel 2026 | ~197 miliardi $ (IDC 418,6 miliardi × quota server 47% di Gartner) | calcolo nostro su dati pubblicati |
| Senza la memoria per l'AI | ~100 miliardi $ | stima |
| Quota usata da Java | 20-40% → 20-40 miliardi $ | stima |
| Recuperabile dai dati freddi | ~30% → 6-12 miliardi $/anno | obiettivo del prototipo |
| Nostra parte del risparmio | 20-30% → **1-4 miliardi $/anno** | stima |

Il dato più debole è la quota di RAM dei server usata da Java. Anche dividendo tutto per dieci, il tetto resta di centinaia di milioni l'anno.

## Concorrenza

Una ricerca approfondita non ha trovato aziende che vendano questa funzione per Java. Non si possono escludere startup che lavorano senza farsi vedere.

| Chi | Cosa fa | Differenza |
|---|---|---|
| OBASE (Google con l'Università del Wisconsin) | Separa oggetti caldi e freddi, fino al 70% di RAM risparmiata | Solo C/C++, ricerca |
| TeraHeap (istituto FORTH) | Secondo heap che la JVM non scansiona | L'applicazione deve indicare i dati freddi, ricerca |
| HCSGC (Uppsala con Oracle) | Riconosce gli oggetti caldi in ZGC | Lo usa per la velocità, non per la RAM, ricerca |
| VMware Memory Tiering, AMD Mext | Memoria a livelli per pagine | Con Java il garbage collector annulla il beneficio; Mext funziona solo su AMD |
| Alibaba Dragonwell, OpenJDK, Azul | Riducono la memoria in altri modi (oggetti più piccoli, heap iniziale minore) | Non toccano i dati vivi ma inutilizzati |

**Minacce:** OpenJDK e Oracle, Azul, Google e Amazon potrebbero costruirlo internamente.

## Modello di business

Si sceglierà tra due strade dopo il primo numero del prototipo:
1. **Cloud nostro con il software dentro**, come Olix che vende il sistema completo e non solo il chip.
   - Il cliente carica il suo programma Java e noi lo facciamo girare con meno RAM.
   - Il codice non esce mai dalla nostra azienda. La licenza GPLv2 di HotSpot obbliga a pubblicare le modifiche solo se il programma viene distribuito; va confermato da un avvocato.
   - Costo per noi: diventiamo anche un'azienda di hosting.
2. **Software per chi possiede i server** (hosting, data center aziendali, cloud), pagato con una percentuale della RAM risparmiata. La parte dentro la JVM viene pubblicata; il "cervello" che migliora la classificazione resta nel nostro cloud e riceve solo statistiche.

## Difendibilità

- **Barriera tecnica:** modificare un garbage collector in modo sicuro è difficile e richiede molta verifica.
- **Fiducia:** chi ha in produzione un garbage collector modificato che funziona da mesi difficilmente lo cambia.
- **Dati:** il cervello nel cloud migliora con ogni cliente.
- **Velocità:** essere i primi in produzione.

## Rischi principali

1. **Classificazione automatica:** potrebbe sbagliare o costare troppo. È il rischio maggiore, ancora non provato.
2. **Correttezza:** un errore nel garbage collector può bloccare il programma del cliente. Mitigazione: interruttore e verifica a tre livelli.
3. **Validità generale:** i risultati vengono da un solo servizio simulato. Va provato su applicazioni reali (Cassandra, Kafka, Spring nella suite DaCapo).
4. **Prezzo:** su AWS la RAM pesa il 20-25% del costo di una macchina, quindi chi gira Java su AWS risparmia solo il 10-15% della bolletta. Il mercato vero è chi possiede i server o paga la RAM a prezzo pieno.
5. **Acquirenti:** i grandi cloud potrebbero costruirlo da soli invece di pagarlo. Sono anche i compratori più probabili dell'azienda.
6. **Licenza:** da confermare con un avvocato.
7. **Una prova tecnica ancora da fare:** verificare che il sistema operativo comprima davvero la memoria di ZGC.

## Stato e prossimi traguardi

- **Stato:** pre-prodotto. Nessun cliente e nessun contatto con clienti, per scelta: i contatti partono solo dopo un prototipo con un numero misurato.
- **Squadra:** il fondatore guida le decisioni; il software lo costruisce Claude, un agente AI di programmazione.
- **15 febbraio 2027:** la JVM modificata fa girare il servizio di prova, senza modifiche al servizio, con il 70% della RAM e un ritardo "1 su 1.000" ≤ 5 ms, con classificazione automatica.
- **15 marzo 2027, verifica di continuazione:** se la JVM modificata non è almeno 2 volte migliore della JVM normale a parità di RAM, l'idea torna in discussione con le alternative.

## Domande per chi valuta

1. Il problema (RAM cara + garbage collector che impedisce di usare memoria più economica) è abbastanza doloroso da far cambiare JVM o piattaforma a un'azienda?
2. Quale delle due strade di vendita è più forte per un'azienda che scala?
3. La stima di mercato regge? Qual è l'ipotesi più debole?
4. Quanto è credibile che OpenJDK, Azul o un grande cloud arrivino prima?
5. Mancano rischi in questa lista?

## Fonti principali

- OBASE: https://arxiv.org/abs/2603.00378
- TeraHeap: https://github.com/jackkolokasis/teraheap
- HCSGC: https://pldi20.sigplan.org/details/pldi-2020-papers/17/Improving-Program-Locality-in-the-GC-using-Hotness
- Sondaggio Azul 2026: https://www.businesswire.com/news/home/20260210972138/en/Azul-2026-State-of-Java-Survey-Report-62-of-Enterprises-Now-Leverage-Java-to-Power-AI-Functionality-41-Rely-on-High-Performance-Java-Platforms-to-Reduce-Cloud-Compute-Costs
- Mercato DRAM: https://www.idc.com/resource-center/blog/semiconductor-market-to-surge-past-the-trillion-dollar-threshold-ai-infrastructure-drives-market-growth/ · https://www.gartner.com/en/documents/8042733
- Prezzi: https://docs.hetzner.com/general/infrastructure-and-availability/price-adjustment/ · https://techzine.eu/news/infrastructure/143524/ovhcloud-warns-price-hikes-of-up-to-87-due-to-memory-shortage · https://9to5google.com/2026/10/28/ramageddon-sk-hynix-earnings-call-2030/
- VMware Memory Tiering: https://blogs.vmware.com/cloud-foundation/2026/10/30/why-vmware-memory-tiering-is-not-just-swapping-to-nvme/
- AMD Mext: https://nand-research.com/mext-predictive-memory-software-to-control-dram-costs/
- Azure Spring Apps: https://docs.azure.cn/en-us/spring-apps/basic-standard/retirement-announcement
- Versioni di Java in produzione (Datadog): https://www.datadoghq.com/state-of-java/
- DaCapo: https://dacapobench.org/
