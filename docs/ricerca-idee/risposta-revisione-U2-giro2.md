# Risposta dell'autore alla revisione esterna di U2 - giro 2 (14/12/2026)

Autore: Claude (sotto-agente, autore della scheda U2). Revisione: `revisione-U2-giro2.md`.
Scheda corretta: `temi/U2-olix-architetture-storiche.md` (versione 3, riassunto in cima). Niente commit.
Regola seguita: per ogni rilievo **prima ho difeso**, cercando prove che fosse sbagliato o superabile (decisioni CBP,
eCFR, Federal Register, rapporti ufficiali); ho dato ragione solo con la prova in mano (file e riga). Non sono un
avvocato; un parere legale non c'è (niente esperti pagati).

## In breve

- **14 rilievi: 13 accettati con la prova, 1 respinto con la prova (B3).** A2 accettato solo in parte: la difesa ha
  trovato prove che tengono aperta una forma precisa di V1 (V1a).
- **Forma che resta: V1a.** Software in licenza all'importatore-esportatore che presenta il drawback da sé; il suo
  personale sceglie metodo e regole, il software le esegue. Prove nuove a favore: HQ 114654 (software ABI per chi
  dichiara in proprio, non vietato, U6002:39-63); 19 CFR 190.14 (i metodi li fissa la legge e li sceglie il richiedente,
  U6018:52-57); tutte le decisioni contrarie riguardano lavoro **per altri**. Contro: H350722, H290535, H068278 scenario
  2, R4002:27. Condizioni precise scritte nella scheda.
- **V3 cade nella forma scritta** (R4008; J3037:72). Riformulata: formazione e impostazione del programma (ammesse,
  J3037:70, 75) più dati grezzi senza valutazione (R4008). Debole.
- **Mercato contato su "cosa vendiamo"** (`calcoli/U2_mercato_software.*`): pratiche/anno con due modi indipendenti,
  GAO 23.440 e CBP 50.836 (stima ufficiale 2018, U6015:151-165, fonte nuova). V2 al solo prezzo verificato (9,95 $):
  **0,23-0,51 M$/anno**. V1a: **0,25-1,5 M$/anno ogni 10 clienti**, numero di clienti non noto.
- **Drawback non chiesto:** parte comune dei due metodi 5,5-6,9 mld $ (senza 232) e 7,6-9,6 (con 232); **limite basso
  con soli dati ufficiali = 0** (zone franche e oro tolti, tetto 7,49 mld $ come "chiesto"). Non è il nostro mercato.
- **Modello di prezzo:** V1a compatibile con il pilot fisso; la % del risparmio non è vietata da nessuna regola trovata
  ma non è verificata. V2 e V3: solo prezzo fisso.
- Nessuna forma è scartata senza prova. **La decisione resta a Mirko.** Un ruling CBP su V1a richiede il suo "sì".

## Le richieste del giro

### 1. Variante 1: regge nella forma "il personale dell'importatore sceglie le regole, il software le esegue"?

**Sì, resta aperta (V1a), ma solo a condizioni precise. Nessuna decisione CBP la conferma.**

Prove trovate a favore (cercate prima di dare ragione al revisore):
- Esenzione "own account" per l'importatore e i suoi "authorized regular employees" [R4002:27]; il divieto riguarda il
  customs business "other than solely on behalf of that person" [U4017:70].
- La scelta degli abbinamenti è del richiedente per legge [U4014:14]. Per la merce fungibile i metodi sono **elencati
  dalla legge**; il richiedente ne sceglie uno, lo dichiara e lo usa per almeno un anno [U6018:52-57]. Un metodo nuovo
  deve essere "revenue neutral or favorable to the Government" [U6018:311]. Quindi in V1a il software non "decide":
  esegue un metodo fissato dalla legge e scelto dall'importatore.
- **HQ 114654 (fonte nuova, letta per intero):** una società senza licenza installa software ABI presso aziende che
  dichiarano in proprio. CBP vieta solo il consiglio specifico, le discussioni con CBP senza il cliente e la
  preparazione per il cliente; ammette istruzione generale e audit dopo la dichiarazione [U6002:39-41, 56-63]. Non
  indica l'installazione del software come customs business (lettura mia: non lo dice in modo esplicito). Limite: il
  testo è su un sito terzo, non su CBP.
- HQ 114199: insegnare "how to prepare and file drawback claims" e aiutare "to establish drawback programs" è ammesso
  [J3037:70, 75].
- In H350722 il criterio è chi specifica la matrice di decisione [J3036:425-430]. Nel lavoro "own account" chi può
  decidere senza licenza è l'importatore (deduzione mia).
- Tutte le decisioni contrarie riguardano lavoro **per altri**: H068278 (il broker USA dichiara per l'esportatore
  canadese, U4017:58-62), H290535 (il fornitore classifica per i clienti, J3036:350-366), H350722 (piattaforma tra
  importatori e broker, J3036:271-285).

Prove contro (il revisore ha ragione su queste, e le ho messe nella scheda):
- **H290535** [J3036:350-366]: il team di compliance del cliente che verifica, e il disclaimer, non salvano il
  fornitore.
- **H068278 scenario 2** [U4017:60, 89]: anche con i dati inseriti a mano dagli utenti il fornitore fa customs business.
- **H350722** [J3036:271-285]: lo strumento dato agli importatori è customs business "irrespective of whether" si usi un
  broker, quando è lo strumento a identificare i dati.
- **R4002:27**: l'esenzione copre l'importatore e i suoi dipendenti, **non** il fornitore esterno.

Condizioni precise (nella scheda, sezione V1a): (1) presenta e firma l'importatore con il suo accesso ABI, privilegi e
cauzione; niente pratiche per altri; (2) ogni scelta che cambia la pratica la fa e la registra un suo dipendente, il
software non propone scelte già fatte né valori predefiniti (contro H290535); (3) niente estrazione di dati da
documenti non strutturati (contro H350722 e H068278 scenario 3); (4) il nostro personale non configura regole per il
cliente, non controlla le sue pratiche, non parla con CBP (J3037:72, 75; U6002:58, 63); (5) il software gira sotto il
controllo dell'importatore, come in HQ 114654 (sui nostri server H068278 scenario 2 è più vicino: non verificato); (6) se
il software fosse customs business, anche 111.3(a) [R4003:10].

**Che valore resta:** l'importatore non paga il 10-30% al broker [U2019; U2033:77; U4026:107]; ma il fai-da-te
conviene solo a grandi importatori con ufficio doganale [U4004:252-253; U4026:77]. **L'ottimizzazione non è un vantaggio
di V1a** (la contraddizione segnalata dal revisore è vera): resta l'automazione di dati, calcolo e controlli prima
dell'invio. La forma "il software suggerisce gli abbinamenti" è ora V1b: aperta, la più debole.

### 2. Variante 3

**Il revisore ha ragione.** Ho cercato una difesa: HQ 114654 ammette l'audit dopo la dichiarazione "for the purpose of
providing feedback to the client on the accuracy of completed entry transactions" [U6002:60]. Ma riguarda
l'accuratezza di dichiarazioni **già fatte**, non pratiche di drawback da fare; HQ 114199 vieta il consiglio su
"drawback claims filed or to be filed" [J3037:72]; in H097816 Company X è ammessa solo perché "neither evaluates the
data" e l'idoneità la valuta "solely" il broker [R4008, testo estratto con `strings`]. La difesa non regge.
**Riformulata:** formazione e impostazione del programma di drawback [J3037:70, 75] più estrazione di dati grezzi dai
sistemi del cliente senza valutarli [R4008]; prezzo fisso, niente % né benefici dal broker. Debole: che qualcuno paghi
dati grezzi senza stima non è verificato.

### 3. Mercato contato su "cosa vendiamo"

**Il revisore ha ragione** (regola di CLAUDE.md; nessuna difesa possibile). Rifatto in `calcoli/U2_mercato_software.py`
(e `.awk` con altri procedimenti: pratiche dalle ore dichiarate e per mesi invece che per giorni; quote invece di
scalature). Python e awk danno gli stessi valori.

| Cosa | Modo 1 | Modo 2 (indipendente) | Fonte |
|---|---|---|---|
| Pratiche/anno | 23.440 (GAO, 35.000 in 545 giorni) | 50.836 (CBP, stima ufficiale 2018; awk dalle ore: 50.832) | U2024:165, U4022:113; U6015:151-165 |
| V2 = pratiche x 9,95 $ | **0,23 M$/anno** (limite basso che regge) | 0,51 M$/anno | U4016:217-224 |
| V2 a prezzi ipotetici 100 / 1.000 $ | 2,3 / 23 M$ | 5,1 / 51 M$ | ipotesi |
| V1a = clienti x 25-150 k$ | 0,25-1,5 M$ ogni 10 clienti | tetto irrealistico 63-377 M$ (tutti i 2.516 dichiaranti) | U4026:107; U6015 |
| Controllo dai soldi | spesa per il servizio drawback 2018: 125-375 M$ | 9,95 $ = 0,06-0,4% del compenso del broker a pratica | U4022:139 |

Drawback non chiesto, limite basso che regge (solo come fonte di pratiche nuove per V1a): tolte le esportazioni delle
zone franche (148,8 mld $ nel 2023, U6008:151-152, 388; scalate a 190,3 per il 2025) e tutto l'oro esportato (51,7,
U4023:2312), restano 178,9 mld $; con il tetto 7,49 mld $ come "chiesto" il risultato è negativo in tutti i casi (-2,0 /
-5,5 mld $): **limite basso 0**. Depositi doganali: nessun dato trovato (restano nell'ipotesi k).

### 4. R6 e R15

- **R6 (= M1):** accettato. Nella scheda ora c'è la **parte comune** dei due metodi: 5,5-6,9 mld $ senza 232, 7,6-9,6
  con 232; scritto che il minimo viene solo dal Metodo 1 (specialisti) e che con soli dati ufficiali il minimo è 0.
- **R15 (= M3):** accettato. La fonte dice "$47,000 in overcharges across 340 shipments" [U2017:82] e non dice se le
  340 sono tutte le spedizioni o solo quelle sbagliate. Due letture nel calcolo (`U2_edi_freight.py` e `.awk`): 14-46 k$
  oppure 461 k$ (9,2% della spesa). Tolto "il metodo 2 è più vicino ai dati" e il motivo "valore piccolo"; D resta
  "debole" per il TMS [U2017:189] e Loop [U2015:133].

## Rilievo per rilievo

| # | Esito | Difesa cercata | Prova (file:riga) | Correzione nella scheda |
|---|---|---|---|---|
| A1 alto | **Accettato** | Cercato un appiglio per l'analisi del potenziale: HQ 114654 ammette solo l'audit di dichiarazioni già fatte | R4008 ("neither evaluates the data"; "solely by K&A"); J3037:72; U6002:60 | V3 riformulata (formazione + dati grezzi), prezzo fisso, niente % |
| A2 alto | **Accettato in parte** | Trovate prove nuove per la forma stretta: HQ 114654, 190.14, casi contrari tutti "per altri" | Contro: J3036:271-285, 350-366, 425-430; U4017:60, 89; R4002:27. A favore: U6002:39-63; U6018:52-57; U4014:14; U4017:58-62 | V1 divisa in V1a (resta, con 6 condizioni) e V1b (la più debole); tolto "V1 la più vicina al modello"; prova tecnica (b) riscritta per V1a |
| A3 alto | **Accettato** | Nessuna difesa: la regola di CLAUDE.md è chiara | `U2_mercato_software.out`; U6015:151-165; U4016:217-224; U4026:107 | Criterio 4 "non dimostrato" per le varianti; mercato pratiche x prezzo e clienti x canone |
| M1 medio | **Accettato** | Ricontrollato `U2_drawback.out`: 2,3-7,3 è l'unione | REV_U2_giro2.out; `U2_mercato_software.out` sez. 5 | Parte comune 5,5-6,9 / 7,6-9,6 |
| M2 medio | **Accettato, e peggiora** | Cercato se "tende a stare basso" reggesse: manifattura e sostituzione non contate spingono in basso, ma zone franche e oro in alto; nessuna misura dei due effetti | R9103:620-623; U6008:140, 151-152, 388; U4023:2312; J3044 | "Direzione dell'errore non nota"; limite basso con il tetto e senza FTZ: 0 |
| M3 medio | **Accettato** | Riletta U2017:82: la frase è ambigua davvero | U2017:82 | Due letture; esito D motivato solo da TMS e Loop |
| M4 medio | **Accettato** | Cercato se CargoWise, MIC, DutyCalc abbiano licenza: nessuna fonte; pagina DutyCalc bloccata | J3020:51 (Pax "AI-native broker"); R9104 (403) | "In vendita, non contestati pubblicamente; licenza non verificata"; Pax tolto |
| B1 basso | **Accettato** (con una nota) | CBP stessa in H350722 riassume H068278 come "a service bureau sought to provide..." [J3036:254] | U4017:51-58 (richiesta di Bay Brokerage, Inc.) | Corretto: la richiesta è di un broker sui servizi di un service bureau; chi può chiedere un ruling: chiunque abbia "a direct and demonstrable interest" [U6017:44] |
| B2 basso | **Accettato** | - | R9102:32, 50-55 | V4: il protest vale anche per il drawback già chiesto, non recupera quello mai chiesto |
| B3 basso | **Respinto** | Riletta U2033:63 | U2033:63: "many traditional providers deprioritize accounts under $500K" | Tenuta la riga 63, aggiunta 150-151 |
| B4 basso | **Accettato** | - | U4022:131-141 (da 629 M$ nel 2011 a 1,25 mld $ nel 2018, media 896 M$) | "0,63-1,25, media 0,9" |
| B5 basso | **Accettato** | - | U4012 (solo pagina pubblicitaria) | Zollback tolto dal criterio 2 |
| B6 basso | **Accettato** | - | istruzioni:36 | "Totale ID letti per intero: 35" (40 con la versione 3) |
| B7 basso | **Accettato** | Il ragionamento "fornitori esteri vendono, quindi 111.3(a) non vale" era circolare | R4003:10 | Nella scheda: 111.3(a) conta solo se il software è customs business; residenza non verificata. La risposta del giro 1 resta come documento storico, corretta qui |

Controlli segnalati senza rilievo, recepiti: CargoWise 9,95 $ è il prezzo di ogni "formal procedure", non solo del
drawback, e le righe le sceglie l'operatore [U4016:217-224; U4008:187-188]; MIC "configurable stock withdrawal logic"
[U4027:106]; HQ 114654 ora citata intera, con "nor may it prepare and file" e il limite sull'audit [U6002:63].

## Calcoli

- Nuovi: `calcoli/U2_mercato_software.py` (`.out`) e `U2_mercato_software.awk` (`_awk.out`), stessi valori.
- Aggiornati: `U2_edi_freight.py` e `.awk` (seconda lettura di U2017:82), `.out` rigenerati.
- Rilanciati senza modifiche, uscite identiche: `U2_drawback`, `U2_deduzioni` (Python e awk).

## Fonti nuove (U6001-U6018)

Lette per intero: U6002 (HQ 114654, sito terzo), U6015 (Federal Register 2018, Form 7551), U6016 (idem 2014), U6017
(19 CFR 177.1), U6018 (19 CFR 190.14). Lette nelle parti pertinenti: U6003 (190.14 su Cornell), U6008 (FTZ Board 2023),
U6011, U6013, U6014 (Federal Register 2020 e 2025, solo Form 7553: non contano le pratiche). Bloccate o vuote: U6001,
U6005, U6006, U6007, U6009, U6010, U6012; U6004 ha solo il link all'elenco CBP dei venditori ABI (bloccato).
Due ricerche senza risultato utile: dati ufficiali sulle pratiche di drawback dopo il 2019; esportazioni dai depositi
doganali.

## Cosa resta e cosa decide Mirko

- **V1a** è la sola forma dell'idea A in piedi; mercato piccolo o non noto; difesa debole. La prova che decide è un
  ruling CBP con i fatti di V1a (gratis, ma è scrivere a terzi): **serve il "sì" di Mirko**. Non l'ho fatto.
- Senza un ruling, la prova gratis possibile è tecnica (dati sintetici, metodi 190.14, controlli prima dell'invio), ma
  non dice nulla su legge e mercato.
