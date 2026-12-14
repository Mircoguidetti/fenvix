# Revisione esterna della scheda U2 - giro 2 (14/12/2026)

Revisore: istanza di Claude nuova, esterna alla scheda. Ruolo: trovare errori, non confermare.
Niente modifiche alla scheda, niente commit. Non sono un avvocato: ho letto per intero i testi di legge e le decisioni
CBP citati sotto. Un parere legale non c'è (niente esperti pagati).

## In breve

- **Controlli: 48** (scheda, risposta, fonti, calcoli), ognuno con file e riga. Calcoli dell'autore rilanciati: 6 su 6
  identici ai `.out`. Calcolo mio di verifica: `calcoli/REV_U2_giro2.py` e `.awk` (con `.out` e `_awk.out`).
- **Correzioni del giro 1:** 17 su 17 fatte davvero (R18 è fuori scheda, giusto). Due sono fatte solo in parte: R6
  (l'intervallo finale è l'unione dei due metodi, non la parte in cui sono d'accordo) e R15 (il dato della fonte è
  letto in un solo modo, il più basso).
- **Varianti del drawback:** V1 aperta solo in forma stretta; **V2 aperta**; **V3 chiusa dalle fonti nella forma
  scritta** (la fonte citata a favore dice il contrario); V4 aperta, ma non recupera drawback non chiesto.
- **Chi decide i dati in V1 se il software suggerisce gli abbinamenti:** per CBP **lo strumento, cioè chi lo ha
  scritto** (J3036:271-285, 425-430). Il controllo del personale dell'importatore non basta (HQ H290535, J3036:350-366,
  che la scheda non cita). L'eccezione "own account" copre l'importatore e i suoi dipendenti, non il fornitore
  (R4002:27).
- **Mercato delle varianti a software non calcolato:** i 2,3-7,3 mld $ sono rimborsi, cioè soldi dell'importatore e
  del broker, non nostri. Per un software pagato a pratica l'ordine di grandezza è 0,2-23 M$/anno (calcolo mio,
  ipotesi dichiarate).
- Rilievi: **0 critici, 3 alti, 4 medi, 7 bassi.** Idee B, C, D: verdetti confermati. Nessuna idea è "stile OLIX".
- **Verdetto finale: NON PULITO.**

## Cosa ho fatto

1. Ho letto per intero la scheda U2 v2 (379 righe), la revisione del giro 1, la risposta dell'autore e le istruzioni
   del giro.
2. Ho rilanciato `python3 -I` e `awk -f` sui 3 calcoli U2: diff vuoto, 6 su 6.
3. Ho controllato le prove delle varianti sulle fonti: U4001-U4004, U4008, U4009, U4014, U4016, U4017, U4026, U4027,
   R4002, R4004, R4008 (con `strings`). Dal ramo `origin/claude/agenti`: J3020, J3022, J3029, J3036 (letta per intero),
   J3037 (letta per intero), J3044 / `J3-dati/fy.csv`, J3.md.
4. Ho scaricato con `prendi.py`:
   - R9101 eCFR 19 CFR 174.3 (procura per il protest): letta per intero.
   - R9102 eCFR 19 CFR 174.12 (chi può fare protest): letta (a).
   - R9103 Census, definizioni del commercio estero: letta la voce "Exports (foreign)", righe 615-635.
   - R9104 Inbound Logistics su DutyCalc: **bloccata (403)**.
5. Ho fatto due ricerche (WebSearch). Nessuna decisione CBP trovata su un "software di drawback" in quanto tale.
   DutyCalc è nell'elenco CBP dei venditori di software ABI e offre anche servizi di "claims prep, ABI drawback claim
   filing". Questo l'ho visto solo nei risultati di ricerca, perché la pagina è bloccata: **non verificato**.

---

## Controlli

| # | Dove (scheda U2 / risposta) | Cosa dice | Fonte, riga | Esito |
|---|---|---|---|---|
| 1 | U2:62-88 | preparare è riservato, la firma altrui non basta (R1) | R4001:26; J3037:69 | OK, corretto |
| 2 | U2:47-49, 183 | la % per il drawback è vietata al non licenziato (R2) | R4004:17; R4008 (HQ 113715) | OK, corretto |
| 3 | U2:84-85 | 111.3(a), luogo (R3) | R4003:10 | OK, corretto |
| 4 | U2:126-128 | GingerControl letto correttamente (R4) | U2033:57-59 (LCB/CCS), 61, 415; R4009:236 | OK, corretto |
| 5 | U2:130-142 | criteri: 1 in parte, 2 no, 3 no, 4 sì, 5 in parte (R5) | - | OK, corretto |
| 6 | calcoli/U2_drawback.* | secondo modo indipendente (R6) | py:52-71, awk:1-17 | IN PARTE: l'awk rifà solo il Metodo 2 con la stessa formula; l'indipendenza sta tra M1 e M2, ma l'intervallo finale è l'unione dei due (rilievo M1) |
| 7 | U2:93-95 | dato ufficiale 1,25 mld $ chiesti nel 2018 (R7) | U4022:139 | OK |
| 8 | U2:171-177 | due casi, con e senza 232 (R8) | U2032:120 "over a quarter" | OK |
| 9 | U2:139, 153 | Pax 4,5 M$ (R9) | J3020:69-70 | OK |
| 10 | U2:123-125 | CAPE solo come indizio (R10) | U2028:140-143 | OK |
| 11 | U2:225-228 | 71% "Less than 1%" (R11) | U2011:354-365 | OK (lettura del grafico probabile, dichiarata) |
| 12 | U2:184-185 | numero di clienti "non verificato" (R12) | - | OK |
| 13 | U2:272-273 | tolti gli 85 M$; Stedi 142 M$ | U2004:135; U2006:31 ("total funding to $142 million") | OK |
| 14 | U2:301-303, 343-348 | C e D completi (R14) | istruzioni:41-48 | OK |
| 15 | U2:315-318, 341-342 | errore medio 138 $ (R15) | U2017:82 | IN PARTE: una sola lettura della fonte (rilievo M3) |
| 16 | U2:42-43; U2:152 | soglia 50 $ come esempio (R16); Caspian con licenza (R17) | U2017:179; J3029:26 | OK |
| 17 | U2:113-114, 157 | CargoWise 9,95 $ a pratica di drawback | U4016:217-224 | OK. Ma il prezzo vale per ogni "formal procedure" d'importazione, FTZ o drawback: non è un prezzo fatto per il drawback |
| 18 | U2:114-115 | tariffa girata all'importatore come "CargoWise Automation Fee" | U4009:183-185, 203-208 | OK |
| 19 | U2:112-113 | CargoWise fa "the necessary calculations" | U4008:190 | OK. Ma U4008:187-188: è l'operatore del broker che sceglie "all the entry lines that are going to be on the claim". CargoWise non ottimizza gli abbinamenti, quindi non prova nulla su un software che li sceglie |
| 20 | U2:115-116, 197 | MIC, Austria, "automated reconciliation" | U4027:111, 176 | OK. Più utile di come è usato: U4027:106 dice "configurable stock withdrawal logic", cioè le regole le configura il cliente (è la forma stretta di V1) |
| 21 | U2:116-117, 158 | DutyCalc "90%" tra i "fornitori senza licenza" | J3022:111 | La citazione è giusta. **Che DutyCalc non abbia licenza: nessuna fonte** (rilievo M4) |
| 22 | U2:117-118 | Pax vende software ai "drawback experts" | J3022:175 | La citazione è giusta, ma Pax si definisce "the AI-native broker" (J3020:51): non è un esempio di fornitore senza licenza |
| 23 | U2:73-74, 197 | H068278: il fornitore del software "prepares the entry" | U4017:88 (scenario 1) | OK. **Omesso lo scenario 2** (U4017:89): anche quando sono gli utenti a inserire i dati a mano, il fornitore fa customs business, perché il software e i suoi database "direct ... the preparation" (U4017:60) |
| 24 | U2:197, 199 | HQ 114654: un service bureau "may provide ABI software"; post-entry audit ammesso | U4017:82 | OK, ma è citato a metà: la stessa frase aggiunge "nor may it prepare and file", e l'audit è ammesso solo "provided such review does not evolve into the actual transaction of customs business" |
| 25 | U2:197; risposta:110-111 | "H068278 nasce da una richiesta di un service bureau" | U4017:51-52, 58 | **ERRATO**: l'ha chiesta Bay Brokerage, Inc., cioè un broker, sui servizi di un service bureau (rilievo B1) |
| 26 | U2:75 | strumento OCR "irrespective of whether" si usi un broker | J3036:271-273 | OK |
| 27 | U2:76-78 | "must have a role in specifying"; "A tool does not constitute a person" | J3036:425-430 | OK |
| 28 | (manca) | HQ H290535: fornitore che classifica merce per clienti con "customs compliance teams" che verificano, più disclaimer: **è customs business** | J3036:350-366 | **OMESSO**: è il caso più vicino a V1 (rilievo A2) |
| 29 | U2:66-67, 197 | eccezione "own account" | R4002:27 | La citazione è giusta, ma il testo copre solo l'importatore "nor are his authorized regular employees or officers". Il fornitore esterno non è coperto |
| 30 | U2:199 | V3: H097816 permette il "data mining" | R4008 (testo con `strings`) | **LETTO AL CONTRARIO**: Company X è ammessa perché "neither evaluates the data"; "The data will be analyzed for drawback suitability solely by K&A", e K&A "will determine whether the clients are eligible" (rilievo A1) |
| 31 | (manca, V3) | HQ 114199 | J3037:72 | "draw the line at unlicensed persons advising clients on issues involving particular entries or drawback claims filed or to be filed" (rilievo A1) |
| 32 | U2:200 | V4: protest con procura | J3037:73; R9101:16 (174.3(a)) | OK |
| 33 | U2:200 | V4 "Non è drawback" | R9102:32, 50-55 (174.12(a)(4), (a)(7)) | IMPRECISO: anche chi ha chiesto un drawback può fare protest, e lo può fare un agente con procura. Ma il protest non crea una richiesta che non è mai stata fatta (rilievo B2) |
| 34 | U2:79-83 | commissioni vietate, importo fisso ammesso | U4003:66-74; U4001:74-80; U4002:87-96 | OK (casi di agenti commerciali, come dice la scheda) |
| 35 | U2:158; risposta:47 | licenze 25-150 k$ "depending on transaction volume" | U4026:107 | OK. La stessa riga dice anche: "Most importers pay nothing for software directly"; paga il broker, che prende il 15-30% |
| 36 | U2:119-122 | il fai-da-te è legale e servito da software | U4004:219, 252-253; U4013:21 | OK |
| 37 | (manca, V1) | "designated merchandise ... selected by the drawback claimant" | U4014:14 | A favore della forma stretta di V1: per la legge la scelta degli abbinamenti è del richiedente |
| 38 | U2:174-175 | riesportazioni 2025 420.840 M$; importazioni 3.414.511 M$ | U4023:2315 (colonna 2025, intestazione 2205-2211); U4023:376 | OK |
| 39 | U2:176 | chiesto 2018 1.250.507.327 $ | U4022:139 | OK |
| 40 | U2:180 | rimborsi doganali FY2025 7,49 mld $ | J3044; `J3-dati/fy.csv` riga 2025 (7.491.734.828,79) | OK |
| 41 | U2:177-178 | k = quota con dazi pagati; il metodo "tende a stare basso" | R9103:620-623 | **NON PROVATO**: le riesportazioni Census comprendono merce entrata in zone franche e depositi doganali, che non paga dazi. Questo spinge verso l'alto, non verso il basso (rilievo M2) |
| 42 | U2:180-181 | controllo con il tetto 7,49: "scende a 5,3" | REV_U2_giro2.out | **PARZIALE**: è mostrato solo il caso k=1 con 232. Con k=0,5 il risultato è -1,09 (con 232) e -2,89 mld $ (senza) (rilievo M2) |
| 43 | U2:182; risposta:16-17 | "Intervallo che regge con i due metodi: 2,3-7,3" | REV_U2_giro2.out | **È l'unione**, non la parte in comune. La parte in comune è 5,5-6,9 senza 232 e 7,6-9,6 con 232 (rilievo M1) |
| 44 | U2:183, 138-139 | mercato e commissioni (0,23-2,2 mld $) come prova del criterio 4 | regola CLAUDE.md "una riga su cosa vendiamo"; istruzioni:43 | **FUORI RIGA** per V1 e V2: noi vendiamo software, non rimborsi (rilievo A3) |
| 45 | U2:107-108 | GingerControl "sotto 500k$ trascurati" [U2033:63] | U2033:150-151 | Riga sbagliata: la 63 non lo dice, lo dicono la 150-151 (rilievo B3) |
| 46 | U2:139 | "drawback chiesto 0,9-1,25 mld $/anno" | U4022:131-141 | IMPRECISO: 0,9 è la media; i valori vanno da 0,63 (2011) a 1,25 (2018) (rilievo B4) |
| 47 | U2:133-134 vs 156 | Zollback come prova del criterio 2, poi "non lo conto" | U4012:49-69 | INCOERENTE (rilievo B5) |
| 48 | U2 varie | U2032:81, 97, 120; U2028:104; U2018:22; U2009:238, 242; U2010:83, 91; U2015:133; U2004:135; U2007:137; U2002:294; U2001:330; U2022:43, 48, 88; U2024:156, 165; U2033:61, 77, 143, 205, 214-215; U4010:698-703; U4026:56, 77 | stesse righe | OK (cifre e frasi trovate) |

### Calcoli

- Calcoli dell'autore rilanciati: `U2_drawback`, `U2_deduzioni`, `U2_edi_freight`, ognuno in Python e in awk: 6 su 6
  identici ai `.out` salvati.
- Calcolo mio (`calcoli/REV_U2_giro2.py`, rifatto con un altro procedimento in `REV_U2_giro2.awk`). Python e awk
  danno gli stessi valori:

  | Caso | M1 | M2 | Parte in comune | M2 con il tetto 7,49, k=0,5 / k=1 | k di pareggio |
  |---|---|---|---|---|---|
  | con 232 | 7,63-10,17 | 3,23-9,63 | **7,63-9,63** | **-1,09** / +5,32 | 0,585 |
  | senza 232 | 5,48-7,31 | 2,32-6,93 | **5,48-6,93** | **-2,89** / +1,72 | 0,813 |

  "k di pareggio" vuol dire: se meno del 58% (con 232) o dell'81% (senza 232) delle riesportazioni ha pagato dazi
  all'aliquota media, e se tutti i rimborsi del FY2025 fossero drawback, il drawback non chiesto stimato dal Metodo 2
  è zero o meno.
- Calcolo D: 47.000 $ su 340 spedizioni (U2017:82) fa 138 $ a spedizione. Se lo si applica a tutte le 3.333 fatture
  (5 M$ di spesa diviso 1.500 $ a fattura, ipotesi della scheda), il recuperabile è 460.784 $, cioè il 9,2% della
  spesa. Con la lettura della scheda è 13.824-46.078 $.
- Mercato a pratica (V2). Ho contato le pratiche di drawback all'anno: 35.000 dal 24/2/2018 (avvio ACE, U4022:113) al
  23/8/2019 (U2024:165), cioè 545 giorni, fanno circa 23.440 pratiche/anno. A 9,95 $ = 0,23 M$/anno; a 100 $ =
  2,3 M$; a 1.000 $ = 23 M$. Limiti: è il volume 2018-2019; in quel periodo esistevano ancora le pratiche col
  vecchio regime (U4022:99); oggi i volumi sono probabilmente più alti (**non verificato**). È solo un ordine di
  grandezza.

---

## Le quattro varianti

### V1 - Software venduto all'importatore che decide da sé

- **A favore:**
  - l'eccezione "own account" (R4002:27);
  - per la legge gli abbinamenti li sceglie il richiedente (U4014:14, "selected by the drawback claimant");
  - il fai-da-te con software in licenza esiste (U4004:219, 252-253);
  - MIC vende logiche "configurable" (U4027:106).
  - Nessuna decisione CBP trovata su un software di drawback (ho cercato anche io).
- **Contro (più forte di come lo scrive la scheda):**
  - lo strumento OCR dato agli importatori "irrespective of whether the data is ultimately sent to a third-party
    broker" è customs business (J3036:271-273);
  - in H290535 i clienti avevano un proprio "customs compliance team" che verificava, e c'era un disclaimer: era
    comunque customs business (J3036:350-366, **non citata**);
  - in H068278, scenario 2, anche con i dati inseriti a mano dagli utenti il fornitore fa customs business
    (U4017:89, **non citato**);
  - l'eccezione "own account" copre solo l'importatore e i suoi "authorized regular employees" (R4002:27).
- **Chi decide se il software suggerisce gli abbinamenti:** per CBP decide la "decision matrix" dello strumento, cioè
  il suo sviluppatore (J3036:283-292, 425-430). La verifica del personale dell'importatore non sana (H290535). La
  legge sul drawback è la stessa delle dichiarazioni d'importazione: 19 USC 1641(a)(2) comprende "refund, rebate, or
  drawback" (U4017:71). Quindi il caso è vicino. **Non** è una decisione sul drawback.
- **Verdetto: aperta solo in forma stretta.** Il personale dell'importatore sceglie metodo e regole (FIFO,
  priorità, ecc.) e il software li esegue, come i moduli "configurable". In questa forma però sparisce il vantaggio
  che la scheda usa per difendersi: l'ottimizzazione che "sceglie" gli abbinamenti (U2:190-192, 204-205). La forma
  "il software suggerisce gli abbinamenti migliori" ha contro tre decisioni CBP vicine e nessuna a favore:
  **non l'ho chiusa** (manca una decisione specifica), ma è la più debole delle varianti aperte, non "la più vicina
  al modello del progetto" (U2:210).

### V2 - Software venduto ai broker, a canone o a pratica

- **A favore:**
  - la prassi pubblica di CargoWise (U4016:217-224, U4009:183-185) e di Descartes (U4010:698-703);
  - nessuna decisione trovata su una tariffa a pratica pagata a un fornitore di software;
  - 111.36(b) parla di accordi "to transact customs business for others" (R4004:17). Un fornitore che non fa
    customs business non ci rientra alla lettera.
- **Contro:**
  - se il motore sceglie gli abbinamenti, il broker deve "specify" la matrice (J3036:425-430);
  - se a scriverla è uno sviluppatore estero senza licenza, i casi H068278 (scenario 3) e H350722 lo condannano
    (J3036:254-292);
  - il controllo dopo non sana (R4010:69-73).
  - CargoWise non prova il contrario: lì le righe le sceglie l'operatore (U4008:187-188).
- **Verdetto: aperta.** Ha lo stesso limite di V1 sul motore che sceglie. Il prezzo non è a percentuale (contrario al
  modello del progetto, come dice la scheda). Il mercato a pratica è piccolo: ordine di 0,2-23 M$/anno (rilievo A3).

### V3 - Analisi del potenziale a prezzo fisso, senza preparare

- La scheda (U2:199) la difende con H097816. Ma la decisione ammette Company X **solo** perché:
  - "neither evaluates the data, nor prepares";
  - si limita a "identify clients with major international business activity";
  - "the data will be analyzed for drawback suitability solely by K&A", che "will determine whether the clients are
    eligible" (R4008).
- HQ 114199: "draw the line at unlicensed persons advising clients on issues involving particular entries or drawback
  claims filed or to be filed" (J3037:72).
- "Trovare quanto drawback un importatore lascia" da un suo estratto ACE (U2:199, 206) vuol dire valutare l'idoneità
  di dichiarazioni precise. È proprio ciò che le due decisioni riservano al broker.
- **Verdetto: chiusa nella forma scritta** (prove: R4008, J3037:72). Resta solo la parte di Company X: segnalare i
  clienti con molta attività di import ed export, senza calcolo e senza compensi dal broker. Non è un prodotto che
  qualcuno paga (non verificato). L'eccezione "post-entry audit" (U4017:82) vale solo "provided such review does not
  evolve into the actual transaction of customs business".

### V4 - Protest con procura

- È aperta. Fonti:
  - HQ 114199 la ammette come eccezione (J3037:73);
  - 174.3 richiede una procura specifica (R9101:16);
  - 174.12(a)(4) e (a)(7) ammettono il protest anche di chi ha chiesto un drawback, tramite agente (R9102:32, 50-55).
- Quindi "non è drawback" (U2:200) è impreciso. Ma il protest riguarda solo decisioni già prese su richieste fatte:
  **non recupera il drawback mai chiesto**, che è il mercato della scheda.
- Non verificati, come scrive la scheda: la percentuale, 111.3(a), l'accesso ACE.
- **Verdetto: aperta, ma fuori dalla riga "cosa vendiamo"** dell'idea A.

---

## Rilievi

| # | Severità | File e riga | Rilievo | Correzione proposta |
|---|---|---|---|---|
| A1 | **alto** | U2:199, 209, 355; risposta:106-107 | V3 è data per aperta con una prova a favore (H097816) che dice il contrario: Company X è ammessa perché non valuta i dati, e l'idoneità al drawback la valuta solo il broker (R4008). HQ 114199 vieta di consigliare su "drawback claims ... to be filed" (J3037:72). | Segnare V3 "chiusa nella forma scritta (R4008, J3037:72)". Tenere solo la segnalazione generica, senza calcolo, come nota. |
| A2 | **alto** | U2:197, 209-211, 190-192, 204-205, 366-367 | V1: mancano H290535 (J3036:350-366: il team di compliance del cliente che verifica non basta) e lo scenario 2 di H068278 (U4017:89). Manca il limite di R4002:27 ("authorized regular employees"). Manca la risposta a "chi decide se il software suggerisce": per CBP la decisione è dello strumento (J3036:425-430). In più c'è una contraddizione interna: V1 regge solo se le regole le sceglie il personale dell'importatore, ma la difesa e la prova tecnica (b) misurano proprio l'ottimizzazione che le sceglie. Lo stesso limite vale per V2 (J3036:283-292). | Dividere V1 in "V1a: regole scelte dall'importatore, il software esegue" (aperta) e "V1b: il software suggerisce o sceglie gli abbinamenti" (contro: H350722, H290535, H068278; nessuna decisione a favore). Togliere "V1 è la più vicina al modello". Riscrivere (4) e la prova (b) per V1a. |
| A3 | **alto** | U2:109-110, 138-139, 182-184; `U2_drawback.py:74-80` | Le varianti aperte vendono software (V1, V2) o un'analisi a prezzo fisso, ma il mercato calcolato è il drawback non chiesto (2,3-7,3 mld $) e le commissioni dei broker (0,23-2,2 mld $). Sono numeri fuori dalla riga "cosa vendiamo" (regola di CLAUDE.md; istruzioni:43). Il criterio 4 "sì" non è dimostrato per le varianti. Ordine di grandezza a pratica: circa 23.440 pratiche/anno x 9,95-1.000 $ = 0,23-23 M$/anno (`REV_U2_giro2.out`; volume 2018-19, non verificato oggi). | Aggiungere una riga "cosa vendiamo" per V1 e V2 e un calcolo sul software (pratiche/anno x prezzo; licenze 25-150 k$ x numero di clienti, che non è noto). Criterio 4 per le varianti: "non dimostrato". |
| M1 | medio | U2:182; risposta:16-17 | "Intervallo che regge con i due metodi" è l'**unione** (2,3-7,3), non la parte in cui i metodi sono d'accordo (5,5-6,9 senza 232; 7,6-9,6 con 232). | Scrivere "unione" oppure dare la parte in comune. |
| M2 | medio | U2:177-181; `U2_drawback.py:56-70` | Il Metodo 2 non tiene in basso. Con il tetto ufficiale (7,49 mld $, J3044) e k=0,5 dà -1,09 / -2,89 mld $, e la scheda mostra solo k=1 con 232. Le riesportazioni Census comprendono zone franche e depositi doganali, senza dazi (R9103:620-623), quindi "tende a stare basso" (U2:178) non è provato. In più sottrae il chiesto di tutti i tipi di drawback da un potenziale che conta solo la merce riesportata. | Mostrare tutti e 4 i casi con il tetto e il k di pareggio (0,585 / 0,813). Scrivere che il Metodo 2 non esclude un non chiesto vicino a zero finché k non ha una fonte. |
| M3 | medio | U2:315-318, 341-342, 349 | D: "47.000 $ su 340 spedizioni" si legge in due modi. Se è l'errore medio a spedizione, su tutte le fatture fa 460.784 $ (9,2% della spesa), in linea con il metodo 1. "Il metodo 2 è più vicino ai dati" non è provato. L'esito "valore per cliente piccolo" non tiene; il verdetto "debole" regge per il TMS e Loop. | Mostrare le due letture. Tenere "debole" con i motivi TMS e Loop. |
| M4 | medio | U2:111, 116-118, 157-158 | "Fornitori di software di drawback senza licenza di broker, **legali**": per CargoWise, MIC e DutyCalc nessuna fonte dice che non hanno licenza, e "legali" vuol dire solo "non contestati" (la scheda stessa a U2:198 scrive "non verificato davanti a CBP"). Pax si definisce "AI-native broker" (J3020:51). DutyCalc offre anche "claims prep, ABI ... filing" (risultato di ricerca, pagina bloccata R9104). | Scrivere "in vendita, non contestati pubblicamente; licenza non verificata". Togliere Pax dall'elenco dei senza licenza. |
| B1 | basso | U2:197; risposta:110-111 | H068278 l'ha chiesta Bay Brokerage, Inc., un broker (U4017:51-58), non un service bureau. | Correggere. Se serve un esempio di società senza licenza che chiede un ruling, cercarlo (forse H272798, J3036:370-372, non verificato). |
| B2 | basso | U2:200 | "Non è drawback": 174.12(a)(4) e (a)(7) ammettono il protest di chi ha chiesto un drawback, anche tramite agente (R9102:32, 50-55). Ma non recupera il drawback mai chiesto. | Riformulare. |
| B3 | basso | U2:107-108 | "Sotto 500k$" è in U2033:150-151, non in U2033:63. | Correggere la riga. |
| B4 | basso | U2:139 | "0,9-1,25 mld $/anno": 0,9 è la media; i valori vanno da 0,63 a 1,25 (U4022:131-141). | Correggere. |
| B5 | basso | U2:133-134 vs 156 | Zollback è usato come prova del criterio 2, ma a U2:156 la scheda scrive "non lo conto". | Toglierlo dal criterio 2. |
| B6 | basso | U2:17-21 | In cima manca il totale degli ID letti per intero (istruzioni:36): 25 + 10 = 35. | Aggiungere. |
| B7 | basso | risposta:69 | "Fornitori esteri vendono software di drawback, quindi 111.3(a) non vale se il software non fa customs business": è un ragionamento circolare (che non facciano customs business non è provato), e la presenza di WiseTech e MIC negli USA non è verificata. | Scrivere "non verificato". |

## Verdetto per variante (idea A)

- **V1: aperta solo in forma stretta (V1a: regole scelte dall'importatore). Candidato debole.** La forma con il
  software che suggerisce gli abbinamenti ha contro tre decisioni vicine (A2).
- **V2: aperta. Candidato debole.** Prezzo non a percentuale; mercato a pratica piccolo (A3).
- **V3: chiusa nella forma scritta** (R4008; J3037:72).
- **V4: aperta, ma fuori dalla riga dell'idea A** (non recupera drawback mai chiesto).
- Una richiesta di ruling a CBP resta l'unica prova che decide per V1a, V2 e V4. Serve il "sì" di Mirko.

## Verdetto per idea

- **A - Drawback: "scartato nella forma scritta" confermato.** Le varianti aperte sono V1a, V2 e V4, tutte deboli;
  V3 cade. Non è "stile OLIX": la dipendenza dal broker non sparisce, si sposta sul personale dell'importatore (V1a)
  o resta nel broker (V2) (J3036:425-430).
- **B - Deduzioni retailer: debole, vicino a scartato. Confermato.** Calcolo rilanciato identico. Non è stile OLIX
  (stesso processo, solo agenti al posto di analisti).
- **C - VAN EDI: scartato. Confermato** (U2001:330, configurazione; U2004:135, U2006:31, campo occupato).
- **D - Audit trasporti: debole. Confermato**, ma il motivo "valore piccolo" va corretto (M3). Il verdetto regge per
  il TMS (U2017:189) e per Loop (U2015:133). Non è stile OLIX.
- **Nessuna idea della scheda è "stile OLIX".** Tutte e quattro sono uno strato o un servizio sopra lo stesso
  processo, e nessuna toglie una dipendenza strutturale. D'accordo con la scheda.

## Verdetto finale: **NON PULITO**

0 critici, 3 alti (A1, A2, A3), 4 medi (M1-M4), 7 bassi. Nessun rilievo cambia la categoria delle idee B, C, D. Per A
cambia lo stato delle varianti: V3 cade, V1 si restringe, e per le varianti a software il mercato va ancora
calcolato.

Note sui file creati da me (nessun commit):
- `calcoli/REV_U2_giro2.py`, `.awk`, `.out`, `_awk.out`;
- fonti R9101, R9102, R9103, R9104 (R9104 bloccata, 403).
