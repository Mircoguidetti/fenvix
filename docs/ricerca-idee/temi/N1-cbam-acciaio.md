# N1 - CBAM per gli importatori italiani di acciaio e cemento (giro 9)

Ricercatore: prefisso N1. Data: 13/12/2026 (notte). Scheda di partenza: `temi/M5-candidati-sfuggiti.md`, parte A (CBAM).
Stato: **non ancora passata da gstack né dal revisore esterno** (lo fa la sessione principale).

## Pagine

- **Lette per intero (38):** N1003, N1004, N1008, N1009, N1010, N1012, N1015, N1016, N1017, N1018, N1019, N1020, N1021,
  N1022, N1023, N1024, N1025, N1026, N1027, N1028, N1029, N1030, N1031, N1032, N1033, N1035, N1037, N1039, N1041, N1042,
  N1043, N1045, N1047, N1050, N1051, N1052, N1054, N1055.
- **Lette in parte (4):** N1001 (Reg. es. 2025/2621, 113.000 righe di tabelle: letti considerando, articoli, istruzioni
  dell'allegato I e le righe di Turchia, Cina, India, Ucraina e "Other Countries" per i codici 7207 11 14, 7214 20 00, 2523);
  N1002 (Reg. es. 2025/2620: letti considerando, articoli, allegato fino alla riga 1830, cioè cemento, fertilizzanti,
  ghisa, ferroleghe, semilavorati 7207, laminati 7208, tondi 7213-7215; il resto della tabella no); N1013 (elenco delle
  notizie di cbamguide, letto l'elenco); N1036 (consulenti CBAM in italiano: letta fino alla sezione "informazioni gratuite").
- **Rilette dalle fonti di M5:** M5046, M5056, M5075, M5076, M5081, M5082, M5083.
- **Totale lette per intero: 38** (più 4 in parte e 7 riletture).
- **Bloccate o illeggibili (9):** N1006 (403), N1007 (EUR-Lex 2026/1740, HTTP 202 vuota, due tentativi), N1034 (403),
  N1038 (DHL, nessuna risposta), N1040 (S&P, 403), N1044 (403), N1048 (testo binario), N1049 (S&P, 403), N1053 (certificato SSL scaduto).
- **Scaricate e non lette (non usate):** N1011 (OPIS), N1014 (CMS Belgio), N1046 (valori predefiniti del Regno Unito).
- **Ricerche WebSearch usate:** 16 su 40.
- **Calcoli:** `calcoli/N1_cbam_verifica.py` e `calcoli/N1_cbam_verifica.awk`, uscite `.py.out` e `.awk.out`.
  Il secondo modo prende il valore con maggiorazione direttamente dalle colonne della tabella legale invece di
  moltiplicarlo: stessi risultati (differenze: Ucraina 2027, 130,11 contro 130,16 €/t, e Cina, 206,38 contro 206,39 €/t, per l'arrotondamento della
  tabella legale a 3 decimali).

## Cosa ha verificato / cosa NON ha verificato

**Verificato sul testo legale (EUR-Lex) o su pagine ufficiali:**
- Valore predefinito del tondo per cemento armato turco (NC 7214 20 00): 2,310 tCO₂e/t, con maggiorazione 2,541 (2026),
  2,772 (2027), 3,003 (dal 2028), percorso "(C)" cioè altoforno [N1001 r.91186]. Lo stesso valore vale per la billetta
  7207 11 14 [N1001 r.90909].
- Benchmark del tondo 7214 20 00: colonna A (dati effettivi) 0,038; colonna B (predefiniti) 1,364 per l'altoforno (C),
  0,066 per il forno elettrico da rottame (E) [N1002 r.1756-1761]. Billetta 7207 11 14: colonna A 0,065 per il forno elettrico [N1002 r.1110-1117].
  Quindi lo 0,103 (0,038 + 0,065) usato da M5 per il percorso effettivo è costruito nel modo giusto (equazione 4 di N1002, con massa della billetta circa 1 t per t di tondo: ipotesi).
- Clinker grigio: la tabella della Turchia ha un trattino, vale "Other Countries and Territories" 1,410 (1,551 nel 2026,
  1,692 nel 2027) [N1001 r.108553 e righe seguenti; N1001 r.463 per la regola del trattino]; benchmark 0,666 sia in colonna A sia in colonna B [N1002].
- Formula: certificati = emissioni − fattore CBAM × CSCF × benchmark [N1002, equazioni 1, 2, 6]. Il CSCF (fattore di
  correzione transettoriale) è "set at 100% for 2026" [N1010]. M5 non lo aveva messo: con 1 non cambia nulla.
- Prezzo ufficiale del certificato: 75,36 (Q1), 75,28 (Q2), 82,32 €/t (Q3 2026, pubblicato il 5/10/2026) [N1012].
- I numeri di M5 sono **confermati** in due modi: 99,70 / 121,52 / 189,38 €/t per il tondo turco nel 2026 / 2027 / 2030.

**NON verificato:**
- Le emissioni dirette vere di un'acciaieria elettrica turca (ipotesi 0,10-0,50 t/t; non ho trovato un valore verificato per impianto).
- Che la correzione 2026/1740 non tocchi il tondo turco: il testo intero su EUR-Lex era bloccato (N1007); la versione
  tedesca letta (N1008, demo troncata) elenca correzioni a Taiwan, 7226 20 00 "altri paesi", Angola e ai percorsi; non la Turchia.
- Il CSCF 2027-2030 (cbamguide lo dà al 100% con la decisione di esecuzione 2026/1862 [M5046]; testo non letto).
- Il numero totale dei dichiaranti autorizzati italiani: non è pubblicato (M5046: "non è pubblicato" al 13/11/2026); ho letto solo le prime due delibere.
- Le importazioni italiane per paese di origine (M5046: non disponibili nel sito; Eurostat Comext non scaricato).
- Se un importatore paga una percentuale (serve parlare con clienti: sì di Mirco).

---

**Cosa vendiamo e a chi (una riga):** agli importatori italiani di acciaio e cemento sopra le 50 t/anno, un servizio
software che riduce i certificati CBAM ottenendo dati verificati dai fornitori (o spostando gli acquisti su fornitori con
dati verificati) invece di pagare i valori predefiniti; pilot a prezzo fisso, poi una percentuale del risparmio.
Ogni numero di mercato fuori da questa riga non si usa.

## 1. Chi lo vende già (avvocato del diavolo per primo)

**Fatto nuovo che contraddice M5.** M5 scriveva che i software "vendono la conformità, non la scelta del fornitore".
Non è vero: la scelta del fornitore in base al costo CBAM è già sulle pagine dei concorrenti.
- **CarbonChain** (piattaforma per metalli): "Compare suppliers by carbon cost and intensity", "Benchmark suppliers by
  carbon intensity and cost, so you can factor carbon into procurement decisions", "Can I compare suppliers before
  committing to a purchase? Yes" [fonte: N1032]. Prezzo riportato da terzi: 2.500 $ per sito [M5056].
- **kolum** (Berlino): "supplier comparison on emission data", "forecast cost across the supplier mix, model scenarios";
  2,1 M€ di pre-seed nel luglio 2024; dichiara "1,000+" dichiarazioni e "10,000+" fornitori (numeri del venditore); nessun prezzo pubblico [fonte: N1035].
- **Greenly**: "purchasing AI enables importers to anticipate costs ... or change suppliers altogether" e "alternative
  supplier suggestions to minimize emissions and associated CBAM costs" [fonte: N1052].
- **Deloitte** (servizio): "Supplier landscape optimization", "Map the carbon intensity of your current supplier's pool",
  "Terminate, enforce a corrective action plan or continue as-is?" [fonte: N1031]. Deloitte Paesi Bassi fa anche da
  dichiarante autorizzato per il cliente [N1036].
- **Kuehne+Nagel** (spedizioniere doganale): individua i prodotti CBAM "per ogni importatore di cui cura lo
  sdoganamento, raccoglie i dati sulle emissioni dei fornitori extra UE nella loro lingua e stima il costo dei certificati con un modello" [fonte: N1036].
- **Easyfrontier** (consulenza doganale italiana, Bologna, Milano, Torino) offre servizio di dichiarante [N1036].
- **Fastmarkets** ha un calcolatore per origine e codice [M5081]; **cbamguide**, **kolum** e il governo francese hanno
  calcolatori gratuiti [N1010, N1035, M5056].
- Software: 39 venditori, 9 con prezzo pubblico, da 0 a 2.990 €/anno per l'importatore UE [M5056, riletta].
- Consulenti: 22 censiti in italiano; "Nessuna delle 22 società pubblica una tariffa giornaliera o un compenso fisso";
  l'unico prezzo è MAYGREEN, "250 euro per fornitore" [fonte: N1036].

**Prezzo a percentuale del risparmio:** non l'ho trovato in nessuna pagina letta (cercato anche al giro 8). Il perché è
nella domanda 3: il risparmio dipende dal fornitore e in gran parte arriva comunque [deduzione].

## 2. I clienti se lo fanno in casa?

- **Sì, i grandi.** "Large buyers are now working closely with their third-country suppliers, effectively 'training'
  them on how to report every element of their production process" [fonte: N1028, Kallanish via Eurometal].
- **Il calcolo è gratis.** La Commissione pubblica i valori predefiniti e i benchmark anche in Excel [N1004]; la bozza
  dell'atto sulle dichiarazioni prevede che "With default values, the Registry makes available the default values, the
  free allocation benchmarks and the default carbon prices" (art. 6(3)) [fonte: N1019]. cbamguide: un ricalcolo "the
  corrected Excel now makes straightforward to run in-house" [fonte: N1003].
- **I doganalisti sono già dentro.** Nella prima delibera italiana (20/5/2026) tra i dichiaranti autorizzati ci sono
  spedizionieri e doganalisti: DHL Global Forwarding (Italy), Modo Customs Services, Furlani Spedizioni, Ser.Nav,
  Piemme Broker, Wilhelmsen Ships Service [fonte: N1023]. Un doganalista AEO tiene corsi CBAM alla Camera di commercio di Torino [N1026].
- **Il fornitore lo fa da sé (domanda specifica: quanto risparmio arriva senza di noi):**
  - Turchia: oltre 800 impianti in un sistema di misura e verifica dal 2015 [M5081, N1042]; accordo RvA-TÜRKAK del
    25/6/2026 per accreditare verificatori turchi [N1042]; Hasçelik ha fatto la pre-verifica con SGS [M5086, citata da M5].
  - India: "Leading Indian steelmakers are aligning EU-bound shipments with lower-emission production routes. Electric
    arc furnace steel ... is being increasingly prioritised for Europe"; "the cost is expected to be passed back to
    exporters through pricing"; il rischio è per i piccoli: "Smaller producers are particularly exposed" [fonte: N1047].
  - Cina e Ucraina: non ho trovato pagine leggibili sulla verifica dei singoli impianti (S&P bloccata, N1049).
  - **Conclusione [deduzione]:** il guadagno della verifica va prima di tutto al produttore estero (il costo gli torna
    nel prezzo, N1047), quindi i produttori grandi e medi verificano da soli. Il risparmio che resta "nostro" è sui
    fornitori piccoli che da soli non ci arrivano, e sul tempo (verifiche in tempo per il 30/9/2027).

## 3. Chi paga, chi firma, quanto spende, quanto vale

**Chi paga.** Il dichiarante CBAM autorizzato: l'importatore o il suo rappresentante doganale indiretto [M5082, N1039].
La sanzione è di 100 € per certificato non restituito (rivalutata), da 3 a 5 volte per chi non è autorizzato [N1017, M5046].

**Quanti sono in Italia.**
- Il totale dei dichiaranti italiani non è pubblicato [M5046]. Prima delibera del Comitato ETS (20/5/2026): 154
  codici EORI nell'allegato (corretto dopo la revisione: era 147); seconda (27/5/2026): 1 [fonte: N1023, N1024; conteggio con `grep` delle righe "codice EORI + ragione sociale"].
- Nella prima delibera molti sono manifatture che importano componenti (es. Pirelli Tyre, Bialetti Industrie, Fincantieri,
  Jaguar Land Rover Italia) e spedizionieri; i commercianti e rilaminatori di acciaio sono una minoranza (es. Metinvest
  Trametal, Siderarco, OM Siderurgica, Friulsider, Steel Service, Acciaitubi, Travi e Profilati di Pallanzeno) [N1023; la classificazione è una mia deduzione dal nome].
- **Correzione a M5:** Assofermet "rappresenta ... circa 450 imprese" in quattro settori (acciai, rottami, metalli,
  ferramenta) [fonte: M5076 r.106]: non sono 450 importatori di acciaio.
- La soglia di 50 t esenta "circa il 90% degli importatori mantenendo il 99% delle emissioni" [N1026]; la valutazione
  della Commissione del 30/9/2026 conferma 50 t (0,87% delle emissioni esentate) [N1017].

**Chi firma.** Non trovato in pagine lette. Il Sole 24 Ore parla di un processo interno con accantonamenti di bilancio e
dialogo con i fornitori [N1029]: probabilmente il responsabile acquisti con l'amministrazione [deduzione, non verificato].

**Quanto spendono oggi.** Software 0-2.990 €/anno a listino [M5056]; CBAMBOO 9.000-19.000 € (dato di terzi) [M5056];
consulenza senza prezzi pubblici, salvo 250 € per fornitore [N1036]; verifica 5.000-50.000 € per impianto ("market
estimate", la pagano di solito i fornitori) [M5082]. Il costo dei certificati è molto più grande: 1.000 t di billetta turca
sui predefiniti = 99.697,75 € nel 2026 [N1036].

**Quanto vale (calcolo `calcoli/N1_cbam_verifica.*`, due modi, stessi numeri):**

| Caso (P = 82,32 €/t CO₂) | 2026 | 2027 | 2030 |
|---|---|---|---|
| Tondo turco, predefinito | 99,70 €/t | 121,52 €/t | 189,38 €/t |
| Tondo turco, effettivo e = 0,30 (ipotesi) | 16,43 | 16,64 | 20,33 |
| Risparmio per t (e = 0,10 / 0,30 / 0,50) | 99,70 / 83,27 / 66,80 | 121,34 / 104,88 / 88,42 | 185,52 / 169,05 / 152,59 |
| Clinker turco, predefinito / effettivo 0,88 | 74,22 / 18,99 | 87,20 / 20,36 | - |
| Tondo 2027 predefinito: Ucraina / Cina / India | - | 130,11 / 206,38 / 315,14 | - |

- Con la proposta di riforma ETS COM(2026)616 (fattore CBAM 2030 al 59% invece del 51,5% [N1015]) il risparmio 2030 scende
  da 169,05 a 161,27 €/t: effetto piccolo (-5%).
- Prezzo: Q4 2026 in corso a 86,37 € [N1022]; con P da 70 a 100 € il risparmio 2027 (e = 0,30) va da 89,18 a 127,40 €/t.
- **Cliente tipo** 5.000 t/anno di tondo turco nel 2027, e = 0,30: risparmio 524.399 €. Ma la parte "nostra" dipende da
  quanto sarebbe arrivato comunque: 0% → quota del 15-20% = 78.660-104.880 €/anno; 50% → 39.330-52.440 €; 80% → 15.732-20.976 €.
  La quota "che arriva comunque" è un'ipotesi: non esiste un dato pubblico (domanda 2 dice che per i fornitori grandi è alta).
- **Contesto di prezzo:** coils del Sud Europa a 490 €/t CIF [N1055]: il CBAM sui predefiniti vale circa il 20-25% del
  prezzo del materiale [deduzione], quindi gli uffici acquisti lo guardano già.

## 4. Difendibile contro "lo rifaccio con Claude e open source"?

- **Il calcolo no:** formule e tabelle pubbliche, Excel ufficiali, pre-compilazione nel Registro, calcolatori gratis
  [N1004, N1019, N1003]. Un doganalista con Claude rifà il calcolo per fornitore e codice in poco tempo [deduzione].
- **Cosa non si copia in fretta [deduzione]:** il rapporto con i fornitori esteri e la capacità di farli arrivare a una
  verifica accreditata in tempo (posti dei verificatori scarsi: 11 accreditati al 24/11/2026, di cui 6 da Accredia, e
  nessuno in Turchia [N1018]; visita in sito obbligatoria il primo anno [N1020]). Ma questo è lavoro di persone e di
  rete (lingue, viaggi, verificatori), non software: è il punto debole per noi (vincolo: niente squadra, niente esperti pagati).
- **Limite legale:** chi consiglia non può verificare gli stessi dati [N1036, M5082]; noi non possiamo essere verificatori.

## 5. Domande da investitore e metodo diverso

- *Perché noi e non CarbonChain, kolum, Greenly, Deloitte?* Con le prove di oggi non ho una risposta: confrontano già i
  fornitori per costo CBAM [N1032, N1035, N1052, N1031]. Resta solo la forma di pagamento (percentuale, che nessuno
  pubblica) e la lingua e il mercato italiano.
- *Perché nessuno vende a percentuale?* [deduzione] Perché il risparmio non è attribuibile: se il fornitore verifica da
  solo (domanda 2), il risparmio non è merito di chi lo segue; e la verifica la paga e la decide il produttore estero.
- **Metodo diverso possibile (da provare, non provato):** non lavorare sui fornitori grandi, che verificano da soli, ma
  sulla "coda" che non ci arriva: fornitori piccoli turchi, indiani o di altri paesi che vendono a importatori italiani
  medi. Il software prepara per loro la relazione sulle emissioni e il pacchetto per il verificatore; l'importatore
  paga una quota del risparmio misurato fornitore per fornitore (la base è pubblica: il valore predefinito). Il
  risparmio per fornitore è grande rispetto al costo della verifica: 10.000 t di tondo turco nel 2027 valgono circa 1 M€
  di certificati evitati (104,88 €/t × 10.000, calcolo sopra) contro 5.000-50.000 € di verifica [M5082]. **Non so** se questi fornitori piccoli esistono in numero utile
  per l'Italia: servono i dati Comext per origine e i nomi dei fornitori (non pubblici).
- *Perché adesso?* Le verifiche dei dati 2026 si fanno tra gennaio e settembre 2027 [M5083, N1043]; dopo, ogni anno.

## 6. Cosa va testato (gratis dove possibile)

1. **Gratis:** scaricare Eurostat Comext (importazioni italiane 2025 per origine, codici 7207, 7213, 7214, 2523) e calcolare
   la quota di tonnellate da origini con predefinito alto e acciaierie piccole.
2. **Gratis:** contare e classificare tutte le delibere MASE pubblicate (quanti commercianti di acciaio, quanti doganalisti, quante manifatture).
3. **Gratis:** rifare con il nostro programma 20 casi (codice e origine) del calcolatore di cbamguide e della pre-compilazione prevista dal Registro, per avere un calcolo certificato uguale al legale.
4. **Gratis:** cercare fornitori turchi o indiani piccoli con dati pubblici di emissioni (dichiarazioni ambientali di prodotto) per una prova sulla carta.
5. **Serve il sì di Mirko (contatti):** chiedere a 3-5 importatori medi (o ad Assofermet) se hanno fornitori senza dati verificati e se pagherebbero una quota del risparmio.

## 7. Verdetto: **debole, regge solo con condizioni strette** (non "cade": non ho la prova che manchi un segmento pagante)

Rispetto a M5 il quadro peggiora per tre fatti provati:
1. il "metodo diverso" di M5 (scegliere i fornitori per costo CBAM) lo vendono già CarbonChain, kolum, Greenly e Deloitte [N1032, N1035, N1052, N1031];
2. il risparmio grosso (dato verificato contro predefinito) lo spinge il produttore estero, che recupera il costo nel prezzo, e i grandi lo fanno da soli [N1047, N1028, M5081];
3. le quote del regolamento acciaio 2026/1384 (18,3 Mt l'anno, circa la metà di prima, dazio del 50% fuori quota dal 1/7/2026) riducono le tonnellate importate [N1021, M5076].

Restano a favore: i numeri di M5 sono giusti sul testo legale; nessuna proroga vista al 21/11/2026 (la bozza sulle
dichiarazioni tiene il 30/9/2027 [N1019]); la soglia di 50 t è confermata [N1017] e anche a 500 t (richiesta di
Assofermet) i clienti sopra quella soglia restano [M5075]; la riforma ETS cambia poco il risparmio (-5% nel 2030).

**Condizioni per reggere:** (a) che esista in Italia un numero utile di importatori medi con fornitori piccoli che non
verificano da soli (prove 1, 2, 5); (b) che il servizio per quei fornitori si faccia con software e senza una squadra sul
campo (non provato: la visita in sito e il verificatore restano persone); (c) che un importatore accetti la percentuale
con una base misurata fornitore per fornitore.

## Fatti nuovi per il memo `ricerca-prodotto-14-12.md`

- I numeri CBAM di M5 sono confermati sul testo legale (2025/2621, 2025/2620) e sul prezzo ufficiale (N1012).
- La frase del memo "nessun prezzo a percentuale visto" resta vera; ma la scelta dei fornitori per costo CBAM è già venduta (CarbonChain, kolum, Greenly, Deloitte).
- Regolamento acciaio 2026/1384 (quote dimezzate, dazio 50%) e riforma ETS (fase CBAM allungata al 2038, proposta) non erano nel memo.
- Assofermet: 450 imprese di quattro settori, non 450 importatori.

## Cosa non ho potuto verificare

- Emissioni dirette verificate di singole acciaierie turche o indiane (nessun dato pubblico trovato).
- Testo integrale di 2026/1740 (EUR-Lex bloccata).
- Numero totale dei dichiaranti italiani e importazioni italiane per origine.
- Chi firma la spesa CBAM in un importatore italiano.
- Esito della richiesta EURANIMI di proroga al 31/12/2027 (nessuna decisione trovata; bozza del 19/11/2026 tiene il 30/9/2027).
