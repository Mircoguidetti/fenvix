# Piattaforme sandbox per agenti AI: cosa fanno già con la memoria inattiva

Data della ricerca: 2026-12-12. Autore: Claude (ricerca su web; non ho fatto test sulle piattaforme).

**Cosa vendiamo e a chi (riga richiesta da CLAUDE.md):** un componente software che libera la RAM delle sandbox degli agenti AI mentre l'agente aspetta l'LLM. Lo vendiamo a chi fa girare sandbox lato server: app builder AI, agenti di coding, piattaforme sandbox. In questo file conta solo il prezzo della RAM delle sandbox e quello che le piattaforme fanno già con la RAM inattiva. Tutto il resto (GPU, inferenza) l'ho escluso.

Etichette:
- **[docs]**: documentazione o pagina prezzi ufficiale, letta da me.
- **[vendor claim]**: il venditore lo dice (blog, comunicato), non è verificabile.
- **[press]**: lo riporta un giornale o un terzo.
- **[not verified]**: non l'ho verificato, oppure viene solo da una lista di terzi.

Come ho letto le pagine: con WebFetch (riassunto fatto da un modello piccolo, che può sbagliare) e con `curl` più estrazione del testo. Le copie grezze sono in `/home/user/research/raw/`. Le citazioni prese da `raw/*.txt` sono il testo letterale della pagina. Quelle prese da WebFetch le ho segnate come "(WebFetch)": il modello piccolo a volte riformula, quindi non sono garantite parola per parola.

Calcoli: `/home/user/research/calc/ram_prices.py` (output in `ram_prices.out`). Ogni conversione da prezzo al secondo a prezzo all'ora l'ho rifatta in un secondo modo, usando il prezzo mensile o l'esempio del venditore. Tutti i controlli tornano.

---

## 1. Risultato in una tabella: chi fattura la RAM mentre l'agente aspetta

"Attesa" = i 5-30 s in cui l'agente aspetta l'LLM, con la sandbox ancora accesa.

| Piattaforma | RAM fatturata durante l'attesa (sandbox accesa)? | Pausa/standby automatica con RAM salvata | Dopo quanto tempo di inattività | Fonte |
|---|---|---|---|---|
| **AWS AgentCore Runtime V2** | Solo la RAM "usata". La RAM che l'agente libera viene recuperata "within minutes" (prezzi: "after 120 seconds") | Sessione terminata dopo 15 min di inattività. Suspend/resume con snapshot di memoria "coming soon" | Recupero RAM: 120 s secondo la pagina prezzi, "minutes" secondo il blog. Un test di terzi non vede uno scalino a 120 s | [docs] + [vendor claim] + [press] |
| **AWS AgentCore Code Interpreter / Browser** | Fatturata la RAM **di picco** "up to that second". Attesa I/O gratis solo per la CPU | no | – | [docs] (WebFetch) |
| **AWS Lambda MicroVMs** (nuovo, giugno 2026) | Sì: il baseline configurato mentre la microVM gira | Sì, suspend con memoria e disco | minimo **60 s** (`maxIdleDurationSeconds` min 60) | [docs] |
| **Vercel Sandbox** | **Sì**: "4 GB of provisioned memory counts as 4 GB-hours, including idle time". La CPU invece solo quando attiva | Solo snapshot del filesystem / sandbox persistenti (stop + resume) | timeout di default 5 min | [docs] |
| **Blaxel** (comprata da Baseten, set. 2026) | Durante il collegamento attivo sì (RAM allocata). Poi standby: **non fatturata** | **Sì, snapshot di RAM + processi**, resume "under 25ms" | **~15 s** senza connessioni (docs). La pagina prezzi dice "~5 seconds" | [docs] |
| **Fly Sprites** | Fatturata la RAM **effettivamente usata** mentre attiva. Pausa "warm": non fatturata | Sì, "warm" = VM sospesa con memoria. Resume 100-500 ms | **~30 s** | [docs] |
| **Fly Machines** | Sì, mentre gira (RAM del preset) | Suspend con snapshot Firecracker (≤2 GB consigliato) | autostop del proxy "every few minutes" | [docs] |
| **E2B** | Sì: RAM allocata, al secondo, mentre la sandbox gira | Pausa con RAM e filesystem. Pausa ~4 s per GiB, resume ~1 s. Non fatturata in pausa | Solo al timeout (`onTimeout: "pause"`, minimo pratico = timeout impostato) | [docs] |
| **Daytona** | Sì: "Billed for all reserved resources" quando avviata | Solo VM sandbox: pausa con memoria non fatturata. I container perdono la memoria allo stop | auto-pausa VM 60 min, auto-stop container 15 min | [docs] |
| **Modal Sandboxes** | Sì: `max(request, actual)`. Con la richiesta di default (128 MiB) si paga la RAM **realmente usata** al secondo | Snapshot di memoria (Alpha), ma lo snapshot **termina** la sandbox | manuale | [docs] |
| **Cloudflare Sandbox/Containers** | Sì: memoria **provisioned** mentre il container è attivo. CPU solo se attiva | Va in sleep e perde lo stato. Snapshot solo del filesystem (beta) | `sleepAfter` default **10 min** | [docs] |
| **Upstash Box** | **No: memoria gratis**, si paga solo la CPU attiva | Pausa (solo filesystem) | idle timeout 1 h / 6 h | [docs] |
| **Render Sandboxes** (beta) | Sì: "$0.019 per GB-hour … provisioned memory (regardless of actual usage)" | Suspend (filesystem) | minimo **300 s** | [docs] |
| **DigitalOcean MicroVMs** (GA nov. 2026) | Sì mentre gira | Pausa con memoria, file e processi. Non fatturata | default **5 min** (non si può disattivare) | [docs] |
| **Azure Container Apps Sandboxes** (GA 2026) | Sì mentre gira (fonte: tabella di terzi) | Auto-suspend con modalità memoria (disco + RAM) | timeout configurabile | [docs] per suspend, [not verified] per i prezzi |
| **Azure dynamic sessions** | Code interpreter: per sessione allocata, a ore. Custom: nodi E16 dedicati | no (la sessione viene cancellata) | cooldown 300-3600 s | [docs] |
| **Tensorlake** | Sì: "allocated capacity while the sandbox is running". CPU solo attiva | Suspend con snapshot di memoria e processi | default 600 s | [docs] |
| **Freestyle** | Sì (vCPU + GiB a ore) | Pausa con memoria e processi | `idleTimeoutSeconds` configurabile | [docs] |
| **Runloop** (in chiusura) | Sì | Suspend solo del disco | – | [docs] |
| **Morph Cloud** | Sì (MCU) | Pausa con memoria, "only charged for storage" | TTL configurabile | [docs] |
| **Koyeb** (comprata da Mistral, feb. 2026) | Sì (a istanza) | "Light Sleep": snapshot della VM, wake ~200 ms | idle rilevato via eBPF | [vendor claim] |
| **Unikraft Cloud** | $0 da inattivo | Scale-to-zero "stateful" con snapshot | cooldown in **millisecondi** (esempio 2000 ms) | [docs] |
| **CodeSandbox / Together** | – | Ibernazione con snapshot di memoria **compressi lz4** | 5 min (utenti free) | [vendor claim] |
| **GitHub Copilot cloud sandbox** | Sì: "memory allocated … not the memory actively in use" | stop | – | [docs] |
| **Sailboxes** (Sail Research) | Solo la RAM **fisica realmente tenuta**, page cache compresa, e "Sail gradually frees unused cache" | sleep/pausa non fatturati | – | [docs] |
| **Google GKE Agent Sandbox + Pod snapshots** | Sì (prezzi GKE normali) | Snapshot gVisor con memoria. Usato "to suspend idle agents" | manuale o via SDK | [docs] + [press] |
| **Agent Substrate (Google → CNCF, OSS)** | – (software) | Snapshot degli "actor" inattivi fuori dalla memoria, resume <500 ms | "When the turn finishes" | [vendor claim] |
| **Claude Managed Agents** | $0.08 per session-hour "active". "Idle sessions aren't charged" | – | – | [press] (TrueFoundry), [not verified] sulla doc Anthropic |

**Lettura in breve:**
1. **Chi NON fattura la RAM durante l'attesa breve (5-30 s), oggi:** Upstash Box (la RAM non la fattura mai). AWS AgentCore Runtime V2 (fattura solo la RAM usata e recupera quella liberata, ma solo dopo **minuti**). Sailboxes (RAM fisica usata, con recupero graduale della page cache). Fly Sprites (RAM usata, poi pausa dopo ~30 s). Blaxel (standby dopo ~15 s, o ~5 s secondo la pagina prezzi).
2. **Chi la fattura per intero durante l'attesa:** Vercel (scritto in modo esplicito), E2B, Daytona, Cloudflare, Render, DigitalOcean, Lambda MicroVMs, GitHub, Tensorlake, Freestyle, Morph, Northflank, Beam, Runloop, Namespace.
3. **Nessuna piattaforma**, nelle fonti lette, ferma solo i processi ricostruibili (dev server, language server, watcher) tenendo viva la sandbox. Tutte fanno "tutto o niente": snapshot dell'intera VM, oppure recupero delle sole pagine libere (balloon / free page reporting). Le più vicine:
   - **Sprites** ha i "Services" che il runtime riavvia dopo un cold wake.
   - **AgentCore V2** recupera la memoria "as your agent releases it": solo quella liberata dall'agente, non quella tenuta da un dev server.
   - **DeepSeek DSec** (interno, non in vendita) usa DAMON + free page reporting e dichiara −21,2 % di memoria.
   - **CodeSandbox** comprime gli snapshot di memoria con lz4, ma solo durante l'ibernazione.

---

## 2. Prezzi RAM e CPU (copiati dalle pagine ufficiali)

Conversione all'ora fatta dal programma `calc/ram_prices.py`. Ho visto tutte le pagine il 2026-12-12, salvo dove è indicato.

| Piattaforma | RAM | CPU | URL | Etichetta |
|---|---|---|---|---|
| E2B | $0.0000045/GiB-s = **$0.0162/GiB-h** | $0.000014/vCPU-s ($0.0504/h) | https://e2b.dev/pricing | [docs] (WebFetch) |
| Daytona | **$0.0162/h per GiB** | $0.0504/h per vCPU | https://www.daytona.io/pricing | [docs] (WebFetch) |
| Modal Sandboxes | $0.00000667/GiB-s = **$0.0240/GiB-h** (3x le Functions) | $0.00003942/core-s (1 core = 2 vCPU) | https://modal.com/pricing | [docs] (WebFetch) |
| Vercel Sandbox | **$0.0212/GB-h** provisioned, minimo 1 min | $0.128/h Active CPU | https://vercel.com/docs/sandbox/pricing | [docs] |
| Cloudflare Containers | $0.0000025/GiB-s = **$0.009/GiB-h** | $0.000020/vCPU-s, solo uso attivo | https://developers.cloudflare.com/containers/pricing/ | [docs] |
| Fly Machines | RAM extra $6.00/GB/mese = **$0.0083/GB-h** | preset (shared $8.465e-7/vCPU-s) | https://fly.io/docs/about/pricing/ | [docs] |
| Fly Sprites | **$0.021875/GB-h "Actual memory usage"** | $0.0385/CPU-h (cpu.stat) | https://sprites.dev/ | [docs] |
| Blaxel | **$0.0000115/GB-s = $0.0414/GB-h**, CPU compresa | compresa | https://blaxel.ai/pricing | [docs] |
| AWS AgentCore Runtime V2 | **$0.0169/GB-h** (arm, consumo), $0.0199 (x86) | $0.1276/vCPU-h (arm) | https://aws.amazon.com/bedrock/agentcore/pricing/ | [docs] (WebFetch) |
| AWS AgentCore V1 (confronto) | $0.00945/GB-h | $0.0895/vCPU-h | stessa pagina + articolo Builder Center | [docs]/[press] |
| AWS Code Interpreter / Browser | $0.00945/GB-h (picco) | $0.0895/vCPU-h | stessa pagina | [docs] (WebFetch) |
| AWS Lambda MicroVMs | $0.0000036667/GB-s = **$0.0132/GB-h** | $0.0000276944/vCPU-s | https://aws.amazon.com/lambda/pricing/ (nell'esempio) | [docs] |
| Runloop | **$0.0252/GB-h** | $0.108/CPU-h | https://www.runloop.ai/pricing | [docs] |
| Morph Cloud | 1 MCU = 1 vCPU-h + 4 GB RAM-h, $0.05/MCU. MCU = max(vCPU, ceil(RAM/4GiB), …) | idem | https://cloud.morph.so/web/subscribe | [docs] |
| Northflank | **$0.00833/GB-h** | $0.01667/vCPU-h | https://northflank.com/pricing | [docs] |
| Upstash Box | **Memoria gratis** | $0.10 per CPU-ora attiva | https://upstash.com/docs/box/overall/pricing | [docs] |
| Koyeb | "starting at $0.000001/second" (per istanza) | – | blog Koyeb Sandboxes | [vendor claim] |
| Beam (Performance) | **$0.01/GiB-h** (Shared $0.0055, Spot $0.00135) | $0.05/vCPU-h | https://www.beam.cloud/pricing | [docs] |
| Freestyle | **$0.0129/GiB-h** | $0.04032/vCPU-h | https://www.freestyle.sh/pricing | [docs] |
| Tensorlake | **$0.015/GB-h** (Pro $0.009) | $0.07/core-h attiva | https://docs.tensorlake.ai/faqs/pricing-limits-faq | [docs] |
| DigitalOcean MicroVMs | **$0.0085/GiB-h** | $0.022/vCPU-h | https://docs.digitalocean.com/products/microvms/details/pricing/ | [docs] |
| Render Sandboxes | **$0.019/GB-h** provisioned | $0.12/CPU-h usata | https://render.com/docs/sandboxes-limits | [docs] |
| GitHub Copilot cloud sandbox | $0.000003/GiB-s = **$0.0108/GiB-h** allocata | $0.000024/vCPU-s | https://docs.github.com/en/billing/concepts/product-billing/cloud-and-local-sandboxes | [docs] |
| Namespace | $0.0015 per "unit minute" (1 vCPU + 2 GB) | idem | https://namespace.so/docs/workspaces/billing-and-limits | [docs] |
| Sailboxes | **$0.008/GiB-h di RAM usata** | $0.015/vCPU-h usata | https://docs.sailresearch.com/sailboxes-pricing | [docs] |
| Bunny Sandbox | $0.005/GB-h (incrementi da 64 MB) | $0.02/core-h | https://bunny.net/blog/introducing-bunny-sandbox-... | [vendor claim] |
| Unikraft Cloud | piani a canone ($0/$39/$199), "Idle Cost $0" | – | https://unikraft.com/pricing | [docs] |
| Azure dynamic sessions | Code interpreter: per sessione, a ore | – | https://learn.microsoft.com/en-us/azure/container-apps/billing | [docs] |
| GKE Agent Sandbox | prezzi GKE normali, nessun sovrapprezzo | – | sandbox.watch | [not verified] |
| CodeSandbox SDK / Together | "$0.01486 per VM credit" | – | sandbox.watch | [not verified] |
| Deno Sandbox | $0.025/GiB-h | $0.10/CPU-h | sandbox.watch | [not verified] |
| LangSmith Sandboxes | $0.01845/GiB-h | $0.0576/vCPU-h | sandbox.watch | [not verified] |

Controlli indipendenti (da `calc/ram_prices.out`):
- E2B per secondo × 3600 = 0.0162, uguale al prezzo orario pubblicato da Daytona.
- Fly: 6.00/720 = 0.00833, contro 0.00834 dal prezzo al secondo.
- Lambda: dall'esempio AWS, 99.00 $ / (13.5M s × 2 GB) = 3.667e-6 $/GB-s.
- Vercel: l'esempio ufficiale (4 GB per 5 min = $0.0071) torna.
- DigitalOcean: 2 × 0.022 + 4 × 0.0085 = 0.078, uguale alla tabella.

**Fascia di prezzo della RAM per le sandbox gestite:** da $0.008 a $0.042 per GB-ora. Valore tipico: ~$0.016-0.024 (E2B, Daytona, Modal, Vercel, Sprites, AgentCore V2).

---

## 3. Scheda per piattaforma (citazioni letterali)

### AWS Bedrock AgentCore Runtime / Code Interpreter (attenzione speciale)
- **Fatturazione a consumo.** [docs] https://docs.aws.amazon.com/bedrock-agentcore/latest/devguide/agents-tools-runtime.md: "The service aligns CPU billing with actual active processing - typically eliminating charges during I/O wait periods when agents are primarily waiting for LLM responses - while continuously maintaining your session state."
- **Memoria V2.** [docs] https://docs.aws.amazon.com/bedrock-agentcore/latest/devguide/runtime-how-it-works.html: "By default, V2 charges based on what your agent actively uses. AgentCore Runtime reclaims memory as your agent releases it, and reduces platform overhead."
- **Default e baseline**, stessa pagina: "each session uses the default allocation of 2 vCPU and 8 GB of memory. You pay for the vCPU and memory that your agent actively uses, billed per second". Con il baseline impostato: "you pay for the baseline until the session is terminated".
- **Durata della sessione**, stessa pagina: "Session ended due to inactivity (15 minutes), reaching maximum lifetime (8 hours)".
- **Pagina prezzi.** [docs] (WebFetch) https://aws.amazon.com/bedrock/agentcore/pricing/: "Idle memory is reclaimed automatically in Runtime v2 after 120 seconds". Code Interpreter/Browser fatturano "the peak memory consumed up to that second". Minimo fatturato 128 MB.
- **Blog AWS del 18 set. 2026.** [vendor claim] https://aws.amazon.com/blogs/machine-learning/the-new-agentcore-runtime-elastic-optimized-and-consistently-fast-starts/: "reclaiming memory as a session releases it instead of holding it at the peak"; "not for idle CPU waiting for I/O". Suspend/resume con memory snapshotting è indicato come "coming soon".
- **Blog AWS del 12 nov. 2026.** [vendor claim]: "The runtime now reclaims memory within minutes of the agent releasing it." Isolamento con "Firecracker micro virtual machine".
- **Misura di terzi.** [press] AWS Builder Center, "I measured AgentCore Runtime V1 against V2": la RAM V2 costa ~1.8x per GB-h ($0.0169 contro $0.00945). Un agente a memoria piatta costa **2.8x** in V2. Il recupero della memoria **non mostra uno scalino a 120 s**: dopo un picco liberato, la memoria scende gradualmente in circa 1-59 minuti. Una sessione vuota resta a ~1.0 GB su V2. Secondo l'autore, "idle" vuol dire memoria rilasciata dall'agente, non la sessione inattiva. Altra fonte [press]: FourWeekMBA, "AWS AgentCore Runtime v2 Charges 79% More per GB of Memory" (14 nov. 2026).
- **Cosa vuol dire per noi:** AWS non fattura la RAM che il processo *libera*. Fattura invece la RAM che i processi *tengono*, per esempio un dev server o un language server vivo durante l'attesa. Fermarli e comprimere farebbe scendere il conteggio "MemoryUsed", ma con un ritardo di minuti (il recupero che è stato misurato). Non l'ho verificato con un test.
- **Snapshot V2.** [docs] runtime-v2-optimize: "takes a snapshot of your agent, including its memory, its files, and the processes that are still running. Each session starts from that snapshot."

### AWS Lambda MicroVMs (lanciato a giugno 2026, nuovo)
- [docs] https://docs.aws.amazon.com/lambda/latest/microvm-api/API_IdlePolicy.html: "if no requests arrive within the configured duration, the MicroVM is suspended"; `maxIdleDurationSeconds` "Minimum value of 60".
- [docs] https://aws.amazon.com/lambda/pricing/: "You pay for baseline compute resources while your MicroVM is running … you can suspend a running MicroVM for up to 8 hours, preserving its memory and disk state without paying compute charges." Snapshot: scrittura $0.0038/GB, lettura $0.00155/GB, storage $0.08/GB-mese.
- Clienti citati nella pagina prodotto [vendor claim]: Profound ("several hundred thousand MicroVMs every month"), Snorkel AI, ClickHouse.
- [press] InfoQ, giugno 2026: "Min setup of 1 vCPU + 2 GB RAM will run you $3.03/day" (commento di un utente Reddit).

### Vercel Sandbox (attenzione speciale)
- [docs] https://vercel.com/docs/sandbox/pricing (last_updated 2026-09-10): "Time spent waiting for I/O (such as network requests, database queries, or AI model calls) does not count toward Active CPU."
- Stessa pagina: "**Its 4 GB of provisioned memory counts as 4 GB-hours, including idle time.**"
- Stessa pagina: "Provisioned memory is billed in 1 minute minimum increments" e "Each vCPU includes 2 GB of memory."
- Negli esempi ufficiali: "Each example assumes 10% CPU utilization, reflecting time spent waiting for LLM calls."
- Il blog GA dice invece "you only pay for active CPU time, not idle time" [vendor claim]. È vero per la CPU, ma la memoria resta fatturata (docs sopra).
- [press] Upstash: "For our coding scenario, memory usage is 80% of Vercel's bill" (calcolo di Upstash, concorrente).
- Clienti [vendor claim]: Blackbox AI (Agents HQ). Volume Vercel: "over 2.7 million deployments per day" (riguarda tutta la piattaforma, non solo le sandbox).

### Blaxel (comprata da Baseten, 10 set. 2026)
- [docs] https://docs.blaxel.ai/Sandboxes/Overview: "If a sandbox does not have an active connection, it automatically transitions to a warm standby mode … This transition happens in approximately 15 seconds."; "creates a snapshot of the entire state (including the complete file system in memory, preserving both files and running processes)"; "You are not charged for memory while a sandbox is in standby mode."
- [docs] support: "Reconnecting restores the sandbox in under 25ms with all processes preserved". Un WebSocket inattivo tiene la sandbox attiva per 15 min. `keepAlive` sui processi disattiva l'ibernazione.
- [docs] pricing: "Sandboxes scale to zero after about 5 seconds of inactivity and resume from standby in roughly 25ms" (contraddice i ~15 s delle docs, va segnalato). Prezzo $0.0000115/GB-s, standby snapshot $0.20/GB-mese.
- [docs] filesystem: il livello scrivibile è `tmpfs` in RAM, "it uses memory only for the files you actually write".
- [press] TNW 10 set. 2026: "Baseten … has acquired Blaxel". Seed di $7.3M guidato da First Round [vendor claim, blog Blaxel].
- Domanda aperta (Upstash): "Blaxel doesn't say whether an agent process with an open LLM connection is considered active". **Non l'ho verificato.** È importante: se l'agente gira *dentro* la sandbox e tiene aperta la connessione all'LLM, lo standby non scatta.

### Fly.io Sprites e Machines
- [docs] https://docs.fly.io/sprites/concepts/lifecycle.md: "When the activity stops, a short idle window passes (about 30 seconds today) and the Sprite pauses."; "Warm. The VM is suspended with everything in memory frozen in place. Compute billing stops. The next request resumes it in 100–500ms"; "Cold … in-memory state is dropped. The next wake takes 1–2s".
- Stessa pagina: "the platform can autoscale it: when a workload comes under memory pressure, the runtime grows the Sprite's memory". "Services are processes the runtime owns. It starts them at boot, restarts them on crash, and brings them back after a cold wake." È un concetto vicino al nostro "processi ricostruibili", ma solo per il cold wake.
- Prezzo [docs] sprites.dev: "Memory Time Actual memory usage $0.021875/GB-hour".
- Machines suspend [docs] https://fly.io/docs/reference/suspend-resume/: "Suspend uses Firecracker snapshots to capture the entire VM state"; "Resume from suspend: a few hundred ms"; "≤ 2 GB memory"; "checking for idle periods every few minutes"; "Suspended machines cost the same as stopped machines: storage only. There are no CPU/RAM charges."
- Scala [vendor claim] (comunicato Intel Capital, 24 lug. 2026): "More than 37,000 customers … more than 8,000 of them are agent-native"; Series D $25M.

### E2B
- [docs] persistence: "Pausing a sandbox takes approximately 4 seconds per 1 GiB of RAM." "Resuming a sandbox takes approximately 1 second." La pausa salva "the sandbox's filesystem and also the sandbox's memory".
- [docs] billing (WebFetch): "You only pay while a sandbox is actively running". In pausa non c'è addebito di calcolo.
- Auto-pausa solo al timeout (`onTimeout: "pause"`), non per inattività breve [docs auto-resume].
- Scala: [vendor claim] Series A $21M (lug. 2025), "88% of Fortune 100" signed up. [press/BusinessWire via Webull, nov. 2026] ARR >$100M (il titolo dice $120M), "2 billion" sandbox in ottobre 2026, "close to 200,000 teams", $38M raccolti. [press/Sacra] stima di $120M annualizzati a fine ottobre 2026.
- Clienti [vendor claim]: Manus, Perplexity, Hugging Face, Lindy, Groq, LMArena.

### Daytona
- [docs] https://www.daytona.io/docs/billing/: Running: "Billed for all reserved resources". Paused: "The preserved memory state is not billed" (solo VM). Stopped: solo il disco.
- [docs] persistence: "Memory state is cleared on every stop" (container). Container in auto-stop dopo "15 minutes of inactivity". Auto-pausa VM dopo 60 min.
- [press] Series B $60M a $1B di valutazione (22 ott. 2026), ricavi "approximately 25-fold" da gennaio. Series A $24M (5 feb. 2026) [vendor claim].
- Clienti [press]: Meta, Cohere, Writer (300.000 sandbox in un mese), Clay, n8n, Postman, Mintlify, **bolt.new**, LangChain, Turing.
- [not verified, Upstash] repo open-source "archived, unmaintained since June 2026".

### Modal
- [docs] https://modal.com/docs/guide/sandbox-resources.md: "You're charged `max(request, actual)` for both CPU and memory." "Not setting a resource request means you only pay for the resources your Sandbox is actively using each second, with the small default request as the minimum." Default "0.125 CPU cores and 128 MiB".
- **Cosa vuol dire per noi:** su Modal la RAM residente si paga al secondo. Ridurre la RAM residente durante l'attesa abbassa *direttamente* la fattura del cliente. Non serve che lo faccia la piattaforma. Questo vale solo se il cliente non ha impostato una richiesta più alta.
- Overcommit [docs]: "Modal schedules and packs Sandboxes onto hosts … eviction probability SLO of less than 0.0001% per minute".
- Snapshot di memoria [docs]: Alpha; "Snapshotting currently terminates the Sandbox"; scadenza 7 giorni.
- [press] SiliconANGLE 14 ott. 2026: $750M a $15.75B, ricavi annualizzati "over $1 billion", "Nearly a third of Modal's revenue comes from Sandboxes".
- Clienti [vendor claim]: **Lovable** ("Modal Sandboxes are now used to serve every app generation session in Lovable"; oltre 1 milione di sandbox in un weekend).

### Cloudflare Sandbox SDK / Containers
- [docs] https://developers.cloudflare.com/containers/pricing/: "Memory and disk usage are based on the provisioned resources for the instance type you select, while CPU usage is based on active usage only." "Charges stop after the container instance goes to sleep".
- [docs] sandboxes: "After a period of inactivity (10 minutes by default, configurable via sleepAfter), the container stops … All previous state is lost".
- [docs] changelog 30 set. 2026: snapshot del filesystem in beta, gratis durante la beta. [press] nxcode: "A snapshot does not save memory or running processes."

### Upstash Box
- [docs] pricing: "Pay for active time only. Boxes pause when idle." Prezzo della memoria: "Free".
- [vendor claim] KB Upstash: "Box is the only provider that doesn't charge for memory or for idle CPU time". La RAM la paga comunque Upstash: per una piattaforma così il dolore è *interno* (la RAM dei suoi server).

### Altre piattaforme gestite (in breve)
- **Render Sandboxes** (public beta) [docs]: "Billed at $0.019 per GB-hour according to your sandbox's total provisioned memory (regardless of actual usage)". Timeout di inattività minimo 300 s. "Background processes and requests to an exposed port do not keep a sandbox active."
- **DigitalOcean MicroVMs** [docs]: "The idle timeout defaults to 5 minutes." "Compute charges for vCPU and memory accrue per second, only while a MicroVM is running." "it does not have swap." Nello stesso universo DigitalOcean ci sono anche Agent Droplets e Managed Agents (sandbox.watch, [not verified]).
- **Azure Container Apps Sandboxes** [docs] sandboxes-overview: "Auto-suspend: Suspend an idle sandbox after a configurable timeout"; "Suspend Mode: Choose between memory mode (full snapshot - disk + memory) or disk mode"; "You pay no CPU or memory fees when sandboxes are stopped." Secondo la doc, per i progetti nuovi sono raccomandate al posto delle dynamic sessions.
- **Azure dynamic sessions** [docs]: cooldown "between 300 and 3600" s. Code interpreter "billed from the time it's allocated until it's deallocated in increments of one hour".
- **Tensorlake** [docs]: "RAM and root disk: allocated capacity while the sandbox is running". Suspend senza addebito di calcolo. Timeout di default 600 s.
- **Freestyle** [docs]: "Pausing freezes the VM and saves its memory"; `idleTimeoutSeconds` configurabile. Series A $10M (11 mar. 2026) [press, startupintros]. Ha deprecato la "Dev Server API" [vendor claim, blog]: gli app builder AI ora usano più servizi (postgres, redis, dev server Next.js).
- **Runloop** [docs]: "Runloop is winding down its services. Transition support … through November 13, 2026". Suspend: "Only disk state, not in-memory state is preserved".
- **Morph Cloud** [docs]: pausa "preserving its memory state … You'll only be charged for storage". TTL con `ttl_action` stop o pause.
- **Koyeb** [vendor claim]: Light Sleep, "200ms" cold start, idle rilevato via eBPF, snapshot di Cloud Hypervisor. [press] TechCrunch 17 feb. 2026: Mistral AI compra Koyeb.
- **Unikraft Cloud** [docs]: scale-to-zero con `cooldown_time_ms` (esempio 2000 ms). "With stateful scale-to-zero Unikraft Cloud takes a snapshot of the instance state before putting it into standby." Seed di $6M (ott. 2025) [press, BusinessWire].
- **CodeSandbox SDK → Together AI** [docs Together]: il nuovo `together-sandbox` usa snapshot da immagine Docker. Il legacy `@codesandbox/sdk` offre "Memory snapshot and restore". [vendor claim, blog CodeSandbox] snapshot di memoria compressi a chunk lz4: 8 GiB → 745 MiB, resume medio ~400 ms con userfaultfd, ibernazione "after 5 minutes of inactivity", ~250.000 VM/mese, ~2,5M resume/mese.
- **Beam** [docs]: memoria a $0.01/GiB-h (Performance). VM "pause after 5 idle minutes" con `--idle-action pause`. Snapshot di memoria per le sandbox.
- **Northflank** [docs]: $0.00833/GB-h, wall-clock. Kata + Cloud Hypervisor.
- **Namespace** [docs]: "unit minute represents using 1 vCPU and 2GB of RAM", $0.0015 per unit minute.
- **GitHub Copilot cloud sandboxes** [docs]: "Memory is measured based on the memory allocated to the session, not the memory actively in use."
- **OpenAI hosted sandboxes** [docs]: taglie small 1 GB, medium 4 GB, large 16 GB. Prezzi alle "container rates". "If activity and keep-alives stop for an hour, the sandbox can be deleted."
- **Claude Managed Agents** [press] TrueFoundry: "$0.08 per active session-hour. Idle sessions aren't charged." Non l'ho verificato sulla doc Anthropic.
- **Replit** (infrastruttura propria) [press, braindetox / RuntimeWire, nov. 2026]: ha riscritto il motore sandbox su microVM con Cloud Hypervisor e KVM. La parte 2 ("warm pools, and shared memory … start over a million sandboxes daily") la conosco solo dal titolo nei risultati di ricerca; la pagina non si apriva (404). [not verified]
- **Docker Sandboxes** [docs] docs.docker.com, API Sandboxes: snapshot `captureMode: 'all'` (con memoria) oppure `'disk'`. Docker Cloud Sandboxes $0.07/h micro [not verified, sandbox.watch].
- **Depot** [press]: agenti gestiti sulle microVM della sua CI, resume delle sandbox (changelog nov. 2025). Non ho trovato dettagli sulla memoria.
- **Hopx** (Bunnyshell) [press, Northflank]: microVM Firecracker. Prezzi e pausa non verificati.
- **Alibaba Cloud Agent Sandbox / Function Compute** [docs]: "While a Sandbox is paused, no vCPU or memory charges are incurred". FC "deep hibernation" (beta interna): "Unlike light sleep, where instances in the Idle state still incur memory costs".

### Kubernetes e Google
- **GKE Pod snapshots** [docs] https://docs.cloud.google.com/kubernetes-engine/docs/concepts/pod-snapshots: catturano lo stato "including memory and file system changes" con gVisor.
- [press] InfoQ, set. 2026: GA a maggio. Agent Sandbox "uses Pod snapshots to suspend idle agents rather than hold compute warm". Warm pool "300 sandboxes per second per cluster, 90% of them within 200 milliseconds". Il restore non è istantaneo: "Its memory is still loading in the background".
- **kubernetes-sigs agent-sandbox** [docs] https://agent-sandbox.sigs.k8s.io/docs/sandbox/snapshots/: "This is ideal for multi-turn agents where the environment needs to be 'parked' between user prompts to save costs." Supporto solo Python, solo GKE.
- **Agent Substrate** (Google, donato alla CNCF a nov. 2026, release 1.0) [vendor claim]:
  - https://opensource.googleblog.com/2026/11/sandboxing-untrusted-ai-agents-at-scale.html: "an agent can spend 90% to 95% of its time waiting for model inference"; "When the turn finishes, Substrate snapshots the Actor's state to tiered storage and frees the Worker slot"; "resumes in under 500 milliseconds".
  - README: "10x higher density than standard containers"; "Because agents spend most of their lives waiting on models, tools, or humans, Substrate snapshots idle actors out of memory". **È il concorrente concettuale più vicino** (open source, gratuito): ma sospende l'intero attore, non fa una liberazione parziale con la sandbox viva.
- **Google Agent Compute Engine** (ott. 2026) [press] SiliconANGLE: "detects when a sandbox goes idle and shuts it down"; "a single physical node host orders of magnitude more living agent microVMs". Tempo di inattività non dichiarato.
- **Cloud Run sandboxes** (preview) [vendor claim]: "run directly on your existing allocated CPU and memory … no additional cost".

### Mattoni tecnici (hypervisor e runtime)
- **Firecracker balloon** [docs] https://github.com/firecracker-microvm/firecracker/blob/main/docs/ballooning.md: "`free_page_reporting`: A mechanism for the guest to continually report ranges of memory which the guest is not using and can be reclaimed"; "Reporting can only be enabled pre-boot". `free_page_hinting` è "(Developer Preview)". Avviso di sicurezza: il driver del guest non è affidabile.
- **Cloud Hypervisor** [docs] docs/balloon.md: "The guest can let the VMM know about pages that are free after they have been used." Hotplug con virtio-mem come default (docs/memory.md).
- **Kata Containers** [docs] configuration-clh.toml: `reclaim_guest_freed_memory = false` di default ("may sometimes reduce the speed of memory access"). `enable_virtio_mem` richiede `overcommit_memory=1`.
- **gVisor**: checkpoint/restore usato da GKE Pod snapshots e da Agent Substrate [docs/vendor]. Non ho verificato se gVisor restituisca all'host la memoria liberata.
- **Cosa vuol dire per noi:** tutti questi meccanismi restituiscono solo pagine *libere* o *fredde*. Nessuno ferma un processo vivo che tiene RAM (dev server). È il pezzo che manca. L'ho dedotto dal testo delle docs, non da un test.
- **DeepSeek DSec** (paper set. 2026, uso interno) [vendor claim] https://www.alphaxiv.org/abs/2609.22978: "a sandbox often waits for the LLM to generate the next action … a single node to host up to 800 microVMs or 3,200 containers"; "memory footprint … may remain pinned long after the CPU becomes idle"; "DAMON with balloon free-page reporting reduces memory consumption by 21.2%". Vita mediana delle sandbox 15-17 min. Prova pubblica che il problema esiste in produzione. Lo hanno risolto in casa: niente compressione, niente stop dei processi.

---

## 4. Piattaforme nuove 2025-2026 trovate oltre la lista richiesta

Fonti: ricerche più gli elenchi https://sandbox.watch/ e https://engine.build/lab/agent-sandboxes (30 fornitori, aggiornato al 28 giu. 2026). Quelle segnate [not verified] vengono solo da questi elenchi di terzi.

| Nome | Cosa | Memoria / inattività | Etichetta |
|---|---|---|---|
| AWS Lambda MicroVMs | microVM Firecracker con suspend | idle minimo 60 s, RAM salvata | [docs] |
| DigitalOcean MicroVMs / Agent Droplets / Managed Agents | microVM con auto-pausa | default 5 min | [docs] (MicroVMs) |
| Azure Container Apps Sandboxes | microVM, auto-suspend in modalità memoria | timeout configurabile | [docs] |
| Google Agent Compute Engine | microVM Cloud Hypervisor, spegnimento quando inattiva | non dichiarato | [press] |
| Agent Substrate (CNCF) | snapshot degli attori inattivi, 10x densità | fine del turno | [vendor claim] |
| Cloud Run sandboxes | sandbox dentro le istanze esistenti | nessun costo aggiuntivo | [vendor claim] |
| Render Sandboxes | beta, suspend | minimo 300 s | [docs] |
| Sailboxes (Sail Research) | fattura la RAM fisica usata, libera la page cache | – | [docs] |
| Tensorlake | suspend con memoria | 600 s | [docs] |
| GitHub Copilot cloud sandboxes | RAM allocata | – | [docs] |
| OpenAI hosted sandboxes (Agents API) | taglie 1-16 GB | eliminazione dopo 1 h senza keep-alive | [docs] |
| Claude Managed Agents | $0.08 per session-hour attiva | idle gratis | [press] |
| Perplexity SPACE | OSS Firecracker, "6 h default suspend" | – | [not verified] |
| Tencent CubeSandbox | OSS, microVM RustVMM, ~60 ms | – | [not verified] |
| Docker Cloud Sandboxes | microVM, snapshot con memoria | – | [docs] per la API snapshot |
| Bunny Sandbox (bunny.net, lug. 2026) | Magic Containers, RAM $0.005/GB-h | – | [vendor claim] |
| Deno Sandbox | Firecracker, $0.025/GiB-h | – | [not verified] |
| LangSmith Sandboxes | microVM, $0.01845/GiB-h | – | [not verified] |
| Islo, Agent37, OpenComputer (Digger, ibernazione dopo 300 s), boat by ASCII, exe.dev, Computer Agents, Railway Sandboxes, Databricks Sandbox, Ellipsis, Runwork, Scrapybara, Brig, Proliferate, StateSet, Akamai Agent Sandbox (Wasm), OCI Enterprise AI Agent Sandbox, VAST, NVIDIA OpenShell / NemoClaw, Factory Environments, Sai, Terminal Use (YC W26), Celesto/SmolVM, Isorun, Gondolin, Zeroboot | elenchi di terzi | – | [not verified] |
| SandBase (seed nov./dic. 2026), Runta (seed), Boxd (pre-seed $2M, NL) | startup appena finanziate | – | [press] |
| Novita AI Sandbox, Alibaba Agent Sandbox | cloni compatibili E2B | pausa con memoria non fatturata | [docs] (Alibaba) |

Cambi di proprietà e chiusure: Blaxel → Baseten (set. 2026). Koyeb → Mistral (feb. 2026). Runloop in chiusura (nov. 2026). CodeSandbox → Together AI.

---

## 5. Cosa vuol dire per il prodotto (fatti sopra, deduzioni segnate)

1. **I grandi non fatturano più la CPU durante l'attesa** (AWS, Vercel, Cloudflare, Render, Sprites, Upstash). **La RAM invece la fatturano quasi tutti** mentre la sandbox è accesa. Vercel lo scrive in modo esplicito. *Deduzione:* il dolore "RAM durante l'attesa" esiste per il cliente finale su Vercel, E2B, Daytona, Cloudflare, Render, Modal, Lambda MicroVMs, GitHub.
2. **Due modelli spostano il dolore dalla fattura del cliente al costo della piattaforma:**
   - "RAM usata": AgentCore V2, Modal senza request, Sprites, Sailboxes.
   - "RAM gratis": Upstash Box.

   *Deduzione:* sui modelli "RAM usata" il nostro componente abbassa la fattura del cliente. Sui modelli "RAM gratis" o "piattaforma che paga" il compratore diventa la piattaforma stessa, per avere più densità.
3. **Concorrenza diretta sul "liberare la RAM durante l'attesa":**
   - Blaxel: standby dopo ~5-15 s con snapshot di tutta la VM, resume in 25 ms.
   - Sprites: ~30 s.
   - Lambda MicroVMs: ≥60 s.
   - AgentCore V2: recupero delle pagine liberate in minuti.
   - Agent Substrate: OSS, a fine turno.

   Nessuno documenta: stop selettivo dei processi ricostruibili con la sandbox ancora viva, riavvio preriscaldato all'annuncio del tool, compressione zram della RAM residua *durante* l'attesa. CodeSandbox comprime solo gli snapshot ibernati. DSec usa DAMON + free page reporting, −21,2 %.
4. **Rischio:** se la sospensione completa della VM in 25 ms (Blaxel) o in <500 ms (Substrate) diventa lo standard, uno stop parziale vale meno: la VM intera va già a zero. Per giudicarlo servono numeri di resume con RAM grande e con la connessione LLM aperta *dentro* la sandbox. Non l'ho verificato.

## 6. Pagine che non sono riuscito ad aprire o leggere
- Morph Cloud `docs/pricing` → 404. Ho usato `cloud.morph.so/web/subscribe`.
- Replit "sandbox-engine-microvms-part-1/2" → 404 sui due URL provati. Ho usato fonti di terzi.
- CodeSandbox blog e pricing SDK → testo vuoto con curl. Ho usato WebFetch per il blog; il pricing SDK non l'ho letto.
- Azure Container Apps Sandboxes, blog GA (techcommunity) → testo non estratto. I prezzi Azure Sandboxes non sono verificati.
- Perplexity SPACE (marktechpost) e Runta → testo vuoto. Non verificati.
- Prezzi per secondo di Lambda MicroVMs → la pagina li carica via JS. Li ho presi dall'esempio ufficiale.
- La quota oraria di WebFetch (100 all'ora) si è esaurita a metà ricerca. Il resto l'ho letto con curl, testo letterale.
