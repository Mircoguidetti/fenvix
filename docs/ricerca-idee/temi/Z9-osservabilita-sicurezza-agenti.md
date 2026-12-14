# Z9 – Valutazione, osservabilità e sicurezza degli agenti AI (giro Z, secondo passaggio, 14/12/2026)

Ricercatore: istanza di Claude, prefisso Z9. Regole: `istruzioni-giroZ-nuovo-filtro.md` e `istruzioni-ricercatori.md`.
Punto di partenza: schede `Z3-sicurezza-regole-agenti.md`, `Z4-strumenti-sviluppo-agenti.md` (parte 3) e i rilievi del
giro 4 nel memo `strumenti-agenti-copia-14-12.md` (SecNumCloud, spesa AgID Z3052, ACN).

## Pagine

**Lette per intero (47 nuove):** Z9001, Z9003, Z9004, Z9005, Z9006, Z9007, Z9008, Z9009, Z9012, Z9013, Z9014, Z9016,
Z9017, Z9018, Z9019, Z9020, Z9021, Z9022, Z9023, Z9024, Z9025, Z9026, Z9027, Z9028, Z9029, Z9030, Z9031, Z9032, Z9033,
Z9034, Z9035, Z9036, Z9037, Z9038, Z9039, Z9040, Z9041, Z9042, Z9043, Z9044, Z9046, Z9047, Z9048, Z9050, Z9051, Z9052,
Z9053. Note: in molte pagine (SiliconANGLE, Fortune, Datadog, JFrog, AWS) la gran parte del testo è menu: letto anche
quello. Z9035 (AWS) ha la seconda metà uguale alla prima in italiano. Z9050 (piano gare Consip, PDF) è quasi tutto
tabelle: lette tutte. Z9017 (trascrizione Datadog, 10.000 parole) letta tutta.

**Totale: 47.** **Bloccate (6):** Z9002 (Constellation, 403), Z9010 (FourWeekMBA su Arize, 403), Z9011 (FourWeekMBA su
LangChain, 403), Z9015 (WebProNews su LangChain, 403), Z9045 (Techzine su Lakera, 403), Z9049 (Tom's Hardware sulle
linee guida AgID, 403).

**Riprese dal primo passaggio (rilette solo nelle righe citate, non contate):** Z3026 r.255-265, Z3027 r.80-86,
Z3050 r.40-60, Z3051 r.38-52, Z3052 r.30-42 e r.325-345. Citate senza rileggerle (fatti già controllati nel primo
passaggio): Z3004, Z3010, Z3011, Z3022, Z3036, Z3038, Z3043, Z4048, Z4050.

**Ricerche WebSearch usate:** 28 su 40. **Calcoli:** `calcoli/Z9_calcoli.py` → `Z9_calcoli.out`, rifatti in modo
indipendente in `calcoli/Z9_calcoli.awk` → `Z9_calcoli_awk.out` (stessi numeri).

---

## Cosa vendiamo e a chi (una riga, vale per tutto il file)

Uno strumento per **valutare, osservare e controllare gli agenti AI** (tracce, prove prima del rilascio, controlli in
produzione), **installato e mantenuto nei server del cliente o in un cloud qualificato**, per clienti europei regolati
(PA italiana, Stato francese, ospedali tedeschi, banche UE). Ogni numero fuori da questa riga non conta.

## Risposta breve

- **Il mercato paga (punto 1): sì, provato.** Dynatrace ha pagato Arize 915 M$ (815 M$ in contanti) [Z9008 r.25];
  dalla guida di Dynatrace Arize vale circa **40 M$ di ARR** [deduzione da Z9009 r.203-216; `Z9_calcoli.out` §1, due
  metodi: 40 e 41 M$], cioè circa 20-23 volte l'ARR. LangChain aveva 16 M$ di ARR a luglio 2025 [Z9016 r.61-64] e
  LangSmith ha 7.000 clienti [Z9016 r.36]. Datadog: più di 4 miliardi $ di ARR e un cliente che **sostituisce un
  prodotto separato con Datadog LLM Observability** [Z9017 r.321]. Braintrust: "many hundreds" di clienti, flusso di
  cassa positivo [Z9001 r.536-542], valutata 800 M$ [Z9001 r.578].
- **Il prodotto vero richiede anni (punto 2): sì, provato.** Dalla fondazione all'acquisto o al round grande: da 23 a
  100 mesi, mediana 36 [`Z9_calcoli.out` §2]. Langfuse ha messo 23 mesi a passare dalla prima versione su Postgres alla
  v3 su ClickHouse, Redis e S3, con l'API che arrivava a 50 secondi di risposta e tempi "misjudged" [Z9019 r.13, r.36,
  r.182]; nel 2026 ha rifatto di nuovo il modello dei dati (v4) [Z9020 r.11-15].
- **Il cliente non se lo fa in casa, anche per la manutenzione (punto 3): sì, con prove.** Il fondatore di Braintrust
  l'aveva costruito in casa due volte (Impira, Figma) [Z9001 r.164-178]; Notion e Zapier sono passati a Braintrust
  dopo strumenti fatti a mano ("dark ages", "ad hoc") [Z9006 r.49, r.56]; un hedge fund ha lasciato il suo stack open
  source perché "operationally unsustainable" [Z9017 r.322]. Langfuse stesso scrive: "The software is free under the MIT
  license; operating it is not" [Z9047 r.51].
- **L'angolo servito male (punto 4):** il più forte è **l'installazione gestita nei server del cliente regolato**:
  Langfuse "does not operate installations on customer infrastructure" [Z9027 r.47], e chi si installa Langfuse deve
  migrare dalla v3 alla v4 (cambi che rompono SDK, API, valutatori) **prima che finiscano le patch di sicurezza della
  v3, a fine gennaio 2027** [Z9020 r.16, r.29-33]. Poi, più deboli: PA italiana con qualifica ACN di livello alto
  (oggi Dynatrace ha solo QC1, dati ordinari [Z9031 r.35]) e Stato francese con SecNumCloud (esclude per regola i
  fornitori con casa madre americana [Z3026 r.262]).
- **Sicurezza degli agenti (Lakera, Zenity, Noma…):** il mercato paga (acquisti per 159-635 M$, primo passaggio), ma
  non ho trovato un angolo con una regola o una manutenzione pesante che i grandi non servano già: banche servite (Arize,
  Giskard, Zenity), Europa servita (Giskard, NeuralTrust, Mindgard, Galtea, Principled Intelligence).

---

## Prodotto 1 – Valutazione e osservabilità degli agenti (Arize, Braintrust, LangSmith, Langfuse, Galileo, Datadog)

### Punto 1. Il mercato paga

| Azienda | Cosa è provato | Fonte |
|---|---|---|
| Arize (fondata 2020) | Acquistata da Dynatrace per 915 M$ (circa 815 M$ in contanti), chiusa l'1/10/2026; ARR non dichiarato; aggiunge circa 200 punti base alla crescita dell'ARR di Dynatrace → **circa 40 M$ di ARR** | Z9008 r.13, r.25, r.28; Z9009 r.67-68, r.203-216; Z9007 r.77; [deduzione] `Z9_calcoli.out` §1 |
| Datadog LLM Observability | Datadog: ARR oltre 4 G$; 26 prodotti, 5 sopra 100 M$ (non dice quali); 6.500 clienti mandano dati di integrazioni AI (80% dell'ARR); gli span verso LLM Observability quasi triplicati in un trimestre; un cliente "will replace a stand-alone tool with Datadog LLM Observability"; primo piano a pagamento 160 $/mese per 100K span | Z9017 r.263-265, r.314, r.317, r.321; Z9001 r.508 |
| LangChain / LangSmith | 16 M$ di ARR a luglio 2025 (ARR Club); 7.000 clienti LangSmith; serie C da 300 M$ a 3 G$ (13/11/2026); 435 dipendenti; il self-hosted "priced at a premium" per finanza e sanità | Z9016 r.33-36, r.61; Z9012 r.81, r.85, r.114 |
| Braintrust (agosto 2023) | Serie B 80 M$ a 800 M$ (feb. 2026); "many hundreds" di clienti, flusso di cassa positivo; nel 2024 contratti da "tens of thousands of dollars and sometimes more than $100,000"; Pro 249 $/mese | Z9001 r.536-542, r.578-592, r.518; Z9006 r.30 |
| Galileo (2021) | Comprata da Cisco (annuncio 9/4/2026), prezzo non dichiarato; 68,1 M$ raccolti | Z9018 r.55-72; Z9001 r.470-473 |
| Langfuse (YC inverno 2023) | Comprata da ClickHouse (16/1/2026), prezzo non dichiarato; aveva raccolto solo 4 M$; "50,000+ companies", 21 delle Fortune 50 (numeri del venditore) | Z9005 r.55-69; Z9001 r.495-496; Z9025 r.19 |
| Weights & Biases (2017) | CoreWeave, circa 1,7 G$ (maggio 2025) | Z9001 r.412-423 |

Il numero più solido è Arize: viene da un bilancio quotato (guida dell'ARR), non da una stima. Il resto sono
dichiarazioni o raccolte.

### Punto 2. Il prodotto vero richiede mesi o anni

- **Tempi dei leader** [`Z9_calcoli.out` §2]: W&B 100 mesi, Arize 81, Galileo 63, LangChain 49, Langfuse 36 (23 fino
  alla v3), Braintrust 30, Noma 30. Minimo 23, mediana 36.
- **Langfuse, la storia scritta dagli ingegneri:** v0 su Postgres nel 2023; a metà 2023 l'API di ingestione arrivava a
  50 secondi [Z9019 r.36]; per rendere più veloci le letture hanno dovuto passare a ClickHouse, dove "every row update …
  is an immensely expensive operation" e cambiare lo schema "could take days" [Z9019 r.78, r.142]; v3 stabile a dicembre
  2024 con 4 servizi di archivio (Postgres, Redis, ClickHouse, S3) [Z9019 r.150-163]; "we often misjudged timelines …
  key personnel were often distracted by ongoing incidents" [Z9019 r.182]. Nel 2026 la v4 rifà il modello dei dati
  [Z9020 r.11-15]. Cioè: **tre architetture in tre anni**, con un prodotto usato da decine di migliaia di aziende.
- **Braintrust:** si è scritta un database suo (Brainstore) perché una traccia tipica pesa 10 MB e al 90° percentile
  decine di GB (dati dell'azienda) [Z9001 r.296-305].
- **Dynatrace**, un'azienda da 2,2 G$ di ARR [Z9009 r.57], ha comprato invece di costruire: è "a category Dynatrace has
  not developed internally to a comparable depth", e Arize porta "several years of specialization" [Z9007 r.90, r.101].
- **Cosa manca ai cloni open source:** il clone esiste ed è gratis (Langfuse MIT, Arize Phoenix) [Z9026 r.93-97;
  Z9007 r.47-49]. Quello che manca è **chi lo fa girare**: lo dice Langfuse (sotto, punto 3).

### Punto 3. Il cliente non se lo fa in casa (e la manutenzione pesa)

- **Chi l'ha fatto in casa e poi ha comprato:** Impira e Figma avevano costruito in casa gli strumenti di valutazione
  [Z9001 r.164-178]; Notion ("it felt like we were in the dark ages") e Zapier (controlli "ad hoc") sono passati a
  Braintrust [Z9006 r.49, r.56].
- **Manutenzione come difesa, detta dal prodotto open source stesso:** "Self-hosting means operational work … You deploy,
  monitor, upgrade, and scale Postgres, ClickHouse, Redis, blob storage" [Z9047 r.35]; "ClickHouse needs an owner. Disk
  growth, retention, and version upgrades are where most of the operations time goes" [Z9047 r.45]; "Without an owner,
  choose Cloud" [Z9047 r.40]; "operating it is not [free]" [Z9047 r.51].
- **Il passaggio v3 → v4 di Langfuse (in corso ora):** patch di sicurezza per la v3 solo fino a fine gennaio 2027
  [Z9020 r.16]; con la v4 smettono di funzionare gli SDK vecchi, le API di lettura e scrittura, i valutatori "legacy" e le
  esportazioni [Z9020 r.29-33]; servono circa 3 volte lo spazio disco di ClickHouse per il ricalcolo dei dati storici
  [Z9020 r.23]; se una migrazione di fondo della v3 non è finita, la v4 "permanently delete[s] the rows" [Z9020 r.163].
  Questo è esattamente il lavoro che un cliente regolato con Langfuse in casa deve fare nelle prossime 6 settimane.
- **Datadog:** un hedge fund con "thousands of on-prem host" sostituisce il suo stack open source perché è diventato
  "operationally [un]sustainable" [Z9017 r.322]; anche gli hyperscaler, che "have a culture of building everything
  themselves", comprano Datadog [Z9017 r.371 e seguenti].
- **Contro (onesto):** chi ha già una piattaforma dati se lo tiene in casa a poco ("Adding Langfuse to a well-run
  Kubernetes and data setup costs little extra") [Z9047 r.52]; l'ospedale universitario di Lipsia si è fatto in casa
  una piattaforma AI nel suo centro dati [Z9043 r.77]; chi ha cambiato strumento lamenta il costo di migrazione, non il
  costo di manutenzione [Z9021 r.47-76]; un articolo dice "70% cheaper" di Langfuse, ma è del fondatore del concorrente
  [Z9024 r.173, r.189]: non lo uso.

### Punto 4. Angoli serviti male, con chi c'è dentro

Vedi la sezione "Angoli" più sotto (A-F): vale per questo prodotto e per il prodotto 2.

---

## Prodotto 2 – Sicurezza degli agenti (Lakera, Protect AI, Prompt Security, Zenity, Noma)

### Punto 1. Il mercato paga
- Acquisti del primo passaggio: Protect AI 634,5 M$ [Z3011], Prompt Security 159,3 M$ [Z3004], Lakera circa 190 M$
  netti [Z3010].
- Zenity: serie C da 125 M$ (3/8/2026), 185 M$ raccolti in tutto, 230 dipendenti, clienti nei settori regolati,
  SoftBank è insieme investitore e "one of its biggest customers"; valutazione e profitti non dichiarati [Z9036 r.63-65;
  Z9037 r.65, r.84]. Ricavi "tripled" in ciascuno degli ultimi due anni (dichiarazione, primo passaggio) [Z3038].
- Noma (fondata 2023): serie B 100 M$ (31/7/2025) a circa 400 M$ secondo "sources"; ARR cresciuto "more than 1,300%"
  in un anno, "dozens of customers" [Z9013 r.40-42; Z9014 r.61]. Nessun ARR in dollari.
- Mindgard: serie A 30 M$ (agosto 2026), "non specifica neppure ricavi, numero di clienti" [Z9040 r.5, r.14].

### Punto 2. Mesi o anni
- Noma: 2023 → serie B a luglio 2025 (30 mesi) [Z9013 r.40-42]. Zenity mette al centro un laboratorio di ricerca che
  trova vulnerabilità e "directly feeds back into our product" [Z9037 r.86-88]: è un lavoro continuo, non una
  versione base. Lakera aveva come difesa i dati del gioco Gandalf (primo passaggio, H3012).
- Contro: SentinelOne dà alla tecnologia di Prompt una vita utile di 2 anni (primo passaggio, Z3004): la tecnologia
  invecchia in fretta, quindi va rifatta di continuo. Può essere letto in due modi: barriera (chi non investe resta
  indietro) o debolezza (il vantaggio dura poco). [deduzione]

### Punto 3. In casa?
- Gli strumenti base sono gratis (Promptfoo, LLM Guard, NeMo Guardrails, primo passaggio). Una prova di "manutenzione
  pesante" paragonabile a quella di Langfuse **non l'ho trovata** per la sicurezza degli agenti.

### Punto 4. Angoli
- Nessuno trovato con prove: le banche hanno già Zenity (settori regolati) [Z9036 r.65], Giskard (BPCE, BNP Paribas,
  AXA) [Z9023 r.44, r.127], Arize (mappa DORA) [Z9034 r.65, r.99]. Europa: Giskard (Francia, dal 2021), NeuralTrust
  (Barcellona, ISO 27001, opzioni on-prem) [Z9033 r.170, r.234], Mindgard (Londra/Boston) [Z9040 r.16], Galtea
  (Barcellona, 2,7 M€ seed) [Z9039 r.159], Principled Intelligence (Roma, 2025, 1,85 M€) [Z9038 r.47-48].

---

## Angoli (per il prodotto 1, con il prodotto 2 dove serve)

### A. Installazione gestita nei server del cliente regolato (on-prem, PSN, cloud sovrano) — **il più forte**

- **Cosa manca oggi:** Langfuse open source si installa gratis, ma "Langfuse does not operate installations on customer
  infrastructure … Backups, monitoring, endpoint security, and IAM hygiene remain your responsibility" [Z9027 r.47].
  L'Enterprise in casa è "Bundled with ClickHouse Cloud, ClickHouse BYOC, or ClickHouse Private … Langfuse pricing is
  additive to your ClickHouse commercial plan" [Z9026 r.113-115]: per avere supporto devi comprare anche ClickHouse.
  Il livello "Government" (air-gapped, FIPS) è su "ClickHouse Government" [Z9026 r.128, r.407].
- **Chi c'è dentro, con cosa fa e da quando:**
  - Langfuse/ClickHouse: self-host Enterprise con supporto, ma il cliente opera (sopra); dal 2026 sotto ClickHouse.
  - LangSmith: self-hosted su Kubernetes solo Enterprise, prezzo a parte [Z9053 r.29; Z9012 r.114]; ibrido con dati nel
    VPC del cliente [Z9053 r.23-26].
  - Braintrust: "hosted, hybrid, or on-premises deployment" solo Enterprise; il "data plane" nel cloud del cliente
    [Z9001 r.335, r.530]. Nel maggio 2026 ha avuto un accesso non autorizzato a un account AWS con le chiavi dei clienti
    [Z9001 r.694-695]: argomento per chi vuole tutto in casa.
  - Arize: Phoenix open source "locally in a VPC or on-prem" [Z9034 r.65].
  - Datadog: "cloud prem" annunciato, non GA a maggio 2026, "today, it's not the largest part of the market" [Z9017
    r.452].
  - Integratori di sistema che gestiscono Langfuse in casa per conto del cliente: **cercati, non trovati** (1 ricerca).
- **Perché il leader non lo serve:** Langfuse vende cloud o licenza+ClickHouse; gestire installazioni una per una è un
  lavoro di servizio che non scala per un'azienda prodotto [deduzione]. Datadog sta arrivando (cloud prem).
- **Il modo diverso (non il prezzo):** "Langfuse/Phoenix gestito nei tuoi server": installazione, migrazioni (v3 → v4
  ora), aggiornamenti, backup, dimensionamento di ClickHouse, con un registro delle prove per il revisore (AI Act, ISO
  42001 chiesta dalle linee guida AgID [Z9048 r.134]). Il codice è open source: il valore è la manutenzione, che è
  proprio la difesa che chiede Mirco.
- **Cosa lo chiuderebbe:** ClickHouse Private o Datadog cloud prem diventano semplici; i clienti adottano il cloud UE
  di Langfuse (Irlanda) [Z9027 r.13-21]; il modello di vendita "percentuale del risparmio" è difficile qui (vedi domande).

### B. PA italiana (qualifica ACN)

- **La domanda c'è, con soldi:** 45 enti centrali, 120 progetti IA, valore medio circa 3,2 M€ (in tutto circa 384 M€,
  non annuo) [Z3052 r.39-41, r.335; `Z9_calcoli.out` §5]. Consip ha in programma la gara "Soluzioni integrate per
  l'Intelligenza Artificiale" (bando previsto nel IV trimestre 2026, contratti attivi nel 2027) e una "Acquisizione
  Sistemi di AI" per una singola amministrazione [Z9050 r.232, r.717]. AgID ha **adottato** le Linee guida per
  l'adozione di IA nella PA (Determinazione n.169 del 9/11/2026), con modello PDCA su ISO/IEC 42001 e misure contro
  attacchi specifici all'IA [Z9048 r.127-140]. La bozza sul procurement che chiedeva registro, lista delle azioni e
  arresto (primo passaggio, Z3030) **resta una bozza**: versione finale non trovata.
- **Chi c'è dentro:**
  - **Dynatrace**: qualificata **QC1** dall'ACN (23/10/2025), solo "ordinary data" [Z9031 r.8, r.35]; dall'1/10/2026
    possiede Arize [Z9009 r.67-68]; ISTAT compra già Dynatrace per 924.490,88 € (primo passaggio, Z4048). È il
    concorrente più vicino in questo angolo.
  - AWS: QC2 per 228 prodotti dal 15/4/2024 [Z9035 r.~180-190]; CyberArk: QC1 per due SaaS [Z9052 r.~60-70].
  - Almawave (gruppo Almaviva, quotata): piattaforma AIWave, 400+ clienti tra PA, banche, sanità (scritto da un
    concorrente, Knowlee) [Z9030 r.10]. Che faccia valutazione o osservabilità degli agenti: non dichiarato.
  - Principled Intelligence (Roma, 2025, 1,85 M€): controllo e valutazione degli agenti, anche on-prem, piloti in banche,
    assicurazioni e PA [Z9038 r.47-61].
  - Langfuse, LangSmith, Braintrust, Datadog nel catalogo ACN: **non trovati** (catalogo dietro un'app, primo passaggio).
- **Il buco:** nessun prodotto di valutazione/osservabilità di agenti con **QC2 o superiore** (dati critici) trovato.
  Ma Dynatrace può chiederla come l'ha chiesta AWS [deduzione].
- **Dove sta la difesa:** la qualifica (mesi di certificati ISO + 60-90 giorni di istruttoria, primo passaggio) più la
  manutenzione dell'angolo A. Da sola la qualifica non esclude nessuno.

### C. Stato francese (SecNumCloud) — rilievo del giro 4

- **La regola esclude i leader americani:** "une entreprise dont la maison mère relève du CLOUD Act ne peut être
  qualifiée en direct" [Z3026 r.262]; soci fuori UE al massimo 24% da soli e 39% insieme [Z3027 r.83-85]. Ne restano
  fuori Datadog, Dynatrace con Arize, LangChain, Braintrust, Cisco con Galileo; Langfuse ora è di ClickHouse, Inc.
  [Z9025 r.29, r.40] (che ClickHouse, Inc. sia soggetta al CLOUD Act: **non verificato**, è una società "Inc.").
- **Soldi:** 55 M€ di ordini a fornitori SecNumCloud via UGAP [Z3050 r.50-52]; sovrapprezzo 20-50% [Z3026 r.258] →
  9-18 M€ di quei 55 sono "sovranità" [`Z9_calcoli.out` §6]. Spesa per valutare o controllare agenti: **non trovata**.
- **Chi c'è dentro, con cosa fa e da quando (aggiorna il primo passaggio):**
  - NumSpot: IaaS **qualificata SecNumCloud dal 1/9/2026** [Z9029 r.72] (nel primo passaggio era "en attente"); a giugno
    2026 aveva già avviato gli audit della fase J2 per i servizi PaaS "Kubernetes managé, PostgreSQL, **observabilité
    et IA**", con "contrôle des flux, des logs" per l'IA; primo cliente Caisse des dépôts [Z3051 r.45-49]. **È il
    concorrente diretto dell'angolo.**
  - OVHcloud (SNC Cloud Platform, 1/9/2026) e Orange (Cloud Avenue SecNum, seconda qualifica 7/10/2026, con GPU):
    infrastruttura, non valutazione [Z9029 r.72-80; Z9028 r.48-56]. Nuovo referenziale SecNumCloud 3.2 approvato con
    arrêté del 12/8/2026 [Z9028 r.61].
  - Mistral AI Studio: tracce, valutazioni offline e online, ma "Public Preview", solo Enterprise, tracce tenute 30
    giorni [Z9042 r.10, r.21]; qualifica SecNumCloud di Mistral: **non verificata**.
  - Giskard (Francia, 2021): red teaming e valutazione per AXA, BNP Paribas, Michelin, BPCE; raccolti 1,5 M€ più 6 M€ di
    fondi pubblici [Z9023 r.90-127]; qualifica SecNumCloud: non dichiarata.
  - Lo Stato si fa anche in casa (Albert API con LLM-as-a-judge, primo passaggio Z4050).
- **Tempo per entrarci:** 18-30 mesi [Z3026 r.260]. Per un fondatore solo non è fattibile all'inizio; fattibile solo
  come software installato **sopra** un cloud già qualificato (OVH, NumSpot, Orange), se il cliente accetta che il
  software in casa sua non sia un "servizio cloud" da qualificare [deduzione, non verificata con ANSSI].

### D. Sanità tedesca (C5)

- **La regola:** gli ospedali devono usare solo fornitori cloud con C5 per i dati sanitari; l'obbligo è dell'ospedale,
  "Der Cloud-Anbieter ist selbst nicht gesetzlich verpflichtet" [Z9044 r.~180, r.228]. Nuovo C5:2026: 168 criteri base
  divisi in 462 sottocriteri, "deutlich aufwändiger"; dal giugno 2027 vale solo il C5:2026 [Z9044 r.167, r.198]: fra 6
  mesi ogni fornitore deve rifare la prova [`Z9_calcoli.out` §7].
- **Chi c'è dentro:** nessun prodotto di valutazione/osservabilità degli agenti dichiara il C5 nelle pagine lette:
  Langfuse elenca SOC 2, ISO 27001, ISO 27701, HIPAA [Z9025 r.31-35]; LangSmith SOC 2, ISO 27001, HIPAA [Z9051 r.234].
  Datadog con C5: **non verificato**. NeuralTrust consiglia di chiedere il C5, ma non dice di averlo [Z9033 r.~160-175].
  DeepL ha il C5 (primo passaggio).
- **Perché è debole:** gli ospedali grandi si fanno la piattaforma AI in casa (Lipsia, "vollständig im eigenen
  Rechenzentrum" [Z9043 r.77]) e lì il C5 non serve [deduzione]; il bisogno vero è "kein Audit-Trail" [Z9046 r.13], che
  però SAP vende con un dispositivo medico certificato (Prof. Valmed) [Z9046 r.~20-30]. Se c'è un angolo, è di nuovo A
  (gestione dell'installazione in casa dell'ospedale), non il C5.

### E. Banche UE (DORA) — **servito**

- DORA chiede clausole nel contratto, nessuna certificazione (primo passaggio, Z3043). Una lettera della BCE del
  7/7/2026 chiede alle 110 banche più grandi (e indirettamente a 1.900) un piano contro i rischi dell'AI entro il
  31/10/2026 [Z9032 r.349-354] (fonte: JFrog, che vende su questo: **non verificato** sul sito BCE).
- Già dentro: Arize con un documento che mappa DORA, SR 11-7, AI Act e Phoenix on-prem [Z9034 r.65, r.99]; Giskard con
  BPCE e BNP [Z9023]; Zenity nei settori regolati [Z9036 r.65]; LangSmith self-hosted per la finanza [Z9012 r.114];
  Datadog con una banca Fortune 500 [Z9017 r.321]. **Nessun buco trovato.**

### F. Europa in generale — **servita**

- Langfuse ha la regione UE in Irlanda con dati e backup nell'UE [Z9027 r.13-35]; LangSmith in europe-west4 [Z9051
  r.230]. Concorrenti europei: Giskard, NeuralTrust, Mindgard, Galtea, Principled Intelligence (sopra). La residenza dei
  dati non è un angolo; lo diventa solo dove una legge esclude chi ha la casa madre fuori UE (C).

---

## Le domande che mi sono fatto da solo (con le risposte)

1. **Chi paga davvero, e quanto?** Dynatrace 915 M$ per un'azienda da circa 40 M$ di ARR [deduzione, §1]; clienti di
   Braintrust da decine di migliaia a oltre 100.000 $ l'anno (2024) [Z9006 r.30]. Chi paga in un ente pubblico
   italiano per questo strumento: **non trovato**; ci sono solo il programma Consip e i 384 M€ di progetti IA [Z9050;
   Z3052].
2. **Se il codice è gratis (Langfuse MIT), cosa vendo?** La manutenzione: migrazioni, ClickHouse, backup,
   aggiornamenti, prove per il revisore. Lo dice Langfuse stesso [Z9047 r.35-51]. È la difesa che chiede Mirco, non una
   versione base.
3. **Quanto costa mantenerlo, in ore?** Langfuse dice "the share of an engineer" [Z9047 r.51] ma non dà ore. **Non ho
   un numero di ore**: è il dato da trovare prima di fissare un prezzo.
4. **Perché il leader non serve l'angolo A?** Langfuse non opera installazioni dei clienti [Z9027 r.47] e lega
   l'Enterprise in casa a un piano ClickHouse [Z9026 r.113-115]. LangSmith e Braintrust lo danno solo in Enterprise.
   Datadog lo sta facendo (cloud prem), ma "not the largest part of the market" [Z9017 r.452].
5. **Si fa percentuale del risparmio?** Debole: il risparmio misurabile sarebbe (a) la bolletta evitata rispetto a un
   SaaS (Datadog costa a listino circa 20 volte Langfuse per unità, ma le unità sono diverse [§3]) o (b) le ore di un
   ingegnere evitate. Il pilot a prezzo fisso (migrazione v3 → v4) è naturale; la percentuale si misura male. [deduzione]
6. **Chi c'è già nell'angolo B (PA)?** Dynatrace QC1 + Arize, Almawave, Principled Intelligence, AWS. Il buco "QC2"
   è reale oggi ma Dynatrace può chiuderlo.
7. **Perché SecNumCloud non è il primo?** La regola esclude i grandi americani (forte), ma NumSpot sta già qualificando
   "observabilité et IA" [Z3051 r.45] e a noi servirebbero 18-30 mesi [Z3026 r.260].
8. **Il C5 è una barriera vera?** Sì per il cloud, dal giugno 2027 più dura [Z9044]; ma l'obbligo cade se l'ospedale
   installa in casa [deduzione], e l'ospedale grande lo fa [Z9043].
9. **La sicurezza degli agenti ha un angolo?** Non trovato: banche ed Europa sono servite; nessuna regola trovata che
   escluda Zenity/Noma (israeliane) in Italia o Germania. SecNumCloud potrebbe escluderle in Francia [deduzione].
10. **Cosa lo chiuderebbe?** (a) ClickHouse o Datadog rendono l'installazione in casa "senza owner"; (b) i clienti
    regolati accettano il cloud UE; (c) un integratore grande (Almaviva, Accenture, Reply) lo offre già: **non
    verificato**; (d) Langfuse rallenta il ritmo delle versioni e la manutenzione diventa leggera.
11. **È già nei memo?** Il primo passaggio aveva "gateway e osservabilità qualificati ACN" (Z4 sez. 6) scartato col
    vecchio filtro; la variante "installazione gestita nei server del cliente" con la manutenzione come difesa non c'è.
12. **Il numero di 40 M$ per Arize è solido?** È una deduzione da due metodi indipendenti che danno 40 e 41 M$ [§1]; il
    limite è che l'effetto cambi di 6 M$ potrebbe non essere tutto di Arize.

## Cosa non ho potuto verificare

- L'ARR di Arize dichiarato (Dynatrace non lo dice [Z9007 r.77]); il mio 40 M$ è dedotto dalla guida.
- I ricavi di Braintrust, Langfuse, Galileo, Zenity, Noma, Giskard: nessuno pubblico in dollari.
- Il catalogo ACN (chi ha già servizi di valutazione/osservabilità qualificati); se Datadog ha il C5; se Mistral o
  Giskard hanno SecNumCloud.
- Se ClickHouse, Inc. è soggetta al CLOUD Act (quindi se Langfuse è esclusa da SecNumCloud in diretta).
- Le ore di manutenzione di un Langfuse in casa; quanti enti PA, ospedali o banche europee lo hanno installato.
- Se esistono integratori che già gestiscono Langfuse/Phoenix in casa dei clienti in Italia o in Europa.
- La lettera BCE del 7/7/2026 (letta solo come riportata da JFrog).
- La versione finale delle linee guida AgID sul procurement di IA (la bozza chiedeva registro, lista azioni, arresto).
- Data esatta del round di Principled Intelligence (l'articolo dice "fine anno", azienda del 2025).
- Galileo: SiliconANGLE dice annuncio il 9/4/2026, Contrary dice acquisto a maggio 2026 [Z9018; Z9001 r.394]: date
  non in contraddizione (annuncio e chiusura), ma la chiusura non l'ho letta da Cisco.

## Classifica delle coppie "prodotto + angolo" che passano il nuovo filtro

1. **Valutazione/osservabilità degli agenti (copia di Langfuse/Arize) + installazione gestita nei server del cliente
   regolato europeo** — passa 1-2-3-4: Arize circa 40 M$ di ARR comprata per 915 M$ [Z9008, Z9009]; 23-100 mesi ai
   leader e tre architetture in tre anni per Langfuse [Z9019, Z9020]; la manutenzione la dichiara pesante il prodotto
   stesso [Z9047] e la v3 smette di ricevere patch a fine gennaio 2027 [Z9020 r.16]; Langfuse non opera le installazioni
   dei clienti [Z9027 r.47]. Dentro: Langfuse+ClickHouse (licenza, non gestione), LangSmith e Braintrust solo
   Enterprise, Datadog cloud prem non ancora GA. Punto debole: ore di manutenzione e soldi spesi da questi clienti non
   misurati; percentuale del risparmio difficile.
2. **Stessa cosa + PA italiana con qualifica ACN di livello alto (QC2)** — passa 1-2-3, 4 a metà: domanda (Consip IA
   2027, linee guida AgID adottate, 384 M€ di progetti) [Z9050, Z9048, Z3052]; dentro c'è Dynatrace con Arize ma solo QC1
   [Z9031], più Almawave e Principled Intelligence. Debole perché la qualifica non esclude Dynatrace.
3. **Stessa cosa + Stato francese SecNumCloud** — passa 1-2-3; 4 con la regola più forte (esclude i leader americani
   [Z3026 r.262]), ma NumSpot sta già qualificando "observabilité et IA" [Z3051 r.45] e a noi servono 18-30 mesi.
4. **Sicurezza degli agenti (Zenity/Noma/Lakera) + qualsiasi angolo** — **nessuna**: il mercato paga, ma non ho
   trovato né una manutenzione pesante provata né un angolo non servito (banche ed Europa coperte).
5. **Osservabilità + sanità tedesca (C5)** — **nessuna** per ora: l'obbligo cade se l'ospedale installa in casa, e i
   grandi lo fanno [Z9043]; si riduce all'angolo 1.
6. **Osservabilità o sicurezza + banche (DORA)** — **nessuna**: nessuna certificazione da ottenere, già servite da
   Arize, Giskard, Zenity, LangSmith, Datadog.
