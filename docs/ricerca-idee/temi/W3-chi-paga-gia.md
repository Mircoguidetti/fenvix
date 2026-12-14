# W3 — Chi paga già: prodotti con ricavi provati che fanno rendere di più i server, venduti fuori dai grandi cloud

Ricerca del 14/12/2026, giro W. Prefisso ID: W3. Punto 4 del metodo visto dal lato del cliente.
Lette prima, per intero: `istruzioni-giroW.md`, `istruzioni-ricercatori.md`, schede `temi/M1`, `temi/O2`, `temi/Q3`,
`temi/R2`, e le parti su ScaleOps, Cast AI, Kubecost di `temi/V2` e `temi/V3`.
Non rifatto: il giudizio "più VM per hosting su Proxmox/Virtualizor contro MEXT" (lo fa un altro gruppo).

**Pagine nuove lette per intero (31):** W3001, W3002, W3003, W3005, W3006, W3007, W3008, W3009, W3010, W3011, W3012,
W3013, W3015, W3016, W3017, W3020, W3022, W3024, W3025, W3028, W3029, W3030, W3031, W3032, W3033, W3036, W3037,
W3039, W3040, W3041, W3042.
Metodo: nelle pagine di giornali e negozi ho tolto le righe di 1-3 caratteri e i menù ripetuti; dove i numeri stavano in
righe corte (tabelle di W3012, W3013, W3022, W3031) sono tornato al file intero.
**Lette in parte (non contate):** W3038 (opzioni di licenza Nutanix, solo righe su core e limiti), W3043 (Nutanix,
solo la parte dei ricavi).
**Rilette da giri precedenti (solo le parti usate):** M2006 (requisiti MEXT, righe 115-220), V2049 (Cast AI Anywhere,
righe 334-424), V3007 e V3008 (ScaleOps, ricavi), O2012 (opzioni RAM OVH e prezzo di 64 GB, righe 37-140), Q3003
(CloudLinux, intera), Q3001, Q3004, Q3005 (righe dei prezzi), Q3072 (prezzo Turbonomic), O2073 (60.000 aziende Proxmox).
Citati dalle schede senza rileggerli: J1048 (VCF/VVF, minimo 72 core, via K2), G1001 (ScaleOps, via V2), M2008/M2088
(acquisto MEXT: solo la frase sui termini).
**Bloccate (10):** W3004 TuxCare (403), W3014 HostingAdvice (403), W3018 MarketScreener (403), W3019 Sangfor (403),
W3021 KB CloudLinux (403), W3023 KB cPanel (403), W3026 Techzine (403), W3027 Redress (404), W3034 prezzi Imunify360
(403), W3035 Inc. (403). Tre indirizzi scritti a mano erano 404: rifatti con gli indirizzi giusti (W3010, W3011, W3012).
**Ricerche web usate:** 22 su 40.
**Revisione:** questo file NON è ancora passato da gstack né dal revisore esterno (lo fa la sessione principale).
**Calcoli:** `calcoli/W3_spesa_host.py` → `W3_spesa_host.out`; rifatto in `calcoli/W3_spesa_host.awk` →
`W3_spesa_host_awk.out` (al mese e per GB invece che all'anno; stessi risultati).

## Cosa vendiamo e a chi (una riga)

Software che fa stare più lavoro sulla stessa RAM dei server, venduto a chi possiede o affitta server fuori da
AWS/GCP/Azure: fornitori di hosting (VPS e condiviso), MSP e aziende con server propri o su cloud europei. Ogni numero
fuori da questa riga è buttato (es. i ricavi Sangfor da sicurezza di rete contano solo come ordine di grandezza).

---

## Quanto spendono già questi clienti per host (calcolo W3, due modi)

| Cosa | Numero | Fonte |
|---|---|---|
| RAM nuova | 64 GB DDR5 "more than €3,000" → circa 47 €/GB | O2012 |
| RAM affittata da OVH (opzione su dedicato, nuovi ordini) | 32→128 GB = 134 €/mese → 1,40 €/GB-mese; nuovi ordini +68% fino a +652% | O2012 |
| Proxmox | 120 / 370 / 550 / 1.100 € per socket l'anno; 60.000+ aziende con abbonamento | Q3001, O2073 |
| Virtualizor / SolusVM | 95-195 $/anno per nodo / 132,50 $/anno per nodo con VPS illimitate | Q3004, Q3005 |
| cPanel 2026 | Solo 29,99, Admin 35,99, Pro 53,99, Premier 69,99 $/mese fino a 100 account, poi 0,49 $/account; 2027 di nuovo più caro dal 16/12/2026 | W3013, W3012, W3010 |
| CloudLinux | 7 / 12 / 18 $ al mese per server (1, 5, illimitati account), 4-13 $ in volume | Q3003 |
| LiteSpeed | prezzo per **RAM** del server: Web Host Lite 26 $/mese solo sotto 8 GB, Essential 36 $, Professional 46 $ | W3031 |
| Plesk | VPS 15,57-57,74 $/mese; partner: sconti 15-45%, impegno minimo 500 $/mese; nuovi prezzi dal 1/1/2027 | W3032 |
| WHMCS | 34,95-84,95 $/mese per numero di clienti; 35.000 clienti; nuovi prezzi dal 1/1/2027 | W3033 |

Risultato [calcolo W3, due modi, stessi numeri]:
- **Host VPS KVM 512 GB, 2 socket:** RAM 24.000 € (4.800 €/anno in 5 anni; 8.576 €/anno al prezzo d'affitto OVH).
  Il software dell'hypervisor costa 80-2.200 €/anno = **0,9-46% del costo della RAM**. [deduzione] Su un host VPS la
  RAM pesa 2-50 volte il software: chi vende "più VM sulla stessa RAM" parla alla voce di costo più grande.
- **Server di hosting condiviso, 200 account, 128 GB:** cPanel + CloudLinux + LiteSpeed = **1.703-1.855 €/anno**,
  cioè **79-155% del costo della RAM** dello stesso server. Per account: software 0,71-0,77 €/mese, RAM 0,50-0,89 €/mese.
  [deduzione] Nell'hosting condiviso il software costa quanto la RAM: i provider sono abituati a pagare per server e
  per account, e accettano un rincaro ogni anno (sotto).

---

## Schede per prodotto

### 1. IBM Turbonomic (VM rightsizing e recupero memoria nei data center propri)

1. **Ricavi dimostrati:** prezzo di acquisto, IBM, aprile 2021, **1,5-2 miliardi $** secondo fonti Reuters; TechCrunch:
   "A source tells us the figure is accurate"; ultima valutazione da investitori 963 M$ [fonte: W3015, W3016]. Passa la
   premessa 1 (prezzo pagato da un compratore, riportato da due testate con fonte).
2. **Cosa fa e a chi:** automatizza posizionamento, ridimensionamento e capacità delle VM; "Turbonomic connects to
   VMware vCenter, Nutanix AHV, Microsoft Hyper-V, Red Hat OpenShift Virtualization, Kubernetes" [fonte: W3042].
   Casi: BBC Studios "228 GB of memory reclaimed in 1 month alone while ensuring the performance of 1000 VMs"; Metzler
   "10% VM growth without additional hardware"; APIS IT "30% reduction in VMware license cost" [fonte: W3042]. Venduto a
   grandi aziende (Natura, J.B. Hunt, IBM TechZone) [fonte: W3042].
3. **Angolo servito male: chi gira su KVM/Proxmox** (MSP, aziende uscite da VMware, provider di cloud privato e VPS).
   Prove dalle pagine IBM: elenco degli hypervisor senza Proxmox né KVM [fonte: W3040, W3042]; nel portale idee IBM la
   richiesta "Turbonomic support for Red Hat Virtualization (RHV), KVM and OCPV" ha la risposta dell'amministratore IBM:
   "RHV and KVM are not being considered at this time" (14/8/2024); poi è arrivato solo OpenShift Virtualization
   [fonte: W3041]. Prezzo d'ingresso "~$40K/year", "~$18.80/managed virtual server/month" (sito di terzi) [fonte: Q3072].
4. **Disponibilità a pagare dell'angolo:** più di 60.000 aziende pagano già un abbonamento Proxmox [fonte: O2073],
   120-1.100 € per socket l'anno [fonte: Q3001]; Proxmox Server Solutions ha patrimonio netto da 6,2 M€ (2023) a
   24,9 M€ (2025), cassa 9,0 M€, ricavi non pubblicati [fonte: W3001]. Per host la RAM vale 4.800-8.576 €/anno
   [calcolo W3]: recuperare il 10% come Metzler vale 480-858 €/anno per host [deduzione].
5. **Il motivo per essere scelti (non il prezzo):** Turbonomic è una piattaforma per grandi aziende che collega APM,
   ITSM e cloud [fonte: W3040]; il modo diverso è **un agente nativo per Proxmox/KVM** che misura la memoria fredda di
   ogni VM e agisce (balloon, livello NVMe) con una garanzia per VM, senza un progetto ITSM. IBM ha scritto che KVM non è
   in programma [W3041]: non è "non ci hanno pensato", è una scelta dichiarata.
6. **Cosa lo chiude:** IBM aggiunge KVM/Proxmox (oggi "not being considered" [W3041]); Proxmox mette il recupero di
   memoria nel suo prodotto (vedi O1 su Red Hat; Proxmox VE 9.3 non lo ha [O2072]).

### 2. VMware Memory Tiering (Broadcom, VCF/VVF 9)

1. **Ricavi dimostrati:** prezzo di acquisto di VMware da parte di Broadcom: **61 miliardi $** [fonte: W3030]. Il
   tiering è incluso in VVF/VCF, nessun prezzo a parte; VCF ~350 $/core/anno di listino, VVF ~135 [J1048, via K2].
2. **Cosa fa e a chi:** livello NVMe sotto l'hypervisor (schede J1, K2). Si vende dentro VCF a grandi clienti e a pochi
   provider scelti: "VMware Cloud Foundation 9 underpins a small number [of] hyperscale private cloud platforms in each
   region" [fonte: W3029].
3. **Angolo servito male: CSP europei piccoli e medi e PMI.** Prove: minimo d'acquisto da 16 a **72 core** per ordine dal
   10/4/2025, chi ha un server da 8 core paga 64 core che non usa [fonte: W3025]; nel 2024 fuori i provider sotto 3.500
   core; nel 2025 fine del "white label" [fonte: W3029]; il 26/1/2026 Broadcom non rinnova i contratti VCSP in Europa,
   "hundreds of CSPs across Europe are affected"; un CTO: negli USA "only 19 providers reportedly remain out of
   thousands" [fonte: W3028]; CISPE: rimasta "a tiny minority of hand selected partners" [fonte: W3030].
4. **Disponibilità a pagare:** questi provider pagavano VMware fino a ieri (CISPE parla di costi "+1.000%" con le nuove
   regole [fonte: W3030]); ora vanno su CloudStack, Xen/XCP-ng (WaveCom [fonte: W3028]) o Proxmox; Vates (XCP-ng) ha
   2,81 M€ di ricavi 2024 secondo Pappers, citato da terzi [fonte: W3001]. Per host la RAM vale 4.800-8.576 €/anno
   [calcolo W3].
5. **Motivo per essere scelti:** non una piattaforma da cambiare, ma un pezzo **sotto l'hypervisor che hanno appena
   scelto**, per VM e multi-tenant; VMware parte a soglia fissa (~80%) e non dà una garanzia per cliente [J1008 via K2].
6. **Cosa lo chiude:** Broadcom riapre un programma per i piccoli (CISPE lo chiede [W3030]); Proxmox o Red Hat
   aggiungono il tiering (O1).

### 3. ScaleOps (rightsizing automatico su Kubernetes)

1. **Ricavi dimostrati:** il CEO a Calcalist: "expanded from a few million dollars in sales to tens of millions"
   [fonte: V3008]; crescita "more than 450%" [fonte: V3007]. Dichiarazione dell'azienda con ordine di grandezza: passa
   la premessa 1 al limite (nessun numero esatto).
2. **Cosa fa e a chi:** "serves enterprise customers globally, particularly those operating Kubernetes-based
   infrastructure"; clienti Adobe, Wiz, DocuSign, Salesforce, Coupa [fonte: V3007]; lo swap della memoria degli agenti
   solo su EKS+Karpenter [G1001, via V2].
3. **Angolo servito male:** chi ha **VM e non Kubernetes**: provider di VPS e MSP. Il provider VPS non può
   ridimensionare la VM che ha venduto: il recupero deve essere invisibile al cliente (livello NVMe, balloon) [deduzione].
   Cast AI fuori dai grandi cloud fa solo pod, "Node autoscaling ... Managed by your cloud provider or configured
   on-premises" [fonte: V2049].
4. **Disponibilità a pagare:** vedi calcolo W3 (software 80-2.200 €/anno per host contro RAM 4.800-8.576 €/anno).
5. **Motivo:** stessa idea di ScaleOps (decide la macchina, non la persona) applicata alla VM venduta, con misura
   per VM. **Attenzione:** si sovrappone al giudizio "Proxmox/Virtualizor contro MEXT" dell'altro gruppo: qui porto
   solo il prodotto da copiare e i suoi ricavi.
6. **Cosa lo chiude:** ScaleOps esce da Kubernetes verso le VM (non annunciato nelle pagine lette).

### 4. CloudLinux (limiti per account nell'hosting condiviso) e WebPros (cPanel, Plesk, WHMCS, SolusVM)

1. **Ricavi dimostrati:** **WebPros**: venduta da Oakley a CVC nel dicembre 2019, "in a deal expected to be worth up to
   $1.5 billion" [fonte: W3009]; Oakley ha reinvestito 200 M$ [fonte: W3003]; 815.000+ licenze server attive
   [fonte: W3006]. **CloudLinux**: ricavi **non pubblicati** (CB Insights: un solo seed del 2011 [fonte: W3036]); "600,000+
   servers" (venditore) [fonte: W3024]; nel 2021 i clienti enterprise erano "roughly half of its business" [fonte: W3005].
   Ricavi impliciti CloudLinux 28,8-129,6 M$/anno come tetto [calcolo W3, deduzione: non un dato]. CloudLinux da sola
   **non passa** la premessa 1; WebPros sì.
2. **Cosa fa e a chi:** CloudLinux: "Every site gets a fixed share of resources", e ai provider promette "More sites per
   server, fewer tickets per site" [fonte: W3024]; LVE "Caps the CPU, memory, I/O and processes each hosting account can
   use" [fonte: Q3003]. Prezzo per server 4-18 $/mese [fonte: Q3003].
3. **Angolo servito male: la memoria dell'hosting condiviso.** Il limite è rigido: quando un account tocca il limite di
   memoria "the user will see 500 or 503 errors"; Namecheap dà 1-2 GB di memoria fisica per account condiviso e scrive
   "We place fewer accounts per server than that of our competitors" per non degradare il servizio [fonte: W3022].
   Cioè oggi la densità si ottiene **tagliando** (limite + errore) o **rinunciando** (meno account) [deduzione].
4. **Disponibilità a pagare:** il provider paga già 1.703-1.855 €/anno per server di software, quanto o più della RAM
   [calcolo W3]; i rincari cPanel sono annuali dal 2019 (Premier da 45 a 69,99 $) e i provider li passano ai clienti:
   IONOS, Namecheap, ScalaHosting [fonte: W3011, W3013]; ServerPoint: cPanel 2026 per 200 account 118,99 $/mese contro
   ~20 $ prima del 2019 [fonte: W3012]. Già nel 2019: "providers will just rant for a while and most of them will just
   pay" [fonte: W3008].
5. **Motivo per essere scelti:** invece di un tetto che dà errore, **memoria a livelli per account**: le pagine dei
   siti fermi vanno su NVMe, i siti attivi restano in RAM, più account per server senza 503 [deduzione, da provare].
6. **Cosa lo chiude:** CloudLinux ha il suo kernel e già lavora sulla memoria (MAx Cache: "75%-80% less CPU and memory"
   [fonte: Q3003]): può aggiungerlo da sola. Il valore per account è piccolo (RAM 0,50-0,89 €/mese per account
   [calcolo W3]). Non verificato quanta memoria dei siti condivisi è davvero fredda.

### 5. Nutanix (memory overcommit in AHV)

1. **Ricavi:** 2,85 miliardi $ nell'anno chiuso il 31/7/2026, EMEA 831 M$ [fonte: W3043, letta in parte].
2. **Cosa fa:** ballooning più swap dell'host per mettere più VM per host [fonte: W3037].
3. **Angolo servito male: la produzione.** Nutanix scrive: "we don't recommend memory overcommit to be used in
   production scenarios"; con l'alta disponibilità accesa si arriva solo a "33% (1.33x)"; lo swap dell'host è LRU
   semplice e "the performance impact can be substantial" [fonte: W3037]. Licenze per core fisici [fonte: W3038, parte].
4. **Disponibilità a pagare:** i clienti Nutanix pagano la piattaforma intera; non trovati prezzi pubblici.
5. **Motivo:** densità della memoria **sicura per la produzione** (misura per VM, garanzia), che il venditore da
   miliardi dichiara di non offrire [W3037]. Però dentro AHV un terzo non entra: è una prova che il buco esiste, non un
   mercato per noi [deduzione].
6. **Cosa lo chiude:** Nutanix migliora l'overcommit; per noi conta come argomento, non come angolo.

### 6. Sangfor (memory tiering dentro HCI)

1. **Ricavi:** 8,04 miliardi CNY nel 2025 (+6,96%), estero 599 M CNY (7,5%) [fonte: W3017]; il tiering non ha ricavi
   separati.
2-3. **Angolo servito male:** chi non usa HCI Sangfor; vendita "100% canale" (O2030); pagina ufficiale bloccata
   [W3019]. Già trattato in O2: aggiungo solo i ricavi.

### 7. Prodotti che NON passano la premessa 1 (solo per completezza)

- **AMD MEXT:** prezzo di acquisto non dichiarato ("terms of the deal were not disclosed") [M2088, M2093]. Inoltre:
  solo dentro l'ospite ("not at the hypervisor level"), CPU EPYC/Threadripper, DRAM 64 GB+, 8+ vCPU, nessuno swap,
  Secure Boot spento, Debian non nell'elenco dei sistemi (Proxmox è Debian) [fonte: M2006].
- **Cast AI:** nessun numero di ricavi, solo "rapid revenue growth" e raccolte [V2029, V3016].
- **Virtuozzo:** "over 700 solution providers across 85 countries", nessun ricavo [fonte: W3020].
- **Softaculous (Virtualizor):** bilancio indiano FY2023 con ricavi "₹1–5 Cr" [fonte: W3039]: probabilmente non è
  tutto il gruppo; non usabile.
- **Proxmox:** bilancio abbreviato, niente ricavi [fonte: W3001] (conta come prova che i clienti pagano, sopra).
- **LiteSpeed:** ricavi non trovati; interessante solo perché **fa pagare per RAM del server** (sotto 8 GB costa meno)
  [fonte: W3031].

---

## Cosa non ho potuto verificare

- Ricavi di CloudLinux, Virtuozzo, LiteSpeed, Cast AI, MEXT (nessun numero pubblico); i ricavi impliciti nel calcolo W3
  sono solo un ordine di grandezza.
- Il prezzo pagato per WebPros è "up to $1.5 billion" secondo TechRadar (che riprende Reuters); il comunicato CVC non dà
  la cifra [W3003, W3009].
- Il prezzo di Turbonomic "~$40K/year" viene da un sito di terzi [Q3072]; IBM non pubblica il listino.
- Prezzi di Imunify360 (403) e KernelCare (403, già in Q3).
- Quanta memoria è fredda negli account di hosting condiviso (nessuna misura pubblica letta).
- Se i CSP europei esclusi da VMware siano passati in maggioranza a Proxmox (solo il caso WaveCom con CloudStack/Xen
  [W3028]); quanti siano (fonte: "hundreds", non contati).
- Se IBM abbia cambiato idea su KVM dopo il 2025 (la pagina idee dice solo OpenShift Virtualization aggiunto [W3041]).

## Classifica delle coppie prodotto + angolo (dalla più forte)

1. **Turbonomic (1,5-2 G$ pagati da IBM) + Proxmox/KVM di MSP e aziende** — IBM ha scritto che KVM non è in programma
   [W3041]; il valore è memoria (BBC: 228 GB recuperati [W3042]); 60.000 aziende pagano già Proxmox [O2073].
2. **VMware Memory Tiering (Broadcom, 61 G$) + CSP europei esclusi dal VCSP nel 2026** — esclusione documentata
   [W3028, W3029, W3030], minimo 72 core [W3025]; pagavano VMware, ora sono su piattaforme senza tiering.
3. **WebPros/CloudLinux (1,5 G$) + memoria per account nell'hosting condiviso** — pagano già 1.700-1.850 €/anno di
   software per server e accettano rincari annuali [calcolo W3, W3013]; oggi la densità è tetto + errore 503 [W3022].
   Debole perché CloudLinux può farlo da sola e il valore per account è piccolo.
4. **ScaleOps (decine di M$) + VM dei provider VPS** — prodotto e ricavi chiari [V3008], ma si sovrappone al giudizio
   dell'altro gruppo.
5. **Nutanix (2,85 G$) + overcommit sicuro in produzione** — buco dichiarato [W3037] ma dentro una piattaforma chiusa.
6. **Sangfor (8 G CNY) + hosting europeo su KVM** — già in O2; aggiungo solo i ricavi [W3017].
