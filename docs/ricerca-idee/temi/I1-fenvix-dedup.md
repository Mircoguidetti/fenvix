# I1 — Fenvix con un metodo diverso: togliere la RAM UGUALE tra sandbox (dedup)

Ricercatore I1, 13/12/2026 sera. Ruolo: prima avvocato del diavolo, poi difensore.

## Cosa ha verificato / cosa NON ha verificato
- Verificato (pagine lette, citate con ID): come funzionano AgentZip, TrEnv, DSec, Cortex, KSM, Zeroboot, forkd, boxd, Kata templating, gVisor, Firecracker (KSM, hugepages, memfd condiviso), DigitalOcean Managed Agents, agent-sandbox (swap su GKE), Sandman (Amazon), CoreWeave, OpenAI (riassunto ZenML), ScaleOps (blog 26/11/2026); fonti sulla sicurezza (Red Hat CVE-2024-0564, VMware/The Register, Firecracker, Proxmox, Kata, LWN 2026, arXiv 2607.17518).
- Calcolo del valore: `calcoli/I1_valore_dedup.py` (moltiplica) e `calcoli/I1_valore_dedup.awk` (conta nodi ora per ora), uscite `.out`; i due modi danno gli stessi ordini di grandezza (scarti solo da arrotondamento dei nodi).
- NON verificato: nessuna misura fatta da me su sandbox vere; la quota f di RAM tolta "in più" dei mezzi gratis è uno SCENARIO (10/25/40%) [deduzione]; nessun dato pubblico su quanta RAM uguale c'è tra sandbox di clienti medi (solo laboratori grandi e articoli).
- Revisione: questo lavoro NON è passato da gstack `review` né dal revisore esterno (un sotto-agente non può lanciarli). Non è finito finché la sessione principale non lo fa.

**Letti per intero (26):** I1001, I1006, I1008, I1009, I1012, I1013, I1014, I1015, I1017, I1018, I1019, I1020, I1021, I1022, I1023, I1024, I1026, I1029, I1030; più G4003 (AgentZip), G4011 (TrEnv, senza bibliografia), G4012 (DSec), G4010 (Cortex), G4026 (KSM kernel), G3018 (Google ACE), G3001 (agent-sandbox README).
**Letti in parte:** I1011 (abstract, intro, sfondo, conclusioni), I1025 (gran parte), I1027 (abstract + sezione memoria), I1028 (abstract + intro), I1031 (gran parte), I1032 (testo principale fino a §8, appendici no), G4019 e G4027 e G4001 (sezioni sulla memoria).
**Bloccate (7):** I1002, I1003, I1004 (certificato TLS del sito sbagliato, non aggirato), I1005 (vuota), I1007 (404), I1010 (403), I1016 (403).
**Scaricate e non lette:** I1033, I1034. **Ricerche usate:** 12 di 40.

## Cosa vendiamo e a chi
Un programma sul nodo che fa condividere le pagine di memoria IDENTICHE tra sandbox simili **dello stesso cliente**, a chi fa girare molte sandbox di agenti (piattaforme di sandbox, app builder, laboratori che fanno RL e valutazioni, anche su Kubernetes).

---

## (a) I numeri di AgentZip e TrEnv reggono su carichi veri?
**Avvocato del diavolo: non si possono usare così.**
- AgentZip: preprint (arXiv set. 2026, non revisionato), un solo server, tracce rigiocate di R2E-Gym su 10 repo Python; "Rollout" = **16 traiettorie sorelle dello stesso compito** [fonte: G4003]. Misura la memoria "propria" della sandbox, che **esclude il modello già condiviso con copy-on-write** [fonte: G4003]: è risparmio sopra uno snapshot condiviso, non sopra container normali. Non misura quante sandbox entrano in un nodo. Rallentamento 1,40x (Rollout) e 1,47x (GAF), contro 1,44x/1,12x del solo zswap [fonte: G4003]; senza prefetch 3,05x/2,76x.
- La somiglianza crolla fuori dal caso "fratelli": dal 96% al 76% in Rollout, 48–51% in GAF [fonte: G4003]. In produzione DeepSeek il numero di sandbox per immagine è basso: container mediana 3, p90 28; microVM mediana 1, p90 3 [fonte: G4012].
- TrEnv: il 61% contro E2B è memoria di **picco** e viene dalla page cache condivisa (virtio-pmem di base in sola lettura) [fonte: G4011]; va dal 10 al 61% secondo quanto file usa l'agente; prove su 6 agenti piccoli; richiede modifiche al kernel (3.500 righe), a CRIU (2.900) e Cloud Hypervisor [fonte: G4011].
**Difensore:** il meccanismo esiste anche in produzione: DSec (DeepSeek, 380K sandbox contemporanee) toglie il 40,2% del picco con virtio-pmem DAX e il 21,2% nel tempo con DAMON + balloon [fonte: G4012]. Kata templating: 100 container da 128 MB, 9 GB risparmiati (~72%) [fonte: I1024]. Quindi la RAM uguale c'è davvero.
**Ma:** DSec scrive "No kernel modifications are required; the implementation consists entirely of configuration" [fonte: G4012] → il grosso si ottiene gratis.

## (b) Lo fanno già gratis?
Sì, in gran parte:
- **Page cache e immagini (container runc):** overlayfs condivide già la cache dei livelli di sola lettura tra container della stessa immagine [deduzione, coerente con I1022 e con agent-sandbox che parla di "file-backed page caches (Chrome binaries)" I1023].
- **Fork copy-on-write da snapshot:** Zeroboot (open source, ~265 KB per sandbox, prototipo) [fonte: I1013]; forkd/Sandstorm (open source) [fonte: I1015]; boxd (syscall `import_cow_range`) [fonte: I1014]; Cortex (in casa) [fonte: G4010]; Kata VM templating [fonte: I1024]; Google ACE: "thousands of memory-deduplicated copies" per RL [fonte: G3018].
- **KSM:** nel kernel, gratis; ma lavora solo su pagine anonime private, non su hugetlb, DAX o memoria condivisa [fonte: G4026]; gVisor tiene la memoria delle app in un unico memfd (shmem) [fonte: I1021]; E2B usa hugepages [fonte: G4019]; Firecracker raccomanda di **spegnere KSM** [fonte: I1008].
- **Chi NON lo fa:** DigitalOcean Managed Agents ripristina la memoria con `UFFDIO_COPY` (copia privata per ogni VM) e dice "Lifecycle capture currently snapshots the full memory image" [fonte: I1017]: la dedup c'è solo nello storage (chunk CAS), non in RAM. Sandman (Amazon) usa container runc con richieste = limiti, "We do not overcommit" [fonte: I1032]. Quindi uno spazio c'è per piattaforme medie su Firecracker che non hanno fatto il lavoro.

## (c) Perché ScaleOps non lo fa, e può aggiungerlo presto?
- ScaleOps = operatore Kubernetes + eBPF + swap su un pool di nodi suo, parte da EKS con Karpenter, "no code changes"; nel blog del 26/11/2026 nessuna parola su dedup, KSM o microVM [fonte: I1018].
- Motivo tecnico [deduzione]: la dedup vera (fork da snapshot, backend UFFD, virtio-pmem) richiede di controllare il **runtime/VMM**, non i pod. Un operatore che cambia richieste e swap non tocca questo livello. In più lo swap rompe la condivisione KSM quando una pagina torna in RAM [fonte: G4026].
- Può aggiungerlo presto? Per pod runc sì, in parte: KSM per processo (`prctl PR_SET_MEMORY_MERGE`, kernel ≥6.4, o systemd `MemoryKSM`) [fonte: G4026, I1026] si accende sul pool di nodi che già gestisce [deduzione]. Ma vale poco: in AgentZip KSM+zswap fa 51,24% contro 48,66% del solo zswap su Rollout [fonte: G4003].
- **Punto che pesa contro la dedup su Kubernetes:** dove richiesta = limite (Sandman: 8 GiB richiesti, uso medio misurato **1,9% della memoria richiesta** su 198 pod [fonte: I1032]) liberare pagine fisiche non mette una sandbox in più nel nodo: lo scheduler conta le richieste. Per incassare serve abbassare le richieste, cioè il mestiere di ScaleOps. La dedup da sola, su K8s, non vende.

## (d) Quanta RAM duplicata c'è davvero, e chi paga
- Fonti: Ambar: nei container il processo del compito è 2,5–6% della memoria, ambiente 40–46%, harness 28%, piattaforma 24–27%; circa metà è page cache [fonte: G4001]. Nexus: SDK cloud 19% + RPC 5% → oltre 25% duplicato per VM [fonte: I1027]. Kata templating ~72% su container piccoli [fonte: I1024].
- Chi gira tante sandbox simili: laboratori RL (Amazon Sandman: 3,13 milioni di sandbox per 122 run in 2 settimane, picco 11.858 [fonte: I1032]; IBM "thousands of sandboxes in parallel per training step" e Mistral su CoreWeave [fonte: I1020]; Daytona: RL e valutazioni "roughly half of all usage" [fonte: G2022]).
- **Valore per un cliente** (calcoli/I1_valore_dedup.py, rifatto in I1_valore_dedup.awk):

| Cliente (ipotesi) | Spesa RAM/anno | Risparmio f=10–40% | Nostra parte 20% |
|---|---|---|---|
| Piattaforma media 2.000 × 0,5 GiB, prezzo RAM Fargate | 39 mila $ | 3,9–15,6 mila $ | 0,8–3,1 mila $ |
| Stessa, prezzo listino Daytona | 142 mila $ | 14–57 mila $ | 2,8–11,4 mila $ |
| RL tipo Sandman 5.000 × 0,15 GiB usati, Fargate | 29 mila $ | 2,9–11,7 mila $ | 0,6–2,3 mila $ |
| Scala DSec 380.000 × 0,66 GB, Fargate | 9,8 M$ | 1,0–3,9 M$ | 0,2–0,8 M$ |

  [deduzione dal calcolo] Per un cliente medio la dedup vale poche migliaia di dollari l'anno per noi: meno di un pilot. Vale milioni solo alla scala di DeepSeek/Google/Amazon, che lo fanno in casa (DSec con sola configurazione [fonte: G4012], ACE [fonte: G3018], Cortex [fonte: G4010]). La riga "Sandman 8 GiB richiesti" (1,6 M$) vale solo se si abbassano le richieste: è il mercato di ScaleOps/rightsizing, non della dedup.

## (e) Sicurezza: condividere pagine tra clienti diversi
**Avvocato del diavolo: tra clienti diversi è vietato in pratica.**
- VMware ha spento la condivisione tra VM per default dopo l'attacco Flush+Reload su AES; "may increase the amount of host memory required" [fonte: I1006].
- Firecracker: "Users should disable Kernel Samepage Merging to mitigate side channel issues" [fonte: I1008]. Proxmox consiglia di spegnere KSM per l'hosting [fonte: I1009]. Kata: "do not use VM templating or KSM" se serve isolamento [fonte: I1024]. CVE-2024-0564: mitigazione = spegnere la dedup [fonte: I1001]. Nexus: "Serverless providers disable guest memory page sharing across VMs to prevent timing attacks" [fonte: I1027].
- Anche la sola page cache condivisa perde informazioni tra container e VM (OverlayFS, virtio-fs, loop device) [fonte: I1011]; nuove falle nel 2026 [fonte: I1012].
**Difensore:** non uccide l'idea se la condivisione resta **dentro lo stesso cliente**: TrEnv "only enable it for functions from the same users" [fonte: G4011]; AgentZip usa namespace per cliente [fonte: G4003]; KSM a Meta: "if you control your workload then this is less of a worry" [fonte: I1026]. Le flotte RL/valutazione di un laboratorio sono di un solo cliente. Però per le piattaforme multi-cliente la parte condivisibile si riduce alle sandbox dello stesso cliente.

---

## Scheda

**(1) Chi lo vende già.** Nessuno vende "dedup di RAM per sandbox" come prodotto a sé trovato in 12 ricerche. Lo fanno dentro il proprio prodotto: E2B (template memfile, hugepages) [fonte: G4019], Google ACE (preview, solo Google) [fonte: G3018], Zeroboot (open source + servizio gestito in accesso anticipato) [fonte: I1013], boxd [fonte: I1014], forkd (open source) [fonte: I1015], Modal memsnap [fonte: G4027]. MemVerge non è concorrente: è passata a "memoria" semantica per agenti [fonte: I1029]. ScaleOps fa swap, non dedup [fonte: I1018]; lo swap per densità è anche gratis e documentato in agent-sandbox (+66% pod con runc su GKE) [fonte: I1023].
**(2) I clienti lo fanno in casa?** Sì, i grandi: DeepSeek (configurazione) [fonte: G4012], Google [fonte: G3018], OpenAI (microVM, balloon, snapshot incrementali) [fonte: I1019], Amazon Sandman (in casa, nessuna dedup) [fonte: I1032], Cortex [fonte: G4010].
**(3) Chi paga e quanto.** Firma chi paga i nodi delle sandbox (capo infrastruttura della piattaforma o del gruppo RL) [deduzione]. Valore: tabella sopra; piccolo per i medi.
**(4) Difendibile contro "lo rifaccio con Claude e open source"?** Poco. Il grosso è configurazione nota (DSec) o codice open source (Zeroboot, forkd, Kata). Resta difendibile solo l'ingegneria fine: backend UFFD con prefetch, dizionari per gruppi di sandbox, garanzie di isolamento per cliente [deduzione]. Copiabile da una squadra forte.

**(5) Domande di un investitore.**
- Perché voi e non ScaleOps? ScaleOps lavora sui pod (richieste, swap); la dedup richiede il runtime [fonte: I1018; deduzione]. Ma questo è anche il motivo per cui su K8s puro la dedup non rende senza abbassare le richieste.
- Cosa fate in più? Swap/congelamento (fenvixd) + condivisione dentro il cliente, sullo stesso nodo e con gli stessi segnali dell'agente [deduzione].
- Modo diverso "stile Olix": sì, metodo diverso nello stesso mercato. Ma da solo il valore per cliente medio è basso (tabella).

**(6) Cosa provare (gratis, su questa macchina, dentro le regole di CLAUDE.md):**
1. Misurare quanta RAM è uguale tra N sandbox dello stesso compito e di compiti diversi: avviare 10–20 processi di agente finto (Python + server di linguaggio) in cgroup creati da me e confrontare le pagine (hash di `/proc/<pid>/pagemap`+`/proc/<pid>/mem` o KSM con `prctl` sui soli miei processi, che non tocca lo swap né `/proc/sys`). Da verificare prima che `prctl PR_SET_MEMORY_MERGE` non richieda scritture in `/sys/kernel/mm/ksm/run` (quella sì richiede il sì di Mirko).
2. Misurare la quota IN PIÙ rispetto alla page cache già condivisa da overlayfs: è il numero f che manca al calcolo.
3. Misurare insieme swap + dedup: lo swap rompe la condivisione al rientro [fonte: G4026].

**(7) Verdetto: regge con condizioni** (non "cade": non ho la misura di f su sandbox vere, quindi non posso dire che il valore è zero).
Condizioni:
- Solo come **aggiunta a fenvixd**, non come prodotto a sé: per un cliente medio vale 0,6–11 mila $/anno per noi (tabella).
- Solo **dentro lo stesso cliente** (sicurezza, sezione e).
- Solo su runtime con snapshot/fork (Firecracker, Kata, Cloud Hypervisor) di piattaforme medie che non l'hanno già fatto (esempio pubblico: DigitalOcean copia la memoria per VM [fonte: I1017]); su K8s con richieste = limiti non rende senza rightsizing.
- La prova (6) deve mostrare f ≥ 25% oltre la page cache già condivisa, con rallentamento accettabile.

## Il modo diverso
Non "mandare via" la memoria di chi aspetta (ScaleOps, swap), ma non tenerne due copie quando è uguale. È diverso davvero, ma i grandi lo fanno già in casa e gratis, e i medi ne ricavano poco.

## Esito
Regge con condizioni, come pezzo di fenvixd e non come prodotto. Il punto più debole trovato: su Kubernetes la RAM liberata non vale nulla se le richieste dei pod non scendono (Sandman: uso medio 1,9% del richiesto [fonte: I1032]).

## Cosa non ho potuto verificare
- La quota f di RAM tolta oltre i mezzi gratis su sandbox vere di clienti medi: nessuna fonte pubblica trovata; va misurata (prova 6.1–6.2).
- Le pagine di ricerca sugli attacchi di dedup (I1002–I1004): bloccate per certificato del sito; uso fonti secondarie (I1006, I1001, I1008).
- Prezzi reali dei concorrenti per la dedup: nessuno la vende a parte.
- Se `prctl PR_SET_MEMORY_MERGE` funziona senza accendere KSM a livello di sistema su questa macchina: da controllare prima della prova.
- Il riassunto ZenML del talk OpenAI (I1019) non è la fonte originale.
