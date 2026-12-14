# Z1 - Connettori, identità e accesso per agenti AI (giro Z, 14/12/2026)

Ricercatore: prefisso Z1. Regole: `istruzioni-giroZ.md`, `istruzioni-ricercatori.md`, memo
`docs/memos/copia-prodotto-angolo-14-12.md`. Revisione gstack e revisore esterno: **non fatti da me** (li fa la
sessione principale, come per i giri precedenti).

## Cosa ho letto

- **Pagine lette per intero (41):** Z1001, Z1002, Z1003, Z1004, Z1005, Z1006, Z1008, Z1010, Z1011, Z1012, Z1013,
  Z1014, Z1015, Z1016, Z1018, Z1019, Z1021, Z1022, Z1024, Z1026, Z1027, Z1028, Z1030, Z1031, Z1032, Z1033, Z1034,
  Z1035, Z1036, Z1040, Z1041, Z1042, Z1044, Z1045, Z1046, Z1047, Z1048, Z1049, Z1050, Z1051, Z1053.
  Note: per le pagine con menu lunghi ho letto tutto il testo togliendo le righe di sole voci di menu (come P2, N3,
  Q1). Z1048 (brochure TeamSystem, 2457 righe) letta togliendo le righe ripetute della barra laterale. Z1019 è
  stata reindirizzata all'elenco "ERP" di AnythingMCP (Zucchetti non c'è). Z1022 (lettera Plaid) contiene solo
  la pagina di download, non la lettera. Z1036 (CB Insights su Redox) contiene solo l'introduzione: il resto è a
  pagamento.
- **Totale:** 41 lette per intero (38 con contenuto utile; Z1019, Z1022, Z1036 quasi vuote per il fatto cercato).
- **Bloccate o vuote (13):** Z1007 (403), Z1009 (404), Z1017 (vuota), Z1020 (errore di rete), Z1023 (403), Z1025
  (errore di rete), Z1029 (403), Z1038 (403), Z1039 (403), Z1043 (403), Z1052 (404), Z1054 (403), Z1055 (404).
- **Scaricata e non letta:** Z1037 (storia di TEFCA, sanità USA: fuori dall'angolo scelto).
- **Ricerche WebSearch usate:** 22 su 40.
- **Calcoli:** `calcoli/Z1_prezzi_connettori.py` (uscita `Z1_prezzi_connettori.out`) e
  `calcoli/Z1_prezzi_connettori.awk` (uscita `Z1_prezzi_connettori_awk.out`): stessi numeri.
- Prima di cercare ho guardato `registro.md` e le schede vicine: SdI e deleghe del cassetto fiscale sono già in Q1
  (delega solo a commercialisti e CAF); TeamSystem come fornitore dei commercialisti è già in J4. Non li ho rifatti.

## Riga di mercato (regola di CLAUDE.md)

Per ogni coppia la riga "cosa vendiamo e a chi" è scritta nella sua scheda. Ogni numero fuori da quella riga non si
conta.

## Esito in breve

**Nessuna coppia passa il filtro 1 in pieno, con le prove lette.** Una passa **solo a una condizione** che oggi non è
provata (coppia A: contratto di partner con TeamSystem o Zucchetti). Una passa il filtro 1 in modo debole ma cade
subito al punto 2, perché non ho trovato un prodotto da milioni da copiare con ricavi provati (coppia C, FSE 2.0).
Tutti i connettori "generici" per agenti (Composio, Pipedream, Merge Agent Handler, Zapier MCP e simili) cadono al
filtro 1: si copiano con codice.

---

## Scheda 0 - Connettori generici per agenti: Composio, Pipedream, Merge Agent Handler, Zapier MCP, Arcade, Nango, Paragon, Workato

**Cosa vendiamo e a chi:** un catalogo di connettori (API + MCP) con gestione delle credenziali, a chi costruisce agenti AI.

1. **Filtro 1 - cade.** Cosa serve per copiarlo: codice. AnythingMCP dice che un connettore nuovo è "a single JSON
   file", "~30 min" [fonte: Z1019 r.614-617], e ha già 30 connettori ERP pronti [Z1019 r.26]. Composio ha "over
   25,000 stars on GitHub" [Z1028 r.44], cioè il codice è in gran parte pubblico. Tempo: settimane [stima: un
   catalogo di qualche centinaio di connettori per le app più usate, con Claude]. La difesa vera di questi prodotti è
   l'ampiezza raggiunta con la scala: Zapier "nearly 8,000 app integrations" [Z1030 r.125]; Pipedream "3,000+
   connectors" [Z1031]. È una difesa che arriva **dopo** aver vinto il mercato: per noi non conta (lezione del giro W).
2. **Ricavi dimostrati (per memoria):** Zapier 310 M$ di ARR a fine 2023, stima Sacra [Z1030 r.90]. Composio:
   "tripled its ARR", nessun numero [Z1027 r.35]. Pipedream: "more than 5,000 customers" [Z1031 r.49], comprata da
   Workday "for an undisclosed price" [Z1032 r.64]. Merge: 2.500 clienti (dato Sacra non datato) [Z1002 r.89],
   nessun ARR.
3. **Angolo con difesa non-codice cercato dentro questa famiglia:** i sistemi dove il connettore non si può scrivere
   solo con un'API pubblica. È la coppia A sotto.

---

## Coppia A - Unified API (Merge, Apideck, Chift, Codat) + gestionali dei commercialisti italiani (TeamSystem, Zucchetti, Wolters Kluwer), per agenti AI e fintech

**Cosa vendiamo e a chi:** un connettore unico (API + server MCP) che legge e scrive nei gestionali dei commercialisti
italiani (TeamSystem Studio, Zucchetti Ago/Infinity, Wolters Kluwer), venduto a fintech, SaaS e prodotti AI che
servono PMI italiane.

### 1. Filtro 1 - passa solo a una condizione non provata

**Cosa serve per copiarlo e in quanto tempo.**
- **Le API pubbliche non ci sono.** Per Zucchetti: "Esiste un connettore nativo tra N2F e Zucchetti? No,
  l'integrazione con Zucchetti avviene tramite file" [Z1047 r.248-249]; un'azienda che vende AI per Ago Infinity
  scrive "Niente nuove API" e lavora con i "tracciati di import ufficiali" [Z1046 r.18, r.22-24]. Per TeamSystem
  Studio: la brochure 2026 descrive solo integrazioni con l'ecosistema TeamSystem, nessuna API per terzi [Z1048,
  letta tutta]. Apideck tiene tutti e 6 i sistemi italiani dei commercialisti e delle PMI "not yet supported"
  [Z1006 r.25-30], TeamSystem "On roadmap" [Z1014 r.46].
- **Quindi copiarlo "per file" è codice.** Chi si accontenta di preparare file di import (come N2F e Mastro) lo fa in
  settimane [stima], e chiunque può fare lo stesso: **nessuna difesa**.
- **La via diretta passa dai partner.** Il collegamento diretto con Zucchetti "si sviluppa con il partner Zucchetti
  che segue la tua azienda" [Z1047 r.220]. TeamSystem "ha selezionato primarie realtà sul territorio" come System
  Integrator con "partnership strategica" [Z1010 r.415, r.436]. Agicap (oltre 8.000 clienti [Z1012 r.56]) per
  l'Italia si appoggia a integratori ERP locali per TeamSystem e Zucchetti, per esempio Altea TS [Z1012 r.119,
  r.135-136].
- **Difesa non-codice:** un **contratto di partner** con TeamSystem o Zucchetti (o con la loro rete) che dia accesso
  in lettura e scrittura. Questa difesa esisterebbe dal primo giorno **solo se** il contratto si ottiene. Nessuna
  pagina letta dice come si ottiene, quanto costa o se è aperto a terzi. Esempio di come funziona altrove: DATEV
  chiede un servizio già usato da clienti, "drei Referenzkunden" e poi un "Vertragsabschluss" [Z1018 r.210, r.224];
  però le interfacce DATEV "können auch ohne eine Partnerschaft mit DATEV umgesetzt werden" [Z1021 r.218]. Per
  DATEV quindi la difesa non c'è (e Apideck e Chift sono già "Live" [Z1014 r.42; Z1015]).
- **Contro:** TeamSystem vende già il suo "TeamSystem AI Agent" dentro Studio AI [Z1048 r.252, r.768] e il suo open
  banking con licenza di istituto di pagamento [Z1013 r.196]: ha motivi per non aprire ad altri. Il ramo che
  TeamSystem tiene aperto è per le micro imprese: Fatture in Cloud ha API pubbliche [Z1044 r.21] e Chift lo collega
  già [Z1045 r.5]. Quella parte è solo codice.

**Esito filtro 1:** passa **solo se** si ottiene un contratto di partner con TeamSystem o Zucchetti. Senza contratto
cade (file di import = codice). Il contratto oggi non è provato: è la prima cosa da verificare.

### 2. Ricavi dimostrati

- Prodotto da copiare nella stessa categoria (unified API per dati finanziari): **Plaid**, 546 M$ di ARR nel 2025,
  +40% dai 390 M$ del 2024; è una **stima di Sacra**, non un dato dell'azienda [Z1026 r.58, r.77]. Ricalcolo della
  crescita: 40,0% [`Z1_prezzi_connettori.out` §3].
- Per gli unified API dei gestionali i ricavi **non sono provati**: Merge non dà numeri (2.500 clienti, dato Sacra
  [Z1002 r.89]); Chift ha raccolto 10,5 M€ [Z1040 r.89], ricavi non scritti; Codat: un articolo dice 14 M£ di ricavi
  nel 2023, ma la pagina è bloccata [Z1038, Z1054]; un sito di stime dice "$15,000,000" [Z1053], numero non
  verificabile.

### 3. Angolo servito male, con prova dalle pagine del prodotto

- Apideck: TeamSystem, Zucchetti, Wolters Kluwer Tax Italy, Fatture in Cloud, Danea, Sage X3 tutti "not yet
  supported" [Z1006 r.25-30; Z1004 r.16; Z1005 r.16; Z1016 r.16].
- Chift: la sua guida sull'Italia dice che collegarsi all'Italia "really means connecting to the TeamSystem and
  Zucchetti families and the Wolters Kluwer suites" ed è "a meaningful engineering commitment" [Z1003 r.151]; nelle
  pagine lette Chift collega Fatture in Cloud [Z1045] ma non nomina connettori pronti per TeamSystem Studio o Zucchetti
  Ago [Z1003, Z1011, Z1015]. Chift però ha "Local agents" per i programmi installati [Z1011] ed è il concorrente più
  vicino.
- Il cliente: in Italia solo il 19% usa più di un programma di contabilità e il commercialista decide il software
  [Z1003 r.125, r.136-139]; 4,2 milioni di PMI [Z1003 r.130].

### 4. Disponibilità a pagare dell'angolo

- Prezzi pubblici che questi clienti pagano già per gli unified API: Merge 650 $/mese per 10 account, poi 65 $ ciascuno
  [Z1050 r.93] = **780 $ per cliente collegato all'anno**; Apideck da 23,96 $ a 8,50 $ per cliente al mese [Z1051] =
  **288-102 $ per cliente all'anno** [`Z1_prezzi_connettori.out` §1-2, rifatto in awk].
- Apideck fa pagare a parte "a committed or net-new connector build" [Z1051 r.99]: chi vuole un connettore che manca
  paga per averlo.
- Agicap paga o fa pagare integratori locali per arrivare a TeamSystem e Zucchetti [Z1012] (quanto, non è scritto).
- **Non provato:** quanti fintech, SaaS o prodotti AI vogliono proprio i gestionali dei commercialisti italiani e quanto
  spendono oggi per farlo (nessuna fonte trovata).

### 5. Il motivo per essere scelti (non il prezzo)

Essere l'unico connettore con accesso diretto (lettura e scrittura) ai gestionali dei commercialisti italiani, in
italiano, con le regole contabili italiane, mentre gli altri si fermano al file di import [Z1047, Z1046]. Perché i
grandi non lo fanno: Apideck lo ha "on our radar" da tempo [Z1006]; la guida Chift dice che è un impegno di
ingegneria grande [Z1003 r.151]. **Questo motivo vale solo con il contratto:** senza, anche noi ci fermiamo al file.

### 6. Cosa lo chiude

- TeamSystem o Zucchetti non danno contratti a terzi, o li danno solo ai loro partner storici [Z1010 r.436].
- TeamSystem apre una sua API o un suo MCP (ha già il suo agente [Z1048 r.768]).
- Chift, che ha i "Local agents" e soldi nuovi per nuovi mercati [Z1011; Z1040 r.89], aggiunge i gestionali italiani.

---

## Coppia B - Plaid / Tink + PMI italiane con licenza PSD2 (AISP/PISP) per agenti

**Cosa vendiamo e a chi:** accesso ai conti bancari (lettura e pagamenti) per agenti AI che lavorano per PMI italiane.

1. **Filtro 1 - cade.** La licenza è una regola vera: per AIS servono polizza di responsabilità civile [Z1024 r.278],
   antiriciclaggio [Z1024 r.391] e "organi amministrativi e di controllo di tipo collegiale" [Z1024 r.389] (niente
   capitale minimo per il solo AIS [Z1024 r.375-376]). Ma **non è esclusiva**: un AISP autorizzato può passare i dati a
   "quarte parti" senza licenza, con il consenso del cliente [Z1024 r.400-403]. Quindi un concorrente "affitta" la
   licenza di un altro e copia il prodotto con codice in settimane [stima]. Inoltre TeamSystem ha già una sua licenza
   di istituto di pagamento dal 27/05/2020 e vende open banking via API [Z1013 r.115, r.132, r.196]. Per noi la
   licenza è una barriera, non una difesa (organi di amministrazione e di controllo collegiali, difficili con un solo fondatore).
2. **Ricavi:** Plaid 546 M$ (stima Sacra) [Z1026 r.58].
3-6. Non approfondito: cade al filtro 1.

---

## Coppia C - Redox (integrazione sanitaria) + Fascicolo Sanitario Elettronico 2.0 per strutture private italiane

**Cosa vendiamo e a chi:** un unico collegamento al FSE 2.0 (validazione e pubblicazione dei documenti clinici) per
strutture sanitarie private e per chi fa software per loro, con un agente che prepara i documenti.

1. **Filtro 1 - passa in modo debole.** C'è una regola: l'alimentazione del FSE è un obbligo per i soggetti del SSN e
   sociosanitari [Z1033 r.28]; per collegarsi serve l'accreditamento al Gateway nazionale e poi una procedura per ogni
   Regione: in Puglia il fornitore deve essere già accreditato al Gateway [Z1035 r.289], chiedere una VPN [Z1035
   r.307, r.312], eseguire i piani di test e passare una "transazione pilota su una specifica struttura" [Z1035
   r.389]. Il primo passo (certificati Sogei) richiede "alcuni giorni" [Z1034 r.110]. Tempo per copiare: mesi per
   ogni Regione, e serve una struttura cliente per il pilota [stima]. È una difesa che si guadagna con il lavoro, non
   esclusiva: l'elenco dei software accreditati è pubblico e chiunque può fare lo stesso percorso [Z1035, documento
   [12] citato]. I fornitori principali di cartella clinica sono "circa una decina" [Z1033 r.79].
2. **Ricavi del prodotto da copiare: non trovati.** Redox: la pagina letta dà solo l'introduzione, niente numeri
   [Z1036]. **Cade qui** con le regole del giro (premessa 1: "fa milioni" = ricavi da una fonte).
3-6. Non approfonditi. Chi paga e quanto (strutture private obbligate) non l'ho trovato.

---

## Altri angoli controllati e scartati (una riga ciascuno)

- **DATEV (Germania):** interfacce possibili "ohne eine Partnerschaft" [Z1021 r.218]; Apideck e Chift già live [Z1014
  r.42; Z1015]. Cade al filtro 1.
- **Fatture in Cloud (micro imprese italiane):** API pubbliche [Z1044 r.21], Chift già collegato [Z1045]. Cade.
- **Identità digitale (SPID/CIE) per agenti:** TeamSystem affitta già l'accreditamento AgID ad altri software
  ("senza assumersi l'onere dell'accreditamento AGID") [Z1042 r.88]: la regola si affitta, quindi non è una difesa
  nostra. Cade.
- **SdI e cassetto fiscale:** già in Q1 (delega solo a commercialisti e CAF). Non rifatto.

## Cosa non ho potuto verificare

- **Se TeamSystem o Zucchetti danno contratti di accesso diretto a un'azienda nuova, a che prezzo e in quanto tempo.**
  Cercato (2 ricerche sui programmi partner e sulle API di TeamSystem e Zucchetti, 1 su TS Digital): trovati solo i
  partner di installazione [Z1010] e la frase di N2F sui partner Zucchetti [Z1047 r.220]. È il punto che decide la
  coppia A.
- Ricavi di Merge, Chift, Codat, Composio, Redox: non pubblici o pagine bloccate (Z1038, Z1039, Z1054).
- L'ARR di Plaid è una stima di Sacra, non un dato dell'azienda; la lettera ai soci di Plaid non era nella pagina
  [Z1022].
- Quanto spendono oggi fintech e prodotti AI per arrivare ai gestionali dei commercialisti italiani: nessuna fonte.
- Prezzi e tempi dell'accreditamento FSE nelle altre 20 Regioni: letta solo la Puglia (e il primo passo nazionale).
- Nessun cliente contattato (escluso dalle regole).

## Classifica delle coppie che passano il filtro 1

**Nessuna passa in pieno.** In ordine, con la condizione:

1. **Coppia A - unified API + gestionali dei commercialisti italiani:** passa **solo se** si ottiene un contratto di
   partner con TeamSystem o Zucchetti; la prova che oggi il collegamento diretto passa dai partner c'è [Z1047 r.220;
   Z1010 r.436; Z1012], la prova che noi possiamo averlo no. Prodotto da milioni di riferimento: Plaid (stima Sacra
   [Z1026]); disponibilità a pagare: 102-780 $ per cliente collegato all'anno ai listini Apideck e Merge [Z1050,
   Z1051].
2. **Coppia C - Redox + FSE 2.0:** passa il filtro 1 in modo debole (accreditamento regione per regione, mesi), ma
   cade al punto 2: nessun ricavo provato del prodotto da copiare.
3. Coppia B (PSD2) e Scheda 0 (connettori generici): cadono al filtro 1 (licenza affittabile [Z1024 r.403];
   connettori = codice [Z1019 r.614-617]).
