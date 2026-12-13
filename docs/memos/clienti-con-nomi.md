# A chi vendiamo: nomi, controllati uno per uno (13/12/2026)

## Cosa ha verificato / cosa NON ha verificato

**Verificato:**
- Per ogni nome, sulle pagine pubbliche lette il 13/12: se dichiara di liberare già la RAM, container o microVM, che cloud, se è tra i clienti dichiarati di ScaleOps; chi decide per tutti tranne Coder (non cercato) e Beam (solo i fondatori dalla pagina YC).
- L'elenco dei clienti dichiarati di ScaleOps (pagina case study).
- Le deduzioni della tabella sono segnate [deduzione mia] cella per cella: non sono fatti verificati.

**NON verificato (o non trattato):**
- **Se lo fanno già in casa davvero:** "non trovato" vuol dire "non dichiarato pubblicamente"; il loro codice non è stato letto.
- Se pagherebbero: nessuno è stato contattato.
- Clienti di ScaleOps non dichiarati; chi decide per Beam e Coder; la base attuale di Daytona (container o microVM).
- Pagine lette con uno strumento che riassume: le citazioni sono quelle del riassunto.

Domanda di Mirko del 13/12: "quando andiamo a vendere, a chi vendiamo? Noi non abbiamo un nome ancora." E: "abbiamo
già cercato che questi non ce l'hanno già fatto in casa?" (risposta data: no, solo per E2B).

## Criterio di Mirko e risultato (13/12 sera)

Mirko: "queste aziende devono essere verificate 101%, che non abbiano il prodotto già fatto in casa. Se non è
verificato mi dici non è verificato... Non portarmi aziende che non sono verificate."

**Risultato: 0 aziende verificate.** Per nessuna posso dimostrare che **non** abbia già una soluzione in casa:
- dalle pagine pubbliche si vede solo quello che un'azienda dichiara; "non dichiarato" non vuol dire "non fatto";
- il loro codice di produzione non è pubblico (e la ricerca su GitHub da qui raggiunge solo i nostri repository);
- l'unico modo per saperlo al 101% è chiederlo a loro, cioè scrivere a terzi: serve il sì di Mirko.

Tutti i nomi sotto sono quindi **da verificare**, non clienti verificati. Per uno (E2B) è verificato il contrario: lo
fa già in casa.

**Cosa vendiamo e a chi:** `fenvixd`, programma che libera la RAM delle sandbox degli agenti AI mentre aspettano, ad
aziende che fanno girare o ospitano quelle sandbox. La v1 lavora sui **container** (Docker o Kubernetes); le microVM
sono fuori dalla v1 (`fenvixd-v1-piano.md`, riga 43).

Per ogni nome ho controllato oggi, su fonti pubbliche: (1) se libera già la RAM in casa; (2) container o microVM;
(3) che cloud; (4) se è tra i clienti dichiarati di ScaleOps; (5) chi decide, se è pubblico. Pagine lette con uno
strumento che riassume. "Non trovato" vuol dire "non trovato in queste ricerche".

Clienti dichiarati di ScaleOps (pagina case study, letta oggi): Kingfisher, OutSystems, Rokt, Adobe, Armis, Island,
Roku, Vantor, Booksy, più una finanziaria Fortune 500 senza nome; nella pagina blog dei case study anche AccessFintech,
Orca Security, Dazz, Outbrain. **Nessuno dei nomi sotto è tra questi.** Clienti non dichiarati possono esserci
[non verificato].

**Limite della verifica "lo fanno già in casa?":** ho letto le pagine pubbliche (blog, documentazione, interviste).
Non ho letto il loro codice: la ricerca su GitHub da qui non raggiunge i repository di altri. Quindi "non trovato"
vuol dire "non dichiarato pubblicamente", non "non lo fanno".

## La lista, in ordine di quanto sono un buon primo cliente

| # | Azienda | Container o VM | Dove gira | Libera già la RAM in casa? | Perché è un buon cliente | Chi decide (pubblico) |
|---|---|---|---|---|---|---|
| 1 | **Daytona** | **Container** Docker con Sysbox (intervista Latent Space, data senza anno) **e** VM: dal 10/7/2026 "every Daytona sandbox can now run as a true microVM", con pausa e fork. Quale sia la base oggi la documentazione non lo dice [non verificato] | **Server fisici** (bare metal, propri o in co-location) con uno scheduler loro, non Kubernetes | Non trovato. Hanno la pausa con memoria solo per le sandbox VM; i container perdono la memoria quando si fermano. Cambiano la RAM al volo per evitare gli OOM (non è liberarla) | Sui container `fenvixd` funziona già; server propri, quindi ogni GB liberato è margine loro [deduzione mia]. ScaleOps probabilmente non ci arriva: il suo swap per agenti vuole EKS con Karpenter (blog ScaleOps, 26/11) e Daytona non usa Kubernetes [deduzione mia]. **Rischio: Daytona si sta spostando verso le microVM** | Ivan Burazin, CEO; il CTO è il cofondatore che ha scritto lo scheduler |
| 2 | **Upstash (Upstash Box)** | **Container** Docker | AWS | Non trovato. In pausa "releases its compute resources" e tiene file e ambiente; se tenga la RAM non è scritto | Non fa pagare la RAM ai clienti ("memoria gratis", `piattaforme.md` riga 86): la RAM delle box accese ma ferme la paga Upstash [deduzione mia]. Quanto sia grande dipende da quanto restano accese prima della pausa [non verificato] | Enes Akar, cofondatore |
| 3 | **Beam** | **Container** di base, microVM a scelta | Non dichiarato | Non trovato. Ha lo snapshot della memoria per creare sandbox nuove, non per liberarla | Container; esiste anche in versione open source da installare in casa (titolo del lancio YC: "open source Modal alternative"), quindi forse anche un canale [deduzione mia] | Eli Mernit e Luke Lombardi, fondatori (pagina YC) |
| 4 | **Coder** (canale, non cliente diretto) | Quello che sceglie il cliente: pod Kubernetes, Docker o VM (template Terraform) | Sui server del cliente (AWS, Azure, GCP o data center propri) | Spegne gli ambienti fermi dopo minuti ("stop idle workspaces"), non durante l'attesa del modello | Le grandi aziende ci fanno girare agenti di codice sui propri server. Vendere tramite Coder (integrazione) arriva a molti clienti con i pod Kubernetes | Non cercato |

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
| Freestyle, DigitalOcean, Koyeb | VM o microVM (fuori dalla v1); DigitalOcean e Koyeb (Mistral) sono cloud che costruiscono da soli | `piattaforme.md` |
| Northflank | MicroVM (Kata con Cloud Hypervisor, Firecracker) anche dentro il Kubernetes del cliente | blog Northflank, 22/4/2026 |
| Ona (ex Gitpod) | Ogni ambiente è una VM EC2 o Compute Engine intera | documentazione Ona |
| Ramp (agente Inspect) | Gira su Modal: la RAM la gestisce Modal | blog Modal |
| Lovable, Vercel/v0, Cursor, Bolt, Google, AWS, Modal, Blaxel | Motivi già scritti | `agenti-mercato.md`, sezione 5 |

## Se il prodotto fosse pronto oggi anche per le microVM (domanda di Mirko, 13/12 sera)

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
| 7 | Northflank | microVM (Kata, Firecracker), anche dentro il Kubernetes del cliente | **Will Stewart**, CEO; **Frederik Brix**, CTO | Vende anche ai team piattaforma delle aziende (BYOC): possibile canale [deduzione mia]. In casa: non cercato |
| 8 | Coder (canale) | pod, Docker o VM del cliente | non cercato | Sopra |
| — | E2B | microVM | **Vasek Mlejnsky**, CEO; **Tomas Valenta**, cofondatore | **Ultimo**: libera già la RAM in casa (free page hinting, virtio-mem, oversubscription). Venderci vuol dire battere il loro lavoro [deduzione mia] |

Mancano ancora, da guardare: Morph Cloud (microVM, pausa con memoria), CodeSandbox, Namespace.
Restano fuori anche con le microVM: Google, AWS, Vercel, Modal, Blaxel (Baseten), Cloudflare, DigitalOcean, Koyeb
(Mistral), perché sono grandi cloud o lo costruiscono da sé (`agenti-mercato.md`, sezione 5; `concorrenti-microvm.md`).
Per nessuna di queste aziende sappiamo se comprerebbe: si scopre solo parlandoci (serve il sì di Mirko per scrivere a
terzi).

## Cosa vuol dire

1. **I nomi veri, oggi, sono tre: Daytona, Upstash, Beam.** Sono sui container, dove `fenvixd` funziona già, e non ho
   trovato che liberino la RAM in casa. Più Coder come canale verso le aziende.
2. **Daytona è il primo, con un rischio.** Server propri e container: la RAM liberata è margine loro, e ScaleOps oggi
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
  2. Accettato: "non trovato" vale solo per le pagine pubbliche. Ho provato la ricerca nel codice su GitHub: da qui
     raggiunge solo i nostri repository, quindi non vale. Scritto.
  3. Accettato: aggiunta la seconda pagina dei case study (AccessFintech, Orca Security, Dazz, Outbrain).
  4. Accettato: deduzioni etichettate; Upstash ridimensionato (in pausa rilascia le risorse).
  5. Accettato in parte: agent-sandbox e OpenSandbox aggiunti tra i da verificare.
  6-8. Chi decide per Coder non cercato. Stripe resta da verificare.
- **Revisore esterno, 2° giro** (sulla sezione microVM, nuova istanza): `VERDICT: FINDINGS`. Confermati 4 su 4 i nomi
  delle persone (Northflank, Beam, Tensorlake, E2B). Accettati: mancava il controllo "in casa" per Render,
  Tensorlake, Freestyle, Northflank (aggiunto: "non trovato" o "non cercato"); Beam incoerente; Daytona di nuovo
  "server propri"; Freestyle e Northflank senza etichetta; Morph, CodeSandbox, Namespace mancanti. Corretti.
- Dopo il criterio di Mirko ("verificate al 101%"): risultato 0, scritto in testa al memo.
- Le correzioni del 2° giro non sono state rilette da un terzo revisore.
