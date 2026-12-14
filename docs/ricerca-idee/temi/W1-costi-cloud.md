# W1: costi dei server cloud e Kubernetes. Prodotti da milioni e angoli serviti male (14/12/2026)

Ricercatore W1 (giro W). Regole: `istruzioni-giroW.md` e `istruzioni-ricercatori.md`. Nessun commit, niente scritture in
`/mnt/project-files`. Etichette: [fonte: ID r.N] = letto sulla pagina; "numero del venditore" = non verificabile;
[deduzione] = ragionamento mio; [ipotesi Claude] = numero scelto da me.

**Revisione:** questo file non è passato da gstack `review` né dal revisore esterno (sono un sotto-agente). Va fatto
dalla sessione principale.

## Pagine

**Nuove, lette per intero (25):** W1001-prosperops-siliconhills, W1002-prosperops-hig, W1004-zesty-tc-75m,
W1005-flexera-prosperops-pr, W1006-nops-tc-30m, W1007-vantage-fortune-deck, W1009-castai-unicorn-pr (menu e modulo
paesi scorsi), W1010-kubecost-ibm-tc (stesso articolo di V3014, scaricato per errore: doppione), W1012-granulate-calcalist-chiusura,
W1016-granulate-awsmp, W1018-turbonomic-ibm-yahoo, W1019-turbonomic-ibm-tc, W1020-spot-terms-flexera,
W1021-flexera-spot-page, W1022-turbonomic-integrations, W1023-turbonomic-idea-814, W1024-turbonomic-openshift-vm,
W1025-proxmox92-loadbalancer, W1027-proxmox-comparison, W1028-azul-alternativa-granulate, W1031-azul-prime-pricing,
W1032-azul-prime-awsmp, W1034-ovh-fy26-itbrief, W1035-pepperdata-cloudera, W1036-pepperdata-awsmp.

**Letta in parte (1):** W1008-netapp-10k-2025 (bilancio di 6.533 righe: lette le parti sul segmento Public Cloud,
r.1960-2060, e sulla vendita di Spot, r.3420-3450, più i rischi r.915-930).

**Bloccate (10):** W1003 Globes su Cast AI (403), W1011 Globes su Granulate (403; stesso fatto in W1012), W1013 e
W1014 copie d'archivio di granulate.io (web.archive.org non raggiungibile dal proxy), W1015 e W1017 granulate.io (403),
W1026 GitHub ProxLB (403), W1029 e W1030 PDF Intel su Granulate (403), W1033 dutchitchannel su OVH (403; stesso fatto in W1034).

**Fonti vecchie rilette (per i fatti chiave usati qui):** V3008 (ScaleOps, intera), V3015 (CloudZero, intera), B012
(ScaleOps Sacra, intera), G3056 (vuota: solo pagina di login), D042 e D043 e V4004 (Java di ScaleOps e StormForge, intere),
A027 (Azul, intera: nessun numero di ricavi), D038 (OVH Savings Plan: la sezione r.1385-1574; il resto è menu),
G3008 (intera), G3028 (r.60-130), G3029 (sezione prezzi), G1023 (r.120-150), G1024 (r.30-90).

**Totale:** 25 nuove intere + 1 in parte; 10 bloccate; 13 vecchie rilette. WebSearch usate: 19 su 40.

**Calcoli:** `calcoli/W1_calcoli.py` → `W1_calcoli.out`; rifatti in `calcoli/W1_calcoli.awk` → `W1_calcoli_awk.out`
(stessi risultati; l'awk parte dalle ore annue e dal prodotto dei fattori, non dai prezzi mensili).

**Cosa vendiamo e a chi (riga obbligatoria prima dei numeri):** software che abbassa la bolletta di calcolo (CPU, RAM,
impegni di sconto) di aziende che pagano server cloud o in casa, pagato con pilot a prezzo fisso e poi una quota del
risparmio verificato. Ogni numero fuori da questa riga non conta.

---

## Premessa 1: chi ha ricavi dimostrati

| Prodotto | Numero | Tipo | Data, chi lo dice | Fonte | Passa? |
|---|---|---|---|---|---|
| **ScaleOps** | "from a few million dollars in sales to tens of millions" | ricavi dichiarati (senza cifra precisa) | CEO a Calcalist, 30/3/2026 | V3008 r.80 | **Sì** (debole: "decine di milioni") |
| **Spot** (NetApp → Flexera) | 70 M$ in contanti subito + fino a 49 M$ legati ai risultati 2025 (20 M$ iscritti) | prezzo di acquisto pagato, nel bilancio del venditore | NetApp 10-K FY2025 | W1008 r.3427-3434 | **Sì** |
| **Granulate** (Intel; chiusa) | 650 M$ | prezzo di acquisto (marzo 2022) | Calcalist, 29/10/2024 | W1012 r.71 | **Sì**, ma il prodotto è chiuso (supporto fino al primo trimestre 2025) [W1012 r.75] |
| **Turbonomic** (IBM) | 1,5-2 G$; "41% revenue growth" FY2021 | prezzo di acquisto (fonti anonime Reuters) | Reuters via Yahoo, TechCrunch, 29/4/2021 | W1018 r.306, r.313; W1019 | **Sì** (con riserva: prezzo da fonti anonime) |
| **Zesty** | "annual run rate in the 'tens of millions'" | ricavi dichiarati | CEO a TechCrunch, 13/9/2022 (dato vecchio) | W1004 r.101 | **Sì** (debole: dato del 2022) |
| ProsperOps (Flexera) | ARR "more than six-fold", EBITDA "more than nine-fold"; 6 G$ di spesa gestita | crescite senza cifra | H.I.G., 6/1/2026 | W1002 r.42; W1005 r.191 | **No**: nessuna cifra, prezzo "not disclosed" [W1001] |
| Cast AI | valutazione oltre 1 G$, oltre 2.100 clienti | solo valutazione e raccolte | comunicato 12/1/2026 | W1009 r.116; V3016 | **No** |
| Kubecost (IBM) | prezzo "did not disclose"; aveva raccolto 25 M$ + 5,5 M$ | solo raccolte | TechCrunch 17/9/2024 | W1010 r.92; V3014 | **No** |
| nOps | 30 M$ di serie A (totale 40,5 M$); "wouldn't say where nOps stands in terms of revenue" | solo raccolte | TechCrunch 27/8/2024 | W1006 r.83, r.92 | **No** |
| Vantage | ricavi "nearly 10x'd" nel 2022, 21 M$ di serie A | crescita senza cifra | Fortune 8/3/2023 | W1007 r.54 | **No** (ed è visibilità, non risparmio) |
| CloudZero | 42 M$ di ARR | **stima di Sacra**, non dichiarata | Sacra 30/3/2026 | V3015 r.52 | **No** (stima; ed è visibilità) |
| PerfectScale (DoiT), StormForge (CloudBolt), Densify/Kubex | prezzi di acquisto non trovati | — | — | V3044, G3056 (vuota), V2038 | **No** (non trovato, non escluso) |

Nota di correzione per il giro V: in V3 la riga "nOps 25%, minimo 7.000 $ di EC2" mescola due cose. La pagina G3028
attribuisce a **Zesty** sia il modello d'ingresso al 25% del risparmio [G3028 r.77] sia il minimo di 7.000 $ al mese di
EC2 on-demand [G3028 r.85] (lo scrive nOps, un concorrente, citando la documentazione di Zesty).

---

## Schede per prodotto (solo chi passa la premessa 1)

### 1. ScaleOps, angolo: la JVM fuori da Kubernetes (VM e server fisici: Hadoop/HDFS, Kafka, Spark su YARN, Elasticsearch)

1. **Ricavi:** "tens of millions" di vendite, CEO, 30/3/2026 [V3008 r.80].
2. **Cosa fa e a chi:** rightsizing automatico di CPU, memoria, repliche, nodi, spot e GPU nei cluster Kubernetes;
   dal 26/11/2025 gestisce anche heap e memoria della JVM [D042]. Vende a team di piattaforma con Kubernetes; canone
   AWS Marketplace 4.167 $/mese più 9 $ per unità [G1023 r.127-130].
3. **Angolo servito male:** aziende con molte JVM **su VM o server fisici, non in Kubernetes** (Hadoop/HDFS con NameNode,
   Kafka, Spark su YARN, Cassandra, Elasticsearch). Prova dalle pagine:
   - ScaleOps: "Self-hosted by design, deployable anywhere you run Kubernetes" [D042 r.37]; "runs on any Kubernetes
     platform" [G1024 r.83]. La funzione Java è presentata come "JVM Resource Management on Kubernetes" [D042].
   - StormForge, l'altro che fa la JVM: "rightsizing ... cuts Kubernetes costs" [D043 r.128]; comunicato "Kubernetes
     workload rightsizing" [V4004]. Solo Kubernetes.
   - **Granulate**, l'unico prodotto da milioni che faceva ottimizzazione a runtime anche fuori da Kubernetes (Java,
     Scala, Python, Go; Spark, MapReduce, Kafka, YARN; "cloud and on-prem") [W1016 r.55], **è chiuso**: Intel ha
     fermato la linea e dato supporto "until the first quarter of 2025" [W1012 r.75]. Azul ne cerca i clienti
     ("Finding an Alternative to Intel Granulate") [W1028].
4. **Disponibilità a pagare (prezzi pubblici di prodotti che questi clienti comprano già):**
   - Granulate: 8.640 $/mese fino a 1.000 vCPU, 432.000 $/mese fino a 50.000 vCPU = **8,64 $/vCPU/mese** [W1016 r.93;
     `W1_calcoli.out`]. Il listino è ancora visibile su AWS anche se il prodotto è chiuso (non so se si possa comprare).
   - Azul Prime (sostituisce la JVM): 0,075 $/ora su t2.medium (2 vCPU) [W1032 r.106] = **27,38 $/vCPU/mese**
     [deduzione + calcolo]; prezzo annuo "per vCore" su richiesta [W1031 r.12]. Azul dichiara bollette "-20%" (numero del venditore) [W1028].
   - Pepperdata (Spark/YARN anche su Cloudera "on premises") [W1035 r.231]: 0,02 $/vCPU/ora [W1036 r.108] = **14,60
     $/vCPU/mese**; clienti dichiarati Citibank, RBC, Autodesk [W1036].
   - Esempio [ipotesi Claude: cluster di 100 nodi × 32 vCPU]: 332 k$/anno con il listino Granulate, 561 k$ Pepperdata,
     1.051 k$ Azul [`W1_calcoli.out`, rifatto in awk].
   - Confronto: il rightsizing Kubernetes costa 1 $/vCPU/mese (Kubex [V2016]): chi ottimizza la JVM viene pagato 8-27
     volte di più per vCPU [calcolo].
5. **Il motivo per essere scelti (non il prezzo):** lavorare **dove gira già la JVM** (VM, server fisici, YARN),
   cambiando solo heap, GC e memoria della VM, **senza spostare le app in Kubernetes** (ScaleOps, StormForge) e **senza
   cambiare la JVM** (Azul Prime cambia il runtime; Granulate "ran only on Intel" [W1028 r.258]). È vicino alla
   vecchia idea Java (JVM con oggetti caldi e freddi, traguardo sul NameNode): il NameNode è una JVM con heap grande
   fuori da Kubernetes [deduzione]. Attenzione: secondo `CLAUDE.md` aggiornato l'idea attiva oggi è quella degli agenti
   (`fenvixd`), non più Java; il legame tecnico con la vecchia idea non è stato controllato in questo giro.
6. **Cosa lo chiude:** ScaleOps o StormForge che annunciano un agente per VM; Azul che aggiunge il tuning di heap su
   JVM non Azul; Pepperdata che fa già abbastanza su YARN (lavora sullo scheduler, non sulla heap [W1035]). Nessun annuncio
   del genere trovato nelle pagine lette. Rischio vero: **quanti** cluster JVM grandi restano fuori da Kubernetes e sono
   disposti a far toccare la heap in produzione: non trovato.

### 2. Granulate (Intel, chiusa), angolo: i suoi clienti rimasti senza prodotto

1. **Ricavi:** prezzo di acquisto 650 M$ (2022) [W1012 r.71]; aveva raccolto 45 M$ [W1012].
2. **Cosa faceva:** ottimizzazione continua a runtime "no code changes", fino a "-45%" (numero del venditore), per Python,
   Java, Scala, Go, Spark, MapReduce, Kafka, Kubernetes e YARN, in cloud e in casa [W1016 r.55 e seguenti].
3. **Angolo servito male:** chi lo usava. Intel ha chiuso tutta la linea ("discontinue the Intel Tiber App-Level
   Optimization product line"), oltre 100 persone licenziate, nessun compratore trovato [W1012 r.69-75]. Nomi dei clienti:
   non trovati (le pagine di casi Intel e granulate.io erano bloccate: W1015, W1017, W1029, W1030).
4. **Disponibilità a pagare:** il listino stesso (8,64 $/vCPU/mese [W1016 r.93]) e il fatto che Azul li corteggia
   [W1028].
5. **Il motivo per essere scelti:** come la scheda 1 (stesso angolo visto dal lato dei clienti orfani); più agnostico
   sull'hardware (Granulate solo Intel [W1028 r.258]).
6. **Cosa lo chiude:** che i clienti siano già passati ad Azul o a Pepperdata (dopo quasi due anni è probabile per i più
   attivi) [deduzione]; non verificabile senza parlarci.
   **Nota:** è la stessa coppia della scheda 1 vista dal lato dei clienti; in classifica le tengo insieme.

### 3. Spot (Flexera), angolo: gestione degli impegni di sconto sui cloud europei (OVHcloud Savings Plan)

1. **Ricavi:** prezzo pagato 70-119 M$ [W1008 r.3427-3434; `W1_calcoli.out`].
2. **Cosa fa e a chi:** Ocean/Elastigroup (nodi e spot, pagati per "vCPU Hours or Savings"), Eco (impegni, pagato su
   "Savings"), Ocean for Apache Spark, CloudCheckr [W1020 r.18-22]. Eco gestisce RI, Savings Plan e CUD solo di **AWS,
   Azure e Google Cloud** [W1020 r.171-174].
3. **Angolo servito male:** aziende che comprano **Savings Plan di OVHcloud** sui nodi Public Cloud e Kubernetes
   gestito. Prova:
   - Spot Eco: solo AWS, Azure, GCP [W1020 r.171-174]; ProsperOps: "AWS, Google Cloud Platform, and Microsoft Azure"
     [W1002 r.40]; Zesty: "AWS commitment optimization", "Azure commitment optimization" [G3008 r.26-28]; nOps "serves AWS
     customers exclusively" [W1006 r.81]. Nessuno nomina OVH.
   - OVH vende Savings Plan da 12 o 36 mesi, -15% o -30%, su istanze B3, C3, R3 e sui nodi Kubernetes gestiti [D038
     r.1457-1466]; **non si possono cambiare né cancellare** ("Only your Savings Plan name can be changed"; "you can't
     stop or cancel a Savings Plan") e valgono per un solo progetto [D038 r.1505-1513]. Il rischio di restare legati è
     quindi più alto che su AWS, ed è proprio il rischio che ProsperOps e Zesty dicono di gestire ("lower Commitment
     Lock-In Risk" [W1002]; "micro-commitments ... minimizing lock-in risk" [G3029]).
4. **Disponibilità a pagare:**
   - Spesa: OVHcloud Public Cloud 255,1 M€ nel FY2026, +18,9% [W1034 r.24].
   - Quota pagata per gestire gli impegni sui cloud USA: Zesty 25% del risparmio come modello d'ingresso [G3028 r.77];
     ProsperOps 30-35% secondo un concorrente [G3055]; Spot Eco "Savings" [W1020].
   - Tetto delle commissioni per **tutti** i venditori sugli impegni OVH: **1,5-12,9 M€ l'anno** [`W1_calcoli.out`;
     ipotesi Claude: quota di calcolo 40-70% dei ricavi Public Cloud, parte stabile 50-80%; sconto 15-30% da D038;
     quota 20-30%]. Piccolo.
   - Nessuna prova che un cliente OVH paghi oggi qualcuno per questo: **non trovato**.
5. **Il motivo per essere scelti (non il prezzo):** su OVH il Savings Plan non si rivende né si modifica, quindi
   l'unico modo di ridurre il rischio è **comprare a scaglioni piccoli da 12 mesi, uno per progetto, legati al minimo
   storico dei nodi del cluster** (il metodo "a scala" degli specialisti AWS portato su un cloud dove non c'è) [deduzione].
6. **Cosa lo chiude:** OVH che aggiunge raccomandazioni automatiche o rende i piani modificabili (la pagina dice "More
   Public Cloud products will be eligible soon" [D038], quindi si muove); mercato troppo piccolo (tetto 1,5-12,9 M€ per
   tutti). [deduzione] È un'aggiunta a un prodotto, non un prodotto.

### 4. Turbonomic (IBM), angolo: VM su KVM e Proxmox (uscite da VMware)

1. **Ricavi:** prezzo 1,5-2 G$ (Reuters, fonti anonime) e "41% revenue growth" FY2021 [W1018 r.306, r.313].
2. **Cosa fa e a chi:** dimensiona e sposta VM e container in modo automatico per grandi aziende; hypervisor supportati
   vCenter, Hyper-V, Nutanix AHV, PowerVM, Red Hat OpenStack [W1022 r.100-111]; dal 2025 anche le VM su OpenShift
   Virtualization [W1024; W1023 commento dell'11/6/2025].
3. **Angolo servito male:** aziende passate da VMware a **Proxmox o KVM semplice**. Prova: nel portale idee di IBM,
   un amministratore scrive "RHV and KVM are not being considered at this time" (14/8/2024) [W1023 r.84]; Proxmox non è
   nella lista [W1022].
4. **Disponibilità a pagare:** prezzi pubblici di Turbonomic non trovati. La spesa che i clienti VMware lasciano è
   citata solo da un fornitore di hosting ("renewal quotes up 800-1500%", fonte terza non letta) [W1025 r.83-86]: non
   la uso come prova. **Non dimostrata.**
5. **Il motivo per essere scelti:** dimensionare le VM dall'interno di Proxmox senza piattaforma IBM [deduzione].
6. **Cosa lo chiude (già in parte chiuso):** Proxmox VE 9.2 (21/5/2026) ha il bilanciamento automatico delle VM tra i
   nodi, cioè l'equivalente di DRS, gratis [W1025 r.81-91]; ProxLB open source esisteva già (pagina bloccata, W1026).
   Resta scoperto solo il ridimensionamento della singola VM, e per questo non ho prova di soldi. Si collega alla linea
   "memoria a livelli KVM" dei giri J-R (registro), che ha già i suoi prezzi.

### 5. Zesty, angolo: sotto la soglia minima e fuori da AWS

1. **Ricavi:** "tens of millions" di run rate nel 2022 [W1004 r.101]; oltre 300 clienti [W1004 r.89].
2. **Cosa fa:** Kubernetes (Kompass), dischi, impegni AWS e Azure [G3008]; piattaforma 5.000 $/mese su AWS Marketplace
   [G3029 r.107].
3. **Angolo servito male:** chi spende meno di 7.000 $/mese di EC2 on-demand (soglia minima, letta da nOps che cita
   Zesty [G3028 r.85]) e chi non è su AWS/Azure. Il primo è un angolo di **taglia**, quindi di prezzo: non vale come motivo
   secondo la premessa 4. Il secondo coincide con la scheda 3.
4-6. Non approfondito: assorbito dalle schede 3 e 1.

### Prodotti che non passano la premessa 1 (scritti per completezza)

- **Cast AI:** oltre 1 G$ di valutazione, nessun ricavo con numero [W1009 r.116]. Angolo già noto dal giro V: nodi e spot
  solo su "AWS, GCP, Azure and Oracle Cloud" [W1009 r.40], fuori solo rightsizing [V2049]. Non rifatto.
- **ProsperOps:** ARR ×6 ed EBITDA ×9 senza cifra; il compratore non dice il prezzo [W1002 r.42; W1001]. Solo AWS, Azure,
  GCP [W1002 r.40]: stesso angolo della scheda 3.
- **Kubecost, nOps, Vantage, CloudZero, PerfectScale, StormForge, Densify/Kubex:** solo raccolte, crescite senza cifra o
  stime di terzi (tabella sopra). nOps è "AWS exclusively" [W1006 r.81]; StormForge è solo Kubernetes [D043].

---

## Cosa non ho potuto verificare

- **Ricavi veri** di Cast AI, ProsperOps, Kubecost, nOps, PerfectScale, StormForge, Kubex: nessun numero trovato (Globes su
  Cast AI bloccata, W1003). "Tens of millions" di ScaleOps e Zesty sono frasi dei CEO, non bilanci; quello di Zesty è del 2022.
- **Prezzo di Turbonomic:** solo fonti anonime riportate da Reuters [W1018].
- **Clienti di Granulate** e dove sono andati: pagine bloccate (W1015, W1017, W1029, W1030) e web.archive.org non
  raggiungibile (W1013, W1014). Se il listino Granulate su AWS [W1016] sia ancora acquistabile: non verificato. Parte
  della scheda AWS è un riassunto "AI generated" di Amazon che mescola funzioni di prodotti simili (Pepperdata, EKS):
  uso solo prezzo, linguaggi e piattaforme scritti dal venditore.
- **Quanti cluster JVM grandi girano fuori da Kubernetes** e quanto spendono: nessun dato pubblico trovato in questo
  giro. Il prezzo Azul per vCPU è una mia deduzione dal prezzo di una sola taglia AMI [W1032].
- **Quota di calcolo e parte stabile** dei ricavi Public Cloud di OVH: ipotesi mie (`W1_calcoli.py`). Nessuna prova
  che un cliente OVH paghi qualcuno per gestire i Savings Plan.
- **Disponibilità a pagare per il ridimensionamento delle VM su Proxmox/KVM:** non trovata.
- Il legame tecnico tra la scheda 1 e la vecchia idea Java (JVM con oggetti caldi/freddi sul NameNode): non controllato in questo giro (fuori tema W1).

## Classifica delle coppie prodotto + angolo (dalla più forte)

1. **ScaleOps (+ Granulate chiusa) → JVM fuori da Kubernetes (VM, server fisici, Hadoop/Kafka/Spark su YARN).** Soldi
   dimostrati sopra e sotto (ScaleOps decine di milioni [V3008 r.80], Granulate comprata a 650 M$ [W1012 r.71]); le
   pagine dei due leader Java dicono "solo Kubernetes" [D042 r.37, D043 r.128]; l'unico che lo faceva fuori è chiuso
   [W1012 r.75]; listini pubblici 8,6-27 $/vCPU/mese [W1016, W1036, W1032]; modo diverso: non spostare le app e non
   cambiare la JVM. Manca: quanti clienti e quanto spendono.
2. **Spot Eco (e Zesty, ProsperOps) → impegni di sconto su OVHcloud.** Angolo provato dalle pagine (solo AWS/Azure/GCP
   [W1020 r.171-174, W1002 r.40, G3008]) e piani OVH non modificabili [D038 r.1505-1513]; soldi del cloud provati (255 M€
   [W1034 r.24]), ma il tetto delle commissioni è piccolo (1,5-12,9 M€ per tutti) e nessuno paga oggi per questo.
3. **Turbonomic → VM su Proxmox/KVM.** Angolo provato (IBM: "KVM ... not being considered" [W1023 r.84]), soldi del
   prodotto provati [W1018], ma Proxmox 9.2 dà gratis il bilanciamento [W1025] e la disponibilità a pagare non è provata.
4. **Zesty → sotto i 7.000 $/mese di EC2.** Angolo di taglia (cioè di prezzo): non vale come motivo.
