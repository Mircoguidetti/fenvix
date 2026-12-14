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
  sugli oggetti vivi freddi (lette le JEP e gli articoli InfoQ); che Clove misura la temperatura per oggetto dentro ZGC/JDK 21
  ma non toglie il freddo dal lavoro del GC (letto il paper); l'heap della NameNode di LinkedIn (380 GB, 1,1 miliardi di oggetti); il valore in $ della RAM
  liberabile su tutte le NameNode di quel cluster (calcolo in due modi: indipendenti nei prezzi e nel peso per oggetto, ma con la stessa misura dei byte freddi; numero di Observer ipotizzato);
  che Hitachi ha già un heap fuori dal GC, ma contro le pause; che Azul non pubblica i ricavi.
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

**Va avanti, ma con l'angolo cambiato.** Nessun dato trovato oggi uccide l'idea: non esiste un prodotto che tenga gli
oggetti freddi fuori dal GC **per risparmiare RAM** (Hitachi ha un "Explicit heap" fuori dal GC, ma per evitare le
pause, e la memoria usata cresce [fonte: J22]); le soluzioni gratuite di Java restituiscono solo la memoria *vuota*; i
prodotti a pagine (MEXT/AMD, VMware, zswap) falliscono proprio sugli oggetti Java, come abbiamo misurato. Il punto debole
più serio: su Spark le alternative gratuite liberano già tanta RAM: la cache **fuori dall'heap** −45% (ma query 2,1-2,4
volte più lente), **SoftMaxHeapSize** −25% senza rallentare. Il nostro valore è la RAM che si **somma** a SoftMax
(insieme −48%, STIMATO) mantenendo la velocità degli oggetti nell'heap, NON VERIFICATA perché il prodotto non esiste
(domanda 4). Ma due fatti nuovi cambiano la strada:

1. **La NameNode non è un mercato, è solo un banco di prova.** Anche contando tutte le NameNode del cluster Hadoop più
   grande pubblicato (LinkedIn: 3 volumi, 1,6 miliardi di oggetti, cluster satellite, 12 nodi in tutto nel caso
   generoso) la RAM liberata vale **6-22 mila $ l'anno**; la nostra quota **1.900-6.500 $ l'anno** [calcolo,
   `docs/ricerca-idee/calcoli/J_namenode_valore.*`; i due modi hanno prezzi diversi ma la stessa misura dei byte freddi.
   Anche raddoppiando la quota fredda, la nostra quota resta sotto 13 mila $ l'anno]. Non paga
   un pilot.
2. **La tecnica è già stata dimostrata dalla ricerca, in pubblico.** TeraHeap (ASPLOS 2023) usa 1,3-4,6 volte meno
   DRAM su Spark e a pari DRAM è più veloce di G1 del 21-48% [fonte: W4002]; Clove (maggio 2026) misura la temperatura
   per oggetto dentro ZGC/OpenJDK 21 senza cambiare il codice dell'applicazione [fonte: J06], ma il GC continua a
   visitare il freddo (J06 r.395, 783): pubblica il "termometro", non il "salto del freddo". Quindi "si può fare?" ha già una risposta parziale; la domanda
   vera è "chi lo trasforma in un prodotto che un'azienda installa e paga?".

L'angolo giusto, oggi: **Spark con dati in cache nell'heap (le cache Java tipo Ehcache hanno già livelli gratuiti
fuori dall'heap e su disco [fonte: J23], quindi vengono dopo), su server propri o in hosting, dove la RAM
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
| **Memoria a pagine**: AMD MEXT (prezzo NON VERIFICATO: 3,99 $/GB/anno da una sola fonte), VMware Memory Tiering, Meta TMO, zswap/MGLRU | Spostano pagine fredde su NVMe | **No per Java con oggetti**: il GC rilegge tutto e riporta in RAM il 100% delle pagine [misurato, `lab/exp1-pageout/RISULTATI.md`, `lab/exp3-spark/README.md`]. Sì per i `byte[]` (Spark DataFrame): lì bastano loro | MEXT: prezzo di listino da una sola fonte letta in riassunto |
| **Hitachi** uCosminexus, "Explicit Memory Management" | "Explicit heap": zona fuori dall'heap che il GC non visita; alcuni oggetti ci vengono spostati durante il GC [fonte: J22-HJ080201] | **Il meccanismo sì, lo scopo no:** serve a evitare il GC completo; la documentazione avverte che l'uso di memoria cresce; gli oggetti non sono scelti per temperatura [fonte: J22] | Non pubblici |
| **Ricerca** | TeraHeap (FORTH, Red Hat; JDK 8/17, solo Parallel GC; serve un aiuto da Spark) [fonte: W4002, RB001, RB004]; MemLiner, Semeru, HCSGC, Panthera. **Clove** (ZGC, OpenJDK 21, senza cambiare l'app, per CXL) misura la temperatura per oggetto ma il GC visita ancora il freddo [fonte: J06 r.395, 783]. FlexHeap (stesso gruppo di TeraHeap, G1/JDK 21) invece **ridimensiona** l'heap e non tratta il freddo [fonte: W1049 r.17] | Sì nei prototipi di TeraHeap; in parte Clove (solo temperatura); no FlexHeap | Nessuno: non sono prodotti |
| **Cloud** (AWS, Azure, Google) | Non vendono una JVM che faccia questo; AWS fa pagare la memoria degli executor a parte (EMR Serverless) [fonte: W4023] | No (trovato) | — |

**Lettura:** il mercato "pagare per una JVM diversa" esiste (Azul), ma è piccolo in valore pubblico e guidato dalla
licenza Oracle, non dalla RAM. Il mercato "pagare per meno RAM" esiste ed è caldo (MEXT comprata da AMD nel 2026, VMware),
ma lavora a pagine e non vede gli oggetti.

## 2. Mercato, chi paga, prove

- **Chi paga:** il responsabile della piattaforma dati che paga le macchine (Spark su server propri, in hosting, EMR/
  Kubernetes con NVMe locale). Nel cloud la RAM pesa il 45-48% del prezzo dell'istanza [calcolo, W1, ramo festive].
- **Prova che si paga per la RAM:** MEXT vende a GB [venditore, NON VERIFICATO il prezzo]; AMD l'ha comprata; Hetzner e
  OVH hanno alzato i prezzi dei server nel 2026: OVH +28-87% secondo la gamma [fonte: W4010]; Hetzner AX102 +149% al mese
  [fonte: W1029 + W1027; NON VERIFICATO: il prezzo "prima" viene da un aggregatore, non da un listino datato].
- **Prova che si paga per una JVM diversa:** Azul (clienti e crescita dichiarati, cifre non pubbliche) [fonte: J01].
- **Quanto vale per cliente** [calcolo, `W1_risparmio_A_v2.*`, ramo festive; la riduzione di DRAM è un'ipotesi 17-50%]:
  per 1 TB di RAM degli executor Spark, on-prem 3,4-22,1 mila $ una tantum; cloud con NVMe locale 2,5-17,7 mila $/anno;
  nostra quota 30%: 0,8-5,3 mila $/anno.
- **NameNode** [calcolo, `J_namenode_valore.*`]: le NameNode del cluster più grande di LinkedIn più il satellite (caso
  generoso, 12 nodi): modo 1 dall'heap (~2,8 TB × 21,3% = 596 GB), modo 2 dai byte freddi per oggetto misurati da noi
  (55,8 B × 8,1 miliardi = 421 GiB) → 6-22 mila $/anno di RAM, nostra quota 1.900-6.500 $/anno. Limite: i due modi
  usano la stessa misura dei byte freddi (il 21,3% è quei byte divisi per la RSS), quindi non si controllano sulla quota
  fredda, che è il dato più incerto (catalogo sintetico, 70% di file freddi preso da Yahoo). Il satellite è contato come
  1,1 miliardi di oggetti, ma secondo J15 r.68, 75 ne ha circa 0,2-0,3: sovrastima voluta (caso generoso). Il numero di Observer e i
  nodi del satellite sono un'IPOTESI (la fonte non li conta). Troppo poco per il primo mercato.
- **Cosa manca:** nessun numero pubblico su quanta RAM dei server sta in heap Java con dati in cache (ricerca del
  12/12: non trovato). Nessun cliente ha detto sì: oggi non si può verificare senza contatti.

## 3. Perché i concorrenti non ci vanno

- **OpenJDK/Oracle:** il loro obiettivo dichiarato è "meno regolazioni a mano" e pause brevi (JEP 546, bozza G1) [fonte:
  J02, J03]. NON VERIFICATO, mia lettura e non una frase loro: mettere oggetti vivi su NVMe vuol dire accettare ritardi
  di accesso di microsecondi, contro la loro promessa di prevedibilità.
- **Azul:** NON VERIFICATO, mia lettura: vende velocità (JIT, pause basse) e uscita da Oracle; rallentare gli accessi
  agli oggetti freddi è contro il suo marchio.
- **Hitachi:** ha già il meccanismo (Explicit heap) ma lo usa contro le pause, non per la RAM [fonte: J22]; vende in
  Giappone dentro il suo application server. Che non lo porti verso la RAM: NON VERIFICATO.
- **MEXT/VMware:** sono sotto il sistema operativo, non vedono gli oggetti; per farlo dovrebbero entrare nella JVM.
- **Ricercatori:** non fanno prodotti, ma **non hanno lasciato l'argomento**: il gruppo di TeraHeap ha commit fino al
  17/7/2025 e pubblica FlexHeap (giugno 2026); NON VERIFICATO (fonte bloccata): un porting di TeraHeap su G1 esisterebbe come tesi
  [fonte: W1-shock-ram.md r.251, 303-304, ramo festive]. Il ramo principale di TeraHeap è fermo a gennaio 2024. Rischio:
  uno di loro può fondare una startup; NON VERIFICATO che lo stia facendo.

## 4. Perché comprare da noi

Perché promette meno RAM sui programmi Java con oggetti in cache **senza rallentarli e senza riscriverli**. Le
alternative di oggi, con i numeri:
- **cache fuori dall'heap (gratis):** sulla sola RAM **ci batte**: −45% contro il nostro −24% su Spark RDD, −43% contro
  −10% su DataFrame [calcolo e misura, `lab/exp3-spark/README.md` r.178-185, ramo memo-e-laboratorio]. Ma le query
  diventano 2,1-2,4 volte più lente e usano ~2,8 volte la CPU [misurato, stesso README]; in letteratura la
  serializzazione arriva al 47% del tempo [fonte: RB003];
- **prodotto + SoftMaxHeapSize:** −48% contro −45% dell'off-heap: è STIMATO (calcolo, non misura) [stesso README];
- **comprare RAM rincarata**, o **prodotti a pagine**, che sugli oggetti Java non funzionano [misurato].
- **SoftMaxHeapSize (gratis, un'opzione):** −25% di RSS su RDD 10% senza rallentare le query (0,094 s contro 0,103 s)
  [misurato, stesso README r.143-145, 160-161].
Quindi contro l'off-heap il motivo per sceglierci è la velocità; contro SoftMax è la **RAM in più che si somma**: SoftMax
da solo −25%, SoftMax + prodotto −48% (STIMATO), cioè circa il doppio senza la lentezza dell'off-heap. NON VERIFICATO:
che il prodotto non rallenti (non esiste). Indizi a favore dalla ricerca: a pari DRAM TeraHeap è fino al 73% più veloce
di Spark con cache su disco e del 21-48% più veloce di G1 [fonte: W4002 r.37, 900-908]. **Altra debolezza:** "cambiare la JVM" chiede fiducia; il precedente è Azul [venditore].

## 5. Cosa facciamo di diverso (non il prezzo)

I prodotti attuali per la RAM decidono **per pagina, da fuori**. Noi decidiamo **per oggetto, da dentro il GC**, e il GC
smette di visitare il freddo. Il meccanismo "zona che il GC non visita" esiste già (Hitachi Explicit heap [J22], TeraHeap
nella ricerca): il nuovo non è il meccanismo ma **sceglierci gli oggetti freddi in automatico e farli comprimere o
spostare su NVMe per pagare meno RAM**. Esempio semplice: in una cantina i prodotti a pagine spostano scatoloni interi, ma il magazziniere
(il GC) li riapre ogni giorno per contarli; noi diciamo al magazziniere di non riaprire gli scatoloni chiusi. È lo
stesso schema Bumble/Tinder: stesso bisogno (meno RAM), metodo diverso per un cliente preciso (chi ha oggetti Java vivi
e freddi), dove il metodo dei grandi non funziona.

## 6. Chi c'è nell'angolo, con i numeri

- **Spark con cache nell'heap** (ML, grafi, API RDD): TeraHeap misura 1,3-4,6 volte meno DRAM contro Spark con cache su
  disco [fonte: W4002]; noi 23,7-26,3% di RSS liberabile con RDD letti al 10% [calcolo, `lab/exp3-spark/`]. Quanti job
  Spark sono così e quanti usano DataFrame (dove non serviamo): NON VERIFICATO.
- **Spark in generale:** Databricks 7 miliardi $ di ricavi annualizzati, più di 1.000 clienti sopra 1 M$/anno [fonte:
  W4022]: solo per dire che l'angolo sta dentro un mercato grande, non è il nostro mercato.
- **NameNode:** LinkedIn 380 GB di heap per 1,1 miliardi di oggetti, 3 volumi e 1,6 miliardi di oggetti nel cluster
  [fonte: J15]; Cloudera cresce sul "on-prem e ibrido" ma non pubblica cifre lette [fonte: J16]. Valore per noi su
  tutto il cluster di LinkedIn: 1.900-6.500 $/anno [calcolo].
- **Cache e grafi Java** (Ehcache, H2, JGraphT): Clove li usa come casi di prova [fonte: J06]; nessun numero di mercato.
  Ehcache 3 ha già, gratis, livelli fuori dall'heap e su disco (con serializzazione) [fonte: J23]: lo stesso confronto
  "off-heap gratis contro noi" di Spark vale anche qui, non misurato.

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
Il meccanismo di base esiste già (Hitachi, TeraHeap), quindi non è lì la difesa. Diventa difficile da copiare con: (1) i profili di temperatura per programma (Spark, Ehcache, Kafka...) raccolti dai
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
guadagno esiste contro il **default dei clienti** (G1) **con metà della DRAM**: il paper confronta TeraHeap e G1 solo a
pari DRAM (+21-48% [W4002 r.900-908]), non "TeraHeap con X/2 contro G1 con X". Rischio: il codice di
TeraHeap chiede un compilatore vecchio (gcc ≤ 8.5) e il paper usava 256 GB di RAM: su 16 GB servono dati piccoli.

## 11. Coerenza con quanto detto prima

| Detto prima | Oggi | Cambio? | Fatto nuovo |
|---|---|---|---|
| "Primo programma: NameNode" (handoff Java) | Primo **banco di prova** sì, primo **mercato** no | **Sì** | Calcolo `J_namenode_valore.*`: 1.900-6.500 $/anno di nostra quota su tutto il cluster di LinkedIn |
| "Nessuno tiene oggetti vivi fuori dal GC in un prodotto" (implicito nei memo Java) | Falso per il meccanismo, vero per lo scopo (RAM) | **Sì** | Hitachi uCosminexus Explicit heap [J22] |
| "Spark RDD sopra soglia, prodotto meglio dell'off-heap" | Sulla sola RAM l'off-heap ci batte; il nostro vantaggio è la velocità, non misurata | Precisato | Era già scritto in `lab/exp3-spark/README.md`; la bozza di questo memo lo aveva tralasciato |
| "Nessun concorrente diretto" (confronto-java-pagine) | Ancora vero tra i prodotti per la RAM | No | Clove (2026) è ricerca e non salta il freddo |
| "Difendibilità alta: serve conoscere il GC" | **In parte**: il codice è GPL e la tecnica è pubblicata | **Sì** | TeraHeap (pubblico, GPLv2 [W1]); Hitachi Explicit heap [J22]; Clove pubblica la temperatura per oggetto in ZGC [J06] |
| "OpenJDK non lavora ai dati freddi" | Ancora vero; lavora alla memoria vuota (JEP 546 in JDK 28) | No | JEP 546 integrata in JDK 28 (articolo del 7/12/2026 [J02]; uscita 9/3/2027 [J04]): non tocca gli oggetti vivi |
| W1: "candidato forte da provare" (Spark, due heap) | Confermato come angolo | No | — |
| Registro notte 14/12: "Mirko ha detto 'Java non serve', non avvio la prova TeraHeap" | La prova resta ferma finché Mirko non dice sì | No | — |
| Spark DataFrame "non è un mercato" | Confermato | No | — |

## 12. Fonti lette per intero

Lette per intero in questo giro (copie in `docs/ricerca-idee/fonti/java-12-domande/`): J01 Azul FY26; J02 InfoQ JEP 546;
J03 JEP bozza G1 heap automatico; J04 InfoQ JEP 545; J05 JEP bozza G1 restituzione a tempo; J10 Thoma Bravo su Azul;
J11 IT Brief su Azul; J13 GetLatka Azul (stima); J15 LinkedIn, HDFS esabyte; J16 Cloudera FY26; J21 JEP 439;
J22 Hitachi uCosminexus, due pagine del manuale (HJ080201, HJ080214; trovate dal revisore esterno); J23 Ehcache 3.9,
livelli (trovata dal revisore del giro 2).
Lette in parte: J06 Clove (abstract, introduzione, valutazione; cercate le parole chiave nel resto); J19 OBASE (sezione
2); J08 Infotech su Oracle (solo il riassunto è pubblico).
Bloccate o vuote: blog Oracle sui prezzi PMI (vuoto), Redress (404), MemLiner su NSF (solo titoli), Uber NameNode (pagina
vuota), PR di ZGC generazionale e blog ZGC di Oracle (vuoti senza JavaScript).
Riprese da giri precedenti (lette lì, non rilette per intero oggi): W1-shock-ram.md e sue fonti W/RB; memo
`idee-stile-olix.md` e `confronto-java-pagine.md`; misure `lab/exp1`, `lab/exp2b`, `lab/exp3`.

## Revisione esterna (seconda opinione di gstack office-hours: un'altra istanza di Claude, solo file e domanda)

Codex non è installato: si usa il revisore di riserva previsto dalla skill (istanza di Claude con contesto nuovo).

**Giro 1 — NON PULITO: 0 critici, 1 alto, 4 medi, 3 bassi.** Calcoli rilanciati dal revisore: uscite identiche;
citazioni J, W, RB e lab controllate: combaciano. Rilievi e cosa ho fatto (prima ho cercato di difendere ogni punto):
- ALTO, la domanda 4 tralasciava che l'off-heap gratuito libera più RAM (−45% contro −24%): **accettato** dopo aver
  riletto `lab/exp3-spark/README.md` r.178-192. Difesa che resta: l'off-heap rende le query 2,1-2,4 volte più lente
  [misurato]. Risposta 4 riscritta: il motivo per sceglierci è la velocità a pari RAM, NON VERIFICATA. Aggiunto al verdetto.
- MEDIO, NameNode contata su una sola coppia: **accettato** (J15 r.28, r.66: 3 volumi, satellite, Observer). Calcolo
  rifatto su tutto il cluster: la nostra quota passa da 500-1.800 a 2.500-6.500 $/anno. La conclusione "non è il primo
  mercato" regge.
- MEDIO, manca Hitachi uCosminexus Explicit heap: **accettato** dopo aver scaricato e letto le due pagine del manuale
  (J22). Cambiano le risposte 1, 3, 5, 8, 11 e il verdetto ("non esiste un prodotto" vale solo per lo scopo RAM).
- MEDIO, risposta 3 citava W1 al contrario e FlexHeap classificato male: **accettato** (W1 r.251, 303-304; W1049 r.17).
- MEDIO, secondo modo del calcolo non indipendente: **accettato**. Ora il secondo modo somma nodo per nodo in GiB e usa
  prezzi di una fonte diversa (listino AWS, metodo C di W1), e i due modi danno lo stesso ordine di grandezza
  (8-19 mila contro 15-22 mila $/anno; il modo 2 del giro 1 dava 8-19 mila, poi superato nel giro 2; il modo 1 è rimasto 15-22 mila).
- BASSI (data di JEP 546, sezione di revisione mancante, NON VERIFICATO in fondo alla frase): corretti.

**Giro 2 — PULITO: 0 critici, 0 alti, 5 medi, 4 bassi.** Calcoli rilanciati: identici; citazioni controllate. I medi e
i bassi provati sono stati corretti (prima ho riletto le fonti per difendere ogni punto):
- MEDIO, Clove presentato come "la nostra cosa": **accettato** (J06 r.395, 783: il GC visita ancora il freddo). Il
  "fatto nuovo 2" del verdetto ora si regge su TeraHeap; Clove resta come "termometro" pubblicato.
- MEDIO, "il paper non ha misurato G1": **accettato** (W4002 r.900-908: +21-48% a pari DRAM). Domanda 10 e 4 corrette.
- MEDIO, secondo modo non indipendente nella quantità: **accettato**. Il modo 2 ora parte dai byte freddi per oggetto
  misurati da noi (55,8 B, `lab/exp2b`), non dall'heap di LinkedIn né dal 21,3%. (Poi corretto nel giro 3: la misura dei byte freddi è la stessa del 21,3%.) Risultato: 421 GiB contro 596 GB, stesso
  ordine. Quota nostra 1.900-6.500 $/anno.
- MEDIO, manca SoftMaxHeapSize nella domanda 4: **accettato** (exp3 README r.143-161). Il motivo per sceglierci
  contro SoftMax è la RAM in più che si somma (−25% contro −48% STIMATO). Verdetto aggiornato.
- MEDIO, Ehcache 3 ha livelli gratuiti fuori dall'heap: **accettato** dopo aver letto la documentazione (J23). Le
  cache Java scendono dopo Spark nell'angolo.
- BASSI (perimetro "tutte le NameNode", etichetta MEXT, tesi G1 scritta come fatto, fonte del +149%): corretti.

**Giro 3 — PULITO: 0 critici, 0 alti, 2 medi, 1 basso.** Calcoli rilanciati: identici. Correzioni:
- MEDIO, numero vecchio (2.500-6.500) rimasto nella risposta 6: corretto a 1.900-6.500.
- MEDIO, il modo 2 non è indipendente sulla quota fredda (il 21,3% del modo 1 è la stessa misura dei byte freddi, exp2b
  README r.112-116): **accettato**, l'ho verificato rifacendo il conto del revisore (1.095.032 kB ≈ 1.121.310.856 byte;
  diviso 5.018 MiB = 21,3%). Non c'è una seconda misura pubblica della quota fredda di una NameNode (i cataloghi veri
  sono privati, memo `idee-stile-olix.md`, "Rischi aperti"); ho scritto il limite nel testo e una prova di robustezza:
  anche raddoppiando la quota la nostra parte resta sotto 13 mila $/anno, quindi la conclusione non dipende da questo.
  (Conto del raddoppio ora in tutti e due i programmi: 12.981 e 8.703 $/anno.)
- BASSO, satellite contato come 1,1 miliardi di oggetti: dichiarato come sovrastima (va nella direzione del caso generoso).

**Giro 4 — PULITO: 0 critici, 0 alti, 1 medio, 2 bassi.** Calcoli rilanciati: identici. Correzioni: commento in testa
al file `.awk` allineato al memo (indipendente nei prezzi e nel peso per oggetto, non nella misura dei byte freddi);
nota "numeri del giro 1, poi superati" nel registro; il conto del raddoppio della quota fredda messo in tutti e due i
programmi.

**Giro 5 — PULITO: 0 critici, 0 alti, 0 medi, 2 bassi** (solo precisione del registro storico). Calcoli rilanciati:
identici; numeri del memo combaciano con le uscite. I due bassi sono stati corretti con due note nel registro; queste
due note non sono passate da un sesto revisore (limite di 5 giri della regola).

**Riepilogo:** 5 giri; rilievi per giro (critici/alti/medi/bassi): 0/1/4/3, 0/0/5/4, 0/0/2/1, 0/0/1/2, 0/0/0/2.
Esito dell'ultimo giro: pulito.
