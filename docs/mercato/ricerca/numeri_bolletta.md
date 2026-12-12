# Numeri per il calcolo "bolletta RAM delle sandbox degli agenti"

Data raccolta: 2026-12-12. Raccolti con WebSearch/WebFetch. Le citazioni sono quelle restituite dallo strumento WebFetch, che **riassume** la pagina: sono estratti fedeli al testo ma, prima di usarli in un documento esterno, vanno ricontrollati sulla pagina (non l'ho verificato carattere per carattere).

**Cosa vendiamo e a chi (riga di confine):** un componente software che libera la RAM delle sandbox degli agenti AI mentre l'agente aspetta l'LLM, venduto alle aziende che fanno girare o ospitano quelle sandbox (app builder AI, coding agent, piattaforme di sandbox). Tutto quello che sta fuori da questa riga (es. "sandboxing" per la cybersicurezza) è stato scartato.

Etichette: [docs] = pagina prezzi/documentazione ufficiale; [vendor claim] = numero dichiarato dall'azienda su sé stessa; [press] = giornali/blog di settore; [estimate by others] = stime di analisti/terzi; [paper] = articolo scientifico.

Conversioni: script `/home/user/research/calc_prezzi_ram.py` (metodo 1 e metodo 2 indipendente; output riportato in fondo). 1 GiB = 1,0737 GB. Cambio EUR→USD 1,18 **non verificato** su fonte ufficiale.

---

## 1. Prezzi RAM e CPU

| quantità | valore | unità | fonte | citazione | etichetta |
|---|---|---|---|---|---|
| E2B RAM | 0.0000045 (= 0.0162/h) | $/GiB-s | https://e2b.dev/pricing | "1 GiB RAM: $0.0000045/s" | [docs] |
| E2B CPU | 0.000014 (= 0.0504/h) | $/vCPU-s | https://e2b.dev/pricing | "1 vCPU: $0.000014/s" | [docs] |
| E2B taglie default | base 2 vCPU/512 MiB; code interpreter 2 vCPU/2 GiB; desktop 8 vCPU/8 GiB | - | https://e2b.dev/pricing | "Base is 2 vCPU / 512 MiB. Code interpreter is 2 vCPU / 2 GiB. Desktop is 8 vCPU / 8 GiB." | [docs] |
| E2B piani | Pro $150/mese; Enterprise da $2,000/mese; concorrenza Pro 100 (fino 1,100), Enterprise "tens of thousands" | - | https://e2b.dev/pricing | "Pro: $150/month, plus usage costs." / "Tens of thousands of concurrent sandboxes." | [docs] |
| E2B fatturazione | su risorse riservate: stesso costo a 0% e 100% CPU | - | https://fly.io/learn/ai-sandbox-pricing/ | "the same number at 0% CPU as at 100%" | [press] (concorrente Fly) |
| Daytona RAM | 0.0162 | $/GiB-h | https://www.daytona.io/pricing | "Memory: $0.0162/h per GiB" | [docs] |
| Daytona CPU | 0.0504 | $/vCPU-h | https://www.daytona.io/pricing | "vCPU: $0.0504/h" | [docs] |
| Modal Sandbox RAM | 0.00000667 (= 0.024/h) | $/GiB-s | https://modal.com/pricing | "$0.00000667 / GiB / sec" (sandbox "billed at non-preemptible rates of 3x list price") | [docs] |
| Modal Sandbox CPU | 0.00003942 (= 0.142/h per core fisico = 2 vCPU) | $/core-s | https://modal.com/pricing | "$0.00003942 / core / sec" | [docs] |
| Modal default | 0.125 core, 128 MiB (burst oltre) | - | https://modal.com/docs/guide/sandbox-resources | "By default, each Sandbox requests 0.125 CPU cores and 128 MiB of memory and bursts beyond that as needed." | [docs] |
| Vercel Sandbox RAM | 0.0212 (≈0.0228 $/GiB-h) | $/GB-h provisioned | https://vercel.com/docs/sandbox/pricing | "Sandbox Provisioned Memory ... $0.0212/GB-hour" | [docs] |
| Vercel Sandbox CPU | 0.128 | $/Active CPU-h | https://vercel.com/docs/sandbox/pricing | "Sandbox Active CPU ... $0.128/hour" | [docs] |
| Vercel: attesa LLM | CPU non fatturata in attesa, RAM sì | - | https://vercel.com/docs/sandbox/pricing | "Time spent waiting for I/O (such as network requests, database queries, or AI model calls) does not count toward Active CPU." / "Its 4 GB of provisioned memory counts as 4 GB-hours, including idle time." | [docs] |
| Vercel default | 2 vCPU, 2 GB per vCPU (=4 GB); timeout 5 min; max 24 h (Pro) | - | https://vercel.com/docs/sandbox/pricing | "The default is 2 vCPUs." / "Each vCPU includes 2 GB of memory." | [docs] |
| Vercel ipotesi di utilizzo | 10% CPU | - | https://vercel.com/docs/sandbox/pricing | "Each example assumes 10% CPU utilization, reflecting time spent waiting for LLM calls." | [docs] |
| Vercel esempio: quota RAM nel costo | AI code validation 5 min, 2 vCPU/4 GB: CPU $0.0021, RAM $0.0071 → RAM = 77% | - | https://vercel.com/docs/sandbox/pricing | "AI code validation \| 5 min \| 2 \| 4 GB \| $0.0021 \| $0.0071 \| $0.0092" | [docs] (calcolo mio: 0.0071/0.0092) |
| Blaxel RAM (CPU inclusa) | 0.0000115 (= 0.0414 $/GB-h) | $/GB-s | https://blaxel.ai/pricing | "$0.0000115 / GB RAM · second" ; "$0 compute costs on standby"; scale-to-zero "after about 5 seconds of inactivity" | [docs] |
| Cloudflare Containers RAM | 0.0000025 (= 0.009/h) | $/GiB-s provisioned | https://developers.cloudflare.com/containers/platform/pricing/ | "+$0.0000025 per additional GiB-second"; "Memory and disk usage are based on the provisioned resources for the instance type you select" | [docs] |
| Cloudflare Containers CPU | 0.000020 (= 0.072/h), solo CPU attiva | $/vCPU-s | idem | "+ $0.000020 per additional vCPU-second" | [docs] |
| Cloudflare taglie | lite 1/16 vCPU/256 MiB; basic 1/4/1 GiB; standard-1 1/2/4 GiB; standard-2 1/6 GiB; standard-3 2/8 GiB; standard-4 4/12 GiB | - | idem | (tabella instance types) | [docs] |
| Fly Machines RAM extra | ~5 $/GB per 30 giorni (≈0.0069 $/GB-h) | $/GB-mese | https://fly.io/docs/about/pricing/ | "plus about $5 per 30 days per GB of additional RAM." | [docs] (copia del 2026-09-23) |
| Fly shared-cpu-1x 256MB | 0.0027 $/h, 1.94 $/mese | - | idem | "shared-cpu-1x \| 1 shared \| 256MB \| $0.00000075 \| $0.0027 \| $1.94" | [docs] |
| Fly Sprites RAM | 0.021875 $/GB-h usata; pausa dopo ~30 s inattività | - | https://fly.io/learn/ai-sandbox-pricing/ | "A Sprite pauses within seconds of the idle monitor seeing no activity" | [vendor claim] |
| Runloop RAM | 0.0252 | $/GB-h | https://runloop.ai/pricing | "$0.0252 / GB-hr" ; esempio "a standard 2-CPU / 4 GB devbox" | [docs] |
| Runloop CPU | 0.108 | $/CPU-h | idem | "$0.108 / CPU-hr" | [docs] |
| Northflank RAM | 0.00833 | $/GB-h | https://northflank.com/pricing | "$0.00833/ GB / hour" | [docs] |
| Northflank CPU | 0.01667 | $/vCPU-h | idem | "$0.01667/ vCPU / hour" | [docs] |
| AWS AgentCore Runtime v2 RAM | x86 0.0199, arm 0.0169 | $/GB-h | https://aws.amazon.com/bedrock/agentcore/pricing/ | "Memory (x86): $0.0199 per GB-hour (consumption)" | [docs] |
| AWS AgentCore Runtime v2 CPU | x86 0.1505, arm 0.1276 | $/vCPU-h | idem | "CPU scales to zero during I/O wait (waiting for LLM responses, tool / API calls, or database queries)." | [docs] |
| **AgentCore v2 recupera già la RAM inattiva** | dopo 120 s | - | idem | "Idle memory is reclaimed automatically in Runtime v2 after 120 seconds." | [docs] — **concorrente diretto della nostra funzione** |
| AgentCore Code Interpreter | RAM 0.00945 $/GB-h (picco), CPU 0.0895 $/vCPU-h | - | idem | "For memory resources, you're charged for the peak memory consumed up to that second." | [docs] |
| EC2 r7i.large us-east-1 on-demand | 0.1323 $/h (2 vCPU, 16 GiB) → ≤0.0083 $/GiB-h | - | https://www.economize.cloud/resources/aws/pricing/ec2/r7i.large/ | "$0.1323/hour" (sistema operativo non indicato) | [estimate by others] (aggregatore, non pagina AWS) |
| EC2 m7i.large us-east-1 on-demand | 0.1008 $/h (2 vCPU, 8 GiB); spot 0.0377 | - | https://www.doit.com/compute/spot/us-east-1/m7i.large | "On-demand: $0.1008/hr" | [estimate by others] (aggregatore) |
| EC2 prezzo implicito RAM | (0.1323−0.1008)/8 = 0.0039 $/GiB-h | - | calcolo mio | r7i e m7i hanno stessi vCPU, r7i ha 8 GiB in più | calcolo |
| Hetzner AX162 | 614 €/mese, 128 GB DDR5 ECC (prezzo dopo aumento 15/06/2026) | - | https://www.hetzner.com/dedicated-rootserver/ax162/ | "€614.00 per month, excl. VAT" | [docs] |
| Hetzner upgrade RAM | 119 €/mese per gradino 64 GB DDR5 ECC (≈1.86 €/GB-mese ≈ 0.0032 $/GiB-h) | - | https://docs.hetzner.com/robot/general/pricing/price-list-for-additional-products | "Per 64 GB step: €119.00" | [docs] |
| Hetzner aumento prezzi | dal 15/06/2026, es. CCX13 15.99→42.99 € | - | https://docs.hetzner.com/general/infrastructure-and-availability/price-adjustment/ | "The price adjustment applies to new orders and cloud instance rescales starting from 15 June 2026" | [docs] (motivo non indicato) |

### Riepilogo $/GiB-ora RAM (script, due metodi coincidono)
Blaxel 0.0444 (CPU inclusa) · Runloop 0.0271 · Modal 0.0240 · Vercel 0.0228 · AgentCore v2 x86 0.0214 · E2B 0.0162 · Daytona 0.0162 · AgentCore Code Interp. 0.0102 · Cloudflare 0.0090 · Northflank 0.0089 · Fly Machines 0.0075 · EC2 implicito 0.0039 (limite sup. r7i tutto-RAM 0.0083) · Hetzner upgrade 0.0032.
→ Le piattaforme sandbox vendono la RAM a **~4–14× il costo grezzo** (EC2/Hetzner). Chi ospita in proprio paga ~0.003–0.008 $/GiB-h.

---

## 2. Volumi e ricavi

| quantità | valore | unità | fonte | citazione | etichetta |
|---|---|---|---|---|---|
| E2B sandbox avviate (cumulative) | 3 miliardi (1 mld giugno 2026, 2 mld ottobre, 3 mld ~novembre) | avvii | https://dealroom.co/news/174941-e2b-passes-3b-agent-sandboxes-on-120m-revenue-run-rate/ | "E2B says it has crossed 3 billion cumulative sandbox launches." | [vendor claim] via [press] |
| E2B ritmo implicito | ~33 M/giorno (ott→nov: 1 mld in ~30 gg); ~8 M/giorno (giu→ott) | avvii/giorno | calcolo mio da sopra | — | calcolo (date approssimate, non verificate al giorno) |
| E2B ARR | ~120 M$ (ottobre 2026), da 8 M$ un anno prima | $/anno | idem | "disclosed roughly $120 million in annualised recurring revenue in October, up 15x from $8 million a year earlier" | [vendor claim] via [press] |
| E2B ARR (altra fonte) | ">100 M$"; ~200,000 team | - | https://www.webull.com/news/15871750432908288 | "passed $100 million in annual recurring revenue (ARR)" / "Close to 200,000 teams use E2B." | [press] (titolo dice 120M: incoerenza) |
| E2B ARR stima Sacra | 120 M$ fine ott 2026, da 16 M$ fine 2025 | - | https://sacra.com/c/e2b/ | "Sacra estimates that E2B reached $120M in annualized revenue at the end of October 2026" | [estimate by others] |
| E2B Fortune 100 | 94 iscritte (non = paganti) | - | https://sacra.com/c/e2b/ | "Registrations do not establish paid enterprise deployments." | [vendor claim] |
| Modal run-rate totale | >1 mld $ (ott 2026), valutazione 15.75 mld | $/anno | https://modal.com/blog/1-billion-annualized-run-rate-series-d | "We recently crossed $1B in annualized run rate" | [vendor claim] |
| **Modal run-rate solo Sandbox** | **300 M$** | $/anno | idem | "Sandboxes exploded and three years later, it's a $300M run rate product just on its own." | [vendor claim] |
| Modal sandbox / ricavi | ~1/3 | - | https://siliconangle.com/2026/10/14/ai-cloud-startup-modal-raises-750m-at-15-75b-valuation/ | "Nearly a third of Modal's revenue comes from Sandboxes." | [press] |
| Modal sandbox avviate | ~3 miliardi cumulative; 1 M concorrenti | - | https://modal.com/blog/1-billion-annualized-run-rate-series-d | "We've spun up close to 3 billion sandboxes, and they scale to a million concurrent." | [vendor claim] |
| Daytona | ricavi run-rate ×25 gen→set 2026, cifra assoluta NON dichiarata; Series B 60 M$ a 1 mld $ (ott 2026) | - | https://valueaddvc.com/pulse/daytona-60m-series-b-1b-valuation-2026 | "with revenue up 25-fold since January." | [press] (cita Fortune) |
| Daytona clienti | Anthropic, OpenAI, Nvidia, Cursor, Cognition, Meta, Cohere | - | idem | (lista dal report Fortune) | [press] |
| Daytona volume esempio | Writer: 300,000 sandbox in un mese | - | https://sacra.com/c/daytona/ | "provisioning 300,000 Daytona sandboxes in a month" | [vendor claim] |
| Daytona stima spesa Meta Muse | 2.8 mld $ spesa sandbox per 100 M utenti | - | https://valueaddvc.com/pulse/daytona-60m-series-b-1b-valuation-2026 | "$2.8 billion sandbox-spend estimate for Meta's Muse product serving 100 million users" | [estimate by others] (ipotetico, non verificato) |
| Blaxel scala | "50,000+ concurrent machines" | - | https://blaxel.ai/pricing | "50,000+ concurrent machines" | [vendor claim] |
| Lovable ARR | 600 M$ (set 2026) | $/anno | https://www.sacra.com/c/lovable | "reached $600M in annualized revenue by September 2026" | [estimate by others] |
| Lovable progetti | >70 M totali (set 2026); >1 M nuovi/settimana | progetti | idem | "more than 70 million projects created by September 2026" / "process more than 1 million new projects per week" | [vendor claim] via Sacra |
| Lovable margine lordo | 36% (mag 2025), obiettivo 65% H2 2026 | - | idem | "gross margin was 36% in May 2025" | [estimate by others] |
| Lovable usa Modal | esiste case study Modal–Lovable | - | https://modal.com/blog/lovable-case-study | (solo titolo visto, contenuto non letto) | [vendor claim] — non l'ho verificato |
| Replit ARR | 150 M$ (set 2025, dichiarato); ~525 M$ (apr 2026, stima Sacra); obiettivo 1 mld fine 2026 | $/anno | https://valueaddvc.com/blog/replit-company-deep-dive | "Sacra estimate of about $525M in April 2026" | [vendor claim] / [estimate by others] |
| Replit utenti | >60 M | - | idem | "more than 60 million users worldwide" | [vendor claim] |
| Replit margine lordo | ~85% (non confermato); costo principale = inferenza | - | idem | "Replit has not confirmed." | [estimate by others] |
| Bolt ARR | 40 M$ (mar 2025, ultimo dato trovato) | $/anno | https://sacra.com/c/bolt-new/ | "hit $40M in annual recurring revenue (ARR) in March 2025" | [estimate by others] |
| **Bolt: niente sandbox cloud** | ambiente nel browser (WebContainers) | - | idem | "runs development environments directly in the browser rather than spinning up cloud containers" | [estimate by others] — **Bolt è FUORI dalla nostra riga** |
| Bolt margine lordo | ~40% (mag 2025) | - | idem | "roughly 40% gross margins as of May 2025" | [estimate by others] |
| Cursor ARR | >4 mld $ (inizio giugno 2026) | $/anno | https://dealroom.co/news/134107-cursor-tops-4b-annualized-revenue/ | "has surpassed $4 billion in annualised revenue as of early June 2026" | [press] (fonte anonima) |
| Cursor Cloud Agents | lancio febbraio 2026; nessun volume pubblico trovato | - | idem | "The acceleration was attributed in part to the February 2026 launch of Cursor's Cloud Agents tool." | [press] |

### Durata sessioni
| quantità | valore | unità | fonte | citazione | etichetta |
|---|---|---|---|---|---|
| RapidNative durata sessione | mediana 2–4 min, media ~10 min; 75% <10 min | min | https://www.rapidnative.com/blogs/how-building-an-os-in-the-browser-saved-us-on-sandboxes | "The median session is 2 to 4 minutes. The average is about 10." | [vendor claim] (app builder, ~78K sessioni) |
| Vercel timeout default | 5 min | min | https://vercel.com/docs/sandbox/pricing | "The default timeout is 5 minutes." | [docs] |
| Attesa utente fra turni | mediana 2.4 min (Azure Copilot), 1.6 min (FreeInference) | min | https://arxiv.org/pdf/2611.35212 | "Median user idle time between turns is 2.4 min (Azure Copilot) and 1.6 min (FreeInference)" (parafrasi dello strumento) | [paper] |

---

## 3. Quanto tempo la sandbox è ferma ad aspettare, e quanta RAM

| quantità | valore | unità | fonte | citazione | etichetta |
|---|---|---|---|---|---|
| **Ambar: attesa LLM (RL/valutazione)** | **72% (E) e 81% (H)** | % tempo task | https://arxiv.org/pdf/2611.35212 (Ambar, 25 nov 2026) | "Sandboxes that run RL and evaluation jobs spend most of their time waiting for the LLM: 72% in E and 81% in H." | [paper] — **confermato** |
| Ambar: attesa utente (interattive) | 90% (A) e 66% (D) | % tempo | idem | "Interactive sandboxes spend most of their time waiting for the user: 90% in A and 66% in D." | [paper] |
| Ambar: RAM richiesta vs usata | richiesta 93% e 96% della RAM host, usata 68% e 57%; core usati 5.6% e 9.1% | % host | idem | "memory reservations approach full capacity while more than 90% of CPU cores remain idle." | [paper] |
| Ambar: RAM per sandbox | mediana fine task 396 MB (SWE-agent), 635 MB (DABStep); valutazione 800 MB riservati | MB | idem | (parafrasi dello strumento) | [paper] |
| Ambar: composizione RAM container | ambiente 40–46%, harness agente 28%, piattaforma 24–27%, processi del task 2.5–6% | % | idem | (parafrasi) — dev server/language server **non nominati** | [paper] |
| Ambar: risultato | +5.9× agenti per server, +5.0× uso CPU, P99 +6.3% max | - | https://arxiv.org/abs/2611.35212 | (abstract) | [paper] |
| AWS paper "Held While Waiting" | calcolo 0.2–1.5% del tempo di un passo; il resto attesa modello; attesa mediana 2.7 s | % | https://arxiv.org/pdf/2611.26480 | "only 0.2 to 1.5 per cent is computation; the rest is waiting on the model." | [paper] (agenti AgentCore, non sandbox di sviluppo) |
| TideSand | throughput 3.8–10× vs prenotazione rigida; allocazioni 2–16 GB | - | https://arxiv.org/pdf/2611.31118 | "3.8–10× higher throughput than strict reservation" ; demand "typically falls to a fraction of the requested resources while agents wait for LLM responses" | [paper] — **nessuna % di attesa** |
| AgentZip | RAM sandbox ridotta fino 8.7× (Linux 2.1×); compressione allineata alle attese LLM | - | https://arxiv.org/abs/2609.11294 | "AgentZip reduces sandbox-owned memory by up to 8.7x, compared with 2.1x for the Linux configuration." | [paper] — **nessuna % di attesa nell'abstract** (PDF non letto: budget esaurito) |
| TenonAgent | traccia: ~150 MB a regime dopo picco 469 MB; oversubscription fino 8.6× | - | https://arxiv.org/pdf/2611.00051 | "plateauing at roughly 150 MB after a 469 MB burst in our representative trace" | [paper] |
| Tool locali = 39% latenza coding agent | 39% bash, resto ~LLM | % | https://upstash.com/kb/what-an-idle-agent-sandbox-actually-costs (cita arXiv 2609.19947v2) | "39% of coding-agent latency" | [press] che cita [paper] (non verificato alla fonte) |
| Taglia tipica app builder | 2 vCPU / 4 GB (Expo/Metro dev server) | - | https://www.rapidnative.com/blogs/how-building-an-os-in-the-browser-saved-us-on-sandboxes | "An Expo/Metro dev server wants about 2 vCPUs and 4 GB of RAM, the default on most platforms." | [vendor claim] |
| Next.js dev Turbopack | ~7 GB+ vs ~3 GB Webpack | GB | https://github.com/vercel/next.js/discussions/93451 | titolo: "Turbopack excessive memory usage (~7GB+) in dev mode compared to Webpack (~3GB)" | segnalazione utente (solo titolo letto) |
| tsserver fuori controllo | 61.5 GB in un caso | GB | https://claudeissues.com/issue/87301-typescript-lsp-tsserver-spawned-with-no-memory-cap-one-per-session-runaway-insta | titolo: "tsserver spawned with no memory cap (one per session) — runaway instance reached 61.5 GB" | segnalazione utente (solo titolo; caso estremo) |

**Non trovato / non letto (budget di fetch esaurito):** misure sistematiche di RSS di Vite, pyright, tsserver su progetti tipici. Serve un nostro esperimento.

---

## 4. Dimensione mercato (stime altrui)

| quantità | valore | fonte | citazione | etichetta |
|---|---|---|---|---|
| Report "sandboxing market" (ResearchAndMarkets, TBRC, ecc.) | — | https://www.researchandmarkets.com/reports/6104604/sandboxing-market-report | sono mercati di **cybersicurezza** (analisi malware) | **scartati: fuori dalla riga** |
| ZipDo / Gitnux "AI agent sandbox industry statistics" | non letto | https://zipdo.co/ai-agent-sandbox-industry-statistics/ | — | siti di statistiche di bassa qualità; non letto |
| Proxy dal basso (somma di ricavi dichiarati) | Modal sandbox 300 M$ + E2B ~120 M$ + Daytona (ignoto) + Vercel/Cloudflare/Blaxel/Runloop (ignoti) → **almeno ~420 M$/anno** di run-rate pubblico per sandbox gestite (ott–nov 2026) | fonti sezione 2 | — | calcolo mio da [vendor claim]; esclude chi si ospita da solo (Lovable, Replit, Cursor) |

Nessuna stima di analisti specifica per "agent sandbox" trovata con numero e fonte affidabile.

---

## 5. Spesa infrastruttura degli app builder

| quantità | valore | fonte | citazione | etichetta |
|---|---|---|---|---|
| **RapidNative "10–30k$"** | stima di costo sandbox evitato (dall'inizio): >10,000 $ fino a ~30,000 $ | https://www.rapidnative.com/blogs/how-building-an-os-in-the-browser-saved-us-on-sandboxes | "more than $10,000, and up to about $30,000 depending on how you size the machines." | [vendor claim] — **fonte trovata** |
| RapidNative dettaglio 2 vCPU/4 GB | Cloudflare ~10,500; E2B ~11,900; Vercel ~12,200; Daytona ~14,000; Modal ~18,200 $ | idem | "2 vCPU / 4 GB ... E2B '~$11,900'" | [vendor claim] |
| RapidNative mensile | ~700–1,250 $/mese oggi; a 10× uso 85–150 k$/anno | idem | "roughly $700 to $1,250 every month we don't pay" | [vendor claim] |
| RapidNative ore | 57,500 ore se tenuto vivo con l'utente; 27,000 se spento dopo 10 min | idem | "Killing the sandbox 10 minutes after the last click needs about 27,000 hours." | [vendor claim] |
| Lovable margine lordo | 36% (mag 2025) | https://www.sacra.com/c/lovable | "gross margin was 36% in May 2025" | [estimate by others] |
| Bolt margine lordo | ~40% (mag 2025) | https://sacra.com/c/bolt-new/ | "roughly 40% gross margins as of May 2025" | [estimate by others] |
| Replit | costo principale = inferenza modelli, non compute | https://valueaddvc.com/blog/replit-company-deep-dive | "the main cost is model inference" (parafrasi) | [estimate by others] |
| AWS paper: compute vs token | il conto compute è "pochi %" del conto token | https://arxiv.org/pdf/2611.26480 | "a few per cent" of the model-token bill | [paper] — **rischio per il nostro valore: la RAM sandbox può essere piccola rispetto ai token** |

Nessuna cifra pubblica assoluta di spesa hosting/compute per Lovable, Replit, Cursor trovata.

---

## Rischi trovati (dentro la riga, da dire a Mirko)
1. **AWS AgentCore Runtime v2 recupera già la RAM inattiva dopo 120 s**; Blaxel mette in standby dopo ~5 s; Fly Sprites dopo ~30 s. Il problema è riconosciuto e alcuni fornitori lo risolvono già (per sé). Non è prova che l'idea sia chiusa: E2B, Daytona, Modal, Vercel, Cloudflare fatturano ancora la RAM riservata durante l'attesa (fonti [docs] sopra).
2. Bolt non usa sandbox cloud (fuori riga).
3. Il compute può essere pochi % del costo token (paper AWS, agenti non di sviluppo).

---

## Output dello script (`python3 -I /home/user/research/calc_prezzi_ram.py`)
```
fornitore                                      metodo1 $/GiB-h    metodo2
E2B                                                    0.01620    0.01620
Modal sandbox                                          0.02401    0.02398
Blaxel (GB)                                            0.04445    0.04445
Cloudflare Containers                                  0.00900    0.00900
Daytona                                                0.01620    0.01620
Vercel Sandbox (GB)                                    0.02276    0.02276
Runloop (GB)                                           0.02706    0.02706
Northflank (GB)                                        0.00894    0.00894
AgentCore Runtime v2 x86 (GB)                          0.02137    0.02137
AgentCore Code Interpreter (GB)                        0.01015    0.01015
Fly Machines (GB, ~$5/30d)                             0.00746    0.00746
EC2 r7i.large tutto-RAM (limite sup.)                  0.00827    0.00394
EC2 m7i.large tutto-RAM (limite sup.)                  0.01260    0.00394
Hetzner upgrade 64GB (EUR->$)                          0.00323    0.00322
Hetzner AX162 tutto-RAM (EUR->$)                       0.00833    0.00974
E2B avvii/giorno (Ott->~Nov): 33,333,333 ; (Giu->Ott): 8,333,333
Modal sandbox / totale: 0.3
```
Nota: per molte righe il "metodo 2" è solo la stessa cifra riletta da un'altra unità della stessa pagina (non davvero indipendente). Indipendenti sono: Modal (sandbox = 3× prezzo funzioni), EC2 (differenza r7i−m7i), Hetzner (prezzo orario vs mensile).

Limite della ricerca: budget WebFetch (100/ora condiviso) esaurito a fine lavoro; non letti: PDF AgentZip, caso studio Modal–Lovable, issue GitHub su memoria dev server, prezzi EC2 dalla pagina ufficiale AWS.
