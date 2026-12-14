# Z7 – Gateway dei modelli, instradamento e costi dei token per agenti (giro Z, secondo passaggio, 14/12/2026)

Ricercatore: istanza di Claude, prefisso Z7. Regole: `istruzioni-giroZ-nuovo-filtro.md` (nuovo filtro di Mirko),
`istruzioni-ricercatori.md`. Schede lette prima: `Z4-strumenti-sviluppo-agenti.md` (parte gateway), `E-spesa-llm.md`,
`registro.md`, memo `strumenti-agenti-copia-14-12.md`.

**Cosa vendiamo e a chi (una riga, vale per ogni numero di mercato):** un gateway dei modelli (un solo punto di
accesso a molti modelli, con instradamento, cambio automatico di fornitore, limiti di spesa, registri), venduto ad
aziende ed enti che usano modelli AI e agenti via API. Ogni numero fuori da questa riga non conta (per esempio: i
ricavi dei modelli stessi, la spesa in GPU).

## Pagine

**Lette per intero (36 nuove):** Z7002, Z7003, Z7004, Z7006, Z7009, Z7010, Z7011, Z7012, Z7013, Z7014, Z7015, Z7016,
Z7017, Z7018, Z7019, Z7020, Z7021, Z7022, Z7023, Z7024, Z7025, Z7026, Z7027, Z7028, Z7031, Z7032, Z7039, Z7040,
Z7042, Z7044, Z7047, Z7048, Z7049, Z7050, Z7052, Z7053.
Note sulla lettura: in molte pagine la maggior parte delle righe sono menu (TrueFoundry Z7006/Z7019 r.1-200, InfoQ
Z7009/Z7040, Red Hat Z7042, Swfte Z7049): letti anche i menu. In Z7026, Z7028, Z7042, Z7049 le righe di una o due
parole (menu, bottoni) le ho scorse a blocchi; il testo degli articoli l'ho letto riga per riga. In Z7048 la parte
finale (r.465-1303) ha le risposte alle domande spezzate una parola per riga: l'ho ricomposta e letta tutta.

**Usata con un programma, non letta riga per riga:** Z7033 (elenco delle versioni di LiteLLM su PyPI, in JSON:
estratte nome e data di ogni versione in `calcoli/Z7_dati_rilasci_litellm.txt`).

**Scaricata e non letta (non usata):** Z7051 (rapporto AFM olandese sulla dipendenza digitale del settore
finanziario, 1.204 righe).

**Rilette, già salvate da altri (righe usate rilette):** E046 (LiteLLM, intera), Z4004 (OpenRouter, Sacra, intera),
Z4005 (OrcaRouter, r.100-160).

**Bloccate o vuote (16):** Z7001 (404, blog Portkey sul costo di un gateway), Z7005 (403, annuncio Palo Alto),
Z7007 e Z7008 (403, BusinessWire TrueFoundry), Z7029 (404, Gravitee su Gartner), Z7030 (403, Gartner), Z7034 (406,
blog Uber: letto il riassunto InfoQ Z7040), Z7035, Z7036, Z7041 (403, Red Hat: letto il blog Z7042), Z7037 (404,
Portkey Series A: letto Z7039), Z7038 (403, Portkey open source), Z7043 (403, GitHub), Z7045 (403, Dealroom
Langdock), Z7046 (nessuna risposta, html.it su Regolo), Z7054 (404, dev.to).

**Totale: 36 lette per intero + 3 rilette.** Ricerche WebSearch usate: 21 su 40.
**Calcoli:** `calcoli/Z7_calcoli.py` → `Z7_calcoli.out`; rifatti in modo indipendente in `calcoli/Z7_calcoli.awk` →
`Z7_calcoli_awk.out` (stessi numeri). Dati: `Z7_dati_rilasci_litellm.txt`, `Z7_dati_dicembre_litellm.txt`.

## Risposta breve

- **Il prodotto da copiare (gateway) passa i punti 1, 2 e 3 del nuovo filtro.** Ci sono soldi (LiteLLM oltre 25 M$
  di ARR dichiarato dall'azienda; OpenRouter 160 M$ stimati da Sacra; Portkey comprata da Palo Alto); i leader ci
  hanno messo 34-41 mesi e non hanno finito (LiteLLM pubblica 5,6 versioni a settimana nel 2026); e tenerselo in casa
  costa e si rompe (un'azienda ha tolto 11.005 righe: "maintaining it was becoming a full-time job"; LiteLLM stesso è
  stato infettato il 24/3/2026; i fornitori ritirano i modelli con 2 settimane-6 mesi di preavviso).
- **Il punto 4 (angolo servito male) lo passa a stento una sola coppia:** gateway con **"prova di uscita" DORA per
  banche e assicurazioni UE** (dimostrare al supervisore che, se un modello viene ritirato o peggiora, il modello di
  riserva fa lo stesso lavoro). Dentro ho trovato solo Swfte (piattaforma, ricavi non trovati) e Particula (società di
  consulenza). I gateway grandi danno il cambio di fornitore, ma "a failover drill is not an exit test" [Z7048
  r.421-424]. **Che le banche paghino per questo non è provato.**
- **Gli altri angoli proposti sono già pieni, con nomi e numeri:** residenza dei dati in UE (13 nomi, tra cui
  Langdock con 67 M$ di ARR stimati, Cortecs con 1.000+ clienti e fatture in euro, nexos.ai con 30 M raccolti);
  installazione nei server del cliente (8 nomi, Red Hat la regala dentro OpenShift AI); costi per reparto (8 nomi,
  Eden AI vende già "budget per reparto" alla PA); PA italiana (Regolo di Seeweb, Eden AI in italiano, e la
  qualifica ACN si può prendere anche dopo la gara [Z7050 r.86]).

---

## A. Il prodotto da copiare: il gateway dei modelli (LiteLLM, OpenRouter, Portkey, Kong, TrueFoundry)

### Punto 1 – Il mercato paga (ricavi dimostrati)

| Chi | Soldi | Tipo di dato |
|---|---|---|
| LiteLLM | ARR oltre 25 M$, 6 volte l'anno prima; 24,7 M$ raccolti; clienti nominati Okta, NASA, NVIDIA, AT&T, Pfizer [E046 r.47-57] | dichiarato dall'azienda (via Axios) |
| OpenRouter | 160 M$ di ricavi annualizzati ad agosto 2026 [Z4004 r.91]; 5% sulla spesa [r.132] → circa 3,2 G$ l'anno di token passano dal router [`Z7_calcoli.out` §5]; Stripe la compra per oltre 7 G$ "according to people familiar" [Z4004 r.99] | stima di Sacra; prezzo non confermato |
| Portkey | comprata da Palo Alto Networks, chiusa il 29/5/2026 [Z7004 r.22-31], prezzo non letto (Z7005 bloccata); 24.000+ organizzazioni, 500.000 $ al giorno di spesa AI gestita [Z7039 r.43] → 182,5 M$ l'anno [`Z7_calcoli.out` §5] | dichiarato dal venditore |
| Kong (AI Gateway) | valutata 2 G$ nel 2024 [Z7020 r.77]; ricavo medio per cliente circa 167 k$ dal traguardo ARR 2023, conversione 2-3% dei 37.000 utenti open source [Z7020 r.129-131]; per l'AI Gateway 100 $ al mese per ogni modello oltre i 5 inclusi [r.124] | analisi Sacra; i ricavi della sola parte AI non sono pubblici |
| TrueFoundry | "Net new revenue doubled — or more — quarter over quarter" nel 2025, clienti Fortune 500 [Z7006 r.254-257] | venditore, senza cifre |
| Langdock (vicino: spazio di lavoro AI con gateway) | ARR 67 M$ a fine ottobre 2026, da 15,81 M$ a fine 2025 [Z7044 r.84], ×4,2 [`Z7_calcoli.out` §5] | stima di Sacra |
| nexos.ai | 30 milioni di Serie A sei mesi dopo il lancio [Z7011 r.87-97; Z7012 r.75-79] (tech.eu scrive €30M, l'azienda $30M: fonti in contraddizione sulla valuta) | ricavi non trovati |

Esito punto 1: **passa** (un dato dichiarato dall'azienda, LiteLLM, più stime e un acquisto).

### Punto 2 – Il prodotto vero richiede mesi o anni

- **LiteLLM:** primo rilascio su PyPI il 27/7/2023, oggi v1.113.4: **40,6 mesi** [`Z7_calcoli.out` §1]. E non è
  "finito": "LiteLLM releases a new stable minor line approximately each week" [Z7032 r.58]; nel 2026 **279 versioni,
  5,6 a settimana**; dal 1° al 13 dicembre 2026 **25 versioni** [`Z7_calcoli.out` §2; Z7031 r.75-380]. Le note di
  dicembre sono quasi tutte correzioni legate ai fornitori (Bedrock, Vertex, Claude 5, Fireworks) e regressioni:
  "broken since v1.112.0" [Z7031 r.272], "broken since v1.111.0" [r.275], "a regression since v1.80.10" [r.325].
  (Il conteggio 2024, 28 versioni, è anomalo: probabilmente molte versioni 2024 non hanno il pacchetto sorgente su
  PyPI; **non l'ho verificato** e non lo uso.)
- **Portkey:** seed ad agosto 2023 [Z7039 r.40], venduta il 29/5/2026: **33,9 mesi** [`Z7_calcoli.out` §1].
- **OpenRouter:** venduta "roughly 40 months after launch" [Z4005 r.121].
- **Kong AI Gateway:** lanciato a febbraio 2024, "has gone through 14+ major releases since" [Z7020 r.175]: 34 mesi.
- **TrueFoundry (venditore, ma è l'ammissione più chiara):** "Gateways were initially assumed to be thin,
  undifferentiated proxy layers ... best built in-house. Reality proved otherwise", perché il gateway deve gestire
  "constantly changing model APIs" [Z7006 r.270-271]; poi si è allargato a MCP e agenti [r.274-277].
- **Cosa manca ai cloni gratuiti rispetto al pagato:** in LiteLLM la versione a pagamento aggiunge SSO e SCIM, registri
  di audit, amministratori per squadra, gestori di segreti, SLA 24/7 [Z7017 r.47-58; Z7018 r.57-68]. È una licenza
  sullo stesso codice [Z7018 r.57]: il valore pagato è supporto, conformità e manutenzione, non codice segreto.
- **Contro (va detto):** la versione base si fa in fretta. OrcaRouter dichiara 10 M$ di run-rate 10 settimane dopo il
  lancio [Z4005 r.118-120, numero del venditore]; un utente dice di aver installato il gateway open source "around ten
  minutes" [Z7024 r.359]. Con il nuovo filtro questo non conta: conta il prodotto vero.

Esito punto 2: **passa.**

### Punto 3 – Il cliente non se lo fa in casa (la manutenzione è una difesa)

Prove a favore:
- **Aziende che l'avevano fatto in casa e sono passate a un prodotto:** un team ha tolto **11.005 righe** passando al
  gateway Portkey: "The code worked, but maintaining it was becoming a full-time job" [Z7002 r.459, r.1108]
  (attenzione: è passato al gateway open source gratuito, non a un prodotto pagato). Un altro team aveva **11.247
  righe** di middleware: "Every model deprecation became a sprint"; aggiungere un modello richiedeva 2 giorni, dopo il
  passaggio meno di un'ora [Z7053 r.40-44, r.149-153] (articolo che loda un prodotto, Bifrost: forse promozionale).
- **Writer** (azienda AI con centinaia di clienti) ha dovuto rifare il suo gateway interno: il vecchio sistema
  richiedeva codice a mano per ogni fornitore, "The integration for Bedrock, for instance, took much longer than we
  anticipated" [Z7003 r.41], "our development velocity needs to be measured in hours and minutes, not days and weeks"
  [r.58].
- **Costo dichiarato di tenerselo in casa:** 0,25-0,5 persone a tempo pieno, 62.500-125.000 $ l'anno, più 2-4
  settimane di installazione [Z7019 r.239-240, r.454; `Z7_calcoli.out` §3]. È un numero di TrueFoundry, concorrente di
  LiteLLM: va preso come stima di parte. Con questi numeri la licenza è solo il 21-23% del costo totale.
- **Il mondo esterno cambia senza chiedere:** i fornitori ritirano i modelli con un preavviso minimo da **2 settimane**
  (OpenAI, modelli in anteprima) a **6 mesi**; Anthropic 60 giorni; Bedrock e Google anche 45 giorni [Z7048
  r.351-364; `Z7_calcoli.out` §4].
- **Incidente:** il 24/3/2026 le versioni 1.82.7 e 1.82.8 di LiteLLM su PyPI contenevano un programma che rubava
  chiavi cloud, segreti Kubernetes e file `.env` [Z7010 r.70-77, r.102]; LiteLLM è scaricato 3,4 milioni di volte al
  giorno [Z7010 r.71]; circa 500.000 furti di dati secondo le fonti di BleepingComputer, **non confermati** [r.89-92];
  l'attacco è passato dalla pipeline di pubblicazione via una falla di Trivy [Z7009 r.239-242]. Sacra lo legge come
  un'occasione per i prodotti gestiti [Z7020 r.163-167].

Prove contro (le grandi aziende se lo fanno):
- **Uber** ha il suo GenAI Gateway in Go, per oltre 60 casi d'uso [Z7040 r.199-212].
- **CSE** (outsourcer informatico di banche italiane) costruisce una sua "AI Platform" con un "LLM Proxy" e governance
  dei consumi [Z7021 r.38-48].
- I gateway base sono **gratis**: LiteLLM open source [Z7017 r.28-41], Portkey ha reso gratis il suo gateway
  [Z7039 r.44], Cloudflare "offered for free" [Z7052 r.21], Red Hat lo include in OpenShift AI "at no additional cost"
  [Z7042 r.258].

Esito punto 3: **passa per le aziende medie** (la manutenzione pesa e ci sono passaggi documentati), **non per le
grandissime** (Uber, CSE se lo fanno). La difesa contro "lo rifaccio con Claude" è la manutenzione continua (25
versioni in 13 giorni del leader), non il codice.

---

## B. Gli angoli serviti male, con chi c'è dentro

### B1. Aziende europee con dati che non devono uscire dall'UE (residenza dei dati, "sovranità")

**Punto 4 – chi c'è già (13 nomi [`Z7_calcoli.out` §6]):**
- **Opper** (Stoccolma): 700+ modelli, inferenza UE "end to end", 3% sui crediti [Z7014 r.84-112].
- **Cortecs** (Vienna): "Trusted by +1,000 clients" [Z7013 r.38], solo fornitori UE (17 attivi) [r.117-139], budget per
  squadra e utente **in euro** [r.140-166], si fa responsabile del trattamento unico GDPR [r.273-274], 5% di
  commissione, "billing is native EUR", team piccolo "apparently bootstrapped" [Z7014 r.113-126].
- **Requesty** (UK, endpoint a Francoforte), 5% [Z7014 r.127-138]. **Orq.ai** (Amsterdam), 5 M€ di seed, 35 € a posto
  [Z7014 r.139-150]. **Eden AI** (Lione), 5,5% [Z7014 r.151-160]. **EUrouter** [Z7015 r.121-125].
- **nexos.ai** (Vilnius, dei fondatori di Nord Security): gateway più spazio di lavoro, 200+ modelli, opzione
  "EU data residency", 30 milioni raccolti [Z7011 r.87-110; Z7012 r.35].
- **Langdock** (Berlino): nata come spazio di lavoro AI conforme al GDPR per le aziende europee, 40+ modelli, ARR 67 M$
  stimato [Z7044 r.84, r.94-104].
- **Regolo/Brick** (Seeweb, italiana): data center in Italia, Francia, Germania, "Transparent European invoicing in
  Euro", instradamento con Brick [Z7047 r.88, r.94-96, r.145-149].
- **Swfte** (piattaforma "sovrana") [Z7049 r.933].
- Globali con opzione UE: OpenRouter (UE solo su Business/Enterprise), Helicone (regione UE), Kong (piano di
  controllo UE) [Z7014 r.164; Z7015 r.156-163].

**Esito: non passa.** L'angolo non è servito male: è il più affollato. Tutti chiedono più o meno lo stesso prezzo
(3-5,5%), quindi non c'è nemmeno spazio sul prezzo.

### B2. Installazione nei server del cliente (banche, PA, dati che non escono dall'azienda)

**Chi c'è già (8 nomi):** LiteLLM Enterprise "Self-hosted · air-gap available" [Z7017 r.58, r.104-108];
TrueFoundry "SaaS, on-prem, or in air-gapped environments" [Z7006 r.282]; Kong ibrido o tutto in casa, e Sacra scrive
che in Europa AI Act e GDPR creano domanda proprio per questo [Z7020 r.90-94, r.201-203]; **Red Hat OpenShift AI 3.4**
include il gateway (limiti di token, chiavi, "showback" per squadra) senza costi in più [Z7042 r.240-258]; BKN301
(banche italiane) vende un "Orchestrator" con API gateway e modello proprio "Disponibile anche on-premises"
[Z7022 r.31-36]; CSE se lo costruisce [Z7021 r.40-43]; Opper e Orq.ai su richiesta [Z7014 r.112; Z7015 r.234].

**Esito: non passa.** Red Hat lo regala a chi ha già OpenShift (molto diffuso nelle banche: **non l'ho verificato con
numeri italiani**), LiteLLM lo dà in licenza.

### B3. Contabilità dei costi per reparto, riaddebito interno, fatture in euro

**Chi c'è già (8 nomi):** LiteLLM: budget per progetto, tag, team, report di spesa, esportazione FOCUS [Z7018
r.139-153; Z7031 r.373]; Cortecs in euro [Z7013 r.140-166]; Eden AI vende alla PA "Budgets pro Abteilung" e alle
agenzie "Budgets ... pro Kunde" [Z7015 r.40-43]; Kong con OpenMeter genera "internal chargebacks" [Z7020 r.180-182];
Red Hat "showback" [Z7042 r.242]; TrueFoundry limiti rigidi per squadra [Z7019 r.353-354]; Bifrost [Z7053 r.88]; Writer
lo fa per sé [Z7003 r.86: "aggregated by the org, team, user, or model"].
Un capitolato di gara gratuito per gateway in italiano chiede già budget per reparto, fattura con la partita IVA e
report per il riaddebito [Z7025 r.49-51]: è una richiesta standard, quindi tutti la soddisfano.

**Esito: non passa.** È una funzione di tutti i gateway, non un angolo.

### B4. PA italiana (qualifica ACN) – la coppia "a metà" del primo passaggio

Novità rispetto a Z4:
- **La qualifica ACN pesa meno del previsto:** "l'iscrizione al Catalogo ... (ACN) deve essere interpretata come un
  requisito di esecuzione e non di qualificazione, potendo essere acquisita dall'operatore economico in una fase
  successiva all'aggiudicazione" (salvo bando contrario) [Z7050 r.86]. Quindi non ferma nemmeno chi arriva dopo.
- **Come compra la PA:** nei casi raccolti da Consip, il 53% passa da strumenti Consip [Z7027 r.72]; le nuove
  iniziative "punteranno su servizi professionali specializzati" per componenti come "modelli linguistici, strumenti di
  orchestrazione" [Z7027 r.292-295]: la PA compra progetti, non abbonamenti a un gateway.
- **Chi c'è già:** Eden AI scrive guide in italiano per acquisti pubblici di LLM (università) e un DPA unico
  [Z7026 r.111, r.484]; Regolo/Seeweb italiana [Z7047 r.149]; il PSN (giro precedente, Z5001).

**Esito: non passa** (più debole di quanto scritto in Z4: la barriera ACN si può superare dopo la gara).

### B5. Banche e assicurazioni UE: la "prova di uscita" DORA sui modelli (la coppia migliore trovata)

**Cosa vendiamo e a chi (una riga):** un gateway con, sopra, la prova continua che il modello di riserva fa lo stesso
lavoro (rigioca richieste reali sul modello alternativo e le valuta, a ogni annuncio di ritiro), e il fascicolo per il
supervisore; per banche, assicurazioni e SIM dell'UE che usano modelli AI in funzioni critiche.

- **La regola:** DORA si applica dal 17/1/2025; l'art. 28(8) chiede strategie di uscita per ogni servizio ICT che
  sostiene funzioni critiche, con piani "comprehensive, documented and ... sufficiently tested and reviewed
  periodically" [Z7048 r.266-267]; l'RTS 2024/1773 art. 10 chiede un piano per ogni contratto e tre scenari
  [r.274]; il registro (modello B_07.01) chiede se il fornitore è sostituibile e se esiste un piano [r.301]. Un modello
  AI usato per reclami, crediti o antiriciclaggio può essere "critico" [r.305-313].
- **Perché è manutenzione pesante (punti 2 e 3):** il preavviso di ritiro va da 2 settimane a 6 mesi secondo il
  fornitore [Z7048 r.351-364]; con 2-4 settimane di migrazione tecnica [Z7019 r.458], col preavviso più corto il
  margine è da -14 a 0 giorni [`Z7_calcoli.out` §4]. E la qualità può cambiare "under an unchanged model name" [Z7048
  r.340]. La prova va rifatta ogni volta: è lavoro continuo, che il cliente non vuole tenersi.
- **Perché i leader non la servono (il modo diverso, non il prezzo):** i gateway danno il cambio automatico di
  fornitore, ma "a switchover through the gateway proves the plumbing. It does not prove that the second model extracts
  the right fields from a credit file" [Z7048 r.422-424]. Kong, LiteLLM, Portkey vendono instradamento e governance
  [Z7020 r.103-113; Z7018 r.55-87], non la prova di parità per il supervisore (nelle loro pagine lette non c'è).
- **Chi c'è davvero dentro (2 nomi):** **Swfte**, "Sovereign Intelligence Platform" con il gateway BuildX (50+ modelli)
  e un "Trust Profile" per sistema AI [Z7049 r.815, r.844, r.933]: clienti e ricavi **non trovati**. **Particula**:
  società di consulenza che propone l'uscita verso modelli aperti sui server del cliente [Z7048 r.269, r.441]: è un
  servizio, non un prodotto. Gravitee ha una pagina su DORA per gateway (vista solo nei risultati di ricerca, non
  letta).
- **Collegamento con il modello di vendita:** la stessa batteria di prove che dimostra l'uscita dimostra anche quando
  un modello più economico basta (idea E-7 della scheda E): lì c'è un risparmio misurabile su cui prendere una
  percentuale [deduzione].

**Punti del filtro:** 1 sì per il prodotto copiato (gateway), **no per l'angolo** (nessuna spesa trovata per "prove di
uscita" sui modelli); 2 sì; 3 sì; 4 sì a metà (angolo quasi vuoto, ma vuoto può voler dire "nessuno paga").

**Esito: candidato debole, il migliore del tema.**

### B6. Router "intelligenti" per risparmiare (Martian, Not Diamond)

Non studiati a fondo in questo giro (scheda E: Not Diamond 0,05 $ per milione di token [E025]; Martian oggi si
presenta come gateway [E044]). La ricerca di ricavi o acquisti ha dato solo raccolte (Martian 9 M$, risultati di
ricerca non letti). Il risparmio dichiarato da OrcaRouter è "40%+" [Z4005 r.138-140, numero del venditore]. **Non
valutato.**

---

## Le domande che mi sono fatto da solo (con le risposte)

1. **Chi c'è già nel gateway e chi paga?** LiteLLM (oltre 25 M$ ARR dichiarati), OpenRouter (160 M$ stimati), Portkey
   (comprata), Kong, TrueFoundry, più 13 europei. Pagano le aziende medie e grandi: per LiteLLM Enterprise il
   documento dice "For teams with 100+ users or 10+ production AI use cases" [Z7018 r.53-54].
2. **Quanto costa al cliente mantenerselo da solo?** 62.500-125.000 $ l'anno di persone secondo TrueFoundry (stima di
   parte) [Z7019 r.240]; 11.000 righe di codice nei due casi documentati [Z7002; Z7053].
3. **Allora perché Uber e CSE se lo fanno?** Perché hanno squadre di piattaforma e requisiti propri (PII, modelli
   interni) [Z7040 r.216; Z7021 r.43]. I clienti giusti sono quelli medi, non i più grandi.
4. **Il gateway base è gratis (LiteLLM, Portkey, Cloudflare, Red Hat): chi paga ancora?** Chi vuole supporto, SSO,
   audit, SLA [Z7017 r.47-58]: il prezzo è sulla manutenzione e sulla conformità, non sul codice.
5. **Il prodotto vero richiede anni anche per noi?** Sì: 34-41 mesi per i leader [`Z7_calcoli.out` §1], e il leader
   pubblica ancora 5,6 versioni a settimana. Per un fondatore solo con Claude il rischio è il contrario: tenere il
   passo. Nessun dato su quanto lavoro di manutenzione si possa automatizzare [non verificato].
6. **L'angolo UE è servito male?** No: 13 nomi, tra cui uno con 67 M$ di ARR stimati e uno con 1.000+ clienti.
7. **L'angolo "dentro i server della banca" è servito male?** No: LiteLLM air-gap, TrueFoundry, Kong, Red Hat gratis.
8. **Costi per reparto e fatture in euro?** No: è una funzione standard (Cortecs in euro, Eden AI per reparto alla PA).
9. **La PA italiana?** No: compra progetti via Consip; la qualifica ACN si può prendere dopo la gara.
10. **Che cosa resta di diverso?** La prova di uscita DORA per i modelli: chiesta da una regola in vigore, da rifare a
    ogni ritiro di modello, e i gateway grandi non la vendono.
11. **Le banche pagano per questo?** Non lo so: nessun acquisto trovato. Le banche pagano per DORA in generale (registro,
    consulenze), ma **non ho un numero** per questo pezzo.
12. **Perché il leader non lo fa?** I gateway vendono instradamento a sviluppatori e piattaforme; la prova di parità è
    un lavoro di valutazione sul dato del cliente, più vicino ai prodotti di valutazione (tema Z9). Che non lo facciano
    domani **non è provato**: Kong ha già MCP, agenti, fatturazione [Z7020 r.114-118, r.180-182].
13. **Cosa la chiuderebbe?** (a) un supervisore che dice che il cambio di fornitore basta; (b) Kong, LiteLLM o un
    prodotto di valutazione che aggiunge "exit report" in poche settimane; (c) le banche che lo fanno fare alle società
    di consulenza (come Particula) o all'outsourcer (come CSE); (d) nessun budget: Moody's e altri parlano di rischio di
    concentrazione, ma pagare un terzo per provarlo è un'altra cosa.
14. **Si vende con il nostro modello (pilot a prezzo fisso, poi percentuale del risparmio)?** La parte DORA non fa
    risparmiare: si vende a prezzo fisso. La percentuale si può prendere solo sulla parte "passa al modello più
    economico quando le prove dicono che basta" [deduzione].
15. **Un fondatore solo può vendere a una banca?** Rischio pratico grande: le banche chiedono contratti DORA art. 30,
    test di resilienza, sicurezza [Z7049 r.878-910]. **Non verificato** quanto tempo serva per il primo contratto.

## Cosa non ho potuto verificare

- Il prezzo di acquisto di Portkey (Z7005 bloccata) e i ricavi di Portkey, Kong AI Gateway, TrueFoundry, nexos.ai,
  Cortecs, Opper, Swfte.
- I prezzi di LiteLLM Enterprise (250 $ al mese e circa 30.000 $ l'anno li riporta TrueFoundry come "publicly
  referenced estimates" [Z7019 r.221]; LiteLLM non pubblica prezzi [Z7017 r.60]).
- Il costo di 0,25-0,5 persone per mantenere LiteLLM: numero di un concorrente.
- Le due storie di migrazione su dev.to (Z7002, Z7053): autori singoli, la seconda forse promozionale.
- Contraddizione: TrueFoundry scrive che LiteLLM "does not provide a native MCP gateway" [Z7019 r.242]; la
  documentazione di LiteLLM elenca un "MCP gateway" [Z7018 r.78] e le note di dicembre parlano di MCP [Z7031 r.168].
  Ho dato più peso alla documentazione del prodotto.
- nexos.ai: 30 M€ (tech.eu) o 30 M$ (azienda).
- Se Red Hat OpenShift sia davvero diffuso nelle banche italiane.
- Il conteggio delle versioni 2024 di LiteLLM (28) sembra incompleto.
- Se le banche UE paghino già un terzo per prove di uscita sui modelli; se Gravitee o altri vendano già questa parte
  (pagina Gravitee non letta).
- Il numero di 500.000 furti di dati nell'attacco a LiteLLM (non confermato da BleepingComputer stesso).
- Martian e Not Diamond: ricavi non trovati, router non studiati.

## Classifica delle coppie "prodotto + angolo" che passano il nuovo filtro

1. **Gateway (LiteLLM/Kong) + prova di uscita DORA per banche e assicurazioni UE – candidato debole, l'unico che
   passa i quattro punti almeno a metà.** Motivo: soldi provati sul prodotto copiato [E046 r.48], prodotto vero di anni
   [`Z7_calcoli.out` §1-2], manutenzione imposta dai ritiri dei modelli (2 settimane-6 mesi) e da una regola in vigore
   [Z7048 r.266-267, r.351-364], angolo con solo 2 nomi piccoli (Swfte, Particula); manca la prova che le banche
   paghino per questo pezzo.
2. **Gateway + PA italiana qualificata ACN – non passa più (era "a metà" in Z4).** La qualifica si può prendere dopo
   l'aggiudicazione [Z7050 r.86]; la PA compra servizi professionali via Consip [Z7027 r.72, r.292-295]; Eden AI e
   Regolo ci sono già.
3. **Gateway + residenza dati UE / installazione in casa / costi per reparto in euro – non passano.** Angoli pieni:
   13, 8 e 8 nomi [`Z7_calcoli.out` §6], con soldi (Langdock 67 M$ stimati, Cortecs 1.000+ clienti, Red Hat gratis).

**Il prodotto da solo (un altro LiteLLM) passa i punti 1-3 ma non il 4:** senza un angolo diverso dal prezzo si
entra in un mercato dove tutti chiedono il 3-5,5% o regalano il gateway.

## Revisione (regola gstack del CLAUDE.md)

Questa scheda **non** è passata dalla skill gstack `review` né da un revisore esterno: come sotto-agente non ho uno
strumento per lanciare un'altra istanza di Claude. Secondo il CLAUDE.md il lavoro non è finito finché la sessione
principale non fa il giro (skill gstack completa + revisore esterno nuovo, fino a "pulito").
