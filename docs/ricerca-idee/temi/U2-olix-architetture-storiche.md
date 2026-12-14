# U2 - Architetture rimaste per motivi storici (giro "OLIX da zero", 14/12/2026) - versione 3

> **IN BREVE - cosa resta dell'idea A (drawback) dopo due revisioni (versione 3, 14/12/2026)**
>
> - **Forma scritta (noi prepariamo, un broker firma, prendiamo una %): scartata** per legge (prove sotto).
> - **Resta una forma, V1a:** software dato in licenza all'importatore-esportatore che presenta il drawback **da sé**
>   ("own account", R4002:27). Il suo personale sceglie il metodo e le regole (per esempio uno dei metodi contabili
>   ammessi da 19 CFR 190.14, U6018:52-57); il software prende i dati già dichiarati (dichiarazioni d'importazione ed
>   esportazione), esegue le regole, fa i conti e prepara il file che **l'importatore** invia con il suo accesso ABI.
>   Nessuna fonte la vieta; le decisioni CBP più vicine sono contrarie solo quando **il software sceglie** i dati
>   (H068278, H350722, H290535). Condizioni precise e prove: sezione "V1a".
> - **Ancora aperte ma deboli:** V1b (il software suggerisce o sceglie gli abbinamenti: tre decisioni vicine contro,
>   nessuna a favore), V2 (software ai broker a prezzo per pratica), V3 riformulata (formazione e dati grezzi, senza
>   valutare). V4 (protest) è aperta ma fuori dalla riga "cosa vendiamo".
> - **Valore che resta in V1a:** l'importatore paga un canone invece del 10-30% al broker [U2019; U2033:77]; conviene
>   solo a chi ha già personale doganale (fai-da-te "raro", privilegi, cauzione, personale [U4004:252-253]; "above
>   ~$500K/year" [U4026:77]). L'ottimizzazione degli abbinamenti **non** è un vantaggio di V1a: le regole le sceglie
>   l'importatore, e per i metodi contabili la legge fissa il metodo per almeno un anno (U6018:52).
> - **Mercato contato su "cosa vendiamo"** (non sui rimborsi; `calcoli/U2_mercato_software.*`): V2 = pratiche x prezzo
>   = **0,23-0,51 M$/anno** al solo prezzo verificato (9,95 $, CargoWise); 2,3-51 M$ con prezzi ipotetici (100-1.000 $).
>   V1a = clienti x canone (25-150 k$/anno, venditore): **0,25-1,5 M$/anno ogni 10 clienti**; il numero di importatori
>   che fanno da sé **non è noto**. Il drawback non chiesto ha **limite basso 0** con soli dati ufficiali.
> - **Modello di prezzo del progetto (pilot fisso, poi % del risparmio verificato):**
>   - V1a: **pilot fisso sì**. **% del risparmio: non vietata da nessuna regola trovata** se il fornitore non fa
>     customs business (111.36(b) riguarda gli accordi dei broker, R4004:17), ma **non verificata** davanti a CBP: un
>     compenso legato a ogni pratica avvicina il fornitore alla pratica stessa (deduzione; CBP avverte su tariffe
>     "tied to the entry", J3036:497). Forma più prudente: % del risparmio sul **costo del servizio** (compenso del
>     broker evitato), misurato una volta l'anno: **non verificato**.
>   - V2: **pilot fisso sì; % no** (vicina alle commissioni vietate, U4003:66-74; U4001:74-80). Solo prezzo fisso.
>   - V3 riformulata: **pilot fisso sì; % no** (niente benefici dal lavoro del broker, R4008, HQ 113715).
> - **Nessuna forma è scartata senza prova. La decisione resta a Mirko.** La prova che decide V1a è una richiesta di
>   ruling a CBP (gratis; la può chiedere chiunque abbia un interesse diretto, U6017:44): serve il suo "sì".

Ricercatore: Claude (sotto-agente). Partito da zero: non ho letto memo, registro né altre schede (versione 1).
**Versione 3 (14/12/2026):** corretta dopo la revisione esterna `revisione-U2-giro2.md` (14 rilievi). Risposta punto
per punto in `docs/ricerca-idee/risposta-revisione-U2-giro2.md`.
**Versione 2 (14/12/2026):** corretta dopo la revisione esterna `revisione-U2-giro1.md` (18 rilievi). Risposta punto
per punto in `docs/ricerca-idee/risposta-revisione-U2-giro1.md`. In questa versione ho letto anche la scheda J3 e le
sue fonti legali (la revisione lo richiedeva).
Metodo: WebSearch per trovare, `prendi.py` per scaricare, lettura a blocchi.
Nota onesta sulla lettura: nelle pagine piene di menu (U2015, U2022, U2024, U2027, U2028, U2031, U2033) ho letto
tutte le righe di testo; le righe di menu brevi le ho scorse a parte (per U2028 e U2031 le ho stampate e lette).

**ID letti per intero, versione 1 (25):** U2001, U2002, U2004, U2005, U2006, U2007, U2009, U2010, U2011, U2013, U2014,
U2015, U2017, U2018, U2019, U2020, U2022, U2024, U2025, U2027 (i numeri dentro la pagina sono spariti nel testo
scaricato), U2028, U2031, U2032, U2033, U2034.

**Fonti nuove della versione 2.** Lette per intero (testo utile): U4001 (CBP HQ H290002), U4002 (HQ H302355), U4003
(HQ H276784), U4004 (Alliance, fai-da-te o gestito), U4008 (CargoWise drawback), U4013 (19 CFR 143.1), U4015 (STR su
H326926), U4017 (HQ H068278), U4019 (Sourcemap su H350722), U4027 (MIC, drawback USA). Lette **solo nelle parti
pertinenti** (non per intero): U4007 (GingerControl, tariffe delle piattaforme), U4009 e U4016 (CargoWise, FAQ e
listino), U4010 (Descartes), U4012 (Wisp, righe 1-200 di 297; è una pagina pubblicitaria), U4014 (19 CFR 190.2),
U4022 (DHS OIG-20-07, pagine 1-4), U4023 (Census FT-900 finale 2025, tabelle dei totali e delle riesportazioni),
U4026 (Tariffs Tool). Rilette quelle della revisione: R4001-R4005, R4007-R4011. Lette dalla scheda J3 (ramo
`claude/agenti`): J3036 (HQ H350722), J3037 (HQ 114199), J3022 (Pax/Sacra), J3020, J3029, J3044 (dati Tesoro).

**Totale ID letti per intero (versioni 1 e 2): 35** (25 + 10).

**Fonti nuove della versione 3 (U6001-U6018).** Lette per intero: U6002 (HQ 114654, testo su un sito terzo,
open-gov.usebase.io, non su CBP), U6015 (Federal Register 19/1/2018, stima CBP delle pratiche di drawback), U6016
(idem 2014), U6017 (19 CFR 177.1), U6018 (19 CFR 190.14, eCFR). Lette nelle parti pertinenti: U6003 (190.14 su
Cornell, stessa norma), U6008 (FTZ Board, rapporto annuale 2023: totali ed esportazioni), U6011, U6013, U6014
(Federal Register 2020 e 2025: solo il modulo 7553). Bloccate o vuote: U6001 (eCFR, CAPTCHA), U6005 (CATAIR drawback
CBP, 403), U6006 (UPS, 403), U6007 (archivio web, connessione rifiutata), U6009 (Kroll, 403), U6010 e U6012 (Justia,
403). U6004 (avviso CBP sull'elenco dei venditori ABI) contiene solo il link all'elenco, che resta bloccato.
**Totale ID letti per intero: 40** (35 + 5).

**Pagine bloccate (9 + 8):** U2003, U2008, U2012, U2016, U2021, U2023, U2026, U2029, U2030 (versione 1); U4005 (FAQ CBP
drawback, 403), U4006 e U4011 (elenco CBP dei venditori di software ABI, 403), U4018 (Barnes Richardson, nessuna
risposta), U4020 e U4021 (GAO-20-182, 403), U4024 (HSToday, 403), U4025 (G2, DutyCalc, 403).

**Calcoli:** `docs/ricerca-idee/calcoli/U2_drawback.py/.awk/.out` (rifatto: secondo modo con un'altra base dati),
`U2_deduzioni.py/.awk/.out` (aggiunto il tetto del "sotto soglia"), `U2_edi_freight.py/.awk/.out` (aggiunto
l'errore medio della fonte per D; versione 3: le due letture della fonte), `U2_mercato_software.py/.awk/.out`
(versione 3: mercato delle varianti a software, pratiche x prezzo e clienti x canone; limite basso del non chiesto con
il tetto 7,49 mld $ e senza zone franche).

---

## Il filo comune trovato (in breve)

Tre processi enormi sono costruiti attorno a un limite di decenni fa: **il tempo di un esperto umano costava più
della pratica piccola**. Quindi esistono **soglie**: sotto una certa cifra la pratica non si fa.
- Rimborso dazi (drawback): i broker "rifiutano pratiche sotto 100.000 $" e prendono il 10-20% [fonte: U2019,
  dichiarazione di una startup]; i fornitori tradizionali "trascurano" i clienti sotto 500.000 $/anno [fonte: U2033, venditore].
- Deduzioni dei retailer: mediana di "cancellazione automatica senza indagine" sotto 25 $, fino a 100-250 $ in
  cosmetica [fonte: U2011, indagine CRF 2012 su 493 aziende]; Bissell cancellava deduzioni fino a 500 $ [fonte: U2014, venditore].
- Audit fatture di trasporto: una guida consiglia di indagare solo le differenze "oltre 50 $ o il 5%" (è un esempio di
  soglia consigliata, non una regola del mercato) [fonte: U2017:179].
- EDI: si paga ancora "a kilo-carattere", un prezzo nato dalle bollette telefoniche pre-Internet [fonte: U2007, U2001].

Con agenti AI il costo marginale di una pratica crolla, la soglia scende, e una fetta di soldi oggi abbandonata
diventa recuperabile: questa è la "nuova economia" [deduzione]. Il modello "% del recuperato" esiste nei tre casi
[fonte: U2013, U2017, U2033], **ma per il drawback è riservato a chi ha la licenza di broker**: chi non ce l'ha non
può prendere una percentuale legata alle pratiche (vedi Idea A) [fonte: R4004:17; R4008; U4003].

---

## Idea A - Recupero dazi doganali USA (duty drawback) per importatori-esportatori medi

**Cosa vendiamo e a chi (forma scritta nella versione 1):** un software (con un partner doganale che firma e invia)
che incrocia anni di importazioni ed esportazioni di un'azienda USA, calcola il rimborso e prepara la pratica; per
importatori che riesportano, con recupero annuo 50.000-500.000 $; pagato a percentuale del rimborso.

**Stato dopo due revisioni: questa forma è scartata** (prove sotto, "Il vincolo di legge"). **Resta in piedi V1a**
(software all'importatore che fa da sé, regole scelte dal suo personale); V1b, V2, V3 riformulata e V4 sono aperte
ma deboli (tabella "Varianti"). La decisione finale è di Mirko.

### Il vincolo di legge (nuovo, rilievi R1, R2, R3)
Non sono un avvocato; ho letto i testi ufficiali e le decisioni CBP scaricate per intero. Un parere legale non c'è.
- **Preparare è riservato, non solo firmare.** "Customs business" comprende il drawback e "the preparation ... of
  documents ... intended to be filed with CBP ... whether or not signed or filed by the preparer" [fonte: R4001:26,
  19 CFR 111.1]. Per farlo per altri serve la licenza; non serve solo a chi lavora "solely on his own account"
  [fonte: R4002:27, 19 CFR 111.2(a)(2)(i)].
- **CBP lo ha deciso proprio per il drawback:** un consulente senza licenza non può preparare né aiutare a preparare
  pratiche; "The fact that the client will sign and file them is immaterial"; multa fino a 10.000 $ a pratica
  [fonte: J3037:69-75, HQ 114199]. Nel 2010 una società di "data mining" senza licenza è ammessa **solo perché**
  "neither evaluates the data, nor prepares the drawback claims. It merely transmits the data", e "may not benefit
  directly" dal lavoro di drawback del broker (HQ 113715 del 1997) [fonte: R4008, HQ H097816].
- **Il software che decide i dati è "preparazione".** Un fornitore di software senza licenza che "prepares the entry
  from the data supplied by the importer" fa customs business [fonte: U4017:88, HQ H068278, scenario 1]; lo strumento
  OCR dato agli importatori "irrespective of whether" usino un broker è customs business [fonte: J3036:271-273];
  "an individual broker or other licensed person must have a role in specifying what information ... is
  automatically generated by the tool's decision matrix"; "A tool does not constitute a 'person'" [fonte:
  J3036:425-430]. Il controllo del broker dopo non sana [fonte: R4010:69-73, HQ H326926].
- **La percentuale.** Un broker non può dividere con un non licenziato i compensi del customs business [fonte:
  R4004:17, 19 CFR 111.36(b)]; CBP vieta le commissioni legate a pratiche ("percentage of the entry fee ... per
  importer or per shipment") e ammette importi fissi "not tied to any particular transaction" [fonte: U4003:66-74, HQ
  H276784; U4001:74-80, HQ H290002; U4002:87-93, HQ H302355]. Eccezione: i **dipendenti** del broker possono avere
  provvigioni [fonte: U4002:96].
- **Il luogo.** Il customs business si fa dentro il territorio doganale USA [fonte: R4003:10, 19 CFR 111.3(a);
  R4010:71]. Se il fondatore è fuori USA: J3 lo dice (J3 righe 75-76), **io non l'ho verificato**.

[deduzione] Quindi "noi abbiniamo e prepariamo, un broker firma, prendiamo una %" è contrario a tre regole insieme
(preparazione, divisione dei compensi, luogo). Non è un rischio da chiudere: è la forma che cade.

### Avvocato del diavolo (prima)
- I numeri "soldi non chiesti" più grandi sono di venditori: ">10 mld $" (Caspian) [fonte: U2018], "10 mld $ = 80%
  del rimborsabile" (Pax) [fonte: U2019]; 3-4 mld $/anno è una stima di **specialisti** (2018-2020), non un dato
  ufficiale [fonte: U2024:156]. **Dato ufficiale trovato:** drawback chiesto a CBP 1,25 mld $ nel 2018, media
  2011-2018 896 M$/anno [fonte: U4022:126-142, DHS OIG-20-07, dati CBP]. (Nella versione 1 avevo scritto "~1 mld $
  ufficiale chiesto": era una stima di stampa di un importo restituito [fonte: U2024:156]; corretto.)
- Le regole cambiano spesso: dazi IEEPA annullati e rimborsati (130,94 mld $ al 24/11/2026) [fonte: U2028:104]; drawback
  della Section 232 quasi chiuso dal 6/4/2026 (resta solo la via manifattura per merce di paesi partner) [fonte:
  U2033:205]; Section 122 solo per merci entrate dal 24/2 al 23/7/2026 [fonte: U2033:61].
- **Vincolo di legge** (sezione sopra): la forma scritta cade.
- CBP controlla di più le pratiche automatiche [fonte: U2022:88]; GAO 2019: 35.000 pratiche per 2 mld $ non controllate
  [fonte: U2024:165]. Multa per lavoro senza licenza fino a 10.000 $ a violazione [fonte: U4017:74; J3037:75].
- "Le aziende piccole possono non avere abbastanza volume" [fonte: U2022:88]. Il segmento "piccoli" è già conteso:
  Caspian cita clienti con rimborsi "a 6 cifre" [fonte: U2018:65-72], Pax dichiara di servire brand sotto 50 M$ di
  vendite [fonte: U2019].

### Difensore (poi) - corretto
- La soglia storica è documentata da tre venditori diversi: Pax (broker sotto 100k$ no) [U2019], GingerControl
  (sotto 500k$ trascurati) [U2033:63, 150-151], AIM/Caspian (">90% degli aventi diritto non chiede") [U2022:43, 48].
- Il drawback non chiesto: 5,5-6,9 mld $/anno senza la 232 e 7,6-9,6 con la 232 nella **parte comune** dei due metodi,
  ma il minimo viene solo dalla stima degli specialisti; con soli dati ufficiali il limite basso è **0** (vedi (3)).
  **Non è il nostro mercato** (sono soldi dell'importatore): il mercato delle varianti è in (3).
- **Esistono fornitori di software di drawback in vendita, a canone o a pratica, non contestati pubblicamente
  (licenza di broker: non verificata):** CargoWise (WiseTech, Australia) fa "the necessary calculations" del drawback
  e lo invia in ACE [fonte: U4008:190], ma le righe della pratica le sceglie l'operatore del broker [U4008:187-188]; lo
  fa pagare ai broker **9,95 $ per pratica** ("Import, Inwards Duty Deferral/FTZ, Drawback Procedures ... Per Formal
  Procedure $9.95": stesso prezzo per ogni procedura formale, non un prezzo fatto per il drawback) [fonte:
  U4016:217-224, listino], e la tariffa va per difetto in fattura all'importatore come "CargoWise Automation Fee" [fonte:
  U4009:185, 208]. MIC (Austria) vende un software di drawback USA con "automated reconciliation" e "configurable stock
  withdrawal logic", cioè regole configurate dal cliente [fonte: U4027:106, 111]. "DutyCalc", usato dal "90%" dei
  fornitori di drawback [fonte: J3022:111, detto dalla CEO di Pax]; che non abbia licenza: nessuna fonte. (Pax non è
  un esempio: si definisce "the AI-native broker" [J3020:51].)
- **CBP ha già trattato il caso "software ABI installato presso chi dichiara da sé":** in HQ 114654 (1999) una società
  senza licenza installa software ABI presso aziende che dichiarano in proprio; CBP vieta solo il consiglio specifico,
  le discussioni con CBP senza il cliente e la preparazione per il cliente, e ammette istruzione generale e audit dopo
  la dichiarazione [U6002:39-41, 56-63]. L'installazione del software in sé non è indicata come customs business
  (lettura mia: la decisione non lo dice in modo esplicito).
- **Il fai-da-te dell'importatore è legale e servito da software:** "Can I file duty drawback myself? Yes, through ACE
  if you are an ABI-certified filer" e, nel percorso fai-da-te, "You license drawback software ... and run the
  matching yourself" [fonte: U4004:219, 252-253, Alliance, che è un broker concorrente]. Gli importatori sono ammessi ad ABI
  [fonte: U4013:21, 19 CFR 143.1(a)(2)].
- Il lavoro sui dati pesa davvero: CAPE (rimborsi IEEPA) ha respinto 6,99 milioni di righe per errori di formato e
  dati [fonte: U2028:140-143]. **Non è una prova sul drawback** (sono dichiarazioni IEEPA, e gli importatori danno la
  colpa anche al software CAPE): lo tengo solo come indizio.
- (Tolto dalla versione 1: "GingerControl prova che una software-house senza licenza può stare sul mercato a %". La
  fonte dice il contrario: ha un broker con licenza che rivede [U2033:57], sede in Texas [U2033:415], "is not a customs
  broker ... does not file entries" [R4009:236], ha tolto la contingency [U2033:61].)

### Le 5 caratteristiche OLIX (forma scritta / varianti)
1. **Grande collo di bottiglia: in parte.** Ore di specialisti e soglie [U2019, U2033:63]; ma i numeri del "non
   chiesto" grandi sono di venditori; il dato ufficiale è sul chiesto (1,25 mld $ nel 2018) [U4022:139].
2. **Architettura alternativa: no.** Abbinamento algoritmico + lettura AI è già il prodotto di Pax, Caspian, Alliance
   ("global optimization") [J3022:118-125; U4004:219]. Stesso processo, stesso approccio. (Zollback tolto: compare
   solo in una pagina pubblicitaria, U4012.)
3. **Vantaggio strutturale: no.** La dipendenza dal broker con licenza è obbligatoria per legge quando si lavora per
   altri [J3036:425-430]. Nella variante V1a (l'importatore fa da sé) la dipendenza si sposta sul personale
   dell'importatore, non sparisce.
4. **Mercato grande: sì per la forma scritta (rimborsi), NON dimostrato per le varianti a software.** Dazi FY2025 195
   mld $ [U2032:81]; drawback chiesto 0,63-1,25 mld $/anno nel 2011-2018, media 0,9 [U4022:131-141]. Ma per le varianti
   si conta quello che pagano a noi: V2 0,23-0,51 M$/anno al prezzo verificato; V1a 0,25-1,5 M$/anno ogni 10 clienti,
   numero di clienti non noto [`U2_mercato_software.out`]. Concorrenti con soldi: Caspian 5,4 M$ seed [U2018:22], Pax
   4,5 M$ [J3020:70], broker storici.
5. **Nuova economia: in parte.** Le pratiche da 50-500k$ diventano convenienti con l'AI [deduzione], ma la fascia è già
   contesa (Caspian, Pax, Flexport) [U2018:65-72; J3 righe 116-119].
**Non è "stile OLIX"** nella forma scritta (1 sì, 2 in parte, 2 no).

### Regola severa (non è una configurazione)
Non c'è nessuna impostazione di Linux/Kubernetes o dell'ERP che produca una pratica di drawback: servono dati di anni
da sistemi diversi (dichiarazioni doganali, esportazioni AES, polizze, SKU) collegati tra loro [fonte: U2020, U2022].
Esistono però **moduli di drawback già in vendita** (CargoWise per i broker [U4008], MIC [U4027], Oracle, Descartes
[U4010], ONESOURCE, CrimsonLogic [U4026:56]): per un broker che ha già CargoWise, il drawback è "una funzione in più
pagata a pratica" [U4016]. La regola passa solo per chi non ha già uno di questi sistemi.

### (1) Chi lo vende già
- Con licenza e a percentuale: Caspian (ex Flexport, 5,4 M$, licenza di broker propria e collegamento ABI [J3029:26],
  clienti Pakt, UltiMaker, Sunday Golf con "rimborsi a 6 cifre" [U2018:65-72]); Pax (YC S24, 4,5 M$ [J3020:70], "3-5%
  delle vendite indietro per brand sotto 50 M$", numero del venditore [U2019]); Charter, Comstock & Holt, J.M.
  Rodgers, Alliance, C.H. Robinson, Flexport [U2020, U2022, U2024, U4004]. "Zollback" (licenza in casa, a percentuale)
  compare solo in una pagina pubblicitaria [U4012]; J3 non l'ha trovato altrove: non lo conto.
- Software a canone o a pratica (licenza di broker non verificata; non contestati pubblicamente): CargoWise 9,95
  $/pratica [U4016]; MIC [U4027]; Descartes [U4010]; DutyCalc [J3022:111]; licenze enterprise 25.000-150.000+ $/anno
  "depending on transaction volume" [U4026:107]; la stessa riga: "Most importers pay nothing for software directly",
  paga il broker.
- GingerControl: software + "drawback filing partner", prezzo "quoted for scope" [U2033:61]; ha tolto la contingency.
- Prezzi del servizio: contingency 15-30% [U2033:77], 10-20% [U2019]. **Nessun fornitore senza licenza trovato che
  prenda una percentuale del rimborso** (cercato: U4012, U4026, U2033, J3).

### (2) I clienti se lo fanno in casa?
Sì, ma pochi: serve software, accesso ABI, privilegi CBP (4-6 mesi), cauzione specifica per il drawback, personale per
validare e rispondere ai controlli [fonte: U4004]. "Above ~$500K/year" conviene il software in casa [fonte: U4026:77];
"Can I file ... myself? Yes, but it is rare to see in-house filing produce comparable recovery" (venditore) [U2033].

### (3) Chi paga e quanto (calcolo rifatto: `calcoli/U2_drawback.py`, `.awk`, `.out`, `_awk.out`)
Cosa si conta: dazi rimborsabili con il drawback e non chiesti, all'anno; niente IEEPA; due casi, con e senza 232.
Firma: CFO o responsabile trade compliance dell'importatore [fonte: J3, H2044; non l'ho verificato io].
- **Metodo 1 (stima di specialisti scalata, NON conferma dei venditori):** 3-4 mld $ non chiesti su 41,3 mld $ di dazi
  (2018) [U2024:156; U2034:87] applicato alla base FY2025 senza IEEPA: **7,6-10,2 mld $** con la 232 (base 105),
  **5,5-7,3 mld $** senza la 232 (base 75,5 = 195 - 90 - 29,5 [U2032:81, 97, 120]).
- **Metodo 2 (indipendente, altra base dati ufficiale):** rimborsabile sulle riesportazioni = riesportazioni 2025
  420,8 mld $ [U4023:2315] x aliquota media (base / importazioni 2025 3.414,5 mld $ [U4023:376]) x 0,99 x k, meno il
  chiesto (quota ufficiale 2018: 1,25 / 41,3 = 3,03% [U4022:139]). k = quota delle riesportazioni che ha pagato dazi
  all'aliquota media, IPOTESI 0,5-1. Risultato: **3,2-9,6 mld $** con la 232, **2,3-6,9 mld $** senza la 232. Il
  periodo dei dazi (FY2025) e delle importazioni (anno solare 2025) non coincide di 3 mesi. **Direzione dell'errore non
  nota** (corretto nella versione 3, rilievo M2): le riesportazioni Census comprendono merce di zone franche e depositi
  doganali, senza dazi [R9103:620-623], che spinge in alto; manifattura e sostituzione (non contate) spingono in basso.
- **Limite basso che regge (versione 3, `U2_mercato_software.*`, sezione 5):** tolte tutte le esportazioni delle zone
  franche (148,8 mld $ nel 2023 [U6008:151-152, 388], scalate al 2025: 190,3; è più del necessario, perché il 68% degli
  ingressi in FTZ è merce nazionale [U6008:140]) e tutto l'oro esportato (51,7 mld $ [U4023:2312]); restano 178,9 mld $.
  Depositi doganali: nessun dato (restano dentro k). Usando come "chiesto" il tetto ufficiale di tutti i rimborsi FY2025
  (7,49 mld $ [J3044]): non chiesto **-4,8 / -2,0 mld $ con la 232, -5,5 / -3,6 senza** (k = 0,5 / 1). **Limite basso con
  soli dati ufficiali: 0.** Il Metodo 2 non esclude che il non chiesto sia vicino a zero.
- **Parte comune dei due metodi** (non l'unione, rilievo M1): **5,5-6,9 mld $/anno senza 232; 7,6-9,6 con 232**. Il
  minimo della parte comune viene solo dal Metodo 1 (stima di specialisti, non ufficiale).
- **Questi miliardi non sono il nostro mercato** (rilievo A3): sono rimborsi, soldi dell'importatore. Le commissioni dei
  broker (10-30%) sono soldi del broker. Per noi la percentuale nella forma scritta è vietata (R2).

**Mercato delle varianti, contato su "cosa vendiamo" (versione 3, `calcoli/U2_mercato_software.py`, rifatto in
`.awk` con altri procedimenti; uscite `.out` e `_awk.out`).**
Riga: V1a = licenza a importatori-esportatori USA che presentano il drawback da sé; V2 = software ai broker a prezzo
per pratica. Si conta solo quello che pagano a noi.
- **Pratiche di drawback all'anno, due modi indipendenti:** (1) GAO: oltre 35.000 pratiche ACE dal 24/2/2018 al
  23/8/2019 [U2024:165; U4022:113] = **23.440/anno** (basso: in quel periodo valeva ancora il vecchio regime,
  U4022:99); (2) CBP, stima ufficiale del 19/1/2018: modulo 7551 "Drawback Entry", **2.516 dichiaranti, 50.836
  pratiche/anno**, 29.652 ore [U6015:151-165] (l'awk la rifà dalle ore: 50.832). Nel 2014: 6.000 dichiaranti, 120.000
  pratiche [U6016:93-95]. Dati del 2018: oggi i volumi sono probabilmente più alti (**non verificato**).
- **V2 = pratiche x prezzo:** al solo prezzo verificato (9,95 $, CargoWise [U4016:217-224]) **0,23-0,51 M$/anno**; con
  prezzi IPOTETICI 100 $ = 2,3-5,1 M$; 1.000 $ = 23-51 M$.
- **V1a = clienti x canone:** licenze 25-150 k$/anno [U4026:107, venditore] = **0,25-1,5 M$/anno ogni 10 clienti**. Quanti
  importatori presentano il drawback da sé: **non trovato**. Tetto irrealistico: tutti i 2.516 dichiaranti (broker
  compresi) = 63-377 M$/anno. Limite basso che regge: **non determinabile**.
- **Controllo dall'alto, dai soldi (modo indipendente):** pratica media 24.600 $ (CBP 2018: 1,25 mld $ / 50.836) o 57.100
  $ (GAO: 2 mld $ / 35.000); il broker prende 2.500-17.100 $ a pratica (10-30%). 9,95 $ è lo 0,06-0,4% del compenso del
  broker. Spesa totale per il servizio drawback 2018: 125-375 M$/anno: tutto il mercato V2 calcolato ci sta sotto.
- Cliente singolo: con recupero 150 k$/anno, un canone fisso di 10 k$ sarebbe il 6,7% del recupero (calcolo). **Quanti
  importatori-esportatori USA stanno nella fascia 50-500 k$: non verificato** (nessun dato trovato).

### (4) Difendibile contro "lo rifaccio con Claude e open source"?
Poco. Il motore di abbinamento si copia, e Pax lo descrive come "prompt engineering" su modelli intercambiabili [J3, su
J3022]. Non si copiano: licenza di broker, collegamento ABI, privilegi di pagamento anticipato, storico di pratiche
accettate [J3029:26; U4004] - **cioè proprio quello che noi non abbiamo**. In V1a l'ottimizzazione **non** può essere
il vantaggio (le regole le sceglie l'importatore; i metodi contabili sono fissati dalla legge e vanno usati per almeno
un anno, U6018:52-57; un metodo nuovo deve essere "revenue neutral or favorable to the Government", U6018:311). V1a si
difende solo con le integrazioni (ERP, dati ACE), con i controlli che evitano gli scarti di CBP e con un prezzo fisso
più basso del 10-30% del broker: **difesa debole**. In V1b e V2 si difenderebbe con l'ottimizzazione misurata
(GingerControl dichiara +15-20% sull'Excel, venditore [U2033:143]), ma V1b è la forma con più prove contro.

### Varianti aperte (non chiuse da prove; decide Mirko)
| Variante | Pro (fonte) | Contro (fonte) | Prezzo compatibile con il progetto | Prova che decide |
|---|---|---|---|---|
| **V1** Software venduto all'importatore che fa da sé (il suo personale sceglie le regole e decide i dati; lui firma e invia con il suo accesso ABI) | Eccezione "own account" [R4002:27]; importatori ammessi ad ABI [U4013:21]; software per il fai-da-te esiste ("You license drawback software ... and run the matching yourself", U4004); MIC estero lo vende [U4027]; nel 1999 CBP ammette che un service bureau "may provide ABI software to clients" [U4017:82, HQ 114654] | Se il software "decide" i dati, è customs business dello sviluppatore anche se l'importatore lo usa da solo [U4017:88; J3036:271-273, 425-430]; il fai-da-te è "raro" e chiede privilegi, cauzione, personale [U4004]; il fondatore fuori USA urta 111.3(a) se il software è customs business [R4003:10] | Canone o prezzo fisso: nessuna regola trovata lo vieta. **% del rimborso pagata dall'importatore: non verificato** (111.36(b) parla di accordi dei broker, R4004:17; nessuna decisione trovata sul caso) | Richiesta di ruling a CBP (19 CFR 177): lo fanno anche società di software senza licenza (H068278 nasce da una richiesta di un "service bureau", U4017:58). Gratis, ma è scrivere a terzi: serve il "sì" di Mirko |
| **V2** Software venduto ai broker (il broker fissa le regole del motore e decide), a canone o a prezzo fisso per pratica | Prassi pubblica: CargoWise 9,95 $ per pratica di drawback pagati dai broker [U4016]; licenze "depending on transaction volume" [U4026:107]; Pax vende software ai broker [J3022:175] | Il broker deve avere "a role in specifying" la matrice decisionale [J3036:425-430]; le commissioni legate a pratiche sono vietate ai non licenziati [U4003:66-74; U4001:74-80] (decisioni su agenti commerciali, non su software: **nessuna decisione trovata sulle tariffe a pratica di un software**); mercato con CargoWise, Descartes, CrimsonLogic, ONESOURCE [U4026:56] | Canone fisso: ammesso [U4001:80]. A pratica fissa: praticato da CargoWise, **non verificato** davanti a CBP. % del rimborso: vicino alle commissioni vietate | Ruling CBP sulla tariffa a pratica + 3-5 colloqui con broker (scrivere a terzi: serve il "sì") |
| **V3** Analisi del potenziale (trovare quanto drawback un importatore lascia: dati grezzi, nessuna scelta di regole né pratica), poi il cliente va da un broker | H097816: il "data mining" che trasmette dati e indica clienti potenziali non è customs business [R4008]; post-entry audit ammesso se non diventa customs business [U4017:82, HQ 114654] | Non può avere benefici dal lavoro del broker [R4008]; Flexport regala un audit simile [J3049, citato in J3] | Solo prezzo fisso pagato dall'importatore; niente % né compensi dal broker | Stessa richiesta di ruling; e un estratto ACE vero per misurare quanto si trova |
| **V4** Protest con procura (19 CFR 174.3) | Un non broker può farlo con procura [J3037:75] | Non è drawback; luogo e accesso ACE non verificati (J3 righe 86-90) | % forse ammessa (non verificato) | Ruling CBP (già proposto da J3) |

**Prova che decide (per tutte):** (a) **legale**: una richiesta di ruling a CBP con i fatti precisi della variante
scelta (gratis; serve il "sì" di Mirko perché è scrivere a terzi); (b) **tecnica**, gratis su Linux 4 CPU/16 GB:
motore di abbinamento su dati sintetici costruiti dalle regole 19 CFR 190, confrontato con un abbinamento "primo che
capita", per misurare se l'ottimizzazione dà davvero di più (GingerControl dice +15-20%, venditore [U2033:143]);
(c) **commerciale**: un estratto ACE vero di un importatore (serve un cliente).

**Esito: scartato nella forma scritta** (preparazione per altri + % + partner che firma: vietato, prove sopra).
**Restano aperte V1, V2, V3 come candidati deboli**, decisi da un ruling CBP; V2 è la più provata dalla prassi
(CargoWise) ma ha mercato occupato e prezzo non a percentuale; V1 è la più vicina al modello del progetto ma ha la
prova contraria più forte (H068278, H350722). Decisione finale a Mirko.

---

## Idea B - Recupero deduzioni ingiuste dei retailer per fornitori di beni di consumo

**Cosa vendiamo e a chi:** agenti che leggono i portali dei retailer/distributori, classificano ogni deduzione, la
confrontano con prove interne (bolle, POD, promozioni) e la contestano, anche sotto le soglie oggi cancellate; a
fornitori di beni di consumo; pagato a % del recuperato.

### Avvocato del diavolo
- L'unica indagine indipendente (CRF 2012, 493 aziende) dà numeri piccoli: deduzioni 2% delle vendite, 3-5% di esse
  ingiuste, 70% delle ingiuste già recuperate [fonte: U2011]. Su 100 M$ di vendite restano **24 k$/anno** non recuperati;
  a fee 25% sono **6 k$/anno per cliente** (calcolo `U2_deduzioni.*`). Troppo poco.
- **La parte cancellata sotto soglia è misurata e piccola** (nuovo, R11): alla domanda "che percentuale dei $ di
  deduzioni viene cancellata in automatico", la fetta più grande (71%) è "Less than 1%" [fonte: U2011:354-365;
  l'abbinamento etichetta-valore è letto da un grafico convertito in testo: probabile, non certo]. Tetto su 100 M$ di
  vendite: 20 k$ (1%) - 60 k$ (3%) anche se fosse tutto ingiusto e recuperabile; fee 25% = 5-15 k$/anno (calcolo).
- I numeri dei venditori non tornano tra loro: SPS dice 20-30% contestate e 40% vinte [U2014]; 8VC dice ~10% ingiuste
  [U2013]; insieme vorrebbe dire che si recupera già tutto (calcolo, scenario "Venditori").
- Mercato affollato e finanziato: Glimpse 52 M$ raccolti, 200+ brand [fonte: U2010]; SPS Commerce ha comprato
  SupplyPike e Carbon6 e vede il "revenue recovery" sotto le attese per il modello a percentuale e i cambi di Amazon
  [fonte: U2009]; Confido, Revya [U2010].
### Difensore
- CRF misura le deduzioni ingiuste **trovate**; il 17-19% delle aziende cancella sotto soglia (sì o dipende) [U2011].
  Ma la stessa indagine dice che la parte cancellata è quasi sempre sotto l'1% dei $ (sopra): il "dato ignoto" della
  versione 1 è in buona parte noto, ed è piccolo.
- Settori con deduzioni alte: cosmetica e elettronica 10% delle vendite [fonte: U2011]: lì il perso sale a ~120 k$/100M$.
- 15% dei rispondenti CRF ha oltre 30% di deduzioni ingiuste [U2011]: scenario 180 k$/100M$, fee 45 k$.
- SPS stima il mercato "revenue recovery" in 750 M$ (numero del venditore) e la domanda è "forte" [fonte: U2009].
### Le 5 caratteristiche OLIX
1. Collo di bottiglia: **sì** (ore di analisti, un portale per retailer, finestre di contestazione brevi [U2013, U2014]).
2. Architettura alternativa: **in parte** (agenti al posto di analisti/BPO; ma è lo stesso processo).
3. Vantaggio strutturale: **in parte** (toglie la soglia; non toglie la dipendenza dai portali dei retailer).
4. Mercato grande: **sì** (SPS 54.600 clienti, ricavi 751,5 M$ 2025 [U2009]; Glimpse, Confido, Revya [U2010]).
5. Nuova economia: **no** (la parte sotto soglia, misurata, vale meno dell'1% delle deduzioni per la maggioranza [U2011]).
### Regola severa
L'ERP registra la deduzione ma non va a prendere le prove nei portali né contesta: oggi lo fanno analisti interni o
BPO [fonte: U2013, U2014]. Non è una configurazione. Però è "un altro strato" sopra lo stesso processo [deduzione].
### (1)-(4)
(1) Glimpse (a16z, 8VC, YC; canone basso + commissione) [U2010, U2013]; SPS Revenue Recovery (take rate) [U2009];
Confido (20 M$, pagina bloccata U2012, non verificato), Revya [U2010]; HighRadius (citata in U2011).
(2) Sì, con analisti interni e BPO "deduction busters" [U2013]. (3) Firma il controller/AR; valore 5-45 k$ di fee per
cliente da 100 M$ secondo lo scenario (calcolo). (4) Debole: Glimpse ha già integrazioni con KeHe, UNFI, retailer e
dati di esito [U2013]; un nuovo arrivato riparte da zero.
**Prova che decide:** su 12 mesi di deduzioni di un fornitore, quanta parte sotto soglia è ingiusta e recuperabile.
Gratis su Linux solo con dati sintetici; serve un cliente. **Esito: candidato debole, vicino a scartato** (mercato vero
ma affollato; l'unico dato indipendente, compresa la parte sotto soglia, dice che il perso è piccolo). Si riapre solo
con un dato recente (non del 2012) che mostri una parte sotto soglia grande.

---

## Idea C - Uscire dalle reti VAN EDI pagate a kilo-carattere

**Cosa vendiamo e a chi:** migrazione automatica (mappe EDI generate con AI) da VAN a connessione diretta/AS2, a aziende
che scambiano ordini e fatture EDI; pagato a % del risparmio sulla bolletta VAN.

### Avvocato del diavolo
- Per un'azienda piccola la bolletta è ~130 $/mese [U2007:137]: risparmio 1.560 $/anno, fee 390 $ (calcolo).
- Per le grandi il caso Orderful (317 k$ -> 24-60 k$) è un numero del venditore [U2002:294].
- Il mercato è già attaccato da chi ha raccolto molto: Orderful 35 M$ Serie C, AI che genera le mappe [U2004:135];
  Stedi 142 M$ (sanità) [U2006:31]; SPS 751,5 M$ di ricavi, 54.600 clienti [U2009:238, 242]. (Tolto "Orderful 85 M$
  totali": nessuna fonte, R13.)
### Difensore
- Il costo vecchio è vero e documentato: kilo-carattere nato dalle tariffe telefoniche [U2007:130-132]; 0,30-3 $ a
  transazione, 2-5 k$/anno per partner (venditore) [U2002:153, 165].
- Per un'azienda media la bolletta VAN può essere grande: 48-480 k$/anno con 10.000 documenti/mese (calcolo awk,
  `U2_edi_freight_awk.out`; volumi e KC per documento sono ipotesi mie). Il motivo "risparmio piccolo" vale solo per
  i piccoli.
- Passare ad AS2 "can greatly reduce or even eliminate ... kilo character fees" [U2001:325-330].
### Le 5 caratteristiche OLIX
1. Collo di bottiglia: **sì** (costo a kilo-carattere [U2002, U2007]). 2. Architettura alternativa: **no** (AS2/FTP
esistono da anni [U2001]). 3. Vantaggio strutturale: **in parte** (toglie la VAN, non il lavoro sulle mappe). 4.
Mercato grande: **sì** [U2009]. 5. Nuova economia: **no** (per i piccoli il risparmio è minimo [U2007:137]).
### Regola severa: **non passa**
Passare a AS2/FTP è "cambiare l'implementazione di comunicazione", con software una-tantum [fonte: U2001:330]: è una
configurazione del software EDI che il cliente ha già. Il valore vero (mappe AI) è già il prodotto di Orderful [U2004].
### (1) Chi lo vende già
Orderful (35 M$ Serie C, prezzo piatto 24-60 k$ nel caso del venditore) [U2004:135; U2002:294]; Stedi (142 M$) [U2006:31];
SPS Commerce (servizio completo, 96% ricavi ricorrenti) [U2004:136; U2009]; Cleo (AS2) [U2001].
### (2) I clienti se lo fanno in casa?
Sì: AS2 diretto con software una-tantum [U2001:330] (esempio Piggly Wiggly 70% in meno, visto solo nei risultati di
ricerca, non letto: non verificato).
### (3) Chi paga e quanto (`calcoli/U2_edi_freight.*`)
Firma il responsabile IT/EDI o il CFO [deduzione, non verificato]. Contato: bolletta VAN che sparisce. Piccolo: 1.560
$/anno, fee 25% = 390 $. Medio (venditore Orderful): 257-293 k$ di risparmio, fee 64-73 k$. Secondo modo (awk, dai
documenti): 1,2-480 k$/anno di bolletta secondo volumi e tariffe (ipotesi).
### (4) Difendibile contro "lo rifaccio con Claude e open source"?
No: AS2 è uno standard con software esistente [U2001]; le mappe AI le fa già Orderful [U2004]; un cliente con un
tecnico EDI lo rifà.
**Prova che decide:** su 3 bollette VAN vere di aziende medie (10.000+ documenti/mese), quanto pesa la VAN rispetto al
costo totale EDI e quanto costa la migrazione. Si può fare solo con bollette vere (servono clienti: non contattati). Il
generatore di mappe si può provare gratis su Linux con le specifiche X12 pubbliche e file di esempio.
**Esito: scartato** (configurazione esistente; per i piccoli il risparmio è troppo piccolo per una percentuale; per i
grandi il campo è occupato da aziende con 35-142 M$ raccolti [U2004, U2006]).

---

## Idea D - Audit delle fatture di trasporto con agenti, anche sotto soglia

**Cosa vendiamo e a chi:** controllo di ogni fattura di trasporto contro tariffe e prove di spedizione, con contestazione
automatica anche delle piccole differenze; a shipper e spedizionieri; a % del recuperato.

### Avvocato del diavolo
- GoFreight usa "3-10% delle fatture con errori" come se fosse "3-10% della spesa" [U2017:83]. Con l'errore medio del
  caso letto nella stessa fonte (47.000 $ su 340 spedizioni = 138 $ [U2017:82], caso di un venditore) e 3.333 fatture
  da 1.500 $ (ipotesi mia) su 5 M$ di spesa: **14-46 k$/anno** recuperabili, fee 25% = 3,5-11,5 k$ (calcolo awk).
  Con 200 $ (ipotesi della versione 1): 20-67 k$. Non 150-500 k$.
- "L'audit software può essere già incluso nel TMS" [U2017:189]; auditor terzi anche a 1-5 $ a fattura [U2017:189].
- Loop è molto avanti: 95 M$ Serie C, agenti che aprono le contestazioni, clienti Olipop, Dot Foods, Kendra Scott
  [U2015:133, 158].
### Difensore
- Il servizio a % esiste ed è pagato: 40-50% del recuperato agli auditor storici [U2017:189].
- La soglia esiste: la guida consiglia di non indagare sotto "50 $ o 5%" [U2017:179]; con agenti il costo per fattura
  scende e la soglia può scendere [deduzione].
- Un investitore (Valor) paga 95 M$ per questo strato: la domanda c'è [U2015:133].
### Le 5 caratteristiche OLIX
1. Collo di bottiglia: **in parte** (ore di auditor; ma TMS e auditor a 1-5 $/fattura esistono [U2017:189]).
2. Architettura alternativa: **in parte** (agenti invece di persone; stesso processo). 3. Vantaggio strutturale: **no**.
4. Mercato grande: **sì** (Loop [U2015]). 5. Nuova economia: **in parte** (contestare sotto 50 $; valore piccolo, vedi calcolo).
### Regola severa: passa solo in parte
L'audit software può essere già incluso nel TMS [U2017:189]: per chi ha un TMS con audit è una configurazione.
### (1) Chi lo vende già
Loop (95 M$ Serie C, clienti Olipop, Dot Foods, Kendra Scott, Outset Medical, Clemens Food Group) [U2015:133, 158];
auditor storici a 40-50% o 1-5 $/fattura [U2017:189]; moduli dei TMS [U2017:189].
### (2) I clienti se lo fanno in casa?
Sì: "Internal auditing requires staff time and potentially software investment"; "Software based auditing through your
TMS may be included in your existing platform cost" [U2017:189].
### (3) Chi paga e quanto (`calcoli/U2_edi_freight.*`)
Firma il responsabile logistica o il controller [deduzione, non verificato]. Spesa 5 M$: metodo 1 (3-10% della spesa,
lettura di GoFreight): 150-500 k$, noi 25% = 37-125 k$; metodo 2 (per fattura, errore 138 $ della fonte): 14-46 k$,
fee 3,5-11,5 k$. Il metodo 2 è più vicino ai dati; il metodo 1 confonde fatture e spesa.
### (4) Difendibile contro "lo rifaccio con Claude e open source"?
Poco: le regole di audit (tariffa contrattata contro fattura) sono semplici; si difende con le integrazioni con
vettori e TMS e con i dati di esito, che Loop ha già [U2015].
**Prova che decide:** su 12 mesi di fatture di trasporto vere di uno shipper medio, quanto vale la somma delle
differenze sotto 50 $ e quante vengono accettate dai vettori. Gratis su Linux solo con fatture sintetiche (non dicono
nulla sul valore); serve un cliente.
**Esito: candidato debole** (soldi veri e % già normale, ma è uno strato sopra il TMS, il valore per cliente col dato
della fonte è piccolo, e Loop è molto avanti).

---

## Classifica finale (versione 2)
1. **A - Drawback: scartato nella forma scritta; restano aperte V1, V2, V3 (candidati deboli)**, decise da un ruling
   CBP che serve il "sì" di Mirko. Nessun candidato forte in questa scheda.
2. D - Audit trasporti con agenti: candidato debole.
3. B - Deduzioni retailer: candidato debole, vicino a scartato (la parte sotto soglia misurata è piccola).
4. C - Uscita dalle VAN EDI: scartato (configurazione esistente + risparmio piccolo per i piccoli).

Visto e non approfondito: clearinghouse sanitari (Stedi, 142 M$, nato dopo il blocco di Change Healthcare che
processava ~40% delle pratiche USA [fonte: U2005]): servono connessioni con migliaia di assicuratori e HIPAA, non adatto
a un fondatore solo [deduzione].

## Cosa non ho potuto verificare
- Se un software venduto all'importatore che fa da sé (V1) sia customs business dello sviluppatore: nessuna decisione
  CBP trovata sul caso preciso; le più vicine (H068278, H350722) sono contrarie quando il software decide i dati.
- Se la % del rimborso pagata direttamente dall'importatore (senza broker) sia ammessa: nessuna decisione trovata.
- Se una tariffa a pratica pagata da un broker a un fornitore di software rientri in 111.36(b): nessuna decisione
  trovata; CargoWise lo fa pubblicamente [U4016].
- Se il fondatore sia fuori dal territorio USA (lo dice J3; io non l'ho verificato).
- Il drawback pagato dopo il 2018 (GAO-20-182 bloccata, U4020/U4021); la quota delle riesportazioni che ha pagato dazi
  (k nel Metodo 2, ipotesi 0,5-1).
- Quanti importatori-esportatori USA stanno nella fascia 50-500 k$ di recupero annuo: nessun dato.
- Commissioni reali di Caspian, Pax, Glimpse: non pubbliche. Prezzo di DutyCalc: pagina bloccata (U4025).
- Quota vera di deduzioni ingiuste sotto la soglia di cancellazione: solo CRF 2012 (lettura del grafico probabile).
- Confido (20 M$): pagina bloccata (U2012), solo da risultati di ricerca.
- Fattura media di trasporto (1.500 $) e numero di fatture: ipotesi mie nel secondo calcolo di D.
- Se un cliente paga davvero, per qualunque variante: non verificabile senza contatti (non fatti).
