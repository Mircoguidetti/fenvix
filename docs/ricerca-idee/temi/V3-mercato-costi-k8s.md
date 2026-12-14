# V3: dimensione del mercato e domanda per una piattaforma che taglia i costi di Kubernetes (14/12/2026)

Ricercatore V3. Regole: `istruzioni-ricercatori.md`. Le pagine sono scaricate con `prendi.py` e lette con `sed`/`awk` a
blocchi. Etichette: [fonte: ID] = fatto letto sulla pagina; "numero del venditore" = dichiarato da chi vende e non
verificabile; [deduzione] = ragionamento mio; [ipotesi Claude] = numero scelto da me, senza fonte.

**Revisione:** questo file **non** è passato da gstack `review` né dal revisore esterno. Sono un sotto-agente e non
ho uno strumento per lanciare un'altra istanza di Claude. Il giro di revisione va fatto dalla sessione principale.

## Pagine

**Lette per intero (35 nuove):** V3001 (rapporto annuale CNCF, PDF), V3002, V3003, V3004 (pagina di download di Cast AI:
quasi solo menu e modulo), V3005, V3006, V3007, V3008, V3009, V3010, V3012, V3013, V3014, V3015, V3016, V3017, V3018,
V3019, V3020, V3023, V3025, V3026, V3027, V3028, V3029, V3030, V3032, V3033, V3034, V3035, V3038, V3041, V3042, V3043,
V3044.

**Lette in parte (lo dichiaro):** V3021 (TheirStack nel mondo: testo, conteggi e paesi; la tabella delle aziende solo
scorsa), V3022 (Bloomberry: intestazione e conteggio; il resto è un elenco di settori per i filtri), V3036
(europeanpurpose: le prime 11 schede; la pagina dice anche che i posti in elenco si possono pagare), V3037 (Copenhagen
Economics, PDF commissionato da AWS: sezioni 1-5, non le ultime pagine sull'AI).

**Bloccate (6):** V3011 Globes su Cast AI (403; stesso fatto in V3006 e V3016), V3024 TrustRadius Xosphere (403; prezzo
preso da V3023), V3031 heise "piano B" (403; tema coperto da V3030 e V3032), V3039 e V3040 comunicati Gartner sulla spesa
(403; uso il totale di Sacra V3015 e di Synergy V3033), V3045 DoiT/451 (404).

**ID già presenti nel repo che riuso** (letti per intero da altri ricercatori; qui li cito, e dove serviva ho
riletto la riga): A016 (Cast AI 2026), B012 (Sacra su ScaleOps), D002, D009, G2005, G2021, G2022, G2032, G3028, G3031,
G3055, J5004, K4016, K4022, K4024, T1005, T1011, G2036, e il memo `docs/memos/nicchia-gke-aks.md` (calcolo T1).

**Calcoli:** `calcoli/V3_mercato.py` → `V3_mercato.out` (modo 1, dal basso: numero di aziende); `calcoli/V3_mercato.awk` →
`V3_mercato_awk.out` (modo 2, dall'alto: spesa cloud totale, più un controllo con i ricavi dei venditori). Il modo 2 usa
dati diversi dal modo 1 (non conta aziende), quindi è un controllo vero e non solo un'altra scrittura della stessa formula.

---

## Cosa vendiamo e a chi (riga obbligatoria)

Un software che riduce la spesa di calcolo dei cluster Kubernetes in cloud (rightsizing di CPU e memoria, nodi, spot,
GPU), pagato con una quota del risparmio verificato, ad aziende che pagano i server dei loro cluster. Varianti:
**A** tutte le aziende con Kubernetes in cloud; **B** solo Europa; **C** solo aziende che fanno girare agenti, sandbox o
carichi LLM sul **proprio** Kubernetes. Gli abbonamenti a dashboard di costo (CloudZero, Vantage) sono un mercato
vicino ma diverso: li uso solo come confronto.

---

## 1. Quante aziende usano Kubernetes in produzione, quante in Europa, quanto spendono

**Percentuali (sondaggi):**
- CNCF 2025 (628 risposte, settembre 2025): "Among container users, 82% are using Kubernetes in production in 2025, up
  from 66% in 2023"; "98% of organizations" usano tecniche cloud native; "66% of organizations" ospitano carichi di AI
  generativa su Kubernetes (23% del tutto, 43% in parte; campione 213) [fonte: V3001]. Tra gli "adopters" la
  distribuzione geografica è "Europe leading at 58%, Americas at 29%" [fonte: V3001]. Margine "+/- 3.3% at a 90%
  confidence level" [fonte: V3001]. **Il sondaggio dà percentuali, non un numero di aziende.**
- Datadog (dati di "tens of thousands of Datadog customers"): il 64% delle organizzazioni Kubernetes usa HPA; Karpenter
  ha superato Cluster Autoscaler [fonte: V3003]. Avvertenza della fonte: i clienti Datadog "skew toward adoption of cloud
  platforms" [fonte: V3003].

**Numero di aziende (dati di venditori di liste, non verificabili):**
- 6sense: "over 96,784 companies have started using Kubernetes"; USA 32.420 (47,58%), India 7.280, Regno Unito 5.510
  (8,09%); fasce più numerose 100-249 dipendenti (25.788), 20-49 (23.779), 250-499 (10.484) [fonte: V3019].
- TheirStack (dagli annunci di lavoro): 189.468 aziende nel mondo; di quelle con un continente, Nord America 29.642,
  **Europa 24.629**, Asia 9.162; Germania 4.046, Francia 3.686, Italia 960 [fonte: V3020, V3021]. [deduzione] Le aziende
  con un continente sono 66.917, quindi l'Europa è il 36,8% di quelle localizzate; le altre ~122.000 non hanno il paese.
- Bloomberry: solo 1.397 aziende, perché vede solo chi usa "Kubernetes External DNS" [fonte: V3022]. È un minimo, non
  una stima.

**Distribuzione per spesa (l'unico dato pubblico trovato):**
- CNCF FinOps microsurvey 2023 ("just over 100 responses"): spesa cloud al mese <10k $ 21%, <50k 26%, <250k 17%, <1 M$
  12%, >1 M$ 22%; quota della spesa cloud che va a Kubernetes: 0-25% per il 50%, 26-50% per il 28%, 51-75% per il 10%,
  76-100% per il 5% [fonte: V3038]. [calcolo] Media pesata = 27,6%. Nodi: 49% fino a 50 nodi, 6% oltre 1.000 [fonte: V3038].
- CNCF FinOps 2021 (178 risposte valide, 37% dall'Europa): "10% of respondents reported Kubernetes-related bills topping
  $1,000,000 per month", "35% of respondents" sotto 10.000 $/mese; "Most spending came from computing and memory
  resources (90%)" [fonte: V3041].
- Flexera 2026 (oltre 750 persone): "76% of large enterprises now spend over $5 million monthly on cloud services"
  [fonte: V3017]. **Attenzione:** questi campioni sono piccoli e pieni di aziende grandi e attente ai costi. Nel modo 1
  il sondaggio preso alla lettera dà 475 G$/anno di spesa Kubernetes, quasi tutta la spesa cloud del mondo: è
  impossibile [calcolo, `V3_mercato.out`]. Quindi la distribuzione vera delle aziende per spesa **non è pubblica**.

## 2. Quanto spendono in calcolo per Kubernetes e quanto è sprecato (chi misura, con che campione)

| Chi misura | Campione | Dato | Fonte |
|---|---|---|---|
| Cast AI (2026) | "tens of thousands of Kubernetes clusters" su AWS, GCP, Azure, anno 2025, **prima** dell'automazione Cast AI | CPU usata 8% (10% nel 2024), memoria 20% (23%), GPU 5%; CPU sovra-fornita 69%, memoria 79% | V3005, V3004, A016 |
| Cast AI | i suoi clienti | "~50% reduction in provisioned CPU footprint" (numero del venditore) | V3005 |
| Datadog State of Cloud Costs | "hundreds of organizations", solo AWS, maggio 2023-aprile 2024 | i container sono il 35% della spesa EC2 di calcolo; "83 percent of container costs are associated with idle resources" (54% nodi vuoti, 29% richieste troppo grandi) | V3002 |
| Datadog Containers 2025 | migliaia di clienti | la maggior parte dei carichi usa meno di metà della memoria richiesta e meno del 25% della CPU | V3003 |
| Flexera 2026 | oltre 750 decisori | spreco stimato IaaS/PaaS 29%, in salita "for the first time in five years" | V3017, V3018 |
| CNCF FinOps 2023 | ~100 | "Over-provisioning came first by a long way at 70%"; 38% senza nessun monitoraggio dei costi Kubernetes | V3038 |

**Spesa totale:** "enterprise cloud spend doubled from $300B to $600B+ between 2019 and 2024" (Sacra) [fonte: V3015]. In
Europa: 61 G€ (70 G$) nel 2024, crescita 2025 attesa "around 24%" (Synergy, include il cloud privato ospitato)
[fonte: V3033]. [deduzione] Con il 17-28% su Kubernetes (Datadog e CNCF) la spesa Kubernetes del mondo è dell'ordine di
100-200 G$/anno.

## 3. Quanto incassano i venditori e a quanto si vendono

| Venditore | Cosa si sa (letto) | Fonte |
|---|---|---|
| ScaleOps | 130 M$ a oltre 800 M$ di valutazione (3/2026); "expanded from a few million dollars in sales to tens of millions"; crescita "more than 450%" (TechCrunch) o "350%" (Calcalist); clienti Adobe, Wiz, DocuSign, Salesforce, Coupa | V3007, V3008 |
| Cast AI | oltre 1 G$ di valutazione (1/2026), raccolti "over $180 million"; 2.100 clienti; sviluppo in Lituania, Polonia, Romania, Bulgaria, il CEO la chiama "a European company" | V3006, V3016 |
| Spot (NetApp) | venduta a Flexera per circa 100 M$ (1/2025); NetApp l'aveva comprata per circa 450 M$ nel 2020 | V3012, V3013 |
| ProsperOps, Chaos Genius | comprate da Flexera (1/2026), prezzo non detto | V3009, V3010 |
| Kubecost | comprata da IBM (9/2024), prezzo non detto; aveva raccolto 25 M$ di serie A | V3014 |
| PerfectScale | comprata da DoiT (2/2025), prezzo non detto, resta "add-on" | V3044 |
| CloudZero (cruscotti, non risparmio) | 42 M$ di ARR a marzo 2026, stima Sacra; prezzo ~0,5% della spesa gestita | V3015 |

**Ricavi annui dichiarati: nessuno.** Solo "tens of millions" per ScaleOps. [deduzione, calcolo awk] La somma dei
venditori di ottimizzazione Kubernetes oggi è dell'ordine di **100-320 M$/anno**, con ipotesi mie sui multipli
(dichiarate in `V3_mercato.awk`).

## 4. Quale quota del risparmio si paga nei modelli "a percentuale"

| Chi | Quota | Fonte |
|---|---|---|
| Xosphere (spot) | "10% of the EC2 On-Demand rate for each managed instance per hour"; rimborso "If you don't save money"; [deduzione] se lo spot costa il 70% in meno, vale circa il 14% del risparmio | V3023 |
| Cast AI | circa 15-20% del risparmio secondo il suo blog; sul Marketplace si paga per CPU | G3031 |
| nOps | 25% del risparmio (esempio, minimo 7.000 $ di EC2 on-demand) | G3028, D002 |
| ProsperOps | "Savings Share", percentuale **non pubblica**: "ProsperOps does not publish a universal Savings Share percentage" (concorrente Usage.ai); l'esempio 20% è "purely illustrative"; uscita: fino a 12 mesi di quota futura | V3025, V3026, V3027 |
| ProsperOps (altro concorrente) | "roughly 30-35% of realized savings" | G3055 |
| Espresso AI (Snowflake) | 40% | D009 |
| Cast AI, sul modello in generale | "Subscription (typically % of savings or $ per cluster)" | V3035 |

[deduzione] La forbice usata nei calcoli è 15-30% (centro ~20%). Le percentuali più alte (30-40%) si vedono sugli impegni
(RI/SP) e su Snowflake, dove il risparmio si legge sulla fattura; per Kubernetes le quote lette sono più basse (10-20%).

## 5. Domanda europea

**Cosa c'è (fatti):**
- La Commissione UE ha assegnato una gara di cloud sovrano da **180 M€ in 6 anni** a quattro fornitori (Post Telecom
  con OVHcloud e Clever Cloud, STACKIT, Scaleway, Proximus con S3NS); per partecipare serviva il livello SEAL-2
  [fonte: V3028, V3029]. La Commissione invita "all organisations, both public and private" a usare il quadro
  [fonte: V3029].
- Gartner, 241 CIO dell'Europa occidentale: il 61% vuole aumentare l'uso di cloud locali; il 53% dice che la geopolitica
  limiterà l'uso dei fornitori globali [fonte: V3030]. Spesa europea in cloud sovrano: da 6,9 G$ (2025) a 12,6 G$
  (2026), secondo Gartner [fonte: V3034]; "Governments will remain the main buyers" [fonte: V3034].
- Regno Unito (Civo, venditore di cloud): il 66% "could ditch" i cloud USA, ma chi ha migrato davvero è "stalled at just
  15%" [fonte: V3032].
- I fornitori europei tengono il 15% del cloud in Europa dal 2022; i tre americani il 70%; OVHcloud e SAP/Telekom circa
  2% ciascuno [fonte: V3033]. Ricavi cloud 2022: OVHcloud 788 M€, IONOS 132 M€ (Copenhagen Economics, studio pagato da
  AWS) [fonte: V3037].
- Esiste un elenco di 11 strumenti europei di costo cloud (Costory, Holori, Exivity, meshcloud, Costfluent...) con
  prezzi da 0 a ~2.500 €/mese [fonte: V3036]; la pagina dice che i posti in elenco si possono pagare.

**Cosa dice il venditore sulla domanda di "fornitore europeo" per uno strumento che legge il cluster:** Cast AI scrive
che il SaaS va bene "for most commercial environments"; serve il self-hosted per PCI, HIPAA, regole interne, sovranità
del paese o DORA, ma "SaaS vendors with appropriate contractual resilience clauses, audit rights, and exit strategies
can satisfy DORA"; Cast AI offre la regione di Francoforte [fonte: V3035]. Gli agenti in cluster inviano nomi dei
carichi, richieste e limiti, metadati dei nodi [fonte: V3035].

**Risposta:** una **preferenza dimostrata** (gare o aziende che cambiano fornitore) l'ho trovata solo per il **cloud**
stesso (gara UE, V3028) e solo come intenzione per le aziende private (61% Gartner, 15% di migrazioni fatte nel Regno
Unito). Per gli **strumenti di costo o di ottimizzazione Kubernetes** non ho trovato nessuna gara, nessun sondaggio e
nessuna azienda che abbia cambiato fornitore per la sovranità. Spesa dei cloud europei **per Kubernetes gestito**: nessun
dato pubblico trovato (OVH, Scaleway, STACKIT, IONOS non separano Kubernetes nei conti letti). [deduzione] Il canale
europeo più concreto sono i quattro vincitori della gara UE e i loro clienti pubblici, ma è un mercato piccolo (180 M€
in 6 anni è la spesa cloud intera, non la parte risparmiabile).

## 6. Variante C: agenti e sandbox sul proprio Kubernetes

Riuso di G2, G3, K4 e del memo `nicchia-gke-aks.md` (non rifatto):
- **Nomi con sandbox su Kubernetes proprio:** Lovable, LangChain, Mistral, SeaVerse (GKE Agent Sandbox) [T1011, T1005,
  J5004, G2036]; Brex, Money Forward, Notion (agenti Cursor self-hosted, Helm e operator) [G2021]; Amazon Sandman (RL su
  EKS) [K4024]; DeepSWE/Together [K4016]; Kuaishou [K4022]. Circa 10 nomi.
- **Spesa:** nessuno la pubblica. Il memo stima la RAM delle sandbox: Mistral 0,18-5,2 M$/anno, Lovable 0,12-1,4 M$/anno
  (calcolo T1). Il mercato delle piattaforme pure (E2B, Modal, Daytona) è circa 500 M$ di run rate, ma i più grandi
  sono **fuori** da Kubernetes [G2022, G2].
- **Sondaggi nuovi:** Docker (oltre 800 persone): il 94% usa container per gli agenti; agenti "51% in public clouds, 40%
  on-premises" [fonte: V3043]. Google Cloud (1.402 IT leader): l'83% dice che deve aggiornare l'infrastruttura per gli
  agenti; il 78% compra l'AI generativa "directly from their primary cloud partner" (era 48%) [fonte: V3042].
  [deduzione] Il secondo dato va **contro** la variante C: chi compra dal cloud usa le sandbox gestite (GKE Agent
  Sandbox, Azure, AgentCore), dove il cloud fa già pause e swap (memo nicchia-gke-aks).
- Quante aziende fanno girare agenti sul proprio Kubernetes: **numero pubblico non trovato**. Ho cercato nei sondaggi
  CNCF (V3001: solo "AI workloads", non agenti), Docker (V3043), Google (V3042), Datadog (V3003).

---

## Forbice del mercato (fondo commissioni annuo per TUTTI i venditori, tetto teorico)

Formula: aziende (o spesa totale) × spesa Kubernetes × quota risparmiabile (20-50%) × quota pagata (15-30%).

| Variante | Modo 1, dal basso (`V3_mercato.out`) | Modo 2, dall'alto (`V3_mercato_awk.out`) |
|---|---|---|
| **A** mondo | 0,76 - 28,9 G$/anno | 2,7 - 29,3 G$/anno |
| **B** Europa | 0,06 - 5,4 G$/anno | 0,39 - 3,4 G$/anno |
| **C** agenti su Kubernetes proprio | 0,0004 - 0,20 G$/anno | 0,009 - 0,06 G$/anno |
| Ricavi di tutti i venditori **oggi** | | circa 0,1 - 0,3 G$/anno (stima con multipli ipotizzati) |

Come leggerla:
- **A:** i due modi coincidono sul tetto (~29 G$) e differiscono di 3,5 volte sul minimo. Il tetto del modo 1
  (192 G$ di spesa Kubernetes) supera di poco il tetto dall'alto (600 G$ × 28% = 168 G$): lo scenario alto è al limite.
  Con valori centrali (30% risparmiato, 20% pagato) il modo 2 dà circa 7 G$/anno [calcolo a mano: 600 × 22% × 90% × 0,3 ×
  0,2]. Oggi i venditori ne incassano lo 0,3-12%: il mercato **pagato** è piccolo rispetto al tetto, il che vuol dire
  spazio oppure che quasi nessuno compra [deduzione: i dati non dicono quale delle due].
- **B:** l'Europa vale circa il **10-15% di A** in soldi (14,5% nel modo 2), anche se ha circa il 37% delle aziende
  localizzate (TheirStack). Spendono meno per azienda.
- **C:** da qualche centinaio di migliaia a qualche decina di milioni di dollari l'anno, per tutti i venditori. È
  **due ordini di grandezza sotto A**. Il minimo del modo 1 (10 aziende nominate) è un pavimento, non una stima.

---

## Cosa non ho potuto verificare

- **Ricavi veri dei venditori** (Cast AI, Kubecost, Spot, PerfectScale, StormForge, nOps, ProsperOps, Zesty): nessuno è
  pubblico. Ho cercato comunicati, TechCrunch, Calcalist, Sacra, CIO Dive; il pezzo Globes su Cast AI è bloccato (V3011).
  La riga "0,1-0,3 G$" dipende da multipli scelti da me.
- **Prezzi di acquisto** di Kubecost (IBM), ProsperOps (Flexera), PerfectScale (DoiT): non detti nelle pagine lette;
  il PDF 451/DoiT dà 404 (V3045).
- **Distribuzione vera delle aziende per spesa cloud:** solo sondaggi piccoli (100-750 risposte) e sbilanciati verso i
  grandi. Il fattore di correzione d (0,10-0,25) del modo 1 è una mia ipotesi.
- **Numero di aziende:** 6sense e TheirStack sono venditori di dati e danno numeri diversi di 2 volte (96.784 contro
  189.468); TheirStack non ha il paese per ~122.000 aziende.
- **Spesa cloud mondiale 2026:** i comunicati Gartner sono bloccati (V3039, V3040); uso "600 G$+" 2024 di Sacra (V3015),
  che non dice come lo calcola.
- **Quota del conto cloud che è calcolo:** il 50% del modo 2 (scenario basso) è una mia ipotesi.
- **Spesa dei cloud europei per Kubernetes gestito** (OVH, Scaleway, STACKIT, IONOS, Hetzner): non separata nei conti
  letti; non trovata.
- **Preferenza europea per strumenti di costo o ottimizzazione:** nessuna gara, nessun sondaggio, nessun cambio di
  fornitore trovato. Solo per il cloud (gara UE da 180 M€) e intenzioni (Gartner 61%).
- **Variante C:** quante aziende fanno girare agenti sul proprio Kubernetes e quanto spendono: nessun dato pubblico; il
  numero 2% del modo 1 e il rapporto 0,25-1 volte il mercato delle piattaforme pure del modo 2 sono mie ipotesi.
- La percentuale reale pagata a ProsperOps e Zesty: non pubblica (V3026); le percentuali dei concorrenti (G3055) sono di
  parte.
- Revisione gstack e revisore esterno: non fatte da me (vedi in cima).
