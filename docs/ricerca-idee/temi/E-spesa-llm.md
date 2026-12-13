# Tema E: spesa delle aziende per i token dei modelli AI

Ricerca del 13/12/2026. Ogni pagina è stata scaricata con `strumenti/prendi.py` e letta per intero (righe lunghe
rilette per intero dove la prima lettura le aveva tagliate).

## Pagine lette per intero (36)

E001-gcn-13-dollari, E002-techcrunch-openrouter, E003-oodle-claudecode-costo, E006-hackernoon-osservabilita,
E007-nrouter-sconti, E008-anthropic-costi-cc, E009-siliconangle-litellm, E010-cryptobriefing-microsoft,
E011-aibw-uber-microsoft, E012-fivodash-pricing, E014-yc-tokencompany, E016-cloudzero-control-plane,
E017-vantage-stato-2026, E018-leanlm, E019-prosperops-azure, E020-factualminds-bedrock-pt,
E022-arxiv-dontbreakcache, E023-fortune-uber-coo, E024-fortune-uber-cto, E025-notdiamond-pricing,
E026-ramp-ai-pilled, E027-ramp-cracks2, E028-techcrunch-ramp-router, E029-ramp-token-spend-launch,
E030-openrouter-pricing, E032-frugal-code-changes, E033-deployhq-repo-claudecode, E035-arize-managed-agents,
E036-frugal-pricing, E037-menlo-stripe-openrouter, E038-magica-coreweave-distill, E039-semafor-or-challenger,
E040-theregister-anthropic-bundled, E041-forrester-anthropic-risk, E042-cursor-router-blog, E044-pointfive-tools-llm,
E046-aiweekly-litellm-arr, E047-claude-pricing (testo intero letto; la parte finale sono tabelle di prezzi API per modello).

**Totale: 38 pagine lette per intero.**

## Pagine bloccate (9)

E004-yourstory-portkey (403), E005-helicone-mintlify (404), E013-tidal-audit (404), E015-startuphub-compresr (403),
E021-pypi-autobatcher (pagina "Client Challenge", vuota), E031-openrouter-fee-blog (vuota), E034-github-tamp (403),
E043-tns-cursor-ramp-router (403), E045-ms-azure-openai-costs (502).
Per i fatti di Portkey e Helicone ho usato altre fonti (E006, E044). Compresr, tamp e autobatcher restano non letti.

## Il quadro in breve (fatti, con fonte)

- **Quanto si spende.** Anthropic, nella sua documentazione: Claude Code costa in media "around $13 per developer per
  active day and $150-250 per developer per month", sotto i $30 al giorno per il 90% degli utenti [E008]. Ramp (dati
  di carte e fatture di 70.000+ aziende USA): il 1% che spende di più paga $7.449 per dipendente al mese in AI, il 10%
  più alto $611, l'azienda mediana $11,38 [E026]; a settembre il 1% più alto scende da $7.976 a $7.205 [E027].
  Ramp dice anche che il prezzo effettivo per milione di token è sceso del 41% (da $1,15 a marzo a $0,68 a settembre)
  [E027].
- **Lamentele pubbliche.** Uber ha speso tutto il budget 2026 per gli strumenti di codice AI in quattro mesi; il COO:
  "That link is not there yet" [E023]. Poi il CTO dice di aver abbassato il costo per token con prompt caching, cambio
  del modello predefinito, prova di modelli nuovi e visibilità dei costi orari per gli ingegneri: **fatto in casa**
  [E024]. Microsoft avrebbe tolto la maggior parte delle licenze interne di Claude Code, con costi riportati di
  $500–2.000 per ingegnere al mese [E010, E011]: fonti secondarie, la fonte originale ("research findings", The Verge)
  non l'ho letta.
- **I prezzi spostano il rischio sul cliente.** Anthropic ha tolto i token inclusi dai posti Enterprise: posto + ogni
  token a prezzo API [E040]. Forrester: i clienti hanno reagito male; "the most important number in the agreement is
  no longer the seat price", cioè conta la previsione di consumo su cui si calcola l'impegno [E041].
- **Il mercato del "gateway/router" si è consolidato nel 2026.** Stripe compra OpenRouter (accordo da $7,5 miliardi
  secondo Semafor) [E037, E039]; Palo Alto Networks compra Portkey (chiuso il 29/5/2026) [E044]; ClickHouse compra
  Langfuse, Mintlify compra Helicone [E006]; CoreWeave ha comprato OpenPipe e lancia la distillazione [E038]. "Over 10
  different companies launched their own routers, from Ramp to Cursor" [E037]. LiteLLM: $24,7M di Serie A; dicono di
  essere usati da oltre il 50% delle Fortune 500 (numero del venditore) e vogliono passare "from tracking AI spend to
  actively reducing it" [E009].
- **La visibilità ormai è gratis.** Ramp dà gratis la vista della spesa AI e dice di trovare in media risparmi pari al
  12% della spesa AI mensile [E029]. Anthropic dà report, limiti di spesa e consigli con tasto "fix" dentro Claude Code
  [E008].

---

## Schede delle idee

### E-1. Gateway / router di modelli generico

**Cosa vendiamo e a chi:** un'unica API verso molti modelli, con routing al modello più economico, a team di
sviluppo che usano più fornitori.

**(1) Chi lo vende già.** OpenRouter: 100 trilioni di token al mese e 8 milioni di utenti (numeri del venditore)
[E002]; commissione del 5,5% sull'acquisto di crediti (8% sul piano Business), BYOK gratis fino a $25.000 al mese
[E030]; venduta a Stripe [E037]. LiteLLM open source (MIT) con licenza Enterprise [E009, E044]. Portkey (ora Palo
Alto), Bifrost (open source), Cloudflare AI Gateway (gratis la parte base), Kong [E044]. Ramp Router gratis per il
2026 [E028]. Cursor Router dentro Cursor, risparmio del 30–50% dichiarato [E042]. nRouter fa pagare lo 0% di
commissione [E007]. Not Diamond: $0,05 per milione di token instradati, ora punta sugli agenti di codice [E025].
Martian: le vecchie pagine del router danno errore, oggi si presenta come gateway [E044].
**(2) Lo fanno in casa?** Sì: LiteLLM è self-hosted; Anthropic scrive che "several large enterprises reported using
LiteLLM" [E008].
**(3) Chi paga e quanto.** La commissione scende verso zero (OpenRouter 5,5%, nRouter 0%, Ramp gratis) [E030, E007,
E028].
**(4) Difendibile?** No per noi: il vantaggio è la scala e i dati di traffico [E037], che una persona sola non ha.
**Il modo diverso:** non trovato.
**Esito: scartato.** Non perché ci sono concorrenti, ma perché il prezzo va a zero e chi vince ha distribuzione
(Stripe, Ramp, Cursor, Palo Alto) [E028, E030, E037, E044]. Nessun segmento con soldi veri lasciato scoperto che
abbia trovato.

### E-2. Visibilità e attribuzione della spesa AI (FinOps per l'AI)

**Cosa vendiamo e a chi:** cruscotto della spesa in token per team, persona e progetto, a finanza e capi tecnici.

**(1) Chi lo vende già.** Ramp (gratis) [E029]; CloudZero, clienti Coinbase, Klaviyo, Miro, Nubank [E016]; Vantage
(Shutterstock nel caso CloudZero; Vantage dice che la spesa tracciata è triplicata nel 2026) [E017]; Oodle [E003];
PointFive, con contratto annuale [E044]; Langfuse e Phoenix open source [E044].
**(2) Lo fanno in casa?** Sì: OpenTelemetry di Claude Code e Codex, cioè un cambio di impostazioni [E003, E008].
**(3) Chi paga.** La finanza; il prezzo va verso zero (Ramp gratis).
**(4) Difendibile?** No.
**Esito: scartato.** È un prodotto gratis di Ramp e di Anthropic [E008, E029]. Non dà un risparmio misurabile da
dividere.

### E-3. Taglio dei token per gli agenti di codice (Claude Code, Cursor, Codex)

**Cosa vendiamo e a chi:** un prodotto che riduce i token spesi dagli sviluppatori con gli agenti di codice, venduto
a chi paga le fatture per sviluppatore.

**(1) Chi lo vende già.** Not Diamond sceglie modello e "reasoning effort" a ogni passo e promette il 20–40% in meno
[E025]. Cursor Router: 30–50% in meno sugli account in anteprima (numero del venditore) [E042]. Anthropic ha messo in
`/usage` consigli e un tasto "f to fix" [E008]. Arize vende un agente dei costi [E035]. PointFive vende TokenShift per
gli agenti sui portatili [E044].
**(2) Lo fanno in casa?** Sì. Ci sono strumenti gratis con molte stelle su GitHub: rtk (~85k) comprime l'output dei
comandi, caveman (~117k) dichiara il 33,2% di token in input in meno [E033]. Uber l'ha fatto da sola [E024].
**(3) Chi paga.** Il capo dell'ingegneria. A $150–250 per sviluppatore al mese [E008], un taglio del 25% vale circa
$40–60 per sviluppatore al mese [deduzione].
**(4) Difendibile?** No: lo strumento gratis, o lo stesso fornitore dell'agente, lo fa già.
**Esito: scartato.** Lo fanno i fornitori degli agenti (Anthropic, Cursor) dentro il prodotto, e gli strumenti open
source lo fanno gratis [E008, E033, E042].

### E-4. API di compressione del prompt

**Cosa vendiamo e a chi:** un'API che toglie i token inutili prima della chiamata al modello, per chi ha app LLM in
produzione.

**(1) Chi lo vende già.** The Token Company (YC W26, 4 persone): fino al 20% di token in meno e +2,7 punti su un test
di domande finanziarie (numeri del venditore) [E014]. Compresr (YC W2026; pagina bloccata [E015]). Kong ha un plugin
di compressione [E044]. LLMLingua è un progetto di ricerca e open source [E018].
**(2) Lo fanno in casa?** In parte (open source).
**(3) Chi paga.** Non trovato.
**(4) Difendibile?** Debole.
Un fatto che pesa: il caching del fornitore sconta del 90% il prefisso ripetuto, ma solo se è identico; anche un solo
token diverso rompe la cache [E022 app. B, E020]. Se la compressione cambia il prefisso tra una chiamata e l'altra può
far perdere lo sconto del caching, che vale di più [deduzione, non l'ho verificato con un test].
**Esito: candidato debole.** Ci sono già due startup YC, e c'è il possibile conflitto con il caching.

### E-5. "Pilota automatico" degli impegni di capacità AI (stile ProsperOps, ma per i token)

**Cosa vendiamo e a chi:** un software che decide e compra in automatico la capacità riservata a 1 mese (Bedrock
Provisioned Throughput, Azure PTU), sposta il lavoro sui livelli flex o batch e controlla l'uso degli impegni. È per le
aziende con carichi LLM costanti su AWS, Azure o Google. Si paga in percentuale del risparmio.

**(1) Chi lo vende già.** Per i calcolatori in cloud il modello esiste ed è validato: ProsperOps gestisce più di $8,8
miliardi di spesa annua, dice di aver fatto risparmiare $5,7 miliardi e si fa pagare "a small percentage of the total
savings" [E019]. Però copre VM e database, non la capacità AI [E019]. Vantage ha "Autopilot for AWS Savings Plans"
[E017]. PointFive guarda l'uso delle PTU di Azure e il confronto tra pagamento a consumo e capacità riservata, con
contratto annuale [E044]. Oggi lo fanno consulenti a mano (FactualMinds) [E020]. Non ho trovato nessuno che compri in
automatico la capacità AI facendosi pagare a percentuale [non trovato ≠ non esiste].
**(2) Lo fanno in casa?** Ci sono fogli di calcolo pubblici (il foglio Bedrock di FactualMinds è open source) [E020].
**(3) Chi paga e quanto.** Paga la FinOps o la finanza. Caso reale riportato: una fintech su Bedrock è passata da
$14.300 a $8.900 al mese (−38%) con 1 unità a 1 mese più il caching [E020]. Caso contrario: $19.000 di capacità
pagata e non usata, perché è uscito un modello migliore [E020]. Il punto di pareggio arriva quando l'unità è usata al
60–75% per 24 ore al giorno [E020]. Bedrock, Azure e Google hanno i livelli flex e batch al 50% [E044]. Forrester dice
che il dimensionamento dell'impegno è ormai "il numero più importante del contratto" [E041].
**(4) Difendibile?** Abbastanza. Servono permessi di acquisto sulla fatturazione, fiducia e il calcolo continuo
(i modelli cambiano ogni 6–12 mesi [E020]). È lo stesso motivo per cui ProsperOps regge contro "lo faccio da solo"
[E019].
**Il modo diverso:** fare per la capacità AI quello che ProsperOps fa per i calcolatori. Impegni piccoli a 1 mese,
rinnovati a scala (contro il rischio di modelli superati), più lo spostamento automatico su flex o batch, pagati solo
sul risparmio. Non tocca prompt né codice, quindi i dati sensibili non passano da noi [deduzione].
**Esito: candidato debole, uno dei due migliori del tema.** Due cose non le ho verificate:
- quante aziende hanno un carico costante abbastanza grande (serve il 60–75% di utilizzo [E020]);
- se gli impegni con Anthropic e OpenAI diretti si possono comprare via API (sembrano contratti negoziati [E041]).

Sarebbe "forte" se il numero di clienti Bedrock/Azure con carichi costanti fosse grande.

### E-6. "Riparatore" a percentuale per app LLM in produzione

**Cosa vendiamo e a chi:** un agente che legge l'uso dal fornitore e il codice del cliente, trova i punti del codice
che sprecano (caching mancante, batch, `max_tokens`, livello di ragionamento) e apre le pull request. Si paga in
percentuale del risparmio misurato dai dati d'uso del fornitore. È per le aziende con fatture LLM tra $10k e $100k al
mese.

**(1) Chi lo vende già.** Frugal: 22 tipi di spreco, apre una "Frugal Fix" con il risparmio stimato. Prezzo per numero
di sviluppatori e righe di codice, pilota gratis di 30 giorni [E032, E036]. Arize Cost Agent apre PR, ma è in beta per
Enterprise e richiede Arize; nel caso mostrato stima un taglio del 35–40% della bolletta [E035]. Ramp trova gratis i
risparmi ma non li applica [E029]. Esiste anche una skill open source su GitHub per Claude, "llm-cost-reduction"
(vista solo nei risultati di ricerca, non letta).
**(2) Lo fanno in casa?** Sì e in fretta. AngelList ha trovato con Ramp $10.000 al mese persi per il caching mancante
e l'ha corretto "the same day" [E029]. Uber ha fatto lo stesso [E024]. Il caching sui casi di prova taglia i costi del
41–80% [E022].
**(3) Chi paga.** Il capo dell'ingegneria o il CFO. Esempio di Frugal: un prompt di sistema da 10.000 token per 1
milione di richieste al mese passa da $20.000 a $1.000 al mese con il caching [E032] (calcolo del venditore).
**(4) Difendibile?** Poco. Una volta trovato lo spreco, la correzione è banale e il cliente la fa da solo con il suo
agente di codice: sparisce la ragione di pagare una percentuale continua [deduzione da E029].
**Il modo diverso:** guardia continua in CI che blocca i nuovi sprechi prima del merge, misura esatta del risparmio dai
campi `cache_read` dell'API e prezzo solo sul risparmio. Frugal invece fa pagare per sviluppatore [E036].
**Esito: candidato debole.** Il valore sta nel trovare lo spreco, e trovarlo è gratis (Ramp). Si regge solo se unito
a E-5 o E-7, che durano nel tempo.

### E-7. "Pilota automatico" del cambio di modello (riprova continua sul traffico registrato)

**Cosa vendiamo e a chi:** il servizio salva un campione delle chiamate di produzione del cliente. A ogni nuovo modello
o cambio di prezzo le rigioca fuori linea sui modelli più economici e propone il cambio solo con la prova di qualità.
Si paga in percentuale del risparmio. Nessun gateway nel percorso del traffico. È per le aziende con app LLM in
produzione (non agenti di codice).

**(1) Chi lo vende già.** Menlo, investitore di OpenRouter, descrive proprio questo come "the future of routers":
"You can save $100K a year by switching ... We've run the eval for you automatically already!" [E037]. Vuol dire che
Stripe/OpenRouter ci andrà. CoreWeave Model Distillation addestra un modello piccolo sul traffico, lo confronta e
sposta il traffico a poco a poco; costa $2,70 per ora di GPU per l'addestramento e la prova si fa solo sulla loro
piattaforma [E038]. LiteLLM vuole fare "auto-routing and model evaluation" [E009]. Langfuse e Phoenix danno dati e
prove, non decidono [E044]. Arize ha distillato su tracce proprie un modello che pareggia Sonnet a 1/30 del costo
(titolo di un loro articolo, non letto) [E035].
**(2) Lo fanno in casa?** Le aziende grandi sì (Uber "evaluating new models for efficiency" [E024]). LeanLM:
"Price rarely decides this. Validation does"; chi non ha una suite di prove sul proprio traffico non cambia modello
[E018].
**(3) Chi paga e quanto.**
- Le aziende frenano sui modelli di punta: secondo Ramp, alcune impongono come modello predefinito quello standard [E027].
- I prezzi si muovono molto: −41% da marzo a settembre [E027], ma Google raddoppia i prezzi API dei modelli Gemini per
  il codice (solo il titolo, letto su E040).
- Esempio LeanLM: caching più l'instradamento del 70% delle richieste su un modello piccolo porta $315.000 a $72.900
  al mese (calcolo del venditore) [E018].
**(4) Difendibile?** Medio. Contano i dati di prova accumulati sul traffico del cliente e la fiducia di essere neutrali
(non vendiamo token, a differenza di OpenRouter, CoreWeave e Ramp). Il cliente può rifarlo, ma deve tenere viva la
suite di prove a ogni modello nuovo: è il lavoro che "nobody volunteers to pick up" [E035].
**Il modo diverso:**
- fuori linea, quindi niente latenza né rischio sul traffico;
- neutrale, perché non vende token né GPU;
- continuo, perché i modelli cambiano ogni poche settimane [E009, E042];
- pagato solo sul risparmio verificato.
**Esito: candidato debole, l'altro dei due migliori del tema.** Il rischio è che Stripe/OpenRouter e LiteLLM lo
mettano gratis dentro il gateway [E037, E009]. Il segmento possibile sono le aziende che non vogliono un gateway nel
percorso del traffico (dati regolati). Non ho verificato quante siano né quanto spendano.

---

## Startup che si fanno pagare a percentuale del risparmio sui token

Non ne ho trovata nessuna con nome e pagina di prezzi. LeanLM cita il modello "percentage of realized savings" come
uno dei tre modi di prezzo del settore, senza nomi [E018]. I prezzi che ho visto sono:

| Chi | Come fa pagare |
|---|---|
| Not Diamond | per token [E025] |
| OpenRouter | commissione sui crediti [E030] |
| Frugal | per sviluppatore e righe di codice [E036] |
| PointFive | contratto annuale [E044] |
| LeanLM | lavoro a prezzo fisso, $5k–15k [E018] |
| Fivo | abbonamento [E012] |

Il pagamento a percentuale del risparmio è validato da ProsperOps solo per il cloud [E019].

## Cosa non ho potuto verificare

- I costi per ingegnere di Microsoft ($500–2.000 al mese) e il taglio "di oltre un terzo": la fonte originale non l'ho
  letta [E010, E011].
- **Errore in una fonte.** E011 scrive che Uber ha bruciato "$3.4 billion AI budget". Fortune [E023] parla di 3,4% di
  spesa in R&D, non di $3,4 miliardi. E011 è inaffidabile su questo punto.
- Prezzi dei posti Anthropic: **verificati** sulla pagina ufficiale [E047]. Team standard $20 al mese con pagamento
  annuale, $25 mensile; Team premium $100 / $125; Enterprise "US$20/seat/month + usage at API rates", minimo 20 posti.
  E003 ed E040 erano giusti entrambi (annuale contro mensile). Le cifre "vecchie" di Forrester ($200 / $40) [E041]
  non le ho trovate altrove.
- LiteLLM: **verificato** su un articolo che riprende Axios [E046]. ARR oltre $25M, 6 volte l'anno prima (dichiarato
  dall'azienda). AT&T dice che i costi di alcuni compiti di codice sono scesi "as much as 56%" con LiteLLM.
- Stripe-OpenRouter a $7,5 miliardi: lo dice solo Semafor [E039]; Menlo conferma l'accordo ma non la cifra [E037].
- Tutti i numeri di risparmio dei venditori (Cursor 30–60%, Not Diamond 20–40%, Ramp 12%, Fivo 88%, CloudZero,
  ProsperOps) sono dichiarati dai venditori e non verificabili.
- Se gli impegni con Anthropic e OpenAI diretti si possono comprare o modificare via API (serve per E-5).
- Quante aziende hanno carichi LLM costanti abbastanza grandi per la capacità riservata (E-5), e quante rifiutano un
  gateway nel percorso del traffico (E-7).
- Il conflitto tra compressione del prompt e caching (E-4) è una deduzione: si potrebbe provare solo con un test
  sull'API a pagamento, che richiede un sì di Mirko (spesa).
- Compresr, tamp, autobatcher: pagine bloccate.

## Revisione (regola gstack del CLAUDE.md)

Questo file **non** è passato dalla skill gstack `review` né da un revisore esterno. Come sotto-agente non ho uno
strumento per lanciare un'altra istanza di Claude. La revisione va fatta dalla sessione principale prima di usare
questi risultati.
