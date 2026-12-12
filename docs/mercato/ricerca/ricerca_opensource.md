# Ricerca concorrenti: articoli, open source, aziende di ottimizzazione memoria
Data: 2026-12-12. Parte assegnata: (A) articoli e codice sulla memoria dei sandbox per agenti, (B) strumenti che fermano o condividono language server e dev server, (C) aziende commerciali di ottimizzazione della memoria.

Cosa vendiamo e a chi (riga di riferimento): un componente software che libera la RAM dei sandbox per agenti AI mentre l'agente aspetta il modello (5-30 s a turno). Ferma i processi che si possono ricostruire dai file (dev server, language server, watcher dei test) e li riavvia già caldi quando il modello annuncia il prossimo strumento; comprime il resto. Lo comprano chi costruisce app AI con sandbox lato server, gli agenti di coding e le piattaforme di sandbox.

Etichette: [letto] = ho aperto l'originale (abstract arXiv dall'API ufficiale + testo HTML, README o codice sorgente). [solo abstract] = letto solo l'abstract. [non verificato] = solo titolo o snippet di ricerca, originale non aperto.
Limiti di questa sessione: GitHub (pagine di issue e PR) era bloccato o a limite di richieste; il budget di WebFetch si è esaurito a metà lavoro. Per arXiv ho usato l'API ufficiale (export.arxiv.org) e le pagine HTML via curl. Dove non ho potuto aprire una pagina lo scrivo.

---
## Sintesi: chi è più vicino al metodo esatto
Il metodo ha tre pezzi: (1) agire durante l'attesa del modello, (2) a livello di processo, fermando i processi ricostruibili (LSP, dev server, watcher), (3) riavvio pre-caldo quando il modello annuncia lo strumento.

| Nome | (1) attesa LLM | (2) ferma processi ricostruibili | (3) riavvio sull'annuncio del tool | Tipo |
|---|---|---|---|---|
| TideSand (Berkeley) | sì | no (pagine in swap, "without stopping its processes") | sì (il proxy LLM segnala la prossima risposta con un tool e fa il prefetch) | paper + codice Apache-2.0 |
| AgentZip (HKUST) | sì | no (pagine compresse) | parziale (una nuova chiamata a un tool interrompe la compressione; prefetch al ripristino) | solo paper |
| Tide (SJTU) | sì | no (pagine/arene dell'harness) | no | solo paper |
| Ambar (Meta + UT Austin) | sì (prevede la durata dell'inattività) | no (pagine: tiering + compressione) | parziale (ripristina subito solo la memoria che serve al prossimo tool) | solo paper |
| TenonAgent (Zhejiang) | sì (ai confini delle azioni) | **intero sandbox** distrutto e ricostruito dai file; i servizi in background lo bloccano | ricostruisce quando la prossima azione è pronta | solo paper |
| Uvac (Stanford) | tra un turno e l'altro | no (sposta l'intero sandbox su storage) | usa i "upcoming tool commands" per prevedere la memoria | solo paper |
| SpecBox (Beihang) | sì | no (sandbox intero) | **sì**: pre-riscalda il sandbox dai token in streaming | solo paper |
| AgentCgroup (UCSC) | per chiamata a tool | freeze via cgroup (nessun kill) | l'agente dichiara le risorse | paper + codice open source |
| devsnooze (arqa-ai) | no (20 min di inattività) | **sì, dev server** (ferma l'intero gruppo di processi) | sveglia alla prima richiesta HTTP, non all'annuncio | open source MIT, desktop |
| aft (cortexkit) | no (TTL 60 min) | **sì, language server** (attivo di default) | riavvio pigro alla richiesta successiva | open source |
| lspmux / ra-multiplex | no (5 min senza client) | sì, language server | riavvio alla connessione | open source |
| Blaxel / Freestyle / CubeSandbox / GKE | pausa dell'intero sandbox (Blaxel dopo circa 15 s) | no (intera VM in pausa) | sveglia a connessione o richiesta | commerciale / open source |

**Nessuno degli elementi trovati fa tutti e tre i pezzi.** Nei 10 articoli che ho scaricato (tutto il testo HTML, cercando "language server", "LSP", "dev server", "tsserver", "watcher") **nessuno parla di language server o dev server**, a parte MemMux (desktop) e l'abstract di AgentCgroup ("reconstruct execution strategies"). TenonAgent scrive in modo esplicito che shell persistenti e servizi in background impediscono di smontare il sandbox: è proprio il buco che copre il nostro metodo a livello di processo.

---
## (A) Articoli scientifici

### A1. Ambar: Memory Management for Agentic AI Sandboxes at Scale [letto]
- arXiv 2611.35212, 25 nov 2026. Autori: Yigit Kemal Can (UT Austin), Pratyush Patel, Neha Gholkar, Hasan Maruf, Apostolos Kokolis (Meta), Jovan Stojkovic (UT Austin e Meta).
- Cosa fa: gestore di memoria "agent-aware". Sotto pressione decide quali sandbox inattivi spostare su un livello più lento (CXL/SSD), comprimere o entrambe le cose. Prevede quanto durerà l'inattività. Snapshot efficienti, tracciamento delle pagine calde, compressione su acceleratori hardware. Livello: **pagine di memoria di sandbox interi**. Non uccide processi ("Sandboxes that run a tool are never reclaimed").
- Citazione: "sandboxes execute tools in short bursts, then wait for LLM responses or user input while their memory remains stranded." / "Ambar increases the number of agents per server by 5.9x and CPU utilization by 5.0x, while limiting agent P99 latency increases by up to 6.3%."
- Codice: nessun link nell'articolo. Prodotto: nessuno annunciato. Il rischio è che diventi infrastruttura interna di Meta.
- Vicinanza: alta sull'obiettivo e sul momento (l'attesa LLM), bassa sul meccanismo (pagine, non processi). Fra i workload cita i "development containers for coding agents".

### A2. TideSand: Performance-Accurate Sandbox Multiplexing for LLM Agents [letto]
- arXiv 2611.31118, 23 nov 2026. Autori: Shulu Li, Hanchen Li, … Alvin Cheung, Edward A. Lee, Joseph E. Gonzalez, Ion Stoica. Affiliazioni: UC Berkeley, Harbor Framework, Georgia Tech, Stanford.
- Cosa fa: scheduling per chiamata a tool; "speculative swapping", cioè sposta in swap la memoria dei sandbox in attesa dell'inferenza e la riporta prima del tool successivo; "selective rollback" con checkpoint dell'intero container. Livello: **pagine** (swap tramite il kernel) e intero container per il rollback.
- Citazioni: "For each selected sandbox, the scheduler asks the kernel to reclaim 80% of the sandbox's resident memory to swap, without stopping its processes." / "The LLM proxy tells the scheduler when that moment comes: the next tool-bearing model response signals that the agent is about [to call a tool]" / "TideSand achieves 3.8-10x higher throughput than strict reservation".
- Codice: https://github.com/TideSand/tidelet (Apache-2.0; al 26/11 aveva 1 stella e 10 commit). È un daemon per sandbox (containerd/runc, cgroup v2, fork, proxy verso l'API del modello).
- Azienda: nessuna nominata. Gruppo Stoica/Gonzalez (Sky Lab, da cui sono nate Databricks e Anyscale): rischio spin-off da tenere d'occhio, non verificato.
- Vicinanza: **è il più vicino a "riavvio sull'annuncio del tool"**: usa già il segnale del proxy LLM. Differenza: non ferma i processi, li manda in swap. Si attiva solo sotto pressione di memoria.

### A3. Tide: Reclaiming Phased Memory in Agent MicroVMs [letto]
- arXiv 2609.40082, 30 set 2026. Yiyang Wu, Chengfan Liao, Jinyu Gu, IPADS, Shanghai Jiao Tong University.
- Cosa fa: l'harness dichiara l'"intento" di memoria di ogni fase. Con "arene" allineate a huge page, un allocatore nel kernel guest e un'estensione dell'hypervisor (Firecracker), l'host recupera la memoria direttamente. Durante l'attesa del modello l'harness va in pageout; l'arena del tool viene distrutta quando il tool esce. Livello: **pagine / regioni della VM**.
- Citazioni: "Our key insight is that the harness already knows each phase's memory intent" / "On six Terminal-Bench tasks running on OpenCode, OpenClaude, and Codex, Tide reduces total backing memory by 45.3%, 41.0%, and 34.2%".
- Codice: nessuno. Prodotto: nessuno.
- Vicinanza: media. Stessa intuizione ("l'harness sa cosa succede"), ma lavora sulle pagine e non riavvia i processi.

### A4. AgentZip, "Memory Compression for High-Fanout Agent Sandboxes" [letto]
- arXiv 2609.11294, 10 set 2026. Mengming Li, Ceyu Xu, Qijun Zhang, Jiangnan Yu, Xiangfeng Sun, Haohui Mai, Zhiyao Xie, tutti HKUST.
- Cosa fa: compressione delle pagine relativa al template e fra sandbox diversi (userfaultfd, dizionari zstd); la compressione costosa avviene durante l'attesa LLM; prefetch al ripristino. Usa Zeroboot (fork CoW di Firecracker). Livello: **pagine**.
- Citazione: "AgentZip reduces sandbox-owned memory by up to 8.7x, compared with 2.1x for the Linux configuration." / "It further aligns expensive compression with LLM waiting periods".
- Codice: nessuno. Prodotto: nessuno. Lo stesso gruppo HKUST ha scritto anche TomasuLLM (A13).
- Vicinanza: copre la parte "comprime il resto" del nostro metodo, ed è il riferimento da battere su quella.

### A5. TenonAgent: Virtualizing Execution Residency for Memory-Oversubscribed LLM Agents [letto]
- arXiv 2611.00051, 11 ott 2026. Yifan Zhang, Xinkui Zhao, … Chang Liu, Zhejiang University.
- Cosa fa: separa l'agente logico dal sandbox fisico. Ai confini delle azioni, se il punto è "restart-safe", salva un record di recupero, **distrugge il sandbox** e lo ricrea dall'ambiente base ripristinando i file. Durante l'esecuzione un gate sched_ext rallenta i sandbox. Livello: **intero sandbox (container o Firecracker)**.
- Citazione: "TenonAgent virtualizes sandbox residency by decoupling the logical agent's lifetime from its physical execution environment." / "achieves a 100% task success rate in bursts reaching an 8.6x memory oversubscription ratio".
- Punto chiave per noi: l'articolo dice che shell persistenti e servizi in background **impediscono** lo smontaggio restart-safe, quindi un flusso con un server in background resta residente. Il nostro metodo (fermare e riavviare proprio quei servizi) è complementare.
- Codice: nessuno.
- Vicinanza: alta sull'idea "ricostruire dai file", ma alla granularità del sandbox intero.

### A6. SpecBox: Speculative Sandbox Scheduling for Efficient LLM Agent Serving [letto]
- arXiv 2607.23933 (v2 5 ago 2026, v1 27 lug). Yihui Zhang, Tianyu Wo, … Renyu Yang. Beihang University, University of Leeds, University of Sydney.
- Cosa fa: pre-riscalda i sandbox (container/microVM dei server MCP) leggendo i token in streaming (router per parole chiave e semantico); prefetch probabilistico su un grafo di dipendenze. Livello: **sandbox interi**.
- Citazione: "identifies pending tool execution demands mid-LLM token generation and fully overlaps sandbox bootstrapping with model inference" / "cuts P99 end-to-end latency by up to 2.9x … while slashing peak memory consumption by 45.9%".
- Codice: nessuno.
- Vicinanza: **è il precedente più vicino per il pezzo "riavvio pre-caldo quando il modello annuncia il tool"**, ma applicato a sandbox interi e non ai processi dentro il sandbox.

### A7. DeltaBox: Millisecond-Scale Sandbox Checkpoint and Rollback for Stateful AI Agents [letto]
- arXiv 2605.22781 (v3), ATC 2026. Yunpeng Dong, … Yubin Xia, Haibo Chen. SJTU + Huawei.
- Cosa fa: checkpoint e rollback incrementali di file (DeltaFS su overlayfs) e processi (fork da un template congelato + CRIU incrementale). Livello: **file + processi** (per rollback e fan-out, non per risparmiare RAM durante l'attesa).
- Citazione: "instead of full duplication, a sandbox should only duplicate the changes between consecutive checkpoints" / "hides its checkpoint work (10.83 ms) under inference and rolls back in a mean 1.86 ms".
- Codice: https://github.com/delta-box (open source). Prodotto: possibile uso interno Huawei, non verificato.
- Vicinanza: bassa, ma il meccanismo (fork da un template caldo) può servire per il nostro "riavvio pre-caldo".

### A8. Uvac: Resource-Curve-Driven Predictive Scheduler for Agentic AI Sandboxes [letto], NUOVO
- arXiv 2612.13915, 8 dic 2026. Nevena Stojkovic, Audrey Cheng, Christos Kozyrakis, Stanford University.
- Cosa fa: scheduler di cluster. Prevede la curva di memoria a partire dalle esecuzioni precedenti e dai **comandi tool in arrivo**; fra un turno e l'altro recupera memoria spostando i sandbox inattivi su storage condiviso. Livello: **sandbox interi** e posizionamento nel cluster.
- Citazione: "memory demand is partly predictable from prior task executions and upcoming tool commands" / "Between turns, Uvac reclaims memory occupied by idle sandboxes by moving them to shared storage." / "+43% throughput … with no OOM kills".
- Codice: nessuno. Cita TideSand, AgentZip e Ambar come lavori concorrenti, quindi il campo è affollato.
- Vicinanza: media-bassa (cluster, fra un turno e l'altro).

### A9. Yucca, "Life in the Fast Lane: Scaling Agent Sandboxes with Cross-Node Fan-Out" [letto], NUOVO
- arXiv 2612.14394, 9 dic 2026. UC San Diego + Samsung Semiconductor (Steven Swanson, Yufei Ding).
- Cosa fa: fork di microVM fra nodi diversi su CXL. Livello: memoria dei sandbox. Citazione: "Yucca achieves remote forks in 40--90 ms, outperforming E2B with DFS by 12.1--243.9x". Codice: nessuno.
- Vicinanza: bassa (fork, non attesa LLM).

### A10. Crab: A Semantics-Aware Checkpoint/Restore Runtime for Agent Sandboxes [letto], NUOVO
- arXiv 2604.28138, 30 apr 2026. Tianyuan Wu, Chaokun Chang, Lunxi Cao, Wei Gao, Wei Wang, HKUST.
- Cosa fa: un ispettore eBPF classifica gli effetti di ogni turno sul sistema operativo e decide se e quanto fare checkpoint; sovrappone il C/R all'attesa LLM. Livello: sandbox (file + processi), per la tolleranza ai guasti.
- Citazione: "over 75% of agent turns produce no recovery-relevant state" / "overlaps C/R with LLM wait time". Codice: https://github.com/open-agent-infra/crab (dai risultati di ricerca; repo non aperto).
- Vicinanza: bassa sull'obiettivo; utile l'idea di classificare via eBPF cosa è ricostruibile.

### A11. AgentCgroup: Understanding and Controlling OS Resources of AI Agents [letto], NUOVO
- arXiv 2602.09345 (v3 22 lug 2026). Yusheng Zheng, Yiwei Yang, Andi Quinn (UC Santa Cruz), Jiakun Fan, Quanzhi Fu (Virginia Tech), Wei Zhang (UConn).
- Cosa fa: cgroup gerarchici allineati alle chiamate a tool, enforcement nel kernel (sched_ext, memcg_bpf_ops); sotto pressione "throttling via memory.high delays, then freezing via cgroup.freeze, rather than termination"; protocollo con cui l'agente dichiara le risorse. Livello: **processi per singola chiamata a tool** (freeze, non stop e riavvio).
- Citazioni: "memory, not CPU, is the concurrency bottleneck; memory spikes are tool-call-driven with up to 15.4x peak-to-average ratio" / "OS-level execution … accounts for 55-60% of end-to-end task latency".
- Codice: https://github.com/eunomia-bpf/agentcgroup (open source; il gruppo eunomia-bpf fa anche bpftime). Solo un prototipo valutato su trace replay.
- Vicinanza: media. Granularità di processo e intento dichiarato dall'agente, ma congela invece di fermare e ricostruire, e non punta all'attesa LLM.

### A12. MemMux: Runtime Verification and Honest Resource Attribution for Fleets of Parallel Coding Agents [letto], NUOVO
- arXiv 2610.07257, 5 ott 2026, workshop NeurIPS 2026. Sumanyu Muku (singolo autore).
- Cosa fa: daemon locale in Rust per flotte di agenti su una workstation. Attribuisce la PSS per agente e ha una "pressure ladder": "reclaim escaped children, hibernate the lowest-priority idle task, recycle the largest provider, and … terminate the lowest-priority tree, but only after persisting a checkpoint of the victim's Git state". Livello: **alberi di processi per agente** (desktop).
- Citazione: "When ten agents each spawn language servers, test runners, and browsers, no standard tool … can say how much memory belongs to which agent".
- Codice: https://github.com/sumanyumuku98/MemMux (MIT).
- Vicinanza: media-bassa. Lavora sui processi e nomina i language server, ma sul desktop, per agente intero e senza legame con l'attesa LLM.

### A13. Altri articoli collegati (vicinanza bassa) [solo abstract salvo dove indicato]
- **TomasuLLM** (arXiv 2609.38201, HKUST, 22 set 2026): esegue in anticipo le chiamate a tool future in sandbox CoW. Velocità, non memoria.
- **PASTE, "Parallelizing Tool Execution and LLM Generation"** (arXiv 2603.18897, mar 2026): esecuzione speculativa dei tool mentre il modello genera, -43.5% sul tempo dei task. Latenza.
- **SandWeaver** (arXiv 2612.11230, ETH Zurich, 7 dic 2026): servizio di sandbox per RL, separa i comandi interattivi dalla verifica, risorse dinamiche. "+34% throughput per dollar over AgentEnv". [letto: affiliazione]
- **BunshinRL** (arXiv 2611.10453, UCSD + GenseeAI, 7 nov 2026): fork di workspace completi con CRIU e modulo kernel, "reduces peak memory by up to 43%". GenseeAI è un'azienda: possibile prodotto, non verificato. [letto: affiliazione]
- **TimeTravelContainer** (arXiv 2611.32255, NVIDIA, 24 nov 2026): fork live rootless dei container, "31–72% memory reduction"; codice github.com/NVlabs/TimeTravelContainer.
- **ForkTide** (arXiv 2612.01191, 1 dic 2026): posizionamento dei sandbox in ramificazione.
- **CUA-Sandbox** (arXiv 2609.32750, sett 2026, NUS e altri): runtime condivisi + capsule di stato private, "9.2x reduction in per-environment memory". È l'idea "condividere il processo caro", come drey, ma per app GUI.
- **DeepSeek DSec** (arXiv 2609.22978, DeepSeek, 19 set 2026): piattaforma di produzione, "combines memory sharing, reclamation, and CPU scheduling for high-density execution", circa 3M sandbox al giorno, 380k concorrenti. Interna.
- **Sandman** (arXiv 2610.39711, Amazon, 29 ott 2026): servizio di sandbox per RL in produzione, "We will open-source Sandman's daemon, provider and pool".
- **TrEnv-X** (arXiv 2509.09525, Tsinghua e altri, TOCS): sandbox riutilizzabili e template di memoria su CXL/RDMA; sugli agenti "memory usage by 61% compared to … E2B".
- **AgentSysBench, "From LLM Inference to Agentic Workloads"** (arXiv 2608.15127, HKUST + Alibaba, 15 ago 2026): "sandbox working-set memory peaking at 28 GB per session"; "state offloading reduces memory usage by 4.6x". [letto]
- **Aries** (arXiv 2607.29069, Edimburgo, Microsoft e altri, 31 lug 2026): "tool sandboxes alternate between long idle periods and short resource bursts, while current snapshot-based state management makes aggressive suspension costly" e "snapshot-based suspension remains economically infeasible". È un **argomento a nostro favore**: sospendere l'intero sandbox via snapshot costa troppo per pause brevi. Codice github.com/hyscale-lab/aries. [letto]
- **GitHub Copilot traces** (arXiv 2608.00101, Microsoft, 30 lug 2026): "nearly 1:1 coupling between LLM calls and tool execution"; predittore di inattività che "captures 87-89% of total idle time". Dato utile per il mercato.
- **The Rollout Infrastructure Tax** (arXiv 2607.01415, Daytona: Ivan Burazin, 1 lug 2026): costi delle sandbox per RL.
- **Toward Systems Foundations for Agentic Exploration** (arXiv 2510.05556, Columbia, ott 2025): CRIU è troppo lento per il branching.
- **HiveMind** (arXiv 2604.17111): proxy per i rate limit, nessun nesso con la memoria.

### A14. Desiccant (EuroSys 2024) [metadati Crossref; PDF irraggiungibile]
- Titolo esatto: "Characterization and Reclamation of Frozen Garbage in Managed FaaS Workloads", EuroSys '24 (22 apr 2024). Ziming Zhao, Mingyu Wu, Haibo Chen, Binyu Zang (IPADS SJTU). DOI 10.1145/3627703.3629579.
- Cosa fa: recupera la memoria "spazzatura" (heap di runtime gestiti, JVM e Node) delle istanze serverless congelate. Artefatti: github.com/SJTU-IPADS/Desiccant-artifacts (OpenJDK 8u322, Node 14.20, OpenWhisk modificati). Livello: heap del runtime dentro i processi congelati.
- Il numero chiave non l'ho verificato (PDF non raggiungibile: errore 502 del proxy).
- Vicinanza: bassa per gli agenti; rilevante per l'idea Java (GC su processi inattivi).

---
## (B) Strumenti che fermano o condividono language server e dev server

### B1. aft, Agent Foundational Toolkit (cortexkit/aft) [letto: codice del crate 0.73.0, 11 dic 2026; PR #1179 NON aperta, GitHub bloccato]
- Strumenti per agenti basati su tree-sitter con gestione degli LSP. Nel codice `aft-engine-0.73.0/src/runtime_drain.rs`: "Reap individually idle language servers, also releasing all unused clients when the standalone runtime is idle. The daemon supplies each root's last tool-call activity timestamp." Default in `aft-base`: `lsp_idle_minutes = 60`, `lsp_idle_shutdown = true`.
- Livello: **processi language server**, arresto dopo un TTL di inattività basato sull'ultima chiamata a tool. Riavvio pigro alla richiesta successiva. Nessun pre-riscaldamento sull'annuncio.
- Open source (licenza non verificata), con rilasci quasi giornalieri. Vicinanza: alta sul "cosa" (ferma gli LSP), bassa sul "quando" (60 minuti, non i 5-30 s dell'attesa LLM).

### B2. Serena, issue #2250 "Optional idle shutdown of language servers" [letto]
- Aperta il 2 nov 2026 da isaac-jordan, etichetta "internal discussion", nessuna risposta dei maintainer. Il CHANGELOG di Serena non contiene ancora un idle shutdown (verificato con grep).
- Dati dell'autore: Serena su 3 repo passa da 0.5 GB a 3.3 GB + 6.2 GB di language server; 5 sessioni inattive tengono circa 30 GB (stima dell'autore, non verificata).
- Citazione: "Serena MCP server keeps its language servers running for the whole client session". Proposta: `ls_idle_shutdown_minutes`.
- Vicinanza: prova della domanda; la soluzione proposta è a minuti.

### B3. drey (mario/drey) [letto: README]
- "One language server per workspace, shared by every client." Daemon con shim stdio, condivide un rust-analyzer fra Claude Code, Codex ed Helix; scambia lo stato dei documenti non salvati per ogni client. Apache-2.0, © 2026 Mario Đanić. Stato: "Early".
- Dato: due sessioni di Claude Code = 3208 MB + 4225 MB di rust-analyzer, cioè "7.4 GB to answer questions about one copy of one codebase".
- Livello: **condivisione** dei processi, non arresto. Vicinanza: media (stesso target, metodo diverso e complementare).

### B4. lspmux (ex ra-multiplex) [letto: README su Codeberg]
- "allows multiple LSP clients (editor windows) to share a single language server instance per workspace". Config: `instance_timeout = 300` ("connected will get killed to save system memory"). Pacchetto collegato: lspmux-rust-analyzer. Usato da oh-my-pi (pi-coding-agent ha `src/lsp/lspmux.ts`, dai risultati di ricerca).
- Livello: condivisione + kill dopo 5 minuti senza client. Open source.

### B5. devsnooze (arqa-ai/devsnooze) [letto: README], NUOVO, il più vicino a livello di processo
- "Dev servers that sleep when nobody looks at them." Plugin per Claude Code + CLI npm. Un proxy (circa 40 MB) tiene la porta; il dev server parte alla prima richiesta HTTP; dopo 20 minuti senza richieste viene fermato l'intero gruppo di processi; i ping HMR non lo svegliano; se supera 4 GB viene riavviato pulito.
- Dati: "awake, one page compiled 2.0 GB | asleep (proxy only) 42 MB | wake-up on next request ~12 s (cold compile)". "each forgotten `next dev` grows to 3–5 GB".
- MIT, zero dipendenze, macOS/Linux. arqa-ai sembra un'organizzazione o azienda: non verificato.
- Vicinanza: **alta sul meccanismo** (ferma un processo ricostruibile e lo riavvia su richiesta), ma desktop, 20 minuti, risveglio freddo (12 s) e nessun legame con l'attesa LLM o l'annuncio del tool. Cita altri "orphan cleaner": zclean, cc-reaper, proc-janitor, devclean.

### B6. Altri strumenti desktop simili [letto: README salvo dove indicato]
- **wakeman** (joudbitar/wakeman, ex lazydev): proxy locale che "starts dev servers when you open their URL, stops them when idle". Desktop.
- **herdr-agent-sleep** (plopoyop) e **herdr-sleep** (Pepsit36): mettono a dormire **interi agenti** (Claude Code o Codex) dopo 5-15 minuti e li riprendono con `--resume`. Livello: agente intero.
- **agentbox** (leciric/agentbox, MIT): app con un container Linux per agente. PR #481 "idle agents can give their memory back: frozen and swapped out while idle" e #482 "pause whole agents when memory runs short" [non verificato: solo titoli delle PR].
- **coder/agent-tty** issue #337 "freeze a session's program group atomically (cgroup freezer)" [non verificato: titolo].
- **lowdefy PR #2547** "Hub stops idle dev servers by last use" [non verificato: titolo].
- **siteorigin/builder PR #1304** "perf(runtime): give the dev server's memory back once it goes quiet" [non verificato: solo titolo, pagina GitHub bloccata]. Da riaprire: se è un builder AI lato server, è un caso d'uso diretto.
- **rimio-ai/rimz PR #2033** gestione degli LSP fra checkout e fork [non verificato].
- **kubernetes-sigs/agent-sandbox issue #1237** "In-sandbox Guest Agent for consistent snapshot/resume (freeze, fsfreeze…)" [non verificato].
- **openma-ai/mabox issue #94** "Per-cgroup zram compressed memory overcommit" [non verificato].

### B7. Claude Code e plugin LSP [non verificato: le pagine claudeissues.com e GitHub non si aprivano]
- Titoli trovati: #35276 "[Feature Request] Add idle timeout configuration for LSP servers"; #87301 "typescript-lsp: tsserver spawned with no memory cap (one per session) — runaway instance reached 61.5 GB"; #64276 "LSP client never sends textDocument/didClose, leaking language-server resources until OOM"; #62341 "LSP tool spawns new kotlin-lsp JVM per invocation"; #39675 "Subagent and MCP server processes are not reclaimed". Stato delle issue e risposte di Anthropic: non verificati.
- Valore: prova pubblica del problema della memoria degli LSP negli agenti.

### B8. Lovable OJ (lovablelabs/oj) [letto: blog + README]
- Blog del 15 set 2026, Raphael Amorim (Lovable). Dev server in Rust compatibile con Vite. Licenza MIT (README). Citazioni: "OJ serves these apps on a third to an eighth of Vite's memory"; nel sandbox Lovable "roughly 6.5x less memory than node/Vite"; nel README "2.5x less than default dev at 1k to 6.6x less at 10k". Avvio a caldo: 39 ms, 42 MB RSS. Lovable fa girare "around a million sandboxes a day".
- Effetto su di noi: **sostituto parziale** (meno memoria da risparmiare sul dev server Vite di Lovable) e insieme **abilitante** (riavvio in 39 ms: fermare e riavviare diventa quasi gratis). Il numero "6.5x" è confermato.

---
## (B-bis) Pausa dell'intero sandbox: alternativa diretta al nostro metodo
Se una piattaforma mette in pausa l'intera VM in circa 20 ms, libera tutta la RAM durante l'attesa e non serve fermare i singoli processi. Va detto in modo onesto.
- **Blaxel** [non verificato, dal blog di Freestyle, letto]: "automatically enter standby after roughly fifteen seconds without an active connection … resume times under 25 milliseconds". Si basa sulla connessione, non sull'attesa LLM.
- **Freestyle** [letto: blog del 14 set 2026]: pausa e ripresa esplicite "in the low tens of milliseconds"; la VM in pausa libera la riserva di calcolo.
- **CubeSandbox (Tencent)** [letto: benchmark di terzi, 17 lug 2026]: "Warm resume ~20 ms", con la memoria scritta su disco.
- **GKE Agent Sandbox + Pod snapshots** [letto: blog Google, 30 lug 2026]: "checkpoint (freeze) them to persistent storage … resume … in milliseconds"; 274 agenti per nodo contro 61 di partenza.
- **Google Cloud Workstations "Agent-optimized development"** [letto]: IdleAction.SUSPEND + script di keep-alive che l'agente chiude "when waiting for user input".
- **Alibaba ACS Agent Sandbox** [letto]: ibernazione e risveglio via E2B SDK, probe, timer o traffico (doc aggiornata all'8 ott 2026).
- **E2B runtime issue #3823** "Proposal: inference-/idle-aware auto-pause to reclaim idle sandbox memory before EndTime" [non verificato: solo il titolo, GitHub a limite]. **Va riaperta**: se E2B la implementa, fa la parte "durante l'attesa" a livello di sandbox intero.
- Argomento contrario a nostro favore: Aries (A13) scrive che la sospensione via snapshot "remains economically infeasible" per pause aggressive; Ambar e TideSand esistono proprio perché la pausa completa costa (I/O, ripristino). Il nostro metodo non scrive su disco i GB dei processi ricostruibili, li butta. Non l'ho verificato con un esperimento.

---
## (C) Aziende commerciali di ottimizzazione della memoria
Nessuna vende oggi un prodotto per i sandbox degli agenti a livello di processo (nessun risultato trovato). Stato verificato con ricerche (titoli e snippet; pagine aperte dove indicato).
| Azienda | Stato (fonte) | Modello copiabile / rischio di ingresso |
|---|---|---|
| MEXT | Acquisita da AMD, giugno 2026 (blog AMD "AMD Acquires MEXT…", TrendForce 16/06/2026) [non verificato nel testo] | Tiering predittivo flash come DRAM, software Linux non open source (Phoronix, titolo). Rischio: AMD lo mette negli host dei sandbox |
| Granulate | Chiusa da Intel, ott 2024 [letto: Globes] | Ottimizzazione runtime senza modifiche al codice, pagata a risparmio |
| Kubecost | IBM, set 2024 (TechCrunch) | FinOps |
| StormForge | CloudBolt, 2025 | Rightsizing con ML |
| PerfectScale | DoiT, 2025 | Rightsizing K8s |
| Spot | Flexera da NetApp, chiusura mar 2025 (comunicato Flexera) | FinOps |
| ScaleOps | Serie C da $130M, valutazione >$800M, 30/03/2026 (TechCrunch) | Rightsizing automatico dei pod: **il candidato più probabile a entrare** (ha agenti e AI nel pitch) |
| Cast AI | ~$1B di valutazione (gen 2026, SiliconAngle); "container live migration" in GA su EKS | Ha già CRIU in produzione: potrebbe congelare e migrare processi |
| Zesty, Sedai | Attive (Zesty: GPU frazionate, dic 2026; Sedai: "Pod Interceptor") | Rightsizing |
| MemVerge | Spostata su MemMachine ("AI memory layer" open source, set 2025) | Ha abbandonato in parte il checkpoint di Memory Machine |
| Enfabrica | Nvidia, circa $900M (set 2025, Blocks&Files) | Pool di memoria via fabric |
| Liqid, Panmnesia, Kove, UnifabriX | Attive su CXL e pooling (FMS e OCP 2026) | Hardware/fabric, non software per agenti |
| Meta TMO/Senpai | ASPLOS 2022, in produzione a Meta; Ambar (A1) ne è l'evoluzione per gli agenti | Offloading trasparente con PSI |
| Pliant | Non trovata | — |
| zswap/zram | Nel kernel Linux | Base per "comprime il resto" |

Startup nuove nel campo dei sandbox con un pitch sul costo della memoria (YC F26):
- **Agent37** (Launch HN, 12 ott 2026) [letto]: "sandboxes … at under 10% of the cost"; gVisor per "use available host memory across sandboxes without reserving a full VM's memory"; "RAM is typically the bottleneck". Ottimizzazione della piattaforma, non dei processi.
- **Maritime** (Launch HN, 18 nov 2026) [letto]: microVM per agente; "scale-to-zero, copy-on-write over shared base images, compressed memory snapshots", orchestrazione sleep/wake.
- **Indexable** (YC): sandbox con fork istantanei [non verificato].
- Modal: $355M a $4.65B (mag 2026, TheDeepFeed); 23 aziende di sandbox mappate (articolo del 29 mag 2026, letto). Nessuna di queste vende un componente che lavora a livello di processo.

---
## Valutazione finale
1. **Il metodo esatto non esiste ancora**, né come articolo né come prodotto, per quanto ho trovato (ricerca su arXiv via API con 12 query + ricerca web).
2. **Il pezzo più vicino a livello di processo** è devsnooze (dev server) e aft/lspmux (language server): fermano e riavviano processi ricostruibili, ma a minuti (20/60/5 min), sul desktop e senza pre-riscaldamento.
3. **I pezzi più vicini sull'attesa LLM e sul segnale del tool** sono TideSand (proxy LLM → prefetch), SpecBox (pre-riscaldamento da token in streaming) e Ambar, AgentZip e Tide (recupero durante l'attesa). Tutti lavorano su pagine o sandbox interi, non sui processi.
4. **La minaccia commerciale più concreta** è la pausa dell'intero sandbox in circa 20 ms (Blaxel, Freestyle, CubeSandbox, GKE) e la possibile issue E2B #3823. L'argomento contrario è il costo di I/O e ripristino (Aries). Non l'ho verificato con un esperimento.
5. **Laboratori da seguire** (alto rischio di spin-off o di adozione): Berkeley Sky (TideSand), Meta (Ambar), HKUST (AgentZip, Crab, TomasuLLM, AgentSysBench), SJTU IPADS (Tide, DeltaBox, Desiccant), Stanford Kozyrakis (Uvac).

Da fare in un passo successivo (non fatto qui): aprire E2B #3823, aft PR #1179, siteorigin #1304 e Claude Code #35276 quando GitHub è raggiungibile.
