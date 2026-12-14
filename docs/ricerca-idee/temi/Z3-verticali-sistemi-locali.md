# Z3 - Software verticali americani da milioni + angolo italiano su sistemi pubblici o regole locali (giro 15, 14/12/2026)

Ricercatore Z3. Istruzioni seguite: `istruzioni-giro15.md` (ordine obbligatorio 1-6) e `istruzioni-ricercatori.md`.
Controllato `registro.md` e `docs/memos/`: nessuna delle coppie qui sotto era già stata guardata.

**Cosa vendiamo e a chi (riga per i numeri di mercato del candidato che passa):** software che fa arrivare i referti delle
strutture sanitarie private (ambulatori, laboratori, centri diagnostici) al Fascicolo Sanitario Elettronico 2.0 nel formato
richiesto (PDF con CDA2 dentro, firmato, pubblicato tramite la Regione), venduto alla struttura privata accreditata o
autorizzata. Ogni numero fuori da questa riga (ospedali pubblici, studi di liberi professionisti, cittadini) non è contato.

## Pagine lette

- **Ricerche WebSearch usate:** 37 su 40.
- **Lette per intero (40):** Z3001, Z3003, Z3004, Z3006, Z3013, Z3014, Z3015, Z3016, Z3017, Z3023, Z3024, Z3025, Z3027,
  Z3029, Z3030, Z3031, Z3032, Z3035, Z3037, Z3038, Z3039, Z3040, Z3043, Z3049, Z3050, Z3051, Z3052, Z3054, Z3055, Z3056,
  Z3058, Z3059, Z3060, Z3061, Z3062, Z3063, Z3065, Z3067, Z3069, Z3070.
  Nota di metodo, da dire: per le pagine HTML ho letto il testo saltando le righe corte (menu, pulsanti: `awk 'length>N'`,
  N tra 20 e 40). Il testo degli articoli è stato letto tutto; le righe di menu no.
- **Lette in parte (8):** Z3012 (2.786 righe, quasi tutte commenti di lettori del 2016: lette le istruzioni e circa metà dei
  commenti), Z3028 (guida lunga: letta fino alla sezione budget), Z3034 (DM 44/2011: letti definizioni, art. 13, artt. 23-25),
  Z3045 (rapporto OASI 2024: letti §4.1-4.5, non §4.6-4.7), Z3053 (vademecum Umbria: prime 4 pagine), Z3068 (prima metà),
  Z3071 (decreto letto tutto; non letto lo schema di convenzione allegato), Z3072 (allegato Sicilia: letta la prima metà,
  nel resto cercate solo le righe sul FSE).
- **Solo il riassunto, resto a pagamento (4):** Z3007, Z3018, Z3044 (= stesso articolo di Z3042, non riletto), Z3047.
- **Bloccate (17):** Z3002 (403), Z3005 (429), Z3008 (403), Z3009 e Z3010 e Z3033 (server del Ministero della Giustizia:
  connessione chiusa), Z3011 (404), Z3019 (403), Z3020 (403), Z3021 (connessione fallita), Z3022 (GitHub del Ministero
  della Salute non raggiungibile da questa sessione), Z3026, Z3036, Z3041, Z3057, Z3064 (403), Z3066 (SEC: 403).
- **Scaricate e non lette (3):** Z3046, Z3048, Z3073 (finito il tempo; non usate per nessuna affermazione).

## Tabella di tutte le coppie guardate (primo filtro = la difesa)

| # | Prodotto americano (ricavi provati) | Angolo italiano | Esito primo filtro | Motivo in una riga [fonte] |
|---|---|---|---|---|
| 1 | Abridge, Freed, Ambience: scriba AI della visita. Abridge 117 M$ ARR "reportedly" [Z3001]; Freed 17.000 clinici paganti, ARR x4 in un anno [Z3004]; Ambience 30 M$ ARR stimati da Sacra [Z3006] | scriba in italiano per medici e studi privati | **scartata** | nessun accesso controllato: Heidi ha un piano gratis con "Unlimited transcription" [Z3055]; MioDottore (Docplanner, "oltre 300mila dottori") vende già Noa Notes in Italia [Z3058, Z3059]; AlfaDocs ha "Scribe" [Z3013]. Si rifà con codice in settimane |
| 2 | stessi scribi + integrazione (tipo Abridge con Epic) | **referto strutturato e pubblicato nel FSE 2.0 per strutture private** | **passa (debole)** | serve l'accreditamento del software al Gateway nazionale per ogni tipo di documento e l'integrazione con ogni Regione [Z3014-Z3017, Z3030]; vedi scheda |
| 3 | scribi | medici di famiglia: Profilo Sanitario Sintetico, ricetta | scartata (non approfondita) | il Profilo Sanitario Sintetico lo compila solo il medico di famiglia "tramite il proprio applicativo" [Z3052]: si passa dai gestionali dei medici di famiglia, non verificato chi li accredita; non approfondito per il tetto di ricerche |
| 4 | (nessun americano diretto) | invio spese al Sistema TS | **scartata** | si usano le credenziali del medico o la delega al commercialista, nessun accreditamento per la software house [Z3012]; Fatture in Cloud lo fa a 300 €+IVA l'anno [Z3056] |
| 5 | (nessun americano diretto) | ricetta bianca elettronica dei liberi professionisti | **scartata** | si fa gratis dal portale Sistema TS con SPID/CIE; specifiche pubbliche; "nessuna sanzione" se resta cartacea [Z3061, Z3062] |
| 6 | Harvey 100 M$ ARR, 500 clienti [Z3003]; Clio oltre 500 M$ ARR [Z3051] | ricerca legale AI su leggi e sentenze italiane | **scartata** | angolo già servito: Lexroom ha raccolto oltre 73 M$, "più di 8.000 studi", banca dati di 6 milioni di fonti [Z3035]; la difesa sono i dati, e blocca anche noi |
| 7 | Harvey, Clio | Processo Civile Telematico (punto di accesso) | **scartata** | gestire un punto di accesso richiede una "società di capitali" con capitale versato "non inferiore a un milione di euro" (DM 44/2011 art. 23 c.7) [Z3034]: blocca anche noi; il deposito invece passa dalla PEC dell'avvocato (art. 13) e non ha accesso controllato [Z3034] |
| 8 | EvenUp 150 M$ di ricavi ricorrenti a contratto, oltre 2.000 studi, prezzo fisso per caso [Z3049, Z3050] | lettere di richiesta danni (RC auto, infortuni) per studi italiani | **scartata** | nessun accesso controllato trovato per il software (il lavoro si fa su documenti del cliente); non ho trovato prove del contrario. Nota: il modello "prezzo per caso" di EvenUp è vicino al nostro |
| 9 | GovDash: ricavi x16 dalla serie A, quasi 200 clienti, 30 M$ raccolti [Z3025] | gare d'appalto e MEPA per le PMI | **scartata** | dati delle gare pubblici (ANAC), mercato italiano "affollato nell'ultimo anno" [Z3028]; nessuna abilitazione per chi prepara offerte |
| 10 | GovTech pagamenti (es. Paymentus: ricavi non verificati qui) | PagoPA come partner tecnologico dei Comuni | **scartata** | si diventa partner tecnologico con un ente pilota dal BackOffice pagoPA; nessun capitale o certificazione richiesta nella pagina; PagoPA S.p.A. stessa può fare da partner [Z3060] |
| 11 | PermitFlow: 54 M$ di serie B, ricavi x10 [Z3027] | pratiche edilizie (SUE/SUAP, comuni) | scartata (debole, non approfondita) | non ho trovato un accreditamento per chi prepara pratiche: i portali comunali sono aperti ai tecnici. Non verificato a fondo |
| 12 | (Dealertrack, non verificato) | pratiche auto con lo Sportello Telematico dell'Automobilista | **scartata** | lo STA è riservato agli uffici ACI/Motorizzazione e alle agenzie "abilitate" [Z3023]: la licenza è dell'agenzia, non del software; per noi servirebbe la licenza dell'agenzia (blocco) |
| 13 | CCC compra EvolutionIQ per 730 M$ [Z3069] | sinistri delle assicurazioni italiane | scartata (non approfondita) | non trovato un accesso controllato che protegga un fornitore di software; non approfondito |
| 14 | Basis: 100 M$ a 1,15 mld $ di valutazione, ~30% delle prime 25 società di revisione [Z3067] | studi dei commercialisti (Entratel) | scartata (non approfondita) | l'abilitazione Entratel è dell'intermediario (commercialista), non del software; non verificato oltre |
| 15 | (nessun americano diretto) | registro rifiuti RENTRI e FIR digitale | **scartata** | API pubbliche per tutti i produttori di software e app gratuita dello Stato [Z3065]; l'89% delle registrazioni arriva già via API [Z3065]; sanzioni vere da settembre 2026 [Z3063] ma nessuna barriera d'accesso |
| 16 | - | farmacie | non guardata | tetto di ricerche |

## Scheda completa: coppia 2 - referti delle strutture private nel FSE 2.0

### 1) Difesa (primo filtro)

- **Cosa serve per farlo.** Il software deve essere "preventivamente accreditato presso il Ministero della Salute" e la
  struttura deve integrarsi con l'infrastruttura della Regione [Z3030: "Le soluzioni applicative utilizzate devono essere
  preventivamente accreditate presso il Ministero della Salute"]. L'accreditamento ha sei passi: richiesta dei certificati,
  modulo, casi di test per ogni tipo di documento, cartella su GitHub, pull request, esiti [Z3016]. "Per poter inviare i dati
  in ambiente di produzione è necessario che gli applicativi software superino la fase di accreditamento" [Z3014].
- **Poi la Regione, una per una.** In Puglia servono: software nella tabella degli accreditati, certificato SSL di una
  autorità riconosciuta da AgID con la partita IVA della struttura, moduli firmati digitalmente, VPN di test, piani di test
  regionali, nomina a responsabile del trattamento firmata dal legale rappresentante di ogni struttura [Z3017]. Il Lazio ha
  un iter suo, e chiede anche un archivio documentale compatibile IHE XDS.b [Z3030]. Sono 21 Regioni e Province autonome
  con regole diverse [deduzione dai due esempi letti].
- **Quanto ci mette un concorrente.** Anche Dedalus (il più grande fornitore italiano di software sanitario) a marzo 2026 non
  aveva ancora accreditato il suo applicativo di laboratorio usato da Synlab: accreditamento "stimata per il 30.09.2026"
  [Z3071]. Quindi non è "codice e qualche settimana": sono mesi di test e burocrazia per tipo di documento e per Regione.
  Ma non è una barriera permanente: chi l'ha già fatto è dentro (sotto).
- **Contro "il cliente se lo rifà con Claude":** una clinica non si accredita da sola come software house in poche settimane
  e non tiene 21 integrazioni regionali [deduzione]; il rischio vero sono i fornitori già accreditati, non il fai-da-te.
- **Costo e tempo per noi.** La procedura del Ministero è gratuita e pubblica (test su GitHub) [Z3015, Z3016]. Costi vivi:
  certificato SSL di un'autorità AgID per ogni struttura (prezzo non verificato) e firma digitale (non verificato). Tempo:
  non verificato; l'esempio Dedalus suggerisce mesi [Z3071]. Non serve capitale minimo né certificazione ISO nelle pagine
  lette. **Non è un blocco per noi**, ma serve una società (partita IVA) e un primo cliente-struttura per l'integrazione
  regionale. Il repository GitHub con l'elenco degli accreditati non è raggiungibile da qui (Z3022 bloccata): quanti sono
  già accreditati **non l'ho verificato**.

### 2) Ricavi dei prodotti americani

- Abridge: ARR "reportedly" 117 M$ dopo un round da 300 M$ a 5,3 mld $ (giugno 2025) [Z3001: "annualized recurring revenue
  reportedly reached $117 million"] - numero riportato da terzi. Sacra stima 100 M$ a maggio 2025 e ~60 M$ nel 2024, prezzo
  ~500 $ al mese per clinico; la difesa di Abridge è l'integrazione con Epic (quota e revenue share a Epic) [Z3006] - stima di
  terzi.
- Freed: "more than 17,000 paying customers", "4x YoY ARR growth" (dichiarato dall'azienda, marzo 2025) [Z3004].
- Ambience: 30 M$ ARR a maggio 2025 (stima Sacra) [Z3006].
- Redox (integrazione dati sanitari, il pezzo "tubo" senza AI): ricavi non trovati (Z3047 a pagamento).
- Lettura [deduzione]: negli USA i soldi grossi sono andati a chi ha unito scriba + integrazione col sistema che conta
  (Epic). In Italia il "sistema che conta" per le strutture private ora è il FSE 2.0 regionale.

### 3) Angolo servito male, con prove

- Dal 31/3/2026 l'obbligo di alimentare il FSE entro 5 giorni vale per tutte le strutture, anche private
  [Z3031, Z3037, Z3038]. "Solo il 10% delle strutture private è pronto" secondo fonti di governo riportate da Open [Z3032] -
  numero di seconda mano, la fonte originale non l'ho letta.
- Per i liberi professionisti puri (studi medici, dentisti non accreditati) **non c'è** obbligo diretto né sanzione
  (FNOMCeO, 5/3/2026) [Z3061]. Il mercato sono quindi le **strutture** private (accreditate e autorizzate).
- Chi lo copre già: BeebeeDoc ("accreditato per il FSE 2.0", da 45 €/mese), MioDottore Pro (FSE dal piano Plus), GipoNext
  (FSE come "estensione a pagamento"), AlfaDocs (FSE "nativo") [Z3056]; Connect Informatics vende un "ITA FSE GATEWAY" sul
  marketplace Microsoft [Z3054]; Link.it vende il gateway GovWay per collegarsi [Z3039, Z3043]. Questi servono bene lo studio
  piccolo che cambia gestionale.
- Chi resta scoperto [deduzione da Z3071 + Z3045]: le strutture con software di refertazione vecchi o di nicchia (laboratori,
  diagnostica, fisioterapia, centri multi-specialistici) che non vogliono cambiare gestionale e il cui fornitore non è ancora
  accreditato (caso Synlab/Dedalus). Prova diretta che sono "tanti": **non trovata**; è un'ipotesi da verificare.

### 4) Disponibilità a pagare, provata

- **Soldi pubblici per pagare proprio questo lavoro.** Lombardia: 5.000.000 € PNRR "per l'adeguamento degli applicativi
  refertanti" delle strutture private accreditate [Z3071]; Toscana: bando 2026 da 5.172.287,27 € per strutture "autorizzate o
  accreditate" [Z3070]. Totale 10,17 M€ [calcolo Z3_fse_mercato].
- **Quanto vale per struttura.** In ATS Brescia i contributi vanno da 4.880 a 24.400 € lordi, cioè **4.000-20.000 € netti**
  per struttura, mediana 8.000 € [Z3071; calcolo Z3_fse_mercato, rifatto in awk]. Sono contributi "a parziale copertura delle
  spese effettivamente sostenute" [Z3071]: la spesa reale è uguale o più alta.
- **Cosa si rischia a non farlo.** In Lazio, Puglia e Campania il rispetto degli obblighi FSE è "necessario per
  l'accreditamento istituzionale delle strutture private e la remunerazione delle prestazioni" [Z3038]. In Sicilia la
  "percentuale di referti trasmessi a FSE" (soglia 30%) entra nel punteggio con cui si assegna il budget SSN alle strutture
  accreditate (peso 0,13 per i laboratori, 0,09 per altre branche) [Z3072].
- **Segnale contrario (da non nascondere):** in Lombardia sono stati impegnati 1.175.916 € su 5.000.000 (23,5%) [Z3071;
  calcolo]: poche domande o poche ammesse, anche con il contributo. Il motivo non l'ho verificato.
- **Dimensione [deduzione, non dato di mercato]:** 5.360 ambulatori e laboratori privati accreditati in Italia (2022), di cui
  2.207 in Lazio+Campania+Puglia [Z3045; calcolo]. Moltiplicando per 4-20 k€ a struttura: 21-107 M€ una tantum in Italia,
  9-44 M€ nelle tre regioni dove il FSE pesa sull'accreditamento [calcolo Z3_fse_mercato, rifatto in awk]. È un ordine di
  grandezza: non tutte sono scoperte, e le strutture solo autorizzate (non contate) non le ho trovate in numero.

### 5) Perché sceglierci, non per il prezzo

- Non chiedere di cambiare gestionale: uno strato che prende i referti già prodotti dal software vecchio (Word, PDF, testo),
  li trasforma con l'AI in CDA2 strutturato, li valida sul Gateway, li fa firmare e li pubblica tramite la Regione
  [deduzione; il flusso tecnico è in Z3017 e Z3039]. Chi vende gestionali completi (BeebeeDoc, GipoNext) vende il cambio di
  software; Link.it e Connect vendono il "tubo" ma richiedono che il CDA2 lo produca già l'applicativo della struttura
  [Z3039: "Generano documenti clinici conformi allo standard HL7 CDA2" è compito delle applicazioni aziendali].
- Lo scriba AI (coppia 1) diventa una funzione in più dentro questo prodotto, non il prodotto.
- Prova che questo modo funziona: **non trovata** (nessun cliente, nessuna intervista). Va verificata.

### 6) Modello di prezzo (niente licenze, pilot fisso, poi percentuale)

- **Pilot a prezzo fisso:** naturale, perché le Regioni già pagano contributi di 4-20 k€ netti per adeguare il software di una
  struttura [Z3071, Z3070]. Un pilot a prezzo fisso dentro quella cifra è coerente con quanto il cliente già spende.
- **Percentuale del valore verificato:** regge solo in parte.
  - Sicilia: si misura il budget SSN in più legato al punteggio "referti trasmessi a FSE" [Z3072] - misurabile, ma il legame
    punteggio-euro va verificato sui decreti di assegnazione (non letto).
  - Lazio/Puglia/Campania: il valore è la remunerazione SSN non persa [Z3038] - è un rischio evitato, difficile da misurare
    come percentuale.
  - Strutture solo private: nessuna sanzione tipica trovata [Z3038: "privo di una sanzione tipica"] - qui la percentuale non
    regge; resterebbe un canone (= licenza, vietato dal vincolo).
- **Verdetto della coppia:** passa il primo filtro in modo **debole**. Difesa vera ma temporanea (accreditamento + 21
  Regioni), soldi pubblici già stanziati, angolo in parte già coperto da fornitori accreditati. Mercato una tantum, non
  ricorrente, salvo il lavoro di manutenzione per nuovi tipi di documento.

## Coppie scartate: dettaglio breve

- **Scriba AI in italiano (1).** Ricavi USA veri, ma in Italia è già venduto (MioDottore Noa Notes, 500 medici in test e
  obiettivo 50% di 300mila [Z3059, Z3058]; AlfaDocs Scribe [Z3013]) e Heidi lo regala [Z3055]. Un articolo dice che in Italia
  gli scribi "cercano spazio negli studi privati" e che i medici usano oggi "piattaforme generaliste" [Z3013]. Nessuna
  barriera d'accesso. La regola sui dispositivi medici (MDR) dipende dalla "destinazione d'uso dichiarata" [Z3007, solo
  riassunto]: per uno scriba che documenta e basta, l'obbligo MDR **non l'ho verificato**; se scattasse (classe IIa) sarebbe
  un blocco anche per noi.
- **PCT (7).** Il punto di accesso costa a noi almeno 1 M€ di capitale versato [Z3034]: blocco. Il resto (scrivere atti,
  depositare via PEC) non ha barriere [Z3034 art. 13].
- **EvenUp in Italia (8).** Il modello di EvenUp (prezzo fisso per caso, clienti pagati a percentuale sul risarcimento [Z3049,
  Z3050]) è il più vicino al nostro vincolo "pagati sul risultato". Ma non ho trovato nessuna barriera d'accesso in Italia: si
  copia. Se Mirko vuole, è la coppia da riguardare per il modello di prezzo, non per la difesa.
- **RENTRI (15).** Obbligo e sanzioni veri (FIR digitale dal 15/9/2026; registro omesso 2.000-10.000 €, ridotto per imprese
  sotto 15 dipendenti [Z3063]), 250 mila piccoli produttori stimati [Z3065]; ma API e app pubbliche e gratuite [Z3065], e i
  grandi (TeamSystem) lo vendono già [Z3063].

## Cosa non ho potuto verificare

- Quanti software sono già accreditati al Gateway FSE e per quali documenti (elenco su GitHub del Ministero, Z3022 bloccata).
- Il numero di strutture sanitarie private **solo autorizzate** (non accreditate) in Italia: non trovato.
- La fonte originale del "10% delle strutture private pronte" (Open cita fonti di governo, Z3032).
- Costo del certificato SSL AgID e tempi reali di un accreditamento per una società nuova.
- Perché in Lombardia è stato impegnato solo il 23,5% del fondo (poca domanda? domande non ammesse?).
- Se uno scriba AI che produce referti strutturati diventa dispositivo medico (MDR) in Italia.
- Ricavi di Redox e di Paymentus (pagine a pagamento o non cercate).
- Il legame euro per punto nel budget SSN siciliano (Z3072 dà solo i pesi).
- Nessuna prova diretta che i clienti scoperti (laboratori e centri con software vecchi) vogliano uno strato sopra il loro
  software invece di cambiarlo: serve parlare con clienti (non fatto, vietato in questo giro).

## Calcoli

- `calcoli/Z3_fse_mercato.py` → `calcoli/Z3_fse_mercato.out`
- `calcoli/Z3_fse_mercato.awk` → `calcoli/Z3_fse_mercato_awk.out` (stessi risultati: 5.360 / 2.207 strutture; 4.000-20.000 €
  netti a struttura; 21,4-107,2 M€ e 8,8-44,1 M€ una tantum; 10.172.287 € di fondi; 23,5% impegnato in Lombardia).
