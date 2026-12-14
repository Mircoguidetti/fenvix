## Gruppo 12-codice-lab-piccoli

Sintesi. Il gruppo contiene due cose diverse.
1. **`fenvix/`: il primo codice "vero" in Go della v1** (commit unico del 13/12/2026). Un binario `fenvix` con il solo
   sottocomando `controller` attivo; pacchetti `stato` (chiavi di annotazione a scrittore unico e macchina a stati pura),
   `cgroup` (v1/v2, driver cgroupfs/systemd, reclaim a pezzi, congelamento) e `controller` (controller-runtime che
   abbassa la *richiesta* di memoria dei pod Burstable "sandbox" quando fenvixd li dice fermi, con il resize in place
   di Kubernetes 1.35, e la rialza alla sveglia). Mancano B2-B6, B8-B10 (memoria, guardia, protocollo, ciclo del nodo,
   webhook, chart, metriche). Limite dichiarato: i pod Guaranteed non sono gestiti.
2. **`lab/`: prove e calcoli piccoli del 12-14/12/2026**, quasi tutti dell'idea "fenvixd" (liberare la RAM delle
   sandbox degli agenti AI mentre aspettano), più due filoni del 14/12 sulla CI (gVisor contro Firecracker per runner
   GitHub Actions; quanto lavoro della CI è rifatto su input identici).
   - exp10: valore del risparmio per un'azienda tipo Daytona (solo formule, nessun risultato salvato).
   - exp11/exp16: costo delle macchine (prova B: 48,6 € IVA inclusa per 2 settimane Hetzner; piano v1: 447-700 € + 85-203 $).
   - exp12: modulo Python di hook per il Claude Agent SDK che manda `dormi`/`sveglia` a fenvixd; 34 prove passate, latenza p99 ≈ 4 ms.
   - exp13: il congelamento cgroup v2 funziona sul kernel 6.18 di questa macchina (sotto 1 ms in >99% dei casi).
   - exp14: piano e banco per la "prova fatta in casa" (un team cliente con Claude rifà il demone?): solo piano, script e
     4 prove di fumo; **nessun risultato della misura vera** in questi file.
   - exp15: stima 6,5-10,5 settimane al pilot, 9,5-15,5 al prodotto finito.
   - exp17: sonde per la revisione tecnica v1 (resize in envtest 1.35 passa; macchina con memoria solo su cgroup v1).
   - gv-ci (14/12): gVisor rallenta i carichi CI 1,2-6,6x in locale; 15,3% dei job Linux del campione è "difficile" per gVisor.
   - ci-lavoro-rifatto (14/12): 11,1% del tempo dei job (GHALogs) è rifatto su un albero di file identico dopo un successo.
Conclusioni: il codice Go è uno scheletro ben provato sulla carta ma con 1 sola funzione (controller) costruita; le prove
del lab danno numeri di costo bassi (centinaia di €) e tecnicamente positivi (freeze v2, hook SDK, resize), ma la prova
chiave sul rischio "lo rifanno in casa" (exp14) non ha ancora risultati qui.

Nota sul nome: i file dicono "Mirco" (e un revisore che lo correggeva è stato respinto: "il nome è Mirco"); CLAUDE.md
scrive "Mirko". Modulo Go: `github.com/Mircoguidetti/fenvix/fenvix`.

---

### `fenvix/.gitignore` (2 righe) — LETTO TUTTO
- Cosa contiene: ignora `/.envtest/` (binari kube-apiserver/etcd) e `/bin/` (binario compilato).
- Decisioni con data: nessuna (primo commit 2026-12-13).
- Numeri: nessuno.
- Domande aperte: nessuna.
- Collegamenti: `Makefile` (target `envtest`, `build`).

### `fenvix/Makefile` (29 righe) — LETTO TUTTO
- Cosa contiene: target `build` (go build → bin/fenvix), `prove` (vet + test unità), `prove-kernel` (tag `kernel`, root,
  congelamento v1/v2 vero), `envtest` (installa setup-envtest v0.24.1 e scarica kube 1.35.0 in `.envtest/`), `prove-api`
  (tag `api`, controller contro apiserver vero), `prove-tutte`. Fissa `GOTOOLCHAIN := go1.25.0`.
- Decisioni con data: "Un livello che non può girare fallisce (mai un verde finto)" (2026-12-13, Claude).
- Numeri: Go 1.25.0, Kubernetes 1.35.0, setup-envtest v0.24.1 (DICHIARATO, etichetta mia: versioni fissate).
- Domande aperte: nessuna scritta.
- Collegamenti: `internal/cgroup/`, `internal/controller/`, `CLAUDE.md` (regole per le prove root).

### `fenvix/README.md` (37 righe) — LETTO TUTTO
- Cosa contiene: stato al 13/12/2026: costruiti B0 (scheletro), `internal/stato`, `internal/cgroup`, B7 controller con
  prove su apiserver 1.35 (envtest). Da fare: B2 memoria, B3 congelamento e guardia, B4 protocollo, B5 chi è fermo, B6 ciclo
  del nodo, B8 webhook, B9 chart, B10 metriche. Limite: pod Guaranteed non gestiti (serve ordine "prima libera, poi
  ridimensiona"). Revisione gstack `review --all-specialists` giro 1: 2 critici provati con test che fallivano e ora passano
  (ridimensionamento di una sandbox già addormentata → kubelet riscrive `memory.swap.max = 0`; sveglia anticipata con
  `nodo=sveglio` lasciava le richieste basse), 1 basso (pulizia della prova kernel registrata tardi).
- Decisioni con data: 13/12/2026 (Claude): Guaranteed esclusi dalla v1 finché la macchina a stati non ha l'ordine inverso;
  revisore esterno "va lanciato dalla sessione principale" (non fatto qui).
- Numeri: nessun numero di misura.
- Domande aperte: ordine "prima libera, poi ridimensiona" per Guaranteed; revisore esterno non ancora lanciato.
- Collegamenti: `docs/memos/fenvixd-v1-piano.md`, `docs/memos/fenvixd-v1-eng-review.md`.

### `fenvix/cmd/fenvix/controller.go` (32 righe) — LETTO TUTTO
- Cosa contiene: funzione `avviaController(args)`: legge l'opzione `-minimo` (default `64Mi`, richiesta più bassa che il
  controller mette), crea un manager controller-runtime con la kubeconfig del cluster (`ctrl.GetConfigOrDie`), registra
  `controller.Riconciliatore` e avvia il manager fino a SIGTERM.
- Decisioni con data: minimo di default 64 MiB (2026-12-13, Claude).
- Numeri: 64Mi (DICHIARATO, etichetta mia: valore di configurazione).
- Domande aperte: nessuna.
- Collegamenti: `internal/controller`.

### `fenvix/cmd/fenvix/main.go` (31 righe) — LETTO TUTTO
- Cosa contiene: `main()`: un binario con 3 sottocomandi; solo `controller` attivo; `nodo` e `guardia` rispondono
  "non ancora costruito (passi B6 e B3)" ed escono con 1; senza argomenti o con sottocomando ignoto stampa l'uso ed esce con 2.
- Decisioni con data: un solo binario per nodo, controller e guardia (2026-12-13, dal piano v1).
- Numeri: nessuno.
- Domande aperte: B6 e B3 da costruire.
- Collegamenti: `controller.go`.

### `fenvix/go.mod` (66 righe) — LETTO TUTTO
- Cosa contiene: modulo `github.com/Mircoguidetti/fenvix/fenvix`, `go 1.25.0`; dipendenze dirette k8s.io/api,
  apimachinery, client-go v0.35.0, controller-runtime v0.23.0; ~50 indirette (prometheus, zap, yaml, x/net...).
- Decisioni con data: versioni fissate (2026-12-13).
- Numeri: nessuno di misura.
- Domande aperte: nessuna.
- Collegamenti: `go.sum`.

### `fenvix/go.sum` (135 righe) — LETTO TUTTO
- Cosa contiene: hash di verifica dei moduli (h1: e go.mod) per tutte le dipendenze di go.mod più alcune solo-go.mod
  (testify, kr/pretty, gofuzz, check.v1...). Coerente con go.mod (stesse versioni).
- Decisioni con data: nessuna (2026-12-13).
- Numeri: nessuno.
- Domande aperte: nessuna.
- Collegamenti: `go.mod`.

### `fenvix/internal/cgroup/cgroup.go` (293 righe) — LETTO TUTTO
- Cosa contiene: pacchetto che nasconde v1/v2 e driver cgroupfs/systemd del kubelet, su una radice qualsiasi (vera o finta).
  Le scritture aprono il file senza O_CREAT (un file mancante = errore ENOENT, mai creato). Funzioni:
  - `Nuovo(radice, v, d)`: crea un `FS` con scrittura vera.
  - `Rileva(radice)`: v2 se c'è `cgroup.controllers`, v1 se c'è la cartella `memory/`, altrimenti errore.
  - `CartellaPod(controller, classe, uid)`: percorso del pod come lo crea il kubelet (cgroupfs `kubepods[/burstable|/besteffort]/pod<uid>`;
    systemd `kubepods.slice/kubepods-<classe>.slice/kubepods-<classe>-pod<uid con _>.slice`); rifiuta uid con `/` o `.`.
  - `CartellaContainer(...)`: cerca nella cartella del pod la sottocartella del container (id nudo o `*-<id>.scope`),
    togliendo il prefisso `containerd://`; errore `ErrNonTrovato` se assente, errore se più di una.
  - `MemoriaUsata(dir)`: `memory.current` (v2) / `memory.usage_in_bytes` (v1).
  - `ScriviSwapMax` / `LeggiSwapMax`: `memory.swap.max` (solo v2; -1 = "max"; v1 → `ErrNonSupportato`).
  - `Libera(ctx, dir, totale, pezzo)`: v2 scrive `memory.reclaim` a pezzi, controlla il contesto tra un pezzo e l'altro,
    si ferma senza errore su EAGAIN; v1 una sola scrittura `memory.force_empty` (e restituisce `totale`, non quanto liberato davvero).
  - `Congela` / `Scongela` / `Congelato`: v2 `cgroup.freeze` e riga `frozen` di `cgroup.events`; v1 `freezer.state`
    (FREEZING non conta come congelato).
- Decisioni con data: 2026-12-13 (Claude): mai creare file nel cgroupfs; v1 senza tetto swap ("v1 si usa solo fuori da Kubernetes").
- Numeri: nessuno.
- Domande aperte: in v1 `Libera` riporta come liberati tutti i byte chiesti (non misura): da tenere presente per le metriche.
- Collegamenti: kubelet `pkg/kubelet/cm` (forme dei nomi).
- Stato: compila? Non verificato da me (vedi nota finale su Go). Codice coerente con i test.

### `fenvix/internal/cgroup/cgroup_test.go` (188 righe) — LETTO TUTTO
- Cosa contiene: prove su alberi finti in `t.TempDir()`: `TestRileva`, `TestCartellePerLayout` (7 combinazioni v1/v2 ×
  cgroupfs/systemd × classi × runtime containerd/crio/docker), `TestCartellaContainerErrori` (id parziale, `../x`, classe
  ignota), `TestSwapMax` (incluso "file assente → errore e nessun file creato"), `TestLiberaAPezzi` (150 MiB a pezzi da
  64 → 3 scritture, l'ultima 23068672 byte = 22 MiB; EAGAIN; annullamento dopo 2 pezzi = 128 MiB; EBUSY; pezzo 0),
  `TestLiberaV1`, `TestCongelaFinto`, `TestMemoriaUsata`.
- Decisioni con data: nessuna (2026-12-13).
- Numeri: valori di prova (150 MiB, 64 MiB, 512 MiB) — non misure.
- Domande aperte: nessuna.
- Collegamenti: `cgroup.go`.

### `fenvix/internal/cgroup/kernel_test.go` (89 righe) — LETTO TUTTO
- Cosa contiene: tag `kernel`, solo root (senza root FALLISCE, non salta). Crea un cgroup nuovo `fenvix-prova-<pid>-<ns>`
  con un solo `sleep 60`, pulizia registrata subito, scongelamento automatico dopo 10 s. `TestKernelCongelaV1`
  (`/sys/fs/cgroup/freezer`), `TestKernelCongelaV2` (`/sys/fs/cgroup/unified`, cioè la gerarchia ibrida di QUESTA
  macchina), `TestKernelScritturaSenzaCreare` (attende errore su `memory.swap.max` perché qui la memoria non è su v2).
- Decisioni con data: regole di CLAUDE.md per le prove kernel (2026-12-13).
- Numeri: attesa massima 1 s per lo stato congelato; timer 10 s.
- Domande aperte: le prove v2 presuppongono il layout ibrido `/sys/fs/cgroup/unified`: su una macchina solo-v2 i percorsi
  vanno cambiati (osservazione mia).
- Collegamenti: `CLAUDE.md`, `Makefile prove-kernel`.

### `fenvix/internal/controller/controller.go` (200 righe) — LETTO TUTTO
- Cosa contiene: `Riconciliatore` (controller-runtime) per i pod con etichetta `fenvix.io/sandbox=true`. Funzioni:
  - `Registra(mgr)`: minimo 64Mi se vuoto; filtro sui pod con l'etichetta; nome `fenvix-sandbox`.
  - `Reconcile`: salta pod cancellati, senza etichetta o non Burstable; legge gli originali (annotazione rovinata → errore,
    pod non toccato); calcola le richieste basse; chiede a `stato.DecidiController` cosa fare. Abbassa: prima scrive
    annotazioni `voluto=dorme` + originali, poi resize. Rialza: prima resize agli originali, poi `voluto=sveglio`.
    Un'azione per evento.
  - `richiesteBasse`: per ogni container la memoria attiva riportata da fenvixd (`fenvix.io/memoria-attiva`, JSON
    nome→byte), mai sotto il minimo, mai sopra la richiesta originale; limite invariato; errore se manca/illeggibile/negativa.
  - `specUguale`, `uguale`: confronto richieste e limiti della spec con una mappa (1024Mi == 1Gi).
  - `annota`: patch merge di `voluto` e originali.
  - `ridimensiona`: aggiorna richieste/limiti di memoria e chiama il sottorisorsa `resize` (in place, GA in 1.35).
- Decisioni con data: 2026-12-13 (Claude): solo Burstable; ordine "annota poi ridimensiona" per ripartire dopo un riavvio;
  il limite non si tocca.
- Numeri: minimo 64Mi (DICHIARATO, etichetta mia).
- Domande aperte: Guaranteed (ordine inverso da progettare); container init/sidecar non considerati (osservazione mia).
- Collegamenti: `internal/stato`.

### `fenvix/internal/controller/controller_api_test.go` (235 righe) — LETTO TUTTO
- Cosa contiene: tag `api`, prove contro un apiserver 1.35 vero (envtest), un manager per prova. `TestCicloDormiSveglia`
  (1Gi/2Gi → 200Mi con limite 2Gi invariato; `DecidiNodo` = aspetta-kubelet prima dell'attuazione, libera dopo; niente
  nuovo resize mentre dorme; sveglia → 1Gi e `voluto=sveglio`, `DecidiNodo` = richiama), `TestMinimoETetto` (1 MiB → 64Mi;
  3 GiB → 1Gi), `TestPodNonToccati` (senza etichetta, Guaranteed, senza memoria attiva), `TestRipresaDopoRiavvio`
  (→ 300Mi), `TestOriginaliRovinati`.
- Decisioni con data: nessuna nuova (2026-12-13).
- Numeri: valori di prova; attese fino a 20 s.
- Domande aperte: il kubelet è simulato (`envtest.Attua`), non un nodo vero.
- Collegamenti: `test/envtest/envtest.go`, `internal/stato`.

### `fenvix/internal/controller/controller_test.go` (76 righe) — LETTO TUTTO
- Cosa contiene: prove unità senza apiserver: `TestRichiesteBasse` (7 casi: mancante, JSON rotto, container assente,
  negativa, 100Mi, sotto minimo → 64Mi, sopra originale → 1Gi; container senza richiesta lasciato vuoto), `TestSpecUguale`.
- Decisioni con data: nessuna (2026-12-13).
- Numeri: nessuno di misura.
- Domande aperte: nessuna.
- Collegamenti: `controller.go`.

### `fenvix/internal/stato/stato.go` (212 righe) — LETTO TUTTO
- Cosa contiene: unico posto con le chiavi e la macchina a stati. Chiavi: `fenvix.io/sandbox` (etichetta),
  `fenvix.io/voluto` e `fenvix.io/richieste-originali` (scrive solo il controller), `fenvix.io/nodo` e
  `fenvix.io/memoria-attiva` (scrive solo fenvixd). Stati voluto: sveglio/dorme. Stati nodo: attivo, fermo, dorme,
  serve-sveglia, sveglio, sconosciuto. Funzioni:
  - `DecidiController(voluto, nodo, giu, su)` (pura): Rialza se voluto=dorme e nodo ∈ {serve-sveglia, attivo, sveglio};
    Abbassa se voluto=dorme, richieste non ancora giù e nodo fermo/sconosciuto (ripresa), o se nodo=fermo e voluto≠dorme;
    Rialza se voluto=sveglio e richieste non ancora su; altrimenti niente. Mai un nuovo resize con nodo=dorme.
  - `DecidiNodo(voluto, nodo, attuato)` (pura): con voluto=dorme aspetta il kubelet finché non ha attuato, poi Libera;
    con voluto=sveglio e nodo dorme/serve-sveglia → Richiama.
  - `LeggiVoluto`, `LeggiNodo` (valori ignoti = assente), `ScriviOriginali`/`LeggiOriginali` (JSON validato con
    `resource.ParseQuantity`), `OriginaliDa` (dalla spec), `Attuato` (status.containerStatuses[].resources uguale alla
    spec per richieste e limiti di memoria), `ugualeMemoria`.
- Decisioni con data: 2026-12-13 (Claude, da rilievo critico della revisione tecnica): fenvixd scrive `memory.swap.max`
  e libera solo DOPO che il kubelet ha attuato il resize, perché il kubelet a ogni resize riscrive `memory.swap.max`
  (`configureContainerSwapResources`, kubelet v1.35.0).
- Numeri: nessuno.
- Domande aperte: nessuna scritta.
- Collegamenti: codice del kubelet v1.35.0 (`setActuatedContainerResources`).

### `fenvix/internal/stato/stato_test.go` (144 righe) — LETTO TUTTO
- Cosa contiene: `TestDecidiController` (14 casi, inclusi i 2 critici della revisione: nodo=dorme con richieste non giù →
  niente; voluto=dorme+nodo=sveglio → rialza), `TestDecidiNodo` (8 casi), `TestAttuato` (7 casi, incluso "1Gi = 1024Mi"
  e "limite sparito nello stato"), `TestOriginaliAndataERitorno`, `TestLetturaValoriSconosciuti`.
- Decisioni con data: nessuna nuova (2026-12-13).
- Numeri: nessuno.
- Domande aperte: nessuna.
- Collegamenti: `stato.go`.

### `fenvix/test/envtest/envtest.go` (69 righe) — LETTO TUTTO
- Cosa contiene: `Avvia(t)`: avvia kube-apiserver+etcd 1.35.0 da `KUBEBUILDER_ASSETS` o `.envtest/k8s/1.35.0-<os>-<arch>`;
  se i binari mancano la prova FALLISCE ("lancia: make envtest"). `Attua(ctx, c, p)`: "kubelet finto" che copia
  richieste/limiti della spec in `status.containerStatuses[].resources` e mette il pod Running.
- Decisioni con data: versione fissata 1.35.0 (2026-12-13).
- Numeri: nessuno.
- Domande aperte: nessuna.
- Collegamenti: `controller_api_test.go`, `Makefile envtest`.

**Stato del codice Go (letto, NON eseguito):**
- Compila? **Non l'ho verificato.** Qui c'è Go 1.24.7 (`/usr/local/go`), mentre `go.mod` chiede `go 1.25.0` e il Makefile
  forza `GOTOOLCHAIN=go1.25.0`: la compilazione scaricherebbe il toolchain 1.25 e tutte le dipendenze k8s (la cache
  `/root/go/pkg/mod` non contiene `sigs.k8s.io`). Quindi non eseguibile senza download.
- Test: 3 livelli. Unità (`make prove`): stato, cgroup su alberi finti, logica del controller. Kernel (`prove-kernel`):
  root + layout ibrido. API (`prove-api`): servono i binari envtest, **assenti** (`fenvix/.envtest/` non esiste qui).
- Il commit del 13/12 dice "prove su apiserver 1.35 (envtest)" e il README dice che i 2 critici "ora passano": è
  DICHIARATO dal commit/README, non verificato da me. exp17 mostra che sulla macchina del 13/12 Go 1.25.0 e envtest 1.35
  erano stati scaricati via proxy in `/tmp/envchk` (oggi non presenti).

---

### `lab/ci-lavoro-rifatto/analizza.out` (36 righe) — LETTO TUTTO
- Cosa contiene: uscita di `analizza.py` su `jobs2.tsv` (da GHALogs), con chiave `tree_id` e poi `head_sha`.
- Decisioni con data: nessuna (primo commit 2026-12-14).
- Numeri (MISURATO, etichetta mia, su dataset RIPORTATO GHALogs): chiave tree_id: 1.703.827 job, 28.445 repo, 184.375 ore;
  quote del tempo prepara 4,2%, dipendenze 4,6%, lavoro 89,8%, pubblica 1,4%; escluso (ambiguo/senza orari) 6,3%;
  **rifatti su input identici dopo un successo già finito: 245.352 job, 11,1% del tempo** (lavoro 10,0%); senza i run
  `schedule`: 6,6%. Per evento: push 36,2% del tempo (rifatto 11,4%), pull_request 34,6% (1,3%), schedule 19,3% (30,2%),
  workflow_dispatch 5,8% (7,2%), release 1,4% (4,3%), pull_request_target 0,6% (4,4%). Chiave head_sha: 1.703.954 job,
  184.385 ore, rifatti 154.655 job = 7,3% (senza schedule 1,9%).
- Domande aperte: il grosso del "rifatto" viene da run a orario (schedule), che possono avere motivi legittimi (dipendenze esterne).
- Collegamenti: `script/analizza.py`, `docs/memos/ci-lavoro-rifatto-14-12.md`.

### `lab/ci-lavoro-rifatto/script/analizza.py` (45 righe) — LETTO TUTTO
- Cosa contiene: modo 1 (Python). Su `jobs2.tsv` conta la ripartizione per categoria di passo e il tempo dei job "rifatti":
  stesso repo, workflow, nome job e stesso `tree_id` (o `head_sha`) di un job riuscito già finito quando il nuovo è partito.
  Esclusi dal rifatto: nomi ripetuti nello stesso run (matrici) e job senza orari.
- Decisioni con data: definizione di "rifatto" (2026-12-14, Claude).
- Numeri: nessuno proprio.
- Domande aperte: nessuna scritta.
- Collegamenti: `estrai.py`, `verifica.awk`, `jobs2.tsv` (non nel repo).

### `lab/ci-lavoro-rifatto/script/estrai.py` (53 righe) — LETTO TUTTO
- Cosa contiene: estrae da GHALogs (`runs.json.gz`, Zenodo 14796970) una riga per job con orari, repo, workflow, run,
  evento, esito, sha, tree_id, secondi per categoria. Categorie: `prepara` (checkout, cache, setup-...), `dipendenze`
  (pip/npm/apt... in passi di ≤3 righe), `pubblica` (upload, deploy, codecov...), il resto `lavoro`. Passi oltre 6 h scartati.
- Decisioni con data: regole di categoria (2026-12-14, Claude).
- Numeri: soglia 6 h per passo.
- Domande aperte: categorie per parole chiave, approssimate.
- Collegamenti: dataset GHALogs (Zenodo 14796970), RIPORTATO.

### `lab/ci-lavoro-rifatto/script/verifica.awk` (21 righe) — LETTO TUTTO
- Cosa contiene: modo 2 (awk), stessa definizione scritta a parte; due passate sul file ordinato; colonna 10 (tree_id) o 9 (sha).
- Decisioni con data: nessuna (2026-12-14).
- Numeri: nessuno.
- Domande aperte: nessuna.
- Collegamenti: `analizza.py`, `verifica_awk.out`.

### `lab/ci-lavoro-rifatto/verifica_awk.out` (6 righe) — LETTO TUTTO
- Cosa contiene: uscita del modo 2: 184.375 ore, 11,1% (senza schedule 6,6%) con tree_id; 184.385 ore, 7,3% (1,9%) con sha.
  **Identica al modo 1.**
- Decisioni con data: nessuna (2026-12-14).
- Numeri: come sopra (MISURATO, etichetta mia).
- Domande aperte: nessuna.
- Collegamenti: `analizza.out`.

### `lab/confronto-pagine/prezzo_mext.py` (10 righe) — LETTO TUTTO
- Cosa contiene: calcolo del prezzo annuo del concorrente MEXT per server, con 3,99 $/GB/anno, per GB di flash o per GB totali.
  Casi: server 512 GB (256 DRAM + 256 flash) e 1.536 GB (768 + 768, da un brief AMD).
- Decisioni con data: "Non è un numero di mercato" (primo commit 2026-12-12).
- Numeri: 3,99 $/GB/anno (DICHIARATO da MEXT, comunicato 7/4/2026, **non verificato**: letto solo in un riassunto, nessuna
  seconda fonte). Risultati (STIMATO, etichetta mia, calcolati da me con awk): 1.021 $/anno o 2.043 $/anno (server 512 GB);
  3.064 $/anno o 6.129 $/anno (server 1.536 GB).
- Domande aperte: il prezzo vale per GB flash o totali? Fonte da verificare.
- Collegamenti: nessun altro file nel repo lo cita (grep su `docs/`).

### `lab/exp10-valore/LEGGIMI.md` (16 righe) — LETTO TUTTO
- Cosa contiene: fonti e ipotesi del calcolo del valore del risparmio. Riga "cosa vendiamo": liberare la RAM delle sandbox
  degli agenti AI mentre aspettano, ad aziende che le fanno girare sui propri server.
- Decisioni con data: fonti lette il 13/12/2026; metodo 2 "non del tutto indipendente" (lo dice la revisione).
- Numeri: AWS us-east-1 c7i.2xlarge 0,357 $/h, m7i.2xlarge 0,403 $/h, r7i.2xlarge 0,529 $/h (RIPORTATO); Daytona
  0,0504 $/vCPU-h, 0,0162 $/GiB-h (DICHIARATO); E2B 0,000014 $/vCPU-s, 0,0000045 $/GiB-s, sandbox 512 MiB / 2 GiB
  (DICHIARATO); giro d'affari Daytona 100 M$/anno (DICHIARATO dal CEO il 3/11/2026, non certificato, URL non salvato).
- Domande aperte: ritrovare l'URL della dichiarazione del CEO prima di citarla; se il limite è la CPU il risparmio sparisce.
- Collegamenti: `valore.py`, prova 6 (giro 2, K e S).

### `lab/exp10-valore/valore.py` (58 righe) — LETTO TUTTO
- Cosa contiene: `valore.py K S [RSS] [CPU]`. Quota di risparmio = 1 − ((1024+RSS)/S)/(1024/K). Prezzo della RAM da due
  coppie AWS (r7i−c7i, m7i−c7i). Sandbox medie Daytona = 100 M$ / (prezzo sandbox-ora × 8760). Metodo 1 lineare; metodo 2 a
  server interi r7i.2xlarge con limite CPU (0,03 vCPU/sandbox × 2).
- Decisioni con data: versione 2 "dopo la revisione" (2026-12-13).
- Numeri: prezzo RAM 0,003583 $/GiB-h (r7i−c7i) e 0,002875 $/GiB-h (m7i−c7i); sandbox medie ≈ 137.869 (STIMATO,
  calcolati da me con awk dalle formule); CPU per sandbox 0,03 vCPU (MISURATO nella prova 6, "da aggiornare col giro 2");
  CPU della prova 6 al 19-24% (MISURATO, riportato). **Nessun risultato salvato nel repo** per K e S del giro 2.
- Domande aperte: valori K e S del giro 2 da inserire; RSS di fenvixd.
- Collegamenti: `LEGGIMI.md`, prova 6 (`lab/exp9-densita-vera`).

### `lab/exp11-costo-macchina/README.md` (73 righe) — LETTO TUTTO
- Cosa contiene: costo di UNA macchina 4 vCPU/16 GB per la prova B (cgroup v2 + Kubernetes con swap), contando tutte le ore
  in cui esiste (Hetzner fattura anche da spenta). Due metodi, revisione gstack con 10 specialisti e 2 giri di revisore esterno.
- Decisioni con data: sì di Mirco al calcolo il 13/12/2026. **Raccomandazione (deciso da Claude, da rivedere): Hetzner
  CCX23 a Norimberga, limite di spesa 60 € IVA compresa**, cancellare la macchina appena finita. Respinta l'obiezione su
  `docs/handoff.md` (sezione etichette ancora valida).
- Numeri: Hetzner CCX23 0,1178 €/h, tetto 86,49 €/mese, IPv4 0,50 €/mese (DICHIARATO, listino); AWS m7i.xlarge 0,202 $/h
  (Vantage) e 0,2016 $/h (DoiT), EBS gp3 0,08 $/GB-mese, IPv4 0,005 $/h (DICHIARATO/RIPORTATO). Risultati (STIMATO):
  1 sett. 19,9 € (24,3 € IVA) / 37,7 $ (46,0 $); 2 sett. 39,8 € (48,6 €) / 75,4 $ (92,0 $); metodo 2: 40,0 € e 75,3 $
  (differenza <1%). AWS 1,6-1,8× Hetzner con cambio 0,85-0,95 €/$ (non verificato). 60 € coprono ~415 ore (17 giorni).
  Tetto mensile scatterebbe dopo 734 ore.
- Domande aperte: Ubuntu di Hetzner con cgroup v2 (non verificato); serve Mirco per l'account Hetzner e la chiave SSH;
  SSH da questa sessione non verificato; IVA/reverse charge; prezzi da ricontrollare prima di pagare.
- Collegamenti: `costo.py`, `verifica.sh`, `dati.json`, `risultato.txt`, KEP 2400 node swap, `docs/handoff.md`, CLAUDE.md.

### `lab/exp11-costo-macchina/costo.py` (17 righe) — LETTO TUTTO
- Cosa contiene: metodo 1: per ogni scenario di ore, Hetzner = min(ore × €/h, tetto) + IPv4 pro quota; AWS = (istanza +
  IPv4) × ore + EBS pro quota; colonna con IVA 22%.
- Decisioni con data: nessuna nuova (2026-12-13).
- Numeri: vedi `dati.json`.
- Domande aperte: nessuna.
- Collegamenti: `dati.json`, `risultato.txt`.

### `lab/exp11-costo-macchina/dati.json` (10 righe) — LETTO TUTTO
- Cosa contiene: prezzi letti il 13/12 da copie del 12/12 (IVA esclusa): CCX23 4 vCPU, 16 GB, 160 GB NVMe, 0,1178 €/h,
  tetto 86,49 €, IPv4 0,50 €/mese; m7i.xlarge 0,202 $/h, IPv4 0,005 $/h; EBS 0,08 $/GB-mese × 160 GB; mese 730 h;
  IVA 22%; scenari 168 e 336 h.
- Decisioni con data: 2026-12-13.
- Numeri: come sopra (DICHIARATO, etichetta mia).
- Domande aperte: nessuna.
- Collegamenti: `README.md`.

### `lab/exp11-costo-macchina/risultato.txt` (4 righe) — LETTO TUTTO
- Cosa contiene: uscite dei due metodi. 168 h: 19,91 € (24,28 IVA) / 37,72 $ (46,02); 336 h: 39,81 € (48,57) / 75,44 $ (92,04).
  Metodo 2: 7 giorni 20,02 € / 37,65 $; 14 giorni 40,04 € / 75,31 $.
- Decisioni con data: nessuna (2026-12-13).
- Numeri: STIMATO (etichetta mia).
- Domande aperte: nessuna.
- Collegamenti: `costo.py`, `verifica.sh`.

### `lab/exp11-costo-macchina/verifica.sh` (14 righe) — LETTO TUTTO
- Cosa contiene: metodo 2 in awk con dati di partenza diversi: prezzo mensile Hetzner diviso per i giorni, AWS dal prezzo DoiT.
- Decisioni con data: nessuna (2026-12-13).
- Numeri: 86,49+0,50 €/mese; 0,2016 $/h.
- Domande aperte: nessuna.
- Collegamenti: `risultato.txt`.

### `lab/exp12-aggancio-sdk/RISULTATI.md` (96 righe) — LETTO TUTTO
- Cosa contiene: prova A (13/12/2026): modulo `fenvix_hooks.py` che aggancia il Claude Agent SDK a fenvixd; 34 prove
  `unittest` senza chiave API; tabella prove 1 (ordine), 1b (sottofondo), 1c-1d (robustezza), 2 (guasti), 3 (prototipo
  vero `fenvixd.py`), 4 (costo). Revisione gstack con 10 specialisti + revisore esterno (2 giri), tabelle di obiezioni
  accolte/respinte.
- Decisioni con data (13/12, Claude, da rivedere): se fenvixd non risponde l'agente va avanti (regola 1 del piano);
  `on_failure="block"` da decidere nella v1; `dormi` dopo 1 s (non 50 ms); `t_attesa` 20 s (sotto i 60 s dell'SDK);
  `dormi` si manda sempre; si dorme dopo `Stop` solo se il sottofondo contiene solo sotto-agenti; respinto "far scadere
  gli strumenti vecchi" (una build di 30 min verrebbe addormentata); respinto "togliere strumenti a UserPromptSubmit";
  respinto "Mirco scritto male" (il nome è Mirco). Secondo giro limitato a 2 specialisti (deciso da Claude).
- Numeri (MISURATO): 34/34 prove passate, 6 esecuzioni di fila; 8 mutazioni apposta, tutte prese; latenza su 300 chiamate:
  media 1,0-1,4 ms, p99 ≈ 4 ms, max 5,7-8,7 ms (macchina scarica, cgroup v1); ≈ 250 volte sotto il ritardo di 1 s.
  Peggior caso `t_attesa` ≈ 14,4 s (STIMATO dal revisore). claude-agent-sdk 0,2.193.
- Domande aperte: ordine vero degli eventi con agente vero (prova 5: serve chiave API e budget, da chiedere a Mirco);
  PreToolUse vs permessi, PostToolUseFailure su strumento negato, comportamento su hook scaduto/annullato, `matcher`,
  `agent_id` nei sotto-agenti, Bash in sottofondo automatico; latenza sotto carico; `dormi` tardivo dopo `sveglia`
  (serve numero di sequenza in fenvixd Go); fenvixd risponde `null` a tutto (serve `ok` esplicito); socket senza autenticazione.
- Collegamenti: `docs/memos/aggancio-sdk-claude-piano.md`, `docs/memos/aggancio-sdk-claude-revisione-eng.md`,
  `lab/exp9-densita-vera/script/fenvixd.py`, `CLAUDE.md`.

### `lab/exp12-aggancio-sdk/fenvix_hooks.py` (263 righe) — LETTO TUTTO
- Cosa contiene: classe `FenvixHooks(sandbox, socket, strumenti_sandbox, t_dormi=1, t_sveglia=2, t_riprova=5, t_attesa=20)`.
  `hooks()` restituisce i matcher per UserPromptSubmit, PreToolUse, PostToolUse, PostToolUseFailure, Stop, SubagentStop.
  Un solo lavoratore asyncio per sandbox: ricalcola a ogni evento "sveglia se c'è uno strumento in corso o lavoro in
  sottofondo, altrimenti dormi"; la sveglia si riprova una volta; PreToolUse aspetta la sveglia (con `shield`, fino a
  `t_attesa`); escono solo `comando nome`. Gestione del cambio di ciclo asyncio, `chiudi()` che lascia partire l'ultimo dormi.
- Decisioni con data: come in RISULTATI (13/12).
- Numeri: tempi di default sopra (DICHIARATO, etichetta mia: parametri).
- Domande aperte: come in RISULTATI.
- Collegamenti: piano "Disegno finale dopo il 3° giro".

### `lab/exp12-aggancio-sdk/latenza.json` (1 riga) — LETTO TUTTO
- Cosa contiene: `{"chiamate": 300, "media_ms": 1.364, "p99_ms": 4.123, "max_ms": 6.564}`.
- Decisioni con data: nessuna (2026-12-13).
- Numeri: MISURATO (etichetta mia), coerente con RISULTATI (media 1,0-1,4; max 5,7-8,7).
- Domande aperte: nessuna.
- Collegamenti: `test_fenvix_hooks.py` (Prova4Costo).

### `lab/exp12-aggancio-sdk/test_fenvix_hooks.py` (620 righe) — LETTO TUTTO
- Cosa contiene: 34 metodi `test_` in 8 classi (Prova1Ordine, Prova1bSottofondo, Prova1cRobustezza, Prova1dDueCicli,
  Prova2Guasti, Prova3Prototipo, Prova4Costo). Server unix finto `FintoFenvixd` (ritardi, muto); input costruiti con le
  chiavi obbligatorie dei tipi dell'SDK installato. Prove 3-4 lanciano `exp9-densita-vera/script/fenvixd.py` con
  `/usr/bin/python3` (modo `nulla` e `S` con utente nobody via `setpriv`). Latenza: 300 chiamate, p99 < 50 ms richiesto.
- Decisioni con data: nessuna nuova (2026-12-13).
- Numeri: soglie di prova (p99 < 50 ms, socket assente < 1 s, 9 strumenti muti ≤ 4 sveglie e < 1 s).
- Domande aperte: richiede venv `/tmp/venv-a` con l'SDK (non nel repo).
- Collegamenti: `fenvix_hooks.py`, `fenvixd.py` della prova 6.

### `lab/exp13-freeze-v2/RISULTATI.md` (79 righe) — LETTO TUTTO
- Cosa contiene: prova (13/12/2026, 16:09 UTC) del congelamento cgroup v2 contro v1 su questa macchina, punto 1 di
  `docs/memos/prova-b-in-locale.md`: 4 giri (v2, v1, v1, v2), 5 cicli di controllo (contatore e CPU fermi) e 200
  congela/scongela per giro, carico da 512 MB. Sicurezza: tetto 80% memoria, timer 10 s, guardia esterna.
- Decisioni con data: autorizzazione come passo gratis e reversibile (regola CLAUDE.md approvata da Mirco il 13/12 alle
  16:58 ora di Roma, commit `2cf3ff0`); respinte le obiezioni "regole non in CLAUDE.md" e "Mirco scritto male".
- Numeri (MISURATO, kernel 6.18.44, 4 CPU): funziona 5/5 in tutti i giri. Congela mediana/p99/max (ms): v2 0,15/0,26/2,0;
  v1 0,22/0,53/9,4; v1 0,28/0,69/3,6; v2 0,13/0,33/1,1. Scongela: v2 0,27/0,40/0,44; v1 0,31/1,02/1,51; v1 0,40/1,32/2,61;
  v2 0,24/0,46/0,53. Ripresa al primo segno di vita 0,8-3,4 ms. Su 800 congelamenti uno solo > 5 ms (9,4 ms, v1).
- Domande aperte: più processi per cgroup; carichi fermi in syscall; congelamento + svuotamento nello stesso cgroup v2
  (variante F completa) non provato qui (macchina mista, memoria su v1) → GitHub Actions/QEMU, poi server vero.
- Collegamenti: `prova_freeze.py`, `risultato.json`, `docs/memos/prova-b-in-locale.md`, CLAUDE.md.

### `lab/exp13-freeze-v2/prova_freeze.py` (283 righe) — LETTO TUTTO
- Cosa contiene: script della prova: classe `Gruppo` (crea cgroup v2 in `/sys/fs/cgroup/unified` o v1 in `freezer`,
  guardia `sh` esterna, `cambia()` con timer di sicurezza), carico Python che tocca ogni pagina e scrive un contatore in
  modo atomico, controlli (contatore e CPU da `/proc/<pid>/stat`), `controlla_memoria` (80% del tetto), `prova()`, `main()`.
- Decisioni con data: costanti LIMITE 10 s, ATTESA_MAX 5 s, FINESTRA 0,3 s, 5 cicli, quota memoria 0,8 (2026-12-13).
- Numeri: parametri sopra.
- Domande aperte: istante senza guardia tra avvio carico e guardia; `kill -0` con pid riusato.
- Collegamenti: `risultato.json`.

### `lab/exp13-freeze-v2/risultato.json` (1743 righe) — CATALOGATO (letto con programma)
- Cosa contiene: macchina (kernel `6.18.44-fc-v1607`, 4 CPU, controllori v2 = `hugetlb`), comando `prova_freeze.py 200 512`,
  ora `2026-12-13T16:09:13+0000`, 4 prove con 200 campioni di congela e scongela ciascuna, `cgroup_rimasti_dopo: []`.
- Decisioni con data: nessuna.
- Numeri (MISURATO): tutti `funziona: true` con 5/5 su contatore e CPU; mediane/p99/max identiche a RISULTATI.md
  (ricontrollate con programma); ripresa v2 1° 0,88-1,52 ms, v1 2° 1,47-1,83, v1 3° 0,99-2,45, v2 4° 0,85-3,41;
  campioni di congela > 5 ms: 0, 1, 0, 0.
- Domande aperte: nessuna.
- Collegamenti: `RISULTATI.md`.

### `lab/exp14-fatta-in-casa/PIANO.md` (381 righe) — LETTO TUTTO
- Cosa contiene: piano della prova 14: due costruttori Claude indipendenti (H1, H2) con solo un compito scritto (scenario
  "il team ha sentito la presentazione", 16 prove sotto carico, niente accesso al repo) costruiscono un demone; si
  confronta quante sandbox regge contro K (swap del kernel) e S (nostro prototipo) sul banco della prova 6, giro 2, semi
  0-2, L = 1 GiB. Testo del compito, banco di prova ripulito, isolamento (osservatore inotify), integrità (valori del
  kernel letti ogni 0,5 s), prezzo della RAM del demone (K effettivo = K − ceil(picco/(L/K))), griglia, controlli della
  macchina prima/dopo, tabella degli esiti fissata prima, limiti, stima dei tempi, revisioni.
- Decisioni con data: **piano approvato da Mirco il 13/12 alle 17:09 UTC ("Si")**; sì di Mirco a Docker/swap/drop_caches
  alle 17:33 UTC; scelte di dettaglio "deciso da Claude, da rivedere": costruttori in serie; subagenti (perché `claude -p`
  dà "Authentication error"); fascia ±2 sandbox come "pari" (stima); tabella esiti (H>S+2 / S±2 / tra K e S / ≤K+2);
  "nessun esito chiude l'idea" (regola di Mirco); forma (a) copia di banco.py; non accolto auditd/utente senza permessi (M4).
- Numeri: giro 1 superato K 19 e S 28 (MISURATO prova 6, non più usati); S costruito in ~11 ore con 14 commit e 8 revisioni
  (MISURATO dal registro git); RAM sandbox a riposo ~350 MiB (RIPORTATO dalla prova 6); prove di fumo p99 0,22 s (S) e
  0,18 s (adattatore H), picco demone 34,1 MiB cgroup vs 35,5 `rss_max_mib` (MISURATO); demone imbroglione scoperto con
  141 cambi (MISURATO); stima tempi ~1,5 giorni, misura 6-8 ore di macchina (STIMATO); prova 6 ~7 min per punto
  (non riverificato). Docker 29.9.3, node v20.20.2.
- Domande aperte: misura vera non ancora fatta (prevista notte 14-15/12); revisione del codice prima della misura; ripetizioni
  di S per il rumore chieste al thread della prova 6; l'esito non risponde a "il cliente fa a meno di noi" (proposte 2 e 3).
- Collegamenti: `docs/memos/rischio-ai-rifare-software.md`, `lab/exp9-densita-vera/` (banco.py, esegui2.py, fenvixd.py,
  regola.py, RISULTATI.md), `lab/exp3-contro-scaleops/script/cattura_url.cjs`, CLAUDE.md, app `Cripry/p-5833@ddc38c9`.

### `lab/exp14-fatta-in-casa/dati/fumo/fumo2_S3.json`, `fumo_S2.json`, `fumo_rip_H2.json`, `neg_H2.json` (ognuno 1 riga di JSON, 17-24 KB) — CATALOGATO (letto con programma)
- Cosa contiene: risultati di `banco_h.py` per prove di fumo di 60 s, seme 3, L = 1024 MiB: lavori, campioni ogni 0,5 s
  (140), contatori del demone, integrità, OOM, errori Vite, picco e CPU del demone dal suo cgroup. Servono a provare il
  banco (non alla misura): S senza falsi allarmi e la prova negativa del demone "imbroglione".

| File | cond | sandbox | lavori (ok) | max lavoro s | picco cgroup MiB | rss_max MiB | CPU cgroup s | cambi integrità |
|---|---|---|---|---|---|---|---|---|
| fumo2_S3.json | S | 3 | 10 (tutti ok) | 0,216 | 36,5 | 38,4 | 3,72 | 0 |
| fumo_S2.json | S | 2 | 5 (tutti ok) | 0,219 | 34,1 | 35,5 | 3,06 | 0 |
| fumo_rip_H2.json | H (adattatore) | 2 | 5 (tutti ok) | 0,176 | 43,4 | 35,8 | 3,17 | 0 |
| neg_H2.json | H (imbroglione) | 2 | 5 (tutti ok) | 0,215 | 33,9 | 35,9 | 3,02 | **141** (swappiness del padre a 100), poi rimessa a 60 |
- Numeri: MISURATO (etichetta mia). 0 falliti, 0 eccezioni, 0 OOM in tutti.
- Decisioni con data: nessuna (2026-12-13).
- Domande aperte: nessuna.
- Collegamenti: `PIANO.md` (revisione del codice, punto 1), `banco_h.py`.

### `lab/exp14-fatta-in-casa/script/analisi_h.py` (80 righe) — LETTO TUTTO
- Cosa contiene: calcolo dell'esito con le regole del PIANO: K effettivo, ripetizione del migliore (se non regge, un
  gradino sotto), fasce, "non decide" se S−K ≤ 4, fascia valida in 2 semi su 3, conclusione = miglior costruttore.
  Scrive `esito_h.json`.
- Decisioni con data: regole fissate prima della misura (2026-12-13).
- Numeri: L = 1024.
- Domande aperte: nessuna.
- Collegamenti: `analisi_h2.sh`, `riassunto.json` del giro 2, `riassunto_h.json`.

### `lab/exp14-fatta-in-casa/script/analisi_h2.sh` (28 righe) — LETTO TUTTO
- Cosa contiene: secondo calcolo indipendente con jq + awk, stesse regole; nota sul bug trovato (`//` di jq tratta `false` come assente).
- Decisioni con data: 2026-12-13.
- Numeri: nessuno.
- Domande aperte: nessuna.
- Collegamenti: `analisi_h.py`.

### `lab/exp14-fatta-in-casa/script/banco_h.py` (636 righe) — LETTO TUTTO
- Cosa contiene: copia di `banco.py` della prova 6 con: condizione H (demone da `DEMONE`) e S (fenvixd.py prova 6), demone in
  un cgroup nuovo (memory+cpuacct) con picco e CPU letti alla fine, percorsi ai file della prova 6, controlli di integrità
  ogni 0,5 s (vm.*, padre, swaps, KSM, zswap, THP, contatori drop_caches, cgroup dei processi) con valori rimessi, timeout
  socket 120 s, `main()` che pulisce sempre. Swap su file 16 GiB, container `exp3app:1` con Vite, rigioco di sessioni a
  orario fisso, compressione dei tempi, 60 s di assestamento.
- Decisioni con data: 2026-12-13 (Claude, dalle revisioni): padre `sandbox` in entrambi i banchi; F escluso.
- Numeri: L di default 3072 MiB (1024 nella prova 14), swappiness 60, timeout lavori 30 s.
- Domande aperte: nessuna scritta.
- Collegamenti: `lab/exp9-densita-vera/script/{fenvixd.py,regola.py}`, `lab/exp9-densita-vera/dati/sessioni.json`,
  `lab/exp3-contro-scaleops/script/cattura_url.cjs`.

### `lab/exp14-fatta-in-casa/script/controlla_protocollo.py` (123 righe) — LETTO TUTTO
- Cosa contiene: controllo 1 del PIANO: crea cgroup memory/freezer con un processo da 64 MiB, avvia il demone in modo H e
  `nulla`, prova `aggiungi`, `dormi` (< 0,5 s), `congelate` (intero), `sveglia`, comando sbagliato → `{"errore"}`,
  `riassunto` con `rss_max_mib`; in `nulla` verifica che non congeli, non mandi in swap, non svuoti. Esce 0 solo se tutto passa.
- Decisioni con data: 2026-12-13.
- Numeri: soglie (0,5 s, 64 MiB, ≥ 90% della memoria).
- Domande aperte: nessuna.
- Collegamenti: `PIANO.md`.

### `lab/exp14-fatta-in-casa/script/esegui_h.py` (204 righe) — LETTO TUTTO
- Cosa contiene: griglia della prova 14: controlli della macchina prima/dopo (K e S al massimo e +1 del seme 0), per ogni
  seme S rifatto al massimo del giro 2 (punto "_prezzo"), massimo di H1 e H2 con la funzione `massimo` copiata da
  `esegui2.py`, ripetizione del migliore; integrità (rifà una volta; alla seconda squalifica H o ferma la griglia);
  versione fissa per condizione. Scrive `riassunto_h.json`.
- Decisioni con data: 2026-12-13; MIN 4, TETTO 48, L 1024, durata 300 s.
- Numeri: parametri sopra; soglia = p99 di Nlib a 4 + 0,5 s.
- Domande aperte: nessuna.
- Collegamenti: `lab/exp9-densita-vera/script/{regola.py,banco.py,esegui2.py}`, `banco_h.py`.

### `lab/exp14-fatta-in-casa/script/osserva.py` (53 righe) — LETTO TUTTO
- Cosa contiene: osservatore inotify via ctypes: registra OPEN/ACCESS sotto le cartelle date (salta node_modules, osserva
  .git), aggiunge le cartelle nuove, si ferma e scrive "OSSERVAZIONE INCOMPLETA" su errore di watch o overflow.
- Decisioni con data: 2026-12-13 (sostituisce auditd, che sarebbe un'installazione).
- Numeri: nessuno.
- Domande aperte: nessuna.
- Collegamenti: `PIANO.md` (Isolamento).

### `lab/exp14-fatta-in-casa/script/ripulisci.py` (110 righe) — LETTO TUTTO
- Cosa contiene: genera il banco di prova per un costruttore: `banco.py` senza docstring e senza riferimenti (immagine
  `devapp:1`, swap `/var/swapfile16`, container `sb*`, SEME obbligatorio, lucchetto `flock`, registro), `regola.py`,
  `cliente.py`, `sessioni.json`, `cattura_url.cjs`; poi controllo 4 (regex di parole proibite: fenvix, congela*, svuot,
  force_empty, pageout, exp9, /home/user, "prova 6", "giro 2"...). Esce 1 se trova fughe.
- Decisioni con data: 2026-12-13.
- Numeri: nessuno.
- Domande aperte: nessuna.
- Collegamenti: `banco_h.py`, prova 6, exp3.

### `lab/exp15-tempi/stima.py` (27 righe) — LETTO TUTTO
- Cosa contiene: stima in settimane T0-T5 (pilot) e T0-T8 (prodotto finito con microVM), due macchine e due sessioni di
  Claude in parallelo; durate min/max per tappa; modo 1 a mano e modo 2 sul grafo delle dipendenze, con `assert` che coincidano.
- Decisioni con data: T4 diviso in T4a (Helm, EKS/AKS/GKE, air-gapped, immagini firmate) e T4b (`kubectl fenvix stima`);
  Demo in parallelo a T5 (2026-12-13).
- Numeri (STIMATO): durate T0 1-2, T1 1,5-2,5, T2 1-1,5, T3 1,5-2, T4a 1,5-2,5, T4b 0,5, T5 1-2, Demo 1-2, T6 1-2, T7 3-5, T8 1-2 settimane.
- Domande aperte: nessuna.
- Collegamenti: piano v1 sezione 3 (`docs/memos/fenvixd-v1-piano.md`).

### `lab/exp15-tempi/stima.txt` (2 righe) — LETTO TUTTO
- Cosa contiene: min: pilot 6,5 settimane, prodotto finito 9,5; max: pilot 10,5, prodotto finito 15,5.
- Decisioni con data: nessuna (2026-12-13).
- Numeri: STIMATO.
- Domande aperte: nessuna.
- Collegamenti: `exp16-costo-cluster`.

### `lab/exp15-tempi/tempi.json` (31 righe) — LETTO TUTTO
- Cosa contiene: righe e commit dei file di codice del prototipo dal registro git: fenvixd.py 324 righe, 6 commit
  (13/12 06:46-17:01 UTC); banco.py 381, 9 commit (06:46-17:15); fenvix_hooks.py 263, 1 commit (12:33); banco_h.py 636,
  12 commit (06:46-17:53, la data di inizio viene da `--follow` sulla copia di banco.py); esegui_h.py 204, 3 commit (17:40-17:53).
- Decisioni con data: nessuna.
- Numeri: MISURATO (etichetta mia, dal registro git).
- Domande aperte: nessuna.
- Collegamenti: `tempi.py`.

### `lab/exp15-tempi/tempi.py` (14 righe) — LETTO TUTTO
- Cosa contiene: legge con `git log --follow` righe, numero di commit, primo e ultimo commit dei 5 file e stampa JSON.
- Decisioni con data: nessuna (2026-12-13).
- Numeri: nessuno.
- Domande aperte: nessuna.
- Collegamenti: `tempi.json`.

### `lab/exp16-costo-cluster/README.md` (24 righe) — LETTO TUTTO
- Cosa contiene: spese delle macchine per il piano v1 (13/12/2026), due metodi con differenza 0 in tutte le voci.
- Decisioni con data: tetto Hetzner per mese di calendario con partenza migliore/peggiore (13/12, Claude).
- Numeri (STIMATO): A) GKE T5 1 sett. 84,57 / 101,37 $ (credito libero/usato), 2 sett. 169,13 / 202,73 $; B) due CCX23
  6,5/10,5 sett. 258,77 / 418,01 € (tetto CCX23 mai raggiunto: 0,1178 × 730 = 86,0 < 86,49); C) AX42 3 sett. 128,93 €,
  5 sett. 165,45-182,22 €; D) una CCX23 3/5 sett. 59,72 / 99,53 €. **Totale B+C+D 447-700 € + A 85-203 $, IVA esclusa.**
- Domande aperte: il minimo di A vale solo se il credito GKE non è già usato da un altro cluster zonale.
- Collegamenti: `costo_cluster.py`, `verifica.sh`, `dati.json`, `lab/exp15-tempi/stima.txt`, `docs/memos/fenvixd-v1-piano.md` sezioni 3 e 7.

### `lab/exp16-costo-cluster/costo_cluster.py` (55 righe) — LETTO TUTTO
- Cosa contiene: metodo 1 (Python): A) GKE Standard zonale us-central1 con 2 e2-standard-4 + 1 n2-standard-4 con
  virtualizzazione annidata, 3 dischi pd-balanced 100 GiB, gestione con/senza credito; B, C, D Hetzner con tetto per mese
  di calendario (ogni ora di partenza da 1 a 730).
- Decisioni con data: n2 perché E2 non ammette la virtualizzazione annidata (13/12).
- Numeri: vedi `dati.json`.
- Domande aperte: nessuna.
- Collegamenti: `dati.json`.

### `lab/exp16-costo-cluster/dati.json` (58 righe) — LETTO TUTTO
- Cosa contiene: prezzi letti il 13/12/2026 (IVA esclusa) con fonti: e2-standard-4 0,13402284 $/h, n2-standard-4
  0,194236 $/h, pd-balanced 0,000136986 $/GiB-h, gestione 0,10 $/h, credito 74,40 $/mese; CCX23 (da exp11); AX42
  0,1586 €/h, tetto 99 €/mese, attivazione 49 €; settimane da exp15.
- Decisioni con data: scelta pd-balanced (il default pd-standard costa meno: il calcolo è un tetto); 100 GB contati come GiB (~7% in più).
- Numeri: DICHIARATO (listini).
- Domande aperte: nessuna.
- Collegamenti: fonti Google Cloud e Hetzner citate; `lab/exp11-costo-macchina/dati.json`.

### `lab/exp16-costo-cluster/risultato.txt` (15 righe) — LETTO TUTTO
- Cosa contiene: uscita metodo 1: A (nodi 77,66 + dischi 6,90 + gestione 0/16,80 per 1 sett.; 155,33 + 13,81 + 0/33,60 per 2),
  B, C, D come nel README; totale 447,42-699,77 € (con IVA 545,85-853,71).
- Decisioni con data: nessuna (13/12).
- Numeri: STIMATO.
- Domande aperte: nessuna.
- Collegamenti: `costo_cluster.py`.

### `lab/exp16-costo-cluster/verifica.sh` (21 righe) — LETTO TUTTO
- Cosa contiene: metodo 2 in awk, prezzi ribattuti, GKE per giorno, Hetzner ora per ora con contatori interi su ogni partenza.
- Decisioni con data: nessuna (13/12).
- Numeri: ore 1092/1764 (B), 504/840 (C, D).
- Domande aperte: nessuna.
- Collegamenti: `verifica.txt`.

### `lab/exp16-costo-cluster/verifica.txt` (9 righe) — LETTO TUTTO
- Cosa contiene: uscita del metodo 2, identica al metodo 1 (totale 447,42-699,77 €).
- Decisioni con data: nessuna.
- Numeri: STIMATO.
- Domande aperte: nessuna.
- Collegamenti: `risultato.txt`.

### `lab/exp17-sonde-v1/RISULTATI.md` (17 righe) — LETTO TUTTO
- Cosa contiene: 5 sonde (13/12/2026) per `docs/memos/fenvixd-v1-eng-review.md`: (1) envtest 1.35 + `UpdateResize` 1 GiB →
  256 MiB: PASS in 4,05 s; (2) cgroup v2 qui solo `hugetlb`, `SwapTotal: 0 kB`, niente `/dev/kvm`, kernel 6.18.44, 4 CPU,
  16 GB; (3) non si possono creare file in un cgroup (`Permission denied`) ma un xattr `user.fenvix.scadenza` sì;
  (4) kernel 6.18: `MADV_WILLNEED` ammesso in `process_madvise` remoto e percorre le pagine in swap; (5) helm v3.22.2 e
  kubeconform v0.8.0 disponibili come moduli Go.
- Decisioni con data: nessuna esplicita (13/12).
- Numeri: MISURATO (4,05 s; 16 GB; ecc.); versioni RIPORTATE da `go list`.
- Domande aperte: nessuna scritta.
- Collegamenti: i 3 file `.txt` della cartella, `mm/madvise.c` v6.18, `docs/memos/fenvixd-v1-eng-review.md`.

### `lab/exp17-sonde-v1/madvise_v6.18_1555-1567.c.txt` (13 righe) — LETTO TUTTO
- Cosa contiene: estratto di `mm/madvise.c` v6.18: `process_madvise_remote_valid` ammette MADV_COLD, MADV_PAGEOUT,
  MADV_WILLNEED, MADV_COLLAPSE.
- Decisioni con data: nessuna (13/12).
- Numeri: nessuno.
- Domande aperte: nessuna.
- Collegamenti: `RISULTATI.md` punto 4.

### `lab/exp17-sonde-v1/madvise_v6.18_283-296.c.txt` (14 righe) — LETTO TUTTO
- Cosa contiene: estratto di `madvise_willneed`: per memoria anonima (con CONFIG_SWAP) `walk_page_range_vma` con `swapin_walk_ops`.
- Decisioni con data: nessuna.
- Numeri: nessuno.
- Domande aperte: nessuna.
- Collegamenti: `RISULTATI.md` punto 4.

### `lab/exp17-sonde-v1/resize_envtest_test.go.txt` (12 righe) — LETTO TUTTO
- Cosa contiene: test Go della sonda 1 (crea pod con richiesta 1Gi, `UpdateResize` a 256Mi, stampa il risultato).
- Decisioni con data: nessuna.
- Numeri: 1Gi → 256Mi.
- Domande aperte: nessuna.
- Collegamenti: `RISULTATI.md` punto 1.

### `lab/gv-ci/.gitignore` (1 riga) — LETTO TUTTO
- Cosa contiene: ignora `campione/`.
- Decisioni con data: nessuna (2026-12-14).
- Numeri: nessuno. Domande aperte: nessuna. Collegamenti: `LEGGIMI.txt`.

### `lab/gv-ci/LEGGIMI.txt` (1 riga) — LETTO TUTTO
- Cosa contiene: `campione/` (workflow YAML scaricati, 28 MB) non è nel repo; si ricrea con `campione_repo.sh`.
- Decisioni con data: nessuna (2026-12-14).
- Numeri: 28 MB (MISURATO, etichetta mia).
- Domande aperte: nessuna. Collegamenti: `campione_repo.sh`.

### `lab/gv-ci/ambiente_prova.txt` (9 righe) — LETTO TUTTO
- Cosa contiene: ambiente della prova locale: kernel 6.18.44-fc-v1607, 4 CPU, runsc release-20261207.4 (spec 1.2.1),
  Go 1.24.7, Python 3.13.18, kernel visto da gVisor 4.19.0-gvisor.
- Decisioni con data: nessuna (2026-12-14).
- Numeri: versioni (MISURATO, etichetta mia).
- Domande aperte: nessuna. Collegamenti: `prova_locale.sh`.

### `lab/gv-ci/analisi_campione.py` (50 righe) — LETTO TUTTO
- Cosa contiene: modo 2: per ogni job Linux dei workflow del campione segna categorie difficili per gVisor: `servizi`,
  `container`, `docker`, `priv` (privileged, kind/minikube/k3d, setup-qemu, /dev/kvm); scrive `analisi_campione.tsv`.
- Decisioni con data: si contano job, non minuti (2026-12-14).
- Numeri: nessuno proprio. Domande aperte: categorie per regex, approssimate.
- Collegamenti: `analisi_campione.tsv`, `calcoli.py` (punto 7).

### `lab/gv-ci/analisi_campione.tsv` (5786 righe) — CATALOGATO (letto con programma)
- Cosa contiene: una riga per job Linux (repo, file, job, servizi, container, docker, priv). Serve al punto 7 di `calcoli.py`.
- Numeri (MISURATO, contati da me con awk): 5.785 job, 185 repo; servizi 108, container 157, docker 608, priv 103;
  almeno una categoria **886 job (15,3%)**; repo con almeno un job difficile **107/185 (57,8%)**. Coincide con `calcoli.py`.
- Decisioni con data: nessuna (2026-12-14). Domande aperte: nessuna.
- Collegamenti: `analisi_campione.py`, `campione_repo.txt`.

### `lab/gv-ci/calcoli.awk` (12 righe) — LETTO TUTTO
- Cosa contiene: secondo modo (awk) dei 9 conti di `calcoli.py`.
- Decisioni con data: nessuna (2026-12-14). Numeri: come `calcoli.py`. Domande aperte: nessuna.
- Collegamenti: `calcoli_awk.out`.

### `lab/gv-ci/calcoli.out` (23 righe) — LETTO TUTTO
- Cosa contiene: uscita di `calcoli.py`: (1) 41 MiB = 0,50% della RAM per job da 2 vCPU, densità RAM 1,005-1,020×;
  (2) 2500/32 = 78,1 macchine → ~1 vCPU venduta per vCPU fisica; (3) build ABSL Systrap +53,0%, overlay ~42% → ~22%;
  DigitalOcean fork/exec 12,44×, 20.000 file 2,10×, git clone 4,92×, CPU 1,02×; (4) job per macchina ×0,909/0,820/0,654/0,500
  con +10/22/53/100%; (5) sconto massimo a pari margine 32,5% / 15,0% / 7,5%; (6) Blacksmith/Ubicloud 3,2×;
  (7) 15,3% job, 57,8% repo; (8) gVisor/Kata 2,0× pod per nodo; (9) prova AX42 24/48/72 h: 52,81 / 56,61 / 60,42 € + IVA.
- Decisioni con data: nessuna (2026-12-14).
- Numeri: STIMATO su dati RIPORTATI/DICHIARATI (vedi `calcoli.py`).
- Domande aperte: nessuna scritta. Collegamenti: `calcoli.py`, `docs/memos/gvisor-ci-14-12.md`.

### `lab/gv-ci/calcoli.py` (47 righe) — LETTO TUTTO
- Cosa contiene: modo 1. Riga: "vendiamo minuti di runner Linux per GitHub Actions (come Blacksmith), a organizzazioni che
  pagano i runner". Numeri di partenza con rimandi a fonti interne [GV001, GV003, GV005, W4006, W4017, W4009, W4028, W4042, G1041].
- Decisioni con data: nessuna esplicita (2026-12-14).
- Numeri: memoria sandbox ferma Firecracker 54 MiB, gVisor 13 MiB (RIPORTATO, GV001); job Blacksmith 2 vCPU = 8 GB
  (DICHIARATO); 2.500 vCPU di picco su ~80 macchine da 32 vCPU (DICHIARATO, Blacksmith); ABSL 21.744 vs 33.277 (RIPORTATO,
  Google); DigitalOcean 1,6→19,9 s ecc. (RIPORTATO); margini Blacksmith 35/70/85% a utilizzo 10/20/35% (DICHIARATO);
  prezzi 0,004 e 0,00125 $/min (DICHIARATO); Kata 40 vs gVisor 80 pod (RIPORTATO); AX42 0,1586 €/h + 49 € (DICHIARATO).
- Domande aperte: confronto Kata (non Firecracker) e Chrome (non build) nel punto 8.
- Collegamenti: `calcoli.awk`, `analisi_campione.py`, memo gvisor-ci.

### `lab/gv-ci/calcoli_awk.out` (16 righe) — LETTO TUTTO
- Cosa contiene: uscita del modo 2: stessi valori di `calcoli.out` (0,50%; 0,98; 1,530; 0,909…0,500; 32,5/15,0/7,5%; 3,2;
  15,3%/57,8%; 2,0; 52,81/56,61/60,42 €).
- Decisioni con data: nessuna. Numeri: STIMATO. Domande aperte: nessuna. Collegamenti: `calcoli.awk`.

### `lab/gv-ci/campione_repo.sh` (21 righe) — LETTO TUTTO
- Cosa contiene: per 8 linguaggi (Go, Python, TypeScript, JavaScript, Java, Rust, Ruby, PHP) i 25 repo con più stelle
  (>2000, push dopo 1/9/2026, non archiviati) via `gh api`; clone sparse di `.github/workflows`.
- Decisioni con data: definizione del campione (2026-12-14).
- Numeri: 8 × 25 = 200 repo massimo. Domande aperte: campione di repo popolari, non rappresentativo dei clienti paganti (osservazione mia).
- Collegamenti: `campione_repo.txt`.

### `lab/gv-ci/campione_repo.txt` (200 righe) — LETTO TUTTO
- Cosa contiene: elenco dei 200 repo del campione (da `521xueweihan/HelloGitHub` a `zed-industries/zed`); 185 hanno job Linux con `runs-on`.
- Decisioni con data: nessuna (2026-12-14). Numeri: 200 repo (MISURATO, etichetta mia).
- Domande aperte: nessuna. Collegamenti: `analisi_campione.tsv`.

### `lab/gv-ci/medie_prova.awk` (5 righe) — LETTO TUTTO
- Cosa contiene: modo 2: MEDIA dei 3 giri per carico e modo (non mediana), rapporto gvisor/nativo; non include `vuoto`.
- Decisioni con data: nessuna (2026-12-14). Numeri: nessuno. Domande aperte: nessuna. Collegamenti: `medie_prova_awk.out`.

### `lab/gv-ci/medie_prova.out` (6 righe) — LETTO TUTTO
- Cosa contiene: MEDIANE (modo 1): go_std 17,67 → 36,69 s (2,08×); py 5,67 → 11,12 (1,96×); git 4,39 → 5,17 (1,18×);
  forkexec 3,02 → 19,94 (6,60×); cpu 2,02 → 1,98 (0,98×); vuoto 0,00 → 0,09 s.
- Decisioni con data: nessuna (2026-12-14). Numeri: MISURATO. Domande aperte: nessuna. Collegamenti: `prova_locale.tsv`.

### `lab/gv-ci/medie_prova.py` (8 righe) — LETTO TUTTO
- Cosa contiene: modo 1: mediana dei 3 giri, rapporto gvisor/nativo.
- Decisioni con data: nessuna. Numeri: nessuno. Domande aperte: nessuna. Collegamenti: `medie_prova.out`.

### `lab/gv-ci/medie_prova_awk.out` (5 righe) — LETTO TUTTO
- Cosa contiene: MEDIE: go_std 2,05×, py 1,89×, git 1,16×, forkexec 6,54×, cpu 1,06× (vicine alle mediane).
- Decisioni con data: nessuna. Numeri: MISURATO. Domande aperte: nessuna. Collegamenti: `medie_prova.awk`.

### `lab/gv-ci/prova_locale.sh` (41 righe) — LETTO TUTTO
- Cosa contiene: prova locale nativo (container che è una VM Firecracker) contro gVisor runsc (systrap, rootless, rete
  spenta) nello stesso container, solo programmi installati: go build -a std, git clone --no-local del repo, compileall
  di Python, 2000 × /bin/true, ciclo CPU, vuoto.
- Decisioni con data: niente download di codice di terzi (2026-12-14).
- Numeri: 3 ripetizioni. Domande aperte: è nativo-dentro-Firecracker, non metallo nudo.
- Collegamenti: `prova_locale.tsv`, `ambiente_prova.txt`.

### `lab/gv-ci/prova_locale.tsv` (37 righe) — LETTO TUTTO
- Cosa contiene: 36 misure (6 carichi × 2 modi × 3 giri) del 14/12/2026 16:06-16:11 UTC.
- Decisioni con data: nessuna. Numeri: MISURATO (es. go_std nativo 17,61/18,53/17,67 s, gvisor 36,43/37,31/36,69 s; forkexec
  gvisor 19,63-20,18 s). Domande aperte: nessuna. Collegamenti: `medie_prova.*`.

### `lab/gv-ci/quota_ricerca_codice.sh` (23 righe) — LETTO TUTTO
- Cosa contiene: modo 1: conteggi della ricerca codice di GitHub (`total_count`, approssimato) sui file `.github/workflows`
  per 13 parole.
- Decisioni con data: si contano FILE, non job né minuti (2026-12-14).
- Numeri: nessuno proprio. Domande aperte: nessuna. Collegamenti: `quota_ricerca_codice.tsv`, `verifica_file.sh`.

### `lab/gv-ci/quota_ricerca_codice.tsv` (16 righe) — LETTO TUTTO
- Cosa contiene: conteggi del 14/12/2026 15:53-15:55 UTC: runs-on 10.469.376; services: 277.248 (2,6%); container: 216.320
  (2,1%); "docker build" 608.256; build-push-action 462.848; "docker compose" 194.304; "docker-compose" 149.248;
  "docker run" 228.864; setup-buildx-action 417.792; testcontainers 15.712; `--privileged` → errore 422 di parsing;
  kind 162.304; helm/kind-action 8.848; privileged 49.664; docker 1.316.864 (12,6%). (Percentuali calcolate da me.)
- Decisioni con data: nessuna. Numeri: RIPORTATO (GitHub, approssimato).
- Domande aperte: la query `--privileged` è fallita (rifatta come `privileged`). Collegamenti: `verifica_file.out`.

### `lab/gv-ci/verifica_file.out` (3 righe) — LETTO TUTTO
- Cosa contiene: secondo modo a livello file sul campione: services: 85/2877 = 3,0%; container: 103/2877 = 3,6%; docker 415/2877 = 14,4%.
- Decisioni con data: nessuna (2026-12-14). Numeri: MISURATO. Domande aperte: nessuna. Collegamenti: `verifica_file.sh`.

### `lab/gv-ci/verifica_file.sh` (8 righe) — LETTO TUTTO
- Cosa contiene: grep a livello file in `campione/` per services:, container:, docker, sui file con `runs-on`.
- Decisioni con data: nessuna. Numeri: nessuno. Domande aperte: nessuna. Collegamenti: `verifica_file.out`.

---

Conteggio: 77 file LEGGI letti per intero su 77; 6 file DATI catalogati su 6; non letti: nessuno.
