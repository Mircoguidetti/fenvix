# Z2 — Dati per agenti AI e per addestrarli (giro Z, 14/12/2026)

Ricercatore Z2 (istanza di Claude). Regole: `istruzioni-giroZ.md`, `istruzioni-ricercatori.md`, memo
`docs/memos/copia-prodotto-angolo-14-12.md`. Ordine dei controlli: prima il filtro 1 di Mirko (quanto tempo per
copiarlo, difesa non-codice provata con fonti), poi il resto.

## Pagine

**Lette per intero (41):** Z2001, Z2002, Z2003, Z2004, Z2005, Z2006, Z2007, Z2009, Z2010, Z2011, Z2012, Z2013,
Z2014, Z2015, Z2017, Z2018, Z2019, Z2022, Z2023, Z2024, Z2025, Z2026, Z2027, Z2028, Z2029, Z2030, Z2031, Z2032,
Z2033, Z2037, Z2038, Z2039, Z2040, Z2042, Z2043, Z2044, Z2047, Z2048, Z2049, Z2050, Z2052.
Nota di onestà: per molte pagine HTML ho letto il testo saltando le righe corte di menu (voci di navigazione di poche
parole, filtrate per lunghezza); tutto il testo degli articoli è stato letto dall'inizio alla fine.

**Lette in parte (2):** Z2046 (AGCOM 278/24, GEDI contro Microsoft: righe 1-400 di 1.219; le cifre sono tutte
"omissis"), Z2053 (AGCOM 396/17 su d.lgs. 35/2017: righe 1-400 circa di 778).

**Scaricate, non lette (3):** Z2041 (delibera AGCOM 3/23 completa, 46.718 parole: letto al suo posto il regolamento
allegato Z2042), Z2051 (Garante 9/10/2025, non usato), Z2045 (pagina YC in JSON, non usata).

**Bloccate (9):** Z2008 VentureBeat (429), Z2016 Press Gazette (403), Z2020 Lilt (testo compresso, illeggibile),
Z2021 GitHub search_evals (403), Z2034 e Z2035 offerte Mercor per esperti italiani (403; lo stesso fatto letto in copia
su Z2040), Z2036 Remotive (410, annuncio tolto), Z2054 Axios TollBit (403), Z2055 Normattiva d.lgs. 35/2017 (nessuna
risposta).

**Revisione:** questo file NON è passato da gstack `review` né dal revisore esterno: come sotto-agente non ho uno
strumento per lanciare un'altra istanza di Claude. Va fatto dalla sessione principale prima di usarlo.

**Totale:** 55 pagine scaricate, 41 lette per intero. **Ricerche web usate:** 30 di 40.
Fonti di giri precedenti: K4 (ambienti RL) citato solo come scheda, le sue pagine non sono state rilette.

**Cosa vendiamo e a chi (riga obbligatoria, una per famiglia):**
- Famiglia A: accesso al web e a dati per agenti (ricerca, scraping, dati premium), venduto a chi costruisce agenti.
- Famiglia B: dati per addestrare e valutare modelli (esperti, archivi di aziende, tracce), venduto ai laboratori AI.
- Famiglia C: contenuti con licenza (editori) venduti a chi fa ricerca AI e agenti.
Ogni numero fuori da queste righe non conta.

---

## Riassunto in 6 righe

1. **Nessuna coppia passa il filtro 1 per noi** (un fondatore, solo software, niente esperti pagati, niente capitale).
2. Due prodotti passano il filtro 1 **come prodotti**: Bright Data (rete di 400M+ IP di dispositivi veri, vittorie in
   tribunale) e i mercati di esperti (Mercor, Handshake, Surge: la rete di persone). Ma la difesa è loro e si costruisce
   in anni: per noi non c'è un angolo che la dia dal primo giorno.
3. Le API di ricerca per agenti (Exa, Tavily, Firecrawl, Parallel, SerpApi, Browserbase) si copiano: 14 venditori nello
   stesso benchmark [Z2022 r.217-300]; Tavily è stata venduta a 275 M$ dopo aver raccolto 25 M$ [Z2007 r.69, r.75].
4. Il caso più vicino: **licenze di contenuti italiani** (regola italiana dell'equo compenso + mandati degli editori).
   È una difesa da regole e contratti, ma non esclusiva, e **manca il punto 2**: nessun ricavo provato per chi fa da
   intermediario.
5. Il caso più nuovo: **dati operativi di aziende** venduti ai laboratori (micro1, Polyshares, Mode): licenze
   **esclusive e perpetue** = difesa non-codice vera. I compratori chiedono solo inglese e USA (angolo servito male),
   ma in Italia le regole del Garante sulla posta dei dipendenti lo rendono molto rischioso, e serve capitale.
6. Calcoli: `calcoli/Z2_calcoli.py` e `.awk`, uscite `.out` uguali.

---

## Famiglia A — accesso al web e dati per agenti

### A1. Exa (ricerca web per agenti)

1. **Filtro 1.** Cosa serve per copiarlo: un crawler, un indice, modelli di embedding, un database vettoriale. Exa li ha
   costruiti da sé [Z2002 r.206]. È codice più soldi per il crawl: mesi [stima]. La prova che si copia: nello stesso
   benchmark di Artificial Analysis ci sono 14 venditori di API di ricerca (Brave, DeepSeek, Exa, Firecrawl, Keenable,
   Linkup, Nimble, Octen, OpenAI, Parallel, Perplexity, Tavily, TinyFish, You.com) [Z2022 r.217-300;
   `Z2_calcoli.out` §8]. Difesa non-codice: l'indice proprio e le "proprietary data partnerships" [Z2002 r.204], ma
   l'indice si rifà con soldi e le partnership non sono esclusive (nessuna pagina letta dice il contrario). **Cade.**
2. **Ricavi dimostrati:** oltre 100 M$ di ricavi annualizzati, detto dal CEO su LinkedIn [Z2001 r.21-23]; "surpassed
   $100 million in annual recurring revenue", detto dall'investitore Menlo; circa metà della Fortune 100 è cliente
   [Z2002 r.196]. 500 M$ di Serie D a 7 mld $ di valutazione, 9/12/2026 [Z2002].
3. **Angolo cercato (lingue e dati non USA):**
   - I tre test del benchmark sono tutti in inglese (DeepSearchQA, BrowseComp, AA-Omniscience); un venditore è
     impostato con `language=["en"]` [Z2022 r.261-264]. [deduzione] La qualità della ricerca per agenti in italiano non
     è misurata in pubblico. Ma un indice italiano è sempre codice più crawl: **nessuna difesa**.
   - Dati premium: Exa Connect vende dati di terzi dentro l'agente. I partner sono quasi tutti USA: Baselayer
     "Verify US businesses", 1 $ la verifica di un'impresa USA, 4 $ una ricerca internazionale (4 volte)
     [Z2029 r.79-84; `Z2_calcoli.out` §5]; Financial Datasets "27,000+ U.S. tickers" [Z2029 r.189]. Chiunque abbia dati
     può entrare: "Join as a provider, set your own prices" [Z2030 r.464].
   - Dati ufficiali sulle imprese italiane via API esistono già: Openapi (Roma) ha 125.000 clienti ricorrenti e un
     menu "MCP" [Z2018 r.145]. Se rivendere i dati del Registro Imprese richieda un contratto con InfoCamere che faccia
     da difesa **non l'ho verificato** (la brochure InfoCamere [Z2023] dice solo che dà "accesso in modalità massiva e
     via web service (B2B)").
4. **Disponibilità a pagare:** prezzi pubblici di Exa Connect, da 0,005 a 0,015 $ a chiamata per diversi partner
   [Z2030 r.476], 1-4 $ per una verifica d'impresa [Z2029 r.79-84]. Openapi: ricavo medio per cliente da 39,4 a 55,2 €
   (+40,1%) [Z2018 r.152]; 125.000 × 55,2 € = 6,9 M€, ma il periodo del ricavo medio non è scritto, quindi il totale
   **non è verificato** [`Z2_calcoli.out` §7].
5. **Motivo per essere scelti:** nessuno trovato che non sia codice.
6. **Cosa lo chiude:** 14 venditori già presenti [Z2022]; Exa stesso fa crescere l'indice dove i clienti pagano
   ("Customer payments steer where Exa expands its index") [Z2002 r.190].

### A2. Tavily, Firecrawl, Parallel, Browserbase, SerpApi (una riga ciascuno: cadono al filtro 1)

- **Tavily:** codice; comprata da Nebius per 275 M$ subito, fino a 400 M$ a condizioni (secondo Calcalist), dopo
  aver raccolto 25 M$ in tutto [Z2007 r.69, r.75]. Dimostra che il prodotto si rifà in fretta con poco capitale. Cade.
- **Firecrawl:** codice; 1,5 milioni di utenti [Z2009 r.60], ricavi non trovati. Interessante: con "Alexandria" paga
  i fornitori di dati (Wikimedia Enterprise) e ne ha 550+ [Z2009 r.34, r.53]; contratti non esclusivi [deduzione: la
  pagina invita chiunque a diventare fornitore]. Cade.
- **Parallel:** codice; 230 M$ raccolti, clienti Clay, Harvey, Notion, 100.000 sviluppatori [Z2017 r.80-86]; ricavi
  non trovati. Cade.
- **Browserbase:** browser nel cloud per agenti; codice e server; ricavi non trovati (Ramp dice solo +86% di adozione
  [Z2011]). Cade.
- **SerpApi:** codice più proxy; il rischio legale non è una difesa: Google ha fatto causa (chiede 2,8 M$ [Z2013 r.81]),
  la causa è stata respinta due volte ma "the judge did not rule that SerpApi's scraping practices are lawful"
  [Z2012 r.76-77]. Prezzi 50-500 $ al mese [Z2013 r.136]. Cade.

### A3. Bright Data (proxy residenziali, dati web, archivio)

1. **Filtro 1 (come prodotto): passa.** Difese non-codice con fonte:
   - rete di "400M+ global IPs from real-peer devices" [Z2004 r.66], raccolta con un SDK dentro le app di altri
     ("Bright SDK") [Z2004 r.159]: è una rete di accordi, non codice;
   - cause vinte contro Meta e X: i giudici hanno chiarito che i dati visibili senza login sono pubblici e raccoglierli
     è legale [Z2003 r.85];
   - "third-largest repository of cached web pages" dopo Internet Archive e Google [Z2003 r.80].
   **Per noi non passa:** per copiarlo servirebbe la stessa rete di dispositivi, anni [stima]. Nessun angolo trovato
   in cui una difesa simile ci sia dal primo giorno.
2. **Ricavi dimostrati:** oltre 300 M$ di ricavi annualizzati, "highly profitable", +50% l'anno, detto dal CEO
   [Z2004 r.174; Z2003 r.70, r.78]; 14 dei primi 20 laboratori LLM come clienti [Z2003 r.78].
3-6. Non approfondito: cade per noi al filtro 1.

---

## Famiglia B — dati per addestrare e valutare i modelli

### B1. Mercor, Handshake, Surge (mercati di esperti che scrivono e valutano dati)

1. **Filtro 1 (come prodotto): passa.** La difesa è la rete di persone:
   - Handshake: rete di 18 milioni di studenti ed ex studenti, 1.600 università; "89% of people who worked on Handshake
     AI last month came from the existing network" [Z2038 r.31-33]. È proprio una difesa che l'angolo dava dal primo
     giorno, ma a Handshake, non a noi.
   - Surge: "network at more than 1 million people" (detto dal fondatore) [Z2039 r.46].
   **Per noi non passa:** non abbiamo una rete; il vincolo "niente esperti pagati" esclude un'azienda che vive di
   esperti pagati (anche se li paga il cliente); e l'angolo "lingue e domini dove i grandi non hanno dati" è già
   servito: Mercor cerca avvocati italiani con 2-6+ anni di pratica in Italia, almeno 20 ore a settimana, con colloquio
   fatto da un'AI [Z2040 r.151-185]; le ricerche mostrano anche offerte Mercor per esperti italiani di medicina, finanza,
   politiche pubbliche, scuola (pagine Z2034, Z2035 bloccate; titoli nei risultati di ricerca).
2. **Ricavi dimostrati:**
   - Mercor: oltre 2 mld $ di ricavi **lordi** annualizzati a giugno 2026, da una persona che conosce i conti; ai
     contractor va il 60-70%, quindi netto 600-800 M$ [Z2005 r.22, r.30; `Z2_calcoli.out` §1]; 614 M$ lordi nel primo
     semestre 2026 da documenti interni letti da The Information, circa 91% da OpenAI e Anthropic [Z2006 r.48, r.69];
     3 mld $ di ritmo annuo detto dal CEO a novembre 2026 [Z2039 r.67].
   - Handshake: quasi 1 mld $ lordi annualizzati dall'AI, netto vicino a 300 M$ (30% del lordo) [Z2037 r.19-20;
     `Z2_calcoli.out` §2].
   - Surge: circa 1,2 mld $ nell'anno, secondo Bloomberg, senza capitale esterno [Z2039 r.54].
3-6. Non approfonditi: cadono per noi al filtro 1. Rischio da annotare: dipendenza da pochi clienti (91% da due
   laboratori per Mercor [Z2006 r.69]; Google ha fermato il lavoro con Mercor [Z2005, titolo "Google halts work with
   Mercor"]).

### B2. Dati operativi di aziende per gli ambienti RL (micro1, Polyshares, Mode) — il caso più nuovo

**Cosa vendiamo e a chi:** licenze di archivi di lavoro di aziende (procedure, ticket, CRM, posta, chat) ripuliti dai
dati personali, venduti ai laboratori AI che costruiscono ambienti per addestrare agenti.

1. **Filtro 1 (come prodotto): passa, con una difesa che arriva con ogni contratto, non con la scala.**
   - Le licenze sono "perpetual exclusive": un archivio venduto non si può rivendere a un altro [Z2050 r.78, r.87,
     r.113]. Chi arriva dopo non può copiare quei dati: è una difesa di dati, non di codice.
   - Cosa serve per copiarlo: capitale (si paga in anticipo 100.000 $ - 2 M$ per azienda [Z2043 r.36, r.40]; micro1
     usa capitale di Citi e Hercules [Z2048 r.43]), contratti azienda per azienda, e un sistema per togliere i dati
     personali (codice).
   **Per noi non passa**, per tre motivi con fonte:
   - **Capitale:** i compratori pagano prima; noi non abbiamo capitale [vincolo del progetto]. Un modello a percentuale
     sulla rivendita non l'ho trovato in nessuna pagina letta.
   - **Regole italiane contrarie:** per il Garante il contenuto delle email dei dipendenti è corrispondenza con
     "garanzie di segretezza tutelate anche costituzionalmente", e nel rapporto di lavoro "il consenso ... non
     costituisce un idoneo presupposto di legittimità"; multa di 27.000 € a un'azienda per aver solo inoltrato per 3
     anni la posta di un ex dipendente [Z2052 r.179-184, r.217]. [deduzione] Vendere a un laboratorio la posta e le chat
     dei dipendenti di un'azienda italiana è molto più rischioso che negli USA. Un provvedimento del Garante proprio
     sulla vendita per l'addestramento **non l'ho trovato**.
   - **Valore senza posta e chat più basso:** secondo il capo dei ricavi di micro1, se il venditore esclude Slack,
     email o CRM il pacchetto vale meno [Z2049 r.138; Z2043 r.31].
2. **Ricavi dimostrati:** deboli. micro1 dice di aver superato 1 mld $ di ritmo annuo (detto dall'azienda, non
   verificato) [Z2049 r.137]; impegno di spesa di 1 mld $ in 12 mesi, che non è un ricavo [Z2047; Z2048 r.36-43];
   Polyshares circa 1 M$ nel primo mese, detto dal fondatore in un podcast, "self-reported, not independently audited"
   [Z2043 r.72]. Prezzi pagati per archivi: 4 casi Polyshares 110.000-450.000 $, media 283.750 $ [Z2050 r.78;
   `Z2_calcoli.out` §6]; Google 10 M$ per i dati di Spirit Airlines [Z2048 r.59; Z2049 r.200]; asta Spirit circa
   12,5 M$ [Z2043 r.65].
3. **Angolo servito male (prova dalle pagine dei prodotti):** micro1 vuole aziende con più di 30 dipendenti, "priority to
   US companies, then other Western markets, and the material must be in English" [Z2048 r.53]; Mode solo "full-time
   U.S. office employees" (soglie più basse per studi di commercialisti, 10, e legali, 6, per la domanda dei laboratori
   di dati legali e contabili) [Z2049 r.160-163]; "Public programmes skew heavily to US English-language operators"
   [Z2043 r.66]. Quindi aziende e studi **non in inglese** sono esclusi. Che i laboratori paghino per archivi in
   italiano **non è provato** da nessuna pagina letta.
4. **Disponibilità a pagare dell'angolo:** non provata per l'italiano. Per l'inglese: prezzi sopra; spesa annua in
   dati per AI stimata da Gartner da meno di 1 mld $ nel 2025 a circa 6,5 mld $ nel 2027 [Z2043 r.72].
5. **Motivo per essere scelti:** l'unico modo diverso visto nelle fonti sarebbe vendere procedure e dati non personali
   (manuali, procedure, ticket senza nomi) dove le regole italiane lo permettono. Non provato che valga.
6. **Cosa lo chiude:** regole del Garante [Z2052]; i laboratori che vogliono solo inglese [Z2048 r.53]; le cause sui
   diritti (dipendenti di Spirit, il fornitore Springshot, la causa contro Mercor) [Z2049 r.200-203].

### B3. Ambienti RL scritti con codice e tracce di agenti (una riga ciascuno)

- **Ambienti RL scritti solo con codice** (repliche di app aziendali): già guardati nel giro K4 (scheda K4; pagine non
  rilette qui). Sono codice: cadono. micro1 stesso li costruisce dai dati comprati [Z2047].
- **Tracce di agenti e di uso del computer** (Datoric: 250.000 tracce, 15.000 ore, "rights-cleared ... with
  chain-of-custody and consent documentation" [Z2044 r.86, r.100]): la difesa è il consenso delle persone registrate,
  che vanno pagate per registrare. Cade per noi (vincolo: niente persone pagate, niente capitale). Ricavi non trovati.

---

## Famiglia C — contenuti con licenza per la ricerca AI e gli agenti

### C1. Intermediari di licenze (TollBit, ProRata, pay-per-crawl di Cloudflare) + angolo: editori italiani

**Cosa vendiamo e a chi:** software che misura quanto i servizi AI usano i contenuti di un editore italiano e
incassa per lui (licenza o equo compenso), pagato in percentuale di quanto incassato.

1. **Filtro 1: passa a metà.**
   - Cosa serve per copiarlo: codice (misurare i bot, contare gli usi) più **mandati firmati dagli editori**, ed
     eventualmente lo stato di "entità di gestione indipendente": AGCOM "stabilisce le modalità di accertamento del
     possesso dei requisiti di cui all'art. 8" del d.lgs. 35/2017 per queste entità [Z2053 r.272-274]. Mesi [stima].
   - Difesa non-codice, con fonte: **la regola italiana.** L'art. 43-bis LDA obbliga i "prestatori di servizi della
     società dell'informazione" a trattare con gli editori, a non ridurre la visibilità durante la trattativa e a dare i
     dati per il calcolo; AGCOM decide se non c'è accordo entro 30 giorni, in 60 giorni lavorativi [Z2042 art. 5, 8-12];
     la Corte UE ha confermato il modello italiano il 12/5/2026 [Z2028 r.22-24]. I dati vanno dati "anche tramite gli
     organismi di gestione collettiva o entità di gestione indipendenti, qualora mandatari" [Z2042 art. 5]. AGCOM ha
     aperto un tavolo apposta sull'AI con Google, FIEG e FISC [Z2026 r.334-344] e ha segnalato alla Commissione UE le
     AI Overviews e AI Mode di Google su richiesta della FIEG [Z2026 r.157].
   - **Perché solo a metà:** i mandati non sono esclusivi per legge; qualunque altro intermediario (TollBit, Cloudflare,
     un'associazione di editori) può fare lo stesso; il progetto RSL ha circa 1.500 organizzazioni editoriali [Z2033
     r.52]. E la base di calcolo è fatta sui **ricavi pubblicitari** del prestatore [Z2042 r.161-163, r.171]: [deduzione] per
     le API di ricerca per agenti (Exa, Tavily), che non vendono pubblicità, la regola morde poco; morde su Google AI
     Overviews. Se l'eccezione per il text and data mining copra l'addestramento è ancora davanti alla Corte UE
     [Z2026 r.193].
2. **Ricavi dimostrati:** **mancano per l'intermediario.** TollBit: raccolte nominate nelle sue pagine (7 M$, 24 M$
   di Serie A) [Z2031], nessun ricavo trovato (due ricerche, pagina Axios bloccata). Ci sono invece i soldi pagati dai
   laboratori ai grandi editori: News Corp-OpenAI circa 250 M$ in 5 anni (50 M$/anno), Amazon-NYT circa 20 M$/anno,
   People Inc almeno 16 M$/anno, Thomson Reuters 33 M$ di ricavi da licenze AI [Z2015 r.91; `Z2_calcoli.out` §3].
3. **Angolo servito male:** "non-English language publishers" e media locali sono "effectively absent from the AI
   licensing market entirely" [Z2014 r.196; Z2015 r.99]. In Italia, editori di libri: il 27,7% è stato contattato per
   licenze AI, solo il 3,7% ha firmato (circa 27 contattati e 4 firmati su 97: il 13% dei contattati) [Z2025 r.54-65,
   r.160; `Z2_calcoli.out` §4]. TollBit dice che i contenuti locali "command a premium" (detto dal venditore)
   [Z2032 r.70].
4. **Disponibilità a pagare dell'angolo:** provata solo per i grandi marchi in inglese [Z2015 r.91]. Per gli editori
   italiani piccoli: **non provata.** Le cifre AGCOM per GEDI contro Microsoft sono tutte "omissis" [Z2046].
5. **Motivo per essere scelti (non il prezzo):** usare la procedura AGCOM al posto di una trattativa privata che un
   piccolo editore non può fare (Brookings: gli accordi bilaterali sono "structurally inaccessible to the vast
   majority of publishers" [Z2014 r.178]). Perché TollBit non lo fa in Italia: **non trovato** nelle pagine lette.
6. **Cosa lo chiude:** FIEG e i grandi gruppi trattano da sé (GEDI ha usato la procedura contro Microsoft [Z2046]);
   Cloudflare e TollBit possono entrare; la Corte UE può limitare l'uso per l'AI; la base sui ricavi pubblicitari.
   Inoltre è più vicino al tema Z3 (regole) che ai dati per agenti.

---

## Cosa non ho potuto verificare

- Ricavi di TollBit, ProRata, Firecrawl, Parallel, Browserbase, SerpApi: non trovati in nessuna pagina letta.
- Il ricavo di micro1 (oltre 1 mld $) è detto dall'azienda [Z2049 r.137]; quello di Polyshares è detto dal fondatore
  in un podcast [Z2043 r.72]. La recensione di Polyshares [Z2050] potrebbe essere scritta per affiliazione: lo dice la
  pagina stessa ("we may earn a commission").
- Se l'art. 43-bis e il regolamento AGCOM si applichino alle API di ricerca per agenti senza pubblicità: non verificato.
- I requisiti dell'art. 8 del d.lgs. 35/2017 per le entità di gestione indipendente: non letti (Normattiva non
  risponde, Z2053 letta in parte).
- Se rivendere i dati del Registro Imprese richieda un contratto con InfoCamere che faccia da difesa: non verificato.
- Qualità di Exa, Tavily e altri su domande in italiano: nessuna misura pubblica trovata.
- Se i laboratori comprino archivi di aziende in italiano, e a che prezzo: nessuna fonte.
- Un provvedimento del Garante sulla vendita di archivi aziendali per addestrare l'AI: non trovato.
- Il periodo del ricavo medio per cliente di Openapi (55,2 €): non scritto [Z2018 r.152].
- Nessun contatto con clienti o venditori (escluso dalle regole).

## Classifica delle coppie che passano il filtro 1

**Nessuna passa per noi.** Motivo comune: nell'area "dati per agenti" la difesa vera esiste (rete di dispositivi di
Bright Data, rete di esperti di Handshake e Surge, licenze esclusive dei broker di dati aziendali), ma si costruisce
con anni di rete o con capitale, e noi non abbiamo né l'una né l'altro. Le API di ricerca e scraping, invece, si
copiano con codice (14 venditori nello stesso benchmark [Z2022]).

Le due più vicine, in ordine, da non dare per chiuse (non ritirate, solo non passano oggi):
1. **Licenze di contenuti + editori italiani (C1)**: unica con una difesa da regole presente fin dall'inizio
   (art. 43-bis, procedura AGCOM, conferma della Corte UE [Z2042, Z2028]), ma non esclusiva e senza ricavi provati
   per l'intermediario (punto 2 mancante).
2. **Dati operativi di aziende non in inglese (B2)**: difesa forte (licenze esclusive perpetue [Z2050]) e angolo
   provato dalle pagine dei compratori (solo inglese, USA prima [Z2048 r.53]); cade per capitale, per le regole del
   Garante sulla posta dei dipendenti [Z2052] e per domanda non provata in altre lingue.
