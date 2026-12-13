# Come si installa e si vende Fenvix (13/12/2026)

## Cosa ha verificato / cosa NON ha verificato

**Verificato:**
- Come installano e vendono ScaleOps, Cast AI, StormForge, Kubecost, E2B, MEXT: lette le pagine ufficiali (fonti 1-16), con le etichette in tabella.
- Che ScaleOps tiene accese le sandbox e vuole EKS con Karpenter (fonte 2, ricontrollata durante la revisione, sezione 6, F2).

**NON verificato (o non trattato):**
- Prezzi: solo listini pubblici o siti di terzi; i contratti veri non sono pubblici. La percentuale del risparmio non è stata trovata su nessuna pagina ufficiale.
- La proposta "cervello in casa Fenvix" e la lista dei requisiti per il pilot sono ragionamenti, non provati su un cluster.
- Che un cliente accetti un DaemonSet privilegiato di una startup, o mandi metadati fuori: non chiesto a nessun cliente.
- Che MEXT non usi un cloud: deduzione.
- Il memo non dice se le pagine delle fonti 1-16 sono state lette sul testo originale o tramite il riassunto di uno strumento: le citazioni vanno trattate come riassunti finché non sono rilette.

Ricerca chiesta da Mirko: come installano e vendono ScaleOps, Cast AI, StormForge, Kubecost, E2B, MEXT; e come
installare Fenvix tenendo "il cervello" in casa. Etichette come in `docs/handoff.md`.

**Cosa vendiamo e a chi:** `fenvixd`, un programma su ogni server (nodo) che congela le sandbox degli agenti AI durante
le attese e libera RAM; per aziende che fanno girare quelle sandbox sui propri Kubernetes.

## 1. Come fanno gli altri

| Azienda | Cosa gira sui server del cliente | Cosa resta nel loro cloud | Prezzo (pubblico) |
|---|---|---|---|
| **ScaleOps** | Tutto: "single helm command", "single image containing all components"; anche senza internet (air-gapped) [fonte 1]. Dal 26/11/2026 sposta in swap la memoria non usata di agenti e sandbox ferme, che restano accese ("stay up and ready", non congelate), e abbassa le loro richieste di memoria; con eBPF, su EKS con Karpenter [fonte 2] | Dipende: offre tre modi (self-hosted, Cloud, air-gapped). "ScaleOps Cloud" è un pannello di controllo ospitato da loro; dicono che i dati restano nel cluster [fonte 3], senza elenco dei campi | Non pubblico; "usage-linked", annuale [fonte 4] |
| **Cast AI** | Agente (sola lettura) + controller che "esegue le azioni ricevute dalla piattaforma"; modalità read-only / workload / node / full [fonte 5] | Le decisioni (implicito: il cluster manda fotografie, riceve azioni) [fonte 5]. Dati: nomi dei carichi, etichette; niente segreti; su Google Cloud [fonte 6]. Versione self-hosted "Cast AI Anywhere" esiste ma "richiede connessione in uscita per licenza e aggiornamenti" [fonte 7] | AWS Marketplace: 0,00694 $/CPU/ora ≈ 5 $/CPU/mese; Growth 1.000 $/mese fino a 500 CPU; Enterprise 5.000 $/mese [fonte 8]. "15-20% del risparmio" riportato da un sito terzo [fonte 9, non verificato] |
| **StormForge** | Agent, Applier (applica le raccomandazioni), Forwarder, webhook [fonte 10] | Il calcolo delle raccomandazioni (implicito): il Forwarder manda metriche "to the StormForge cloud" [fonte 10] | 2.700 $/mese per 1.000 vCPU (≈ 2,7 $/vCPU/mese) [fonte 11]; 0,0041 $/CPU/ora a consumo [fonte 12] |
| **Kubecost** | Versione self-hosted: tutto nel cluster | Versione Cloud gestita | Self-hosted gratis fino a 250 core; Cloud gratis fino a 50 nodi; 30.000 $/anno su Marketplace [fonte 13, sito terzo, non pagina ufficiale]. Il cuore è OpenCost, open source |
| **E2B (BYOC)** | Le sandbox, i dati, i log, nel cloud del cliente | Il pannello di controllo E2B, che crea e sorveglia il cluster; escono solo "anonymized system metrics" | Solo clienti Enterprise [fonte 14] |
| **MEXT (AMD)** | Un modulo del kernel Linux, chiuso | Niente | Licenze vendute dai commerciali AMD; non open source; prezzo non pubblico [fonte 15]. "Niente nel cloud" è una mia deduzione [non verificato] |

**Due modelli:**
- **A. "Cervello nel cloud del venditore"** (Cast AI, StormForge, E2B BYOC): sul cliente gira un agente leggero che
  raccoglie numeri ed esegue; il calcolo e l'apprendimento stanno dal venditore.
- **B. "Tutto dal cliente"** (ScaleOps self-hosted e air-gapped, Kubecost self-hosted, MEXT). ScaleOps offre
  sia A sia B e ne fa un punto di vendita (air-gapped).

**Prezzi:** i listini pubblici sono per CPU (2,7-5 $ per vCPU al mese, prezzo pieno: i contratti annuali scontano
molto) e sono per l'ottimizzazione di tutto il cluster, non per il nostro solo pezzo. La percentuale del risparmio
non l'ho trovata in nessuna pagina ufficiale [non verificato].

## 2. Proposta per Fenvix: "riflessi dal cliente, cervello in casa Fenvix"

Qualcosa deve girare sul server del cliente: congelare una sandbox vuol dire toccare i suoi processi (cgroup, swap,
`memory.reclaim`), e da fuori non si può. Quindi "tenere tutto in casa" al 100% non è possibile. Si può tenere in casa
**la parte che impara e decide le regole**, come Cast AI e StormForge.

- **Sul cliente (DaemonSet via Helm):** `fenvixd`, programma compilato e chiuso. Sa solo *eseguire*: congela, svuota,
  scongela, misura. Segue un file di regole firmato da Fenvix (quali programmi spegnere, dopo quanto, con che margine).
- **In casa Fenvix (Fenvix Cloud):** l'apprendimento dalle sandbox di tutti i clienti, il calcolo delle regole per ogni
  cliente, la misura della RAM liberata (che serve anche per la fattura a percentuale del risparmio).
- **Cosa esce dal cliente:** solo numeri e nomi: tipo di programma, RAM, durata delle attese, tempo di risveglio. Niente
  codice, niente prompt, niente segreti (come Cast AI [fonte 6]).
- **Perché le decisioni veloci restano sul nodo:** soprattutto perché, se la rete cade, le sandbox resterebbero
  congelate. Il ritardo del viaggio (circa 0,1 s, stima) conta poco contro un preavviso mediano di 9,5 s
  (`lab/exp8-tracce/RISULTATI.md`). Il nodo decide da solo *con le regole ricevute*; il cloud aggiorna le regole ogni
  tanto.
- **Se la rete cade:** `fenvixd` usa le ultime regole per un periodo fisso (es. 7 giorni, da decidere), poi smette di
  congelare, scongelando a poco a poco. Attenzione: se il cliente ha già messo più sandbox per server, scongelare tutto
  può superare la RAM (sezione 6, F14).

## 3. Rischi

1. **Clienti che non vogliono mandare dati fuori** (banche, difesa, governo). ScaleOps li prende con l'air-gapped.
   Risposta: nei pilot si scelgono clienti che accettano i metadati; più avanti un "pacchetto regole offline" firmato e
   aggiornato a mano, a prezzo più alto. Chi rifiuta anche questo, per ora, si perde.
2. **Copia della logica dentro `fenvixd`.** Un programma compilato si può smontare; anche l'offuscamento si aggira
   (Google/Mandiant ha recuperato in automatico le stringhe nascoste da garble [fonte 16]). Difesa vera: la parte di
   valore (regole imparate da molte sandbox) non è nel programma; poi contratto e una chiave firmata con scadenza che fa funzionare `fenvixd` (non è una licenza a pagamento: il prezzo resta pilot fisso più percentuale).
3. **Permessi:** `fenvixd` deve girare con privilegi alti sul nodo (cgroup, swap). Per un cliente è una revisione di
   sicurezza lunga. Precedente: ScaleOps usa eBPF per lo stesso lavoro [fonte 2].
4. **Concorrente diretto:** ScaleOps fa già lo swap di agenti e sandbox ferme, tutto dentro il cluster [fonte 2]. Non è
   un motivo per chiudere (i concorrenti sono un buon segno, sezione 6 di `handoff.md`), ma il nostro modello cloud
   è più debole del loro sui clienti che vogliono tutto in casa.
5. **Il cloud Fenvix diventa un servizio da tenere acceso** (sicurezza, disponibilità): costo nostro.

## 4. Raccomandazione (rivista dopo la revisione esterna, sezione 6; deciso da Claude, da rivedere)

**Il punto onesto:** la decisione veloce (congela adesso, sveglia adesso) deve stare sul nodo del cliente, perché
deve funzionare anche se la rete cade. Quindi una parte del cervello sta per forza nel programma `fenvixd`. Quello che
si può tenere in casa Fenvix è **l'apprendimento da molte sandbox di molti clienti** e **la misura del risparmio** per
la fattura. Non sono d'accordo con "tenere tutto in casa" alla lettera: non è possibile, e lo dimostrano anche Cast AI
e StormForge, che sul cliente installano comunque un programma che esegue.

**Proposta:**
- `fenvixd` chiuso, installato con Helm, che **funziona da solo** sul nodo (decide e agisce), e si ferma in modo
  sicuro (senza scongelare tutto insieme) se qualcosa va storto.
- Nei pilot: collegamento al cloud Fenvix con solo metadati, per due cose: misurare il risparmio (serve per la
  percentuale) e imparare regole migliori. Il valore che resta a noi sono i dati di molti clienti e la velocità di
  miglioramento, non il codice nascosto.
- Protezione: programma compilato, contratto (divieto di copia), aggiornamenti frequenti. Niente "chiave che scade"
  usata come interruttore a distanza: i revisori di sicurezza la bocciano (sezione 6, F10).
- Prezzo: pilot fisso, poi percentuale del risparmio verificato (regola di Mirko). Tolto il prezzo per vCPU di riserva:
  sarebbe una licenza, contro la regola.
- Air-gapped: non nei pilot.

**Prima di un pilot servono (dalla revisione, da costruire e provare):**
1. **Il risparmio vero.** Kubernetes riempie i server guardando le "richieste" di memoria, non l'uso. Se `fenvixd`
   libera RAM ma le richieste restano uguali, il cliente non mette più sandbox per server e non spende meno. Serve
   abbassare le richieste come fa ScaleOps ("lowers the workload's memory request to match its active memory",
   fonte 2), e misurare il risparmio come ore-server prima/dopo.
2. **Il segnale dell'agente.** `fenvixd` deve sapere quando l'agente aspetta il modello o l'umano. Da solo non lo vede:
   serve un piccolo aggancio nel programma dell'agente del cliente (oggi il prototipo riceve il segnale da un
   rigiocatore, `lab/exp9-densita-vera/PIANO.md`). Quindi l'installazione è Helm + una riga di integrazione.
3. **Kubernetes:** sonde di salute che falliscono su un container congelato, swap da abilitare nel kubelet, sfratti,
   aggiornamenti del DaemonSet, risvegli senza superare la RAM del server.
4. **Tipo di sandbox:** container normali sì; microVM (Firecracker, Kata, usate da E2B) e gVisor vanno provate a parte.
5. **Pacchetto sicurezza:** permessi elencati, swap cifrato, campi dei metadati elencati e ripuliti, immagini firmate,
   contratto sui dati (GDPR).

## Fonti
1. https://www.scaleops.com/product/air-gapped
2. https://scaleops.com/blog/agentic-workload-optimization-autonomous-orchestration-for-bursts-failures-and-idle-time/
3. https://scaleops.com/product/scaleops-cloud/
4. https://www.g2.com/products/scaleops-cloud-native-optimization-scaleops/pricing
5. https://docs.cast.ai/docs/hosted-components
6. https://docs.cast.ai/docs/data-collection-and-storage
7. https://cast.ai/blog/kubernetes-optimization-deployment-models
8. https://aws.amazon.com/marketplace/pp/prodview-vtvxyzbzs3huy
9. https://www.usage.ai/blogs/finops/tools/cast-ai-pricing/
10. https://docs.stormforge.io/optimize-live/concepts/architecture
11. https://aws.amazon.com/marketplace/pp/B09RTPN4SK
12. https://www.cloudbolt.io/blog/how-to-subscribe-to-stormforge-optimize-live-pay-as-you-go-pricing-on-aws-marketplace/
13. https://www.finout.io/blog/kubecost-pricing-explained
14. https://docs.e2b.dev/byoc
15. https://phoronix.com/news/AMD-MEXT
16. https://cloud.google.com/blog/topics/threat-intelligence/gostringungarbler-deobfuscating-strings-in-garbled-binaries

## 5. Revisione gstack (plan-ceo-review, HOLD SCOPE), 13/12

Deciso da Claude, da rivedere.

**Premessa (0A).** Il problema vero di Mirko: vendere `fenvixd` senza regalare la parte che vale. Rischio di premessa:
oggi il "cervello" è sottile (regole per tipo di programma, soglie, `lab/exp8-tracce`): se le regole stanno in poche
righe, il cliente le ricopia guardando il comportamento, e il cloud protegge poco. Il valore del cloud cresce solo con
i dati di molti clienti. Quindi il cloud è soprattutto **misura del risparmio per la fattura**, e la protezione viene
dopo.

**Mappa degli errori (sezione 2), da coprire nel prototipo:**

| Guasto | Cosa succede | Cosa deve fare `fenvixd` |
|---|---|---|
| `fenvixd` si chiude o si blocca con sandbox congelate | Sandbox ferme per sempre | Un "cane da guardia" che scongela tutto se `fenvixd` non risponde (critico) |
| Cloud irraggiungibile | Niente regole nuove | Ultime regole per N giorni, poi smette di congelare e lo segnala |
| Firma delle regole non valida | Regole false | Rifiuta e tiene le precedenti; allarme |
| Riavvio del nodo con sandbox in swap | Swap perso | Nessun danno se lo swap è solo cache; da provare |
| Risvegli in massa | Disco e CPU saturi | Limite di risvegli contemporanei (già nei rischi di `agenti-revisione-ceo-13-12.md`) |

**Sicurezza (sezione 3):** DaemonSet privilegiato; chiave di firma delle regole da custodire (se rubata, un attaccante
manda regole a tutti i clienti); metadati in uscita solo cifrati (TLS) e con elenco pubblico dei campi.

**Fattura (sezione 4):** la RAM liberata la misura il nostro cloud; il cliente deve poterla ricontrollare con i suoi
strumenti (cgroup, Prometheus), sennò non si fida della percentuale.

## 6. Revisore esterno (agente indipendente, senza questa conversazione), 13/12

Codex non è installato: la voce esterna è un'altra istanza di Claude (fallback di gstack). Esito: **FINDINGS**.
Prima ho cercato di difendere il memo; ho dato ragione solo con la prova.

| Obiezione | Gravità | Mia risposta |
|---|---|---|
| F1 ScaleOps offre sia cloud sia tutto-in-casa; "console opzionale" non è sulla pagina | Media | **Ha ragione**, corretto in tabella |
| F2 ScaleOps non congela: tiene le sandbox accese e richiede Karpenter | Media | **Ha ragione**, verificato sulla fonte 2 ("stay up and ready", "EKS with Karpenter") |
| F3 MEXT "niente nel cloud" è una deduzione | Media | **Ha ragione**, etichettato |
| F4 Kubecost da fonte terza, cuore open source | Bassa | **Ha ragione**, etichettato |
| F5 i prezzi per vCPU sono listini pieni per un prodotto più ampio | Bassa | **Ha ragione**, corretto |
| F7 E2B BYOC non impara regole: paragone forzato | Bassa | **In parte.** Resta un esempio di "esecuzione dal cliente, comando dal venditore", che è il punto della tabella |
| F8 il cervello veloce sta comunque nel nodo: il piano non rispetta il vincolo di Mirko | Critica | **Ha ragione sul fatto**, ed era già nella mia sezione 5. Sezione 4 riscritta: lo dico apertamente a Mirko |
| F9 il canale dal nostro cloud a un DaemonSet privilegiato peggiora la sicurezza | Alta | **In parte.** Difesa: Cast AI fa proprio questo ("executes actions received from the Cast AI platform", fonte 5) e vende. Accetto che `fenvixd` deve funzionare anche senza cloud e che la chiave di firma va custodita |
| F10 la chiave che scade è un interruttore a distanza; il prezzo per vCPU è una licenza | Alta | **Ha ragione** su entrambi: tolti |
| F11 RAM liberata non è risparmio: Kubernetes guarda le richieste | Critica | **Ha ragione**: lo conferma ScaleOps, che abbassa le richieste (fonte 2). Messo come primo requisito del pilot |
| F12 manca il percorso del segnale dell'agente | Critica | **Ha ragione**: il prototipo lo riceve da un rigiocatore (`lab/exp9-densita-vera/PIANO.md` riga 34). Aggiunto |
| F13 sonde, swap del kubelet, sfratti, aggiornamenti | Alta | **Accettata** come lista da provare; non verificata da me su un cluster |
| F14 "caso peggiore = nessun risparmio" è falso | Alta | **Ha ragione**: con più sandbox per server, scongelare tutto può causare OOM. Corretto |
| F15 microVM e gVisor | Alta | **Accettata**: da provare a parte |
| F16 pacchetto sicurezza e acquisti (SOC 2, DPA) | Alta | **Accettata** per i permessi e lo swap cifrato. SOC 2: vero per i grandi clienti, da verificare per un pilot piccolo |
| F17 tenere acceso il cloud con le regole del progetto | Media | **Accettata come rischio**; il cloud dei pilot fa solo misura e apprendimento, non è nel percorso critico |
| F18 il memo parla di congelare, `handoff.md` di "ricalcolo" | Bassa | **Vero**: il metodo è passato a congelare+swap nella revisione CEO del 13/12 mattina (`agenti-revisione-ceo-13-12.md`). Il `handoff.md` va aggiornato |
