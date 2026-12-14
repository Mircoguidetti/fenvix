# Revisione esterna della scheda U2 - giro 3 (14/12/2026)

Revisore: istanza di Claude nuova, esterna alla scheda. Ruolo: trovare errori, non confermare.
Scheda letta: `temi/U2-olix-architetture-storiche.md` (versione 3, 561 righe). Lette anche la revisione del giro 2 e
la risposta dell'autore. Non ho modificato la scheda e non ho fatto commit. Non sono un avvocato: ho letto per intero
i testi delle decisioni CBP citate sotto. Un parere legale non c'è.

## In breve

- **Controlli: 38**, ognuno con file e riga (tabella sotto). Calcoli dell'autore rilanciati (`python3 -I`, `awk -f`):
  **8 su 8 identici** ai `.out` (mercato_software, drawback, deduzioni, edi_freight; Python e awk).
- **Fonti nuove scaricate (prefisso RH):** RH006 = HQ 114654 dal database ufficiale CBP (CROSS, API), testo uguale a
  U6002; RH008 = **HQ 115248 (2001), non citata dalla scheda**; RH009 = H350722 da CROSS (data 16/1/2026); RH007 =
  H272798; RH002 = 19 CFR 143 sottoparte D; RH004 = H326926. Bloccate: RH001 (elenco CBP venditori ABI 2024, 403),
  RH003 (ABA, 403). RH005 è il file .doc di 114654 (binario, non usato).
- **V1a resta aperta: nessuna fonte la vieta in modo esplicito.** Ma le prove contro sono **più forti** di come le
  scrive la scheda. Due decisioni CBP sul caso "il cliente firma e presenta da sé" dicono che chi lo aiuta a
  preparare fa customs business: HQ 114199 sul drawback (J3037:69, "The fact that the client will sign and file them
  is immaterial") e HQ 115248 (RH008: anche il **controllo degli importi prima dell'invio** è customs business). La
  frase in cima "contrarie solo quando il software sceglie i dati" non regge.
- **19 CFR 190.14 non vale per le pratiche "a sostituzione"** (U6018:12-20), che sono le più usate (U2024:150). Quindi
  "le regole le fissa la legge" copre solo una parte delle pratiche, di quota non nota.
- **Le 6 condizioni non bastano:** regolano chi sceglie i parametri, non chi scrive la logica di calcolo e di
  controllo. Per CBP conta chi specifica la "decision matrix" (J3036:425-430) e chi "prepares the entry from the data
  supplied by the importer" (U4017:88). Proprio calcolo e controlli sono il valore che la scheda dà a V1a (U2:343-345).
- **Mercato:** numeri ricalcolati giusti. Ma 23.440 "basso" non è provato (il conteggio GAO comprende già i due regimi
  e vale 1,34 mld $/anno, il 107% del chiesto 2018). "0,25-1,5 M$ ogni 10 clienti" non è una stima di mercato.
- **V3 riformulata:** aperta solo se l'estrazione è dell'intero archivio, senza scegliere i record (H097816; HQ 115248).
- **B3 del giro 2 respinto a ragione** (U2033:63 dice "deprioritize accounts under $500K").
- Rilievi: **0 critici, 3 alti, 4 medi, 5 bassi. Verdetto finale: NON PULITO.** Nessun rilievo chiude l'idea A: la
  decide solo un ruling CBP, che richiede il "sì" di Mirko.

---

## Controlli

| # | Dove (scheda U2) | Cosa dice | Fonte, riga | Esito |
|---|---|---|---|---|
| 1 | U2:288-289 | esenzione "own account" | R4002:27 | OK. Copre solo l'importatore e i suoi dipendenti |
| 2 | U2:289 | "other than solely on behalf of that person" | U4017:70 | OK |
| 3 | U2:290-291 | "selected by the drawback claimant" | U4014:14 | OK |
| 4 | U2:291-293, 17-18 | metodi 190.14, almeno 1 anno, scelti dal richiedente | U6018:52, 57 | Citazione giusta. **Ma** U6018:12-20: "This section is not applicable to situations in which the drawback law authorizes substitution" (rilievo A2) |
| 5 | U2:278 | metodo nuovo "revenue neutral or favorable" | U6018:311 | OK |
| 6 | U2:294-296, 169-173 | HQ 114654: software ABI, vietati "solo" consiglio, contatti, preparazione | U6002:39-63; RH006 (CROSS) | Testo uguale sul sito CBP. **"Solo" esagera**: CBP chiama i fatti "rather vague" (U6002:56) e non esamina cosa fa il software; sono dichiarazioni d'importazione, non drawback (rilievo M1) |
| 7 | (manca) | come CBP stessa usa 114654 nel 2009 | U4017:82, 84-88 | A favore: "may provide ABI software to clients" (U4017:82). Contro: 114654 è una delle due basi per condannare il fornitore di software che "prepares the entry from the data supplied by the importer" (U4017:84-88) (rilievo M1) |
| 8 | U2:297-298 | HQ 114199: insegnare e impostare programmi è ammesso | J3037:70, 75 | OK |
| 9 | (manca in V1a) | HQ 114199: aiutare a preparare, anche se il cliente firma e presenta | J3037:69, 75 | **OMESSO tra le prove contro V1a**: è drawback e il cliente presenta da sé (rilievo A1) |
| 10 | (manca) | HQ 115248: controllo di codici e importi prima dell'invio per un'altra persona giuridica | RH008 (sezioni "Verification of duty amounts" e HOLDING) | **OMESSO**: "may only be performed by the importer or by a licensed broker"; anche "the gathering of the information which will be placed on those documents" è customs business (rilievi A1, A3, M4) |
| 11 | U2:299-302 | H350722: "broker or other licensed person must have a role in specifying" | J3036:425-430 | Citazione giusta. La deduzione "l'importatore è la persona che decide" cambia "licensed person" in "importatore": dichiarata come deduzione; si appoggia a J3036:422-423 ("on behalf of others"), non citata (rilievo B4) |
| 12 | U2:303-305 | "Tutti i casi contrari riguardano lavoro per altri" | J3036:271-276 | **CONTRADDETTO dalla riga citata**: strumento agli importatori "irrespective of whether the data is ultimately sent to a third-party broker"; "the filing of an entry is not a prerequisite" (rilievo A1) |
| 13 | U2:304 | H068278: il broker USA dichiara per l'esportatore canadese | U4017:58-62 | OK nei fatti. Ma il motivo della decisione (U4017:88) riguarda il fornitore del software, non chi presenta |
| 14 | U2:310-311 | H350722 "irrespective" | J3036:271-285 | OK |
| 15 | U2:312-313 | H290535, team di compliance del cliente, disclaimer | J3036:350-366 | OK |
| 16 | U2:314-315 | H068278 scenario 2: dati inseriti a mano dagli utenti | U4017:60, 64, 89 | OK, con una sfumatura: gli "utenti" sono broker o spedizioniere canadesi, e "The bureau ... will prepare the paperwork" (U4017:64) (rilievo B5) |
| 17 | U2:10-11 | "contrarie solo quando il software sceglie i dati" | U4017:89; J3037:69; RH008 | **NON REGGE** (rilievo A1) |
| 18 | U2:322-324 | condizione 2: nessun valore predefinito | J3036:350-366 | Non tocca la logica di calcolo e di controllo scritta da noi (rilievo A3) |
| 19 | U2:325-327 | condizione 3: niente OCR | J3036:271-285; U4017:65-66, 90 | OK come condizione |
| 20 | U2:328-330 | condizione 4: niente configurazione per il cliente | J3037:72, 75; U6002:58, 63 | OK come condizione |
| 21 | U2:331-332 | condizione 5: software presso il cliente | U6002:39-41 | OK, dichiarato "non verificato" |
| 22 | U2:343-345 | valore V1a: calcolo, controlli prima dell'invio | RH008; U4017:88 | **In conflitto** con le decisioni (rilievo A3) |
| 23 | (manca) | ABI service bureau = "data processing services for brokers and importers", non customs business | U4013:27 | A favore di V1a, **non usato** (rilievo B2) |
| 24 | U2:16 | fai-da-te "raro" [U4004:252-253] | U4004:253; U2033:215 | "rare" è in U2033:215; U4004:253 dice "most companies use a ..." (rilievo B1) |
| 25 | U2:17, 226, 341 | "above ~$500K/year", "strong customs and IT teams" | U4026:77 | OK |
| 26 | U2:21, 264 | licenze 25-150 k$ | U4026:107 | Citazione giusta. La riga dice "$25,000-$150,000+" e "Mid-market platforms run lower": 25 k$ non è un minimo (rilievo M3) |
| 27 | U2:257-258 | GAO 35.000 pratiche dal 24/2/2018 al 23/8/2019 | U2024:164-165 | OK (la data d'inizio è nella frase GAO: "since switching to the new system on February 24, 2018") |
| 28 | U2:258 | 23.440 "basso: valeva ancora il vecchio regime" | U4022:99, 113-121; `REV_U2_giro3.out` | **NON PROVATO**: dal 24/2/2018 entrambi i regimi passano in ACE; 2 mld $ in 545 giorni = 1,34 mld $/anno, il 107% del chiesto 2018 (rilievo M2) |
| 29 | U2:259-260 | CBP 2018: 2.516, 50.836, 29.652 ore | U6015:154, 157, 159, 165 | Cifre giuste (nella fonte è scritto "50.836" con il punto). È una stima del carico di lavoro, non un conteggio (rilievo M2) |
| 30 | U2:261 | 2014: 6.000 dichiaranti, 120.000 pratiche | U6016:93-95 | OK; numeri tondi (6.000 x 20), segno di stima grezza |
| 31 | calcoli `.awk`:7-8 | "rifatto dalle ore: 50.832" | U6015:162-165 | Stessa fonte: è un controllo aritmetico, **non un modo indipendente** (rilievo M2) |
| 32 | U2:20, 262-263 | V2 0,23-0,51 M$; 2,3-51 M$ | `U2_mercato_software.out` sez. 2 | OK (rilanciato) |
| 33 | U2:21, 264-266 | V1a 0,25-1,5 M$ ogni 10 clienti; tetto 63-377 M$ | `.out` sez. 3 | Aritmetica giusta. Il tetto conta anche broker e richiedenti che usano un broker: fuori dalla riga "cosa vendiamo" (rilievo M3) |
| 34 | U2:267-269 | pratica media 24.600 / 57.100 $; 2.500-17.100 $; 0,06-0,4%; 125-375 M$ | `.out` sez. 4 | OK (0,06%-0,40%; 2.460-17.143 $) |
| 35 | U2:242-247 | FTZ 148,8 -> 190,3; oro 51,7; resta 178,9; -4,8/-2,0 e -5,5/-3,6 | U6008:140, 151-152, 388; U4023:2312, 2315; `.out` sez. 5 | OK. L'oro (51.688 M$) è tutto l'oro esportato, anche nazionale: toglierlo da un limite basso va bene |
| 36 | U2:270 | canone 10 k$ = 6,7% di 150 k$ | - | Conto giusto; 10 k$ non viene da nessuna fonte e sta sotto i 25 k$ usati sopra (rilievo M3) |
| 37 | U2:363 | V3: H097816 "neither evaluates the data"; audit U6002:60 | R4008 (testo `strings`); U6002:60 | H097816: Company X passa **interi archivi** ("purchasing, inventory and sales databases") a un broker con licenza che valuta "solely". U6002:60 vale per "completed entry transactions", non per drawback da chiedere (rilievo M4) |
| 38 | risposta:128; U2:155 | B3 respinto: "sotto 500k$" è in U2033:63 | U2033:63, 150-151 | **Respinto a ragione**: U2033:63 "many traditional providers deprioritize accounts under $500K" |

Altri controlli senza rilievo: U2:29 (U4003:66-74; U4001:74-80) OK; U2:32 e 354-355 (U6017:44, "direct and demonstrable
interest") OK; U2:162-165 (U4016:217-224, U4009:185, 208) OK; U2:165-166 (U4027:106, 111) OK; U2:161 (U4008:187-190) OK;
U2:345 (U2024:138, "so many more validations") OK; U2:351 (J3036:497-499) OK; U2:141 (U4022:126-142) OK.

### Calcoli

- Rilanciati: `U2_mercato_software`, `U2_drawback`, `U2_deduzioni`, `U2_edi_freight`, ognuno in Python (`python3 -I`)
  e in awk: **8 su 8 identici** ai `.out` e `_awk.out`. I numeri della scheda (U2:19-22, 242-270) corrispondono.
- Calcolo mio (`calcoli/REV_U2_giro3.py`, rifatto con mesi invece di giorni in `REV_U2_giro3.awk`; uscite `.out` e
  `_awk.out`). Cosa si conta: i dollari che stanno dietro al conteggio GAO.
  - GAO: 2 mld $ in 545 giorni = **1,339 mld $/anno** (awk, per mesi: 1,333), cioè il **107%** del chiesto 2018
    (1,2505 mld $, U4022:139).
  - La stima CBP (50.836) conta **2,17 volte** le pratiche GAO (awk: +118%).
  - Lettura: il conteggio GAO copre già circa tutto il drawback chiesto. La differenza con 50.836 non si spiega con il
    "vecchio regime". Più probabile (non verificato) che la stima del Paperwork Reduction Act sia alta.

---

## Domanda 1 - V1a: le prove a favore dicono davvero questo? Le 6 condizioni bastano?

**HQ 114654 (U6002:39-63; testo ufficiale RH006).** Dice meno di quello che la scheda gli fa dire:
- i fatti sono dichiarazioni d'importazione di società canadesi, non drawback (U6002:39-41);
- CBP non esamina che cosa fa il software; chiama "rather vague" le attività descritte (U6002:56);
- la parte a favore esiste: CBP stessa, nel 2009, la riassume come "a service bureau may provide ABI software to
  clients" (U4017:82). È più forte della "lettura mia" della scheda (U2:172-173);
- ma nella stessa decisione del 2009 CBP usa 114654 come base per condannare il fornitore di software che "prepares
  the entry from the data supplied by the importer" (U4017:84-88).
- Quindi 114654 copre "dare un software con cui il cliente inserisce e trasmette i suoi dati". Non copre "un software
  che calcola e prepara la pratica", che è proprio V1a (U2:8-9).

**19 CFR 190.14 (U6018:52-57).** La citazione è giusta, ma la norma **non vale quando la legge ammette la
sostituzione** (U6018:12-20: 1313(b), (j)(2), (k), (p)). Le due forme più usate sono manifattura a sostituzione e merce
non usata (U2024:150). Nella sostituzione (j)(2) gli abbinamenti possibili sono molti (U2033:141), e la scelta delle
importazioni da designare è libera (U4014:14). Lì non c'è un metodo fissato dalla legge: qualcuno deve scegliere le
righe, o una regola che le sceglie. Conseguenze in due direzioni:
- **contro V1a:** "le regole le fissa la legge" (U2:292-293) vale solo per una parte delle pratiche, di quota non nota;
- **a favore del valore di V1a:** nella sostituzione una regola scelta dal personale dell'importatore (per esempio
  "prima le importazioni con più dazio") ottimizza. "L'ottimizzazione non è un vantaggio di V1a" (U2:17-18, 276-278) è
  troppo forte. Resta da capire se una regola così, scritta nel nostro codice, sia "decision matrix" nostra
  (J3036:425-430).

**Le 6 condizioni (U2:319-334) non bastano** contro:
- **H068278** (U4017:88): il motivo è "the bureau as the provider of the software prepares the entry from the data
  supplied by the importer". Non dipende da chi presenta. Scenario 2 (U4017:89): dati inseriti a mano, condanna
  comunque. La condizione 3 (niente OCR) non risponde a questo;
- **H350722** (J3036:271-276): lo strumento è customs business "irrespective of" broker, e la presentazione "is not a
  prerequisite". La condizione 1 (presenta l'importatore) non risponde;
- **H290535** (J3036:350-366): risponde la condizione 2 per i valori predefiniti, ma non per la logica di calcolo;
- **R4002:27**: l'esenzione copre l'importatore e i dipendenti. Noi non siamo né l'uno né gli altri;
- **HQ 114199** (J3037:69): drawback, il cliente firma e presenta, chi aiuta a preparare fa customs business.
  **Nessuna condizione risponde**;
- **HQ 115248** (RH008): il controllo di codici e importi prima dell'invio, fatto da un'altra società (anche
  sorella), è customs business; "may only be performed by the importer or by a licensed broker". **Nessuna condizione
  risponde**, e i "controlli prima dell'invio" sono il valore di V1a (U2:279, 344).

**Difesa che ho cercato (prima di dare torto alla scheda):**
- 19 CFR 143.1(a)(3): i "service bureau" ABI danno "data processing services for brokers and importers" senza fare
  customs business (U4013:27). È una categoria di legge per chi elabora dati per gli importatori.
- CBP certifica e pubblica un elenco di venditori di software ABI per chi dichiara da sé (U4006, U4011, RH001: bloccato,
  403). Se il software che prepara fosse sempre customs business, quei venditori sarebbero tutti fuori legge. È prassi,
  **non una decisione**, e non so se l'elenco comprenda il drawback (non verificato).
- MIC, CargoWise, DutyCalc vendono calcolo di drawback (U4027:106; U4008:190; J3022:111). Non contestati
  pubblicamente; licenza non verificata.
- Ricerche fatte (WebSearch, 4 ricerche): **nessuna decisione CBP trovata** su un software di drawback venduto a chi
  presenta da sé, né a favore né contro. La ricerca nel database CROSS per parole chiave non l'ho potuta fare (bloccata
  dal sistema di permessi); ho scaricato solo decisioni per numero.

**Conclusione sulla domanda 1:** V1a resta aperta (nessuna fonte la vieta in modo esplicito; c'è una difesa da prassi e
da 143.1(a)(3)). Ma la frase "contrarie solo quando il software sceglie i dati" è falsa, e le 6 condizioni non
toccano il punto centrale: **chi scrive la logica che calcola e controlla la pratica**. Il ruling va chiesto proprio su
questo punto.

## Domanda 2 - Mercato

- **Rilancio:** uscite uguali ai `.out` e alla scheda (controlli 32-35).
- **23.440/anno (GAO):** fonte letta bene (U2024:164-165). Ma "basso perché valeva il vecchio regime" non è provato
  (controllo 28; calcolo mio).
- **50.836/anno (CBP):** fonte letta bene (U6015:154-165). È una stima del carico di lavoro, non un conteggio. I
  "respondents" possono essere i richiedenti, non chi presenta: non verificato. Il rifacimento awk "dalle ore" usa
  la stessa fonte (controllo 31).
- **V1a "0,25-1,5 M$/anno ogni 10 clienti": non sostenuto come mercato.** È prezzo x 10 (numero scelto, non contato).
  Il prezzo viene da una sola pagina di venditore, con "+" e "Mid-market platforms run lower" (U4026:107); sono prezzi
  di piattaforme enterprise con integrazione ERP, non di un nuovo arrivato; nessun secondo modo indipendente (l'awk
  rifà la stessa moltiplicazione, awk:14). La scheda lo dice onestamente ("non noto"), ma lo usa per il criterio 4
  (U2:196) e in classifica (U2:529).
- **Riga "cosa vendiamo e a chi":** c'è (U2:255; `py`:4-9). Il "tetto" 63-377 M$ (U2:265-266) conta tutti i 2.516
  dichiaranti, broker compresi: per la regola di CLAUDE.md quel numero va buttato, non mostrato come tetto. La "spesa
  dei clienti per il servizio drawback" 125-375 M$ è dichiarata come controllo, va bene.

## Domanda 3 - V3 riformulata e B3

- **Formazione e impostazione del programma:** sostenute (J3037:70, 75; U6002:56).
- **"Estrazione di dati grezzi senza valutarli":** in H097816 Company X è ammessa perché passa **interi archivi**
  ("purchasing, inventory and sales databases") a un broker con licenza, che valuta "solely" (R4008). Se l'estrazione
  sceglie i record utili al drawback, è "gathering of the information which will be placed on those documents", cioè
  customs business (HQ 115248, RH008). La scheda non scrive questo limite, né a chi vanno i dati.
- **Prezzo fisso, niente %:** coerente con R4008 e HQ 113715.
- **B3 respinto:** giusto (controllo 38).

---

## Rilievi

| # | Severità | File e riga | Rilievo | Correzione proposta |
|---|---|---|---|---|
| A1 | **alto** | U2:10-11, 303-305, 309-317, 540-543; risposta:16, 51-53 | "Le decisioni più vicine sono contrarie solo quando il software sceglie i dati" e "tutti i casi contrari riguardano lavoro per altri" non reggono: H068278 scenario 2 condanna con dati inseriti a mano (U4017:89); il motivo di H068278 è che il fornitore del software prepara dai dati dell'importatore (U4017:88); H350722 vale "irrespective of" broker e "the filing of an entry is not a prerequisite" (J3036:271-276); **HQ 114199** (drawback, il cliente firma e presenta: "immaterial", J3037:69) non è tra le prove contro V1a; **HQ 115248** (controllo degli importi prima dell'invio = customs business, RH008) manca del tutto. In V1a il fornitore è "altri" rispetto all'importatore (lo dice la scheda stessa, U2:316). | Riscrivere il riassunto: "nessuna fonte la vieta in modo esplicito; due decisioni (114199 sul drawback, 115248) dicono che aiutare a preparare o controllare una pratica che il cliente presenta da sé è customs business". Aggiungere 114199 (J3037:69) e 115248 (RH008) alle prove contro. Togliere "tutti per altri". |
| A2 | **alto** | U2:7-8, 17-18, 276-278, 290-293, 368 | 19 CFR 190.14 "is not applicable" quando la legge ammette la sostituzione (U6018:12-20); le forme più usate sono a sostituzione (U2024:150; U2033:141). "Le regole le fissa la legge" vale solo per una parte delle pratiche, di quota non nota. Nello stesso tempo "l'ottimizzazione non è un vantaggio di V1a" è troppo forte: nella sostituzione una regola scelta dall'importatore ottimizza. | Scrivere: "190.14 vale solo per le pratiche senza sostituzione (quota non nota); nella sostituzione la designazione è libera (U4014:14) e serve una regola scelta dall'importatore; se scriverla nel nostro codice sia 'decision matrix' nostra (J3036:425-430) non è deciso". Cambiare la prova tecnica (b) (U2:367-370) per coprire anche la sostituzione. |
| A3 | **alto** | U2:319-334 contro U2:279, 343-345 | Le 6 condizioni regolano chi sceglie i parametri, non chi scrive la logica di calcolo e di controllo. Ma quella logica è proprio il valore di V1a ("calcolo, controlli prima dell'invio", U2:344; "controlli che evitano gli scarti", U2:279), ed è ciò che U4017:88, J3036:425-430 e RH008 attribuiscono al fornitore. Contraddizione interna: se V1a rispetta le decisioni, il suo valore si riduce; se tiene il valore, le condizioni non la proteggono. | Dichiarare la contraddizione. Proposta di condizione 7 (da verificare): le regole di calcolo e di controllo sono scritte o approvate per iscritto dal personale dell'importatore, e il software le esegue come un foglio di calcolo. Scrivere che con questa condizione il valore scende ancora. Mettere questo punto come domanda principale del ruling. |
| M1 | medio | U2:169-173, 294-296, 331, 541-543 | HQ 114654 è letta più larga del testo: fatti "rather vague" (U6002:56), dichiarazioni d'importazione e non drawback, nessun esame della funzione del software. CBP nel 2009 la usa come base per condannare un fornitore di software (U4017:84-88). Manca invece la parte a favore più forte: CBP la riassume come "may provide ABI software to clients" (U4017:82). Il testo non è più solo "su un sito terzo": c'è quello ufficiale (RH006). | Scrivere: "114654 permette di dare software ABI con cui il cliente inserisce i suoi dati (U4017:82); non dice nulla su un software che calcola la pratica; CBP la usa contro il fornitore in H068278 (U4017:84-88)". Citare RH006. |
| M2 | medio | U2:257-261, 267; `U2_mercato_software.py`:57-58; `.awk`:2-3, 7-8 | "23.440 è basso perché valeva il vecchio regime" non è provato: dal 24/2/2018 i due regimi passano entrambi in ACE (U4022:99, 113-121), e il conteggio GAO vale 1,34 mld $/anno, il 107% del chiesto 2018 (`REV_U2_giro3.out`). La stima CBP 50.836 è 2,17 volte più alta senza spiegazione; è una stima del carico di lavoro (U6015:154-165). Il rifacimento awk "dalle ore" usa la stessa fonte: non è indipendente. | Presentare 23.440 come conteggio e 50.836 come stima CBP, con la differenza di 2,17 volte non spiegata. Togliere "basso perché vecchio regime". Scrivere che il secondo modo indipendente è la fonte GAO contro la fonte CBP, non le ore. |
| M3 | medio | U2:21-22, 196, 264-266, 270, 346, 529 | "0,25-1,5 M$/anno ogni 10 clienti" non è sostenuto come mercato: 10 è un numero scelto; il prezzo viene da una pagina di venditore che dice "+" e "Mid-market platforms run lower" (U4026:107), quindi 25 k$ non è un minimo; nessun secondo modo indipendente (awk:14 rifà la stessa moltiplicazione). Il "tetto" 63-377 M$ conta anche i broker: è fuori dalla riga "cosa vendiamo" e va buttato (CLAUDE.md). Il canone 10 k$ di U2:270 non ha fonte e sta sotto i 25 k$. | Scrivere "mercato V1a: non stimabile (numero di clienti e prezzo nostro non noti)"; togliere il tetto 63-377 M$; per il criterio 4 scrivere "non dimostrato" senza la cifra per 10 clienti, oppure indicarla come "esempio, non stima"; dare una fonte per 10 k$ o toglierlo. |
| M4 | medio | U2:13-14, 30, 363 | V3 riformulata: la difesa da H097816 vale solo se si passano **interi archivi** a chi valuta (R4008: "purchasing, inventory and sales databases"; analisi "solely by K&A"). Scegliere i record utili al drawback è "gathering of the information which will be placed on those documents" (HQ 115248, RH008). La scheda non dice né questo limite né a chi vanno i dati. U6002:60 (audit) vale per dichiarazioni "completed", non per drawback da chiedere. | Scrivere la forma precisa: "copia completa degli archivi, senza filtri legati al drawback, consegnata al cliente o al suo broker; prezzo fisso". Togliere U6002:60 dai "pro" di V3 o limitarlo. |
| B1 | basso | U2:16 | "fai-da-te raro" con fonte U4004:252-253: la parola "rare" è in U2033:215; U4004:253 dice "most companies use a ...". | Citare U2033:215. |
| B2 | basso | U2:287-307 | Prova a favore non usata: 19 CFR 143.1(a)(3), i service bureau ABI danno "data processing services for brokers and importers" senza customs business (U4013:27). | Aggiungerla, con il limite: la norma non dice dove finisce il "data processing". |
| B3 | basso | U2:59-60, 172-173, 543; risposta:46 | "Testo su un sito terzo": il testo ufficiale di 114654 si scarica da CBP (RH006, rulings.cbp.gov/api/ruling/114654), uguale nella decisione e nella conclusione; non risulta revocata (campo "revokedBy" vuoto). | Citare RH006 e togliere il limite. |
| B4 | basso | U2:299-302 | La deduzione sostituisce "broker or other licensed person" (J3036:426) con "l'importatore". Si regge in parte su J3036:422-423 ("on behalf of others"), non citata. | Citare J3036:422-423 e lasciare "deduzione, non decisa da CBP". |
| B5 | basso | U2:314-315 | H068278 scenario 2: chi inserisce a mano sono broker o spedizioniere canadesi, e "The bureau ... will prepare the paperwork" (U4017:64). È un po' meno vicino a V1a di come è scritto. | Aggiungere la sfumatura (vale anche come piccola difesa di V1a). |

## Verdetto della scheda (idea A)

- **"Scartata nella forma scritta": confermato** (R4001:26; J3037:69; R4004:17).
- **V1a: aperta, ma più debole di come la scrive la versione 3.** Nessuna fonte la vieta in modo esplicito, e la prassi
  (venditori ABI certificati, MIC, CargoWise) e 143.1(a)(3) la difendono. Contro ci sono due decisioni sul caso
  "il cliente presenta da sé" (114199 sul drawback, 115248) e il motivo di H068278 (U4017:88). Le 6 condizioni non
  coprono la logica di calcolo, che è il valore del prodotto. **Non la chiudo**: la decide un ruling CBP con i fatti
  precisi (serve il "sì" di Mirko).
- **V1b:** aperta, la più debole. D'accordo con la scheda.
- **V2:** aperta, debole; mercato 0,23-0,51 M$/anno al prezzo verificato. D'accordo.
- **V3 riformulata:** aperta solo nella forma "archivi interi, senza filtri" (M4). Debole.
- **V4:** fuori riga. D'accordo.
- **Mercato delle varianti:** V2 piccolo; V1a non stimabile (M3). Il criterio 4 resta "non dimostrato".
- Idee B, C, D: non toccate in questo giro; calcoli rilanciati identici.

## Verdetto finale: **NON PULITO**

0 critici, 3 alti (A1, A2, A3), 4 medi (M1-M4), 5 bassi (B1-B5). Nessun rilievo chiude l'idea A: cambiano il peso
delle prove su V1a e la lettura del mercato.

File creati da me (nessun commit): `calcoli/REV_U2_giro3.py`, `.awk`, `.out`, `_awk.out`; fonti RH001-RH009 in
`fonti/` (RH001 e RH003 bloccate, 403; RH005 binario).
