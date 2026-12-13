# Cosa fanno i concorrenti con la RAM delle microVM? (13/12/2026)

## Cosa ha verificato / cosa NON ha verificato

**Verificato:**
- Cosa dichiarano ScaleOps, Cast AI, le piattaforme di sandbox e i grandi cloud sulla RAM delle microVM: pagine lette.
- I "mattoni" gratis (balloon, free page reporting, swap dell'host) dalla documentazione di Firecracker, Cloud Hypervisor, Kata.

**NON verificato (o non trattato):**
- Le citazioni vengono dal riassunto di uno strumento, non dal testo originale delle pagine.
- Nessuna prova su una microVM: questa macchina non ha `/dev/kvm`.
- Se ScaleOps può mandare in swap una VM intera dall'esterno; se su Nitro il limite è la CPU e non la RAM: deduzioni.
- I numeri dei venditori; per Northflank, Beam e Namespace ho letto solo una pagina ciascuno (sotto la tabella).
- Che Google ACE usi davvero la stessa idea dei segnali; quanti clienti paghino questi servizi.

Domande di Mirko del 13/12: "Cosa vuol dire? Cosa fanno i competitors?" e "Ma ScaleOps come gestisce questo
problema?". Segue `docs/memos/microvm-fenvixd.md` (almeno 4 piattaforme medie su 7 usano microVM).

**Cosa vendiamo e a chi:** `fenvixd`, programma che libera la RAM delle sandbox degli agenti AI mentre aspettano il
modello, ad aziende che fanno girare o ospitano quelle sandbox.

Solo ricerca gratuita, niente prove su questa macchina (non ha `/dev/kvm`). Le pagine web le ho lette con uno
strumento che restituisce un riassunto della pagina: le citazioni sono quelle riportate dal riassunto [fonte]. Dove
dico "non trovato" vuol dire "non trovato in queste ricerche", non "non esiste".

## Cosa vuol dire, in parole semplici

Una microVM è un piccolo computer finto, con il suo sistema operativo, dentro il server vero. Per il server, la RAM
della microVM è un blocco unico: non vede i programmi dentro (language server, dev server). `fenvixd` oggi lavora sui
container, dove i programmi si vedono uno per uno. Nelle microVM va rifatto, ma i pezzi per farlo esistono (sotto).

## Risposta breve

1. **ScaleOps non tocca le microVM, almeno a quanto si legge.** Vende dal 26/11/2026 la liberazione della RAM degli
   agenti fermi, ma su **Kubernetes con container**: impara quando ogni agente è fermo, manda in swap le sue pagine e
   abbassa la memoria riservata del pod. Si installa con Helm, senza cambiare gli agenti: è il suo argomento di
   vendita. La sua pagina non parla di microVM, gVisor o Kata.
2. **Lo spazio non è vuoto. Non ho trovato in vendita alle piattaforme un prodotto che liberi RAM dentro una microVM
   accesa guidato dai segnali.** Chi lavora sulla RAM
   degli agenti fermi lo fa in quattro modi: **pausa o snapshot della sandbox intera** (quasi tutti, anche gratis e open
   source con Google Agent Substrate), **pausa al segnale dell'agente** (Google ACE, non ancora disponibile), **in casa**
   (E2B, Fly, DeepSeek) o **in ricerca** (Tide, AgentZip). Liberano RAM con la VM accesa E2B, Fly, DeepSeek, Google ACE,
   AWS AgentCore (dopo minuti) e VMware (tiering), ma per sé o per i propri clienti; nessuno lo vende ad altre
   piattaforme. E2B ha anche una proposta aperta di pausa "inference-/idle-aware" (#3823, `microvm-fenvixd.md`).
3. **La pausa probabilmente entra già in parte nelle attese del modello** [deduzione mia]. Le attese del modello sono
   definite di 5-30 s nel nostro `piattaforme.md` (riga 21, una definizione di lavoro, non una misura); Blaxel va in
   pausa dopo ~15 s senza connessioni e dichiara una ripresa sotto i 25 ms (riga 29). Se l'agente tiene aperta una
   connessione, la pausa potrebbe non partire. Il punto debole della pausa è il costo per entrare (noto solo per E2B:
   circa 4 s per GiB, riga 32) e la soglia di attesa prima di partire, non l'impossibilità.
4. **Anche Kubernetes si sposta verso le microVM** (AWS Nitro Sandboxes su EKS, 16/11/2026). Lì ScaleOps, come noi oggi,
   non vede dentro la VM; probabilmente può ancora mandare in swap la VM intera dall'esterno, alla cieca [deduzione
   mia, non verificato]. Ma su Nitro c'è un tetto di sandbox per nodo legato alle CPU: la RAM
   potrebbe non essere il limite [non verificato].

## 1. ScaleOps e Cast AI (gli ottimizzatori di Kubernetes)

**ScaleOps** [fonte: blog ScaleOps, 26/11/2026]:
- "moves the memory pages it isn't using to swap on the same node, which frees the RAM"; poi abbassa la richiesta di
  memoria del pod a quella attiva; al risveglio "immediately brings its memory back into RAM before work resumes".
- Serve eBPF; lo swap parte da EKS con Karpenter e crea un gruppo di nodi con swap. Si installa con Helm nei cluster
  del cliente; "without a migration project", senza cambiare codice o immagini. Come capisca che un agente è fermo:
  "learns each agentic workload's idle and burst pattern" (impara dal comportamento, il metodo non è descritto).
- Si confronta apertamente con Google **Agent Substrate**: dice che Substrate costringe a riscrivere gli agenti come
  "Actors", mentre ScaleOps no. E dice che lo swap normale di Kubernetes "reacts to memory pressure without knowing
  which workload is idle": anche per ScaleOps la differenza è sapere chi è fermo, cioè i segnali.
- Dichiara fino a **10 volte più agenti** sugli stessi server (intervista a re:Invent, 4/12/2026) [fonte di parte].
- **MicroVM, gVisor, Kata: non nominati.** Lavora sui pod e sui loro cgroup, come il nostro prototipo.
- Quindi ScaleOps "gestisce il problema" dove lo gestiamo noi oggi: i container. Con le microVM dentro i pod (Kata)
  probabilmente può ancora mandare in swap la VM intera dal cgroup del pod, ma alla cieca: non sa cosa c'è dentro e
  non può svuotare la cache dell'ospite [deduzione mia, non verificato sul prodotto]. Limite per entrambi: E2B
  dichiarava le hugepage nel 2024; se sono hugetlbfs lo swap dall'esterno non va, se sono THP sì ma con rallentamento
  (`microvm-fenvixd.md`, ostacolo 2) [non verificato quale usi oggi].
- Rispetto a noi indovina chi è fermo dal comportamento; noi usiamo i segnali dell'agente, che probabilmente
  richiedono il controllo del codice dell'agente (`rischio-ai-rifare-software.md`, riga 80, deduzione mia).

**Cast AI** [fonte: documentazione Container Live Migration]:
- Sposta i container accesi da un server all'altro senza riavviarli (CRIU), per riempire meglio i server.
- Non dichiara di ridurre la RAM degli agenti fermi. Non nomina microVM.
- È un concorrente sul "riempire i server", non sul "liberare la RAM nelle attese".

## 2. Piattaforme di sandbox e servizi dei grandi cloud

| Chi | Cosa fa con la RAM | Tipo |
|---|---|---|
| **E2B** | Svuota la memoria libera della VM prima della pausa (free page hinting, versione 2026.21); riduce la memoria alla ripresa (virtio-mem); "memory oversubscription" sui server (2026.23); raccoglie la memoria in hugepage prima della pausa (2026.25). Versioni lette sull'elenco delle release, non nelle singole pagine | in casa, **open source** (chi ospita E2B da sé lo ha gratis) |
| **Google Agent Substrate** (open source, CNCF, 1.0) | "When the turn finishes, Substrate snapshots the Actor's state to tiered storage"; ripresa "under 500 milliseconds"; dichiara 10 volte più densità. Gli agenti vanno riscritti come "Actors" (`piattaforme.md`, righe 218-220) | snapshot, **gratis** |
| **Blaxel** (Baseten) | Snapshot di RAM e processi dopo ~15 s senza connessioni (~5 s secondo la pagina prezzi); ripresa "under 25ms" (`piattaforme.md`, riga 29) | pausa breve |
| **AWS AgentCore Runtime V2** | Fa pagare solo la RAM usata; recupera la RAM liberata dall'agente "after 120 seconds" secondo la pagina prezzi, "within minutes" secondo il blog, nessuno scalino a 120 s in una misura di terzi; sospensione con snapshot "coming soon" (`piattaforme.md`, righe 25 e 119-122) | recupero lento |
| **Azure Container Apps Sandboxes** | Sospensione automatica con la memoria (`piattaforme.md`, riga 39) | pausa |
| **Daytona** | Le sandbox VM vanno in pausa con la memoria; auto-pausa dopo 60 min (`piattaforme.md`, riga 33) | pausa lunga |
| **Koyeb** (Mistral) | "Light Sleep": snapshot della VM, risveglio ~200 ms, inattività rilevata con eBPF (`piattaforme.md`, riga 45) | pausa breve |
| **Tensorlake, Freestyle, Morph, CodeSandbox** | Pausa con memoria e processi, dopo un tempo configurabile (`piattaforme.md`, righe 41-47) | pausa |
| **Fly** | Balloon sui server sotto pressione; un cliente si lamenta di rallentamenti | in casa |
| **DeepSeek DSec** | Balloon con free page reporting, −21,2% di memoria (`piattaforme.md`, riga 230) | uso interno |
| **DigitalOcean MicroVMs** (Firecracker) | Pausa con memoria dopo 5 min di base, non disattivabile (`piattaforme.md`, riga 38); "consumes compute only while it is running" | pausa lunga |
| **Unikraft** (Firecracker) | Spegne gli agenti fermi e li riprende in ~10 ms; dichiara "hundreds of thousands" di VM addormentate per server | pausa |
| **Google ACE** (microVM) | Al segnale "nessun comando o lavoro in background in corso", appena il modello inizia a pensare: "fast checkpoint-and-restore"; pagine uguali tenute in una sola copia; "active memory reclaim and compression". Nessun numero sui tempi. Anteprima annunciata, non ancora disponibile | segnale + pausa |
| **GKE Agent Sandbox** (gVisor) | Snapshot degli agenti fermi su disco; Google dichiara fino a 3,5 volte più agenti | pausa |
| **Fly Sprites** (Firecracker) | Fa pagare la RAM "effettivamente usata" e mette in pausa dopo ~30 s, ripresa 100-500 ms (`piattaforme.md`, riga 30); come recuperi la RAM non l'ho trovato | pausa + in casa |
| **AWS Lambda MicroVMs** | Riparte da snapshot Firecracker; più VM condividono lo stato iniziale; pausa con memoria dopo almeno 60 s (`piattaforme.md`, riga 27) | snapshot + pausa |
| **PandaStack** | Snapshot e cancellazione della VM ferma, memoria condivisa in copy-on-write | snapshot |
| **Vercel Sandbox** | Fa pagare al cliente tutta la memoria riservata, "including idle time" | niente (la paga il cliente) |
| **Modal** | Snapshot di memoria, ma lo snapshot chiude la sandbox (`piattaforme.md`, riga 34); la VM sandbox è opzionale | snapshot |

Numeri dichiarati dai venditori, non verificati da noi. Cercati al 4° giro (13/12 sera), una pagina ciascuno:
- **Northflank** (microVM Kata o Firecracker, `northflank.com/product/sandboxes`): la pausa è a mano e "ends any
  running processes"; scalare a zero ha "the same billing effect". Niente su liberare RAM a sandbox accesa
  (documentazione "Configure and manage sandboxes").
- **Beam**: le VM si mettono in pausa dopo N minuti fermi e la pausa "keeps both" (memoria e disco); per le sandbox
  lo snapshot della memoria è un'azione a mano (`docs.beam.cloud/v2/sandbox/snapshots`). Niente su liberare RAM a
  sandbox accesa.
- **Namespace**: "gives every agent a full VM"; la pagina non parla di memoria, pausa o snapshot.
Nessuno dei tre cambia la conclusione del punto 2 sotto: tutti fermano o mettono in pausa, nessuno dichiara di
liberare RAM dentro una VM accesa guidato dai segnali.

## 3. I mattoni gratis (chiunque li può usare, anche noi)

- **Firecracker 1.14** (17/12/2025): free page reporting, free page hinting e virtio-mem. Il reporting "can only be
  enabled pre-boot" e lo hinting è in anteprima; la doc avvisa che il driver dentro la VM non è affidabile
  (`piattaforme.md`, riga 225). Per usarlo serve cambiare la configurazione della VM del cliente.
- **Cloud Hypervisor**: virtio-mem come metodo di base (25/11/2026).
- **Kata**: `reclaim_guest_freed_memory`, spento di base (`piattaforme.md`, riga 227).
- **QEMU**: Red Hat sta lavorando al "memory tiering" per le VM (KVM Forum 2026), ancora lontano da un prodotto.
- **VMware** vende già il tiering su NVMe per le VM (vSphere 8.0 U3), ma per le VM aziendali, non per gli agenti.
- **MEXT** (AMD): la pagina non dice se funziona dentro o sotto le VM [non verificato].

Limite comune: questi mattoni restituiscono solo memoria **libera o fredda**. Nessuno spegne un programma acceso che
tiene RAM (un dev server, un language server), né lo congela o lo manda in swap guidato dai segnali dell'agente
(`piattaforme.md`, riga 229, dedotto dalle documentazioni). È il pezzo che `fenvixd` aggiunge.

## 4. La ricerca (non sono prodotti)

Tide (34-45% di memoria in meno su Firecracker), AgentZip (compressione durante le attese, fino a 8,7 volte),
Ambar (Meta, 5,9 volte più agenti), TideSand (open source, solo container). Dettagli in
`docs/memos/agenti-modo-diverso.md`. Nessuno di questi risulta in vendita.

## 5. Cosa significa per Fenvix

1. **Il problema è riconosciuto dai grandi**: Google (ACE, Substrate, GKE), AWS (AgentCore), ScaleOps, E2B, Meta,
   DeepSeek ci lavorano. Che qualcuno **paghi un terzo** per questo è dimostrato poco: ACE è un annuncio, ScaleOps
   dice di vendere a clienti che pagano ma da soli 17 giorni (`rischio-ai-rifare-software.md`, riga 90), il resto è
   ricerca o uso interno [non verificato quanti paghino].
2. **Il concorrente principale è la pausa della sandbox intera.** Con le attese del modello di 5-30 s
   (`piattaforme.md`, riga 21) chi va in pausa presto e riprende in fretta (Blaxel, Substrate, ACE) ne prende già una
   parte. La pausa costa all'entrata (E2B: ~4 s per GiB) e all'uscita: il preavviso prima della chiamata a strumento
   è di 1,2 s di mediana (`lab/exp8-tracce/RISULTATI.md`, riga 31), e basta in circa il 40-55% dei casi (stesso file,
   riga 38). Attenzione: quando il preavviso non basta, il nostro risveglio costa 0,44-0,77 s (prova 4b, stesso file);
   Blaxel dichiara 25 ms per la ripresa [dato del venditore]. **Il nostro spazio possibile è liberare RAM con la sandbox accesa** dove la pausa costa troppo per
   entrare: sandbox grandi (E2B ~4 s per GiB), attese sotto la soglia della pausa (~15 s per Blaxel), programmi in
   background che impediscono la pausa. Non è ovvio che sia nostro: va dimostrato con i numeri contro la pausa
   [non misurato].
3. **Google ACE è il concorrente più vicino all'idea dei segnali**: Google scommette sulla stessa idea [non verificato
   che qualcuno paghi; nessuna data di uscita]. Dorme solo quando non ci sono "background tasks in flight": con un dev
   server acceso potrebbe non dormire mai [deduzione mia, non verificato]; ma fa anche recupero e compressione
   continui, quindi il buco è più piccolo di così. Il nostro campo è **chi non è su Google** [deduzione mia: AWS e Azure
   potrebbero fare lo stesso].
   **Una cosa da imparare da ACE:** il segnale "dormi" lo dà **la sandbox stessa** ("the sandbox signals that no
   active commands or background tasks are in flight"), non il codice dell'agente. Un segnale preso dal lato della
   piattaforma (i comandi in corso dentro la sandbox) non richiede di toccare il codice dell'agente: potrebbe superare
   il rischio 2c (`rischio-ai-rifare-software.md`, riga 80), proprio per le piattaforme che ospitano agenti di altri.
   **Non è un'idea nuova:** è già in `tabella-di-marcia-revisione-ceo.md` (riga 24, "capire l'attesa dal traffico"),
   TideSand la fa con un proxy davanti al modello (`agenti-dopo-prova1.md`, riga 77), ed è **già nel piano v1** come
   sorgente (2), "traffico verso la sandbox" (`fenvixd-v1-piano.md`, riga 88). ACE conferma la scelta del piano
   [non verificato che funzioni per noi: va misurata].
4. **Il secondo concorrente è "lo faccio da solo, gratis".** E2B lo fa in casa ed è open source; Substrate è gratis.
   Alle piattaforme medie si vende solo se battiamo questi con i numeri [non verificato].
5. **ScaleOps è forte sui container, più debole sulle VM.** Se le sandbox su Kubernetes passano a microVM (AWS Nitro
   Sandboxes, Kata) o gVisor (GKE), il suo metodo vede meno (agisce alla cieca sulla VM intera) [deduzione mia]. Ma su Nitro la somma delle vCPU delle sandbox di un nodo non può superare 5 volte
   le vCPU del nodo, dimezzato sui tipi con CPU in overcommit, e non c'è snapshot né migrazione (InfoQ): lì la RAM
   potrebbe non essere il limite [non verificato]. Non è un buco sicuro, è da controllare.
6. **La strada concreta sulle microVM è già nel piano v1.** Mirco ha deciso il 13/12 alle 17:56 che "le microVM sono
   un obiettivo" (`fenvixd-v1-piano.md`, righe 18-19): la prova della strada A su Kata è dentro la tappa T5 (riga O6,
   riga 47), il prodotto microVM è in v2 (T7, sezione 4). Dal memo `microvm-fenvixd.md`: **strada A**, `fenvixd` fuori dalla VM manda in
   swap la memoria della VM intera al segnale "dormi" (per esempio con `memory.reclaim` sul cgroup della VM);
   **strada B**, dentro la VM l'ospite restituisce la memoria libera con free page reporting, balloon o virtio-mem.
   Attriti: per la B il reporting va acceso prima dell'avvio della VM (configurazione del cliente) e serve un
   programma nostro nell'immagine della VM; per la A le hugepage (sopra). Altri l'hanno fatto in ricerca su Firecracker
   (Tide, AgentZip, DSec); **noi** non l'abbiamo provato su una VM vera: serve KVM.

## 6. Prossimo passo

Nessun passo nuovo da questo memo: la prova sulle microVM è già pianificata in `fenvixd-v1-piano.md` (T5: strada A
su Kata su un nodo GKE con virtualizzazione annidata, 85-203 $ + IVA; T7: Firecracker su server Hetzner AX42 con KVM,
129-182 € + IVA, più 60-100 € + IVA per la macchina di T6 e T8). Entrambe le spese aspettano il sì di Mirco al piano.

## Fonti

- ScaleOps, blog 26/11/2026: https://scaleops.com/blog/agentic-workload-optimization-autonomous-orchestration-for-bursts-failures-and-idle-time/
- ScaleOps, intervista re:Invent 4/12/2026: https://dealroom.co/news/talk-hjSF0LGo3Bk-scaleops-packs-up-to-10x-more-ai-agents-onto-the-same-nodes/
- Cast AI, Container Live Migration: https://docs.cast.ai/docs/clm-overview
- E2B, note di versione: https://github.com/e2b-dev/infra/releases
- Balloon e virtio-mem (E2B, Firecracker 1.14, Cloud Hypervisor): https://agentconn.com/blog/balloon-vs-virtio-mem-agent-sandboxes/
- Fly, forum: https://community.fly.io/t/virtio-balloon-overcommit-causing-severe-memory-thrashing-on-8-cpu-8gb-firecracker-vms/27124
- DigitalOcean MicroVMs: https://digitalocean.com/blog/microvms-for-agents
- Unikraft: https://unikraft.com/blog/ai-sandboxes-at-scale.md e https://www.infoq.com/news/2026/03/qcon-million-sandboxes-server
- Google ACE: https://cloud.google.com/blog/topics/ai-infrastructure/agent-compute-engine-deep-dive e https://pub.towardsai.net/how-googles-agent-compute-engine-puts-an-agent-s-sandbox-to-sleep-between-tool-calls-d743cd0eab8d
- GKE Agent Sandbox: https://itbrief.com.au/story/google-cloud-boosts-ai-agent-density-with-gke-sandbox
- AWS Lambda MicroVMs: https://docs.aws.amazon.com/lambda/latest/dg/microvms-images-snapshots.html
- AWS Nitro Sandboxes su EKS: https://infoq.com/news/2026/11/aws-nitro-sandboxes-eks
- PandaStack: https://www.pandastack.ai/blog/microvm-density-economics/
- Vercel Sandbox, prezzi: https://vercel.com/docs/sandbox/pricing
- Modal: https://modal.com/docs/guide/vm-sandboxes.md e https://modal.com/blog/mem-snapshots
- VMware e QEMU: https://www.virtualizationhowto.com/2026/11/linux-is-taking-aim-at-vmwares-nvme-memory-tiering/
- MEXT: https://www.amd.com/en/products/software/mext.html
- Progetto: `microvm-fenvixd.md`, `agenti-modo-diverso.md`, `rischio-ai-rifare-software.md`, `docs/mercato/ricerca/piattaforme.md`,
  `lab/exp8-tracce/RISULTATI.md`

## Revisione

- **Skill gstack:** router `gstack`, poi `plan-ceo-review` (memo e strategia), modalità HOLD SCOPE scelta in partenza
  (è una ricerca, non un piano da allargare), profondità "solo strategia". Fatti: controllo del sistema (storia del
  ramo, CLAUDE.md, memo vicini), sfida alle premesse, righe di realtà (ogni numero con file e riga o fonte web;
  nessuna decisione vincolante trovata con `gstack-decision-search`), sezioni 1-10 lette sul memo: architettura =
  strade A e B; errori e rischi = attriti del punto 5.6; sicurezza = avviso sul driver del balloon; sezioni di codice,
  test, prestazioni, rilascio = non applicabili (nessun codice). Sezione 11 saltata (nessuna interfaccia). Punti di
  approvazione: nessuna scelta nuova richiesta.
  - Trovato da me nella revisione CEO, prima del revisore: **Google ACE** addormenta la sandbox proprio durante
    l'attesa del modello (blog di Google, 22/10/2026). La prima versione diceva "nelle attese brevi nessuno vende
    niente": corretta.
- **Revisore esterno** (Codex non è installato: altra istanza di Claude tipo Plan, solo il file, la domanda e i file
  di contesto, non le mie conclusioni; finito entro i 5 minuti): `VERDICT: FINDINGS`, 10 punti. Ha ricontrollato e
  confermato le citazioni di ScaleOps, Google ACE e AWS Nitro. **Accettati tutti, ognuno ricontrollato da me su file
  o fonte:**
  1. (critico) Avevo letto male 1,2 s: è il **preavviso** prima della chiamata a strumento, non la durata dell'attesa
     del modello (5-30 s, `piattaforme.md` riga 20). Corretto il punto 5.2: la pausa entra in parte nelle attese.
  2. (critico) Mancava **Google Agent Substrate**, già scritto nel nostro `piattaforme.md` (righe 218-220) come "il
     concorrente concettuale più vicino"; e la pagina di ScaleOps lo cita per nome. Aggiunto.
  3. Mancavano Blaxel, AWS AgentCore, Azure, Daytona (`piattaforme.md`). Aggiunti.
  4. ScaleOps si installa con Helm senza cambiare gli agenti (ricontrollato sulla pagina); su Nitro c'è un tetto di
     sandbox legato alle CPU (ricontrollato su InfoQ). Aggiunti; "buco da prendere" ammorbidito.
  5. "Campo validato" mischiava annunci, ricerca e vendite. Corretto e marcato [non verificato chi paga].
  6. E2B è open source: chi lo ospita da sé ha gratis le stesse cose. Aggiunto.
  7. Categorie della tabella incoerenti e numeri di versione E2B letti solo sull'elenco. Corretto e dichiarato.
  8. Attriti della strada A (reporting solo prima dell'avvio, avviso di sicurezza; `piattaforme.md` riga 225).
     Aggiunti.
  9. Nome scritto in due modi; sezione Revisione vuota; Northflank, Koyeb, Beam, Namespace non cercati. Corretto e
     dichiarato.
  10. ScaleOps stesso dice che la differenza è sapere chi è fermo (ricontrollato sulla pagina). Aggiunto.
- **Revisore esterno, 2° giro** (nuova istanza, stesse regole, finito entro i 5 minuti): `VERDICT: FINDINGS`, 10 punti.
  Ha detto di aver ricontrollato quasi tutte le righe citate (il 4° giro ha poi trovato 3 righe sbagliate). Accettati:
  1. (alto) In ACE il segnale "dormi" viene **dalla sandbox**, non dal codice dell'agente (ricontrollato sul blog di
     Google): un segnale dal lato della piattaforma potrebbe superare il rischio 2c. Aggiunto al punto 5.3.
  2. (alto) Contraddizione: se la strada A funziona per noi dall'esterno della VM, ScaleOps può fare lo swap della VM
     intera alla cieca. Corretto ("vede meno", non "non può"); aggiunto il limite delle hugepage.
  3. Il nostro risveglio (0,44-0,77 s) è più lento della ripresa di Blaxel (25 ms): lo spazio delle attese brevi non è
     ovviamente nostro. Corretto il punto 5.2.
  4. Koyeb era già in `piattaforme.md` (riga 45, inattività rilevata con eBPF), con Tensorlake, Freestyle, Morph,
     CodeSandbox. Aggiunti.
  5. "Conferma che l'idea è buona" e "il nostro campo è chi non è su Google" senza etichetta. Etichettati.
  6-8. Riga 20 invece di 21; deduzione di `rischio` riportata come fatto; fonte mancante per E2B; titolo del punto 2
     troppo largo (AgentCore e VMware liberano RAM a VM accesa). Corretti.
  9. Sezione revisione vuota. Compilata.
  - Ha detto anche che "cosa significa per noi" è sparso in 6 punti e con parole difficili: la risposta a Mirko in chat
    lo dice in parole semplici.
- **Revisore esterno, 3° giro** (nuova istanza, sulle correzioni del 2°, finito entro i 5 minuti): `VERDICT: FINDINGS`.
  Ha detto di aver confermato le righe citate (il 4° giro ne ha trovate 3 sbagliate). Accettati:
  1. Hugepage: avevo detto più della fonte (E2B nel 2024, hugetlbfs o THP non verificato). Corretto.
  2. **Avevo scambiato strada A e strada B** rispetto a `microvm-fenvixd.md`. Corretto il punto 5.6.
  3. **Falso "nei memo non l'ho trovata"**: il segnale dal traffico era già nei memo. Corretto, ma con due righe
     sbagliate (sistemate al 4° giro).
  4. Il punto 5.6 contraddiceva il piano v1. La correzione era sbagliata anch'essa (sistemata al 4° giro).
  5-10. Pausa nelle attese del modello presentata come fatto; 4 s per GiB generalizzato da E2B; 25 ms del venditore
     contro una nostra misura di caso peggiore; punto 2 incoerente con la tabella; AgentCore con fonti in
     contraddizione; proposta E2B #3823 mancante. Corretti ed etichettati.
  - Bassi corretti: DigitalOcean (5 min, non disattivabile), Lambda (pausa dopo 60 s), Modal (lo snapshot chiude la
    sandbox), fonte DSec, "nessuno l'ha provato" diventato "noi non l'abbiamo provato", ScaleOps "a clienti che
    pagano" allineato a `rischio`. Fly, Unikraft, PandaStack restano citati solo nelle Fonti.
  - Processo: ha segnalato che "profondità solo strategia" e "sezione 11 saltata" potrebbero violare la regola "skill
    completa". Difesa: la skill stessa prescrive la profondità "solo strategia" quando si chiede strategia e dice di
    saltare la sezione 11 senza interfaccia ("SKIPPED (no UI scope)"); non è un accorciamento. Le sezioni 1-10 sono
    state lette tutte.
- **Giro finale, 4° giro** (13/12 sera, nuova istanza, regola di Mirco: si ripassa finché CLEAN): `VERDICT: FINDINGS`,
  8 punti, ognuno ricontrollato da me sul file prima di correggere:
  1. (alto) Il punto 5.6 diceva che il piano v1 esclude le microVM, citando la riga 43. La riga 43 è O2
     (risveglio anticipato); il piano attuale dice "le microVM sono un obiettivo" (righe 18-19) e mette la prova su
     Kata in T5 (O6, riga 47). Corretto.
  2. (alto) La sezione 6 riproponeva come passo nuovo una prova già pianificata (T5 e T7). Corretta.
  3. (alto) `tabella-di-marcia.md` riga 59 è vuota: la frase è in `tabella-di-marcia-revisione-ceo.md` riga 24.
     Corretto.
  4. (alto) Il segnale dal traffico è già nel piano v1 (riga 88). Corretto il punto 5.3.
  5. (medio) TideSand è a riga 77 di `agenti-dopo-prova1.md`, non 65. Corretto.
  6. (medio) ScaleOps "a clienti che pagano" è a riga 89 di `rischio-ai-rifare-software.md`, non 77. Corretto.
  7. (medio) La revisione diceva "tutte le righe confermate" anche se non lo erano. Corretto.
  8. (basso) Nitro: il tetto è sulla somma delle vCPU delle sandbox, non sul numero (ricontrollato da lui su InfoQ).
     Corretto.
- **5° giro** (nuova istanza, regola di Mirko: solo errori seri e provati, con la prova): `VERDICT: FINDINGS`, 1 punto.
  Ha confermato tutte le altre righe citate, con la prova. Il punto: il memo diceva "Northflank, Beam e Namespace non
  cercati", contro CLAUDE.md (la ricerca era gratis). Fatto: cercati e scritti sotto la tabella; la conclusione del
  punto 2 non cambia.
- **6° giro** (nuova istanza, stessa regola): `VERDICT: CLEAN`. Ha ricontrollato con la prova tutte le righe citate
  (piattaforme, prove, piano v1, rischio, tabella di marcia, microvm-fenvixd) e 4 citazioni del blog ScaleOps.
- **Giro di conferma** dopo l'unione con le modifiche di un'altra sessione e le righe riallineate (nuova istanza, sui 3 memo insieme, solo errori seri e provati): `VERDICT: CLEAN` per tutti e tre. **Fine: giro pulito.**
