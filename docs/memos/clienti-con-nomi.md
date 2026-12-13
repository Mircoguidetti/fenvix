# A chi vendiamo: nomi, controllati uno per uno (13/12/2026)

## Cosa ha verificato / cosa NON ha verificato

**Verificato:**
- Per ogni nome delle due tabelle, sulle pagine pubbliche lette il 13/12: se dichiara di liberare già la RAM, container o microVM, che cloud, se è tra i clienti dichiarati di ScaleOps, chi decide.
- L'elenco dei clienti dichiarati di ScaleOps (pagina case study).
- Le deduzioni della tabella sono segnate [deduzione mia] cella per cella: non sono fatti verificati.

**NON verificato (o non trattato):**
- **Se lo fanno già in casa davvero:** "non trovato" vuol dire "non dichiarato pubblicamente". Codice pubblico letto
  solo per Daytona (ultima versione pubblica) e Coder; quello di Beam non l'ho potuto scaricare (sotto).
- Se pagherebbero: nessuno è stato contattato.
- Clienti di ScaleOps non dichiarati; la base attuale di Daytona (container o microVM).
- Pagine lette con uno strumento che riassume: le citazioni sono quelle del riassunto.

Domanda di Mirko del 13/12: "quando andiamo a vendere, a chi vendiamo? Noi non abbiamo un nome ancora." E: "abbiamo
già cercato che questi non ce l'hanno già fatto in casa?" (risposta data: no, solo per E2B).

## Criterio di Mirko e risultato (13/12 sera)

Mirko: "queste aziende devono essere verificate 101%, che non abbiano il prodotto già fatto in casa. Se non è
verificato mi dici non è verificato... Non portarmi aziende che non sono verificate."

**Risultato: 0 aziende verificate.** Per nessuna posso dimostrare che **non** abbia già una soluzione in casa:
- dalle pagine pubbliche si vede solo quello che un'azienda dichiara; "non dichiarato" non vuol dire "non fatto";
- il codice che gira oggi non è pubblico: Daytona ha spostato lo sviluppo su codice privato da giugno 2026 (lo dice il
  suo repository pubblico); quello di Beam (`beam-cloud/beta9`) da qui non si scarica (GitHub chiede le credenziali);
  Coder è pubblico ma non ospita sandbox, le fa girare il cliente. Il codice pubblico mostra cosa facevano, non
  cosa fanno oggi in produzione (dettagli sotto);
- l'unico modo per saperlo al 101% è chiederlo a loro, cioè scrivere a terzi: serve il sì di Mirko.

Tutti i nomi sotto sono quindi **da verificare**, non clienti verificati. Per uno (E2B) è verificato il contrario: lo
fa già in casa.

**Cosa vendiamo e a chi:** `fenvixd`, programma che libera la RAM delle sandbox degli agenti AI mentre aspettano, ad
aziende che fanno girare o ospitano quelle sandbox. La v1 lavora sui **container** (Docker o Kubernetes); per le microVM
il piano ha una prova su Kata dentro la v1 e il prodotto in v2 (`fenvixd-v1-piano.md`, riga O6, riga 47).

Per ogni nome ho controllato oggi, su fonti pubbliche: (1) se libera già la RAM in casa; (2) container o microVM;
(3) che cloud; (4) se è tra i clienti dichiarati di ScaleOps; (5) chi decide, se è pubblico. Pagine lette con uno
strumento che riassume. "Non trovato" vuol dire "non trovato in queste ricerche".

Clienti dichiarati di ScaleOps (pagina case study, letta oggi): Kingfisher, OutSystems, Rokt, Adobe, Armis, Island,
Roku, Vantor, Booksy, più una finanziaria Fortune 500 senza nome; nella pagina blog dei case study anche AccessFintech,
Orca Security, Dazz, Outbrain. **Nessuno dei nomi sotto è tra questi.** Clienti non dichiarati possono esserci
[non verificato].

**Limite della verifica "lo fanno già in casa?":** ho letto le pagine pubbliche (blog, documentazione, interviste)
e, dove si poteva, il codice pubblico (13/12 sera, clonato con git e cercato con grep: `memory.reclaim`,
`MADV_PAGEOUT`, `process_madvise`, balloon, free page reporting, `memory.swap`, swappiness, `cgroup.freeze`, CRIU):
- **Daytona**, ultima versione pubblica v0.190.0 (giugno 2026): nessuna di quelle parole nel codice del runner. Lo
  swap dei container è **spento** (`apps/runner/pkg/docker/resize.go`, riga 54: `MemorySwap = Memory // Disable
  swap`) e la pausa delle sandbox container non è supportata (`apps/runner/pkg/runner/v2/executor/sandbox.go`,
  riga 106). Quindi a giugno 2026 non liberavano la RAM delle sandbox ferme in quel codice. Dopo, il codice è privato.
- **Coder**: nessuna di quelle parole nel codice Go.
- **Beam**: il repository non si scarica da qui; non letto.
Quindi "non trovato" vuol dire "non dichiarato pubblicamente e non nel codice pubblico letto", non "non lo fanno oggi".

## Candidati da verificare (non clienti): solo container

| # | Azienda | Container o VM | Dove gira | Libera già la RAM in casa? | Perché potrebbe comprare [deduzione mia] | Chi decide (pubblico) |
|---|---|---|---|---|---|---|
| 1 | **Daytona** | **Container** Docker con Sysbox (intervista Latent Space, data senza anno) **e** VM: dal 10/7/2026 "every Daytona sandbox can now run as a true microVM", con pausa e fork. Quale sia la base oggi la documentazione non lo dice [non verificato] | **Server fisici** (bare metal, propri o in co-location) con uno scheduler loro, non Kubernetes | Non trovato nelle pagine; nel codice pubblico fino a giugno 2026 no (swap spento, sopra). Hanno la pausa con memoria solo per le sandbox VM; i container perdono la memoria quando si fermano. Cambiano la RAM al volo per evitare gli OOM (non è liberarla) | Sui container `fenvixd` funziona già; server propri, quindi ogni GB liberato è margine loro [deduzione mia]. ScaleOps probabilmente non ci arriva: il suo swap per agenti vuole EKS con Karpenter (blog ScaleOps, 26/11) e Daytona non usa Kubernetes [deduzione mia]. **Rischio: Daytona si sta spostando verso le microVM** | Ivan Burazin, CEO; il CTO è il cofondatore che ha scritto lo scheduler |
| 2 | **Upstash (Upstash Box)** | **Container** Docker | AWS | Non trovato. In pausa "releases its compute resources" e tiene file e ambiente; se tenga la RAM non è scritto | Non fa pagare la RAM ai clienti ("memoria gratis", `piattaforme.md` riga 86): la RAM delle box accese ma ferme la paga Upstash [deduzione mia]. Quanto sia grande dipende da quanto restano accese prima della pausa [non verificato] | Enes Akar, cofondatore |
| 3 | **Beam** | **Container** di base, microVM a scelta | Non dichiarato | Non trovato. Ha lo snapshot della memoria per creare sandbox nuove, non per liberarla | Container; esiste anche in versione open source da installare in casa (titolo del lancio YC: "open source Modal alternative"), quindi forse anche un canale [deduzione mia] | Eli Mernit e Luke Lombardi, fondatori (pagina YC) |
| 4 | **Coder** (canale, non cliente diretto) | Quello che sceglie il cliente: pod Kubernetes, Docker o VM (template Terraform) | Sui server del cliente (AWS, Azure, GCP o data center propri) | Spegne gli ambienti fermi dopo minuti ("stop idle workspaces"), non durante l'attesa del modello | Le grandi aziende ci fanno girare agenti di codice sui propri server. Vendere tramite Coder (integrazione) arriva a molti clienti con i pod Kubernetes | **Josh Epstein**, CEO; Ammar Bandukwala e Kyle Carberry, cofondatori (coder.com/about) |

**Da verificare (dati non sufficienti):**
- **kubernetes-sigs agent-sandbox** (standard di Kubernetes per le sandbox di agenti, con gVisor o Kata) e **Alibaba
  OpenSandbox**: potrebbero essere canali verso i team piattaforma. Con gVisor e Kata `fenvixd` oggi non funziona
  [non verificato quanto si usino con container normali].
- **Stripe**: gli agenti Minions fanno oltre mille PR a settimana in "devbox" pre-scaldate; la pagina non dice se sono
  container o VM. Se fossero container sui loro server, sarebbe il tipo di azienda giusta.

## Esclusi, con il perché

| Azienda | Perché no (per ora) | Fonte |
|---|---|---|
| E2B | MicroVM Firecracker, e libera già la RAM in casa (free page hinting, virtio-mem, oversubscription) | memo `concorrenti-microvm.md` |
| Render (Sandboxes, beta) | MicroVM Firecracker; snapshot e sospensione dopo 15 min | blog Render, 4/11/2026 |
| Tensorlake | MicroVM; snapshot su disco con ripresa pigra, mediana 47 MB toccati di 2 GB | blog Tensorlake, 14/4/2026 |
| Freestyle, DigitalOcean, Koyeb | VM o microVM (prodotto microVM in v2) | `piattaforme.md` (tipo di VM) |
| Northflank | MicroVM (Kata con Cloud Hypervisor, Firecracker) anche dentro il Kubernetes del cliente | blog Northflank, 22/4/2026 |
| Ona (ex Gitpod) | Ogni ambiente è una VM EC2 o Compute Engine intera | documentazione Ona |
| Ramp (agente Inspect) | Gira su Modal: la RAM la gestisce Modal | blog Modal |
| Lovable, Vercel/v0, Cursor, Bolt, Google, AWS, Modal, Blaxel | Motivi già scritti | `agenti-mercato.md`, sezione 5 |

## Se il prodotto fosse pronto oggi anche per le microVM: candidati da verificare (domanda di Mirko, 13/12 sera)

Mirko: "immaginati il prodotto già pronto oggi e noi andiamo a venderlo. A chi lo vendiamo? Voglio nomi e cognomi."
Con container **e** microVM la lista si allarga. Nomi delle persone: solo fondatori e capi pubblici, con la fonte.

| # | Azienda | Tipo | Chi decide (pubblico) | Nota |
|---|---|---|---|---|
| 1 | Daytona | container + microVM, server fisici propri o in co-location | **Ivan Burazin**, CEO | Sopra, primo in lista |
| 2 | Upstash (Box) | container, AWS | **Enes Akar**, cofondatore | Sopra |
| 3 | Beam | container + microVM | **Eli Mernit** e **Luke Lombardi**, fondatori | Sopra |
| 4 | Render (Sandboxes, beta) | microVM Firecracker | **Anurag Goel**, fondatore e CEO | In casa: dichiara solo la sospensione dopo 15 min di base (blog Render; minimo 300 s, `piattaforme.md`); altro non trovato |
| 5 | Tensorlake | microVM | **Diptanu Choudhury**, CEO e cofondatore | Snapshot con ripresa pigra; In casa: già risparmia memoria alla ripresa (tocca 47 MB su 2 GB); altro non trovato |
| 6 | Freestyle | VM (KVM); server propri secondo il titolo di un podcast [deduzione mia] | **Ben Swerdlow**, CEO (podcast Mastra: "runs his cloud from a house") | In casa: pausa con memoria a tempo; altro non trovato |
| 7 | Northflank | microVM (Kata, Firecracker), anche dentro il Kubernetes del cliente | **Will Stewart**, CEO; **Frederik Brix**, CTO | Vende anche ai team piattaforma delle aziende (BYOC): possibile canale [deduzione mia]. In casa: la pausa ferma i processi e non tiene la memoria (documentazione Northflank, "Configure and manage sandboxes"); liberare la RAM a sandbox accesa non trovato |
| 8 | Coder (canale) | pod, Docker o VM del cliente | **Josh Epstein**, CEO | Sopra |

Mancano ancora, da guardare: Morph Cloud (microVM, pausa con memoria), CodeSandbox, Namespace.
E2B resta fuori (lo fa già in casa: tabella degli esclusi). Restano fuori anche Google, AWS, Vercel, Modal, Blaxel
(`agenti-mercato.md`, sezione 5). DigitalOcean, Koyeb e Cloudflare **non** li ho esclusi con una fonte:
`agenti-mercato.md` mette DigitalOcean tra le piattaforme medie; per tutti e tre "lo costruiscono da sé" è una
[deduzione mia], quindi vanno nella coda "da guardare" con Morph, CodeSandbox e Namespace.
Per nessuna di queste aziende sappiamo se comprerebbe: si scopre solo parlandoci (serve il sì di Mirko per scrivere a
terzi).

## Cosa vuol dire

1. **Clienti verificati: zero.** I candidati da verificare per primi sono tre: Daytona, Upstash, Beam. Sono sui
   container, dove `fenvixd` funziona già, e non ho trovato che liberino la RAM in casa (per Daytona anche nel codice
   pubblico fino a giugno 2026). Più Coder come canale verso le aziende.
2. **Daytona è il candidato più forte, con un rischio.** Server propri e container: la RAM liberata è margine loro, e ScaleOps oggi
   lì probabilmente non arriva [deduzione mia]. Ma da luglio 2026 spinge le sandbox microVM: se diventano la base, la
   loro parte container si restringe [non verificato quanto].
3. **Cosa non sappiamo di nessuno:** se comprerebbero da fuori, e quanta RAM ferma hanno. Questo si scopre solo
   parlando con loro, ed è un passo che esce dal progetto: serve il sì di Mirko.
4. La maggior parte delle piattaforme di sandbox è su microVM: se i primi tre non bastano, le microVM tornano una
   decisione da prendere (memo `concorrenti-microvm.md`).

## Fonti

- Daytona: https://www.daytona.io/dotfiles/vms-pause-and-fork (microVM, 10/7/2026); https://www.daytona.io/docs/en/isolation.md; https://www.latent.space/p/daytona (bare metal, scheduler proprio, Docker + Sysbox, CEO); https://www.zenml.io/blog/choosing-a-sandbox-runtime-for-long-lived-coding-agents (pausa solo per le VM)
- Upstash Box: https://upstash.com/docs/box/overall/how-it-works.md (Docker, AWS); prezzi in `piattaforme.md`, riga 86; Enes Akar: https://yespress.io/enes-akar
- Beam: https://beam.cloud/sandbox; https://www.ycombinator.com/launches/OuS-beam-open-source-modal-alternative
- Coder: https://coder.com/docs/about/architecture; https://coder.com/use-cases/compute-optimization
- Stripe: https://stripe.dev/blog/minions-stripes-one-shot-end-to-end-coding-agents
- Render: https://render.com/blog/introducing-render-sandboxes.md
- Tensorlake: https://tensorlake.ai/blog/5-million-sandboxes-one-api
- Northflank: https://northflank.com/blog/sandboxes-on-kubernetes
- Ona: https://ona.com/docs/ona/runners/overview.md
- Ramp: https://modal.com/blog/how-ramp-built-a-full-context-background-coding-agent-on-modal
- Persone: Daytona https://www.latent.space/p/daytona; Upstash https://yespress.io/enes-akar; Beam https://www.ycombinator.com/companies/beam; Render https://www.heavybit.com/library/podcasts/the-kubelist-podcast/ep-53-render-and-the-new-cloud-stack-with-anurag-goel; Tensorlake https://tensorlake.ai/people/diptanu-choudhury; Freestyle https://mastra.ai/podcasts/freestyles-ceo-runs-his-cloud-from-a-house-ben-swerdlow-on-agent-vms (titolo); Northflank https://northflank.com/about/team; E2B https://yespress.io/vasek-mlejnsky.md
- Clienti ScaleOps: https://scaleops.com/case-study e https://scaleops.com/blog/resource_type/case-studies; swap per agenti solo EKS con Karpenter: https://scaleops.com/blog/agentic-workload-optimization-autonomous-orchestration-for-bursts-failures-and-idle-time/

## Revisione

- **Skill gstack:** `plan-ceo-review`, HOLD SCOPE, solo strategia. Corretto da me: Daytona su server "propri o in
  co-location", non solo propri (l'intervista dice così).
- **Revisore esterno** (altra istanza di Claude tipo Plan; Codex non è installato; solo il file e la domanda; finito
  entro i 5 minuti): `VERDICT: FINDINGS`, 8 punti. Ha confermato Daytona (bare metal, scheduler proprio, Docker +
  Sysbox, CEO), Upstash (Docker, AWS), Beam (container, microVM a scelta) e i 9 clienti di ScaleOps. Esito,
  ricontrollato:
  1. (alto) Accettato: Daytona dal 10/7/2026 offre sandbox microVM (ricontrollato sul suo blog). Il blog però dice
     "can now run", non che i container siano spariti; la documentazione elenca ancora la classe Container. Daytona
     resta prima, con il rischio scritto.
  2. Accettato: "non trovato" vale solo per le pagine pubbliche. La ricerca su GitHub via API da qui raggiunge solo i
     nostri repository; il clone con git dei repository pubblici invece funziona (scoperto al 3° giro).
  3. Accettato: aggiunta la seconda pagina dei case study (AccessFintech, Orca Security, Dazz, Outbrain).
  4. Accettato: deduzioni etichettate; Upstash ridimensionato (in pausa rilascia le risorse).
  5. Accettato in parte: agent-sandbox e OpenSandbox aggiunti tra i da verificare.
  6-8. Chi decide per Coder non cercato. Stripe resta da verificare.
- **Revisore esterno, 2° giro** (sulla sezione microVM, nuova istanza): `VERDICT: FINDINGS`. Confermati 4 su 4 i nomi
  delle persone (Northflank, Beam, Tensorlake, E2B). Accettati: mancava il controllo "in casa" per Render,
  Tensorlake, Freestyle, Northflank (aggiunto: "non trovato" o "non cercato"); Beam incoerente; Daytona di nuovo
  "server propri"; Freestyle e Northflank senza etichetta; Morph, CodeSandbox, Namespace mancanti. Corretti.
- Dopo il criterio di Mirko ("verificate al 101%"): risultato 0, scritto in testa al memo.
- **Giro finale, 3° giro** (13/12 sera, nuova istanza, regola di Mirko: si ripassa finché CLEAN): `VERDICT: FINDINGS`,
  6 punti, ognuno ricontrollato da me:
  1. (alto) Con "0 verificate" in testa, il memo chiamava ancora tre aziende "i nomi veri" e le tabelle "buon
     cliente". Corretto: "candidati da verificare".
  2. (alto) Il motivo "il codice non si può leggere" era in parte falso: il codice pubblico si scarica (il revisore
     l'ha provato su Daytona). Fatto: letto il codice pubblico di Daytona e Coder (risultato sopra); Beam non si
     scarica da qui (provato: GitHub chiede le credenziali).
  3. (medio) Chi decide per Coder e "in casa" per Northflank erano "non cercato". Cercati e scritti (coder.com/about;
     documentazione Northflank).
  4. (medio) DigitalOcean e Cloudflare esclusi citando `agenti-mercato.md`, che invece mette DigitalOcean tra le
     piattaforme medie. Corretto: non più esclusi, in coda "da guardare".
  5. (basso) `fenvixd-v1-piano.md` riga 43 era sbagliata (è O2); le microVM sono nella riga O6 (prova dentro la v1,
     prodotto in v2). Corretto.
  6. (basso) E2B, escluso, era ancora nella tabella microVM. Tolto.
- **Giro finale, 4° giro** (nuova istanza, regola di Mirko: solo errori seri e provati): `VERDICT: CLEAN`. Ha
  ricontrollato con la prova il codice di Daytona v0.190.0 (riga 54 di `resize.go`, riga 106 di `sandbox.go`, grep
  vuoto), il codice di Coder, l'avviso "private codebase" di Daytona, i nomi di Coder e le righe del piano.
- **Giro di conferma** dopo l'unione con le modifiche di un'altra sessione e le righe riallineate (nuova istanza, sui 3 memo insieme, solo errori seri e provati): `VERDICT: CLEAN` per tutti e tre. **Fine: giro pulito.**
