# K3 – Mercati emergenti 2026-2027 che mancavano nel registro (chiude i buchi di H1)

Ricercatore K3, 13/12/2026 sera. Istruzioni: `istruzioni-giro3.md` + `istruzioni-ricercatori.md`.
**Non passato da gstack né dal revisore esterno: non vale come risultato finché non ci passa.**

## Cosa ha verificato / cosa NON ha verificato (in breve)

- **Verificato (pagine lette):** cosa dicono Atomico 2026 (tramite 4 articoli e il sito), PitchBook (outlook AI 2026,
  intero), CB Insights (Tech Trends 2026 e Early-Stage Trends feb 2026), YC RFS Winter 2027, Sequoia (articolo dic 2025
  e intervento di Grady dell'8/12/2026), Tunguz/Theory (previsioni 2027 e voti 2026), Tech.eu/Dealroom H1 2026; e,
  per i mercati scelti, fonti primarie (lettera BCE ai CEO delle banche, NCSC, CERT-EU, FS-ISAC, EBA) e articoli.
- **NON verificato:** a16z "Big Ideas 2027", CB Insights "Tech Trends 2027", tesi 2026 di Lightspeed/Index/Accel/
  Balderton: non trovati (vedi fondo). Nessun numero di un singolo cliente (quanto spende una banca media in patch)
  è stato trovato. Tutte le idee di prodotto sono **non provate**: vanno testate (sezione "cosa testare" in ogni scheda).

## Pagine

**Ricerche WebSearch usate: 34 su 40.**

**Lette per intero (54):** K3001 Tech.eu su Atomico, K3002 Dealroom su Atomico, K3004 TechCrunch su Atomico,
K3005 CB Insights Tech Trends 2026, K3006 FF News su Atomico, K3007 PitchBook "2026 AI Outlook" (PDF, 50 pagine),
K3008 Fortune su PitchBook ETI, K3009 Tech.eu H1 2026, K3011 TechCrunch su Accel Globalscape **2025** (non 2026),
K3013 YC RFS, K3015 Fortune/Sequoia Grady (dic 2026), K3016 Tunguz previsioni 2027, K3017 Sequoia "AI in 2026",
K3019 sito Atomico State of European Tech 2026, K3020 Tunguz voti 2026, K3021 The Register "vulnpocalypse",
K3022 HackerOne "Finding Fast, Fixing Slow", K3023 IBTimes "Patchpocalypse", K3024 MotherDuck "Agents Don't Query
Like Humans Do", K3025 Bain "AI Agents Are Spending", K3026 Deloitte "AI finds the flaw", K3028 IT Brief (SELECT)
costi AI sulle piattaforme dati, K3030 Revefi costi agentici Snowflake, K3035 Fortune su Cogent, K3036 Help Net
Security su Reclaim, K3038 BNN/Reuters patch e blackout, K3039 American Banker "patchmageddon", K3041 Fortune
blackout NSA/banche, K3043 TechCrunch CyDeploy, K3045 William Blair "7 Things AI 2027", K3047 Dealroom ReFiBuy,
K3048 Digital Commerce 360 Spangle, K3049 Feedonomics ACE, K3052 Coinotag/Accertify Black Friday, K3053 Digital
Commerce 360 ReFiBuy, K3054 The Register BofA 1.000 contractor, K3055 ITPro BofA, K3057 TechRadar/DataDome bot,
K3058 Search Engine Journal bot, K3060 PYMNTS crittografia banche, K3061 lettera BCE ai CEO (7/7/2026), K3066 NCSC
"patch wave", K3067 CERT-EU, K3068 FS-ISAC terze parti (manca solo la coda dell'appendice), K3069 FS-ISAC advisory
(PDF), K3070 Mordor patch management (manca la coda con elenco aziende), K3072 TechTarget/Omdia "Over 600 CVEs",
K3074 home Espresso AI, K3077 EBA comunicato, K3079 Network World manutenzione, K3081 TuxCare KernelCare test,
K3082 CB Insights Early-Stage Trends (feb 2026), K3085 SiliconANGLE QIZ, K3088 Databricks semantic cache.

Nota di metodo: per le pagine HTML ho letto il testo togliendo le righe corte che sono menu ripetuti (filtro
`awk 'length>N'`); per le fonti chiave (K3015, K3021, K3022, K3024, K3028, K3030, K3035, K3036, K3038, K3041, K3054,
K3055) ho poi riletto a parte anche le righe corte per non perdere numeri (così ho trovato "more than 48,000" CVE in
K3035). Le PDF le ho lette intere.

**Lette solo in parte (non contano):** K3078 EBA factsheet (solo la parte quantum), K3083 a16z Big Ideas **2026**
(righe tagliate a 600 caratteri), K3086 elenco fornitori di inventario crittografico (primi ~90 paragrafi).
**Scaricate e non lette (non contano):** K3012, K3031, K3033, K3034, K3046, K3062, K3071, K3076, K3084.
**Bloccate o vuote (22):** K3003 Sifted, K3010 Dealroom-Prosus AI report, K3014 Inc., K3018 FourWeekMBA, K3027,
K3029 eWeek, K3032 Snowflake blog, K3037 BusinessWire Furl, K3040 BankInfoSecurity, K3042 Dealroom Emphere, K3044
Zerto patch testing, K3050 MEF, K3051 The Drum, K3056 Quartz, K3059 Fierce, K3063 Gartner (blog), K3064 BCG, K3065
VentureBeat, K3073 Babylist, K3075 cybersectools, K3080 nhimg, K3087 DZone.

Calcoli: `calcoli/K3_calcoli.py` (ogni rapporto fatto in due modi, uscita `calcoli/K3_calcoli.out`).

---

## 1. Cosa dicono le fonti che H1 non aveva potuto leggere

- **Atomico 2026:** Europa "$81 billion in 2026, up about 62% from $50 billion in 2025" [fonte: K3002] (81/50 = 1,62,
  K3_calcoli); AI "$20 billion" [fonte: K3006]; "Europe hosts just seven per cent of the world's computing capacity,
  against 72 per cent in the US" [fonte: K3001]. Il rapporto intero sta dietro un modulo (K3019): ho letto il sito e
  quattro articoli.
- **Dealroom / Tech.eu H1 2026:** settori europei per soldi: "Artificial intelligence ... (€5.9 billion) ... fintech
  (€4.7 billion) and healthtech (€4.3 billion)"; i round più grandi in "cloud infrastructure, AI, robotics" [fonte: K3009].
- **PitchBook (outlook AI 2026, 9/12/2025):** sottosettori preferiti con crescita del mercato 2025-2030: drug discovery
  106%/anno, foundation model 40%, radiologia 32%, "Datacenter decarbonization" 30%, data management 18%, AI protection
  18%, customer service 15% [fonte: K3007]. **Surriscaldati:** "Create/code gen", "Second-tier AI scribes", "GEO
  visibility", "Second-wave AI protection startups", "CFO stack" [fonte: K3007]. **Sottovalutati 2026-27:** ITOps/AIOps
  ("humans have not been able to manually parse the volume of logs"), "Verify" (test del codice), supply chain
  planning per i dazi, DevOps security per i pacchetti allucinati [fonte: K3007].
- **CB Insights:** 2026 = "AI agents are delivering value, but measuring it is the hard part" [fonte: K3005];
  early-stage feb 2026: sicurezza agentica (21 startup), "AI scientists", costi e sicurezza del codice degli agenti,
  neuromorfico [fonte: K3082]. **Tech Trends 2027 non trovato.**
- **Sequoia:** Grady (8/12/2026): "over the next 12 months or so, the attention moves to the application layer";
  "The primary moat is not the technology" ma prodotto + "change management" [fonte: K3015]. Cahn (dic 2025): "Year of
  Delays" per i data center, "shortages in skilled labor" [fonte: K3017].
- **YC RFS:** l'ultima è ancora Winter 2027 (già in H002); confermata identica [fonte: K3013].
- **Tunguz/Theory (1/12/2026), la fonte più utile per il 2027:** "Enterprise spending on security tokens overtakes
  coding-agent tokens by Q4" ("Goldman Sachs spends as much on AI for security as on AI for coding"); "Corporate AI
  sovereignty"; "GPU prices double" (B200 da $4,40 a $8,08/ora); "Voters rejected 40 of 41 local data-center ballot
  measures"; "Agentic orders reached 1.3% of Black Friday 2026 orders" [fonte: K3016]. Nei voti del 2026: su MotherDuck
  "agents issued 29x more queries than humans"; "Bain found 77% of finance leaders met unexpected agentic AI costs";
  "Cloudflare measured 57.4% of requests coming from bots"; osservabilità degli agenti consolidata (5 acquisizioni)
  [fonte: K3020].

---

## 2. Tabella dei mercati emergenti NON ancora nel registro

Legenda "Nel registro?": **No** = nuovo; **Parziale** = il registro ha un pezzo vicino (indicato).
Ultima colonna: **Sì** = un prodotto solo software costruito da Claude ci entra; **Difficile**; **No**.

| # | Mercato | Prova che cresce | Prova di carenza | Nuovi attori e soldi 2025-26 | Chi paga e quanto | Nel registro? | Per noi |
|---|---|---|---|---|---|---|---|
| 1 | **Ondata di patch ("Patchpocalypse"): applicare in fretta e senza rompere niente le correzioni delle falle trovate dall'AI** | NVD "nearly 17,500 in October ... about four times the level of a year earlier"; ">100,000 flaws ... in 2026, already more than in 2024 and 2025 combined" [K3023]; Microsoft "more than 1,200 software vulnerabilities, nearly 20 times higher" in un mese [K3038]; Patch Tuesday di luglio "627 CVEs" [K3072]; Palo Alto 75 falle in un mese contro le solite 5 (15x) [K3021, K3_calcoli] | Persone: BofA "put on 1,000 contractors to help us do the patching work ... on top of the 3,000 people" [K3055]; "nobody has funded it for this volume" [K3021]; blackout da patch fatte di fretta: NSA, banche, Microsoft 365 [K3041, K3038]; solo il 33% è "completely effective" nel distribuire e validare le patch [K3072] | Cogent "$42 million Series A", totale "$53 million" [K3035]; Reclaim "$26 million" [K3036]; Furl $10M, Emphere $2,1M, Hackuity $19M, Empirical $12M (solo titoli di ricerca, pagine non lette); Kaseya, Tanium+ServiceNow, Qualys, Automox con prodotti "autonomi" [K3070, K3072] | Banche e grandi aziende (CISO/CIO). BofA: "a couple of hundred million plus" in un trimestre per patch Mythos + antiriciclaggio (non separabili) [K3054]; BCE: piano d'azione entro il 31/10/2026 con patching "adequately staffed" [K3061]; mercato patch management $3,01 mld nel 2026 (stima Mordor, scritta prima dell'ondata) [K3070] | **No** (I5 è il VEX per il CRA, lato produttori; qui è il lato di chi applica le patch) | **Sì** (scheda K3-A) |
| 2 | **Carico degli agenti sulle piattaforme dati (Snowflake, Databricks, BigQuery, Postgres)** | MotherDuck: query degli agenti 6x → 16x → 29x quelle umane in tre mesi [K3024]; "agents created 20x more database branches & ran 50x more rollbacks" (Neon) [K3020] | Non di persone ma di controllo: solo il 13% sa attribuire i costi a ogni agente in tempo reale; il 77% ha avuto costi agentici imprevisti [K3025]; "$60,000 in three days" su una query Cortex di prova [K3028] | Espresso AI, Keebo, SELECT (già nel tema D); Revefi "AI FinOps" [K3030]; MotherDuck si vende come piattaforma "for the agentic reality" [K3024] | Capo della piattaforma dati / CFO. Dashboard Cortex da $200 a $4.000 a settimana in produzione (20x) [K3030, K3_calcoli]; Databricks Genie "free ... through January 31, 2027" [K3028] | **Parziale** (D-6 costi Snowflake, senza l'angolo agenti) | **Sì** (scheda K3-B) |
| 3 | **Migrazione crittografica accelerata dall'AI (post-quantum e "frontier AI")** | BoE/PRA: rischio "may be a risk arising from frontier AI" e non solo quantum; costo per le banche $12-25 mld (BCG) [K3060]; scadenze UE 2030/2035 [K3078 parte letta] | "only 8% of 85 EU banks had a working migration plan" (EBA, riportato da PYMNTS/FT) [K3060]; Hong Kong "2.3 out of 10" [K3060] | QIZ "$17 million in seed" [K3085]; IBM, Keyfactor (due acquisizioni), SandboxAQ (compra Cryptosense), CryptoNext, ISARA, Tychon, AppViewX, PQStation, QryptoCyber [K3086 parte letta] | Banche, governi. Spesa del settore $12-25 mld (BCG) [K3060] | **No** | **Difficile** (scheda K3-C) |
| 4 | **Commercio fatto dagli agenti (lato venditori: cataloghi "agent-ready")** | Agenti all'1,3% degli ordini del Black Friday 2026, carrello $230 contro $104 [K3016]; Accertify: agenti sul 55% dei negozi ma "under 1% of orders" [K3052]; Bain: $300-500 mld negli USA al 2030 [K3047] | Cataloghi "built for human browsing" [K3047]; servono "engineering resources and ongoing maintenance" [K3049] | ReFiBuy "$13.6M" seed [K3047]; Spangle "$15 million" (totale $21M) [K3048]; Feedonomics ACE (Dell, 7.000 prodotti) [K3049]; ShopAgentic, Nudge, Botify (solo titoli) | Brand e negozi; Spangle dichiara conversione "as much as 50%" (venditore) [K3048] | **No** (H3 aveva solo i pagamenti tra agenti) | Sì, ma PitchBook dà "GEO visibility" surriscaldato [K3007]; candidato debole |
| 5 | **Traffico dei bot e degli agenti sui siti (costi dell'origine)** | Bot al 57,4% delle richieste (Cloudflare) [K3020]; traffico agentico +45% nel Q2 2026 (DataDome) [K3057]; bot AI +300% in un anno (TollBit) [K3058] | "roughly 80% of AI crawling activity is associated with model training" e i siti pagano il server [K3058] | Cloudflare Monetization Gateway (HTTP 402) [K3020]; DataDome, TollBit [K3057, K3058] | Siti e negozi online (infrastruttura) | **No** | Debole: Cloudflare e i CDN hanno la posizione |
| 6 | **Controllo in tempo reale della spesa degli agenti** | Spesa AI delle aziende $177 mld a settembre [K3020]; il 97% si aspetta che aumenti [K3025] | Solo il 17% sa rallentare o fermare un agente al limite di spesa; solo il 6% misura sempre il costo per lavoro [K3025] | Non cercati in questo giro | CFO/CIO di aziende >$1 mld di ricavi [K3025] | **Parziale** (tema E spesa token, I4) | Sì, ma è il tema E |
| 7 | **"Sovranità" dei modelli in azienda / inferenza locale e air-gapped** | Previsione 2027 n. 2 di Tunguz [K3016]; RFS YC "Air-Gapped Economy" [K3013] | Fiducia: "distrust now extends to zero-data-retention promises" [K3016] | Non cercati | Banche, difesa, sanità | **Parziale** (H1-A, I2) | Sì: è H1-A |
| 8 | **AIOps / IT che si ripara da sola** | Sottovalutato secondo PitchBook [K3007]; Tanium+ServiceNow "60% reduction in mean time to resolution" [K3070] | Volume di log non leggibile a mano [K3007] | Kaseya "17 million endpoints"; BigPanda, Selector [K3007, K3070] | IT delle grandi aziende | **No** | Si sovrappone al n. 1 |
| 9 | **Pianificazione della supply chain con dazi incerti** | Sottovalutato secondo PitchBook [K3007] | "complexity has surpassed human scale" [K3007] | ThroughPut, RELEX, Pando [K3007] | Industria, distribuzione | **Parziale** (H2 rimborsi dazi) | Non approfondito |
| 10 | **Filiera dei data center (trasformatori, quadri, elettricisti) e permessi** | 40 referendum locali su 41 bocciati [K3016]; trasformatori "three-year lead time" [K3013] | Elettricisti, generatori, raffreddamento [K3017, K3013] | Karman $320M (titolo in K3085) | Costruttori e hyperscaler | **Parziale** (H1 n. 5, tema C) | **No** (hardware e lavoro fisico) |
| 11 | **Sicurezza degli agenti** | 21 startup tracciate da CB Insights [K3082]; Gartner: "securing AI ... $4.8 Billion in 2027" (solo titolo) | — | 7AI e altri [K3082] | CISO | **Sì** (H3) | Già valutato debole in H3 |

---

## 3. Le schede dei 3 mercati migliori per noi

Criterio: mercato nuovo (nato nel 2026), soldi già spesi, carenza dimostrata, e un prodotto solo software che si possa
pagare con un pilot fisso e poi una percentuale del risparmio o del valore **misurabile**.

### K3-A. Patch provate su una copia del server prima di installarle — **candidato forte (da testare)**

**Cosa vendiamo e a chi (una riga):** a banche, assicurazioni e fornitori di software delle banche (soprattutto in
Europa, sotto DORA e sotto la lettera BCE), un programma che per ogni patch fa una copia dei server toccati, installa la
patch sulla copia, ci fa passare il traffico vero registrato in produzione, confronta i risultati e solo se è tutto
uguale la installa a ondate con ritorno indietro automatico; pagato con pilot fisso e poi una percentuale delle ore di
test e approvazione risparmiate (misurate prima/dopo).

**Perché è un mercato emergente con carenza.**
- Cresce: oltre 100.000 CVE nel 2026 contro 48.000 nel 2025 (≥2,08x, K3_calcoli) [fonte: K3023, K3035, K3038].
  Microsoft: "each patch addresses four to five times more CVEs today than in the past" [fonte: K3072].
- Manca la capacità di applicarle: "Finding bugs has always been the cheap end of the pipeline. Triage, disclosure,
  building patches that do not break production, and getting customers to deploy them is the expensive end, and nobody
  has funded it for this volume" [fonte: K3021]. BofA ha aggiunto 1.000 contractor ai suoi 3.000 (+33%) [fonte: K3055].
- Le patch fatte in fretta rompono i servizi: "Emergency patches go into core infrastructure within hours, often without
  the full testing cycle" [fonte: K3038]; Nadella ha attribuito i blackout di Microsoft 365 alla fretta di applicare
  patch [fonte: K3041]; Palo Alto: "unintended consequences of patching and configuration changes" [fonte: K3023].
- Gli enti lo chiedono per iscritto: BCE "accelerate vulnerability and patch management at scale" e "ICT change
  management arrangements that enable rapid, risk-based remediation while maintaining operational stability", piano
  entro il 31/10/2026 [fonte: K3061]; FS-ISAC "Build or optimize automated test harnesses to embed, automate, and test
  every code change or deployment" [fonte: K3069]; NCSC "prepare to patch quickly, more often, and at scale" [fonte: K3066].
- Non è un picco di un mese: "The current bug hunt has no deadline, because AI models keep getting better" [fonte:
  K3023]; CERT-EU: "Enterprise patch management cycles typically run 30 to 60 days, and responsible patching requires
  testing, staging, and rollback planning that cannot be safely shortcut" [fonte: K3067].

**(1) Chi lo vende già e quanto bene.**
- **Reclaim** ($26M): "PIPE (Productivity Impact Prediction Engine), a simulation engine that predicts the operational
  and business impact of a proposed security change before it is deployed" [fonte: K3036]. Prevede, non prova sul vero.
  Dichiara "90% reduction in manual effort" (numero del venditore) [fonte: K3036].
- **Cogent** ($53M in totale): decide chi deve correggere cosa e lo instrada; "Many start cautiously ... while humans
  retain the final remediation step"; "dozens of Fortune 1000 and Global 2000 enterprise customers" (venditore)
  [fonte: K3035]. Non prova le patch.
- **CyDeploy** (finalista Disrupt 2025): "digital twin" costruito registrando cosa fanno gli utenti sullo schermo; gli
  amministratori eseguono "functional test scripts" [fonte: K3043]. Soldi raccolti: non letti (pagine bloccate).
- **Piattaforme di patch** (Automox, Action1, Ivanti, Kaseya, Tanium+ServiceNow, Qualys): distribuiscono in modo
  "autonomo"; Mordor scrive che lo spazio aperto è proprio "compatibility prediction before deployment" [fonte: K3070].
- **TuxCare/KernelCare**: patch del kernel senza riavvio, testate nel loro laboratorio con il Linux Test Project ("at
  least 4 hours/kernel"), non sul carico del cliente [fonte: K3081].
- **HackerOne Validation**: conferma se una falla è sfruttabile, non se la patch rompe qualcosa [fonte: K3022].
- Zerto ha una pagina "Patch testing with no impact on production" (bloccata, K3044): **non verificato** cosa fa.

**(2) I clienti se lo fanno in casa?** In parte, e male: BofA ha risposto con persone, non con uno strumento [fonte:
K3054]; FS-ISAC chiede alle banche di costruirsi i banchi di prova [fonte: K3069]; "Test environments rarely mirror
production" [fonte: K3079]; un direttore IT aspetta "three- to six-month wait time before they deploy patches, just in
case" [fonte: K3072]. Pezzi open source per copiare processi e ripetere traffico esistono [deduzione, non verificato in
questo giro quali e quanto maturi].

**(3) Chi paga e quanto.** Il CIO/CISO della banca; il regolatore lo obbliga a riferire [fonte: K3061]. Cifre lette:
BofA "a couple of hundred million plus" in un trimestre, insieme ai costi antiriciclaggio [fonte: K3054]; le grandi
banche promettono spesa "unconstrained" in sicurezza (titolo, K3039); costo di una migrazione crittografica affrettata
$25 mld contro $12 mld (BCG, K3060) mostra l'ordine di grandezza dei costi IT "di fretta". **Quanto spende una banca
media per testare le patch: non trovato.** Il risparmio misurabile è: ore di test e approvazione per patch × costo
orario (interni o contractor); i blackout evitati valgono di più ma sono difficili da contare in modo verificabile
[deduzione].

**(4) Difendibile contro "lo rifaccio con Claude e open source"?** Medio-alto [deduzione]. Una banca con Claude può
fare una copia di un'applicazione e ripetere un po' di traffico. Difficile da rifare: copiare servizi con stato
(database che scrivono, chiamate verso l'esterno, licenze) senza effetti collaterali; confrontare risposte "rumorose"
(orari, identificativi casuali); farlo su centinaia di server ogni settimana; la traccia per l'audit DORA; e soprattutto
**la base di dati condivisa tra clienti su quale patch ha rotto cosa** (FS-ISAC chiede proprio di "developing and testing
remediations prior to vulnerability disclosures" insieme [fonte: K3069]): più clienti, più valore, un effetto rete che
un singolo cliente non ha.

**Il modo diverso (stile Olix).** Gli altri **prevedono** (Reclaim), **instradano** (Cogent) o **distribuiscono**
(Automox, Tanium). Noi **proviamo sul vero**, su una copia, con il traffico vero, e ci facciamo pagare sulle ore tolte.
Siamo neutrali: il CEO di BofA ha detto "we've got to be mindful that the people doing the software development are
the people trying to sell us the services" [fonte: K3055]; noi non vendiamo né il modello che trova le falle né lo
scanner. Legame con Fenvix [deduzione]: fare molte copie di server quasi uguali costa RAM; togliere la memoria uguale
tra le copie (tema I1/J1) è esattamente il saper fare di Fenvix.

**Perché i concorrenti non lo fanno già?** [deduzione] (a) Il mercato ha 8 mesi (Mythos è di aprile 2026 [fonte:
K3023]). (b) Copiare la produzione chiede accesso profondo (hypervisor, rete), che allunga la vendita: Reclaim ha scelto
la simulazione e Cogent "sits on top" degli strumenti esistenti [fonte: K3035] per vendere più in fretta. (c) Questo è
anche il rischio: se il cliente non ci dà quell'accesso, il prodotto non funziona. Va testato con un cliente vero.

**Cosa andrebbe testato per dimostrare che funziona (tutto gratis, su questa macchina):**
1. Prendere 2-3 pile open source (per esempio web app + Postgres) e 10-20 aggiornamenti reali che in passato hanno
   rotto qualcosa (dai bug tracker pubblici). Misura: quante rotture la copia + traffico ripetuto trova; quanti falsi
   allarmi; quanto tempo per patch.
2. Costo della copia: RAM e tempo per copiare un server con memoria; quanto si risparmia condividendo la memoria uguale
   tra copie (riuso dei risultati Fenvix).
3. Solo dopo: un pilot con un fornitore di software delle banche (segmento che FS-ISAC mette sotto pressione [fonte:
   K3068]) – passo che richiede il sì di Mirko.

**Esito: candidato forte, da testare.** Soldi veri e in crescita, carenza scritta dai regolatori, concorrenti che
provano la domanda ma fanno un'altra cosa.

### K3-B. Strato tra gli agenti e il magazzino dati, pagato sul risparmio — **candidato medio-debole**

**Cosa vendiamo e a chi:** a chi ha agenti che interrogano Snowflake/Databricks/BigQuery/Postgres (via MCP, text-to-SQL,
Genie, Cortex), un intermediario che risponde da solo alle domande sullo schema, unisce le query quasi uguali che gli
agenti mandano a raffica, risponde alle query piccole da una copia locale e tiene spento il calcolo nelle pause; pilot
fisso poi percentuale del risparmio in bolletta.

**Prove.** Gli agenti fanno "29 times more queries", "median delay between queries for agents is 4 seconds, but 60
seconds for humans", "The median query by an agent only scans 7000 rows of data vs. 200,000 by humans" [fonte: K3024]:
traffico a raffica, piccolo, ripetuto. MotherDuck stesso: "Can your system [scale down] in between those bursts ... or
do you have a cluster that is running even when the agent is 'Razzmatazzing'?" [fonte: K3024]. a16z (dic 2025):
agent-speed workloads "To a legacy database ... looks like a DDoS attack" [fonte: K3083, letta in parte]. Il conto
arriva: Genie gratis fino al 31/01/2027 [fonte: K3028].

**(1) Chi lo vende già.** Espresso AI: "We only charge for savings", fino al 70% su Snowflake e Databricks [fonte:
K3074] (stesso modello di prezzo nostro: concorrente diretto). Keebo, SELECT (tema D-6). Revefi: monitoraggio dei costi
agentici [fonte: K3030]. Databricks insegna a costruire una cache semantica (57% di colpi in un test) [fonte: K3088].
**(2) In casa?** Sì, in parte: limiti di iterazioni, cache, modelli più piccoli sono configurazioni consigliate da
Revefi [fonte: K3030] e Databricks [fonte: K3088].
**(3) Chi paga e quanto.** Capo piattaforma dati/CFO. Casi letti: $60.000 in tre giorni; una funzione AI in un job di
test da $850.000 l'anno [fonte: K3028]; dashboard 20x più cara in produzione [fonte: K3030]. Bilancio tipico di un
cliente: non trovato in questo giro (il tema D ha l'esempio 0,5-1 M$/anno di Snowflake).
**(4) Difendibile?** Basso-medio: la cache è nota; Espresso può aggiungere la parte agenti in poco tempo [deduzione].
**Il modo diverso:** lavorare sul lato agente (forma del traffico) invece che sulle impostazioni del magazzino; è lo
stesso principio di Fenvix ("liberare le risorse mentre l'agente aspetta") applicato al calcolo dei dati [deduzione].
**Perché Espresso non lo fa?** Non verificato: forse lo fa già (la home non lo dice [fonte: K3074]).
**Cosa testare:** su un dataset pubblico, registrare sessioni di un agente text-to-SQL (Claude) e misurare quante query
sono duplicate o rispondibili dallo schema/una copia locale (DuckDB), e quanto tempo il magazzino resterebbe acceso
inutilmente tra le raffiche.
**Esito: candidato medio-debole.** Il mercato c'è e il momento (febbraio 2027) è buono, ma c'è un concorrente forte con
il nostro stesso modello di prezzo e il vantaggio è copiabile.

### K3-C. Inventario e migrazione della crittografia per le banche — **candidato debole per noi**

**Cosa vendiamo e a chi:** a banche europee, un programma che trova dove e come si usa la crittografia (codice,
configurazioni, traffico) e prepara il piano di migrazione chiesto dai regolatori.
**Prove:** "only 8% of 85 EU banks had a working migration plan"; costo $12-25 mld [fonte: K3060]; la BCE annuncia una
lettera a parte sulla crittografia [fonte: K3061]; EBA: prepararsi ora, inventario crittografico tra i fattori chiave
[fonte: K3077, K3078 parte letta].
**(1) Chi lo vende:** molto affollato: IBM, Keyfactor (ha comprato InfoSec Global e CipherInsights), SandboxAQ (ha
comprato Cryptosense), CryptoNext, ISARA, Tychon, AppViewX, PQStation, QryptoCyber [fonte: K3086, parte letta]; QIZ
"$17 million in seed" con Bessemer [fonte: K3085].
**(2) In casa:** IBM ha reso open source un toolkit CBOM [fonte: K3086].
**(3) Chi paga:** la banca, per obbligo; ma il valore è "conformità", non un risparmio da dividere [deduzione].
**(4) Difendibile:** basso per noi: i grandi hanno integrazioni e fiducia.
**Esito: debole per il nostro modello di vendita** (non c'è un risparmio misurabile da dividere). Non scartato: resta
in tabella.

---

## 4. Quale tra i tre e perché (in breve)

K3-A è l'unico che ha insieme: mercato nato nel 2026 e in crescita (≥2x CVE in un anno), carenza scritta dai regolatori
(BCE, NCSC, FS-ISAC, CERT-EU), soldi già spesi (BofA, round da $26-53M), concorrenti che **non** fanno la stessa cosa
(prevedono o instradano), un risparmio misurabile (ore di test e approvazione) e un legame con quello che abbiamo già
costruito (copie di server e memoria condivisa). Rischio principale: l'accesso profondo ai server del cliente.

---

## 5. Cosa non ho potuto verificare

- **a16z Big Ideas 2027**: non uscito o non trovato (due ricerche, solo l'edizione 2026). **CB Insights Tech Trends
  2027**: non trovato (solo 2026 e il rapporto early-stage di febbraio 2026). **Sequoia 2027**: nessun testo di
  previsioni; solo l'intervento di Grady (K3015).
- **Lightspeed, Index, Balderton**: nessuna tesi 2026 trovata con una ricerca combinata. **Accel**: trovato solo
  Globalscape 2025 (K3011), non il 2026. **PitchBook**: letto l'outlook AI 2026 (scritto a dic 2025); gli Emerging Tech
  Indicator del 2026 non trovati (solo il racconto di Fortune sul Q4 2025, K3008).
- **Atomico**: il PDF intero è dietro un modulo; letti sito e articoli. **Dealroom**: il rapporto AI Europa 2026 è
  bloccato (403); numeri di settore solo da Tech.eu H1 2026.
- **K3-A**: quanto spende una banca media per testare le patch; quanti fornitori di software delle banche ci sono in
  Europa; cosa fa davvero Zerto per il "patch testing" (pagina bloccata); soldi raccolti da CyDeploy, Furl, Emphere
  (pagine bloccate); quali strumenti open source di copia e ripetizione del traffico sono maturi.
- **K3-B**: se Espresso AI o Keebo già trattano il traffico degli agenti; quanto pesa il traffico agentico sulla
  bolletta di un cliente tipico.
- **K3-C**: la cifra "8% di 85 banche" l'ho letta in PYMNTS che cita il FT, non nel documento EBA (letto solo in parte).
- **Tutte le cifre dei venditori** (Reclaim -90% lavoro manuale, Cogent -97% tempo, Spangle +50% conversione, Espresso
  -70%) non sono verificate.
- Molti fatti (Mythos, blackout di novembre 2026, IPO di Anthropic) li riportano più fonti giornalistiche concordi; non
  li ho controllati alla fonte primaria, tranne la lettera BCE, NCSC, CERT-EU e FS-ISAC (lette intere).
