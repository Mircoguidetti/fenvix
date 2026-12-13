# fenvixd v1: revisione tecnica (plan-eng-review) e piano di costruzione delle parti gratis (13/12/2026)

## Cosa ha verificato / cosa NON ha verificato

**Verificato (su questa macchina o sulle fonti, il 13/12 sera):**
- Su questa macchina la memoria è solo su cgroup v1: la gerarchia v2 (`/sys/fs/cgroup/unified`) ha solo il
  controller `hugetlb` (`cgroup.controllers`). Lo swap è spento (`SwapTotal: 0`). Non c'è `/dev/kvm`. Docker non
  gira. Go 1.24.7 installato; i moduli Go si scaricano dal proxy.
- Un apiserver Kubernetes 1.35 vero (envtest: `kube-apiserver` + `etcd`, scaricati da `setup-envtest`) parte qui
  come processo normale e accetta il ridimensionamento in place di un pod (`UpdateResize`, 1 GiB → 256 MiB, prova
  in `lab/exp17-sonde-v1`, 4 s). controller-runtime v0.23 vuole Go 1.25 (scaricato da solo dal proxy).
- Nel cgroupfs non si possono creare file (prova: `touch` → `Permission denied`); gli attributi estesi `user.*` su
  una cartella cgroup v2 sì (prova: scritto e riletto `user.fenvix.scadenza`).
- Kernel 6.18 (`mm/madvise.c`, tag v6.18): `process_madvise` su un altro processo accetta `MADV_WILLNEED`, e
  `madvise_willneed` sulla memoria anonima riporta in RAM le pagine in swap (`swapin_walk_ops`).
- I controller di cgroup v2 sono CPU, memoria, IO, PID, cpuset, RDMA, HugeTLB, misc (`cgroup-v2.rst`, tag v6.18):
  **nessun contatore di byte di rete**.
- Nel `KubeletConfiguration` il modo di swap è `memorySwap.swapBehavior` (`types.go` della 1.35, righe 649 e 1036).
- Helm (v3.22.2) e kubeconform (v0.8.0) esistono come moduli Go con versione fissata.

**NON verificato (o non trattato):**
- Il comportamento del kubelet vero (riscrittura di `memory.swap.max`, tempo per applicare un ridimensionamento,
  sfratti): qui non c'è un kubelet. Si prova in T0, che aspetta il sì alla spesa.
- `memory.reclaim` e `memory.swap.max` su v2: qui la memoria non è su v2. Si provano in T0.
- kind e k3s: non provati. kind vuole Docker acceso (sì di Mirco, caso 4) e con il kubelet 1.35 su un host cgroup
  v1 non parte di default (`failCgroupV1`, dal piano); servirebbe poco.
- Il carico di scritture sull'API con molte sandbox per nodo: da misurare in M1/M5.

Revisione del piano `docs/memos/fenvixd-v1-piano.md` (commit 18d4627). Skill gstack `plan-eng-review` completa,
**giro 1**. Fatta da un fork della sessione principale, che non può lanciare subagenti: il revisore esterno
(seconda opinione) va lanciato dalla sessione principale prima di dire finito questo passo (CLAUDE.md).
Direzione di Mirco (13/12, 18:48): la costruzione in Go non si blocca, niente clienti; il server a pagamento aspetta
il suo sì. Aggiornamento di gstack 1.111.0.0 → 1.111.1.0 non fatto: cambiare software installato non è autorizzato.

**Prior learning applied: [k8s-swap-resize] (confidence 9/10, from 2026-12-13).** Il kubelet rifiuta il
ridimensionamento della memoria se il modo di swap non è NoSwap: la strada del piano (NoSwap + `memory.swap.max`
scritto da fenvixd) resta la base di questa revisione.

## Scope Challenge

**A. Cosa esiste già.** Nessun codice Go nel repo (`git ls-files` non ha file `.go`; nessun commit dopo 18d4627 sul
piano). Da riusare come specifica e come casi di prova, non come codice: il prototipo Python
`lab/exp9-densita-vera/script/fenvixd.py` (protocollo a righe su socket, `process_madvise` a pezzi con `continua`,
`force_empty`/`memory.reclaim`, congelamento v1), l'aggancio `lab/exp12-aggancio-sdk/fenvix_hooks.py` (resta in
Python: è l'SDK di Claude in Python), la prova del congelamento v2 `lab/exp13-freeze-v2`, le tracce della prova 5
(`lab/exp8-tracce`) per tarare chi è fermo. Librerie già pronte: client-go e controller-runtime (informer,
webhook, envtest), Helm.

**Minimo per l'obiettivo.** Nessun taglio: la direzione di Mirco è "almeno ScaleOps e oltre, senza tagli". Le parti
che aspettano T0 non si tagliano: si costruiscono con prove finte e si chiudono su T0.

**Complessità.** Il lavoro proposto è ben sopra 8 file e porta 3 servizi nuovi (nodo, controller, guardia) più il
webhook e il chart: la soglia della skill scatta. Domande della soglia, decise da Claude secondo CLAUDE.md ("ai punti
di approvazione scelgo la raccomandazione"), da rivedere:
- **Tagli di funzioni:** nessuno proposto (direzione di Mirco).
- **D1 struttura (`plan-eng-review-structure`).** *Disposizione originale:* tre binari (fenvixd, controller, guardia),
  tre immagini. *Disposizione più piccola:* **un solo modulo Go e un solo binario `fenvix` con sottocomandi
  (`nodo`, `controller`, `guardia`), una sola immagine, tre carichi nel chart** (DaemonSet nodo, Deployment
  controller con il webhook, DaemonSet guardia). Mantiene tutto: la guardia resta un processo separato che
  sopravvive a fenvixd. Scelta: **disposizione più piccola**, deciso da Claude, da rivedere. Motivo: un'immagine da
  firmare e da portare in air-gapped invece di tre; stesso isolamento dei processi.
- Registro: `feature answers: nessun taglio; structure: B (disposizione più piccola, deciso da Claude); accepted
  scope: tutto il piano v1; pending remedies: R12`.

**Ricerca.** Le scelte nuove (informer per nodo, webhook di mutazione, envtest) sono gli strumenti standard di
controller-runtime [Layer 1]. Ricerca via Aside non disponibile; ho usato le fonti primarie (codice del kernel e di
Kubernetes nei tag) e prove su questa macchina.

**TODOS.md:** non esiste; le tappe stanno nel piano. **Distribuzione:** immagine unica multi-architettura (amd64,
arm64), chart Helm in un registro OCI; la pubblicazione è fuori da questo passo (rendere pubblico = caso 2).

REALITY: premise-table finding unverified=3 (riscrittura di memory.swap.max dal kubelet, tempo di attuazione del ridimensionamento, carico di scritture sull'API: tutti su T0/M1/M5) docs/memos/fenvixd-v1-piano.md:121
REALITY: already-done pass nessun codice Go e nessun commit sul piano dopo 18d4627 (git log origin/claude/agenti) docs/memos/fenvixd-v1-piano.md:1
REALITY: surface-check finding `swapBehavior: NoSwap` va scritto `memorySwap.swapBehavior` (types.go 1.35:649,1036) docs/memos/fenvixd-v1-piano.md:106; UpdateResize e envtest 1.35 provati lab/exp17-sonde-v1/RISULTATI.md:6; process_madvise MADV_WILLNEED remoto nel 6.18 lab/exp17-sonde-v1/madvise_v6.18_1555-1567.c.txt:7
REALITY: binding-decisions pass CEO SCOPE_EXPANSION (giri 1-2) rispettata; niente clienti e Go non bloccato (Mirco 18:48); spese col sì CLAUDE.md:39
REALITY: numbers pass 1 GiB→256 MiB e 4 s [measured: lab/exp17-sonde-v1/RISULTATI.md:6]; controller cgroup v2 = hugetlb e SwapTotal 0 [measured: lab/exp17-sonde-v1/RISULTATI.md:9]; stime del piano [estimated: lab/exp15-tempi/stima.py:1] docs/memos/fenvixd-v1-piano.md:171
REALITY: deferred-asks pass nessuna issue collegata docs/memos/fenvixd-v1-piano.md:1
REALITY: pr-count pass nessuna PR (ramo claude/*; aprirla è il caso 2 di CLAUDE.md) CLAUDE.md:39

**C. Rilievi dello Scope Challenge:** nessuno oltre alla struttura (D1). Risultato: **scope accepted as-is**
(disposizione più piccola, stesso ambito).

## 1. Architettura

Due forme, prima di sceglierne una (modulo nuovo):
- *Forma 1 (piano):* fenvixd decide chi è fermo e agisce sul cgroup; il controller cambia le richieste; tutti e due
  scrivono lo stato del pod ("lo stato di ogni sandbox sta in un'annotazione del pod", piano:242).
- *Forma 2 (scelta):* **un solo proprietario per ogni pezzo di stato.** Il controller possiede lo stato voluto e le
  richieste; fenvixd possiede lo stato del nodo e il cgroup. Due chiavi di annotazione, ognuna con un solo scrittore
  (`fenvix.io/voluto` scritto solo dal controller; `fenvix.io/nodo` scritto solo da fenvixd), patch separate.
  Interfaccia più piccola e più profonda: il controller non sa niente dei cgroup, fenvixd niente dello scheduler.

```
 fenvixd (nodo)                     apiserver                      controller
  vede fermo ── patch nodo=fermo ──►  pod  ──────── watch ──────────►  decide
                                       ◄── resize richieste giù ─────  + voluto=dorme
  watch: voluto=dorme E status.containerStatuses[].resources == nuove richieste
        (il kubelet ha applicato: ha appena riscritto memory.swap.max = 0)
  ─► scrive memory.swap.max ─► reclaim a pezzi ─► patch nodo=dorme
  segnale/traffico ─► patch nodo=serve-sveglia ─────────────────────►  coda del nodo
  (sveglia anticipata dentro il budget del nodo, vedi A2)  ◄── resize su + voluto=sveglio
  MADV_WILLNEED ─► patch nodo=sveglio
```

Rilievi (formato della skill):
- `[CRITICAL] (confidence: 8/10) docs/memos/fenvixd-v1-piano.md:109-110` — "dormi: richiesta abbassata dal controller
  → il kubelet riscrive `memory.swap.max = 0` → fenvixd scrive il `memory.swap.max` della sandbox". Il piano non dice
  **come fenvixd sa che il kubelet ha finito**. Se fenvixd scrive prima che il kubelet applichi il ridimensionamento,
  il kubelet rimette 0 (`configureContainerSwapResources`, chiamata da `generateLinuxContainerResources` a ogni
  aggiornamento, verificata dai giri precedenti) e il reclaim libera solo la cache: **errore silenzioso**, la RAM
  anonima resta. Correzione: macchina a stati sopra; fenvixd scrive `memory.swap.max` solo quando
  `status.containerStatuses[].resources` mostra le richieste nuove, e lo ricontrolla a ogni evento di aggiornamento
  del container (e a ogni ripartenza, piano:147). Prova: B6 con un "kubelet finto" che riscrive 0 in ritardo.
- `[INFORMATIONAL] (confidence: 6/10) docs/memos/fenvixd-v1-piano.md:111, 240` — "richiesta rialzata **prima**
  (ordine fisso)". Medium confidence, verify this is actually an issue: mette sulla strada della sveglia due giri
  sull'API e l'attuazione del kubelet, il cui tempo non è misurato (qui non c'è un kubelet). Con la regola della
  prova 6 (anteprima p99 < 1 s) può non bastare. Correzione: il controller dà a ogni nodo un **budget di margine**;
  dentro il budget fenvixd parte subito con `MADV_WILLNEED` e la richiesta sale in parallelo; fuori dal budget vale
  la coda. Prova: tempo di attuazione del ridimensionamento come prima misura di T0.
- `[INFORMATIONAL] (confidence: 8/10) docs/memos/fenvixd-v1-piano.md:89` — "comportamento del cgroup (CPU, PSI, byte
  di rete)". I cgroup non contano i byte di rete (`cgroup-v2.rst`: nessun controller di rete). Correzione: byte da
  `/proc/<pid>/net/dev` di un processo del pod (stesso namespace di rete; fenvixd ha `hostPID`). PSI per cgroup
  solo su v2: su v1 si usa CPU e rete.
- `[INFORMATIONAL] (confidence: 9/10) docs/memos/fenvixd-v1-piano.md:94` — "una scadenza scritta da fenvixd accanto
  a ogni sandbox congelata". Nella cartella del cgroup non si creano file (prova: `Permission denied`). Correzione:
  su v2 un attributo esteso `user.fenvix.scadenza` sulla cartella del cgroup (prova: funziona); su v1 e come riserva
  un file in una cartella di stato del nodo (`/run/fenvix/scadenze/<uid>`), letta dalla guardia.
- `[INFORMATIONAL] (confidence: 7/10) docs/memos/fenvixd-v1-piano.md:163` — "con un gettone per pod". Un gettone va
  distribuito e protetto. Correzione: identità dal kernel, senza segreti: `SO_PEERCRED` dà il pid di chi chiama,
  fenvixd risale al cgroup e quindi al pod; una sandbox può parlare solo per sé. Il socket entra nel pod con il
  webhook (volume aggiunto solo ai pod con l'etichetta scelta), senza cambiare immagine o codice.
- `[INFORMATIONAL] (confidence: 8/10) lab/exp12-aggancio-sdk/fenvix_hooks.py:240` — il protocollo vive in due lingue
  (Python per l'aggancio, Go per il server): lista tenuta a mano in due posti (red flag 8). Correzione: un file di
  vettori d'oro (`protocollo/vettori.json`, versione del protocollo) letto dai test Go e dai test Python.

Red flag controllati: modulo poco profondo (no, dopo la forma 2); fuga di informazioni (il formato dello stato sta
solo nel pacchetto `stato`); proprietà divisa (risolta, forma 2); due modi per lo stesso compito (cgroup v1 e v2
dietro una sola interfaccia `cgroup.FS`); internals importabili (tutto in `internal/`); lista a mano (vettori d'oro).

Un guasto realistico per percorso nuovo: informer del nodo che perde il watch (riparte da list, stato dalle
annotazioni); webhook giù (`failurePolicy: Ignore`, pod normale); guardia giù (fenvixd non congela se la guardia
del nodo non risponde: il congelamento F è spento di default).

Dispositions: tutti accettati (R2-R7), deciso da Claude, da rivedere.

## 2. Qualità del codice

- `[INFORMATIONAL] (confidence: 7/10) docs/memos/fenvixd-v1-piano.md:84` — "Interrompibile dalla sveglia". Una
  scrittura grande in `memory.reclaim` blocca finché non ha liberato tutto (si ferma solo con un segnale). Correzione:
  reclaim a pezzi (per esempio 64 MiB per scrittura) con controllo del contesto tra un pezzo e l'altro, come il
  `continua` del prototipo.
- `[INFORMATIONAL] (confidence: 9/10) docs/memos/fenvixd-v1-piano.md:106` — "`swapBehavior: NoSwap`": nel
  `KubeletConfiguration` il campo è `memorySwap.swapBehavior`. Correzione nel testo e negli script di installazione.
- `[INFORMATIONAL] (confidence: 8/10)` — controller-runtime v0.23 vuole Go 1.25; qui c'è 1.24.7. Correzione:
  `toolchain go1.25.x` fisso nel `go.mod` (il proxy lo scarica, provato).

Codice condiviso: nessuna estrazione proposta (non ci sono ancora due chiamanti); l'unica cosa comune tra due
lingue è il protocollo, coperta dai vettori d'oro. Dispositions: accettati (R8, R9, R11).

## 3. Test

Strumenti: `go test` (unità e integrazione), envtest per l'apiserver vero, `pytest` per l'aggancio (già usato in
`lab/exp12`), Helm e kubeconform da moduli Go fissati. Prove su questa macchina in tre livelli:

| Livello | Dove | Cosa copre | Condizione |
|---|---|---|---|
| Unità | ovunque | logica pura, macchina a stati, decisioni, cgroup finti (alberi di cartelle con la forma vera di systemd e cgroupfs, v1 e v2) | sempre |
| Kernel | questa macchina, root, cgroup creati dalla prova | congelamento v1 e v2, `force_empty`, scoperta dei cgroup, socket con `SO_PEERCRED`, guardia | sempre; con swap anche `MADV_PAGEOUT`/`MADV_WILLNEED` sulla memoria anonima |
| API | envtest 1.35 qui | controller, webhook, informer di fenvixd, chart applicato all'apiserver, con un "kubelet finto" che aggiorna `status.containerStatuses[].resources` e riscrive `memory.swap.max` | sempre |
| Nodo vero | T0 | kubelet, v2 memoria, tempi, sfratti | sì alla spesa |

Un test che manca la sua condizione **si salta con il motivo scritto e fa fallire il comando `make prove-tutte`**:
mai un verde finto.

```
CODE PATHS                                              USER FLOWS
[+] internal/cgroup                                     [+] Installazione (chart)
  ├── [GAP] scoperta pod→container v1/v2, systemd/cgroupfs ├── [GAP] [→E2E] (headless) helm su envtest (senza hook di disinstallazione, che va in T0), modo osserva
  └── [GAP] scrittura con errore (EBUSY, ENOENT)          └── [GAP] [→E2E] (headless) disinstallazione con sandbox che dormono
[+] internal/memoria                                    [+] Dormi e sveglia
  ├── [GAP] reclaim a pezzi interrotto dalla sveglia        ├── [GAP] [→E2E] (headless) gara col kubelet finto su swap.max
  ├── [GAP] pageout/willneed (serve swap: R12)             ├── [GAP] sveglia dentro il budget (parallela)
  └── [GAP] swap.max riscritto dopo evento                  └── [GAP] sveglia fuori budget: coda
[+] internal/congela + guardia                          [+] Aggancio
  ├── [GAP] scadenza xattr v2 / file v1                    ├── [GAP] vettori d'oro Go = Python
  └── [GAP] fenvixd ucciso con F acceso → scongelato       └── [GAP] sandbox che parla per un'altra: rifiutata
[+] controller (resize, coda, webhook, convivenza)
  ├── [GAP] resize giù/su con stato voluto
  ├── [GAP] pod gestito da VPA: non toccato
  └── [GAP] webhook richieste basse dalla nascita (GKE) e iniezione del socket
COVERAGE: 0/17 (nessun codice ancora: piano di test, non mancanze del codice)
```

Regola di regressione: il prototipo Python resta lo strumento della prova 6 e della prova 14; il Go non lo
sostituisce in quelle prove. Il comportamento da conservare (protocollo `aggiungi/dormi/sveglia/congelate/riassunto`,
`ritardo=1.0`) entra nei vettori d'oro, così il banco della prova 6 può guidare anche il binario Go (M2).

Test plan salvato in `~/.gstack/projects/Mircoguidetti-fenvix/root-claude-agenti-eng-review-test-plan-20261213-185808.md`.
Dispositions: R10 accettato (livelli e regola "salto = fallimento"); R12 **in attesa** (swap su questa macchina:
caso 4, serve il sì di Mirco).

## 4. Prestazioni

- `[INFORMATIONAL] (confidence: 6/10) docs/memos/fenvixd-v1-piano.md:242` — Medium confidence, verify this is
  actually an issue: ogni cambio di stato è una patch sul pod da ogni nodo; con decine di sandbox per nodo e cambi al
  minuto il carico sull'API è ignoto (scala: sandbox × cambi al minuto × nodi). Correzione: patch su chiavi separate,
  limite di ritmo per nodo, misura in M1/M5.
- Il reclaim a pezzi (sezione 2) tiene bassa la latenza della sveglia; CPU di fenvixd misurata in M2 (piano:236).
Dispositions: accettato (R13).

## Voce esterna

Codex non installato (`CODEX_MODE: not_installed`); il ripiego (subagente Plan) non parte: questa istanza è un fork
e non può lanciare subagenti. Outside voice unavailable: fork senza subagenti. Fix: lanciarlo dalla sessione
principale. Per CLAUDE.md questo passo **non è finito** finché un revisore esterno non dà il via libera.

## Registro delle decisioni

| ID | Rilievo | Scelta | Stato |
|---|---|---|---|
| R1 | D1 struttura | un binario, tre sottocomandi, tre carichi | approvato, deciso da Claude, da rivedere |
| R2 | gara con il kubelet su `memory.swap.max` (CRITICO) | macchina a stati; scrittura solo dopo l'attuazione | approvato, deciso da Claude |
| R3 | sveglia e ridimensionamento | budget di margine per nodo, sveglia parallela; misura in T0 | approvato, deciso da Claude |
| R4 | byte di rete | `/proc/<pid>/net/dev` del pod | approvato, deciso da Claude |
| R5 | scadenza del congelamento | xattr su v2, file di stato su v1 | approvato, deciso da Claude |
| R6 | identità dell'aggancio | `SO_PEERCRED` → cgroup → pod; socket iniettato dal webhook | approvato, deciso da Claude |
| R7 | protocollo in due lingue | vettori d'oro | approvato, deciso da Claude |
| R8 | reclaim interrompibile | a pezzi | approvato, deciso da Claude |
| R9 | `memorySwap.swapBehavior` | testo corretto | approvato, deciso da Claude |
| R10 | livelli di test | tre livelli qui + T0; salto = fallimento | approvato, deciso da Claude |
| R11 | Go 1.25 | `toolchain` fisso | approvato, deciso da Claude |
| R12 | swap su questa macchina per le prove della memoria anonima | **serve il sì di Mirco** (caso 4: cambio allo swap; il sì del 13/12 17:33 era per la prova fatta in casa) | in attesa |
| R13 | carico sull'API | patch separate, ritmo limitato, misura | approvato, deciso da Claude |

Approval readiness: PASS per R1-R11 e R13 (decisi da Claude secondo CLAUDE.md, "ai punti di approvazione"); R12
resta aperto.

## Piano di costruzione delle parti gratis (ordine e corsie)

Modulo `github.com/Mircoguidetti/fenvix/fenvix` in una cartella nuova `fenvix/` del repo:
```
fenvix/
  go.mod                      (go 1.25.0: controller-runtime v0.23.0 e client-go v0.35.0 lo richiedono)
  cmd/fenvix/                 main: sottocomandi nodo | controller | guardia
  internal/cgroup/            FS v1/v2 dietro un'interfaccia, scoperta pod→container, FS finto per i test
  internal/memoria/           reclaim a pezzi, swap.max, process_madvise PAGEOUT/WILLNEED
  internal/congela/           freezer v1 e v2, scadenze (xattr/file)
  internal/fermo/             chi è fermo: CPU, PSI (v2), rete del pod, segnali; tarato sulle tracce della prova 5
  internal/protocollo/        socket unix, SO_PEERCRED, messaggi versionati, vettori d'oro
  internal/stato/             chiavi di annotazione e macchina a stati (unico posto che le conosce)
  internal/nodo/              ciclo di fenvixd: informer del nodo, azioni, metriche
  internal/controller/        resize, coda e budget per nodo, osserva/stima, convivenza (VPA, Argo CD)
  internal/webhook/           richieste basse dalla nascita (GKE), posizionamento P5b, iniezione del socket
  internal/guardia/           scongela a scadenza, a poco a poco
  aggancio/python/            fenvix_hooks.py portato al protocollo v1 (+ test sui vettori d'oro)
  chart/fenvix/               Helm: tre carichi, permessi elencati, air-gapped, hook di disinstallazione
  test/envtest/               avvio dell'apiserver 1.35 e "kubelet finto"
  Makefile                    prove (unità), prove-kernel (root), prove-api (envtest), prove-tutte
```

| Passo | Moduli | Dipende da |
|---|---|---|
| B0 scheletro, Makefile, toolchain | `fenvix/`, `cmd/` | — |
| B1 cgroup (v1, v2, finto) | `internal/cgroup` | B0 |
| B2 memoria | `internal/memoria` | B1 |
| B3 congelamento e guardia | `internal/congela`, `internal/guardia` | B1 |
| B4 protocollo e aggancio | `internal/protocollo`, `aggancio/python` | B0 |
| B5 chi è fermo | `internal/fermo` | B0 |
| B6 ciclo del nodo | `internal/nodo`, `internal/stato` | B1-B5, B7 (contratto di stato) |
| B7 controller | `internal/controller`, `internal/stato`, `test/envtest` | B0 |
| B8 webhook | `internal/webhook` | B7 |
| B9 chart | `chart/fenvix` | B7, B8 |
| B10 metriche e `kubectl fenvix stima` | `internal/controller`, `cmd/` | B7 |

**Corsie:** A (nodo): B1 → B2 → B3 → B6. B (cluster): B7 → B8 → B9 → B10. C (piccole): B4, B5, in mezzo alle altre.
**Ordine:** lancia A e B insieme (B0 prima, comune); C quando una corsia aspetta una revisione; B6 dopo che
`internal/stato` è fissato da B7. **Conflitti:** `internal/stato` è toccato da B6 e B7: lo scrive B7 per primo.

**Cosa aspetta T0 (spesa):** comportamento del kubelet vero, `memory.reclaim`/`memory.swap.max` su v2 reali, tempi
di attuazione del ridimensionamento, sfratti, M1-M8. **Cosa aspetta un sì gratuito (caso 4):** lo swap su questa
macchina per provare davvero `MADV_PAGEOUT`/`MADV_WILLNEED` sulla memoria anonima (R12).

## NOT in scope
- kind e k3s su questa macchina: kind vuole Docker (sì di Mirco) e il kubelet 1.35 non parte su cgroup v1 di default.
- Pubblicazione delle immagini e del chart: rendere pubblico è il caso 2.
- gVisor, microVM, scelta automatica dell'azione: T6-T8 del piano.

## What already exists
Prototipo Python (specifica e banco), aggancio Python (si porta, non si riscrive in Go), congelamento v2 provato,
tracce della prova 5, controller-runtime/client-go/envtest/Helm (librerie standard, si usano così come sono).

## Failure modes
| Percorso | Guasto realistico | Test | Gestione | Si vede? |
|---|---|---|---|---|
| swap.max dopo il resize | kubelet lo rimette a 0 | B6 kubelet finto, T0 | riscrittura all'evento, contatore | metrica |
| reclaim | sveglia durante un reclaim lungo | B2 | a pezzi, contesto | metrica tempi |
| congelamento | fenvixd muore | B3 kernel | guardia con scadenza | allarme |
| aggancio | sandbox che parla per un'altra | B4 kernel | `SO_PEERCRED` | errore nel log |
| webhook | giù | B8 envtest | `failurePolicy: Ignore` | metrica, allarme |
| informer | watch perso | B6 envtest | rilista, stato dalle annotazioni | log |
| disinstallazione | sandbox che dormono | B9: logica del job provata con envtest; `helm uninstall` con l'hook vero solo in T0 (envtest non ha controller dei Job né kubelet, quindi l'hook non finirebbe mai) | hook: sveglia tutte e rimette le richieste | log del job |
0 lacune critiche (ogni guasto ha test e gestione visibile).

## Implementation Tasks
- [ ] **T1 (P1, human: ~1 settimana / CC: ~2 h)** — nodo/controller — macchina a stati con chiavi a scrittore unico e scrittura di `memory.swap.max` solo dopo l'attuazione
  - Surfaced by: Architettura — piano:109-110
  - Files: `fenvix/internal/stato`, `fenvix/internal/nodo`, `fenvix/test/envtest`
  - Verify: `make prove-api` (gara con il kubelet finto)
- [ ] **T2 (P1, human: ~3 giorni / CC: ~1 h)** — controller — budget di margine per nodo e sveglia parallela
  - Surfaced by: Architettura — piano:111, 240
  - Files: `fenvix/internal/controller`, `fenvix/internal/nodo`
  - Verify: `make prove-api`; tempo di attuazione misurato in T0
- [ ] **T3 (P2, human: ~1 giorno / CC: ~20 min)** — fermo — byte di rete dal namespace del pod
  - Surfaced by: Architettura — piano:89
  - Files: `fenvix/internal/fermo`
  - Verify: `make prove-kernel`
- [ ] **T4 (P2, human: ~1 giorno / CC: ~20 min)** — congela/guardia — scadenza in xattr (v2) o file (v1)
  - Surfaced by: Architettura — piano:94
  - Files: `fenvix/internal/congela`, `fenvix/internal/guardia`
  - Verify: `make prove-kernel`
- [ ] **T5 (P2, human: ~2 giorni / CC: ~40 min)** — protocollo — `SO_PEERCRED` e vettori d'oro Go/Python
  - Surfaced by: Architettura — piano:163; fenvix_hooks.py:240
  - Files: `fenvix/internal/protocollo`, `fenvix/aggancio/python`
  - Verify: `make prove-kernel`, `pytest`
- [ ] **T6 (P2, human: ~1 giorno / CC: ~20 min)** — memoria — reclaim a pezzi interrompibile
  - Surfaced by: Qualità — piano:84
  - Files: `fenvix/internal/memoria`
  - Verify: `make prove` (FS finto) e `make prove-kernel` (v1)
- [ ] **T7 (P3, human: ~10 min / CC: ~2 min)** — piano — `memorySwap.swapBehavior`
  - Surfaced by: Qualità — piano:106
  - Files: `docs/memos/fenvixd-v1-piano.md`
  - Verify: lettura
- [ ] **T8 (P2, human: ~1 giorno / CC: ~15 min)** — test — tre livelli, salto = fallimento in `prove-tutte`, toolchain fisso
  - Surfaced by: Test — sezione 3
  - Files: `fenvix/Makefile`, `fenvix/go.mod`
  - Verify: `make prove-tutte` fallisce se manca una condizione
- [ ] **T9 (P3, human: ~1 giorno / CC: ~20 min)** — nodo — ritmo limitato delle patch e metrica
  - Surfaced by: Prestazioni — piano:242
  - Files: `fenvix/internal/nodo`
  - Verify: `make prove-api`

## Unresolved decisions that may bite you later
- R12: swap su questa macchina per le prove della memoria anonima (caso 4, sì di Mirco).

## Completion summary
- Step 0: Scope Challenge — scope accepted as-is (disposizione più piccola, stesso ambito)
- Reality rows: 7/7 applicable rows emitted (`PLAN_REALITY` sotto), 3 unverified premises
- Architecture Review: 6 issues found (1 critico)
- Code Quality Review: 3 issues found
- Test Review: diagram produced, 17 gaps identified (piano di test: non c'è ancora codice)
- Performance Review: 1 issue found
- NOT in scope: written
- What already exists: written
- TODOS.md updates: 0 items proposed (nessun TODOS.md; tutto nel piano)
- Failure modes: 0 critical gaps flagged
- Unresolved decisions: 1 in this review (R12)
- Outside voice: codex not_installed; ripiego unavailable (fork senza subagenti)
- Parallelization: 3 lanes, 2 parallel / 1 sequential
- Lake Score: N/A (nessuna domanda con punteggio di completezza)

PLAN_REALITY: phase=eng rows=7/7 missing=none unverified=3 verdict=complete

## Giri di revisione (metodo di CLAUDE.md: finito solo con un giro pulito)

| Giro | Chi | Critici | Alti | Medi | Bassi | Esito |
|---|---|---|---|---|---|---|
| 1 | plan-eng-review (questo file) | 1 | 0 | 6 | 3 | rilievi accettati nel piano di costruzione; **revisore esterno da lanciare** |

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 2 | ISSUES OPEN | 6 proposals, 5 accepted, 1 deferred |
| Outside Review | Claude subagent tipo Plan (ripiego nativo) | Independent 2nd opinion | 1 | unavailable | eng review giro 1: fork senza subagenti; da lanciare dalla sessione principale |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 1 | ISSUES OPEN | 10 issues, 0 critical gaps (1 rilievo critico di progetto, accettato come T1) |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | nessuna interfaccia |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex non installato; plan-eng-review giro 1: unavailable (fork senza subagenti). Nessuna
  copertura esterna completata su questa revisione.
- **VERDICT:** nessuna revisione CLEAR; eng review fatta con rilievi aperti (mappati in T1-T9), revisore esterno
  richiesto prima del codice.

**UNRESOLVED DECISIONS:**
- R12: swap su questa macchina per le prove della memoria anonima (caso 4, sì di Mirco)
- Revisore esterno della plan-eng-review: da lanciare dalla sessione principale
+ 3 unresolved from prior reviews

## Giri di revisione (metodo di CLAUDE.md del 13/12)

| Giro | Chi | Critici | Alti | Medi | Bassi | Esito |
|---|---|---|---|---|---|---|
| 1 | plan-eng-review completa | 1 | 0 | 6 | 3 | il critico (gara con il kubelet su `memory.swap.max`) corretto con la macchina a stati |
| 2 | revisore esterno nuovo, errori provati sul codice del kubelet v1.35.0 | 0 | 0 | 2 | 3 | **Pulito**. Corretti: strada principale anche per i pod Guaranteed su GKE; hook di disinstallazione provato solo in T0; riferimenti a `allocation_manager.go`; `limitedSwapPodLimit` non esiste nella 1.35; `go 1.25.0`. Le correzioni ripassano nel giro 3 |
