## Gruppo 02-memo-a

Sintesi. Il gruppo racconta, dal 12 al 14 dicembre 2026, la storia dell'idea "agenti" (liberare la RAM delle sandbox
degli agenti AI mentre aspettano il modello o l'utente) e poi, il 14/12, la ricerca di altri "angoli" nel mondo della CI
(Blacksmith/Ubicloud).
- 12/12: si parte da "pagine per agenti, modo diverso da MEXT" (`agenti-modo-diverso.md`): il segnale del modello si
  scopre già pubblicato (TideSand, AgentZip, SpecBox, Ambar). Si prova "pulire prima di comprimere" (GC): su Node non
  funziona (188,0 contro 190,7 MB, MISURATO). Si passa a "ricalcolare invece di conservare" (R, spegnere i programmi
  ricostruibili): −78,5% RAM su un agente simulato.
- 12/12: verifica di mercato (`agenti-mercato.md`): risposta "No, oggi non c'è la convinzione": tetto 1-20 M$/anno con
  quota 100%; chi paga la RAM riservata non risparmia; ScaleOps (dal 26/11/2026) vende già la metà "swap" per agenti.
  KILL/CONTINUE: almeno 37% di RAM liberabile "in più", entro 31/1/2027.
- 12-13/12 (`agenti-dopo-prova1.md`): le prove 1-4 mostrano che R perde contro swap/congelamento; vince F
  (congela + swap + svuota): 8 MiB contro 210, 585 sandbox per server contro 376 (ScaleOps) e 131. Con l'agente dentro
  la sandbox, H (congela solo il contorno) 196 MiB contro 787. Mirco fissa prodotto e cliente: cambia la tecnica, non il prodotto.
- 13/12: revisione CEO (`agenti-revisione-ceo-13-12.md`), piano di installazione e vendita (`agenti-installazione-vendita.md`:
  `fenvixd` sul nodo, "cervello" di apprendimento e misura nel cloud Fenvix; il primo requisito è abbassare le
  "richieste" di memoria in Kubernetes), piano e revisione eng dell'aggancio agli hook dell'SDK di Claude (lab/exp12).
- 14/12: controllo "esecuzione speculativa dei tool" → "Occupato" (TomasuLLM 1,31x, PASTE, ToolVisor di Microsoft...).
- 14/12: due memo "angolo" fuori dall'idea agenti: prima "Blacksmith per Azure DevOps" (scelta di Claude), poi, rifatta
  da zero, "CI su GPU con pesi pronti" come prima scelta (con Azure DevOps al 2° posto e Mac con residenza dati al 3°),
  condizionata alla prova G-0. Nessun cliente contattato, nessuna prova pratica fatta; tutte le scelte "deciso da Claude, da rivedere".
Nota: l'idea attiva in CLAUDE.md oggi è Java/NameNode; questi memo non ne parlano.

---

### `docs/memos/agenti-dopo-prova1.md` (151 righe) — LETTO TUTTO
- Cosa contiene: memo di strada dopo la prova 1 sull'idea agenti, con tre aggiornamenti successivi (sera 12/12,
  notte 12-13/12, mattina 13/12). Riassume prove 1-4 e la stima C0, i concorrenti (swap dei nodi Kubernetes, E2B,
  TideSand, Ambar, SpecBox), le strade A-D e la direzione tecnica finale (F con agente fuori, H con agente dentro).
- Decisioni con data:
  - 12/12 (Claude, da rivedere): adottate le soglie del revisore esterno: RAM almeno −80%, ripartenza p95 < 500 ms,
    nessuna modifica al codice dell'agente, nessun cambio nel risultato, densità a 10/50/100 sandbox.
  - 12/12 (Claude): raccomandazione "C prima" (prova di densità in 4 modi). Strada "ripartire più in fretta" sospesa.
  - 12/12 sera (revisione CEO, accettato): strada A (segnali dal modello) non è una differenza (TideSand, Ambar, SpecBox);
    premessa di B sbagliata.
  - 12/12 sera (Mirco): prodotto e cliente restano fissi; i risultati negativi cambiano la tecnica. Claude d'accordo.
  - notte 12-13/12 (Claude, da rivedere): prodotto = F (congela+swap+svuota) con agente fuori; lo stesso sui soli processi
    di contorno con agente dentro; R solo per processi ricostruibili a costo quasi zero.
  - 13/12 mattina: ritirato con dati "H libera 158 MiB in più dello swap" (era contro uno swap fatto una volta sola).
- Numeri:
  - Prova 1 (120 prove): R libera 93% RAM; zram 49-50%; swap su disco 77-84%; ripartenza R 0,9 s (fino a 1,3) contro 0,1 s — MISURATO.
  - Ripartenza: Node+Vite 0,55-0,9 s; Tailwind/PostCSS ~1 s; con cache 1,4-1,7 s (misura del revisore) — MISURATO.
  - Kubernetes swap GA dalla 1.34; 200 pod per nodo invece di 130 (pagina gke-swap, che si contraddice 120/130/140; p99 268 s a 200 pod) — RIPORTATO.
  - Attese mediana 2,7 s — RIPORTATO (etichetta mia; paper AWS).
  - Prova 2 (120 prove): F su attese di 12 s solo +3-5% di N rispetto allo swap — MISURATO.
  - C0: riaccendere Vite ~3-4 s di CPU per risveglio; R batte lo swap su attese di minuti solo sotto ~0,15 core — STIMATO.
  - Prova 3 (60 prove, attese 5 min): F 8 MiB contro 210 di N (−96%), swap stile ScaleOps 58 MiB; pronta in 0,34 s mediana, 0,45 s max;
    swap cache 80-95 MiB — MISURATO. Densità (8 vCPU, 30 GiB, u=0,1 core): F 585, ScaleOps 376, R 348, N 131 sandbox — STIMATO (calcolo da misure su poche sandbox).
  - Prova 4 (183 prove): H 196 MiB contro N 787; swap una volta 394; swap ogni 5 s (S2) 212 MiB; S2 costa +1,5 s CPU/min
    di attesa e ~570 MiB di swap in più; stream 120/120; ritorno 0,24 s con 1,5 s di preavviso, 0,77 s mediana senza
    (0,44 s se nessun file modificato) — MISURATO.
- Domande aperte: preavviso dallo stream realistico (>~1 s?); il risparmio di CPU/disco contro S2 vale soldi con molte
  sandbox (prova di densità vera)?; strato sopra le sandbox o dentro il runtime (Kubernetes/Agent Sandbox)?; se un cliente paga (non trattato).
- Collegamenti: `lab/exp3-contro-scaleops/RISULTATI.md`, `lab/exp4-ripartenza/RISULTATI.md`, `lab/exp5-densita/RISULTATI.md`,
  `lab/exp6-attese-lunghe/RISULTATI.md`, `lab/exp7-ibernazione-selettiva/RISULTATI.md`, `lab/exp8-tracce`,
  `lab/exp9-densita-vera/RISULTATI.md`, `fenvixd-v1-piano.md`; memo di mercato.

### `docs/memos/agenti-esecuzione-speculativa.md` (183 righe) — LETTO TUTTO
- Cosa contiene: controllo obbligatorio (14/12/2026) su chi fa già "esecuzione speculativa" dei tool degli agenti
  (indovinare la prossima chiamata e eseguirla prima in una copia della sandbox). 61 fonti U001-U061 salvate in
  `docs/ricerca-idee/fonti/`. Tabelle di paper e progetti open source, prove su quanto spesso si indovina, registro della
  revisione gstack `review` + 2 giri di revisore esterno.
- Decisioni con data: 14/12 (Claude): verdetto **"Occupato"** come idea e come codice aperto; nessuno lo vende come
  prodotto. Non accettato il suggerimento del revisore "parzialmente occupato". Continuare richiede una ricerca nuova
  ("chi ha agenti che passano >40% del tempo in test e build lenti e pagherebbe?") e il sì di Mirco. Nessuna misura fatta.
- Numeri (tutti RIPORTATI, numeri degli autori):
  - TomasuLLM (HKUST, v2 1/10/2026): 1,31x SWE-bench Verified, 1,35x Terminal-Bench 2.0, 0 accettazioni sbagliate su 4.010;
    predittore 46% (accettato 42%); 1,07x con tool <15% del tempo, 1,60x sopra 40%; tool 24-40% del tempo nei suoi benchmark.
  - PASTE (Microsoft Research): −43,5% tempo medio; 27,8% top-1, 43,9% top-3, 93,8% "hit rate".
  - AOSpec: −11,8-32,5% latenza; metodi precedenti 20,9% → 2,4% → 1,2% a 1/3/5 passi; 17% delle chiamate = 97% del tempo dei tool.
  - Speculative Actions: fino al 55% (1 di 3 ipotesi), fino a −20% latenza. SPORK: nome del tool 74,6-99,6%.
  - UCSB/LinkedIn: Hit@1 da 44,1 a 61,2 (e 48,9→66,3). SpecBox: P99 fino a 2,9x, −45,9% memoria di picco. LLNL: +196 token/s con 32 agenti.
  - speculate-tools: 8.754 tracce (82 di utenti veri), 5,0% top-1, risparmio 0,1-0,2%, tetto 0,8-1,8% (5,9% con python/pytest); modello pensa 5,3 s mediana, tool 0,45 s.
  - Speculate (plugin Claude Code): attesa MCP −44% su 171 sessioni, tempo totale invariato. spex: −13,9% su 42 compiti, ma +64% controlli; 80% delle verifiche servite.
  - Inco AI 45 M$ (TechCrunch 8/12/2026) — RIPORTATO. ToolVisor (Microsoft, 10/12/2026) in produzione in Copilot Tuning da febbraio.
- Domande aperte: brevetti (ricerca incompleta: Google Patents 503, Justia 403, ecc.); documentazione di Devin, Factory,
  Replit, E2B, Modal, Daytona non letta intera; chi pagherebbe per agenti con molti test lenti.
- Collegamenti: `docs/ricerca-idee/strumenti/prendi.py`, `docs/ricerca-idee/fonti/` (U001-U061), `agenti-modo-diverso.md`;
  TideSand [U016].

### `docs/memos/agenti-installazione-vendita.md` (179 righe) — LETTO TUTTO
- Cosa contiene: ricerca chiesta da Mirko (13/12/2026) su come installano e vendono ScaleOps, Cast AI, StormForge,
  Kubecost, E2B BYOC, MEXT (AMD), e proposta per Fenvix: `fenvixd` chiuso sul nodo (DaemonSet via Helm) + "cervello"
  di apprendimento e misura del risparmio nel cloud Fenvix. Rischi, revisione plan-ceo-review e revisore esterno (F1-F18), 16 fonti URL.
- Decisioni con data (13/12, deciso da Claude, da rivedere):
  - "Tenere tutto in casa" alla lettera non è possibile: la decisione veloce sta sul nodo (anche se la rete cade); in casa
    Fenvix restano apprendimento da molti clienti e misura del risparmio. Detto apertamente a Mirko (F8).
  - Tolti: "chiave che scade" come interruttore a distanza e prezzo per vCPU (sarebbe una licenza) (F10).
  - Prezzo: pilot fisso poi percentuale del risparmio verificato (regola di Mirko). Air-gapped non nei pilot.
  - Requisiti prima del pilot: (1) abbassare le richieste di memoria Kubernetes e misurare ore-server (F11, critica);
    (2) segnale dell'agente = Helm + una riga di integrazione (F12); (3) sonde, swap kubelet, sfratti; (4) microVM/gVisor a parte; (5) pacchetto sicurezza.
  - Rete caduta: ultime regole per un periodo fisso (es. 7 giorni, da decidere), poi smette di congelare piano piano.
- Numeri:
  - Cast AI: 0,00694 $/CPU/ora ≈ 5 $/CPU/mese; Growth 1.000 $/mese fino a 500 CPU; Enterprise 5.000 $/mese — DICHIARATO (AWS Marketplace).
    "15-20% del risparmio" — RIPORTATO (sito terzo, non verificato).
  - StormForge 2.700 $/mese per 1.000 vCPU; 0,0041 $/CPU/ora — DICHIARATO. Kubecost gratis fino a 250 core / 50 nodi; 30.000 $/anno — RIPORTATO (terzi).
  - Preavviso mediano 9,5 s (`lab/exp8-tracce`) — MISURATO (etichetta mia); ritardo di rete ~0,1 s — STIMATO.
  - ScaleOps sposta in swap agenti/sandbox ferme dal 26/11/2026, EKS + Karpenter — DICHIARATO.
- Domande aperte: prezzi veri dei contratti; se un cliente accetta un DaemonSet privilegiato di una startup e l'uscita
  di metadati; MEXT senza cloud (deduzione); fonti lette sul testo o via riassunto non detto; SOC 2 per un pilot piccolo;
  riavvio del nodo con sandbox in swap; `handoff.md` da aggiornare (parla ancora di "ricalcolo", F18).
- Collegamenti: `docs/handoff.md`, `lab/exp8-tracce/RISULTATI.md`, `lab/exp9-densita-vera/PIANO.md` (riga 34),
  `agenti-revisione-ceo-13-12.md`.

### `docs/memos/agenti-mercato.md` (232 righe) — LETTO TUTTO
- Cosa contiene: decision memo del 12/12/2026 "qualcuno pagherebbe Fenvix?" (office-hours + plan-ceo-review + 2 revisori).
  Prove che il problema esiste, chi paga davvero la RAM ferma, tetto di mercato con 2 programmi, mappa dei concorrenti
  (~30 piattaforme), verdetto per tipo di cliente, alternative, KILL/CONTINUE. Parla del metodo di allora (R), poi superato.
- Decisioni con data:
  - 12/12 (Claude): risposta **"No: oggi non c'è la convinzione 'se lo costruiamo lo vendiamo'"**; non è chiusura dell'idea.
  - 12/12 (Claude, da rivedere): raccomandazione B poi A (dimensionamento a tavolino di laboratori e ambienti aziendali,
    poi prova 1 su ≥3 sandbox vere entro 31/12/2026).
  - Soglia corretta dal 25% al 37% dopo il revisore (al 25% M1 dava 5,5 M$, non poteva cambiare la decisione).
  - KILL/CONTINUE entro 31/1/2027: CONTINUE se parte liberabile "in più" ≥37% o se il dimensionamento porta il tetto centrale >10 M$.
  - 12/12 sera (seconda revisione chiesta da Mirco): CONCLUSION: HOLDS; fatto 3 sbagliato "in senso peggiore": ScaleOps vende già.
- Numeri:
  - Attese 72% e 81% (Ambar) — RIPORTATO. Vercel: RAM 77% del conto negli esempi — DICHIARATO. Lovable ~1 milione di sandbox/giorno, OJ 6,5x meno memoria, riavvio 39 ms — DICHIARATO.
  - TideSand: CPU+memoria 16,4%/33,5%/74,2% del costo — RIPORTATO. AWS: attesa mediana 2,7 s, calcolo 5-40 ms — RIPORTATO. DSec recupera 21,2%; 380.000 sandbox accese — RIPORTATO.
  - Ricavi: Modal 300 M$, E2B 120 M$ — DICHIARATO; Daytona 100 M$ — RIPORTATO (terzi). Margini 30-60% — RIPORTATO (terzi).
  - Tetto (quota 100%, 17,5% del risparmio, 40% "in più" ipotizzato): M1a 10,8 M$; M1b 6,6/10,5/20,2 M$; M2 0,9-2,0 M$; forchetta 1-20 M$, probabile 5-10; quota 10-20% → 0,5-2 M$/anno — STIMATO (programmi `tetto_mercato_v2.py` + `.awk`).
  - RapidNative 700-1.250 $/mese → 27-49 $/mese per noi — STIMATO. DeepSeek ~1,3 M$/anno; 10 laboratori ~13 M$ — STIMATO (non verificato). Lovable ~0,2 M$/anno — STIMATO (revisore).
  - Crescita E2B 15x in un anno (stampa), Daytona 37x nel 2026 (terzi) — RIPORTATO. ScaleOps 130 M$ raccolti — RIPORTATO (etichetta mia).
  - Ambar: processi del compito 2,5-6% della RAM — RIPORTATO. Revisore: tetto 10-25 M$ — STIMATO.
- Domande aperte: se i clienti liberano già la RAM in casa; ricavi delle piattaforme (dichiarati); il 40% "in più" da
  misurare; "8 piattaforme in pausa" senza fonte accanto; ambienti di sviluppo aziendali e browser per agenti non verificati;
  nessuna prova pubblica che qualcuno paghi questo componente (buco dichiarato, Mirko non vuole contattare clienti ora);
  E2B fattura RAM allocata o usata?; proposta E2B #3823 vista solo il titolo.
- Collegamenti: `docs/mercato/ricerca/` (piattaforme.md, ricerca_opensource.md), `docs/mercato/calcolo/` (tetto_mercato.py, tetto_mercato_v2.py, .awk), `clienti-con-nomi.md`.

### `docs/memos/agenti-modo-diverso.md` (127 righe) — LETTO TUTTO
- Cosa contiene: office-hours del 12/12/2026 "pagine per gli agenti: c'è un modo diverso da MEXT?". Trova che il segnale
  del modello è già pubblicato (TideSand, AgentZip, Ambar, SpecBox); confronto dell'esperimento 0 con i paper; premesse
  P1-P4; alternative A (prodotto che i paper non sono) e B (condividere le pagine uguali). Segnato "superato in parte" (sera 12/12).
- Decisioni con data:
  - 12/12 (Claude, da rivedere): scelta A + verificare B; azione: leggere i 4 paper entro 19/12.
  - 12/12 aggiornamento: B è già fatta da AgentZip (76-96% pagine uguali): tolta. Azioni sostituite da `agenti-ricalcolo.md`.
  - P2 "il segnale del modello è la nostra differenza" dichiarata **falsa**.
- Numeri:
  - Esperimento 0: 566 → 193 MB, 2,93x, −65,9%; lavoro +14,7% (+1.240 ms su 20 turni, ~62 ms a turno; README dice +14,6%) — MISURATO (agente simulato, 96% attesa scelta da noi).
  - Attese medie 12,6 s — MISURATO (simulazione). Ritorno dalla zram 13-15 MB a turno (max ~60) — MISURATO.
  - AgentZip fino a 8,7x (−88,5%), Linux 2,1x, tempo 3,1x → 1,40x; Ambar 5,9x agenti/server, P99 +6,3%; SpecBox picco −45,9%; TideSand 3,8-10x — RIPORTATO.
  - Blaxel standby dopo ~15 s; E2B pausa ~4 s/GiB, ripresa ~1 s; Fly sconsiglia suspend >2 GB — DICHIARATO.
  - E2B ~120 M$, Modal 750 M$ raccolti e ~1/3 ricavi dalle sandbox, Daytona 60 M$ a 1 mld di valutazione — RIPORTATO (fonti giornalistiche).
  - Soglie piano: KILL/CONTINUE per B ≥30% in più della compressione; obiettivo lavoro ≤ +6,3% con risparmio ≥60% — STIMATO.
- Domande aperte: −66% da rifare con attese reali (72-81%); costo in $ per cliente; P4 (le piattaforme non lo faranno da sole?); pagine CodeSandbox, Morph, Northflank non aperte.
- Collegamenti: `agenti-ricalcolo.md`, `agenti-pulizia-runtime.md`, `lab/exp0-agenti/script/confronto_paper.py`, `analisi_ritorno.py`, `squeeze.py`; arXiv 2611.35212, 2611.31118, 2609.11294, 2607.23933, 2611.00051.

### `docs/memos/agenti-pulizia-runtime.md` (159 righe) — LETTO TUTTO
- Cosa contiene: decision memo office-hours del 12/12/2026: il "modo diverso" proposto è "pulire prima di comprimere"
  (chiedere ai runtime Node/Java/Go/Python di fare GC e restituire le pagine, ispirato a Desiccant EuroSys 2024). Include
  il risultato della misura fatta dopo il sì di Mirko: su Node non funziona.
- Decisioni con data:
  - 12/12 (Claude, da rivedere): il modo diverso è "prima pulire, poi comprimere"; alternativa A (misura minima) scelta.
  - 12/12, dopo il sì di Mirko e la misura: su Node la pulizia esce dalla lista delle differenze; l'idea "pagine per agenti" resta; resta aperta la prova su Python.
  - "Condividere le pagine uguali" tolto (fatto da AgentZip).
- Numeri:
  - Misura: solo compressione 188,0 MB; pulizia completa 190,7 MB; pulizia leggera 187,6 MB; obiettivo era ≤154,4 MB (−20%, che avrebbe portato −65,9% → −72,7%) — MISURATO (3 prove per tipo, rifatto con awk); spazzatura ~4 MB per pulizia.
  - Language server TypeScript 7 ~270 MB in Go, non pulito — MISURATO (etichetta mia).
  - Ambar: heap 31% (SWE-agent) e 81% (DABStep) delle pagine usate; un tool tocca 4-6% della sandbox — RIPORTATO.
  - Desiccant: spazzatura 63,2% Java, 53,5% JS; picco fino a 6,72x meno; swap 2,37x più lento; 1,36x/1,55x meglio del solo GC — RIPORTATO.
  - AgentZip 76-96% pagine uguali — RIPORTATO.
- Domande aperte: P2 (quanta parte dell'heap è spazzatura negli agenti veri); P4 Python (non misurato); P5 la pulizia rompe il copy-on-write?; che nessun prodotto lo faccia.
- Collegamenti: `lab/exp0-agenti/README.md` (sezione "Misura della pulizia"), `lab/exp0-agenti/script/confronto_paper.py`, `agenti-modo-diverso.md`; Desiccant, CRaC, Marvin, Fleet.

### `docs/memos/agenti-revisione-ceo-13-12.md` (79 righe) — LETTO TUTTO
- Cosa contiene: revisione gstack plan-ceo-review HOLD SCOPE del 13/12 mattina. Fatti nuovi su TraceLab (tempo di
  sessione degli agenti di codice) e TideSand; progetti aperti "congelare + swap" (agent-freeze, agentbox #481, cheese #5099);
  alternative (a) preavviso, (b) densità, (c) prototipo; voce esterna; ordine deciso; rischi.
- Decisioni con data (13/12, Claude, da rivedere): prodotto e cliente fissi (decisione di Mirco); accettato l'ordine della
  voce esterna: 1) calcolo sulle tracce TraceLab (fatto, `lab/exp8-tracce`), 2) prototipo `fenvixd` su cgroup v2
  (`memory.reclaim`) con due modalità (umano: tutta la sandbox; modello: solo contorno) e scongelamento all'anteprima,
  3) prova di densità con baseline "spegnimento + zswap" e soglie scritte prima. Corretta la voce esterna sul 92,3% (blog 91,6%, articolo 92,3%, nostro 91,2%).
- Numeri:
  - 800 MiB per sandbox → ~35 sandbox su 30 GiB — STIMATO.
  - TraceLab: umano 91-92%, generazione 3,3%, strumenti 4,8%; pausa umana mediana 120 s, media 2.406 s; output mediano 214 token a ~47 token/s — RIPORTATO.
  - Calcolo tracce: con spegnimento a 5-30 min umano 37-57%, modello 15-26%; preavviso mediano 9,5 s dopo il messaggio utente; dopo un risultato di strumento basta nel 31% dei casi — MISURATO (calcolo nostro su dati pubblici).
  - Soglie della voce esterna: ≥1,3x sandbox, p99 risveglio <0,5 s, p99 anteprima <1 s, 0 connessioni cadute — STIMATO (etichetta mia; soglie scelte).
  - Svuotamento 8 contro 58 MiB (prova 3) — MISURATO.
- Domande aperte: `memory.reclaim` su cgroup v2 da misurare (questa macchina è v1); risvegli in massa; connessioni (websocket, LSP) durante il congelamento; swap cifrato; usura disco; microVM; progetti aperti solo per titolo.
- Collegamenti: `lab/exp8-tracce/RISULTATI.md`; arXiv 2606.30560 (TraceLab), 2611.31118 (TideSand).

### `docs/memos/agenti-ricalcolo.md` (195 righe) — LETTO TUTTO
- Cosa contiene: decision memo office-hours del 12/12/2026 "ricalcolare invece di conservare": spegnere i programmi
  ricostruibili (language server, test watcher, dev server) durante l'attesa e riaccenderli all'annuncio del tool. Misure
  sull'esperimento 0, lista di 8 cose non dimostrate, prove da fare, KILL/CONTINUE, glossario. Superato dalle prove 1, 2 e C0.
- Decisioni con data:
  - 12/12 (Claude, da rivedere): "si lavora su questo metodo"; pulizia GC tolta per Node.
  - Azione: prova 1 su ≥3 sandbox vere entro 31/12/2026; soglia ≥25% di memoria in programmi ricostruibili.
  - KILL/CONTINUE entro 31/1/2027: ≥25% ricostruibile e ≥20% in meno sia della compressione sia dello spegnimento a timer, lavoro ≤+5%; se no, idea "language server condiviso" (non si chiude l'idea agenti).
- Numeri:
  - Nessun prodotto 377,6 MB, 12.529 ms, 44,5 s CPU; solo compressione 181,3 MB (−52,0%), lavoro −3,7%, CPU +1,0%; ricalcolo v2 81,2 MB (−78,5%), lavoro −0,2%, CPU +35,7% (~0,06 core) — MISURATO (3 prove, rifatto con awk).
  - Versione 1: 384,7 / 180,9 / 120,7 MB (−68,6%), lavoro +5,3%, CPU +146,8% — MISURATO. v2 55,2% meno della compressione — STIMATO (calcolo).
  - Language server risponde in 2 ms mediana (9 richieste, senza secondo calcolo); pronto in 0,6 s — MISURATO.
  - Serena: 5 sessioni ~30 GB; aft: 34 server TS 31,5 GB di swap — RIPORTATO. Ambar: processi del compito 2,5-6%, ambiente 40-46%, harness 28%, piattaforma 24-27% — RIPORTATO.
  - Annuncio del tool 1,5 s prima — STIMATO (ipotesi).
- Domande aperte: tutte le 8 "non dimostrate" (ambiente costruito da noi, monorepo, confronto solo con compressione semplice, annuncio ipotizzato e sempre giusto, LSP non scaldato nel baseline, tempo che non include l'attesa del LSP, v2 cambia due cose insieme); serve chiave API o tracce.
- Collegamenti: `lab/exp0-agenti/script/analyze_ricalcolo.py`, `verifica_awk.sh`, `lab/exp0-agenti/risultati_ricalcolo/`, `lab/exp0-agenti/README.md`, `agenti-dopo-prova1.md`, `agenti-modo-diverso.md`; Serena #2250, aft #1179, drey.

### `docs/memos/aggancio-sdk-claude-piano.md` (152 righe) — LETTO TUTTO
- Cosa contiene: piano del "Lavoro A" (13/12/2026): un modulo Python che si aggancia agli hook del Claude Agent SDK e
  manda a `fenvixd` i segnali `dormi`/`sveglia`. Regola dei segnali per evento, regole di sicurezza e affidabilità,
  correzioni di 3 giri di revisore esterno, disegno finale (un "lavoratore" asyncio per sandbox), come provare senza chiave API.
- Decisioni con data:
  - Sì di Mirko: 13/12/2026 ore 13:00. Piano deciso da Claude, da rivedere.
  - UserPromptSubmit/PostToolUse/Stop → dormi; PreToolUse → sveglia; insieme di `tool_use_id`; nessun hook manda comandi
    da solo; `sveglia` mai saltata; elenco obbligatorio degli strumenti della sandbox dato dal cliente; ritorna sempre `{}`
    (eccezione: `CancelledError`); `Stop` azzera solo l'agente principale, `SubagentStop` il suo `agent_id`; non addormenta durante i permessi.
  - Nella v1 in Go fenvixd dovrà accettare solo i comandi previsti e scartare comandi vecchi (numero di sequenza).
  - Dove: `lab/exp12-aggancio-sdk/` (fenvix_hooks.py, test_fenvix_hooks.py, RISULTATI.md); non si tocca `fenvixd.py`.
- Numeri: timeout 50 ms per dormi, 2 s per sveglia, secondo tentativo 5 s, limite totale PreToolUse 8 s, limite hook SDK 60 s; prototipo aspetta 1 s prima dello swap — STIMATO (soglie scelte; etichetta mia). SDK 0.2.193 (sistema ha 0.2.172). Stima 1 settimana — STIMATO.
- Domande aperte: ordine vero degli eventi con agente vero (serve chiave API e budget, da chiedere a Mirko); cosa fa Claude Code se un hook scade/è annullato; se arriva PostToolUse per uno strumento negato; PreToolUse prima del permesso?; gli strumenti predefiniti girano nel processo Claude Code (non verificato); agente dentro la sandbox e preavviso dallo stream non coperti.
- Collegamenti: `docs/memos/tabella-di-marcia.md`, `docs/memos/fenvixd-v1-piano.md`, `lab/exp9-densita-vera` (`fenvixd.py`), `docs/handoff.md`; documentazione hooks dell'SDK; `types.py`, `_internal/query.py`.

### `docs/memos/aggancio-sdk-claude-revisione-eng.md` (145 righe) — LETTO TUTTO
- Cosa contiene: registro della revisione gstack `plan-eng-review` (13/12/2026) sul piano dell'aggancio SDK: Scope
  Challenge (5 problemi), architettura, qualità, test, prestazioni, e 3 giri di revisore esterno (7 + 7 + 5 obiezioni) con risposte.
- Decisioni con data (13/12, Claude, da rivedere): problemi 1-5 accolti (conto strumenti in corso [CRITICO 9/10], hook
  async con `asyncio`, ritorno `{}`, Stop azzera, sveglia aspetta 2 s); forma A (il modulo tiene il conto, 2 comandi verso
  fenvixd) invece di B (eventi grezzi); controllo del nome sandbox [ALTO]; test con `unittest`; tutte le obiezioni dei 3 giri
  accolte (la 2 del 1° giro solo in parte); il codice passerà da gstack `review` completo. Stato: DONE_WITH_CONCERNS.
- Numeri: soglie 50 ms e 2 s — STIMATO (scelte); costo socket locale <1 ms — STIMATO; test tempo su 1.000 chiamate (piano);
  `HookMatcher.timeout` predefinito 60 s — RIPORTATO (codice libreria). Complessità: 2 file + RISULTATI.md, 1 classe.
- Domande aperte: PreToolUse prima che lo strumento giri con un agente vero (non provato); ordine con permesso negato;
  prova con agente vero (chiave API e budget da chiedere a Mirko).
- Collegamenti: `docs/memos/aggancio-sdk-claude-piano.md`, `lab/exp9-densita-vera/script/fenvixd.py`, `docs/memos/fenvixd-v1-piano.md`, `lab/exp12-aggancio-sdk`, `claude_agent_sdk/types.py`, `query.py`.

### `docs/memos/angolo-blacksmith-ubicloud-14-12.md` (257 righe) — LETTO TUTTO
- Cosa contiene: memo del 14/12/2026 che cerca un "angolo" nel mondo Blacksmith/Ubicloud (agenti di CI veloci su
  macchine Hetzner). Tre idee: 1) Blacksmith per Azure DevOps, 2) Blacksmith per Bitbucket Pipelines, 3) angoli "tipo di
  macchina" (GPU, Mac, Android, giochi, hardware vero: nessuno regge). 12 domande per l'idea 1, prova AD-0, rischi, 5 giri di revisore esterno.
- Decisioni con data (14/12, Claude, da rivedere): scelta "Blacksmith per Azure DevOps" (non stile Olix); GPU scartata
  ("spesa trovata piccola"); KILL/CONTINUE proposto: continuare se ≥30% del tempo dei job è coda/scaricamento/lavoro
  ripetuto, sotto 15% passare a idea 2 o memo Proxmox; prova AD-0 va fatta prima del 2027 (progetti pubblici diventano privati);
  serve il sì di Mirko; prezzo al minuto contro la regola del progetto: da decidere come misurare il risparmio.
- Numeri:
  - Azure DevOps 11,7% degli sviluppatori con CI al lavoro (GitHub Actions 38,1%, Bitbucket 4,2%); "Azure DevOps Server" 15% delle organizzazioni (n=827; GHA 47%, Bitbucket 6%); 11,3% nel 2025; progetti personali 5,4% → 4,1%; 30,5% CI in casa — RIPORTATO (JetBrains 2026).
  - Microsoft: 40 $/mese per job parallelo ospitato, 15 $/mese self-hosted; agenti 2 core, 7 GB RAM, 14 GB disco — DICHIARATO. GitHub-hosted agents in Azure DevOps dal 1/10/2026.
  - Caso: 20 job paralleli, 760 $/mese (9.120 $/anno), 48 pipeline ferme ~9 ore; blocchi 5-9 ore — RIPORTATO.
  - Sondaggio 422 voti: 30% agenti fatti in casa — RIPORTATO.
  - Blacksmith ~50 M$ ARR (stima Sacra), crescita 17x, ~10.000 aziende → 5.000 $/anno per azienda — RIPORTATO/STIMATO.
  - Valore dell'angolo Azure DevOps ~15 M$/anno (16 M$ con quota organizzazioni); Bitbucket 5,5-6,4 M$ — STIMATO (proporzione, `BU_calcoli.py` + `.awk`).
  - Pareggio prezzo: sotto 6.250 min/mese per slot meno caro dell'agente da 40 $; pareggio uso 10,3% — STIMATO. Hetzner AX102 ~286 $/mese — DICHIARATO.
  - Bitbucket: 15 M sviluppatori, >1 mld minuti/mese, macchine fino a 64 core/128 GB, 10 $ per 1.000 minuti, 100 agenti propri gratis — DICHIARATO.
  - Ubicloud ~2 M$/anno (GetLatka 2024) — RIPORTATO; prezzi +26%, costi +35% in 2,5 anni — DICHIARATO; Hetzner 3 rialzi nel 2026 — RIPORTATO.
- Domande aperte: quante organizzazioni usano Azure DevOps e quanto spendono; perché Blacksmith & co. non ci vanno; se esiste già un "Blacksmith per Azure DevOps"; licenza Windows non contata; sicurezza del token del cliente e servizio 24/7 con fondatore solo.
- Collegamenti: `copia-prodotto-angolo-14-12.md`, `confronto-blacksmith-proxmox-14-12.md`, schede `W4-blacksmith.md`, `Y1-blacksmith-gitlab.md`, `Y3-blacksmith-angolo-github.md`, `docs/ricerca-idee/fonti/` (BU001-BU025), `docs/ricerca-idee/calcoli/BU_calcoli.py/.out/.awk/_awk.out`, `docs/ricerca-idee/temi/BU-revisione-ceo.md`.

### `docs/memos/angolo-servito-male-gpu-14-12.md` (343 righe) — LETTO TUTTO
- Cosa contiene: memo del 14/12/2026, ricerca rifatta da zero di un angolo servito male da Blacksmith e Ubicloud. Idea 1:
  CI su GPU con pesi dei modelli pubblici già pronti (e fette MIG come flessibilità); idea 2: Blacksmith per Azure DevOps;
  idea 3: Mac per aziende su GHE.com con residenza dei dati. Tabella di dove si affitta la GPU, rischio vGPU, prova G-0, 7 giri di revisione.
- Decisioni con data (14/12, Claude, da rivedere): scelta CI su GPU "con una condizione" (prova G-0); **cambio di posizione**
  rispetto a `angolo-blacksmith-ubicloud-14-12.md` (che scartava la GPU) con fatti nuovi (vLLM, venditori con clienti,
  metodo a fette, T4 di GitHub); Azure DevOps scende al 2° posto (Microsoft vende macchine grandi e Mac al minuto; 72,8% ospita la CI da sé);
  codice di clienti diversi in VM separate; partire dalla GEX45 a ore, non dalle fette; KILL/CONTINUE proposto entro 31/1/2027:
  ≥30% del tempo GPU in attesa/scaricamenti/compilazione e ≥metà dei job in 24 GB; sotto 15% proporre "non c'è". Serve il sì di Mirko.
- Numeri:
  - Blacksmith valutata 1 mld, >10.000 aziende, ricavi "decine di milioni", 17x, Sacra 50 M$ — RIPORTATO. Ubicloud ~2 M$ (2024) — RIPORTATO.
  - GitHub T4 16 GB 0,052 $/min Linux, 0,102 Windows — DICHIARATO. machine.dev T4G spot 0,0036 $/min, RTX 6000 96 GB spot 0,01614 $/min, cache 25 GB/repo — DICHIARATO. StarSling RTX PRO 6000 0,06422, 5090 0,03022, 4090 0,02522 $/min; attesa 16 → 1 min; 3 M$ raccolti 22/9/2026 — DICHIARATO/RIPORTATO.
  - vLLM: 13 milioni di minuti CI a giugno 2026, 1.400 macchine al picco, flotta regalata "milioni $/anno", H200 → 7 fette — RIPORTATO.
  - Hetzner GEX63 RTX PRO 6000 999 €/mese + 999 € attivazione o 1,60 €/ora; GEX45 214 €/mese o 0,34 €/ora; 4×RTX PRO 6000 3.599 €/mese — DICHIARATO. Cambio BCE 1,0754 — RIPORTATO.
  - Fetta 24 GB 0,0064 (0,00639) $/min; GPU intera 24 GB 0,00547 $/min → fetta +17%; RTX PRO 6000 intera 0,02555 $/min; pareggi 12% (prezzo T4), 21% (5090 StarSling), 80% (spot machine.dev), 41% (A10G), 69% (L4), 158% (RTX 6000 machine.dev, mai) — STIMATO (`AN_calcoli.py` + `.awk`).
  - vLLM a prezzo T4 676.000 $/mese, a spot machine.dev 46.800 $/mese — STIMATO (solo illustrazione).
  - Pydantic 3.990 → 18.200 $/mese di CI (4,56x, CI su CPU, non usato) — RIPORTATO. GPU 2026: Nebius +17-21%, H100 2,99 → 3,99 $/ora — RIPORTATO. scikit-learn <50 $/mese — RIPORTATO.
  - JetBrains: Azure DevOps Server 15% org., 72,8% ospita la CI da sé, Jenkins 28% — RIPORTATO.
  - Prezzi affitto GPU (AWS T4 0,53 $/h, L40S 1,86; Modal T4 0,59, L40S 1,95; RunPod L40S 1,09, RTX PRO 6000 2,49; Vast 4090 0,30, H100 2,14; H100 4-6 e 7-12 $/h) — DICHIARATO/RIPORTATO.
  - CodSpeed 0,064 $/min — DICHIARATO.
- Domande aperte: spesa totale per CI su GPU; se qualcuno fa già "fette + pesi pronti"; costo licenza vGPU NVIDIA (la RTX PRO 6000 Max-Q di Hetzner non è nell'elenco vGPU); se container + MIG basta per codice di sconosciuti; numero di aziende paganti nell'angolo; prezzi Scaleway/OVH (bloccati); quante aziende su GHE.com in Giappone/Australia; GitLab e Bitbucket non riverificati; molte fonti lette solo in parte o bloccate.
- Collegamenti: `angolo-blacksmith-ubicloud-14-12.md`, `docs/ricerca-idee/fonti/` (AN001-AN076), `docs/ricerca-idee/calcoli/AN_calcoli.py/.out/.awk/_awk.out`, `docs/ricerca-idee/temi/AN-office-hours.md`, `AN-revisione-ceo.md`.

---

Conteggio: 12 file LEGGI letti per intero su 12; 0 file DATI catalogati su 0; non letti: nessuno.
