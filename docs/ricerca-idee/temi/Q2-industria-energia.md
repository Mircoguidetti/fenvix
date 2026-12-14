# Q2 - Industria, energia, logistica, telecomunicazioni: software che fa risparmiare e che anche con Claude richiede 5-6 mesi

Data: 14/12/2026. Ricercatore: Claude (subagente, giro Q). Ruolo: prima avvocato del diavolo, poi difensore.
Tema: software di ottimizzazione e controllo con risparmio misurabile, mercati globali.

## Pagine

**ID letti per intero (27):** Q2001, Q2002, Q2004, Q2005, Q2010, Q2011, Q2012, Q2013, Q2014, Q2015, Q2018, Q2019,
Q2021, Q2023, Q2025, Q2026, Q2028, Q2030, Q2031, Q2034, Q2035, Q2037, Q2038, Q2039, Q2040, Q2042, Q2044.

**Letta in parte (1):** Q2033 (rapporto CEC-500-2024-096 su WaterWatch, 3.525 righe non vuote). Letti: indice, sommario,
abstract, capitoli 1 e 2, inizio del capitolo 3 (architettura), capitolo 5 "Hydraulic Model Development" fino ai
contatori di energia, capitolo 7 (barriere e commercializzazione), capitolo 8 (conclusioni e raccomandazioni). Non letti:
dettagli software del cap. 3, cap. 4 (modello di tutta la California), risultati statistici del cap. 5, cap. 6, tabelle
finali. Ho usato `grep` solo per trovare dove iniziavano i capitoli.

**Totale ID scaricati: 44.** 27 letti per intero, 1 letto in parte, 16 bloccati.

**Pagine bloccate (16):**
- Q2003 Rockwell, caso refrigerazione: HTTP 426.
- Q2006 Rockwell, caso EMWD aerazione: 403.
- Q2007 brochure Rimedo Labs (sito Ericsson): 403.
- Q2008 GSMA, caso Bharti Airtel: 403.
- Q2009 Ericsson, energia RAN con AI: 403.
- Q2016, Q2017, Q2041 ABB (cemento: Nippon Steel, pagina APC, Tokuyama): errore HTTP/2 del server, testo vuoto.
- Q2020 Analysys Mason, automazione RAN: 403.
- Q2022 Università di Exeter, rassegna sulla programmazione delle pompe (PDF): HTTP 202, vuota.
- Q2024 e Q2029 IEA, "the energy sector should care about wastewater": 403 e 401.
- Q2027 GCCA 2020, capacità mondiale delle celle frigorifere: 403.
- Q2032 Autodesk, Stantec/Wellington Water: 403.
- Q2036 Dealroom, Ainwater: 403.
- Q2043 NEC Technical Journal (cell sleep): rimanda all'archivio, l'articolo non c'è più.

**Nota sul metodo (dichiarata):** ho letto a blocchi con `sed -n`. Su pagine HTML con molti menu ho tolto le righe vuote
con `awk 'NF'`. Su Q2038, Q2039, Q2040 avevo tagliato le righe lunghe a 250 caratteri: le ho poi rilette intere. Q2042
l'ho letta in due passate (righe lunghe e righe corte, perché i numeri dei risultati erano su righe corte). Su Q2003 ho
sbagliato un comando e ho salvato la home di CrossnoKaye sopra un ID già usato: l'ho rinominata Q2023 (Q2003 resta la
pagina bloccata).

## Prima di cercare: cosa c'era già (non riproposto)

`grep` su `docs/memos/` e `docs/ricerca-idee/temi/` con le parole: wastewater, depurator, aeration, shipping, voyage,
refrigeration, cold storage, ammoniac, nesting, RAN, telco, cooling, chiller, cement, kiln, compress. Nessuna delle
idee qui sotto è già nei file. Vicine ma diverse: U1-B (taglio dei 5 picchi PJM), U1-C/V2-3 (depositi di flotte
elettriche), V2-4 (margine termico del trasformatore), W2-C (studi di connessione), T2-B2 (AI-RAN sui siti telco: è
calcolo AI, non risparmio energetico della rete radio).

---

## Idea A - Pompe degli acquedotti: quale pompa accendere, quando e a che velocità (sopra lo SCADA esistente)

**Cosa vendiamo e a chi (una riga):** un software che calibra da solo il modello idraulico della rete e poi decide ogni
giorno il programma delle pompe (e delle valvole) per spendere meno energia rispettando pressioni e livelli dei
serbatoi; a gestori di acquedotti medi (circa 100.000 - 1,5 milioni di abitanti) in qualsiasi paese; pilot a prezzo
fisso, poi una quota del risparmio sulla bolletta del pompaggio.

### (1) Chi lo vende già e quanto bene
- **Suez Aquadvanced Energy**: ottimizzazione in tempo reale delle pompe; "up to 20% energy cost savings". Referenze
  dichiarate: Eastern Municipal WD (USA) 11% = 300.000 $/anno; El Paso 10% = 620.000 $/anno; Peel Region (Canada)
  10% = 1,6 M$/anno; Essex & Suffolk (UK) 15% = 372.000 £/anno; Tarragona (Spagna) 15% = 830.000 €/anno; Wellington
  (NZ) 10% [fonte: Q2028, numeri del venditore]. Prezzo non pubblico.
- **Derceto Aquadapt**: Eastern Municipal WD dal 2006, costi di energia -13%, efficienza +8,4%; "6% to 8.4%" su quattro
  grandi gestori [fonte: Q2025, articolo scritto dal direttore tecnico di Derceto, 2009]. Il rapporto CEC cita Aquadapt
  e InfoWater (Innovyze) come prodotti commerciali per la programmazione delle pompe [fonte: Q2033, cap. 2].
- **RLCore** (RLTune, lanciato ad AWWA ACE26, luglio 2026): apprendimento per rinforzo sopra i controlli esistenti, per
  dosaggio chimico, pompe e aerazione; impara da 1-2 anni di dati storici; operatore sempre in controllo; "1-2,5 anni"
  per trovare il mercato [fonte: Q2031].
- **WaterWatch** (UC Davis, finanziato dalla California): pilot di 12 mesi a Moulton Niguel WD; -4,03% di energia nei
  5 giorni dopo ogni uso; non ancora commercializzato per mancanza di fondi e di modelli calibrati [fonte: Q2033].
- Altri visti solo nelle anteprime di ricerca (non letti): Bentley OpenFlows WaterSight, Autodesk Info360 (caso
  Wellington Water, pagina bloccata Q2032), Schneider Electric, Xylem.

### (2) I clienti se lo fanno in casa?
- Strumenti gratuiti ci sono: EPANET (EPA) e WNTR (Sandia/EPA, Python, legge i file EPANET, simula idraulica e qualità
  dell'acqua, cambia controlli e regole) [fonte: Q2030].
- Ma "forecasting the impact of energy load shifting on system operations requires data analysis that is typically
  outside the technical ability of most water utilities" (citazione di Menke 2016 nel rapporto) [fonte: Q2033, cap. 2].
- In pratica i gestori usano regole fisse (livello serbatoio, pressione, ora) nei PLC, non programmi ottimizzati
  [fonte: Q2033, cap. 2]. Non ho trovato blog tecnici di gestori che si costruiscono l'ottimizzatore da soli.

### (3) Chi paga e quanto
- Chi firma: direttore operativo o energy manager del gestore idrico (pubblico o privato) [deduzione].
- Energia = 33-82% dei costi non di personale dei gestori acqua e reflue (Limaye e Jaywant 2019, citati) [fonte: Q2033].
- USA: acqua e reflue = 3% dell'elettricità USA, 75 miliardi di kWh, 4 miliardi $/anno; 90-95% usata per pompare
  [fonte: Q2025, dati 2009 citati da un venditore].
- **Calcolo** (`calcoli/Q2_acqua_valore.py` e `.out`; secondo modo indipendente `Q2_acqua_valore.awk` e `_awk.out`):
  spesa implicita per il pompaggio = risparmio dichiarato / percentuale dichiarata. Risultati: EMWD 2,7 M$, El Paso
  6,2 M$, Peel 16 M$ (valuta non specificata, forse CAD), Essex & Suffolk 2,5 M£, Tarragona 5,5 M€ all'anno. Con una
  quota del 30% del risparmio: 90.000 $ - 480.000 $ all'anno per cliente. Ordine di grandezza USA (dati 2009): 6-15% di
  3,6-3,8 mld $ = 216-570 M$/anno di risparmio possibile; il 30% = 65-171 M$/anno. Le due versioni danno gli stessi numeri.

### (4) Difendibile contro "lo rifaccio con Claude e open source"?
- Il codice (EPANET/WNTR + ottimizzatore) si scrive in fretta. **Non si copia il modello calibrato e la fiducia**:
  - "the calibration phase is the costliest and most overlooked aspect"; mancano standard di calibrazione [fonte: Q2033, cap. 2];
  - "the vast majority of models are typically not built and/or calibrated sufficiently to use for trustworthy
    operational decision making" [fonte: Q2033, cap. 8];
  - l'adozione a MNWD è venuta da "the trust built over a year of piloting" [fonte: Q2033, sommario].
- Un cliente con Claude Code rifà l'ottimizzatore in 2-3 settimane solo se ha già un modello idraulico calibrato e un
  ingegnere idraulico che lo mantiene; secondo CEC la maggior parte non li ha [fonte: Q2033] [deduzione].

### Il modo diverso (stile Olix)
I concorrenti vendono progetti: il gestore deve prima pagare un modello idraulico calibrato (consulenti), poi il
software. Noi: **la calibrazione automatica dallo SCADA è il prodotto**, e si paga col risparmio. Primo mese in "modalità
ombra" (raccomandazioni senza toccare le pompe), risparmio misurato con lo stesso metodo statistico usato da CEC
(prima/dopo, regressione) [fonte: Q2033]; poi controllo chiuso dentro i limiti. Dati tenuti in locale (WaterWatch lo fa
per sicurezza [fonte: Q2033, cap. 3]). Perché funzionerebbe: la barriera n. 1 e n. 5 di CEC (modelli non calibrati,
mancanza di fondi per calibrarli) è proprio quella che il pagamento sul risparmio toglie [fonte: Q2033, cap. 7]
[deduzione].

### (5) Perché 5-6 mesi con Claude
Il motivo non è il codice, è **la calibrazione e la sicurezza**, scritti nel rapporto CEC sul caso reale:
1. Dati di qualità diversa da fonti diverse (GIS, disegni, curve delle pompe, bollette, storico SCADA di 5 anni in SQL
   con tag da decifrare, impostazioni dei riduttori di pressione dette a voce dagli operatori) "requiring significant
   processing" [fonte: Q2033, cap. 5].
2. Logica dei PLC (timer, alternanze tra pompe) da tradurre in regole del simulatore, con problemi numerici noti
   (EPANET non converge con dati ad alta risoluzione; regole che rendono il calcolo impossibile) [fonte: Q2033, cap. 5].
3. Valvole aperte/chiuse sbagliate nel modello, quote e livelli incerti da correggere finché il modello non segue lo
   SCADA (prima le portate, poi le pressioni e l'energia) [fonte: Q2033, cap. 5].
4. Un errore (pressione troppo bassa, serbatoio vuoto) costa caro e succede raramente: servono mesi di prove in ombra.
Rendere i punti 1-3 **automatici e affidabili su reti diverse** è la coda lunga che richiede mesi di prove su reti
pubbliche e poi su una rete vera [deduzione].

### (6) Prima prova gratis
- **L-Town (BattLeDIM)**: rete pubblica con modello EPANET dove diametri e scabrezze sono sbagliati fino al 10% e lo
  stato di alcune valvole è ignoto, più un anno di dati SCADA (2018) ogni 5 minuti: 1 livello serbatoio, 3 portate,
  33 pressioni, 82 contatori; i dati 2019 servono per la verifica [fonte: Q2044]. Prova: calibrazione automatica sul
  2018, errore di previsione delle pressioni sul 2019. Durata stimata: 2-3 settimane [deduzione].
- Programmazione delle pompe: L-Town ha una sola pompa [fonte: Q2044], quindi serve una seconda rete pubblica con più
  pompe e serbatoi (non verificato quale: vedi sezione finale). Si confronta il nostro programma con le regole fisse
  sotto una tariffa oraria. Durata stimata: 1-2 settimane. Tutto con WNTR [fonte: Q2030] e GitHub Actions.

### Esito: **candidato forte**
Mercato pagato (Suez, Derceto con clienti nominati e risparmi in valuta [Q2028, Q2025]), motivo dei 5-6 mesi concreto
e scritto da chi l'ha fatto (calibrazione [Q2033]), prova gratis con dati pubblici [Q2044, Q2030], solo software,
mercato in tutti i paesi. Rischi: i gestori sono lenti e conservatori ("will wait for multiple technology proofs")
[fonte: Q2033, cap. 7]; con tariffe con quota di potenza lo spostamento dei consumi rende poco [fonte: Q2033]; vendere
a enti pubblici richiede gare [deduzione].

---

## Idea B - Aria nelle vasche dei depuratori (aerazione), sopra lo SCADA esistente

**Cosa vendiamo e a chi:** un software che decide quanta aria dare alle vasche biologiche (punti di lavoro di soffianti e
ossigeno) rispettando i limiti di scarico; a gestori di depuratori municipali e industriali medi, in qualsiasi paese;
pilot a prezzo fisso, poi quota del risparmio. È lo stesso cliente dell'idea A (molti gestori hanno acqua e reflue).

### (1) Chi lo vende già
- **Xylem Treatment System Optimization**: Cuxhaven (Germania, ~400.000 abitanti serviti), modelli da dati SCADA,
  "sensori virtuali" per stimare il carico in ingresso perché mancavano sensori; -30% energia di aerazione = 1,1 GWh/anno
  (il titolo della stessa pagina dice 26%) [fonte: Q2005, venditore].
- **Haskoning Aquasuite Pure**: PUB Singapore, pilot di 2 anni dal 2019, aria -15% [fonte: Q2034]; Apeldoorn (Olanda)
  dal 2016, con Pure acceso energia -8%, azoto -8%, fosfati -22%, N2O -90% (confronto quando è stato spento per un guasto
  di comunicazione nel 2023) [fonte: Q2035]. Dice che bastano "a few days to weeks" di dati storici [fonte: Q2034].
- **RLCore**: l'aerazione "shows some of the greatest promise"; un cliente con bolletta di ~250.000 $/mese, simulazione
  15-20%, dati reali attesi in due mesi [fonte: Q2031].
- **Nyad**: 1,3 M$ pre-seed (marzo 2026), aiuto alle decisioni degli operatori, non risparmio energetico [fonte: Q2037].
- Rockwell (caso EMWD, -31% aria) e Ainwater: pagine bloccate (Q2006, Q2036).

### (2) I clienti se lo fanno in casa?
Esiste il simulatore standard di riferimento in Python, BSM1/BSM2 (IWA), con controllo dell'aerazione, possibilità di
dare i propri punti di ossigeno e un modello economico [fonte: Q2013]. Nessuna prova trovata di gestori che si
costruiscono un controllo predittivo da soli.

### (3) Chi paga e quanto
L'aerazione è "more than 50 percent" dell'energia di un depuratore [fonte: Q2005] o "roughly half" [fonte: Q2035].
Calcolo (`calcoli/Q2_acqua_valore.*`): 1,1 GWh/anno di Cuxhaven a 0,10-0,20 €/kWh (prezzi ipotetici, non letti) =
110.000-220.000 €/anno di risparmio; il 30% = 33.000-66.000 €/anno per un impianto da ~400.000 abitanti.

### (4) Difendibile?
Meno di A: un incumbente dice che si parte con pochi giorni di dati [fonte: Q2034]. Non si copia: la gestione dei
sensori guasti (Pure usa le previsioni quando gli strumenti cadono [fonte: Q2035]), il rischio di sforare i limiti di
scarico, la fiducia degli operatori [deduzione].

### Il modo diverso
Venderlo **come secondo modulo dello stesso gestore dell'idea A**, con la stessa misura del risparmio e lo stesso
contratto a percentuale; più "sensori virtuali" per impianti senza strumenti costosi (Xylem l'ha dovuto fare a
Cuxhaven [fonte: Q2005]).

### (5) Perché 5-6 mesi con Claude
Modelli biologici (ASM) da tarare su ogni impianto, stima del carico in ingresso senza sensori, gestione dei guasti
degli strumenti, molte configurazioni d'impianto diverse. Il caso Cuxhaven: accordo a inizio 2017, attivazione ad
agosto 2017, confronto a fine 2017 [fonte: Q2005]. Onestamente: è un motivo più debole che in A, perché Haskoning
dichiara avvii rapidi [fonte: Q2034].

### (6) Prima prova gratis
`bsm2-python`: anello chiuso con punto di ossigeno scelto dal nostro controllore, confronto con il controllo di
default su energia di aerazione (OCI) e qualità dello scarico (EQI); poi sensori rotti simulati [fonte: Q2013].
Durata stimata: 2-3 settimane [deduzione].

### Esito: **candidato debole** (forte solo come secondo modulo di A)
Mercato pagato e prova gratis ottima, ma vantaggio poco chiaro contro Xylem e Haskoning che già vendono software sopra
lo SCADA, e il motivo dei 5-6 mesi è meno solido.

---

## Idea C - Celle frigorifere e impianti frigo industriali (ammoniaca) per operatori medi

**Cosa vendiamo e a chi:** un software che regola compressori, pressioni di aspirazione/mandata e orari di
raffreddamento degli impianti frigo esistenti (via PLC) per consumare e pagare meno energia senza uscire dalle
temperature del cibo; a magazzini frigoriferi e industrie alimentari con 1-10 siti, in qualsiasi paese; pilot a prezzo
fisso, poi quota del risparmio.

### (1) Chi lo vende già
- **CrossnoKaye ATLAS**: piattaforma sopra PLC/SCADA esistenti, fino al controllo di livello 1; per "10 or more
  facilities"; dichiara -31% medio dei costi di energia sugli apparati controllati, 2 milioni di ore senza fermi;
  citazioni di Americold ("20+ systems → 1") e di un cliente con "almost 480 facilities" (20-30% di risparmio)
  [fonte: Q2023, venditore]. Progetto con Lineage e UC Santa Barbara finanziato con 2,42 M$ dalla California:
  installazione dal 16/12/2024, messa in servizio completata nel 2025; simulazione -27% della spesa di energia,
  ~808.000 $/anno, ritorno in ~3,5 anni, sito da 1,6 MW medi; ATLAS sviluppato in "five years" [fonte: Q2004].
- **SnoFox**: analisi dei dati frigo senza hardware; 5,7 M$ raccolti; "up to 40%"; 10 siti previsti (2023) [fonte: Q2018].
- **Rockwell + Actemium RtCOP**: classifica in continuo i compressori per efficienza; -17% in un'azienda di patatine
  surgelate, ~130.000 $/anno per sito; gira sulla piattaforma Rockwell PlantPAx [fonte: Q2019].

### (2) I clienti se lo fanno in casa?
Lo spostamento dei carichi è "largely confined to facilities with the expertise and resources to implement it"
[fonte: Q2004]. Non ho trovato progetti open source per il controllo di impianti ad ammoniaca.

### (3) Chi paga e quanto
Un magazzino frigo può spendere "over $1 million a year on electricity" [fonte: Q2018, venditore]; refrigerazione fino
al 70% dell'elettricità di uno stabilimento e ~35% dell'elettricità dell'industria alimentare mondiale [fonte: Q2019,
numeri citati da Rockwell e da uno studio non nominato]. I 25 maggiori operatori hanno 219,7 milioni di m³; GCCA ha più
di 1.500 impianti tra i soci [fonte: Q2026]. Caso CEC: ~808.000 $/anno su un sito da 1,6 MW [fonte: Q2004].

### (4) Difendibile?
Non si copia: integrazione con i controllori frigo dei vari costruttori, sicurezza alimentare e dell'ammoniaca,
fiducia. RtCOP è legato a Rockwell [fonte: Q2019]; CrossnoKaye punta alle grandi catene [fonte: Q2023].

### Il modo diverso
Segmento diverso: operatori singoli o piccoli gruppi, fuori dagli USA, con qualsiasi PLC, pagati sul risparmio.

### (5) Perché 5-6 mesi con Claude
Modello termico di ogni impianto da calibrare (compressori, condensatori, massa termica della merce), coda lunga di
controllori e protocolli, prove sul campo perché un errore rovina la merce. CEC: adattare gli algoritmi a condizioni,
previsioni, tariffe e merce è "impractical for manual implementation" [fonte: Q2004].

### (6) Prima prova gratis
Debole: non ho trovato dati pubblici di un impianto frigo industriale reale. Si potrebbe solo simulare un ciclo
frigorifero (librerie non verificate).

### Esito: **candidato debole**
Mercato vero e pagato, motivo dei 5-6 mesi concreto, ma niente prova gratis con dati veri e serve accesso agli impianti.

---

## Idea D - Forni da cemento (e vetro, acciaio): controllo del forno con un modello che impara

**Cosa vendiamo e a chi:** un software che regola combustibile, velocità e ossigeno del forno per cementifici, sopra o al
posto del controllo avanzato esistente; pagato sul risparmio di combustibile.

- **(1)** Gigaton (ex Carbon Re): serie A da 26 M$ il 3/6/2026, oltre 35 M$ in totale; clienti Mannok, Adani,
  Heidelberg Materials, Holcim; 1-3 M$/anno di risparmio per impianto (dato dell'azienda, non verificato); vuole
  sostituire il controllo esistente; "five years inside control rooms" [fonte: Q2001, Q2040]. Heidelberg Mokra: indice
  di costo combustibile -4,1% nel primo mese, -2,2% di calore specifico a parità di variabili, in prova "un mese sì un
  mese no", sopra ABB Expert Optimizer [fonte: Q2002]. ABB: pagine bloccate (Q2016, Q2017, Q2041).
- **(2)** In casa: i grandi gruppi comprano da ABB e simili; non trovato open source.
- **(3)** Chi paga: direttore di stabilimento; 1-3 M$/anno per impianto secondo Gigaton [Q2001].
- **(4)** Difendibile: sì, per rischio fisico e fiducia ("failure modes are physical" [fonte: Q2001]).
- **Modo diverso:** nessuno chiaro per un fondatore solo: ABB integra già Gigaton [fonte: Q2002].
- **(5)** 5-6 mesi: sì, anzi di più (modelli di processo, combustibili alternativi variabili [fonte: Q2001]).
- **(6)** Prova gratis: non trovata (nessun dato pubblico di forni).
- **Esito: candidato debole.** Molto valore, ma niente prova gratis, rischio fisico alto, concorrente finanziato che
  ha impiegato 5 anni.

## Idea E - Rete mobile: spegnere celle e antenne quando il traffico è basso (energia della RAN)

**Cosa vendiamo e a chi:** un software (rApp) che decide quando spegnere strati di capacità della rete radio, per
operatori mobili, pagato sul risparmio di energia.

- **(1)** Venditori di apparati la integrano: Huawei "0 bit 0 watt", risparmi dichiarati 20-30% sulla RAN in Cina
  [fonte: Q2014]. Terze parti: HCLTech (rApp nel programma ARIANE-2: -6,17% e -6,92% in laboratorio, -33% in un ambiente
  simulato OTA, solo prove al chiuso) [fonte: Q2042]; Rimedo, Wipro (pagine bloccate Q2007, Q2009).
- **(2)** In casa: Telefonica Research con IMDEA ha provato 5 strategie su rete reale; conclusione: soglie uguali per
  tutte le celle sono inefficienti, servono soglie dinamiche per cella e decisioni che guardano le celle vicine
  [fonte: Q2021].
- **(3)** Chi paga: operatori; 320 TWh nel 2022 = 1,3% dell'elettricità mondiale; RAN = 73% dell'energia [fonte: Q2021];
  energia = 15-20% dei costi operativi, RAN 75-80% [fonte: Q2014]; l'energia è il terzo costo dopo affitti dei siti e
  personale [fonte: Q2015].
- **(4)/(5)** 5-6 mesi: sì (integrazione con i sistemi di gestione chiusi dei fornitori, KPI da non peggiorare), ma
  questo protegge i fornitori di apparati, non noi.
- **(6)** Prova gratis: solo simulazione; dati pubblici di traffico per cella non verificati.
- **Esito: candidato debole.** Mercato enorme, ma pochi clienti molto grandi, la funzione è regalata dai fornitori di
  apparati, e per provarla serve l'accesso alla rete di un operatore.

## Idea F - Aria compressa: un "direttore" unico per compressori di marche diverse

- **(1)** Airleader: North American Lighting, -27% energia dell'aria compressa, 1,1 GWh/anno, 91.000 $/anno, ritorno
  sotto un anno; spesa di partenza 330.000 $/anno di cui 23% a vuoto; serve **un modulo hardware per compressore** e
  contatori kW, 4 settimane di installazione [fonte: Q2012]. Atlas Copco e Kaeser hanno i loro controllori (solo
  anteprime, non letti).
- **(5)** L'algoritmo (scegliere la combinazione di compressori giusta) è noto e descritto nella pagina [fonte: Q2012];
  il tempo va nel cablaggio, non nel software.
- **Esito: scartato.** Serve hardware e un elettricista per ogni compressore; il software da solo non è difendibile.

## Idea G - Rotte e velocità delle navi (voyage optimization)

- **(1)** ZeroNorth: ~40 M$ di ricavi ricorrenti, oltre 250 clienti, ~5.500 navi, 600 persone, oltre 89 M€ raccolti,
  risparmi "fino al 15%" per viaggio [fonte: Q2010]; "3-10%" tipico, modelli di consumo per nave con accuratezza
  mediana sopra il 90% [fonte: Q2011]. Sofar Wayfinder: rete propria di sensori in mare, modello per nave ricalibrato
  ogni giorno, "proof of savings" 6,9% medio, clienti MOL, NYK, Berge Bulk [fonte: Q2039]. Prezzi: 6.000-150.000 $ per
  nave all'anno secondo una guida di settore [fonte: Q2038, non dei venditori].
- **(5)** Il vantaggio dei concorrenti sono i dati di migliaia di navi e di sensori propri [Q2010, Q2039]; un nuovo
  entrante non li ha.
- **Esito: scartato.** Mercato affollato; la misura del risparmio per viaggio è già offerta (Sofar) [fonte: Q2039];
  nessun vantaggio chiaro per noi.

---

## Classifica dei miei candidati

1. **A - Pompe degli acquedotti (candidato forte):** clienti che pagano già con risparmi in valuta, 5-6 mesi per la
   calibrazione automatica e la sicurezza (scritto nel rapporto CEC), prova gratis su L-Town.
2. **B - Aerazione dei depuratori (debole; forte come secondo modulo di A):** stessa prova gratis eccellente (BSM2), ma
   Xylem e Haskoning già vendono la stessa cosa e dichiarano avvii rapidi.
3. **C - Impianti frigo industriali (debole):** mercato pagato e segmento libero (operatori piccoli fuori USA), ma
   nessuna prova gratis con dati veri.
4. **D - Forni da cemento (debole):** valore alto, rischio fisico, nessuna prova gratis.
5. **E - Energia della rete mobile (debole):** clienti troppo pochi e grandi, fornitori di apparati la regalano.
6. **F - Aria compressa (scartato):** serve hardware.
7. **G - Navi (scartato):** affollato, i concorrenti hanno i dati.

**Conclusione del ricercatore.** Avvocato del diavolo: A vende a enti lenti e conservatori; un errore di pressione
è visibile e politico; Suez e Derceto esistono da anni e non risulta che abbiano conquistato tutto il mercato, forse
perché vendere ai gestori è difficile. Difensore: proprio questo dice che il problema (modelli non calibrati,
fondi per calibrarli) non è risolto dai concorrenti, e il pagamento sul risparmio toglie l'ostacolo del costo iniziale;
la prova su L-Town costa zero e dice in 2-3 settimane se la calibrazione automatica funziona.

## Cosa non ho potuto verificare

- Tutti i risparmi dei casi (Suez, Derceto, Xylem, Haskoning, CrossnoKaye, Airleader, Gigaton, ZeroNorth, Sofar) sono
  del venditore o del cliente citato dal venditore; nessuna verifica indipendente.
- Prezzi di Suez Aquadvanced, Derceto, Xylem, Haskoning, CrossnoKaye: non pubblici.
- Se Derceto oggi appartiene a Suez (il caso EMWD compare in tutte e due le pagine con numeri diversi: 13% in Q2025,
  11% in Q2028): non verificato.
- Valuta del risparmio di Peel Region (Suez scrive "$"): forse dollari canadesi, non verificato.
- Quota mondiale dell'elettricità per acqua (4%) e per i depuratori (un quarto): pagine IEA bloccate (Q2024, Q2029);
  ho solo l'anteprima della ricerca.
- Contratti a risparmio garantito (ESPC) per gestori idrici: visti solo nell'anteprima di ricerca (PNNL, Schneider),
  pagine non lette.
- Quale rete pubblica con più pompe e serbatoi usare per la seconda prova dell'idea A (C-Town del concorso BATADAL è
  citato in Q2044 ma non l'ho letto).
- Capacità mondiale delle celle frigo (719 milioni di m³ nel 2020): pagina GCCA bloccata (Q2027).
- Esistenza di dati pubblici di impianti frigo industriali o di forni da cemento: non trovati.
- Dati pubblici di traffico per cella per provare l'idea E: non verificati.
- Se un gestore idrico accetterebbe di pagare una percentuale del risparmio a un fornitore piccolo: non verificabile
  senza parlare con clienti.
