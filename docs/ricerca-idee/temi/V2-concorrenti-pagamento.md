# V2 — I concorrenti a pagamento nell'ottimizzazione dei costi Kubernetes (14/12/2026)

Ricercatore V2. Prefisso ID: V2. Nessun commit (lo fa la sessione principale). Non ho scritto in /mnt/project-files.

**Cosa vendiamo e a chi (riga di riferimento):** software che taglia la spesa di calcolo (CPU/RAM/nodi) dei cluster
Kubernetes, venduto ad aziende che pagano quei server. Questo file guarda i concorrenti; non calcola mercati.
Ogni numero di risparmio o di clienti sotto è **numero del venditore**, non verificabile.

## Pagine

**Nuove, lette per intero (37):** V2001-castai-aienabler-pr, V2002-castai-changelog-feb26, V2003-spot-flexera-100m,
V2006-clastix, V2007-castai-home, V2008-castai-data-storage, V2009-castai-soc2, V2012-komodor-cost-ga,
V2014-sedai-15m, V2015-cloudpilot-stackpick, V2016-kubex-pricing, V2017-sedai-index, V2018-kubecost-ibm,
V2019-kubecost-gcloud-pdf, V2021-kubecost-pricingsaas, V2022-akamas-techeu, V2023-akamas-uv-pr,
V2025-blackbox-partnership, V2027-eu-k8s-alternatives, V2028-castai-unicorn-lrt, V2029-castai-seriesc-pr,
V2031-doit-perfectscale-de, V2033-castai-radar-ga, V2034-castai-clm-pr, V2035-castai-inplace-pr,
V2036-cloudbolt-kubecon26, V2037-kubex-mcp, V2038-kubex-newsroom, V2039-castai-onprem-pr, V2041-harness-co,
V2043-vantage-k8s-reco, V2044-scaleops-inplace-ga, V2045-zesty-inplace, V2046-sedai-agent-pr, V2047-sedai-agent-md,
V2049-castai-anywhere, V2051-akamas-insights-apm.

Nota di metodo: sulle pagine Cast AI il menu e il modulo "Book a demo" (elenco di paesi e città) sono uguali su ogni
pagina: letti per intero una volta (V2001, V2007), poi saltati. Su V2027 (blog di un fornitore cloud rumeno) ho letto
tutto: è contesto sui cloud europei, non un concorrente.

**Letta solo in parte (1):** V2048-k8s-135-inplace-ga (pagina di ~6.900 parole; letto titolo e indice; uso solo la data
nel titolo/URL: in-place pod resize stabile in Kubernetes 1.35, 19/12/2025).

**Bloccate o vuote (12):**
- V2004 lithuania.lt (Cast AI Series C): 403. Stesso fatto da V2029 (comunicato Cast AI) e V2028 (LRT).
- V2005 siliconcanals (Akamas): 403. Sostituita con V2022 e V2023.
- V2010 AWS Marketplace Sedai, V2011 AWS Marketplace CloudPilot AI: pagina solo JavaScript, nessun prezzo letto.
- V2013 vmblog (Densify → Kubex): 403. Stesso fatto in V2038 (newsroom Kubex).
- V2020 G2 CloudPilot prezzi: 403. Prezzo CloudPilot solo da terzi (V2015).
- V2024 marketplace STACKIT: errore del server. Non sostituita.
- V2026 Sacra "FinOps suites encroach on Kubernetes automation": pagina di login.
- V2032 FrenchWeb (Cycloid): letta tutta, ma l'articolo è dietro abbonamento (solo 3 righe visibili). Cycloid è un
  portale DevOps, non ottimizzazione costi: non usata.
- V2040 PyPI castai-mcp-server: "Client Challenge", vuota. Data del primo MCP di Cast AI non verificata.
- V2042 Harness piani CCM: 404. Prezzo Harness non trovato.
- V2050 BusinessWire Akamas Insights: 403. Stesso fatto da V2051.

**Fonti vecchie riusate (lette da altri ricercatori; cito le frasi già riportate nelle schede G1, G3, D):** G1001,
G1020, G1023, G1024, G1045, G1046, G1053, G3008, G3009, G3012, G3013, G3014, G3022, G3023, G3024, G3025, G3026,
G3027, G3028, G3029, G3031, G3044, G3054, G3055, D042, D043. Per G1024 (ScaleOps self-hosted) e D042/D043 (Java) ho
riletto solo le righe con le date e "air-gapped" per controllare il contesto.

---

## 1. Tabella: concorrente × (pezzi, prezzo, UE/self-hosted, soldi, agenti)

Pezzi: **a** rightsizing automatico CPU/memoria dei pod; **b** nodi e consolidamento; **c** spot con gestione
interruzioni; **d** GPU; **e** funzioni per agenti AI / sandbox / LLM. "—" = non trovato nelle pagine lette (non vuol
dire che non esista).

| Concorrente | Pezzi | Prezzo | Dove girano i dati / self-hosted / certificazioni / Kubernetes | Soldi, clienti, acquisizioni | Agenti (e) |
|---|---|---|---|---|---|
| **ScaleOps** (Israele/USA) | a, b, c, d, e [G1001, V2044 menu: "Node Optimization", "Spot Optimization", "Automated Fractional GPUs", "Agentic Workload Optimization"] | AWS Marketplace: "Platform Fee" $4.167/mese + $9/unità (GPU $150/unità) [G1023]; nessuna % del risparmio [G1] | Menu: "Self-hosted by design", "ScaleOps Cloud", "Air-Gapped"; "SOC 2 Type II" [V2044]. "runs with full functionality in air-gapped environments", "FIPS-compatible" [G1024]. "any Kubernetes ... EKS, GKE, AKS and on-premises" [G1001]; swap agenti solo EKS+Karpenter [G1001] | Series C $130M, valutazione >$800M, totale >$210M (30/3/2026) [G1045]; clienti Adobe, Wiz, DocuSign, Coupa [G1045] | **Sì**: rileva agenti/sandbox/MCP, policy per picchi, swap della memoria degli agenti fermi (solo EKS+Karpenter), "Agentic Reliability" [G1001, G3044] |
| **Cast AI** (fondata negli USA, sviluppo a Vilnius) | a, b, c, d; e solo come routing LLM [V2007, V2001] | per CPU sul Marketplace (~$5/CPU/mese) o "15–20%" del risparmio (blog) [G3031]; CAST RADAR (solo visibilità) gratis sotto 250 CPU, poi $249/$499/$699 al mese [V2033] | Dati su GCP: "US region (default) us-east4" oppure "EU region ... europe-west3 (Frankfurt, Germany)"; "ISO 27001", "SOC 2 Type II" [V2008]; MCP UE "https://mcp.eu.cast.ai/mcp" [V2033]. Nodi gestiti solo "AWS, GCP, Azure, Oracle"; altrove ("Cast AI Anywhere": RKE2, kOps, on-prem, bare metal) solo rightsizing + bin-packing, **niente autoscaling dei nodi né spot** [V2049]. Self-hosted completo: non trovato | Series C $108M (30/4/2025), "over 2,100 organizations", Akamai, BMW, FICO, HuggingFace, NielsenIQ, Swisscom [V2029]; unicorno gennaio 2026 (Pacific Alliance Ventures, importo non dichiarato) [V2028]; >300 dipendenti, ~80 in Lituania [V2028]. Clienti europei nominati: BMW, Swisscom [V2029], Banking Circle [V2007] | Parziale: "AI Enabler" = router LLM + modelli su GPU spot (12/11/2024) [V2001]; Kimchi agenti che aprono PR [V2007]. Nessuna funzione per agenti/sandbox ferme nelle pagine lette |
| **Kubecost** (IBM) | a (solo "automated request sizing"), "namespace turndown" [V2018]; b, c, d: solo raccomandazioni/"Enhanced GPU optimization" [V2018] | Foundations "Always free", "up to 250 cores" [V2018]; a pagamento per media mensile di vCPU monitorate, a scaglioni [V2019]; dal 7/12/2026 Enterprise Self-hosted solo via vendite [V2021] | Self-hosted, "Air-gapped", "No egress required", "You own your data" [V2018]; "EKS, AKS, GKE, on-prem and more" [V2018] | Comprata da IBM nel 2024 [V2021]; "more than 15,000 teams" [V2019] | — |
| **Spot Ocean** (NetApp → Flexera) | b, c (spot, bin-packing) [G3026] | per vCPU-ora + "managed savings" $0.28/unità [G3026] | AWS/Azure/GCP [G3 tab.]; certificazioni non lette | Venduta da NetApp a Flexera per **$100M** (annuncio 15/1/2025) [V2003]; il prezzo comprende anche CloudCheckr ed Elastigroup [V2003] | — |
| **PerfectScale** (DoiT) | a ("Podfit"), b ("Infrafit"), c + impegni ("Preisoptimierung"), d (utilizzo GPU), rete per workload [V2031] | add-on di DoiT Cloud Intelligence [G3022]; nessun numero | "SOC 2 Type 2, ISO 27001" [V2031]; EKS, GKE "und mehr" [V2031]; dove stanno i dati: non trovato | Comprata da DoiT 4/2/2025 [G3022]; clienti europei citati: SNCF, OneFootball, NOS [V2031] | — |
| **StormForge** (CloudBolt) | a (ML), Java heap [D043], d (GPU, "starting with visibility") [V2036] | "up to 80% savings ... Guaranteed" [G3023]; PAYG su AWS Marketplace [G3024] | non letto | Clienti Acquia, Custom Ink, US Bank [G3023] | No prodotto dedicato: "agent workloads deserve their own focus" (17/11/2026) e "StormForge doesn't run LLMs or AI SRE agents" [V2036] |
| **Zesty** (Kompass) | a (anche in-place [V2045]), b (HiberScale: nodi ibernati [G3054]), c, d ("Automated Fractional GPUs" [V2045]), Java | "Pricing based on actual usage and realized savings. 1:3 ROI, minimum" [G3008]; Commitment Manager "a share of what Zesty saves you" [G3029]; Kompass secondo nOps "$500 monthly base fee plus $5 per managed vCPU" [G3028] | AWS (e Azure per impegni) [G3]; "SOC 2" e "DPF-statement" nel piè di pagina [V2045] | Cliente WalkMe [G3] | — |
| **nOps** | impegni + Kubernetes; Commitment Manager "25% of savings" (secondo nOps) [G3028] | % del risparmio sugli impegni [D002, D033] | AWS [D] | "5 miliardi $ di spesa gestita" (venditore) [D033] | — |
| **Sedai** | a, b (nodi, bin-packing), serverless, VM, storage [V2017] | "1 Sedai Billing Unit (SBU) for each vCPU" con impegno mensile [V2017] | AWS, Azure, GCP, OCI, "on-prem, self-managed clusters" [V2017]; "SOC 2 Type 2" [V2014]; residenza dati: non trovata | Series A $15M, totale $18,8M (pagina datata 14/3/2026, ma il testo è del primo round: data non chiara) [V2014]; clienti Palo Alto Networks, GSK, Avis, HP [V2017] | Sì ma **solo modelli LLM**: "AI Agent Optimization" = governance, routing tra modelli, in "early access" dal 9/6/2026 [V2046, V2047]. Non tocca CPU/RAM degli agenti |
| **Kubex** (ex Densify, Canada) | a, b ("Node Optimizer", "Bin Packer"), d (piano Enterprise, "per GPU") [V2016]; c: non trovato | **$1/vCPU/mese**, 60 giorni gratis [V2016] | "Helm deployed, SaaS delivered"; on-prem "read-only via SaaS"; AWS, Azure, GCP, Oracle; AKS, EKS, GKE, OKE, OpenShift, RKE2, K3S [V2016]; "SOC 2" [V2016]; telefono EMEA +44 [V2016] | Rinominata Kubex 15/1/2026 [V2038]; cliente citato Paramount Skydance [V2037] | Blog "Agentic Harness" del 7/12/2026 (solo titolo visto in V2037); nessun prodotto letto |
| **Harness CCM** | b, c ("Cluster Orchestrator" basato su Karpenter, spot con fallback) solo EKS [V2041] | non trovato (V2042 404) | AWS EKS [V2041] | — | — |
| **Komodor** | a, b (bin-packing, placement), "Autopilot mode" (24/6/2025) [V2012] | non letto | cloud, ibrido, on-prem (visibilità) [V2012] | $72M in tre round [V2012] | — |
| **CloudPilot AI** | c (previsione interruzioni spot 45 min), b (basato su Karpenter) [V2015, terzi] | "Pay-as-you-save (% of savings)" secondo Stackpick [V2015]; pagine proprie bloccate [V2011, V2020] | "AWS EKS primary (GCP in preview)" [V2015] | "Saved $50M+ across 100+ companies" (numero riportato da terzi) [V2015] | — |
| **Vantage** | a solo come raccomandazioni, gratis; "Can I take action ... Not at this time" (8/4/2024) [V2043] | abbonamento FinOps; raccomandazioni K8s "no additional cost" [V2043] | AWS, Azure, GCP [V2043] | — | Tokenomics / allocazione inferenza (titoli, nov. 2026) [V2043] |
| **Akamas** (Milano, **UE**) | a (raccomandazioni + PR, poi automazione "under policy-driven governance"), tuning JVM/runtime [V2051] | non trovato | "a SaaS version" tra i piani 2025 [V2023]; il resto non letto | $10M da United Ventures (11/2/2025), "first seven-figure contract", da 10 a 35 dipendenti, ufficio a Boston [V2023]; clienti Sisal (Italia), Sabre [V2023] | — |
| **Blocks** (Berlino, **UE**) | "makes real-time adjustments to running systems" su cloud; Kubernetes non nominato [V2030] | non trovato | non trovato | pre-seed $6M (Speedinvest), ">50 companies across Europe" (13/4/2026) [V2030] | "agentic DevOps tools" per ottimizzare, non per ottimizzare agenti [V2030] |
| **Kubeadapt** (sede non verificata) | a come raccomandazioni + "one-click fixes", analisi spot/ARM [V2025] | non trovato | AWS, Azure, GCP, on-prem [V2025] | partner Kloia [V2025] | — |
| Clastix (Italia) — **non concorrente** | control plane condivisi (Kamaji), non rightsizing [V2006] | — | — | seed €2,9M, investitori CDP VC e Mistral (24/9/2026) [V2006] | — |

---

## 2. I tre motivi per farsi scegliere: verdetto uno per uno

### (i) "Solo per chi fa girare agenti AI"
- **Coperto in parte da ScaleOps.** ScaleOps ha già una funzione dedicata: riconosce agenti, sandbox e server MCP,
  mette gli agenti su nodi con margine per i picchi, manda in swap la memoria degli agenti fermi e abbassa la request
  [G1001, G3044]. Limite scritto: lo swap "starts on Amazon EKS with Karpenter" [G1001].
- Gli altri **non** hanno una funzione per CPU/RAM degli agenti: Cast AI e Sedai fanno "agenti" nel senso di **scegliere
  il modello LLM** (Cast AI AI Enabler 12/11/2024 [V2001]; Sedai "AI Agent Optimization", early access 9/6/2026
  [V2046]); StormForge dice che i clienti lo chiedono ma non ha un prodotto (17/11/2026) [V2036].
- Nessuno, tra quelli letti, è **solo** per agenti: tutti vendono una piattaforma generale con gli agenti dentro.
- **Verdetto:** il motivo "solo agenti" come *funzione* NON è libero (ScaleOps c'è). È libero solo come *azienda
  specializzata* e fuori da EKS+Karpenter per lo swap [deduzione da G1001]. Attenzione: la scheda G1 mostra che ScaleOps
  scrive "starts on", quindi probabilmente si allargherà [G1]. Non è un motivo per chiudere l'idea: dice che serve un
  pezzo che ScaleOps non ha (vedi G3: microVM, dedup, ecc.).

### (ii) "Europeo, con dati e supporto in UE / sovranità"
- **Dati in UE: già coperto.** Cast AI tiene i dati dei clienti UE a Francoforte (europe-west3), ha ISO 27001 e SOC 2
  Type II, e un server MCP UE [V2008, V2033]. Cast AI sviluppa a Vilnius e ha filiali in Francia e Regno Unito
  [V2028]. Però la società è "CAST AI Group Inc." [V2007] ed è "founded in the United States" [V2028]: per chi vuole
  un fornitore **non americano** (CLOUD Act, vedi V2027) questo non basta [deduzione].
- **Dati che non escono mai: già coperto.** ScaleOps self-hosted e air-gapped, FIPS [G1024, V2044]; Kubecost
  self-hosted, air-gapped, "You own your data" [V2018].
- **Azienda europea: c'è, ma piccola.** Akamas (Milano, $10M, ~35 persone previste) [V2023]; Blocks (Berlino, pre-seed
  $6M, >50 clienti in Europa) [V2030]. Nessuno dei due, nelle pagine lette, fa nodi + spot automatici come Cast AI o
  ScaleOps.
- **Cloud europei (OVH, Scaleway, STACKIT, IONOS, Hetzner): buco trovato, ma stretto.** Nessuna pagina letta nomina
  questi cloud come supportati. Cast AI gestisce i nodi solo su AWS, GCP, Azure, Oracle; altrove ("Anywhere") fa solo
  rightsizing e bin-packing, **senza** autoscaling dei nodi e **senza** spot [V2049]. Kubex elenca AWS/Azure/GCP/Oracle e
  distribuzioni on-prem [V2016]. [deduzione] Su OVH/Scaleway/STACKIT/IONOS il rightsizing dei pod lo fanno già Cast AI
  Anywhere, ScaleOps (any Kubernetes), Kubex, Kubecost; manca la parte **nodi** gestita, che però su quei cloud vale meno
  (non ho verificato se esistono istanze spot su questi cloud).
- **Verdetto:** "dati in UE" e "self-hosted" NON sono un motivo libero. "Fornitore europeo, non americano" è libero solo
  in parte (Akamas, Blocks esistono ma piccoli e senza nodi/spot). Il pezzo davvero non coperto, nelle pagine lette, è
  "ottimizzazione dei **nodi** sui cloud europei". Non so quanti soldi ci siano lì (non verificato).

### (iii) "Pagato a percentuale del risparmio"
- **Già coperto da più concorrenti.** Zesty: "Pricing based on actual usage and realized savings" [G3008] e
  Commitment Manager "a share of what Zesty saves you" [G3029]; Cast AI: "15–20% of generated savings" (blog proprio,
  in contrasto con il prezzo per CPU sul Marketplace) [G3031]; CloudPilot AI "Pay-as-you-save (% of savings)" (fonte
  terza) [V2015]; Spot: dimensione "managed savings" [G3026]; nOps/ProsperOps sugli impegni [G3028, D].
- I più nuovi vanno nella direzione opposta: prezzo per vCPU basso e pubblico — Kubex $1/vCPU/mese [V2016], Sedai 1
  SBU per vCPU [V2017], Kubecost per vCPU [V2019], ScaleOps canone fisso + unità [G1023].
- **Verdetto:** NON è un motivo libero. [deduzione] Può aiutare a vendere a chi ha paura del rischio, ma non distingue.

### Riassunto (i)
Nessuno dei tre motivi, da solo, è libero. Le combinazioni che **nelle pagine lette non trovo** coperte:
1. agenti fermi (memoria) **fuori** da EKS+Karpenter (GKE, AKS, on-prem, microVM) [G1001, G1, G3];
2. nodi + spot gestiti sui **cloud europei** [V2049, V2016];
3. azienda **europea** che fa nodi/spot in automatico (Akamas e Blocks non lo dicono) [V2023, V2030].
Per tutte e tre: [deduzione] non ho prova che qualcuno paghi per queste combinazioni.

---

## 3. Quanto velocemente si copiano

| Funzione | Chi prima (data) | Chi dopo (data) | Ritardo |
|---|---|---|---|
| In-place pod resize (Kubernetes 1.33 beta) | Cast AI, 15/5/2025, "first company to fully integrate" [V2035] | ScaleOps GA 11/6/2025 [V2044]; Zesty (pagina "last updated" 23/7/2026, data di lancio non leggibile) [V2045] | **27 giorni** (Cast AI → ScaleOps) |
| Java / JVM | StormForge Java heap (pagina datata 22/11/2025) [D043] | ScaleOps 26/11/2025 [D042]; Cast AI "JVM Workload Auto-Detection" nel changelog di febbraio 2026 (pubblicato 30/3/2026) [V2002] | ~4 giorni; ~3 mesi |
| Server MCP per dati di costo | Densify/Kubex 5/11/2025 [V2037] | ScaleOps MCP (pagina con date giugno-luglio 2026, lancio non verificato) [G1053]; Cast AI CAST RADAR GA con MCP 1/12/2026 [V2033] | ~7–13 mesi (date del lancio di Cast AI e ScaleOps non certe: V2040 bloccata) |
| Routing LLM ("agenti" lato modello) | Cast AI AI Enabler 12/11/2024 [V2001] | Sedai AI Agent Optimization 9/6/2026, early access [V2046] | ~19 mesi |
| On-prem / altri cloud | Cast AI 18/2/2025 [V2039] (ScaleOps e Kubex già "any Kubernetes" [G1001, V2016]) | — | non misurabile |
| Container Live Migration (CRIU) | Cast AI 12/11/2024 "Industry's First" [V2034] | nessun concorrente trovato | non copiato (nelle pagine lette) |
| Agenti fermi (swap memoria) | ScaleOps, KubeCon 17/11/2026 [G1] | StormForge: solo intenzione, 17/11/2026 [V2036] | ancora non copiato (4 settimane) |

[deduzione] Quando la funzione è **una novità di Kubernetes** (in-place resize), i leader la portano in 0–2 mesi. Quando
è un **pezzo proprio difficile** (live migration con CRIU, swap degli agenti), dopo 1–2 anni nessuno l'ha copiata nelle
pagine lette. Le funzioni "di contorno" (MCP, routing LLM) vengono copiate in 7–19 mesi. Quindi un vantaggio regge
solo se è un pezzo tecnico difficile, non una semplice integrazione.

---

## 4. Altri fatti utili

- Consolidamento del settore: Spot → Flexera ($100M, 2025) [V2003]; PerfectScale → DoiT (2025) [G3022]; Kubecost →
  IBM (2024) [V2021]; StormForge → CloudBolt [G3]. [deduzione] Chi fa solo ottimizzazione K8s spesso finisce comprato.
- Visibilità gratis sotto 250 CPU è ormai standard: Kubecost [V2018], CAST RADAR [V2033].
- Cast AI ha "Cluster hibernation" e live migration con mantenimento delle connessioni TCP (feb. 2026) [V2002].
- Vantage nel 2024 dava solo raccomandazioni, senza azione [V2043].

## 5. Cosa non ho potuto verificare

- Prezzi: Harness (404), Komodor, Akamas, Blocks, Spot Ocean aggiornato, CloudPilot dalla sua pagina (bloccata).
  CloudPilot "% of savings" viene solo da un sito terzo [V2015].
- La percentuale vera che pagano i clienti di Cast AI e Zesty (fonti in contrasto, vedi G3).
- Dove stanno i dati di ScaleOps Cloud, PerfectScale, Kubex, Sedai (residenza UE non trovata nelle pagine lette).
- Supporto esplicito di OVH, Scaleway, STACKIT, IONOS, Hetzner da parte di qualunque concorrente: non trovato; non posso
  dire che **nessuno** lo faccia, solo che le pagine lette non lo dicono. Non ho verificato se questi cloud vendono
  istanze spot.
- Altri concorrenti europei: ho cercato in inglese, francese e tedesco; trovati Akamas, Blocks (Clastix e Cycloid non
  sono ottimizzazione costi). Non ho cercato apposta Nordici, Paesi Bassi, Lituania oltre Cast AI. Sede di Kubeadapt non
  verificata.
- Data di lancio del primo MCP di Cast AI (PyPI bloccato) e di ScaleOps MCP; data originale del post Zesty sull'in-place.
- Data della Series A di Sedai: la pagina dice 14/3/2026 ma il testo sembra del primo round (non chiaro).
- Kubecost 3.3 con server MCP (settembre 2026): visto solo nel titolo di un risultato di ricerca, non letto.
- Ricavi: nessuna delle aziende pubblica ricavi; solo raccolte e clienti dichiarati.
