# Z8 – Review del codice con AI e controllo del codice scritto dagli agenti (giro Z, secondo passaggio, 14/12/2026)

Ricercatore: istanza di Claude, prefisso Z8. Regole: `istruzioni-giroZ-nuovo-filtro.md` (nuovo filtro di Mirko),
`istruzioni-ricercatori.md`; letti prima la scheda `Z4-strumenti-sviluppo-agenti.md` (sezione 2, review del codice) e il
memo `docs/memos/copia-prodotto-angolo-14-12.md` (parte GitLab). Niente commit, niente scritture in `/mnt/project-files`.

**Cosa vendiamo e a chi (una riga, vale per ogni numero):** un revisore del codice con AI (come CodeRabbit o Qodo),
installato e mantenuto da noi dentro la rete del cliente, per team software che oggi pagano un revisore AI o se lo
costruiscono in casa, negli angoli GitLab self-managed, Bitbucket Data Center, Azure DevOps Server, Gerrit e reti
chiuse (banche, difesa, PA, auto, medicale). Ogni numero fuori da questa riga non conta.

## Pagine

**Pagine nuove lette (58):** Z8001, Z8002, Z8003, Z8004, Z8005, Z8006, Z8007, Z8008, Z8009, Z8011, Z8012, Z8013,
Z8014, Z8015, Z8016, Z8017, Z8018, Z8019, Z8020, Z8021, Z8022, Z8024, Z8026, Z8027, Z8028, Z8029, Z8030, Z8031,
Z8032, Z8033, Z8034, Z8035, Z8036, Z8037, Z8038, Z8040, Z8041, Z8042, Z8043, Z8044, Z8045, Z8046, Z8047, Z8049,
Z8050, Z8051, Z8052, Z8053, Z8054, Z8056, Z8057, Z8058, Z8059, Z8060, Z8062, Z8063, Z8064, Z8066.
**Come le ho lette, detto chiaramente:** il testo di ogni pagina l'ho letto dall'inizio alla fine; nelle pagine
lunghe e piene di menu (per esempio Z8027 Cloudflare, 1.937 righe, di cui le prime ~880 sono menu; Z8016 Atlassian;
Z8035 TheirStack, tabelle) ho scorso le righe di 1-3 parole (voci di menu) a blocchi invece che una per una. Per i
fatti chiave sono tornato sulle righe esatte (citate sotto).

**Rilette, già salvate da altri:** Z4001, Z4002, Z4021, Z4023, Z4029, Z4030 (r.30-110, l'articolo; il resto menu),
Z4040, Z4054, H3002, H3016, H3017, H3041; Z4027 e Z4028 (solo le righe sulla qualifica, r.185-200, r.275-285 e
r.160-188); W4033 (r.110-230, listino GitLab). Z4022 (Sacra, solo pagina di login) e H3029 (Wikipedia, 404) non
contengono il fatto.

**Bloccate o vuote (8):** Z8010 (Atlassian Community, vuota), Z8023 (Uber, HTTP 406; stessa pagina presa da un altro
indirizzo in Z8026), Z8025 (dev.to, 404), Z8039 (The New Stack, 403), Z8048 (MathWorks Polyspace Copilot, 403),
Z8055 (Dealroom, 403: "Greptile raises 50m" **non verificato**), Z8061 (Gerrit Summit 2026, 503), Z8065
(Perforce, 404).

**Ricerche WebSearch usate:** 26 su 40. **Calcoli:** `calcoli/Z8_calcoli.py` → `Z8_calcoli.out`, rifatto in modo
indipendente in `calcoli/Z8_calcoli.awk` → `Z8_calcoli_awk.out` (stessi numeri).

## Risposta breve

Con il nuovo filtro il **prodotto** passa: il mercato paga (CodeRabbit oltre 100 M$ di ARR dichiarati), il prodotto
vero ha richiesto anni (CodeRabbit 3,5-3,8 anni dalla fondazione a 100 M$; Qodo circa 3 anni dal primo agente alla
versione tutta dentro la rete del cliente; Greptile riscritto da capo nel 2025 e arrivato alla v5 nel 2026), e il
clone gratuito resta indietro (PR-Agent "has not kept pace with the Qodo platform" [Z4054 r.120]).

Il punto 3 (il cliente non se lo fa in casa) passa **solo a metà**: le aziende tecnologiche grandi se lo fanno
(Uber, Cloudflare, HubSpot, Snap, Upsun). Ma il motivo che danno è proprio l'angolo: Uber perché i prodotti "require
code to be hosted on GitHub" e Uber usa Phabricator [Z8026 r.133-137]; Cloudflare e Upsun perché usano GitLab in casa
con sistemi interni [Z8027 r.885, r.897; Z8036 r.62, r.69]. E mantenerlo è un lavoro vero (Cloudflare: interruttori
automatici sui modelli, ricambio dei fornitori, circa 156.000 $ di token in 30 giorni [`Z8_calcoli.out` §3]).

Gli **angoli** sono quasi tutti già serviti da qualcuno, con date recenti. Quello servito peggio, con le prove lette,
è **Azure DevOps Server (in casa) in rete chiusa**: la review di Copilot vale solo per Azure DevOps Services (cloud)
[Z8012 r.37]; Greptile non supporta Azure DevOps [Z8066 r.162]; CodeRabbit collega Azure DevOps Server al **suo
cloud** e vuole un indirizzo raggiungibile da fuori [Z8017 r.35-36]; Qodo dice di servirlo (articolo suo, Z8014
r.189) ma nella sua lista delle installazioni in rete chiusa Azure DevOps Server non c'è [Z8019 r.183]. Quanti
clienti usano Azure DevOps Server **non l'ho trovato**: è il buco principale. Gerrit è servito da Qodo da agosto 2026
e da plugin gratuiti; GitLab self-managed è affollato (CodeRabbit, Greptile, Qodo, GitLab Duo stesso); Bitbucket Data
Center finisce il 28/3/2029.

---

## 1. Il prodotto da copiare: review del codice con AI (CodeRabbit, Qodo, Greptile, Graphite)

**Cosa fanno davvero.** Leggono ogni pull request con il contesto di tutto il repository e scrivono commenti
nella PR. CodeRabbit: grafo del codice, più di 40 linter e strumenti SAST, poi il modello sopra [Z8044 r.105-106];
Qodo: più agenti in parallelo e un agente "giudice" che toglie doppioni e commenti poco sicuri [Z4040 r.155];
Greptile: grafo di funzioni e chiamate di tutto il repository [Z8003 r.88-90].

### Punto 1 – Il mercato paga (ricavi dimostrati)

- **CodeRabbit:** "passed $100 million in annual recurring revenue", oltre 20.000 clienti [Z4001 r.24] (comunicato
  dell'azienda, 12/11/2026); "more than $15 million" a settembre 2025, detto dal CEO [Z8043 r.81]; 25 M$ a fine 2025
  e 100 M$ a ottobre 2026 secondo Sacra [Z8044 r.90] (**stima di terzi** per il 25 M$). ARR medio per cliente circa
  5.000 $ [`Z8_calcoli.out` §1]. Raccolta: Series C da 143 M$ a 1,5 miliardi di valutazione, agosto 2026 [Z8045
  r.36]. Dal 7/12/2026 i nuovi clienti pagano a review, non a posto [Z8059 r.24].
- **Qodo:** 120 M$ raccolti, Series B da 70 M$ (marzo 2026) [Z8020 r.64]; clienti dichiarati Nvidia, Walmart, Red
  Hat, Intuit, Texas Instruments [Z8020 r.87], Ford [Z8021 r.41]; "enterprise footprint by 11x" in un anno [Z8022
  r.127]. **Ricavi non pubblici.** Prezzo medio "About $1.55" a review [H3041 r.221].
- **Greptile:** 25 M$ di Series A (settembre 2025) [Z8001 r.66; Z8002 r.61-62], 29,1 M$ in totale [Z8003 r.82]; 1 $
  a credito, review base 1 credito [H3002 r.51-52, r.138]. **Ricavi non pubblici.**
- **Graphite:** comprata da Cursor "way over" 290 M$ (Axios, citato) [Z4029 r.76]; oltre 500 aziende clienti [Z4030
  r.76].
- **Tabnine** (specialista dell'installazione in rete chiusa) comprata da Tricentis il 30/7/2026 [Z8041 r.138, r.160]:
  prezzo non pubblico.
- **Piattaforme:** GitLab vende "AI code review" dentro i crediti (8-16 $ inclusi per utente al mese in Premium e
  Ultimate) [W4033 r.140-166]; Copilot Code Review per Azure Repos è a consumo, 0,01 $ a credito [Z8011 r.97].

**Esito punto 1: passa.**

### Punto 2 – Il prodotto vero richiede mesi o anni

- **CodeRabbit:** fondata "in early 2023" [Z8043 r.77; Z8044 r.98]; a 100 M$ dopo 42-46 mesi [`Z8_calcoli.out` §1].
  Il suo motore di contesto: "We have been building this for over three years across 17,000+ customers" [Z8028 r.52]
  (dichiarazione del venditore). Il 12/2026 lancia ancora un "v2 review harness" che trova "70% more cross-file bugs"
  [Z8028 r.97].
- **Qodo:** "from our first review agent in 2023" [Z8022 r.93] a tutta la piattaforma dentro la rete del cliente con
  modelli propri a ottobre 2026 [Z8019 r.100-104]: 34-45 mesi [`Z8_calcoli.out` §5]. Gerrit: prima via webhook
  (settembre 2025) [Z8050 r.119-131], integrazione nativa solo ad agosto 2026 [Z8019 r.108]: 11 mesi.
- **Greptile:** fondata nel 2023 [Z8056 r.75]; la v3 di settembre 2025 è "a complete rewrite of our core agent
  architecture" [Z8001 r.76]; la v5 esce ad agosto 2026 [Z8001 r.146-148].
- **Graphite:** fondata "nearly five years ago" rispetto a dicembre 2025 [Z4030 r.74], circa 59 mesi prima
  dell'acquisto [`Z8_calcoli.out` §5].
- **La qualità non è risolta neanche per i leader:** la migliore su un banco di prova pubblico ha F1 del 70,6% sui
  bug più difficili [Z8042 r.104] e 64,3% in generale [Z8020 r.86] (numeri del venditore). Snap ha dovuto costruire un
  sistema di valutazione per passare dal 30% all'80% di bug trovati [Z8031 r.63, r.77]; HubSpot non riusciva a
  togliere il rumore con i prompt ("Improvements in one area often caused regressions in another") e ha aggiunto un
  "Judge Agent" [Z8030 r.136-150].
- **Il clone gratuito resta indietro:** PR-Agent (Apache 2.0, ceduto alla comunità ad aprile 2026) "has not kept pace
  with the Qodo platform" [Z4054 r.109, r.120]. Il plugin gratuito di Gerrit blocca un'azienda con "1000+ Gerrit
  projects" perché le impostazioni non si ereditano [Z8063 r.51-77].
- **Contro (va detto):** la versione base si fa in giorni. Snap: "a working end-to-end demo in two weeks" [Z8031
  r.25]; Upsun: 40.000 righe scritte da Claude in poche settimane, e prima un sistema "Under 200 lines of code"
  [Z8036 r.54, r.64]. Con il nuovo filtro la versione base non conta; conta che arrivare alla qualità che i clienti
  pagano ha richiesto anni ai leader.

**Esito punto 2: passa.**

### Punto 3 – Il cliente non se lo fa in casa (manutenzione)

**Prove contro (aziende che se lo fanno):**
- Uber, uReview: oltre il 90% di ~65.000 diff a settimana [Z8026 r.69]; motivi: "most third-party AI code-review
  tools require code to be hosted on GitHub" e Uber usa Phabricator; poi "many false positives"; terzo, i costi AI
  "an order of magnitude less" dei prodotti [Z8026 r.133-139].
- Cloudflare: provati i prodotti, "didn't offer enough flexibility" [Z8027 r.885]; sistema proprio su GitLab, 131.246
  review in 30 giorni su 5.169 repository [Z8027 r.1590-1598].
- HubSpot (Sidekick) [Z8030 r.90-114], Snap (CodePal, "We evaluated several vendor solutions before deciding to build
  in-house") [Z8031 r.21], Upsun (GitLab in casa) [Z8036 r.62-69].

**Prove a favore (la manutenzione pesa):**
- Writer (azienda che fa modelli AI) ha comprato: "it would be time-consuming and we didn't have the capacity to
  build something in-house" [Z8032 r.38].
- Cosa tocca mantenere a chi se lo fa: Cloudflare ha dovuto scrivere interruttori automatici per i fornitori di
  modelli, catene di ricambio, timeout, un pannello per spegnere un fornitore in 5 secondi [Z8027 r.1380-1530];
  in rete chiusa, ogni aggiornamento va portato a mano e cambiare il modello di embedding può voler dire rifare
  l'indice [Z8019 r.164]; un revisore locale fatto in casa è "No codebase index, no shared rules, team has to keep it
  running" [Z8019 r.226] (pagina di un venditore).
- Costi dichiarati: Cloudflare spende in media 1,19 $ a review, cioè circa 156.000 $ di soli token in 30 giorni,
  1,9 M$ l'anno, più le persone [`Z8_calcoli.out` §3]. Allo stesso volume il listino Greptile darebbe 131.000 $ e
  quello Qodo 203.000 $ in 30 giorni: **il prezzo dei prodotti è vicino al costo dei token**; quello che si compra è
  il sistema, non i token [deduzione].
- Argomenti dei venditori (di parte, li segno come tali): "A first version can take a weekend ... The production
  version ... deduplication, suppressions, merge policies, evidence" [Z8029 r.76]; "Every internal tool is one
  resignation away from becoming a black box" [Z8029 r.145]; CodeRabbit: "You can build an AI code reviewer. But you
  probably can't maintain it" [Z8028 r.18].

**Esito punto 3: passa a metà.** Le aziende con una squadra di piattaforma forte se lo fanno; ma due dei motivi
(piattaforma non-GitHub, sistemi interni) sono proprio gli angoli sotto. Chi non ha quella squadra (Writer) compra.
Quanti clienti stanno in ciascun gruppo **non l'ho misurato**.

---

## 2. Gli angoli, con chi c'è davvero dentro

### 2a. GitLab self-managed

**Soldi dell'angolo:** circa il 70% dei ricavi di GitLab viene da clienti self-managed ("nearly 70% of revenue")
[Z8024 r.147]; con 955 M$ di ricavi FY26 [Z8024 r.230] e SaaS al 32% [Z8024 r.256] sono 649-668 M$ l'anno
[`Z8_calcoli.out` §4]. Sono soldi spesi per GitLab, non per la review AI: dicono quanto è grande la base, non la spesa
per il prodotto.

| Chi | Cosa fa nell'angolo | Da quando |
|---|---|---|
| GitLab Duo Code Review (Self-Hosted) | review con modelli propri, anche in rete isolata; serve Duo Enterprise [Z8004 r.100-101, r.130-132, r.244] | GA da GitLab 18.3 [Z8004 r.130-132] (data della 18.3 non verificata) |
| GitLab + Privatemode (Edgeless Systems, Germania) | Duo con inferenza cifrata in hardware; per NIS2, DORA, BSI C5 [Z8054 r.121, r.129, r.235] | blog del 6/8/2026 [Z8054]; modelli generici "noch nicht ausgereift" (beta) [Z8054 r.223] |
| CodeRabbit | integrazione GitLab self-managed, tunnel inverso, versione in casa da 500 posti [Z4021 r.20-28; Z8018] | "most installed AI App on both GitHub and GitLab" a settembre 2025 [H3016 r.41] |
| Greptile Enterprise | GitLab Self-Managed, self-host [H3002 r.73-77; Z8066 r.162] | non trovata la data |
| Qodo | GitLab da prima del 2025 ("isn't new to GitLab") [Z8050 r.134]; rete chiusa con modelli propri [Z8019 r.183] | rete chiusa da ottobre 2026 [Z8019 r.100] |
| Fatto in casa | Cloudflare [Z8027], Upsun [Z8036] | 2026 |

**Punto 4:** non trovo un modo diverso che non sia il prezzo: GitLab stesso, tre startup e due casi fatti in casa.
**Esito: non passa** (angolo servito).

### 2b. Bitbucket Data Center

| Chi | Cosa fa | Da quando |
|---|---|---|
| Atlassian (Rovo Dev) | review del codice **solo su Bitbucket Cloud** [Z8016 r.474]; la richiesta di Rovo su Data Center è una "Suggestion" aperta con 7 voti [Z8009 r.22-72] | richiesta aperta dal 10/6/2025 [Z8009 r.78] |
| CodeRabbit | integrazione Data Center, tunnel, versione in casa [Z4021 r.20-47] | non trovata la data |
| Greptile Enterprise | Bitbucket Data Center [H3002 r.77] | non trovata |
| Qodo | installazione guidata in rete chiusa per Data Center [Z8019 r.112, r.183] | 2026 |

**Il dato che pesa:** "Data Center support ends on March 28, 2029" [Z8016 r.451]: 27 mesi da oggi [`Z8_calcoli.out`
§6]. Un prodotto che richiede anni, in una base che Atlassian spinge al cloud.
**Esito: non passa.**

### 2c. Azure DevOps Server (in casa)

| Chi | Cosa fa | Da quando |
|---|---|---|
| Microsoft, Copilot Code Review | solo **Azure DevOps Services** (cloud) [Z8012 r.37]; a consumo, 0,01 $ a credito [Z8011 r.97] | anteprima giugno 2026, GA 20/11/2026 [Z8011 r.71] |
| CodeRabbit | collega Azure DevOps Server al **CodeRabbit Cloud** con token personali; serve "a publicly reachable HTTPS server URL", altrimenti accordo con il supporto [Z8017 r.35-36]; la pagina della versione in casa dice "Azure DevOps" senza dire se Server [Z4021 r.20, r.46] | non trovata |
| Greptile | non supporta Azure DevOps (elenco piattaforme) [Z8066 r.162; H3002 r.77] | – |
| Qodo | articolo suo: "On Azure DevOps Server, the AI code review shortlist narrows to Qodo" [Z8014 r.189]; ma la sua lista per la rete chiusa è "GitHub Enterprise, GitLab Self-Managed, Bitbucket Data Center and Gerrit" [Z8019 r.183]; Qodo 3.0 dice "Azure DevOps" senza dire Server [Z8052 r.151] | **fonti in contraddizione** |

**Il prodotto di base è vivo:** Azure DevOps Server GA [Z8046 r.94], nuova RC 26H2 a ottobre 2026 [Z8047 r.70-74]; un
cliente scrive "Some organizations are required to operate on-premises" [Z8047 r.211]; manca ancora MFA/SAML, chiesto
da sei anni [Z8047 r.120]. Qodo stessa scrive che "a significant share of enterprise Azure DevOps customers run Azure
DevOps Server on-premise" [Z8014 r.13] (venditore, senza numero).

- **Punto 1 (soldi):** il prodotto copiato fa milioni (sezione 1); che i clienti di Azure DevOps Server paghino già
  una review AI **non è provato** (nessun cliente nominato).
- **Punto 2:** come sezione 1, più le integrazioni (Pipelines, Boards, token, versioni del server) [Z8014 r.27-40].
- **Punto 3:** stessa situazione della sezione 1; in più chi è in rete chiusa non può usare i prodotti cloud.
- **Punto 4 (modo diverso):** il revisore che gira **tutto dentro** la rete del cliente, su Azure DevOps Server, con
  modelli locali, mantenuto da noi. Microsoft oggi non lo fa (solo cloud), CodeRabbit passa dal suo cloud o chiede
  500 posti, Greptile non c'è, Qodo forse.
- **Esito: candidato debole-medio.** È l'angolo meno servito con prove; manca il numero dei clienti.

### 2d. Gerrit (auto, telecom, finanza, embedded)

| Chi | Cosa fa | Da quando |
|---|---|---|
| Qodo (solo Enterprise) | integrazione nativa, anche in casa [H3041 r.129; Z8051; Z8019 r.108] | webhook da settembre 2025 [Z8050 r.119-131]; nativa da agosto 2026 |
| Gerrit stesso + GerritForge | Gerrit 3.14 ha una chat AI nella pagina del change; GerritForge (Luca Milanesio) dà il motore, open source Apache 2.0, anche con modelli locali [Z8007 r.50-60] | 20/5/2026 [Z8007 r.33] |
| Plugin ai-code-review | open source, ChatGPT/Ollama, nato perché i clienti di Gerrit volevano la review "without the need of sending important Intellectual Property, to a public service" [Z8008 r.17-22; Z8006] | hackathon 2024 [Z8008] |
| CodeRabbit, Greptile | **non supportano Gerrit** (elenchi piattaforme) [Z8018; Z8066 r.162] | – |

**Chi c'è come utente:** Google (Android, Chrome) [Z8033], Volvo Cars [Z8034], e secondo Qodo "telecom, finance, and
embedded systems" [Z8050 r.131]. Il comitato di Gerrit discute di mettere l'AI review su "default-deny" perché
"Large organizations in critical sectors require strict control" [Z8062 r.52-62]. Numero: TheirStack trova solo 53
aziende che nominano Gerrit negli annunci di lavoro [Z8035 r.93] (è un minimo, non un conteggio).
- **Punto 4:** servito da Qodo da 4 mesi e da GerritForge gratis; il modo diverso possibile (tutto in casa, mantenuto,
  per chi ha migliaia di progetti come in Z8063) è lo stesso di Qodo.
- **Esito: debole.** Base piccola o non misurata, due concorrenti arrivati nel 2026.

### 2e. Reti chiuse (banche, difesa, PA, auto, medicale), su qualsiasi piattaforma

| Chi | Cosa fa | Da quando |
|---|---|---|
| Qodo 3.0 | tutta la piattaforma dentro la rete, installazione da pacchetto offline, modelli locali (Nemotron) [Z8019 r.100-104; Z8052 r.153-155] | ottobre 2026 |
| CodeRabbit self-hosted | container in casa, modello del cliente, **minimo 500 posti** [Z4021 r.25, r.36-40; Z4023 r.104] | non trovata; su AWS Marketplace minimo 500 posti [Z8059 r.36] |
| Greptile Enterprise | self-host, modello del cliente [H3002 r.73; Z8003 r.102, r.105] | non trovata |
| GitLab Duo Self-Hosted | vedi 2a | – |
| Tabnine (ora Tricentis) | on-prem, VPC, rete isolata [Z8041 r.160] | comprata il 30/7/2026 |
| PR-Agent | gratis, "fully self-hostable" [Z4054 r.101] | dal 2023 |
| Mistral (modelli, non review) | modelli in casa per banche UE: Abanca "fully self-hosted", SNCF, Capgemini [Z8037 r.162-164] | 2025 |

Clienti dichiarati in quest'angolo: un "global retailer with 14,000+ developers" in rete chiusa con Qodo [Z8014 r.173]
(venditore, senza nome). La spesa minima di CodeRabbit in casa è 144.000-180.000 $ l'anno [`Z8_calcoli.out` §2]: chi ha
meno di 500 sviluppatori non può comprarla, ma può comprare Qodo o Greptile (prezzo a contratto) o usare PR-Agent.
**Esito: non passa da solo** (servito); conta solo unito a una piattaforma servita male (2c).

### 2f. Software di sicurezza funzionale (ISO 26262, IEC 62304, DO-178C)

La regola esiste ma protegge gli incumbent: "Current generative AI models cannot meet this bar" della qualifica
[Z4027 r.194]; l'AI resta uno strato di aiuto fuori dalla qualifica [Z4027 r.280-281]. Ci sono già Qt Axivion,
IAR (qualifica TÜV SÜD) [Z4028 r.186], Parasoft con un agente GenAI in prova presso "a major automotive manufacturer"
[Z8049 r.33], MathWorks Polyspace Copilot (pagina bloccata, Z8048). **Esito: non passa** (come in Z4).

### 2g. Lingue e regole europee

- CodeRabbit è già in Europa: ufficio a Londra, 50 persone in UK e UE, round guidato da Atomico, BMW cliente e
  investitore [Z8045 r.36, r.60-65]; addendum DORA pronto [Z4023 r.25].
- GitLab vende la stessa cosa ai regolati tedeschi con Privatemode (NIS2, DORA, BaFin, BSI C5) [Z8054 r.129, r.235];
  già usato da Bundesagentur für Arbeit e Capgemini [Z8054 r.185].
- In Italia AgID ha le "Linee guida per lo sviluppo sicuro di codice" (Allegato 2) [Z8060 r.117]: nessun prodotto
  trovato che faccia review contro quelle regole; che la PA paghi per questo **non è provato** e se le linee guida
  siano obbligatorie **non l'ho verificato** (il PDF non l'ho letto).
- **Esito: non passa** (UE servita; Italia senza prova di soldi).

### 2h. Altre piattaforme non-GitHub (Phabricator, Perforce)

Phabricator: è il motivo per cui Uber si è fatta il suo [Z8026 r.135]; quanti lo usano ancora **non verificato**.
Perforce: servito da Greptile (P4 Code Review) [Z8066 r.162] e da Perforce stessa con OpenAI [Z8064 r.294-298,
r.331]. **Esito: non passa** (base non misurata o servita).

---

## 3. Le domande che mi sono fatto da solo

1. **Chi c'è già nell'angolo migliore (Azure DevOps Server)?** Microsoft solo in cloud, CodeRabbit dal suo cloud,
   Qodo forse; le fonti su Qodo si contraddicono (Z8014 contro Z8019). Va verificato sulla documentazione di Qodo.
2. **Chi paga e quanto, nell'angolo?** Non lo so: nessun cliente di Azure DevOps Server nominato che paga una review
   AI. So solo il prezzo dei prodotti vicini: 1-1,55 $ a review [H3002 r.138; H3041 r.221], 0,01 $ a credito per
   Copilot [Z8011 r.97], 144.000 $ minimo per CodeRabbit in casa.
3. **Perché il leader non serve l'angolo?** Microsoft fa la review solo dove gira il suo cloud (fatturazione su
   abbonamento Azure [Z8012 r.20]); Azure DevOps Server non ha ancora nemmeno MFA/SAML [Z8047 r.120]: segno che lì
   Microsoft investe poco. CodeRabbit chiede 500 posti per stare in casa: sotto quella soglia non conviene a lui.
4. **Cosa costa mantenerlo, a noi?** Aggiornamenti portati a mano oltre la rete chiusa, scelta e prova dei modelli
   locali, indice del codice da rifare se cambia il modello [Z8019 r.164]; e la qualità: Snap e HubSpot hanno dovuto
   costruire valutazione e "giudice" [Z8031 r.67; Z8030 r.140]. Con un fondatore solo è il rischio pratico più grande
   [deduzione].
5. **Le aziende non se lo fanno da sole con Claude?** Quelle grandi sì (Uber, Cloudflare, Snap, HubSpot, Upsun). In
   rete chiusa serve anche un modello locale buono; Cloudflare e Upsun usano modelli in cloud [Z8027 r.1128-1134;
   Z8036 r.106]. Quante aziende in rete chiusa hanno la squadra per farlo **non lo so**.
6. **Si può farsi pagare a percentuale del risparmio?** Il risparmio si misura come fa Uber: commenti risolti, ore di
   revisione risparmiate (1.500 ore a settimana dichiarate da Uber [Z8026 r.115], 39 anni-persona l'anno
   [`Z8_calcoli.out` §3]). È un numero misurabile, ma di parte (lo calcola chi vende) [deduzione].
7. **Cosa chiuderebbe l'idea?** (a) Microsoft porta Copilot review su Azure DevOps Server; (b) Qodo o CodeRabbit
   coprono bene Azure DevOps Server in rete chiusa (forse già oggi); (c) i clienti migrano al cloud (Microsoft ha uno
   strumento di migrazione, ancora in prova per la 25H2 [Z8046 r.142-154]); (d) la base è troppo piccola.
8. **Un concorrente chiude l'idea?** No (regola). Qui il motivo per essere scelti (tutto dentro la rete, su una
   piattaforma servita male) esiste sulla carta; manca la prova dei soldi nell'angolo.
9. **È la stessa cosa del giro W (Blacksmith su GitLab)?** No: lì la difesa del leader era la scala dell'hardware;
   qui la difesa è la qualità costruita in anni e la manutenzione, che il nuovo filtro accetta.

## Cosa non ho potuto verificare

- **Quanti clienti usano Azure DevOps Server** e quanti in rete chiusa: nessuna fonte con un numero.
- Se Qodo supporta davvero Azure DevOps Server in rete chiusa (Z8014 e Z8019 si contraddicono) e se la versione in
  casa di CodeRabbit copre "Azure DevOps" Server o solo Services.
- I ricavi di Qodo, Greptile, Graphite; il round "Greptile raises 50m" (Z8055 bloccata); il 25 M$ di CodeRabbit a
  fine 2025 è di Sacra.
- La data della versione 18.3 di GitLab (GA della Duo Code Review in casa) e quanto costa Duo Enterprise.
- Quanti usano ancora Gerrit e Phabricator (TheirStack dà un minimo di 53 per Gerrit).
- Se le linee guida AgID sullo sviluppo sicuro sono obbligatorie e se qualcuno paga per controllarle.
- I numeri dei venditori: 14.000 sviluppatori del retailer di Qodo, i benchmark di Qodo (64,3%, 70,6%), le ore
  risparmiate di Uber, i "17,000+ customers" e "three years" di CodeRabbit.
- Polyspace Copilot (Z8048 bloccata), Gerrit Summit 2026 (Z8061 bloccata).

## Classifica delle coppie "prodotto + angolo" con il nuovo filtro

1. **Review AI tipo CodeRabbit/Qodo + Azure DevOps Server in rete chiusa – candidato debole-medio.** Punti 1-2
   passano (100 M$ di ARR, anni di prodotto); punto 3 a metà; punto 4 è l'angolo con meno concorrenti provati
   (Microsoft solo cloud [Z8012 r.37], Greptile assente [Z8066 r.162], CodeRabbit dal cloud [Z8017 r.35]); manca il
   numero dei clienti e chi paga oggi.
2. **Review AI + Gerrit (auto, telecom, embedded) – debole.** Bisogno provato (IP che non può uscire [Z8008 r.17];
   1000+ progetti bloccati dal plugin gratis [Z8063 r.76]), ma Qodo è dentro da agosto 2026 e GerritForge da maggio
   2026, e la base non è misurata.
3. **Review AI + reti chiuse sotto i 500 sviluppatori – debole.** CodeRabbit non ci arriva (minimo 500 posti), ma
   Qodo, Greptile e PR-Agent sì; il modo diverso sarebbe solo "lo manteniamo noi".
4. **Review AI + GitLab self-managed – non passa:** angolo affollato (GitLab Duo, CodeRabbit, Greptile, Qodo,
   Privatemode); soldi della base grandi (649-668 M$ a GitLab) ma nessun motivo per essere scelti oltre il prezzo.
5. **Review AI + Bitbucket Data Center – non passa:** servito da tre e la piattaforma finisce il 28/3/2029.
6. **Review AI + sicurezza funzionale, + regole UE/Italia, + Phabricator/Perforce – non passano:** difesa degli
   incumbent, UE già servita, base o soldi non provati.

Prima di andare avanti sulla coppia 1 servirebbero due verifiche gratuite (serve il sì di Mirko): leggere la
documentazione di Qodo e di CodeRabbit su Azure DevOps Server in rete chiusa, e cercare un numero pubblico di
installazioni di Azure DevOps Server.
