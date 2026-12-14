# L'idea Java (fenvix-java) alle 12 domande — 14/12/2026

Generato con gstack `/office-hours` (modalità Startup, lavoro autonomo autorizzato da Mirko con "avvia"), poi passato al
revisore esterno (seconda opinione: un'altra istanza di Claude, contesto nuovo). Esito della revisione e correzioni in
fondo. Solo ricerca e lettura: niente codice del prodotto, niente esperimenti.

Etichette: **[misurato]**, **[calcolo]** (programma salvato + secondo modo), **[codice]**, **[fonte]**, **[venditore]**,
**NON VERIFICATO** (all'inizio della frase, per ogni stima mia).

Dove stanno le cose: memo e fonti di questo giro su `claude/agenti`; le fonti `W…`, `RB…` e i calcoli `W1_*` sono sul
ramo `claude/festive-planck-nqs3n9` (`docs/ricerca-idee/`); le misure del laboratorio Java sul ramo
`claude/memo-e-laboratorio` (`lab/exp1-pageout/`, `lab/exp2b-namenode-20/`, `lab/exp3-spark/`). Fonti nuove:
`docs/ricerca-idee/fonti/java-12-domande/J*.txt`.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato:** che le funzioni gratuite di OpenJDK (JEP 346, 351, 546, bozze G1) lavorano sulla memoria vuota e non
  sugli oggetti vivi freddi (lette le JEP e gli articoli InfoQ); che Clove separa caldo e freddo per oggetto in ZGC/JDK 21
  (letto il paper); l'heap della NameNode di LinkedIn (380 GB, 1,1 miliardi di oggetti); il valore in $ della RAM
  liberabile su quella NameNode (calcolo in due modi); che Azul non pubblica i ricavi.
- **NON verificato:** i ricavi di Azul (solo una stima di terzi); il prezzo di MEXT; quanta parte dei job Spark tiene
  oggetti nell'heap; il tempo e il costo per costruire la JVM modificata (stima mia); che un cliente paghi; se TeraHeap
  batte G1 a metà DRAM (è la prova proposta).
- **Nota di contesto:** il `CLAUDE.md` del ramo `claude/agenti` dice "Idea attiva: agenti AI"; la riga "Idea attiva: Java"
  è del `CLAUDE.md` più vecchio. Questo memo verifica l'idea Java su richiesta di Mirko; non cambia l'idea attiva (è una
  decisione grande, la prende Mirko).

## In una riga: cosa vendiamo e a chi

Una JVM (OpenJDK modificata) che tiene gli oggetti Java freddi fuori dal lavoro del garbage collector, così Linux li
comprime o li sposta su NVMe; la compra chi paga i server per applicazioni Java con heap grandi e pieni di dati letti
di rado (Spark con cache nell'heap, cache e grafi Java, NameNode), on-prem, in hosting o in cloud con NVMe locale.
Pilot a prezzo fisso, poi percentuale della RAM non pagata. Ogni numero fuori da questa riga non si conta.

## Verdetto (mia responsabilità)

**Va avanti, ma con l'angolo cambiato.** Nessun dato trovato oggi uccide l'idea: non esiste un prodotto che faccia
questo, le soluzioni gratuite di Java restituiscono solo la memoria *vuota*, e i prodotti a pagine (MEXT/AMD, VMware,
zswap) falliscono proprio sugli oggetti Java, come abbiamo misurato. Ma due fatti nuovi cambiano la strada:

1. **La NameNode non è un mercato, è solo un banco di prova.** Anche la NameNode più grande pubblicata (LinkedIn, heap
   380 GB) libererebbe RAM per circa **1.400-7.000 $ una tantum** per la coppia attiva+standby, o **1.700-5.900 $
   l'anno** in noleggio [calcolo, `docs/ricerca-idee/calcoli/J_namenode_valore.*`]. La nostra quota: **500-1.800 $
   l'anno**. Non paga un pilot.
2. **La tecnica è già stata dimostrata dalla ricerca, in pubblico.** TeraHeap (ASPLOS 2023) usa 1,3-4,6 volte meno
   DRAM su Spark [fonte: W4002]; Clove (maggio 2026) separa caldo e freddo per oggetto dentro ZGC/OpenJDK 21 senza
   cambiare il codice dell'applicazione [fonte: J06]. Quindi "si può fare?" ha già una risposta parziale; la domanda
   vera è "chi lo trasforma in un prodotto che un'azienda installa e paga?".

L'angolo giusto, oggi: **Spark (e cache Java) con dati in cache nell'heap, su server propri o in hosting, dove la RAM
rincarata pesa e i prodotti a pagine non funzionano.** La NameNode resta il banco di prova tecnico già pronto.

**Prova successiva (serve il "sì" di Mirko):** la prova TeraHeap del giro W1, a €0, che dà un numero (domanda 10).

---

## 1. Concorrenti e incassi (cloud compresi)

| Chi | Cosa fa sulla memoria | Fa la nostra cosa? | Incassi |
|---|---|---|---|
| **Azul** (Prime, Core) | JVM commerciale; heap elastico; "ridurre i costi cloud" [fonte: J01] | No: restituisce memoria non usata, non quella usata ma ferma [fonte: memo `idee-stile-olix.md`, ramo memo-e-laboratorio, "Concorrenza"] | **Non pubblici.** Stima di GetLatka 58,5 M$/anno [fonte: J13, stima di terzi, NON VERIFICATA]. Maggioranza comprata da Thoma Bravo (nov. 2025), cifra non pubblica [fonte: J10]. Cresce soprattutto come uscita da Oracle (Ausgrid: licenze −80%) [fonte: J01] |
| **Oracle** Java SE Subscription | Licenza e supporto | No | Non riportati a parte nei conti Oracle. Nel 2026 audit più duri e listino tagliato fino al 94% sotto i 3.000 dipendenti [fonte: J08, solo il riassunto è leggibile] |
| **OpenJDK gratis** (Oracle, Red Hat, Amazon Corretto, Microsoft) | Restituire memoria vuota: JEP 346 (G1), JEP 351 (ZGC), SoftMaxHeapSize; **nuovo**: ZGC heap adattivo (JEP 546, in JDK 28, esce il 9/3/2027, spento di default) [fonte: J02, J04]; G1 heap automatico (bozza) [fonte: J03]; G1 restituzione a tempo (bozza, −15-45% di memoria "committed" quando l'app è ferma) [fonte: J05]; Compact Object Headers −22% di heap in SPECjbb [fonte: W1032] | **No.** Tutte lavorano sulla memoria *vuota* o sulla dimensione degli oggetti; nessuna smette di visitare gli oggetti vivi freddi. Ricerca di JEP sul tema: nessuna trovata (ricerca negativa, non prova) | Gratis |
| **Rightsizing Kubernetes** (ScaleOps, CloudBolt/StormForge, Cast AI) | Scelgono heap e limiti del container | No: tagliano lo spreco di configurazione, non il freddo vivo [fonte: D042, D043] | Non letti |
| **Memoria a pagine**: AMD MEXT (3,99 $/GB/anno, NON VERIFICATO), VMware Memory Tiering, Meta TMO, zswap/MGLRU | Spostano pagine fredde su NVMe | **No per Java con oggetti**: il GC rilegge tutto e riporta in RAM il 100% delle pagine [misurato, `lab/exp1-pageout/RISULTATI.md`, `lab/exp3-spark/README.md`]. Sì per i `byte[]` (Spark DataFrame): lì bastano loro | MEXT: prezzo di listino da una sola fonte letta in riassunto |
| **Ricerca** | TeraHeap (FORTH, Red Hat; JDK 8/17, solo Parallel GC; serve un aiuto da Spark) [fonte: W4002, RB001, RB004]; **Clove** (ZGC, OpenJDK 21, senza cambiare l'app; ma per CXL, non NVMe) [fonte: J06]; FlexHeap (G1, JDK 21) [fonte: W1049]; MemLiner, Semeru, HCSGC, Panthera | Sì, nei prototipi | Nessuno: non sono prodotti |
| **Cloud** (AWS, Azure, Google) | Non vendono una JVM che faccia questo; AWS fa pagare la memoria degli executor a parte (EMR Serverless) [fonte: W4023] | No (trovato) | — |

**Lettura:** il mercato "pagare per una JVM diversa" esiste (Azul), ma è piccolo in valore pubblico e guidato dalla
licenza Oracle, non dalla RAM. Il mercato "pagare per meno RAM" esiste ed è caldo (MEXT comprata da AMD nel 2026, VMware),
ma lavora a pagine e non vede gli oggetti.

## 2. Mercato, chi paga, prove

- **Chi paga:** il responsabile della piattaforma dati che paga le macchine (Spark su server propri, in hosting, EMR/
  Kubernetes con NVMe locale). Nel cloud la RAM pesa il 45-48% del prezzo dell'istanza [calcolo, W1, ramo festive].
- **Prova che si paga per la RAM:** MEXT vende a GB [venditore, NON VERIFICATO il prezzo]; AMD l'ha comprata; Hetzner e
  OVH hanno alzato i prezzi dei server del 28-149% nel 2026 [fonte: W1014, W1018, W1027, W4010].
- **Prova che si paga per una JVM diversa:** Azul (clienti e crescita dichiarati, cifre non pubbliche) [fonte: J01].
- **Quanto vale per cliente** [calcolo, `W1_risparmio_A_v2.*`, ramo festive; la riduzione di DRAM è un'ipotesi 17-50%]:
  per 1 TB di RAM degli executor Spark, on-prem 3,4-22,1 mila $ una tantum; cloud con NVMe locale 2,5-17,7 mila $/anno;
  nostra quota 30%: 0,8-5,3 mila $/anno.
- **NameNode** [calcolo, `J_namenode_valore.*`]: vedi verdetto. Valore troppo piccolo per essere il primo mercato.
- **Cosa manca:** nessun numero pubblico su quanta RAM dei server sta in heap Java con dati in cache (ricerca del
  12/12: non trovato). Nessun cliente ha detto sì: oggi non si può verificare senza contatti.

## 3. Perché i concorrenti non ci vanno

- **OpenJDK/Oracle:** il loro obiettivo dichiarato è "meno regolazioni a mano" e pause brevi (JEP 546, bozza G1) [fonte:
  J02, J03]. Mettere oggetti vivi su NVMe vuol dire accettare ritardi di accesso di microsecondi: va contro la loro
  promessa di prevedibilità. NON VERIFICATO: è una mia lettura, non una frase loro.
- **Azul:** vende velocità (JIT Falcon, pause basse) e uscita da Oracle; rallentare gli accessi agli oggetti freddi è
  contro il suo marchio. NON VERIFICATO.
- **MEXT/VMware:** sono sotto il sistema operativo, non vedono gli oggetti; per farlo dovrebbero entrare nella JVM.
- **Ricercatori:** pubblicano e passano oltre. TeraHeap è fermo da gennaio 2024 sul ramo principale; nessun porting su
  G1 o ZGC pubblicato [fonte: W1, lettura del repository].

## 4. Perché comprare da noi

Perché è l'unico modo per avere meno RAM sui programmi Java con oggetti in cache **senza riscriverli**: le alternative di
oggi sono (a) cache serializzata o fuori dall'heap, che costa fino al 47% del tempo in serializzazione [fonte: RB003] e
nelle nostre misure ha reso Spark 2,1-2,4 volte più lento [misurato, `lab/exp3-spark/README.md`]; (b) comprare RAM
rincarata; (c) prodotti a pagine, che sugli oggetti Java non funzionano [misurato]. Il cliente paga solo una parte del
risparmio misurato: rischio basso. **Debolezza:** "cambiare la JVM" chiede fiducia; il precedente che la rende possibile
è Azul [venditore].

## 5. Cosa facciamo di diverso (non il prezzo)

I prodotti attuali decidono **per pagina, da fuori**. Noi decidiamo **per oggetto, da dentro il GC**, e il GC smette di
visitare il freddo. Esempio semplice: in una cantina i prodotti a pagine spostano scatoloni interi, ma il magazziniere
(il GC) li riapre ogni giorno per contarli; noi diciamo al magazziniere di non riaprire gli scatoloni chiusi. È lo
stesso schema Bumble/Tinder: stesso bisogno (meno RAM), metodo diverso per un cliente preciso (chi ha oggetti Java vivi
e freddi), dove il metodo dei grandi non funziona.

## 6. Chi c'è nell'angolo, con i numeri

- **Spark con cache nell'heap** (ML, grafi, API RDD): TeraHeap misura 1,3-4,6 volte meno DRAM contro Spark con cache su
  disco [fonte: W4002]; noi 23,7-26,3% di RSS liberabile con RDD letti al 10% [calcolo, `lab/exp3-spark/`]. Quanti job
  Spark sono così e quanti usano DataFrame (dove non serviamo): NON VERIFICATO.
- **Spark in generale:** Databricks 7 miliardi $ di ricavi annualizzati, più di 1.000 clienti sopra 1 M$/anno [fonte:
  W4022]: solo per dire che l'angolo sta dentro un mercato grande, non è il nostro mercato.
- **NameNode:** LinkedIn 380 GB di heap per 1,1 miliardi di oggetti [fonte: J15]; Cloudera cresce sul "on-prem e
  ibrido" ma non pubblica cifre lette [fonte: J16]. Valore per noi: 500-1.800 $/anno anche nel caso più grande [calcolo].
- **Cache e grafi Java** (Ehcache, H2, JGraphT): Clove li usa come casi di prova [fonte: J06]; nessun numero di mercato.

## 7. Farlo in casa con Claude Code: costo per costruire e mantenere

- **Cosa va costruito:** dentro ZGC (JDK 21): misura della temperatura, pagine fredde separate, marcatura che salta le
  pagine fredde senza perdere riferimenti (problemi aperti R6 e "colori", memo `idee-stile-olix.md`), riapertura su
  scrittura. Più l'agente che misura il risparmio.
- **Quanto è difficile:** ZGC generazionale ha richiesto a Oracle barriere nuove su lettura e scrittura in interprete e
  compilatori [fonte: J21]. NON VERIFICATO: il gruppo di Oracle ci ha lavorato per anni con più persone.
- **Costo in soldi:** NON VERIFICATO: l'abbonamento a Claude Code (ordine delle centinaia di $/mese) e una macchina che
  già usiamo; €0 in hardware. Il costo vero non sono i soldi ma il tempo e il rischio di bug.
- **Tempo:** NON VERIFICATO, stima mia: un prototipo che regge la suite di test di OpenJDK sul GC e la NameNode:
  3-6 mesi di lavoro di Claude con verifiche a ogni passo. Un prodotto da produzione: 12+ mesi. Partire dal codice
  pubblico di TeraHeap (GPLv2, solo Parallel GC, JDK 17) può accorciare il prototipo ma non la produzione.
- **Mantenimento:** ogni nuova versione LTS di Java (ogni 2 anni) e gli aggiornamenti di sicurezza trimestrali vanno
  ripresi. NON VERIFICATO: alcune settimane per ogni aggiornamento grande.
- **Rischio più grande:** un bug che perde un riferimento rompe i dati del cliente. Difesa: interruttore all'avvio,
  pilot sulla Standby o su job batch ripetibili.

## 8. Crescendo diventa difficile da copiare?

**In parte.** Il codice no: la JVM è GPLv2, va data con i sorgenti [fonte: W1, licenza verificata sul repo TeraHeap].
Diventa difficile da copiare con: (1) i profili di temperatura per programma (Spark, Ehcache, Kafka...) raccolti dai
clienti, che migliorano la scelta degli oggetti; (2) la storia di correttezza (anni senza bug in produzione), che conta
più del codice per chi cambia la JVM; (3) la misura del risparmio accettata come base della fattura. NON VERIFICATO: che
questi tre bastino contro Oracle o Azul se decidessero di farlo.

## 9. È stile Olix?

**Sì, su tutti e quattro i punti:** scarsità (DRAM server rincarata e scarsa almeno per tutto il 2027 [fonte: U1001,
W1019]); mercato in crescita (spesa per la RAM, Spark); metodo diverso (per oggetto dentro il GC, non per pagina);
tecnologia che sembra impossibile (cambiare un GC concorrente senza rompere niente). **Debolezza:** TrendForce vede i
prezzi piatti dal secondo semestre 2027 e in calo dal 2028 [fonte: W1019]: il prodotto deve reggere anche col risparmio
normale.

## 10. La prova più piccola a €0 che dà un numero

**La prova TeraHeap del giro W1** (descritta in `W1-shock-ram.md`, ramo festive, NON fatta): su una macchina che già
usiamo o su GitHub Actions gratis, Spark con due carichi a RDD in cache (PageRank, regressione logistica):
(a) G1 con DRAM X (quello che usano i clienti); (b) G1 con X/2 + zswap; (c) TeraHeap con X/2.
**Numero:** quanta DRAM in meno a tempo pari (entro +10%) rispetto a G1.
**Regge se** (c) sta entro il 10% di (a) e (b) no. **Perché questa prima:** non scriviamo codice nostro; ci dice se il
guadagno esiste contro il **default dei clienti** (G1), cosa che il paper non ha misurato. Rischio: il codice di
TeraHeap chiede un compilatore vecchio (gcc ≤ 8.5) e il paper usava 256 GB di RAM: su 16 GB servono dati piccoli.

## 11. Coerenza con quanto detto prima

| Detto prima | Oggi | Cambio? | Fatto nuovo |
|---|---|---|---|
| "Primo programma: NameNode" (handoff Java) | Primo **banco di prova** sì, primo **mercato** no | **Sì** | Calcolo `J_namenode_valore.*`: 500-1.800 $/anno di nostra quota anche su LinkedIn (380 GB) |
| "Nessun concorrente diretto" (confronto-java-pagine) | Ancora vero tra i prodotti | No | Clove (2026) è ricerca, non prodotto |
| "Difendibilità alta: serve conoscere il GC" | **In parte**: il codice è GPL e la tecnica è pubblicata | **Sì** | Clove su ZGC/JDK 21 [J06]; licenza GPLv2 di TeraHeap [W1] |
| "OpenJDK non lavora ai dati freddi" | Ancora vero; lavora alla memoria vuota (JEP 546 in JDK 28) | No | JEP 546 integrata il 7/12/2026 [J02]: non tocca gli oggetti vivi |
| W1: "candidato forte da provare" (Spark, due heap) | Confermato come angolo | No | — |
| Registro notte 14/12: "Mirko ha detto 'Java non serve', non avvio la prova TeraHeap" | La prova resta ferma finché Mirko non dice sì | No | — |
| Spark DataFrame "non è un mercato" | Confermato | No | — |

## 12. Fonti lette per intero

Lette per intero in questo giro (copie in `docs/ricerca-idee/fonti/java-12-domande/`): J01 Azul FY26; J02 InfoQ JEP 546;
J03 JEP bozza G1 heap automatico; J04 InfoQ JEP 545; J05 JEP bozza G1 restituzione a tempo; J10 Thoma Bravo su Azul;
J11 IT Brief su Azul; J13 GetLatka Azul (stima); J15 LinkedIn, HDFS esabyte; J16 Cloudera FY26; J21 JEP 439.
Lette in parte: J06 Clove (abstract, introduzione, valutazione; cercate le parole chiave nel resto); J19 OBASE (sezione
2); J08 Infotech su Oracle (solo il riassunto è pubblico).
Bloccate o vuote: blog Oracle sui prezzi PMI (vuoto), Redress (404), MemLiner su NSF (solo titoli), Uber NameNode (pagina
vuota), PR di ZGC generazionale e blog ZGC di Oracle (vuoti senza JavaScript).
Riprese da giri precedenti (lette lì, non rilette per intero oggi): W1-shock-ram.md e sue fonti W/RB; memo
`idee-stile-olix.md` e `confronto-java-pagine.md`; misure `lab/exp1`, `lab/exp2b`, `lab/exp3`.
