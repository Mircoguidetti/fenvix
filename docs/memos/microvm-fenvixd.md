# `fenvixd` sulle microVM: quante piattaforme le usano e si può liberare la RAM lì? (13/12/2026)

## Cosa ha verificato / cosa NON ha verificato

**Verificato:**
- Quali piattaforme usano container o microVM: da una fonte di parte e dalle pagine delle piattaforme (vedi tabella).
- Che liberare RAM nelle microVM si può: lo mostrano lavori pubblicati (Tide, AgentZip, swap delle VM, DSec).
- Che questa macchina non ha `/dev/kvm` (controllato il 13/12).

**NON verificato (o non trattato):**
- Nessuna prova su una microVM vera: le strade A, B, C sono da provare.
- Gli ostacoli (hugepage, swap sull'host, tipi di memoria): nessuno verificato come blocco o come risolto.
- Il "28 contro 19" citato nel punto 4: giro 1 della prova 6, superato; lo stato della prova 6 si legge solo in `lab/exp9-densita-vera/RISULTATI.md` (oggi mostra ancora il giro 1, superato; il giro 2 lo aggiorna il thread della prova 6).
- Cosa usa E2B oggi; l'elenco delle aziende con sandbox in container su Kubernetes; la proposta E2B #3823 non valutata con i conti.

Passo chiesto da Mirco il 13/12 ("Sì" alla proposta 0 di `docs/memos/rischio-ai-rifare-software.md`): ricerca gratis.
Il piano v1 (`docs/memos/fenvixd-v1-piano.md`, "Cosa non è nella versione 1") esclude microVM (Firecracker, Kata) e
gVisor: `fenvixd` lavora sui cgroup dei container. Domande:
1. Quante delle piattaforme di sandbox (i nostri clienti possibili) usano microVM?
2. Se le usano, `fenvixd` può liberare la RAM lì, e come?

**Cosa vendiamo e a chi:** `fenvixd`, programma che libera la RAM delle sandbox degli agenti AI mentre aspettano,
ad aziende che fanno girare o ospitano quelle sandbox.

Solo ricerca: niente prove su questa macchina (non ha `/dev/kvm`, controllato il 13/12).

## Risposta breve

- **Il rischio è probabile**, secondo una fonte di parte non ricontrollata una per una: tra le piattaforme medie,
  il nostro unico "sì possibile", da 1 a 3 su 7 usano container; un `fenvixd` solo per container lascia fuori le
  altre.
- **Sulle microVM liberare la RAM si può** (lo mostrano lavori pubblicati: Tide, AgentZip, il paper sullo swap
  delle VM, DeepSeek DSec), **ma il nostro prototipo così com'è non ci arriva**: va rifatto in alcuni punti, e ci
  sono ostacoli da provare (hugepage, swap sull'host, tipi di memoria). Nessuno di questi è verificato come blocco.
- **Non è una chiusura** di niente. Prima di scegliere a chi vendere mancano due dati: se la strada A funziona su una
  microVM vera, e se le sandbox su Kubernetes sono container normali o gVisor/Kata.

## 1. Chi usa cosa

Fonte principale: confronto di Upstash (pubblicato il 17/9/2026, aggiornato il 13/11/2026), colonna "Isolation"
letta sulla pagina. Upstash vende anche una sandbox: fonte di parte. Le voci non le ho ricontrollate una per una
sulle documentazioni, tranne Daytona.

| Piattaforma | Isolamento | Tipo |
|---|---|---|
| E2B | Firecracker microVM | VM |
| Vercel Sandbox | Firecracker microVM | VM |
| Cloudflare Sandbox | Firecracker microVM, con il container dentro | VM |
| Blaxel | microVM | VM |
| Namespace | microVM su server propri | VM |
| Tensorlake | Firecracker / Cloud Hypervisor | VM |
| Northflank | Kata + Cloud Hypervisor (gVisor per le GPU) | VM |
| Freestyle | VM Linux KVM | VM |
| Fly Sprites | Firecracker microVM | VM |
| Koyeb | microVM su server propri | VM |
| Modal | gVisor (VM a scelta) | gVisor |
| Beam | gVisor + runc; microVM a scelta | gVisor / container |
| Daytona | container; anche sandbox VM Linux e Windows (la doc di Daytona non dice quale sia quella di base) | container |
| Upstash Box | container | container |

Tolto Runloop, che la fonte dà "in chiusura" (non è un cliente possibile): 10 su 14 VM, 2 gVisor o misti, 2
container. Dal nostro elenco (`docs/mercato/ricerca/piattaforme.md`) sono su microVM anche AWS Lambda MicroVMs,
DigitalOcean MicroVMs, Azure Container Apps Sandboxes, Google Agent Compute Engine, Replit (fonte di stampa) e Docker
Cloud Sandboxes.

**Il numero che conta è sul nostro segmento.** `agenti-mercato.md` (sezione 5) dà come unico "sì possibile" le
piattaforme medie: E2B, Daytona, Upstash, Freestyle, Tensorlake, Render, DigitalOcean. Di queste: container 2
(Daytona, Upstash), VM 4 (E2B, Freestyle, Tensorlake, DigitalOcean), Render non so [non verificato]. Le grandi
(Vercel, Modal, Blaxel) erano già escluse come clienti; Cloudflare in quell'elenco non c'è. Daytona è "container by
default" secondo Upstash, ma vende anche VM: quante non lo so. Il 7 non è un totale: altre piattaforme medie
(Northflank, Namespace, Koyeb, Beam, Fly Sprites) non sono classificate in quel memo. Quindi il dato onesto è "da 1 a 3
su 7 tra quelle già classificate" (1 se Daytona fosse soprattutto su VM, 3 se Render fosse su container). Non sono contate le aziende che fanno girare
sandbox proprie in container su Kubernetes: sono dentro il nostro mercato, ma non ho un elenco [non verificato
quante].

## 2. Sulle microVM si può liberare la RAM? Tre strade

### Strada A: dall'esterno, sulla memoria di tutta la VM, guidata dai segnali

**L'idea:** per l'host la RAM della VM è memoria del processo della VM (Firecracker, Cloud Hypervisor, QEMU); il
kernel dell'host la può mandare in swap a pagine (`agenti-dopo-prova1.md`, aggiornamento del 12/12). `fenvixd`
potrebbe farlo al segnale "dormi".

**Concorrenza (vale anche per i container, non è un problema solo delle microVM):**
- TideSand (Berkeley, Apache-2.0) fa la stessa cosa sui **container** (containerd/runc, cgroup v2): "the scheduler
  asks the kernel to reclaim 80% of the sandbox's resident memory to swap, without stopping its processes"
  (`docs/mercato/ricerca/ricerca_opensource.md`, A2). Era già noto (`agenti-dopo-prova1.md`: i segnali non sono una
  differenza).

**La parte buona: sulle microVM si può fare**, lo mostrano lavori pubblicati (numeri dichiarati dagli autori):
- Tide (SJTU): estensione di Firecracker più un allocatore nell'ospite, 34-45% di memoria in meno (strada A+B);
- AgentZip (HKUST): comprime la memoria di Firecracker durante le attese, fino a 8,7 volte;
- paper "Flexible Swapping for the Cloud" (2024): swap della memoria delle VM guidato dall'host, anche a pagine da
  2 MB;
- DeepSeek DSec, uso interno: balloon con free page reporting, −21,2% (strada B; `piattaforme.md`, riga 230).

**Ostacoli da provare** (fonti lette, nessuna prova nostra; nessuno è verificato come blocco):
1. **Swap sull'host.** La guida di produzione di Firecracker ha la sezione "Disabling swapping to disk or enabling
   secure swap": chi non ha swap va convinto, ma lo **swap cifrato** o **zram** (che non scrive su disco) seguono la
   guida. Nella prova 1 zram liberava il 49-50% (`agenti-dopo-prova1.md`).
2. **Hugepage.** E2B: "Huge pages are enabled by default in all newly created custom sandboxes" (blog E2B,
   26/2/2024: vecchio di quasi 3 anni e solo per le sandbox personalizzate nuove). Le hugetlbfs non vanno in swap
   (paper: "HugeTLB swapping is not supported by Linux"); le THP sì, ma si spezzano e la VM resta più lenta dopo il
   risveglio. Quale delle due usi E2B oggi [non verificato]. Con hugetlbfs resta la strada B (sotto).
3. **Tipi di memoria della VM** (doc del balloon di Firecracker): anonima, memfd condivisa (vhost-user), file della
   snapshot dopo una ripresa, userfaultfd, hugetlbfs. Il nostro prototipo sceglie solo la memoria anonima
   (`lab/exp9-densita-vera/script/fenvixd.py`, `aree_anon`, righe 46-59). **Alternativa non provata:** su cgroup v2,
   `memory.reclaim` sul cgroup della VM spinge in swap senza scegliere le aree a mano; quanto funzioni sulla memoria
   da snapshot va provato.
4. **Lo "svuotamento" di S dall'host non si fa.** S = `process_madvise` (uscita in swap) più `memory.force_empty`
   (v1); `memory.reclaim` su v2 è "scritto ma NON provato" (`fenvixd.py`, righe 4-6). Dall'host la cache dell'ospite
   va in swap invece di essere buttata: il 28 contro 19 della prova 6 (giro 1, superato: conta il giro 2) non si trasferisce così com'è.
5. **Permessi.** Il cgroup della VM lo crea il "jailer" di Firecracker o Kata: `fenvixd` deve lavorare su cgroup non
   suoi (integrazione, non blocco). Al risveglio il prototipo rilegge le pagine via `/proc/<pid>/mem` (righe
   83-112), cioè leggerebbe la memoria dei clienti: problema di sicurezza. **Alternativa non provata:**
   `process_madvise(MADV_WILLNEED)` per richiamare le pagine senza leggerle.
6. **Altri rischi** [non verificati]: blocchi dell'ospite che non sa perché (PandaStack, guida di un venditore, sul
   recupero dall'host in generale); molte VM che si svegliano insieme; cache condivisa tra VM clonate dalla stessa
   snapshot; più sandbox nella stessa VM (Cloudflare, pod Kata).

### Strada B: da dentro la VM

L'ospite libera memoria e la restituisce all'host con free page reporting, hinting, balloon o virtio-mem.
- Funziona anche con le hugepage: la doc di Firecracker dice che il balloon tradizionale non libera memoria
  hugetlbfs, ma reporting e hinting sì.
- Limiti: il reporting restituisce solo memoria già liberata dall'ospite; l'hinting è in anteprima, con un rischio
  di corruzione della memoria scritto nella doc; virtio-mem normale toglie 2 GiB in quasi 2,5 s, Squeezy in 127 ms con un kernel
  dell'ospite modificato (EuroSys 2026, su Cloud Hypervisor; numeri riportati da un articolo di terzi [non verificati
  sul paper]). Kata ha già l'opzione
  `reclaim_guest_freed_memory` (`piattaforme.md`, riga 227).
- **E2B lo sta già facendo in casa**, secondo un articolo di terzi: riduce la memoria alla ripresa e ha un ciclo di
  hinting dietro un interruttore [non verificato sul codice di E2B: il commit citato è `e2b-dev/runtime` 84e8659].
- Serve un programma nostro dentro ogni VM: più difficile da installare.

### Strada C: pausa o snapshot della VM, guidata dai segnali

Le piattaforme mettono già in pausa tutta la VM dopo un'attesa fissa (Blaxel ~15 s, Fly ~30 s, AWS ≥60 s,
DigitalOcean 5 min: `agenti-mercato.md`, sezione 4). Una pausa **guidata dai segnali** potrebbe partire prima. Ma il
preavviso cambia molto: 9,5 s di mediana dopo un messaggio dell'utente, solo 1,2 s dopo il risultato di uno
strumento (attesa del modello; solo il 31% dei casi ha almeno 1,5 s) (`lab/exp8-tracce/RISULTATI.md`, righe 27-31).
E2B mette in pausa in ~4 s per GiB e riprende in ~1 s (`piattaforme.md`, riga 32): la ripresa (~1 s) starebbe in circa
metà delle attese del modello; il limite vero è probabilmente il costo della pausa (4 s per GiB) rispetto alla durata
dell'attesa, che non ho messo a confronto [non verificato]. E2B ha anche una proposta aperta "inference-/idle-aware
auto-pause" (#3823, `ricerca_opensource.md`). **Non l'ho valutata con i conti.**

## 3. Cosa fanno già le piattaforme

- E2B, secondo un articolo di terzi, lavora già sulla memoria (strada B) [non verificato sul suo codice].
- Fly gonfia il balloon su una parte dei server (forum ufficiale di Fly, 12-13/2/2026). Il cliente che si lamenta
  ha una VM **senza swap** e se la prende con il balloon che schiaccia la cache; dalle risposte di Fly, sulle Machines
  il balloon si userà probabilmente solo sotto forte pressione di memoria.

Lettura: due casi soli. Dicono che il problema è sentito, non che le piattaforme lo abbiano risolto.

## 4. Risposta

1. **Rischio probabile** (fonte di parte, non ricontrollata una per una): tra le piattaforme medie già
   classificate, da 1 a 3 su 7 usano container; almeno 4 su 7 (E2B, Freestyle, Tensorlake, DigitalOcean) usano VM.
2. **Sulle microVM si può liberare RAM** (lavori pubblicati), ma **non con il prototipo così com'è**: da provare
   `memory.reclaim` su v2 invece della scelta delle aree a mano e il richiamo delle pagine senza leggerle
   (`MADV_WILLNEED`), e serve una risposta su hugepage e swap cifrato o zram. Sono ostacoli da provare, non blocchi verificati.
3. **La concorrenza** (TideSand e gli altri) vale per container e microVM allo stesso modo: non sposta la scelta tra
   i due.
4. **Non ho controllato** se le sandbox degli agenti su Kubernetes sono container normali o gVisor/Kata (GKE Agent
   Sandbox usa gVisor: `piattaforme.md`, righe 50 e 215). Senza questo non so quanto valga il mercato "solo
   container".

## 5. Cosa propongo

La scelta di a chi vendere è una **decisione grande**: spetta a Mirco. Prima servono due dati:

1. **Ricerca gratis:** le sandbox di agenti su Kubernetes sono container normali, gVisor o Kata? E su gVisor si può
   fare qualcosa? Decide quanto vale la v1 "solo container".
2. **Prova della strada A su una microVM vera** (serve KVM, che questa macchina non ha: il computer di Mirco se ha
   Linux, oppure un server a pagamento o GitHub Actions, che vogliono un sì a parte). Con soglie e gruppi di
   controllo scritti prima, VM nuove e ripartite da snapshot, ritardo misurato dentro l'ospite, più VM insieme, zram
   o swap cifrato, `memory.reclaim` e `MADV_WILLNEED` invece dei metodi del prototipo (dalla review).

**Raccomandazione (deciso da Claude, da rivedere):** la 1 subito, perché è gratis. La 2 serve comunque se
vogliamo vendere alle piattaforme medie, che sono in maggioranza su VM (sezione 1), qualunque cosa dica la 1: la 1
dice solo quanto vale il mercato che resta senza microVM. Quando farla dipende dal sì di Mirco sulla macchina.

## Fonti

- Upstash: https://upstash.com/blog/ai-agent-sandbox-providers-compared-2026
- Daytona: https://www.daytona.io/docs/en/isolation.md
- Firecracker, balloon: https://github.com/firecracker-microvm/firecracker/blob/main/docs/ballooning.md
- Firecracker, guida di produzione: https://github.com/firecracker-microvm/firecracker/blob/main/docs/prod-host-setup.md
- E2B, hugepage: https://www.e2b.dev/blog/up-to-5x-faster-sandboxes
- PandaStack: https://www.pandastack.ai/blog/firecracker-guest-swap-and-zram-explained/
- Balloon o virtio-mem (E2B, Squeezy): https://dev.to/max_quimby/balloon-or-virtio-mem-reclaiming-agent-sandbox-memory-5c6h
- Fly, forum: https://community.fly.io/t/virtio-balloon-overcommit-causing-severe-memory-thrashing-on-8-cpu-8gb-firecracker-vms/27124
- Paper "Flexible Swapping for the Cloud": https://arxiv.org/html/2409.13327v1
- Progetto: `fenvixd-v1-piano.md`, `agenti-mercato.md`, `agenti-dopo-prova1.md`, `docs/mercato/ricerca/piattaforme.md`,
  `docs/mercato/ricerca/ricerca_opensource.md`, `lab/exp9-densita-vera/script/fenvixd.py`

## Revisione

- **Skill gstack:** `review` in modalità full con `--all-specialists`. 10 specialisti: data-migration, design,
  state-machines e simplification senza osservazioni; security, performance, maintainability, api-contract, testing
  e cross-cutting con osservazioni; più l'audit dei casi limite (subagente). Codex non è installato: niente
  copertura esterna di un altro fornitore nella skill.
- Accettati, con la prova in mano (ricontrollati da me su file e fonti): strada A già pubblicata (TideSand, Tide,
  AgentZip, paper, DSec); E2B con hugepage di base (blog E2B); Firecracker sconsiglia lo swap sull'host (guida);
  tipi di memoria diversi e `aree_anon` del prototipo; S usa `process_madvise` + `force_empty`, `memory.reclaim` mai
  provato; svuotamento impossibile dall'host; jailer proprietario del cgroup; rilettura via `/proc/<pid>/mem`;
  swap cifrato; denominatore sul segmento medio; Runloop tolto; Beam incoerente; citazioni attribuite male (2 MiB,
  hugetlbfs, data di Upstash, macOS di Daytona, "lamentele" di Fly); strada C da non scartare senza dati; prova KVM
  senza soglie né controlli.
- **Revisore esterno** (istanza di Claude tipo Plan, solo il file e la domanda): `VERDICT: FINDINGS`, 12 punti.
  Accettati con la prova in mano: TideSand è su container, quindi "non è nuova" non distingue le microVM (ricontrollato:
  `ricerca_opensource.md`, riga 44); hugepage dichiarate "verificate" nella risposta ma non verificate nel testo; la
  guida di Firecracker ammette lo swap cifrato; alternative `memory.reclaim` e `MADV_WILLNEED` mancanti; gVisor e
  Kata su Kubernetes non controllati; "2 su 7" troppo netto e Cloudflare attribuita male; Squeezy citato solo dal lato
  lento; Fly citato male (VM senza swap); sezione 3 su due casi; preavviso 9,5 s sbagliato per le attese del modello
  (1,2 s, ricontrollato in `lab/exp8-tracce/RISULTATI.md:31`); riferimenti imprecisi (righe di `aree_anon`, fonte dei
  4 s per GiB). La prima versione era troppo negativa sulle microVM: corretta.
- **Revisore esterno, 2° giro** (nuova istanza): `VERDICT: FINDINGS`, 4 punti medi o bassi, tutti accettati: la
  raccomandazione legava la prova su microVM a Kubernetes invece che alle piattaforme medie; "rischio confermato"
  troppo netto (ora "probabile", da 1 a 3 su 7); sezione 4 parlava di metodi non provati come di soluzioni; strada C
  giudicata senza conti. Ha confermato giuste tutte le citazioni ricontrollate. Le correzioni del 2° giro non sono
  state rilette da un terzo revisore.
