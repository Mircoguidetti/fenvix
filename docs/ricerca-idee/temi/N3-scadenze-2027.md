# N3 - Scadenze 2026-2028: candidati sfuggiti, seconda passata (giro 9)

Ricercatore: prefisso N3. Data: 13/12/2026 (notte). Stato: **non ancora passata da gstack né dal revisore esterno**
(lo fa la sessione principale).

## Cosa ha verificato / cosa NON ha verificato

- **Pagine lette per intero (41):** N3002, N3003, N3004, N3006, N3007, N3011, N3012, N3013, N3015, N3016, N3017,
  N3018, N3019, N3020, N3023, N3024, N3025, N3026, N3027, N3028, N3029, N3032, N3034, N3035, N3036, N3037, N3038,
  N3039, N3041, N3042, N3044, N3047, N3051, N3053, N3057, N3061, N3066, N3069, N3072, N3075, N3078.
  Nota onesta sul metodo: per le pagine HTML lunghe ho letto tutto il testo togliendo solo le righe brevi (voci di
  menu, sotto 25-60 caratteri) con un filtro di lunghezza; i PDF li ho letti interi.
- **Lette in parte (5):** N3030 (ItaliaOggi, muro a pagamento dopo il primo paragrafo), N3068 (fluorocarbons.org,
  prima metà), N3070 (IOR REAL Zero, prime ~200 righe utili su 732), N3071 (Daikin, prime 3 pagine su 8), N3056
  (catalogo GeneralGas: cercato solo il prezzo, che non c'è).
- **Bloccate o vuote (30):** N3001 (406), N3005 (403), N3008 (403), N3009 (403), N3010 (403), N3014 (nessuna
  risposta), N3021 (pagina sbagliata, non il PDF), N3022 (nessuna risposta), N3031 (vuota), N3033 (403), N3040 (403),
  N3043 (404), N3045 (nessuna risposta), N3046 (403), N3048 (nessuna risposta), N3049 (nessuna risposta), N3050
  (403), N3052 (404), N3054 (202 vuota), N3055 (403), N3059, N3060, N3064, N3076 (nessuna risposta), N3063, N3065,
  N3077, N3079 (403), N3073 (solo menu), N3074 (403).
- **Scaricate e non lette:** N3058 (doppione di N3070), N3062 (studio Padova sui supermercati), N3067.
- **Ricerche WebSearch usate:** 24 su 40.
- **Calcoli:** `calcoli/N3_fgas_negozio.py` e `.awk` (uscite `.py.out`, `.awk.out`, identiche);
  `calcoli/N3_conai_export.py` e `.awk` (uscite identiche).
- **NON verificato:**
  - il prezzo pieno in €/kg dei refrigeranti in Italia (il catalogo GeneralGas non ha prezzi; il negozio online li
    carica con script): uso la sola componente "quota" come minimo e 50 €/kg come ipotesi;
  - la carica media di refrigerante di un supermercato italiano (trovato solo il dato USA, 2.000 libbre);
  - i numeri esatti dell'Allegato VII del regolamento F-gas (EUR-Lex non ha risposto): il dimezzamento del 2027 è
    detto da un distributore [N3036] e confermato solo come "steeper reductions in 2027" [N3068];
  - quanti esportatori italiani non chiedono il rimborso CONAI, e la soglia del modulo 6.6 bis (pagina CONAI 403);
  - se Matelex lavora già in Italia;
  - se qualcuno vende il rimborso CONAI a percentuale (cercato una volta, non trovato).

## Cosa c'era già nel registro (non riproposto senza fatto nuovo)

- ViDA (H4: dal 2030, è un obbligo e non un risparmio). **Nessun fatto nuovo cercato**: resta debole.
- Transizione 5.0 / iperammortamento (H4, J4). Fatto nuovo sotto (tabella), ma resta fuori dai vincoli.
- NIS2: solo un numero di venditore in F. Fatto nuovo sotto, resta debole.
- CBAM (M5): non toccato.

Nel registro **non** c'erano: ETS2, passaporto delle batterie, PPWR/CONAI, F-gas.

## Panoramica: tutti i temi guardati (avvocato del diavolo, poi difensore)

| Tema | Scadenza | Spesa nuova per molte aziende? | Verdetto | Perché (fonti) |
|---|---|---|---|---|
| **A. F-gas: perdite di refrigerante nei supermercati e nei magazzini frigoriferi** | quota dimezzata dal 2027 [N3036, N3068]; tassa quota 3 €/tCO₂e dal 2026 [N3015]; dal 2032 servizio solo con gas rigenerato sopra GWP 750 [N3016] | Sì: ogni kg perso va ricomprato a prezzo alto | **regge con condizioni (debole sul solo gas)** | scheda A |
| **B. CONAI / PPWR: rimborso del contributo sugli imballaggi esportati** | rimborso entro fine febbraio di ogni anno [N3061]; CAC plastica +2,3..+33,3% dal 1/10/2026 [N3030]; PPWR dal 12/8/2026, eco-modulazione 2028-2029 [N3012, N3013] | Sì: tutti gli utilizzatori di imballaggi pagano già il CAC (1,216 mld € nel 2025 [N3078]) | **regge con condizioni (piccolo per cliente)** | scheda B |
| C. ETS2 | aste dal gennaio 2027, piena dal 2028, restituzione 31/5/2029 [N3002, N3003] | Sì, ma la pagano i fornitori di carburante e la ribaltano: per un camion da 30.000 l/anno 6.030-12.060 €/anno a 75-150 €/t [N3003] | debole | L'obbligo cade su chi vende carburante, non sull'utente [N3002]; per l'utente il risparmio è "consumare meno gasolio o metano", mercato affollato di telematica e diagnosi energetiche (non verificato in questo giro); rischio di altro rinvio (Merz contro nuovi rinvii, pressione dei paesi per rinviare [N3004]) |
| D. Passaporto delle batterie | 18/2/2027 [N3007] | Sì, ma è conformità | debole | Vende un obbligo, non un risparmio; mercato già pieno: Minespider (BMZ, 12 produttori cinesi), Circulor (Volvo, Ford Otosan), DENSO, Sunwoda, Siemens, AVL, marchio TÜV SÜD [N3011]; mercato 148,5 M$ nel 2025 (dato di un istituto di ricerche, comunicato a pagamento) [N3011]; le associazioni chiedono 18 mesi su alcune parti [N3011] |
| E. NIS2 in Italia | registrazione ogni anno 1/1-28/2; misure di base a 18 mesi dall'inserimento; soggetti inseriti nel 2026 → 2027 [N3028, N3029] | Sì, "oltre 20.000 entità" (dato di un editore che vende un libro) [N3028] | debole | Conformità, non risparmio misurabile; registro e categorizzazione li fa la piattaforma ACN [N3029] |
| F. Iperammortamento (ex Transizione 5.0) | investimenti fino al 30/9/2028 [N3026] | Sì (beneficio fiscale) | fuori dai vincoli | Perizia asseverata di ingegnere o perito iscritto obbligatoria per ogni importo [N3026]: è una firma professionale che non possiamo dare; consulenti grandi già nel registro (H4) |
| G. ViDA | 2030 | — | non riaperto | nessun fatto nuovo |

---

## A. F-gas: rilevare le perdite di refrigerante dai dati che i negozi hanno già, pagati sui kg non ricaricati

**Cosa vendiamo e a chi (una riga):** alle catene di supermercati e ai magazzini frigoriferi italiani, un software che
legge i dati che i loro regolatori di frigoriferi già raccolgono (pressioni, temperature, livelli, valvole) e segnala
le perdite settimane prima del tecnico; pilot a prezzo fisso, poi una percentuale dei kg di refrigerante non
ricaricati rispetto allo storico, contati sulla Banca dati F-gas nazionale.

**I fatti che lo rendono una scadenza 2026-2028:**
- Dal 2026 chi immette HFC paga **3 € per tonnellata di CO₂ equivalente** di quota [N3015: "a mandatory price of €3
  per tonne of CO2 equivalent"]. Un distributore lo ribalta sui prezzi da febbraio 2026 [N3036].
- **Quota dimezzata dal 2027:** "In 2025 and 2026, only 24% of the quantity available in 2015 ... From 2027 onwards,
  this proportion will be halved again" [N3036, distributore Schiessl; conferma generica "Steeper reductions occur in
  2027" in N3068]. Non l'ho verificato sul testo di legge.
- Dal **1/1/2028** la quota non pagata viene cancellata, non più ridistribuita [N3015].
- Dal **2032** per la refrigerazione fissa si potrà fare manutenzione solo con gas rigenerato sopra GWP 750 [N3016,
  figura "Use bans": "Virgin gases 750 ... Stationary refrigeration only (except chillers)"; l'anno 2032 viene dalla posizione nella figura, il testo estratto non lo dice chiaramente: da verificare sull'art. 13]: R448A e R449A (GWP 1387
  e 1397 [N3034]) entrano in questo divieto [deduzione dalla tabella].
- Il gas rigenerato costa già di più del vergine: "the purchase price of reclaimed R404A was at 140% the price level of
  virgin R404A" [N3034].
- **Avvocato del diavolo:** a fine 2025 i prezzi in Europa erano **stabili**, "no indications of limited regional
  availability or shortage" [N3034, N3035]. Il dolore del prezzo oggi non c'è; c'è la scadenza 2027.

**Prezzo della quota (calcolo, `calcoli/N3_fgas_negozio.py`):** autorizzazioni di quota pagate in media 16,15 €/tCO₂e
[N3034] + 3 €/tCO₂e di tassa [N3015] → per l'R448A **26,56 €/kg** solo di componente quota. È un minimo e un proxy
(le autorizzazioni servono per le apparecchiature precaricate), non il prezzo al banco.

### 1. Chi lo vende già

- **Matelex (gruppo Dehon, Francia)** — il concorrente europeo vero. Rilevamento "indiretto" con un suo dispositivo
  4G e piattaforma web; "863 tons of refrigerants under supervision", "8% global leak rate"; **Auchan**: 109
  supermercati nel 2016, "28% reduction" delle ricariche, poi "approximately 5/6 of French hypermarkets, with a return on
  investment less than one year" [N3072, webinar EPA GreenChill]. Vende anche in USA con progetti pilota su 3-5 siti
  [N3072]. Prezzo non pubblico.
- **Axiom Cloud (USA)** — solo software, senza sensori nuovi: "deploy across hundreds of sites without any onsite
  installation", addestrato su "1,200 site-years" e "80,000 anomalies" [N3018]; brevetto USA [N3075]. Raccolti: Serie A
  7,4 M$ [N3038], poi 5 M$ da Toshiba Tec e Windsail [N3037], poi un giro interno nel 2025 [N3039]. Clienti: Grocery
  Outlet, Sprouts, HelloFresh, Whole Foods [N3038], un "Top 10 U.S. grocery retailer" [N3039]. Prova Sprouts su 115
  negozi: 21 perdite in più trovate, 47 giorni prima, perdite -40% contro -14% del servizio standard [N3019, dato del
  venditore]. Prezzo: abbonamento, "three times return on subscription fees" [N3039]. **Non ho trovato che venda in
  Europa** (nessuna pagina letta lo dice).
- **Danfoss Alsense** — piattaforma cloud per supermercati (allarmi, temperature, energia); tra i costi ridotti cita
  "Refrigerant leaks" ma le funzioni descritte sono allarmi e sensori gas [N3051]. Numeri del venditore: 650 €/negozio
  al mese di cibo non buttato, 325 €/negozio al mese di uscite tecniche evitate [N3051].
- **Facilio** — modulo perdite dentro una piattaforma di manutenzione, beta su 300 siti USA, clienti UK [N3024].
- **Daikin** — rilevamento con apprendimento automatico per chiller e VRF, "launched in Europe" [N3071]: non per i
  banchi frigo dei supermercati.
- Sensori di gas (Emerson, Bacharach/Parasense) [N3020]: metodo diretto, non concorrente diretto.
- **Prezzo a percentuale del risparmio:** non trovato in nessuna pagina letta.

**Perché Matelex e Axiom non coprono l'Italia (avvocato del diavolo):** non ho prove che non ci siano. Matelex è del
gruppo francese che distribuisce anche refrigerante; non ho trovato una sua pagina italiana (non cercata a fondo).

### 2. I clienti se lo fanno in casa?

- Le grandi catene lo comprano, non lo costruiscono: Auchan ha confrontato direct e indirect e ha scelto un fornitore
  [N3072]; Sprouts ha messo a confronto due fornitori [N3019].
- I produttori di regolatori (Danfoss) lo mettono nella loro piattaforma [N3051]: **è il rischio vero**, perché il dato
  è loro.
- L'obbligo di legge c'è già: controlli periodici delle perdite, e la frequenza si **dimezza** se c'è un sistema di
  rilevamento [N3071: "it allows that the frequency of inspections to be halved if the equipment is provided with a
  leakage detection system"]. Questo è un secondo risparmio (visite del tecnico) che il cliente oggi paga.

### 3. Chi paga, chi firma, quanto vale

- **Chi firma:** il responsabile tecnico/manutenzione della catena (figura "Technical manager" di 400 negozi in
  N3051) [deduzione].
- **Tassi di perdita:** UK 12-14% della carica all'anno, Germania 5-10% [N3070]; studi 11-30% [N3057]; Matelex 8% sul
  suo parco [N3072].
- **Calcolo** (`calcoli/N3_fgas_negozio.py` e `.awk`, identici): risparmio sul solo gas per negozio da **223 €** (300
  kg, 10%, -28%, 26,56 €/kg) a **2.721 €/anno** (907 kg, 15%, -40%, 50 €/kg); nostra quota del 25%: **56-680
  €/negozio/anno**. Catena di 300 negozi, caso medio (600 kg, 12%, -34%, 40 €/kg, ipotesi): ~294 k€/anno risparmiati,
  ~73 k€/anno a noi.
- **Confronto indipendente:** Food Safety Magazine, 100 negozi USA, -25% di perdite → 560 $/negozio/anno [N3023]: stesso
  ordine di grandezza del mio calcolo.
- **Conclusione onesta:** il **solo gas vale poco per negozio**. Il valore vero sta altrove: visite di controllo
  dimezzate [N3071], energia (un impianto scarico consuma di più [N3070, N3023]), cibo salvato (650 €/mese, numero
  Danfoss [N3051]) e, dal 2032, il gas che non si potrà più comprare vergine [N3016].
- **Base di misura pubblica:** in Italia ogni intervento con i kg caricati va comunicato entro 30 giorni alla Banca dati
  F-gas delle Camere di commercio, e l'operatore scarica l'attestato con tutti gli interventi sulle sue apparecchiature
  [N3053]. Quindi "kg ricaricati prima e dopo" si contano su un registro ufficiale, non sui nostri numeri.

### 4. Difendibile contro "lo rifaccio con Claude e open source"?

- **Debole come algoritmo:** l'idea (prevedere il livello normale e guardare lo scarto) è pubblica (Daikin la spiega in
  N3071).
- **Non si copia in fretta** [deduzione]: (a) i dati etichettati di perdite vere (Axiom ne ha 80.000 [N3018], noi zero
  all'inizio); (b) l'accesso ai regolatori installati (Danfoss, Carel, Eliwell, Epta: lettura con i loro protocolli);
  (c) la fiducia del manutentore, che oggi guadagna sulle ricariche.
- **Conflitto da tenere a mente:** il manutentore e il distributore di gas guadagnano sui kg ricaricati (Matelex è del
  gruppo che vende refrigerante [N3072]); un fornitore pagato sui kg *non* ricaricati sta dalla parte della catena.

### 5. Domande da investitore e metodo diverso

- **Perché un'azienda compra noi e non Matelex?** Nessun dispositivo da installare (solo software sui dati già raccolti,
  come Axiom [N3018]) e pagamento a risultato misurato sulla Banca dati F-gas [N3053], invece di hardware + abbonamento.
- **Perché noi e non Axiom?** Axiom non risulta in Europa nelle pagine lette; in Italia servono i protocolli dei
  regolatori europei e il conteggio sulla Banca dati italiana.
- **Perché noi e non Danfoss?** Danfoss vede solo i suoi regolatori [N3051]; una catena ha impianti misti [deduzione,
  non verificato].
- **Stile Olix:** stesso mercato pagato (Auchan, Sprouts, Whole Foods pagano già), metodo diverso: zero hardware,
  prezzo sui kg non ricaricati contati su un registro pubblico, e conto completo (gas + visite + energia).

### 6. Cosa va testato

1. Gratis: cercare un dataset pubblico di impianti frigoriferi con perdite note e provare un modello "livello atteso
   contro misurato".
2. Gratis: leggere sul testo di legge l'Allegato VII (quota 2027) e l'articolo 5 (frequenza dei controlli e dimezzamento).
3. Gratis: trovare la carica media e il refrigerante di un supermercato italiano (studio Padova N3062 già scaricato).
4. Gratis: capire se Matelex e Axiom vendono in Italia.
5. Con il sì di Mirko: una catena regionale con regolatori in cloud, 3-5 negozi, 3-6 mesi (lo stesso schema pilota di
   Matelex [N3072]).

### 7. Verdetto: **regge con condizioni**

- **Condizioni:** (a) il valore si conta su gas + visite dimezzate + energia, non solo sul gas (che vale 56-680 € a
  negozio per noi); (b) accesso in lettura ai dati dei regolatori senza hardware; (c) Matelex e Axiom non già presenti
  nelle catene italiane; (d) il dimezzamento della quota nel 2027 verificato sul testo di legge.
- **Lato debole:** oggi i prezzi sono stabili [N3034]; il guadagno per negozio è piccolo; il produttore del regolatore
  può farlo gratis dentro la sua piattaforma.

---

## B. CONAI / PPWR: recuperare ogni anno il contributo ambientale sugli imballaggi esportati

**Cosa vendiamo e a chi (una riga):** alle aziende italiane che esportano merce imballata, un software che dalle fatture
elettroniche dei fornitori di imballaggi (dove il contributo CONAI è scritto) e dalle vendite all'estero calcola e
prepara ogni anno la richiesta di rimborso o di esenzione CONAI; pilot a prezzo fisso, poi una percentuale del
rimborso ottenuto.

**I fatti:**
- Il CONAI ha incassato **1,216 mld €** di contributo ambientale nel 2025, +11% di ricavi sul 2024 [N3078].
- Valori 2026: carta 45-285 €/t, plastica 40-790 €/t (fascia C 790), vetro 40, legno 10, acciaio 5, alluminio 12
  [N3061]. Plastica: aumenti dal 2,3% al 33,3% dal 1/10/2026 [N3030].
- Gli imballaggi esportati sono fuori dal contributo: "è quindi possibile ... richiedere l'esenzione o il rimborso del
  Contributo CONAI ... sia ... verso Paesi UE che ... extra UE", domanda "entro e non oltre l'ultimo giorno di febbraio
  dell'anno successivo" [N3061].
- **Il fatto che apre lo spazio:** le procedure export "sono facoltative", e l'azienda le usa "rapportando il tempo da
  impiegare con il beneficio spettante" [N3041]: chi non ha tempo non le chiede.
- I controlli CONAI incrociano i dati di chi chiede l'esenzione con quelli dei fornitori (modello 6.3) [N3041];
  sanzioni dal 50% al 150% del contributo omesso [N3042]. Errori costano.
- **PPWR:** dal 12/8/2026 registrazione come produttore in ogni Stato in cui si immettono imballaggi [N3012];
  eco-modulazione delle tariffe EPR per riciclabilità dal 2028-2029 [N3012, N3013]; in Francia EPR per gli imballaggi
  professionali dal 1/1/2026 [N3061]. Chi esporta in Francia o Germania paga l'EPR là: se non chiede il rimborso CONAI
  paga due volte sullo stesso imballaggio [deduzione dalle due regole].

### 1. Chi lo vende già

- **BDO Italia** vende "rimborso CONAI", assistenza nelle verifiche CONAI e "individuare eventuali opportunità di
  recupero e/o ottimizzazione del Contributo CONAI" [N3042, N3061]. Prezzo non pubblico.
- Editori e consulenti: Maggioli vende un e-book di 271 pagine sulle procedure [N3041]; associazioni (Assolombarda)
  danno assistenza ai soci [N3047, N3066].
- **Software che lo automatizza dalle fatture:** non trovato (una ricerca mirata, risultati solo guide e circolari).
- **A percentuale:** non trovato.

### 2. I clienti se lo fanno in casa?

- Sì, chi è grande e organizzato: la procedura è documentata e i moduli sono pubblici (6.5, 6.6, 6.6 bis, 6.10)
  [N3041, N3066].
- No, chi è piccolo: la fonte stessa dice che si valuta il tempo contro il beneficio [N3041].
- In Italia la fattura elettronica B2B c'è già (registro H4): i dati per il calcolo esistono in formato macchina
  [deduzione].

### 3. Chi paga, chi firma, quanto vale

- **Chi firma:** l'amministrazione o il responsabile ambiente [deduzione].
- **Calcolo** (`calcoli/N3_conai_export.py` e `.awk`, identici; tonnellate e quota export sono ipotesi):
  - piccolo esportatore (80 t carta, 10 t plastica B2.1, 60 t legno): CAC pagato ~10 k€, rimborsabile 4-7 k€, a noi
    (20%) **0,8-1,4 k€/anno**;
  - medio (400 t carta, 100 t plastica, 300 t legno, 20 t acciaio): CAC ~59 k€, rimborsabile 23-41 k€, a noi
    **4,7-8,2 k€/anno**;
  - grande: rimborsabile 117-205 k€, a noi 23-41 k€/anno (ma il grande lo fa in casa).
- **Pool nazionale, solo ipotesi:** se il 10-20% del CAC riguarda imballaggi poi esportati e il 30-60% non viene
  chiesto oggi, restano 36-146 M€/anno non recuperati; a noi 7-29 M€/anno. **Nessuno dei due parametri è verificato.**
- **Avvocato del diavolo:** il rimborso si chiede **un anno alla volta** (scadenza fine febbraio [N3061]): niente
  "recupero di 5 anni arretrati" che rende ricchi i servizi a percentuale. È un servizio ricorrente piccolo.

### 4. Difendibile contro "lo rifaccio con Claude e open source"?

- **Debole:** regole pubbliche, moduli pubblici, un'azienda media può farlo con un foglio di calcolo.
- **Non si copia in fretta** [deduzione]: le tabelle delle fasce plastica che cambiano ogni anno [N3047, N3061],
  l'abbinamento fattura fornitore → materiale → fascia → vendita estera, e la responsabilità in caso di verifica
  (sanzioni 50-150% [N3042]).

### 5. Domande da investitore e metodo diverso

- **Perché noi e non BDO?** BDO vende ore di consulenza alle aziende che già sanno di avere il problema; noi
  prenderemmo le PMI che oggi non lo chiedono perché non ne vale il tempo [N3041], con costo zero se non c'è rimborso.
- **Metodo diverso:** leggere le fatture elettroniche (dove il CAC è già scritto) invece di raccogliere dati a mano;
  pagamento solo sul rimborso ottenuto.
- **Perché ora?** Aumenti del CAC plastica fino al 33% dal 10/2026 [N3030]; EPR negli altri paesi (Francia 2026
  [N3061], registrazioni PPWR dal 8/2026 [N3012]) che rendono il doppio pagamento più caro.

### 6. Cosa va testato

1. Gratis: leggere la circolare CONAI sul rimborso ex post e la soglia del modulo 6.6 bis (oggi 403: riprovare da
   un'altra fonte).
2. Gratis: un prototipo che da file FatturaPA di esempio pubblici estrae le righe "contributo ambientale CONAI assolto"
   per materiale.
3. Gratis: cercare un dato pubblico su quanti rimborsi export il CONAI paga ogni anno (relazione CONAI, oggi 403).
4. Con il sì di Mirko: 3 PMI esportatrici, un anno di fatture, confronto con quanto hanno chiesto.

### 7. Verdetto: **regge con condizioni**

- **Condizioni:** (a) un dato pubblico che mostri che molti esportatori non chiedono il rimborso; (b) estrazione
  automatica affidabile dalle fatture (altrimenti è consulenza a mano); (c) abbastanza clienti, perché a cliente vale
  1-8 k€/anno.
- **Lato debole:** piccolo per cliente, regole facili da copiare, BDO e le associazioni già presenti.

---

## Confronto dei due candidati

| | A. Perdite F-gas | B. Rimborso CONAI |
|---|---|---|
| Domanda provata | Sì (Auchan, Sprouts, Whole Foods pagano) [N3072, N3038] | Sì (BDO lo vende) [N3042] |
| Concorrente forte | Matelex in Francia, Axiom in USA, Danfoss | BDO, associazioni |
| Base di misura pubblica | Banca dati F-gas [N3053] | rimborso CONAI ottenuto |
| Valore per cliente a noi | 56-680 € a negozio sul solo gas; catena 300 negozi ~73 k€ (ipotesi) | 0,8-8 k€ per PMI |
| Vicino al nostro mestiere | Sì (telemetria, modelli su serie storiche) | No (amministrativo) |
| Verdetto | regge con condizioni | regge con condizioni (più debole) |

## Cosa non ho potuto verificare

- Prezzo al kg dei refrigeranti in Italia nel 2026; numeri dell'Allegato VII; carica media dei supermercati italiani.
- Presenza di Matelex e Axiom in Italia.
- Importo dei rimborsi export CONAI e quota di chi non li chiede.
- Se un cliente accetta di pagare a percentuale per entrambi i casi (serve parlare con clienti: sì di Mirko).
