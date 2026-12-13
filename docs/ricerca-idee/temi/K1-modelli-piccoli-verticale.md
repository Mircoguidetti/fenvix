# K1 – Seconda passata su I2: modelli piccoli addestrati sugli ESITI del cliente, in un verticale

Ricercatore K1, 13/12/2026 sera. Istruzioni: `istruzioni-giro4.md` + `istruzioni-ricercatori.md`.
**Non passato da gstack né dal revisore esterno**: non vale come risultato finché la sessione principale non lo fa
passare (regola del CLAUDE.md). Ruolo: avvocato del diavolo, poi difensore.

## Pagine

**Rilette per intero dal tema I2 (fonti chiave):** I2029 Alhena, I2037 Ertas "Is fine-tuning dead?", I2047
SiliconANGLE Applied Compute, I2022 YC Orchestra, I2053 Orchestra "why", I2056 Orchestra caso Cedar. Riletta la
sezione fine-tuning di I2040 (OpenAI deprecations) per controllare una data.

**Nuove, lette per intero (37):** K1001 Anthropic Commercial Terms, K1002 OpenAI Services Agreement, K1004 Anthropic
Usage Policy (8/12/2026), K1006 Intercom Fin Apex / CX Model Suite, K1008 Decagon Labs, K1009 Decagon Arcus,
K1010 Modal caso Decagon, K1011 Sierra "constellation of models", K1012 Contrary su Sierra, K1013 Rossum Aurora,
K1015 Hyperscience Hypercell autunno 2026, K1016 Hyperscience llms.txt, K1017 Hyperscience/Harris sondaggio costi,
K1018 Shift "why Shift", K1019 Shift Claims, K1020 Zendesk Resolution Platform, K1021 Ramp AI Index giugno 2026,
K1022 Ramp costo dei token per le aziende, K1023 TechCrunch su Ramp (spesa ferma), K1024 Ramp AI Index settembre
2026, K1025 OpenRouter rankings, K1026 OpenRouter apps, K1027 Applied Compute home, K1028 Applied Compute caso
DoorDash, K1029 Sacra Applied Compute, K1030 Generalist intervista Patil, K1031 Modal su Applied Compute, K1032 Ertas
prezzi, K1035 Orchestra platform, K1036 Orchestra home, K1037 Ertas endpoints, K1038 Ertas enterprise, K1040
Salesforce xGen-Sales/xLAM, K1042 Braintrust eval dei modelli di decisione, K1043 ZenML caso Musubi, K1045 ICONIQ
"AI economics is a design problem", K1048 Walmart catalogo con LLM.

**Totale lette per intero: 37 nuove** (+ 6 rilette da I2). Ricerche WebSearch usate: 14 su 40.

**Duplicati (non contano):** K1003 (business-terms = stessa pagina di K1002), K1007 (= K1006).
**Bloccate (9):** K1005 VentureBeat Fin Apex (429), K1014 Rossum University (404), K1033 e K1034 Ertas (404, sostituite
da K1037/K1038), K1039 Salesforce Koa (403), K1041 PwC trust & safety (403), K1044 e K1046 SaaStr ICONIQ (403),
K1047 ACL e-commerce (404).

Calcoli: `calcoli/K1_soglie.py` → `calcoli/K1_soglie.out`; controllo indipendente in awk → `calcoli/K1_soglie_awk.out`.

---

## Cosa vendiamo e a chi (una riga)

A un'azienda che manda ogni giorno un compito di decisione ripetitivo (classificare, instradare, estrarre) a un
modello di punta, e i cui esiti stanno in un sistema standard (helpdesk, CRM, ERP), vendiamo un modello piccolo
addestrato su quegli esiti, con pilot a prezzo fisso e poi una percentuale del risparmio verificato.

---

## Domanda (1) del compito: quale verticale ha esiti standard e grandi volumi di chiamate a modelli di punta?

Verticali esaminati, con chi spende davvero in token:

| Verticale | Esiti standard? | Chi paga i token del modello di punta | Fonte |
|---|---|---|---|
| Assistenza clienti | Sì: risoluzione confermata, ticket riaperto, CSAT, escalation | **Il fornitore dell'agente** (Intercom, Decagon, Sierra, Zendesk, Alhena), non l'azienda finale, che paga a risoluzione | Sierra: "pays only on successful resolution"; COGS "foundation-model inference" [fonte: K1012] |
| Estrazione documenti (fatture, assicurazioni, logistica) | Sì: campo corretto dall'operatore | **Il fornitore IDP** (Rossum/Coupa, Hyperscience, Shift) | [fonte: K1013, K1015, K1019] |
| Moderazione | Sì: decisione del moderatore | Spesa piccola: Jev $0,44 per 10.000 controlli, "about $44" per un milione | [fonte: K1042] |
| Catalogo e-commerce | Sì: attributo validato dall'umano | I grandi lo fanno in casa (Walmart: QC "trained on human-validated data", distillazione in modelli piccoli open source) | [fonte: K1048] |
| App AI-native costruite su CRM/helpdesk (es. Cedar su CRM) | In parte (campo CRM corretto dal venditore) | **La startup AI** (Cedar: "upwards of $2.5M per month on inference") | [fonte: I2056] |

[deduzione] Nei verticali dove gli esiti stanno in sistemi standard, chi chiama i modelli di punta in volume è quasi
sempre il **fornitore del software di quel verticale**, non l'azienda finale. L'azienda finale compra risoluzioni o
documenti processati, non token. Il nostro cliente sarebbe quindi il fornitore stesso: vedi domanda (2).

---

## Domanda (2): gli incumbent addestrano già modelli propri sugli esiti? (avvocato del diavolo)

**Sì, quasi tutti. Prove lette:**

- **Intercom Fin.** "Built by our AI team and trained on millions of support interactions"; Apex 2.0 "8.6% more
  confirmed resolutions"; Apex for Procedures "outperforms Sonnet 5 ... 15% more confirmed resolutions"; suite di
  nove modelli propri, tra cui un parser che "identifies when conversations have ended" e un router di escalation
  ModernBERT; squadra AI di 50 persone [fonte: K1006]. L'esito usato ("confirmed resolutions") è esattamente il
  nostro metodo, con dati di migliaia di clienti.
- **Decagon.** "over 80% of all model traffic at Decagon runs on models we trained ourselves" [fonte: K1008]; Arcus,
  modello >500B post-addestrato con RL, "75.6% on adherence-bench—above GPT-6.2 Sol and Claude Opus 5.5" a $0,0107
  per compito contro $0,1586 di Opus [fonte: K1009]; modelli piccoli addestrati con SFT+RL su Modal [fonte: K1010].
  Decagon è anche cliente di Applied Compute [fonte: K1027].
- **Sierra.** "15+ frontier, open-weight, and proprietary models ... investing in fine-tuned models where off-the-shelf
  models fail" [fonte: K1011]; >$100M di ricavi annui, $10 mld di valutazione, prezzo a risoluzione [fonte: K1012].
- **Alhena** (piccolo fornitore di agenti per e-commerce): ha addestrato da sola un 2B sugli esiti, in 13-23 minuti
  su una H100, con meno di $2 di GPU [fonte: I2029].
- **Zendesk.** "Resolution Learning Loop" che "analyzes service data, quality signals, agent actions, and outcomes"
  per migliorare "knowledge, workflows, automations" [fonte: K1020]. Che addestri modelli propri sugli esiti **non
  risulta dalla pagina letta**: non verificato.
- **Salesforce.** xGen-Sales "proprietary model trained and designed to power autonomous sales tasks", xLAM
  proprietario dietro Agentforce [fonte: K1040]; il modello CRM "Koa" (2026) solo dal titolo: pagina bloccata (K1039).
- **Rossum (ora Coupa).** "Proprietary LLM trained on 11 million transactional documents"; "Every annotation and
  correction makes Rossum Aurora smarter" [fonte: K1013]. È l'addestramento sugli esiti (correzioni) dentro il prodotto.
- **Hyperscience.** ModelOps "training, deploying, monitoring, and improving AI models with minimal data (40-400
  documents)" [fonte: K1016]; "multi-model enterprise", ORCA 2 che genera "ground-truth data for downstream
  specialized and frontier models" [fonte: K1015].
- **Shift Technology** (assicurazioni). "insurance-trained large language models"; agenti "trained on the insurer's
  own processes"; AXA Svizzera tra i primi clienti [fonte: K1019]; "billions of insurance-trained, AI-ready data
  elements" [fonte: K1018].
- **Musubi** (moderazione). Addestra per ogni cliente modelli su "examples of past moderation decisions", con una
  pipeline "repeatable platform using reusable building blocks" e apprendimento continuo dalle decisioni dei
  moderatori [fonte: K1043]. È **esattamente** la nostra proposta (esiti + pipeline riusata), nel verticale moderazione.

**Conclusione della domanda (2):** nei verticali indicati (assistenza clienti, estrazione documenti in assicurazioni e
logistica, moderazione) gli incumbent addestrano già modelli propri sugli esiti, e lo fanno con dati di molti
clienti insieme, che noi non avremmo (Intercom "millions of support interactions", Rossum 11 milioni di documenti).
Secondo la regola del compito ("se sì il verticale cade"), **questi verticali cadono** come posto dove vendere il
metodo "esiti + pipeline riusata".

---

## Domanda (3): quante aziende spendono più di 10.000 $/mese su un solo compito ripetitivo?

**Il numero non esiste in pubblico.** Cercato in: Ramp AI Index (K1021, K1022, K1024), TechCrunch su Ramp (K1023),
OpenRouter rankings e apps (K1025, K1026), ICONIQ (K1045), sondaggio Hyperscience/Harris (K1017), Menlo (H011, letto
nel tema H). Nessuno divide la spesa per compito. Cosa c'è di vicino:

- **Spesa totale per azienda.** ICONIQ (274 costruttori di prodotti AI): "Only 30% of companies with 50 or fewer
  employees spend $50,000 or more a month on internal AI tokens. Among companies with 1,000 or more employees, 36%
  spend $1 million or more, and 14% that spend more than $5 million" [fonte: K1045]. Ramp: mediana $16,22 per
  dipendente al mese, primo 10% da $361, primo 1% da $4.467 (ottobre 2026) [fonte: K1022]. "Almost the entire spend
  on AI is from venture-backed, high-growth tech companies" [fonte: K1023].
- **Dove va la spesa.** Ramp: "Claude Opus 5.5 alone accounted for 29% of API model spend" [fonte: K1022]. OpenRouter:
  categoria "Data" 24,5% della spesa per compito; app in cima sono tutte agenti di codice [fonte: K1025, K1026].
- **Prezzo vero, molto sotto il listino.** Ramp: prezzi effettivi pagati, cache compresa: Opus 5.5 **$0,33** per
  milione di token, Sonnet 5.5 $0,20; "83% of API input tokens were served from cache" [fonte: K1022]. Prezzo medio
  per token -41% da marzo a settembre 2026 [fonte: K1024]; spesa in token cresciuta solo +1,5% in agosto-settembre
  mentre i volumi salivano [fonte: K1023].
- **I compiti di decisione sono già migrati su modelli economici.** Nelle richieste con contesto fino a 10K token,
  in una settimana: Jev 585 milioni + 495 milioni di richieste, GPT-6 Luna 383 milioni, Haiku 5.5 161 milioni [fonte:
  K1025]. Ramp: Jev "increasingly among the top performers"; "For a lot of AI use cases, you just need a simple
  Yes/No" [fonte: K1023].

**Soglie (calcolo `K1_soglie.py`, due metodi; decisione tipo 689 token in / 15 out misurata da Alhena [I2029]):**

| Modello che il cliente usa oggi | $ per decisione | Decisioni/giorno perché UN compito costi 10.000 $/mese |
|---|---|---|
| Opus 5.5 a listino | 0,0030560 | 109.075 |
| Opus 5.5 al prezzo effettivo Ramp | 0,0002323 | 1.434.803 |
| Haiku 5.5 / GPT-6 Luna a listino | 0,0000764 | 4.363.002 |
| Jev | 0,0000440 | 7.575.758 |

- Controllo incrociato: M1 (token × prezzo) e M2 (costi dichiarati da Alhena) danno lo stesso $1.528 per milione di
  decisioni su Sol; il pareggio di una H100 calcolato (48/min contro Sol, 964/min contro Luna) coincide con quello
  pubblicato da Alhena (48 e 970) [fonte: I2029]. Il conto in awk dà gli stessi numeri (`K1_soglie_awk.out`).
- Valore per noi: su un compito che costa 10.000 $/mese, con il modello piccolo su una H100 ($3.210/mese [I2029]),
  il 20% del risparmio è **$1.358/mese**; a 100.000 $/mese è $19.358 (`K1_soglie.out`).
- [deduzione] Il prezzo effettivo di Ramp è una media dominata dagli agenti di codice (molta cache): per un compito
  di classificazione con input sempre nuovi la cache conta meno e il costo vero sta tra le prime due righe. Il
  calcolo di I2 (listino con prefisso in cache) resta un limite alto, non il caso tipico.
- [deduzione] Un compito sopra 10.000 $/mese oggi richiede che il cliente stia ancora su un modello di punta per una
  decisione semplice e a volume alto (oltre ~100.000 decisioni al giorno a listino Opus). Le aziende attente sono già
  passate a Jev/Luna/Haiku (dati OpenRouter e Ramp sopra): quelle rimaste sono quelle dove i modelli economici non
  passano la soglia di qualità, che è proprio il caso in cui l'addestramento sugli esiti serve (Alhena: AUC 0,759
  contro 0,625-0,654 dei modelli con prompt [I2029]).

---

## Domanda (4): termini commerciali di Anthropic e OpenAI (letti per intero)

**Anthropic Commercial Terms (in vigore dal 17/6/2025) [fonte: K1001]:**
- B: il cliente "owns its Outputs"; Anthropic gli cede i diritti sulle risposte "Subject to Customer's compliance
  with these Terms".
- D.4: il cliente non può "access the Services to build a competing product or service, **including to train
  competing AI models** ... except as expressly approved by Anthropic", né "support any third party's attempt" di farlo.
- D.2: la Usage Policy fa parte dei termini. I.3: violare D.2 o D.4 permette la sospensione; K.2: il cliente
  indennizza Anthropic per richieste di terzi legate a violazioni di D.4.

**Anthropic Usage Policy (in vigore dall'8/12/2026) [fonte: K1004]:** sotto "Do Not Abuse Our Platform": vietato
"Use outputs to train an AI model (e.g., 'model scraping' or 'model distillation') without prior authorization from
Anthropic". Il divieto è generale: **non c'è eccezione per i classificatori**. In più, decidere l'esito di un
sinistro, la sottoscrizione o la copertura assicurativa è "High-risk AI Recommendation" (Insurance): richiede un
umano qualificato che riveda e informazione all'interessato.

**OpenAI Services Agreement (in vigore dall'1/1/2026; business-terms porta alla stessa pagina) [fonte: K1002]:**
- 4.1: il cliente "owns all Output".
- 3.3(e): vietato, "except for a Permitted Exception, use Output to develop artificial intelligence models that
  compete with OpenAI's products and services".
- Definizione: "Permitted Exception" = usare le risposte per "(a) develop artificial intelligence models primarily
  intended to categorize, classify, or organize data (e.g., embeddings or classifiers), if these models are not
  distributed or made commercially available to third parties; and (b) fine tune ... models provided as part of
  OpenAI's fine-tuning".
- 14.1: la violazione di 3.3 è esclusa dal limite di responsabilità sui danni indiretti.

**Cosa può fare un cliente con le risposte [deduzione dalla lettura]:**
1. Con Claude: addestrare un modello sulle risposte di Claude è vietato senza autorizzazione, anche se il modello è
   un classificatore interno. Addestrare su **etichette che vengono dagli esiti** (ticket riaperto sì/no) non usa le
   risposte come etichette, ma **l'input** del classificatore spesso contiene risposte di Claude: nel caso Alhena
   l'input sono "the last ten exchanges", cioè anche le risposte dell'agente [fonte: I2029]. Se l'agente gira su
   Claude, quel modello è addestrato anche su risposte di Claude. È una zona grigia: **non ho trovato** un testo di
   Anthropic che la chiarisca. Un compito dove l'input è solo testo del cliente (documento, messaggio dell'utente) ed
   etichetta è l'esito non usa risposte di Claude.
2. Con OpenAI: un classificatore interno addestrato sulle risposte è permesso; un modello di estrazione o generazione
   addestrato sulle risposte che "compete" no. Se lo costruiamo noi per il cliente e lo ospitiamo noi, se il modello
   sia "distributed or made commercially available to third parties" **non è chiarito** dal testo.
3. Per noi: il metodo "esiti del cliente, input senza risposte del modello di punta, maestri aperti per il resto"
   è l'unico pulito con entrambi. Lo dicono già i concorrenti: Distil "we don't train on outputs from closed models"
   [fonte: I2004, letto nel tema I2].

---

## Domanda (5): Applied Compute, Ertas, Orchestra – metodo e prezzo. Qualcuno addestra sugli esiti?

**Sì, tutti e tre in qualche forma.**

**Applied Compute** [fonte: I2047, K1027, K1028, K1029, K1030, K1031]
- Metodo: RL asincrono e autodistillazione; "Mine training data and reward signals directly from production traces";
  "Update deployments online as real user feedback comes in using online RL" [K1027]. Caso DoorDash: le etichette
  di controllo qualità della produzione diventano un correttore automatico ("grader") e poi il premio dell'RL;
  -30% di menu sbagliati in A/B test [K1028]. Sacra porta come esempio proprio "an insurer could supply past claims,
  its adjusters' final decisions and a grader" [K1029] (esempio ipotetico, non un cliente).
- Clienti: Microsoft, Shopify, Mercor, Harvey, DoorDash, Cognition, Clay, Decagon; Clay -47% di costi con un router
  addestrato [K1029, K1027].
- Prezzo: "sells research services and compute"; capacità dedicata "through enterprise engagements rather than a
  published standard price list" [K1029]. Nessun prezzo pubblico, nessuna percentuale del risparmio.
- Soldi: $100M di ricavi annui (ottobre 2026), round da $350M a $3,25 mld [I2047, K1029]; **il 18/11/2026 Palo Alto
  Networks ha annunciato l'acquisto per $4,5 mld in azioni**, chiusura prevista nel terzo trimestre fiscale 2027
  [K1029].
- Limite dichiarato: "If each new customer continues to require extensive custom research, evaluation and
  integration work, hiring and delivery demands could constrain growth" [K1029].

**Ertas** (Melbourne) [fonte: I2037, K1032, K1037, K1038]
- Metodo: "adaptive model endpoint": modello addestrato sul compito, "learns continually from your agents' traffic",
  "you approve the training examples and every release"; i casi difficili restano al modello di punta [K1037,
  K1038]. Pagina enterprise: "shaped by your feedback"; casi d'uso "Support triage, document extraction and claims
  handling make thousands of near-identical frontier API calls a day" [K1038] (cioè i nostri verticali).
- Prezzo: audit gratis; "Prepare and build: Fixed fee, scoped after the audit"; "Run and improve: Monthly ... Per
  token, by seat or on a dedicated GPU"; piani self-service $0/$20/$100/$200 al mese; proprietà del modello solo
  "with a minimum commitment" [K1032, K1038]. Endpoint "invitation only". Nessuna percentuale del risparmio.

**Orchestra** (YC S26, 2 persone) [fonte: I2022, I2053, I2056, K1035, K1036]
- Metodo: gateway che cattura ogni richiesta e "the work it produced"; evals costruite dalla "definition of good" del
  cliente; addestra "only where it pays off": nell'esempio della pagina, "Trained model — Skipped ... Not needed. A
  smaller model already passes" [K1035]. Caso Cedar: "use their own judgment and client feedback to evaluate
  lower-cost alternatives" [I2056]; YC: "Orchestra observes successful production runs" [I2022].
- Prezzo: non pubblico. Nota: Orchestra si posiziona ora come neutrale ("Vendors grade their own homework") e misura
  anche gli agenti di codice [K1036].

**Conseguenza:** i tre "modi diversi" che I2 proponeva (esiti invece di risposte; ottimizzatore neutrale che non
addestra se non serve; modello nel cloud del cliente) sono **già sulle pagine dei concorrenti**: esiti → Applied
Compute, Ertas, Musubi, Intercom; neutralità → Orchestra; cloud del cliente → Ertas, Applied Compute.

---

## Le 7 domande delle istruzioni del giro 4

### 1. Chi lo vende già
Oltre alla tabella di I2: incumbent verticali (Intercom, Decagon, Sierra, Salesforce, Rossum/Coupa, Hyperscience,
Shift, Musubi, Alhena) e orizzontali (Applied Compute → Palo Alto Networks, Ertas, Orchestra). Dettagli sopra, con
fonti. Nuovi rispetto a I2: Musubi (stesso metodo nella moderazione), Rossum, Hyperscience, Shift, l'acquisto di
Applied Compute.

### 2. I clienti se lo fanno in casa?
Sì, quelli con dati e squadra: Walmart sul catalogo (QC addestrato su dati validati da umani, distillazione in modelli
piccoli, una sola GPU) [fonte: K1048]; Alhena [I2029]; Airbnb [I2034, tema I2]. Costo di addestramento basso: ~$9-10
per un LoRA su 4.000 esempi [fonte: K1042], <$2 [I2029]. Però l'addestramento nudo non basta: nell'eval Braintrust il
fine-tuning migliora un compito (+8,5 punti F2 sulle richieste) e ne peggiora altri (riconoscimento dei rifiuti da
91,0% a 84,7%) [fonte: K1042]: serve il lavoro di valutazione, che è quello che si vende. Il 77% delle aziende si
affida a fornitori per instradamento e orchestrazione invece di farlo in casa (sondaggio del venditore Hyperscience)
[fonte: K1017].

### 3. Chi paga, quanto, quanto vale
Chi firma: il CTO / capo AI di un fornitore di software AI o di una startup AI-native, perché sono loro a pagare i
token (domanda 1). Valore per noi: $1.358/mese su un compito da 10.000 $/mese; $19.358 su uno da 100.000 $/mese
(calcolo sopra, due metodi). Quante aziende sopra la soglia: dato non pubblico (domanda 3).

### 4. Difendibile contro "lo rifaccio con Claude e open source"?
Debole. Il pezzo che I2 indicava come non copiabile ("la pipeline che trasforma gli esiti in etichette, che richiede
accesso ai sistemi") è proprio quello che gli incumbent hanno già, con più dati di noi (Intercom, Rossum), e che
Alhena ha rifatto in casa. Un modello lineare con le stesse etichette fa già il 70-72% del guadagno [fonte: I2029].

### 5. Domande da investitore
- *Perché un'azienda compra noi e non il concorrente?* Con la proposta K1 non ho trovato una risposta con prove. Nei
  verticali con esiti standard, il cliente naturale (il fornitore del verticale) addestra già da sé; fuori da quei
  verticali, Applied Compute, Ertas e Orchestra fanno già esiti + neutralità + cloud del cliente.
- *Cosa facciamo in più?* L'unica differenza rimasta senza concorrente trovato è il **prezzo a percentuale del
  risparmio**: nessuno dei tre la pubblica (Applied Compute: servizi + calcolo; Ertas: canone fisso + mensile;
  Orchestra: non pubblico). Sierra fa pagare a risultato, ma nell'assistenza clienti, non sui modelli [fonte: K1012].
  Da sola non basta (lo diceva già E-7 e I2).
- *Perché saremmo più forti?* Ipotesi difensiva, **non provata**: Applied Compute è costruita su ricercatori in sede
  e grossi contratti, e ora entra in Palo Alto Networks; il suo stesso limite dichiarato è il costo del lavoro di
  ricerca per ogni cliente [K1029]. Le startup AI-native con un compito da 10-100k $/mese potrebbero essere troppo
  piccole per quel modello. Ma **Orchestra punta esattamente lì** ("We don't have FDEs ... Most of the application
  layer lives in a CLI that coding agents use" [I2022]) e Applied Compute automatizza con l'agente Ari [K1029]. Quindi
  anche questo segmento ha già un concorrente diretto. "Perché Applied Compute non va sui clienti piccoli": la
  ragione dichiarata è il costo della consegna, non l'assenza di soldi (ICONIQ: 30% dei costruttori sotto 50
  dipendenti spende ≥$50.000/mese in token [K1045]).

### 6. Cosa va testato
1. **Gratis, su questa macchina:** rifare l'esperimento Alhena su un dataset pubblico con esiti veri (per esempio
   conversazioni di assistenza con una colonna "risolto/riaperto") con modello lineare e piccolo encoder su CPU: misura
   quanto del guadagno viene dalle etichette e quanto dal modello. Se il lineare basta, non c'è niente da vendere.
2. **Gratis:** confrontare, sullo stesso dataset, i prezzi di Jev/Luna/Haiku: misurare se c'è davvero un compito dove
   i modelli economici con prompt falliscono e l'esito lo sistema (Alhena dice di sì per "conversazione finita" [I2029]).
3. **Con spesa (sì di Mirko):** LoRA su un 2-4B per quel compito, confronto con Luna/Jev/Opus sullo stesso test.
4. **Commerciale, non tecnico (sì di Mirko):** trovare 3 startup AI-native con un compito sopra 10.000 $/mese e
   chiedere se pagherebbero a percentuale invece del canone di Ertas o del contratto di Applied Compute. È l'unica
   differenza rimasta: va provata con persone vere, non con la ricerca.
5. **Legale:** chiedere ad Anthropic (o cercare un loro testo) se addestrare su esiti con input che contengono
   risposte di Claude rientra nel divieto di distillazione. Oggi è una zona grigia (domanda 4).

### 7. Verdetto

**La proposta K1 (addestrare sugli esiti in un verticale con sistemi standard, per riusare la pipeline) cade come
"modo diverso".** Prove:
1. Nei verticali indicati gli incumbent addestrano già modelli propri sugli esiti, con dati di molti clienti: Intercom
   ("confirmed resolutions", 50 persone AI) [K1006], Decagon (80% del traffico su modelli propri) [K1008], Sierra
   [K1011], Rossum (11 milioni di documenti, ogni correzione addestra) [K1013], Hyperscience [K1015, K1016], Shift
   [K1019], Musubi (stesso metodo con pipeline riusata, nella moderazione) [K1043].
2. In quei verticali i token li paga il fornitore, non l'azienda finale, che compra risoluzioni [K1012]: il cliente
   giusto per noi sarebbe il fornitore stesso, che lo fa già.
3. Nella moderazione non ci sono i soldi: $0,44 ogni 10.000 controlli [K1042].
4. Il metodo "esiti" fuori dai verticali è già venduto da Applied Compute (comprata per $4,5 mld), Ertas e Orchestra
   [K1027-K1029, K1037-K1038, K1035].

**Cosa NON cade:** il mercato di I2. L'acquisto di Applied Compute a $4,5 mld e i suoi $100M di ricavi annui in meno
di 18 mesi [K1029, I2047] confermano che le aziende pagano per avere modelli propri al posto dei modelli di punta;
ICONIQ conferma il "barbell": "Open, customized, or lower-cost models handle routine, high-volume work" [K1045].
Manca ancora la risposta a "perché noi". L'unica differenza senza concorrente trovato è il prezzo a percentuale del
risparmio per startup AI-native piccole, e va provata con clienti veri (test 4), non con altra ricerca. Ritirare o
tenere I2 è una decisione di Mirko: questo documento porta i dati, non la decide.

---

## Cosa non ho potuto verificare

- Quante aziende spendono più di 10.000 $/mese su un solo compito: nessuna fonte divide la spesa per compito (cercato
  in Ramp, OpenRouter, ICONIQ, Hyperscience/Harris, Menlo).
- Se Zendesk addestri modelli propri sugli esiti: la pagina letta parla di migliorare conoscenza e flussi (K1020).
- Salesforce Koa: solo il titolo, pagina bloccata (K1039).
- Prezzi di Applied Compute e Orchestra: non pubblici.
- Se l'addestramento su esiti con input che contengono risposte di Claude sia "model distillation" per Anthropic:
  nessun testo trovato.
- Numeri dei venditori non verificabili: risultati Fin Apex, Arcus, Rossum 92,5%, Shift (-3% perdite, +30% velocità),
  Hyperscience (615% ROI), DoorDash -30%, Clay -47%, sondaggio Hyperscience/Harris (venditore che vende la soluzione).
- Il prezzo effettivo Ramp ($0,33/M per Opus) è una media di tutti gli usi, dominata dagli agenti di codice: per un
  compito di classificazione con input sempre nuovi il costo vero è più alto (vedi domanda 3).
- Il resto dell'intervista a Patil (K1030) è un podcast: letto solo l'indice e la descrizione, non la trascrizione
  (non presente nella pagina scaricata).
