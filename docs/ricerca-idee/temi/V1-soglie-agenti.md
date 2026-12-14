# V1 - "La soglia che crolla": pratiche piccole che nessuno fa, fatte da un agente

Ricerca del 14/12/2026, giro "OLIX da zero" (senza memo). Metodo: `istruzioni-ricercatori.md`.

**Aggiornata il 14/12/2026 dopo la revisione esterna** (`revisione-V-giro1.md`; risposta punto per punto in
`risposta-revisione-V-giro1.md`). Cambiano: valore delle domande IVA (da 3,3 a ~4,2-4,5 mld, anno 2016), peso della
"coda" (3-7%, non 10%), motivo "troppo piccoli" (= sotto il minimo di legge; il costo è l'8%), pareggio (54-190 €),
provenienza del 50% di VAT IT. Nuovi calcoli: `calcoli/V1_correzioni.py` (`.out`), secondo modo
`calcoli/V1_correzioni.awk` (`_awk.out`). Nuove fonti: V4001 (VAT IT, pagina CAA), V4002 (fiscoetasse 2010, delegati).

**Aggiornata di nuovo il 14/12/2026 dopo la revisione giro 2** (`revisione-V-giro2.md`; risposta in
`risposta-revisione-V-giro2.md`). Cambiano: le percentuali VAT IT sono di pagine per clienti **extra-UE** (aggiunta una
terza pagina, Booking.com for Business, RK004); valore delle domande **3,1-4,7 mld** (la fonte ha più livelli
incoerenti); coda **2-11%**; C e D hanno un solo metodo. Calcoli nuovi: `calcoli/V1_giro2.py` (`.out`), secondo modo
`calcoli/V1_giro2.awk` (`_awk.out`).

## Fonti

**Lette per intero (24):** V1001, V1002, V1003, V1004, V1005, V1007, V1008, V1009, V1010, V1012, V1013, V1014,
V1015, V1016, V1019, V1020, V1022, V1027, V1029, V1030, V1031, V1032, V1033, V1034.

**Lette in parte (3):** V1006 (rapporto finale UE sui rimborsi IVA, 92.000 parole: letti indice, tabella 6, sezioni
5.1.2, 5.1.3 parte finale, 5.1.8); V1017 (appendice statistica AGCOM 2026: solo tabelle sulle controversie);
V1011 (articolo a pagamento: letto solo l'estratto libero).

**Bloccate (6):** V1018 (vuota), V1021 (Camera, 403), V1023 (traveldailynews, 403), V1024 (theflightclub, 403),
V1025 (airadvisor, 403), V1026 (roomex, 403).

Calcoli: `docs/ricerca-idee/calcoli/V1_soglie.py` (uscita `V1_soglie.out`), rifatti in modo indipendente con
`V1_soglie.awk` (uscita `V1_soglie_awk.out`). I risultati coincidono (differenze sotto il 5%, spiegate sotto).

## Il quadro in breve

- La soglia esiste davvero e si vede scritta nei contratti e nelle norme:
  - nei contratti: l'agenzia VAT IT chiede **minimo 200 sterline a invio** e si riserva di **non lavorare sotto una
    soglia decisa da lei** [fonte: V1022, condizioni generali]; la commissione "standard" dichiarata da VAT IT è
    **50%** in una pagina per un'associazione di Singapore [fonte: V1014 r.162] e **35%** ("normal rate") in una
    pagina per operatori aerei USA "Part 91" [fonte: V4001 r.155-160]: numeri del venditore, per clienti **extra-UE**
    (rimborsi a non UE, non domande 2008/9/CE di PMI UE). Una terza pagina, per i clienti di Booking.com for Business
    (globale), fa l'esempio "if our standard fee is 30%" [fonte: RK004 r.166]. Tariffa VAT IT per una PMI UE: **non
    verificata**. Il minimo di 200 sterline invece è nelle condizioni generali [fonte: V1022 r.56].
    Lo studio UE dà per le agenzie il **5-25%** (campioni piccoli, Grecia e Polonia) [fonte: V1006 r.5122-5126];
  - nelle norme: la direttiva UE mette un minimo di **50 euro** (domanda annuale) e **400 euro** (trimestrale)
    [fonte: V1002]; in Italia il risarcimento del corriere per merce persa è al massimo **1 euro al kg** nei trasporti
    nazionali [fonte: V1034].
- I soldi lasciati sul tavolo, con dati ufficiali:
  - compensazioni voli EU261: circa **1,95 miliardi di euro l'anno** dovuti e non pagati. È una **previsione** dello
    studio per la Commissione costruita col tasso di richiesta del 2018 (38%); la stessa fonte stima oggi il 45-50%,
    quindi il non pagato è più basso [fonte: V1005 r.72, r.222, r.323-334; calcolo B1];
  - assicurazioni sanitarie USA: meno dell'**1%** delle richieste rifiutate viene contestato [fonte: V1004].
- Il modello "agente + percentuale del recuperato" è già normale e già finanziato:
  - Chargeflow: 25% sulle contestazioni vinte, 15.000-20.000 commercianti, round da 35 milioni di dollari
    [fonte: V1019, V1020];
  - Opereit (reclami ai corrieri, Spagna, 2,5 milioni di dollari) [fonte: V1030];
  - AppZen (agenti per il recupero IVA, disponibili da gennaio 2027; comunicato del venditore, "for enterprises")
    [fonte: V1013 r.10];
  - Rivvun e Lawvek (crediti e sconti dei fornitori) [fonte: V1031, V1033].
- Non ho trovato una norma UE o italiana che vieti a un software (o a una società delegata) di presentare le domande
  di rimborso IVA estera. I limiti veri sono altri: in alcuni Paesi solo una persona fisica può entrare nel portale, e
  in Austria serve un consulente locale [fonte: V1001]. Nel processo tributario, sopra i 3.000 euro serve un
  difensore abilitato [fonte: V1029].

---

## Idea 1 - Agente che recupera l'IVA estera UE anche sulle domande piccole

**Cosa vendiamo e a chi:** un agente software che prende le fatture estere di una PMI (viaggi, fiere, carburante,
pedaggi), prepara e invia la domanda di rimborso IVA (direttiva 2008/9/CE) e risponde alle richieste del fisco
estero. Clienti: PMI e studi commercialisti europei, prima di tutto in Italia. Pagamento: percentuale del rimborso
incassato.

### Le 5 caratteristiche OLIX

1. **Grande collo di bottiglia: in parte.**
   - L'ostacolo è il costo fisso di una pratica, che è lo stesso per 50 o per 5.000 euro:
     - preparare una domanda costa 2-5 ore [fonte: V1006];
     - circa il 70% delle imprese riceve "spesso o quasi sempre" richieste di informazioni in più [fonte: V1006
       r.828-829]. **Ma** la stessa pagina dice che il fisco ha interrogato solo il **9%** delle domande del 2016, e
       che la domanda interrogata vale in media 23.400 € (cioè il fisco interroga soprattutto le domande grandi)
       [fonte: V1006 r.818-821]. Le due fonti si contraddicono; la fonte stessa lo nota (r.825-827);
     - la traduzione giurata chiesta dalla Polonia costa più del rimborso, per le domande piccole [fonte: V1001];
     - gli agenti stessi dicono che i costi di traduzione possono rendere "non economica" una domanda [fonte: V1006
       r.5274-5275, r.12451-12455];
     - le imprese dicono che per le domande piccole il numero di richieste di informazioni è tale che "non è
       commercialmente conveniente" rispondere [fonte: V1006 r.14833-14835].
   - Stripe scrive che con 15.000 dollari di IVA recuperabile fare tutto in casa "probabilmente non conviene"
     [fonte: V1015].
   - Lo chiamo "in parte" perché è un collo di bottiglia dentro un settore, non una risorsa che blocca un'industria
     intera.
2. **Architettura alternativa: sì.**
   - Oggi la pratica si fa in tre modi: a mano in azienda, con un'agenzia a commissione (persone più software), oppure
     con strumenti dentro le note spese delle grandi aziende (VATBox in Concur) [fonte: V1007].
   - Noi proponiamo un agente che fa la pratica intera: domanda, risposte alle richieste di informazioni nella lingua
     locale, ricorso. Non si mette un'ora di esperto su ogni domanda.
3. **Vantaggio strutturale: in parte.**
   - Toglie la dipendenza dalle ore dell'esperto, e quindi dal minimo fisso.
   - Non toglie la dipendenza dai portali nazionali né dalle loro regole sulle deleghe [fonte: V1001].
4. **Mercato grande e già pagante: sì per il mercato, in parte per la "coda".**
   - **Valore delle domande (corretto).** La fonte non dà un totale "presentato". Dà:
     - **4,2 miliardi di euro approvati** nel 2016 (EU-26, senza Germania e Regno Unito), pari al **93,6%** del valore
       trattato [fonte: V1006 r.6494-6496] → valore trattato ≈ 4,2 / 0,936 = **4,49 miliardi** [calcolo
       V1_correzioni A2];
     - secondo modo, per esito: 629.000 approvate × ~7.000 € + 40.000 respinte × ~7.700 € = **4,71 miliardi**
       [fonte: V1006 r.6416-6417, r.6535-6536, r.6542-6543; calcolo V1_correzioni.awk A bis]. **Attenzione (giro 2):**
       i conteggi sono EU-26, le medie EU-25 (senza Austria e Germania, V1006 r.6530-6532): basi diverse;
     - il mio vecchio calcolo (670.157 domande × 4.900 € di media) dava 3,28 miliardi: la media 4.900 € è di sole 20
       amministrazioni [fonte: V1006 r.4078-4083] e sta sotto la media implicita del trattato (6.707 €); il metodo
       sta il 22% **sotto il solo approvato**. **Corretto (giro 2):** non lo ritiro del tutto. La stessa fonte dà un
       altro livello: le 3 agenzie fanno 71,7 M€ = 2,3% del valore EU-28 → **3,12 mld** [fonte: V1006 r.4888-4889,
       r.7447; calcolo V1_giro2 E]. Per un'altra strada (numero EU-28 = 30.000 / 4,4% × media 5.900-7.000 €) vengono
       4,0-4,8 mld [V1_giro2.awk]. La fonte è **incoerente** fra le tabelle: il valore 2016 sta fra **3,1 e 4,7 mld**,
       a seconda della tabella.
     - **Contraddizione della fonte:** nella sintesi scrive "695,000 claims amounting to EUR 109.4 million" [fonte:
       V1006 r.758-759]: sono 157 € a domanda, 31 volte meno della media del resto del rapporto. La sintesi è
       incoerente; uso i numeri del capitolo 5 (approvato e trattato).
     - Sono dati del **2016** (10 anni fa) e senza la Germania. Non sono "l'anno" di oggi.
   - In 15 Paesi su 19 più di metà delle domande è sotto i 1.000 euro; in 6 su 19 più di due terzi [fonte: V1006
     r.4270-4272]. In Slovenia queste domande sono il 57% del numero ma solo il 9% del valore [fonte: V1006
     r.4321-4324]; ma la Slovenia è il caso **meno** concentrato: nella maggior parte dei Paesi le domande sopra i
     30.000 € fanno più di metà del valore [fonte: V1006 r.4331-4336, r.3945-3946].
   - Le agenzie esistono e prendono dal 5-10% al 20-25% [fonte: V1006 r.5122-5126, campioni di 6 e 21 imprese].
     VAT IT dichiara 50% "standard" (40% scontato) in una pagina per Singapore [fonte: V1014 r.162] e 35% "normal
     rate" in una per operatori aerei USA [fonte: V4001 r.155-160]: clienti extra-UE; esempio 30% per Booking.com for
     Business [RK004 r.166]. Il minimo di 200 sterline è nelle condizioni generali [fonte: V1022 r.56].
5. **Nuova economia: in parte (calcolo corretto).**
   - Con un'agenzia che ha un **minimo fisso** (VAT IT: 200 sterline, condizioni generali, cambio ipotizzato 1,15 =
     230 €), al 30%, 35% o 50% (le percentuali sono di pagine extra-UE; il minimo no). Sotto 460-767 € di IVA pesa il
     minimo, non la percentuale [calcolo V1_giro2 F]; quindi su queste domande il risultato **non dipende** dalla
     percentuale non verificata:
     - su una domanda da 100 euro il cliente non incassa nulla;
     - su una da 250 euro incassa 20 euro [calcolo A3, A6; V1_correzioni D].
   - Con un agente al 20% e un costo ipotizzato di 10 euro a domanda (non verificato), **più** il costo delle
     risposte alle richieste di informazioni (10-40 € l'una, ipotesi), il pareggio va da **54-68 €** (se le richieste
     sono il 9% delle domande, dato del fisco) a **85-190 €** (se sono il 70%, dato delle imprese) [calcolo
     V1_correzioni C; il `.awk` "euro per euro" è la stessa formula, un controllo numerico, **non** un secondo modo:
     per il pareggio c'è un solo metodo]. Il mio vecchio "50 €" non contava le risposte.
     A favore: il fisco interroga soprattutto le domande grandi (media 23.400 €) [fonte: V1006 r.820-821].
   - **Contro un'agenzia senza minimo** il vantaggio sparisce: un'agenzia al 5-10% lascia al cliente **più** di noi
     al 20% a ogni importo; contro un'agenzia al 25% siamo meglio di poco (su 250 €: 200 contro 188)
     [calcolo V1_correzioni D; il `.awk` D è la stessa formula: un solo metodo]. Lo spazio "nuovo" è quindi solo dove
     c'è un minimo fisso (dato generale, V1022 r.56) o dove l'agenzia
     rifiuta le domande piccole (VAT IT: "minimum threshold" a sua discrezione, V1022 r.94-98).
   - Manca il costo per acquisire un cliente: non calcolato.

### Regola severa (basta una configurazione?)

- No, perché non c'è un software del cliente da "configurare". La pratica comprende:
  - leggere fatture in lingue diverse;
  - applicare regole diverse per ogni Paese (spese non rimborsabili, codici 1-10);
  - rispondere entro un mese alle richieste del fisco [fonte: V1002, V1010].
- Le soluzioni che esistono sono aggiunte per grandi aziende (Concur/VATBox, AppZen "per enterprise"), oppure servizi
  fatti da persone [fonte: V1007, V1013]. Una PMI senza Concur non ha niente da accendere.
- Avvocato del diavolo: AppZen e VAT IT ("eezi") stanno già mettendo agenti sopra i sistemi di note spese. Per i
  loro clienti grandi potrebbe davvero diventare "una funzione da accendere". ("eezi" l'ho visto solo nel titolo di
  un risultato di ricerca: pagina non letta, non verificato.)

### (1) Chi lo vende già

- **VAT IT** (numeri del venditore):
  - commissione 50% "standard" e 40% scontato nella pagina per AutomationSG, Singapore [fonte: V1014 r.162];
    35% "normal rate" e 27,5% scontato nella pagina per la Corporate Aircraft Association [fonte: V4001 r.160];
  - minimo 200 sterline a invio [fonte: V1022 r.56];
  - si tiene gli interessi pagati dal fisco [fonte: V1022].
- **AppZen:** "VAT Reclaim Agents", con l'80% o più del lavoro automatico, disponibili da gennaio 2027; comunicato
  del venditore, rivolto alle "enterprises" [fonte: V1013 r.10].
- **Taxually:** dichiara "20,000+ companies" e pubblica una guida ai rimborsi IVA UE [fonte: R6009 r.6, r.49-72,
  venditore]. Se offre un servizio di rimborso e a che prezzo: non verificato.
- **Le agenzie servono già le domande piccole:** la domanda media presentata da 3 agenzie vale 2.400 €, meno della
  media generale; lo studio conclude che le imprese usano le agenzie "for low value, high volume claims" [fonte:
  V1006 r.3598-3605, r.7360-7365]. Questo indebolisce l'idea che le domande piccole non le faccia nessuno.
- **SAP Concur con VATBox:** dentro le note spese [fonte: V1007].
- **Agenzie dello studio UE:** 3 agenzie da sole hanno presentato 30.000 domande (71,7 milioni di euro). Il loro
  tasso di rifiuto è del 3,1%, contro il 6% medio [fonte: V1006].
- In Italia lo fanno anche i commercialisti [fonte: V1010].
- Soldi raccolti dai concorrenti: non trovati nelle pagine lette.

### (2) I clienti se lo fanno in casa?

- Sì, molti:
  - il 71% delle imprese che fa le domande da sola ha un software di supporto [fonte: V1006];
  - solo il 29% delle 304 imprese intervistate usa un'agenzia [fonte: V1006].
- **Corretto.** Fra le 26 imprese che non hanno mai fatto domanda [fonte: V1006 r.5335-5336]: il 54% non aveva IVA
  estera, il 30% aveva importi "too small **to be eligible**", cioè sotto il minimo di legge (50/400 €, V1002); la
  fonte conclude "simply not eligible" [fonte: V1006 r.5343-5350]. Quelle imprese **non** sono clienti possibili.
  Il 12% temeva un controllo fiscale; solo l'**8%** dice che chiedere il rimborso "costa troppo" [fonte: V1006
  r.5353-5357, r.778-780], cioè circa 2 imprese su 26. Il mio vecchio testo leggeva il 30% come "troppo piccoli per
  valerne la pena": era sbagliato.
- La prova del "costo fisso che blocca le domande piccole" resta quindi **debole e qualitativa**: 8% di 26 risposte,
  più le frasi su traduzioni e richieste di informazioni citate al punto 1 (V1006 r.5274-5275, r.12451-12455,
  r.14833-14835). Nessun numero dice quanta IVA non viene chiesta.

### (3) Chi paga e quanto

- Firma il responsabile amministrativo della PMI, oppure lo studio commercialista che rivende il servizio.
- Valore per cliente [deduzione]: una PMI con 1.000-5.000 euro di IVA estera all'anno, al 20%, porta 200-1.000 euro
  all'anno. È poco per cliente. Il costo per acquisire un cliente può uccidere l'idea, se non si passa da canali come
  commercialisti, carte carburante o app note spese.
- Tetto teorico [deduzione]: il 20% di 4,2-4,5 miliardi (2016) è 0,84-0,90 miliardi di euro l'anno, se **tutte** le
  domande passassero da agenti al 20%. Non è un mercato raggiungibile: le domande grandi le fanno già agenzie e
  imprese.
- **La "coda" sotto i 1.000 euro (corretto):** stimata dal numero di domande (50-67% delle 670.157) × un valore medio
  ipotizzato di 300-500 € vale **101-225 milioni di euro, cioè il 3-7% di 3,28 mld o il 2-5% di 4,49 mld**; il tetto
  (tutte a 1.000 €) è 449 M = 10% del trattato [calcolo V1_correzioni B]. Secondo modo: col rapporto misurato in
  Slovenia (9% del valore / 57% del numero) viene 8-11%, ma è una stima **alta** perché la Slovenia è il caso meno
  concentrato; con fasce da 50 a 1.000 € (ipotesi) viene 2-3% [calcolo V1_correzioni.awk B1, B2]. Il mio vecchio
  "circa 10%" era il tetto, non il caso centrale.
- Al 20%, la coda vale **20-45 milioni di euro l'anno di commissioni in tutta l'EU-26**, se le prendessimo tutte. E
  sono domande **già presentate**: non soldi lasciati sul tavolo.
- **Non verificato:** quanta IVA estera non viene mai chiesta. Non ho trovato un dato ufficiale. Lo studio UE misura
  solo le domande presentate.

### (4) Difendibile contro "lo rifaccio con Claude e open source"?

- In parte:
  - la parte che si copia facilmente è leggere le fatture;
  - la parte che non si copia subito è la memoria di cosa respinge ogni fisco: Germania, Polonia e Italia respingono
    per motivi formali [fonte: V1001];
  - pesano anche le deleghe già depositate nei portali e le risposte entro un mese in 26 lingue.
- Il vantaggio dura poco se AppZen scende verso le PMI.

### Legge: un software può fare la pratica?

- La direttiva chiede solo che la domanda sia elettronica e passi dal portale del Paese dove l'impresa ha sede
  [fonte: V1002].
- Lo studio UE dice che tutti i Paesi accettano agenti con procura [fonte: V1006]. Però le segnalazioni raccolte dalla
  stessa Commissione dicono che, nel 2019:
  - Estonia, Finlandia e Polonia davano accesso al portale solo a persone fisiche;
  - l'Austria chiedeva un consulente IVA locale [fonte: V1001].
- In Italia la domanda si invia in tre modi:
  - dall'impresa;
  - da incaricati Entratel (commercialisti, CAF);
  - da "soggetti delegati in possesso di adeguata capacità tecnica, economica, finanziaria e organizzativa"
    [fonte: V1012].
  Questa è la descrizione di una fonte secondaria del 2018. Una seconda fonte secondaria (fiscoetasse, 8/9/2010)
  dice la stessa cosa, ma per i "soggetti **non residenti**, delegati da contribuenti italiani" [fonte: V4002
  r.179]. Non ho letto il provvedimento originale del 1/4/2010 (prot. 53471; cercato di nuovo il 14/12/2026, non
  trovato): **non verificato** sul testo. Se il requisito vale anche per noi, è una barriera per un fondatore solo.
  Via d'uscita da verificare: la PMI (o il suo commercialista Entratel) invia, noi prepariamo la domanda.
- Non serve un professionista abilitato per la domanda. Serve per il ricorso in giudizio sopra i 3.000 euro, nel
  processo tributario italiano [fonte: V1029].

### Prova che decide

- Prendere le fatture estere vere di 3-5 PMI italiane (2025) e misurare tre cose:
  - quanti euro di IVA sono rimborsabili;
  - quanti di questi sono sotto la soglia delle agenzie;
  - quante fatture l'agente classifica giusto, confrontato con un controllo fatto a mano.
- Costo: zero in soldi. Gira su una macchina Linux da 4 CPU e 16 GB (estrazione testo da PDF più modello via API).
- Serve però avere fatture vere: senza clienti pilota si può fare solo su fatture di prova, e non dice nulla sul
  valore.

### Esito: candidato debole (resta il più vicino all'obiettivo dentro il tema V1)

- Cosa regge, con fonte: il mercato delle domande esiste ed è misurato (circa 4,2 miliardi di euro approvati nel
  2016, EU-26 senza Germania, V1006 r.6494-6496; 3,1-4,7 mld a seconda della tabella, fonte incoerente); una soglia fissa esiste in almeno un contratto (200 sterline di
  minimo VAT IT, V1022 r.56); la legge non chiede un professionista per la domanda; il pagamento a percentuale è
  normale.
- Cosa è stato corretto dopo la revisione: il "costo fisso che blocca" ha solo una prova debole (8% di 26 risposte);
  la coda sotto 1.000 € vale il **2-11%** (11% è l'unico rapporto misurato, Slovenia, ed è alto perché la Slovenia è il
  caso meno concentrato; il 2-7% viene da ipotesi sul valore medio) e oggi è già presentata, in buona parte proprio
  tramite agenzie; contro un'agenzia al 5-10% senza minimo non diamo un vantaggio al cliente; le percentuali VAT IT
  vengono da pagine per clienti extra-UE (il minimo di 200 sterline no).
- Per arrivare a "forte" servono tre numeri, tutti misurabili:
  - quanta IVA estera **non chiesta** ha una PMI tipo (prova sopra: è il dato che decide);
  - quante PMI oggi usano un'agenzia con minimo fisso o vengono rifiutate sotto soglia;
  - un canale che porti molti clienti piccoli a costo basso (commercialisti, carte carburante, note spese).
- Rischio vero: AppZen e VAT IT mettono agenti dentro i sistemi di note spese.

---

## Idea 2 - Compensazioni EU261 recuperate per le aziende (voli di lavoro)

**Cosa vendiamo e a chi:** un agente che controlla i voli di lavoro dei dipendenti e chiede la compensazione (250,
400 o 600 euro) alle compagnie aeree. Clienti: aziende e agenzie di viaggio d'affari. Pagamento: percentuale.

### Le 5 caratteristiche OLIX

1. **Collo di bottiglia: in parte.** Nel 2018 solo il 38% dei passeggeri con diritto chiedeva la compensazione. La
   Commissione nel 2026 stima il 45-50% [fonte: V1005]. I dati delle agenzie di reclamo dicono il 22% [fonte: V1003].
2. **Architettura alternativa: no.** Gli agenti software esistono già: è un mercato "maturo" di studi legali e
   società tecnologiche che usano l'IA [fonte: V1027].
3. **Vantaggio strutturale: no.**
4. **Mercato grande: sì.**
   - Dovuto e non pagato: circa **1,95 miliardi di euro l'anno** (100% delle domande: 4.362 milioni; scenario
     attuale: 2.410 milioni) [fonte: V1005; calcolo B1]. Il secondo metodo, per passeggero, dà 1,96 miliardi
     [calcolo B1bis]. È una previsione fatta col tasso di richiesta 2018 (38%); con il 45-50% stimato oggi dalla
     stessa fonte il non pagato è minore [fonte: V1005 r.72, r.222]. Il verdetto (scartato) non cambia.
   - Le domande sono 2,5-3,5 milioni l'anno. Le commissioni vanno dal 20% al 35%, più il 10-15% se si va in causa
     [fonte: V1027].
   - **Non verificato:** quanta parte dei soldi riguarda viaggi di lavoro.
5. **Nuova economia: no.** La soglia è già crollata: le agenzie lavorano anche su 250 euro.

### Regola severa

- Le agenzie di viaggio e i loro strumenti già offrono il recupero. Questo l'ho visto solo nei titoli delle pagine,
  che erano bloccate (V1023, V1026): **non verificato**.

### Punti chiave

- **Legge.** Il diritto è del passeggero, non dell'azienda che paga il biglietto. Questo lo dicono guide commerciali
  che non ho potuto leggere (bloccate): **non verificato** su una norma o una sentenza.
- **Riforma.** L'accordo del 15/6/2026 conferma le soglie (3 ore; 250, 400 o 600 euro) [fonte: V1009]. Però dal 2027
  le compagnie dovranno:
  - avvisare il passeggero entro 96 ore su come chiedere [fonte: V1009, V1008];
  - pagare o rispondere entro 30 giorni [fonte: V1008].
  Il modulo precompilato è stato respinto [fonte: V1008].
- **(1) Concorrenti:** AirHelp, Flightright e molte società di "legal tech" [fonte: V1027, V1003].
- **(2) In casa:** sì, il passeggero può chiedere da solo, e dal 2027 sarà guidato dalla compagnia.
- **(3) Chi paga:** l'azienda solo se ha un accordo con il dipendente. Non verificato.
- **(4) Difendibile:** no.

**Prova che decide:** non la propongo come idea a sé.

**Esito: scartato come idea autonoma.**
- Prove: il mercato è pieno di agenzie dal 20% al 35% [fonte: V1027], la soglia è già bassa, e la riforma 2027 sposta
  il lavoro sulla compagnia [fonte: V1008, V1009].
- Può diventare una funzione dentro l'idea 1: stesso cliente, stesse spese di viaggio.

---

## Idea 3 - Reclami e conciliazioni su luce, gas e telefono per micro imprese (Italia)

**Cosa vendiamo e a chi:** un agente che legge le bollette delle micro imprese, trova errori e indennizzi dovuti, fa
il reclamo e poi la conciliazione gratuita (ARERA, ConciliaWeb). Pagamento: percentuale.

### Le 5 caratteristiche OLIX

1. **Collo di bottiglia: no.** La conciliazione è gratuita, e il 34% delle domande ARERA è presentato dal cliente da
   solo [fonte: V1016].
2. **Architettura alternativa: sì** (agente invece di associazione o consulente).
3. **Vantaggio strutturale: in parte.**
4. **Mercato grande: no.**
   - ARERA 2025: 30.235 domande e **25,4 milioni di euro** recuperati. Di queste domande, 6.406 vengono da clienti non
     domestici [fonte: V1016].
   - Telefonia 2025: 4,85 milioni di euro dai Co.re.com e 0,36 milioni dall'AGCOM [fonte: V1017].
   - Al 20%, il totale delle commissioni sarebbe circa **6 milioni di euro l'anno** [calcolo C3].
   - ARERA stessa dice che la sua cifra è sottostimata [fonte: V1016].
5. **Nuova economia: in parte.** In media si recuperano 1.639 euro per ogni procedura conclusa bene [calcolo C1].

### Regola severa

- Non si tratta di configurare qualcosa. Ma l'ostacolo non è nemmeno il costo dell'esperto: la procedura è già
  gratuita e online.

### Punti chiave

- **Legge:** le deleghe sono già normali. Il 42% delle domande ARERA è presentato da "altri delegati" e il 24% da
  associazioni dei consumatori [fonte: V1016].
- **(1) Concorrenti:** associazioni e delegati, che presentano il 66% delle domande [fonte: V1016].
- **(2) In casa:** il 34% delle domande è presentato dal cliente da solo [fonte: V1016].
- **(3) Chi paga:** circa 30 milioni di euro recuperati ogni anno [fonte: V1016, V1017].
- **(4) Difendibile:** no.

**Esito: scartato.** Il mercato misurato con dati ufficiali è piccolo (circa 30 milioni di euro recuperati l'anno,
circa 6 milioni di commissioni) e le deleghe sono già diffuse [fonte: V1016, V1017; calcolo C1-C3]. Non escludo che il
"non reclamato" sia molto più grande: non ho trovato dati.

---

## Idea 4 - Reclami ai corrieri e controllo delle fatture di trasporto per e-commerce

**Cosa vendiamo e a chi:** un agente che controlla le fatture dei corrieri (sovrapprezzi, supplementi sbagliati) e fa
i reclami per pacchi persi o danneggiati. Clienti: e-commerce europei. Pagamento: percentuale.

### Le 5 caratteristiche OLIX

1. **Collo di bottiglia: in parte.** Secondo Opereit la gestione dei reclami è così manuale che "la maggior parte
   delle aziende" rinuncia e mette la perdita a bilancio. È un'affermazione del venditore [fonte: V1030].
2. **Architettura alternativa: sì.** È proprio quello che fa Opereit: agenti che trovano gli errori e portano il
   reclamo fino alla fine "senza una persona nel giro" [fonte: V1030].
3. **Vantaggio strutturale: in parte.**
4. **Mercato grande: non verificato.** "Più di 1 miliardo di euro l'anno" è una stima del venditore [fonte: V1030].
5. **Nuova economia: in parte.** C'è un limite di legge: in Italia il corriere risponde al massimo con **1 euro al kg**
   per merce persa o rovinata nei trasporti nazionali, salvo dolo o colpa grave [fonte: V1034]. Un pacco da 2 kg vale
   al massimo 2 euro di reclamo, a meno che il contratto dica di più (**non verificato**: le condizioni dei corrieri
   non le ho lette). Le sovrafatturazioni non hanno questo limite.

### Regola severa

- I portali dei corrieri non si "configurano" per farsi rimborsare. Però strumenti di audit delle fatture di trasporto
  esistono: **non verificato** quanto siano diffusi in Europa.

### Punti chiave

- **(1) Concorrenti:** Opereit (Spagna, 2,5 milioni di dollari, investitori Seedcamp e Yellow, cioè i fondatori di
  Glovo). Nel primo controllo, per il marchio Nude Project, ha trovato oltre 200.000 dollari recuperabili
  [fonte: V1030].
- **(2) In casa:** no, a sentire il venditore.
- **(3) Chi paga:** non verificato.
- **(4) Difendibile:** debole, ora che un concorrente europeo finanziato è partito nel 2026.

**Esito: candidato debole.**
- Il concorrente prova che la domanda esiste, e questo non è un motivo di scarto.
- Però per i pacchi in Italia il limite di 1 euro al kg rende piccoli i reclami per perdita [fonte: V1034], e i numeri
  di mercato sono solo del venditore.
- Da guardare solo la parte "sovrafatturazione".

---

## Altri filoni guardati (non schede complete)

- **Contestazioni di addebiti carta (chargeback):**
  - già preso da agenti finanziati: Chargeflow (25% sul vinto, 15.000-20.000 commercianti, 35 milioni di dollari)
    [fonte: V1019, V1020]; Justt compare solo nei risultati di ricerca, non in pagine lette;
  - utile solo come prova che "agente + percentuale" funziona. Scartato per noi.
- **Ricorsi contro le assicurazioni sanitarie USA:**
  - la soglia più netta trovata: 85 milioni di richieste rifiutate, meno dell'1% contestate, e 34% dei ricorsi vinti
    dal paziente (66% confermati) [fonte: V1004];
  - è un mercato USA, regolato, fuori dal nostro perimetro (UE/Italia). Scartato per ora, non per mancanza di soldi.
- **Crediti e sconti dei fornitori nelle grandi aziende:**
  - Rivvun (7,55 milioni di dollari), Lawvek (550.000 dollari), Causa Prima (20 milioni di dollari, agenti che
    negoziano pagamenti tra aziende) [fonte: V1031, V1033, V1032];
  - mercato USA ed enterprise; le cifre totali (2.000 miliardi di dollari) sono proiezioni del venditore
    [fonte: V1031].
- **Ricorsi tributari piccoli (Italia):**
  - fino a 3.000 euro la parte può stare in giudizio senza difensore [fonte: V1029];
  - una ricerca dice che l'articolo è stato abrogato dal 1/1/2026 e spostato nel nuovo testo unico: **non verificato**
    se la soglia è rimasta uguale;
  - non verificato se un servizio pagato a percentuale per preparare il ricorso sia ammesso.

---

## Cosa non ho potuto verificare

- Quanta IVA estera le imprese UE **non** chiedono ogni anno: nessun dato ufficiale trovato. Il dato UE (V1006)
  riguarda il 2016 e solo le domande presentate.
- Il testo originale del provvedimento dell'Agenzia delle Entrate del 1/4/2010 sui "soggetti delegati": l'ho letto
  solo riassunto in una fonte del 2018 (V1012).
- Se Estonia, Finlandia e Polonia danno ancora accesso al portale solo a persone fisiche (dato del 2019, V1001).
- Il cambio sterlina/euro usato nel calcolo (1,15), il costo orario di 40 euro e il costo dell'agente di 10 euro a
  domanda: sono ipotesi.
- Quanta parte delle compensazioni EU261 riguarda viaggi di lavoro, e chi ne è titolare (dipendente o azienda): le
  pagine che ne parlavano erano bloccate.
- La cifra di 240 milioni di euro recuperati da VAT IT in un anno: compare solo nel riassunto di una ricerca, non
  nelle pagine lette. Non la uso.
- Dove è finita la soglia dei 3.000 euro del processo tributario dopo il 2026.
- Il "miliardo" di Opereit e i "2.000 miliardi" di Rivvun: numeri dei venditori.
- Differenze tra metodi:
  - A1 (vecchio): 3,28 miliardi contro 3,12 (+5%). Il secondo metodo (A1bis) mescola la quota degli agenti sul
    totale **EU-28** (2,3%, V1006 r.4889) con il numero **EU-26** (4,5%, r.7449): basi diverse, controllo debole.
    Superato da V1_correzioni (trattato 4,49 mld; per esito 4,71 mld);
  - B1: 1,95 miliardi contro 1,96, per arrotondamento dei valori per passeggero;
  - V1_correzioni C: pareggio 54,5 € (Python) contro 55 € (awk, ricerca a euro interi).
  - **Giro 2:** C e D (pareggio, confronto con le agenzie) sono definizioni (costo / 0,2; importo meno commissione):
    **un solo metodo**; l'awk è un controllo numerico, non un secondo modo indipendente. Le tariffe VAT IT del
    calcolo D vengono da pagine per clienti extra-UE (V4001, V1014; esempio 30% in RK004): per PMI UE non verificate.
- Il costo delle risposte alle richieste di informazioni (10-40 €) e il valore medio delle domande sotto 1.000 €
  (300-500 €): ipotesi mie, non verificate.
- Se Taxually offre un servizio di rimborso IVA UE e a che prezzo; cosa fa "eezi" di VAT IT.
