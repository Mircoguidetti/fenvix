# ScaleOps: lettura completa delle fonti nel ramo `claude/agenti` (14-12-2026)

Richiesta di Mirko: leggere tutte le fonti su ScaleOps nel repo. Elenco: `git grep -l -i scaleops origin/claude/agenti --
docs/ricerca-idee/fonti` = 82 file; 14 hanno lo stesso testo di un altro (diverso solo l'intestazione), quindi 68 testi
diversi, tutti letti. Letti senza righe vuote e senza le righe di menu che compaiono in 8 o più file (elenco dei menu
letto una volta). Le citazioni sono parola per parola dal file indicato.

Copie identiche (stesso testo): G2039, G3044, G4006, I1018 = G1001; G2035, G4017 = G1004; G1016 = G1011; G1017 = G1015;
G4018 = G1003; G1054 = G1013; G4028 = G1012; D002 = B024; G1063 = B012; G1046 = B011.

## Appunti per fonte

### G1001 blog agenti (26/11/2026, Tom Rahav e Gilad Elyashar)
- Due funzioni nuove: "Agentic Workload Optimization" (picchi + memoria ferma) e "Agentic Reliability" (dipendenze).
- Picchi: "learns each agentic workload's idle and burst pattern and sets its resource request for the idle periods",
  politica "Spiky" su nodi più grandi condivisi; "runs on a standard install, without eBPF" su "any Kubernetes,
  including EKS, GKE, AKS and on-premises clusters".
- Memoria ferma: "moves the memory pages it isn't using to swap on the same node, which frees the RAM. ScaleOps then
  lowers the workload's memory request"; al risveglio "immediately brings its memory back into RAM before work
  resumes"; le sandbox "stay up and ready". Requisiti: "needs eBPF", "starts on Amazon EKS with Karpenter", "creates
  its own swap-enabled node pool".
- Chi è fermo: "detects agents, MCP servers, sandboxes, tools and microservices from how they behave".
- Contro lo swap di Kubernetes 1.34: "reacts to memory pressure without knowing which workload is idle" e "never lowers
  a resource request".
- Contro Google Agent Substrate (open source, 1.0, CNCF): salva memoria e file e libera la sandbox, ma obbliga al
  modello Actor/Worker e a riconnettere le connessioni.
- Verifica dei risparmi: per ogni workload mostra richiesta, uso, quanto è in swap; "Compare that with your node count".
- Self-hosted, installato con Helm, dati nel cluster. Nessun numero di risparmio, nessun cliente per gli agenti.

### Pagine piccole di ScaleOps
- G1005 video re:Invent 2026 (CPO Gilad Elyashar a theCUBE): carenza di calcolo, prezzi di GPU, CPU e memoria in
  salita; "AWS the supply layer and ScaleOps the utilization layer"; fiducia "from a read-only deployment to a
  self-hosted setup". Video non visto (YouTube), solo descrizione.
- G1007 volantino nov. 2025: "Cut Costs by up to 80%"; funzioni: rightsizing dei pod, repliche, posizionamento, Karpenter,
  nodi, Spot, JVM, monitoraggio costi; "Install in 2 minutes with a single Helm command".
- G1009 G2 prezzi: pagina bloccata (JS). G1011 install.md: "Page not found". G1013 docs: vuota. G1021 Azure: errore.
  G1022 GCP: non caricata. G1055/G1056 GitHub: bloccati dalla sessione. G1057 Artifact Hub: vuota.
- G1012 prezzi: "Get a custom quote", nessun prezzo pubblico sul sito.
- G1014 pagina prodotto agenti: parla solo di picchi, politiche dedicate e grafo dei servizi collegati (MCP, database);
  "Starts in read-only", "Your data remains in your cluster"; installazione anche da Claude Code e Cursor con plugin.
  Non parla di swap.
- G1015 lavora con noi: posizioni non caricate. Testo comune alle offerte: clienti "Adobe, Wiz, Epic Games,
  Northwestern Mutual, Coinbase, DocuSign, and Fortune 100 companies"; "over $210M in funding"; "reduction of cloud
  costs by up to 80%".
- G1018 keynote KubeCon 2026 (CEO Yodar Shafrir): solo descrizione, nessun numero.
- G1019 notizie: Series C da 130 M$ "at Over $800M Valuation"; prodotto AI Infra che "slashes GPU costs for
  self-hosted enterprise LLMs by 50% for early adopters"; Smart Pod Placement.
- G1024 self-hosted: "not a SaaS solution", "zero external dependencies", air-gapped, FedRAMP/FIPS; "runs on any
  Kubernetes platform including EKS, GKE, AKS, OpenShift, Rancher, Oracle Cloud, Alibaba".
- G1025 casi clienti (tutti su rightsizing, nessuno sugli agenti): Kingfisher (70.000 dipendenti, AWS), OutSystems
  (-43% calcolo), Rokt, Adobe (500+ cluster EKS, -38%), Armis (-30% vCPU), Island (-40% vCPU), Roku (110+ cluster),
  Vantor (-62% CPU, air-gapped), istituto finanziario Fortune 500, Booksy (GCP).
- P3025 elenco del blog (13/12 sera): ultimo articolo 26/11/2026 sugli agenti; prima, 21/8/2026 "The Real Cost of
  Always-On AI Agents on Kubernetes (and How to Kill Idle GPU Burn)".

### G1002 SiliconANGLE 17/11/2026 (KubeCon, CEO Yodar Shafrir; segmento sponsorizzato da ScaleOps)
- "agents crash due to not having enough resources 80% more often compared with traditional microservices".
- Rightsizing, repliche e posizionamento "cuts cloud costs by 70% to 80%" (dice l'azienda).
- Clienti nominati: Adobe e Salesforce partono in sola lettura.
- "lets other workloads use an agent's resources while it sits idle" e "uses memory swap so an agent gets memory only
  when it needs it": "makes running agents 90% more cost-efficient without moving off Kubernetes" (dice l'azienda).

### G1003 SiliconANGLE 3/12/2026 (re:Invent, CPO Gilad Elyashar; theCUBE partner pagato di re:Invent)
- Carenza partita dalle GPU, ora anche CPU e memoria; capacità pagata e ferma.
- Un cliente: carico "from zero to 42 CPUs in under a minute".
- "packs up to 10 times more agents and sandboxes onto the same infrastructure" ("By the company's measurement").
- GPU frazionate automatiche; parte in sola lettura, self-hosted.

### G1004 Dealroom 4/12/2026 (riassunto della stessa intervista di G1003)
- Stessi punti: 10 volte più agenti, 42 CPU, 80% più guasti; "works with and tunes AWS offerings such as EKS, Spot and
  Karpenter"; AWS "supplying capacity", ScaleOps "helping customers use it optimally".

### G1006 pagina "Applications"
- Rightsizing continuo senza riavvii ("In-Place Pod Resize"), avvio con più CPU poi ritorno, reazione ai picchi,
  guarigione automatica (throttling, OOM, sonde), storage effimero, repliche, JVM. Lavora insieme a HPA, KEDA,
  Karpenter, Cluster Autoscaler. "If ScaleOps components go down, your running agents continue unaffected."
- Citazione cliente: "reducing our cloud cost by over 50%" (Cristian Felix). Nessun dato sugli agenti.

### G1008 AWS Marketplace, offerta privata
- "eliminates up to 80% of Kubernetes cloud spending"; installazione Helm da ECR Public "only 2 minutes"; parte in sola
  lettura; "Custom pricing options", offerta privata. Clienti nominati: Wiz, Outbrain. 0 recensioni sul marketplace.
- Altri prodotti dello stesso venditore: ScaleOps GPU Platform, servizi di Proof of Concept e DevOps.

### G1010 home page
- "Trusted by 100s of Enterprises"; valutazione 4.8/5; "Cut infrastructure costs by up to 80%"; numeri di un caso
  cliente: 62% CPU, 40% memoria, 40%+ costi, 90%+ automazione. Gestisce "agents, tools, sandboxes, applications".
- Installazione anche con prompt per Claude Code, Cursor e altri agenti.

### G1020 blog ScaleOps 25/11/2026: confronto con EKS Auto Mode resource optimization
- AWS (17/11/2026, anteprima): rightsizing di CPU e memoria nei cluster EKS Auto Mode da storico (~12 ore), un solo
  profilo, solo Deployments e StatefulSets, 7 regioni su 39, Kubernetes 1.36+, "~12% fee on the On-Demand price of
  every node" (secondo ScaleOps).
- **Tabella "Agentic workloads management"**: ScaleOps "Sandboxes Optimization — Yes. Rightsizes Micro VMs & gVisor";
  "Smart AI Agents Policies"; "Agentic Workloads Observability". Quindi ScaleOps DICHIARA di gestire microVM e gVisor
  (il nostro memo `scaleops-agenti.md` diceva "la pagina non nomina gVisor, Kata o microVM": vero solo per il blog
  G1001, non per questa pagina).
- "generally available and runs production environments for hundreds of customers"; supporta Spark, Flink, GitHub
  Runners, Kafka, Airflow; "Runs anywhere: EKS, GKE, AKS, on-premise"; ridimensionamento in place via admission
  controller; agente AI SRE in Slack; MCP.

### G1023 AWS Marketplace, offerta SaaS con prova gratuita
- Prezzi (contratto di 1 mese): "ScaleOps Platform Fee" 4.167 $/mese, eccedenza 9 $/unità; "ScaleOps GPU Platform
  Fee" 4.167 $/mese, eccedenza 150 $/unità. Cosa sia un'"unità" non è scritto ("Contact the vendor").
- "we do not currently support refunds, but you can cancel at any time".
- Una sola recensione AWS (16/6/2026, cliente su AWS da 12 mesi): "reduced our costs by about 45 percent", "we would
  not have been able to build this product in-house without having more employees", comprato direttamente da
  ScaleOps e non dal marketplace; "We actually have the AI capabilities fully turned off".
- Concorrenti messi a confronto dal marketplace: Spot.io (Spot), Pepperdata (Kubernetes ed EMR).

### G1026-G1036 offerte di lavoro (Greenhouse, lette il 13/12)
- Ruoli: Infra Engineer e Team Lead (Israele), Researcher, Account Executive USA, VP AI, Staff Backend, AI Platform,
  Technical Partner Manager (Tel Aviv), Head of Global Account Management (Boston), Product Marketing Manager (Boston),
  Technical Support Engineer.
- Tecnologia: Kubernetes, Helm, Go; prodotto self-hosted più "our SaaS platform"; cloud AWS, GCP, Azure.
- G1033: "Our Alliance partners (AWS, Azure, GCP, Nvidia) are our most important go-to-market partners"; co-sviluppo
  con i team EKS/GKE e Karpenter; "our agent, our scheduler, and especially our GPU device plugin"; marketplace AWS/GCP.
- G1034: strategia su rinnovi, upsell ed espansione nei clienti enterprise (venditore enterprise classico).
- G1035: rapporti con Gartner e Forrester, analisi vittorie/sconfitte.
- Nessuna offerta parla di agenti, swap o sandbox.

### G1045 PR Newswire, Series C (30/03/2026)
- $130M Series C, valutazione oltre $800M, guidata da Insight Partners; partecipano Lightspeed, NFX, Glilot, Picture
  Capital; totale raccolto oltre $210M.
- Dice: riduce i costi cloud e AI "by up to 80%"; gestisce GPU e calcolo "ensuring every AI agent, model, and
  application gets exactly what it needs".
- Clienti: Adobe, Wiz, DocuSign, Coupa, aziende Fortune 500.
- Crescita "over 350% year-over-year"; team triplicato in 12 mesi, vuole triplicarlo ancora entro fine anno.
- Self-hosted; cloud, on-prem, air-gapped. CPU, memoria e GPU.

### B011 TechCrunch, Series C (30/03/2026)
- Stessi soldi; fondata nel 2022 da Yodar Shafrir, ex ingegnere di Run:ai (comprata da Nvidia).
- Concorrenti citati: Kubecost e Spot.
- Clienti: Adobe, Wiz, DocuSign, Salesforce, Coupa. Sede New York; clienti anche in Europa e India.
- Series B: $58M a novembre 2024.
- Crescita: qui "more than 450% year-over-year". ATTENZIONE: il comunicato ufficiale (G1045) dice 350%. Le due fonti
  non concordano; il numero ufficiale dell'azienda è 350%.

### G1047 SiliconANGLE, Series C (30/03/2026)
- Funzioni: numero di repliche da storico e previsioni del traffico; imposta i "disruption budget" di Karpenter;
  regole di scala personalizzate (es. più repliche nell'ora di punta); consolida le istanze; sposta carichi su spot.
- Java: cruscotti che mostrano le app Java con uso di memoria inefficiente (solo cruscotti, lo sviluppatore corregge).
- Soldi per triplicare il personale e per nuove funzioni sui carichi AI.

### G1048 The Next Web, Series C (30/03/2026)
- Crescita "350%+": conferma il comunicato ufficiale (TechCrunch dice 450%).
- Il round include una vendita di azioni secondarie "worth tens of millions" per i dipendenti.
- Prodotto: rightsizing dei pod, repliche, nodi, spot, e sempre più GPU e modelli AI.
- Su AWS, Azure e Google Cloud Marketplace; FIPS per FedRAMP.
- Oltre 120 dipendenti (Israele, Nord America, Europa).
- Concorrenti: Cast AI, Kubecost, Spot.

### G1049 SC Media (18/11/2026), riassunto di un articolo SiliconANGLE
- Shafrir: i carichi da agenti hanno l'80% in più di probabilità di andare in crash dei microservizi tradizionali,
  per mancanza di risorse. Questo spinge a sovradimensionare.
- Risposta: allocazione autonoma in tempo reale, repliche e posizionamento sui nodi, "memory swapping", riuso delle
  risorse ferme. Riduzione costi "reportedly" 70-80%.
- Adobe e Salesforce "have begun adopting these automated strategies" (non dice che usano lo swap per agenti).

### G1050 caso Adobe (pagina ScaleOps, con AWS)
- Adobe: centinaia di cluster EKS, oltre 1 milione di CPU e migliaia di GPU. Lo strumento interno di rightsizing era
  poco usato per problemi di prestazioni; gli sviluppatori preferivano sovradimensionare.
- Cosa ha messo ScaleOps: rightsizing continuo dei pod (requests/limits in tempo reale), bin packing con Karpenter,
  GPU (più pod sulla stessa GPU), scelta dei tipi di nodo per Karpenter. Niente swap, niente agenti.
- Prova (POC): 240 cluster su 516; risparmio proiettato $7M/anno dalla sola prova; a regime Adobe "projects" $30M/anno.
  Sono proiezioni, non risparmi misurati. Adobe rinnova ed espande.
- Vendita con AWS: co-sell, AWS Marketplace, Solutions Architect di AWS.
- Fatto utile: Adobe aveva GIÀ uno strumento fatto in casa e ha comprato comunque ScaleOps.

### G1051 caso Rokt
- Azienda e-commerce, 501-1000 dipendenti, AWS EKS/EC2.
- ScaleOps messo in produzione già durante la prova; "no code changes and no policies to write".
- Risultato dichiarato: ritorno positivo sul primo impegno contrattuale senza costruirsi uno strumento in casa.
  Nessun numero di risparmio. Niente agenti.

### G1053 ScaleOps MCP
- Server MCP: da Claude, Claude Code, Cursor, Codex si interroga il cluster (pod, nodi, OOMKill, HPA) e si applicano
  le azioni di ScaleOps (approvare rightsizing, cambiare policy). È un'interfaccia, non ottimizza gli agenti.

### G1058 SiliconANGLE da KubeCon NA (17/11/2026), intervista a Shafrir (segmento sponsorizzato da ScaleOps)
- Come si comporta un agente: aspetta un umano o un altro agente, chiede al modello, poi lavora a scatti. Si dimensiona
  per il picco e l'agente tiene la memoria tutto il tempo. Se manca memoria il passo si ripete e brucia di nuovo token.
- "agents crash due to not having enough resources 80% more often" dei microservizi (misura loro, non pubblicata).
- Regola risorse, repliche e nodi per ogni app, agente e server MCP: dice 70-80% di costi in meno.
- Clienti come Adobe e Salesforce partono in sola lettura sugli ambienti più difficili.
- Nuove funzioni: altri carichi usano le risorse di un agente fermo; "memory swap so an agent gets memory only when it
  needs it"; "90% more cost-efficient" senza lasciare Kubernetes.
- È la fonte originale del riassunto SC Media (G1049).

### G1059 blog vLLM KV cache (26/10/2026)
- Tema GPU, non agenti: vLLM riserva il 90% della GPU all'avvio; ScaleOps misura pesi, KV cache e prefix cache e
  abbassa la riserva, poi mette più pod sulla stessa GPU ("Automated Fractional GPUs").
- Dice: CPU+memoria+GPU, costi giù del 60-80%. Installazione con un comando Helm, prima in sola lettura.
- Elenca un post del 21/08/2026 "The Real Cost of Always-On AI Agents on Kubernetes (and How to Kill Idle GPU Burn)".

### G1060 AI SRE Agent
- Un agente che legge lo stato del cluster, ordina i problemi per impatto e propone azioni; di base solo lettura,
  ogni azione va approvata; si usa anche da Slack. È uno strumento per chi gestisce Kubernetes, non per gli agenti AI.
- Citazioni clienti: "cloud cost by over 50%"; installazione in 2 minuti.

### G1061 programma partner
- I rivenditori prendono una quota su ogni nuovo contratto e rinnovo; vendita congiunta con ScaleOps (demo, prove,
  gare). Dice "double-digit cloud cost savings within days".

### G1062 chi siamo
- Dice di gestire in automatico gli ambienti di produzione di "thousands of industry leaders, including Fortune 100".
  ATTENZIONE: G1020 dice "hundreds of customers". Le due pagine dello stesso sito non concordano.
- Dirigenti: Yodar Shafrir (CEO), Nir Cohen (VP R&D), Gilad Elyashar (CPO), Taylor Grabus (CRO), più VP vendite,
  marketing, prodotto. Investitori: Insight, Lightspeed, NFX, Glilot.

### P3001 SiliconANGLE da AWS re:Invent (03/12/2026), intervista a Gilad Elyashar (CPO)
- Scarsità: dopo le GPU mancano anche CPU e memoria; intanto la capacità già pagata resta ferma.
- Un cliente: carico da agenti salito da 0 a 42 CPU in meno di un minuto, poi di nuovo fermo.
- "80% more likely" di fallire per mancanza di risorse; un agente fallito ripete e spreca token; una dipendenza
  affamata può far tornare l'agente al modello senza risposta, "creating hallucinations in production".
- Cosa fa: mette gli agenti su nodi che permettono i picchi, poi riprende CPU e memoria quando sono fermi.
  "By the company's measurement" fino a 10 volte più agenti e sandbox sulla stessa infrastruttura.
- GPU frazionate per l'inferenza. Self-hosted, parte in sola lettura, i dati restano nel cliente.

### P3026 PR Newswire, prodotto AI Infra (20/11/2025)
- Lancio del prodotto per modelli AI self-hosted e app su GPU.
- Clienti citati: Wiz, DocuSign, Rubrik, Coupa, Alkami, Vantor, Grubhub, Island, Chewy, Fortune 500.
- Dice risparmi 50-70% in produzione; grandi aziende "projecting tens of millions" all'anno (proiezioni).

### D042 blog "Automated Java Resource Management" (26/11/2025)
- IMPORTANTE per l'idea Java del CLAUDE.md: ScaleOps vende già una funzione Java.
- Cosa fa: guarda heap, garbage collection e OOM; gestisce in tempo reale la dimensione dell'heap e la memoria
  richiesta dal pod ("automated JVM parameter management"). Più cruscotti su heap/GC/OOMError.
- Cosa NON dice: niente separazione di oggetti caldi e freddi, niente spostamento di parti dell'heap fuori dalla RAM.
  Lavora sui parametri (quanto heap), non dentro l'heap.
- Dice "something no other solution provides" (affermazione loro).

### B012 Sacra, scheda ScaleOps (report di analisti, non dati dell'azienda)
- Storia soldi: $21.5M seed + Series A (dicembre 2023); $58M Series B (novembre 2024, Lightspeed); totale $80M allora.
- Installazione: un Helm chart, piano di controllo nel cluster, campiona ogni pochi secondi, decide in locale.
- Rightsizing con finestre di quantili e margini; "most users reclaim 50-80%" del sovradimensionato.
- Repliche: prevede i picchi 10-15 minuti prima; lavora con HPA e KEDA. Spot quando è sicuro.
- Modulo AI (nov 2025): GPU rightsizing, partizioni MIG, memoria consapevole degli LLM; 50-70% in meno sulle GPU.
- Prezzo secondo Sacra: abbonamento $500-$2.000+ al mese per i piani standard, più prezzi enterprise su misura.
  Non verificato sul sito ScaleOps (G1008 dice solo preventivo privato; G1023 AWS: $4.167/mese di base).
- Concorrenti: Cast AI (il più vicino; $108M Series D, 2.100 clienti), StormForge (comprata da CloudBolt, marzo 2025),
  Densify/Kubex, IBM Turbonomic, Karpenter (gratis, AWS), autoscaler di Google e Azure, CloudZero, Apptio+Kubecost,
  Vantage.
- Rischi: i cloud migliorano i loro strumenti gratuiti; consolidamento del mercato; complessità GPU.

### Nota sui file che non parlano di ScaleOps nel testo
- A016, A043, B007, B008, B024, D011, D033, G3009, G3015, G3027, G3028 nominano ScaleOps solo in un link del menu
  del sito ("Cast AI vs ScaleOps" o "ScaleOps vs Cast AI vs nOps"). Li ho letti comunque; sotto c'è cosa dicono.

### A016 Cast AI, rapporto 2026 sull'uso delle risorse Kubernetes (21/04/2026)
- Misure dirette (dicono) da decine di migliaia di cluster in produzione su AWS, GCP, Azure, prima di ottimizzare:
  CPU usata 8% (era 10%), memoria 20% (era 23%), GPU 5%.
- Sovradimensionamento: CPU dal 40% al 69%; memoria 79%.
- Un cluster: 40-50 OOM kill per intervallo con margini larghi; dopo il rightsizing automatico quasi zero.
- GPU: AWS ha alzato del 15% il prezzo dei Capacity Block H200 a gennaio 2026. Meno del 2% delle GPU su spot nel 2025.
- Caso ALLEN Digital: oltre 70% di risparmio rispetto a SageMaker (time-slicing, spot, bin packing).
- Un cluster con 136 H200 al 49% di uso: si può fare 10 volte meglio della media.

### A043 nOps, aumento prezzi Azure dal 01/02/2027 (05/10/2026)
- Azure alza VM e storage dell'8-17% in sette regioni (Dublino 17%, Francia 11%, Amsterdam e Norvegia 9%,
  Singapore 8%) e circa 25% ovunque sulle serie v1 e v2.
- Motivo: la RAM (DRAM) è quasi raddoppiata di prezzo nel primo trimestre 2026; contratti DRAM server +13-18% previsti
  nel terzo trimestre (fonti citate da nOps, non lette da me).
- nOps dice di gestire oltre $5 miliardi di spesa cloud.
- Utile per noi: la memoria costa sempre di più (sostiene il valore di chi la risparmia).

### B007 Cast AI, comunicato del rapporto 2026 (21/04/2026)
- Stessi numeri di A016 (CPU 8%, memoria 20%, GPU 5%).
- Cast AI è diventata "unicorno" a gennaio 2026 (investimento di Pacific Alliance Ventures, gruppo Shinsegae).
- Clienti: BMW, Cisco, FICO, HuggingFace, Swisscom.

### B008 Cast AI, blog ottimizzazione GPU (09/12/2026)
- Quattro sprechi: nodi GPU fermi accesi, GPU intera per un pod (MIG), un carico per GPU (time-slicing), niente spot.
- Prezzi citati: H100 su AWS p5 circa $6,88/GPU/ora (metà 2025) = circa $4.954/mese una GPU ferma.
- DRA è GA in Kubernetes 1.34.
- Cast AI fa tutto questo in automatico; "OMNI Compute" prende GPU da altre regioni o cloud.
- Cliente Akamai: 40-70% di costi in meno. Niente agenti, niente swap.

### G3009 Cast AI, CAST RADAR (01/12/2026)
- Server MCP di sola lettura: gli agenti chiedono costi e salute del cluster senza kubeconfig.
- Prezzi pubblici: gratis sotto 250 vCPU medie; $249/mese (250-400), $499 (400-900), $699 (900-1.500), oltre: trattativa.
- È la risposta di Cast AI al ScaleOps MCP (G1053). Non ottimizza gli agenti.

### G3015 Cast AI, Container Live Migration (11/08/2026)
- Sposta pod con stato da un nodo all'altro senza fermarli: CRIU (checkpoint/restore) + copia delle pagine di memoria
  mentre il programma gira, poi breve pausa finale; CNI AWS modificato per tenere IP e connessioni TCP.
- Serve a consolidare nodi e usare spot anche per carichi con stato. Demo: server Minecraft spostato ogni 20 secondi.
- Rilevante per noi: Cast AI ha già la tecnica "salva la memoria e riprendi altrove" su Kubernetes (CRIU).

### B024 nOps su ProsperOps, prezzi (16/02/2026)
- ProsperOps gestisce gli sconti a impegno (Reserved Instances, Savings Plans, CUD) su AWS, Azure, GCP.
- Prezzo: "Savings Share", una percentuale del risparmio prodotto; percentuale non pubblica, fissata nel contratto.
  Esempio illustrativo di nOps: 25% di $100.000 al mese = $25.000.
- Spesa cloud minima consigliata circa $10.000 al mese.
- Utile per noi: esiste chi vende "a percentuale del risparmio" nel cloud (è il nostro modello di prezzo).

### D011 nOps su Archera, prezzi (04/03/2026)
- Archera vende un'assicurazione sugli impegni AWS (rimborsa se l'uso scende sotto l'impegno); premio per impegno.
- Livello gratuito; "Pro" gratis sotto $5.000 al mese di spesa. Su AWS Marketplace la piattaforma costa $0, si paga
  il premio.

### D033 nOps, gestione impegni
- nOps: "We only get paid after you save"; prezzo "A percentage of savings".
- Dice di gestire oltre $5 miliardi di spesa cloud annua e risparmi del 50%+ (55%+ dichiarato).
- Copre anche servizi non di calcolo (RDS, ElastiCache, SageMaker...).

### G3027 nOps su Flexera, prezzi (20/02/2026)
- Flexera ha comprato Spot (Spot.io, Ocean) e ProsperOps.
- Flexera Cloud Cost Optimization: percentuale della spesa cloud (circa 5% solo per la visibilità, stima di settore);
  minimi spesso da $50.000/anno; esempio AWS Marketplace: $125.000/mese di spesa AWS = $40.681 in 12 mesi.
- Spot by Flexera: contratto + uso; Ocean $1,415 per unità di vCPU-ora (unità di Marketplace).
- ProsperOps: esempio nOps 30% del risparmio.

### G3028 nOps su Zesty, prezzi (26/02/2026)
- Zesty Kompass (Kubernetes): $500/mese di base + $5 per vCPU gestita al mese (dal sito Zesty, citato da nOps).
- Commitment Manager: percentuale del risparmio, modello d'ingresso 25%; minimo $7.000/mese di EC2 on-demand.
- Garanzia: se un impegno costa più dell'on-demand, la differenza è accreditata.

### G3029 Zesty su AWS Marketplace
- Contratto 1 mese: $5.000/mese "Zesty Platform" + $1 per unità di sovrappiù; l'unità segue il risparmio
  ("a percentage of the cost reductions realized").
- Funzioni: autoscaling verticale+orizzontale, posizionamento pod, GPU frazionate, dischi, FastScaler (avvio fino a 5x
  più veloce), impegni. 4,8 su 79 recensioni G2 (recensioni sugli impegni AWS: -40% compute, -$3.000/mese).
- ScaleOps compare tra i "prodotti simili" della pagina.

### H036 Crunchbase, "Emerging Unicorn List" (aggiornata 13/12/2026)
- Elenco di 503 aziende private valutate tra $500M e meno di $1 miliardo.
- Riga ScaleOps: valore $800M, raccolti $210M, investitore guida Insight Partners, Stati Uniti.
- Nella lista non ho trovato Cast AI, E2B, Daytona, Modal, Zesty, CloudZero, Vantage (normale: Cast AI è già oltre
  $1 miliardo secondo B007; Modal e Daytona sono a $1 miliardo o più secondo Q6003/Q6004).

### Riepilogo lettura fonti
- 82 file nel repo che nominano ScaleOps (ramo origin/claude/agenti, cartella fonti) = 68 testi diversi + 14 copie
  identiche (G2039, G3044, G4006, I1018 = G1001; G2035, G4017 = G1004; G1016 = G1011; G1017 = G1015; G4018 = G1003;
  G1054 = G1013; G4028 = G1012; D002 = B024; G1063 = B012; G1046 = B011). Letti tutti e 68.

## Memo del repo su ScaleOps: cosa le fonti correggono

### docs/memos/scaleops-agenti.md e scaleops-cosa-fa-in-piu.md (ramo claude/agenti, 13/12)
Letti tutti e due. Tre punti superati dalle fonti lette oggi:
1. "la pagina non nomina gVisor, Kata o microVM" / "MicroVM: non si sa": G1020 dice "Sandboxes Optimization — Yes.
   Rightsizes Micro VMs & gVisor" (dichiarato da ScaleOps, non provato).
2. "il totale raccolto non l'ho trovato": G1045 (comunicato ufficiale) dice oltre $210M.
3. "AI SRE Agent e ScaleOps MCP: nessuna descrizione": G1060 e G1053 li descrivono (strumenti per chi gestisce il
   cluster: domande in linguaggio naturale, azioni da approvare; non ottimizzano gli agenti).
Resta vero: nessun cliente nominato per la funzione agenti; swap degli agenti solo su EKS con Karpenter; prezzo della
funzione agenti non pubblico.

### docs/ricerca-idee/temi/G1-scaleops-a-fondo.md (ramo claude/agenti)
Letto tutto. Concorda con le mie note. Fatti in più che vengono da fonti senza la parola "ScaleOps" (documentazione
Kubernetes, Google, Microsoft, AWS: G1037-G1044, G1065), che leggo ora sotto:
- Perché lo swap degli agenti parte solo su EKS con Karpenter: con Karpenter i nodi con swap si creano con oggetti
  Kubernetes; su EKS Auto Mode, GKE e AKS no (deduzione del file, basata sulla documentazione).
- ScaleOps NON usa la percentuale del risparmio: contratto + unità + eccedenze (nessuna delle 48 pagine).
- Su EKS Auto Mode ScaleOps scrive che AWS fa pagare circa il 12% sul prezzo on-demand di ogni nodo (G1020).

## Fonti tecniche usate per i limiti di ScaleOps (senza la parola "ScaleOps")

- G1039 Kubernetes, gestione dello swap (agg. 27/09/2026): predefinito NoSwap; con LimitedSwap usano lo swap solo i pod
  Burstable (non Guaranteed, non BestEffort, non ad alta priorità); quota di swap = richiesta di memoria / RAM del nodo
  × swap per i pod; lo scheduler (1.37) non conta lo swap; consiglia swap cifrato, disco dedicato, taint sui nodi.
- G1044 Kubernetes, ridimensionamento in place: "Pods utilizing swap memory cannot resize memory requests unless the
  resizePolicy for memory is RestartContainer".
- G1041 blog Kubernetes (05/10/2026, autori Google): swap su SSD locali GKE. gVisor Python da 80 a 240 pod (3x);
  Chrome gVisor da 80 a 160; Chrome Kata da 40 a 50 (limite CPU); runc da 512 a 768; build del kernel con limite da
  600 a 300 MB senza rallentare, a 200 MB +40% di tempo. Dice che il ritardo al massimo della densità viene dalla CPU,
  non dallo swap. Numeri di Google, carichi diversi dai nostri. È l'alternativa GRATUITA che ScaleOps attacca.
- G1037 Google GKE, swap dei nodi: GKE 1.34.1-gke.1341000 o più; solo pod Burstable; per cambiare la memoria serve
  RestartContainer; swap cifrato di default; su disco di boot massimo 50%; "safety net ... not a replacement".
- G1040 post di un dipendente AWS: EC2NodeClass Karpenter con file di swap da 10 GB (NVMe o EBS), kubelet
  failSwapOn=false e LimitedSwap, NodePool con taint swap=true. Prova: pod Guaranteed 512Mi con 1,8 GB -> OOMKilled;
  Burstable 512Mi/2,5Gi -> completato.
- G1042 Karpenter: ogni campo della KubeletConfiguration si può impostare (solo con AL2023).
- G1065 EKS Auto Mode: kubelet solo con un elenco chiuso (maxPods, podPidsLimit, idsPerPod, singleProcessOOMKill,
  eviction, ...): niente swap; sysctl solo quelli in elenco (vm.swappiness sì); niente SSH.
- G1038, G1043 Azure AKS: si può creare un file di swap (swapFileSizeMB) e failSwapOn=false; nell'elenco dei parametri
  kubelet non c'è swapBehavior.
- G1052 The New Stack: 403, nessun testo. G1064 YouTube intervista re:Invent: 429, nessun testo.
- Ho letto le parti sullo swap e sul kubelet di queste pagine (sono pagine di documentazione con lunghi menu); i
  passaggi citati in G1-scaleops-a-fondo.md li ho ritrovati tutti nel testo.

### lab/exp3-contro-scaleops/RISULTATI.md (prova 1)
- Nostra imitazione di ScaleOps (swap a fermo), non il prodotto. App Vite, attesa 12 s, Docker cgroup v1.
- RAM liberata: S zram 49-50%, S disco 77-84%, nostro R (spegnere il dev server) 93%; ma R torna pronto in 0,90 s
  (max 1,29) contro 0,09-0,13 s di S. Verdetto con regole fissate prima: R non vince.

### docs/ricerca-idee/temi/J5-fenvix-contro-scaleops.md
- Verdetto del file: "regge con condizioni (debole)". Unico numero pubblico su "segnali contro comportamento":
  articolo Ambar (+5,5%/+3,3% di tempo contro +16%/+13%). Nessuna misura nostra contro un "tipo ScaleOps".
- Dove ScaleOps non arriva per struttura: piattaforme fuori da Kubernetes (Modal, Daytona), che però costruiscono in
  casa; AWS Nitro Sandboxes, dove la memoria è fissata all'avvio e nessuno può recuperarla.

## CORREZIONE di una cosa che ho detto io a Mirko (14/12)
- Avevo detto che il numero "E2B circa $120M di ricavi" non era in nessuna fonte e l'avevo scartato. SBAGLIATO.
- Fonte nel repo: G2005, Dealroom News, "E2B passes 3B agent sandboxes on $120M revenue run rate": "The company
  separately disclosed roughly $120 million in annualised recurring revenue in October, up 15x from $8 million a year
  earlier". Stessa pagina: Modal chiama Sandboxes "$300M run rate product just on its own".
- Limite: Dealroom è un aggregatore che riporta una dichiarazione dell'azienda; il comunicato originale di E2B non
  l'ho letto. È comunque una fonte, quindi il numero va rimesso, con questa etichetta.
