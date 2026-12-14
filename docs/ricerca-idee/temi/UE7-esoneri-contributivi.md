# UE7 - Esoneri contributivi non usati, software per consulenti del lavoro (giro 16)

Ricercatore: prefisso UE7. Data: 14/12/2026. Scheda di partenza: UE1, scheda 7b ("passa debole").
Revisione gstack e revisore esterno: NON fatti da me (li fa la sessione principale).

**Cosa vendiamo e a chi (una riga):** software, costruito da Claude, venduto ai **consulenti del lavoro e uffici
paghe**, che controlla ogni mese i flussi UniEmens di tutti i dipendenti dei loro clienti, trova gli esoneri
contributivi spettanti e non applicati (o applicati male) e prepara le righe di recupero/arretrato da inviare.
Si contano solo le agevolazioni **a favore del datore di lavoro**. Non si contano quelle a favore del lavoratore
(taglio IVS, bonus mamme) né la "super deduzione" fiscale.

## Pagine

- **Lette per intero (29):** UE7003, UE7004, UE7005, UE7006, UE7008, UE7009 (salto parziale delle tabelle di
  appendice A), UE7011, UE7012, UE7014, UE7016, UE7017, UE7018, UE7019, UE7021, UE7022, UE7023, UE7024, UE7025, UE7027, UE7030,
  UE7032, UE7033, UE7035, UE7038, UE7039, UE7042, UE7045, UE7046, UE7047.
  Come UE1/Q1: per le pagine HTML con menu lunghi (INPS, TeamSystem, giornali) ho letto il testo togliendo le righe
  brevi (voci di menu).
- **Lette in parte (7), dichiarato:** UE7020 (Rapporto annuale INPS XXV, 20.344 righe: letto per intero solo il
  capitolo 1.2.4-1.2.6 sulle agevolazioni, righe 2243-2910), UE7026 (Rapporto CdL 2024: parti 1.1, 2.2, 2.3, 3.1,
  tab. 17), UE7031 (brochure Centro Paghe: prime ~330 righe), UE7034 (guida incentivi SLI 2025: indice, premessa, nota
  metodologica), UE7040 (messaggio INPS 3344/2025: premessa e parti sugli arretrati), UE7044 (Equifax 4° trim. 2025:
  introduzione e tabella per segmento), UE7015 (audizione UPB DDL bilancio 2026: cercato "esoneri/contributi", non
  parla del tema, non usato).
- **Bloccate o inutili (10):** UE7001 (ADP, 403), UE7002 (Experian WOTC, 404), UE7007 (AOL MainStreet valutazione,
  404), UE7010 (ADP WOTC, 403), UE7013 (money.it, 403), UE7029 (brochure TeamSystem Studio HR, 403), UE7036 e UE7037
  (pmi.it, 403), UE7041 (il PDF OCPI rimanda alla home: sostituito da UE7046), UE7043 (01net ricavi TeamSystem, 403).
- Fonti del giro 15 riusate senza rileggerle: UE1028 (Gusto), UE1030 e UE1031 (riserva L. 12/1979), UE1050 (CdL Milano).
- Ricerche WebSearch usate: 26 su 30.
- Calcoli: `calcoli/UE7_calcoli.py` (uscita `UE7_calcoli.py.out`) e `calcoli/UE7_calcoli.awk` (uscita
  `UE7_calcoli.awk.out`): stessi risultati nei due modi.

## Il filtro nuovo, punto per punto

### 1. Il mercato paga? **Sì, provato negli USA; in Italia c'è chi vende, ma senza cifre di ricavo.**

USA (il modello da copiare):
- **MainStreet** (crediti d'imposta per piccole aziende, si collega al payroll): "keeping 20% of the money the
  government pays you. If you don't get anything, they don't get anything" [UE7006]. 3 M$ di ARR a settembre 2020
  [UE7006]; "In 2021, MainStreet's revenue crossed $15 million" [UE7008]; 64,7 M$ raccolti [UE7008]; scansiona "over 200"
  crediti, ogni cliente ne ha in media 16,6 spettanti [UE7006]. **Attenzione:** a maggio 2022 ha licenziato circa il 30%
  [UE7008]; la pagina sul calo di valutazione era bloccata (UE7007). Lezione: il modello a percentuale funziona, ma un
  solo credito (R&D) e un mercato che cambia possono far crollare i ricavi.
- **Neo.Tax** (credito R&D): Series A da 10 M$ nel 2022, ricavi "3x" nel 2021, era già in utile [UE7004]; oggi è
  integrato in ONESOURCE di Thomson Reuters, prezzo "flat annual fee"; dice che gli studi tradizionali chiedono
  "from $100k to $500k" per lo stesso lavoro [UE7005].
- **WOTC** (credito per chi assume persone svantaggiate, il cugino più vicino ai nostri esoneri): 1,6 milioni di
  certificazioni nell'anno fiscale 2024 [UE7009]; costo per lo Stato della sola proroga 9,1 mld $ in 10 anni (stima
  JCT citata da EY) [UE7009]. Experian Employer Services vende screening WOTC e altri crediti per assunzione ("you
  don't leave money on the table") [UE7011]. Equifax segmento "Employer Services": 402,5 M$ di ricavi 2025 [UE7044]
  (quanto di questo sia WOTC: **non verificato**, la pagina non lo divide).
- Gusto: oltre 1 mld $ di ricavi reali in 12 mesi [UE1028] (il prodotto "busta paga" generale, non i crediti).

Italia (chi vende già qualcosa di simile):
- **Efficienza Contributiva**: servizio umano di recupero contributi e "agevolazioni contributive non sfruttate",
  con UniEmens correttivi e istanze, pagato "come percentuale del risparmio effettivamente ottenuto"; se l'INPS non
  riconosce, non si paga [UE7025] (articolo promozionale; percentuale e ricavi **non pubblici**).
- **TeamSystem Studio HR AI** vende un modulo "Gestione incentivi" ai consulenti [UE7022] e scrive che il recupero
  contributivo è "una delle opportunità più concrete" per lo studio [UE7021].
- **AgeVola** (via Edotto, con la Fondazione Studi CdL): verifica degli incentivi prima dell'assunzione, "5 verifiche
  omaggio", quindi a pagamento; prezzo **non pubblico** [UE7023].
- **Jet HR** (il "Gusto italiano", paghe in servizio per PMI): 41,7 M€ raccolti, 700 clienti, ARR x6 nel 2024
  [UE7038, UE7039]. Prova che in Italia si investe nell'area paghe; non vende il recupero esoneri (non visto sulle pagine).

Esito punto 1: **passa**. Ricavi provati negli USA (MainStreet, Neo.Tax, WOTC). In Italia la disponibilità a pagare
c'è (un servizio a percentuale e un modulo a pagamento esistono), ma **nessuna cifra di ricavo italiana trovata**.

### 2. Il prodotto vero richiede mesi o anni? **Sì.**

Quello che serve a un cliente vero, con prove:
- **Molte misure, ognuna con regole diverse.** "Attualmente sono attive 20 agevolazioni contributive, di cui 14
  strutturali e 6 temporanee" [UE7046]; la guida nazionale SLI ne descrive 16 "incentivi" + 10 "altre agevolazioni"
  (maggio 2025) [UE7034]. Regole che si incrociano: non cumulabilità ("se un'impresa vuole assumere una giovane
  donna, deve scegliere") [UE7046], incremento occupazionale netto calcolato su 12 mesi prima e dopo [UE7046],
  licenziamenti nei 6 mesi precedenti [UE7046], DURC, CCNL, aiuti di Stato/de minimis [UE7034, UE7016], perdita
  dell'incentivo se la comunicazione obbligatoria è in ritardo [UE7034].
- **Codici UniEmens nuovi per ogni misura.** Solo per il Bonus giovani 2026: causali "EG26" ed "EGZS", codici DM
  "L645"-"L648", codici recupero "76"/"77" per il settore pubblico, codici agricoli "U8", "U9", "UA", "UB" [UE7035].
  Ogni misura nuova porta il suo gruppo di codici [UE7040: "L632", "4L" per l'incentivo aggregazioni].
- **Finestre strette per gli arretrati.** Gli arretrati da gennaio 2026 del Bonus giovani si recuperano
  "esclusivamente nei flussi Uniemens di competenza dei mesi di luglio 2026, agosto 2026 e settembre 2026"; chi ha
  cessato deve usare le "regolarizzazioni (Uniemens/vig)" [UE7035]. Stessa regola nel 2024 per la Decontribuzione Sud
  (arretrati di luglio solo nei flussi agosto-ottobre) [UE7032].
- **Dati che non stanno nella busta paga.** Requisiti come "privi di impiego regolarmente retribuito da almeno 24
  mesi" o la residenza in ZES [UE7018, UE7035] non sono nel flusso UniEmens: servono dati esterni o una dichiarazione
  del lavoratore [deduzione].
- **Il rischio opposto: le revoche.** L'INPS revoca e recupera esoneri già goduti, per esempio quando il codice
  ATECO risulta "finanziario" ("moltissime le aziende ... provvedimento ... di revoca dei benefici") [UE7047]. Un
  prodotto vero deve anche dire "questo esonero NON spetta" [deduzione].

Esito punto 2: **passa**. La versione base (leggere un file UniEmens e confrontarlo con 2-3 regole) si scrive in
giorni; quella che un consulente può usare senza rischio (20+ misure, cumuli, incremento netto, finestre, codici per
gestione privata/pubblica/agricola, prova contro le revoche) richiede mesi, e poi manutenzione continua [deduzione
dai punti sopra].

### 3. Il cliente non se lo fa in casa, anche perché mantenerlo è pesante? **Sì, con prova delle date.**

Quante volte cambia la regola (atti letti, gennaio 2024 - giugno 2026; elenco minimo, non completo):

| Data | Atto | Cosa cambia | Fonte |
|---|---|---|---|
| 18/01/2024 | DL 4/2024 art. 4-ter | nuovo esonero aggregazioni (operativo solo con msg del 06/11/2025) | UE7040 |
| 07/05/2024 | DL 60/2024 (Coesione) | Bonus giovani, donne, ZES, autoimpiego dal 01/09/2024 | UE7012, UE7032 |
| 14/06/2024 | msg INPS 2239 | esonero parità di genere | UE7032 |
| 25/06/2024 | Decisione UE C(2024)4512 | Decontribuzione Sud solo per contratti entro 30/06/2024 | UE7012, UE7032 |
| 2024 | L. 95/2024 | conversione del DL 60 (data non letta) | UE7032 |
| 17/07/2024 | circ. INPS 82 | istruzioni Decontribuzione Sud, finestre arretrati | UE7032, UE7020 |
| 13/08/2024 | msg INPS 2844 | riesame domande parità di genere | UE7032 |
| 30/12/2024 | L. 207/2024 (bilancio 2025) | nuova decontribuzione Sud 2025-2029 con importi diversi ogni anno; proroga bonus | UE7016, UE7012 |
| 2025 | decreto attuativo bonus giovani | adottato circa 10 mesi dopo il DL (UE7042 cita il 27 febbraio; la data "03/04/2025" viene solo dal titolo di un risultato di ricerca, pagina non letta) | UE7042 |
| 12/05/2025 | circ. INPS 90 | istruzioni contabili esoneri | UE7035 |
| 06/11/2025 | msg INPS 3344 | incentivo aggregazioni, codici e arretrati | UE7040 |
| 03/02/2026 | circ. INPS 10 | Bonus ZES | UE7017 |
| 30/04/2026 | DL 62/2026 | nuovi Bonus giovani, donne, ZES 2026 | UE7035, UE7020 |
| 14/05/2026 | circ. INPS 55, 56, 57 | istruzioni dei tre bonus 2026 | UE7018 |
| 11/06/2026 | msg INPS 1966, 1968, 1970 | domande e codici UniEmens dei tre bonus 2026 | UE7019, UE7035 |

Conto: **19 atti in 30 mesi, uno ogni 1,6 mesi** [calcolo (7), UE7_calcoli]. In più, le soglie cambiano anno per anno
dentro la stessa legge: decontribuzione Sud 25% e 145 €/mese nel 2025, 20% e 125 € nel 2026-27, 100 € nel 2028, 15%
e 75 € nel 2029 [UE7016].

Ritardi che creano arretrati (e quindi lavoro di recupero): i bonus del DL 60 del 07/05/2024 hanno avuto
l'autorizzazione UE "8 mesi dopo" e le domande solo nel 2025 [UE7042]; i bonus 2026 valgono per assunzioni dal
01/01/2026 ma le domande sono partite l'11/06/2026 [UE7019, UE7035]. L'INPS stessa scrive che l'Esonero giovani "ha
intercettato una frazione limitata del bacino potenziale", tra le cause "la complessità del quadro normativo e il
disallineamento temporale tra l'introduzione formale dell'incentivo e la pubblicazione delle indicazioni operative"
[UE7020].

Chi è il cliente e perché non lo fa in casa: 25.570 consulenti + 738 STP iscritti a fine 2023 [UE7026]; volume d'affari
medio nazionale 123.621 € (dato Enpacl 2024) [UE7027]. Uno studio di quella taglia non mantiene un motore di regole
con un aggiornamento ogni 1,6 mesi [deduzione]. L'80% delle PMI usa un consulente del lavoro (95% tra 10 e 49 addetti)
[UE7026], quindi passare dai consulenti copre quasi tutto il mercato.

Esito punto 3: **passa**. La manutenzione è la difesa, e le date la provano. Il rischio non è "il cliente se lo fa":
è che lo faccia il fornitore del gestionale paghe (punto 4).

### 4. C'è un angolo servito male, con un modo diverso che non sia il prezzo? **In parte.**

Prove che resta qualcosa di non usato:
- Tasso di utilizzo degli incentivi giovani: **60% nel 2024, 63% nel 2025** (OCPI, Università Cattolica), "valori
  piuttosto bassi che suggeriscono ostacoli burocratici"; 10 punti sotto le misure automatiche [UE7046]. **Limite:** la
  platea è approssimata con tutti i giovani assunti a tempo indeterminato, quindi il "non usato" è un tetto alto,
  non una misura [UE7046].
- Bonus donne: 7.874 assunzioni contro 35.700 previste dal governo, a due mesi dalla scadenza [UE7046].
- Le assunzioni agevolate sono passate da 25,7% (2023) a 8,2% (2025) del totale, soprattutto per la fine della
  Decontribuzione Sud [UE7020].
- Consulenti di Milano: capita di accorgersi tardi che un esonero spettava, e il recupero "non è una passeggiata"
  [UE1050]. TeamSystem: le imprese "rinunciano inconsapevolmente a benefici spettanti" [UE7021] (marketing).

Quanto vale [calcoli in UE7_calcoli]:
- Agevolazioni a favore dei datori: 22,7 mld € nel 2024, 20,9 mld € nel 2025 [UE7020]. Di queste, quelle "a
  requisiti" (giovani, donne, Sud, over 50, altri incentivi) sono **6,06 mld € nel 2024 e 3,83 mld € nel 2025**
  [calcolo (1)]; il resto sono riduzioni strutturali (apprendistato, prestazioni temporanee) che il software paghe
  applica già da solo [deduzione].
- Esonero giovani 2025: 1.700 M€ per 392 mila beneficiari = **4.337 € a beneficiario all'anno** [UE7020, calcolo (2)].
- Se il tasso di utilizzo è 63% e chi non usa valesse come chi usa (IPOTESI, tetto alto): **~1 mld €/anno non usati
  solo per i giovani** [calcolo (3)].
- Quanto si recupera davvero dopo è **sconosciuto**: molte rinunce sono decise prima di assumere (requisiti non
  provati, domanda non fatta) e le finestre degli arretrati sono di 3 mesi [UE7035]. Scenari (IPOTESI): se ne
  recuperassimo il 5%, 10% o 25%, con fee del 20% come MainStreet: **10, 20 o 50 M€/anno** di commissioni in tutto,
  cioè **379, 759 o 1.897 € l'anno per consulente iscritto** [calcolo (4)-(5)].

Mappa dei concorrenti nell'angolo:

| Chi | Cosa fa davvero (dalle pagine) | Momento | Prezzo | Clienti / soldi | Serve bene il nostro caso? |
|---|---|---|---|---|---|
| TeamSystem Studio HR AI, modulo Gestione incentivi | controlla "incentivi nazionali, regionali e provinciali" e bandi, prospetto per il cliente, ordina per risparmio, scheda e scadenze [UE7022, UE7024]; il magazine dice anche "monitorare l'applicazione delle agevolazioni" e "gestire ... recupero e compensazione" [UE7021] | soprattutto prima dell'assunzione; il controllo a posteriori è solo dichiarato nel marketing | non pubblico | ricavi gruppo non letti (pagina bloccata UE7043) | **in parte**: solo per chi usa TeamSystem; quanto sia profondo il controllo sui flussi già inviati **non verificato** (brochure bloccata UE7029) |
| AgeVola (Edotto + Fondazione Studi CdL) | trova gli incentivi per un'assunzione dati lavoratore e azienda; "aggiornato entro 72 ore dalla novità normativa" [UE7023] | prima dell'assunzione, un caso alla volta | 5 verifiche gratis, poi a pagamento (prezzo non pubblico) | non dichiarati | **no** per il recupero: non legge i flussi né trova il non usato su tutti i dipendenti |
| Assolombarda, portale agevolazioni | schede e quantificazione del vantaggio [UE7030] | prima | per associati | - | no |
| Efficienza Contributiva | analisi retroattiva delle denunce mensili, agevolazioni non sfruttate, UniEmens correttivi, istanze, pagamento a percentuale [UE7025] | dopo (5 anni di prescrizione per gli indebiti) | % del recuperato (non pubblica) | non dichiarati | **sì, ma come servizio umano** venduto all'azienda, scavalcando il consulente; non scala, non è software per lo studio |
| Centro Paghe | software paghe; 500.000 cedolini, 100.000 aziende, 2.000 studi [UE7031] | - | - | vedi sopra | modulo di recupero esoneri **non visto** nella brochure letta in parte |
| Zucchetti, Inaz, Sistemi (JOB/Paghe), Wolters Kluwer | software paghe [UE7033] | - | - | - | **non verificato**: cercato (2 ricerche), nessuna pagina su un controllo degli esoneri non usati |
| Jet HR | paghe in servizio per PMI, 700 clienti, 41,7 M€ raccolti [UE7038, UE7039] | - | - | - | non lo fa (non visto); potrebbe diventarne cliente o concorrente |

Il modo diverso (non il prezzo):
1. **Indipendente dal gestionale.** Legge il file UniEmens (formato standard INPS, uguale per tutti i software paghe)
   e il cassetto previdenziale, quindi serve gli studi su Zucchetti, Centro Paghe, Sistemi, ecc. TeamSystem lo fa
   solo dentro TeamSystem [deduzione da UE7022, UE7033].
2. **A posteriori e su tutti i dipendenti, ogni mese**, non "una verifica per assunzione" come AgeVola [UE7023]: trova
   l'esonero dimenticato entro la finestra degli arretrati di 3 mesi [UE7035], prima che si perda.
3. **Anche in difesa:** segnala gli esoneri applicati che rischiano la revoca (ATECO finanziario, incremento netto
   non rispettato) [UE7047, UE7046]. Per lo studio vale quanto il recupero: evita contenziosi con il cliente.
4. **Lo studio resta al centro** (a differenza di Efficienza Contributiva [UE7025]): il consulente fattura il recupero
   al suo cliente e invia lui i flussi, come vuole la L. 12/1979 [UE1030, UE1031].

Esito punto 4: **passa in parte**. L'angolo "recupero a posteriori, per studi non TeamSystem, a percentuale" non ha
un software dedicato visibile. Ma TeamSystem dichiara qualcosa di simile, e per gli altri gestionali non ho prove
né in un senso né nell'altro.

## Vincoli di legge

- La tenuta del LUL e l'invio dei flussi per conto delle aziende sono riservati ai consulenti del lavoro (e
  avvocati/commercialisti), i CED possono solo calcolare e stampare; reato art. 348 c.p. [UE1030, UE1031]. Un software
  venduto al consulente non è vietato [deduzione già in UE1]. Quindi: **noi non inviamo nulla e non firmiamo nulla**;
  prepariamo le righe, lo studio le controlla e le invia.
- Il consulente ha già la delega sul cassetto previdenziale dei clienti [UE1050, deduzione]; noi lavoriamo con i
  file che lo studio ci dà (UniEmens esportato), senza delega INPS diretta [deduzione].
- Le domande dei bonus 2026 si fanno con SPID/CIE/CNS sul "Portale delle Agevolazioni" [UE7035]: se manca la domanda,
  il nostro software può solo avvisare, non rimediare [deduzione].

## Disponibilità a pagare

- Provata negli USA: 20% del recuperato (MainStreet [UE7006]); canone fisso (Neo.Tax [UE7005]); 100-500 mila $ per
  gli studi tradizionali (dichiarato da Neo.Tax [UE7005]).
- In Italia: esiste un servizio a percentuale del recuperato [UE7025] e un modulo a pagamento [UE7022]; **nessun prezzo
  pubblico trovato**. Se un consulente pagherebbe: **non verificato** (nessun contatto, come da istruzioni).
- Per l'azienda il valore è alto per singolo caso: un giovane assunto vale fino a 12.000 € in 24 mesi (500 €/mese),
  15.600 € in ZES; una donna fino a 15.600 €, 19.200 € in ZES [UE7018, UE7035, calcolo (6)]. Sei mesi di arretrati per
  un giovane valgono 3.000 € [calcolo (6)].

## Modello di prezzo (vincolo: pilot a prezzo fisso, poi percentuale del valore verificato)

- **Pilot a prezzo fisso** con uno studio: analisi degli ultimi mesi di flussi UniEmens di tutti i suoi clienti,
  elenco dei casi trovati (spettanti non usati + a rischio revoca).
- **Poi percentuale** di quanto l'INPS riconosce davvero. **Cosa si misura:** gli importi conguagliati con i codici
  "arretrati" e "conguaglio" della misura (es. L646/L648 per il Bonus giovani 2026) che compaiono nel DM2013
  virtuale ricostruito dall'INPS e nel cassetto [UE7035], solo per i lavoratori che il software ha segnalato. È un
  numero scritto dall'INPS, quindi verificabile [deduzione].
- La percentuale va divisa con lo studio, che fattura al cliente [deduzione]. Il modello regge.

## Esito: **passa debole** (più solido della scheda 7b di UE1)

Motivo: i punti 1-3 passano con prove nuove (ricavi USA a percentuale; 20 misure e 19 atti in 30 mesi; finestre di
3 mesi per gli arretrati; l'INPS stessa ammette lo scarso utilizzo; tasso di utilizzo 60-63%). Il punto 4 passa solo
in parte: TeamSystem, il più grande, dichiara un modulo incentivi e il recupero contributivo; per Zucchetti, Inaz,
Sistemi non ho prove. Il valore recuperabile dopo il fatto è sconosciuto (scenari 10-50 M€/anno di commissioni,
ipotesi).

Cosa servirebbe per arrivare a "passa forte", con i numeri:
1. Prova sul campo: i flussi UniEmens di un solo studio (anonimi) per contare i casi trovati e gli euro per
   cliente. Se escono almeno ~1.000 € l'anno di fee per iscritto (scenario 10-25%), il mercato regge.
2. Leggere le pagine prodotto di Zucchetti, Inaz, Sistemi, Wolters Kluwer sul controllo esoneri (2-3 ricerche).
3. Trovare il prezzo di AgeVola e del modulo TeamSystem (listini, forum di consulenti).

## Cosa non ho potuto verificare

- Ricavi e clienti di Efficienza Contributiva, AgeVola, del modulo incentivi TeamSystem; percentuali e prezzi.
- Se Zucchetti, Inaz, Sistemi, Centro Paghe, Wolters Kluwer hanno un controllo degli esoneri non usati sui flussi
  già inviati (non trovato con 2 ricerche; brochure TeamSystem bloccata UE7029).
- Quanto del "non usato" è recuperabile a posteriori: nessun dato pubblico. Il tasso di utilizzo OCPI è una
  approssimazione con platea sovrastimata [UE7046].
- Quota WOTC dentro "Employer Services" di Equifax [UE7044]; prezzi WOTC di ADP/Experian (pagine bloccate UE7001,
  UE7002, UE7010).
- Calo di valutazione di MainStreet (pagina bloccata UE7007) e se esiste ancora.
- Data della L. 95/2024; termine ultimo per le domande dei bonus 2026; se una domanda non fatta si può fare dopo.
- Quanti cedolini gestiscono in media gli studi (solo il dato Centro Paghe: 500.000 cedolini e 2.000 studi [UE7031],
  non generalizzabile).
- Se un consulente pagherebbe (nessun contatto, come da istruzioni).
