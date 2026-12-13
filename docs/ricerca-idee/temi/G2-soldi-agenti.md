# G2 – Dove sono i soldi nel calcolo degli agenti (13/12/2026)

Ricercatore: giro 2, prefisso G2. Regole: `istruzioni-giro2.md` + `istruzioni-ricercatori.md`.

**Cosa vendiamo e a chi (una riga):** un programma che libera la RAM delle sandbox degli agenti AI mentre aspettano
(modello, tool, utente), venduto a chi possiede quella RAM o la paga a consumo. Ogni numero fuori da questa riga
(GPU, token del modello, spesa "AI" generica degli analisti) è segnato come "fuori riga" e non entra nei conti.

## Pagine lette

**Lette per intero (corpo dell'articolo, menu esclusi): 41**
G2001, G2005, G2007, G2008, G2009, G2011, G2012, G2013, G2014, G2015 (riassunto di terzi di un talk OpenAI),
G2016, G2017, G2018, G2019, G2020, G2021, G2022, G2025, G2026, G2028, G2031, G2032, G2033, G2034, G2035, G2036,
G2038, G2039, G2040, G2042, G2043, G2044, G2045, G2046, G2047, G2048, G2049, G2051, G2037 (quasi tutta),
G2027 (prima metà, la parte sulle sandbox), G2030 (parte runtime, esempi di prezzo; non le sezioni Memory/Policy).

**Lette in parte (dichiarato):** G2052 TideSand PDF (righe 1-300 di 1232: introduzione e figura dei costi),
G2053 "Held While Waiting" PDF (righe 1-330 di 743), G2054 Ambar PDF (righe 1-330 di 1367: caratterizzazione),
G2050 intervista Latent Space a Daytona (solo i passaggi su costi, utilizzo, Kubernetes, righe 233-358),
G2055 prezzi Fargate (solo le tariffe).

**Scaricata, non letta:** G2041 (Qovery).

**Bloccate:** G2002 e G2003 (403, margini Replit/Lovable; stesso fatto trovato in G2007 e G2001), G2004 (pagina di
verifica anti-bot), G2006 (Sacra E2B: solo menu; fatti E2B presi da G2005 e G2022), G2010 (404, Google agentmesh),
G2023 (403, FourWeekMBA Daytona/Modal; stessi numeri in G2022 e G2005), G2024 (403, comunicato Gartner; un numero
Gartner simile in G2025), G2029 (403, The New Stack su Nitro; stessi fatti in G2028 e G2033).

Totale file scaricati: 55. Calcoli: `docs/ricerca-idee/calcoli/G2_quota_ram.py`, rifatto in modo indipendente in
`G2_quota_ram.awk` (stessi risultati).

---

## 1. Chi fa girare tante sandbox e quanto spende

### Piattaforme di sandbox pure (ricavi dichiarati dalle aziende, non verificabili)

- **E2B**: "crossed 3 billion cumulative sandbox launches"; "the first billion took about three years, while the most
  recent billion arrived in roughly a month"; "roughly $120 million in annualised recurring revenue in October, up
  15x from $8 million a year earlier" [fonte: G2005]. Gira su "open-source Firecracker microVMs" [fonte: G2005].
  [deduzione] Un miliardo in circa un mese vuol dire circa 33 milioni di avvii al giorno.
- **Modal**: dice del suo prodotto sandbox "$300M run rate product just on its own" [fonte: G2005, che cita Modal].
  "Today, Modal runs millions of sandboxes per day, supports up to fifty thousand concurrent sandboxes per customer"
  [fonte: G2009, 16/7/2026]. Modal **non usa Kubernetes**: "Because we don't build on Kubernetes, we've been able to
  scale out many parts of this system" [fonte: G2009].
- **Daytona**: "$1M run rate to $100M in four quarters"; il CEO stesso: "I knew it was a projection" [fonte: G2022].
  Prezzo: "you pay for the resources a sandbox reserves, not what it uses — an idle sandbox costs the same as a busy
  one until it is stopped"; "$0.0504 per vCPU-hour and $0.0162 per GiB-hour" [fonte: G2022]. Server propri: "it runs
  its own bare-metal fleet with its own scheduler rather than reselling hyperscaler VMs" [fonte: G2022]. Cliente più
  grande: "about 850,000 every single day" [fonte: G2050]. Utilizzo medio: "Daytona's mean utilization is 15%, 1-5"
  [fonte: G2050].
- **Somma del mercato "puro"**: "the pure-play sandbox market is already on the order of $500M a year in run rate (our
  arithmetic from the three disclosures)" [fonte: G2022, aritmetica di arr.club].
- **Margini**: "Daytona discloses no gross margin"; "analyst estimates for sandbox vendors run roughly 30–60%, well
  below software norms of 75–80%" [fonte: G2022, stima di terzi].
- **Consolidamento**: "Runloop winding down, Deno Sandbox closed to new customers" [fonte: G2022].

### App builder

- **Lovable**: "$500 million in annualized revenue run rate"; "one million new projects a week" [fonte: G2045,
  dichiarato dall'azienda]. "we run around a million sandboxes a day, one preview each" [fonte: G2044]. Gira su Modal:
  "Modal Sandboxes are now used to serve every app generation session in Lovable" [fonte: G2008, case study di Modal,
  7/2025]. Prima aveva provato a farselo da sola: "Lovable explored building their own sandbox solution on AWS and
  Kubernetes ... they knew that they would need to invest much more time" [fonte: G2008].
- **Replit**: "$525M in annualized revenue in April 2026" (stima Sacra); "Replit's gross margins have fluctuated
  between 36% and negative 14% in 2025, driven by the cost of accessing large language models" [fonte: G2001]. Gira su
  Google Cloud come fornitore principale e su Azure Container Apps [fonte: G2001]. Un ex dirigente finanza: margini
  "23% for Replit, 35% for Lovable"; due costi: "The big one is inference cost" e "The second is infrastructure
  sprawl. These platforms aren't just running models—they're hosting environments, file systems" [fonte: G2007; il
  testo attribuisce il 23% a "the first half of 2023", probabilmente un refuso della pagina, non verificato].
- **SeaVerse** (app builder di giochi): gira su **GKE (Kubernetes) con Kata + Cloud Hypervisor**; "reduce their
  infrastructure costs by up to 60%" [fonte: G2036, case study di Google].

### Agenti di codice in cloud

- **Cursor**: "Cloud agents now run on their own dedicated virtual machines"; sono su EC2 ("EC2 nodes going down") e
  hanno costruito in casa "Methods to efficiently hibernate and resume agent VMs between messages" [fonte: G2019,
  2/6/2026]. "more than 50 million actions per day across more than 7 million unique workflows" su Temporal
  [fonte: G2019].
- **Cursor self-hosted** (GA): "each agent gets its own dedicated machine with no sharing"; "For organizations
  scaling to thousands of workers, we provide a Helm chart and Kubernetes operator"; clienti nominati "Brex, Money
  Forward, and Notion"; un cliente finanziario: "nearly 1,000 engineers" [fonte: G2021, 25/3/2026]. Anche su Vercel
  Sandbox: "an isolated Firecracker microVM for each agent request" [fonte: G2026].
- **OpenAI** (Codex/ChatGPT): sistema proprio su microVM con Cloud Hypervisor; "The advice to startups is to use
  microVMs from the start to avoid two years of migration" [fonte: G2015, riassunto ZenML di un talk OpenAI, non il
  talk stesso]. La pagina ufficiale G2014 parla solo della sandbox **locale** (sul computer dell'utente).
- **GitHub Copilot**: ambienti "a cloud sandbox, a GitHub Actions runner, or a remote custom environment"; sessioni su
  Actions con "maximum execution time of 59 minutes"; supporta "self-hosted runners" [fonte: G2043]. Prezzo delle
  sandbox cloud: "Memory is measured based on the memory allocated to the session, not the memory actively in use";
  esempio 2 vCPU/4 GiB per 600 s: CPU $0,0288, memoria $0,0072 [fonte: G2042].
- **Devin/Cognition, Google Jules, Claude Code web**: nessuna pagina letta (budget di ricerca finito). Cognition,
  Lovable e Harvey sono citati come carichi "background agents" su Daytona dal CEO di Daytona [fonte: G2050].

### Grandi aziende e servizi gestiti

- **AWS Nitro Sandboxes** (9/11/2026): ogni pod EKS in una VM Nitro, "at no additional charge" [fonte: G2033];
  "Anthropic, OpenAI, and Cursor now offer modes where the reasoning loop stays in their cloud but tool execution runs
  on your infrastructure. Nitro Sandboxes is a natural fit" [fonte: G2028].
- **AWS AgentCore**: due tipi di calcolo, microVM a consumo e "Instances (EC2 instance cost plus a management fee)"
  dove "you can co-locate multiple agents on a single instance"; fee "12% of the On-Demand rate" [fonte: G2030].
- **Azure Container Apps Sandboxes** (GA): microVM con kernel proprio; clienti KPMG, Cognite, scuole del South
  Australia ("retire close to 50,000 lines of code") [fonte: G2037].
- **GKE Agent Sandbox**: "more than 16x growth in sandboxes on Google Kubernetes Engine (GKE) in less than 5 months"
  [fonte: G2040, 20/5/2026]; "when GKE Agent Sandbox reached General Availability in May, its usage grew more than 7x
  in under four weeks" [fonte: G2012].
- **Salesforce Agentforce, ServiceNow, banche**: non trovato nulla sul calcolo delle loro sandbox. Unico dato:
  ServiceNow fa pagare gli agenti a "assist" (G2033, link laterale, non letto per intero): è prezzo, non calcolo.

**[deduzione]** I soldi del calcolo agenti oggi visibili stanno in tre posti: (a) le piattaforme pure (circa 0,5
miliardi $/anno di ricavi, crescita 15-37x/anno); (b) i grandi che costruiscono in casa (OpenAI, Cursor, Lovable su
Modal, DeepSeek, Meta); (c) i cloud che regalano o fanno pagare a consumo il "contenitore isolato" (AWS, Azure,
Google). Il segmento (d), aziende che fanno girare agenti sul **proprio** Kubernetes (Cursor self-hosted, Copilot su
runner propri, RL/eval su EKS/GKE, Nitro su EKS), cresce ma nessuno ne pubblica la spesa.

## 2. Su cosa girano (e quanti su Kubernetes, il terreno di ScaleOps)

| Chi | Su cosa | Kubernetes? | Fonte |
|---|---|---|---|
| Modal (e quindi Lovable) | container su sistema proprio | **No** ("we don't build on Kubernetes") | G2009, G2008 |
| E2B | Firecracker | non dichiarato (sistema proprio) | G2005 |
| Daytona | Docker+Sysbox e microVM su bare metal, scheduler proprio | **No** | G2022, G2050 |
| OpenAI | microVM Cloud Hypervisor, cluster propri | non detto (il talk evita Kubernetes) | G2015 |
| Cursor (ospitato) | VM dedicate su EC2, "pods" | non detto | G2019 |
| Cursor self-hosted | worker del cliente | **Sì, Helm + operator** | G2021 |
| GKE Agent Sandbox, SeaVerse | gVisor o Kata | **Sì** | G2012, G2036 |
| AWS Nitro Sandboxes | VM Nitro per pod | **Sì (EKS)** | G2028 |
| Azure ACA Sandboxes, AgentCore | microVM gestite | il cliente non vede nodi | G2037, G2030 |
| RL/eval dei laboratori | "managed Kubernetes. So EKS, GKE, whatever. That is what the vast majority run on" | **Sì (dichiarazione di un concorrente)** | G2050 |
| Writer | "built its own sandbox platform on AWS Fargate until it passed 20,000 sandboxes a day", poi Daytona | no | G2022 |

- Perché i grandi lasciano Kubernetes: "Running 1 million sandboxes pushes the limits of any container platform";
  "To run large numbers of nodes, etcd generally must be rewritten or replaced" [fonte: G2009]. Un ingegnere AWS
  citato: "the first credible signal that Kubernetes isn't adapting fast enough" [fonte: G2018]. Google stessa:
  "Handling this level of scale and rapid suspend-and-resume is pushing the limits of the Kubernetes control plane",
  da cui Agent Substrate [fonte: G2040].
- Kubernetes in generale: "82% of container users now run Kubernetes in production"; "44% report they do not yet
  run AI/ML workloads on Kubernetes" [fonte: G2032]. Nessun numero specifico sulle sandbox di agenti.

**[deduzione]** Quanti sono su Kubernetes: **non c'è un numero pubblico**. Per testa, i più grandi produttori di
sandbox (Modal, E2B, Daytona, OpenAI) sono **fuori** da Kubernetes; dentro Kubernetes ci sono le aziende "normali" e i
laboratori per RL/eval (secondo Daytona), più tutto ciò che AWS e Google spingono adesso (Nitro su EKS, GKE Agent
Sandbox). Il terreno di ScaleOps è quindi la parte "aziende e laboratori sul proprio cloud", non le piattaforme pure.

## 3. Il collo di bottiglia del costo: RAM o CPU?

**Chi dice RAM:**
- Blog ufficiale Kubernetes: "Memory is often the first hard limit a Kubernetes cluster hits. Nodes run out of RAM long
  before they run out of CPU, and the new wave of agentic AI workloads makes this worse" [fonte: G2011, 5/10/2026].
- Meta + UT Austin: "memory capacity is the primary constraint on the number of concurrent agents per server"; "On
  the most densely packed hosts that we measure, memory reservations approach full capacity while more than 90% of CPU
  cores remain idle"; "the median sandbox uses only 0.9–4.6% of its CPU allocation" mentre usa "32–108% of its memory
  allocation" [fonte: G2054].
- Lovable: "the number I care about the most is memory and it is what decides how many previews can run at once"
  [fonte: G2044].
- Guida a Nitro Sandboxes: "AWS lets you oversubscribe vCPUs up to 5x; memory is never overcommitted"; "Memory is
  usually the binding constraint" [fonte: G2033, sito di terzi che cita Qovery e la documentazione AWS].
- Blog tecnico: "In practice, the binding constraint is guest memory"; "Unlike CPU, RAM doesn't oversubscribe
  gracefully" [fonte: G2017, blog personale].
- Berkeley: "CPU usage is bursty, while memory remains resident between execution bursts" [fonte: G2052].
- ScaleOps: un carico "jumped from zero to 42 CPUs in under a minute, while memory stays allocated throughout"
  [fonte: G2035]; "the memory allocation stays high the whole time" [fonte: G2039].
- I prezzi lo confermano indirettamente: Cloudflare ha spostato la CPU a consumo ma "Memory cost and disk pricing
  remain unchanged, and is still calculated based on provisioned resources" [fonte: G2038]; Vercel: "Its 4 GB of
  provisioned memory counts as 4 GB-hours, including idle time" [fonte: G2046]; AgentCore: "CPU scales to zero
  during I/O wait" ma la memoria si paga [fonte: G2030].

**Chi dice altro (da non nascondere):**
- **Daytona dice CPU**: "The most expensive thing are CPU. ... Then it's RAM, then it's disk" [fonte: G2050]; e "The
  amount of CPU machines that we will need if we want to keep growing at this trajectory actually doesn't exist right
  now" [fonte: G2022, citazione del CEO]. Il suo problema è anche il **picco**: carichi RL "super spiky ... 'can we
  have 100,000?'" e utilizzo medio 15% [fonte: G2050].
- **GKE con Kata**: 50 microVM per nodo "before CPU saturation"; "At these maximum densities, the per-pod latency
  increase is driven mainly by pods competing for CPU, not by swap I/O" [fonte: G2011].
- **Altri colli**: rete ("a larger and larger part of our bill", Daytona, G2050), avvio a freddo e lock del kernel
  (`rtnl`, Modal, G2009), piano di controllo di Kubernetes (G2009, G2040), NAT gateway (G2034).
- **Per agenti "da ufficio" il calcolo è piccolo**: autore AWS: "at published prices we calculate compute to be a few
  per cent of the model-token bill" [fonte: G2053]; blog AWS: "Runtime was two cents in the example. The model is the
  lever" [fonte: G2034]. Per agenti di codice su Terminal-Bench invece: "CPU and memory accounting for 16.4%, 33.5%,
  and 74.2% of total cost" a seconda del modello [fonte: G2052; il 74,2% è col modello più economico].

**Calcolo (programma `G2_quota_ram.py`, rifatto in awk):** quota del conto di una sandbox che è RAM, ai listini letti.

| Listino | 2 vCPU / 4 GiB, CPU pagata sempre | CPU pagata solo all'uso, uso 10% | uso 2% |
|---|---|---|---|
| Fargate x86 (G2055) | 18% | 69% | 92% |
| Daytona (G2022) | 39% | 87% | 97% |
| GitHub cloud sandbox (G2042) | 20% | 71% | 93% |
| AgentCore v2 arm (G2030) | 21% | 73% | 93% |

Nodo 8 vCPU / 32 GiB, sandbox 2 vCPU / 4 GiB: senza sovrascrivere la CPU il limite è la CPU (4 sandbox); con CPU
sovrascritta 5x (come permette AWS) il limite diventa la RAM (8 sandbox).
Controllo con l'esempio ufficiale AWS (agente di supporto, 90% di attesa): CPU $0,002127, memoria $0,004576 per
sessione [fonte: G2030], cioè RAM = 68%, coerente con la colonna "uso 10%".

**[deduzione]** La RAM diventa il costo che conta **solo dopo** che la CPU viene sovrascritta o fatturata all'uso.
È esattamente la direzione in cui sono andati tutti (AWS, Vercel, Cloudflare, Nitro 5x). Chi tiene la CPU riservata
(Daytona, GitHub) ha come costo principale la CPU. Quindi "la RAM è il limite" è vero per gli agenti interattivi e
di codice che aspettano tanto; per i carichi RL/eval a raffica il problema è CPU e picco.

## 4. Quanto vale il mercato del calcolo agenti 2026-2027 e quanta RAM è ferma

- **Analisti**: non ho trovato una stima per il calcolo CPU delle sandbox. Gartner (via ITPro) parla di "AI-optimized
  infrastructure" che "reach a total of $42 billion" nel 2026 [fonte: G2025]: è GPU/inferenza, **fuori riga**.
  arr.club: le previsioni Gartner "measure spending agents touch, not infrastructure sold" [fonte: G2022].
- **Numeri dei venditori** (non verificabili): pure-play circa 500 M$ di run rate [G2022]; E2B 15x in un anno [G2005];
  Daytona 37,5x nel 2026 [G2022]; GKE sandbox 16x in 5 mesi [G2040]. Hyperscaler: AWS, Azure e Google non danno numeri.
- **Tempo fermo**: AWS: carichi agentici "typically spend 30-70% of time in I/O wait" [fonte: G2030]; autore AWS:
  "only 0.2 to 1.5 per cent is computation; the rest is waiting on the model" [fonte: G2053]; Meta: sandbox
  interattive "90% in A and 66% in D" del tempo in attesa dell'utente, RL "72% in E and 81% in H" in attesa del
  modello [fonte: G2054].
- **[deduzione, calcolo `forchetta_ram_ferma`]** RAM ferma pagata dalle tre piattaforme pure: **30-197 M$/anno**
  oggi. Ipotesi: ricavi 500-520 M$; costo server = 40-70% dei ricavi (margini 30-60% [terzi]); parte del costo che
  dipende dalla RAM 25-60% (tabella sopra); parte della RAM ferma 60-90% (Ambar). Forchetta larga perché il numero
  chiave (quanta parte del costo è RAM per ogni piattaforma) non è pubblico. Non comprende il proprio cloud delle
  aziende (segmento d) né i cloud gestiti, che non hanno numeri pubblici.

## 5. Chi compra ottimizzazione dei costi Kubernetes tra queste aziende

- **Non verificato per nessuna.** ScaleOps vende la funzione agenti ("up to ten times more agents and sandboxes",
  intervista, di parte) [fonte: G2035]; la pagina prodotto: lo swap degli agenti fermi "starts on Amazon EKS with
  Karpenter" [fonte: G2039]. Nessuna pagina letta nomina un cliente agenti. Cast AI: nessuna pagina letta (budget di
  ricerca finito).
- **[deduzione]** I compratori naturali sono quelli del segmento (d): hanno il proprio EKS/GKE, pagano la RAM ai
  listini del cloud, e i servizi gestiti dicono loro di "co-locate multiple agents on a single instance" (G2030).

---

## Dove si concentrano i soldi e quale parte si può risparmiare (risposta)

1. **I soldi più grandi e visibili** sono nelle piattaforme pure (circa 0,5 miliardi $/anno, crescita molto
   rapida) e nei grandi che fanno da soli (OpenAI, Cursor, Modal/Lovable). Sono **fuori da Kubernetes** e il loro
   margine dipende dalla densità. Ma costruiscono in casa (Modal, Cursor "hibernate and resume", E2B già lo fa, vedi
   memo `clienti-con-nomi.md`) [fonti: G2009, G2019].
2. **I soldi che crescono di più sul terreno di ScaleOps** sono le aziende e i laboratori che fanno girare agenti
   sul proprio Kubernetes: RL/eval su EKS/GKE (dichiarazione di Daytona, G2050), agenti di codice self-hosted
   (Cursor G2021, Copilot su runner propri G2043), e da novembre le VM Nitro su EKS (G2028). Nessuno pubblica quanto
   spendono.
3. **La parte risparmiabile è la RAM ferma**, che diventa 69-93% del conto quando la CPU è a consumo o sovrascritta
   (calcolo sopra). I guadagni dichiarati o misurati: 2-3x pod per nodo con swap su gVisor (G2011), 3,5x e "up to
   75%" per agente con sospensione (G2012), 5,9x agenti per server (Ambar, ricerca, G2054), "up to ten times"
   (ScaleOps, di parte, G2035). Per agenti "da ufficio" su servizi gestiti il calcolo è pochi % del conto token
   (G2053, G2034): lì c'è poco da risparmiare.

### Un buco possibile per un "modo diverso" nello stesso mercato (deduzione, da testare)

Fatti: le VM Nitro su EKS non permettono di sovrascrivere la memoria ("memory is never overcommitted"), né "snapshot
and restore", né "In-place CPU and memory resize" [fonte: G2033]; ogni pod Nitro aggiunge "256 MiB overhead per pod
in isolated mode and 512 MiB in confidential mode" (dato di Qovery, citato) [fonte: G2033]. ScaleOps lavora mettendo in
swap sul nodo le pagine dei pod fermi e abbassando la richiesta [fonte: G2039]; la sua pagina non nomina VM per pod
(Nitro, Kata). Su AgentCore V2 la memoria di una sessione ferma resta pagata: "So 'idle memory' means memory the agent
has stopped using, not the memory of a session that is idle" [fonte: G2031], e "In the bursty runs almost all the
memory-hours came from sessions waiting to time out" [fonte: G2031].

[deduzione] Su questi due terreni (pod in VM su Kubernetes, e runtime gestiti pagati sulla memoria usata) lo swap sul
nodo di ScaleOps probabilmente non arriva, perché la memoria è dentro la VM ospite o su macchine che il cliente non
controlla. **Perché ScaleOps non ci va:** non perché manchino i soldi (AWS e Google spingono proprio lì), ma per due
motivi verificabili solo in parte: (1) Nitro è uscito il 9/11/2026, dopo che ScaleOps ha progettato la funzione
(annunciata il 26/11, sviluppata prima); (2) la filosofia di ScaleOps è "no changes to code, images or SDKs" [fonte:
G2039], mentre liberare memoria dentro una VM richiede di agire **dentro** la sandbox (agente nell'ospite o aggancio al
ciclo dell'agente). Nessuna delle due cose è provata: va verificato sul prodotto ScaleOps e su un nodo Nitro.

---

## Correzioni ai memo esistenti

1. **`agenti-mercato.md`, sezione 6** ("AgentCore V2 recupera la RAM dopo 120 s"): la pagina prezzi dice "Idle memory
   is reclaimed automatically in Runtime v2 after 120 seconds" [G2030], ma una misura sul conto mostra che vale solo
   per la memoria che il processo restituisce: "an idle session is billed for that memory until it ends" [G2031,
   blog di un utente su AWS Builder Center, non di AWS]. La tabella della sezione 4 dello stesso memo lo diceva già
   bene ("restituiscono solo la memoria che i programmi hanno già liberato"); la frase della sezione 6 va precisata.
2. **`agenti-mercato.md`, sezione 1** ("AWS: gli agenti aspettano ... arXiv 2611.26480"): l'autrice lavora in AWS ma
   la pagina dice "This work was done independently, outside that employment, using the author's own accounts" [G2053].
   Non è un paper "di AWS".
3. **`agenti-mercato.md`, sezione 5, agenti di codice "No, oggi ... il costo è loro"**: con i self-hosted cloud agents
   di Cursor (GA, Helm + operator Kubernetes, un worker dedicato per sessione) il costo del calcolo passa al cliente
   [G2021]. Il memo non aveva questo segmento.
4. **`agenti-mercato.md`, "Lovable sta su Modal [case study non letto per intero]"**: letto per intero ora, confermato
   [G2008]. In più: Lovable aveva costruito una prima versione su AWS e Kubernetes e l'ha lasciata per Modal.
5. **TideSand 16,4/33,5/74,2%** ("ricontrollato" nel memo): confermato sul PDF [G2052], ma il contesto va scritto:
   tre modelli diversi "at max effort for Terminal-Bench 4.0", e il 74,2% è col modello più economico. Non è un costo
   medio degli agenti.
6. **Daytona "hardware-constrained" [terzi, non verificato alla fonte]**: arr.club lo attribuisce al CEO al momento
   della Serie A [G2022]; resta di seconda mano. Fatto nuovo dalla fonte primaria (intervista, G2050): per Daytona il
   costo più grande è la **CPU**, non la RAM.

## Cosa non ho potuto verificare

- **Margini lordi di Lovable e Replit nel 2026**: pagine di Sifted e The Information bloccate (403); ho solo il
  "23%/35%" riportato in un'intervista Sacra (G2007) con una data dubbia, e la stima Sacra 36%/-14% per il 2025 (G2001).
- **Quanta parte del costo delle piattaforme è RAM**: nessuna lo pubblica. Daytona dice "CPU, then RAM" senza numeri.
- **Quanti agenti girano su Kubernetes**: nessun sondaggio specifico; CNCF dà solo dati generali (G2032).
- **Clienti agenti di ScaleOps e Cast AI**: non trovati; la ricerca su Cast AI non è stata fatta (budget di 200
  ricerche web esaurito durante il lavoro). Si può riprendere con un nuovo messaggio.
- **Claude Code web, Devin, Jules, Agentforce, ServiceNow, banche**: non cercati per lo stesso motivo.
- **Se lo swap di ScaleOps funziona su pod Nitro o Kata**: la sua pagina non lo dice; serve una prova.
- **Stime degli analisti sul calcolo CPU per agenti 2026-2027**: non trovate; i numeri Gartner letti sono GPU/AI
  in generale (fuori riga).
- I PDF Ambar, TideSand, "Held While Waiting" e l'intervista Daytona sono letti in parte (righe indicate in testa).
