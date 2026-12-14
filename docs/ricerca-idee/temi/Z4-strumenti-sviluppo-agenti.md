# Z4 – Strumenti per chi sviluppa e fa girare agenti (giro Z, 14/12/2026)

Ricercatore: istanza di Claude, prefisso Z4. Regole: `istruzioni-giroZ.md`, `istruzioni-ricercatori.md`, memo
`docs/memos/copia-prodotto-angolo-14-12.md`. Esclusi: runner CI e risparmio RAM delle sandbox.

**Cosa vendiamo e a chi (una riga, per ogni numero di mercato):** uno strumento software per chi costruisce agenti
(gateway dei modelli, valutazione e osservabilità, review del codice, sandbox, test), venduto a team di sviluppo
che oggi pagano già uno di questi prodotti. Ogni numero fuori da questa riga non conta.

## Pagine

**Lette per intero (35 nuove):** Z4001, Z4002, Z4003, Z4004, Z4005, Z4006, Z4007, Z4008, Z4011, Z4012, Z4014,
Z4015, Z4016, Z4017, Z4018, Z4019, Z4021, Z4023, Z4024, Z4025, Z4027, Z4028, Z4029, Z4030, Z4038, Z4040, Z4042,
Z4046, Z4047, Z4048, Z4050, Z4051, Z4052 (pagina quasi tutta menu, l'articolo è chiuso), Z4054, Z4053 (il PDF estratto
parte da metà documento: letto tutto il testo estratto). In molte pagine il testo utile è poco e il resto è menu:
letti anche i menu.

**Lette solo in parte (non contate):** Z4026 (Google e ACN: letto il contenuto, r.1-25; il resto sono menu),
Z4044 (bozza AgID sul procurement di IA, 4.441 righe: letti indice e circa r.1-380; non usata per fatti chiave).

**Rilette, già salvate da altri:** E046 (LiteLLM), G2005 (E2B), G2022 (Daytona; righe di contenuto), H3001 (prezzi
CodeRabbit, r.660-716), H3041 (prezzi Qodo).

**Bloccate o vuote (17):** Z4009 (404), Z4010 (429), Z4013 (403), Z4020 (vuota), Z4022 (login), Z4031-Z4036
(GitHub non abilitato in questa sessione: PR-Agent, LiteLLM, Langfuse, E2B infra, Portkey gateway, Arize Phoenix),
Z4037 e Z4039 (PyPI, "Client Challenge"), Z4041 (403, Dynatrace compra Arize: **non verificato**), Z4043 (vuota),
Z4045 (403, SAP Agentic ABAP), Z4049 (ANSSI, Incapsula).

**Ricerche WebSearch usate:** 24 su 40. Una copia del README di PR-Agent su un mirror (jsDelivr) e un articolo dev.to (Z4055-Z4056) non sono stati scaricati: il permesso è stato negato dalla sessione. **Calcoli:** `calcoli/Z4_calcoli.py` → `Z4_calcoli.out`, rifatto in modo
indipendente in `calcoli/Z4_calcoli.awk` → `Z4_calcoli_awk.out` (stessi numeri).

## Risposta breve

**Nessuna coppia passa il filtro 1 in pieno.** In quest'area il codice si copia in settimane, e ci sono le prove:
un concorrente di OpenRouter dichiara 10 M$ di run-rate dopo circa 10 settimane [Z4005 r.118-121]; Daytona ha
buttato il suo prodotto e rifatto tutto in 75 giorni [G2022 r.57; `Z4_calcoli.out` §1]; Langfuse in casa è lo
stesso codice del cloud [Z4038 r.130]; per le sandbox si contano 126 fornitori [G2022 r.176] e AWS le dà senza
costi in più [G2022 r.135]. Le difese non-codice che esistono (contratti con i fornitori di modelli, canali dei
marketplace di Anthropic e OpenAI, qualifiche) o le ha già il prodotto da milioni, o le ottiene chiunque in tempi
simili a quelli del codice.

**Una coppia passa solo a metà:** strumenti per agenti (gateway e osservabilità) qualificati ACN per la PA
italiana. La difesa è una regola (i privati devono ottenere la qualifica ACN, con istruttoria di 60+15 giorni e
verifiche [Z4019 r.252-270]). Ma la qualifica l'hanno presa anche aziende USA (Zoom [Z4024 r.316]); la PA può
farselo in casa (in Francia lo Stato l'ha fatto: Albert API su SecNumCloud [Z4050 r.85-92]); e che la PA italiana
paghi per questo prodotto **non è provato**. Dettagli nella sezione 6.

---

## 1. OpenRouter (gateway dei modelli) – e LiteLLM, Portkey, Helicone

**1. Filtro 1.**
- *Cosa serve per copiarlo:* un proxy compatibile con l'API OpenAI, il conteggio dei costi, il failover. Sacra
  scrive: "the technical barriers to entry remain relatively low, as the core functionality involves API proxying
  and load balancing" [Z4004 r.158]; LiteLLM è open source e si installa in casa [Z4004 r.225]. Tempo: **settimane**
  [stima]. Prova: OrcaRouter dichiara di essere "on track to reach a $10 million annualized revenue run-rate this
  month, approximately 10 weeks after launch" [Z4005 r.118-120] (numero del venditore, non verificato); OpenRouter
  è stata venduta "roughly 40 months after launch" [Z4005 r.121]. Requesty dichiara "Over 1,200 European companies"
  [Z4017 r.31].
- *Difesa non-codice di OpenRouter:* (a) i contratti con i fornitori: Anthropic vieta di "resell the Services
  except as expressly approved by Anthropic" [Z4007 r.120]; (b) gli endpoint vanno "onboarded" uno per uno per
  regione [Z4016 r.167]; (c) i dati di traffico ("8.4 trillion tokens", Sacra la chiama effetto rete [Z4004
  r.141-145, r.158]). Ma (a) si ottiene o si aggira: OrcaRouter offre BYOK con lo 0% di commissione [Z4005
  r.150-153], Requesty passa Claude da AWS Bedrock nelle regioni UE [Z4017 r.29]; se abbiano un'approvazione
  diretta di Anthropic **non l'ho verificato**. (c) arriva solo dopo la scala (lezione del giro W).
- **Esito: non passa.**
- *Angoli cercati con difesa non-codice fin dall'inizio:*
  - **Residenza UE dei dati:** servito. OpenRouter ha `eu.openrouter.ai`, "self-serve on Business: no contract, no
    monthly minimum" [Z4015 r.18-19]; resta fuori (può stare negli USA) "Account data, Billing records, ... Security
    logs" [Z4016 r.199-208]; Claude non ha un'opzione UE ("Anthropic has no European inference geo") [Z4016 r.268].
    Requesty è in Francoforte con 77 modelli in regioni UE [Z4017 r.27-29]. Nota: Requesty (giugno 2026) scrive che
    OpenRouter "routes through US infrastructure" [Z4017 r.23]; la documentazione di OpenRouter dice il contrario:
    **fonti in contraddizione**, ho dato più peso alla documentazione del prodotto. Difesa non-codice: nessuna.
  - **PA italiana (qualifica ACN):** vedi sezione 6.

**2. Ricavi dimostrati.** OpenRouter: 160 M$ di ricavi annualizzati ad agosto 2026, **stima di Sacra** [Z4004 r.91];
"surpassed $50M" a maggio 2026 secondo Dealroom ("reportedly") [Z4006 r.25]; Stripe la compra per oltre 7 miliardi
"according to people familiar" [Z4004 r.99]. Commissione circa 5% [Z4004 r.132] → circa 3,2 G$ l'anno di token
passano dal router [deduzione, `Z4_calcoli.out` §2]. LiteLLM: ARR oltre 25 M$, dichiarato dall'azienda [E046 r.48].

**3. Angolo servito male.** Nessuno trovato con prove: UE servita (sopra), BYOK servito, self-hosted servito da
LiteLLM.

**4. Disponibilità a pagare.** Commissione del 5% su OpenRouter [Z4004 r.132], ma va verso zero: OrcaRouter 0% su
BYOK [Z4005 r.152].

**5. Motivo per essere scelti.** Nessuno che non sia il prezzo.

**6. Cosa lo chiude.** I cloud che mettono il routing nel loro gateway [E046 r.65; Z4004 r.160]; Langfuse lancia
anche lui un "AI Gateway" [Z4038 r.6, r.104].

## 2. CodeRabbit (review del codice con AI) – e Graphite, Greptile, Qodo

**1. Filtro 1.**
- *Cosa serve per copiarlo:* un'app per GitHub/GitLab che manda il diff e il contesto a un modello e scrive i
  commenti. Tempo: **settimane per una versione base** [stima]. Prove che il mercato si riempie in fretta: Graphite
  comprata da Cursor [Z4029 r.75-76; Z4030 r.49]; Greptile e Qodo vendono la stessa cosa (Qodo "About $1.55" a
  revisione [H3041 r.221]); Anthropic ha un suo prodotto "Code Review" nel menu [Z4008 r.42]. E c'è un clone gratis
  già pronto: PR-Agent, "the open-source AI code review tool originally created at Qodo", "fully self-hostable",
  ora con licenza "Apache 2.0" e passato a un'organizzazione della comunità [Z4054 r.89-109].
- *Difesa non-codice di CodeRabbit:* il canale dei marketplace dei fornitori di modelli: "In May, CodeRabbit became
  available on Anthropic's Claude Marketplace, and in September we joined the OpenAI Marketplace as an anchor
  partner; both let customers apply existing spend commitments" [Z4002 r.61-65; Z4011 r.161-164]. Entrare è a
  invito: "if you're a fit, our team will follow up" [Z4008 r.126], "limited preview" [Z4011 r.297]. È un contratto
  vero, ma ce l'ha l'incumbent, non un nuovo arrivato. Più un addendum DORA già pronto per le banche UE [Z4023
  r.25].
- **Esito: non passa.**
- *Angoli cercati:*
  - **Installazione in casa sotto i 500 sviluppatori.** CodeRabbit self-hosted "is available for CodeRabbit
    Enterprise customers with 500 or more user seats" [Z4021 r.25]. A listino annuale 24-72 $ al mese per posto
    [H3001 r.679], il minimo è 144.000-432.000 $ l'anno [`Z4_calcoli.out` §3; il prezzo Enterprise vero è a
    contratto]. L'angolo è servito male da CodeRabbit, **ma la difesa è solo codice** (un container in casa), e
    PR-Agent lo dà già gratis, self-hostable, Apache 2.0 [Z4054 r.94-101]. Non passa.
  - **Software safety-critical (ISO 26262, IEC 62304, DO-178C).** Qui la regola esiste: "ISO 26262, IEC 61508, and
    other standards require that every tool involved in safety-relevant verification be fully qualified. Current
    generative AI models cannot meet this bar" [Z4027 r.194]. Quindi la qualifica non è ottenibile da un tool AI:
    gli incumbent tengono il motore deterministico qualificato (TÜV SÜD per IAR [Z4028 r.186]) e mettono l'AI solo
    come aiuto, che "do not fall within the scope of tool qualification" [Z4027 r.280-281]. Disponibilità a pagare
    alta ("Verification and validation already consume 40% or more of R&D spend" [Z4028 r.164], dichiarato dal
    venditore), ma la difesa è dell'incumbent, non nostra. Non passa.
  - **ABAP/SAP.** SAP ha un add-on "Agentic ABAP with SAP for Developers" (pagina bloccata, Z4045: **non
    verificato** cosa fa). Difesa non trovata. Non passa.
  - **Banche UE (DORA):** già servito, CodeRabbit ha l'addendum DORA [Z4023 r.25] e clienti bancari (Questrade)
    [Z4002 r.48].

**2. Ricavi dimostrati.** Oltre 100 M$ di ARR, oltre 20.000 clienti, oltre 3 milioni di PR a settimana, comunicato
dell'azienda del 12/11/2026 [Z4001 r.19-28]; da 10 a 100 M$ "in just over a year" [Z4002 r.34]. Graphite: pagata
"way over" 290 M$ (Axios, citato da TechCrunch) [Z4029 r.76]; ricavi non pubblici, "revenue grew 20X in 2024"
[Z4030 r.75-76].

**3-5.** Nessun angolo con difesa non-codice (sopra). Ordine di grandezza dei prezzi: 1 $ a revisione [H3001
r.665]; ARR medio indicativo 5.000 $ per cliente e 0,64 $ per PR [`Z4_calcoli.out` §2].

**6. Cosa lo chiude.** Gli autori degli agenti fanno la review da soli (Anthropic Code Review [Z4008 r.42]; Cursor
con Graphite [Z4030 r.55-59]).

## 3. Valutazione e osservabilità – LangSmith, Braintrust, Langfuse, Arize (Galileo, W&B Weave non studiati)

**1. Filtro 1.** Langfuse è open source e "OSS and Enterprise use the same codebase as Langfuse Cloud", immagini
Docker scaricate "38M+" volte [Z4038 r.37, r.130-138]. Copiare = installare Langfuse: **giorni** [stima]. La difesa
di Braintrust è un database suo (Brainstore) e il rapporto con i clienti [Z4003 r.71-72]: codice e persone, non
regole. **Non passa.**
- *Angoli cercati:* installazione in casa per banche e PA → Langfuse gratis, "Internet access is optional"
  [Z4038 r.124-125]; PA francese → lo Stato si è fatto in casa anche il "LLM-as-a-judge" [Z4050 r.96]. Nessuna
  difesa non-codice.

**2. Ricavi dimostrati.** LangSmith 12-16 M$ di ARR, **stima** di TechCrunch del 2025; LangChain valutata 1,25 G$
(ott. 2025) e 3 G$ (nov. 2026) [Z4012 r.50, r.95]; multiplo 78-104 volte [`Z4_calcoli.out` §2]. Braintrust: 80 M$
raccolti a 800 M$ di valutazione, **ricavi non pubblici** [Z4003 r.63]. Arize: acquisto da Dynatrace **non
verificato** (Z4041 bloccata). Questo prodotto non supera bene nemmeno il punto 2 ("fa milioni"): solo stime.

**3-6.** Non fatti: cade al filtro 1 e i ricavi sono solo stime.

## 4. Sandbox – E2B, Daytona, Modal, Runloop (escluso il risparmio RAM)

**1. Filtro 1.** Daytona ha buttato il prodotto il 1/2/2025 e rilanciato il 17/4/2025: 75 giorni [G2022 r.57;
`Z4_calcoli.out` §1]. E2B è "open-source, self-hostable" [G2022 r.135]. "126 providers counted by
agentsandboxes.org" [G2022 r.133, r.176]; AWS Nitro Sandboxes "at no extra charge" [G2022 r.135]; "Runloop winding
down, Deno Sandbox closed" [G2022 r.134]. La difesa che Daytona chiama non copiabile in fretta è essere nelle liste
"bring-your-own-sandbox" di OpenAI, Anthropic, Cursor [G2022 r.114]: arriva dopo la scala. Le macchine sono server
noleggiati o comprati (come Blacksmith nel giro W). **Non passa.**

**2. Ricavi.** E2B circa 120 M$ di ARR (ottobre, dichiarato) [G2005 r.34]; Daytona 100 M$ di run-rate, "explicitly a
projection" [G2022 r.25, r.30]; Modal sandbox circa 300 M$ [G2022 r.128].

## 5. Test – QA Wolf, Momentic

**1. Filtro 1.** QA Wolf scrive test Playwright e Appium con AI e persone che li controllano, con garanzia dell'80%
di copertura [Z4014 r.87-90, r.101]. Il codice (Playwright) è open source [Z4014 r.169]; la parte non-codice sono le
persone del servizio, che non sono nella lista delle difese di Mirko. Momentic: concorrente dichiarato "the
foundation models themselves" [Z4042 r.85-89]. **Non passa.**
- *Angolo cercato:* settori regolati (finanza, sanità), che Sacra indica come espansione [Z4014 r.154-156]: nessuna
  regola trovata che dia una difesa a chi fa i test.

**2. Ricavi.** QA Wolf: **non pubblici** (57 M$ raccolti [Z4014 r.78]). Momentic: "coy about revenue" [Z4042 r.83].
Cadono anche al punto 2.

## 6. La coppia a metà: gateway e osservabilità qualificati ACN per la PA italiana

**Cosa vendiamo e a chi:** un gateway dei modelli con tracce e costi (come OpenRouter + Langfuse), qualificato ACN,
per enti pubblici italiani e società in house che usano modelli via API.

**1. Filtro 1.**
- *Cosa serve per copiarlo:* il codice (settimane, come sopra) **più** la qualifica ACN. Per un privato non basta
  l'autodichiarazione: "i soggetti privati non dovranno semplicemente adeguarsi ai requisiti ... ma ottenere una
  qualificazione" [Z4019 r.252-253]; ACN verifica "entro sessanta giorni", con richieste di documenti e verifiche
  di sicurezza anche con accesso all'infrastruttura, poi decide "entro quindici giorni" [Z4019 r.263-270]. Totale
  75 giorni dopo la domanda, più la preparazione, che **non ho misurato** [`Z4_calcoli.out` §4].
- *Perché passa solo a metà:*
  - la qualifica non è esclusiva: Zoom (USA) l'ha avuta da AgID/ACN il 12/12/2022 [Z4024 r.316]; il portale
    ACN accetta fornitori fuori dall'UE [Z4025 r.31-35]. OpenRouter o CodeRabbit potrebbero chiederla. Se ce l'hanno
    già **non l'ho verificato**: il catalogo ACN è dietro un'app che non ho potuto leggere [Z4025];
  - 75 giorni di istruttoria sono dello stesso ordine del tempo di copia del codice (circa 70 giorni per OrcaRouter)
    [`Z4_calcoli.out` §4]: la difesa ritarda un copiatore, non lo ferma;
  - che la PA **debba** usare solo servizi qualificati l'ho letto solo in modo indiretto ("il provider sarà elencato
    tra i soggetti tra cui le PA potranno scegliere" [Z4019 r.179-180]); il testo del Regolamento era bloccato
    (Z4020).

**2. Ricavi del prodotto copiato.** Quelli di OpenRouter e LiteLLM (sezione 1).

**3. Angolo servito male, con prove:** OpenRouter tiene "Account data, Billing records, ... Security logs" possibilmente
negli USA [Z4016 r.199-208] e Claude non ha regione UE [Z4016 r.268]. Che OpenRouter non sia qualificato ACN **non è
verificato**.

**4. Disponibilità a pagare.** Una PA compra già software di osservabilità e piattaforme: ISTAT nel 1° semestre 2026
ha comprato Dynatrace OneAgent per 924.490,88 € e Red Hat per 1.647.754,26 € (IVA esclusa), tramite strumenti
Consip (SDAPA, Convenzioni) e rivenditori italiani [Z4048 voci 12 e 16; `Z4_calcoli.out` §5]; e 50 licenze M365
Copilot nel 2024 [Z4047] (importo non leggibile nella pagina). È **un ente solo**: nessuna prova che la PA paghi per
un gateway di modelli.

**5. Motivo per essere scelti (non il prezzo):** comprabile dalla PA (qualificato, sul canale Consip/MePA, dati e
registri tutti in Italia/UE), invece di un servizio USA con registri negli USA. Perché OpenRouter non lo fa: la sua
UE copre solo prompt e risposte [Z4016 r.199-208]; che non voglia o non possa qualificarsi **non è provato**.

**6. Cosa lo chiude:**
- lo Stato se lo fa da solo. In Francia la DINUM ha fatto Albert API, "un point d'entrée unique" ai modelli su
  infrastruttura SecNumCloud, con strumenti per il codice e LLM-as-a-judge [Z4050 r.85-96]; la squadra però "croule
  sous les demandes" e gli enti locali aspettano [Z4051 r.235, r.256]. In Italia un equivalente **non l'ho trovato**;
  la Provincia di Trento si costruisce una piattaforma AI con fondi PNRR e "riuso" [Z4053], che è il segnale opposto
  (la PA costruisce, non compra);
- un incumbent (OpenRouter, Requesty, un provider italiano) prende la qualifica;
- la qualifica costa preparazione e audit: con un fondatore solo e niente esperti pagati è il rischio pratico più
  grande [deduzione].

## Cosa non ho potuto verificare

- Se OpenRouter, CodeRabbit, Langfuse o Requesty sono già nel catalogo ACN (catalogo non leggibile, Z4025).
- Il testo del Regolamento ACN del 27/6/2024 (Z4020 vuota) e quindi se la PA è obbligata a usare solo servizi
  qualificati per questi strumenti.
- Se OrcaRouter e Requesty rivendono modelli Anthropic con un'approvazione diretta (clausola D.4 [Z4007 r.120]).
- I repository GitHub di LiteLLM, Portkey, E2B, Phoenix (GitHub non abilitato in questa sessione; PR-Agent verificato da Z4054).
- I ricavi veri di Braintrust, QA Wolf, Momentic, Graphite, Arize; l'acquisto di Arize da parte di Dynatrace.
- I numeri dei venditori: OrcaRouter 10 M$ in 10 settimane, Requesty 1.200 aziende UE, Daytona 100 M$ (proiezione),
  OpenRouter 160 M$ (stima Sacra).
- Galileo e W&B Weave: non studiati in questo giro (pagina prezzi Galileo già bloccata in H3042).
- Se esiste in Italia una piattaforma pubblica di modelli come Albert in Francia.

## Classifica delle coppie che passano il filtro 1

1. **Nessuna passa in pieno.** Motivo: in tutte e cinque le famiglie il prodotto si rifà con codice in settimane, e
   ci sono le prove (OrcaRouter 10 settimane, Daytona 75 giorni, Langfuse stesso codice del cloud, 126 fornitori di
   sandbox). Le difese non-codice trovate (approvazione dei fornitori di modelli, marketplace di Anthropic e OpenAI
   a invito, addendum DORA, qualifica TÜV) sono già dell'incumbent o non sono ottenibili da un tool AI.
2. **A metà, debole: gateway e osservabilità qualificati ACN per la PA italiana.** La difesa è una regola presente
   dal primo giorno (qualifica obbligatoria per i privati, 75 giorni di istruttoria più la preparazione), ma non è
   esclusiva (Zoom l'ha presa), dura quanto copiare il codice, e la disponibilità a pagare della PA per questo
   prodotto non è provata (solo spese ISTAT su prodotti vicini). Prima di andare avanti servirebbe leggere il
   catalogo ACN e il Regolamento (verifica gratuita, serve il sì di Mirko).
