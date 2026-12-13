# Cosa fa ScaleOps per gli agenti AI, e cosa deve fare `fenvixd` v1 per batterlo (13/12/2026)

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
| Prezzo | non pubblicato; "free trial" e demo | non l'ho verificato |
| Runtime | la pagina non nomina gVisor, Kata o microVM | — |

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
2. **Dove ScaleOps è debole oggi** [deduzione dalla pagina, non verificato sul prodotto]:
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

## 3. Cose non verificate
- Come ScaleOps riconosce un agente fermo nel dettaglio, quanto è veloce il suo risveglio, quanto costa.
- Se ScaleOps gestisca pod con Kata o gVisor dall'esterno (swap della VM intera dal cgroup del pod).
- I numeri "10 volte" (fonte di parte) e "3 volte" (blog Kubernetes su carichi diversi dai nostri).
- Abbassare la memoria di un pod acceso: la 1.35 lo permette "best-effort", con un controllo del kubelet che l'uso
  stia sotto il nuovo limite (fonte 5, secondaria; la documentazione ufficiale non sono riuscito a leggerla oltre
  l'introduzione). Abbassare la **richiesta** (che conta per lo scheduler) è un'altra cosa: da provare nella prova B.

## Fonti
1. ScaleOps, Agentic Workload Optimization, 26/11/2026: https://scaleops.com/blog/agentic-workload-optimization-autonomous-orchestration-for-bursts-failures-and-idle-time/
2. ScaleOps a re:Invent, 4/12/2026: https://dealroom.co/news/talk-hjSF0LGo3Bk-scaleops-packs-up-to-10x-more-ai-agents-onto-the-same-nodes/
3. Kubernetes, Scaling Kubernetes Workloads with Node Swap, 5/10/2026: https://kubernetes.io/blog/2026/10/05/scaling-kubernetes-workloads-with-node-swap/
4. Ambar: Memory Management for Agentic AI Sandboxes at Scale: https://arxiv.org/abs/2611.35212
5. Kubernetes 1.35 In-Place Pod Vertical Scaling GA (riassunto di terzi): https://dev.to/alishaikh/kubernetes-135-in-place-pod-vertical-scaling-reaches-ga-4b06 ; annuncio ufficiale: https://kubernetes.io/blog/2025/12/19/kubernetes-v1-35-in-place-pod-resize-ga/
