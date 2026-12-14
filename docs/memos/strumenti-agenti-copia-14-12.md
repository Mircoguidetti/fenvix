# Strumenti per agenti AI: un prodotto da milioni da copiare, in un angolo servito male? (14/12/2026)

**Superato (14/12, 14:16 UTC):** Mirco ha cambiato il filtro (la versione base copiabile in settimane non conta; conta
il prodotto vero, che richiede mesi o anni, e la manutenzione è una difesa). Questo memo resta come registro del
giro con il vecchio filtro. Il giro nuovo è in `docs/memos/strumenti-agenti-nuovo-filtro-14-12.md`.

## Cosa ha verificato / cosa NON ha verificato

**Verificato:**
- 4 ricercatori (istanze di Claude) con le regole di `docs/ricerca-idee/istruzioni-giroZ.md` e
  `istruzioni-ricercatori.md`. Schede: `docs/ricerca-idee/temi/Z1-integrazioni-agenti.md`, `Z2-dati-agenti.md`,
  `Z3-sicurezza-regole-agenti.md`, `Z4-strumenti-sviluppo-agenti.md`. Pagine nuove lette per intero (dichiarate dai
  ricercatori): 41 + 41 + 29 + 35 = 146 (Z3 ne dichiara 30, ma una è H3007, già salvata e riletta), più pagine lette in parte (dichiarate nelle schede). Tutte salvate in
  `docs/ricerca-idee/fonti/` (ID `Z1xxx`-`Z4xxx`).
- Le frasi su cui poggia il verdetto le ho rilette io nelle fonti: Z3010 r.213, Z3011 r.3939-3948, Z3004 r.690-701,
  Z3022 r.33-41, Z3015 r.136-159, Z3030 r.1875-1880, Z3029 r.665-668, Z4019 r.250-270, Z4024 r.314-318, Z3016,
  Z1006 r.24-31, Z1047 r.218-222; dopo il giro 2 del revisore: E046 r.48, Z4048 r.115-120, Z3030 r.1834-1856,
  Z3006 r.4595-4600, Z1010 r.436.
- Dopo le schede ho scaricato io 2 pagine (`Z5001` presentazione del catalogo del Polo Strategico Nazionale, `Z5002`
  libro PSN 2025): di Z5001 ho letto solo le parti sull'IA (r.1285-1305, r.1615-1640, r.2680-2720); Z5002 è salvata ma
  non letta.
- Calcoli: `docs/ricerca-idee/calcoli/Z1_*`, `Z2_*`, `Z3_*`, `Z4_*`, in Python e rifatti in awk (i ricercatori
  dichiarano numeri uguali nei due modi).
- Metodo scelto con gstack `office-hours` (registro in `istruzioni-giroZ.md`).

**NON verificato:**
- Se la PA italiana, la sanità tedesca o gli studi dei commercialisti spendono oggi soldi per controllare agenti AI o
  collegarli ai gestionali: nessuna pagina letta dà questa spesa. È il buco principale di tutte e tre le coppie.
- Il catalogo dei servizi qualificati ACN (è dietro un'applicazione, non letto): non sappiamo se Check Point, Palo
  Alto o SentinelOne hanno già servizi di sicurezza AI qualificati.
- Il testo finale del regolamento ACN: letta la bozza notificata alla UE [Z3006].
- Se TeamSystem o Zucchetti danno un contratto di partner a un'azienda nuova, e a che prezzo.
- Se un software installato in casa dal cliente (non un servizio cloud) è fuori dagli obblighi ACN e C5: è una lettura
  delle norme del ricercatore Z3, non verificata.
- Nessun cliente contattato (escluso da Mirko). Nessuna prova pratica.

**Cosa vendiamo e a chi (una riga, coppia 1):** uno strato software qualificato ACN che sta tra gli agenti AI e i
modelli (gateway, registro degli eventi, elenco delle azioni permesse, arresto), venduto a enti della PA italiana e ai
fornitori che vendono loro agenti AI. Ogni numero fuori da questa riga non conta.

## Risposta breve

**Nessuna coppia passa per intero l'ordine di Mirko.** Il primo filtro (non si copia con codice in settimane) lo
passano, solo a metà, coppie dove la difesa è una **qualifica obbligatoria** per vendere a quel cliente: ferma i nuovi
arrivati, non chi è già qualificato. E per nessuna c'è la prova che quei clienti spendano già per questo (punto 4).
Le due migliori, dalla più forte (una terza con le stesse prove non l'ho trovata: sotto, perché le altre restano fuori):

| # | Prodotto da copiare (soldi provati) | Angolo servito male | Difesa non-codice (filtro 1) | Cosa manca |
|---|---|---|---|---|
| 1 | Gateway per modelli e agenti: LiteLLM, ARR oltre 25 M$ detto dall'azienda [E046 r.48]. Vicini: sicurezza AI comprata dai grandi, Protect AI 634,5 M$ (Palo Alto) [Z3011 r.3939-3948], Lakera circa 190 M$ netti in contanti (Check Point) [Z3010 r.213], Prompt Security 133,6 M$ in contanti più azioni (SentinelOne) [Z3004 r.690-701] | **Enti della PA italiana e i loro fornitori di agenti AI.** La bozza AgID suggerisce alle amministrazioni di chiedere al fornitore del sistema di IA i log automatici degli eventi [Z3030 r.1852-1854], l'elenco chiuso delle operazioni autorizzate e un controllo per sospendere l'agente [Z3030 r.1875-1880] | Un privato vende servizi cloud alla PA solo con la qualifica ACN: verifica in 60 giorni, decisione in altri 15, esito non scontato [Z4019 r.250-270]; prima servono ISO 27001 con le estensioni 27017 e 27018, o CSA STAR livello 2 [Z3006 r.4595-4600] | Non esclusiva: Salesforce è qualificata QC2 da marzo 2024 [Z3016 r.17-18]; la legge 132/2025 non dà alla PA soldi nuovi (clausola di invarianza finanziaria [Z3029 r.1459-1466]); la bozza AgID è un suggerimento in consultazione, e chiede queste cose al fornitore dell'agente, non a un terzo [Z3030 r.1834-1842]; spesa per questo non trovata. Unico indizio di spesa: ISTAT ha comprato la piattaforma di osservabilità Dynatrace per 924.490,88 € [Z4048 r.117-119], un solo ente e un prodotto vicino |
| 2 | Gli stessi prodotti di sicurezza AI | **Ospedali e casse malattia tedeschi con agenti AI** | Per legge trattano dati sociali e sanitari in cloud solo con un attestato C5 (o un certificato equivalente, che il ministero della salute può indicare con un regolamento [Z3022 r.41]) e una sede in Germania [Z3022 r.33-41]. Un sistema messo in commercio dopo il 30/6/2025 vende per i primi 18 mesi con il Typ1 (una fotografia dei controlli), dal 19° mese serve il Typ2 [Z3022 r.41], che osserva i controlli per almeno 6, spesso 12 mesi [Z3015 r.138]. Costo di un attestato: 65-205 mila € con la consulenza, 45-145 mila € senza [Z3015 r.140-159; `Z3_calcoli.out` §4]; per un sistema nuovo gli attestati sono due (Typ1, poi Typ2) | Costa prima del primo cliente (serve il sì di Mirko); serve una sede in Germania [Z3022 r.33]; chi ha già un C5 aggiunge il codice; il software installato in casa forse è fuori dall'obbligo [Z3, lettura non verificata]; spesa non trovata |

**Perché la 1 sopra la 2 (deciso da Claude, da rivedere):** tutte e due hanno una regola dal primo giorno. La 1 ha
ricavi dichiarati dall'azienda per il prodotto da copiare (LiteLLM [E046 r.48]) e l'unico indizio di spesa pubblica
trovato [Z4048]; non chiede una sede all'estero; il costo della qualifica non lo sappiamo per intero (ISO 27001 da
sola 10-18 mila € più 4-7 mila € l'anno [`Z3_calcoli.out` §4]; le estensioni 27017 e 27018 non sono contate), quindi
il confronto dei costi con il C5 non è alla pari. La 2 ha la regola con la sanzione più chiara (senza C5 o un certificato equivalente il trattamento non è ammesso
[Z3022 r.33-41]).

**Le altre coppie, e perché sono sotto:**
- **Unified API (Merge, Apideck) + gestionali dei commercialisti italiani.** L'angolo è provato: Apideck elenca
  TeamSystem, Zucchetti, Fatture in Cloud, Wolters Kluwer come "not yet supported" [Z1006 r.24-31]. Ma cade al punto 2:
  i ricavi di Merge, Chift, Codat non sono pubblici [scheda Z1]; Plaid (546 M$ di ARR stimati da Sacra [Z1026 r.58]) è
  un altro prodotto. E il filtro 1 non è provato: "si sviluppa con il partner Zucchetti che segue la tua azienda"
  [Z1047 r.220] parla del rivenditore del cliente, non di un contratto che serve a un fornitore nuovo; senza contratto
  si fa con file di import, cioè con codice. TeamSystem sceglie i suoi partner [Z1010 r.436] e vende già un suo agente
  AI [Z1048].
- **Guardrail per agenti + Stato francese, dati sensibili (SecNumCloud).** Regola più dura (18-30 mesi, soci fuori UE
  al massimo 24% da soli [Z3026, Z3027]), ma ferma anche noi per 1,5-2,5 anni, e NumSpot vende già una piattaforma IA
  in ambiente SecNumCloud [Z3051].
- **Redox + Fascicolo Sanitario Elettronico 2.0 per strutture private.** Accreditamento regione per regione, mesi
  [Z1035 r.289, r.389]; ma chiunque fa lo stesso percorso, e ricavi di Redox non trovati [Z1036]: cade al punto 2.
- **Licenze di contenuti per l'AI + editori italiani (art. 43-bis e procedura AGCOM [Z2042]).** Passa il filtro 1 a
  metà, come la coppia 1: possono fare da mandatari gli organismi di gestione collettiva e le entità di gestione
  indipendenti [Z2042 art. 5], di cui AGCOM verifica i requisiti [Z2053 r.272-274]; chiunque può fare lo stesso
  percorso. Cade al punto 2 (ricavi degli intermediari come TollBit non trovati
  [Z2031]). In più la regola vale per le pubblicazioni giornalistiche [Z2042 art. 4], mentre la prova dell'angolo
  trovata riguarda gli editori di libri [Z2025].

**Perché le altre cadono al filtro 1 (con prove):**
- Gateway, valutazione, osservabilità, review del codice, sandbox **senza** un cliente protetto da una regola: si
  rifanno con codice. OrcaRouter dichiara di essere "on track" per 10 M$ di ricavi annualizzati circa 10 settimane
  dopo il lancio [Z4005 r.118-121, previsione del venditore]; Daytona è ripartita da zero il 1/2/2025 e ha rilanciato
  il prodotto il 17/4/2025, 75 giorni dopo, e il primo prototipo è stato rifatto in due settimane [G2022 r.57]; 126
  fornitori di sandbox [G2022 r.133]; PR-Agent gratis e open source [Z4054 r.89-109].
- Connettori per agenti (Composio, Pipedream, Zapier MCP): un connettore è "a single JSON file", circa 30 minuti
  [Z1019 r.614-617]. La licenza PSD2 si affitta da un istituto autorizzato [Z1024 r.403].
- Dati per agenti: la difesa vera esiste (rete di 400 milioni di IP di Bright Data [Z2004 r.66]; rete di esperti di
  Mercor e Handshake [Z2005, Z2038]), ma si costruisce con anni o capitale, e l'angolo italiano è già cercato da
  Mercor (annuncio per esperti legali italiani, riportato da LatHire [Z2040 r.150-160]). Le API di ricerca per agenti
  si copiano: 14 venditori nello stesso confronto [Z2022 r.217-300].

**Il limite più serio della coppia 1 (trovato nella revisione gstack):** la regola ferma chi arriva nuovo, non chi è
già qualificato. Il Polo Strategico Nazionale ha già nel suo catalogo i servizi Azure OpenAI e componenti per l'IA
generativa (modello "AI LLM Italy", RAG, database vettoriale) [Z5001 r.1294-1299, r.1623-1630, r.2698-2705];
Salesforce è qualificata [Z3016 r.17-18]. Per chi è già dentro, aggiungere un gateway con registro e controllo delle
azioni è codice, quindi settimane [stima]. La coppia 1 passa il filtro 1 solo contro i nuovi arrivati, come la scala di
Blacksmith nel giro W. Se il PSN o Microsoft vendano già questo alla PA non l'ho trovato (catalogo PSN letto solo nelle
parti sull'IA [Z5001]).

**Cosa insegna:** come nel giro W, nel software per agenti le difese non-codice (rete, dati, marketplace a invito)
sono già dei prodotti da milioni. L'unica difesa che un nuovo arrivato può avere dal primo giorno è una qualifica
obbligatoria di un paese, e per questo le due coppie sono tutte e due "mercato con soldi provati + cliente europeo protetto da
una regola". È anche il loro limite: la regola non esclude chi è già qualificato né chi fa lo stesso
percorso.

## Il modo diverso (non il prezzo), coppia 1

I prodotti comprati dai grandi filtrano quello che entra e esce dal modello (prompt injection, fughe di dati) [Z3];
LiteLLM è un gateway generico. La bozza AgID suggerisce alla PA di chiedere al **fornitore** dell'agente altro: log
automatici, un elenco chiuso delle azioni, l'arresto [Z3030 r.1852-1854, r.1875-1880]. Il modo diverso è vendere uno
strato già qualificato ACN che dà questi tre requisiti pronti: all'ente, o al fornitore di agenti che deve rispettarli
nel contratto. Perché i grandi non lo fanno oggi: non trovato. Non abbiamo una prova che non lo faranno.

**Attenzione:** i soldi provati sono di un gateway generico (LiteLLM) e di prodotti che filtrano prompt e risposte, non
di questo strato per la PA. Il modo diverso è quindi un prodotto vicino, non la copia esatta: che abbia clienti
paganti non è provato.

## Cosa decide

**Verifiche gratis, prima di tutto (ricerca, nessuna spesa):**
1. Il catalogo ACN: chi ha già servizi qualificati di gateway, registro o controllo per agenti AI.
2. Gare e acquisti della PA italiana su agenti AI nel 2025-2026 (portali degli acquisti pubblici): c'è spesa, e i
   capitolati chiedono log, elenco delle azioni, arresto?
3. Le linee guida AgID definitive (la versione letta è la bozza in consultazione).

**KILL/CONTINUE (proposta, le soglie le decide Mirko):** la coppia 1 continua se entro il 31/1/2027 si trovano almeno
3 acquisti pubblici di agenti AI in Italia che chiedono log, elenco delle azioni o arresto, e se nel catalogo ACN non
c'è già un servizio che fa la stessa cosa. Altrimenti si guarda la coppia 2 con la stessa prova.

**Attenzione:** tutte e due le coppie sono fuori dall'idea attiva (`fenvixd`). Cambiare idea è una decisione di
Mirko. La qualifica ACN chiede certificati ISO prima: costa soldi, quindi serve il sì.

## Revisione

- Metodo: gstack `office-hours` (registro in `docs/ricerca-idee/istruzioni-giroZ.md`).
- Memo: gstack `plan-ceo-review`, HOLD SCOPE, solo strategia (registro in `docs/ricerca-idee/temi/Z-revisione-ceo.md`):
  1 alto (la qualifica non ferma chi è già qualificato, PSN con Azure OpenAI), corretto; 1 medio, scritto.
- Revisore esterno (istanza nuova di Claude, solo file e domanda; Codex non installato):
  - giro 1: 0/2/2/2 (critici/alti/medi/bassi). Alti: C5 letto male (Typ1 basta 18 mesi); coppia editori ignorata.
    Corretti.
  - giro 2: 0/2/2/2. Alti: variante ACN dei gateway (LiteLLM, spesa ISTAT) ignorata; coppia editori trattata con un
    metro diverso dalla PSD2. Corretti (coppia 1 allargata al gateway; editori spostati sotto).
  - giro 3: 0/1/2/1. Alto: coppia unified API senza ricavi dello stesso prodotto e filtro 1 non provato (Z1047 parla
    del rivenditore del cliente). Corretta (tolta dalla tabella).
  - giro 4: 0/1/3/2, **non pulito**. Alto: SecNumCloud messa sotto con criteri fuori dall'ordine (difesa più forte,
    esclude i soci americani; spesa pubblica 55 M€ [Z3050 r.50-52]; NumSpot è ancora "en attente de qualification"
    [Z3051 r.45]). Medi: spesa AgID 2025 di circa 3,2 M€ medi per progetto IA [Z3052 r.335] non citata; prova
    dell'angolo editori anche giornalistica [Z2014 r.196]; coppia B2 di Z2 scartata con motivi sbagliati. Bassi: Merge
    ha 2.500 clienti [Z1002 r.89]; "mesi" per Redox è una stima.
  - **Non corretti in questo memo:** dopo il giro 4 Mirco ha cambiato il filtro. I rilievi del giro 4 passano al giro
    nuovo come dati di partenza.
