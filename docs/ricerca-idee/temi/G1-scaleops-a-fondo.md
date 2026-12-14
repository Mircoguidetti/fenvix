# G1 — ScaleOps a fondo: cosa fa davvero per agenti e sandbox, come, con quali limiti e perché (13/12/2026)

**Cosa vendiamo e a chi (riga di riferimento):** `fenvixd`, programma su ogni server che libera la RAM delle sandbox
degli agenti AI mentre aspettano, ad aziende che fanno girare o ospitano quelle sandbox. Questo file studia il
concorrente (ScaleOps) su quel mercato; non calcola mercati.

## Pagine lette

**Lette per intero (48):** G1001-blog-agentic, G1002-sa-1711, G1003-sa-0312, G1004-dealroom, G1005-video-reinvent,
G1006-applications, G1007-onepager, G1008-awsmp, G1010-home, G1012-pricing, G1014-agentic-product, G1015-careers,
G1018-kubecon-keynote, G1019-news, G1020-eks-auto, G1023-awsmp2, G1024-selfhosted, G1025-casestudies,
G1026-job-infra, G1027-job-researcher, G1028-job-ae-us, G1029-job-infra-tl, G1030-job-vp-ai, G1031-job-staff-be,
G1032-job-ai-platform, G1033-job-tpm, G1034-job-head-gam, G1035-job-pmm-us, G1036-job-support, G1037-gke-swap,
G1038-aks-custom-node, G1039-k8s-swap-mgmt, G1040-aws-builder-swap-karpenter, G1041-k8s-blog-node-swap,
G1043-aks-params, G1044-k8s-resize, G1045-prn-seriesc, G1046-tc-seriesc, G1047-sa-seriesc, G1048-tnw-seriesc,
G1049-scworld, G1050-adobe-cs, G1051-rokt-cs, G1053-mcp, G1060-ai-sre, G1061-partners, G1062-about, G1063-sacra.

Nota di metodo: delle pagine di ScaleOps e della documentazione (Google, Kubernetes) ho letto tutto il testo
dell'articolo/pagina; il menu e il piè di pagina, identici su ogni pagina dello stesso sito, li ho letti una volta
(G1001) e non a ogni pagina. Per le offerte di lavoro G1030-G1036 il paragrafo iniziale sull'azienda è identico a
G1026-G1029 (letto lì). G1023 ripete in parte G1008: letto tutto il testo nuovo (prezzi, recensione).

**Lette in parte (2):** G1042-karpenter-nodeclasses (sezioni `spec.kubelet`, AMI Family Support, `spec.userData`;
pagina di ~10.800 parole), G1065-eks-automode-nodeclass (introduzione, kubelet, sysctl; non la parte sulle reti).

**Bloccate o vuote (12):**
- G1009 G2 prezzi: HTTP 403. Stesso fatto (prezzo) trovato su AWS Marketplace (G1023).
- G1011 `scaleops.com/install.md`: HTTP 404 (la home la cita come istruzioni per agenti di codice).
- G1013 `docs.scaleops.com`: **la documentazione tecnica è dietro login** (rimanda a `auth.scaleops.com/u/login`).
  Requisiti tecnici cercati invece su blog, Marketplace e documentazione di Kubernetes/cloud.
- G1016 `scaleops.com/customers/`: 404. Clienti presi da G1025, G1045, G1046, offerte di lavoro.
- G1021 Azure Marketplace: 403. G1022 Google Cloud Marketplace: solo JavaScript, nessun testo.
- G1052 The New Stack: 403. G1054 `try.scaleops.com/playground`: rimanda al login.
- G1055 GitHub `scaleops-sh` e G1056 indice Helm: bloccati dal proxy di **questo ambiente** (non da ScaleOps).
- G1057 ArtifactHub: l'API risponde 404 per `helm/scaleops/scaleops` (nessun pacchetto pubblico con quel nome trovato).
- G1064 YouTube (intervista re:Invent, id `hjSF0LGo3Bk`): HTTP 429. **Nessuna trascrizione ottenuta.** Il contenuto
  dell'intervista l'ho preso dalle due sintesi (G1003 SiliconANGLE, G1004 Dealroom).
- Doppioni non contati: G1058 (= G1002), G1017 (= G1015). Non letta: G1059 (blog vLLM, solo GPU, fuori tema).

**Limite:** a metà lavoro il budget di ricerche web della sessione si è esaurito (limite condiviso fra tutti i
ricercatori). Da lì ho scaricato solo URL già noti (link dentro le pagine lette). Cose non cercate per questo motivo
sono in fondo.

---

## 1. Elenco preciso delle funzioni per agenti e sandbox

ScaleOps chiama il pacchetto **Agentic Workload Optimization** + **Agentic Reliability**, dentro "ScaleOps Core"
(menu di G1001: "ScaleOps Core — Autonomously orchestrate CPU and memory for every agent and application, tool and service").

| Funzione | Cosa dice ScaleOps (citazione) | Requisiti | Disponibilità | Fonte |
|---|---|---|---|---|
| **Riconoscere agenti, sandbox, MCP, tool** | "ScaleOps starts with detecting agents, sandboxes, MCP servers, tools and microservices across your clusters, and assigning each workload with a policy"; "detects ... from how they behave" | nessuno dichiarato | presente | G1001 |
| **Picchi (burst)** | "learns each agentic workload's idle and burst pattern and sets its resource request for the idle periods. It then puts these workloads on the Spiky policy, where they share larger nodes with enough headroom for their bursts" | "Burst handling runs on a standard install, without eBPF"; "on any Kubernetes, including EKS, GKE, AKS and on-premises clusters" | presente | G1001 |
| **Swap della memoria degli agenti fermi** | "Whenever a workload goes idle, ScaleOps moves the memory pages it isn't using to swap on the same node, which frees the RAM. ScaleOps then lowers the workload's memory request to match its active memory." | "needs eBPF enabled for ScaleOps, and it starts on Amazon EKS"; "Swapping idle memory starts on Amazon EKS with Karpenter"; "Swapping idle memory also creates its own swap-enabled node pool" | "starts on" = solo EKS+Karpenter oggi | G1001 |
| **Risveglio** | "When the workload wakes up, ScaleOps immediately brings its memory back into RAM before work resumes, so it picks up where it left off without a restart." | come sopra | presente | G1001 |
| **Pool di sandbox calde** | "Warm sandbox pools keep their size and their fast start, and the cluster needs fewer nodes to hold them." | come sopra | presente | G1001 |
| **Agentic Reliability (guasti)** | "learns which MCP servers, tools and microservices each agent depends on, and which of those calls fail. It then matches each failure to the dependency that ran short and gives that workload alone the headroom it needs." | "It needs eBPF enabled for ScaleOps" | presente | G1001 |
| **Grafo delle dipendenze** | "ScaleOps maps these dependencies and factors the full service graph into its resource decisions" | — | presente | G1014 |
| **Sandbox microVM e gVisor** | tabella di confronto: "Sandboxes Optimization — Yes. Rightsizes Micro VMs & gVisor." | non dichiarati | **solo una riga di tabella**, nessuna spiegazione; dice *rightsizes*, non *swap* | G1020 |
| **Osservabilità agenti** | "Agentic Workloads Observability — Yes. Visibility into agentic workflows." | — | riga di tabella | G1020 |
| **Spegnere** | "Turning automation off for a workload returns its resources to their original values." | — | presente | G1001 |
| **Cosa mostra per i risparmi** | "For each workload, ScaleOps shows its memory request, its usage and how much moved to swap, next to its health. Compare that with your node count before and after." | — | presente | G1001 |

Altre dichiarazioni sugli agenti, fuori dalle pagine di ScaleOps:
- Shafrir (CEO) a KubeCon, 17/11/2026: "ScaleOps has also added a capability that lets other workloads use an agent's
  resources while it sits idle. It also uses memory swap so an agent gets memory only when it needs it. The company
  says this makes running agents 90% more cost-efficient without moving off Kubernetes." [fonte: G1002; segmento
  sponsorizzato: "ScaleOps sponsored this segment of theCUBE"]
- Elyashar (CPO) a re:Invent, 3/12/2026: "places agents on nodes that let them burst, then reclaiming CPUs and memory
  while they sit idle. By the company's measurement, that packs up to 10 times more agents and sandboxes onto the
  same infrastructure" [fonte: G1003]. Cliente senza nome: "one customer's workload jump from zero to 42 CPUs in under
  a minute" [G1003].
- "agents crash due to not having enough resources 80% more often compared with traditional microservices" [G1002]
  (numero del venditore, metodo non pubblicato).

**Versioni di Kubernetes:** per la piattaforma ScaleOps dice "on any Kubernetes version, in any region" [G1020]. Per
la funzione swap **nessuna versione dichiarata**. Il blog cita lo swap di Kubernetes "stable in Kubernetes since 1.34"
[G1001]. [deduzione] Lo swap per container funziona solo con cgroup v2 (il blog di Kubernetes: "Kubernetes' swap
support resolves this by relying on cgroup v2" [G1041]), quindi è molto probabile che anche ScaleOps lo richieda; non
è scritto da nessuna parte.

**GA o anteprima?** Nessuna pagina usa "preview", "beta" o "GA" per la funzione agenti. Il blog la descrive al
presente e dice "Now we're expanding our platform to include new capabilities" [G1001]. Per la piattaforma in
generale: "ScaleOps is generally available and runs production environments for hundreds of customers" [G1020].
[deduzione] Disponibile su richiesta ai clienti; il fatto che la documentazione sia dietro login (G1013) impedisce di
sapere se nelle note di rilascio è marcata come anteprima.

**Prezzo della funzione agenti:** nessun prezzo separato pubblicato. È nel menu di "ScaleOps Core" [G1001, G1014],
quindi [deduzione] è compresa nel "ScaleOps Platform Fee" (vedi sezione 4).

**Uso reale:** l'unica recensione su AWS Marketplace dice: "We actually have the AI capabilities fully turned off, so
we do not utilize those at my company." [G1023] (un cliente, non sappiamo se si riferisce alle funzioni agenti o
all'"AI SRE Agent"). Nessun cliente nominato usa la funzione agenti (confermato: nessuna delle 48 pagine lo nomina).

---

## 2. Perché lo swap degli agenti parte solo su EKS con Karpenter

### 2a. Cosa dice Kubernetes upstream (documentazione ufficiale, dicembre 2026)

- Swap dei nodi GA dalla 1.34: "Kubernetes support for running nodes with swap enabled reached General Availability
  in v1.34" [G1041].
- Due comportamenti: "NoSwap (default) Workloads running as Pods on this node do not and cannot use swap." e
  "LimitedSwap Kubernetes workloads can utilize swap memory." [G1039]
- Con LimitedSwap la quota di swap di un container è **proporzionale alla sua richiesta di memoria**:
  "( containerMemoryRequest / nodeTotalMemory ) × totalPodsSwapAvailable" [G1039]. Inoltre "Pods that do not fall
  under the Burstable QoS classification (i.e. BestEffort / Guaranteed QoS Pods) are prohibited from utilizing swap
  memory" e "high-priority pods are not permitted to use swap" [G1039].
- Lo scheduler non conta lo swap: "Kubernetes 1.37 does not support allocating Pods to nodes in a way that accounts
  for swap memory usage." [G1039]
- Ridimensionamento in place (GA dalla 1.35): "Swap: Pods utilizing swap memory cannot resize memory requests unless
  the resizePolicy for memory is RestartContainer." [G1044, ultima modifica 13/11/2026, versione 1.37]

**[deduzione, con calcolo]** Quello che ScaleOps promette è il contrario di ciò che lo swap standard permette:
1. ScaleOps **abbassa** la richiesta di memoria dell'agente fermo [G1001]. Con LimitedSwap la quota di swap del
   container è richiesta/RAM del nodo × swap disponibile [G1039]: se la richiesta scende, **scende anche lo swap che il
   container può usare**. Esempio: nodo da 64 GiB, 64 GiB di swap per i pod, agente con richiesta 4 GiB → quota swap
   4/64 × 64 = 4 GiB; se ScaleOps abbassa la richiesta a 0,5 GiB → quota 0,5 GiB. Proprio quando vorrebbe mandare in
   swap di più, il kubelet gliene concede di meno.
2. ScaleOps dice "without a restart" [G1001]; upstream, un pod che usa swap non può cambiare la richiesta di memoria
   senza riavvio [G1044].
3. Quindi ScaleOps **non può usare lo swap standard di Kubernetes così com'è**: deve controllare da sé lo swap di ogni
   container (eBPF, scrittura diretta dei limiti nel cgroup) su nodi configurati da lui. È coerente con "creates its
   own swap-enabled node pool" [G1001]. Il memo `scaleops-agenti.md` (sezione 3, codice del kubelet
   `pkg/kubelet/allocation/handlers.go`) aveva già visto che il blocco del ridimensionamento guarda il modo di swap
   del kubelet: con `NoSwap` il ridimensionamento passa. **Non ho riletto io quel codice** (GitHub bloccato in questo
   ambiente, G1055): la catena "kubelet NoSwap + swap gestito da ScaleOps" resta una deduzione.

### 2b. Perché EKS **con Karpenter** (e non EKS Auto Mode)

- Con Karpenter un gruppo di nodi con swap è **un oggetto Kubernetes**: l'EC2NodeClass accetta `userData` (script al
  boot) e "Any KubeletConfiguration field from the Kubernetes library bundled with this Karpenter version is
  configurable" (solo con AL2023: "Only the AL2023 AMI family bootstraps nodes with a full kubelet configuration
  document") [G1042]. Un dipendente AWS mostra esattamente questo: EC2NodeClass con file di swap creato nello
  `userData` e kubelet con `failSwapOn: false` e `swapBehavior: LimitedSwap`, più un NodePool con taint `swap=true`
  [G1040]. EKS non ha un interruttore "swap" gestito: si fa così [G1040].
- [deduzione] Un prodotto che si installa con Helm dentro il cluster può creare EC2NodeClass e NodePool con i permessi
  Kubernetes, **senza chiavi del cloud**. ScaleOps stesso scrive che non chiede permessi cloud "Except for Cloud Cost
  Integration and Cloud Node Integration" [G1020]. Su GKE e AKS creare un gruppo di nodi vuol dire chiamare l'API del
  cloud (`gcloud container node-pools create` [G1037], `az aks nodepool add` [G1038]).
- **EKS Auto Mode** (Karpenter gestito da AWS): il NodeClass accetta solo un elenco chiuso di impostazioni del kubelet
  (`maxPods`, `podPidsLimit`, `idsPerPod`, `singleProcessOOMKill`, `eviction`, `logging`, `cpuManager`,
  `topologyManager`, `allowedUnsafeSysctls`) — **niente `failSwapOn` né `memorySwap`** — e i sysctl sono "Only the
  sysctls listed" [G1065]; "EKS Auto Mode nodes don't support direct SSH or AWS Systems Manager (SSM) access" [G1065].
  [deduzione] Su Auto Mode un gruppo di nodi con swap non si può creare: per questo ScaleOps scrive "EKS with
  Karpenter", non "EKS".

### 2c. GKE a dicembre 2026 (documentazione Google, letta intera)

- Swap gestito da Google, pagina marcata "Standard" (non Autopilot), senza scritta Preview: "GKE clusters must be
  version 1.34.1-gke.1341000 or later" [G1037].
- "Only Pods that have the Burstable Quality of Service (QoS) class can use node memory swap." [G1037]
- **"To resize the memory resources of containers, you must set the container resize policy to RestartContainer."**
  [G1037]
- "GKE calculates container swap limits based on the container's memory resource limits and the node's total memory."
  [G1037]; swap cifrato di default; su boot disk "cannot exceed 50% of the boot disk's total capacity"; Local SSD
  supportati [G1037].
- Google lo presenta come rete di sicurezza: "Node memory swap is intended as a safety net for unpredictable memory
  spikes, not a replacement for sufficient physical memory." [G1037]
- Ma lo spinge proprio per le sandbox degli agenti: blog ufficiale di Kubernetes (5/10/2026, Ocean Xie e Yuan Wang):
  gVisor Python sandbox da 80 a 240 pod (+200%), Chrome su gVisor da 80 a 160, Chrome su **Kata da 40 a 50** (+25%,
  "before CPU saturation"); "this is natively supported on Google Kubernetes Engine via Node Memory Swap configured on
  Local SSD profiles" [G1041]. Dati del venditore (Google), su carichi diversi dai nostri.

**[deduzione]** Su GKE il modello di ScaleOps (abbassare la richiesta di memoria **senza riavvio** mentre la memoria è
in swap) si scontra con la regola esplicita di Google (memoria ridimensionabile solo con riavvio). In più lo swap su
GKE lo configura Google e i gruppi di nodi si creano con l'API cloud. Quindi non basta "portare" il codice EKS su GKE.

### 2d. AKS a dicembre 2026 (documentazione Microsoft, letta intera)

- Si può creare un file di swap (`swapFileSizeMB`: "specifies the size in MB of a swap file to create on the agent
  nodes from this node pool") e permettere al kubelet di partire con swap (`"failSwapOn": false`) [G1043, G1038].
- L'elenco completo dei parametri kubelet configurabili su Linux **non contiene** `memorySwap`/`swapBehavior` [G1043].
  [deduzione] Quindi i pod restano nel comportamento predefinito NoSwap ("Workloads ... do not and cannot use swap"
  [G1039]): su AKS lo swap per i pod non è disponibile in modo gestito. Un prodotto dovrebbe gestirlo da sé, e creare
  i nodi con `az aks nodepool add` [G1038], cioè con permessi cloud.

### 2e. Perché prima AWS: i soldi

- 7 casi cliente su 10 nella prima pagina sono "Cloud provider: AWS" (uno "AWS and Air-Gapped"); Booksy è GCP, Roku
  "Multi-Cloud", uno senza cloud scritto [G1025] (corretto il 14/12: prima diceva 8 su 10). Adobe: "hundreds of Amazon Elastic Kubernetes Service (Amazon EKS) clusters", "more than one
  million CPUs and thousands of GPUs" [G1050].
- Vendita insieme ad AWS: "co-sell with AWS teams", "procurement via ... AWS co-sell support shortens the time to
  value" [G1050]; offerta di lavoro "AWS Alliance Manager" [elenco Greenhouse]; il Technical Partner Manager deve
  "Own the co-build agenda with AWS & GCP" [G1033] (Azure non nominato).
- [deduzione] EKS+Karpenter è insieme il posto tecnicamente più facile (nodi configurabili con oggetti Kubernetes) e
  quello dove stanno i loro clienti. Non è un mercato scartato perché povero: è il **primo**.

### 2f. È temporaneo?

- La parola usata è "starts on Amazon EKS" [G1001]: lascia intendere che altri ambienti seguiranno. Nessuna data.
- Indizi per GKE: il TPM deve seguire "EKS/GKE" e "pod isolation all move the ground under our product" [G1033].
  Nessun indizio per AKS.
- **Conclusione [deduzione]:** la causa è **tecnica** (serve il controllo del kubelet e del file di swap dei nodi,
  che su EKS+Karpenter si ha con oggetti del cluster, su Auto Mode no, su GKE è gestito da Google con riavvio
  obbligatorio, su AKS manca lo swap per i pod) e **commerciale** (clienti su AWS). Su GKE ScaleOps può arrivarci
  creando i gruppi di nodi con permessi cloud e gestendo lo swap da sé, ma deve aggirare il modello di Google; quando,
  non si sa. **Non trattare "solo EKS" come un vantaggio duraturo per noi**: è probabile che si allarghi.

---

## 3. Come riconosce l'agente fermo, e cosa ammette di non saper fare

**Come (solo quello che dicono):**
- "tracks each workload's idle and active pattern" [G1001]; "learns each agentic workload's idle and burst pattern"
  [G1001]; "detects agents, MCP servers, sandboxes, tools and microservices from how they behave" [G1001].
- Shafrir: "We understand for every application: What is it connected to? What does it communicate with? What is the
  business state of every application? ... We learn from historical patterns." [G1002]
- Elyashar: il contesto viene da "consumption history, API response times and the dependencies between services"
  [G1003]; Dealroom: "deep context on clusters, nodes, workloads, API response times and dependencies" [G1004].
- eBPF: richiesto per swap e Reliability [G1001]. **Che cosa misura l'eBPF non è scritto.** [deduzione] Serve a vedere
  le chiamate di rete fra agente e dipendenze (per Reliability) e probabilmente l'attività della memoria per lo swap.
- Nessun segnale dall'agente: "with no changes to code, images or SDKs" [G1001]. È una scelta di prodotto (niente
  integrazione), che significa che il "fermo" è sempre **dedotto dal comportamento**, mai dichiarato dall'agente.

**Cosa non dice (cercato in tutte le 48 pagine):**
- quanto tempo deve passare prima di dichiarare un agente fermo;
- quanto dura il risveglio (latenza del ritorno in RAM) e cosa succede se l'agente si sveglia mentre la memoria è
  ancora in swap ("immediately brings its memory back into RAM before work resumes" [G1001] non dice come sa che il
  lavoro sta per ripartire);
- la cache dei file (page cache): non nominata;
- quanta RAM liberata davvero per agente: solo "up to 10 times more agents and sandboxes" [G1003, G1004] e "90% more
  cost-efficient" [G1002], senza metodo;
- dove sta lo swap (NVMe locale o EBS), se è cifrato.

**microVM, gVisor, Kata, Firecracker:**
- Il blog agenti (G1001), la pagina prodotto (G1014) e le interviste (G1002-G1004) **non nominano** microVM, gVisor,
  Kata o Firecracker.
- L'unico accenno è una riga di tabella nel confronto con EKS Auto Mode: "Sandboxes Optimization — Yes. Rightsizes
  Micro VMs & gVisor." [G1020]. Dice *rightsizes* (dimensiona le richieste), **non** dice che manda in swap la memoria
  dentro una microVM.
- Confronto con Agent Substrate (Google, CNCF): Substrate "saves its memory and files to storage and frees the
  sandbox", ma richiede "agents run as Actors on pools of pre-started Workers and reconnect their open network
  connections after each resume"; ScaleOps "takes the opposite approach ... without a migration project" [G1001].
- [deduzione] Con Kata/Firecracker la memoria dell'agente è dentro la VM: da fuori il nodo vede il processo della VM,
  non le pagine dei processi dell'agente. Il blog di Kubernetes mostra che anche lo swap del kernel rende poco con Kata
  (+25%) rispetto a gVisor (+100/200%) [G1041]. Che ScaleOps sappia fare swap selettivo dentro una microVM **non è
  scritto da nessuna parte**.

---

## 4. A chi vende e come prezza

**Chi compra:**
- Utente/campione: "technical audiences (DevOps, SRE, Platform Engineers, etc.)" [G1028]; domanda di assunzione:
  "Do you have experience selling directly to Platform Engineering, DevOps, SRE, or Cloud Infrastructure teams?" [G1028].
- Chi firma / sponsor: "executive sponsor for strategic customers, building strong relationships with DevOps
  leadership, CTOs, FinOps, and C-suite stakeholders" [G1034]. Recensione: "I didn't work with the contract directly.
  That was more done by our management level." [G1023]
- Dimensione: casi cliente da 500-700 dipendenti (Booksy) a 70.000 (Kingfisher); Adobe 30.000+ e 500+ cluster EKS
  [G1025, G1050]. Clienti nominati: Adobe, Wiz, DocuSign, Coupa [G1045]; + Salesforce [G1046, G1048]; + Epic Games,
  Northwestern Mutual, Coinbase [G1026, offerte di lavoro]; Outbrain [G1008]; Kingfisher, OutSystems, Rokt, Armis,
  Island, Roku, Vantor, Booksy [G1025].
- Vendita: diretta con Sales Engineer ("Own the entire sales process ... with the help of a Sales Engineer" [G1028]),
  AWS Marketplace con offerte private [G1008], partner con "revenue share" [G1061].
- Percorso: "starts in read-only mode, showing projected savings and reliability gains" [G1003]; Adobe in POC:
  "automated 240 of 516 Amazon EKS clusters. This projected out to yearly savings of $7 million based just on the POC.
  With full deployment, Adobe projects to save $30 million per year." [G1050] (numeri del venditore).

**Come prezza (fatti):**
- Sito: "Get a custom quote. ScaleOps' pricing model depends on factors specific to your environment" [G1012].
- **AWS Marketplace, listing SaaS (prodview-t6ctoxyyxp5zs):** "ScaleOps Platform Fee — A fixed rate for ScaleOps
  platform — $4,167.00 [Cost/month] — $9.00 /unit [Overage]"; "ScaleOps GPU Platform Fee — $4,167.00 — $150.00
  /unit"; contratti da 1 o 12 mesi; "You pay upfront or in installments ... Usage-based pricing is in effect for
  overages"; "Contact the vendor for how a unit maps to clusters or workloads"; "Try this product free according to
  the free trial terms" [G1023]. [deduzione] $4.167 al mese = circa $50.000 l'anno come base; l'unità non è
  definita (probabile nodo o vCPU, non verificato).
- Altra scheda Marketplace: "Custom pricing options. Request private offer" [G1008].
- Rokt: "positive return on its initial contract commitment" [G1051] → impegno contrattuale fisso.
- Sacra (terzi, pagina ferma alla Series B di nov. 2024): "tiers ranging from $500-$2,000+ per month for standard
  plans, plus custom enterprise pricing" [G1063]. **In contraddizione con AWS (G1023).**
- **Niente percentuale del risparmio** in nessuna delle 48 pagine: prezzo a contratto + unità + eccedenze.
- Per confronto, ScaleOps scrive che il ridimensionamento di EKS Auto Mode "charges a ~12% fee on the On-Demand price of
  every node", che con sconti fino al 70% "works out to ~40% on top of what they actually pay for compute" [G1020]
  (calcolo di ScaleOps su un concorrente: 12/30 = 40%).

**Dimensione dell'azienda:** Series C $130M a "valuation exceeding $800 million", "total funding to more than $210
million" (30/3/2026) [G1045]. Crescita: "over 350% year-over-year growth" [G1045, G1048] **ma** TechCrunch scrive
"more than 450% year-over-year growth" [G1046] — le due cifre non tornano. "more than 120 employees" [G1048].
Ricavi: non pubblicati (cercato in G1045-G1048, G1063).

---

## 5. Tutti i limiti che ScaleOps dichiara o lascia capire, e il perché

| # | Limite (citazione) | Fonte | Perché [deduzione salvo dove c'è fonte] |
|---|---|---|---|
| 1 | Swap "starts on Amazon EKS with Karpenter" | G1001 | Serve controllare kubelet e file di swap dei nodi: con Karpenter si fa con oggetti del cluster (G1042, G1040); su Auto Mode non ci sono i campi (G1065); su GKE ridimensionare la memoria richiede riavvio (G1037); su AKS niente swap per i pod (G1043). Più: clienti soprattutto AWS (G1025). Vedi sezione 2. |
| 2 | Swap e Reliability "need eBPF enabled for ScaleOps" | G1001 | Servono dati dal kernel (chiamate fra servizi, attività dei processi) che le metriche di Kubernetes non danno. Conseguenza: componente privilegiato sul nodo, quindi revisione di sicurezza più dura. Cosa misura l'eBPF non è scritto. |
| 3 | Swap "creates its own swap-enabled node pool" | G1001 | Lo swap standard non può essere usato (quota legata alla richiesta, niente resize senza riavvio: G1039, G1044); quindi nodi suoi, separati con taint come raccomanda Kubernetes ("taint nodes with swap available" G1039). Conseguenza: gli agenti devono spostarsi su quei nodi. |
| 4 | "acts only on the ones you turn on"; si parte "read-only" | G1001, G1003 | Fiducia: il cliente prova prima in sola lettura (Adobe, Salesforce: "in read-only mode on their hardest environments" G1002). |
| 5 | Nessun cambio a codice/SDK → il "fermo" è dedotto ("from how they behave") | G1001 | Scelta di prodotto per vendere a tutti senza integrazione. Conseguenza: non sa *prima* quando l'agente riparte; deve imparare il pattern (storico). |
| 6 | Burst: margine condiviso "sizes each node's reserved headroom to cover overlapping bursts" | G1001 | Rischio dichiarato implicitamente: due picchi insieme. Lo gestisce lasciando spazio libero, cioè non riempie il nodo al 100%. |
| 7 | Lo swap di Kubernetes "can swap out memory an active workload still needs" e "never lowers a resource request" | G1001 | È il limite del concorrente gratuito (swap standard) che ScaleOps usa per vendersi: senza abbassare la richiesta lo scheduler non mette più pod (confermato da G1039: lo scheduler non conta lo swap). |
| 8 | MicroVM/gVisor: solo "Rightsizes" | G1020 | Non promette swap dentro le VM. Con Kata/Firecracker la memoria dell'agente è dentro la VM, invisibile dall'host (deduzione; G1041 mostra resa bassa dello swap con Kata). |
| 9 | Prezzo "custom", unità non definita | G1012, G1023 | Vende a grandi aziende con contratti annui negoziati. |
| 10 | Documentazione dietro login | G1013 | Scelta commerciale: si vede il prodotto solo dopo contatto/prova. |
| 11 | Agent Substrate libera *tutta* la memoria, ScaleOps no (tiene l'agente acceso, libera solo le pagine inutilizzate) | G1001 | Scelta: niente migrazione in cambio di meno memoria liberata. ScaleOps lo presenta come vantaggio, ma ammette che Substrate "holds none of its memory". |
| 12 | Kubernetes soltanto | G1024, G1006 | Tutta la piattaforma è un operatore Kubernetes ("lightweight Kubernetes deployments in a dedicated namespace" G1024). Sandbox fuori da Kubernetes (VM su server propri) non sono raggiungibili. Perché: il loro mercato sono le squadre piattaforma Kubernetes (G1028). |
| 13 | "If ScaleOps components go down, your running agents continue unaffected" | G1006 | Garanzia di sicurezza; non dice cosa succede alla memoria già in swap se il componente cade (non verificato). |

---

## Correzioni ai memo esistenti

1. **`concorrenti-microvm.md` riga 34 ("ScaleOps non tocca le microVM, almeno a quanto si legge") e
   `scaleops-agenti.md` ("la pagina non nomina gVisor, Kata o microVM"; "se gestisce Kata o gVisor dall'esterno: le sue
   pagine non li nominano"):** il blog agenti non li nomina, è vero, ma **un'altra pagina di ScaleOps sì**: "Sandboxes
   Optimization — Yes. Rightsizes Micro VMs & gVisor." [G1020, 25/11/2026]. La pagina dice *dimensiona*, non *manda in
   swap*. Va scritto così, non "non tocca".
2. **Prezzo (`scaleops-agenti.md`, `scaleops-cosa-fa-in-piu.md`: "non pubblicato", Sacra 500-2.000 $/mese):** c'è un
   prezzo pubblico su AWS Marketplace: **$4.167/mese** di "Platform Fee", eccedenze **$9/unità** (GPU $150/unità),
   contratti 1 o 12 mesi, prova gratuita [G1023]. Il dato Sacra è vecchio (pagina ferma alla Series B) e contraddice
   AWS.
3. **Raccolta totale ("il totale raccolto non l'ho trovato", `scaleops-cosa-fa-in-piu.md`):** "more than $210 million"
   [G1045, G1046, G1047, G1048].
4. **Titolo SiliconANGLE 17/11:** il memo lo chiama "Autonomous orchestration helps Kubernetes keep up with AI agents"
   (è il `<title>` della pagina); il titolo dell'articolo è "Idle, then spiking: Why AI agents are breaking Kubernetes
   resource planning" [G1002]. L'articolo dice anche cose che il memo non riporta: "lets other workloads use an agent's
   resources while it sits idle" e "90% more cost-efficient", e che è un **segmento sponsorizzato da ScaleOps**.
5. **Clienti:** oltre ai nomi del memo, Coupa [G1045], Epic Games, Northwestern Mutual, Coinbase [G1026]. Il memo
   citava SC Media che "lo rende più forte del vero": confermato, SC Media scrive "Major enterprises, including Adobe
   Inc. and Salesforce Inc., have begun adopting these automated strategies" [G1049], mentre la fonte dice solo
   "read-only mode on their hardest environments" [G1002].
6. **"Swap degli agenti solo EKS" come "spazio aperto per noi" (`scaleops-cosa-fa-in-piu.md`,
   `rischio-ai-rifare-software.md` riga 90):** il limite è vero, ma la parola "starts" e le offerte di lavoro (GKE
   [G1033]) dicono che probabilmente si allargherà. Su GKE c'è però un ostacolo tecnico vero (resize memoria solo con
   riavvio [G1037]), su AKS manca lo swap per i pod [G1043]. Va scritto con il perché, non come spazio libero.
7. **Documentazione:** i memo dicevano che il prodotto non si prova senza account; confermato anche per la
   documentazione: `docs.scaleops.com` rimanda al login [G1013].
8. Crescita: il memo non la citava; attenzione che le fonti si contraddicono (350% [G1045] contro 450% [G1046]).

## Cosa non ho potuto verificare (e cosa ho cercato)

- **Trascrizione dell'intervista re:Invent e del keynote KubeCon** (dove "ScaleOps frees memory on idle agents on the
  KubeCon North America main stage" [G1001]): YouTube risponde 429 (G1064); nessuna trascrizione trovata. Le sintesi
  G1003/G1004 sono di terzi.
- **Documentazione tecnica, chart Helm, codice:** dietro login (G1013), GitHub bloccato da questo ambiente (G1055,
  G1056), ArtifactHub senza pacchetto (G1057). Quindi: versione minima di Kubernetes per lo swap, uso di cgroup v2,
  cosa misura l'eBPF, dove sta il file di swap, latenza del risveglio → **non verificati**.
- **Che cosa sia "un'unità"** nel prezzo AWS: la pagina dice di chiedere al venditore [G1023].
- **Se la funzione agenti è GA o anteprima:** nessuna pagina pubblica lo dice.
- **Clienti che usano davvero la funzione agenti:** nessuno nominato; l'unica recensione dice di avere le funzioni AI
  spente [G1023].
- **G2 e recensioni:** G2 bloccato (403, G1009); Azure e Google Marketplace illeggibili (G1021, G1022).
- **Interviste dove Shafrir parla di prezzo e strategia** oltre a G1002, G1045-G1048: non cercate oltre perché il
  budget di ricerche web della sessione si è esaurito a metà lavoro. Da cercare in un giro successivo: podcast o
  interviste a Shafrir/Elyashar su agenti e prezzi; note di rilascio pubbliche; KubeCon keynote (id `trEw-xs6TNk`).
- **Il comportamento NoSwap del kubelet che sblocca il resize** (base della deduzione 2a.3): viene dal memo
  `scaleops-agenti.md` (codice del kubelet); non l'ho riletto io.
- **Numeri "10 volte", "90%", "80%", "42 CPU", $7M/$30M di Adobe:** numeri del venditore, nessun metodo pubblicato.
