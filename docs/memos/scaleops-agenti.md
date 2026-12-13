# Cosa fa ScaleOps per gli agenti AI, e cosa deve fare `fenvixd` v1 per batterlo (13/12/2026)

## Cosa ha verificato / cosa NON ha verificato

**Verificato:**
- Cosa dichiara ScaleOps per gli agenti: pagina del 26/11/2026, intervista e video di re:Invent.
- I limiti di Kubernetes su swap e ridimensionamento: documentazione ufficiale e codice del kubelet (sezione 3).

**NON verificato (o non trattato):**
- Come ScaleOps riconosce un agente fermo, quanto è veloce il suo risveglio e quanto costa la funzione agenti: nessuna fonte pubblica lo dice.
- Se la funzione agenti è già disponibile a tutti o in anteprima; se gestisce Kata o gVisor.
- I numeri "10 volte" e "3 volte": non rifatti; il prodotto non è stato provato (serve un account).
- "Dove ScaleOps è debole" (sezione 2): deduzione dalla pagina del venditore, non provata sul prodotto.
- Le citazioni vengono dal riassunto di uno strumento, non dal testo originale delle pagine.

Direzione di Mirco del 13/12 (17:56): il concorrente di riferimento è ScaleOps sugli agenti; la v1 deve fare almeno
quello che fa ScaleOps e andare oltre; le microVM entrano nella tabella di marcia; ogni rischio arriva con la strada
per superarlo.

**Cosa vendiamo e a chi:** `fenvixd`, programma su ogni server che libera la RAM delle sandbox degli agenti AI mentre
aspettano (il modello o l'utente), ad aziende che fanno girare o ospitano quelle sandbox (app builder, agenti di codice,
piattaforme di sandbox), su Kubernetes o su server propri.

Metodo: ricerca web gratuita del 13/12. Le pagine le ho lette con uno strumento che restituisce un riassunto: le
citazioni sono quelle del riassunto. Questo memo riprende e aggiorna `concorrenti-microvm.md` (sezione 1) e
`agenti-installazione-vendita.md` (fonte 2), che avevano già letto la stessa pagina di ScaleOps. Un altro memo dello
stesso giorno, `scaleops-cosa-fa-in-piu.md`, elenca tutte le funzioni della piattaforma ScaleOps (non solo gli agenti):
questo memo resta sugli agenti e su cosa deve fare la v1.

## 1. Cosa fa ScaleOps per gli agenti (dalla sua pagina, fonte 1)

| Funzione | Cosa dice ScaleOps | Requisiti dichiarati |
|---|---|---|
| Liberare la RAM degli agenti fermi | "moves the memory pages it isn't using to swap on the same node, which frees the RAM" | eBPF; parte da **EKS con Karpenter**, "creates its own swap-enabled node pool" |
| Abbassare la memoria riservata | "lowers the workload's memory request to match its active memory" | come sopra |
| Risveglio | riporta la memoria in RAM prima che il lavoro riprenda, senza riavvio | come sopra |
| Capire chi è fermo | "learns each agentic workload's idle and burst pattern", "from how they behave" | nessun cambio al codice |
| Picchi (burst) | mette gli agenti "a picchi" su nodi più grandi condivisi, con margine per picchi sovrapposti, per evitare throttling e OOM | **qualsiasi Kubernetes** (EKS, GKE, AKS, on-prem), senza eBPF |
| Guasti (Agentic Reliability) | impara da quali dipendenze dipende ogni agente, lega ogni guasto alla risorsa mancata e aggiunge margine | eBPF |
| Installazione | "installs in your clusters with Helm and keeps its data there"; niente cambi a codice, immagini o SDK | Self-hosted, ScaleOps Cloud, Air-gapped |
| Prova | i clienti partono in sola lettura per controllare le raccomandazioni, poi accendono l'automazione (fonte 2) | — |
| Numeri | "up to ten times more agents and sandboxes" sugli stessi server (fonte 2, intervista, di parte) | la pagina 1 non dà numeri |
| Prezzo | non pubblicato sulla pagina; "free trial" e demo | Sacra riporta piani da 500 a oltre 2.000 $ al mese per la piattaforma, più prezzi su misura ([Sacra](https://sacra.com/c/scaleops/), letto il 13/12); per la funzione agenti nessun prezzo pubblico trovato |
| Runtime | la pagina non nomina gVisor, Kata o microVM | — |
| Disponibilità | la pagina (26/11/2026) descrive la funzione al presente ma non dice se è disponibile a tutti, in anteprima o in beta: la trattiamo come **annunciata** | — |

Confronti che fa ScaleOps stessa (fonte 1):
- **Google Agent Substrate** (open source, 1.0, donato alla CNCF): salva la memoria dell'agente su disco e la
  ripristina in sandbox già accese, ma costringe ad adottare il modello Actor/Worker. ScaleOps: "no migration".
- **Swap di Kubernetes** (stabile dalla 1.34): "reacts to memory pressure without knowing which workload is idle" e non
  abbassa mai le richieste. Il blog di Kubernetes misura fino a 3 volte più pod con lo swap su NVMe, anche con
  `agent-sandbox` (fonte 3).

## 2. Cosa ne deduco (deduzioni mie, segnate)

1. **ScaleOps vende tre cose insieme**: swap degli agenti fermi, memoria riservata più bassa (è questa che fa
   risparmiare soldi, perché Kubernetes riempie i nodi guardando le richieste), e gestione dei picchi e dei guasti. La
   v1 deve coprire almeno le prime due e avere una risposta per la terza.
2. **Dove ScaleOps è debole oggi** [deduzione dalla pagina: il prodotto non è disponibile da provare senza account, che richiede il sì di Mirco]:
   - capisce chi è fermo **dal comportamento**, quindi in ritardo e per stima; noi abbiamo il segnale dell'agente
     (aggancio SDK già scritto e provato, `lab/exp12-aggancio-sdk/RISULTATI.md`, 34 prove su 34) e un risveglio
     anticipato con preavviso mediano di 9,5 s sui messaggi dell'utente (prova 5);
   - lo swap degli agenti fermi parte solo su **EKS con Karpenter**: GKE, AKS e cluster propri restano scoperti;
   - **niente microVM, gVisor, Kata** sulla pagina, mentre 10 piattaforme su 14 di un elenco pubblico usano VM
     (`microvm-fenvixd.md`);
   - non svuota la cache dei file e non lo dichiara; noi sì (svuotamento del cgroup nella variante S).
3. **Quanto vale il segnale contro "imparare dal comportamento"** non è misurato da nessuno. La prova 6 confronta S con
   lo swap del kernel (il primo giro, 28 contro 19, è **superato** dopo una revisione con 6 errori critici, `lab/exp14-fatta-in-casa/PIANO.md` riga 15; il giro 2 è in corso), non con
   ScaleOps. La prova 1 aveva una variante "swap stile ScaleOps" (`lab/exp3-contro-scaleops/RISULTATI.md`), ma era una
   nostra imitazione, non il prodotto. Per dire "meglio di ScaleOps" serve una misura contro una sua imitazione
   fedele: è nel piano v1 (misura M3).
4. **Ricerca vicina**: Ambar (arXiv 2611.35212, 25/11/2026, fonte 4) gestisce la memoria delle sandbox di agenti con
   livelli lenti (CXL, SSD) e compressione, prevedendo il tempo fermo; dichiara 5,9 volte più agenti per server con p99
   che cresce al massimo del 6,3%. È ricerca, non prodotto. Conferma il problema e dà un obiettivo di numeri.

## 3. Cosa si sa e cosa no (dopo le verifiche del 13/12 sera)

**Verificato sulle fonti ufficiali** (testi grezzi della documentazione di Kubernetes e codice del kubelet, ramo
principale, letti il 13/12):
- Abbassare il **limite** di memoria di un pod acceso è "best-effort": il kubelet lo salta se l'uso supera il nuovo
  limite (`resize-container-resources.md`). La classe QoS non cambia: un pod Guaranteed deve tenere richiesta =
  limite.
- **Un pod con lo swap di Kubernetes acceso non può cambiare la richiesta di memoria** senza riavvio
  (`resize-container-resources.md`, "Swap"). Nel codice (`pkg/kubelet/allocation/handlers.go`) il controllo guarda il
  modo di swap del kubelet, non lo swap usato: con `NoSwap` il ridimensionamento passa. Come lo risolve ScaleOps non
  lo dice; crea un suo gruppo di nodi con swap e usa eBPF. La nostra strada è nel piano v1, sezione 2.
- Con LimitedSwap solo i pod Burstable usano swap; Guaranteed, BestEffort e pod ad alta priorità no
  (`swap-memory-management.md`).

**Non si sa, dopo aver cercato** (pagina di ScaleOps, intervista, video di re:Invent, Sacra):
- come ScaleOps riconosce nel dettaglio un agente fermo, quanto è veloce il suo risveglio e quanto costa la funzione
  agenti: nessuna fonte pubblica lo dice;
- se ScaleOps gestisce pod con Kata o gVisor dall'esterno: le sue pagine non li nominano;
- i numeri "10 volte" (fonte di parte) e "3 volte" (blog Kubernetes su carichi diversi dai nostri) non si possono
  rifare senza il prodotto: M3 del piano li confronta con un'imitazione fedele.

## Fonti
1. ScaleOps, Agentic Workload Optimization, 26/11/2026: https://scaleops.com/blog/agentic-workload-optimization-autonomous-orchestration-for-bursts-failures-and-idle-time/
2. ScaleOps a re:Invent, 4/12/2026, intervista di SiliconANGLE theCUBE (ripresa da un aggregatore): https://dealroom.co/news/talk-hjSF0LGo3Bk-scaleops-packs-up-to-10x-more-ai-agents-onto-the-same-nodes/ ; video di ScaleOps dal palco: https://scaleops.com/resources/videos/aws-reinvent-2026-autonomous-orchestration/
3. Kubernetes, Scaling Kubernetes Workloads with Node Swap, 5/10/2026: https://kubernetes.io/blog/2026/10/05/scaling-kubernetes-workloads-with-node-swap/
4. Ambar: Memory Management for Agentic AI Sandboxes at Scale: https://arxiv.org/abs/2611.35212
6. Documentazione ufficiale di Kubernetes (testi grezzi da github.com/kubernetes/website, ramo main, 13/12): `resize-container-resources.md`, `swap-memory-management.md`, `cgroups.md`, `node-pressure-eviction.md`; codice del kubelet: `pkg/kubelet/allocation/handlers.go`, `pkg/kubelet/kuberuntime/kuberuntime_container_linux.go`.
5. Kubernetes 1.35 In-Place Pod Vertical Scaling GA (riassunto di terzi): https://dev.to/alishaikh/kubernetes-135-in-place-pod-vertical-scaling-reaches-ga-4b06 ; annuncio ufficiale: https://kubernetes.io/blog/2025/12/19/kubernetes-v1-35-in-place-pod-resize-ga/
