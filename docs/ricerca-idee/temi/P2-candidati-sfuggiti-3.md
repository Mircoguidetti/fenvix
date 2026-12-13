# P2 - Candidati sfuggiti, terza passata (giro 11)

Ricercatore: prefisso P2. Data: 13/12/2026 (notte). Stato: **passata da gstack plan-ceo-review e dal revisore esterno** nel giro del memo (vedi "Revisione
dell'aggiornamento del giro 11" in `docs/memos/ricerca-prodotto-14-12.md`).

## Cosa ha verificato / cosa NON ha verificato

- **Pagine lette per intero (31):** P2001, P2002, P2003, P2004, P2005, P2006, P2007, P2008, P2009, P2014, P2016,
  P2017, P2018, P2019, P2020, P2021, P2022, P2023, P2025, P2027, P2031, P2032, P2035, P2036, P2038, P2040, P2042,
  P2045, P2053, P2055, P2058.
  Nota onesta sul metodo: per le pagine HTML con menu lunghi (P2009, P2018, P2019, P2021, P2022, P2025, P2031, P2032,
  P2035, P2038, P2055) ho letto tutto il testo togliendo solo le righe brevi (voci di menu, sotto 25-60 caratteri),
  come aveva fatto N3; i PDF e le altre pagine li ho letti interi.
- **Usata ma non classificata dal ricercatore (aggiunto dopo la revisione):** P2048 (dati sui dazi, usata per i 30,7 mld).
- **Lette in parte (7, corretto dopo la revisione: era 10):** P2012 (Quotidianopiù, muro a pagamento dopo il primo paragrafo), P2024 (stesso documento
  di P2023 in portoghese, letta la prima parte), P2033 (Sendcloud, lette le prime ~90 righe lunghe), P2039 (specifiche
  AdE dei servizi massivi, lette le parti descrittive e i limiti, saltate le tabelle dei tracciati), P2050 (ISTAT
  commercio estero dicembre 2025: cercati solo i dati extra-UE, non letta intera), P2054 (KPMG, lette le prime 5
  pagine), P2057 (sentenza C-206/24, letta la parte sul termine di tre anni).
- **Bloccate o vuote (19):** P2010 (404), P2011 (403), P2013 (403), P2015 (pagina scaduta), P2026 (404), P2028 (pagina
  vuota), P2029 (403), P2030 (403), P2034 (403), P2037 (nessuna risposta), P2041 (403), P2043 (403), P2044 (403),
  P2047 (403), P2051 (vuota), P2052 (vuota), P2056 (404), P2059 (403), P2060 (404).
- **Scaricate e non lette:** P2046 (censimento ISTAT, 2.495 righe), P2049 (bilancio UE su EUR-Lex, 5.724 righe).
- **Ricerche WebSearch usate:** 23 su 40.
- **Calcoli:** `calcoli/P2_recupero_fatture.py` e `.awk` (uscite `.py.out`, `.awk.out`, stessi numeri);
  `calcoli/P2_dazi_preferenze.py` e `.awk` (stessi numeri, una differenza di arrotondamento 26,3 contro 26,2 k).
- **NON verificato:**
  - che il file XML della fattura elettronica italiana contenga sempre le righe con prezzo unitario e codice articolo
    in modo utile al confronto (è una mia deduzione: la specifica FatturaPA non l'ho letta in questo giro);
  - quante aziende medie italiane ci sono (letto solo il numero delle grandi, 4.752 [P2045]) e quanto spendono in
    fornitori: la spesa del cliente tipo è un'ipotesi;
  - se in Italia qualcuno vende il recovery audit a percentuale alle aziende medie (cercato due volte: trovati solo
    recupero crediti e consulenti di riduzione costi a success fee);
  - la quota di preferenze daziarie non usate dagli importatori **italiani** (trovati solo dati UE e per partner);
  - il testo degli articoli del Codice doganale dell'Unione sul rimborso (art. 116-121): il termine di tre anni l'ho
    letto per il codice precedente (art. 236 CDC, in P2057) e lo uso come ipotesi;
  - se gli importatori pagherebbero una percentuale (nessun contatto, come da istruzioni).

## Cosa c'era già nel registro (non riproposto senza fatto nuovo)

- Rete elettrica e allacciamenti dei data center in Europa: tema C (schede 1, 3, 7), M5 (NL, Germania). **Non riproposto.**
- Acqua e raffreddamento: M5 riga I ("non approfondito", hardware). **Non cercato di nuovo**: resta lavoro fisico.
- Crediti d'imposta e incentivi non riscossi: H2 scheda 3, H4 schede 1 e 3, J4, N3 (iperammortamento fuori vincoli).
  **Non riproposto.**
- Revisione delle fatture fornitori (recovery audit): H2 scheda 4, "debole", "da riguardare con la ricerca". **Ripreso
  con fatti nuovi** (candidato A).
- Dazi: J3 (rimborsi USA, caduto per la licenza di broker), M5/N1 (CBAM). **Dazi UE e origine delle merci non c'erano**
  (candidato B).

## Panoramica: tutti gli spunti guardati (avvocato del diavolo, poi difensore)

| Spunto | Verdetto | Perché (fonti) |
|---|---|---|
| **A. Somme pagate in più ai fornitori (recovery audit) per aziende medie italiane, dalle fatture XML dello SdI** | **regge con condizioni** | mercato che paga già a percentuale (20-30% del recuperato) [P2005, P2008]; i grandi servono le aziende più grandi [P2027, P2055]; in Italia tutte le fatture passive sono già in XML e scaricabili da un delegato [P2040, P2039]; contro: Xelix fa l'audit storico gratis ai clienti del suo software [P2007], e con controlli buoni il recupero scende allo 0,05% [P2008]. Scheda A |
| **B. Preferenze daziarie non usate e rimborso dei dazi per importatori italiani** | **debole, regge con condizioni (piccolo per cliente)** | nuovi accordi (Mercosur dal 1/5/2026) [P2022, P2023]; domanda di rimborso digitale ADM dal 1/10/2026, aperta all'operatore e ai suoi delegati [P2058]; contro: all'import l'UE usa già il 90% delle preferenze [P2001]; a noi da 1,9 a 810 k€ per cliente secondo le ipotesi, 31 k€ una volta e 10 k€ l'anno nel caso tipo (calcolo). Scheda B |
| Spedizioni: rimborsi dai corrieri (parcel audit) | debole | mercato pieno e a percentuale (LateShipment 35% del recuperato [P2032]); in Europa la copertura dei corrieri la ha già Sendcloud, 30.000 clienti (numero del venditore) [P2033] |
| Energia nelle telecomunicazioni | debole | energia 15-20% dei costi operativi, 75-80% nella rete radio; il risparmio del 20-30% lo danno i fornitori degli apparati (Huawei "0 bit 0 watt") [P2035]: è dentro l'hardware, non un software esterno |
| Carenza di infermieri e turni | debole | la carenza è di persone e stipendi (0,94 volte il salario medio contro 1,2 OCSE; 360mila infermieri SSN) [P2036]; compra il servizio sanitario pubblico, a gara: non è un modello a percentuale del risparmio [deduzione] |
| Assicurazioni (sinistri, perdite di redditività) | debole | compratori grandi e regolati; startup specializzate con anni di dati (Soteris 8 M$ di seed, 5 anni di sviluppo, 100 milioni di proposte valutate) [P2038] |
| Autisti | non approfondito | nessuna pagina letta; nessun fatto nuovo |

---

## A. Recupero delle somme pagate in più ai fornitori, per aziende medie italiane, partendo dalle fatture XML dello SdI

**Cosa vendiamo e a chi (una riga):** a un'azienda italiana media (spesa fornitori 20-200 M€ l'anno) un software che
legge tutte le sue fatture passive XML degli ultimi anni (scaricate dal suo commercialista o da lei, senza toccare il
suo gestionale), trova doppi pagamenti, prezzi saliti senza accordo, note di credito promesse e mai arrivate, e prepara
la richiesta al fornitore; pilot fisso, poi una percentuale di quanto il fornitore restituisce davvero.

**Perché ora (il fatto nuovo rispetto a H2):** il mercato paga già **a percentuale** ("Contingency is the dominant
model", "20 to 30 percent of what is recovered" secondo apexanalytix, "10 to 40 percent" secondo Xelix [P2005]; il
Texas ha pagato il 22,5% [P2008]); e in Italia, unico grande paese UE con la fattura elettronica B2B obbligatoria dal
2019 (che sia l'unico grande paese UE in questa situazione non l'ho verificato), il servizio dell'Agenzia permette "agli operatori Iva e ai loro intermediari delegati di visionare ed effettuare
il download delle fatture elettroniche ... emesse e ricevute" [P2040], anche in blocco tramite un canale accreditato,
fino a 30 partite IVA per richiesta [P2039]. [deduzione] Il dato che negli altri paesi costa un'integrazione con il
gestionale, in Italia è già pronto e uniforme.

### 1. Chi lo vende già

- **apexanalytix**: "$9 billion in overpayments prevented or recovered annually", "We only get paid on what we
  deliver"; analisi su "$3.25 trillion in spend" delle "world's largest companies"; cause principali: doppi pagamenti
  18%, contratti annullati 14%, prezzi 13%, resi 13%, sconti non chiesti 10% [P2004]. Ha un "European Centre of
  Excellence" [P2004]. Prezzo: a percentuale, 20-30% [P2005].
- **PRGX**: "$2B recovered annually for clients across 30+ countries", "33% of the largest Fortune 500 companies"
  [P2027]; ritorno 10 volte per i clienti della distribuzione (numero del venditore) [P2031]; a percentuale, anche
  "fixed-fee-plus-commission" [P2008].
- **Xelix** (Londra): Series B da 160 M$ guidata da Insight Partners; "130+ global customers" (AstraZeneca, BAT, GSK,
  Virgin Atlantic), "$750 billion in spend annually" [P2055]. Vende un abbonamento e fa al cliente un audit storico
  "with no commission" che trova "typically 0.25%–0.5% of annual spend" [P2007]. È il concorrente più pericoloso
  perché toglie la percentuale.
- **Altri** (pagine lette da terzi, Tellius [P2008]): Transparent (Olanda, "no recovery, no fee", copre l'IVA),
  Strategic Audit Solutions, CPRS, Genpact, FlexTecs, Cotiviti, SpendMend, FISCAL, Basware, Coupa, Oversight, AppZen,
  Tellius stessa (prezzo sulla spesa gestita, "replay" di 12 mesi a prezzo fisso). Sentra (agente che legge anche email
  e riunioni) [P2005]. CPRS a percentuale al 100% [P2006].
- **In Italia:** nelle due ricerche fatte non è comparso nessuno che venda il recovery audit alle aziende medie; ci sono
  consulenti di riduzione dei costi pagati a successo (Smart VCO, Verona: "The success fee method" [P2042]; la pagina di
  ERA Italia era bloccata [P2041, P2043]). Non dimostra che manchino: dice che non si vedono.

**Perché i grandi non servono l'azienda media italiana** (regola di Mirko: con prove): i loro clienti dichiarati sono
le aziende più grandi del mondo [P2004, P2027, P2055]; il recupero vale 0,1-0,35% della spesa [P2008], quindi su un
cliente da 50 M€ di spesa sono 50-175 k€ l'anno, e con un lavoro fatto in buona parte da persone (PRGX: "experts are
essential for determining truth" [P2009]) il margine è piccolo [deduzione]. Il Texas mostra il limite: quando gli errori
scendono allo 0,05% la ditta ha detto che il lavoro "was not profitable" [P2008]. Quindi il segmento medio resta
scoperto **perché costa servirlo a mano, non perché non ci sono soldi**: è proprio il caso in cui un software fatto
da agenti cambia i conti.

### 2. I clienti se lo fanno in casa?

- In parte sì: Sentra descrive come fare in casa il primo passaggio (doppioni, prezzi contro contratto) [P2005]; i
  gestionali bloccano i doppioni esatti [P2005, P2008].
- Ma i doppioni che passano sono "rarely exact" (numeri scritti in modo diverso, fornitore registrato due volte) [P2005,
  P2008], e le perdite stanno "between transactions, between systems" [P2004]. Per l'azienda media italiana non ho
  trovato prove (né a favore né contro) di audit fatti in casa.

### 3. Chi paga, chi firma, quanto vale

- Firma il direttore amministrativo o il CFO [P2005, P2008]; paga con una parte del recuperato.
- Calcolo `calcoli/P2_recupero_fatture.py` (rifatto in awk; il controllo sull'esempio di Tellius, 1 mld di spesa →
  225-790 k di commissione, torna: 225 e 788 k). Audit su 2 anni, commissione 22,5%:
  - cliente da **50 M€** di spesa: recuperati 50 k€ (0,05%, controlli buoni) - 100 k€ (0,10%, PRGX) - 350 k€
    (0,35%, apexanalytix) → **a noi 11-79 k€** per il primo audit;
  - cliente da 20 M€: a noi 4,5-31,5 k€; cliente da 200 M€: a noi 45-315 k€.
  - Gli anni dopo (audit continuo) circa la metà di questi numeri ogni anno [deduzione: un anno invece di due].
- Mercato: in Italia le grandi imprese sono 4.752 [P2045]; il numero delle medie non l'ho letto (non verificato).
- **Fatto contrario:** "Found is not the same as recovered": nel caso Texas solo circa un quarto delle richieste valide
  era stato incassato alla fine del contratto [P2008]. I numeri sopra sono "trovati secondo i venditori", non incassati.

### 4. Difendibile contro "lo rifaccio con Claude e open source"?

- Debole sulla parte facile: la prova dei doppioni la descrive chiunque (normalizzare i numeri, confrontare fornitore,
  importo e data [P2005]).
- Cosa non si copia in fretta: (a) la parte che chiude i soldi, cioè la richiesta al fornitore con le prove e il
  seguito fino all'accredito (apexanalytix dice che l'80% dei recuperi da estratti conto dipende dai contatti giusti
  [P2004]); (b) una base comune, tra molti clienti italiani, dei fornitori e dei loro errori tipici, che cresce con i
  clienti (è la stessa leva dichiarata da apexanalytix, "360 million suppliers" [P2004]) [deduzione]; (c) il canale:
  i commercialisti che hanno già la delega sulle fatture [P2040].

### 5. Domande da investitore e "stile Olix"

- *Perché un'azienda compra noi e non PRGX o apexanalytix?* Perché a un'azienda media non arrivano: servono le più
  grandi [P2004, P2027]. *E non Xelix?* Xelix vende un software in abbonamento collegato al gestionale e a clienti
  grandi [P2055]; noi partiamo dai file XML che l'azienda italiana ha già, senza progetto di integrazione, e ci paga
  solo se il fornitore restituisce [deduzione].
- *Cosa facciamo in più?* Leggiamo anche le righe (prezzo per articolo nel tempo): l'aumento di prezzo non concordato
  vale il 13% delle perdite secondo apexanalytix [P2004] (che nell'XML si veda bene è una deduzione non verificata).
- *Il metodo diverso:* "audit da agenti sui dati fiscali standard" invece di "auditor che lavorano su estratti del
  gestionale". Lo stesso mercato dove ci sono i soldi (le percentuali già pagate), un segmento che oggi non è servito.
- *Rischio:* le parti più ricche (sconti a volume concordati a voce o per email, due terzi dell'esempio di Sentra
  [P2005]) non stanno nell'XML.

### 6. Cosa va testato

1. Gratis, sui nostri dati: prendere fatture XML d'esempio pubbliche e la specifica FatturaPA, verificare quali campi
   servono (righe, prezzo, codice articolo, riferimenti a note di credito). Serve per togliere il "non verificato" sopra.
2. Con un cliente vero (serve il sì di Mirko: è contattare terzi): 2 anni di fatture passive, contare doppioni e
   aumenti di prezzo, poi **quanti soldi tornano davvero** dopo la richiesta al fornitore (recuperato contro trovato).
3. Confronto con il gestionale del cliente: quanti dei casi trovati il controllo esistente avrebbe già bloccato.

### 7. Verdetto: **regge con condizioni**

Condizioni: (a) l'XML deve bastare per trovare almeno lo 0,1% della spesa nelle aziende medie (sotto, come in Texas,
non conviene); (b) il recuperato deve essere almeno metà del trovato; (c) un canale che porti molti clienti medi a
basso costo (i commercialisti); (d) restare diversi da Xelix, che regala l'audit storico ai clienti del suo software.
Non lo chiudo: i soldi ci sono e si pagano già a percentuale; quello che manca è la prova che nel segmento medio
italiano il recupero sia abbastanza alto.

---

## B. Preferenze daziarie non usate e rimborso dei dazi pagati in più, per importatori italiani medi

**Cosa vendiamo e a chi (una riga):** a un importatore italiano medio, un software che rilegge le sue dichiarazioni
d'importazione degli ultimi 3 anni, trova le merci che avevano diritto a un dazio preferenziale (accordi UE) ma hanno
pagato il dazio pieno, raccoglie dai fornitori esteri la prova d'origine e prepara la domanda di rimborso digitale
all'ADM; pilot fisso, poi una percentuale del dazio rimborsato.

**Perché ora:** l'UE ha 44 accordi con 76 partner (46,3% del commercio), e gli accordi conclusi nel 2025-2026 con
Mercosur, Messico, Indonesia, India e Australia porteranno la quota al 53,3% [P2023]; Mercosur si applica dal
1/5/2026 [P2022, P2023]. Dal 1/10/2026 l'ADM sperimenta la domanda di rimborso e sgravio online, aperta "agli operatori
economici italiani e ai loro delegati, ossia persone fisiche residenti nello spazio economico europeo", con motivo
"importo dazi in eccesso" [P2058]. Il Regolamento 2026/1183 rende standard e telematiche le dichiarazioni del
fornitore (date chiave dicembre 2027 e giugno 2028) [P2053].

### 1. Chi lo vende già

- **KPMG Italia**: "customs check up" con uno strumento che dà una dashboard su tutte le operazioni, e un "Portale del
  fornitore" per raccogliere le dichiarazioni d'origine [P2054]. Consulenza, prezzo non pubblicato.
- **EY Ungheria**: "9 out of 10 Companies are overpaying their customs duties", risparmi "even retroactively" [P2018].
- **Corridor** (UE): API che confronta dazio pieno e preferenziale da TARIC, 49-499 €/mese [P2017]; solo il calcolo,
  non il recupero.
- **USA, a percentuale**: Tarifflo ("no upfront fees", pagato dopo il rimborso; 1 dichiarazione su 8 con dazi pagati
  in più su oltre 1 milione esaminate, numero del venditore) [P2020]; Gaia Dynamics (con AI Fund) [P2021]; Caspian
  (J3). Negli USA serve un broker con licenza (J3).
- **In Italia a percentuale**: cercato, non trovato.

### 2. I clienti se lo fanno in casa?

Gli importatori grandi sì o con i consulenti (KPMG, EY) [P2054, P2018]. L'UE stessa dice che all'import le preferenze
sono già usate "in 90% of cases where tariff reductions can be used" [P2001]. Ma per stesso prodotto e stesso accordo
l'uso cambia molto da paese a paese: per il rame dalla Corea dal 2% al 90%, mediana sotto il 34% [P2002]; in alcuni
paesi alcuni accordi sono usati al 50-60% [P2002]; tra i fattori la "conoscenza (apprendimento)" [P2003]: un accordo
nuovo come Mercosur parte proprio da qui [deduzione].

### 3. Chi paga, chi firma, quanto vale

- Paga l'importatore; firma il responsabile amministrativo o il responsabile doganale [deduzione].
- Fatti di scala: nel 2025 le dogane UE hanno incassato 30,7 mld € di dazi su 2.910 mld € di import, cioè circa l'1,06%
  del valore [P2048, calcolo]. Sulle sole importazioni UE dal Regno Unito i risparmi persi nel 2024 sono 581 M€ (la
  somma delle categorie del grafico torna: 105+65+47+47+98+4+2+32+111+70 = 581) [P2003, calcolo]. Nel 2018, su tutti
  gli accordi, 600 M€ l'anno [P2001]. La quota italiana non l'ho trovata.
- Calcolo `calcoli/P2_dazi_preferenze.py` (rifatto in awk). Importatore con 10 M€ l'anno di merce idonea, dazio pieno
  3,5%, 12% non dichiarato in preferenza: 42 k€ persi l'anno, 126 k€ recuperabili su 3 anni, **a noi 31,5 k€ una volta
  e 10,5 k€ l'anno dopo** (commissione 25%). Intervallo su tutte le ipotesi: a noi da 1,9 k€ a 810 k€ una tantum; il
  caso alto (30 M€, dazio 12% come le magliette, 30% non usato) è raro [deduzione].

### 4. Difendibile contro "lo rifaccio con Claude e open source"?

Debole. Il calcolo del dazio preferenziale è pubblico (TARIC, Access2Markets) e già venduto a 49 €/mese [P2017].
Quello che non si copia subito: raccogliere dai fornitori esteri le prove d'origine anche a posteriori (la CGT di Milano
ha riconosciuto il dazio zero dopo, con "una valida prova di origine preferenziale" [P2012]), e il seguito della pratica
con l'ADM [P2058].

### 5. Domande da investitore e "stile Olix"

- *Perché noi e non KPMG?* Perché KPMG vende consulenza a chi può pagarla; noi a percentuale e solo sul rimborso
  [deduzione]. *Il metodo diverso:* agenti che leggono le dichiarazioni e scrivono ai fornitori per le prove d'origine,
  invece di consulenti a ore.
- **Rischio che pesa (avvocato del diavolo):** lo stesso controllo che trova i dazi pagati in più trova anche quelli
  pagati in meno; in Italia oltre 10.000 € di diritti dovuti (IVA compresa) è contrabbando penale [P2016], con
  ravvedimento possibile fino a 50.000 € [P2016]. Un cliente può preferire non guardare [deduzione].
- La rappresentanza diretta in dogana ora chiede un'abilitazione [P2016], ma la domanda di rimborso la può presentare
  l'operatore o un suo delegato [P2058]: non serve una licenza come negli USA (deduzione dal testo di P2058, da
  confermare sul manuale ADM).

### 6. Cosa va testato

1. Gratis: su dichiarazioni d'esempio pubbliche e TARIC, misurare per alcuni codici quanto vale il margine
   preferenziale degli accordi nuovi (Mercosur) per i prodotti che l'Italia importa.
2. Leggere il manuale ADM della nuova domanda di rimborso (citato in P2058, non scaricato) e il testo del CDU art.
   116-121.
3. Con un importatore vero (serve il sì di Mirko): quota di righe idonee non dichiarate in preferenza.

### 7. Verdetto: **debole, regge con condizioni (piccolo per cliente)**

Condizioni: importatori con molta merce da accordi nuovi (Mercosur) o da settori con dazio alto (tessile 12%);
rimborso facile con la procedura digitale; il cliente accetta il rischio di trovare anche dazi pagati in meno. Non lo
chiudo: non ho prove che il segmento manchi, ma il valore per cliente è piccolo come il rimborso CONAI di N3.

---

## Confronto e fatti nuovi per il memo `ricerca-prodotto-14-12.md`

- Il candidato A è il più vicino al modello di vendita di Mirko tra quelli guardati in questo giro: il pagamento a
  percentuale del recuperato è la regola del mercato [P2005, P2008], non una cosa da convincere. Non supera i
  candidati 1 e 2 del memo (non è provato che nell'azienda media italiana si recuperi abbastanza), ma è un candidato
  nuovo con soldi veri.
- Fatto nuovo sui dazi UE: dal 1/10/2026 la domanda di rimborso dei dazi è digitale e la può fare l'operatore o un
  delegato [P2058]: la ragione per cui J3 era caduto (licenza di broker negli USA) in Italia non si vede.
- Nessun fatto nuovo trovato sui candidati 1-3 del memo.

## Cosa non ho potuto verificare

- La specifica FatturaPA (campi delle righe e note di credito) non l'ho letta: la forza del candidato A dipende da lì.
- Il numero di aziende medie italiane e la loro spesa fornitori (P2046 scaricata, non letta).
- Prezzi e clienti di Transparent, ERA Italia, Smart VCO (pagine bloccate o senza numeri).
- Quota di preferenze non usate dagli importatori italiani; dazi riscossi in Italia (pagina Milano Finanza bloccata,
  P2044).
- Testo del CDU sul rimborso e manuale ADM della nuova procedura.
- Tutti i numeri di apexanalytix, PRGX, Xelix, Tarifflo, Sendcloud, LateShipment sono numeri dei venditori.
