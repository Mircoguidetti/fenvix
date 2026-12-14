# Z3 – Sicurezza, governance e regole per agenti AI (giro Z, 14/12/2026)

**Pagine lette per intero (30):** Z3003, Z3008, Z3009, Z3010, Z3014, Z3015, Z3016, Z3019, Z3020, Z3022, Z3025,
Z3026, Z3027, Z3028, Z3031, Z3032, Z3033, Z3036, Z3037, Z3038, Z3039, Z3041, Z3042, Z3043, Z3044, Z3050, Z3051,
Z3052, Z3053, più H3007 (riletta per intero). Note: in Z3016 e Z3044 ho saltato solo le righe di menu; Z3041 e Z3042 hanno
le prime ~280 righe di menu identiche a Z3008 (controllato con `diff`), lette una volta; Z3022 è il testo del § 393
SGB V più l'indice del codice.

**Lette in parte (5), dichiarato:** Z3004 (10-Q SentinelOne, 5.329 righe: letta la nota 4 "Acquisitions", r.660-750);
Z3006 (regolamento ACN notificato alla UE: letto tutto il testo degli articoli r.1-1062; degli allegati solo
l'Allegato 4 sez. 2-8 e un pezzo dell'Allegato 3, r.4330-4380 e 4570-4942); Z3011 (10-K Palo Alto: nota acquisizioni
r.3930-4000); Z3029 (legge 132/2025: art. 5 e 14); Z3030 (bozza linee guida AgID sul procurement di IA: indice e
§3.6-3.7, r.1-60 e 1465-1960). Z3045 (Google e ACN) scaricata e **non letta**: non la uso.

**Bloccate o vuote (18):** Z3001 (regolamento ACN definitivo, errore di rete), Z3002 (FAQ ANSSI SecNumCloud, vuota),
Z3005 (Agenda Digitale, a pagamento), Z3007, Z3023, Z3024 (referenziale SecNumCloud 3.2, 404), Z3012 e Z3013 (studi
legali francesi, 403), Z3017 (Scaleway, 403), Z3018 e Z3034 (gesetze-im-internet.de, errore di rete), Z3021 (prezzi
Lakera, vuota), Z3035 (AWS Marketplace, vuota), Z3040 (Noma, 403), Z3046 e Z3047 (GitHub, rifiutato dal proxy),
Z3048 e Z3049 (PyPI, vuote).

**Ricerche usate:** 23 su 40. Calcoli: `calcoli/Z3_calcoli.py` → `Z3_calcoli.out`; rifatti in
`calcoli/Z3_calcoli.awk` → `Z3_calcoli_awk.out` partendo dalle singole voci dei bilanci (i numeri coincidono).

**Lavoro già fatto e riusato:** H3 aveva già visto questo mercato ("debole: si consolida dentro i grandi della
sicurezza", temi/H3-mercati-ai-nuovi.md r.47 e r.51). H3013 (SentinelOne–Prompt) era bloccata: ora il prezzo c'è da
Z3004. H3012 (comunicato Check Point–Lakera) e H3040 (Palo Alto–Protect AI) non davano prezzi: ora ci sono da Z3010
e Z3011.

---

## Cosa vendiamo e a chi (una riga, vale per tutto il file)

Un controllo per agenti AI (lista delle azioni permesse, blocco delle iniezioni nei prompt, registro delle azioni,
pulsante di arresto) **venduto come servizio cloud qualificato** a chi per legge può comprare solo servizi cloud
qualificati: PA italiana (qualifica ACN), sanità tedesca (attestato C5), Stato francese per dati sensibili
(SecNumCloud). Ogni numero fuori da questa riga non conta.

---

## Risultato in breve

- **Prodotti da milioni, con soldi provati:** Protect AI pagata 634,5 M$ da Palo Alto [Z3011 r.3939-3948]; Prompt
  Security 159,3 M$ da SentinelOne [Z3004 r.676-701]; Lakera circa 190 M$ di cassa netta da Check Point [Z3010
  r.213]; Vanta 400 M$ di ARR (CEO, 8/12/2026) [Z3009 r.22]; Snyk 326 M$ di ARR (stima Sacra) [Z3037 r.83].
- **Filtro 1 sui prodotti così come sono: cadono tutti.** Il guardrail per LLM esiste già gratis e open source
  (Promptfoo: "Free Forever", con guardrail e red teaming [H3007 r.12, r.50]); SentinelOne stessa dà alla
  tecnologia di Prompt una vita utile di **2 anni** e alle relazioni con i clienti solo 1,6 M$ (1% del prezzo)
  [Z3004 r.725-732; `Z3_calcoli.out` §1]. Vanta, Snyk, Credo AI: codice e contenuti.
- **Coppie che passano il filtro 1 (difesa = regola, provata con fonti), tutte e tre "deboli":**
  1. guardrail per agenti + **sanità tedesca** (C5 obbligatorio per legge, § 393 SGB V);
  2. guardrail per agenti + **PA italiana** (qualifica ACN obbligatoria per i servizi cloud alla PA);
  3. guardrail per agenti + **Stato francese, dati sensibili** (SecNumCloud; esclude per legge i fornitori con
     soci fuori UE oltre il 24%/39%).
  "Deboli" per tre motivi uguali per tutte: (a) la regola ferma anche noi, non solo i copiatori; (b) vale per i
  servizi **cloud**: un software installato in casa dal cliente non ne ha bisogno [deduzione dal testo delle norme,
  Z3006 art.1 lett. q-r, Z3022 c.1]; (c) i grandi possono qualificarsi anche loro (ACN e C5 non escludono gli
  americani: Zoom e Salesforce sono qualificati ACN [Z3044 r.316, Z3016 r.49-50]).

---

## Le schede, una per prodotto

### 1. Lakera / Prompt Security / Protect AI (guardrail e sicurezza a runtime per LLM e agenti)

1. **Filtro 1.** Copiare il prodotto: codice e qualche settimana o mese [stima]: le parti di base sono open source e
   gratis (Promptfoo: guardrail, red teaming, "Run locally or self-host" [H3007 r.12, r.50-60]). La difesa vera di
   Lakera sono i dati: "Gandalf's 80 million-plus adversarial patterns" [H3012 r.190] — arrivati dopo il successo
   del gioco Gandalf, cioè con la scala: per noi non conta (lezione del giro W). **Cade, come prodotto.** Ma esistono
   angoli dove una regola protegge fin dal primo giorno: sono le coppie A, B, C sotto.
2. **Ricavi dimostrati:** solo prezzi di acquisto, nessun ricavo pubblico.
   - Protect AI: 634,5 M$ (607,4 cassa + 27,1 premi), 22/7/2025, 10-K Palo Alto [Z3011 r.3939-3948].
   - Prompt Security: 159,3 M$ (133,6 cassa, azioni, opzioni, trattenuta), 5/9/2025, 10-Q SentinelOne [Z3004
     r.676-701]. Relazioni con i clienti valutate 1,6 M$; impatto pro forma "not material" [Z3004 r.725-746]:
     **i ricavi di Prompt erano piccoli** [deduzione].
   - Lakera: "approximately $190 million net cash consideration", Q4 2025, Check Point [Z3010 r.213].
   - Prezzo per cliente: contratto mediano Lakera 175.000 $/anno, ma da 5 contratti riportati da terzi (Vendr via
     CostBench), **non verificabile** [Z3036 r.163]; Prompt Security 0-80.000 $/anno [Z3036 r.201].
3. **Angolo servito male:** chi può comprare solo cloud qualificato (coppie A-C). Prova dalle pagine del prodotto:
   il trust center di Lakera elenca per i suoi prodotti ISO 27001:2022, SOC 2 Type 2, HIPAA, CSA, CCPA, GDPR; il C5
   appare solo come parte del "broader compliance program" di Check Point "available upon request", senza dire per
   quale prodotto; ACN e SecNumCloud non sono nominati [Z3020 r.19-35, r.91-100]. Non dimostra che Lakera non abbia
   il C5 (può averlo tramite Check Point): **non verificato**.
4. **Disponibilità a pagare:** vedi le coppie.
5. **Motivo per essere scelti:** vedi le coppie.
6. **Cosa lo chiude:** il prodotto base è gratis open source [H3007]; i grandi lo vendono in pacchetto (Check Point
   ha già un portafoglio "AI Agent Security / Workforce AI Security / AI Red Teaming" [Z3020]).

#### Coppia A – guardrail per agenti + sanità tedesca (C5) — **passa il filtro 1, debole**

1. **Filtro 1.** La legge: chi cura i pazienti, le casse malattia e **i loro responsabili del trattamento** possono
   trattare dati sanitari in cloud solo con "ein aktuelles C5-Testat" [Z3022 r.34-37], e solo se chi tratta i dati
   ha una sede in Germania ("Niederlassung im Inland") [Z3022 r.33]. Dal 1/7/2025 serve il Typ 2; per un sistema
   messo in commercio dopo il 30/6/2025 basta il Typ 1 per i primi 18 mesi, poi il Typ 2 [Z3022 r.41]. Il Typ 2
   verifica i controlli "über mindestens sechs, oft sogar zwölf Monate" [Z3015 r.138; anche Z3031 r.108].
   Costi: analisi 5-25 mila €, consulenza 20-60 mila €, attestato 40-120 mila €; un piccolo senza ISMS "über
   200.000 €" [Z3015 r.149-159]. **Per copiarlo servono:** sede in Germania, un attestato C5 Typ 1 (mesi, 45-145
   mila € senza consulenza), poi il Typ 2 entro il mese 19 [`Z3_calcoli.out` §3-4]. Non sono settimane. Che un
   gateway di guardrail che vede i prompt con dati di pazienti sia un "Auftragsdatenverarbeiter" in cloud è una mia
   lettura della norma [deduzione, non verificata con BSI o BMG].
2. **Ricavi del prodotto originale:** quelli della scheda 1 (solo prezzi di acquisto).
3. **Angolo servito male:** il problema c'è: negli ospedali "Auf dem Smartphone von Assistenzärzten läuft ChatGPT
   schon länger. Nicht genehmigt, nicht dokumentiert, kein Audit-Trail" [Z3032 r.13] (articolo di SAP, che vende
   un'alternativa: è una fonte interessata). Che Lakera/Prompt/Protect AI abbiano un C5 per i loro prodotti: non
   dichiarato sulle pagine lette [Z3020]. DeepL (un'AI, non un guardrail) ha il C5 Typ 2 dall'agosto 2025 [Z3015
   r.161-163; Z3031].
4. **Disponibilità a pagare:** fondo pubblico KHZF fino a 4,3 mld € per la digitalizzazione degli ospedali, che
   finanzia anche "Maßnahmen zur IT-Sicherheit" [Z3033 r.99-104]; le domande andavano presentate entro il 2021
   [Z3033], quindi **non sono soldi disponibili oggi** [deduzione]. Quanto spende un ospedale per la sicurezza
   dell'AI: **non trovato**. Prezzo di mercato di un guardrail: 80-175 mila $/anno (debole, Z3036). Un contratto da
   175 mila ripagherebbe il C5 (45-205 mila €) in 0,26-1,17 anni [`Z3_calcoli.out` §4].
5. **Motivo per essere scelti (non il prezzo):** l'unico guardrail per agenti che l'ospedale può usare in cloud senza
   violare il § 393, con sede in Germania e il registro delle azioni dell'agente pronto per il revisore.
   Perché i grandi non lo fanno: **non provato** (Check Point ha un C5 per qualche prodotto [Z3020 r.19]).
6. **Cosa lo chiude:** (a) l'ospedale installa un guardrail in casa (open source [H3007]) e il § 393, che parla di
   cloud, non si applica [deduzione]; (b) Check Point estende il suo C5 a Lakera; (c) Vanta vende già il percorso
   C5:2026 e lo rende più veloce per chiunque [Z3041; Z3042 r.450]; (d) servono una sede tedesca e 45-205 mila € prima
   del primo cliente: per un fondatore solo senza esperti pagati è il rischio pratico maggiore [deduzione].

#### Coppia B – guardrail per agenti + PA italiana (qualifica ACN) — **passa il filtro 1, la più debole delle tre come difesa, la più fattibile per noi**

1. **Filtro 1.** Le PA migrano dati e servizi solo verso servizi cloud "adeguati" o "qualificati" [Z3006 r.528-535,
   art.9]; i servizi qualificati QC1-QC4 servono secondo la classe dei dati (ordinari, critici, strategici)
   [Z3006 r.837-843, art.17]. Per QC1 un privato deve avere ISO 27001 con estensioni 27017 e 27018 (o CSA STAR
   livello 2) e un'autocertificazione ISO 9001 [Z3006 r.4590-4600]; un SaaS deve girare su un IaaS/PaaS già
   qualificato (catena di qualificazione) [Z3006 Allegato 4 §2.2, r.~4580-4590]; QC3 aggiunge ISO 22301, ISO 20000 e
   CSA STAR 2 certificati; QC4 chiavi solo del cliente (HYOK) e elenco del personale [Z3006 Allegato 4 §4-5]. L'ACN
   decide entro 60 giorni, +30, +30 nei casi complessi, con pause quando chiede documenti [Z3006 r.883-905]; la
   qualifica dura al massimo 24 mesi [Z3006 r.915]. Caso reale: Salesforce chiede il QC2 a gennaio 2024 e lo ottiene a
   marzo 2024 [Z3016 r.49-50]. **Per copiarlo servono:** certificati ISO (costo ISO 27001: 10-18 mila € + 4-7 mila €
   l'anno [Z3015 r.159]; il revisore Schellman descrive due fasi, la seconda con registri che provano che i controlli
   funzionano [Z3053], ma non dà un numero di mesi: **cercato, non trovato**) + 2-5 mesi di esame ACN [`Z3_calcoli_awk.out` §3]. Più di
   "qualche settimana", ma è un tempo, non un'esclusiva: Zoom (USA) è qualificata dal 12/12/2022 [Z3044 r.316].
   Attenzione: Z3006 è la bozza notificata alla UE (con "XXX" al posto delle date); il testo adottato il 27/6/2024
   (Regolamento n. 21007, citato da AgID [Z3030 r.~363]) non l'ho letto (Z3001 bloccata).
2. **Ricavi del prodotto originale:** quelli della scheda 1.
3. **Angolo servito male:** la bozza AgID sul procurement di IA chiede proprio quello che fa un guardrail per agenti:
   "lista delle operazioni autorizzate … l'agente non potrà eseguire operazioni non esplicitamente previste",
   "controllo di emergenza e ripristino", registro automatico degli eventi, e cita la "Prompt injection" tra i rischi
   degli agenti [Z3030 r.1667, r.1875-1880]; e dice che questi requisiti "devono essere tradotti in obblighi
   contrattuali, criteri di valutazione in gara" [Z3030 r.1587]. È una **bozza in consultazione** (marzo 2026), non un
   obbligo. Che Lakera/Prompt/Protect AI siano nel catalogo ACN: il catalogo non si legge senza login [Z3019]; Lakera
   non nomina ACN [Z3020]: **non verificato**.
4. **Disponibilità a pagare:** 45 enti centrali con 120 progetti di IA, valore medio per progetto circa 3,2 M€,
   comprati soprattutto con Consip e MePA [Z3052 r.39, r.335 e §procurement]. Un comune capoluogo ha avuto 0,97 M€
   PNRR per la cybersicurezza [Z3039]. **Contro:** la legge sull'IA dice che le PA si adeguano "con le risorse umane,
   strumentali e finanziarie disponibili a legislazione vigente" [Z3029 r.667]: nessun soldo nuovo. Quanto spende la
   PA per la sicurezza degli agenti oggi: **non trovato**.
5. **Motivo per essere scelti (non il prezzo):** un controllo per agenti già qualificato ACN, in italiano, che produce
   le prove che chiedono le linee guida AgID (lista delle azioni, arresto, registro) da allegare alla gara.
   Perché i grandi non lo fanno: **non provato**; possono qualificarsi (Zoom, Salesforce lo hanno fatto).
6. **Cosa lo chiude:** (a) software installato in casa sull'infrastruttura già qualificata della PA (es. Polo
   Strategico Nazionale): non è un "servizio cloud" da qualificare [deduzione]; (b) le linee guida restano bozza;
   (c) nessun budget nuovo [Z3029 r.667]; (d) i grandi chiedono la qualifica in 2-5 mesi.

#### Coppia C – guardrail per agenti + Stato francese, dati sensibili (SecNumCloud) — **passa il filtro 1 con la difesa più forte, ma non è fattibile per noi all'inizio**

1. **Filtro 1.** Per le amministrazioni dello Stato con dati sensibili un servizio SecNumCloud è obbligatorio
   [Z3026 r.101-112]; per i privati che ospitano certi dati sensibili dello Stato è obbligatorio dall'agosto 2026
   [Z3028 r.63]. Requisiti: soci fuori UE al massimo 24% da soli e 39% insieme, nessun veto, sede e infrastruttura in
   Europa [Z3027 r.83-85]; "une entreprise dont la maison mère relève du CLOUD Act ne peut être qualifiée en direct"
   [Z3026 r.262]. Tempo: "18 à 30 mois" [Z3026 r.260]; Free Pro "plus de 30" [Z3028 r.60]. **Per copiarlo servono
   18-30 mesi e un'azienda con soci UE**: è la difesa più forte trovata, ed è strutturale contro Check Point
   (Israele), SentinelOne e Palo Alto (USA) [deduzione dalle regole sui soci; sono tutte società fuori UE].
2. **Ricavi del prodotto originale:** quelli della scheda 1.
3. **Angolo servito male:** i grandi del guardrail non possono qualificarsi in diretta [Z3026 r.262]. Però NumSpot
   (Bouygues Telecom, Docaposte, Dassault Systèmes) vende già una piattaforma IA con "orchestration et gouvernance …
   contrôle des flux, des logs, de la gestion des accès" in ambiente SecNumCloud, in attesa della propria qualifica
   [Z3051 r.45-46].
4. **Disponibilità a pagare:** lo Stato ha comprato 55 M€ da fornitori SecNumCloud francesi tramite UGAP [Z3050
   r.50-52]; le offerte SecNumCloud costano il 20-50% in più delle americane [Z3026, FAQ]. Spesa per la sicurezza
   degli agenti: **non trovata**.
5. **Motivo per essere scelti:** l'unico controllo per agenti qualificato SecNumCloud (se lo fossimo).
6. **Cosa lo chiude:** 18-30 mesi e centinaia di requisiti con un valutatore pagato prima del primo euro: per un
   fondatore solo e senza esperti pagati non è fattibile all'inizio [deduzione]; NumSpot c'è già [Z3051].

### 2. Vanta / Drata per l'AI (conformità automatica: ISO 42001, AI Act, NIS2, DORA, C5)

1. **Filtro 1.** Codice + contenuti (mappe dei controlli) + integrazioni. La difesa di Vanta ("400+ integrations",
   rete di revisori [Z3008 r.~314]) è arrivata con la scala. Un angolo nuovo (es. "Vanta per la qualifica ACN", che
   Vanta non elenca [Z3042: 40 schemi, c'è BSI C5, ISO 27017/27018/22301/9001, EU AI Act, DORA; non ACN, non
   SecNumCloud]) si copia in settimane o mesi: i requisiti ACN sono pubblici [Z3006]. **Cade.**
2. **Ricavi:** 400 M$ ARR (CEO, 8/12/2026) [Z3009 r.22]; 300 M$ e 16.000 clienti ad aprile 2026 [Z3008 r.335];
   circa 18.750-20.000 $ per cliente l'anno [`Z3_calcoli.out` §2]. Drata ">100 M$ ARR" a febbraio 2025 (riportato da
   Dealroom) [Z3009].
3-6. Non approfondito: cade al filtro 1. Nota: Vanta vende già il C5:2026 [Z3041], quindi abbassa la barriera della
   coppia A per chiunque.

### 3. Snyk per il codice scritto dagli agenti

1. **Filtro 1.** Codice; categoria "crowded & commodified" con GitHub, Wiz, Palo Alto, CrowdStrike che lo mettono
   in pacchetto [Z3037]. **Cade.** Nessun angolo con una regola trovato.
2. **Ricavi:** 326 M$ ARR a febbraio 2026, +7% (stima Sacra) [Z3037 r.83].

### 4. Zenity, Noma (sicurezza della postura degli agenti)

1. **Filtro 1.** Codice. **Cade** come prodotto; gli angoli sono gli stessi di A-C.
2. **Ricavi:** nessun numero. Zenity "has tripled revenue in each of the past two years" (dichiarazione
   dell'azienda) e 125 M$ raccolti [Z3038 r.~45]: soldi raccolti, non ricavi. Noma: pagina bloccata (Z3040).

### 5. Credo AI e governance per AI Act / ISO 42001

1. **Filtro 1.** Modelli di documenti e flussi di lavoro: codice. Vanta copre già ISO 42001, EU AI Act e NIST AI RMF
   [Z3042 r.~370]. **Cade.** Ricavi di Credo AI: non pubblici (H3026 bloccata nel giro H).

### 6. DORA come difesa per vendere alle banche

1. **Filtro 1.** L'art. 30 chiede clausole scritte nel contratto (posizione dei dati, audit, uscita, supporto
   negli incidenti) [Z3043 r.422 e seguenti]; **nessuna certificazione** da ottenere. Qualsiasi fornitore può firmare
   quelle clausole. **Non è una difesa.**

---

## Cosa non ho potuto verificare

- Il testo **definitivo** del regolamento ACN (Z3001 bloccata): ho letto la bozza notificata alla UE (Z3006).
- Quanto tempo serve per ottenere ISO 27001/27017/27018 da zero (prerequisito del QC1): cercato (1 ricerca, letta
  Z3053 di un revisore accreditato): descrive fasi e registri richiesti, nessun numero di mesi.
- Se Lakera, Prompt Security, Protect AI, Zenity sono nel catalogo ACN o hanno un C5 per i loro prodotti: il
  catalogo ACN richiede login (Z3019); il trust center Lakera non lo dice (Z3020).
- Se un gateway di guardrail che vede i prompt è "responsabile del trattamento in cloud" ai sensi del § 393 SGB V,
  e se un software installato in casa sfugge davvero all'obbligo C5 e alla qualifica ACN: è una mia lettura.
- La regola del 24%/39% viene da un giornale (Z3027), non dal referenziale ANSSI (Z3007, Z3024 bloccate).
- I tempi SecNumCloud (18-30 mesi) vengono da un giurista e da un giornale (Z3026, Z3028), non dall'ANSSI.
- I costi C5 sono di un articolo di ingenieur.de (Z3015), non di un revisore.
- Il prezzo mediano Lakera (175 mila $) viene da 5 contratti riportati da terzi (Z3036): non verificabile.
- Quanto spendono davvero ospedali tedeschi, PA italiana e Stato francese per la sicurezza degli agenti AI.
- I ricavi di Lakera, Prompt, Protect AI, Zenity, Noma: nessuno è pubblico.

## Classifica delle coppie che passano il filtro 1

1. **Guardrail per agenti + sanità tedesca (C5).** Obbligo di legge chiaro con date e sanzione (il trattamento non
   è "zulässig") [Z3022], barriera di mesi e 45-205 mila € [Z3015], sede in Germania; debole perché il software in
   casa e il C5 di Check Point possono aggirarla.
2. **Guardrail per agenti + PA italiana (ACN).** Obbligo di legge [Z3006] e linee guida AgID che chiedono proprio
   lista delle azioni, arresto e registro [Z3030]; la più fattibile per noi (2-5 mesi di esame dopo i certificati
   ISO); debole perché non esclude nessuno (Zoom, Salesforce qualificate) e la legge non dà soldi nuovi [Z3029 r.667].
3. **Guardrail per agenti + Stato francese (SecNumCloud).** Difesa più forte (18-30 mesi, esclude i soci fuori UE)
   [Z3026, Z3027]; ultima perché ferma anche noi per 1,5-2,5 anni e NumSpot è già lì [Z3051].

Nessuna delle tre ha una spesa provata per la sicurezza degli agenti nell'angolo: è il buco principale.
