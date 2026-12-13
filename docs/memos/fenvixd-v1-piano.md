# fenvixd versione 1 (Go): piano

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
| P2 | RAM degli agenti fermi in swap | Sì, solo EKS + Karpenter | Sì, con l'obiettivo di **qualsiasi Kubernetes** (EKS, GKE, AKS, on-prem, k3s; quali cloud gestiti ammettono lo swap dei nodi va controllato in T0) e senza Kubernetes (systemd + Docker) | M2 su almeno due tipi di cluster |
| P3 | Abbassare la memoria riservata dei pod fermi | Sì | Sì: il controller abbassa le richieste dei pod che dormono e le rialza prima del risveglio | M4: nodi-ora prima e dopo |
| P4 | Capire chi è fermo senza cambiare il codice | Sì, dal comportamento | Sì: dal comportamento (CPU, rete, PSI del cgroup) | M3 |
| P5 | Picchi senza OOM né throttling | Sì | Sì: risvegli in coda con un tetto di memoria del nodo, margine calcolato dai picchi visti | M5: risveglio di massa |
| P6 | Partenza in sola lettura | Sì | Sì: modalità "osserva", che stima il risparmio senza toccare niente | M1 |
| P7 | Self-hosted, dati nel cluster | Sì (anche air-gapped) | Sì; air-gapped come opzione di Helm (nessuna chiamata esterna) | M1 senza rete esterna |
| O1 | **Segnali dell'agente** (sa prima quando aspetta e quando riparte) | No (impara dal comportamento) | Sì, opzionale: aggancio SDK di Claude già scritto (`lab/exp12-aggancio-sdk`, 34 prove su 34), poi OpenHands, SDK OpenAI | M3: S con segnali contro "solo comportamento" |
| O2 | **Risveglio anticipato** | Non dichiarato | Sì: dal messaggio dell'utente (preavviso mediano 9,5 s, prova 5) e dallo stream del modello | M3 |
| O3 | **Svuotamento della cache** del cgroup, oltre allo swap | Non dichiarato | Sì (variante S della prova 6; il primo giro, 28 contro 19 dello swap del kernel, è superato dopo 6 errori critici: conta il giro 2, in corso) | M2 |
| O4 | **Congelamento** come opzione per sandbox | No | Sì, spento di default (variante F; congelamento v2 provato: `lab/exp13-freeze-v2`) | M2 |
| O5 | **gVisor** | Non nominato | v1.1 | M6 |
| O6 | **microVM** (Firecracker, Kata, Cloud Hypervisor) | Non nominato | v2, già nella tabella di marcia, con il lavoro preparatorio dentro la v1 (sezione 4) | M7 |
| O7 | **Swap su zram o NVMe, cifrato**, creato dal chart | Crea un gruppo di nodi con swap su EKS | Sì, su ogni cluster: il chart prepara lo swap dei nodi scelti | M2 |

Le righe P sono il minimo. Le righe O sono il "meglio di ScaleOps". O1 ha già una prova (prova A); O3 aspetta il giro 2 della prova 6; O2, O5, O6 vanno misurate.

## 2. Come è fatto

```
                cluster del cliente
 ┌───────────────────────────────────────────────────────────┐
 │  fenvix-controller (Deployment, Go)                      │
 │   - abbassa/rialza le richieste di memoria (resize)      │
 │   - coda dei risvegli per nodo, margine per i picchi     │
 │   - modalità osserva: stima del risparmio                │
 │        ▲  stato e metriche        │ ordini                │
 │        │                          ▼                       │
 │  fenvixd (DaemonSet, Go, uno per nodo)                    │
 │   - vede i pod gestiti (etichetta), trova i loro cgroup  │
 │   - capisce chi è fermo: comportamento + segnali         │
 │   - dormi: swap + svuotamento (+ congela se F)           │
 │   - sveglia: richiamo pagine, a ritmo limitato           │
 │   - cane da guardia, metriche Prometheus                 │
 │        ▲ segnali (opzionali, autenticati)                 │
 │  pod sandbox ── aggancio SDK (una riga, facoltativo)      │
 └───────────────────────────────────────────────────────────┘
```

**fenvixd (nodo):**
- Un binario Go, statico. Gira come DaemonSet con i soli permessi elencati nel chart (accesso a `/sys/fs/cgroup`,
  `hostPID` per `process_madvise`, `CAP_SYS_NICE`/`CAP_SYS_PTRACE` per `process_madvise` su altri processi). Fuori da
  Kubernetes: servizio systemd con Docker o containerd.
- cgroup v2 (quello di Kubernetes oggi) e v1 (quello dei server più vecchi e della prova 6).
- **dormi**: 1 s di attesa (dalla prova 6), poi uscita in swap della memoria anonima (`memory.reclaim` su v2,
  `process_madvise(MADV_PAGEOUT)` su v1), poi svuotamento della cache del cgroup (`memory.reclaim` su v2,
  `memory.force_empty` su v1). Interrompibile dalla sveglia.
- **sveglia**: richiamo delle pagine con `process_madvise(MADV_WILLNEED)`, **senza leggere la memoria del cliente** (il
  prototipo legge `/proc/<pid>/mem`: da togliere, `microvm-fenvixd.md`, ostacolo 5); al massimo N risvegli insieme
  per nodo, decisi dal controller.
- **capire chi è fermo**: tre sorgenti, la migliore disponibile vince: (1) segnali dell'agente; (2) traffico verso
  la sandbox (come il proxy dell'anteprima della prova 6); (3) comportamento del cgroup (CPU, PSI, byte di rete),
  con una soglia imparata per carico. La (3) da sola è la parità con ScaleOps; (1) e (2) sono il "di più".
- **cane da guardia**: se fenvixd muore, nessuna sandbox resta congelata (timer del kernel sul congelamento, e un
  processo separato che scongela a poco a poco entro un tetto di memoria).
- **metriche** Prometheus: RAM liberata, tempi di sveglia, errori, CPU e RAM di fenvixd.

**fenvix-controller (cluster):**
- Abbassa la **richiesta** di memoria dei pod che dormono e la rialza prima della sveglia, con il ridimensionamento
  in place (Kubernetes ≥ 1.35, stabile). Così lo scheduler mette più pod per nodo e il cluster autoscaler o Karpenter
  toglie nodi: è qui che il cliente risparmia soldi (`agenti-installazione-vendita.md`, F11).
- Coda dei risvegli: se il nodo non ha RAM per tutti i risvegli, li mette in fila e avvisa; il margine per i picchi
  si impara dai picchi visti (come "Spiky policy" di ScaleOps).
- Modalità osserva: legge, stima e mostra il risparmio, non tocca niente. È così che parte ogni pilot.

**Aggancio (facoltativo):** il modulo di `lab/exp12-aggancio-sdk` portato al protocollo della v1: socket per pod
montato dal chart o gRPC locale, con un gettone per pod, così una sandbox non può addormentare le vicine. Manda solo
tipo di evento e orario.

## 3. In che ordine (stime mie, non misure)

| Tappa | Cosa | Stima |
|---|---|---|
| T0 | **Prova B**: un nodo vero con cgroup v2 e swap (Hetzner 4 vCPU/16 GB: 19,91 € a settimana, `lab/exp11-costo-macchina`). Prove: `memory.reclaim`, swap per pod, abbassare la richiesta di un pod acceso, risveglio con il nodo pieno. **Spesa: serve il sì di Mirco.** | 1-2 settimane |
| T1 | fenvixd nodo in Go: dormi/sveglia S e F su v1 e v2, `MADV_WILLNEED`, cane da guardia, metriche; prove portate dal prototipo e dal banco della prova 6 | 2-3 settimane |
| T2 | Chi è fermo senza codice (comportamento + traffico) e segnali (aggancio SDK di Claude) | 1-2 settimane |
| T3 | fenvix-controller: richieste più basse, coda dei risvegli, modalità osserva | 2 settimane |
| T4 | Chart Helm, swap dei nodi (zram/NVMe, cifrato), air-gapped, immagini firmate, elenco dei permessi | 1 settimana |
| T5 | Misure M1-M5 su due cluster (k3s sul nodo di T0 e un cluster gestito) | 1-2 settimane |
| T6 | v1.1: gVisor (M6) | 1-2 settimane |
| T7 | v2: microVM (M7), dopo la prova della strada A su una macchina con KVM | 3-5 settimane |
| T8 | v1.1: scelta automatica per sandbox tra swap, congelamento e pausa in base all'attesa prevista (dai dati di M3) | 1-2 settimane |

Le prove di caos (M8) e il pannello con gli allarmi sono dentro T1-T5, non dopo.

Totale fino al pilot (T0-T5): circa 8-12 settimane [stima]. Il collo di bottiglia sono le macchine (cgroup v2,
Kubernetes con swap, KVM), non il codice.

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
- Prima prova: una macchina con KVM (computer di Mirco se ha Linux, o un server: **spesa, serve il sì**).

## 5. Rischi, ognuno con la strada per superarlo

| Rischio | Strada |
|---|---|
| Abbassare la memoria di un pod acceso non basta o non è permesso | Kubernetes 1.35 lo ammette in modo "best-effort" (fonte di terzi, `scaleops-agenti.md`); la richiesta (che conta per lo scheduler) si prova in T0. Se non va: priorità e sfratto guidato dei pod che dormono su nodi dedicati (come il gruppo di nodi con swap di ScaleOps) |
| Lo swap di Kubernetes (LimitedSwap) dà a ogni pod poco swap | prova in T0; se serve, fenvixd imposta `memory.swap.max` del pod e lo tiene coerente con il kubelet; altrimenti nodi con NoSwap per gli altri pod e swap pieno per le sandbox |
| Nessun cliente vuole lo swap su disco | zram (nessuna scrittura su disco; prova 1: 49-50% liberato) o swap cifrato |
| Risvegli di massa: il nodo si riempie | coda del controller, tetto per nodo, risveglio anticipato dai segnali |
| Lo svuotamento toglie la cache condivisa | svuotare solo la cache del cgroup della sandbox; misura del tempo di risveglio in M2 |
| Il cliente non vuole cambiare l'agente | la v1 funziona senza aggancio (P4); l'aggancio è un di più |
| Senza segnali siamo solo pari a ScaleOps | M3 misura quanto vale il segnale; se vale poco, si punta su svuotamento, microVM e cluster che ScaleOps non copre |
| Programma privilegiato sul nodo | permessi elencati, immagini firmate, modalità osserva prima, nessuna lettura della memoria, codice ispezionabile dal cliente |
| Sonde di salute su container congelati | F spento di default; con F, sonde con margine o sveglia prima della sonda |
| fenvixd usa troppa CPU (prototipo Python: 0,43 vCPU a 28 sandbox nel giro 1, superato: da rimisurare) | Go e `memory.reclaim` in un colpo solo invece di pagina per pagina; misurato in M2 e contato nel risparmio |
| gVisor: la memoria della sandbox è un solo processo (Sentry) | dall'esterno si comporta come una VM: stessa strada A; misura in M6 |
| Con LimitedSwap il kubelet dà a ogni pod uno swap **proporzionale alla sua richiesta**: abbassare la richiesta potrebbe abbassare anche lo swap ammesso, proprio mentre serve [deduzione mia, non verificato] | ordine fisso: prima swap e svuotamento, poi richiesta più bassa; in T0 si misura se il kubelet ricalcola `memory.swap.max` al ridimensionamento. Se sì: fenvixd lo riscrive dopo il kubelet, oppure i nodi delle sandbox usano swap senza limite per pod |
| Al risveglio la richiesta non si può rialzare perché il nodo è pieno (ridimensionamento "rimandato") | il controller rialza la richiesta **prima** di svegliare; se il nodo è pieno, sveglia prima chi ha il segnale "riparte", sposta su un altro nodo le sandbox addormentate con priorità più bassa (sfratto guidato), e lo segnala come metrica e allarme |
| Altri programmi cambiano le richieste (VPA, ScaleOps stesso, Argo CD che riporta lo stato scritto in git) | il controller riconosce chi altro gestisce il pod e non lo tocca (si fa da parte e lo dice nelle metriche); per Argo CD il chart documenta l'eccezione da aggiungere |
| fenvixd o il controller si riavviano (aggiornamento del chart) mentre alcune sandbox dormono | lo stato di ogni sandbox (dorme, richiesta originale) sta in un'annotazione del pod e nel cgroup, non in memoria: al riavvio si riparte da lì |
| Disinstallazione con sandbox che dormono | hook di Helm prima della cancellazione: sveglia tutte a poco a poco e rimette le richieste originali, poi esce |
| Lo swap dei nodi non è disponibile allo stesso modo su ogni cloud gestito (GKE, AKS) [non verificato] | in T0 si controlla la documentazione di ogni cloud; dove il nodo gestito non lo permette, gruppo di nodi propri con swap (come ScaleOps su EKS) o zram |
| `memory.reclaim` sceglie da solo tra memoria anonima e cache; l'opzione per scegliere esiste solo sui kernel recenti [non verificato da quale versione] | sui kernel vecchi si usa `process_madvise` per l'anonima e `memory.reclaim` per la cache, come il prototipo |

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
- **M5 Picchi**: tutte le sandbox si svegliano insieme; zero OOM, p99 entro la regola della prova 6.
- **M6 gVisor**, **M7 microVM**: come M2, su gVisor e su Firecracker/Kata.
- **M8 Guasti** (prove di caos): fenvixd ucciso a metà di un "dormi" e di una "sveglia"; controller fermo; nodo pieno
  al risveglio; aggiornamento del chart con sandbox che dormono; disinstallazione. Soglia: nessuna sandbox resta
  congelata o con la richiesta bassa dopo 60 s, nessun OOM.

**Cosa si vede in produzione** (dal primo giorno, dentro il chart): metriche Prometheus e un pannello Grafana
(RAM liberata, nodi-ora risparmiati stimati, tempi di sveglia p50/p99, risvegli in coda, OOM dopo un risveglio, letture
e scritture dello swap, CPU e RAM di fenvixd); allarmi su OOM dopo un risveglio, sveglia p99 oltre la regola, swap
del nodo quasi pieno, fenvixd fermo. Non è la web app: quella resta "dopo" come deciso da Mirco.

## 7. Cosa chiedo a Mirco (uno alla volta, quando serve)
1. Sì al piano (poi parte T1, che è codice gratis su questa macchina, con v1 e il banco della prova 6).
2. Sì alla spesa per T0 (circa 20 € a settimana, Hetzner).
3. Più avanti: macchina con KVM per M7; eventuale prova gratuita di ScaleOps per M3.

## 8. Da dove viene
Prova 6 (`lab/exp9-densita-vera/RISULTATI.md`, giro 2 in corso: i numeri possono cambiare), prova 5
(`lab/exp8-tracce/RISULTATI.md`), prova A (`lab/exp12-aggancio-sdk/RISULTATI.md`), congelamento v2
(`lab/exp13-freeze-v2/RISULTATI.md`), costo macchina (`lab/exp11-costo-macchina`), microVM
(`docs/memos/microvm-fenvixd.md`, `concorrenti-microvm.md`), installazione e vendita
(`agenti-installazione-vendita.md`), ScaleOps (`scaleops-agenti.md`). La prova "fatta in casa"
(`lab/exp14-fatta-in-casa`) dirà se un team con Claude rifà S da solo: se sì, il valore va cercato nelle righe O.

## Revisione gstack plan-ceo-review (13/12/2026)

Skill: `plan-ceo-review` completa. Modalità: **SCOPE EXPANSION**, scelta esplicita di Mirco (17:56Z: "fare almeno
quello che fa ScaleOps e andare oltre", niente restringimenti). Le scelte ai punti di approvazione sono **decise da
Claude, da rivedere** (CLAUDE.md); nessuna rientra nei casi 1-5 (le spese di T0 e M7 restano domande a Mirco).
Aggiornamento di gstack (1.111.0.0 → 1.111.1.0) non fatto: cambiare software installato non è autorizzato.

**Audit del sistema:** ramo `claude/agenti`, nessuno stash, niente TODOS.md (le tappe stanno nei memo). Decisione
precedente sul ramo: CEO review HOLD_SCOPE di un memo di analisi, che non riguarda questo piano. Ricerca: ScaleOps
(`scaleops-agenti.md`), blog Kubernetes sullo swap dei nodi, Ambar (ricerca, 5,9x agenti per server).

**0A Premessa.** Il problema vero: la RAM delle sandbox ferme limita quante sandbox stanno su un nodo, e i soldi si
risparmiano solo se Kubernetes ne mette di più (richieste) o spegne nodi. Il piano lo attacca direttamente (P3, M4),
non con un indicatore indiretto. Costo del non fare: ScaleOps vende già questo da novembre 2026.

**0B Codice che esiste:** prototipo `lab/exp9-densita-vera/script/fenvixd.py` (dormi/sveglia S e F su v1, da portare
in Go), aggancio `lab/exp12-aggancio-sdk/fenvix_hooks.py` (34 prove), congelamento v2 `lab/exp13-freeze-v2`, banco
`lab/exp9-densita-vera/script/banco.py` (base di M2/M3), calcolo costi `lab/exp11-costo-macchina`.

REALITY: premise-table finding unverified=5 (swap su GKE/AKS, ricalcolo LimitedSwap, riduzione memoria best-effort da fonte secondaria, opzione swappiness di memory.reclaim, idle detection di ScaleOps) docs/memos/fenvixd-v1-piano.md:sezione 5
REALITY: already-done pass nessun altro piano v1 sul ramo dopo fe8acd6; questo lo sostituisce docs/memos/fenvixd-v1-piano.md:1
REALITY: surface-check finding API Kubernetes (resize in place, LimitedSwap) non provate: vanno in T0 docs/memos/fenvixd-v1-piano.md:sezione 3
REALITY: binding-decisions pass niente web app ora (Mirco), niente brevetti, pilot a prezzo fisso, codice dopo il sì CLAUDE.md:Autorizzazione punto 5
REALITY: numbers finding 28/19 del giro 1 è superato (lab/exp14-fatta-in-casa/PIANO.md:15): corretto nel testo, conta il giro 2 [re-measure before gate], 9,5 s [measured: lab/exp8-tracce/RISULTATI.md:27], 0,43 vCPU [measured: lab/exp9-densita-vera/RISULTATI.md:38], 49-50% [measured: docs/memos/agenti-dopo-prova1.md:13], 19,91 € [measured: lab/exp11-costo-macchina/risultato.txt:1], durate [estimated]
REALITY: deferred-asks pass nessuna issue collegata docs/memos/fenvixd-v1-piano.md:1
REALITY: pr-count n/a nessuna PR: lavoro su ramo claude/* senza PR (aprirle richiede il sì) CLAUDE.md:Autorizzazione punto 2

**0C Stato ideale.**
```
  OGGI                         QUESTO PIANO                      TRA 12 MESI
  prototipo Python, v1,  --->  Go, Helm, v1+v2, controller   --->  container + gVisor + microVM,
  banco Docker, segnali        richieste, misure M1-M8,            azione scelta per attesa prevista,
  da rigiocatore               pari a ScaleOps + segnali           risparmio fatturato su più clienti
```

**0F/0G Espansioni** (una per una, decise da Claude, da rivedere): accettate M8 caos, pannello e allarmi (non web
app), convivenza con altri controller, stato persistente e disinstallazione sicura; rimandata a v1.1 la scelta
automatica dell'azione (T8); scartato un livello compresso stile Ambar (zram lo copre). Piano CEO salvato in
`~/.gstack/projects/Mircoguidetti-fenvix/ceo-plans/2026-12-13-fenvixd-v1-scaleops.md`.
Spec review loop: **non eseguito**, questa istanza non può lanciare subagenti; da fare con il revisore esterno.

**0I Ore 1-6 di chi scrive il codice.** Ora 1: come si trova il cgroup di un pod su v1 e v2 (systemd o cgroupfs
driver). Ore 2-3: chi possiede lo stato "dorme" (annotazione) e cosa succede se fenvixd e controller non sono
d'accordo. Ore 4-5: il kubelet riscrive i valori del cgroup del pod dopo un ridimensionamento. Ora 6+: test di caos e
pannello. Tutti messi nel piano (rischi, M8).

**Sezione 1 Architettura.** Diagramma nella sezione 2. Punto unico di guasto: il controller (se fermo, nessuna
richiesta si rialza): risolto con lo stato in annotazione e la regola "se il controller tace, fenvixd sveglia e non
addormenta nessuno". Sicurezza: socket per pod con gettone. Ritorno indietro: hook di disinstallazione. 3 rilievi,
applicati.
**Sezione 2 Errori.**
```
  PASSO                 | COSA VA STORTO                     | COSA SUCCEDE
  dormi                 | process_madvise/reclaim fallisce   | la sandbox resta sveglia, metrica errore
  abbassa richiesta     | resize rifiutato                   | richiesta invariata, metrica, niente risparmio
  rialza richiesta      | nodo pieno (resize rimandato)      | coda + sfratto guidato + allarme
  sveglia               | swap lento / disco saturo          | coda con tetto, allarme sveglia p99
  fenvixd muore         | sandbox congelate                  | timer kernel + guardia scongela a poco a poco
  segnale finto         | sandbox addormenta le vicine       | gettone per pod, rifiutato e registrato
```
Nessun buco senza risposta dopo le aggiunte.
**Sezione 3 Sicurezza.** DaemonSet privilegiato (impatto alto, probabilità bassa): permessi elencati, immagini
firmate, nessuna lettura della memoria (`MADV_WILLNEED`). Segnali falsi: gettone. Swap con dati dei clienti su disco:
swap cifrato o zram.
**Sezione 4 Casi limite.** Segnale "dormi" mentre una sveglia è in corso; sandbox cancellata mentre dorme; pod senza
etichetta; sveglia di massa: tutti coperti da coda e stato persistente; da provare in M8.
**Sezione 5 Qualità.** Due binari (nodo e controller) giustificati: uno vede i cgroup, l'altro le API. Nessun rilievo
in più.
**Sezione 6 Test.** Unità: dormi/sveglia, rilevamento attesa, gettone. Integrazione: kind/k3s su v2 (T0). Sistema:
M2-M5. Caos: M8. Test da venerdì sera: M5 + M8 su un cluster vero.
**Sezione 7 Prestazioni.** Percorsi lenti: sveglia (rilettura swap), risveglio di massa, CPU di fenvixd. Coperti da
coda, `MADV_WILLNEED` e misura in M2.
**Sezione 8 Osservabilità.** Mancavano pannello e allarmi: aggiunti (sezione 6 del piano).
**Sezione 9 Rilascio.** Partenza in sola lettura, interruttore per etichetta, aggiornamento del DaemonSet con stato
persistente, disinstallazione sicura. Rilievo applicato.
**Sezione 10 Futuro.** Reversibilità 4/5 (Go e Helm sono scelte comuni; le API in place sono stabili dalla 1.35).
Debito: imitazione di ScaleOps in M3 da tenere aggiornata.
**Sezione 11 Design.** SKIPPED (no UI scope): niente web app in questa fase, per decisione di Mirco.

**Voce esterna:** Codex non installato (`CODEX_MODE: not_installed`); il ripiego (subagente Plan) non è partito
perché questa istanza non può lanciare subagenti. **Revisore esterno da lanciare dalla sessione principale prima di
considerare finito questo passo** (CLAUDE.md).

Approval readiness: PASS (righe 1-4 accettate e riga 5 rimandata, decise da Claude, da rivedere, secondo CLAUDE.md "Ai punti di approvazione")

```
  +====================================================================+
  |            MEGA PLAN REVIEW — COMPLETION SUMMARY                   |
  +====================================================================+
  | Mode selected        | SCOPE EXPANSION                             |
  | System Audit         | nessun conflitto; 5 premesse non verificate |
  | Step 0               | espansione; 4 aggiunte, 1 rimandata, 1 no   |
  | Section 1  (Arch)    | 3 issues found                              |
  | Section 2  (Errors)  | 6 error paths mapped, 0 GAPS                |
  | Section 3  (Security)| 3 issues found, 1 High severity             |
  | Section 4  (Data/UX) | 4 edge cases mapped, 0 unhandled            |
  | Section 5  (Quality) | 0 issues found                              |
  | Section 6  (Tests)   | Diagram produced, 0 gaps                    |
  | Section 7  (Perf)    | 3 issues found                              |
  | Section 8  (Observ)  | 1 gaps found                                |
  | Section 9  (Deploy)  | 2 risks flagged                             |
  | Section 10 (Future)  | Reversibility: 4/5, debt items: 1           |
  | Section 11 (Design)  | SKIPPED (no UI scope)                       |
  +--------------------------------------------------------------------+
  | NOT in scope         | written (2 items)                           |
  | What already exists  | written                                     |
  | Dream state delta    | written                                     |
  | Error/rescue registry| 6 rows, 0 CRITICAL GAPS                     |
  | Failure modes        | 6 total, 0 CRITICAL GAPS                    |
  | TODOS.md updates     | 1 items proposed (nel piano, T8)            |
  | Scope proposals      | 6 proposed, 4 accepted                      |
  | CEO plan             | written                                     |
  | Outside voice        | codex not_installed; fallback unavailable   |
  | Lake Score           | N/A                                         |
  | Diagrams produced    | 3 (architettura, stato ideale, errori)      |
  | Stale diagrams found | 0                                           |
  | Unresolved decisions | 1 (listed below)                            |
  | Reality rows         | 7/7 rows (PLAN_REALITY), 5 unverified       |
  +====================================================================+
```
Non in questo piano: livello compresso stile Ambar (scartato, zram lo copre); scelta automatica dell'azione (v1.1, T8).

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 1 | ISSUES OPEN | 6 proposals, 4 accepted, 1 deferred |
| Outside Review | codex (not installed), fallback Plan subagent | Independent 2nd opinion | 0 | unavailable | no completed external review: fork senza subagenti |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 0 | — | da fare prima del codice |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (non installato); ripiego nativo non eseguito; nessun revisore esterno completato.
- **VERDICT:** nessuna revisione CLEAR; eng review required.

**UNRESOLVED DECISIONS:**
- Revisore esterno indipendente da eseguire (CLAUDE.md lo richiede prima di dire finito il passo)
