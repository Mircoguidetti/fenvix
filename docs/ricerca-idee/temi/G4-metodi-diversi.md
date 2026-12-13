# G4 – Metodi diversi da ScaleOps per far costare meno gli agenti (13/12/2026)

## Pagine lette

**Lette per intero (25):** G4001-ambar, G4002-tidesand, G4003-agentzip, G4004-specbox, G4005-tenonagent,
G4006-scaleops-blog, G4007-tide, G4008-deltabox, G4009-agentcgroup, G4010-cortex-cow, G4011-share-serverless (TrEnv),
G4012-dsec, G4013-substrate-blog, G4014-substrate-docs, G4015-aws-2611-26480, G4016-k8s-swap-blog,
G4017-scaleops-dealroom, G4018-siliconangle-reinvent, G4019-e2b-architecture, G4020-tomasullm, G4021-bunshinrl,
G4022-gke-agent-sandbox-cost, G4026-kernel-ksm, G4027-modal-memsnap, G4028-scaleops-pricing,
G4029-tidelet-license, G4030-forkrl-license. **Totale: 27.**

**Bloccate (3):** G4023-tidelet-repo, G4024-forkrl-repo, G4025-deltabox-org. Sono pagine GitHub e danno tutte HTTP 403
("GitHub access to this repository is not enabled for this session").
- La licenza di TideSand e quella di BunshinRL le ho trovate nei file LICENSE grezzi (G4029, G4030).
- Per DeltaBox ho solo il nome dell'organizzazione ("github.com/delta-box", G4008), non il nome del repository. Il file
  LICENSE non l'ho potuto scaricare.

**Note sul metodo:**
- Le pagine dei 22 articoli sono state trovate con WebSearch. Poi il limite di ricerche di questo turno è finito.
- Gli indirizzi di G4023-G4030 vengono da link scritti negli articoli già letti o nei memo. Non vengono da una ricerca.
- Tutti i numeri che uso sono copiati dalle pagine scaricate con prendi.py.
- I rapporti tra numeri li calcola `temi/G4-calcoli.py`, in due modi diversi.

---

## 1. Cosa vendiamo e a chi (riga obbligatoria prima dei numeri)

**Cosa vendiamo:** software che fa pagare meno RAM (e CPU) per ogni sandbox di agente AI.

**A chi:** aziende che gestiscono su server propri o in cloud flotte di sandbox per agenti. Esempi: agenti di
programmazione, valutazioni, rollout di RL, piattaforme di sandbox. Sono gli stessi clienti a cui ScaleOps vende
"Agentic Workload Optimization".

Ogni numero fuori da questa riga non è stato usato (per esempio la GPU per l'inferenza e le funzioni serverless generiche).

---

## 2. Cosa fa ScaleOps (dalle sue pagine)

- **Impara dal comportamento.** "ScaleOps detects agents, MCP servers, sandboxes, tools and microservices from how they
  behave and gives each one a policy that fits." [fonte: G4006]
- **Swap sullo stesso nodo e richiesta più bassa.** "Whenever a workload goes idle, ScaleOps moves the memory pages it
  isn't using to swap on the same node, which frees the RAM. ScaleOps then lowers the workload's memory request to match
  its active memory. When the workload wakes up, ScaleOps immediately brings its memory back into RAM before work resumes"
  [fonte: G4006]
- **Cosa serve.** "Swapping idle memory, like Agentic Reliability, needs eBPF enabled for ScaleOps, and it starts on
  Amazon EKS." e "Swapping idle memory also creates its own swap-enabled node pool." [fonte: G4006]
- **Picchi di carico.** "It then puts these workloads on the Spiky policy, where they share larger nodes with enough
  headroom for their bursts." "Burst handling runs on a standard install, without eBPF" [fonte: G4006]
- **Critica di ScaleOps allo swap di Kubernetes.** "Node swap, stable in Kubernetes since 1.34, reacts to memory pressure
  without knowing which workload is idle … It also never lowers a resource request" [fonte: G4006]
- **Critica di ScaleOps a Google Agent Substrate.** "agents run as Actors on pools of pre-started Workers and reconnect
  their open network connections after each resume, requiring some adjustments on the application" [fonte: G4006]
- **Risultato dichiarato (numero del venditore, non verificabile).** "that packs up to 10 times more agents and sandboxes
  onto the same infrastructure" [fonte: G4018]. Esempio di un cliente: "one customer's workload jump from zero to 42 CPUs
  in under a minute" [fonte: G4018].
- **Installazione e prezzo.** Il prodotto si installa in sola lettura e poi in automatico, ospitato dal cliente
  [fonte: G4017, G4018]. Il prezzo non è pubblico: "ScaleOps' pricing model depends on factors specific to your
  environment" [fonte: G4028].

**Cosa ScaleOps non dice sulle sue pagine (G4006, G4017, G4018, G4028):**
- condivisione di memoria tra sandbox diverse;
- compressione;
- microVM (Firecracker, Kata, gVisor);
- segnali presi dalle chiamate al modello.

[deduzione] Il suo metodo lavora un pod alla volta, decide in base al comportamento passato e riporta la memoria in RAM
quando il pod si sveglia. Questo è "non lo dice", non "non lo fa".

---

## 3. Il dato più importante (e scomodo)

Ambar è l'unico articolo che misura insieme, sugli stessi agenti, tre cose: nessun recupero, un recupero "che
conosce il tempo di inattività ma riporta la memoria solo al risveglio", e un recupero guidato dai segnali dell'agente.
La seconda configurazione è la più vicina al metodo di ScaleOps [deduzione].

**Le configurazioni e i numeri:**
- "Baseline admits only 163 agents" [fonte: G4001]
- "Ambar-unaware uses all mechanisms of Ambar, but places sandboxes by their idle time and restores them reactively"
  [fonte: G4001]
- Risultati: "TMO+TPP and Ambar-unaware use several tiers, and admit 703 and 844 agents in SWE-agent"; "Ambar admits the
  most agents in both workloads: 965 agents"; "In DABStep, TMO+TPP and Ambar-unaware admit 921 and 939 agents"
  [fonte: G4001]
- Tempi: "TMO+TPP increases the P50 task time by 24% in SWE-agent and 18% in DABStep … Ambar-unaware increases it by 16%
  and 13% … It increases the P50 task time by only 5.5%" [fonte: G4001]

**Calcolo (G4-calcoli.py):**
- Ambar-unaware contro nessun recupero: **5,18 volte** gli agenti (SWE-agent).
- Ambar contro Ambar-unaware: solo **+14,3%** (SWE-agent) e **+2,8%** (DABStep).

Attenzione: 965 è anche il numero totale di agenti nella traccia ("in total, there are 965 agents" [fonte: G4001]).
Quindi Ambar li ammette tutti: il vero limite di Ambar potrebbe essere più alto, ma l'articolo non lo misura.

**[deduzione] Cosa vuol dire per noi:**
- Quasi tutto il guadagno di densità viene dal **recuperare la memoria degli agenti fermi**. Questo ScaleOps lo fa già.
- Decidere *quando* recuperare con i segnali dell'agente, invece che con la storia, dà sulla densità un vantaggio
  **piccolo** (+3% / +14%).
- Il vantaggio grande dei segnali è sui **tempi**: P50 +5,5% invece di +16% (Ambar-unaware) o +24% (TMO+TPP).
- Quindi "lo facciamo con il segnale del modello invece che con la storia" da solo **non basta** come prodotto diverso.
  Serve qualcosa che recuperi *più memoria*, non solo nel momento giusto.

---

## 4. Lista ordinata dei metodi (dal più promettente)

Criterio: più risparmio di ScaleOps sugli **stessi** clienti, prova pubblicata, difficoltà per ScaleOps di copiarlo.

### Metodo 1 – Togliere la memoria *uguale tra sandbox* (delta dal modello, dizionario comune, memoria di base condivisa)

**Le prove:**
- **AgentZip.** "On Rollout, AgentZip reduces average sandbox-owned memory by 88.55%, compared with 48.66% for zswap and
  51.24% for KSM+zswap. On GAF, AgentZip achieves a 64.29% reduction, whereas zswap and KSM+zswap reduce memory by only
  4.86% and 21.25%" [fonte: G4003]. In volte (calcolo): 8,73x contro 2,05x (Rollout); 2,80x contro 1,27x (GAF).
- **Il prezzo di AgentZip in tempo.** "On Rollout, AgentZip runs at 1.403 × the no compression ( NoComp ) wall time"
  [fonte: G4003]. Su GAF 1,468x, mentre zswap e KSM+zswap stanno a 1,118x e 1,159x [fonte: G4003, valori letti nella
  pagina]. È un costo vero da dichiarare.
- **Perché KSM non basta.** "Most exact sharing among sibling sandboxes is already captured by template-backed
  copy-on-write mappings at sandbox creation. Once a write creates a private page, KSM can merge it only if its entire
  content is byte-identical to another page." [fonte: G4003]
- **Il kernel conferma i limiti di KSM.** "KSM only merges anonymous (private) pages, never pagecache (file) pages." e
  "sharing is broken when they are swapped back in: ksmd must rediscover their identity and merge again" [fonte: G4026]
- **Dove sta la memoria.** "In containers, the task's own processes hold only 2.5–6% of the memory, while the environment
  (40–46%), the agent harness (28%), and the platform (24–27%) hold the rest." [fonte: G4001] E Ambar ha *spento* la
  condivisione per misurare: "To evaluate isolated sandboxes without cross-sandbox page sharing, we give each agent a
  private copy of its files." [fonte: G4001]
- **Altri lavori sulla condivisione:**
  - TrEnv: "61% memory savings for VM-based agents compared to state-of-the-art systems like E2B" [fonte: G4011].
  - DSec (DeepSeek, in produzione): "Virtio-pmem with DAX collapses the redundant per-guest page caches into a single
    shared host mapping, reducing peak host memory usage by 40.2%" [fonte: G4012].
  - BunshinRL: "reduces peak memory by up to 43%" contro AgentENV, con fork copy-on-write tra container [fonte: G4021].
- **Qualcuno lo fa già in casa.** Cortex: "we populate the base shm and map it with UFFDIO_CONTINUE, preserving sharing
  across sandboxes" e il costo diventa "β(base shm + dirty RAM)" invece di "β(requested RAM)" [fonte: G4010].

**Cosa serve:**
- controllo del runtime della sandbox: Firecracker/UFFD per AgentZip e Cortex, modulo del kernel e CRIU per BunshinRL,
  virtio-pmem per DSec;
- nessuna modifica al codice dell'agente.

**Chi lo vende:** nessuno trovato come prodotto separato.
- AgentZip ha un gateway compatibile con l'API di E2B (G4003). È un articolo, non un prodotto.
- Il documento di architettura di E2B (G4019, letto tutto) descrive: memoria caricata a richiesta ("userfaultfd handler
  serves page faults directly from the template's memfile"), diff dal modello alla pausa, deduplica a 4 KiB dei layer
  in fase di build ("each build layer's pause deduplicates its memfile diff at 4 KiB"), riduzione della memoria alla
  ripresa ("memory-shrink-at-resume").
- Lo stesso documento **non** descrive compressione o deduplica della memoria sporca di sandbox *in esecuzione*.

**ScaleOps può aggiungerlo facilmente?**
- [deduzione] No, non con l'architettura che dichiara (operatore Kubernetes + eBPF + swap del nodo, un pod alla volta).
- Per condividere pagine tra pod diversi bisogna stare dentro il runtime (UFFD in Firecracker, oppure il kernel). Lo
  swap per pod, poi, rompe la condivisione KSM al rientro (G4026).
- Non è impossibile: è un altro prodotto.

**Rischio:** lo possono fare anche le piattaforme di sandbox stesse (E2B ha già metà dei pezzi, G4019). Sono
clienti/concorrenti, non ScaleOps.

**Cosa testare:**
1. Stessa traccia di agenti, tre configurazioni sullo stesso nodo:
   (a) "tipo ScaleOps": swap per pod + richiesta abbassata + ritorno al risveglio;
   (b) (a) + KSM;
   (c) delta dal modello + dizionario comune.
   Misurare agenti per nodo, P50 e P99.
2. Quanta memoria è "uguale tra sandbox" sui carichi veri dei clienti (non solo SWE-bench).

### Metodo 2 – Recuperare la memoria *dentro* la microVM (memoria di tool morti, page cache doppia)

**Le prove:**
- **Il limite dello swap dell'host.** "Host swapping ranks pages by access frequency, so it cannot separate idle-but-live
  harness pages from already-freed tool pages and may write those freed pages out in unnecessary I/O." [fonte: G4007]
- **Tide.** "Tide reduces total backing memory by 45.3%, 41.0%, and 34.2% relative to baseline … with harness-time
  increases of 5.1%, 1.1%, and 1.9%" [fonte: G4007]. Il confronto è con Firecracker che ha già il free-page reporting.
- **Lo swap di Kubernetes rende poco con Kata.** "Headless Chrome (Kata) 40 Concurrent Pods 50 Concurrent Pods +25% Pod
  Density" contro "Python Sandbox (gVisor) 80 … 240 … +200%" [fonte: G4016].
- **DSec in produzione** usa DAMON + balloon: "reduces time-integrated host memory consumption by 21.2%" [fonte: G4012],
  e "No kernel modifications are required" [fonte: G4012].

**Cosa serve:** un componente nell'ospite (allocatore o driver) più un'estensione del VMM (Tide), oppure configurazione
di virtio (DSec).

**Chi lo vende:** nessuno trovato come prodotto.

**ScaleOps può aggiungerlo facilmente?** [deduzione] No. Le sue pagine non parlano di microVM e lo swap del nodo vede la
VM come un blocco unico. I clienti con Firecracker/Kata sono proprio quelli dove il suo metodo rende meno (G4016: +25%
con Kata).

**Cosa testare:** su Kata o Firecracker, swap del nodo (come ScaleOps) contro recupero nell'ospite più page cache
condivisa. Misurare memoria per sandbox e tempi.

### Metodo 3 – Segnale dell'agente per *quando* recuperare e ripristinare (proxy LLM)

**Le prove:**
- **Ambar.** "When the inference server decodes the start of a tool call, it notifies the controller before the rest of
  the response is generated and returned." [fonte: G4001] Numeri nella sezione 3: densità +3-14%, P50 da +16% a +5,5%.
- **Errori di previsione costano poco in tempo.** "With 50% accuracy, Ambar performs 81.0% and 5.0% more operations"
  [fonte: G4001], con effetto "negligible … on task performance" [fonte: G4001].
- **AgentZip.** Comprimere solo sotto pressione non serve: "reactive strategy achieves essentially no average memory
  saving ( − 0.56 %)" [fonte: G4003].
- **AgentCgroup.** "history-based prediction is poorly suited to non-deterministic execution" [fonte: G4009].
- **AWS.** "None of the surveyed platforms documents making that number available to its scheduler or its tenants"
  (il numero di sessioni bloccate su una chiamata remota) [fonte: G4015].
- **TideSand si installa in modo semplice.** "The only configuration change required is to direct its LLM endpoint to
  the LLM Proxy" [fonte: G4002]. Risultato: "3.8–10 × higher throughput than strict reservation while maintaining
  tool-call fidelity, or 7–44% higher fidelity than overcommit baselines" [fonte: G4002].

**ScaleOps può aggiungerlo facilmente?** [deduzione] **Sì.**
- Un proxy LLM è un pod in più. TideSand lo pubblica come codice aperto con licenza Apache 2.0: il file LICENSE dice
  "Apache License Version 2.0, January 2004" [fonte: G4029].
- Non è un fossato. Va usato come *pezzo* che migliora i metodi 1 e 2, non venduto da solo.

### Metodo 4 – Sospendere l'intera sessione (snapshot su disco e ripresa)

**Le prove:**
- **Google su GKE.** "274 agents on the same node (>3x more agents than the baseline)" e "up to 3.5x greater agent
  density and cost reductions of up to 75% per agent" [fonte: G4022]. Numero del venditore.
- **Il prezzo della sospensione.** "open network connections … aren't preserved when an agent suspends. Your agent code
  must handle reconnecting" [fonte: G4014].
- **TenonAgent** fa lo stesso tra un'azione e l'altra, ma solo se è sicuro ripartire: "93.4% restartable boundaries"
  su SWE-bench [fonte: G4005].
- **DeltaBox** riduce i tempi: checkpoint 10,83 ms contro 1072,0 ms di E2B [fonte: G4008].

**Chi lo vende:** Google lo dà gratis (Substrate, G4013). E2B ha pausa e ripresa automatiche (G4019).

**ScaleOps:** lo presenta come svantaggio di Substrate (G4006).

[deduzione] È un mercato già coperto gratis dalle piattaforme. Non è il nostro "modo diverso".

### Metodo 5 – Una sandbox condivisa da più sessioni

**La prova:** "sharing 64 sessions per environment holds 59 times fewer environments than isolating each one, for at
most 40 ms of added latency per step at the 99th percentile" [fonte: G4015]. È una simulazione.

**Il limite:** "That fix needs the platform to change" [fonte: G4015], e indebolisce l'isolamento.

[deduzione] Risparmio enorme sulla carta, ma richiede di cambiare l'architettura del cliente. Da tenere come idea, non
come primo prodotto.

### Metodo 6 – CPU

**Le prove:**
- DSec: "approximately 90% of both container and microVM sandboxes use no more than 5% of their requested CPU"
  [fonte: G4012].
- Ambar: le sandbox "request 41% and 48% of the cores, and use only 5.6% and 9.1%" [fonte: G4001].
- AgentCgroup: "memory, not CPU, is the primary bottleneck" [fonte: G4009].

[deduzione] La CPU si può già sovraprenotare (ScaleOps con "Spiky", DSec con SCHED_IDLE e core scheduling). Il limite è
la memoria. La CPU non è dove battere ScaleOps.

### Scartati con dati: esecuzione speculativa dei tool e preavvio dei tool

- **TomasuLLM** è più veloce ma **costa di più**: "TomasuLLM trades 0.9 × of one Serial Pi session's GPU budget and
  1.56 × sandbox CPU time for a 1.27–1.35 × single-session latency reduction" [fonte: G4020].
- **BunshinRL**: la speculazione aggiunge circa 1 GiB e serve al tempo dei rollout RL [fonte: G4021].
- **SpecBox**: il -45,9% di memoria è "compared to permanently reserved sandbox deployments" [fonte: G4004], cioè contro
  sandbox sempre accese, non contro un sistema come ScaleOps.

[deduzione] Sono prodotti di *velocità*, non di *costo*. Non entrano nella vendita "risparmio verificato".

---

## 5. Risposte alle domande dell'investitore

**1. Perché comprare noi e non ScaleOps?**
[deduzione] Solo se recuperiamo memoria che ScaleOps non può toccare:
- la memoria uguale tra sandbox (metodo 1): AgentZip 88,55% contro 51,24% di KSM+zswap;
- la memoria dentro le microVM (metodo 2): Tide -34/-45% già oltre il free-page reporting; Kata con swap del nodo solo
  +25%.

Sul solo "quando recuperare", la differenza misurata è piccola (sezione 3).

**2. Cosa facciamo di più?**
- Condividiamo tra sandbox e lavoriamo dentro il runtime e la VM.
- Usiamo il segnale del modello per i tempi, dove ScaleOps lavora un pod alla volta dall'esterno.

**3. Perché siamo più forti?** [deduzione]
- Il pezzo difficile (delta dal modello con prefetch che porta il rallentamento da 3,05x a 1,40x, G4003) richiede
  lavoro sul runtime che un operatore Kubernetes non ha.
- Il pezzo facile (proxy LLM) non è un vantaggio: lo copia chiunque.

**4. Cosa resta da testare?**
- I test elencati nei metodi 1 e 2, sullo stesso nodo e sulla stessa traccia, contro una configurazione "tipo ScaleOps"
  ricostruita con swap del nodo + richiesta abbassata.
- Il rallentamento di AgentZip (+40%) va ridotto o venduto solo dove il tempo conta poco (RL, valutazioni).

**5. Perché un'azienda non se lo rifà con Claude e open source?**
- Cortex se l'è rifatto (G4010), e DeepSeek pure (G4012).
- [deduzione] Chi ha una squadra di sistema lo fa in casa. Il cliente vero è chi usa Kubernetes/EKS o una piattaforma
  di sandbox e non ha quella squadra.
- Quante siano queste aziende non lo so: non l'ho cercato, perché il limite di ricerche del turno era finito.

---

## 6. Correzioni ai memo esistenti

1. **`agenti-mercato.md` riga 123 e `microvm-fenvixd.md` riga 85** dicono "TideSand (Berkeley, codice Apache-2.0)".
   - **Confermato.** Il file LICENSE dice "Apache License Version 2.0" [fonte: G4029]. L'articolo elenca
     "1 University of California, Berkeley" per la maggior parte degli autori [fonte: G4002].
   - Non è una correzione: lo scrivo perché ora è verificato sulla pagina.
   - In più: il codice di BunshinRL (ForkRL) è "MIT License" [fonte: G4030].
2. **`agenti-modo-diverso.md` riga 62** e **`agenti-mercato.md` riga 123** ("AgentZip fino a 8,7x").
   - 8,7x è giusto solo per Rollout (88,55%).
   - Su GAF la pagina dice 64,29%, cioè 2,80x.
   - Il prezzo è un rallentamento di 1,403x e 1,468x [fonte: G4003]. Il memo riporta solo "da 3,1x a 1,40x".
3. **`agenti-modo-diverso.md` riga 63** ("Ambar 5,9x agenti per server").
   - Il numero è giusto, ma è contro **nessun recupero**.
   - Contro un recupero che conosce l'inattività ma ripristina al risveglio (il più vicino a ScaleOps), Ambar fa solo
     +14,3% (SWE-agent) e +2,8% (DABStep) [fonte: G4001, calcolo G4-calcoli.py].
   - Questa è la correzione più importante.
4. **`agenti-modo-diverso.md` riga 44** diceva "non verificato parola per parola" per il suggerimento dell'LLM in Ambar.
   - **Ora è verificato:** "When the inference server decodes the start of a tool call, it notifies the controller
     before the rest of the response is generated and returned." [fonte: G4001]
5. **`concorrenti-microvm.md` riga 133 e `microvm-fenvixd.md` riga 91** ("Tide 34-45% di memoria in meno").
   - La pagina dice "total backing memory" in meno contro Firecracker *che ha già il free-page reporting*.
   - Il prezzo è +1,1-5,1% di tempo del harness [fonte: G4007].
   - Il numero è giusto ma va scritto con queste due condizioni.
6. **`concorrenti-microvm.md` riga 86** dice che Substrate "dichiara 10 volte più densità".
   - Nelle pagine G4013 e G4014 (lette tutte) non ho trovato "10x".
   - La pagina Google G4022 dice "up to 3.5x greater agent density".
7. **`concorrenti-microvm.md` riga 66** data l'intervista ScaleOps al 4/12/2026.
   - L'articolo di SiliconANGLE è all'indirizzo ".../2026/12/03/..." [fonte: G4018].
   - Dealroom dice solo "December 2026" [fonte: G4017].
8. **`scaleops-agenti.md`** ("Swap … EKS con Karpenter").
   - La pagina dice "it starts on Amazon EKS" e "creates its own swap-enabled node pool" [fonte: G4006].
   - Karpenter compare nel menu e come autoscaler generico, non come requisito dello swap.
   - Va scritto "parte da EKS". Il legame con Karpenter **non è sulla pagina**.

---

## 7. Cosa non ho potuto verificare

- **Licenza del codice di DeltaBox.**
  - Cosa ho provato: la pagina GitHub dell'organizzazione (HTTP 403, G4025).
  - Perché non sono andato avanti: l'articolo dà solo "github.com/delta-box", senza il nome del repository, quindi non
    ho un indirizzo per il file LICENSE grezzo.
- **Condivisione della memoria dei language server** tra sandbox (Serena, pyright, tsserver).
  - Cosa ho provato: una ricerca WebSearch.
  - Cosa è successo: la ricerca ha risposto che il limite di 200 ricerche del turno (condiviso tra tutti gli agenti) era
    finito, e che non va aggirato con curl.
  - **Nessuna pagina letta**: resta da fare in un turno nuovo.
- **Altri lavori citati nei memo** (Uvac, Yucca, Crab, MemMux, SandWeaver, TimeTravelContainer, Sandman, Aries): non
  cercati, per lo stesso limite di ricerche.
- **Se ScaleOps usa zswap o swap su disco**, e se fa qualcosa con KSM: le sue pagine non lo dicono.
- **Il "10x" di ScaleOps** (G4018): numero del venditore, senza carico né metodo pubblicati.
- **Il "75%" di Google** (G4022): numero del venditore, misurato su un profilo OpenClaw.
- **Il prezzo di ScaleOps**: non pubblico (G4028).
- **Se E2B in produzione comprime o deduplica la memoria delle sandbox in esecuzione**: il documento G4019 non lo dice.
  Non vuol dire che non lo faccia.
- **Quante aziende hanno flotte di sandbox ma nessuna squadra capace di rifarsi i metodi 1-2**: nessun dato.
- **Revisione gstack e revisore esterno**: non fatti.
  - Sono un sotto-agente: non ho uno strumento per lanciare un'altra istanza di Claude.
  - Per CLAUDE.md questo lavoro **non è finito** finché la sessione principale non fa il giro `review` + revisore
    esterno.
