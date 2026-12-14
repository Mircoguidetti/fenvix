# X1 – Energia e potenza per data center e rete: prodotti da milioni e loro difesa (giro X, 14/12/2026)

Metodo: `istruzioni-giroX.md` e `istruzioni-ricercatori.md`. Pagine scaricate intere con `prendi.py`. 20 ricerche web su 40.
Ordine per ogni prodotto: filtro 1 (difesa) → ricavi → angolo → disponibilità a pagare → motivo. Mi fermo al primo passo
che fallisce. Calcoli: `calcoli/X1_calcoli.py` (uscita `X1_calcoli.out`), rifatti in `calcoli/X1_calcoli.awk`
(`X1_calcoli_awk.out`). I due risultati coincidono.

## Pagine

**Lette per intero (33):** X1001, X1002, X1003, X1005, X1006, X1008, X1009, X1011, X1013, X1014, X1016, X1017, X1024,
X1025, X1026, X1028, X1031, X1033, X1034, X1035, X1041, X1042, X1050, X1051, X1052, X1053, X1054, X1055, X1058, X1059,
più M5002 (già in archivio, riletta). Nota sul metodo: per le pagine con menu lunghi ho tolto le righe corte di menu con
`awk 'length>N'`. Ho poi ricontrollato le righe corte vicino ai fatti usati (es. X1009 r.95-175: date e nomi).
- **X1004, X1036, X1038:** lette solo le righe che non si ripetono. X1004 ha lo stesso modello di pagina di X1003 e X1001,
  già letti. X1036 e X1038 hanno caroselli ripetuti molte volte.

**Lette, ma la pagina mostra solo una parte (paywall o registrazione) (4):**
- X1022: Modo, Italia, metà articolo;
- X1027: Modo FCA, solo l'introduzione;
- X1031: Sacra Phaidra, senza la parte a pagamento;
- X1033: pagina prodotto corta.

**Lette solo nelle sezioni pertinenti (2), perché i documenti sono molto lunghi:**
- X1040: Terna, Piano di Sviluppo 2025, connessioni. 7.916 righe. Lette r.160-240, 2543-2760, 3440-3520, 3986-4100.
- X1057: dossier della Camera sul DL 21/2026. 5.989 righe. Lette r.3815-3990 (saturazione virtuale) e r.4655-4900
  (data center).

**Scaricate ma non lette o non pertinenti:**
- X1043: HTGF, "European grid deep dive": scaricata, non letta per mancanza di tempo.
- X1045, X1046, X1047, X1048, X1049: delibere ARERA trovate con la ricerca. Ho letto solo intestazione e indice: parlano di
  qualità del servizio e tariffe, non della pubblicazione della capacità.

**Totale lette per intero o quasi: 36** (33 intere, più X1004, X1036, X1038).

**Bloccate (15):** X1007 (Latitude, Nira, 403), X1010 (ArcusAI, 403), X1012 (FMI, Nira, 403), X1015 (FERC CEII, 403),
X1018 (Borsa Italiana: solo l'elenco notizie; stesso fatto letto su X1055), X1019, X1020 e X1023 (Milano Finanza, 403),
X1021 (Tom's Hardware, 403), X1029 (Foley su ERCOT, 403), X1030 (Texas Tribune, 403), X1032 (GeekWire, Phaidra, 403),
X1044 (tech-insider, GridCARE Series A, 410), X1056 (Fieldfisher, 403), X1060 (Hart Energy, prezzo Pearl Street, 403).

**Indirizzi inesistenti (404) (2):** X1037 (listino di interconnection.fyi), X1039 (listino di Nira).

## Cosa vendono questi prodotti e a chi (riga obbligatoria prima dei numeri)

Software (o servizi) che fanno arrivare prima la potenza elettrica a chi costruisce data center e grandi carichi:
- trovare dove la rete ha capacità;
- prevedere costi ed esiti degli studi di connessione;
- rendere il carico flessibile per essere connessi prima;
- gestire l'energia prodotta in sito.

Lo pagano gli sviluppatori di data center e di impianti, e in parte i gestori di rete. Ogni numero che non riguarda
questo non lo conto.

## Contesto verificato (in breve)

- **USA, ERCOT:** più di 438.000 MW di richieste da grandi carichi, quasi il 90% data center [X1028 r.14, r.30].
  - Nuovo studio "a lotti" (Batch Zero), approvato il 18/6/2026.
  - Due corsie più veloci: WLPUN (energia prodotta in sito) e PCLR (carico che ERCOT può ridurre, dentro il suo sistema
    di dispacciamento) [X1028 r.157, r.171].
- **Italia, richieste a Terna dei data center:**
  - 531 richieste per 95,38 GW (21/8/2026); solo 15 richieste (1,88 GW) allo stadio più avanzato [X1017 r.58];
  - quindi 2,82% delle richieste e 1,97% dei GW [calcolo B1-B2];
  - taglia media 180 MW [B3];
  - circa il 60% delle richieste viene da grandi società immobiliari, logistiche e operatori privati; il 30% da società di
    progettazione e sviluppo; solo il 10% da operatori di data center [X1017 r.61];
  - in esercizio: 226 data center per 513 MW, quasi tutti sulla rete di distribuzione [X1017 r.68];
  - Terna (Piano di Sviluppo 2025): "limitata presenza di segnali localizzativi" sulla saturazione della rete
    [X1040 r.176];
  - Terna introdurrà la valutazione delle richieste dei data center "per cluster" [X1040 r.4009];
  - il portale TE.R.R.A. è oggi riservato a ministeri, ARERA e Regioni; ai proponenti aprirà più avanti, secondo regole
    ARERA [X1040 r.3456].
- **Italia, decreto contro la "saturazione virtuale" (firmato l'8/9/2026):** Terna pubblicherà ogni tre mesi la capacità
  disponibile per porzione di rete, ma **solo per impianti rinnovabili e accumuli**, non per i carichi come i data center
  [X1055 r.127; X1057 r.3815-3830].
- **Italia, DL 21/2026, art. 8:** autorizzazione unica per i data center, in un procedimento di massimo 10 mesi
  [X1057 r.4802].

---

## Le schede, nell'ordine obbligatorio

### 1. Nira Energy (USA): studi di connessione "ombra", con la precisione degli studi ISO

1. **Filtro 1: passa (difesa media).**
   - **Dati ad accesso controllato.** Il modello della rete viene da MISO. "Getting that from them is not super easy — you
     need certain clearances; you need to be working on behalf of market participants" [X1009 r.218, r.234]. In ISO-NE i
     materiali CEII delle richieste di connessione sono "intended only to be used by those entities (and their associates)
     that have submitted or are preparing to submit an interconnection request"; l'esame dura fino a 2 settimane
     [X1014 r.342, r.351].
   - **Metodo verificato contro gli studi ufficiali.** Più del 97% di accuratezza; 500-700 GW modellati [X1013 r.11]. Un
     cliente ha trovato un errore di MISO da 20 M$ [X1038].
   - **Rete di clienti:** più di 100 sviluppatori [X1011 r.467].
   - **Cosa servirebbe per copiarlo:** il permesso CEII per ogni ISO, un motore di calcolo dei flussi di potenza, la
     metodologia di ogni ISO tarata sugli studi passati, ingegneri di rete. **Stima, non verificata: 6-18 mesi** per una
     squadra con ingegneri di rete.
   - **Prova che la difesa non è assoluta:**
     - Pearl Street (poi comprata da Enverus) fa lo stesso [X1009, M5002];
     - PVcase Prospect dichiara studi istantanei su tutti gli USA [X1002 r.60-75];
     - Congruent scrive "Limited Opportunity Size… highly intermediated by consultants" [X1008 r.155-156].
   - **Raggiungibile da un fondatore solo, con budget minimo?**
     - USA: solo con un cliente che fa da sponsor per il CEII. Poi mesi per tarare il metodo su ogni ISO, senza un
       ingegnere di rete che firmi. **Difficile** [deduzione].
     - Italia: un modello di rete equivalente non è pubblico. Il decreto pubblica la capacità solo per rinnovabili e
       accumuli [X1055 r.127]. TE.R.R.A. non è ancora aperto ai proponenti [X1040 r.3456]. **Oggi la difesa dei dati non
       è raggiungibile in Italia.** Se Terna dia il modello ai proponenti su richiesta, non l'ho verificato.
2. **Ricavi dimostrati: non con un numero. Mi fermo qui.**
   - Fatti: "Profitable since its founding in 2021"; più di 100 clienti [X1011 r.467, 29/5/2025]; "revenue from
     customers" [X1009 r.241].
   - Il commerciale ha una quota di 2 M$ di nuovo ARR all'anno [X1052 r.45]. È un segnale, non un ricavo.
   - Signalbase scrive "65,5 M$ seed" [X1051], ma Energy Central dice che i termini non sono stati resi noti [X1050]:
     fonte non affidabile, non la uso.
   - Nota: Nira è nata nel 2021, prima della finestra 2023-2026.

### 2. Emerald AI (USA): flessibilità dei data center in cambio di una connessione più veloce

1. **Filtro 1: passa.**
   - Contratti e programmi con le società elettriche: il "Flexible Load Interconnection Program" di Silicon Valley Power
     [X1006 r.72].
   - Prove su carico reale con Nvidia, Oracle, National Grid [X1006].
   - In ERCOT la corsia PCLR chiede di inserire il carico nel sistema di dispacciamento di ERCOT [X1028 r.171]: è
     un'integrazione regolata.
   - Copiarlo: anni e siti da 100 MW [stima].
   - **Non raggiungibile da noi** (già detto in `C-energia.md` scheda 1).
2. **Ricavi: nessun numero.** "Utilities, AI companies and data center operators are on the customer list now"
   [X1006 r.71]. Ha raccolto più di 220 M$, ma i soldi raccolti non contano. **Mi fermo.**

### 3. GridCARE (USA): trovare capacità nascosta per le società elettriche, pagata a MW sbloccato

1. **Filtro 1: passa.**
   - Accordi con le società elettriche: PGE (più di 80 MW) [X1003] e National Grid in New York [X1004 r.72-80].
   - Le società elettriche "like to see proof of concept" [X1003 r.102]: la fiducia si accumula.
   - Copiarlo: anni [stima]. **Non raggiungibile da noi.**
2. **Ricavi: nessun numero.** Fa pagare un compenso per MW sbloccato ("significant for us, negligible for data centers")
   [X1005 r.93]. Il CEO dichiara "30-40 M$ di valore per MW" [X1003 r.92]: numero del venditore. **Mi fermo.**

### 4. Pearl Street Technologies (comprata da Enverus, marzo 2025)

1. **Filtro 1: passa.** Il motore SUGAR è usato da operatori di rete come SPP e Southern [X1009]. Ha elaborato più di
   300 GW in coda [M5002]. Le integrazioni con i processi dei gestori di rete servono da difesa.
2. **Ricavi: nessun numero.** Il prezzo di acquisto non è noto: la pagina di Hart Energy è bloccata (X1060). Nata nel
   2018. **Mi fermo.**

### 5. Paces (USA): scelta dei siti per rinnovabili e data center

1. **Filtro 1: non passa.**
   - I dati sono pubblici: ambiente, rete, permessi, urbanistica [X1001 r.86].
   - Gli studi di rete li vende a pezzo, uno per punto di connessione, con consegna in 3-5 giorni [X1002 r.60-63].
   - Un concorrente (PVcase) ha rifatto e allargato la funzione [X1002].
   - Copiarlo: codice e raccolta di dati pubblici, alcuni mesi [stima]. **Scartato al filtro 1.**

### 6. Grid Status (USA): dati delle reti in tempo reale

1. **Filtro 1: non passa.** Mette insieme i dati pubblici degli ISO e dell'EIA [X1034]. I ricavi di circa 1,7 M$ sono una
   **stima** di GetLatka, non un numero dell'azienda [X1035 r.42]. **Scartato al filtro 1.**

### 7. Interconnection.fyi / GridTracker (USA): code di connessione

1. **Filtro 1: non passa.** "built using publicly-available data from ISOs/RTOs" [X1036 r.75]. Ha la reputazione di
   fornitore dei dati del rapporto LBNL "Queued Up" [X1036 r.106], ma i dati sono copiabili. **Scartato al filtro 1.**

### 8. Modo Energy (Regno Unito): indici e previsioni dei ricavi, anche per data center

1. **Filtro 1: passa (regole).**
   - Autorizzato dalla FCA come amministratore di benchmark (UK BMR), dal 2/2026 [X1024, X1027]. "the only FCA-regulated
     benchmark provider for battery energy storage" [X1025 r.34].
   - **Non raggiungibile da un fondatore solo:** servono governance e capitale per l'autorizzazione FCA [deduzione; costi
     non verificati].
2. **Ricavi: nessun numero.** Ha più di 200 clienti e 52 M$ raccolti [X1025 r.34]. Nata nel 2019. **Mi fermo.**

### 9. Phaidra (USA): controllo AI del raffreddamento

1. **Filtro 1: passa, debole.**
   - È un controllo a ciclo chiuso su impianti critici, con addestramento "in ombra" su ogni sito [X1031 r.82].
   - Ma si collega con protocolli standard (BACnet, OPC-UA), quindi l'accesso non è controllato. Ci sono concorrenti:
     Vigilent, BrainBox AI [X1031 r.110-113].
   - La difesa è fiducia e responsabilità. **Non per noi:** comandiamo impianti fisici e ne rispondiamo [deduzione].
2. **Ricavi: nessun numero** [X1031]. Nata nel 2019. **Mi fermo.**

### 10. UtilityInnovation Group (UIG): microreti ed energia in sito per data center, comprata da Vertiv

1. **Filtro 1: passa (fisica, impianti, ingegneria).** Progetta microreti, controlli di potenza e sistemi "dietro il
   contatore" [X1058 r.23-31]. **Non fattibile per noi:** è hardware e ingegneria di impianto.
2. **Ricavi: dimostrati in modo indiretto.**
   - Vertiv paga 1,45 mld $ "roughly 13x UIG's expected 2027 EBITDA" [X1058 r.31]: EBITDA 2027 atteso di circa
     **111,5 M$** [calcolo A1].
   - In più un earnout fino a 1,15 mld $, legato a obiettivi di EBITDA [X1058 r.23].
   - L'anno di nascita non l'ho verificato.
3. **Angolo servito male:** non cercato, perché la difesa (hardware) è fuori dai nostri vincoli. Lo dichiaro e mi fermo.

### 11. Yottar (Regno Unito, 2025): capacità di rete per chi chiede 1-5 MW in prelievo

1. **Filtro 1: passa in parte; la difesa si accumula.**
   - La parte copiabile: i dati vengono dai gestori di distribuzione, obbligati dal regolatore a pubblicarli.
   - La parte che si accumula: dati privati presi in licenza e dati anonimi delle connessioni riuscite dei clienti
     [X1041 r.89].
   - Il primo giorno è copiabile in settimane; il vantaggio cresce con ogni connessione dei clienti [deduzione].
   - Clienti: Tesla e il servizio sanitario inglese (NHS). Concorrenti principali: i consulenti [X1041 r.83, r.90].
2. **Ricavi: nessuno dimostrato** (pre-seed da 1 M$). **Mi fermo.**
- **Nota per l'Italia:** i 226 data center sulla rete di distribuzione (513 MW) [X1017 r.68] sono il tipo di cliente di
  Yottar. Se e-distribuzione pubblichi dati di capacità in prelievo, non l'ho verificato: la ricerca ha trovato solo
  delibere non pertinenti (X1045-X1049).

### 12. Neara (Australia, 2016): gemello digitale della rete

1. **Filtro 1: passa.** Usa dati delle società elettriche e ha modellato 15 milioni di elementi di rete [X1042].
2. **Ricavi: nessun numero.** Solo "90% from US and Europe" e una valutazione di 1,1 mld $ [X1042]. **Mi fermo.**

(Mitsubishi compra PCI per 1,4 mld $ [X1059]. È software per il trading di energia delle società elettriche, nato prima
del 2023: fuori tema, non schedato.)

---

## Angolo italiano (dalle lenti B e C): non passa la catena, ma lo registro

- **Cliente preciso:** chi chiede a Terna potenza in prelievo per un data center ed è al primo progetto. Sono soprattutto
  società immobiliari, logistiche e di sviluppo: il 90% delle richieste [X1017 r.61].
- **Il problema:**
  - deve scegliere dove chiedere e se accettare la soluzione di connessione proposta (STMG);
  - il 98% della potenza richiesta non arriva allo stadio avanzato [calcolo B2];
  - nessuno pubblica la capacità per i carichi [X1055 r.127; X1040 r.176].
- **Perché non passa il filtro 1 per noi:** oggi la difesa sarebbe il modello della rete, e non è accessibile [X1040
  r.3456]. Un modello rifatto da dati pubblici è solo codice, quindi si scarta.
- **Cosa lo cambierebbe:** l'apertura di TE.R.R.A. ai proponenti, o un accordo di riservatezza con Terna. Nessuno dei due
  è verificato.
- **Disponibilità a pagare in Italia:** non trovata. Nessun prezzo di consulenti italiani per gli studi di connessione.
  - Negli USA: "weeks and tens of thousands of dollars" per uno studio fatto da consulenti [X1009 r.180];
  - negli USA: un errore di MISO da 20 M$ evitato da un cliente di Nira [X1038].

## Cosa non ho potuto verificare

- I ricavi in numeri di Nira, Emerald, GridCARE, Modo, Phaidra, Neara e Yottar: nessuna fonte con un numero. Quello di
  Grid Status è una stima di terzi.
- Il prezzo di Pearl Street (X1060 bloccata) e l'anno di nascita di UIG.
- Se Terna dia il modello della rete ai proponenti, anche con accordo di riservatezza. Se e-distribuzione pubblichi la
  capacità in prelievo.
- Il testo del decreto "saturazione virtuale" del MASE: ho letto solo comunicati [X1055, X1053, X1054] e il dossier sul
  DL [X1057]. Fieldfisher (X1056) è bloccata.
- Il listino di Nira (404) e i costi di un'autorizzazione FCA.
- Le stime dei tempi per copiare (6-18 mesi e simili) sono mie e dichiarate come tali.

## Classifica delle coppie che passano il filtro 1 (dalla più forte)

**Nessuna coppia arriva fino alla disponibilità a pagare con ricavi dimostrati in numeri ed è fattibile per noi.**

| # | Prodotto | Difesa provata | Ricavi dimostrati | Fattibile per un fondatore solo |
|---|---|---|---|---|
| 1 | UIG (Vertiv) | fisica, impianti, ingegneria [X1058] | sì, indiretti: EBITDA 2027 di circa 111,5 M$ [A1] | **no** (hardware) |
| 2 | Nira Energy | modelli CEII ad accesso controllato + metodo tarato sugli studi ISO + più di 100 clienti [X1009, X1013, X1014] | no: "profitable", senza numero [X1011] | USA: difficile (serve un cliente sponsor per il CEII); Italia: no, oggi il modello non è accessibile |
| 3 | Emerald AI | programmi delle società elettriche, ERCOT PCLR [X1006, X1028] | no | no |
| 4 | Modo Energy | autorizzazione FCA [X1024] | no | no |
| 5 | GridCARE | accordi con le società elettriche [X1003, X1004] | no | no |
| 6 | Pearl Street/Enverus | integrazioni con ISO e società elettriche [X1009] | no | no |
| 7 | Phaidra | fiducia nel controllo di impianti critici [X1031] | no | no |
| 8 | Neara | dati delle società elettriche [X1042] | no | no |
| – | Yottar | si accumula (dati delle connessioni dei clienti) [X1041] | no | sì in teoria; in Italia dipende dai dati di e-distribuzione (non verificato) |

Scartati al filtro 1: Paces, Grid Status, Interconnection.fyi (dati pubblici più codice).

Verdetto del ricercatore, da rivedere: in X1 la difesa vera c'è (CEII, programmi delle società elettriche, FCA,
impianti), ma o è fuori portata per noi o è legata a ricavi non dimostrati. Il più vicino a un "copia e trova l'angolo" è
Nira, con il suo angolo italiano: chi chiede potenza per i carichi a Terna. Oggi però si ferma su due punti: i ricavi di
Nira non hanno un numero, e il modello della rete italiana non è accessibile. Non è un "da chiudere": è "fermo finché non
si verifica l'accesso ai dati di Terna e di e-distribuzione".
