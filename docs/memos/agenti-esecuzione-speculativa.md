# Controllo obbligatorio: chi fa già "esecuzione speculativa" per gli agenti (14 dicembre 2026)

## Cosa ha verificato / cosa NON ha verificato

**Verificato:**
- 61 file di fonti (U001-U061; alcuni sono pagine bloccate, segnate nel testo), scaricati interi con
  `docs/ricerca-idee/strumenti/prendi.py` e salvati in `docs/ricerca-idee/fonti/`. Ogni numero qui sotto ha l'ID della fonte e la riga del file; i numeri sono stati cercati parola per
  parola nel file prima di scriverli.
- Changelog di Claude Code (U050) e di Codex (U047) cercati per "specul", "prefetch", "prewarm".

**NON verificato:**
- I paper li ho letti per abstract, risultati e le frasi con i numeri, non riga per riga dall'inizio alla fine.
- Nessun numero è stato rifatto da noi: sono tutti numeri degli autori [fonte].
- **Brevetti: controllo parziale.** Google Patents ha bloccato i download automatici (U045, U046, U049 = HTTP 503);
  FreePatentsOnline non ha risposto (U055, U056); Justia ha risposto 403 (U057-U059); la ricerca USPTO (ppubs) ha
  risposto 404, Espacenet 403. Ho cercato allora con il motore web limitato ai siti di brevetti e letto due pagine con
  lo strumento di lettura (non salvate intere, perché il download è bloccato; quindi questi dati sui brevetti non si
  possono ricontrollare dal repo): Google US 11,664,028 (concesso
  30/5/2023, data 6/1/2022 sulla pagina) "pre-caching data, corresponding to predicted interactions" con un assistente
  automatico, cioè l'idea generale "prevedi e prepara prima", non i tool degli agenti; Adobe US20250272544A1 (piani di
  azioni con un modello linguistico) che non parla di esecuzione anticipata. **Nessun brevetto trovato sull'esecuzione
  speculativa dei tool degli agenti**, ma con questi blocchi la ricerca non è completa.
- Per Devin/Cognition, Factory, Replit, E2B, Modal, Daytona, Morph Cloud e le sandbox AWS/Google/Azure ho fatto solo
  ricerche web: nessuna pagina dice che fanno esecuzione speculativa dei tool. Non ho letto la loro documentazione
  intera. Pagina di Factory bloccata (U053, HTTP 403).
- Non ho fatto misure e non ho costruito niente (come chiesto).

**Idea controllata (una riga):** mentre il modello genera, un sistema indovina la prossima chiamata a un tool (test,
lettura di un file, grep...) e la esegue prima, in una copia della sandbox; se indovina il risultato è già pronto, se
sbaglia la copia si butta. Come la predizione dei salti nella CPU.

**Parole usate:** *top-1* o *Hit@1* = la prima ipotesi del predittore è quella giusta; *top-3* = quella giusta è
tra le prime tre; *P99* = il caso lento, quello peggiore 1 volta su 100; *copy-on-write* = una copia della sandbox
che costa poco perché copia solo i file che cambiano; *1,31x* = 1,31 volte più veloce.

## 1. Verdetto

**Occupato** come idea e come codice aperto. Come prodotto venduto non ho trovato nessuno, ma non è uno spazio
libero: i ricercatori delle grandi aziende ci lavorano già (sotto), e il guadagno nei coding agent c'è solo quando
l'agente aspetta tool lenti come test e build.

Motivo principale: l'idea esatta, con la stessa analogia della CPU, è già pubblicata e misurata proprio sui coding
agent. **TomasuLLM** (HKUST, arXiv settembre 2026, versione 2 del 1/10/2026 [U008 r.15]) predice le prossime azioni,
le esegue in copie copy-on-write della sandbox, le scarta se sbagliate e ottiene 1,31 volte più veloce su 100 compiti
di SWE-bench Verified [U008 r.64]. Intorno ci sono almeno altri 15 paper del 2025-2026 e almeno 5 progetti open
source, due dei quali lavorano con Claude Code e con Codex.

Chi ci lavora tra le grandi aziende (autori dei paper, non prodotti): Microsoft Research (PASTE [U002 r.9],
DualSpec [U048 r.63-65]), Microsoft Azure Research (Sherlock [U013 r.8-11]), AWS (un autore [U009 r.8]),
Salesforce Research [U011 r.10], LinkedIn [U006]. OpenAI nel changelog di Codex fa avvio anticipato dei thread
("history-aware prewarming for idle threads" [U047 r.13506]; "managed thread prewarming" [U047 r.7174]) e una
"speculative remote V2 compaction" [U047 r.11204], cioè la sintesi del contesto, non i tool. Anche Claude Code ha processi "pre-warm" (`prewarm()` [U050 r.8612],
un worker pre-scaldato [U050 r.19848]), non tool eseguiti in anticipo. Microsoft ha pubblicato il 10/12/2026
ToolVisor, esecuzione speculativa dei tool già in produzione in Copilot Tuning, ma per addestrare e
valutare agenti, non per farli andare più veloci [U061 r.53, r.95]. Il rischio è che i
grandi lo mettano dentro i loro agenti senza venderlo a parte.

## 2. Chi lo fa già

### Paper (tutti [fonte], numeri degli autori)

| Chi | Cosa fa | Risultato dichiarato |
|---|---|---|
| **TomasuLLM** (HKUST, set-ott 2026) [U008] | coding agent; predice azioni e osservazioni, le esegue in sandbox copy-on-write, conferma in ordine; analogia CPU esplicita | 1,31x SWE-bench Verified, 1,35x Terminal-Bench 2.0 (r.64-65); zero accettazioni sbagliate su 4.010 controlli (r.66-67) |
| **PASTE** (SJTU, Microsoft Research, mar 2026) [U002] | predice i tool da schemi ricorrenti (es. "modifica → lancia i test") e li esegue mentre il modello genera; anche coding | −43,5% tempo medio del compito (r.33) |
| **AOSpec** (Imperial College, ago 2026) [U007] | predice azioni e risultati, azioni lente in fork isolati; 4 harness, 5 modelli | −11,8-32,5% latenza media (r.46) |
| **Speculative Actions** (Columbia, ott 2025, ICLR 2026 [U060]) [U001] | modello veloce predice le prossime azioni e le esegue in parallelo; giochi, e-commerce, ricerca web | fino al 55% (almeno una di 3 ipotesi giusta), fino al −20% di latenza (r.31, r.390-396) |
| **SPORK** (lug 2026) [U015] | il modello stesso predice il proprio prossimo tool, senza addestramento | nome del tool indovinato 74,6-99,6% (r.39-41, solo il nome, non gli argomenti) |
| Speculate While You Reason (UCSB e LinkedIn, lug 2026) [U006] | addestra l'agente a predire la propria prossima chiamata | Hit@1 da 44,1 a 61,2 (r.48), ricerca e conversazione, non coding |
| SpecBox (Beihang, lug 2026) [U005] | prepara le sandbox in anticipo leggendo il testo del modello | P99 fino a 2,9x meglio rispetto all'avvio su richiesta; −45,9% memoria di picco rispetto a sandbox sempre accese (r.42-44); già nel memo `agenti-modo-diverso.md` |
| Nichols e altri (LLNL, dic 2025) [U003] | tool speculativi dentro vLLM, propone una API "tool cache" ai fornitori di modelli | +196 token/s con 32 agenti (r.42) |
| Altri [U004, U009-U012, U017, U019, U023, U024, U041, U048] | varianti: costo in dollari, memoria del predittore, fasci di rami, agenti vocali, setup degli ambienti | esempi: 1,3-1,7x e 1,6-2,2x [U004 r.44, r.48]; fino a −40% [U017 r.36]; fino a 1,65x [U024 r.47]; gli altri non riportati qui |
| Reading the Plan (NeurIPS 2026) [U038] | legge le prossime chiamate dallo stato interno del modello (serve accesso al modello, quindi non con modelli chiusi) | predice 1, 3, 5 passi avanti in 0,09 ms (r.91) |
| **ToolVisor** (Microsoft, 10/12/2026) [U061] | esecuzione speculativa anche dei tool che scrivono (email, Teams, MCP), tenendo le scritture in un registro privato; "deployed in Microsoft's Copilot Tuning" (r.53), in produzione da febbraio (r.95). Scopo diverso: addestramento, valutazione e ricerca di strade, non indovinare la prossima chiamata per fare prima | — |
| Ghost Tool Calls [U018] | rischio privacy: le chiamate speculative rivelano l'intenzione a servizi esterni | — |

### Codice aperto e aziende

| Chi | Cosa | Numero dichiarato |
|---|---|---|
| **Speculate** (plugin per Claude Code, npm) [U025] | prefetch delle letture MCP mentre Claude pensa | attesa MCP mediana −44% su 171 sessioni, ma il tempo totale della sessione "did not measurably change" (r.50); misura dell'autore |
| **spex** (client che predice le chiamate di Codex) [U029] | tabella di probabilità costruita da tracce SWE-bench e OpenHands; serve soprattutto i controlli (test) | −13,9% tempo su 42 compiti SWE-bench Verified (r.11); ma l'agente guidato ha anche controllato il 64% più spesso (r.25), quindi non è solo speculazione |
| speculate-tools (DevPatel3547) [U026] | libreria TypeScript, anche per Claude Agent SDK | risultato **negativo** sulle tracce pubbliche (sezione 3) |
| speculative-tools, SpeculativeExecutor, genpark [U027, U037, U036] | librerie dimostrative | — |
| Chanl (azienda) [U030] | vende osservabilità per agenti; il suo blog spiega PASTE e dice che la piattaforma mostra "which tool sequences are your best speculation candidates" (r.1130) | non esegue la speculazione |
| Cursor [U043] | la fonte (un blog esterno, ByteByteGo) elenca speculative decoding (indovina i token), non i tool; il silenzio di un blog non prova che Cursor non lo faccia | — |
| Claude Code (changelog intero) [U050] | nessuna voce su "specul", "prefetch" o "prewarm" dei tool | — |
| Codex (changelog intero) [U047] | avvio anticipato dei thread e "speculative" sulla compattazione del contesto (sezione 1), niente sui tool | — |
| Vercel Sandbox, Morph Cloud [U052, U042] | danno snapshot e fork, cioè il mattone che serve; non predicono niente | — |

Nessuna azienda trovata che venda l'esecuzione speculativa dei tool come prodotto. Chanl vende uno strumento che le
sta accanto. Inco AI (TechCrunch 8/12/2026, 45 M$ [U032 r.79]) fa speculative decoding, non tool [U032 r.76].

## 3. Quanto spesso si indovina la prossima azione (prove pubbliche)

Sì, ci sono prove, ma i numeri cambiano molto a seconda di cosa si conta:

- **Nome del tool soltanto:** 74,6-99,6% con SPORK [U015 r.39-41]; 42,2% con un semplice modello statistico sulle
  tracce di coding [U026 r.270].
- **Prossima chiamata, un passo avanti:** PASTE fino al 27,8% top-1 e 43,9% tra le prime tre, contando il tool
  (la definizione non nomina gli argomenti) [U002 r.816-818, r.836]; e il 93,8% di "hit rate", cioè la probabilità
  che almeno una delle chiamate eseguite in anticipo sia quella giusta [U002 r.824-826, r.838]; 46% in TomasuLLM (accettato 42%) [U008 r.834]; dopo l'addestramento 61,2% e 66,3% su due modelli
  (prima 44,1% e 48,9%), ricerca e conversazione, non coding [U006 r.48-49]; 40% in media per gli agenti di ricerca
  [U024 r.64]. Speculative Actions arriva al 55% ma contando "almeno una di 3
  ipotesi giusta", e in un gioco [U001 r.390-396].
- **Più passi avanti:** AOSpec misura che i metodi precedenti, che chiedono di indovinare tutta la catena, crollano
  dal 20,9% a un passo al 2,4% a tre e all'1,2% a cinque, su Terminal-Bench [U007 r.124-126].
- **Su 8.754 tracce pubbliche di coding agent** (quasi tutte tracce di addestramento; solo 82 di utenti veri
  [U026 r.245-246, r.264]), con un modello statistico semplice e solo chiamate di sola lettura: 5,0% top-1,
  risparmio 0,1-0,2% del tempo, tetto 0,8-1,8% anche con un predittore perfetto [U026 r.27-29, r.278-279]. Il motivo:
  sulle tracce con i tempi (solo quelle degli utenti veri) il modello pensa 5,3 s in mediana e il tool dura 0,45 s
  [U026 r.30, r.273]. Lo stesso autore dice che le tracce tolgono i risultati dei tool e quindi sottostimano il
  predittore [U026 r.292].

**Le fonti sui coding agent, lette insieme, dicono la stessa cosa:** le letture (file, ls, grep) sono troppo veloci
per guadagnare; il guadagno viene dai tool lenti, cioè test e build.
- speculate-tools: permettendo anche `python` e `pytest` il tetto sale dall'1,8% al 5,9% [U026 r.279-280]; "the
  read-only tools ... are also the fastest ones" [U026 r.288].
- spex: il guadagno viene dai controlli, "Spex served 80% of verification calls" [U029 r.20].
- Speculate: solo letture, tempo totale invariato [U025 r.50].
- TomasuLLM: esegue anche test e comandi in copie isolate, con un predittore molto migliore (46% contro 5%); 1,07x
  quando i tool sono sotto il 15% del tempo, 1,60x sopra il 40% [U008 r.771-772].
- AOSpec: il 17% delle chiamate, quelle lente, contiene il 97% del tempo dei tool [U007 r.74-76].

Quindi il guadagno vero dipende da quanto tempo l'agente passa ad aspettare test e build. Nelle tracce pubbliche
usate da speculate-tools è poco; nei benchmark di TomasuLLM è il 24-40% del tempo [U008 r.773-776].

## 4. Cosa vuol dire per noi

- Regola di Mirco: un concorrente prova la domanda e non scarta. Qui non c'è un concorrente che vende la cosa: ci
  sono paper (anche di Microsoft, AWS, Salesforce), codice aperto e un'azienda (Chanl) che vende uno strumento
  accanto. È un segno di interesse, non una prova che qualcuno paghi.
- Collegamento con il lavoro sulla RAM: TideSand (già nei nostri memo) usa lo stesso segnale del modello per la
  memoria [U016]. Il "segnale del modello" era già segnato come non nostro in `agenti-modo-diverso.md`.
- Se si vuole continuare, la domanda giusta non è "si può fare?" (sì, è fatto) ma "chi ha agenti che passano più del
  40% del tempo in test e build lenti, e pagherebbe per farli finire prima?". Questa ricerca non è stata fatta qui:
  è un lavoro nuovo e serve il sì di Mirco.

## Fonti (docs/ricerca-idee/fonti/)

U001 Speculative Actions · U002 PASTE · U003 Nichols LLNL · U004 Speculative Interaction Agents · U005 SpecBox ·
U006 Speculate While You Reason · U007 AOSpec · U008 TomasuLLM · U009 costo in dollari · U010 Speculative Macro
Commit · U011 Speculate with Memory · U012 B-PASTE · U013 Sherlock · U014 Dynamic Speculative Planning · U015 SPORK ·
U016 TideSand · U017 SpecHop · U018 Ghost Tool Calls · U019 agenti vocali · U020-U022 previsione del passo (marginali)
· U023 arXiv 2612.00940 · U024 SPAgent · U025 Speculate (Claude Code) · U026 speculate-tools · U027 speculative-tools ·
U028 dev.to · U029 spex · U030 blog di Chanl · U031 sPTC · U032 TechCrunch Inco · U033 blog SpecBox e Codex ·
U034 agents-best-practices · U035 SpecPTC · U036 genpark · U037 SpeculativeExecutor · U038 Reading the Plan ·
U039 Auton (marginale) · U040 riassunto LLNL · U041 SpecBuild · U042 Morph · U043 Cursor (ByteByteGo) · U044 Lacuna ·
U045-U046, U049 Google Patents (bloccato) · U055-U056 FreePatentsOnline (nessuna risposta) · U057-U059 Justia (bloccato; U058 era la domanda di brevetto 20240403603 sui modelli che prevedono le chiamate di dati, non letta) · U049 era US20230367602A1 (esecuzione speculativa di programmi dataflow, non letta) · U047 changelog Codex · U048 DualSpec (Microsoft Research, arXiv 2603.07416) · U050 changelog Claude Code ·
U051-U052 confronti sandbox · U053 Factory (bloccato) · U054 DeltaBox · U060 pagina ICLR 2026 di Speculative Actions · U061 ToolVisor (Microsoft).

## GSTACK REVIEW REPORT (review, full review con --all-specialists)

Skill: gstack `review` in modalità completa con `--all-specialists` sui file prodotti (memo e fonti U001-U061),
come chiede CLAUDE.md per le ricerche. Codex non è installato (`CODEX_MODE: not_installed`), quindi la parte "outside
voice" della skill non è partita; al suo posto, come dice CLAUDE.md, il revisore esterno è un'altra istanza di Claude
che riceve solo i file e la domanda.

- **Specialisti (10):** security, data-migration, state-machines: nessun rilievo. design: gergo non spiegato (aggiunte
  le "Parole usate"). performance: Speculate senza la frase "tempo di sessione invariato" (aggiunta). maintainability,
  testing, api-contract: riga sbagliata per UCSB (44-66% univa due modelli), riga di SPAgent, righe mancanti per tre
  numeri, brevetti non ricontrollabili dal repo (tutti corretti o scritti). simplification: nessun rilievo bloccante.
  cross-cutting: mancava Chanl, azienda che vende uno strumento accanto all'idea (aggiunta).
- **Audit dei casi limite (subagente):** 2 alti, 4 medi, 6 bassi. ALTO 1: il "dubbio grosso" nasceva da un
  disaccordo che le fonti stesse spiegano (letture veloci = niente guadagno, test e build = guadagno; U026 r.279-280,
  U029 r.20): corretto, la sezione 3 ora dice che le fonti concordano. ALTO 2: "libero come prodotto" nascondeva che
  Microsoft, AWS, Salesforce e LinkedIn pubblicano su questo e che OpenAI fa avvio anticipato in Codex: corretto nel
  verdetto. Medi e bassi (55% era "una di 3 ipotesi" in un gioco; tracce quasi tutte di addestramento; Cursor dedotto
  dal silenzio di un blog; righe di spex e Inco; date di TomasuLLM; questa sezione mancante): tutti corretti.
- **Revisore esterno giro 1** (istanza nuova, circa 40 numeri controllati): 0 critici, 0 alti, 1 medio, 4 bassi;
  PULITO. MEDIO: mancava il 93,8% di PASTE (aggiunto con la sua definizione). BASSI: il crollo 20,9% → 1,2% è dei
  metodi precedenti, non di AOSpec (corretto); "pre-warm" anche in Claude Code (aggiunto); in più ha segnalato
  ToolVisor di Microsoft (scaricato come U061 e aggiunto). Non accettati, con il motivo: "Occupato" invece di
  "parzialmente occupato" (resta: l'idea esatta è pubblicata, misurata sui coding agent e disponibile in codice
  aperto; il memo dice chiaro che nessuno la vende); "Mirco" con la c è voluto (così firma nel progetto).
- **Revisore esterno giro 2** (istanza nuova, circa 70 righe controllate, rilegge le correzioni del giro 1): 0
  critici, 0 alti, 0 medi, 3 bassi; PULITO. BASSI non applicati, con il motivo: altri due progetti open source
  (speculative-tool-executor, speculative-agent-tool-runtime) e il paper HybridSpec-CUA (arXiv 2612.00870) non sono
  nel memo: rafforzano "occupato" e il memo dice "almeno"; Claude Code esegue ogni tool appena il modello ha finito
  di scriverlo, che non è predizione; "46% contro 5%" confronta misure forse diverse (scritto qui come cautela).

**Esito:** 2 giri di revisore esterno dopo la skill. Rilievi (critici/alti/medi/bassi): giro 1: 0/0/1/4; giro 2:
0/0/0/3. Ultimo giro: PULITO. Questa sezione è un registro del processo e non è stata riletta da un revisore.
