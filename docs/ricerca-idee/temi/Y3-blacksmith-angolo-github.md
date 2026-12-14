# Y3: dove Blacksmith serve male i clienti dentro GitHub (giro Y, 14/12/2026)

Metodo: `istruzioni-giroY.md` e `istruzioni-ricercatori.md`. Ho scaricato le pagine intere con `strumenti/prendi.py`
e le ho lette tutte a blocchi, senza WebFetch. Ho fatto 20 ricerche WebSearch su 30. Ho riusato senza rifarle le fonti
Y1xxx, W4xxx e W5xxx: le cito con le righe che ho riletto oggi.
Calcoli: `calcoli/Y3_calcoli.py` → `Y3_calcoli.out`. Li ho rifatti in `calcoli/Y3_calcoli.awk` →
`Y3_calcoli_awk.out` per un'altra strada: aziende contate per livello invece di quote, cifre al mese invece che
all'anno. I risultati sono uguali.

## ID letti per intero (35 nuovi)

Y3002 bs-soc2-type2, Y3003 gh-private-networking, Y3004 gh-azure-vnet-org, Y3005 runson-testimonials,
Y3006 runson-2870k, Y3008 runson-vs-blacksmith, Y3009 runson-ghe, Y3010 runson-blog (indice), Y3011 runson-regions,
Y3012 runson-7170k, Y3013 runson-tier-pricing, Y3014 yc-warpbuild, Y3015 gh-about-enterprises, Y3017 tc-engflow-seriesA,
Y3021 strayspark-ue5-ci, Y3023 diversion-vcs-survey, Y3024 tc-incredibuild-35m, Y3025 jb-perforce-gametech,
Y3026 hf-jobs-github-ci, Y3027 sklearn-gpu-ci, Y3028 coreweave-sunk-runners, Y3029 gh-gpu-ga, Y3030 hn-crohr,
Y3032 ghes-hosted-runners, Y3034 hn-surprise-1000 (2.390 righe: discussione su HN, metà fuori tema; letta tutta
senza le righe corte di menu), Y3035 bitrise-buildhub-2026, Y3036 bitrise-eu-dc, Y3038 bitrise-buildhub,
Y3039 gh-fedramp-faq, Y3041 bs-bazel-cache, Y3042 bs-network-allowlist, Y3043 bs-static-ip, Y3044 bs-dpa,
Y3046 bs-terms, Y3047 tw-aks-runners.
Per le pagine della documentazione GitHub (Y3003, Y3004, Y3015, Y3032) le prime 150-300 righe sono il menu laterale:
le ho scorse, il testo vero inizia dopo.

**Riusate** (righe rilette): W4003, W4006, W4007, W4008, W4009, W4026, W4030, W4050, Y1001, Y1017, Y1028, Y1044.

**Bloccate (12):** Y3001 docs Blacksmith security (404), Y3018 TheNewStack EngFlow (403), Y3019 e Y3040 Wikipedia
Bitrise (429, poi 404), Y3020 e Y3022 forum Unreal (testo vuoto), Y3031 pagina di stato Blacksmith (404), Y3033
WebProNews (403), Y3037 OpenMetal "CI in UE" (403), Y3045 trust center Blacksmith (testo vuoto), Y3048 storia cliente
GitHub/Raiffeisen (403), Y3049 Coforge banca UK (404). Ho cancellato senza leggerle Y3007 (pagina vuota) e Y3016
(404).

---

## 1. Cosa vendiamo e a chi (una riga)

Runner CI veloci come quelli di Blacksmith (una microVM nuova per ogni job, cache calda sul disco accanto), da
installare **nei server o nel cloud del cliente**, per aziende su GitHub (github.com, GHE.com o GHES) che non possono
o non vogliono far girare codice e segreti sulle macchine di un venditore. Non conto nessun numero fuori da questa
riga.

## 2. Gli angoli esaminati, in breve

| # | Angolo | Blacksmith lo serve? (prova) | Chi incassa già lì | Esito |
|---|---|---|---|---|
| A | Codice che non può uscire: BYOC, server propri, rete isolata (air-gapped) | **No.** Solo "our own bare-metal hardware" [W4009 r.56, r.89]; dati trasferibili negli USA [Y3044 r.66]; vietati i dati PCI, GLBA, HIPAA [Y3046 r.31, r.43] | RunsOn (1.200+ aziende), WarpBuild BYOC, Depot "Deploy in your AWS account", GitHub Azure VNet, Actuated | **1° (debole-medio)** |
| B | GitHub Enterprise Server (GitHub installato in casa) | **Sì**, ma i job girano da Blacksmith e il firewall va aperto [W4007 r.17, r.37-41] | RunsOn, WarpBuild, Actuated; GitHub non ha runner ospitati per GHES [Y3032 r.245-247] | si fonde con A |
| C | Windows e build enormi (giochi Unreal, .NET) | **Male**: Windows in beta, disco da 130 GB, niente Visual Studio completo né container Linux [W4006 r.69-77, r.141-149] | Incredibuild (1.000 clienti), Unreal Horde, soluzioni fatte in casa | 2° (nicchia) |
| D | macOS in UE | Male: Mac solo negli USA [W4008 r.47-48] | **Bitrise Build Hub** ha Mac suoi in USA e UE e il blocco per regione [Y3036 r.303-313, Y3038 r.369] | debole (già servito) |
| E | GPU | **No** (non ci sono tipi GPU [W4006]) | GitHub T4, RunsOn GPU, HF Jobs | debole (si spende poco) |
| F | Bazel/monorepo, esecuzione remota | A metà: "replaces remote caching, not remote execution" [Y3041 r.31] | EngFlow, BuildBuddy | fuori: mestiere diverso |
| G | ARM | Sì [W4006 r.78-105] | — | scartato |
| H | Lamentele: fatturazione, incidenti, regioni | Problemi veri [Y3034 r.1238-1248; Y1001; Y1028] | Depot, Namespace raccolgono i delusi [Y3034 r.1707] | non è un angolo di prodotto |

---

## 3. Angolo A: codice che non può uscire (BYOC, on-premise, rete isolata), con GHES dentro

### Punto 4: prova che Blacksmith lo serve male (dalle sue pagine)
- **Dove girano i job:** "We run jobs in a secure, isolated Firecracker microVM on our own bare-metal hardware"
  [W4009 r.56]. Le macchine stanno "from data center providers in the US and EU" [W4009 r.89]. Il piano di
  controllo è su AWS [W4009 r.81]. In nessuna pagina letta (prezzi, documentazione, indice, `llms.txt`) c'è
  un'offerta BYOC o single-tenant [W4003 r.122-131; W4005 r.6-64]. Anche RunsOn scrive di Blacksmith "Is it
  self-hosted? No" [Y3008 r.214-215].
- **Dati e contratti:** il DPA dice "Customer designates Blacksmith to execute the transfer of Customer Personal
  Data to the United States" [Y3044 r.66]. Senza permesso scritto non si possono mandare dati sanitari (HIPAA) né
  dati di indagini penali [Y3044 r.103-108]. I termini vietano di caricare "Sensitive Personal Information"
  [Y3046 r.43], che comprende dati di carte (PCI DSS) e dati bancari (Gramm-Leach-Bliley) [Y3046 r.31]. Il foro è la
  California [Y3046 r.67].
- **Certificazioni:** SOC 2 Type 2 da settembre 2024 [Y3002 r.33-44]. GDPR, e "hardware runs in ISO 27001 data
  centers" [W4009 r.39]: lo ISO 27001 è dei data center, non di Blacksmith. Ad agosto 2025 la HIPAA era "in the
  coming weeks" [W4009 r.141], ma il DPA di giugno 2026 esclude ancora i dati sanitari [Y3044 r.106]. Il trust center
  era bloccato (Y3045), quindi **non ho verificato** se oggi abbia ISO 27001.
- **Fornitori:** per "All services" i sub-responsabili sono quasi tutti americani: Sentry, Axiom, PostHog, WorkOS,
  Pylon, Slack, più i Mac solo negli USA [W4008 r.31-50].
- **Rete privata:** si arriva alle risorse interne solo con IP statici (add-on da 100 $/IP al mese) e liste di IP
  [W4003 r.73-74; Y3043 r.17-21]. Su GHES dietro firewall bisogna lasciar entrare il piano di controllo di
  Blacksmith e far arrivare i suoi runner all'istanza [W4007 r.37-41].

### Punto 1: chi incassa già in questo angolo, con numeri
- **RunsOn** (un fondatore solo, "no VC, just paying customers") fa girare i runner nell'account AWS del cliente.
  Dichiara "5M+ jobs a day for 1,200+ companies" [Y3009 r.249-250] e un picco di 7,17 milioni di runner in un giorno
  a novembre 2026 [Y3012 r.48-62]. Il listino va da 300 € a 3.600 €/anno per livello di volume, e il 79% dei clienti
  sta nel livello da 300 € [Y3013 r.55-78]. **Stima del ricavo** (`Y3_calcoli.out` §1): prezzo medio ponderato
  507 €/anno, quindi **~0,61 M€/anno** se tutte le 1.200 aziende pagano il listino nuovo, 0,36 M€ se pagano tutte
  300 €. È un tetto: non so quante licenze siano gratuite (personali e non profit [Y3013 r.89]). Ricavo medio per
  cliente: ~549 $/anno, contro 5.000-10.000 $/anno di Blacksmith, cioè **9-18 volte meno** (§6).
- **WarpBuild:** BYOC su AWS, GCP e Azure [Y1018 r.76-77; W4030 r.168-169, r.187-188]; GHES e GHE.com sul piano
  enterprise [W4030 r.217]; 14 persone [Y3014 r.119-120]. Ricavi non pubblici.
- **Depot:** "Deploy in your AWS account" solo sul piano Business [W4026 r.510].
- **GitHub:** runner ospitati collegati alla rete Azure del cliente (VNet), solo per i runner "larger"
  [Y3004 r.159, r.181]. Le regioni supportate sono 23: GPU solo in 4 regioni USA, ARM solo negli USA
  [Y3004 r.204-246].
- **Actuated:** microVM sui server del cliente; GHES con passi in più [Y1044 r.227, r.238-239].

### Punto 3: clienti che pagano pur potendolo fare da soli
- L'alternativa gratuita esiste: ARC, il controller ufficiale di GitHub per Kubernetes [Y3003 r.47]. Eppure 1.200+
  aziende pagano RunsOn [Y3009 r.250]. Tre clienti dicono perché:
  - V7: "allowed us to host runners within our own cloud, allowing us much greater control than some of the other
    SaaS hosted providers" [Y3005 r.219];
  - SmithRx: con ARC su EKS "scaling issues, job pickup delays, and job cancellations" [Y3005 r.190];
  - Collinson Group: risparmio del 55% rispetto anche ai "in-house self-hosted runners" [Y3005 r.182-184].
- La residenza conta davvero: il 22% dei job RunsOn gira in Europa (5,37 milioni a settimana), e c'erano job anche
  in AWS GovCloud e nell'AWS European Sovereign Cloud [Y3011 r.48-50, r.65; `Y3_calcoli.out` §2]. RunsOn: "Teams
  don't run CI in Frankfurt or Sydney by accident" [Y3011 r.50].
- I sondaggi vanno nella stessa direzione: il 72,8% degli sviluppatori ospita in proprio lo strumento CI principale e
  i server in casa sono al massimo da cinque anni (30,5%); "GPUs, specific hardware, air-gapped networks – are easier
  to guarantee on infrastructure you manage" [Y1017 r.87, r.304-311].

### Cosa resta scoperto anche dopo RunsOn e WarpBuild (il buco vero)
- **Chi non usa AWS:** "RunsOn runs only on AWS. On another cloud or your own hardware, look at Actions Runner
  Controller or GitHub's own runner agent" [Y3009 r.211-213; Y3008 r.197-198]. WarpBuild copre solo AWS, GCP e
  Azure [W4030 r.271-273].
- **Rete isolata (air-gapped):** "RunsOn needs internet access, to download GitHub's runner and to check its
  license" [Y3009 r.215-217].
- **GHES:** GitHub non ha runner ospitati per GHES. "GitHub Enterprise Server users should use self-hosted runners"
  [Y3032 r.245-247; Y3009 r.73-75].
- **Server propri (bare metal nel data center del cliente, cloud europei sovrani, Hetzner/OVH):** nelle pagine lette
  nessun prodotto mette insieme microVM per job e cache calda condivisa su hardware del cliente. Fa eccezione
  Actuated, che però ha i suoi limiti [Y1044].

**Quanti sono e quanto spendono:** **non provato.** Non ho trovato nessun numero pubblico di GitHub o Microsoft sui
clienti GHES (Y3015 descrive solo le opzioni [r.384-394]). La spesa che si vede è bassa: RunsOn ~0,5 k€/anno per
cliente (§1). In un caso Windows di Thoughtworks (20 sviluppatori), ARC su AKS fatto in casa ha tolto ~7.800 $/anno,
il 66% di ~11.800 $ [Y3047 r.164, r.205; `Y3_calcoli.out` §5]. Che una banca o un ente paghi di più per
un'installazione in rete isolata è plausibile ma **non l'ho verificato**: GitHub stessa vende al governo USA solo
il livello FedRAMP "Tailored", pensato per dati a basso rischio [Y3039 r.12-25].

### Il modo diverso (non il prezzo)
Il modo Blacksmith (microVM per job e cache a blocchi sul disco accanto al job) consegnato come software che gira
**su qualsiasi server Linux del cliente**, anche senza internet: bare metal in casa, cloud europei, GHES in rete
isolata. Il piano di controllo resta dal cliente, e l'immagine del runner e le action si copiano dentro la rete.
Oggi RunsOn fa "nel tuo AWS", WarpBuild "nel tuo AWS/GCP/Azure", Blacksmith "sulle mie macchine". Nessuno dei tre
copre il caso "sul tuo ferro o senza internet".

### Punto 2: cosa cambia per questo angolo
Rispetto a Y1, il lavoro si sposta dalla flotta condivisa all'installazione presso tanti ambienti diversi.
RunsOn è nato nel 2023 (primi post: novembre 2023) ed è arrivato alla v3 con Fleet nel 2026 [Y3010 r.110-155]. Sono
circa 3 anni di un fondatore solo per un ambiente unico, AWS [deduzione dalle date]. Per le reti isolate servono in
più: copia delle immagini e delle action [W4007 r.36; Y3009 r.198-200], licenza che funzioni offline e
aggiornamenti senza internet. Si perde invece il vantaggio di scala di Blacksmith (macchine condivise piene), perché
il ferro è del cliente.

## 4. Angolo C: Windows e build enormi (giochi, .NET)

- **Prova che Blacksmith li serve male:** Windows Server 2025 è in "Public Beta", con 130 GB di disco a ogni
  taglia [W4006 r.69-77]. Non c'è il Visual Studio completo e non ci sono i container Linux [W4006 r.141-149]. Unreal
  Engine 5 chiede da 500 GB a 1 TB di NVMe, 16+ core e 64 GB [Y3021 r.301-317], e "UE5 can't run on GitHub's cloud
  runners due to licensing and size" [Y3021 r.111]. Una build AAA da zero dura 1-4 ore [Y3021 r.462-475].
- **Chi incassa:** Incredibuild, 1.000 clienti (Epic, EA, Nintendo, Sony, Microsoft), redditizia, valutazione
  stimata ~800 M$, ARR raddoppiato in un anno (cifra non dichiarata). "Most of our users are on-prem and then burst
  to cloud" [Y3024 r.77-79, r.99].
- **Perché è un angolo piccolo dentro GitHub:** tra gli studi AAA il CI più usato è Jenkins (41%), seguito da un
  altro strumento al 23% [Y3025 r.111-113]. Più di metà usa Perforce [Y3025 r.103], e Perforce è più diffuso nelle
  aziende sopra i 100 dipendenti (38% contro 11%) [Y3023 r.84-85, sondaggio di un venditore su ~100 persone]. Il caso
  .NET di Thoughtworks si è risolto con ARC fatto in casa e una spesa piccola [Y3047].
- **Esito:** il buco c'è ed è provato dalle pagine di Blacksmith. I clienti però sono soprattutto fuori da GitHub
  Actions (Jenkins/Perforce, on-prem), e dentro GitHub la spesa è piccola o non provata.

## 5. Angoli scartati o deboli

- **macOS in UE (D):** il buco di Blacksmith c'è (Mac solo negli USA [W4008 r.47-48]), e su GHE.com UE i runner
  macOS di GitHub non esistono [W4050 r.217-218]. Però Bitrise Build Hub fa già runner GitHub Actions su Mac suoi in
  USA e UE, con "Data residency and location locking" e macchine dedicate per chi ha requisiti di conformità
  [Y3038 r.369; Y3036 r.303-329; Y3035 r.303, r.313]. Bitrise dichiara "8,500 other brands" [Y3038 r.440]. Un
  concorrente non chiude l'idea, ma qui l'angolo è già servito proprio nel modo che proporremmo.
- **GPU (E):** a scikit-learn bastano meno di 50 $/mese, cioè meno di 962 minuti GPU [Y3027 r.148-149;
  `Y3_calcoli.out` §4]. Hugging Face si è fatta il ponte da sola [Y3026 r.68, r.98-103]. CoreWeave dà una guida ARC
  [Y3028 r.15-19]. RunsOn fa girare le GPU nell'AWS del cliente (XGBoost, Dexory [Y3005 r.225-231, r.355-357]). Non
  ho trovato prove di spesa grande.
- **Bazel/esecuzione remota (F):** Blacksmith fa già la cache Bazel e Buck2 senza configurazione [Y3041 r.18,
  r.27]. L'esecuzione remota è di EngFlow (18 M$ di Series A; per Brave da 2 ore a 15 minuti [Y3017 r.84-101]). È un
  altro mestiere.
- **ARM (G):** Blacksmith lo serve [W4006 r.78-105].
- **Lamentele (H):**
  - fatture a utenti senza carta dopo la prova gratuita; Blacksmith ha risposto "we've never pursued these invoices"
    e promette un blocco dei runner a credito finito [Y3034 r.1238-1248];
  - costi a sorpresa dei "sticky disk" [Y3034 r.1927];
  - incidenti pagati lo stesso [Y3034 r.1819], come quelli del 21/7 e del 13/8/2026 [Y1001; Y1028];
  - solo 4 regioni (Ashburn, Phoenix, Amsterdam, Francoforte) [W4006 r.32].

  Sono motivi per cambiare venditore (Depot, Namespace [Y3034 r.1707]), non un tipo di cliente servito male.
  Un dettaglio: GHE.com ha residenza anche in Australia e Giappone [Y3009 r.110-112], dove Blacksmith non ha regioni.
  Se lì GitHub dia runner ospitati locali **non l'ho verificato**.

## 6. Classifica degli angoli (dal più forte)

1. **A: runner tipo Blacksmith sul ferro del cliente, anche senza internet (GHES, on-prem, cloud UE non-AWS).** Il
   buco è provato dalle pagine di Blacksmith (solo hardware suo, trasferimenti negli USA, dati regolati vietati) e
   di RunsOn (solo AWS, niente rete isolata). Che si paghi pur avendo ARC gratis è provato (1.200+ aziende RunsOn).
   **Punto debole: si spende poco.** Il leader dell'angolo vicino incassa ~0,4-0,6 M€/anno a ~500 €/cliente. La
   spesa di banche ed enti non è provata.
2. **C: Windows e build enormi.** Il buco di Blacksmith è provato, ma i clienti stanno soprattutto fuori da GitHub
   Actions.
3. **D: Mac in UE.** C'è un buco in Blacksmith e GitHub, ma Bitrise lo copre già.
4. **E: GPU** e **F: Bazel**: spesa piccola nel primo caso, mestiere diverso nel secondo.
5. **G: ARM** e **H: lamentele**: non sono angoli.

Confronto con Y1 (GitLab), stessa regola:
- A ha un **punto 3 migliore**: i clienti paganti sono contati.
- A ha un **punto 1 peggiore**: l'angolo vale poco per cliente, perché il compute lo paga il cliente al suo cloud e
  al venditore resta solo la licenza.

## 7. Prima versione vendibile (angolo A) [stima, mia]

- **Tempo e squadra:** 5-8 mesi, il fondatore e Claude. Oltre ai 4-6 mesi di Y1 servono il pacchetto installabile
  e la modalità senza internet.
- **Cosa c'è dentro:**
  - un agente su host Linux del cliente: Firecracker, un runner effimero per ogni job (token JIT), cache a blocchi
    su disco locale;
  - un piano di controllo che gira dal cliente;
  - copia delle immagini e delle action per GHES isolato;
  - misure di coda e durata per job.
- **Server nostri:** solo per i test. Una macchina Hetzner a ore costa 76-199 € + IVA per una settimana
  (`Y1_calcoli.out` §6, [W4042]). Non serve una flotta: il ferro è del cliente.
- **Rischi:**
  1. accesso alla rete di produzione del cliente e codice di altri sulle sue macchine;
  2. vendita lenta: banche ed enti chiedono certificazioni che noi non abbiamo (Blacksmith ha impiegato ~8 mesi per
     il SOC 2 Type 2 [Y3002 r.39-44, fondata gennaio 2024 [W4016]]);
  3. supporto su tanti ambienti diversi;
  4. RunsOn o WarpBuild potrebbero aggiungere "bare metal" o la rete isolata.
- **Modello "pilot a prezzo fisso, poi percentuale del risparmio":** si adatta bene. Il risparmio si misura come
  minuti dei runner "larger" di GitHub o VM ARC sempre accese prima, contro le ore di ferro dopo. I tempi per job
  vengono dall'API di GitHub. Esempio: col caso Thoughtworks, il 30% di 7.800 $ fa ~2.340 $/anno [ipotesi sul 30%;
  `Y3_calcoli.out` §5]. È poco per cliente: servirebbero clienti molto più grandi, e non l'ho provato.

## 8. La prova più piccola che dà un numero vero (senza clienti)

1. **0 €, mezza giornata:** contare da fonti pubbliche quante aziende regolate europee usano GitHub con runner
   propri: liste clienti GitHub, offerte di lavoro "GitHub Enterprise Server" e "ARC" nelle banche. È un numero
   grezzo, non una spesa.
2. **~70-199 € + IVA, una settimana:** su una macchina Hetzner a ore, il prototipo registra runner effimeri in
   microVM, con cache locale, su un'organizzazione GitHub già esistente del progetto (nessuna nuova iscrizione).
   Rifaccio la build Docker di PostHog che RunsOn ha misurato: 19m36s su GitHub contro 5m32s con disco persistente
   [Y3010 r.45-46]. Più 2-3 progetti open source. Numeri da ottenere: tempo a cache calda e fredda, avvio della
   microVM, attesa in coda. Il costo viene da 0,415 €/ora × 168 ore = 69,7 € [W4042]; con l'attivazione sale fino a
   199 € (`Y1_calcoli.out` §6). La prova non misura la disponibilità a pagare delle banche: quella richiede clienti.

## 9. Cosa lo chiude / cosa non ho potuto verificare

**Cosa lo chiude (con dati):**
- (a) la prova 1 mostra pochissime aziende regolate su GitHub con runner propri;
- (b) la prova 2 non dà almeno ~2 volte sulla build a cache calda contro fredda;
- (c) RunsOn aggiunge server propri o rete isolata, oppure Blacksmith lancia un BYOC (oggi assente nelle pagine
  lette);
- (d) GitHub lancia runner ospitati per GHES.

Un concorrente da solo non chiude l'idea.

**Non verificato:**
- quanti clienti GHES esistono (nessuna fonte GitHub o Microsoft trovata);
- i ricavi veri di RunsOn: 1.200+ aziende per il livello di prezzo è un tetto, perché ci sono licenze gratuite;
- i ricavi di WarpBuild, Depot, Bitrise (Wikipedia bloccata) e Actuated;
- se Blacksmith abbia oggi ISO 27001 o HIPAA (trust center bloccato);
- quanto spendono banche ed enti per i runner;
- la quota di studi di giochi su GitHub Actions: c'è solo un sondaggio di un venditore su ~100 persone [Y3023];
- se GitHub dia runner ospitati nelle regioni GHE.com di Australia e Giappone;
- le stime di tempi e squadra sono mie.

Cambio: BCE 11/12/2026, EUR/USD 1,0820 [W4053 r.15].
