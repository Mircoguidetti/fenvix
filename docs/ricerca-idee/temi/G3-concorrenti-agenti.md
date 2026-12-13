# G3 — Chi vende (o regala) risparmio sul calcolo di agenti e sandbox, oltre a ScaleOps

Ricercatore G3, 13/12/2026. Prefisso ID: G3. Nessun commit (lo fa la sessione principale).

## Pagine

- **Lette per intero (49):** G3001, G3002, G3003, G3004, G3005, G3006, G3007, G3008, G3009, G3011, G3012, G3013,
  G3014, G3015, G3018, G3019, G3020, G3021, G3022, G3023, G3024, G3025, G3026, G3027, G3028, G3029, G3031, G3033,
  G3034, G3036, G3037, G3038, G3039, G3040, G3041, G3042, G3043, G3044, G3045, G3046, G3047, G3048, G3049, G3050,
  G3051, G3052, G3053, G3054, G3055.
- **Totale scaricate:** 56. **Bloccate (7):**
  - G3010 itnext "costo di far dormire un agente" (403). Lo stesso tema (costo dell'agente fermo) l'ho preso da G3004, G3021, G3046.
  - G3016 The New Stack, runtime per agenti (403). Non sostituita: era contesto.
  - G3017 towardsai su Google ACE (403). Stessi fatti nella fonte primaria Google G3018.
  - G3030 pagina Blaxel di confronto prezzi (404). Prezzi/standby trovati in G3021.
  - G3032 note di versione GitHub e2b-dev/infra (403; anche `gh api` rifiutato: "GitHub access to this repository is not enabled"; non ho aggiunto il repo senza autorizzazione). Fatti E2B sulla memoria presi da G3033 (changelog pubblico) e G3040 (articolo che cita il codice E2B).
  - G3035 The New Stack su Nitro Sandboxes (403). Stessi fatti nella fonte primaria AWS G3034.
  - G3056 Sacra su CloudBolt/StormForge: pagina di login (154 parole). Non sostituita.
- G3038: il primo download era compresso (gzip illeggibile); riscaricata con `curl --compressed`, intestazione annotata.
- **Budget ricerche esaurito:** a metà lavoro il limite di WebSearch (200) è finito. Le ultime pagine le ho scaricate da URL già noti, senza nuove ricerche.

**Cosa vendiamo e a chi (riga obbligatoria prima di prezzi e numeri):** un software che riduce la RAM/CPU occupata da
agenti e sandbox ferme, venduto a chi paga i server su cui girano (piattaforme di sandbox, aziende con Kubernetes
proprio). I numeri sotto sono prezzi e dichiarazioni dei venditori, non stime di mercato.

---

## 1. Mappa: chi fa cosa per agenti/sandbox ferme

Legenda metodo: P = pausa/snapshot (memoria+disco su storage, RAM liberata); S = swap; R = recupero memoria dentro la VM
(balloon/virtio-mem/free page reporting); D = dedup/condivisione pagine; C = compressione; M = migrazione live;
RS = rightsizing di request/limit; N = nodi/spot/consolidamento.

| Chi | Metodo per agenti fermi | Dove gira | Modello di prezzo | Clienti dichiarati |
|---|---|---|---|---|
| **ScaleOps** (riferimento) | S + abbassa la request di memoria, impara il ciclo idle/burst | EKS con Karpenter per lo swap; self-hosted Helm | non pubblico | non nominati in G3044 |
| **Google GKE Agent Sandbox / Agent Substrate** | P (pod snapshot, solo gVisor), warm pool, buffer di VM sospese; Substrate open source | GKE (Substrate: Kubernetes) | gratis (paghi GKE) | Langchain, Lovable, SeaVerse |
| **Google Agent Compute Engine (ACE)** | P su segnale "nessun comando in corso" + D (DAX+CoW) + R + C | solo Google, "preview nei prossimi mesi" | non pubblico | uso interno: Gemini, Antigravity |
| **kubernetes-sigs/agent-sandbox** | P (Python), warm pool; D "Exploring" | ogni Kubernetes | open source gratis | — |
| **Kubernetes node swap / ricetta GKE Local SSD** | S generico (memory pressure) | Kubernetes ≥1.34 | gratis | — |
| **AWS EKS + Nitro Sandboxes** | suspend = cancella il pod; nessun recupero RAM | EKS ≥1.36 | Nitro "no additional charge" | — |
| **AWS AgentCore Runtime v2** | R: "Idle memory is reclaimed ... after 120 seconds", CPU a zero in I/O wait | solo AWS | a consumo; "Instances" = EC2 + 12% | — |
| **Azure Container Apps Sandboxes** | P automatico dopo inattività (memoria o disco) | solo Azure | per core-s e GiB-s solo quando gira | Templafy, KPMG, Cognite, Microsoft Foundry |
| **Cloudflare Sandbox/Containers** | sleep dopo timeout; snapshot in beta | solo Cloudflare | CPU attiva; memoria = provisioned | Figma |
| **E2B** | P (pausa full/filesystem), R (memory_shrink, hinting) nel runtime open source | cloud E2B, BYOC, self-hosted | a consumo | (G3019: "~metà Fortune 500", dichiarato) |
| **Baseten Sandboxes (ex Blaxel)** | P "perpetual standby" dopo 15 s senza rete | cloud loro | zero calcolo in standby, storage pagato | Build0 (−80%, dichiarato) |
| **Modal** | memory snapshot (non su arm64); fattura max(request, uso) | cloud Modal | a consumo, CPU/memoria attive | — |
| **Daytona** | non trovato nelle pagine lette | cloud Daytona, BYOC enterprise | per vCPU-h e GiB-h | — |
| **Koyeb (→ Mistral AI)** | P "Light Sleep", rilevamento inattività con eBPF | cloud Koyeb | a consumo | — |
| **Unikraft** | P (snapshot compressi e differenziali), scale-to-zero trasparente | cloud Unikraft | non letto | — |
| **Cast AI** | M (CRIU) per consolidare nodi, RS, N; MCP per dati di costo | K8s con nodi gestiti da Cast AI | per CPU (Marketplace) o quota del risparmio (blog) | "2100+ companies" |
| **PerfectScale (DoiT)** | RS | K8s | add-on DoiT | Fiverr |
| **StormForge (CloudBolt)** | RS con ML | K8s | prova gratis, PAYG su AWS Marketplace | Acquia, Custom Ink, US Bank |
| **Zesty Kompass** | N (HiberScale: nodi ibernati), RS, spot, dischi | AWS (e Azure per impegni) | % del risparmio / base + per vCPU | WalkMe |
| **Kubecost (IBM)** | visibilità + raccomandazioni, request sizing | K8s | gratis fino a 250 core | — |
| **Spot Ocean (Flexera)** | N (spot, bin-packing) | AWS/Azure/GCP | per vCPU-ora + dimensione "savings" | recensioni |
| **Karpenter** | N (consolidamento nodi) | K8s (AWS) | open source gratis | — |

Sotto, i fatti uno per uno con le frasi originali.

---

## 2. Fatti per concorrente

### 2.1 ScaleOps (per confronto, pagina riletta per intero)
- Swap della memoria degli agenti fermi e abbassamento della request: "Whenever a workload goes idle, ScaleOps moves the memory pages it isn't using to swap on the same node, which frees the RAM. ScaleOps then lowers the workload's memory request to match its active memory." [fonte: G3044]
- Requisiti: "Swapping idle memory, like Agentic Reliability, needs eBPF enabled for ScaleOps, and it starts on Amazon EKS." e nelle FAQ "Swapping idle memory starts on Amazon EKS with Karpenter." [fonte: G3044]. "Idle agents, sandboxes and tools stay up and ready" [fonte: G3044]: non congela.
- La loro critica allo swap gratuito di Kubernetes: "Node swap, stable in Kubernetes since 1.34, reacts to memory pressure without knowing which workload is idle ... It also never lowers a resource request, so the scheduler fits no more pods than before." [fonte: G3044]
- [deduzione] La differenza venduta da ScaleOps rispetto allo swap gratuito è *sapere chi è fermo* e *abbassare la request*. Lo swap in sé è gratis.

### 2.2 Google: GKE Agent Sandbox, Agent Substrate, pod snapshot (gratis)
- Il caso agenti: agenti "mostly idle except for brief bursts"; Agent Sandbox "supports scaling these idle environments to zero" [fonte: G3002].
- Il blog del 30/07/2026: "By combining GKE Agent Sandbox with GKE's suspend and resume capabilities, you can freeze idle agents to oversubscribe fixed compute capacity. For agents with intermittent activity, this can enable up to 3.5x greater agent density and cost reductions of up to 75% per agent." [fonte: G3004]. Su n2-standard-48: Kata 61 agenti, gVisor 88, warm pool 133, oversubscription 274 [fonte: G3004] (numeri del venditore).
- Limite tecnico: "Pod snapshots require gVisor and don't work with microVM sandboxes." e niente macchine E2 [fonte: G3006].
- Snapshot da agent-sandbox: "Snapshot/suspend/resume support is Python-only for now" [fonte: G3003].
- Substrate: "moves agents onto and off of ready compute capacity (running in Kubernetes, of course) in real-time" ed è "a new open source project" [fonte: G3005]. Warm pool + "standby capacity buffers (suspended VMs)" [fonte: G3005]. Clienti nominati: Langchain, Lovable [fonte: G3005]; SeaVerse "cut our infrastructure costs by up to 60%" [fonte: G3011].
- Ricetta gratuita di swap su Local SSD (open source, agent-sandbox): runc da 120 a 200 pod per nodo c4-standard-8 (+66%), gVisor 160 (+100%), Kata "50 pods/node with swap under kata-clh, 20 pods/node under kata-qemu" [fonte: G3041]. Blog Kubernetes 05/10/2026: "Headless Chrome (Kata) 40 Concurrent Pods 50 Concurrent Pods +25%", "Python Sandbox (gVisor) 80 ... 240 Concurrent Pods +200%" [fonte: G3042].
- [deduzione] Google regala sia la pausa sia lo swap, e pubblica i benchmark. Su microVM (Kata) lo swap rende poco (+25%) e il pod snapshot non funziona.

### 2.3 Google Agent Compute Engine (ACE) — il più vicino al "metodo che nessuno vende"
- Segnale applicativo, non comportamento: "the sandbox signals that no active commands or background tasks are in flight. The host immediately transitions that sandbox from active to idle via a fast checkpoint-and-restore model" [fonte: G3018].
- Dedup + recupero + compressione: "every microVM on the host shares the exact same physical RAM pages for the base OS, libraries, and binaries. Physical memory is allocated only for the small delta of private pages that each agent actually modifies, and active memory reclaim and compression continuously return freed pages back to the host pool." [fonte: G3018]
- Stato: "Agent Compute Engine is targeted for preview in the coming months." [fonte: G3018]. Solo su Google.

### 2.4 AWS: EKS + Nitro Sandboxes, AgentCore Runtime
- Sull'EKS, sospendere = spegnere: "Suspend terminates the pod. It does not pause it." [fonte: G3007]; memoria e processi persi.
- Nitro Sandboxes: "at no additional charge" [fonte: G3034]. Isolamento della memoria: "The hypervisor removes the parent's access to the sandbox's memory and CPU register state." [fonte: G3034]. Eccezione: "'Direct Mode' switch which disables attestation, but allows the parent to retain access to sandbox memory" [fonte: G3034]. Su EKS il kubelet vede un pod normale (runtimeClass isolated-sandbox) [fonte: G3043].
- [deduzione] Con Nitro Sandboxes (non Direct Mode) un agente sul nodo, come quello di ScaleOps, non può leggere né mettere in swap la memoria dell'agente: deve farlo il sistema dentro la sandbox. Una prova richiede un cluster EKS con Nitro Sandboxes (a pagamento): non fatta, serve il sì di Mirko.
- AgentCore v2: "Idle memory is reclaimed automatically in Runtime v2 after 120 seconds" [fonte: G3045]; prezzo arm $0.1276/vCPU-h e $0.0169/GB-h a consumo [fonte: G3045]. Modalità Instances: "Runtime instances bill the underlying EC2 instance for the session duration plus a 12% management fee." [fonte: G3045]
- [deduzione] AWS fa già "recupero della RAM ferma" ma solo dentro il proprio servizio, e lo fa pagare come parte del prezzo, non come prodotto separato.

### 2.5 Azure Container Apps Sandboxes
- "Scale to zero : You pay no CPU or memory fees when sandboxes are stopped." [fonte: G3036]. Sospensione automatica dopo inattività, modalità memoria o disco [fonte: G3036, G3037]; ripresa sotto 1 s [fonte: G3037].
- GA 23/09/2026: prezzo per core-secondo e GiB-secondo mentre gira, storage per gli snapshot; clienti Templafy, KPMG, Cognite, Department for Education South Australia, Microsoft Foundry hosted agents [fonte: G3038].

### 2.6 Cloudflare
- GA aprile 2026 con "active CPU pricing, which charges only for used cycles" [fonte: G3019]; cliente Figma [fonte: G3019].
- Memoria pagata come riservata: "Memory and disk usage are based on the provisioned resources for the instance type you select, while CPU usage is based on active usage only." [fonte: G3052]. Charges "stop after the container instance goes to sleep" [fonte: G3052]. "Snapshots are available at no charge during the public beta." [fonte: G3052]. Il Sandbox SDK eredita i prezzi Containers [fonte: G3051].

### 2.7 Piattaforme di sandbox (E2B, Baseten/Blaxel, Modal, Daytona, Koyeb, Unikraft)
- **E2B:** pausa "full" o "filesystem" (12/10/2026), conservazione dei paused fino a 100 anni (30/11/2026), fork, E2B Embed self-hosted, `MAX_SANDBOXES_PER_NODE` [fonte: G3033]. Codice open source: "MemTotal falls one for one with the memory unplugged" (memory_shrink.go) [fonte: G3040]. Il changelog pubblico non ha voci da gennaio a giugno 2026 [fonte: G3033].
- **Baseten Sandboxes (ex Blaxel):** "Sub-25ms resume from perpetual standby. Zero compute charges while idle. MicroVM isolation. Build0 cut sandbox costs by 80% on Blaxel." [fonte: G3021]
- **Modal:** "You'll be charged based on whichever is higher: the amount you request or the amount you actually use." [fonte: G3046]. Dato utile: "In a 31-hour sample of 39,220 Sandboxes, fixed capacity sized to each Sandbox's observed peak needed 14.3x the CPU-hours and 4.4x the RAM-hours actually used." [fonte: G3046] (dato del venditore). Sandbox: CPU $0.00003942/core/s, memoria $0.00000667/GiB/s [fonte: G3046]. Memory snapshot non su arm64 [fonte: G3047].
- **Daytona:** solo listino: "vCPU $0.0504/h", "Memory GiB $0.0162/h", BYOC per enterprise [fonte: G3048]. La pagina non dice se la memoria è riservata o usata.
- **Koyeb:** Light Sleep con snapshot e eBPF che conta i pacchetti per capire l'inattività, risveglio ~200 ms; Koyeb si unisce a Mistral AI [fonte: G3039].
- **Unikraft:** "Think 100,000s of scaled-to-zero agents on a single box instead of a few hundred." [fonte: G3049]. A QCon London 2026 il milionesimo VM svegliato in ~10 ms; "compressed and differential snapshots, bringing storage for a million sleeping VMs to roughly twelve terabytes" [fonte: G3050].
- [deduzione] Tutte queste piattaforme risolvono l'agente fermo *dentro casa loro* e vendono la sandbox, non il risparmio a terzi.

### 2.8 Ottimizzatori Kubernetes generici
- **Cast AI:** Container Live Migration usa CRIU: "The entire process leverages CRIU (Checkpoint/Restore In Userspace) technology with Cast AI's orchestration layer" [fonte: G3013]; serve per Evictor/Rebalancer (consolidare nodi) [fonte: G3013]. Requisiti: containerd v2+, nodi gestiti da Cast AI, stessa generazione di CPU; GPU, FUSE, io_uring, eBPF, container privilegiati problematici [fonte: G3014]. Nessuna menzione di gVisor/Kata nelle pagine lette [fonte: G3014]. CAST RADAR: gratis sotto 250 CPU, poi $249/$499/$699 al mese [fonte: G3009]. Pagina prezzi solo modulo: "Trusted by 2100+ companies" [fonte: G3012].
- **PerfectScale:** comprata da DoiT (4/2/2025), "PerfectScale continues to operate independently", "Available as an add-on for Cloud Intelligence™ customers" [fonte: G3022]. Nessuna funzione per agenti nella pagina.
- **StormForge (CloudBolt):** "Achieve up to 80% savings AND increased reliability in 30 days. Guaranteed." [fonte: G3023]; PAYG su AWS Marketplace [fonte: G3024]. Clienti Acquia, Custom Ink, US Bank [fonte: G3023].
- **Kubecost (IBM):** visibilità e raccomandazioni, "automated request sizing or namespace turndown", Foundations gratis fino a 250 core [fonte: G3025].
- **Spot Ocean (Flexera):** dimensioni di prezzo "EG and Ocean managed savings by infrastructure optimization for VMs and Containers $0.28" e "100 vCPU hours run for Spot Instances or Preemptible VMs $1.415" [fonte: G3026].
- **Karpenter:** consolidamento di nodi vuoti o sottoutilizzati, default "consolidationPolicy : WhenEmptyOrUnderutilized" [fonte: G3053]; annotazioni `karpenter.sh/do-not-disrupt` e `karpenter.sh/disruption-cost` per i pod costosi da spostare [fonte: G3053]. Pagina "Built with ❤️ at AWS" [fonte: G3053]. Non tocca la memoria dei pod.
- **Zesty:** HiberScale "hibernates nodes at scale and reactivates them in just 30 seconds" (da acquisizione Qubex), Kompass lanciato 19/11/2024 [fonte: G3054]. È ibernazione di *nodi*, non di agenti.
- [deduzione] Nessuno di questi tocca la memoria di un singolo agente fermo, tranne ScaleOps. Lavorano su request, nodi e spot.

---

## 3. Metodi che nessuno vende a terzi, e perché

| Metodo | Chi lo fa | Venduto a terzi? | Perché (con prova) |
|---|---|---|---|
| Pausa/snapshot della sandbox intera | GKE, Azure, Cloudflare, E2B, Baseten, Koyeb, Unikraft, Modal | **No come prodotto separato** | I cloud lo regalano (GKE pod snapshot e Substrate gratis [G3005, G3006]); le piattaforme lo usano come funzione propria [G3021, G3033]. |
| Swap mirato degli agenti fermi + request più bassa | ScaleOps | **Sì, solo ScaleOps** | Lo swap di base è gratis in Kubernetes 1.34 [G3042, G3044]. |
| Segnale applicativo ("nessun comando in corso") → idle | Google ACE, Azure (nessun exec/shell/file op) | **No** | Solo dentro servizi propri [G3018, G3036]. [deduzione] Serve accesso al runtime della sandbox, che un venditore esterno non ha. |
| Dedup pagine tra sandbox (DAX+CoW) | Google ACE | **No** | agent-sandbox: "Exploring possibilities" e "This capability is a feature of the specific runtime" [G3001]. Cioè: dipende dal runtime, non da Kubernetes. |
| Compressione della memoria durante le attese | Google ACE (interno); Unikraft per gli snapshot | **No** | Interno [G3018, G3050]. Non ho trovato il motivo dichiarato. |
| Recupero RAM dentro la microVM (virtio-mem, free page reporting) | E2B (open source), AgentCore v2 | **No** | Open source e gratis [G3040]; AWS lo include nel prezzo [G3045]. Limite: "neither device gives the host a floor it can enforce" [G3040]. |
| Swap/recupero per sandbox Nitro | nessuno | **No** | Limite tecnico: l'host non vede la memoria [G3034]. [deduzione] Va fatto dentro la sandbox. |
| Migrazione live di agenti fermi su microVM | nessuno | **No** | Cast AI CLM è CRIU per container, nodi gestiti da Cast AI [G3013, G3014]. Non l'ho visto per VM. |

[deduzione] Le tre cause, in ordine di peso dai fatti letti: 1) i cloud lo regalano o lo includono (Google, AWS, Azure);
2) limite tecnico per chi sta fuori dalla sandbox (Nitro, microVM, gVisor-only snapshot);
3) le piattaforme lo costruiscono in casa (E2B open source, Baseten, Unikraft). "Nessuna domanda" non lo posso dire:
Modal (14.3x CPU, 4.4x RAM sul picco [G3046]) e Google (−75% [G3004]) mostrano che lo spreco c'è.
Nessuna di queste è prova che l'idea sia chiusa: dicono dove *non* vendere (i grandi cloud) e cosa *non* basta (swap e pausa generici).

---

## 4. Chi vende a percentuale del risparmio (Kubernetes) e come è andata

- **Zesty:** pagina propria: "Usage-based pricing. Never more than the value delivered." e "Pricing based on actual usage and realized savings. 1:3 ROI, minimum." [fonte: G3008]. Su AWS Marketplace: contratto 1 mese $5,000 [fonte: G3029]; il testo generato dall'IA del Marketplace dice "Your bill reflects a percentage of the cost reductions realized" (non è testo di Zesty) [fonte: G3029]. Commitment Manager: "You pay only a share of what Zesty saves you." [fonte: G3029]. Concorrente nOps: Kompass "$500 monthly base fee plus $5 per managed vCPU per month"; Commitment Manager "entry model of 25% of savings", minimo $7,000 di EC2 On-Demand [fonte: G3028]. SpendArk: G2 4.8/5 su ~80 recensioni, e "The reasons teams look elsewhere are almost always about the business model" [fonte: G3055].
  Com'è andata: viva, si espande (fractional GPU, re:Invent 2026: titoli in fondo a G3054). [deduzione] Per Kubernetes ha aggiunto una base fissa + per vCPU: la percentuale pura sembra restare sugli impegni (RI/SP).
- **Cast AI:** due basi diverse: Marketplace per CPU (~$5/CPU/mese) e blog proprio "savings-share model of approximately 15–20% of generated savings" [fonte: G3031]. SpendArk invece scrive "roughly 10–20% of managed K8s spend" [fonte: G3055] (spesa, non risparmio: le fonti non concordano).
- **Spot by Flexera:** dimensione "managed savings" a $0.28 per unità più vCPU-ora [fonte: G3026]. Flexera vende anche a "percentage of total cloud spend" (~5%, dato di un concorrente) [fonte: G3027]; ProsperOps (by Flexera) "Savings Share" [fonte: G3027]. SpendArk: ProsperOps "charges roughly 30-35% of realized savings and was acquired by Flexera in January 2026" (solo anteprima di un altro articolo) [fonte: G3055].
- **AWS AgentCore Instances:** non % del risparmio ma +12% sopra EC2 [fonte: G3045].
- **StormForge:** "Guaranteed" sui risparmi, PAYG [fonte: G3023, G3024]; non % del risparmio nelle pagine lette.
- Esito del settore [deduzione da G3022, G3023, G3026, G3027]: chi vende risparmio viene spesso comprato da un gruppo più grande (PerfectScale→DoiT, StormForge→CloudBolt, Spot→Flexera, ProsperOps→Flexera). Il modello a percentuale funziona dove il risparmio si misura sulla fattura (impegni RI/SP); per Kubernetes i venditori aggiungono una parte fissa per CPU.

---

## 5. Correzioni ai memo esistenti

- `agenti-installazione-vendita.md` (riga 7, 164): ScaleOps "tiene accese le sandbox e vuole EKS con Karpenter" — **confermato** sulla stessa pagina (fonte 2 del memo = G3044): "Swapping idle memory starts on Amazon EKS with Karpenter." e "Idle agents, sandboxes and tools stay up and ready". Aggiunto dalla pagina: lo swap "creates its own swap-enabled node pool" [G3044].
- `agenti-mercato.md` (riga 88) usa "17,5%, come Cast AI [docs]". Le pagine dicono: Cast AI blog 15–20% del risparmio; Marketplace per CPU; SpendArk 10–20% della spesa K8s [G3031, G3055]. Il 17,5% è un punto medio, non un numero di Cast AI.
- `agenti-mercato.md` (riga 77): Cloudflare "paga la RAM riservata" — confermato: memoria "based on the provisioned resources" [G3052]. Daytona: il listino (G3048) non dice se la memoria è riservata o usata; non l'ho potuto confermare su questa pagina.
- `agenti-mercato.md` (riga 74): Modal fattura `max(request, actual)` — confermato [G3046].
- `agenti-mercato.md` (riga 120) e `concorrenti-microvm.md`: "Blaxel (Baseten) dopo ~15 s" — confermato: Blaxel ora si presenta come "Baseten Sandboxes" [G3021].
- AgentCore "dopo 120 secondi" — confermato [G3045]. Nuovo, non nei memo: la modalità Instances con 12% di fee.
- `agenti-installazione-vendita.md` riga 29: Kubecost gratis fino a 250 core — confermato [G3025].
- Mancava nei memo: Google/Kubernetes pubblicano gratis una ricetta di swap per sandbox di agenti con benchmark (+66% runc, +100% gVisor, +25% Kata) [G3041, G3042]. Questo riduce il valore dello "swap" come differenza.
- Mancava nei memo: le Nitro Sandboxes tolgono all'host l'accesso alla memoria della sandbox [G3034] (il memo parlava solo del limite delle vCPU).
- Zesty: SpendArk dice Kompass "In 2025"; il comunicato ufficiale è del 19/11/2024 [G3054, G3055].

---

## 6. Cosa non ho potuto verificare

- Prezzo di ScaleOps per gli agenti: non pubblico.
- Note di versione E2B 2026 su GitHub (bloccate); non ho verificato se E2B fa oversubscription della memoria in produzione.
- Daytona: nessuna pagina letta su pausa/recupero memoria; prezzi sì.
- Unikraft: prezzi non letti.
- Clienti di ScaleOps per gli agenti; clienti di Cast AI per CLM.
- Quale percentuale paga davvero un cliente Cast AI o Zesty Kompass (fonti in contraddizione, numeri da concorrenti).
- Data e prezzo della vendita di Spot da NetApp a Flexera (non ho una pagina che lo dica).
- Se Cast AI CLM funziona con gVisor o Kata: le pagine non ne parlano.
- Il motivo per cui nessuno vende la compressione della memoria: non trovato scritto.
- Budget di WebSearch esaurito: non ho cercato Vercel Sandbox, DigitalOcean microVM, Fly Sprites, Cast AI "Cluster hibernation" (visto solo nel menu di G3013).
