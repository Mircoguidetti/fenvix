# Z6 - Referti delle strutture sanitarie private nel FSE 2.0 (coppia 2 di Z3, rivalutata col filtro del giro 16)

Ricercatore Z6, 14/12/2026. Istruzioni seguite: `istruzioni-giro16.md`, `istruzioni-ricercatori.md` (tranne "Cosa
consegnare"), `istruzioni-giro15.md` punti 2-6. Scheda di partenza: `temi/Z3-verticali-sistemi-locali.md` (coppia 2). Non
rifaccio il lavoro di Z3: qui ci sono solo fatti nuovi, e cito Z3 quando servono i suoi.

**Cosa vendiamo e a chi (una riga, vale per tutti i numeri sotto):** uno strato software che prende i referti che il
software già in uso produce (laboratorio, radiologia, poliambulatorio) e li porta nel FSE 2.0 nel formato richiesto (PDF
con CDA2 dentro, validato dal Gateway, firmato, pubblicato tramite la Regione), venduto alla **struttura sanitaria
privata** (accreditata o solo autorizzata). Fuori dal conto: ospedali pubblici, medici di famiglia, studi di un solo
professionista, chi vende gestionali completi a chi vuole cambiare gestionale.

## Pagine

- **Ricerche WebSearch usate:** 24 su 30.
- **Lette per intero (34):** Z6004, Z6006, Z6007, Z6008, Z6010, Z6011, Z6012, Z6013, Z6014, Z6015, Z6017, Z6018,
  Z6024, Z6026, Z6028, Z6030, Z6038, Z6039, Z6041, Z6045, Z6046, Z6047, Z6050, Z6056, Z6059, Z6060, Z6062, Z6064,
  Z6067, Z6068, Z6069, Z6070, Z6071, Z6072.
  Nota di metodo (come Z3): per le pagine HTML ho letto il testo saltando le righe corte (menu, pulsanti) con
  `awk 'length>N'`, N tra 20 e 70; i PDF e i file di GitHub li ho letti riga per riga.
- **Lette in parte (14):** Z6016 (specifiche Gateway, 4.745 righe: lette le righe 1-330, cioè indice, registro delle
  modifiche e contesto), Z6032 (D.A. Sicilia 418/2026: lette intestazione e righe 140-714; il preambolo "Visto..." solo
  scorso), Z6037 (Contrary su Abridge: lette le righe lunghe su concorrenza e clienti; i numeri sono tolti dalla pagina),
  Z6049, Z6051 (prima metà), Z6057 (rapporto del Ministero, cercate solo le righe sul FSE), Z6058 (righe sul FSE),
  Z6065, Z6066 (prime 50 righe lunghe), Z6073 (parti su prezzi e FSE), Z6075 (OASI 2025: tabella 4.6 e testo intorno),
  Z6077 (prima metà), Z6021 (DGR Lombardia: solo le righe sul FSE, non pertinente).
- **Revisione:** questo file NON è ancora passato da gstack `review` né dal revisore esterno: da questa sessione
  (sotto-agente) non posso lanciare un'altra istanza di Claude. Va fatto dalla sessione principale prima di usarlo.
- **Scaricate e non pertinenti (3):** Z6020 e Z6023 (Regione Lazio: "FSE" lì è il Fondo Sociale Europeo), Z6022
  (Piemonte, Fondo Sociale Europeo).
- **Bloccate o vuote (14):** Z6001 e Z6003 (GitHub web e API: "GitHub access to this repository is not enabled for this
  session"), Z6002 (404, nome repository sbagliato), Z6009 (404), Z6025, Z6052, Z6053, Z6054 (server Regione Piemonte:
  connessione chiusa), Z6033 e Z6036 (404), Z6040, Z6042, Z6043 (403), Z6074 (Top Aziende: i numeri di Dedalus sono
  caricati con JavaScript, la pagina scaricata non li contiene).
- **Scaricate e non lette (11):** Z6005 (versione v3 superata dalla v6 = Z6004), Z6019 (copia identica di Z6011 dal ramo
  `master`, controllata con `diff`: nessuna differenza), Z6029 (stesso articolo di Z6028), Z6034 (D.A. Sicilia 967/2026:
  letta solo l'intestazione; il suo allegato è Z3072, già letto da Z3), Z6035, Z6044 (= Z6038), Z6048, Z6055, Z6061,
  Z6063 (= Z6062), Z6076.

**Il fatto nuovo più importante:** il repository GitHub del Ministero non si apre dal sito, ma i file grezzi sì
(`raw.githubusercontent.com`). Così ho letto la **lista ufficiale dei software convalidati** al Gateway [Z6011], che Z3 non
aveva potuto vedere (Z3022 bloccata).

---

## 1. Il mercato paga?

**Sì, con prove; ma i ricavi USA provati sono solo quelli di Abridge.**

Lato USA:
- Abridge: "hit $100M in ARR in May 2025, up from $60M at the end of 2024 ... contracted ARR reaching $117M in Q1 2025";
  prezzo "approximately $2,500 per clinician per year"; Kaiser 24.600 medici, Mayo oltre 2.000; "more than 90 publicly
  disclosed customers"; serie E da 300 M$ a 5,3 mld$ (giugno 2025) e "In April 2026, Abridge raised an additional $316M
  Series E extension" [Z6038]. Sono **stime di terzi (Sacra)**, non bilanci.
- La difesa di Abridge è l'integrazione con il sistema che conta: "giving Epic both an equity stake and ongoing revenue
  share" [Z6038]. Ma il rischio è che il sistema lo rifaccia: Epic ha lanciato "native ambient documentation features
  embedded in its EHR" [Z6037].
- Redox (il "tubo" senza AI): **ricavi non trovati**. Fatti letti: "Application developers pay for the number of
  integrations they have with a health system"; "more than 450 healthcare providers and hundreds of application
  developers" (round da 33 M$) [Z6064]; con Kno2 (ottobre 2025) "connect nearly 160,000 provider organizations" [Z6062].
- Health Gorilla: "200% increase in Committed Annual Recurring Revenue" nel 2021, 80 M$ raccolti in totale [Z6041].
  Valore assoluto non dichiarato.

Lato Italia (chi paga già per questo lavoro):
- **281 fornitori** e **469 applicativi** hanno superato la fase 1 di convalida al Gateway; 100 applicativi per il
  referto di laboratorio (LAB), 130 per la radiologia (RAD), 251 per la specialistica (RSA) [Z6011; calcolo
  `Z6-accreditati`, rifatto in awk]. Nessuna azienda lo fa gratis per anni: è un segnale forte che i clienti pagano per
  averlo [deduzione].
- Sicilia, budget SSN della specialistica da privato: 323.906.600 € l'anno per le "Prestazioni ambulatoriali"; per
  ogni struttura "il 50% in applicazione dei parametri specifici di branca di cui all'allegato B" [Z6032]; nell'allegato
  B c'è il parametro "N. referti trasmessi a FSE rispetto alle prestazioni erogate > 30%" con peso 0,13 per i
  laboratori e 0,09 per altre branche [Z3072, allegato al D.A. 967/2026 che modifica il D.A. 418]. Circa **157,7 M€
  l'anno** sono assegnati con questo punteggio [calcolo `Z6-mercato`, approssimato: tolgo PMA e fondi]. Quanta parte
  dipende dal FSE **non si può calcolare** senza i dati delle strutture (gli altri parametri sono ore, metri quadri,
  numero di punti di accesso).
- Contributi regionali già visti da Z3: Lombardia 5 M€, Toscana 5,17 M€, 4.000-20.000 € netti a struttura [Z3071,
  Z3070]. Fatto nuovo, contrario: i soldi PNRR finiscono. "Tutti gli obiettivi devono essere completati entro il 31
  agosto 2026" [Z6051]. Dal 2027 la struttura paga di tasca sua [deduzione].
- Prezzo pubblico visto: BeebeeDoc fa pagare "based on the number of active accounts", senza durata minima [Z6073]; il
  prezzo esatto del piano con FSE non è nella pagina letta (Z3 riportava "da 45 €/mese" [Z3056]).

## 2. Il prodotto vero richiede mesi o anni?

**Mesi per entrare, e poi lavoro continuo per restare. La prova sono le date.**

Cosa serve per un cliente vero:
- Fase 1 al Ministero per **ogni tipo di documento**: casi di test con dati Sogei, firma PAdES, chiamata al Gateway,
  pull request; "l'applicativo ripeterà l'intera Fase 1" quando si aggiunge un tipo di documento [Z6015, Z6013].
- Fase 2 a discrezione della Regione, con il suo piano di test; Fase 3 in produzione con "grace period" finché gli
  errori non scendono sotto la soglia: "Durante il grace period i documenti prodotti, anche se con esito positivo, non
  vengono conteggiati" [Z6013].
- Poi la Regione, una per una. Puglia: middleware regionale da 20/11/2025, cambio obbligatorio entro 31/12/2025,
  certificato SSL di una CA AgID con la partita IVA **di ogni struttura**, VPN, piani di test InnovaPuglia, nomina a
  responsabile del trattamento firmata dal legale rappresentante di ogni struttura [Z6004]. Lazio: repository proprio
  compatibile IHE XDS.b [Z6006]. Campania: certificati chiesti dalla software house alla Regione [Z6007].

**Quanto spesso cambia la regola (la manutenzione):**
- Specifiche REST del Gateway: **33 versioni** dalla 1.1 (20/05/2022) alla 2.27 (23/11/2026); **10 versioni nel 2026**,
  15 tra 2025 e 2026 [Z6016; calcolo `Z6-spec-cambi`, rifatto in awk]. Esempi: 2.17 (03/12/2025) cambia il codice di
  risposta in 202 su sei servizi; 2.26 (30/10/2026) introduce "le validazioni FHIR sincrone" [Z6016].
- Checklist di accreditamento: **10 versioni in 21 mesi**, una ogni **2,4 mesi** (12/06/2024 - 19/03/2026), con test
  obbligatori nuovi "in ottemperanza a quanto espresso dal Decreto" [Z6015; calcolo].
- **6 tipi di documento nuovi nel 2026**: TPI, LETT_SCREEN, LETT_VACC, CCE (30/01/2026), TELEV, REL_CTC (19/03/2026)
  [Z6015]. L'Umbria annuncia in arrivo anatomia patologica, lettere di screening, portatori di impianto, cartelle di
  ricovero [Z6047].
- Il repository di accreditamento è stato sostituito: "a sostituzione del precedente it-fse-accreditamento, che è stato
  dismesso" [Z6015]; il catalogo dei dizionari "è in fase di riorganizzazione" [Z6018].
- Chi è dentro deve rifare: **94 applicativi su 476** compaiono più volte nella lista, cioè sono stati riconvalidati per
  nuovi tipi o versioni [Z6011; calcolo `Z6-mercato`, rifatto in awk].

Prova contraria, da non nascondere: la fase 1 l'hanno superata anche ditte individuali ("Cavallaro Giuseppe", AUTOFSE,
RSA, 11/07/2025; "ing_simone_scavizzi", LAB; "VitalSoftware di Vitale Salvatore", LAB) [Z6011]. Quindi **entrare non
richiede anni**: la difesa non è l'accreditamento in sé, è tenerlo vivo (ogni 2-3 mesi) su più tipi di documento e più
Regioni [deduzione].

## 3. Il cliente non se lo fa in casa?

**Sì, non se lo fa in casa.** Una struttura privata non diventa software house accreditata e non segue 33 versioni di
specifiche [deduzione dai dati sopra]. La struttura è "titolare autonomo" e risponde della "mancata, intempestiva o
inesatta alimentazione" [Z6028, Z6004]. Il "fai da te" vero non è la clinica: è **il suo fornitore di software attuale**
che si accredita (87 fornitori l'hanno fatto per il LAB [Z6011]). È questo il concorrente da battere, non il cliente.

Altro fatto che riduce il lavoro (e quindi la difesa): la Puglia dà alle strutture private un repository regionale
"senza ulteriori oneri in carico alle strutture private" [Z6008]. Resta però l'obbligo di validazione dal software
produttore [Z6004].

## 4. C'è un angolo servito male?

**Sì, ma è più affollato di quanto pensava Z3, e la sua dimensione non è provata.**

Chi resta scoperto, con numeri:
- Calabria, aprile 2026: privati accreditati integrati al FSE "al 55% tra le prime regioni in tutta Italia" [Z6059].
  Con 255 ambulatori e laboratori privati accreditati in Calabria, circa **115 non integrati** [Z6075; calcolo
  `Z6-mercato`]. Se la Calabria è "tra le prime", nelle altre Regioni la quota scoperta è più alta [deduzione, numero
  del venditore regionale].
- Lazio+Campania+Puglia+Sicilia: circa **3.368** ambulatori e laboratori privati accreditati (2023) [Z6075; calcolo];
  Italia circa 5.445. Le strutture **solo autorizzate** non sono contate (numero non trovato); Gimbe stima 7,2 mld€ di
  spesa delle famiglie verso il "privato puro, ovvero alle strutture non accreditate" [Z6077]. Dal 31/3/2026 l'obbligo
  vale anche per loro: "accreditate e non accreditate, comprese quelle operanti esclusivamente in regime di solvenza"
  [Z6028]. Attenzione: la FNOMCeO dice che il singolo libero professionista non ha obbligo diretto [Z3061]; l'articolo
  Z6028 dice di sì. Fonti in contraddizione: per le strutture vale; per il singolo professionista **non verificato**.
- Sanzione: "non introduce un regime sanzionatorio automatico ... bensì un sistema di monitoraggio progressivo ... con
  riflessi sull'accreditamento" [Z6028]. In Sicilia il FSE pesa sul budget [Z6032, Z3072].
- In Campania la Regione spinge i laboratori sotto 200.000 prestazioni ad aggregarsi, pena la sospensione
  dell'accreditamento [Z6056]: le reti nuove devono unire software diversi [deduzione].

### Mappa dei concorrenti nell'angolo "strato sopra il software che c'è già"

Dalla lista ufficiale [Z6011]: **43 applicativi** hanno nel nome FSE, connector, gateway, adapter, sender o enabler
(conteggio mio, imperfetto) [calcolo `Z6-accreditati`]. I più vicini al nostro angolo:

| Chi | Cosa fa davvero (fonte) | Tipi convalidati, dal | Clienti / soldi | Serve bene la struttura con software vecchio? |
|---|---|---|---|---|
| Connect Informatics, "Equipe FSE Gateway" / "ITA FSE Gateway" | "Collegamento al FSE2 Italia, per l'invio di documenti clinici ... strutture ... pubbliche, convenzionate e private" [Z6050] | LDO, RAD, RSA, 15/09/2023 [Z6011] | non dichiarati; prezzo non pubblico | in parte: **niente LAB** nella lista; se accetta referti non strutturati non verificato |
| Link.it, GovWay | gateway di sicurezza; le applicazioni "Generano documenti clinici conformi allo standard HL7 CDA2" da sole [Z6045, Z6046] | non è nella lista (non produce documenti) | aziende sanitarie, PMI innovativa, capitale 98.478 € [Z6045] | no: il CDA2 lo deve fare già il software della struttura |
| Datasoftware, "fseENABLER" | casa di software LIS (IntelliLab) e ortopedie [Z6069] | LAB, RAD, RSA, 02/09/2025 [Z6011] | non dichiarati | forse: un prodotto separato dal loro LIS; se funziona con LIS di altri **non verificato** |
| Labica, "fse2-connector" | software house su misura, "prodotti verticali già collaudati per sanità" [Z6068] | LAB 29/04/2024; LAB, RSA 21/10/2025 [Z6011] | non dichiarati | forse; pagina senza dettagli |
| LeanMe, "LeanFSE" | "Soluzioni digitali per poliambulatori, laboratori e centri medici: dal Fascicolo Sanitario Elettronico 2.0", con agenti AI ("Lean.Agent") [Z6070] | LAB, RAD, 27/01/2026 [Z6011] | un poliambulatorio citato (San Lazzaro) [Z6070] | **è il concorrente più simile al nostro modo** (piccolo, con AI). Prezzi non pubblici |
| Gestione Salute, "GSD FSE Link" | pagina non raggiungibile | LDO 19/11/2025 → LDO, LAB, RSA 12/03/2026 [Z6011] | non verificato | non verificato |
| MEDarchiver, "MEDLIS/MEDRADIOLOGY_FSE2.0" | piattaforma documentale clinica, Bolzano [Z6067] | LDO, RSA, VPS, LAB, RAD dal 2023 [Z6011] | non dichiarati | probabile, ma pagina senza dettagli FSE |
| SPE.IT, "FSE INI Adapter" | SaaS e cloud qualificato ACN [Z6071] | LAB, RAD, LDO, RSA, 21/09/2023 [Z6011] | non dichiarati | non verificato |
| Dedalus "caleido_fse20_connector", GPI "FSE_SENDER" | connettori dei grandi | LAB, RAD, RSA (2023; GPI 06/05/2026) [Z6011] | grandi gruppi (ricavi Dedalus non letti, Z6074 vuota) | servono i propri clienti; Dedalus 25 applicativi, GPI 25 [calcolo] |
| Gestionali completi: BeebeeDoc (Poppix), GipoNext/GipoLisFSE (Docplanner), AlfaDocs, Doctolib "Vettore" | "Write the report ... generate it, sign it ... send it to the FSE" dentro il gestionale [Z6072] | Poppix LAB, RAD, RSA 13/01/2026; Docplanner LAB 15/12/2025; AlfaDocs RAD, RSA; Doctolib RAD, RSA [Z6011] | BeebeeDoc 4,9 su Capterra [Z6073]; Docplanner "oltre 300mila dottori" [Z3058] | no per chi non vuole cambiare gestionale: chiedono di scrivere il referto dentro di loro |
| Fornitori LIS/RIS (TESI 13 app, ACS, Medinet, Fujifilm, AGFA, o3 ecc.) | aggiornano il proprio prodotto | 87 fornitori con LAB, 119 con RAD [Z6011] | — | sì per i loro clienti aggiornati; no per chi ha versioni vecchie o fornitori spariti (quanti sono: **non verificato**) |

Lettura [deduzione]: l'angolo "non cambiare software" esiste ed è già presidiato da una decina di piccoli. Nessuno di
quelli letti dice in pagina di trasformare un referto **non strutturato** (Word, PDF, testo) in CDA2 codificato; Link.it
dice esplicitamente il contrario [Z6045]. Per gli altri non l'ho verificato.

## Il modo diverso (non il prezzo)

- Leggere il referto che il software vecchio già stampa (PDF, Word, export di testo, stampa virtuale), estrarre con l'AI
  i campi e i codici richiesti dal CDA2 (es. esami di laboratorio), validarlo sul Gateway **prima** di farlo firmare, e
  gestire noi le versioni nuove (una checklist ogni 2,4 mesi [Z6015]) e le regole di ogni Regione. La struttura non
  cambia gestionale e non aspetta il suo fornitore [deduzione; il flusso tecnico è in Z6004 e Z6016].
- È lo schema Abridge applicato all'Italia: AI che produce il documento strutturato + integrazione con il sistema che
  conta (qui il Gateway e le Regioni, non Epic) [Z6038; deduzione].
- Rischio di copia: LeanMe fa già "FSE 2.0 + AI" per poliambulatori e laboratori [Z6070]. Il nostro vantaggio dovrebbe
  essere la copertura di tutti i tipi (LAB+RAD+RSA+RAP) e di più Regioni, e la misura (sotto). **Non provato.**

## Disponibilità a pagare

- Provata in modo indiretto: 281 fornitori accreditati [Z6011], contributi 4-20 k€ a struttura [Z3071], BeebeeDoc che
  vende il FSE dentro un abbonamento [Z6072, Z6073], budget siciliano legato al FSE [Z6032, Z3072].
- Non provata: che una struttura paghi **uno strato in più** invece di aspettare il suo fornitore o cambiare gestionale.
  Nessun prezzo pubblico dei connettori trovato. Lombardia ha impegnato solo il 23,5% del fondo [Z3071]: segnale
  contrario.

## Modello di prezzo (vincolo: pilot a prezzo fisso, poi percentuale del valore verificato)

- **Pilot a prezzo fisso:** una struttura, un tipo di documento (es. LAB), una Regione; prezzo dentro i 4-20 k€ che le
  Regioni già riconoscono per questo lavoro [Z3071].
- **Percentuale, cosa si misura:**
  - Sicilia: il budget SSN in più dovuto al parametro "referti trasmessi a FSE" del punteggio qualità (peso 0,13 LAB,
    0,09 altre branche) [Z3072, Z6032]. Si misura confrontando il budget assegnato dall'ASP con e senza quel parametro.
    È il caso più pulito. Formula euro-per-punto **da verificare** con i dati di una struttura.
  - Lazio/Puglia/Campania: remunerazione SSN non persa [Z3038]: è rischio evitato, difficile da trasformare in
    percentuale.
  - Strutture solo private: niente sanzione automatica [Z6028]; qui la percentuale non regge. Resterebbe un prezzo per
    documento pubblicato, che somiglia a un canone (da decidere con Mirko se è ammesso).

## Esito: **passa debole**

Motivo, in breve:
- Passa il punto 1 (ricavi USA di Abridge, stima di terzi; in Italia 281 fornitori e budget SSN legato al FSE).
- Passa il punto 2 e il punto 3 con prove forti sulla manutenzione: 33 versioni del Gateway, 10 nel 2026; una
  checklist nuova ogni 2,4 mesi; 6 tipi di documento nuovi nel 2026; 94 applicativi già riconvalidati.
- Il punto 4 è debole: l'angolo "strato sopra il software vecchio" ha già 43 applicativi con nome da connettore di 38 fornitori (calcolo Z6-accreditati), circa 10 i più vicini, tutti accreditati, uno
  con AI (LeanMe); la quota di strutture scoperte è provata solo per la Calabria (45%); i fondi PNRR finiscono nel 2026;
  la percentuale sul valore regge bene solo in Sicilia.
- Non è un motivo per chiudere: per farla diventare "forte" servono due prove (sotto, prime due righe).

## Cosa non ho potuto verificare

- **Quante strutture private sono ancora scoperte**, Regione per Regione (trovato solo il 55% della Calabria [Z6059],
  numero della Regione stessa). Il "10%" di Open resta senza fonte originale.
- Se i connettori concorrenti (Connect, fseENABLER, fse2-connector, LeanFSE, GSD FSE Link) accettano referti **non
  strutturati** dal software vecchio, e i loro prezzi e clienti: le pagine lette non lo dicono.
- La lista [Z6011] si ferma al 07/05/2026: dopo il passaggio al repository v2 [Z6015] non ho trovato la lista nuova.
  Gli accreditati dopo maggio 2026 **non li ho visti**.
- Ricavi di Redox e Health Gorilla in valore assoluto; ricavi di Dedalus Italia (Z6074 senza numeri).
- Gli ARR di Abridge sono stime Sacra, non bilanci.
- L'euro per punto nel budget siciliano: dipende dai dati di tutte le strutture della branca.
- Se l'obbligo vale per il singolo libero professionista (Z6028 e Z3061 si contraddicono).
- Numero di strutture sanitarie private solo autorizzate in Italia.
- Se uno strato AI che compone il CDA2 di un referto diventa dispositivo medico (MDR): non verificato.
- Nessuna prova diretta da clienti (vietato contattarli in questo giro).

## Calcoli

- `calcoli/Z6-accreditati.py` → `Z6-accreditati.out`; `calcoli/Z6-accreditati.awk` → `Z6-accreditati_awk.out`
  (580 righe, 469 applicativi, 281 fornitori uniti / 283 non uniti; LAB 100, RAD 130, RSA 251; ultima data 2026-05-07;
  43 nomi da connettore).
- `calcoli/Z6-spec-cambi.py` → `Z6-spec-cambi.out`; `calcoli/Z6-spec-cambi.awk` → `Z6-spec-cambi_awk.out` (33 versioni
  Gateway, 10 nel 2026; 10 versioni checklist; la riga 2.4 del registro ha data "21/02/2022", probabile refuso per 2023).
- `calcoli/Z6-mercato.py` → `Z6-mercato.out`; `calcoli/Z6-mercato.awk` → `Z6-mercato_awk.out` (5.445 privati
  accreditati in Italia, 3.368 in Lazio+Campania+Puglia+Sicilia, Calabria ~115 non integrati, Sicilia ~157,7 M€/anno a
  punteggio, 94 applicativi riconvalidati su 476).
