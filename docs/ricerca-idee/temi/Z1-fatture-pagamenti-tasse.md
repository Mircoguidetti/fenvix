# Z1 - Software americani da milioni in fatture, pagamenti, tasse, buste paga: l'angolo italiano (giro 15)

Ricercatore: prefisso Z1. Data: 14/12/2026. Revisione gstack e revisore esterno: NON fatti da me (li fa la sessione
principale).

**Cosa vendiamo e a chi (una riga, regola di CLAUDE.md):** software (costruito da Claude) per la finanza d'azienda
italiana che trova soldi dovuti e non incassati (interessi di mora, esoneri contributivi non usati) e li fa recuperare,
pagato a percentuale del recuperato verificato. Ogni numero fuori da questa riga non si conta.

## Pagine

- **Lette per intero (32):** Z1001, Z1002, Z1003, Z1004, Z1005, Z1007, Z1008, Z1009, Z1010, Z1012, Z1013, Z1014,
  Z1015, Z1016, Z1017, Z1021, Z1022, Z1023, Z1024, Z1025, Z1026, Z1028, Z1030, Z1031, Z1038, Z1040, Z1042, Z1045,
  Z1046, Z1050, Z1051, Z1052.
  Per le pagine HTML con menu lunghi ho letto il testo togliendo le righe brevi (voci di menu), come Q1, P2, N3.
- **Lette in parte (8):** Z1035 (art. 4 D.Lgs. 231/2002: letto il testo dell'articolo e le prime massime), Z1036
  (studio legale: lette le parti su interessi, diffida, PCC), Z1039 (scheda PNRR della Camera: lette le righe 1-350, la
  parte sui tempi di pagamento), Z1041 (Avalara Italia: letta la parte prodotto), Z1043 (TeamSystem 2024: letto il
  comunicato fino ai numeri chiave), Z1048 (albo certificatori R&S: letti i requisiti), Z1053 (ViDA 2030: letta la
  parte su obbligo e date), Z1047 (FF News Pleo: solo il titolo, il resto non c'è).
- **Bloccate o vuote (13):** Z1006 (pagina YC di Respaid = stessa di AgentCollect, non contata), Z1011 (403), Z1019
  (404), Z1020 (403), Z1027 (403), Z1029 (403), Z1032 (403), Z1033 (403), Z1034 (403), Z1037 (403), Z1044 (404),
  Z1049 (403). Z1018 scaricata e non letta.
- **Ricerche WebSearch usate:** 25 su 40.
- **Calcoli:** `calcoli/Z1_calcoli.py` e `calcoli/Z1_calcoli.awk` (uscite `Z1_calcoli.py.out` e `Z1_calcoli.awk.out`:
  stessi numeri, controllato con `diff`).
- Non rifatto (già nel registro): recupero somme pagate in più ai fornitori dalle fatture SdI (P2, Q1).

## Tabella di tutte le coppie guardate (primo filtro = la difesa)

| # | Prodotto americano (ricavi provati) | Angolo italiano/UE | Primo filtro | Motivo in una riga (fonte) |
|---|---|---|---|---|
| 1 | Ramp: oltre 2 mld $ annualizzati, 85.000 clienti [Z1002]; Brex | carte aziendali + note spese per PMI italiane | **scartata (blocco)** | il ricavo vero viene dalle commissioni delle carte (Pleo ~70% da interchange [Z1046]): serve un emittente con licenza; Pleo, Spendesk, Payhawk, Moss già in Europa e Ramp/Brex stanno arrivando [Z1046] |
| 2 | BILL: 1,46 mld $ FY25, 493.800 aziende [Z1003] | pagamenti fornitori e incassi sopra lo SdI | **scartata** | 70,3% dei ricavi BILL sono commissioni sui pagamenti [Z1003, calcolo (4)] = servizio di pagamento con licenza; la parte software in Italia c'è già: Fatture in Cloud fa SdI, conservazione, pagamenti TS Pay, riconciliazione da 48 a 612 €/anno [Z1042]; TeamSystem 2,5 M clienti, 1 mld € [Z1043] |
| 3 | Avalara (ricavi non verificati in questo giro), Stripe Tax | IVA, SdI, ViDA 2030 | **scartata** | Avalara vende già fatturazione elettronica italiana con "accreditamento presso le autorità fiscali locali" e un cliente cita l'Italia [Z1041] |
| 4 | (difesa usata da molti) conservazione sostitutiva | farsi "conservatore" | **blocco per noi** | per la PA servono ISO 27001, ISO 9001/20000, UNI 37001, ETSI EN 319 401, polizza 1 M€, due responsabili, qualificazione cloud [Z1045]; per i privati non serve nessun accreditamento [Z1040]: non difende niente |
| 5 | Peppol access point (ViDA 2030) | diventare punto di accesso Peppol per le fatture intra-UE dal 1/7/2030 [Z1053] | **scartata come difesa** | costa a chiunque circa 4.400 € il primo anno e 3.350 €/anno dopo [Z1051, calcolo (3)]; procedura AgID solo documentale e test [Z1052]: non ferma nessuno |
| 6 | Pilot (contabilità in outsourcing; ricavi non verificati) | tenuta contabilità e dichiarazioni | **scartata (blocco + già servito)** | trasmissioni e deleghe fiscali riservate a commercialisti/CAF (verificato in Q1); software già di massa (TeamSystem [Z1043]) |
| 7 | Gusto: oltre 1 mld $ di ricavi veri in 12 mesi [Z1028]; Rippling 1 mld $ ARR [Z1028] | "Gusto italiano": buste paga in servizio per PMI | **blocco per noi** | gli adempimenti di lavoro per conto terzi sono riservati ai consulenti del lavoro (L. 12/1979); i CED possono solo calcolo e stampa; reato art. 348 c.p., reclusione 6 mesi-3 anni e multa 10-50 mila € [Z1030, Z1031] |
| 7b | Gusto/Rippling (come sopra) | software per i **consulenti del lavoro** che trova gli esoneri contributivi spettanti e non usati e prepara il recupero | **passa, debole** | la riserva L. 12/1979 tiene fuori chi vende il servizio alle aziende [Z1030]; i dati (UniEmens, cassetto previdenziale) si toccano solo con delega [Z1050]. Rischio: TeamSystem/Zucchetti hanno già i dati paghe |
| 8 | Deel: 1 mld $ di run rate (dichiarato, riportato da TechCrunch) [Z1028] | EOR in Italia | **non guardata a fondo** | la licenza di agenzia per il lavoro non è stata verificata in questo giro |
| 9 | AgentCollect/Respaid (YC; "Dell, Microsoft, FedEx", 458 clienti dichiarati) [Z1005]; Stuut (93 M$ raccolti, oltre 150 clienti) [Z1026]; Fazeshift (22 M$, ricavi 12x in un anno) [Z1004] | agenti AI che sollecitano e recuperano i crediti B2B delle PMI italiane | **scartata come prodotto generico** | i solleciti sono codice (Agicap già lo vende in italiano, via e-mail o PEC [Z1021]); il recupero per conto terzi chiede la licenza del Questore (art. 115 TULPS) [Z1007, Z1008] che ha già chiunque nel settore; Intrum Italia vende già "paghi solo una percentuale del recuperato" con agenti AI, punta a 200.000 PMI [Z1022] |
| 9b | (stessa famiglia di 9) | **interessi di mora e 40 € a fattura** sulle fatture alla PA pagate in ritardo, calcolati da SdI + Piattaforma Crediti Commerciali | **passa, debole** | soldi dovuti per legge senza messa in mora (Cass. ord. 28857/2026 [Z1015, Z1016]; art. 4 D.Lgs. 231/2002 [Z1035]); chi li incassa oggi sono banche con licenza (BFF, Banca Sistema: 40,9 M€ di mora da un solo Comune nel 2025 [Z1024, Z1025]); per il fornitore che non cede i crediti, nessun prodotto trovato. Difesa: licenza art. 115 TULPS se scriviamo noi al debitore [Z1007], dati di comportamento degli enti |
| 10 | (studi R&S americani a percentuale; ricavi non verificati) | crediti d'imposta R&S italiani | **blocco per noi** | la certificazione la fa solo chi è nell'albo MIMIT: laurea e almeno 15 progetti negli ultimi 3 anni [Z1048] |

## Scheda 9b - Interessi di mora sulle fatture alla PA (passa il primo filtro, debole)

**(1) La difesa.** Per copiare il software bastano dati che ogni fornitore ha già: le sue fatture (SdI) e i pagamenti
sulla Piattaforma Crediti Commerciali, dove "è possibile chiedere la certificazione del credito" [Z1036, Z1017]. Quindi
**il codice da solo non difende**. Due cose sono in più:
- *Regola:* se siamo noi a chiedere i soldi all'ente per conto del fornitore, è "recupero stragiudiziale dei crediti per
  conto di terzi": serve la licenza del Questore (art. 115 TULPS), una cauzione (art. 116), una sede in Italia con locali
  a norma, un registro degli affari tenuto 5 anni e il tariffario esposto [Z1007, Z1008]. Vale in tutta Italia
  [Z1008]. **Costo e tempo per noi: non trovati** (importo della cauzione e durata dell'istruttoria non sono nelle schede
  lette). È un ostacolo basso: lo hanno già le agenzie di recupero e gli avvocati non ne hanno bisogno.
  Se invece è il fornitore a mandare la diffida (noi solo software), la licenza non serve [deduzione], ma la difesa sparisce.
- *Dati:* quale ente paga in ritardo, quanto, con quali scuse (sospensioni in PCC, fatture rifiutate, verifiche di
  conformità tirate in lungo [Z1017, Z1036]). Cresce con i clienti; all'inizio non c'è [deduzione].
- *Rovescio:* le banche (BFF, Banca Sistema) comprano i crediti e incassano anche la mora con una licenza bancaria
  [Z1024]: quella parte del mercato ci è chiusa.

**(2) Ricavi del modello americano.** Non c'è un prodotto americano identico. Il parente più vicino sono gli agenti AI
di incasso: Stuut 93 M$ raccolti, oltre 150 clienti, "più di 3 mld $ passati dalla piattaforma" (dati dell'azienda)
[Z1026]; Fazeshift 22 M$ raccolti, ricavi 12x in un anno (dichiarato, senza cifra) [Z1004]; AgentCollect/Respaid 458
clienti dichiarati [Z1005]. **ARR non dichiarati: "da milioni" non provato per questa famiglia.** I ricavi provati di
area sono quelli di BILL (1,46 mld $ [Z1003]). Il valore della mora in Italia invece è provato dai conti di Banca
Sistema: 40,9 M€ lordi di interessi di mora incassati da un Comune in un anno [Z1024, Z1025].

**(3) Angolo servito male.**
- La mora sulla PA è automatica dal giorno dopo la scadenza, senza diffida (Cass. ord. 28857/2026) [Z1015, Z1016], al
  10,40% dal 1/7/2026 [Z1010], più 40 € a fattura [Z1014].
- La PA ha pagato nei termini l'81,5% dell'importo 2024, su 207,2 mld € di fatture [Z1038]: il resto, **38,3 mld €,
  è stato pagato oltre il termine** [calcolo (1)]. Nel 2025 la media pesata è 16,1 giorni *prima* della scadenza
  [Z1039]: la media nasconde la coda in ritardo.
- Le imprese rinunciano: nel sondaggio ANCE il 18% ha ricevuto richieste di rinunciare agli interessi di mora, il 62%
  richieste di ritardare le fatture [Z1017].
- Chi copre oggi: le banche di factoring per i crediti ceduti [Z1023, Z1024]; studi legali caso per caso [Z1036];
  Fatture in Cloud, Agicap, Intrum fanno solleciti o recupero del capitale [Z1042, Z1021, Z1022], **non ho trovato**
  nessuno che calcoli e chieda la mora fattura per fattura per il fornitore che tiene i suoi crediti (cercato, non
  trovato: non vuol dire che non esista).

**(4) Disponibilità a pagare.** Provata solo in modo indiretto: Intrum vende il recupero alle PMI "pagando solo una
percentuale del recuperato" [Z1022]; le banche comprano i crediti PA proprio per la mora [Z1024]. Prezzo pubblico di un
servizio uguale: **non trovato**.

**(5) Perché noi, non il prezzo.** Il fornitore non cede il credito (tiene il margine) e non deve fare causa: riceve un
conto della mora già calcolato fattura per fattura dai suoi dati SdI/PCC, con le prove (date di ricezione, scadenze,
sospensioni) [deduzione]. Il prodotto lavora su tutto lo storico non prescritto, non solo sulle fatture aperte.

**(6) Modello di prezzo.** Regge bene: pilot a prezzo fisso = analisi dello storico; poi percentuale della mora e dei
40 € **effettivamente incassati** (si misura sull'estratto conto). Ma i soldi per cliente sono piccoli: un fornitore
con 2 M€/anno fatturati alla PA, 18,5% in ritardo di 45 giorni (ipotesi), matura circa 6.200 €/anno; al 25% a noi
circa **1.560 €/anno** [calcolo (2)]. Sul totale nazionale, la mora maturata sarebbe 164-655 M€/anno se il ritardo
medio di quelle fatture fosse 15-60 giorni, più circa 225 M€ di forfait (ipotesi non verificate) [calcolo (1)].
Rischio forte: chiedere la mora al proprio cliente pubblico può costare il contratto successivo (lo dice il sondaggio
ANCE [Z1017]) [deduzione].

**Esito: passa il primo filtro solo con la licenza TULPS e i dati, debole.** Soldi veri nel totale, pochi per cliente,
difesa bassa.

## Scheda 7b - Esoneri contributivi non usati, per i consulenti del lavoro (passa il primo filtro, debole)

**(1) La difesa.** Gli adempimenti di lavoro per conto delle aziende sono riservati ai consulenti del lavoro (e a
avvocati e commercialisti con comunicazione all'Ispettorato); i CED possono solo calcolare e stampare; la tenuta del
LUL e l'invio dei flussi contributivi sono riservati [Z1030, Z1031]. Quindi un "Gusto italiano" che fa le paghe in
servizio è vietato a chiunque non sia abilitato (anche a noi: blocco). Un **software venduto ai consulenti** non è
vietato [deduzione dalla nota INL, che vieta il servizio, non lo strumento]. La difesa vera sono i dati: i flussi
UniEmens e il cassetto previdenziale si toccano solo con delega, e il recupero passa da variazioni dei flussi mese per
mese [Z1050]. Chi può copiarci in poche settimane: TeamSystem e Zucchetti, che hanno già i dati paghe dei clienti
[deduzione]. **Costo e tempo per noi: zero accreditamenti, ma serve un consulente del lavoro come cliente o socio.**

**(2) Ricavi del modello americano.** Gusto oltre 1 mld $ di ricavi veri negli ultimi 12 mesi, in utile da anni [Z1028];
Rippling 1 mld $ ARR (dichiarato) [Z1028]. Un prodotto americano specifico per "crediti contributivi non usati" non
l'ho verificato in questo giro.

**(3) Angolo servito male.** Due consulenti del lavoro di Milano scrivono che capita spesso di accorgersi tardi che un
esonero spettava e non è stato applicato, e che il recupero è "non proprio una passeggiata": verifica a ritroso dei
requisiti, richiesta di variazione dei flussi, modifica dei flussi di ogni lavoratore per ogni mese, attesa, istanza di
compensazione [Z1050]. Chiedono all'INPS un avviso automatico che oggi non c'è [Z1050]. Se TeamSystem/Zucchetti lo
facciano già: **non verificato**.

**(4) Disponibilità a pagare.** **Non trovata con fonte** (nessun prezzo pubblico di un servizio di recupero esoneri).

**(5) Perché noi.** Un controllo su tutti i dipendenti di tutti i clienti dello studio, contro le regole degli esoneri
anno per anno, con il file di variazione già pronto: il consulente fattura il recupero al cliente [deduzione].

**(6) Modello di prezzo.** Regge: si misura il credito INPS riconosciuto dopo le variazioni. Percentuale divisa con lo
studio [deduzione]. Quanto vale per studio: **non calcolato**, manca un dato pubblico su quanti esoneri restano non usati.

**Esito: passa il primo filtro, debole**, finché non si trova (a) un dato su quanto resta non usato e (b) se i grandi
gestionali paghe lo fanno già.

## Cosa non ho potuto verificare

- Costo della cauzione e tempi della licenza art. 115 TULPS (le schede di Polizia ed Emilia-Romagna non li dicono).
- ARR o ricavi in cifra di Stuut, Fazeshift, AgentCollect, Tabs (pagina Tabs bloccata Z1027): "da milioni" non provato.
- Ricavi di Avalara, Pilot, Brex; il dato Deel 1 mld $ viene da TechCrunch, il comunicato originale era bloccato (Z1029).
- Quanti fornitori della PA chiedono davvero la mora e quanta ne incassano; ritardo medio delle sole fatture in
  ritardo; quota in numero delle fatture in ritardo (usata come ipotesi nel calcolo).
- Dati BFF Bank sulla mora (pagine bloccate Z1032-Z1034).
- Se TeamSystem, Zucchetti, Danea, Aruba, InfoCert offrono già il calcolo della mora o il controllo degli esoneri non
  usati (cercato su Fatture in Cloud: il prezzo e le funzioni [Z1042] non lo citano; gli altri non cercati).
- Se l'Agenzia delle Entrate conserva gratis le fatture per tutti (ricordo di altri giri, non riletto qui).
- Se un cliente pagherebbe (nessun contatto, come da istruzioni).
