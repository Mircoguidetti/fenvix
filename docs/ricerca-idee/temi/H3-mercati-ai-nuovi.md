# H3 – Mercati nuovi nati dall'AI e dagli agenti (2025-2026)

Ricercatore: giro 3, prefisso H3, 13/12/2026. Regole: `istruzioni-giro3.md` + `istruzioni-ricercatori.md`.
Esclusi (già studiati altrove): gateway/router di modelli e riduzione della spesa token (`E-spesa-llm.md`), RAM delle sandbox.

## Avviso importante sul metodo (leggere prima)

- **WebSearch non ha mai risposto**: al primo tentativo il limite di ricerche del turno (condiviso da tutti gli agenti
  in parallelo) era già finito. Il sistema vieta di aggirarlo con altri motori di ricerca da Bash, quindi **non ho usato
  `cerca.py`** (che interroga un motore di ricerca): la regola del sistema prevale sulle istruzioni del file.
- Ho quindi scaricato con `prendi.py` solo **indirizzi che conoscevo già** (pagine prezzi, comunicati, Wikipedia) e
  indirizzi trovati **dentro** le pagine lette (link interni). Conseguenza: le fonti sono soprattutto pagine di
  venditori e Wikipedia; mancano studi indipendenti sulle dimensioni di quasi tutti i mercati. Lo segno ovunque.
- Con le ricerche disponibili il lavoro si può allargare (Mirko o la sessione principale possono chiederlo).

## Pagine

**Lette per intero (43):** H3001, H3002, H3003, H3004, H3005, H3006, H3007, H3009, H3010, H3011 (corpo
dell'articolo, senza la lista di riferimenti), H3012, H3014, H3015, H3016, H3017, H3019 (è un indice del blog: letti
titoli e date), H3020, H3023, H3024, H3027, H3028, H3030, H3031, H3032, H3033, H3034, H3035, H3036, H3037, H3038,
H3039, H3040, H3041, H3043, H3044, H3045, H3047, H3048, H3049 (indice del manuale, quasi vuoto), H3050, H3051,
H3052, H3053, H3054, H3055.
Letta in più, già scaricata da un altro ricercatore: F019 (prezzi AWS Transform).

**Bloccate o vuote (9):** H3008 (404, prezzi MOSTLY AI), H3013 (429, SentinelOne compra Prompt Security: fatto NON
verificato), H3018 (404, blog CodeRabbit v2), H3021 (404, Wikipedia Gretel: acquisto da parte di NVIDIA NON
verificato), H3022 (404, Wikipedia Sierra; numeri di Sierra presi da H3047), H3025 (403, Astrix), H3026 (404, prezzi
Credo AI), H3029 (404, Wikipedia CodeRabbit), H3042 (403, prezzi Galileo).
**Doppione:** H3046 (la pagina prezzi di Keycard rimanda alla home, uguale a H3024).

Calcolo: `docs/ricerca-idee/calcoli/H3_valore_contenimento.py`, rifatto con `H3_valore_contenimento.awk` (stesso
risultato).

---

## 1. Tabella dei mercati trovati

Legenda ultima colonna: "Sì" = un prodotto solo software costruito da Claude ci entra con pilot fisso + percentuale;
"Debole" = ci entra ma il risparmio è difficile da misurare o il prezzo sta crollando; "No" = serve altro (licenze,
hardware, standard dei giganti).

| Mercato | Prova che cresce | Prova di carenza | Nuovi attori, soldi, acquisizioni 2025-26 | Chi paga e quanto | Per noi |
|---|---|---|---|---|---|
| **Agenti vocali per le aziende** (call center) | Retell: "$100 million in annualized run rate, with $4.6 million raised", "4,000+ customers running 100 million-plus calls a month" [H3033, venditore]. Sierra "over $150 million in ARR in February 2026" [H3047, citato da un concorrente]. Mercato "USD 2.9 billion to USD 3.4 billion in 2026", crescita 20-24%/anno [H3037, che cita tre società di analisi] | Gartner: spesa AI dei servizi clienti "+38%" contro budget "+2%", ma "only 24% showed positive financial returns" [H3037]. Retell: il settore "relies on large teams of forward-deployed engineers" [H3033]; serve un "CX automation engineer" interno [H3048] | Sierra "$950 million ... valuation of over $15 billion"; Decagon "$250 million Series D ... $4.5 billion" [H3047]; ElevenLabs "$500 million at an $11 billion valuation" (feb 2026) [H3023]. Strumenti di test: Coval "$28M Series A" [H3052], Hamming [H3051], Cekura [H3053] | Responsabili dei servizi clienti. Retell $0,07-0,31/min [H3006]; Vapi $0,05/min + modelli [H3005]; Sierra a risultato, Decagon a conversazione o a risoluzione, prezzi non pubblici [H3047]. Operatore umano USA $21,53/ora [H3037] | **Sì** (schede A, B, C) |
| **Revisione del codice scritto dagli agenti** | CodeRabbit: "We've 10x revenue", "2 million repos", "13 million pull requests" [H3016]. Cursor "$3 billion ARR" (apr 2026) [H3038] | Studio Harvard su 655 aziende: "+35.7% more pull requests per worker" e tempo fino al merge "+1.99 days" (+56,1%); sondaggio LeadDev: "45%" dice che la capacità di revisione è il collo di bottiglia [H3017] | CodeRabbit "$60 million Series B", totale "$88 million" (set 2025) [H3016]; Cursor compra Graphite (dic 2025) [H3038]; Cursor comprata da SpaceX per "$60 billion" [H3038]; Cognition "$78 billion" [H3039] | Capi dell'ingegneria. CodeRabbit "1 Carrot = $1" per revisione (vecchio: $24-90/sviluppatore/mese) [H3001]; Greptile $1/credito, revisione base 1 credito [H3002]; Qodo "About $1.55" a revisione [H3041] | **Debole** (scheda D) |
| **Migrazioni di codice con agenti** | AWS Transform: "Java language version upgrade ~17,000 [righe] ... $2.52" [F019]; Moderne fa cambi su tutto il parco codice [H3054] | Non trovata (il prezzo crolla) | AWS offre gratis Windows, mainframe, VMware, .NET [F019] | $0,035 al minuto di agente [F019] | **No**: prezzo verso zero, AWS regala |
| **Sicurezza dell'AI e degli agenti** (prompt injection, red team, MCP) | MCP: ">10,000 MCP servers" in produzione, SDK "97 million times per month" (metà 2026) [H3009] | NSA (mag 2026): MCP "rapid proliferation has outpaced the development of its security model"; CVE-2025-6514 (CVSS 9.6) [H3009] | Check Point compra Lakera (set 2025) [H3012]; Palo Alto chiude Protect AI (lug 2025) [H3040]; OpenAI compra Promptfoo (mar 2026), usata da ">25 percent of Fortune 500" [H3015]; Google chiude Wiz per $32 mld (mar 2026) [H3045] | CISO. Prezzi non pubblici; Promptfoo open source gratis fino a "10k probes/month" [H3007] | **Debole**: si consolida dentro i grandi della sicurezza; il valore è rischio, non risparmio |
| **Identità e permessi degli agenti** | Okta: "Okta for AI Agents" generale dal "30 aprile 2026"; compra Axiom Security (set 2025) [H3050] | Keycard: "Agents accumulate privilege, and most teams have no way to narrow it back down" [H3024, venditore] | Keycard (cliente dichiarato Chime) [H3024]; Okta/Auth0, 1Password nel progetto AP2 [H3028] | Sicurezza/piattaforma; prezzi non pubblici | **Debole**: valore = rischio, non soldi misurabili |
| **Osservabilità e valutazione degli agenti** | Langfuse "38.5k" stelle GitHub [H3003] | Non chiara: molti strumenti, anche gratuiti | ClickHouse compra Langfuse (inizio 2026, data non scritta sulla pagina) [H3014]; Arize, Braintrust | Langfuse $29-$2.499/mese [H3003]; Braintrust $0-249/mese [H3004]; Arize $0-50/mese [H3043] | **No**: prezzi bassi, open source, già vicino al tema E |
| **Pagamenti tra agenti** | x402 "has processed millions of transactions" [H3010] | — | ACP di Stripe+OpenAI (set 2025) [H3020]; AP2 di Google con "more than 60 organizations" [H3028]; x402 nella Linux Foundation [H3010] | Protocolli gratuiti; i soldi vanno a Stripe, Visa, Mastercard, Coinbase | **No**: standard dei giganti, servono licenze di pagamento |
| **Governance AI / AI Act** | Obblighi alto rischio spostati al "2 December 2027" (Allegato III) [H3011] | Credo AI: "60% of enterprise are scaling AI. Only 4% are governing it" [H3044, sondaggio del venditore] | Credo AI (Mastercard cliente dichiarato) [H3044] | Compliance; prezzi non pubblici (H3026 bloccata) | **Debole**: si vende a licenza e consulenza; nessun risparmio da dividere |
| **Dati sintetici** | Nessun numero trovato | Erste: "We're not allowed to test on production data" [H3032] | MOSTLY AI ora "powered by Syntho" (accorpamento) [H3032] | Non pubblico | **No** (con i dati che ho): SDK open source Apache [H3032] |
| **"AI-native services"** (servizio fatto da agenti, pagato a risultato) | Crosby: studio legale con "50+ licensed attorneys", contratti in ore [H3031] | BPO: "roughly two-thirds of BPO customers preferred paying for business outcomes" (HFS 2022) [H3034] | Sierra fattura "on outcomes" [H3047] | Chi oggi compra BPO; si paga a risultato | **Sì solo dove non servono licenze** (legale no). Vedi scheda A |

**Cosa la tabella dice in breve [deduzione]:** dove ci sono soldi veri e crescita misurata, i mercati più grandi sono
agenti vocali e agenti di codice. Sicurezza, identità, governance hanno domanda (lo provano le acquisizioni) ma il
valore è "meno rischio", che non si divide a percentuale. Osservabilità, migrazioni e pagamenti hanno prezzi che vanno
verso zero o standard dei giganti.

---

## 2. Schede dei candidati migliori per noi

### A. Ciclo di miglioramento degli agenti vocali, pagato sui minuti tolti agli operatori — **candidato forte (da testare)**

**Cosa vendiamo e a chi:** a un'azienda (o a un BPO) che ha già un agente vocale su Retell/Vapi/ElevenLabs, un
programma che ogni giorno trova le chiamate fallite, prepara la correzione (prompt, flusso), la prova su chiamate
simulate e la propone; si paga un pilot fisso e poi una percentuale dei minuti spostati dall'operatore all'agente.

**(1) Chi lo vende già e quanto bene.**
- Le piattaforme danno gli attrezzi, non il risultato. Retell ha test simulati, QA automatica, A/B, "Draft, then
  publish" [H3048] e dice di essere "product-first": "While much of our industry relies on large teams of
  forward-deployed engineers (FDEs), we've optimized our entire company to solve deployment complexities in the
  product itself" [H3033]. Chi fa il lavoro dopo il lancio è il cliente: "One named person on your side, with
  protected time to review calls, fix prompts and knowledge" [H3048].
- Strumenti di test vocale: Coval ("$28M Series A", ciclo simulazione-osservazione-revisione) [H3052]; Hamming
  (test, red team, monitoraggio; "50K+ voice agents tested") [H3051, H3055]; Cekura (test, benchmark) [H3053].
  Vendono lo strumento, non il risultato: nessuno dei tre parla di prezzo a risultato sulle pagine lette.
- Servizio gestito: agenzie e BPO partner di Retell ("Hire a certified Retell solution partner") [H3006]. Retell
  avverte del limite: "every fix waits in the vendor's queue" [H3048].
- Sierra fa tutto in casa e si fa pagare a risultato, ma per grandi marchi e senza prezzi pubblici [H3047].

**Perché Retell non lo fa (la domanda di Mirko).** Lo dice Retell stessa: ha scelto di non avere grandi squadre di
FDE e di lasciare il lavoro al cliente o ai partner [H3033, H3048]. Non è un mercato piccolo che ignorano: è lavoro
umano che non vogliono a bilancio [deduzione]. I soldi ci sono: 4.000 clienti e 100 milioni di chiamate al mese solo
su Retell [H3033].

**(2) I clienti se lo fanno in casa?** Sì, è la via che Retell consiglia (il "CX automation engineer") [H3048]. Ma
serve una persona dedicata con tempo protetto [H3048]; Gartner dice che solo il 24% dei responsabili vede ritorni
positivi [H3037]. [deduzione] Il "fatto in casa" esiste ma spesso non gira: è la carenza.

**(3) Chi paga e quanto.** Il responsabile del servizio clienti. Riferimento di valore: operatore USA $21,53/ora
(solo salario) [H3037]; minuto Retell "best value" $0,105 [H3006]. Calcolo (programma salvato, rifatto in awk):
risparmio lordo per minuto spostato = $0,3588 − $0,105 = **$0,2538**. Esempio illustrativo, NON un cliente: 100.000
minuti in più contenuti al mese = **$25.383/mese**, al 20% = **$5.077/mese**. Il salario esclude benefit e tempo morto,
quindi il valore vero per l'azienda è più alto [deduzione]; ma in Italia/Europa i costi e le regole sono diversi (non
verificato).

**(4) Difendibile contro "lo rifaccio con Claude e open source"?** In parte. Il pezzo tecnico (leggere trascrizioni,
proporre correzioni) un ingegnere lo rifà. Quello che non si copia subito [deduzione]: (a) la misura onesta del
risultato con un gruppo di controllo (minuti contenuti *e* problemi risolti, non solo chiamate chiuse), che è la base
del contratto a percentuale; (b) la libreria di errori e correzioni che cresce con ogni cliente; (c) il rischio
spostato su di noi (se non migliora, non pagano). Debolezza: Retell, Coval o Hamming potrebbero aggiungere la stessa
cosa; Hamming già trasforma "a production failure into a regression test" [H3051].

**Il modo diverso (stile Olix).** Coval/Hamming/Cekura vendono il termometro; Retell vende la piattaforma; i partner
vendono ore. Noi vendiamo il risultato misurato, con un programma al posto delle ore di un ingegnere: per questo
possiamo stare a percentuale dove un'agenzia no (il paradosso descritto in [H3034]: chi è pagato a ore perde ricavi se
diventa efficiente).

**Cosa andrebbe testato.** Su un agente vocale vero (o uno nostro su Retell con chiamate simulate): quante chiamate
fallite il programma corregge da solo senza peggiorare le altre; poi con un cliente pilota, contenimento e
risoluzione prima/dopo con una parte del traffico tenuta come controllo (Retell permette di dividere il traffico in
percentuale [H3048]). Non è validato: è solo ricerca.

### B. Verifica delle "risoluzioni" fatturate dagli agenti a risultato — **candidato debole**

**Cosa vendiamo e a chi:** alle aziende che pagano un agente AI per risoluzione, un controllo indipendente su quali
risoluzioni fatturate erano vere; pagato in percentuale di quanto si recupera.
- Fatti: Sierra fattura "on outcomes against agreed criteria", "the definition of an outcome is a commercial
  negotiation rather than a technical fact" [H3047, scritto da un concorrente di Sierra]. Decagon offre anche "per
  resolution", ma "the vast majority of its customers choose per-conversation pricing" [H3047].
- (1) Concorrenti: non ne ho trovati (ma non ho potuto cercare). (2) In casa: un analista può campionare. (3) Chi
  paga: finanza/acquisti; quanto si recupera: **non verificato** (nessun dato su errori di fatturazione). (4)
  Difendibile: debole, e il fornitore deve dare accesso ai dati delle conversazioni.
- **Perché debole:** il mercato a risoluzione sembra piccolo (Decagon: quasi tutti scelgono a conversazione) e non ho
  prove che ci sia sovrafatturazione. Da riguardare solo se emergono dati.

### C. Prova di conformità degli agenti vocali (AB 1609 in California, Art. 50 AI Act) — **candidato debole, utile come modulo di A**

**Cosa vendiamo e a chi:** un test che dimostra, con chiamate vere, che l'agente si dichiara AI, passa a un umano
entro le regole, e che il marchio digitale dell'audio sopravvive alla linea telefonica.
- Fatti: AB 1609 dal 1/1/2027 per aziende sopra "$500 million" di fatturato: passaggio a un umano "within 15
  minutes" o richiamata entro un giorno lavorativo; multe "$5,000" e "$10,000" a violazione [H3036]. Art. 50(2): audio
  marcato "in a machine-readable format" entro il "2 December 2026" per i sistemi già sul mercato; multe fino a "EUR
  15 million or 3%" [H3035]. Sulla linea telefonica: "No official text says whether a mark has to survive a phone
  network"; in uno studio il marchio di Meta "missed every message" con Opus 16 kbps e 2% di pacchetti persi [H3035].
- (1) Hamming e Coval testano già "Human handoff" e "Regulatory compliance" [H3055, H3052]; il test del marchio
  sulla linea telefonica non l'ho visto venduto da nessuno (ricerca limitata). (2) In casa: Retell spiega come farlo a
  mano ("Measure on a real call") [H3035]. (3) Paga la compliance; il valore è multa evitata, **non un risparmio da
  dividere**. (4) Poco difendibile.
- **Perché debole per noi:** non si vende a percentuale del risparmio. Ha senso come parte del prodotto A.

### D. Smaltire la coda di revisione del codice degli agenti — **candidato debole**

**Cosa vendiamo e a chi:** a un team che usa agenti di codice, un programma che prepara per ogni PR le prove (test
eseguiti, differenze di comportamento) in modo che l'umano approvi più in fretta; pagato su ore di revisione e giorni
di attesa risparmiati.
- La carenza è vera e misurata da terzi: +35,7% PR, +1,99 giorni al merge, solo chi conosce il codice può rivedere
  (82,8% delle revisioni) [H3017].
- (1) Molto affollato: CodeRabbit (anche "Auto-merge low-risk PRs", "Agentic QA of PR changes") [H3001], Greptile
  [H3002], Qodo [H3041], Bugbot di Cursor e Graphite [H3038]. Prezzo già sceso a ~$1-1,55 a revisione. (2) In casa:
  gli stessi agenti di codice si rivedono; CodeRabbit deve rispondere alla domanda "Why use CodeRabbit if our coding
  agent reviews its own code?" [H3001]. (3) Il valore (ore di ingegneri senior) è grande ma difficile da misurare in
  soldi per un contratto a percentuale. (4) Poco difendibile: è il cuore di quello che Claude Code fa già.
- **Perché debole:** concorrenti con molti soldi che fanno già la stessa cosa, prezzo che scende, misura del valore
  incerta. Non scartato: se si trova un modo di misurare "giorni di attesa tolti" in soldi, va riguardato.

### E. Ridurre i permessi accumulati dagli agenti ("ScaleOps dei permessi") — **candidato debole**

Keycard dice che gli agenti accumulano privilegi e i team non riescono a ridurli [H3024]; Okta lancia prodotti per
agenti [H3050]. Ma il risultato è meno rischio, non soldi misurabili: non entra nel modello a percentuale. Concorrenti
grandi (Okta) e la fiducia per la sicurezza è difficile per una persona sola [deduzione].

---

## 3. Cosa scarterei per noi, e perché (non "ucciso": fuori dal nostro modello di vendita)

- **Migrazioni di codice:** AWS fa un aggiornamento Java da 17.000 righe per $2,52 e regala .NET, Windows, mainframe,
  VMware [F019]. Prezzo a zero: niente percentuale possibile.
- **Pagamenti tra agenti:** protocolli gratuiti di Stripe, Google, Coinbase [H3010, H3020, H3028]; servono licenze.
- **Osservabilità/valutazione:** prezzi $0-249/mese e open source [H3003, H3004, H3043]; vicino al tema E.
- **Dati sintetici:** l'attore che conoscevo si è accorpato; SDK gratuito [H3032]. Dati troppo scarsi per dire di più.

## 4. Cosa non ho potuto verificare

- **Nessuna ricerca web**: limite finito prima di iniziare; niente `cerca.py` per regola del sistema. Le pagine sono
  scelte da me tra indirizzi noti: rischio di aver perso mercati e concorrenti (per esempio altri venditori di servizi
  gestiti per agenti vocali, o startup di "verifica delle risoluzioni").
- Quasi tutti i numeri di crescita sono **dei venditori** (Retell, CodeRabbit, Credo AI, Coval). I numeri di Sierra e
  Decagon vengono da una pagina di Retell, loro concorrente. Quelli su Cursor, Cognition, Wiz, ElevenLabs, Okta da
  Wikipedia (fonte secondaria).
- Non verificati per pagina bloccata: SentinelOne–Prompt Security (H3013), NVIDIA–Gretel (H3021), prezzi di Credo AI
  e Galileo.
- La data dell'acquisto di Langfuse da parte di ClickHouse non è scritta sulla pagina letta (H3014).
- Dimensione dei mercati di sicurezza AI, identità agenti, governance, dati sintetici: nessun dato indipendente letto.
- Scheda A: non so quanti clienti Retell/Vapi non riescono a migliorare l'agente dopo il lancio, né se pagherebbero a
  percentuale; il costo del lavoro in Europa e l'esempio da 100.000 minuti sono ipotesi, non dati.
- Scheda C: se il marchio audio sopravvive davvero alla rete telefonica non l'ho misurato (si può fare con un test).
