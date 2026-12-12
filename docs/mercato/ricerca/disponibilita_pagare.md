# Disponibilità a pagare: liberare la RAM dei sandbox di agenti AI durante l'attesa del LLM

Data ricerca: 2026-12-12. Ricerca web (WebSearch + WebFetch). Nessun codice di prodotto.

**Cosa vendiamo e a chi (una riga):** un componente software che libera la RAM dei sandbox di agenti AI mentre l'agente aspetta il LLM. Lo vendiamo a chi paga la RAM di quei sandbox: app builder AI con sandbox lato server, coding agent cloud, piattaforme di sandbox.

**Limite della ricerca:** il budget WebFetch condiviso (100 chiamate/ora) si è esaurito a metà lavoro. Molti app builder del segmento 1 (Same.new, Anything, Rork, a0.dev, RapidNative, Firebase Studio, Base44, Emergent, Macaly, Leap, Tempo, Mocha, Softgen, Dyad, Figma Make, Canva, Genspark) **non li ho verificati**: non ho trovato in tempo nessuna dichiarazione pubblica su costi o memoria dei sandbox. Per loro "nessuna prova trovata" non vuol dire "nessun dolore".

Legenda del tipo di fonte: [primaria] = parole dell'azienda stessa; [stampa]; [terzi] = opinione o analisi di terzi; [non verificato].

---

## 1. App builder AI con sandbox lato server

### Lovable: la prova più forte del dolore (ma l'hanno risolto da soli)
- **Citazioni:** "we run around a million sandboxes a day, one preview each". "Each Vite instance brings a JavaScript runtime, installs a toolchain into the project, and holds a lot of memory". "a heavier footprint for every sandbox we keep warm". "the low memory footprint is what makes running thousands of them at the same time affordable". "In a Lovable sandbox the dev server process runs on roughly 6.5x less memory than node/Vite". Benchmark: Excalidraw 288MB con OJ contro 2.4GB con Vite.
- **URL:** https://lovable.dev/blog/faster-previews-oj (e https://lovable.dev/blog/faster-previews-soon-powered-by-oj). Data: 15 set 2026, autore Raphael Amorim. [primaria]
- **Lettura:** la RAM per sandbox è un costo che Lovable sente, tanto da riscrivere il dev server in Rust. **Ma hanno costruito la soluzione da soli** e hanno già tagliato circa 6.5x la memoria del dev server, quindi resta meno risparmio da prendere a livello di processo. Il loro lavoro tocca la memoria del dev server, non la RAM inattiva della VM mentre si aspetta il LLM: è una leva diversa e complementare. Questo l'ho dedotto io, non l'ho verificato.
- **Host:** Modal (1 milione di sandbox in 48 ore, picco di 20.000 concorrenti, giugno 2025). https://modal.com/blog/lovable-case-study, 7 lug 2025. [primaria, Modal]
- **Margini:** "has never published gross margin". "Reporting has suggested margins worsened after the switch to agentic mode". "The cost line belongs to Anthropic, OpenAI and Google". https://businessmodelanalyst.com/lovable-series-c-cost-of-goods-capital/, 13 ago 2026. [terzi]
- **ARR:** 400M$ (mar 2026, Bloomberg/TechCrunch); 500M$ (giu 2026, TechCrunch). [stampa]

### Replit
- **Margine lordo:** "Replit's gross margins have fluctuated between 36% and negative 14% in 2025". I costi variabili sono dominati da ore GPU e inferenza LLM. https://www.sacra.com/c/replit [terzi, Sacra; la fonte originale è The Information (paywall), non l'ho letta]
- **Ricavi:** circa 525M$ annualizzati ad aprile 2026 (stima Sacra). [terzi]
- **Snapshot engine:** il blog di ingegneria (18 dic 2025) parla di snapshot del disco (manifest, chunk immutabili), non di RAM o costi. https://frontier.replit.com/inside-replits-snapshot-engine/ [primaria]. Nessuna dichiarazione trovata sui costi RAM dei sandbox.

### Bolt.new (StackBlitz)
- "People assume we're running a giant server farm. In reality, the server is your browser." (Albert Pai). https://posthog.com/newsletter/inside-bolt-dot-new.md, 16 set 2025. [primaria, intervista]
- Con WebContainers l'anteprima gira nel browser dell'utente, quindi non c'è RAM server da liberare. **Però** arr.club elenca bolt.new tra i clienti di Daytona (https://www.arr.club/research/how-daytona-went-from-1m-to-100m-in-four-quarters) [terzi]. Che uso facciano di Daytona non l'ho verificato.

### v0 (Vercel)
- v0 usa Vercel Sandbox (docs: https://v0.app/docs/sandbox). Vercel è sia cliente sia fornitore della piattaforma: vedi segmento 3.

### Manus (ora parte di Meta)
- Usa E2B, con un'istanza per utente e sessioni che durano ore. Fare l'infrastruttura in casa avrebbe richiesto "months and 3 to 5 full-time infra engineers". Mettere in pausa e riprendere le sessioni è "important". https://e2b.dev/blog/how-manus-uses-e2b-to-provide-agents-with-virtual-computers, 6 mag 2025. [primaria, E2B + Manus]
- **Lettura:** è una prova di "comprare invece di costruire" per l'infrastruttura dei sandbox. Non è una prova che comprerebbero un componente per la RAM.

### Altri app builder (Same.new, Anything, Rork, a0.dev, RapidNative, Firebase Studio, Base44, Emergent, Macaly, Leap, Tempo, Mocha, Softgen, Dyad, Figma Make, Canva, Genspark)
- **Non verificato.** Nessuna dichiarazione trovata su host, costi o memoria dei sandbox.

**Verdetto segmento 1:** il dolore esiste ed è documentato al massimo livello (Lovable: un milione di sandbox al giorno, la memoria è ciò che li rende "affordable"). Però l'unico grande caso pubblico ha costruito la soluzione da solo, e i margini sono dominati dai costi LLM. Il segmento è promettente, ma come cliente pagante non è provato.

---

## 2. Coding agent con sandbox cloud

### Il punto critico: quanto pesa il sandbox rispetto ai token LLM

| Fonte | Numero | Tipo |
|---|---|---|
| Berkeley/Stoica, TideSand (arXiv 2611.31118) | "Figure 2 shows CPU and memory accounting for 16.4%, 33.5%, and 74.2% of total cost" per tre modelli su Terminal-Bench 4.0. Il prezzo per token LLM è sceso di circa 40x da nov 2025 a lug 2026, mentre il costo dei sandbox è rimasto circa piatto. "even when an LLM agent is waiting for inference, during which the sandbox is mostly idle". Codice open source: github.com/TideSand/tidelet | [terzi, accademico] https://arxiv.org/pdf/2611.31118 |
| Linear (agent di coding) | Il sandbox si fattura a parte: $0.25 per blocco da 20 min (dal 24 nov 2026 a blocchi da 5 min, tariffe per taglia). Esempio di terzi: run da 42 min = $0.75 di sandbox + $1.60 di token, quindi il sandbox è circa il 32% | [primaria per il prezzo] https://linear.app/changelog/2026-08-20-coding-environments ; [terzi per lo split] https://ai-cost-estimator.com/blog/linear-agent-token-cost-plus-0-25-sandbox-runtime-pricing ; https://www.usagepricing.com/blueprint/activity/linear-2026-11-24-sandbox-five-minute-billing |
| MindStudio su Upstash | Sandbox circa 1 centesimo per un giorno intero, contro $3.67 di token LLM per 10 issue | [terzi] https://www.mindstudio.ai/blog/upstash-sandbox-pricing-ai-agents (10 ott 2026) **CONTRO** |
| Fly.io | Sessione di 4 ore (2 vCPU/4GiB): da $0.23 (Sprites) a $0.95 (Modal) di solo sandbox. Il modello è una "separate bill" | [terzi, ma fornitore] https://fly.io/learn/claude-code-sandbox-cost/ |
| ACEM (arXiv 2608.02582) | Nei calcoli mette C_Infra a circa $0 "to keep the arithmetic transparent", ma dice che i costi in produzione sono "non-trivial" | [terzi, accademico] **CONTRO (debole)** |

### Cursor Cloud Agents
- "There's no separate VM, compute, or memory charge for Cloud Agents." (Kevin Neilson, staff Cursor, 9 set 2026). https://forum.cursor.com/t/what-is-the-pricing-structure-for-using-cloud-agents/156843 [primaria]
- La VM "lives within its task" e non c'è addebito per il tempo idle. https://forum.cursor.com/t/cloud-agent-time-to-live/163040/4 (15 giu 2026) [non verificato: non è chiaro se l'autore è staff]
- **Lettura:** Cursor si assorbe il costo delle VM. È un costo nel suo conto economico, quindi Cursor è un potenziale compratore. Ma il fatto che lo regali fa pensare che sia piccolo rispetto ai token.

### Claude Code on the web
- Nessun addebito separato per la VM cloud: le sessioni consumano i limiti del piano. https://fly.io/learn/claude-code-sandbox-cost/ [terzi]. Non l'ho verificato su una fonte Anthropic.

### Devin, Codex cloud, Jules, Copilot coding agent, Factory, OpenHands, Augment, Amp, Warp
- **Non verificato.** Copilot: la pagina di billing dice solo che la code review consuma minuti di GitHub Actions; per l'agente non lo dice. https://docs.github.com/en/copilot/reference/copilot-billing/models-and-pricing [primaria]

**Verdetto segmento 2:** le prove sono divise. Il dato più forte a favore è Berkeley (CPU+RAM tra il 16% e il 74% del costo totale, in crescita perché i token calano di circa 40x). Linear è la prova di mercato: fa pagare il sandbox a parte (circa 1/3 della run). Contro: diversi conti di terzi dove il sandbox è circa l'1% dei token, e Cursor e Anthropic lo regalano. Tendenza a favore (i token costano sempre meno), ma oggi la prova di disponibilità a pagare è debole.

---

## 3. Piattaforme di sandbox

- **Vercel (documentazione prezzi):** "Time spent waiting for I/O (such as network requests, database queries, or AI model calls) does not count toward Active CPU". "Its 4 GB of provisioned memory counts as 4 GB-hours, including idle time". Esempi con "10% CPU utilization, reflecting time spent waiting for LLM calls": su 30 minuti la memoria costa $0.0848 e la CPU $0.0256, cioè **la memoria è circa il 77% del conto del sandbox**. https://vercel.com/docs/sandbox/pricing (agg. 10 set 2026) [primaria]. **È la prova più diretta che la RAM durante l'attesa del LLM è la voce principale del costo del sandbox, e che oggi la paga il cliente finale.**
- **Google GKE Agent Sandbox:** fino a 3.5x di densità e "up to 75% lower per-agent cost for mostly idle workloads". Gli agenti idle vengono messi in checkpoint con i Pod snapshot, che rilasciano CPU e memoria; il ripristino "takes milliseconds". https://itbrief.com.au/story/google-cloud-boosts-ai-agent-density-with-gke-sandbox (31 lug 2026) [stampa]. **Conferma che il problema è reale, ed è un CONCORRENTE grande e gratuito.**
- **E2B:** la pausa salva anche la memoria, ma ci mette "about 4 seconds per 1 GiB of RAM"; il resume circa 1 s. https://docs.e2b.dev/sandbox/persistence [primaria]. Con 4 GiB servono circa 16 s di pausa: troppo lento per le attese brevi del LLM (secondi). Questo spazio vuoto è una mia deduzione, non l'ho verificata. ARR circa 120M$, 3 miliardi di sandbox, 94 delle Fortune 100. https://dealroom.co/news/174941-e2b-passes-3b-agent-sandboxes-on-120m-revenue-run-rate/ (23 nov 2026) [stampa]
- **Modal:** "Sandboxes ... a $300M run rate product just on its own"; "close to 3 billion sandboxes ... scale to a million concurrent". https://modal.com/blog/1-billion-annualized-run-rate-series-d (14 ott 2026) [primaria]. Ha già i memory snapshot dei sandbox, ma "Alpha". https://modal.com/docs/guide/sandbox-memory-snapshots [primaria]. Sta costruendo da sé.
- **Daytona:** 100M$ di run rate (nov 2026), bare metal proprio. Al Series A era "hardware-constrained"; Burazin ha detto: "The amount of CPU machines that we will need ... doesn't exist right now". Margini stimati per i venditori di sandbox: 30–60% contro il 75–80% del software. https://www.arr.club/research/how-daytona-went-from-1m-to-100m-in-four-quarters [terzi; la citazione di Burazin non l'ho verificata sulla fonte originale, e l'intervista AlleyWatch non la contiene]
- **Blaxel / Baseten:** standby con snapshot della memoria, resume in meno di 25 ms, "zero compute charges during standby". https://blaxel.ai/blog/how-to-keep-sandbox-warm (21 mag 2026) [primaria Blaxel, ma attribuita a Baseten]. **Costruito da sé.**
- **Upstash:** in un'ora di coding si usa l'8.3% della CPU riservata. https://upstash.com/kb/what-an-idle-agent-sandbox-actually-costs [terzi, concorrente]

**Verdetto segmento 3:** il dolore è massimo qui (margini del 30–60%, densità uguale profitto, RAM idle fatturata). Ma quasi tutti (Google, Modal, E2B, Blaxel/Baseten, Vercel con il prezzo "active CPU") stanno **costruendo** funzioni simili da soli. Il rischio "build not buy" è alto. Lo spazio possibile è la velocità: la pausa di E2B a 4 s/GiB non basta per attese di pochi secondi.

---

## 4. Analoghi: il software di efficienza infrastrutturale si vende? E con la percentuale sul risparmio?

| Azienda | Fatto | Fonte |
|---|---|---|
| Cast AI | "Cast AI operates on a savings-share model, approximately 15–20% of generated savings". Valutazione oltre 1 miliardo $ (gen 2026) | [primaria] https://cast.ai/blog/cast-ai-vs-kubecost/ (8 lug 2026); [primaria] https://www.businesswire.com/news/home/20260112261202/en/ . Nota: il marketplace AWS mostra anche un prezzo per CPU (circa $5 per CPU al mese) [terzi] |
| Zesty | "Based on actual usage and realized savings", obiettivo "1:3 ROI, minimum" | [primaria] https://zesty.co/pricing |
| ScaleOps | Series C da 130M$ a oltre 800M$ (30 mar 2026); dichiara "+450% YoY"; clienti Adobe, Wiz, DocuSign, Salesforce | [stampa] https://techcrunch.com/2026/03/30/scaleops-130m-series-c-kubernetes-efficiency-ai-demand-funding. Modello di prezzo non trovato |
| MEXT (AMD) | Acquisita da AMD il 15 giu 2026: "memory has become a critical constraint". Caso AMD IT: 2.78M$ risparmiati (82%) rispetto a comprare DRAM, su 86 host | [primaria] https://www.amd.com/en/blogs/2026/amd-acquires-mext-for-memory-optimization.html ; https://www.amd.com/en/resources/case-studies/amd-it-avoids-82-of-dram-expansion-costs.html |
| Granulate (Intel) | Comprata per 650M$ nel 2022, **chiusa** a ottobre 2024 ("discontinue the Intel Tiber App-Level Optimization product line"). Il motivo è la strategia e la crisi di Intel; ricavi non resi pubblici | [stampa] https://en.globes.co.il/en/article-intel-closes-granulate-lays-off-dozens-1001492599 |
| Spot.io (NetApp) | Comprata per circa 450M$ nel 2020, rivenduta a Flexera per circa 100M$ (insieme a CloudCheckr) a gennaio 2025 | [stampa] https://www.calcalistech.com/ctechnews/article/byzxu08vke |
| Contesto RAM | Prezzi DRAM +172% nel 2025; Amazon, Microsoft e Meta hanno fatto ordini "a qualsiasi costo" | [terzi] https://en.wikipedia.org/wiki/2024%E2%80%93present_global_memory_supply_shortage |

**Verdetto segmento 4:** la percentuale sul risparmio **funziona ed è in uso nel 2026** (Cast AI, unicorno, 15–20%; Zesty). La RAM è diventata costosa e strategica (AMD/MEXT). Ma ci sono due uscite fallite: Granulate chiusa e Spot svenduta a circa 0.22x. In entrambi i casi la startup indipendente funzionava, e il valore si è perso dentro il grande compratore.

---

## 5. Contro-prove (in sintesi)
1. Sandbox circa 1 centesimo al giorno contro $3.67 di token (MindStudio, ott 2026). [terzi]
2. Cursor: "no separate VM, compute, or memory charge" (set 2026); Claude Code on the web non ha addebito per la VM. Il costo è abbastanza piccolo da regalarlo. [primaria / terzi]
3. Google GKE fa già checkpoint degli agenti idle, con ripristino in millisecondi e "up to 75% lower per-agent cost" (lug 2026). Modal, E2B e Blaxel hanno già snapshot della memoria. [stampa / primaria]
4. Lovable ha risolto la memoria da sola (OJ, 6.5x in meno). [primaria]
5. Le VM di Cursor "live within the task": niente sandbox caldi dopo il task. [non verificato]
6. Nei margini degli app builder domina il LLM (Replit: margine tra 36% e -14% "driven by LLM costs"; Lovable: "The cost line belongs to Anthropic, OpenAI and Google"). [terzi]
7. La soluzione accademica di Berkeley (TideSand) è open source: un acquirente può prenderla gratis. [terzi]

## Cosa manca (non verificato)
- Una dichiarazione pubblica di un compratore che dica "pagheremmo per ridurre la RAM dei sandbox". **Non trovata.**
- Lo split token/sandbox di Devin, Codex cloud, Jules, Copilot, Factory, OpenHands, Augment, Amp e Warp.
- Host e costi dei 17 app builder minori elencati sopra.
- La fonte primaria della citazione di Burazin su "hardware-constrained".
