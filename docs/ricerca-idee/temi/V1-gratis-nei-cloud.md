# V1 — Cosa è già gratis o incluso (cloud e open source) nell'ottimizzazione costi Kubernetes

Data: 14/12/2026. Ricercatore: Claude (sessione V1). Calcoli: `docs/ricerca-idee/calcoli/V1_calcoli.py` (ogni conto fatto in due modi).

## Fonti

**Lette per intero (35):** V1001-k8s-inplace-ga, V1002-gke-prezzi, V1003-aks-nap, V1004-slack-karpenter, V1005-vpa-readme,
V1006-eks-prezzi, V1008-krr-readme, V1009-cloudbolt-castai-alt, V1010-vpa-limiti, V1011-vpa-features,
V1012-eks-auto-resource-opt, V1013-compute-optimizer-risorse, V1014-gke-workload-util, V1015-autoscout24-karpenter,
V1016-grafana-karpenter, V1017-yelp-scaling, V1018-hetzner-karpenter, V1019-exoscale-karpenter, V1020-eu-k8s-confronto,
V1021-karpenter-readme, V1022-gke-gpu-sharing, V1023-aks-cost-analysis, V1024-aks-vpa, V1025-aks-automatic,
V1026-gke-custom-cc, V1027-karpenter-disruption, V1028-opencost-readme, V1029-goldilocks-readme, V1030-kai-readme,
V1031-hami-readme, V1032-ovh-autoscaler, V1034-stackit-nodepools, V1036-ionos-autoscaling,
V1037-cast-karpenter-free-vs-ent, V1038-ovh-mks-pagina.

Nota di lettura: le pagine Google (V1014, V1022, V1026) e Kubernetes (V1001) hanno centinaia di righe di menu di
navigazione uguali; le ho scorse, il testo vero è stato letto tutto. Di V1027 (Karpenter disruption) ho letto tutto
tranne alcuni dettagli tecnici del "reboot for repair", che non servono a questo tema.

**Bloccate / vuote (5):** V1007-develeap-castai (HTTP 403), V1033-scaleway-concepts (HTTP 403),
V1035-otc-cce-autoscaler (pagina anti-bot "Anubis", nessun testo), V1039-scaleway-blog-kapsule (HTTP 403),
V1040-eks-ro-autoscalers (pagina vuota, URL sbagliato).

## Cosa vendiamo e a chi (riga obbligatoria prima dei numeri)

Vendiamo un software che abbassa la bolletta dei nodi Kubernetes (CPU, memoria, GPU) di aziende che pagano server su
cloud; il risparmio si misura sulla bolletta. Ogni numero qui sotto riguarda solo questo (strumenti e prezzi per
ottimizzare nodi e pod Kubernetes). Non sono numeri di mercato: sono prezzi e limiti dei prodotti.

## In breve (risposta alla domanda chiave)

1. **Pezzo (b) nodi e (c) spot su AWS e Azure sono gratis e automatici da anni** (Karpenter; su Azure è NAP, gestito).
   Su GKE c'è l'equivalente (cluster autoscaler + custom ComputeClasses con fallback, soglie di consolidamento e
   migrazione attiva) [fonti: V1003, V1021, V1026, V1027].
2. **Pezzo (a) rightsizing è diventato automatico e gratis nel 2026**: VPA con modo `InPlaceOrRecreate` è GA in VPA
   1.6 [V1011]; il resize dei pod senza riavvio è GA in Kubernetes 1.35 [V1001]; AKS Automatic ha VPA
   preconfigurato [V1024, V1025]; **EKS Auto Mode ha una "resource optimization" che applica i rightsizing in place,
   senza toccare GitOps, "at no additional charge"** (in preview, K8s 1.36+, 7 regioni tra cui Francoforte e Irlanda)
   [V1012]. Questo è il pezzo che fino a ieri vendevano ScaleOps/StormForge/Cast AI.
3. **Pezzo (d) GPU**: la condivisione (MIG, time-sharing, MPS) è gratis su GKE [V1022]; open source ci sono KAI
   scheduler (NVIDIA) e HAMi (CNCF incubating) [V1030, V1031]. Il rightsizing GPU dei pod **non** è coperto: EKS
   resource optimization "doesn't size GPUs" [V1012]; KRR lo promette solo "in future versions" [V1008].
4. **Cosa resta scoperto, con prove:** (i) misura del risparmio verificato (EKS: "No cost or savings figures" [V1012];
   VPA senza report [V1008]); (ii) controlli di sicurezza sull'automazione (EKS: "No automatic rollback" [V1012]);
   (iii) app Java/JVM (AKS: "VPA doesn't support JVM-based workloads" [V1024]; GKE: "limited visibility" sulla
   memoria JVM [V1014]; Kubernetes: Java e Python non ridimensionano la memoria senza riavvio [V1001]);
   (iv) coordinamento con Savings Plans/RI e flotte multi-cluster (lo dice Cast AI, venditore [V1037]; Grafana lo ha
   risolto a mano [V1016]); (v) previsione delle interruzioni spot (solo numeri del venditore [V1009, V1037]);
   (vi) **i cloud europei**: niente Karpenter gestito su OVH, STACKIT, IONOS (solo cluster autoscaler per node pool),
   niente VPA gestito trovato, niente spot trovato [V1032, V1034, V1036, V1038, V1021].
5. **Quanto lavoro in casa:** le aziende che hanno pubblicato tempi e risultati sono passate a Karpenter con
   migrazioni "smooth" e risultati tra 12% e ~50% sui nodi (Slack 12% [V1004]; AutoScout24 quasi -50% EC2 in 3 mesi
   [V1015]; Grafana -50% di "idleness" [V1016]; Yelp +25% di efficienza di spesa [V1017]). Le ore per cluster le dà
   solo Cast AI (venditore, quindi interessato): 5-15 ore di setup + 4-8 ore per lo spot + 4-8 ore per ogni upgrade,
   0,5-1 FTE l'anno per una flotta di 10 cluster [V1037]. **Non ho trovato** un post pubblico "abbiamo tolto Cast AI
   e messo Karpenter + VPA" con tempi.

## Tabella pezzo × fornitore

Legenda: **A** = automatico (applica da solo), **R** = solo raccomandazione, **€0** = senza costo aggiuntivo
oltre alle macchine (dove la pagina lo dice).

| Pezzo | AWS | Google Cloud | Azure | Open source |
|---|---|---|---|---|
| **(a) Rightsizing CPU/memoria pod** | **EKS Auto Mode resource optimization**: A (modo `Apply`, in place, senza toccare il template) o R (`Recommend`, default); "no additional charge"; preview; K8s ≥1.36; solo Deployment/StatefulSet; profilo unico "Balanced" (p95 CPU ≈87% della request, memoria ≈70%); 12 ore di storico prima della prima raccomandazione; **niente rollback automatico, niente cifre di risparmio, niente GPU**, niente pagina in console [V1012]. **Compute Optimizer**: R, **non copre i pod**: niente rightsizing per gruppi ASG con "Amazon ECS or Amazon EKS workloads", solo raccomandazioni "idle" [V1013]. | **Raccomandazioni in console/Recommender**: R, gratis; segnala workload sotto/sovra-provisionati (soglie 150%/50% su 15 giorni); stima risparmio solo se è attiva la cost allocation; niente raccomandazioni sul target HPA; "limited visibility" su JVM [V1014]. **VPA gestito**: A (esiste, non ho letto la pagina; la navigazione GKE elenca anche "Rightsize HPA workloads with VPA", "multidimensional Pod autoscaling", "CPU startup boost" [V1014]). **Autopilot**: si paga per la *request* del pod, quindi il rightsizing resta compito del cliente [V1002]. | **VPA**: preconfigurato in AKS Automatic, opzionale in Standard; modi Recreate / InPlaceOrRecreate (AKS 1.34+) / Initial / Off. Limiti: "ottimale" fino a 1.000 pod con VPA per cluster; 8 giorni di storico; **non supporta JVM**; non consigliato con HPA sulle stesse metriche; niente Windows [V1024]. **Azure Advisor**: non letto. | **VPA**: A; `InPlaceOrRecreate` GA da VPA 1.6; `InPlace` (mai evict) alpha in 1.7; CPU Startup Boost alpha [V1011]. Limiti dichiarati: conflitto con HPA sulla stessa metrica; prestazioni "not tested in large clusters"; può chiedere più risorse del nodo più grande → pod Pending [V1010]. **In-place resize**: GA in K8s 1.35, beta in 1.33; vietato con swap e CPU/Memory Manager statici; Java/Python non ridimensionano memoria senza riavvio [V1001]. **KRR**: R (CLI, Prometheus; p95 CPU senza limite, memoria = max di 1 settimana +15%); modalità "Enforcer" per applicare [V1008]. **Goldilocks**: R (crea VPA in modo raccomandazione per ogni workload) [V1029]. **OpenCost**: R (`get_efficiency` con raccomandazioni) [V1028]. |
| **(b) Scelta e consolidamento nodi** | **Karpenter** (gratis, open source): sceglie l'istanza dai pod in attesa, consolida (empty / multi-node / single-node), policy `WhenEmpty` / `Balanced` / `WhenEmptyOrUnderutilized`, budget di disruption (default 10% dei nodi) [V1027]. **EKS Auto Mode**: Karpenter gestito; costa **+12% sul prezzo EC2** (esempio ufficiale: 0,17208 $/h su 1,434 $/h) [V1006; calcolo in V1_calcoli.py]. Controllo EKS: 0,10 $/cluster/ora [V1006]. | **Cluster autoscaler + node auto-provisioning + custom ComputeClasses**: €0; lista di priorità con fallback, soglie di consolidamento personalizzate (`consolidationThreshold`, `gpuConsolidationThreshold`), migrazione attiva verso nodi preferiti, buffer di capacità [V1026]. **Autopilot**: modello per pod (si paga la request, non il nodo) → il bin-packing è problema di Google; per hardware specifico si paga il nodo + premio [V1002]. Gestione: 0,10 $/cluster/ora, free tier 74,40 $/mese [V1002]. | **NAP (Node Auto Provisioning)** = Karpenter gestito da Microsoft; preconfigurato in AKS Automatic. Limiti: niente Windows, niente service principal, non si può fermare il cluster, IPv6 single-stack non supportato [V1003]. AKS Automatic include SLA "99,9% dei pod pronti entro 5 minuti" [V1025]. | **Karpenter**: provider ufficiali o community per AWS, Azure, GCP (community), Exoscale, Hetzner, Clever Cloud, UpCloud, Oracle, IBM, Proxmox, Cluster API e altri [V1021]. **Cluster Autoscaler**: lavora a gruppi di nodi uguali (limite citato da Yelp e Grafana [V1016, V1017]). |
| **(c) Spot / preemptible e interruzioni** | **Karpenter**: preferisce spot e ricade su on-demand da solo; gestisce l'avviso spot di 2 minuti (taint, drain, nuovo nodo in parallelo) ma serve configurare coda SQS + regole EventBridge; **non** gestisce i "Rebalance Recommendations"; consolidamento spot→spot dietro feature flag, con minimo 15 tipi di istanza [V1027]. Setup spot: 4-8 ore per cluster (numero del venditore Cast AI [V1037]). | **Spot VM / Spot Pods**: sconto dichiarato 60-91%; Autopilot spot ≈70% in meno (0,0133 vs 0,0445 $/vCPU/h a Iowa) [V1002; V1_calcoli.py]. ComputeClasses: priorità spot → on-demand, e **migrazione attiva** che riporta i pod sul nodo preferito quando torna disponibile [V1026]. | **NAP/Karpenter** supporta spot (pagina Microsoft trovata ma non letta). Spot node pool: non letto. | Karpenter (vedi AWS). **Nessuna previsione di interruzione** nei pezzi gratuiti letti; Cast AI dichiara previsione 30 minuti prima [V1009] e "fino a -94% interruzioni" (dato interno del venditore) [V1037]. |
| **(d) GPU: condivisione, rightsizing, spegnimento** | Resource optimization EKS: **non dimensiona GPU** [V1012]. Compute Optimizer: raccomandazioni sulle istanze GPU EC2 (G, P), non sui pod [V1013]. Karpenter: gestisce GPU con DRA (titolo nella documentazione, non letto) [V1027]. | **MIG** (fino a 7 fette, isolamento hardware), **time-sharing**, **NVIDIA MPS**: gratis, anche in Autopilot. Limiti: time-sharing senza limite di memoria tra i job; con MIG mancano le metriche di utilizzo [V1022]. Consolidamento GPU con `gpuConsolidationThreshold` [V1026]. Autopilot GPU: si paga il nodo + premio (es. H100 +1,17 $/h) [V1002]. DWS: non letto. | Non letto in questo giro. | **KAI scheduler** (NVIDIA, CNCF sandbox): code gerarchiche, fairness, GPU sharing, consolidamento dei workload, compatibile con Karpenter [V1030]. **HAMi** (CNCF incubating): virtualizzazione GPU, isolamento di memoria e calcolo, MIG dinamico, senza cambiare il codice [V1031]. Spegnimento: KEDA e HPA scale-to-zero (solo titoli visti: "Kubernetes v1.37: Scale Workloads to Zero with HorizontalPodAutoscaler" [V1001, indice blog]; non letti). |
| **Visibilità costi (serve a misurare il risparmio)** | Cost Explorer / split cost allocation: **non letti** in questo giro. | Cost allocation GKE: serve per avere stime di risparmio nelle raccomandazioni [V1014]. | **Cost analysis add-on** (basato su OpenCost, riconciliato con la fattura Azure): richiede tier Standard o Premium (non Free); solo contratti EA e MCA; ~7.000 container per cluster; dati dopo 8-24 ore [V1023]. | **OpenCost**: gratis, Apache 2; allocazione per namespace/pod, prezzi da API di AWS/Azure/GCP, server MCP [V1028]. |

## Dettagli che contano per l'idea

- **EKS Auto Mode resource optimization** [V1012] è il fatto nuovo più importante. Fa esattamente il lavoro base di
  ScaleOps: rightsizing continuo, in place, senza drift su Argo CD/Flux, nuovi pod partono già alla taglia
  giusta. Gratis. Ma: preview; solo su cluster Auto Mode (che costano +12% sull'EC2 [V1006]); nessun rollback
  automatico; nessuna cifra di risparmio ("use AWS Cost Explorer or your existing cost tools"); niente GPU; un solo
  profilo. [deduzione] Chi è su EKS Auto Mode avrà il rightsizing di base gratis entro poco tempo; il valore che resta
  è "fidarsi" e "misurare".
- **VPA ha due pagine in contraddizione**: "known limitations" dice ancora "Whenever VPA updates the pod resources,
  the pod is recreated" [V1010]; la pagina "features" dice che `InPlaceOrRecreate` è GA da VPA 1.6 e prova prima in
  place [V1011]. [deduzione] La pagina dei limiti non è aggiornata; vale V1011 (più specifica e con le versioni).
- **Conflitto VPA/HPA**: ancora dichiarato da VPA [V1010] e da AKS [V1024]. Si può usare VPA su memoria e HPA su CPU
  [V1010]. EKS dice di gestire a parte le risorse su cui scala un HPA (pagina di dettaglio non scaricabile, V1040).
- **Java**: tre fonti ufficiali dicono che la JVM è un punto debole del rightsizing gratuito [V1001, V1014, V1024].
  StormForge (concorrente) vende proprio "Java heap sizes" [V1009]. [deduzione] Il rightsizing gratuito non sa cosa
  succede dentro l'heap; è un vuoto vicino alla vecchia idea Java (JVM con oggetti caldi/freddi), oggi non più l'idea
  attiva secondo CLAUDE.md.
- **Prezzi dei concorrenti** (letti su una pagina di un concorrente, quindi da prendere con cautela): Cast AI su AWS
  Marketplace 1.000 $/mese base (Growth, fino a 500 CPU) o 5.000 $/mese (Enterprise) + 0,00694 $/CPU/ora ≈ 5,07
  $/CPU/mese; StormForge 3 $/vCPU/mese [V1009; V1_calcoli.py].

## Cosa resta scoperto (con prove)

| Lacuna | Prova | Chi la vende oggi |
|---|---|---|
| Misura del risparmio verificato, workload per workload | EKS: "Resource optimization doesn't report estimated savings in this preview" [V1012]; KRR: VPA "Reporting ❌ Not supported" (tabella del venditore KRR) [V1008]; GKE dà stime solo con cost allocation attiva e "not a guarantee" [V1014] | StormForge "realized savings" [V1009]; Cast AI report risparmi [V1009] |
| Automazione con freni (rollback, gradualità, periodo di prova) | EKS: "No automatic rollback", i valori applicati restano dopo lo stop [V1012] | StormForge: auto-deploy spento di default, 7 giorni di apprendimento, soglie, massimo -20% per volta [V1009] |
| App Java/JVM | AKS: "VPA doesn't support JVM-based workloads" [V1024]; GKE: "limited visibility into the actual memory usage of JVM" [V1014]; K8s: Java non ridimensiona memoria senza riavvio [V1001] | StormForge "Java heap optimization" [V1009]; ScaleOps (memo D042, non riletto qui) |
| GPU rightsizing per pod | EKS: "doesn't size GPUs" [V1012]; KRR: GPU "in future versions" [V1008] | Cast AI GPU sharing/rightsizing (pagina Cast [V1037], menu) |
| Coordinamento Savings Plans / RI con spot e Karpenter | Grafana ha dovuto farlo a mano con pesi e limiti dei provisioner [V1016]; Cast AI dice "Karpenter has no awareness of Reserved Instances or Savings Plans" (venditore) [V1037] | Cast AI (dichiara 98% di utilizzo, dato venditore) [V1037] |
| Previsione interruzioni spot | Karpenter reagisce all'avviso di 2 minuti, non prevede [V1027] | Cast AI (30 minuti, -94%: dati del venditore) [V1009, V1037] |
| Una regola unica su molti cluster / più cloud | Grafana: Karpenter "only supports AWS" nel 2023 (oggi superato in parte) [V1016]; Cast AI: "no centralized policy management across clusters" (venditore) [V1037] | Cast AI, Spot Ocean (non letti qui) |
| Cloud europei | Nessun Karpenter gestito su OVH, STACKIT, IONOS; solo autoscaler per node pool [V1032, V1034, V1036]; nessuna pagina su spot o VPA gestito trovata | Exoscale (Karpenter gestito, GA 19/03/2026) [V1019] |

## Quanto ci vuole a farlo in casa (prove)

| Chi | Cosa ha fatto | Tempi / risultati | Fonte |
|---|---|---|---|
| Slack | Da altro autoscaler a Karpenter su 200+ cluster EKS, rollout in due fasi, consolidamento spento all'inizio | 12% di risparmio sul compute EKS; tempi non dichiarati; aiuto del team AWS | V1004 |
| AutoScout24 | Da Cluster Autoscaler a Karpenter, migrazione graduale "smooth and low risk" | EC2 quasi -50% (obiettivo era -15%) dopo 3 mesi; problemi: pod con avvio lento, errori DaemonSet, costi Datadog in salita | V1015 |
| Grafana Labs | Da Cluster Autoscaler a Karpenter, migrazione senza downtime | "Idleness" -50% in media; savings plan gestiti a mano con pesi/limiti; scartato lo scheduler custom perché "way too expensive" | V1016 |
| Yelp | Dal loro autoscaler (Clusterman) a Karpenter | +25% di efficienza di spesa; problemi con storage effimero, kubelet, buffer per HPA risolti con pod "finti" | V1017 |
| Cast AI (venditore) | Stima del lavoro di Karpenter open source | 5-15 h setup per cluster, +4-8 h spot, 4-8 h per upgrade trimestrale, 0,5-1 FTE/anno per 10 cluster; sotto 1-3 cluster e 200.000 $/anno di cloud "open-source is the correct choice" | V1037 |

[deduzione] Per un ingegnere cloud bravo, nel 2026: nodi + spot su EKS/AKS = giorni per cluster (fatto da molti, con
risultati 12-50%); rightsizing automatico = un'opzione da accendere (EKS Auto Mode, AKS Automatic, VPA), più
settimane per fidarsi in produzione. La parte che costa davvero è operativa: fiducia, misura, Java, GPU, flotte.
Non ho trovato prove pubbliche di quante settimane servano per quella parte.

## Kubernetes in Europa

| Cloud | Autoscaler nodi | Karpenter | Spot | VPA gestito | Fonte |
|---|---|---|---|---|---|
| OVHcloud MKS | Sì, cluster autoscaler per node pool (min/max, soglia 0,5 di default; solo 5 parametri modificabili); fino a 100 nodi per pool; consiglio di non usarlo su pool a fattura mensile | Nessun provider ufficiale nella lista Karpenter [V1021]; esiste un progetto personale "Karpenter OVH" (visto solo nei risultati di ricerca, non letto) | Non trovato sulla pagina prodotto; ci sono Savings Plans per i nodi | Non trovato | V1032, V1038 |
| Scaleway Kapsule | Pagine bloccate (403) | Non nella lista ufficiale [V1021] | Non verificato | Non verificato | V1033, V1039 bloccate |
| STACKIT SKE | Sì: "Every SKE cluster includes a cluster autoscaler", min/max per node pool; macchine da almeno 2 CPU; basato su Gardener | Non nella lista [V1021] | Non trovato | Non trovato | V1034 |
| IONOS | Sì: autoscaling per node pool con min/max (da SDK) | Non nella lista [V1021] | Non trovato | Non trovato | V1036 |
| Open Telekom Cloud CCE | Pagina bloccata da anti-bot | Non nella lista; c'è un provider "Huawei Cloud" (OTC usa tecnologia Huawei: [deduzione], non verificato che funzioni su OTC) | Non verificato | Non verificato | V1035 bloccata, V1021 |
| Hetzner | Nessun Kubernetes gestito: cluster fatti dal cliente | Sì, provider open source (MIT) di Paperclip.inc, sceglie il server più economico da prezzi live, consolida; tutorial pubblicato da Hetzner il 14/07/2026 | No (provider usa solo on-demand nell'esempio) | — | V1018, V1020, V1021 |
| Exoscale (svizzero/austriaco, gruppo A1) | — | **Sì, gestito, GA il 19/03/2026**, "first European cloud provider to offer a fully integrated Karpenter" | Non verificato | Non verificato | V1019 |
| Altri europei con provider Karpenter | Clever Cloud (Francia), UpCloud (Finlandia, community, alpha/beta) | | | | V1021 |

[deduzione] Nei cloud europei il "gratis" si ferma al cluster autoscaler classico (gruppi di nodi uguali, il limite che
ha spinto Grafana e Yelp a lasciarlo [V1016, V1017]). Rightsizing automatico, Karpenter e spot non sono inclusi,
tranne Exoscale (Karpenter) e Hetzner (provider community). Non ho però prove di quanto spendano i clienti
Kubernetes su questi cloud: senza quel dato non si può dire se ci sono soldi veri.

## Schede idee

### Idea 1 — Piattaforma generica (rightsizing + nodi + spot + GPU) su AWS/GCP/Azure

- **Cosa vendiamo e a chi:** software che abbassa la bolletta dei nodi Kubernetes ad aziende su AWS/GCP/Azure.
- **(1) Chi lo vende già:** Cast AI (da 1.000 $/mese + ~5 $/CPU/mese), StormForge (3 $/vCPU/mese, solo pod),
  ScaleOps, Spot Ocean, PerfectScale [V1009, V1037]. Più i cloud stessi, gratis (tabella sopra).
- **(2) Se lo fanno in casa?** Sì, per nodi e spot (Slack, AutoScout24, Grafana, Yelp) [V1004, V1015, V1016, V1017].
  Per il rightsizing ora c'è l'opzione nativa [V1011, V1012, V1024].
- **(3) Chi paga e quanto:** non verificato in questo giro (fuori tema V1).
- **(4) Difendibile?** Le parti base no: sono gratis o lo stanno diventando. Restano: misura del risparmio,
  freni all'automazione, Java, GPU, flotte, Savings Plans (tabella "cosa resta scoperto").
- **Il modo diverso:** vendere solo lo strato che manca sopra i pezzi gratuiti (misura verificata del risparmio +
  freni + Java), lasciando Karpenter/VPA/EKS al loro posto, come fa StormForge [V1009]. Combacia con il modello
  "percentuale del risparmio verificato", perché i pezzi gratuiti non danno la cifra.
- **Esito:** **candidato debole** come piattaforma completa (4 pezzi) sui tre hyperscaler: 3 pezzi su 4 sono
  coperti gratis o quasi. Non è scartato: lo strato "misura + freni + Java" resta scoperto con prove [V1012, V1024].

### Idea 2 — Ottimizzazione costi Kubernetes per cloud europei (OVH, STACKIT, IONOS, Scaleway, Hetzner)

- **Cosa vendiamo e a chi:** provider Karpenter + rightsizing per aziende su cloud europei.
- **(1) Chi lo vende già:** Exoscale lo include nel suo cloud [V1019]; provider Hetzner open source [V1018].
  Cast AI dice di ottimizzare anche on-prem ("Cast AI Anywhere", solo voce di menu [V1037]); non verificato su
  questi cloud.
- **(2) In casa?** Hetzner: tutorial pubblico, quindi sì per chi è bravo [V1018].
- **(3) Chi paga e quanto:** **non verificato** (manca ogni dato di spesa).
- **(4) Difendibile?** Un provider Karpenter è codice open source (MIT nel caso Hetzner [V1018]): poco difendibile da
  solo.
- **Esito:** **candidato debole, da verificare con i soldi**: il vuoto tecnico c'è [V1021, V1032, V1034, V1036], ma
  non ho nessuna prova che ci sia spesa sufficiente.

## Cosa non ho potuto verificare

Motivo comune: limite di tempo del giro (~75 minuti); queste pagine si possono leggere in un giro successivo.
Revisione: questo file **non** è ancora passato da gstack `review` né dal revisore esterno (regola di CLAUDE.md);
va fatto dalla sessione principale prima di usarlo.

- Pagine non lette in questo giro: GKE VPA gestito (pagina propria), GKE cost allocation, GKE Spot VM, Dynamic
  Workload Scheduler; AWS Cost Explorer / split cost allocation per EKS; Azure Advisor; AKS spot node pool e
  "Karpenter spot con AKS" (techcommunity); KEDA; Cluster Autoscaler FAQ; dettagli EKS su resource optimization +
  HPA (V1040 vuota).
- Il costo del tier Standard di AKS richiesto dal cost analysis add-on (V1023 dice che serve, non quanto costa).
- Scaleway e Open Telekom Cloud: pagine bloccate (V1033, V1035, V1039).
- Tutti i numeri Cast AI (69% di sovra-richiesta, -43% nel benchmark, -94% interruzioni, 98% utilizzo commitment,
  0,5-1 FTE) sono del venditore, non verificabili. Il numero Qovery (24-48 mila $/anno) è citato da Cast AI, non
  letto alla fonte.
- I prezzi Cast AI/StormForge vengono dalla pagina di un concorrente (CloudBolt) [V1009], non dalle loro pagine.
- Nessun post pubblico trovato di un'azienda che abbia sostituito Cast AI o ScaleOps con Karpenter + VPA in casa,
  con tempi. La pagina Develeap "Cast.ai vs Karpenter" era bloccata (V1007).
- Quanto spendono in Kubernetes i clienti dei cloud europei: nessun dato.
