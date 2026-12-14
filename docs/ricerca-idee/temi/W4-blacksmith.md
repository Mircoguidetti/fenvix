# W4 — Blacksmith (runner GitHub Actions più veloci): copia e angoli serviti male

Ricerca del 14/12/2026, giro W. Metodo: `istruzioni-giroW.md` + `istruzioni-ricercatori.md` (pagine intere con
`strumenti/prendi.py`, lette tutte a blocchi; niente WebFetch). WebSearch usate: 9 su 40.
Calcoli: `calcoli/W4_calcoli.py` → `W4_calcoli.out`; rifatti in `calcoli/W4_calcoli.awk` → `W4_calcoli_awk.out`
(stessi risultati; l'awk passa dal costo per vCPU-minuto invece che per slot).

**Cosa vendiamo e a chi (riga obbligatoria prima dei numeri):** minuti di runner CI gestiti, su macchine noleggiate
(es. Hetzner), a team software che oggi pagano minuti CI a GitHub, GitLab, Bitbucket, Blacksmith o simili.
Ogni numero fuori da questa riga non è contato.

## ID letti per intero (51)

W4001 sacra-blacksmith, W4002 blacksmith-home, W4003 blacksmith-pricing, W4004 blacksmith-docs (quickstart),
W4005 blacksmith-llms (indice docs), W4006 bs-instance-types, W4007 bs-gh-enterprise, W4008 bs-subprocessors,
W4009 bs-security, W4010 bs-testbox, W4011 bs-concurrency, W4012 fortune-seriesC, W4013 siliconangle-seriesC,
W4016 tc-gv-2025, W4017 bs-economics, W4018 bs-selfhosting, W4019 bs-blog (indice), W4020 bs-seriesC-blog,
W4021 bs-actions-pricing, W4022 gh-actions-billing, W4023 bs-seriesB-blog, W4024 bs-10m-jobs,
W4025 gh-changelog-pricing, W4026 depot-pricing, W4027 namespace-pricing, W4028 ubicloud-pricing,
W4029 runson-pricing, W4030 warpbuild-pricing, W4031 cirun-pricing, W4032 buildjet-pricing, W4033 gitlab-pricing,
W4034 gitlab-cost-factors, W4035 bitbucket-pricing, W4036 circleci-pricing, W4037 buildkite-pricing,
W4038 gitlab-hosted-linux, W4040 bitbucket-next-chapter, W4042 hetzner-ax, W4043 sacra-depot, W4044 depot-seriesA,
W4045 devto-gitlab-rented (articolo di RocketRunner), W4046 stackhero-gitlab, W4047 gitlab-hosted-direction
(l'indirizzo porta a "What's new" di GitLab: letta, utile solo per il "job router" di GitLab 19.6),
W4049 gitlab-dedicated-runners, W4050 gh-dr-features, W4051 bs-search-billing (ricerca nei docs Blacksmith),
W4052 hetzner-gpu, W4053 ecb-eurusd (cambio BCE, XML grezzo in coda), W4055 gitlab-fy26-pr, W4057 warpbuild-region,
W4058 ubicloud-gh-quickstart.

Riusate da giri precedenti: nessuna come fatto chiave (H047/H048 in `temi/H1` sono vecchie copie di home e prezzi
Blacksmith; sostituite da W4002/W4003 scaricate oggi).

**Bloccate (7):** W4014 techfundingnews (403), W4015 hpcwire Series B (403), W4039 community Atlassian (solo
titolo, testo vuoto), W4048 Product Hunt RunMyJob (403), W4054 SEC 8-K GitLab (403), W4056 Scaleway Mac mini
prezzi (403), W4059 GitHub repo Ubicloud (403). Scaricate e cancellate senza leggerle (non usate): The Register
sul ritiro della tassa GitHub, Atlassian usage-based pricing, resources.github.com (403).

---

## 1. Ricavi dimostrati di Blacksmith

| Dato | Valore | Chi lo dice | Fonte |
|---|---|---|---|
| ARR feb 2025 | 1 M$ | CEO a TechCrunch | W4016 r.78 (anche Sacra W4001 r.84) |
| ARR set 2025 | 3,5 M$, >700 clienti | CEO a TechCrunch | W4016 r.78 (Sacra arrotonda a "about $4M", W4001 r.84) |
| ARR luglio 2026 | **50 M$** | **stima di Sacra**, non dell'azienda | W4001 r.80 ("Sacra estimates that...") |
| ARR ott 2026 | "tens of millions", cresciuto 17x da gennaio | CEO (Fortune, SiliconANGLE, blog) | W4012 r.54, W4013, W4020 r.48 |
| Clienti >1 M$/anno | "largest customers spend more than $1 million a year" | azienda | W4012 r.54; Sacra dice agosto 2026 (W4001 r.88) |
| Clienti | >10.000 aziende (ott), ~5.000 ad agosto; la home oggi dice 12.000+ | azienda | W4020 r.50, W4012 r.54, W4002 |
| Job settimanali | da 5 M (gennaio) a >90 M (ott); la home oggi dice 120M+ | azienda | W4020 r.48, W4002 |
| Soldi raccolti | 125 M$ (Fortune: 124,5 M$); Series C 66 M$ guidata da Sequoia, valutazione 1 G$; Series B 45 M$ a 550 M$ (Peak XV, raccolta a marzo 2026, annunciata ad agosto) | azienda + giornali | W4020 r.43, W4012 r.51, W4023 |

**Esito della premessa 1:** passa. Ricavi **dichiarati dall'azienda**: "decine di milioni" di ARR a ottobre 2026
e clienti oltre 1 M$/anno. Il numero preciso **50 M$ è una stima di Sacra**, non un dato dell'azienda.
Controllo di coerenza (`W4_calcoli.out` §1): se l'ARR di gennaio 2026 era almeno quello di settembre 2025
(3,5 M$), il 17x dà **almeno 59,5 M$ a ottobre** (119 M$ se a fine 2025 avevano raggiunto l'obiettivo di 7 M$, che
era solo un obiettivo). I 50 M$ di Sacra a luglio sono coerenti. Ricavo medio implicito: 1,1–2,5 centesimi per
job. Il punto debole del calcolo: il valore di gennaio 2026 non è pubblicato.

Correzioni al riassunto ricevuto: (a) "1 M$ a febbraio 2025" è confermato (TechCrunch). (b) "Oltre 10.000 aziende"
è confermato per ottobre; oggi la home dice 12.000+. (c) "Job da 5 a 90 milioni trainati dagli agenti di coding":
i numeri sono dell'azienda; il legame con gli agenti è una spiegazione dell'azienda (Opus 4.5 a dicembre 2025,
Fable 5 a luglio +40% in un giorno: W4023, W4012), non un dato separato.

## 2. Cosa fa e a chi lo vende (dalle sue pagine)

- Runner per **GitHub Actions** e solo per GitHub ("Blacksmith is limited to GitHub organizations", W4004 r.104;
  l'indice docs W4005 non ha GitLab né Bitbucket). Supporta anche GHES e GHE.com (W4007).
- Cambi una riga (`runs-on`), il job gira in microVM Firecracker su CPU "gaming" bare metal da 32 vCPU, con cache
  (dipendenze, layer Docker, git) nello stesso data center (W4006, W4009 r.89).
- Prezzi (W4003, W4051): Linux x64 0,004 $/min per 2 vCPU (lineare, 32 vCPU = 0,064), ARM 0,0025, Windows 0,008,
  macOS M4 6 vCPU 0,08; "flex" -40% per job che possono aspettare 24 h; 3.000 minuti gratis al mese.
- Regioni: us-east (Ashburn), us-west (Phoenix), eu-west (Amsterdam), eu-central (Frankfurt) (W4006 r.32).
- Macchine: **noleggiate** all'inizio ("we lease these machines", W4017 r.62); oggi tra i fornitori di data center
  ci sono Hetzner (UE), PhoenixNAP, Latitude, Rackspace, MacStadium/MacWeb (Mac, solo USA) (W4008 r.43–48).
  Fortune: "buys its own machines, tens of thousands" (W4012 r.56). Quindi è partito con macchine in affitto: lo
  stesso vincolo che avremmo noi.
- Margini dichiarati: 10% di uso → ~35% margine lordo; 20% → ~70%; 35% → 85%+ (W4017 r.73–75).
- Prodotti per gli agenti già presenti: Testbox (sandbox CI per agenti di coding, W4010), [code]smith e Proof a
  0,002 $/vCPU-min (W4051), concorrenza illimitata (W4011).
- Clienti obiettivo nel 2025: "teams of 500 engineers or more" (W4016 r.86).

## 3. Concorrenti con prezzi pubblici (Linux x64, $/min) — `W4_calcoli.out` §2

| Prodotto | 2 vCPU | 8 vCPU | 32 vCPU | Note | Fonte |
|---|---|---|---|---|---|
| GitHub hosted | 0,006 | 0,022 | 0,082 | prezzi tagliati fino a -39% dal 1/1/2026 | W4022, W4025 |
| Blacksmith | 0,004 | 0,016 | 0,064 | solo GitHub | W4003, W4051 |
| **GitLab.com hosted** | **0,010** | **0,030** | **0,120** | 10 $/1.000 min × fattore (1/3/12); solo USA (GCP us-east) | W4033 r.428, W4034, W4038 r.77–80 |
| Bitbucket Pipelines | 10 $/1.000 min extra | – | – | runner self-hosted: 100 gratis, "premium" a 15 $ per build concorrente/mese | W4035, W4040 r.136–140 |
| CircleCI | 0,006 (Linux Medium 10 crediti) | – | – | 15 $/25.000 crediti; supporta GitHub, GitLab, Bitbucket | W4036 |
| Buildkite hosted | 0,008 | 0,032 (8 vCPU) | – | 0,004 $/vCPU-min + 30 $/utente/mese | W4037 |
| Depot | 0,006 | – | – | piani 20/200 $/mese; "Deploy in your AWS account" solo Business; GPU solo Business; solo repo GitHub/Entire/Origin | W4026 r.257, 510 |
| Namespace | 0,004–0,006 (2vCPU/8GB) | 0,016–0,024 | 0,064–0,096 | hardware proprio; macOS su M5 Max/M4 Pro | W4027 |
| Ubicloud | 0,00125 | 0,005 | 0,01875 (30 vCPU) | su Hetzner in Germania; codice AGPL | W4028 r.119, 133; W4058 r.157 |
| WarpBuild | 0,004 | 0,016 | 0,064 | BYOC 0,002 $/min; **data residency +250 $/mese**; residency esclude macOS | W4030, W4057 |
| RunsOn | costo AWS (0,0009 spot) | – | – | licenza fissa 300–3.600 €/anno, nel tuo AWS; "bootstrapped" | W4029 r.50, 72, 1301 |
| BuildJet | 0,004 | 0,016 | 0,048 | limite 64 vCPU concorrenti, +300 $/mese per 100 vCPU | W4032 |
| Cirun | – | – | – | 29–79 $/mese, runner nel tuo cloud | W4031 |

**Ricavi provati dei concorrenti:** nessuno trovato. Depot: solo soldi raccolti (14,1 M$; Sacra senza ricavi,
W4043). GitLab: >1 miliardo $ di ARR (W4055 r.98) ma è licenze per utente, non minuti CI. RunsOn, Namespace,
WarpBuild, Ubicloud: nessun ricavo pubblico letto.

**Cambi di prezzo 2026:** GitHub aveva annunciato 0,002 $/min sui runner self-hosted dal 1/3/2026, poi lo ha
**rinviato** ("We're postponing...", W4025 r.33); il taglio dei prezzi hosted è partito il 1/1/2026. Bitbucket ha
annunciato prezzi per i runner self-hosted (dic 2025) e poi ha tenuto un livello gratis fino a 100 runner, con
"premium" a pagamento (W4040). Il blog di Blacksmith del 16/12/2025 parla della tassa come certa (W4021): oggi
la pagina GitHub dice che è rinviata.

---

## 4. Angoli

### Angolo A — Team su GitLab (GitLab.com o GitLab self-managed), in particolare in Europa

1. **Prova che Blacksmith lo serve male:** non lo serve. Solo organizzazioni GitHub (W4004 r.104; W4005).
2. **Chi lo serve oggi e a che prezzo:**
   - GitLab stesso: runner hosted a 10 $/1.000 minuti × fattore; 2 vCPU = 0,010 $/min, **2,5 volte Blacksmith**
     e 1,7 volte GitHub; 32 vCPU 0,12 $/min contro 0,082 di GitHub (W4033, W4034; `W4_calcoli.out` §2). Le VM girano
     solo negli USA (us-east1/4/5, W4038 r.80) e GitLab.com è ospitato negli USA (W4033 r.596).
   - GitLab Dedicated ha runner hosted gestiti (single-tenant, regione a scelta), ma solo per i clienti
     Dedicated, con prezzo non pubblico (W4049).
   - Piccoli fornitori di runner dedicati affittati a ore, non multi-tenant: RocketRunner 0,018 $/ora per 2 vCPU
     (W4045 r.88; è il blog del venditore), Stackhero a prezzo fisso, azienda europea (W4046).
   - Piattaforme CI intere che supportano GitLab: CircleCI (W4036), Buildkite (W4037). Per usarle bisogna
     cambiare sistema di CI, non solo l'etichetta del runner.
   - Non ho trovato un "Blacksmith per GitLab" (microVM effimere multi-tenant, cache nello stesso data center,
     cambio di una riga `tags:`). Ho fatto 2 ricerche mirate. Questo **non prova** che non esista.
3. **Disponibilità a pagare:** chi usa i runner hosted di GitLab paga già il listino pubblico 10 $/1.000 minuti.
   Esempio (ipotesi dichiarata, non un mercato): 100.000 minuti al mese su runner large = 3.000 $/mese; su
   2xlarge = 12.000 $/mese (`W4_calcoli.out` §5). **Non ho trovato quanti minuti hosted GitLab vende in tutto**: la
   relazione dell'8-K SEC era bloccata (W4054) e il comunicato non lo dice (W4055).
4. **Il motivo per essere scelti (non il prezzo):** lo stesso modo di Blacksmith, ma dove Blacksmith non arriva.
   Cache delle dipendenze e dei layer Docker accanto alla macchina, CPU ad alto single-core, macchine in Europa
   vicino a chi usa GitLab self-managed in Europa. Cambio di una riga (`tags:`) invece di cambiare piattaforma
   come richiede CircleCI o Buildkite.
   Perché Blacksmith non lo fa: tutto il suo sistema si appoggia all'API dei runner di GitHub (registrazione JIT
   per organizzazione, W4009; "the scheduler places demand, not jobs... an oddity of the GitHub API", W4024).
   Per GitLab dovrebbe rifare quella parte. È una deduzione, ma i documenti non mostrano piani per GitLab.
5. **Cosa lo chiude:** (a) Blacksmith annuncia il supporto a GitLab: non c'è oggi nelle pagine lette. (b) GitLab
   porta runner veloci con cache e regione UE su GitLab.com. Oggi offre runner gestiti per regione solo su
   Dedicated (W4049). Il nuovo "job router" (GitLab 19.6, W4047) facilita i runner esterni, quindi aiuta anche noi.
   (c) La spesa reale dei clienti GitLab sui runner hosted potrebbe essere piccola, perché molti usano già runner
   propri, che GitLab non fa pagare (W4033: "Execution on your own runners will not use your compute minutes").
   **Questo è il rischio principale e non l'ho verificato.**

### Angolo B — Chi vuole tutto in Europa (dati, fornitori, azienda)

1. **Prova che Blacksmith lo serve a metà:** le macchine ci sono in UE (Amsterdam, Frankfurt, W4006 r.32), ma:
   il piano di controllo è su AWS (W4009 r.81), con chiavi AWS KMS (W4009 r.134), e la regione non è indicata.
   Per "All services" usa sub-responsabili USA: Sentry, Axiom, PostHog, WorkOS, Pylon, Slack (W4008 r.31–42).
   I Mac stanno solo negli USA (MacStadium, MacWeb: W4008 r.47–48). È un'azienda USA.
   La regione eu-central è stata la prima (W4017 r.87), quindi l'Europa la conosce già.
2. **Chi lo serve:** WarpBuild, "data residency" a +250 $/mese sul piano enterprise, macOS escluso (W4030 r.162,
   W4057). Ubicloud: runner in Germania su Hetzner (W4028 r.133). Stackhero: azienda europea, ma solo GitLab
   dedicato (W4046). GitHub GHE.com con residenza UE: i runner macOS **non sono disponibili** (W4050 r.217).
3. **Disponibilità a pagare:** il listino WarpBuild prova che si vende un sovrapprezzo di 250 $/mese per la
   residenza dei dati. Non ho trovato una spesa dichiarata da clienti.
4. **Il motivo per essere scelti:** un fornitore europeo con fornitori e sub-responsabili solo UE e controllo solo
   in UE, compresi i Mac in UE (oggi scoperti sia da GitHub GHE.com sia dalla residenza WarpBuild). Non è uno
   sconto.
5. **Cosa lo chiude:** Blacksmith ha già metà della strada fatta (regioni UE, Hetzner). Può togliere il motivo
   aggiungendo un'opzione "EU-only". Inoltre per i Mac in UE servono Mac in affitto in UE: il prezzo di Scaleway era
   bloccato (W4056), quindi **il margine sui Mac in UE non l'ho verificato**.

### Angolo C — Macchine nel proprio cloud o nei propri server (BYOC, on-premise, air-gapped)

1. **Blacksmith:** nessuna offerta BYOC nelle pagine lette. Tutto gira "on our hardware" (W4009 r.89) e il
   prezzo enterprise non lo cita (W4003).
2. **Chi lo serve:** RunsOn (licenza 300–3.600 €/anno, W4029), WarpBuild BYOC 0,002 $/min (W4030), Depot
   Business (W4026 r.510), Ubicloud open source AGPL (W4058), Cirun 29–79 $/mese (W4031), ARC gratis (citato in
   W4018). Bitbucket e CircleCI non fanno pagare i minuti sui runner propri (W4040, W4036).
3. **Disponibilità a pagare:** bassa e provata bassa. La licenza RunsOn parte da 300 €/anno; GitHub ha
   **rinviato** la tassa da 0,002 $/min sui runner propri dopo le proteste (W4025 r.33).
4. **Motivo per essere scelti:** non trovato. Il mercato è affollato e i prezzi sono quasi zero.
5. **Esito:** debole. Air-gapped: non ho trovato prezzi pubblici, quindi non lo valuto.

### Angolo D — Hardware particolare (GPU, ARM, macOS, Windows, Android)

- **GPU:** Blacksmith non ha runner GPU (nessuna GPU nei tipi di istanza, W4006). Chi li ha: GitHub Linux 4-core
  GPU a 0,052 $/min (W4022 r.251–253), CircleCI GPU solo sul piano Scale (W4036), Depot "GPU enabled builds" solo
  Business (W4026), RunsOn GPU nel tuo AWS (W4029). Margine con Hetzner GEX45 (RTX PRO 4000, 24 GB, 214 €/mese,
  W4052): al listino GitHub il pareggio è al **10,7% di uso** (`W4_calcoli.out` §4). Motivo per essere scelti: i
  pesi dei modelli (GB) tenuti in cache accanto alla GPU, cioè il trucco di Blacksmith applicato ai test di ML.
  Disponibilità a pagare: c'è il listino GitHub, ma **non ho trovato quanto si spende in CI su GPU**.
- **ARM, Windows, Android:** Blacksmith li serve (ARM 0,0025 $/min; Windows in beta senza container Linux; KVM e
  virtualizzazione annidata su x64 per gli emulatori: W4006, W4051). Angolo debole.
- **macOS:** Blacksmith lo serve con M4 a 0,08 $/min, ma solo negli USA (vedi angolo B).

### Angolo E — Carichi degli agenti di coding (molti job piccoli)

Blacksmith lo serve bene: Testbox per agenti (W4010), concorrenza illimitata e picchi di 15.000 vCPU in un minuto
(W4011), flex -40%, sandbox a 0,002 $/vCPU-min (W4051). Depot e Namespace fanno lo stesso (W4026, W4027).
GitHub arrotonda ogni job al minuto intero (W4022); Depot fattura al secondo (W4043). La granularità di Blacksmith
non è scritta nelle pagine lette ("billable minutes", W4051): **non verificato**. Esito: angolo debole, perché il
prodotto da milioni ci sta già investendo.

---

## 5. Margine con macchine noleggiate (`W4_calcoli.out` §3, rifatto in awk)

Hetzner AX102: Ryzen 9 7950X3D (16 core / 32 thread), 128 GB, 259 €/mese + 129 € una tantum (W4042 r.198–237).
È lo stesso tipo di macchina di Blacksmith ("32 vCPU gaming CPU", W4024). Cambio BCE 1,0820 (W4053).
- Al prezzo Blacksmith (16 slot da 2 vCPU/8 GB a 0,004 $/min): pareggio al **10,3% di uso**. Margine lordo, solo
  macchina: 20% di uso → 48%; 35% → 70%. Blacksmith dichiara 70% e 85% agli stessi usi (W4017). La differenza
  probabilmente sta nei prezzi più bassi che spunta lui (deduzione).
- Al listino GitLab (0,010 $/min per 2 vCPU): pareggio al **4,1% di uso**.
- Non contati: storage della cache (Ceph/MinIO), banda, persone, ore di riserva. Il margine vero è più basso.

---

## Cosa non ho potuto verificare

- L'ARR esatto di Blacksmith: 50 M$ è una stima di Sacra. L'azienda dice solo "decine di milioni" e 17x da gennaio.
- Quanti minuti hosted vende GitLab e quanta parte dei clienti GitLab usa runner propri (8-K SEC bloccato, W4054).
  È il numero che decide l'angolo A.
- Se esiste già un "Blacksmith per GitLab": in 2 ricerche non l'ho trovato. RunMyJob (GitHub e GitLab) aveva la
  pagina bloccata (W4048).
- Il prezzo dei Mac in affitto in UE (Scaleway bloccato, W4056).
- La granularità di fatturazione di Blacksmith (al minuto o al secondo).
- Le spese dichiarate dai clienti per la residenza dei dati in CI (c'è solo il listino WarpBuild).
- I ricavi dei concorrenti (Depot, Namespace, WarpBuild, RunsOn, Ubicloud): nessuno pubblico.
- Se Blacksmith abbia in programma GitLab o un'opzione "EU-only": niente nelle pagine lette, ma non è una prova.

## Classifica delle coppie prodotto + angolo (dalla più forte)

1. **Blacksmith + team su GitLab (meglio se in UE).** Blacksmith non lo serve per niente. GitLab fa pagare 2,5
   volte Blacksmith, con macchine solo negli USA. Non ho trovato un concorrente con lo stesso metodo. Rischio
   aperto: la spesa reale sui runner hosted GitLab non è provata.
2. **Blacksmith + "tutto in UE" (compresi i Mac).** C'è un sovrapprezzo pubblico (WarpBuild +250 $/mese) e un buco
   provato: niente macOS su GHE.com UE e residenza WarpBuild senza macOS. Però Blacksmith è già in UE per metà e
   il margine dei Mac non è verificato.
3. **Blacksmith + CI su GPU.** Buco provato (Blacksmith non ha GPU) e margine largo su Hetzner (pareggio
   all'11%), ma nessuna prova di quanto si spende.
4. **Blacksmith + Bitbucket.** Stesso buco di GitLab, ma è un mercato con prezzi bassi (10 $/1.000 min, runner
   propri gratis fino a 100). Pochi dati letti.
5. **Blacksmith + BYOC / on-premise.** Debole: affollato, prezzi quasi zero (RunsOn da 300 €/anno), GitHub ha
   ritirato la tassa sui runner propri.
6. **Blacksmith + agenti di coding.** Debole: Blacksmith lo serve già bene (Testbox, concorrenza illimitata).

## La prova più piccola che darebbe un numero vero (senza contattare clienti)

Prendere 3–5 progetti open source pubblici su GitLab.com con pipeline pesanti. Rifare le loro pipeline (codice
pubblico) due volte: su runner hosted GitLab (small/large) e su un runner nostro su un Hetzner AX102 noleggiato a
ore (0,415 €/ora, W4042), con cache delle dipendenze e dei layer accanto. Misurare minuti e costo per pipeline. Ne
esce un numero vero di risparmio di tempo e di soldi per pipeline, contro il listino pubblico GitLab. Costa pochi
euro di Hetzner, quindi serve il sì di Mirko alla spesa.
