# Q3 - Finanza, assicurazioni, sanità, servizi alle aziende (giro Q, 14/12/2026)

Tema: software che recupera o fa risparmiare soldi misurabili, venduto a percentuale di quanto si recupera, e che
anche con Claude Code richiede 5-6 mesi per un motivo concreto (non per la quantità di codice).

Legenda: [fonte: ID] = fatto letto sulla pagina. "(venditore)" = numero di chi vende, non verificabile.
[deduzione] = ragionamento mio. "non verificato" = non ho trovato una pagina leggibile che lo dica.

## Pagine lette per intero: 27

Q3001 (apexanalytix, costo del recovery audit), Q3003 (Aspirion su HFMA, sottopagamenti), Q3004 (TruBridge,
gestione contratti ospedalieri), Q3006 (CMSPI, audit fatture carte), Q3007 (Merchant Advocate su OMNIA), Q3008 (PSR,
comunicato rapporto finale scheme fee 6/3/2025), Q3009 (RBA, interchange e scheme fee), Q3010 (Pagos, aumento scheme
fee), Q3013 (BKK Dachverband, controllo fatture ospedali), Q3014 (Leyton Francia, ricavi ospedalieri ACE), Q3015 (CMS,
codice sorgente dei Pricer), Q3016 (HFMA, Kaufman, sottopagamenti delle assicurazioni), Q3017 (Revecore, benchmark
sottopagamenti), Q3019 (Turquoise, Medicare Pricer gratuito), Q3020 (Redress, "pay from savings"), Q3021 (C.H.
Robinson, regola FMC demurrage/detention), Q3022 (FreightWaves, regola FMC), Q3023 (FreightWaves, BlueCargo 11 M$),
Q3024 (NRF, rimborsi dazi IEEPA), Q3026 (KLAS, payment integrity 2025: solo il riassunto pubblico, il resto è a
pagamento), Q3027 (Adyen, documentazione Settlement details report), Q3028 (Chargeflow contro Justt), Q3029 (Visa,
interchange intra-EEA aprile 2024), Q3030 (PRGX, programmi di recovery audit), Q3032 (Fulfill, rimborsi per consegne in
ritardo UPS/FedEx), Q3034 (Nilson via GlobeNewswire, commissioni USA 2024), Q3035 (Savista: l'indirizzo porta alla
home page, nessun dato sui prezzi).

## Pagine bloccate o non lette (10 file + 3 non salvati)

- Q3002 R1 RCM sottopagamenti (403); Q3005 PwC UK interchange++ (403); Q3012 GKV-Spitzenverband (testo vuoto, pagina
  in JavaScript); Q3031 blog SAP sui doppioni di fattura (403); Q3033 Nilson (paywall: si leggono solo i volumi, non
  le commissioni; le commissioni le ho prese da Q3034); Q3091 Washington SAO, pagamenti doppi (403); Q3092 SEC, 10-K
  PRGX 2019 (403); Q3093 FintechFutures, serie A di Pagos (403); Q3094 Fierce Healthcare, Machinify-Performant (403);
  Q3095 Everest Group, payment integrity (403); Q3096 Mastercard, interchange intra-EEA (403).
- Non salvati: rapporto finale PSR in PDF (errore del certificato sul dominio senza "www", 404 con "www"); comunicato
  BusinessWire su Machinify (403); valutazione del programma RAC del Colorado (scaricata, 5.797 righe, **non letta**
  per lunghezza, file tolto: non la uso).
- Nota sugli ID: alcuni file bloccati hanno preso per sbaglio un numero già usato; li ho rinominati Q3091-Q3096 (la
  prima riga del file lo dice). Q3010 e Q3027 sono stati scaricati con un nome provvisorio e rinominati (prima riga).

## Controllo "non è già nei nostri file"

Grep in `docs/memos/` e `docs/ricerca-idee/temi/` (parole: interchange, acquirer, scheme fee, demurrage,
underpayment, sottopagament, fattur, recupero, drawback, freight audit, deduzion).
- **Già coperti dal tema U2** (non rifatti qui): rimborso dazi USA (drawback), deduzioni dei retailer, reti EDI VAN,
  rimborsi dei dazi IEEPA (citati in U2 con U2028), soglia negli audit delle fatture di trasporto (U2017).
- **Non trovati**: audit delle commissioni delle carte, sottopagamenti agli ospedali, recovery audit della contabilità
  fornitori, demurrage/detention dei container, payment integrity delle assicurazioni sanitarie, codifica ospedaliera
  in Europa, chargeback, licenze software. Le schede sotto riguardano questi.

## Calcoli

`docs/ricerca-idee/calcoli/Q3_valore_cliente.py` (`.out`), secondo modo indipendente `Q3_valore_cliente.awk`
(`_awk.out`): stessi risultati (una sola differenza di arrotondamento: 9.812 contro 9.813).

---

## Scheda A - Ricalcolo delle commissioni delle carte, a percentuale del recuperato

**Cosa vendiamo e a chi:** un software che ricalcola, transazione per transazione, quanto il commerciante avrebbe
dovuto pagare per ogni pagamento con carta (interchange + scheme fee + margine del contratto con l'acquirer), trova
le differenze e prepara la richiesta di correzione e rimborso; a commercianti con molti incassi con carta (sopra circa
500 milioni l'anno, vedi calcolo), anche su più paesi e più acquirer, in UE, Regno Unito, USA, Australia.

**(1) Chi lo vende già e quanto bene**
- **CMSPI**: consulenza sui pagamenti per "hundreds of Global 500 merchants"; dice che 1 fattura su 4 che vede ha
  errori sostanziali (stima sui suoi clienti, venditore) e che molti clienti hanno avuto rimborsi "six or seven-figure".
  Elenca le cause: tariffe applicate male, voci raggruppate, arrotondamenti, voci fantasma, errori di battitura su
  "thousands of different possible charges ... changing constantly", ricarichi sulle voci girate dai circuiti
  [fonte: Q3006].
- **Pagos**: piattaforma SaaS; dichiara dati da "over $1.5 trillion" di pagamenti dei suoi commercianti; vende "Cost
  Health", un controllo mensile delle commissioni per sottocategoria e per processore, corretto per i volumi
  [fonte: Q3010]. Ha raccolto 10 M$ (seed 2021) e 34 M$ (serie A 2023), 44 M$ in tutto (estratto di ricerca; la
  pagina FintechFutures Q3093 è bloccata: **non verificato**).
- **Merchant Advocate** (USA): consulenza "contingency-based", nessun costo anticipato, paga solo sui risparmi trovati;
  tre passi: analisi gratuita, trattativa con il processore, controllo mensile; venduto tramite il contratto
  cooperativo OMNIA [fonte: Q3007]. La divisione 50/50 dei risparmi l'ho vista solo negli estratti di ricerca
  (Cost Analysts, Merchant Advocate): **non verificato**.

**(2) I clienti se lo fanno in casa?** In parte [deduzione]: i grandi hanno un team pagamenti. Ma il regolatore UK
dice che Visa e Mastercard non danno "sufficiently clear and detailed information" né agli acquirer né ai
commercianti, e che questo alza i loro costi [fonte: Q3008]. La RBA scrive che i listini delle scheme fee sono
"often complex" e non regolati in nessun paese a sua conoscenza [fonte: Q3009]. Adyen dà la divisione interchange /
scheme fee / margine per ogni transazione **solo** se l'acquirer la fornisce; altrimenti c'è un solo totale
[fonte: Q3027]. Quindi chi ha prezzi "blended" non vede nemmeno i pezzi [deduzione].

**(3) Chi paga e quanto**
- Firma: il direttore finanziario o il tesoriere del commerciante [deduzione].
- Spesa di oggi (dentro la riga "commercianti che accettano carte"): USA 187,20 mld $ di commissioni nel 2024 su
  11,903 mila mld $ di pagamenti, cioè 1,57 $ ogni 100 $ [fonte: Q3034]. UK: le scheme fee "core" sono salite di oltre
  il 25% in termini reali dal 2017 al 2023, almeno 170 milioni £ l'anno in più per le imprese [fonte: Q3008]. Australia:
  scheme fee nette 1,8 mld AUD nel 2023/24; per gli acquirer 10,3 punti base sulle transazioni nazionali e 166,7 sulle
  internazionali [fonte: Q3009]. Pagos vede alcune voci (token, digital enablement, credential) crescere del 60-250%
  l'anno [fonte: Q3010].
- Valore per cliente [calcolo `Q3_valore_cliente`, con ipotesi dichiarate]: commerciante USA da 1 mld $ di incassi
  carte → 15,7 M$ di commissioni; se il 5% è recuperabile o risparmiabile e la nostra quota è 25%, a noi 196.250 $
  l'anno; con 10% e 50%, 785.000 $. Commerciante UE da 200 M€ (commissioni ipotizzate 0,5-1%): 5.000-100.000 € l'anno.
  **Sotto i 200 M di incasso il valore per cliente è piccolo**; il prodotto ha senso per i grandi.

**(4) Difendibile contro "lo rifaccio con Claude e open source"?**
- Cosa servirebbe al cliente: (a) le tabelle interchange di ogni regione e di ogni versione nel tempo (sono pubbliche,
  ma con molte condizioni: prodotto, chip/e-commerce/contactless, MCC di governo, beneficenza, servizi finanziari, tetti
  e minimi, incentivi per dati di linea; esempio Visa intra-EEA: consumer 0,20-0,30%, commerciali 1,30-1,90% con
  minimo 0,35 € e tetti 0,50-1,50 € per certi MCC [fonte: Q3029]); (b) il catalogo delle scheme fee, che **non è
  pubblico** e cambia spesso [fonte: Q3008, Q3009, Q3010]; (c) la classificazione della carta (BIN → prodotto); (d)
  un lettore per il formato di ogni acquirer (Adyen ha decine di colonne configurabili e "journal type" diversi
  [fonte: Q3027]).
- Cosa non si copia in 2-3 settimane [deduzione]: il catalogo delle scheme fee e il loro storico (si costruisce
  leggendo le fatture di molti clienti, mese dopo mese), i lettori per molti acquirer, il confronto fra clienti. Onesto:
  un grande commerciante con **un solo** acquirer e un team pagamenti potrebbe rifarsi il controllo dell'interchange
  sui propri dati in poche settimane; non avrebbe il catalogo delle scheme fee né lo storico.

**(5) Perché 5-6 mesi con Claude:** non è il codice. È (a) la **coda lunga delle tariffe**: interchange per regione,
paese, prodotto, canale, MCC, con versioni ad aprile e ottobre [fonte: Q3029, deduzione sulle date]; (b) le **scheme
fee non pubbliche** da ricostruire dalle fatture reali; (c) la **correttezza**: una richiesta di rimborso sbagliata
all'acquirer brucia la fiducia del cliente e la relazione con l'acquirer, quindi ogni regola va provata su dati veri
prima di usarla [deduzione]; (d) i formati di più acquirer, ognuno con casi rari (chargeback, rimborsi, rate,
DCC, transazioni esterne) [fonte: Q3027].

**Il modo diverso (stile Olix):** CMSPI è consulenza per i Global 500 [Q3006]; Pagos è un abbonamento che **segnala**
le variazioni [Q3010]; Merchant Advocate tratta in USA [Q3007]. Noi: **ricalcolo completo di ogni transazione** ("quanto
dovevi pagare") con la pratica di rimborso pronta, **all'indietro sui mesi passati** e poi ogni mese, pagato solo a
percentuale; segmento iniziale: commercianti grandi ma non Global 500, multi-paese e multi-acquirer in UE/UK, e chi
incassa molte carte commerciali (interchange non limitato, 1,30-1,90% [Q3029]) [deduzione: che questo segmento sia
poco servito **non è verificato**].

**(6) Prima prova gratis (2-3 settimane):** scaricare le tabelle interchange pubbliche (Visa intra-EEA [Q3029] e
nazionali; Mastercard era bloccata, Q3096) e il **report di esempio pubblico di Adyen** (link nella pagina [Q3027]);
scrivere il motore che assegna a ogni riga la tariffa attesa e misura quante righe riesce a classificare e con che
scarto rispetto alla colonna "Interchange". Prova solo la parte tecnica; il risparmio vero si misura solo con 12 mesi
di report di un commerciante (pilot).

**Esito: candidato forte, con una condizione.** Mercato validato e multi-paese (CMSPI, Pagos, Merchant Advocate;
regolatori UK e Australia che confermano complessità e aumenti [Q3008, Q3009]); 5-6 mesi per un motivo concreto (tariffe
in coda lunga, scheme fee non pubbliche, correttezza). Condizione: vale solo per clienti grandi (calcolo); sotto i
200 M di incasso carte la quota per cliente è di pochi migliaia l'anno.

---

## Scheda B - Sottopagamenti delle assicurazioni agli ospedali USA

**Cosa vendiamo e a chi:** un software che legge i contratti fra ospedale e assicurazioni, calcola quanto ogni
pratica doveva essere pagata, la confronta con il pagamento arrivato (anche sulle pratiche già chiuse a saldo zero) e
prepara il ricorso; a ospedali e gruppi ospedalieri USA.

**(1) Chi lo vende già:** Aspirion (ContractIQ: LLM che leggono i contratti, ma "U.S.-based attorneys and clinicians
who validate every finding"; 79% dei recuperi sopra 1.000 $, venditore) [fonte: Q3003]; TruBridge (oggi di IKS Health;
database dei contratti, verifica di ogni pagamento, ricorsi, "dedicated reimbursement specialists", oltre 1.500
clienti) [fonte: Q3004]; Revecore (recupero sottopagamenti, piattaforma ReClaim) [fonte: Q3017]; Turquoise (Medicare
Pricer gratuito fino a 10.000 pratiche al mese, contratti e prezzi) [fonte: Q3019]; Experian Health, R1, Savista,
Kodiak (citati negli estratti di ricerca; R1 bloccata Q3002, Savista senza dati Q3035).

**(2) In casa?** Difficile per gli ospedali: Turquoise scrive che molti non hanno "the engineering bandwidth" per usare
il codice CMS e che la stessa logica viene rifatta "over and over" da consulenti, venditori, ospedali [fonte: Q3019].
Una rete gestisce "hundreds of payer agreements" con tariffari, esclusioni, tetti [fonte: Q3003].

**(3) Chi paga e quanto:** firma il CFO o il direttore del ciclo dei ricavi [fonte: Q3004]. Perdita: 1-3% del ricavo
netto dei pazienti (NPR) secondo analisi citate da Becker's; i programmi di recupero rendono lo 0,25-1,25% del NPR; per un
sistema da 2 mld $, lo 0,5% sono 10 M$ (venditore) [fonte: Q3017]. Kodiak: circa 8 centesimi per dollaro fatturato alle
assicurazioni commerciali non pagati o ripresi, contro circa 3 per Medicare [fonte: Q3016]. A noi (ipotesi quota
20-30%): 250.000-1.875.000 $ l'anno per un ospedale da 500 M$ di NPR [calcolo]. Che il settore paghi **a percentuale**
l'ho visto solo negli estratti di ricerca (R1 "100% contingency", Savista): **non verificato** su pagina letta.

**(4) Difendibile?** La parte Medicare non lo è più: CMS pubblica il codice Java e gli eseguibili di tutti i 10 Pricer
[fonte: Q3015] e Turquoise li offre gratis [fonte: Q3019]. Resta la coda lunga dei contratti commerciali e i ricorsi.

**(5) Perché 5-6 mesi:** contratti scritti in modo diverso per ogni assicurazione (esclusioni, tetti, "percentuale di
Medicare"), riduzioni di DRG che "do not show up clearly in standard remittance files" [fonte: Q3016], regole del
pagatore che cambiano; un errore produce ricorsi persi e lavoro sprecato [deduzione].

**Il modo diverso:** solo software sulle pratiche a saldo zero, per gli ospedali piccoli senza ingegneri [deduzione];
ma TruBridge serve già ospedali rurali e di comunità [Q3004].

**(6) Prima prova gratis:** Pricer CMS eseguibili [Q3015] su pratiche sintetiche; un contratto "percentuale di Medicare"
scritto a mano; misurare la differenza fra prezzo atteso e pagato. 2-3 settimane. Dati veri: solo con un ospedale.

**Esito: candidato debole.** Soldi veri e grandi per cliente, ma: solo USA; affollato (almeno 5 concorrenti letti); il
recupero richiede persone (avvocati e clinici per i ricorsi [Q3003]), quindi non è "solo software"; la parte tecnica
più nota (prezzo Medicare) è già gratuita [Q3019].

---

## Scheda C - Recovery audit della contabilità fornitori (pagamenti doppi, crediti persi)

**Cosa vendiamo e a chi:** un software che legge 2-3 anni di pagamenti ai fornitori dagli ERP (anche più ERP e più
paesi) e trova pagamenti doppi, prezzi sbagliati, note di credito mai usate; a aziende con spesa fornitori di 1-10 mld.

**(1) Chi lo vende già:** apexanalytix ("$9 billion in overpayments prevented or recovered annually", venditore; fee
"20 to 30 percent" del recuperato; recupero tipico 0,1% della spesa) [fonte: Q3001]; PRGX (oltre 30 paesi, 1,8 mld $
recuperati l'anno nella sezione "About" e 2 mld $ in fondo alla stessa pagina: i due numeri non tornano; AI più revisori
umani; fonti di errore: prezzi retroattivi, ERS, crediti e sconti persi, resi, termini di pagamento) [fonte: Q3030].

**(2) In casa?** In parte: SAP ha un controllo dei doppioni, con limiti noti (estratti di ricerca; la pagina SAP Q3031
è bloccata: **non verificato**). PRGX dice che "experts are essential for determining truth" [fonte: Q3030].

**(3) Chi paga e quanto:** il CFO; spesa 5 mld × 0,1% = 5 M$, fee 25% = 1,25 M$ (esempio del venditore, rifatto nel
calcolo) [fonte: Q3001; calcolo]. È un incasso in gran parte una tantum sul periodo controllato [deduzione].

**(4)-(5) Difendibile e 5-6 mesi?** Poco [deduzione]: trovare i doppioni è un problema noto e si fa in poche settimane;
la parte lunga (chiedere i rendiconti ai fornitori, convincerli a restituire) è lavoro di persone, non di software.
La coda lunga dei formati ERP è vera ma i due grandi ci lavorano da decenni.

**Il modo diverso:** continuo e solo software per aziende medie (spesa 0,5-2 mld) [deduzione; che siano poco servite
non è verificato].

**(6) Prima prova gratis:** dati sintetici di contabilità fornitori con doppioni inseriti a mano; 1 settimana. Non
prova nulla sul mercato.

**Esito: candidato debole.** Mercato vero e multi-paese, fee a percentuale provata [Q3001], ma il motivo "5-6 mesi"
non regge: la parte difficile è umana.

---

## Scheda D - Demurrage e detention dei container (controllo delle fatture delle compagnie marittime)

**Cosa vendiamo e a chi:** un software che ricostruisce i giorni liberi e gli eventi di ogni container (arrivo,
disponibilità, ritiro, riconsegna), ricalcola demurrage e detention e contesta le fatture sbagliate o incomplete; a
importatori ed esportatori con molti container.

**(1) Chi lo vende già:** BlueCargo (seed 11 M$ nel 2023, 15 M$ in tutto; oltre 1.200 aziende ai porti di Los Angeles
e Long Beach; fondatrici che venivano da Navis, il sistema operativo dei terminal) [fonte: Q3023]; DemurrageIQ e
Northbound (solo estratti di ricerca: **non verificato**).

**(2) In casa?** Non ho trovato prove [non verificato].

**(3) Chi paga e quanto:** le nove compagnie più grandi hanno fatturato circa 8,9 mld $ di demurrage e detention nei
traffici USA fra 2020 e 2022 [fonte: Q3022]. Dal 28/5/2024 negli USA una fattura senza i dati obbligatori (date dei
giorni liberi, data di disponibilità, giorni addebitati...) "eliminates any obligation of the billed party to pay"
[fonte: Q3022]; fatture entro 30 giorni, almeno 30 giorni per contestare [fonte: Q3021, Q3022]. Quota tipica dei
servizi (percentuale?): **non verificata**. Quanta parte delle fatture è sbagliata: **non trovata**.

**(4)-(5) Perché 5-6 mesi:** i dati degli eventi vanno presi terminal per terminal (BlueCargo è nata proprio da lì
[Q3023]); le definizioni cambiano per regione (in America Latina e Oceania i termini sono invertiti, in Canada i giorni
liberi sono uniti) [fonte: Q3021]; tariffe per compagnia, porto e tipo di container [fonte: Q3021].

**Il modo diverso:** usare la regola FMC come leva legale automatica (fattura incompleta = non dovuta) su tutte le
fatture, non solo su quelle che il cliente nota [deduzione].

**(6) Prima prova gratis:** prendere le tariffe pubbliche di demurrage di qualche compagnia e scrivere il controllo dei
campi obbligatori FMC su fatture inventate; 1-2 settimane. Che le tariffe siano pubbliche: **non verificato**.

**Esito: candidato debole.** Leva legale vera (USA) e problema globale, ma prezzo a percentuale e tasso di errori non
verificati; la parte lunga (dati dei terminal) è già il vantaggio di BlueCargo.

---

## Scheda E - Ricavi persi per codifica e fatturazione negli ospedali europei (es. Francia, T2A)

**Cosa vendiamo e a chi:** software che rilegge codifica e fatturazione degli ospedali (in Francia: ACE, PMSI) e trova
le prestazioni non fatturate; a ospedali pubblici e privati.

**(1)** Leyton Francia: missione di "optimisation" delle ACE e del codice dei ricoveri; "+10M€ de recettes
supplémentaires" per i clienti nel 2023; 4 consulenti senior; il prezzo non è scritto [fonte: Q3014].
**(2)** Gli ospedali hanno uffici interni di codifica [deduzione]. **(3)** Quota a percentuale: **non verificata**.
**(4)-(5)** Ogni paese ha il suo sistema (raggruppatore, regole di codifica): coda lunga vera ma **una per paese**
[deduzione]. In USA l'OIG considera rischiose le consulenze pagate a percentuale per aumentare i rimborsi (estratto
di ricerca: **non verificato**). **(6)** Non c'è un dato pubblico di ospedale su cui provare [deduzione].

**Esito: scartato.** Dipende dalle regole di un paese per volta e il mercato (prezzo, dimensione) non è dimostrato con
fonti; Leyton dichiara solo 10 M€ di ricavi recuperati per i clienti in un anno [Q3014].

---

## Scheda F - Payment integrity per assicurazioni sanitarie USA (pagamenti in eccesso ai medici e agli ospedali)

**Cosa vendiamo e a chi:** regole e controlli sulle pratiche, prima o dopo il pagamento, per assicurazioni sanitarie
USA, pagati a percentuale del risparmio.

**(1)** KLAS 2025: Cotiviti e Optum hanno l'offerta più ampia; HealthEdge, Lyric, Zelis apprezzati; TREND e Machinify
lodati [fonte: Q3026]. Machinify ha comprato Performant per circa 670 M$ (estratto di ricerca, pagine Q3094 bloccate:
**non verificato**). Everest: Cotiviti, Gainwell e Optum quasi l'80% dei ricavi (estratto; Q3095 bloccata: **non
verificato**). **(2)** KLAS: alcune assicurazioni pensano di "insourcing payment integrity operations" e di ridurre i
fornitori; spostamento verso il controllo prima del pagamento [fonte: Q3026]. **(3)** Il modello a percentuale esiste
nei programmi pubblici (estratti sui RAC di Medicare e del Colorado, 18%; non letti: **non verificato**).
**(4)-(5)** Coda lunga di regole di codifica: vera; ma servono integrazione con i sistemi delle assicurazioni e
certificazioni di sicurezza [deduzione]. **(6)** Codifica pubblica CMS (NCCI, MUE) su pratiche sintetiche [deduzione].

**Esito: candidato debole.** Mercato enorme e a percentuale, ma i clienti stanno riducendo i fornitori e portando il
lavoro in casa [Q3026]; vendita enterprise lunga per una persona sola [deduzione].

---

## Scheda G - Controllo delle fatture degli ospedali per le casse malattia tedesche (GKV)

**(1)-(3)** Le casse spendono oltre 90 mld € l'anno per gli ospedali; nel 2023 la quota di fatture controllate dal
Medizinischer Dienst è stata circa l'8% (quota limitata dalla legge dal 2020) [fonte: Q3013].
**Esito: scartato.** Dipende da una legge di un solo paese e da una quota di controlli fissata per legge [Q3013];
pagina GKV vuota (Q3012).

---

## Scheda H - Trattativa sulle licenze software, pagata sul risparmio

**(1)** Redress: 25% del risparmio ottenuto oltre l'offerta finale del cliente; 4.000+ fornitori a confronto, 500+
trattative l'anno, risparmio medio 15% [fonte: Q3020].
**Esito: scartato.** Il valore sta nei dati di centinaia di trattative e nei negoziatori, non in un software da 5-6
mesi [deduzione da Q3020].

---

## Scheda I - Contestazione automatica dei chargeback

**(1)** Chargeflow: prezzo a percentuale del recuperato, 20.000+ commercianti, prove generate da LLM, 100+
integrazioni [fonte: Q3028]; Justt (prezzo a successo, estratti di ricerca).
**Esito: scartato.** Mercato affollato e già venduto a percentuale; le regole dei codici di motivo sono documentate e
il motivo "5-6 mesi" è debole [deduzione da Q3028].

---

## Scheda J - Rimborsi per consegne in ritardo dei corrieri (parcel audit)

**(1)** Intelligent Audit (Catalyst) e altri [fonte: Q3032].
**Esito: scartato.** Dal 2026 UPS e FedEx rimborsano il ritardo solo sui servizi aerei e non sul Ground; finestra di
15 giorni [fonte: Q3032]; si costruisce in pochi giorni [deduzione].

---

## Scheda K - Rimborsi dei dazi IEEPA (USA)

**Esito: scartato (e già in U2).** Evento una tantum: CBP ha costruito CAPE per i rimborsi in blocco dal 20/4/2026; oltre
160 mld $ pagati dalle imprese [fonte: Q3024].

---

## Classifica dei candidati

1. **A - Ricalcolo delle commissioni delle carte (forte):** multi-paese, soldi veri, coda lunga di tariffe e scheme fee
   non pubbliche; solo per clienti sopra circa 200-500 M di incassi con carta.
2. **B - Sottopagamenti ospedali USA (debole):** il valore per cliente più alto (0,25-1,25% del NPR), ma solo USA,
   affollato e il recupero richiede persone.
3. **D - Demurrage e detention (debole):** leva legale FMC e problema globale, ma prezzo e tasso di errori non verificati.
4. **C - Recovery audit fornitori (debole):** fee 20-30% provata, ma la parte difficile è umana.
5. **F - Payment integrity USA (debole):** i clienti portano il lavoro in casa.
6. **E, G, H, I, J, K: scartati.**

## Cosa non ho potuto verificare

- Divisione tipica dei risparmi negli audit delle carte (50/50 o altro): solo estratti di ricerca.
- Raccolta di Pagos (44 M$): pagina bloccata.
- Che i commercianti fra 200 M e 1 mld di incassi con carta siano poco serviti da CMSPI e Pagos.
- Quanta parte delle commissioni delle carte è davvero recuperabile (ho usato ipotesi 2-10%); CMSPI dà solo "1 fattura
  su 4 con errori" sui suoi clienti (venditore).
- Commissioni totali dei commercianti in UE (ho usato ipotesi 0,5-1%).
- Prezzo a percentuale nel recupero dei sottopagamenti ospedalieri (R1 bloccata, Savista senza dati).
- Quote di mercato nella payment integrity (Everest bloccata) e acquisizione Machinify-Performant (pagine bloccate).
- Limiti del controllo doppioni di SAP (pagina bloccata).
- Prezzo e tasso di errori nel controllo di demurrage/detention; se le tariffe delle compagnie sono pubbliche.
- Posizione dell'OIG sulle consulenze a percentuale nella codifica (solo estratti).
- Se un cliente pagherebbe: nessun cliente contattato (regola).
