# Controllo obbligatorio: chi fa già "esecuzione speculativa" per gli agenti (14 dicembre 2026)

## Cosa ha verificato / cosa NON ha verificato

**Verificato:**
- 60 file di fonti (U001-U060; alcuni sono pagine bloccate, segnate nel testo), scaricati interi con
  `docs/ricerca-idee/strumenti/prendi.py` e salvati in `docs/ricerca-idee/fonti/`. Ogni numero qui sotto ha l'ID della fonte e la riga del file; i numeri sono stati cercati parola per
  parola nel file prima di scriverli.
- Changelog di Claude Code (U050) e di Codex (U047) cercati per "specul", "prefetch", "prewarm".

**NON verificato:**
- I paper li ho letti per abstract, risultati e le frasi con i numeri, non riga per riga dall'inizio alla fine.
- Nessun numero è stato rifatto da noi: sono tutti numeri degli autori [fonte].
- **Brevetti: controllo parziale.** Google Patents ha bloccato i download automatici (U045, U046, U049 = HTTP 503);
  FreePatentsOnline non ha risposto (U055, U056); Justia ha risposto 403 (U057-U059); la ricerca USPTO (ppubs) ha
  risposto 404, Espacenet 403. Ho cercato allora con il motore web limitato ai siti di brevetti e letto due pagine con
  lo strumento di lettura (non salvate intere, perché il download è bloccato): Google US 11,664,028 (concesso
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

## 1. Verdetto

**Occupato** sul piano delle idee e del codice aperto. **Libero** solo come prodotto venduto da un'azienda (non ne ho
trovato nessuno), ma con un dubbio grosso su quanto vale nei coding agent veri.

Motivo principale: l'idea esatta, con la stessa analogia della CPU, è già pubblicata e misurata proprio sui coding
agent. **TomasuLLM** (HKUST, ottobre 2026) predice le prossime azioni, le esegue in copie copy-on-write della sandbox,
le scarta se sbagliate e ottiene 1,31 volte più veloce su 100 compiti di SWE-bench Verified [U008 r.64]. Intorno ci
sono almeno altri 15 paper del 2025-2026 e almeno 5 progetti open source, due dei quali sono plugin per Claude Code e
Codex.

Cosa resta aperto (non è un motivo per chiudere, è dove guardare): nessuno dei grandi (Cursor, Claude Code, Codex,
Devin, Factory, Replit) né delle piattaforme sandbox lo dichiara come funzione; e sul guadagno reale le fonti non
sono d'accordo (sezione 3).

## 2. Chi lo fa già

### Paper (tutti [fonte], numeri degli autori)

| Chi | Cosa fa | Risultato dichiarato |
|---|---|---|
| **TomasuLLM** (HKUST, ott 2026) [U008] | coding agent; predice azioni e osservazioni, le esegue in sandbox copy-on-write, conferma in ordine; analogia CPU esplicita | 1,31x SWE-bench Verified, 1,35x Terminal-Bench 2.0 (r.64-65); zero accettazioni sbagliate su 4.010 controlli (r.66-67) |
| **PASTE** (SJTU, Microsoft Research, mar 2026) [U002] | predice i tool da schemi ricorrenti (es. "modifica → lancia i test") e li esegue mentre il modello genera; anche coding | −43,5% tempo medio del compito (r.33) |
| **AOSpec** (Imperial College, ago 2026) [U007] | predice azioni e risultati, azioni lente in fork isolati; 4 harness, 5 modelli | −11,8-32,5% latenza media (r.46) |
| **Speculative Actions** (Columbia, ott 2025, ICLR 2026 [U060]) [U001] | modello veloce predice le prossime azioni e le esegue in parallelo | fino al 55% di azioni indovinate, fino al −20% di latenza (r.31) |
| **SPORK** (lug 2026) [U015] | il modello stesso predice il proprio prossimo tool, senza addestramento | nome del tool indovinato 74,6-99,6% (r.39-41, solo il nome, non gli argomenti) |
| Speculate While You Reason (UCSB e LinkedIn, lug 2026) [U006] | addestra l'agente a predire la propria prossima chiamata | Hit@1 da 44,1 a 61,2 (r.48), ricerca e conversazione, non coding |
| SpecBox (Beihang, lug 2026) [U005] | prepara le sandbox in anticipo leggendo il testo del modello | P99 fino a 2,9x meglio, −45,9% memoria di picco (r.42-44); già nel memo `agenti-modo-diverso.md` |
| Nichols e altri (LLNL, dic 2025) [U003] | tool speculativi dentro vLLM, propone una API "tool cache" ai fornitori di modelli | +196 token/s con 32 agenti |
| Altri [U004, U009-U012, U017, U019, U023, U024, U041] | varianti: costo in dollari, memoria del predittore, fasci di rami, agenti vocali, setup degli ambienti | 1,3-2,2x su vari benchmark |
| Reading the Plan (NeurIPS 2026) [U038] | legge le prossime chiamate dallo stato interno del modello | predice 1, 3, 5 passi avanti in 0,09 ms |
| Ghost Tool Calls [U018] | rischio privacy: le chiamate speculative rivelano l'intenzione a servizi esterni | — |

### Codice aperto e prodotti

| Chi | Cosa | Numero dichiarato |
|---|---|---|
| **Speculate** (plugin per Claude Code, npm) [U025] | prefetch delle letture MCP mentre Claude pensa | attesa MCP mediana −44% su 171 sessioni (r.50), misura dell'autore |
| **spex** (per Codex) [U029] | predice le chiamate di Codex da tracce SWE-bench e OpenHands | −13,9% tempo su 42 compiti SWE-bench Verified (r.17) |
| speculate-tools (DevPatel3547) [U026] | libreria TypeScript, anche per Claude Agent SDK | risultato **negativo** sulle tracce vere (sezione 3) |
| speculative-tools, SpeculativeExecutor, genpark [U027, U037, U036] | librerie dimostrative | — |
| Cursor [U043] | usa speculative decoding (indovina i token), **non** i tool | — |
| Claude Code, Codex (changelog) [U050, U047] | nessuna voce su tool speculativi; Codex ha "Pre-warm sandboxes" (r.204), cioè avvio anticipato, non predizione | — |
| Vercel Sandbox, Morph Cloud [U052, U042] | danno snapshot e fork, cioè il mattone che serve; non predicono niente | — |

Nessuna azienda trovata che venda l'esecuzione speculativa dei tool come prodotto. Inco AI (TechCrunch 8/12/2026,
45 M$) [U032] fa speculative decoding, non tool.

## 3. Quanto spesso si indovina la prossima azione (prove pubbliche)

Sì, ci sono prove, ma i numeri cambiano molto a seconda di cosa si conta:

- **Nome del tool soltanto:** 74,6-99,6% [U015 r.39-41].
- **Chiamata esatta (nome e argomenti), un passo avanti:** 27,8% top-1 in PASTE [U002 r.836]; 46% in TomasuLLM
  (accettato 42%) [U008 r.834]; 44-66% in UCSB [U006 r.48]; fino al 55% in Speculative Actions [U001 r.31]; 40% in
  media per gli agenti di ricerca [U024 r.29]; 20,9% su Terminal-Bench [U007 r.125].
- **Più passi avanti:** crolla, da 20,9% a 2,4% a tre passi e 1,2% a cinque [U007 r.125-126].
- **Su 8.754 tracce vere di coding agent, solo chiamate di sola lettura:** 5,0% top-1, risparmio 0,1-0,2% del tempo,
  tetto 0,8-1,8% anche con un predittore perfetto [U026 r.27-29]. Motivo dichiarato: il modello pensa 5,3 s in
  mediana, il tool dura 0,45 s [U026 r.30].

**Le due prove sui coding agent non sono d'accordo.** TomasuLLM trova 1,31x perché esegue anche test e comandi in
copie isolate e i suoi compiti passano il 35% del tempo nei tool [U008 r.774]. speculate-tools trova quasi zero
perché esegue solo letture e su tracce dove i tool sono brevi. Il guadagno dipende da quanto tempo l'agente passa ad
aspettare tool lenti (test, build): TomasuLLM stesso misura 1,07x quando i tool sono sotto il 15% del tempo e 1,60x
sopra il 40% [U008 r.771-772]. AOSpec dice la stessa cosa: il 17% delle chiamate, quelle lente, contiene il 97% del
tempo dei tool [U007 r.74-76].

## 4. Cosa vuol dire per noi

- Regola di Mirco: un concorrente prova la domanda e non scarta. Qui però non c'è un concorrente che vende: ci sono
  paper e codice aperto. La domanda pagante non è provata da nessuna fonte trovata.
- Collegamento con il lavoro sulla RAM: TideSand (già nei nostri memo) usa lo stesso segnale del modello per la
  memoria [U016]. Il "segnale del modello" era già segnato come non nostro in `agenti-modo-diverso.md`.
- Se si vuole continuare, la domanda giusta non è "si può fare?" (sì, fatto) ma "chi ha agenti che passano più del
  40% del tempo in test e build lenti, e pagherebbe per farli finire prima?". Non l'ho cercato.

## Fonti (docs/ricerca-idee/fonti/)

U001 Speculative Actions · U002 PASTE · U003 Nichols LLNL · U004 Speculative Interaction Agents · U005 SpecBox ·
U006 Speculate While You Reason · U007 AOSpec · U008 TomasuLLM · U009 costo in dollari · U010 Speculative Macro
Commit · U011 Speculate with Memory · U012 B-PASTE · U013 Sherlock · U014 Dynamic Speculative Planning · U015 SPORK ·
U016 TideSand · U017 SpecHop · U018 Ghost Tool Calls · U019 agenti vocali · U020-U022 previsione del passo (marginali)
· U023 arXiv 2612.00940 · U024 SPAgent · U025 Speculate (Claude Code) · U026 speculate-tools · U027 speculative-tools ·
U028 dev.to · U029 spex · U030 channel.tel · U031 sPTC · U032 TechCrunch Inco · U033 blog SpecBox e Codex ·
U034 agents-best-practices · U035 SpecPTC · U036 genpark · U037 SpeculativeExecutor · U038 Reading the Plan ·
U039 Auton (marginale) · U040 riassunto LLNL · U041 SpecBuild · U042 Morph · U043 Cursor (ByteByteGo) · U044 Lacuna ·
U045-U046, U049 Google Patents (bloccato) · U055-U056 FreePatentsOnline (nessuna risposta) · U057-U059 Justia (bloccato) · U047 changelog Codex · U048 arXiv 2603.07416 · U050 changelog Claude Code ·
U051-U052 confronti sandbox · U053 Factory (bloccato) · U054 DeltaBox · U060 pagina ICLR 2026 di Speculative Actions.
