# fenvixd versione 1 (Go): piano

## Cosa ha verificato / cosa NON ha verificato

**Verificato:**
- La strada per swap e memoria riservata insieme: documentazione ufficiale di Kubernetes e codice del kubelet (resize con swap, LimitedSwap e classi QoS, cgroup v1 deprecato, politiche statiche).
- Lo swap dei nodi su GKE e AKS dalle pagine e API ufficiali; il kernel per `memory.reclaim` con `swappiness`.
- Le spese (Hetzner, GKE, server KVM) e la stima dei tempi: calcolate da programmi in due modi (`lab/exp11`, `lab/exp15-tempi`, `lab/exp16-costo-cluster`).

**NON verificato (o non trattato):**
- **Niente è ancora provato su un nodo Kubernetes vero:** la strada principale (NoSwap + `memory.swap.max` scritto da fenvixd) va provata in T0, che aspetta il sì alla spesa.
- Due punti aperti: il modo di swap effettivo dei nodi AKS; se il kubelet riscrive `memory.swap.max` fuori dai ridimensionamenti.
- Le durate delle tappe: stime, da rifare dopo T0.
- Il confronto con ScaleOps: dalle sue pagine; il prodotto non è stato provato (serve un account, quindi il sì di Mirco).
- Il numero di S della prova 6: arriva dal giro 2, in corso.

Bozza del 13/12/2026, seconda versione. Sostituisce la bozza del 13/12 (commit fe8acd6), che metteva Kubernetes e le
microVM in secondo piano. Direzione di Mirco del 13/12 alle 17:56: **il concorrente di riferimento è ScaleOps sugli
agenti; la v1 fa almeno quello che fa ScaleOps e va oltre; le microVM sono un obiettivo; ogni rischio arriva con la
strada per superarlo, senza tagli.** Il codice parte solo dopo il sì di Mirco a questo piano (CLAUDE.md,
Autorizzazione, punto 5).

**Cosa vendiamo e a chi:** `fenvixd`, programma su ogni server che libera la RAM delle sandbox degli agenti AI mentre
aspettano (il modello o l'utente), ad aziende che fanno girare o ospitano quelle sandbox (app builder, agenti di
codice, piattaforme di sandbox), su Kubernetes o su server propri. Pilot a prezzo fisso, poi percentuale del risparmio
verificato.

Cosa fa ScaleOps oggi, con le fonti: `docs/memos/scaleops-agenti.md`.

## 1. L'obiettivo in una tabella: pari a ScaleOps, poi oltre

| # | Cosa | ScaleOps (fonte: `scaleops-agenti.md`) | fenvixd v1 | Come lo dimostriamo |
|---|---|---|---|---|
| P1 | Installazione con Helm, senza toccare gli agenti | Sì | Sì: un comando Helm, DaemonSet + controller; si sceglie quali pod gestire con etichette o namespace | M1: installazione su un cluster pulito, nessun cambio a immagini o codice |
| P2 | RAM degli agenti fermi in swap | Sì, solo EKS + Karpenter | Sì, su **qualsiasi Kubernetes** con cgroup v2: EKS (gruppo di nodi propri con swap, come ScaleOps), GKE Standard (swap dei nodi ufficiale dalla 1.34.1-gke.1341000, cifrato di default), AKS (`swapFileSizeMB` e `failSwapOn: false` nella configurazione dei nodi), on-prem, k3s. Anche senza Kubernetes (systemd + Docker, anche su cgroup v1). Fonti nella sezione 5 | M2 su almeno due tipi di cluster |
| P3 | Abbassare la memoria riservata dei pod fermi | Sì | Sì: il controller abbassa le richieste dei pod che dormono e le rialza prima del risveglio (EKS, AKS, k3s, on-prem); su GKE, dove il ridimensionamento con swap non è ammesso, richieste basse dalla nascita (sezione 2) | M4: nodi-ora prima e dopo, su k3s e GKE |
| P4 | Capire chi è fermo senza cambiare il codice | Sì, dal comportamento | Sì: dal comportamento (CPU, rete, PSI del cgroup) | M3 |
| P5 | Picchi senza OOM né throttling | Sì: mette gli agenti "a picchi" su nodi più grandi condivisi, con margine, su qualsiasi Kubernetes | Sì, in due pezzi: (a) risvegli in coda con un tetto di memoria del nodo e margine imparato dai picchi visti; (b) **posizionamento**: il controller impara quali pod fanno picchi e li manda sui nodi scelti per assorbirli (etichetta di nodo e affinità aggiunte al pod nuovo da un webhook, senza cambiare immagine o codice dell'agente; prima solo come consiglio in modalità osserva) | M5: risveglio di massa e picchi sovrapposti |
| P6 | Partenza in sola lettura | Sì | Sì: modalità "osserva", che stima il risparmio senza toccare niente; il comando `kubectl fenvix stima` lo mostra in un minuto, per nodo e in dollari | M1 |
| P7 | Self-hosted, dati nel cluster | Sì (anche air-gapped) | Sì; air-gapped come opzione di Helm (nessuna chiamata esterna) | M1 senza rete esterna |
| P8 | Guasti legati alle risorse (ScaleOps: "Agentic Reliability") | Sì, con eBPF: impara da quali strumenti, server MCP e servizi dipende ogni agente, lega ogni guasto alla risorsa che è mancata e aggiunge margine | Sì, in due passi: **v1**: lega OOM, throttling e risvegli lenti di ogni pod alla risorsa mancata e alza il suo margine; con l'aggancio, vede anche le chiamate agli strumenti e i loro errori (l'SDK li passa già). **v1.1**: mappa delle dipendenze di rete per pod (eBPF), come ScaleOps | M8 (guasti) e M3 |
| O1 | **Segnali dell'agente** (sa prima quando aspetta e quando riparte) | No (impara dal comportamento) | Sì, opzionale: aggancio SDK di Claude già scritto (`lab/exp12-aggancio-sdk`, 34 prove su 34), poi OpenHands, SDK OpenAI | M3: S con segnali contro "solo comportamento" |
| O2 | **Risveglio anticipato** | Non dichiarato | Sì: dal messaggio dell'utente (preavviso mediano 9,5 s, prova 5) e dallo stream del modello | M3 |
| O3 | **Svuotamento della cache** del cgroup, oltre allo swap | Non dichiarato | Sì (variante S della prova 6; il primo giro, 28 contro 19 dello swap del kernel, è superato dopo 6 errori critici: conta il giro 2, in corso). Su v2 con `memory.reclaim`; dal kernel 6.16 `swappiness=max` toglie solo la memoria anonima, quindi swap e svuotamento si comandano separati | M2 |
| O4 | **Congelamento** come opzione per sandbox | No | Sì, spento di default (variante F; congelamento v2 provato: `lab/exp13-freeze-v2`) | M2 |
| O5 | **gVisor** | Non nominato | v1.1 | M6 |
| O6 | **microVM** (Firecracker, Kata, Cloud Hypervisor) | Non nominato | Prova della strada A su Kata **dentro T5** (stesso cluster GKE, gruppo di nodi con virtualizzazione annidata); prodotto in v2 (sezione 4) | M7 |
| O7 | **Swap su zram o NVMe, cifrato**, creato dal chart | Crea un gruppo di nodi con swap su EKS | Sì, su ogni cluster: il chart prepara lo swap dei nodi scelti | M2 |

Le righe P sono il minimo (P1-P8: tutto quello che la pagina di ScaleOps del 26/11/2026 dichiara per gli agenti). Le righe O sono il "meglio di ScaleOps". O1 ha già una prova (prova A); O3 aspetta il giro 2 della prova 6; O2, O5, O6 vanno misurate.

## 2. Come è fatto

```
                cluster del cliente
 ┌───────────────────────────────────────────────────────────┐
 │  fenvix-controller (Deployment, Go)                      │
 │   - abbassa/rialza le richieste (resize; su GKE webhook) │
 │   - coda dei risvegli per nodo, margine per i picchi     │
 │   - modalità osserva: stima del risparmio                │
 │        ▲  stato e metriche        │ ordini                │
 │        │                          ▼                       │
 │  fenvixd (DaemonSet, Go, uno per nodo)                    │
 │   - vede i pod gestiti (etichetta), trova i loro cgroup  │
 │   - capisce chi è fermo: comportamento + segnali         │
 │   - dormi: swap + svuotamento (+ congela se F)           │
 │   - sveglia: richiamo pagine, a ritmo limitato           │
 │   - metriche Prometheus                                  │
 │  fenvix-guardia (DaemonSet a parte): scongela a scadenza  │
 │        ▲ segnali (opzionali, autenticati)                 │
 │  pod sandbox ── aggancio SDK (una riga, facoltativo)      │
 └───────────────────────────────────────────────────────────┘
```

**fenvixd (nodo):**
- Un binario Go, statico. Gira come DaemonSet con i soli permessi elencati nel chart (accesso a `/sys/fs/cgroup`,
  `hostPID` per `process_madvise`, `CAP_SYS_NICE`/`CAP_SYS_PTRACE` per `process_madvise` su altri processi). Fuori da
  Kubernetes: servizio systemd con Docker o containerd.
- Dentro Kubernetes: **solo cgroup v2**. Kubernetes 1.35 ha deprecato cgroup v1 e il kubelet di default non parte su
  un nodo v1 (`failCgroupV1`, documentazione ufficiale `cgroups.md`); lo swap dei pod richiede v2. Fuori da
  Kubernetes (systemd + Docker): v2 e anche v1, per i server più vecchi e per il banco della prova 6.
- **dormi**: 1 s di attesa (dalla prova 6), poi uscita in swap della memoria anonima (`memory.reclaim` su v2,
  `process_madvise(MADV_PAGEOUT)` su v1), poi svuotamento della cache del cgroup (`memory.reclaim` su v2,
  `memory.force_empty` su v1). Interrompibile dalla sveglia.
- **sveglia**: richiamo delle pagine con `process_madvise(MADV_WILLNEED)`, **senza leggere la memoria del cliente** (il
  prototipo legge `/proc/<pid>/mem`: da togliere, `microvm-fenvixd.md`, ostacolo 5); al massimo N risvegli insieme
  per nodo, decisi dal controller.
- **capire chi è fermo**: tre sorgenti, la migliore disponibile vince: (1) segnali dell'agente; (2) traffico verso
  la sandbox (come il proxy dell'anteprima della prova 6); (3) comportamento del cgroup (CPU, PSI, byte di rete),
  con una soglia imparata per carico. La (3) da sola è la parità con ScaleOps; (1) e (2) sono il "di più".
- **cane da guardia**: se fenvixd muore, nessuna sandbox resta congelata. Il congelatore dei cgroup non si scioglie
  da solo (non c'è un timer del kernel): la prova 13 ha usato un timer nello script e una guardia in un processo a
  parte (`lab/exp13-freeze-v2/RISULTATI.md`). Nella v1 la guardia è un piccolo processo separato (DaemonSet a parte,
  `fenvix-guardia`) che legge una scadenza scritta da fenvixd accanto a ogni sandbox congelata e, scaduta, scongela
  a poco a poco entro un tetto di memoria.
- **metriche** Prometheus: RAM liberata, tempi di sveglia, errori, CPU e RAM di fenvixd.

**fenvix-controller (cluster):**
- Abbassa la **richiesta** di memoria dei pod che dormono e la rialza prima della sveglia, con il ridimensionamento
  in place (Kubernetes ≥ 1.35, stabile). Così lo scheduler mette più pod per nodo e il cluster autoscaler o Karpenter
  toglie nodi: è qui che il cliente risparmia soldi (`agenti-installazione-vendita.md`, F11).
- **Swap e ridimensionamento insieme (strada principale).** Il kubelet rifiuta di cambiare la richiesta di memoria
  di un container che ha lo swap di Kubernetes acceso (LimitedSwap), a meno di riavviarlo (documentazione ufficiale
  `resize-container-resources.md`, "Swap"; codice `pkg/kubelet/allocation/allocation_manager.go` (tag v1.35.0, riga 627),
  `disallowResizeForSwappableContainers`). Il controllo guarda il **modo di swap del kubelet**, non lo swap usato.
  Quindi sui nodi delle sandbox il kubelet gira con `failSwapOn: false` e `memorySwap.swapBehavior: NoSwap`: il kubelet scrive
  `memory.swap.max = 0` nel container solo quando lo crea o lo aggiorna (`kuberuntime_container_linux.go`,
  `ConfigureNoSwap`), e il ridimensionamento è ammesso. fenvixd gestisce lo swap da solo:
  - **dormi**: richiesta abbassata dal controller → il kubelet riscrive `memory.swap.max = 0` → fenvixd scrive il
    `memory.swap.max` della sandbox → swap e svuotamento con `memory.reclaim`;
  - **sveglia**: richiesta rialzata **prima** (il kubelet rimette `memory.swap.max = 0`; le pagine già in swap
    restano lì finché servono) → fenvixd richiama le pagine con `MADV_WILLNEED`.
  - Pod **Guaranteed** (richiesta = limite, obbligatorio anche dopo il ridimensionamento): prima swap fino alla
    memoria attiva, poi richiesta e limite abbassati insieme; il kubelet salta l'abbassamento se l'uso supera il
    nuovo limite, quindi l'ordine è obbligato.
  - Questa strada vale anche per i pod Guaranteed, BestEffort e ad alta priorità, che con LimitedSwap non hanno swap
    (documentazione `swap-memory-management.md`).
  - Strada ufficiale futura: `WorkloadControlledSwap` (KEP-5359, alfa nella 1.38, spento di default) permette uno
    swap per pod esplicito e il ridimensionamento con lo swap acceso. Quando diventa beta, il chart la usa al posto
    della scrittura di fenvixd.
  - Prova in T0, come prima cosa: il kubelet riscrive `memory.swap.max` fuori dai ridimensionamenti? Se sì, fenvixd
    lo riscrive dopo ogni aggiornamento del container (lo vede da `cgroup.events` e dalle API).
  - **Chi sceglie il modo di swap del kubelet.** Il chart Helm non può cambiare il kubelet di un cloud gestito: lo fa
    la configurazione del gruppo di nodi, che il chart documenta e uno script di installazione prepara. Se il kubelet
    ha solo `failSwapOn: false` e nessun modo scelto, assegna zero swap ai pod, cioè NoSwap
    (`swap-memory-management.md`). Per cloud (verificato il 13/12 sulle API ufficiali):
    - **EKS, k3s, on-prem**: configurazione del kubelet libera (EKS con il modello di avvio del gruppo di nodi):
      NoSwap, strada principale.
    - **AKS**: `failSwapOn: false` e `swapFileSizeMB` ci sono, un campo per il modo di swap no (classe
      `KubeletConfig` delle API AKS): il kubelet resta sul modo di default, NoSwap, quindi strada principale. Da
      confermare sul primo nodo AKS (pilot o T5).
    - **GKE Standard**: lo swap si accende solo con `swapConfig` del gruppo di nodi, che non ha un campo per il modo
      (riferimento REST `LinuxNodeConfig`); GKE limita lo swap ai pod Burstable come LimitedSwap. Quindi lì la
      richiesta non si abbassa a pod acceso, **tranne per i pod Guaranteed**: per loro il kubelet usa NoSwap per
      container (`GetContainerSwapBehavior` in `kuberuntime_container_linux.go`, v1.35.0, righe 225-247: NoSwap se il
      pod non è Burstable o se richiesta = limite), quindi il ridimensionamento è ammesso e vale la strada principale
      (richiesta e limite abbassati insieme, `memory.swap.max` scritto da fenvixd). **Per i pod Burstable su GKE:
      richieste basse dalla nascita.** Un webhook (lo
      stesso di P5b, senza cambiare immagine o codice) mette ai pod sandbox nuovi una richiesta pari alla memoria
      attiva media imparata, con il limite al picco; fenvixd tiene in swap chi aspetta, e la coda dei risvegli tiene
      il nodo fuori dalla pressione di memoria. Il risparmio arriva lo stesso (lo scheduler mette più pod per nodo),
      senza ridimensionamento. Il rischio di sfratto per uso sopra la richiesta è nella sezione 5. Quando
      `WorkloadControlledSwap` arriva su GKE, si torna alla strada principale.
      **Due effetti della richiesta bassa su GKE, con la loro strada:**
      - *Swap piccolo.* Con LimitedSwap lo swap di un container è richiesta / memoria del nodo × swap dei pod
        (`swap-memory-management.md`): con 1 GiB di richiesta su un nodo da 16 GiB e 8 GiB di swap, circa 0,5 GiB.
        Strada: fenvixd scrive lui il `memory.swap.max` del container dopo che il kubelet lo ha creato. Il kubelet
        scrive lo swap del container solo quando lo crea o ne aggiorna le risorse (`configureContainerSwapResources`
        in `kuberuntime_container_linux.go`, chiamata da `generateLinuxContainerResources`); su GKE non c'è
        ridimensionamento, e fenvixd riscrive il valore se vede un aggiornamento. Un container che riparte ha un
        cgroup nuovo con il valore del kubelet: fenvixd lo riscrive a ogni (ri)partenza, non solo agli
        aggiornamenti. Nella 1.35 il kubelet non scrive lo swap del **cgroup del pod** (`limitedSwapPodLimit` non
        esiste al tag v1.35.0; sul ramo principale c'è solo dietro `WorkloadControlledSwap`, alpha e spento). fenvixd
        controlla comunque anche il valore del cgroup del pod, perché le versioni future potranno scriverlo. Prova in T5 su GKE: il valore scritto da fenvixd resta dopo 24 ore, dopo un aggiornamento della CPU
        del pod e dopo un riavvio del container, anche su un pod con risorse a livello di pod.
      - *Classe del pod.* Un pod Guaranteed con la sola richiesta di memoria abbassata diventa Burstable: cambia il
        punteggio OOM e l'ordine di sfratto. Strada: il webhook tocca solo i pod con l'etichetta sandbox scelta dal
        cliente; la modalità osserva elenca prima quali pod cambierebbero classe; la coda dei risvegli tiene il nodo
        sotto la soglia di pressione, così l'ordine di sfratto non entra in gioco (misura in M5 su GKE: zero
        sfratti e zero OOM).
- Coda dei risvegli: se il nodo non ha RAM per tutti i risvegli, li mette in fila e avvisa; il margine per i picchi
  si impara dai picchi visti (come "Spiky policy" di ScaleOps).
- Modalità osserva: legge, stima e mostra il risparmio, non tocca niente. È così che parte ogni pilot.

**Aggancio (facoltativo):** il modulo di `lab/exp12-aggancio-sdk` portato al protocollo della v1: socket per pod
montato dal chart o gRPC locale, con un gettone per pod, così una sandbox non può addormentare le vicine. Manda solo
tipo di evento e orario.

## 3. In che ordine (stime mie, non misure)

| Tappa | Cosa | Stima |
|---|---|---|
| T0 | **Prova B**: un nodo vero con cgroup v2 e swap (Hetzner 4 vCPU/16 GB: 19,91 € a settimana, `lab/exp11-costo-macchina`), k3s. Prima prova: la strada principale della sezione 2 (NoSwap + `memory.swap.max` scritto da fenvixd + ridimensionamento), su pod Burstable e Guaranteed. Poi `memory.reclaim` con `swappiness`, risveglio con il nodo pieno. **Spesa: serve il sì di Mirco.** | 1-2 settimane |
| T1 | fenvixd nodo in Go: dormi/sveglia S e F su v1 e v2, `MADV_WILLNEED`, cane da guardia, metriche; prove portate dal prototipo e dal banco della prova 6 | 1,5-2,5 settimane |
| T2 | Chi è fermo senza codice (comportamento + traffico) e segnali (aggancio SDK di Claude) | 1-1,5 settimane |
| T3 | fenvix-controller: richieste più basse, coda dei risvegli, posizionamento dei pod a picchi (P5b), guasti legati alle risorse (P8 v1), modalità osserva | 1,5-2 settimane |
| T4a | Chart Helm, swap dei nodi (zram/NVMe, cifrato), script di installazione che prepara il gruppo di nodi delle sandbox per EKS, AKS e GKE (swap e modo del kubelet), air-gapped, immagini firmate, elenco dei permessi. In parallelo a T3, con una seconda sessione di Claude sulla seconda macchina | 1,5-2,5 settimane |
| T4b | `kubectl fenvix stima`: usa la modalità osserva di T3, quindi viene dopo T3 | 0,5 settimane |
| T5 | Misure M1-M5 e M8 su due cluster (k3s sul nodo di T0 e un cluster GKE Standard zonale in us-central1, 2 nodi e2-standard-4), più la prova della strada A su Kata (M7a) su un nodo n2-standard-4 con virtualizzazione annidata (E2 non la ammette). In parallelo la Demo (1-2 settimane). **Spesa: 85-203 $ + IVA per 1-2 settimane, `lab/exp16-costo-cluster`; serve il sì di Mirco** | 1-2 settimane |
| T6 | v1.1: gVisor (M6) | 1-2 settimane |
| T7 | v2: microVM (M7) da prodotto (Kata, Firecracker, Cloud Hypervisor; strade A, B, C), dopo la prova M7a di T5, su un server dedicato Hetzner AX42 con KVM vero (Firecracker vuole `/dev/kvm`). **Spesa: 129-182 € + IVA, più 60-100 € + IVA per la macchina di T6 e T8, `lab/exp16-costo-cluster`; serve il sì di Mirco** | 3-5 settimane |
| T8 | v1.1: scelta automatica per sandbox tra swap, congelamento e pausa in base all'attesa prevista (dai dati di M3) | 1-2 settimane |

Le prove di caos (M8) e il pannello con gli allarmi sono dentro T1-T5, non dopo.

Totale fino al pilot (T0-T5 e Demo): **circa 6,5-10,5 settimane con due macchine e due sessioni di Claude in
parallelo** [stima]; fino al prodotto finito con le microVM (T7, con T6 e T8 in parallelo): **9,5-15,5 settimane**.
Calcolo fatto da un programma in due modi (`lab/exp15-tempi/stima.py`, risultato in `stima.txt`) e spiegato in
`v1-difesa-tempi.md`, sezione 2: T0 prima di tutto (1-2); T1 1,5-2,5; T2 1-1,5; T3 1,5-2 e poi T4b 0,5, in
parallelo a T4a 1,5-2,5; T5 1-2 in parallelo alla Demo 1-2. **La stima si rifà alla fine di T0.** La versione di
prima diceva 8-12 settimane: era la somma delle tappe una dopo l'altra.

## 4. microVM: la strada (obiettivo, non opzione)

Da `microvm-fenvixd.md` e `concorrenti-microvm.md`: 10 piattaforme su 14 in un elenco pubblico usano VM; nessun
prodotto in vendita libera la RAM dentro una microVM accesa guidato dai segnali (non trovato nelle ricerche). È dove
ScaleOps non arriva.
- **Dentro la v1**, già pronti per le VM: `memory.reclaim` sul cgroup invece della scelta delle aree a mano;
  `MADV_WILLNEED` invece della lettura della memoria; lavoro su cgroup creati da altri (il jailer di Firecracker,
  Kata).
- **Strada A (v2)**: dall'host, sulla memoria della VM, al segnale. Swap su zram o cifrato (la guida di Firecracker lo
  ammette).
- **Strada B (v2)**: un piccolo agente nell'ospite con free page reporting o balloon, per svuotare la cache
  dell'ospite e per le hugepage.
- **Strada C**: pausa o snapshot della VM guidati dal segnale, quando l'attesa prevista supera il costo della pausa.
- **Prima prova (M7a, dentro T5): strada A su Kata.** Con `sandbox_cgroup_only = true` Kata mette tutti i suoi
  processi, compresa la VM, in un cgroup dell'host sotto quello del pod (`/kubepods/.../kata_<id>`, documentazione
  Kata `host-cgroups.md`). Quindi il codice di fenvixd v1 (`memory.reclaim` sul cgroup del pod) si riusa quasi tutto.
  Da misurare: con virtio-fs la RAM dell'ospite è memoria condivisa, che va in swap per un'altra strada (shmem).
- Dove: questa macchina non ha `/dev/kvm`, e Hetzner Cloud non ammette VM dentro i server cloud (FAQ ufficiale).
  GKE Standard ammette i gruppi di nodi con virtualizzazione annidata (documentazione GKE "nested virtualization"),
  quindi M7a gira sullo stesso cluster di T5, con un gruppo di nodi in più: un nodo n2-standard-4, perché le VM E2
  non ammettono la virtualizzazione annidata (documentazione Compute Engine "About nested virtualization"). Il gruppo
  si crea con `--enable-nested-virtualization` (non si cambia dopo) e con l'immagine `UBUNTU_CONTAINERD`: kata-deploy
  riscrive la configurazione di containerd e installa file sull'host, cosa non documentata sull'immagine COS. Il suo
  costo è già nei 85-203 $ di T5 (`lab/exp16-costo-cluster`).
- Per T7 (prodotto) serve KVM vero, senza annidamento: un server dedicato Hetzner AX42 (99 € al mese, 0,1586 €
  all'ora, 49 € di attivazione, nessuna durata minima), 129-182 € + IVA per 3-5 settimane (il tetto mensile è per
  mese di calendario: il massimo è la partenza peggiore). In parallelo, T6 e T8 su una CCX23: 60-100 € + IVA. Primo controllo appena
  acceso: `/dev/kvm` presente.

## 5. Rischi, ognuno con la strada per superarlo

| Rischio | Strada |
|---|---|
| **Con LimitedSwap il kubelet rifiuta di cambiare la richiesta di memoria** senza riavvio (documentazione ufficiale e codice del kubelet, verificati) | Strada principale della sezione 2: nodi delle sandbox con `swapBehavior: NoSwap`, swap gestito da fenvixd con `memory.swap.max`, ridimensionamento ammesso. Prova in T0 come primo controllo. Dove il cloud impone LimitedSwap (GKE): richieste basse dalla nascita con il webhook, senza ridimensionamento. Poi `WorkloadControlledSwap` (KEP-5359) quando diventa beta |
| Con le richieste basse dalla nascita (GKE) una sandbox attiva usa più della sua richiesta, e sotto pressione di memoria il kubelet la sfratta per prima | la coda dei risvegli tiene l'uso del nodo sotto una soglia sotto quella di sfratto del kubelet; margine imparato dai picchi; allarme sulla soglia; misura in M5 su GKE (zero sfratti) |
| **LimitedSwap dà swap solo ai pod Burstable**: niente swap per Guaranteed, BestEffort e pod ad alta priorità (documentazione ufficiale); le sandbox sono spesso Guaranteed | stessa strada: lo swap lo scrive fenvixd, per ogni classe. Per i Guaranteed l'ordine è swap prima, poi richiesta e limite insieme (sezione 2). M1 controlla la classe dei pod del cliente e lo dice in modalità osserva |
| Abbassare il **limite** di memoria è "best-effort": il kubelet lo salta se l'uso supera il nuovo limite (documentazione ufficiale) | prima swap fino alla memoria attiva, poi limite più basso; se il kubelet lo salta, si riprova dopo un altro giro di swap, e la metrica lo conta |
| Nessun cliente vuole lo swap su disco | zram (nessuna scrittura su disco; prova 1: 49-50% liberato) o swap cifrato |
| Risvegli di massa: il nodo si riempie | coda del controller, tetto per nodo, risveglio anticipato dai segnali |
| **Sfratto per pressione di memoria**: il kubelet sfratta per primi i pod che usano più della loro richiesta (documentazione `node-pressure-eviction.md`); una sandbox appena svegliata con la richiesta ancora bassa sarebbe la prima vittima | la richiesta si rialza **prima** della sveglia (ordine fisso); se il nodo è pieno la sandbox resta in coda, non si sveglia con la richiesta bassa; caso in M5 e M8 |
| Karpenter o il cluster autoscaler consolidano un nodo e spostano le sandbox che dormono (perdono lo stato in memoria) | sulle sandbox che dormono fenvixd mette l'annotazione `karpenter.sh/do-not-disrupt` e un PodDisruptionBudget; il risparmio viene dai pod nuovi che riempiono lo spazio liberato, non dallo spostamento di quelli che dormono. Karpenter ignora l'annotazione solo per riparare un nodo guasto o a scadenza forzata (documentazione Karpenter), e lì il chart avvisa |
| Lo svuotamento toglie la cache condivisa | svuotare solo la cache del cgroup della sandbox; misura del tempo di risveglio in M2 |
| Il cliente non vuole cambiare l'agente | la v1 funziona senza aggancio (P4); l'aggancio è un di più |
| Senza segnali siamo solo pari a ScaleOps | M3 misura quanto vale il segnale; se vale poco, si punta su svuotamento, microVM e cluster che ScaleOps non copre |
| Programma privilegiato sul nodo | permessi elencati, immagini firmate, modalità osserva prima, nessuna lettura della memoria, codice ispezionabile dal cliente |
| Sonde di salute su container congelati | F spento di default; con F, sonde con margine o sveglia prima della sonda |
| fenvixd usa troppa CPU (prototipo Python: 0,43 vCPU a 28 sandbox nel giro 1, superato: si rimisura nel giro 2) | Go e `memory.reclaim` in un colpo solo invece di pagina per pagina; misurato in M2 e contato nel risparmio |
| gVisor: la memoria della sandbox è un solo processo (Sentry) | dall'esterno si comporta come una VM: stessa strada A; misura in M6 |
| Con LimitedSwap lo swap di un pod è **proporzionale alla sua richiesta** (formula ufficiale: richiesta / memoria del nodo × swap dei pod): abbassare la richiesta abbasserebbe lo swap proprio mentre serve | con la strada principale (NoSwap + `memory.swap.max` scritto da fenvixd) la formula non si applica. Su GKE, dove resta LimitedSwap e le richieste sono basse dalla nascita, fenvixd riscrive il `memory.swap.max` del container dopo la creazione (sezione 2); prova in T5 che il kubelet non lo rimette. Lo swap per sandbox lo decide fenvixd, con un tetto per nodo |
| **Politiche statiche del CPU manager o del Memory manager** (documentazione del ridimensionamento, "Node Policies"). Nel codice del kubelet (`allocation_manager.go`, v1.35.0, righe 691-706, controllo di ammissione del ridimensionamento) il blocco vale solo per i pod **Guaranteed**: con il CPU manager statico si blocca solo il cambio di **CPU**; con il **Memory manager statico** si blocca il cambio di **memoria**. I pod Burstable non sono toccati | la modalità osserva legge le politiche del kubelet (`/configz`) e lo dice prima di attivare. Con il solo CPU manager statico, sui pod Guaranteed fenvixd abbassa richiesta e limite di memoria insieme (la CPU non cambia), e il ridimensionamento è ammesso. Solo sui nodi con il Memory manager statico si usa la strada di GKE (richieste basse dalla nascita con il webhook), o, se il cliente vuole tenere quei pod Guaranteed, solo swap e svuotamento: la RAM liberata resta margine del nodo (meno OOM). M1 conta quanti pod del cliente sono in questo caso |
| Al risveglio la richiesta non si può rialzare perché il nodo è pieno (ridimensionamento "rimandato") | il controller rialza la richiesta **prima** di svegliare; se il nodo è pieno: il nodo non riceve pod nuovi (taint temporaneo), sveglia prima chi ha il segnale "riparte", gli altri aspettano in coda qualche secondo invece di morire; metrica e allarme. Niente sfratto delle sandbox che dormono: perderebbero lo stato. In v1.1, da misurare: spostamento con checkpoint e ripristino (`ContainerCheckpoint`, beta e acceso di default dalla 1.30) |
| Altri programmi cambiano le richieste (VPA, ScaleOps stesso, Argo CD che riporta lo stato scritto in git) | il controller riconosce chi altro gestisce il pod e non lo tocca (si fa da parte e lo dice nelle metriche); per Argo CD il chart documenta l'eccezione da aggiungere |
| fenvixd o il controller si riavviano (aggiornamento del chart) mentre alcune sandbox dormono | lo stato di ogni sandbox (dorme, richiesta originale) sta in un'annotazione del pod e nel cgroup, non in memoria: al riavvio si riparte da lì |
| Disinstallazione con sandbox che dormono | hook di Helm prima della cancellazione: sveglia tutte a poco a poco e rimette le richieste originali, poi esce |
| Lo swap dei nodi è diverso su ogni cloud gestito | verificato il 13/12: **GKE Standard** lo ammette dalla 1.34.1-gke.1341000, su disco di avvio (massimo 50%), SSD locale condiviso o dedicato, cifrato di default, solo pod Burstable; nessun campo per il modo di swap; Autopilot non è nominato. **AKS**: `swapFileSizeMB` e `failSwapOn: false`, nessun campo per il modo (quindi il default NoSwap). **EKS**: gruppo di nodi propri con swap e kubelet configurabile, come ScaleOps. Strade per cloud nella sezione 2 ("Chi sceglie il modo di swap"); il chart non tocca il kubelet, lo prepara la configurazione del gruppo di nodi. M2 su GKE e su k3s, AKS in T5 se c'è un pilot lì |
| `memory.reclaim` sceglie da solo tra memoria anonima e cache | verificato sulla documentazione del kernel (`cgroup-v2.rst` nei tag): l'opzione `swappiness=` c'è dal **6.11**, `swappiness=max` (solo anonima) dal **6.16**. Sui kernel più vecchi si usa `process_madvise` per l'anonima e `memory.reclaim` per la cache, come il prototipo. In T0 si legge la versione del kernel delle immagini EKS, GKE e AKS |
| ScaleOps aggiunge pezzi (posizionamento dei picchi, guasti) | P5b e P8 sono nella v1 (T3); la mappa delle dipendenze con eBPF in v1.1 |

## 6. Le misure che dimostrano ogni affermazione

Ogni misura: soglia scritta prima, gstack (`plan-eng-review` sul piano della misura, `review` sui risultati) e
revisore esterno, calcolo fatto da un programma e rifatto in un secondo modo.
- **M1 Installazione**: Helm su un cluster pulito, modalità osserva, poi attiva; nessun cambio a immagini, codice,
  SDK; anche senza rete esterna.
- **M2 Densità**: il banco della prova 6 portato su v2 e su Kubernetes. Soglia: almeno 1,3 volte lo swap del kernel
  (la stessa regola della prova 6).
- **M3 Contro ScaleOps**: stesso banco, tre condizioni: (a) swap del kernel; (b) imitazione fedele di ScaleOps, cioè
  fermo capito dal comportamento, swap, richiesta abbassata; (c) fenvixd con segnali. Soglia: (c) regge più di (b)
  oltre il rumore (±2 sandbox, come la prova 14). Se c'è una prova gratuita di ScaleOps, si misura anche il prodotto
  vero (va chiesto a Mirco: account e dati che escono).
- **M4 Soldi**: nodi-ora per lo stesso carico, con e senza fenvixd, con il cluster autoscaler o Karpenter.
- **M5 Picchi**: tutte le sandbox si svegliano insieme, e picchi sovrapposti dei pod a picchi; zero OOM, zero
  sfratti per pressione di memoria, p99 entro la regola della prova 6.
- **M6 gVisor**, **M7 microVM**: come M2, su gVisor e su Firecracker/Kata. **M7a** (dentro T5): strada A su Kata su un
  nodo GKE n2-standard-4 con virtualizzazione annidata; soglia: RAM dell'host liberata da una VM ferma e risveglio entro
  la regola della prova 6.
- **M8 Guasti** (prove di caos): fenvixd ucciso a metà di un "dormi" e di una "sveglia"; controller fermo; nodo pieno
  al risveglio; aggiornamento del chart con sandbox che dormono; disinstallazione; consolidamento di Karpenter con
  sandbox che dormono; kubelet che riscrive `memory.swap.max`; OOM legato alla risorsa giusta (P8). Soglia: nessuna sandbox resta
  congelata o con la richiesta bassa dopo 60 s, nessun OOM.

**Cosa si vede in produzione** (dal primo giorno, dentro il chart): metriche Prometheus e un pannello Grafana
(RAM liberata, nodi-ora risparmiati stimati, tempi di sveglia p50/p99, risvegli in coda, OOM dopo un risveglio, letture
e scritture dello swap, CPU e RAM di fenvixd); allarmi su OOM dopo un risveglio, sveglia p99 oltre la regola, swap
del nodo quasi pieno, fenvixd fermo. Non è la web app: quella resta "dopo" come deciso da Mirco.

## 7. Cosa chiedo a Mirco (uno alla volta, quando serve)
1. Sì al piano (poi parte T1, che è codice gratis su questa macchina, con v1 e il banco della prova 6).
2. Sì alla spesa per T0-T5: due server Hetzner CCX23 (circa 20 € a settimana ciascuno) per tutte le settimane fino
   al pilot: **259-418 € + IVA in tutto** (6,5-10,5 settimane).
3. Sì alla spesa per T5: cluster GKE Standard zonale in us-central1 con 2 nodi e2-standard-4 e un nodo
   n2-standard-4 con virtualizzazione annidata per M7a, dischi di avvio compresi: **85-203 $ + IVA** per 1-2
   settimane (il minimo vale se il credito gratuito di gestione dell'account non è già usato da un altro cluster).
4. Sì alla spesa per T7: un server dedicato Hetzner AX42 con KVM, **129-182 € + IVA** per 3-5 settimane, più una
   CCX23 per T6 e T8 in parallelo, **60-100 € + IVA**.
   **Totale delle macchine fino al prodotto finito: 447-700 € più 85-203 $, IVA esclusa** (`lab/exp16-costo-cluster`,
   calcolato in due modi, con il tetto mensile di Hetzner per mese di calendario).
5. Più avanti: eventuale prova gratuita di ScaleOps per M3 (account e dati che escono).

## 8. Da dove viene
Prova 6 (`lab/exp9-densita-vera/RISULTATI.md`, giro 2 in corso: i numeri possono cambiare), prova 5
(`lab/exp8-tracce/RISULTATI.md`), prova A (`lab/exp12-aggancio-sdk/RISULTATI.md`), congelamento v2
(`lab/exp13-freeze-v2/RISULTATI.md`), costo macchina (`lab/exp11-costo-macchina`), microVM
(`docs/memos/microvm-fenvixd.md`, `concorrenti-microvm.md`), installazione e vendita
(`agenti-installazione-vendita.md`), ScaleOps (`scaleops-agenti.md`). La prova "fatta in casa"
(`lab/exp14-fatta-in-casa`) dirà se un team con Claude rifà S da solo: se sì, il valore va cercato nelle righe O.

## Revisione gstack plan-ceo-review

### Giro 1 (13/12, prima del revisore esterno)
Skill `plan-ceo-review` completa, modalità SCOPE EXPANSION (scelta esplicita di Mirco, 17:56: "almeno ScaleOps e
oltre"). Accettate 4 aggiunte su 6 (prove di caos M8, pannello e allarmi, convivenza con altri controller, stato
persistente e disinstallazione sicura), una rimandata (T8), una scartata (livello compresso stile Ambar). Spec review
loop e voce esterna non eseguiti (fork senza subagenti). Decise da Claude, da rivedere.

### Revisore esterno, giro 1 (istanza di Claude tipo Plan, solo file e domanda; Codex non installato)
Verdetto: "piano non pronto per il sì di Mirco". 12 rilievi. Per ognuno ho prima cercato le prove contro, sulle fonti
ufficiali (testi grezzi della documentazione di Kubernetes, codice del kubelet, documentazione del kernel nei tag,
API di GKE e AKS, documentazione di Kata e Karpenter), poi deciso.

| # | Rilievo | Esito | Prova | Cosa è cambiato |
|---|---|---|---|---|
| 1 | Con lo swap acceso la richiesta non si cambia senza riavvio | **Accettato**, ma superabile | `resize-container-resources.md` ("Swap"); `allocation_manager.go` (v1.35.0) `disallowResizeForSwappableContainers`: il controllo guarda il **modo** di swap del kubelet, non lo swap usato | Strada principale: kubelet NoSwap sui nodi delle sandbox, `memory.swap.max` scritto da fenvixd, ordine fisso (sezione 2). Su GKE, dove il modo non si sceglie: richieste basse dalla nascita |
| 2 | LimitedSwap solo per Burstable | **Accettato** | `swap-memory-management.md`, righe sui pod Guaranteed, BestEffort e ad alta priorità | Stessa strada, vale per tutte le classi; ordine per i Guaranteed |
| 3 | Lo sfratto guidato perde lo stato; Karpenter consolida | **Accettato** | documentazione Karpenter (`karpenter.sh/do-not-disrupt`) | Niente sfratto: taint temporaneo + coda; annotazione e PDB; checkpoint in v1.1 |
| 4 | Parità incompleta (guasti, picchi) | **Accettato** | pagina ScaleOps del 26/11 riletta | P5b (posizionamento) e P8 (guasti legati alle risorse), in T3 |
| 5 | cgroup v1 in Kubernetes è finito | **Accettato** | `cgroups.md`: v1 deprecato nella 1.35, `failCgroupV1` | v1 solo fuori da Kubernetes |
| 6 | Stima senza margine; spesa del cluster gestito mancante | **Accettato in parte** | calcolo in `v1-difesa-tempi.md`; prezzi GKE ed EKS letti oggi (`lab/exp16-costo-cluster`, due modi) | 6,5-10,5 settimane con due macchine (dopo il revisore finale) e stima rifatta dopo T0 (il margine fisso del 30% non lo metto: il punto di rischio vero è T0, e lì si ricalcola); spesa di T5 tra le domande |
| 7 | Non esiste un timer del kernel sul congelamento | **Accettato** | `lab/exp13-freeze-v2/RISULTATI.md` (timer nello script + guardia) | Guardia separata `fenvix-guardia` con scadenza |
| 8 | GKE e AKS "non verificato" ma verificabile | **Accettato** | pagina GKE dello swap dei nodi; API AKS `KubeletConfig` | Fatti scritti per ogni cloud; trovato in più che GKE non permette di scegliere NoSwap |
| 9 | `memory.reclaim swappiness=`: verificare la versione | **Accettato** | `cgroup-v2.rst` nei tag: assente in 6.10, presente in 6.11; `swappiness=max` dal 6.16 | Versioni scritte nel piano |
| 10 | Sfratto per pressione di memoria della sandbox appena svegliata | **Accettato** | `node-pressure-eviction.md` (ordine di sfratto) | Richiesta rialzata prima della sveglia; caso in M5/M8 |
| 11 | microVM senza data | **Accettato** | Kata `host-cgroups.md` (`sandbox_cgroup_only`); GKE permette la virtualizzazione annidata; Hetzner Cloud no (FAQ) | M7a su Kata dentro T5, sullo stesso cluster GKE |
| 12 | Fonte aggregatore; "vende già" è troppo | **Accettato** | la pagina ScaleOps non dice se è disponibile a tutti | Video di ScaleOps aggiunto come fonte; "annunciato" |

Nessun rilievo respinto: per ognuno la prova ufficiale dava ragione al revisore. Nessuno è un motivo per ridurre il
prodotto: ognuno ha una strada.

### Giro 2 (dopo il revisore esterno)
Skill `plan-ceo-review` completa (sezioni lette per intero). Aggiornamento di gstack 1.111.0.0 → 1.111.1.0 non fatto:
cambiare software installato non è autorizzato (deciso da Claude, da rivedere). Design doc: nessuno; offerta di
`/office-hours` saltata (il piano esiste già e la direzione è di Mirco). Learnings: nessuno.

**Audit del sistema.** Ramo `claude/agenti`, nessuno stash, nessun TODOS.md (le tappe stanno nei memo). Decisioni
del ramo (`gstack-decision-search`): CEO SCOPE_EXPANSION del giro 1 (4 su 6), CEO HOLD_SCOPE di un memo di analisi.
Nessun conflitto. Ricerca: oltre alle fonti dei rilievi, API GKE `LinuxNodeConfig` (nessun campo per il modo di
swap), API AKS `KubeletConfig` (solo `failSwapOn`), prezzi GKE ed EKS.

**0A Premessa.** Il problema è la RAM delle sandbox ferme che limita i pod per nodo; il risparmio vero passa dalle
richieste (scheduler) e dai nodi tolti. Il piano lo colpisce direttamente (P3, M4). Il giro 2 trova che su GKE la
strada delle richieste a pod acceso è chiusa: senza una strada lì, la premessa "qualsiasi Kubernetes" sarebbe falsa.
Strada trovata: richieste basse dalla nascita.

**0B Codice che esiste.** Come nel giro 1 (prototipo `fenvixd.py`, aggancio, congelamento v2, banco, costi) più
`lab/exp16-costo-cluster` (nuovo, calcolo in due modi).

REALITY: premise-table finding unverified=2 (modo di swap effettivo dei nodi AKS, da confermare su un nodo; il kubelet riscrive memory.swap.max fuori dai ridimensionamenti?, prova T0) docs/memos/fenvixd-v1-piano.md:109
REALITY: already-done pass nessun altro piano v1 su origin dopo b2b78c4; questo giro aggiorna lo stesso file docs/memos/fenvixd-v1-piano.md:1
REALITY: surface-check finding NoSwap/LimitedSwap, failCgroupV1, swapConfig, swapFileSizeMB, failSwapOn, memory.reclaim swappiness, sandbox_cgroup_only, karpenter.sh/do-not-disrupt, ContainerCheckpoint verificati sulle fonti; WorkloadControlledSwap alfa 1.38 (kube_features.go) docs/memos/fenvixd-v1-piano.md:184
REALITY: binding-decisions pass niente web app ora, codice dopo il sì al piano, spese col sì, CEO giro 1 SCOPE_EXPANSION rispettato CLAUDE.md:25
REALITY: numbers pass 85-203 $, 259-418 €, 129-182 €, 60-100 € [measured: lab/exp16-costo-cluster/costo_cluster.py e verifica.sh], 6,5-10,5 settimane [estimated: lab/exp15-tempi/stima.py], 19,91 € [measured: lab/exp11-costo-macchina/risultato.txt:1], 1.34.1-gke.1341000 [measured: pagina GKE], 6.11/6.16 [measured: cgroup-v2.rst nei tag], 28/19 superato [re-measure before gate] lab/exp16-costo-cluster/costo_cluster.py:1
REALITY: deferred-asks pass nessuna issue collegata docs/memos/fenvixd-v1-piano.md:1
REALITY: pr-count pass nessuna PR prevista per questo piano (ramo claude/*; aprirle richiede il sì di Mirco) CLAUDE.md:25

PLAN_REALITY: phase=ceo rows=7/7 missing=none unverified=2 verdict=complete

**0C Stato ideale.**
```
  OGGI                          QUESTO PIANO                          TRA 12 MESI
  prototipo Python v1,   --->   Go + Helm, strada swap+richieste  --->  container, gVisor, microVM;
  banco Docker,                 per ogni cloud (NoSwap o richieste       azione scelta per attesa;
  segnali provati               basse dalla nascita), M1-M8, M7a Kata    risparmio fatturato
```

**0E Modo:** SCOPE EXPANSION (scelta esplicita di Mirco; uscita del passaggio: "Mode: SCOPE EXPANSION; approved
decisions: R1-R8 (correzioni dal revisore esterno, decise da Claude, da rivedere)."). Nessuna nuova scelta di
approccio oltre alle correzioni.

**0F/0G Espansioni del giro 2** (una per una, decise da Claude, da rivedere; nessuna rientra nei casi 1-5: la spesa
resta una domanda a Mirco): richieste basse dalla nascita per GKE (accettata); M7a su Kata in T5 (accettata);
P5b e P8 (accettate); script di installazione per cloud (accettato); `kubectl fenvix stima` (accettato);
spostamento con checkpoint (rimandato a v1.1). **10x:** il sistema che sceglie cosa fare della memoria di ogni
sandbox su ogni runtime, sapendo dal segnale quando aspetta. **Ideale:** installa, vede il risparmio in un minuto,
accende, usa meno nodi su qualsiasi cloud. **Piccole cose che piacciono** (5): `kubectl fenvix stima`; annotazione
leggibile sul pod ("dorme da 3 min, 1,2 GiB in swap"); allarme con il link al pannello; disinstallazione di prova
(`--dry-run`) che dice cosa sveglierebbe; riassunto settimanale del risparmio in Prometheus. Le ultime quattro sono
nel pannello e negli hook già accettati.

**0H.** Piano CEO aggiornato (`~/.gstack/projects/Mircoguidetti-fenvix/ceo-plans/2026-12-13-fenvixd-v1-scaleops.md`).
Spec review loop: **non disponibile** (questa istanza è un fork e non può lanciare subagenti): "Spec review
unavailable — presenting unreviewed doc". Metriche registrate con punteggio nullo. Approvazione dei documenti: A,
deciso da Claude, da rivedere.

**0I Ore di chi scrive il codice.** Ora 1: trovare il cgroup del container (non solo del pod) su v2 con driver systemd
e cgroupfs, perché `memory.swap.max` lo scrive il kubelet per container. Ore 2-3: ordine dormi/sveglia contro gli
aggiornamenti del kubelet (gara: il kubelet aggiorna il container mentre fenvixd scrive `memory.swap.max`). Ore 4-5:
il webhook delle richieste basse dalla nascita contro altri webhook (VPA) e contro Argo CD. Ora 6+: prove di caos e
M7a su Kata (memoria condivisa con virtio-fs).

### Sezioni 1-10 (giro 2)

**Sezione 1 Architettura.**
```
  install.sh (per cloud) ──> gruppo di nodi sandbox: swap + kubelet (NoSwap dove si può)
  Helm chart
   ├─ fenvix-controller (Deployment) ── API: resize (NoSwap) | webhook richieste basse (GKE) | taint temporaneo
   │        ▲ stato (annotazioni)          coda risvegli, posizionamento P5b, guasti P8
   ├─ fenvixd (DaemonSet) ── cgroup v2 del container: memory.swap.max, memory.reclaim, freezer (F)
   │        ▲ segnali (socket per pod, gettone)
   └─ fenvix-guardia (DaemonSet a parte) ── scadenze dei congelamenti
```
Rilievi: (1) il chart non può configurare il kubelet dei cloud gestiti → script di installazione per cloud
(applicato); (2) due strade per P3 secondo il cloud: un punto in più da provare, coperto da M4 su k3s e GKE
(applicato); (3) gara kubelet/fenvixd su `memory.swap.max` → prova T0 e riscrittura dopo ogni aggiornamento
(applicato). Ritorno indietro: disinstallazione con sveglia di tutte, poi il kubelet torna alla configurazione del
cliente con lo script (`install.sh --undo`).

**Sezione 2 Errori.**
```
  PASSO                     | COSA VA STORTO                          | COSA SUCCEDE (RESCUE)                 | CHI LO VEDE
  resize richiesta giù      | kubelet "Infeasible" (swap acceso)      | niente swap, metrica, modo osserva     | allarme "nodo non NoSwap"
  scrivi memory.swap.max    | il kubelet lo riscrive                  | riscrittura dopo l'evento, contatore   | metrica
  memory.reclaim            | EAGAIN / non libera abbastanza          | riprova con ritmo, poi resta sveglia   | metrica
  resize richiesta su       | rimandato, nodo pieno                   | taint + coda, nessuna sveglia          | allarme coda
  webhook richieste (GKE)   | webhook giù                             | failurePolicy Ignore: pod normale      | metrica, allarme
  congelamento (F)          | fenvixd muore                           | fenvix-guardia scongela a scadenza     | allarme
  sfratto per pressione     | uso sopra richiesta (GKE)               | soglia della coda sotto lo sfratto     | allarme soglia
```
Nessun errore senza risposta dopo le correzioni (0 lacune).

**Sezione 3 Sicurezza.** DaemonSet privilegiato che scrive nei cgroup (impatto alto, probabilità bassa): permessi
elencati, immagini firmate, nessuna lettura della memoria. Webhook nuovo (impatto medio): può cambiare solo le risorse
dei pod con l'etichetta scelta, `failurePolicy: Ignore`, certificati ruotati dal chart. Script di installazione che
tocca il kubelet (impatto alto): solo sul gruppo di nodi delle sandbox, con `--undo`, letto dal cliente prima.
3 rilievi, mitigati.

**Sezione 4 Casi limite.** Dormi durante un aggiornamento del kubelet; sveglia mentre il resize è rimandato; pod
Guaranteed con uso sopra il nuovo limite (il kubelet salta: si riprova dopo un altro swap); pod creato mentre il
webhook è giù; consolidamento di Karpenter con sandbox che dormono. Tutti con risposta; da provare in M8.

**Sezione 5 Qualità.** Tre binari (nodo, controller, guardia) giustificati: la guardia deve sopravvivere a fenvixd.
Rischio di complessità: due strade per P3. Accettato perché senza la seconda GKE resta scoperto.

**Sezione 6 Test.**
```
  COSA                         | UNITÀ | INTEGRAZIONE (k3s T0) | SISTEMA (M2-M5) | CAOS (M8)
  dormi/sveglia ordine fisso   |  sì   |  sì (Burstable, Guar.) |  M2             |  fenvixd ucciso a metà
  memory.swap.max contro kubelet|  —   |  sì (prima prova T0)   |  M2             |  aggiornamento del container
  webhook richieste basse      |  sì   |  kind                  |  M4 su GKE      |  webhook giù
  coda risvegli e taint        |  sì   |  sì                    |  M5             |  nodo pieno
  guardia congelamento         |  sì   |  sì                    |  —              |  fenvixd ucciso con F acceso
  M7a Kata                     |  —    |  —                     |  M7a GKE        |  —
```
Test da venerdì sera: M5 + M8 su GKE. Test ostile: sveglia di massa con il webhook giù.

**Sezione 7 Prestazioni.** Percorsi lenti: sveglia (swap in), coda di massa, CPU di fenvixd. Nuovo: il webhook
aggiunge latenza alla creazione dei pod (pochi ms, da misurare in M1). Nessun altro rilievo.

**Sezione 8 Osservabilità.** Aggiunti: allarme "nodo non NoSwap" (resize rifiutato), contatore delle riscritture di
`memory.swap.max`, allarme soglia della coda sotto lo sfratto, metrica del webhook. 1 lacuna chiusa.

**Sezione 9 Rilascio.** Ordine: script sui nodi → chart in modalità osserva → accensione per etichetta. Ritorno
indietro: chart giù (hook sveglia tutte), poi `install.sh --undo`. 2 rischi (script sul kubelet; webhook), mitigati.

**Sezione 10 Futuro.** Reversibilità 4/5. Debito: la seconda strada (GKE) si toglie quando `WorkloadControlledSwap`
arriva; l'imitazione di ScaleOps in M3 va tenuta aggiornata. Dopo la v1: T6 gVisor, T7 microVM (M7a dà la base).

**Sezione 11 Design.** SKIPPED (no UI scope): niente web app in questa fase, per decisione di Mirco.

**Voce esterna (giro 2):** Codex non installato (`CODEX_MODE: not_installed`); il ripiego (subagente Plan) non è
partito perché questa istanza è un fork e non può lanciare subagenti. Outside voice unavailable: fork senza
subagenti. **Il secondo giro del revisore esterno va lanciato dalla sessione principale** (CLAUDE.md).

### Registro delle decisioni (giro 2)

| ID e responsabile | Contratto e prova | Attuale | Proposto | Stato | Approvazione e ambito |
|---|---|---|---|---|---|
| R1 Claude | resize con swap (allocation_manager.go) | NoSwap + swap.max di fenvixd | — | approvato | deciso da Claude, da rivedere; dentro la direzione di Mirco 17:56 |
| R2 Claude | QoS e swap | swap per tutte le classi | — | approvato | come R1 |
| R3 Claude | niente sfratto | taint + coda + do-not-disrupt | checkpoint v1.1 | approvato / rimandato | come R1 |
| R4 Claude | parità ScaleOps | P5b, P8 | eBPF v1.1 | approvato | come R1 |
| R5 Claude | cgroup v1 | solo fuori da Kubernetes | — | approvato | come R1 |
| R6 Claude | stima | 6,5-10,5 settimane al pilot (9,5-15,5 al prodotto finito), ricalcolo dopo T0 | — | approvato | come R1; spesa T5 = domanda a Mirco (caso 1) |
| R7 Claude | guardia | DaemonSet `fenvix-guardia` | — | approvato | come R1 |
| R8 Claude | M7a in T5 | Kata su GKE annidato | — | approvato | come R1; spesa dentro la domanda di T5 |
| R9 Claude | GKE senza NoSwap | richieste basse dalla nascita | — | approvato | deciso da Claude, da rivedere |
| R10 Claude | script per cloud, `kubectl fenvix stima` | accettati | — | approvato | deciso da Claude, da rivedere |

Approval readiness: PASS (R1-R10, tutte "deciso da Claude, da rivedere" secondo CLAUDE.md "Ai punti di approvazione"; le spese restano domande a Mirco)

**Non in questo piano:** livello compresso stile Ambar (scartato, giro 1); scelta automatica dell'azione (v1.1, T8);
spostamento con checkpoint (v1.1); mappa delle dipendenze con eBPF (v1.1).
**Cosa esiste già:** prototipo, aggancio, congelamento v2, banco della prova 6, calcoli dei costi.
**Differenza con lo stato ideale:** restano gVisor, microVM da prodotto e la scelta automatica dell'azione.

### Registro dei guasti
```
  CODICE                 | GUASTO                  | RIMEDIO? | TEST?   | COSA SI VEDE    | LOG?
  resize giù             | Infeasible              | sì       | T0, M1  | allarme         | sì
  memory.swap.max        | riscritto dal kubelet   | sì       | T0, M8  | metrica         | sì
  sveglia                | nodo pieno              | sì       | M5, M8  | allarme coda    | sì
  webhook                | giù                     | sì       | M8      | allarme         | sì
  congelamento           | fenvixd muore           | sì       | M8      | allarme         | sì
  sfratto (GKE)          | uso sopra richiesta     | sì       | M5      | allarme soglia  | sì
  Karpenter              | consolida sandbox ferme | sì       | M8      | metrica         | sì
```
0 lacune critiche.

```
  +====================================================================+
  |            MEGA PLAN REVIEW — COMPLETION SUMMARY (giro 2)          |
  +====================================================================+
  | Mode selected        | SCOPE EXPANSION                             |
  | System Audit         | 12 rilievi esterni verificati; GKE senza NoSwap |
  | Step 0               | espansione; 6 proposte, 5 accettate, 1 rimandata |
  | Section 1  (Arch)    | 3 issues found                              |
  | Section 2  (Errors)  | 7 error paths mapped, 0 GAPS                |
  | Section 3  (Security)| 3 issues found, 2 High severity             |
  | Section 4  (Data/UX) | 5 edge cases mapped, 0 unhandled            |
  | Section 5  (Quality) | 1 issues found                              |
  | Section 6  (Tests)   | Diagram produced, 0 gaps                    |
  | Section 7  (Perf)    | 1 issues found                              |
  | Section 8  (Observ)  | 1 gaps found                                |
  | Section 9  (Deploy)  | 2 risks flagged                             |
  | Section 10 (Future)  | Reversibility: 4/5, debt items: 2           |
  | Section 11 (Design)  | SKIPPED (no UI scope)                       |
  +--------------------------------------------------------------------+
  | NOT in scope         | written (4 items)                           |
  | What already exists  | written                                     |
  | Dream state delta    | written                                     |
  | Error/rescue registry| 7 rows, 0 CRITICAL GAPS                     |
  | Failure modes        | 7 total, 0 CRITICAL GAPS                    |
  | TODOS.md updates     | 0 items proposed (v1.1 nel piano)           |
  | Scope proposals      | 6 proposed, 5 accepted                      |
  | CEO plan             | written                                     |
  | Outside voice        | codex not_installed; fallback unavailable (fork) |
  | Lake Score           | N/A                                         |
  | Diagrams produced    | 5 (architettura, stato ideale, errori, test, guasti) |
  | Stale diagrams found | 1 (diagramma della sezione 2: manca la guardia; aggiornato) |
  | Unresolved decisions | 1 (listed below)                            |
  | Reality rows         | 7/7 rows (PLAN_REALITY), 2 unverified       |
  +====================================================================+
```

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 2 | ISSUES OPEN | 6 proposals, 5 accepted, 1 deferred (giro 2; giro 1: 6, 4, 1) |
| Outside Review | Claude subagent tipo Plan (native fallback, sessione principale) | Independent 2nd opinion | 1 | issues_found | 12 findings (native); 12 resolved; 0 unresolved. Giro 2: unavailable, fork senza subagenti; no completed external review |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 1 | ISSUES OPEN | giro 1 in `fenvixd-v1-eng-review.md`: 10 rilievi (1 critico di progetto, accettato), piano di costruzione delle parti gratis; revisore esterno da lanciare |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | nessuna interfaccia |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex non installato; giro 1: ripiego nativo (istanza di Claude tipo Plan) completato dalla sessione principale, 12 rilievi, tutti applicati con prova; giro 2: unavailable (fork senza subagenti). Nessuna copertura da un fornitore esterno diverso.
- **VERDICT:** nessuna revisione CLEAR; eng review required.

**UNRESOLVED DECISIONS:**
- Revisore esterno, giro 2 sulle correzioni: da lanciare dalla sessione principale (CLAUDE.md)
- Sì di Mirco al piano, dopo il revisore esterno e la `plan-eng-review` (caso 5)
- Sì di Mirco alle spese di T0 e T5 (caso 1)

## Revisore esterno finale e correzioni (13/12/2026, sera)

- **Revisore esterno** (istanza di Claude tipo Plan, solo file e domanda; Codex non installato): 9 rilievi, nessuno
  critico, 2 alti. Controllati uno per uno sulle fonti prima di accettarli; tutti confermati e applicati:
  1. GKE: con LimitedSwap lo swap è proporzionale alla richiesta (formula in `swap-memory-management.md`), e un pod
     Guaranteed con la richiesta abbassata diventa Burstable → strada in sezione 2 (fenvixd scrive lo swap dopo la
     creazione; il kubelet lo scrive solo a creazione e aggiornamento, `kuberuntime_container_linux.go`).
  2. M7a: le VM E2 non ammettono la virtualizzazione annidata (documentazione Compute Engine) → nodo n2-standard-4,
     costo dentro T5 (85-203 $), una sola cifra in tutti i file.
  3. Politiche statiche di CPU e Memory manager: niente ridimensionamento a pod acceso (documentazione del
     ridimensionamento) → nuova riga di rischio con la sua strada.
  5. Stima: T4 diviso in T4a e T4b (T4b dopo T3), Demo nel grafo, T4 allargato, due sessioni di Claude in parallelo
     scritte → 6,5-10,5 settimane al pilot, 9,5-15,5 al prodotto finito (`lab/exp15-tempi/stima.py`, due modi).
  6. T7 senza macchina con KVM → server dedicato Hetzner AX42, 129-165 € + IVA (corretto dopo il giro 3: 129-182 €).
  7-8. Dischi, regione, credito di gestione e un vero secondo metodo in `lab/exp16-costo-cluster` (README).
  9. Spesa totale scritta nelle domande: 388-583 € più 85-203 $, IVA esclusa (corretto dopo il giro 3: 447-700 € più 85-203 $).
- **Skill gstack:** `review` in modalità completa con `--all-specialists` sui file cambiati. Fatta da un fork, che
  non può lanciare subagenti: gli specialisti (calcoli, coerenza tra file, fonti, casi limite) sono stati fatti in
  linea, non da istanze separate. Trovati e corretti 2 punti informativi: il disco di default dell'API GKE è
  pd-standard (il calcolo con pd-balanced è un tetto) e il confronto tra i due metodi ora è scritto nel README.
  Revisore esterno della skill: Codex non installato; il secondo giro del revisore esterno su queste correzioni va
  lanciato dalla sessione principale.

## Giri di revisione (metodo di CLAUDE.md del 13/12: finito solo con un giro pulito, zero critici e zero alti)

| Giro | Chi | Critici | Alti | Medi | Bassi | Esito |
|---|---|---|---|---|---|---|
| 1 | revisore esterno (12 rilievi) + plan-ceo-review | 1 | 5 | 5 | 1 | corretti tutti, con prova |
| 2 | revisore esterno nuovo (finale) + review completa in linea | 0 | 2 | 4 | 3 | corretti tutti |
| 3 | revisore esterno nuovo | 0 | 0 | 3 | 5 | **pulito**; corretti tutti (vedi sotto) |

**Correzioni dopo il giro 3**, tutte controllate sul codice del kubelet (`handlers.go` sul ramo principale, `allocation_manager.go` al tag v1.35.0, `kuberuntime_container_linux.go`)
o rifatte con i due programmi:
1. Politiche statiche: il blocco vale solo per i pod Guaranteed; il CPU manager statico blocca solo la CPU, il
   Memory manager statico la memoria → riga di rischio riscritta (con il solo CPU manager statico si abbassa
   richiesta e limite di memoria insieme).
2. Tetto mensile di Hetzner per mese di calendario: tutti e due i metodi ora provano ogni ora di partenza → AX42
   129-182 € (era 129-165); il secondo metodo ora usa ore intere (l'errore di un'ora da 0,16 € è sparito).
3. T6 e T8 in parallelo a T7 hanno la loro macchina: una CCX23, 60-100 €. Totale delle macchine: **447-700 € più
   85-203 $**, IVA esclusa.
4. Risorse a livello di pod: il kubelet scrive anche lo swap del cgroup del pod → fenvixd scrive o controlla anche
   quello (sezione 2, prova in T5).
5. Riavvio del container: cgroup nuovo → fenvixd riscrive lo swap a ogni (ri)partenza.
6. Kata su GKE: gruppo di nodi `UBUNTU_CONTAINERD` con `--enable-nested-virtualization`.
7. Errore di un'ora nel secondo metodo: corretto (vedi 2).
8. Righe vecchie nel memo dei tempi: segnate come storia.

Le correzioni cambiano numeri (spese): per il metodo serve un **giro 4** di rilettura, lanciato dalla sessione
principale. Fino ad allora il piano non è "finito".


**Skill gstack dopo il giro 3:** `review` completa con `--all-specialists`, fatta **in linea** da un fork (che non può
lanciare subagenti). Gli specialisti fatti in linea sono stati calcoli, coerenza tra file, fonti e casi limite, con i
due programmi rieseguiti: stesso totale, 447,42-699,77 €. Non ha trovato nessun rilievo nuovo. Tabella di marcia
ripubblicata (versione 1797187813-3dd6).
