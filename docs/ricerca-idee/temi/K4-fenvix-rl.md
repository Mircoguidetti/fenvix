# K4 — Il mercato più ricco per le sandbox degli agenti sono i rollout RL dei laboratori? (13/12/2026 sera)

Ricercatore K4, giro 4 (`istruzioni-giro4.md`). Ruolo: prima avvocato del diavolo, poi difensore.
Ipotesi da attaccare: "il mercato con più soldi per le sandbox degli agenti nel 2026-2027 sono i rollout di
apprendimento per rinforzo (RL) dei laboratori e delle aziende che addestrano agenti".

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (pagine lette, con ID):** quanto spendono i laboratori in "ambienti RL" e cosa comprano (K4001-K4008,
  K4031, K4033, K4034); chi vende sandbox per RL e come fa pagare (Prime Intellect K4009-K4013, Modal K4028-K4029,
  CoreWeave K4030, Runloop chiusa K4014-K4015, Alibaba per MiniMax e Kimi K4019-K4020); quante sandbox per GPU e quanto
  aspettano (DeepSWE K4016, NVIDIA I1033 e K4017, SemiAnalysis J5006, Amazon Sandman K4024, DeepSeek DSec G4012);
  chi libera già la RAM delle sandbox RL in attesa (DSec G4012, AgentENV di Moonshot K4036, Alibaba K4020, Modal K4029,
  Prime K4013); quanto costa la RAM delle sandbox rispetto alle GPU (Sandman K4024, Spheron K4023, Rollout Tax K4035).
- **Calcolo:** `calcoli/K4_rl_ram.py` (metodo A dai dati di produzione Amazon, metodo B per GPU-ora con 5 fonti di
  sandbox per GPU) e `calcoli/K4_rl_ram.awk` (secondo modo scritto da capo: rifà la quota di Sandman dai dati grezzi;
  stessi numeri: 3,25-3,70% contro 3,3-3,7% dichiarato). Uscite `.out`.
- **NON verificato:** il numero di GPU dedicate all'RL nei laboratori grandi (non pubblico); quanto rallenta un nostro
  recupero di RAM in una corsa RL vera (mai misurato); se un laboratorio o un venditore di ambienti comprerebbe da fuori
  (si sa solo parlandoci: serve il sì di Mirko); soldi raccolti da Mechanize, Habitat, Datacurve, Morph (cercato in
  K4031: Mechanize compare senza cifra; gli altri non cercati per tetto di tempo).
- **Revisione:** questo file NON è passato da gstack `review` né dal revisore esterno. Sono un sotto-agente senza
  strumento per lanciare un'altra istanza di Claude indipendente. Non è finito finché la sessione principale non fa il giro.

## Pagine

**Lette per intero (27):** K4001, K4002, K4003, K4004, K4005, K4007, K4008, K4009, K4011, K4012, K4013, K4014,
K4016, K4017, K4019, K4020, K4023, K4027, K4028, K4029, K4030, K4033, K4034, K4035, K4036; più rilette per intero dai
file già salvati: J5004 (Google, RL su GKE), J5006 (SemiAnalysis, RL), I1033 (NVIDIA NeMo, caso SWE-RL).
**Lette in parte (dichiarato):** K4024 Sandman (Amazon; corpo §1-8 e appendici A-D; non le appendici E-L),
G4012 DSec (abstract, §1-2.4, §4.3, §5.2, §6.3, §8.4-8.5), K4022 KAT-Coder-V2 (abstract, §1-3.2), K4018 codelab GKE
(solo la prosa, non il codice), K4015 TestMu (prime 60 righe di testo), K4031 tracker finanziamenti (testo, non la
tabella).
**Doppioni (non contati):** K4006 (= stesso articolo Epoch di K4002, altro indirizzo), K4010 (= K4009).
**Scaricate, non lette:** K4025 RollArt, K4026 VenusRL.
**Bloccate (3):** K4021 opensourceforu (nessuna risposta; stesso fatto in K4036), K4032 newmarketpitch (429; stesso
tema in K4031), K4037 marktechpost (403; stesso fatto in K4036).
**Ricerche web usate:** 10 di 40.

## Cosa vendiamo e a chi (riga obbligatoria)

`fenvixd`: programma sul nodo che libera la RAM delle sandbox mentre aspettano il modello (swap, svuotamento,
congelamento), venduto qui a **chi paga le sandbox dei rollout RL**: laboratori e neolab che addestrano agenti, e chi
vende loro sandbox o ambienti. Le GPU entrano **solo** come denominatore (quanto pesa la RAM sul conto della corsa) e
come costo del rallentamento; i soldi spesi in "ambienti RL" (compiti scritti da esperti) **non** sono il nostro mercato.

---

## 1. Chi compra e chi vende ambienti e sandbox per RL, e quanto si spende

**Attenzione al numero "1 miliardo": non sono sandbox.**
- "leaders at Anthropic have discussed spending more than $1 billion on RL environments over the next year" [K4001,
  da The Information]. Ma cosa si compra: compiti e mondi simulati scritti da persone. "Task costs ... $200-$2,000 per
  task"; "UI gyms ... around $20k each"; "Contract sizes are often six to seven figures per quarter" [K4002].
- Un altro conto, da investitore: Anthropic "is estimated to be spending on the order of tens of millions annually on
  RL environments", in crescita "3–5× into 2026" [K4003, Wing VC, stima].
- Il calcolo per eseguire i compiti è un'altra voce ed è quasi tutto GPU: "around $2,400 in compute is spent per task
  during RL training" [K4002]; "a coding task that can be attempted 64 times and graded for a trivial cost" [K4008].
- Chi vende ambienti (contenuto): Surge "$1.2 billion in revenue" nel 2024 [K4001], "closer to $1B ARR" [K4008]; Scale
  "north of $1.4B in 2024" [K4008]; Mercor "at least $484M raised" [K4031]; 57 round, 39 aziende, "at least $2.1B",
  di cui il 75% a chi organizza esperti umani [K4031]; Bespoke Labs 40 M$ [K4033]; Deeptune 43 M$ [K4034]; "More than
  35 companies", "Almost all ... seed stage companies with less than 20 employees" [K4008].
- **[deduzione]** Il miliardo va a persone che scrivono compiti, non a RAM. Per noi conta solo la riga "calcolo delle
  sandbox", che è piccola (sezione 3).

**Chi vende sandbox per RL (il pezzo che ci riguarda):**

| Venditore | Cosa fa davvero (pagina letta) | Soldi / clienti | Prezzo | Libera già la RAM in attesa? |
|---|---|---|---|---|
| Prime Intellect | microVM per RL, "~30M sandboxes created", 365.000 ambienti pronti [K4009] | 130 M$ Serie A, totale >150 M$, ">$100m in annualized revenue" (di tutto il gruppo, GPU comprese) [K4011, K4012] | vCPU 0,02 $/h, memoria 0,0125 $/GiB-h fino al 22/12 ("a third of the cost of other large sandbox providers") [K4009] | Sì: "Pause and resume with memory and processes intact", "Idle timeouts" [K4013] |
| Modal | sandbox per RL, "1M+ sandboxes in under a minute" [K4029] | sandbox 300 M$ di run rate [G2005]; Abundant (ambienti per OpenAI, Anthropic, Google, Meta) ">2 million Sandboxes per month" [K4028] | si paga "the greater of requested and actual resources" [K4029] | Sì, in un altro modo: "bursting", si chiede la memoria media e si sale solo al picco; Modal lo propone apposta per i rollout RL [K4028, K4029] |
| CoreWeave | Sandboxes per RL, anche "idle CPUs on your GPU nodes" [K4030] | IBM Research cliente citato [K4030] | dentro il piano W&B [K4030] | Non dichiarato |
| Alibaba Cloud | sandbox per MiniMax M4 ("millions of CPU cores") e Kimi [K4019, K4020] | MiniMax, Kimi | non letto | Sì: "During hibernation, CPU and memory resources are released" [K4020]; pausa e ripresa per MiniMax [K4019] |
| Google GKE | Agent Sandbox per RL, gratis sopra GKE [J5004] | Mistral: "spikes of over 30,000 sandboxes on a single cluster" [J5004] | si paga GKE | Sospensione su chiamata (J5) |
| Daytona, E2B | sandbox generiche usate anche per RL | Daytona: RL e valutazioni circa metà dell'uso [G2022, letto da G2]; E2B: un cliente RL con "10,000 to 15,000 concurrent sandboxes" [K4029] | — | E2B: pausa con memoria [K4014] |
| Runloop | devbox per agenti e benchmark | "winding down its services", supporto fino al 13/11/2026 [K4014, K4015] | — | Il motivo della chiusura non è scritto (cercato in K4014, K4015) |

**Chi lo fa in casa (prove):**
- **DeepSeek (DSec):** 160 nodi CPU, 30.000 core, "∼250 TB of DRAM", "peak concurrency reaching ∼380K" [G4012 §2.4];
  "approximately 90% of both container and microVM sandboxes use no more than 5% of their requested CPU" [§4.3];
  liberano memoria con DAMON + balloon: "reduces time-integrated host memory consumption by 21.2%" [§8.4]; e quando il
  lavoro GPU è sospeso: "The edge first issues docker pause ... enables swapping through the container's
  memory.swap.max setting and triggers proactive memory reclamation through memory.reclaim ... applies MADV_WILLNEED ...
  then issues docker unpause" [§6.3]. **È la nostra variante F, scritta e pubblicata.**
- **Moonshot (Kimi K3), AgentENV, open source:** "Idle environments can quickly release CPU and memory", pausa "under
  100 ms", ripresa "under 50 ms", "Memory ballooning ... achieving a 9.6x memory overcommit ratio in production",
  compatibile con l'SDK di E2B [K4036].
- **Amazon (Sandman):** servizio interno per RL su EKS, "3.1 million sandboxes for 122 coding-agent training runs in
  two weeks", "Peak production concurrency was 11,858" [K4024]. Hanno provato prima AgentCore di AWS e l'hanno lasciato
  per limiti di dimensione e di chiamate [K4024 §4.1].
- **NVIDIA:** sandbox Apptainer sugli stessi nodi GPU, "32 tasks per node", e un controllore che "Monitors aggregate
  RSS ... and proactively kills runaway processes" [I1033, K4017].
- **Kuaishou (KwaiEnv):** "tens of thousands of concurrent sandbox instances", costruito in casa [K4022].
- **DeepSWE (Berkeley + Together):** Kubernetes proprio, nodi da "about 200 CPU cores" [K4016].
- Epoch: "substantially more in-housing" per gli ambienti [K4002]; Prime: "we were unable to find adequate options on
  the market" e se l'è costruito [K4009].

---

## 2. Quante sandbox per passo e per GPU, quanto dura un rollout, quanto aspetta il modello

| Fonte | Sandbox in volo | GPU | Sandbox per GPU | Durata / attesa |
|---|---|---|---|---|
| SemiAnalysis, Qwen3-235B, verl + Modal [J5006] | 256-360 (prove fino a 960) | 72 | 3,6-5 | coda fino a 7.500 s; allenatore fermo 30-60% |
| SemiAnalysis, Prime RL [J5006] | batch 512 | 256 | ~2 | allenatore fermo 30% e 74% |
| NVIDIA NeMo SWE-RL [I1033] | 512 | 128 (16 nodi) | 4 | passo SWE ~20 min; obiettivo 4×256×16 = 16.384 |
| DeepSWE [K4016] | 512 per passo | 64 H100 | 8 | limite di 20 min per rollout |
| Amazon Sandman [K4024] | ~26.000 per corsa, picco 11.858 | 16-64 B200 per corsa | **3,30-3,75 sandbox-ore per GPU-ora** | **attesa del modello 74-91% della vita della sandbox** |
| DeepSeek DSec [G4012] | 380.000 di picco | non pubblico | non calcolabile | vita mediana 17,4 min (container), 15,5 (microVM) |
| Mistral su GKE [J5004] | >30.000 per cluster | non pubblico | — | — |

**Perché le sandbox per GPU restano poche:** "Concurrency ... is limited by KV cache memory space and average sequence
length" [J5006]. Il numero di rollout in volo lo decide la memoria delle GPU che generano, non la RAM delle sandbox
[deduzione da J5006]. Quindi più RAM libera sulle macchine CPU **non** fa girare più rollout: il tetto è altrove.

---

## 3. Qual è il collo di bottiglia del costo in RL

1. **Le GPU, di gran lunga.** Amazon, dati di produzione: "we estimated sandbox resource costs at 1.7–4.0% of GPU
   costs"; la sola memoria "3.3–3.7% of GPU cost" [K4024 §5.1 e App. B]. Spheron: "The first term [sandbox] is usually
   small. The second term [GPU] is where the bill actually lives" [K4023]. Google: "Accelerator idle time is the
   expensive resource" [J5004].
2. **GPU ferme in attesa:** avvio delle sandbox (da 44-85 s a 1-9 s, coda da 7,5 min a <10 s [J5004]); valutazione
   finale (acquisire la sandbox di valutazione: 4,5-6,8% del tempo del passo; esecuzione dei test 8-11%, 38% con due
   suite [K4024 §5.5]); rollout lunghi (generazione: allenatore fermo 30-74% [J5006]). L'avvio della sandbox di rollout
   pesa "at most 0.9% of learner-step time" [K4024].
3. **Il rallentamento delle azioni costa GPU:** azioni shell da 0,42 a 0,78 s → throughput -21,6% [J5007, in J5].
4. **La RAM delle sandbox:** sui nodi CPU è il limite di densità ("At 2 vCPUs and 8 GiB per sandbox, a c5d node fits
   21 sandboxes by memory but 46 by CPU" [K4024 §4.2]), **ma** è richiesta e non usata: "memory use averaged 1.9% of
   requested memory" [K4024 §5.1]; e Amazon "do[es] not overcommit resources during idle periods" [K4024 §4.3].

**[deduzione]** Il costo vero è il punto 1-2. La RAM delle sandbox è il limite della macchina CPU, ma la macchina CPU
è il 2-4% del conto. E all'Amazon la cura più economica non è un prodotto: è chiedere meno memoria (usano l'1,9% di
quello che chiedono).

---

## 4. Chi vende già "più sandbox per server" o "meno attesa" per RL; ScaleOps c'è?

- **Più sandbox per server:** Modal (bursting) [K4029], Alibaba (ibernazione che libera CPU e memoria) [K4020], Prime
  (pausa con memoria) [K4013], AgentENV open source (9,6x di sovrascrittura della memoria) [K4036], DSec (pubblicato)
  [G4012], CoreWeave (CPU libere sui nodi GPU) [K4030].
- **Meno attesa:** GKE Agent Sandbox RL (gratis) [J5004], Sandman (sarà open source: "We will open-source Sandman's
  daemon, provider and pool" [K4024]), Modal/Prime avvii rapidi [K4029, K4009], AgentENV ripresa <50 ms [K4036].
- **ScaleOps:** nessuna pagina su RL trovata (1 ricerca, nessun risultato di ScaleOps; il suo blog agenti, riletto in J5
  come G1001, non nomina RL). **Perché non ci va [deduzione dalle prove sopra]:** nei laboratori (a) la RAM è il 2-4%
  del conto [K4024]; (b) chi paga se la costruisce (DSec, Sandman, Kimi, NVIDIA, KwaiEnv) o la riceve gratis dal
  fornitore (Modal, Alibaba, Prime, GKE); (c) c'è già un open source che fa proprio questo (AgentENV). Il motivo per cui
  ScaleOps non ci va è quello che fa cadere l'ipotesi: **lì per la RAM non c'è un compratore con soldi da spendere**.

---

## 5. Dove liberare la RAM in attesa farebbe risparmiare soldi misurabili ai laboratori (calcolo in due modi)

Programma: `calcoli/K4_rl_ram.py`; controllo: `calcoli/K4_rl_ram.awk`.

**Metodo A (dal basso, produzione Amazon [K4024]):** memoria = 3,3-3,7% del costo GPU; se si liberasse tutta la RAM
nel tempo di attesa (74-91%), il risparmio **ideale** è **2,4-3,4% del costo GPU**, cioè **24.000-34.000 $ per ogni
milione di $ di GPU** spesi in RL. Il secondo modo (awk, dai dati grezzi: 3,30-3,75 sandbox-ore per GPU-ora × 8 GiB ×
4,752 $/192 GiB / 20,08 $ per GPU B200) dà 3,25-3,70%: coincide.

**Metodo B (per GPU-ora, 5 fonti di sandbox per GPU, 3 prezzi della RAM, 2 prezzi GPU, 8 GiB per sandbox):**
- laboratori con GPU nuove (B200, 20,08 $/h): RAM = **0,35-7,65%** del costo GPU (caso centrale 4 sandbox/GPU, prezzo
  Prime: 1,99%);
- piccoli team con GPU economiche (H200, 3,99 $/h) che **affittano** sandbox al dettaglio: RAM = **1,8-38,5%** (caso
  centrale 10%). Qui la RAM pesa davvero. **Ma** questi team comprano da Modal o Prime, che vendono già il bursting o
  la pausa [K4029, K4013]: il risparmio lo cattura il fornitore, non il team.

**Il nostro incasso (pilot, poi 20-30% del risparmio):** per ogni 10 M$/anno di GPU RL, risparmio ideale
244.000-337.000 $/anno → incasso **49.000-101.000 $/anno** [calcolo]. Questo prima di togliere tre cose:
1. **Il gratis fa quasi tutto:** chiedere meno memoria (Amazon usa l'1,9%) prende già il 3,05-3,42% del costo GPU, più
   del nostro recupero ideale [calcolo, riga "ridimensionare"]. AgentENV, DSec, Modal fanno il resto.
2. **Il rallentamento:** il pareggio è a **+2,4/3,4% di durata della corsa** [calcolo]. Il recupero "con segnali"
   (Ambar) rallenta del 3,3-5,5%, quello "dal comportamento" del 13-16% [G4001, in J5]. Con RL sincrono il recupero
   **costa più di quanto rende** anche fatto bene; con RL asincrono parte del rallentamento si nasconde (Sandman: "This
   overlap can hide sandbox delays, but a waiting rollout still occupies an in-flight slot" [K4024 §2.1]) [deduzione].
3. **Più RAM non vuol dire più rollout:** il tetto è la cache KV delle GPU [J5006].

**[deduzione]** Il risparmio misurabile esiste solo dove la RAM costa e non è già gratis: piccoli team con GPU
economiche e sandbox al dettaglio. Ma lì il cliente vero è il fornitore di sandbox (Modal, Prime, Daytona, E2B), che
fa già bursting o pausa da solo (J5 sez. 3, G2). Nei laboratori grandi la RAM è 2-4% del conto e se la fanno in casa.

---

## 6. Il "modo diverso" (stile Olix) dentro l'RL, dove ci sono i soldi

I soldi in RL sono le **GPU ferme** (sez. 3). Un modo diverso nello stesso mercato sarebbe: **usare la RAM liberata per
non fermare le GPU**, non per risparmiare RAM. Tre candidati, con le prove contro:

| Idea | Soldi (GPU) | Chi lo fa già | Esito |
|---|---|---|---|
| (a) Tenere vive e congelate le sandbox dei rollout interrotti (rollout parziali di slime, preemption delle GPU), così si riprendono senza rifare il lavoro | SemiAnalysis: "we didn't figure out how to do failure resumption on Modal, we opted to mark the sample as failed" [J5006]; gli aggiornamenti dei pesi a metà rollout danno "a 2x improvement on the amount of iterations" [K4008] | DSec §6.3 (identico) [G4012]; AgentENV [K4036]; Prime "snapshots" in arrivo [K4009]; MiniMax/Alibaba pausa e ripresa [K4019] | **Debole:** gratis e open source |
| (b) Mettere le sandbox sulle CPU e sulla RAM libere dei nodi GPU (già pagate), liberando la RAM delle sandbox in attesa per non disturbare allenatore e vLLM | evita i nodi CPU: 1,7-4% del costo GPU [K4024]; NVIDIA ci prova ma teme di non starci più ("at some point we may no longer be able to co-locate on the GPU nodes") [I1033] | CoreWeave "idle CPUs on your GPU nodes" [K4030]; NVIDIA in casa [I1033]; DSec lo evita apposta (sandbox fuori dal pool GPU preemptible) [G4012] | **Da provare, piccolo:** vale al massimo il 2-4% del costo GPU |
| (c) Sandbox di valutazione biforcate dalla sandbox di rollout congelata invece che create da zero | acquisire la sandbox di valutazione: 4,5-6,8% del passo [K4024] | Sandman (pool + riuso controllato) [K4024]; AgentENV "fork" [K4036]; Kimi cloni da snapshot [K4020] | **Debole:** già risolto, open source |

**Perché un'azienda comprerebbe noi e non il concorrente (risposta da investitore, onesta):** oggi in RL non c'è una
risposta con prove. I laboratori grandi hanno squadre di sistema che hanno già scritto e pubblicato lo stesso metodo
(DSec, AgentENV, Sandman); i piccoli comprano sandbox da chi già lo include. Il pezzo "segnali dal modello" in RL è
ancora più facile da avere gratis: il quadro RL **sa già** quando il rollout aspetta la GPU (è lui che chiama il
modello) e DSec lo usa per mettere in pausa [G4012 §6.3]; non serve indovinarlo come in produzione [deduzione].

---

## 7. Difendibile contro "lo rifaccio con Claude e open source"?

**No, in questo segmento.** Prove: AgentENV è open source e fa pausa, ripresa, fork e sovrascrittura 9,6x [K4036]; DSec
pubblica la ricetta passo per passo (docker pause + memory.swap.max + memory.reclaim + MADV_WILLNEED) [G4012 §6.3];
Sandman sarà open source [K4024]; GKE Agent Sandbox è gratis [J5004]. I clienti sono squadre di ingegneri di sistema
(DeepSeek, Moonshot, Amazon, NVIDIA). Cosa non si copia: niente che abbiamo noi oggi [deduzione].

---

## 8. Cosa va testato (gratis prima), se Mirko vuole tenere aperta la porta RL

1. **Calcolo sulle tracce RL pubbliche (gratis):** quota di RAM-tempo in attesa con i log WandB pubblici di
   SemiAnalysis (citati in J5006). Conferma o smentisce il 74-91% di Sandman.
2. **Prova sul banco (gratis, questa macchina):** fenvixd su 50-100 sandbox "SWE" finte con ciclo modello/strumento
   preso da Sandman (attesa 74-91%), misurando il ritardo aggiunto alle chiamate a strumento. Soglia: la corsa non deve
   rallentare più del 2,4% (pareggio del calcolo). Lavoro nuovo: serve il sì di Mirko.
3. **Confronto con il gratis:** stessa prova con la ricetta DSec §6.3 (comandi del kernel e di docker, nessun prodotto)
   e con AgentENV se gira senza KVM (serve KVM: probabilmente spesa → sì di Mirko). Se fenvixd non batte la ricetta
   gratis, l'RL si toglie del tutto.
4. **Idea (b), nodi GPU condivisi:** misurare se liberare la RAM delle sandbox evita il disturbo all'allenatore. Serve
   un nodo GPU: spesa, sì di Mirko.
5. **Domanda (solo parlando, sì di Mirko):** un venditore di ambienti (es. Abundant, che paga Modal per 2 milioni di
   sandbox al mese [K4028]) o un neolab che fa RL su GPU proprie: la RAM delle sandbox è nella vostra lista dei costi?

---

## 9. Verdetto

**L'ipotesi "i rollout RL sono il mercato con più soldi per le sandbox, e quindi per noi" cade** (decisione a Mirko).
Non cade l'idea `fenvixd` intera: cade questo segmento come mercato principale. Prove:
1. **Il miliardo non è RAM.** È spesa per compiti scritti da persone [K4001, K4002, K4003]; il calcolo dei compiti è
   GPU ("$2,400 in compute ... per task") [K4002].
2. **La RAM delle sandbox vale il 2-4% del costo GPU** nei dati di produzione Amazon [K4024], rifatto in due modi:
   3,25-3,70% [awk] e 0,35-7,65% su GPU B200 con cinque fonti [metodo B]. Recupero ideale: 24-34 mila $ per milione di $
   di GPU.
3. **Il gratis prende già quel risparmio:** chiedere meno memoria (si usa l'1,9% [K4024]), AgentENV open source con
   9,6x [K4036], la ricetta DSec pubblicata [G4012], bursting di Modal [K4029], ibernazione Alibaba [K4020].
4. **Il rallentamento mangia il guadagno:** pareggio a +2,4/3,4% di durata, sotto il 3,3-5,5% del recupero con segnali
   [calcolo, G4001].
5. **Più RAM non dà più rollout:** il tetto è la cache KV delle GPU [J5006].
6. **Perché ScaleOps non ci va:** stesso motivo, lì per la RAM non c'è un compratore (sez. 4).

**Cosa resta (debole, da provare):** idea (b), sandbox sulle risorse libere dei nodi GPU con RAM liberata in attesa,
per piccoli laboratori e neolab che hanno GPU proprie e oggi comprano nodi CPU a parte. Vale al massimo il 2-4% del
costo GPU, e CoreWeave lo offre già come funzione.

**Dove sono i soldi delle sandbox degli agenti, allora [deduzione da G2, J5 e da qui]:** non nei laboratori RL ma dove la
sandbox resta accesa a lungo con un utente o un'azienda dall'altra parte (app builder, agenti di codice in produzione),
dove la RAM è 69-93% del conto della sandbox quando la CPU è pagata a consumo o sovrascritta [G2]. Questo è il segmento già studiato in G2 e J5, non uno nuovo.

---

## Correzioni ai file esistenti

1. **J5 sez. 2 ("Questo segmento regge solo se i laboratori veri hanno molte più sandbox per GPU", test 4):** con i dati
   di produzione Amazon il rapporto è 3,30-3,75 sandbox-ore per GPU-ora [K4024]; altre fonti 2-8 [J5006, I1033, K4016].
   Sotto la soglia di ~10 indicata in J5: secondo il criterio scritto in J5, il segmento RL si toglie.
2. **J5 sez. 4 riga "Prove RL dei laboratori":** in più, la sospensione con swap e memory.reclaim è già pubblicata da
   DeepSeek [G4012 §6.3] e c'è un open source che la fa (AgentENV [K4036]).
3. **G2 sez. 3 ("per i carichi RL/eval a raffica il problema è CPU e picco"):** sui nodi CPU di Amazon il limite è la
   memoria (21 sandbox per memoria contro 46 per CPU), ma è memoria chiesta e non usata (1,9%) [K4024]. Il problema di
   costo RL resta comunque la GPU.

## Cosa non ho potuto verificare

- Quante GPU usano per RL i laboratori grandi (DeepSeek, Mistral, Anthropic, OpenAI): non pubblico; il calcolo è quindi
  "per milione di $ di GPU", non un totale di mercato.
- Il rallentamento reale di fenvixd in una corsa RL (mai misurato; uso Ambar come stand-in).
- Se AgentENV gira bene fuori da Moonshot (letto solo il README).
- Perché Runloop ha chiuso (le pagine lette non lo dicono).
- Soldi raccolti da Mechanize, Habitat, Datacurve, Morph (non trovati in K4031; non cercati oltre).
- Se un venditore di ambienti o un neolab comprerebbe (nessuno contattato).
