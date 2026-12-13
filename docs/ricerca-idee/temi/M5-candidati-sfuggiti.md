# M5 - Candidati sfuggiti (giro 8)

Ricercatore: prefisso M5. Data: 13/12/2026. Stato: **non ancora passata da gstack né dal revisore esterno** (lo fa la sessione principale).

## Cosa ha verificato / cosa NON ha verificato

- **Pagine lette per intero (53):** M5002, M5003, M5005, M5006, M5008, M5009, M5011, M5012, M5013, M5014, M5015, M5017, M5018, M5019, M5020, M5021, M5022, M5023, M5024, M5026, M5028, M5029, M5030, M5031, M5032, M5033, M5034, M5036, M5041, M5042, M5046, M5047, M5049, M5054, M5056, M5058, M5061, M5067, M5068, M5070, M5071, M5072, M5075, M5076, M5078, M5079, M5080, M5081, M5082, M5083, M5084, M5085, M5086.
- **Lette in parte (muro a pagamento):** M5040 (Bloomberg, acqua in Georgia), M5064 (Climate Home).
- **Bloccate (24):** M5001 (403), M5004 (403), M5007 (403), M5010 (403), M5035 (403), M5037 (403), M5038 (403), M5039 (429), M5043 (403), M5044 (403), M5045 (403), M5048 (404), M5050 (403), M5055 (403), M5059 (403), M5060 (404), M5062 (404), M5063 (404), M5065 (nessuna risposta), M5066 (403), M5069 (403), M5073 (403), M5074 (403), M5077 (testo binario illeggibile).
- **Scaricate ma non lette e non usate:** M5016, M5025, M5027, M5051, M5052, M5053, M5057.
- **Ricerche WebSearch usate:** 27 su 40.
- **Calcoli:** `calcoli/M5_cbam_risparmio.py`, `.awk`, `.py.out`, `.awk.out`; `calcoli/M5_nl_tariffa.py`, `.awk` e uscite. Le due versioni danno gli stessi numeri. La versione awk all'inizio aveva un errore (supponevo che le quote gratuite si annullassero); il confronto con Python lo ha trovato e l'ho corretto.
- **NON verificato:**
  - il benchmark EAF (0,038 + 0,065) sul testo del Regolamento di esecuzione 2025/2620: viene da M5061 e M5078, siti editoriali;
  - quanti dichiaranti italiani ci sono;
  - se gli importatori pagherebbero una percentuale;
  - se la Commissione proroga la scadenza del 30/9/2027;
  - i prezzi dei software CBAM non pubblicati.
- **Pagine poco affidabili:**
  - M5013 (Disability World) contraddice Taylor Wessing (M5014) sull'autorità tedesca e sulle multe: non l'ho usata per i numeri;
  - cbamguide.com (M5046, M5061, M5078, M5082) riceve commissioni di segnalazione dai fornitori: cita i regolamenti con precisione, ma i numeri di mercato di quel sito vanno presi come dati di un sito editoriale.

## Cosa c'era già nel registro (non riproposto)

- Energia e connessioni dei data center in Italia (C).
- ViDA, CSRD, cloud UE e CER (H4).
- AI Act (F7).
- E-fattura in Francia e Belgio (F5).
- Filiera dei data center e trasformatori: "No" (K3 #10).
- Patch, memoria a livelli KVM, backport CRA, Fenvix.

Nel registro **non** c'erano CBAM, congestione di rete NL, EAA, EUDR, BESS Italia, coda di connessione USA e Germania.

## Panoramica (avvocato del diavolo, poi difensore)

| Tema | Verdetto | Motivo breve |
|---|---|---|
| **A. CBAM, importatori italiani di acciaio e cemento** | **Regge con condizioni** | Il risparmio si misura contro una base pubblica (i valori predefiniti). L'Italia è il primo importatore UE. Nessun concorrente trovato vende a percentuale. Ma il risparmio dipende dai dati verificati del fornitore, non dal nostro software. |
| **B. Congestione di rete NL (contratti non-firm e di gruppo)** | **Debole, regge solo con condizioni** | Problema enorme (14.000 aziende in attesa), ma il mercato è affollato, c'è una piattaforma pubblica e aperta e il risparmio per sito è piccolo (circa 35 k€/anno su 1 MW). |
| C. EAA (accessibilità) | Debole | Vende conformità, non risparmio; multe piccole [M5014, M5015]. |
| D. EUDR | Debole | Conformità; scadenza 30/12/2026 e 30/6/2027, obblighi a valle semplificati [M5028]. |
| E. BESS Italia e MACSE | Non approfondito (corretto dopo la revisione: il "cade" non era provato) | Le fonti lette (M5009, M5011, M5012) mostrano un mercato con molti ottimizzatori e ricavi in calo (MACSE a circa 13 k€/MWh/anno), ma non dicono che servano licenze o solidità finanziaria; resta da approfondire. |
| F. Coda di connessione USA | Debole | Si vende alle utility; sovvenzioni DOE ai concorrenti [M5002, M5003]. |
| G. Germania, connessioni "first ready" | Non valutabile ora | 574 GW di richieste di batterie, ~15% accettate [M5033, M5034]; è il gestore di rete a decidere, non c'è un risparmio per il cliente. |
| H. HBM e memoria | Fatto nuovo per il candidato 1 del memo | IDC: la scarsità dura oltre il 2027 in alcuni segmenti [M5036 r.148]. |
| I. Acqua dei data center, trasformatori, tecnici | Non approfondito | Fonti bloccate, temi hardware; K3 aveva già dato "No". |

---

## A. CBAM: ridurre il costo dei certificati degli importatori italiani

**Cosa vendiamo e a chi (una riga):** un software che, per ogni importatore italiano di acciaio, cemento e alluminio sopra le 50 t, calcola il costo CBAM di ogni fornitore e di ogni codice merce, raccoglie i dati verificati dei fornitori (portale O3CI) e sceglie a chi comprare per pagare meno certificati. Pilot a prezzo fisso, poi una percentuale del risparmio contro la base pubblica dei valori predefiniti.

**I fatti che rendono il tema nuovo e urgente:**

- **Date:**
  - fase definitiva dal 1/1/2026;
  - vendita dei certificati dal 1/2/2027;
  - prima dichiarazione e restituzione dei certificati il 30/9/2027 [fonte: M5082, "submits the declaration due September 30, 2027, buys certificates from February 1, 2027"].
- **Multa:** "EUR 100 per certificate not surrendered" [fonte: M5082].
- **Il predefinito costa sempre di più:**
  - maggiorazione sui valori predefiniti: 10% nel 2026, 20% nel 2027, 30% dal 2028;
  - fattore CBAM: 97,5% nel 2026 [fonte: M5082, "10% in 2026, 20% in 2027 and 30% from 2028"].
- **Prezzo del certificato:** 82,32 €/tCO₂ nel Q3 2026 [fonte: M5082].
- **L'Italia è il primo Stato UE per importazioni CBAM:** 19,61 mld € e 23,02 Mt nel 2025, il 17,6% del valore UE [fonte: M5046]. Questi dati vengono da un sito editoriale che li ricava da Eurostat Comext.
- **Il collo di bottiglia della verifica, fatto nuovo dell'autunno 2026:**
  - EURANIMI: "emissions verification at non-EU production facilities can only begin from January 2027 onward, effectively compressing global certification activities into an eight-to-nine-month window";
  - sempre EURANIMI: il costo "may range between €0-100/mt when verified emissions are accepted but could rise to €600-800/mt if default values apply";
  - EURANIMI chiede di spostare la scadenza al 31/12/2027 [fonte: M5083].
  - La cifra 600-800 €/t è dell'associazione e non dice su quale merce. Il mio calcolo sulle barre turche dà 121,52 €/t nel 2027 (sotto).
- **ICC:** "importers can pay two to four times more than their real emissions would justify, because too few accredited verifiers" [fonte: M5071].
- **Verificatori:**
  - Accredia ha accreditato Bureau Veritas Italia e SGS ICS Italia il 6/10/2026;
  - "no Turkey-established body is confirmed as accredited as of October 12, 2026";
  - nel primo anno la visita in sito è obbligatoria [fonte: M5082].
- **Turchia:**
  - costo stimato con i valori predefiniti: circa 1,7 mld € nel 2026, fino a 2,3 mld € nel 2027;
  - "an efficient plant can come in well below its country's default";
  - più di 800 impianti già riportano le emissioni con un sistema di misura e verifica [fonte: M5081].
  - Hasçelik ha completato una pre-verifica con SGS [fonte: M5086].

**Calcolo** (`calcoli/M5_cbam_risparmio.py` e `.awk`, stessi risultati):

| Merce | Anno | Costo con predefinito €/t | Risparmio con dato effettivo €/t |
|---|---|---|---|
| Barre e vergella turche 7213/7214 | 2026 | 99,70 (uguale a M5082) | 66,80 (e = 0,5) - 83,27 (e = 0,3) |
| idem | 2027 | 121,52 | 88,42 - 104,88 |
| idem | 2030 | 189,38 | 152,59 - 169,05 |
| Clinker turco (dato dell'associazione 0,88) | 2026 | 74,22 (uguale a M5082) | 55,24 |
| idem | 2027 | 87,20 | 66,84 |

- **Ipotesi:**
  - prezzo costante a 82,32 €;
  - emissioni effettive EAF (forno elettrico) tra 0,3 e 0,5 t/t: ipotesi mia, ordine di grandezza da M5061 e M5078;
  - benchmark EAF da M5061 e M5078, non verificato sul testo legale.
- **Cliente tipo, acciaio, 2027:**
  - 5.000 t → risparmio 442.079 €; una quota del 15-20% vale 66-88 k€/anno;
  - 15.000 t → 1,33 M€ di risparmio; quota 199-265 k€.
- **Insieme del risparmio in Italia (pool), solo ipotesi:** da 92 a 621 M€/anno, se il 10-30% delle 23,02 Mt ha un divario sfruttabile di 40-90 €/t. È un'ipotesi, non un dato.

### 1. Concorrenti

- **Software:** 39 venditori elencati; 9 pubblicano un prezzo (M5058 r.53; M5056 r.52, che però a r.297 si contraddice con "28 of 39"): per gli importatori UE da 0 a 2.990 €/anno (M5056 r.198, 296; M5058 r.471); i prezzi in sterline sono di strumenti pensati anche o solo per il CBAM del Regno Unito: CBAMable, spazio di lavoro per spedizionieri che servono importatori UE e UK, fino a 999 GBP al mese (M5056 r.118; M5058 r.132); Oportax, solo CBAM UK per importatori, 200-850 GBP al mese (M5058 r.287, 486); CBAMBOO 9-19 k€ (M5056 r.219) [fonte: M5056, M5058]. Alcuni esempi:
  - Dubrink 1.990/2.990 €;
  - CbamTrack 79-199 €/mese;
  - CBAMDesk 145 €/mese;
  - Carbon Glance 2.500 €;
  - CarbonChain 2.500 $ per sito;
  - CBAMBOO 9-19 k€ (dato riportato da terzi) [M5056].
- **Grandi aziende:**
  - SAP Green Ledger e Footprint Management [M5047];
  - Greenly suggerisce fornitori a basso carbonio [M5049];
  - Fastmarkets ha un calcolatore di costo per origine e codice merce [M5081].
- **Consulenti e verificatori:**
  - pre-verifica di SGS [M5085]; TÜV, Bureau Veritas, 7 consulenti in Turchia [M5082];
  - "No provider on this page publishes a fee for CBAM work" [M5082].
- **Prezzo a percentuale:** in nessuna pagina letta c'è un prezzo a percentuale del risparmio. Ho fatto una sola ricerca su "success fee" e non ha trovato nulla. **Perché probabilmente non lo fanno** [deduzione]:
  - i venditori di software vendono la *conformità* (riempire la dichiarazione), non la scelta del fornitore;
  - i verificatori non possono legarsi al risultato, perché devono restare indipendenti: M5082 chiede di separare chi consiglia da chi verifica.
  - Non è dimostrato che nessuno lo faccia.
- **Soldi raccolti dai concorrenti:** non li ho trovati per il CBAM (non cercati a fondo).

### 2. Il cliente se lo fa in casa?

- **Avvocato del diavolo:**
  - il calcolo base è un foglio Excel;
  - la Commissione dà gratis un registro con il controllo dei dati (DRMC) e il portale O3CI, da cui l'importatore "can automatically populate" i dati del fornitore [fonte: M5084];
  - i software a 2-3 k€/anno coprono la dichiarazione.
- **Difensore:**
  - il lavoro difficile non è la dichiarazione ma *decidere da chi comprare*, mettendo insieme fornitore, impianto, percorso produttivo, stato della verifica, rischio di finire sul predefinito e clausole di contratto;
  - EURANIMI dice che oggi i contratti 2026-2027 si firmano "without certainty regarding final carbon adjustment costs" [M5083];
  - molti importatori sono piccoli: secondo Assofermet circa 450 aziende, e chiede di alzare la soglia a 500 t [M5075, M5076]. Una piccola azienda non ha chi fa questo lavoro.
- **Rischio vero:** i grandi gruppi (acciaierie che comprano semilavorati) lo fanno in casa o con SAP.

### 3. Chi paga, chi firma, quanto vale

- **Chi paga:** il dichiarante CBAM autorizzato, cioè l'importatore o il suo rappresentante doganale indiretto [M5082].
- **Chi firma:** probabilmente il direttore acquisti o il responsabile amministrativo [deduzione, non verificato].
- **Quanto vale:** 66-265 k€/anno per cliente con una quota del 15-20% (calcolo sopra).
- **Problema serio della base di confronto:** se il fornitore turco fa verificare i suoi dati comunque (Hasçelik lo sta già facendo), il risparmio arriva anche senza di noi. Una base onesta deve misurare solo:
  - (a) il risparmio da *cambio di fornitore* o di mix;
  - (b) le tonnellate per cui il dato verificato arriva in tempo *grazie* alla nostra raccolta.
- Con questa base il valore è più piccolo e va misurato nel pilot [deduzione].

### 4. Difendibile contro "lo rifaccio con Claude e l'open source"?

- **Debole come codice:** le formule sono pubbliche.
- **Difendibile come dati e come rete** [deduzione]:
  - una base di dati per impianto (emissioni verificate, stato della verifica, percorso produttivo) che cresce con ogni cliente;
  - il rapporto con i fornitori che caricano i dati su O3CI.
- **Finestra:** 2027 e 2028, quando arrivano l'estensione a valle (~500 categorie di prodotto) [M5041, M5075] e il CBAM inglese dal 1/1/2027 [M5056].
- **Rischio:** se la Commissione pubblica valori predefiniti per singolo paese più bassi, o proroga la scadenza, il divario si riduce. M5081 dice che la Turchia ha "only been given the global default value for cement" e che un valore specifico "would likely lower its costs".

### 5. Domande da investitore e metodo "stile Olix"

- **"Perché adesso?"** Prima restituzione dei certificati il 30/9/2027 e verifiche schiacciate tra gennaio e settembre 2027 [M5083]: chi non ha dati verificati paga il predefinito con il 20% di maggiorazione.
- **"Perché voi?"** Un fondatore con Claude può fare in poche settimane:
  - il calcolo per fornitore e codice merce;
  - la raccolta dei dati per un mercato italiano che parla italiano.
- **"Quanto è grande?"** Pool ipotetico di 92-621 M€/anno in Italia, non verificato.
- **"Stile Olix":** si parte stretto (barre e vergella turche, clinker turco, importatori italiani tra 1.000 e 20.000 t) e si misura il risparmio vero su un cliente prima di allargarsi.
- **Domanda aperta:** un importatore paga una percentuale a un fondatore solo, senza referenze? Non verificato.

### 6. Cosa va testato

1. Rileggere sul testo del Regolamento di esecuzione 2025/2620 il benchmark EAF e il benchmark del clinker sul percorso effettivo (il mio calcolo usa siti editoriali).
2. Scaricare da Eurostat Comext le importazioni italiane per codice merce e origine, per stimare la quota f (oggi è solo un'ipotesi).
3. Contare i dichiaranti italiani autorizzati (dato non pubblicato secondo M5046: chiedere ad ADM non è possibile senza contatti, quindi cercare fonti pubbliche).
4. Prova sulla carta con dati pubblici: prendere 3 fornitori turchi con dati pubblici (per esempio Türkçimento a 0,88) e mostrare la scelta ottimale.
5. Capire se la Commissione decide sulla richiesta di EURANIMI (proroga al 31/12/2027).
6. Verifica commerciale (soldi o contatti, servono il sì di Mirko): un'associazione come Assofermet.

### 7. Verdetto: **regge con condizioni**

- **Condizioni:**
  - (a) la base del risparmio esclude quello che il fornitore avrebbe fatto comunque;
  - (b) il benchmark viene verificato sul testo legale;
  - (c) la finestra 2027-2028 non viene chiusa da una proroga o da valori predefiniti per paese più bassi.
- **Lato che lo indebolisce:** non è infrastruttura informatica, quindi è lontano dal lavoro fatto finora. È però consentito dal compito ("qualsiasi settore").

---

## B. Congestione di rete NL: contratti non-firm (ATR) e di gruppo (GTO) per aziende in attesa

**Cosa vendiamo e a chi (una riga):** un software che gestisce i carichi di un gruppo di aziende olandesi in media tensione dentro un contratto di gruppo o non-firm, per farle allacciare prima e pagare meno di rete. Pilot fisso, poi una percentuale del risparmio sulla tariffa.

**Fatti:**
- **Dimensione del problema:**
  - 14.000 aziende in attesa a dicembre 2025 [M5018];
  - 15.498 richieste di prelievo per 9.986 MW a giugno 2026 [M5017];
  - danno sociale di almeno 5 mld €/anno [M5026];
  - obiettivo di 500 energy hub entro il 2030 [M5023, M5024].
- **Regole:**
  - ATR non-firm circa il 50% più economico; contratto di gruppo GTO in vigore dal 1/1/2026 [M5006];
  - il GTO "geen simpele ontsnappingsroute" (non è una via di fuga facile) [M5005].

**Calcolo** (`calcoli/M5_nl_tariffa.py` e `.awk`, tariffe Liander 2026 [M5031]):
- un cliente da 1 MW paga circa 70.320 €/anno di oneri legati alla potenza;
- con lo sconto ATR del 50% risparmia circa 35.160 €;
- una quota del 20% vale circa 7.032 €/anno per sito;
- **ipotesi:** applico lo sconto del 50% a questi due termini della tariffa.

1. **Concorrenti:**
   - Tibo (6 M€ raccolti, 30+ siti), Currentt, Withthegrid (con hardware in sito), Eddy Grid (7,5 M€, 500 MW), VEMS, QuoMare;
   - piattaforma pubblica e aperta EIGEN EHP [M5030];
   - banco di prova pubblico per c-EMS ad Arnhem (2,7 M€) [M5023];
   - Tibo prevede un consolidamento del mercato [M5070].
2. **Il cliente se lo fa in casa?** No (sono PMI), ma la piattaforma pubblica e aperta riduce lo spazio.
3. **Chi paga:** il gruppo di aziende o il gestore del parco industriale. Il valore per sito è piccolo (circa 7 k€/anno di quota), quindi servono molti siti.
4. **Difendibile?** Poco: c'è una piattaforma aperta e hardware in sito dei concorrenti.
5. **Investitore:** "perché voi contro Tibo, che ha già 30 siti?" Non ho una risposta con prove.
6. **Da testare:** il risparmio reale di un contratto di gruppo GTO (non solo la tariffa); se il cliente accetta un software senza hardware.
7. **Verdetto: debole, regge solo con condizioni** (un segmento non coperto, per esempio i parchi con molte PMI e senza un energy hub). Non la chiudo: non ho prove che il segmento manchi, ma neppure che esista.

---

## Fatto nuovo per i candidati del memo `ricerca-prodotto-14-12.md`

- IDC (M5036): "Memory is no longer a cyclical commodity"; la scarsità dura oltre il 2027 in alcuni segmenti ("in key segments", r.148).
- Questo riduce il rischio di durata del candidato 1 (memoria a livelli KVM): il problema che risolve non sparisce nel 2027.
