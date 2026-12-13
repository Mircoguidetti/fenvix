# Cosa fa ScaleOps in più di noi? (13/12/2026)

## Cosa ha verificato / cosa NON ha verificato

**Verificato:**
- Le funzioni della piattaforma ScaleOps: dalle sue pagine (scheda prodotto, Applications, blog del 26/11/2026, AWS Marketplace) e da G2.
- Cosa abbiamo noi: dal codice e dalle prove del repo.

**NON verificato (o non trattato):**
- Le funzioni sono **dichiarate** da ScaleOps: il prodotto non è stato provato (la prova gratuita richiede un account, quindi il sì di Mirco).
- cgroup v2 in ScaleOps, prezzi e piani: deduzioni o sito di terzi.
- Se un cliente con ScaleOps comprerebbe anche noi.
- Le citazioni vengono dal riassunto di uno strumento, non dal testo originale delle pagine.

Domanda di Mirko del 13/12: "cosa fa ScaleOps che fa di più di noi? Cosa facciamo noi in meno di loro?"

**Cosa vendiamo e a chi:** `fenvixd`, programma che libera la RAM delle sandbox degli agenti AI mentre aspettano, ad
aziende che fanno girare o ospitano quelle sandbox.

Fonti di ScaleOps lette oggi (13/12), tutte del venditore: scheda prodotto (nov. 2025), pagina "Applications", blog
sugli agenti (26/11/2026), scheda su AWS Marketplace, pagina prezzi su G2. Lette con uno strumento che riassume la
pagina. Le funzioni sono **dichiarate** da ScaleOps: il prodotto non l'abbiamo provato. G2 dice che c'è una prova gratuita;
usarla vuol dire creare un account, quindi serve un sì di Mirko.

## Risposta breve

1. **ScaleOps vende una piattaforma intera per Kubernetes; noi oggi abbiamo un prototipo che fa un solo pezzo.** Il
   pezzo "agenti fermi" (swap + memoria riservata abbassata) è una delle circa 20 funzioni elencate nella tabella
   sotto. E punta proprio alle sandbox: "Warm sandbox pools keep their size and their fast start, and the cluster
   needs fewer nodes to hold them" (blog del 26/11).
2. **La cosa più importante che ci manca: abbassare la memoria riservata.** Senza quella, la RAM liberata non diventa
   un risparmio in soldi, perché Kubernetes non mette più sandbox sul server. ScaleOps lo fa; noi l'abbiamo nel piano
   v1 (punto 4) ma non l'abbiamo costruito.
3. **Cosa abbiamo noi che loro non dichiarano:** i segnali dell'agente (sappiamo quando il modello sta per chiamare uno
   strumento e svegliamo prima) e lo svuotamento della cache. Se questo renda di più, oggi non lo sappiamo: il primo
   giro della prova 6 (28 sandbox contro 19 dello swap del kernel, `lab/exp9-densita-vera/RISULTATI.md`) è stato
   **superato** dopo una revisione con 6 errori critici (`lab/exp14-fatta-in-casa/PIANO.md`, riga 15); il giro 2 è in
   corso. **Contro il prodotto vero di ScaleOps non l'abbiamo misurato.** E i segnali li ha solo chi controlla il
   codice dell'agente: una piattaforma che ospita agenti di altri deve indovinare dal comportamento, come ScaleOps
   (`rischio-ai-rifare-software.md`, riga 79, deduzione).
4. Sui ricavi: quanto fattura ScaleOps non è pubblico. Quello che è pubblico sono i 130 milioni $ raccolti e i clienti
   nominati da TechCrunch (`docs/mercato/ricerca/disponibilita_pagare.md`, riga 93). "Fanno milioni" è probabile
   [deduzione mia] ma non è un dato.

## Tabella: loro, noi, cosa ci manca

| Cosa | ScaleOps (dichiarato) | Fenvix oggi | Ci manca? |
|---|---|---|---|
| **Agenti fermi: swap della memoria** | Sì, dal 26/11/2026; serve eBPF; **solo EKS con Karpenter** per ora | Sì, nel prototipo: swap a pezzi + svuotamento della cache (`lab/exp9-densita-vera/script/fenvixd.py`) | No, ma il nostro è un prototipo in Python, solo cgroup v1 e Docker |
| **Abbassare la memoria riservata** (il risparmio in soldi) | Sì: "lowers the workload's memory request" | No. Nel piano v1, punto 4 (`fenvixd-v1-piano.md`) | **Sì, il più importante** |
| **Capire quando l'agente è fermo** | Dal comportamento: "learns each agentic workload's idle and burst pattern" | Segnali dall'agente (piano: SDK di Claude, OpenHands); sveglia anticipata dallo stream del modello | No: è la nostra differenza. Ma i segnali vogliono il codice dell'agente (`rischio-ai-rifare-software.md`, riga 79) |
| **Picchi degli agenti** (bursts) | Sì: mette gli agenti su server scelti con margine, politica "Spiky"; qualsiasi Kubernetes | No | Sì |
| Strumenti AI propri ("AI SRE Agent", "ScaleOps MCP") | Sì, nel menu del sito; nessuna descrizione | No | Sì (non sappiamo cosa fanno) |
| **Guasti degli agenti** (Agentic Reliability) | Sì: impara da quali server MCP e strumenti dipende l'agente e dà più risorse a chi è rimasto corto | No | Sì |
| **Ridimensionare i pod** (CPU e memoria) continuamente, senza riavvio | Sì, con l'"in-place resize" di Kubernetes | No | Sì (fuori dal nostro prodotto) |
| Repliche, nodi, Karpenter, Spot, posizionamento dei pod | Sì | No | Sì (fuori dal nostro prodotto) |
| Java (heap della JVM), GPU, disco temporaneo | Sì | No | Sì (fuori dal nostro prodotto) |
| Cura automatica (OOM, CPU strozzata, sonde che falliscono) | Sì | No | Sì |
| Costi e osservabilità per carico | Sì | Solo misure da banco; metriche Prometheus nel piano v1 | Sì |
| **Installazione** | Un comando Helm, "2 minutes" (AWS Marketplace); tutto nel cluster del cliente, anche senza internet, convive con HPA, KEDA, Karpenter (pagina "Applications"); su AWS serve un token preso dalla console di ScaleOps (revisore) | Nessun pacchetto: script Python sul banco | **Sì** |
| **Kubernetes e cgroup v2** | Kubernetes sì (EKS, GKE, AKS, on-prem per la piattaforma; lo swap degli agenti solo EKS). cgroup v2: non scritto, probabile perché lo swap di Kubernetes lo richiede [deduzione mia] | No: banco Docker su cgroup v1; `memory.reclaim` v2 scritto ma mai provato | **Sì** |
| MicroVM (Firecracker, Kata) | Non dichiarato [non verificato] | No (fuori dalla v1) | Non si sa |
| **Vendita** | Prezzo su richiesta (AWS Marketplace: "Custom pricing", offerta privata o demo); secondo G2, sito di terzi: a anno, piani Growth ed Enterprise (SSO, SLA, assistenza dedicata), prova gratuita [non verificato sul sito di ScaleOps] | Pilot a prezzo fisso, poi percentuale del risparmio (deciso, non ancora offerto a nessuno) | Sì: nessun cliente, nessun canale |
| Sicurezza dichiarata | Nessun dato esce, rispetta RBAC, se ScaleOps cade i carichi continuano | Il prototipo rilegge le pagine da `/proc/<pid>/mem` (`microvm-fenvixd.md`, ostacolo 5) | Sì |

Fonti per riga: scheda prodotto e pagina "Applications" per le funzioni generali e la sicurezza; blog del 26/11/2026
per le righe "agenti"; AWS Marketplace per Helm e prezzo; G2 (terzi) per i piani.

## Cosa vuol dire

1. **Non siamo lo stesso prodotto in piccolo.** ScaleOps vende "Kubernetes che costa meno" a tutta l'azienda; gli
   agenti sono un'aggiunta recente, ma puntano proprio alle sandbox. Noi vendiamo un pezzo solo, per le sandbox degli
   agenti. Un cliente che ha già ScaleOps ha già la funzione agenti compresa [deduzione mia].
2. **Per competere sul nostro pezzo dobbiamo fare meglio di loro proprio lì**, perché il resto della piattaforma non
   lo avremo. Il nostro vantaggio possibile sono i segnali e lo svuotamento; il numero arriva dal giro 2 della prova 6.
   Il confronto con un'imitazione di ScaleOps c'è già (`lab/exp3-contro-scaleops/RISULTATI.md`), ma metteva contro
   il vecchio metodo (spegnere il dev server), non il prototipo attuale.
   **Uno spazio aperto:** lo swap degli agenti di ScaleOps oggi gira solo su EKS con Karpenter. GKE, AKS, server propri
   e Docker senza Kubernetes ne sono fuori, per ora [verificato sul blog; quanto valgano non lo so].
3. **Prima del pilot ci mancano tre cose che ScaleOps ha già:** abbassare la memoria riservata, Kubernetes con
   cgroup v2, installazione con un comando. Sono già nel piano v1 o nei suoi rischi; non sono ancora costruite.
4. Sul rischio "se lo rifanno con Claude": ScaleOps vende comunque. Dalle pagine si vede perché un cliente può
   preferirlo a farselo da sé: una piattaforma intera, un comando, assistenza con SLA, prova gratis. Che sia **questo**
   il motivo per cui pagano non è provato. La prova 14 (`lab/exp14-fatta-in-casa/PIANO.md`) misura proprio se il
   nostro pezzo si rifà in casa.

## A chi vende ScaleOps la funzione per gli agenti? (domanda di Mirko, 13/12 sera)

**Risposta: nessun cliente è nominato pubblicamente per la funzione agenti.** Cercato il 13/12 su: sito di ScaleOps
(home, case study, blog dei case study, blog agenti), AWS Marketplace, comunicati, articoli di stampa.

- **Clienti di ScaleOps in generale** (piattaforma Kubernetes), nominati sul sito: ServiceNow, BMC, Wiz, Cato,
  Cyera, DocuSign, DraftKings, Kore.ai, Talkdesk, Arctic Wolf, OutSystems, Rubrik, Salesforce, Vantor, Outbrain,
  Akamai, Island, Armis, Orca Security, Western Union, KBRA, AccessFintech, Kingfisher, Booksy, Rokt, Adobe, Roku,
  Dazz. Alcuni nomi della home vengono dai nomi dei file dei loghi e potrebbero essere sbagliati.
- **Per gli agenti:** la home mette "Agents" e "Sandboxes" tra i tipi di carico, ma senza nessun cliente accanto. Gli
  articoli di dicembre (TokenPost 3/12, Wisevoter 3/12) citano solo "one customer workload" che è salito da 0 a 42
  CPU in meno di un minuto, senza nome.
- **Unico accenno:** SiliconANGLE (17/11/2026, "Autonomous orchestration helps Kubernetes keep up with AI agents")
  nomina Adobe e Salesforce, che hanno provato la piattaforma "in read-only mode on their hardest environments". Non
  dice che usino la funzione agenti. Un riassunto di SC Media (18/11) lo rende più forte del vero ("have begun
  adopting these automated strategies").
- **Lettura:** la funzione agenti è stata pubblicata sul blog il 26/11/2026 (SiliconANGLE ne scriveva già il 17/11).
  Probabilmente la venderanno prima ai clienti che hanno già la piattaforma [deduzione mia]. A chi, oggi, non è
  pubblico.
- Revisione di questa sezione: gstack `plan-ceo-review` (HOLD SCOPE) e revisore esterno (altra istanza di Claude):
  `VERDICT: FINDINGS`. Aveva trovato l'articolo originale di SiliconANGLE, che io non avevo trovato: ricontrollato e
  usato al posto del riassunto. Non ha trovato altri clienti nominati.

Fonti di questa sezione: https://scaleops.com/ ; https://scaleops.com/case-study ;
https://scaleops.com/blog/resource_type/case-studies ; https://www.tokenpost.com/news/technology/67774 ;
https://wisevoter.com/world/2026/12/03/scaleops-ai-agent-resource-allocation-platform ;
https://siliconangle.com/?p=853972 ; https://www.scworld.com/brief/autonomous-orchestration-addresses-rising-cloud-costs-for-ai-agents

## Fonti

- Scheda prodotto (nov. 2025): https://scaleops.com/content/uploads/2025/11/ScaleOps_OnePager_NOv25__Front.pdf
- Pagina "Applications": https://scaleops.com/solutions/applications/
- Blog agenti (26/11/2026): https://scaleops.com/blog/agentic-workload-optimization-autonomous-orchestration-for-bursts-failures-and-idle-time/
- AWS Marketplace: https://aws.amazon.com/marketplace/pp/prodview-vcml6hai5xvcu
- G2, prezzi: https://www.g2.com/products/scaleops-cloud-native-optimization-scaleops/pricing
- Progetto: `fenvixd-v1-piano.md`, `lab/exp9-densita-vera/script/fenvixd.py`, `lab/exp3-contro-scaleops/RISULTATI.md`,
  `lab/exp14-fatta-in-casa/PIANO.md`, `rischio-ai-rifare-software.md`, `microvm-fenvixd.md`,
  `docs/mercato/ricerca/disponibilita_pagare.md`

## Revisione

- **Skill gstack:** `plan-ceo-review` (memo e strategia), HOLD SCOPE, profondità solo strategia (quella prevista
  dalla skill quando si chiede strategia). Controllate le premesse: corretta da me la frase "il prodotto non si
  scarica senza contratto", che non avevo verificato (G2 parla di prova gratuita). Sezioni 1-10 lette: nessun codice,
  niente da segnalare oltre alle premesse; sezione 11 saltata (nessuna interfaccia).
- **Revisore esterno** (Codex non è installato: altra istanza di Claude tipo Plan, solo il file e la domanda, finito
  entro i 5 minuti): `VERDICT: FINDINGS`, 8 punti. Ha confermato le citazioni del blog, della pagina "Applications"
  e dei file del repo. Esito, ognuno ricontrollato:
  1. (alto) Accettato: "28 contro 16" era sbagliato due volte (il primo giro dice 28 contro 19, e il primo giro è
     superato, `lab/exp14-fatta-in-casa/PIANO.md` riga 15). Corretto.
  2. (alto) **Accettato in parte.** "Warm sandbox pools" è sul blog come beneficio di ScaleOps: aggiunto. "AI SRE
     Agent" e "ScaleOps MCP" sono nel menu: aggiunti. **Respinto** che Agent Substrate sia di ScaleOps: il blog lo
     chiama "an open-source project from Google" e dice "ScaleOps ... takes the opposite approach" (ricontrollato).
  3. Accettato: installazione e vendita attribuite alla fonte giusta; G2 marcato come terzi.
  4. Accettato: cgroup v2 marcato come deduzione; swap degli agenti solo su EKS, aggiunto come spazio aperto.
  5-8. Accettati: microVM "non si sa"; etichette mancanti; nome "S" confuso con exp3; limite dei segnali per le
     piattaforme che ospitano agenti di altri.
- Le correzioni non sono state rilette da un secondo revisore.
