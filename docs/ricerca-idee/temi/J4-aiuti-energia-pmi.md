# J4 – Aiuti per l'energia alle micro e PMI italiane (candidato H4): regge o cade?

Ricercatore J4, 13/12/2026 sera. Metodo: `istruzioni-giro4.md` + `istruzioni-ricercatori.md` (pagine scaricate intere
con `prendi.py` e lette con `sed`/`awk`; menu, cookie e "articoli correlati" saltati). Ruolo: prima avvocato del
diavolo, poi difensore. Scheda di partenza: `temi/H4-europa-italia.md`, Scheda 1 (riletta tutta, insieme alle sue
fonti H4026, H4029, H4034, H4025).

## Cosa ha verificato / cosa NON ha verificato
- **Verificato sul testo di legge:** articoli 82 e 83 del ddl di bilancio 2027 (testo bollinato [J4007]), la
  relazione illustrativa [J4008], la relazione tecnica [J4009] e il dossier del Servizio Studi della Camera [J4010].
  Lo stato dell'iter è al 5/12/2026 [J4031]. Il PUN è verificato su GME [J4052] e ARERA [J4005]. I consumi delle
  imprese non energivore vengono da ARERA [J4025].
- **Calcolo:** `calcoli/J4_energy_release.py` (formula unica sui consumi) e `calcoli/J4_energy_release.awk` (somma
  per classi di consumo ARERA). Uscite in `.out`. I due modi danno lo stesso aiuto per MWh: 32,67 €/MWh nello
  scenario centrale.
- **NON verificato:**
  - Il testo finale della legge: il voto finale è atteso intorno al 30/12 [J4031].
  - Il decreto MASE e l'autorizzazione UE: non esistono ancora.
  - Le percentuali di Leyton, Ayming e Tinexta: non pubblicate. Ho trovato un solo esempio di success fee (6%) [J4004].
  - Il lavoro dei CAF su questi aiuti: non trovato.
  - Quante PMI con consumi tra 50 e 1.000 MWh ci sono in Italia: non trovato.
  - La quota di PMI dentro i consumi "non energivori" di ARERA: è uno scenario (50/70/100%).
- **Revisione:** questo lavoro **NON** è passato dalla skill gstack `review` né dal revisore esterno. Da sotto-agente
  non posso lanciarli (non ho lo strumento per avviare altre istanze). Non è finito finché la sessione principale
  non lo fa.

**Lette per intero (30):** J4003, J4004, J4005, J4006, J4011, J4012, J4013, J4016, J4017, J4018, J4019, J4020, J4021,
J4026, J4027, J4030, J4031, J4032, J4035, J4038, J4039, J4040, J4041 (è la pagina 2 dell'articolo), J4042, J4043,
J4044, J4045, J4046, J4051. Rilette dal giro H4: H4026, H4029, H4025.
**Lette in parte (8), con la parte letta:**
- J4007 (ddl, artt. 76-84);
- J4008 (relazione illustrativa, artt. 76-84);
- J4009 (relazione tecnica, artt. 80-84);
- J4010 (dossier Camera, schede artt. 82-84);
- J4014 (audizione Conflavoro: sintesi e punto 5.24);
- J4023 (comunicato ARERA, parte elettricità);
- J4025 (relazione annuale ARERA in inglese, tabelle 3.3, 3.15 e 3.19 con il loro testo);
- J4052 (newsletter GME, pagine 1-2).

**Scaricate e non lette:** J4048 (ARERA 245/2025), J4053 (newsletter GME di gennaio: il testo estratto dal PDF è
illeggibile).
**Bloccate (14):** J4001 (403), J4002 (pagina scaduta), J4015 (403), J4028 (404), J4033 (403), J4034 (403), J4036
(403), J4037 (senza testo), J4047 (connessione fallita), J4049 (connessione fallita), J4050 (404), J4054 (connessione
interrotta), J4055 (pagina di verifica anti-bot), J4056 (403). H4034 resta dietro paywall.
**Ricerche web usate:** 24 su 40.

---

## Cosa vendiamo e a chi (una riga)
A micro e PMI italiane non energivore, attraverso commercialisti e associazioni, un software che:
- legge le bollette;
- calcola l'Energy Release PMI e gli aiuti che si possono sommare;
- prepara la domanda al GSE e il piano obbligatorio di reinvestimento, e lo segue per 36 mesi.

È pagato a percentuale dell'aiuto incassato e non revocato.

---

## 0. Lo stato vero delle cose (prima di tutto)

### 0.1 Energy Release PMI (art. 83 del ddl di bilancio 2027)
- **Testo.** È un "regime temporaneo di sostegno" per micro, piccole e medie imprese non iscritte nell'elenco CSEA.
  Ha questi limiti:
  - tetti di spesa: "1.000 milioni di euro nel 2027, di 1.430 milioni di euro nel 2028, di 600 milioni di euro nel
    2029 e di 500 milioni di euro nel 2030";
  - aiuto "non superiore al 50 per cento del prezzo medio all'ingrosso", "con riferimento a non più del 50 per cento
    del consumo annuo del beneficiario negli anni 2028, 2029 e 2030" [fonte: J4007, art. 83].
- **Obbligo di reinvestire.** Bisogna destinare "almeno pari al 100 per cento dell'aiuto" a investimenti "avviati dopo
  la domanda e completati entro trentasei mesi dalla concessione". Il GSE, "anche avvalendosi delle camere di
  commercio", verifica e recupera l'aiuto "maggiorato degli interessi" [fonte: J4007].
- **Decreto MASE "entro trenta giorni".** Fisserà i requisiti, la metodologia di calcolo e i "massimali differenziati
  per dimensione d'impresa" [fonte: J4007]. L'efficacia "è subordinata all'autorizzazione della Commissione europea"
  [fonte: J4007, comma 2].
- **Non è legge.** Al 5/12 il ddl era in Commissione Bilancio della Camera (A.C. 3174-bis), con l'Aula "dal 18/12" e
  il Senato con "via libera intorno al 30/12". Fonte: "La misura non è in vigore: il ddl è all'esame della Camera"
  [fonte: J4030, J4031]. Il 4/12 c'erano ancora votazioni sugli emendamenti [fonte: J4012].
- **Il quadro UE non è indicato.** Il dossier della Camera scrive che l'art. 83 si limita a dire "nel rispetto della
  disciplina dell'Unione europea... senza indicare il quadro di compatibilità". Le possibili basi sono quattro:
  - la sezione 4.5 della CISAF, con cui "il regime potrebbe riguardare solo le PMI non energivore operanti in tali
    settori, e non la generalità delle PMI";
  - il de minimis (300.000 € in tre anni), che però "non richied[e] l'autorizzazione";
  - il GBER;
  - la notifica diretta, "con esiti e tempi meno prevedibili" [fonte: J4010].
  Il quadro temporaneo per il Medio Oriente vale solo per aiuti concessi "entro il 31 dicembre 2026" [fonte: J4010].
- **I soldi del 2027 non hanno un uso chiaro.** "Né la relazione illustrativa né la relazione tecnica sembrano
  chiarire a quali consumi debbano riferirsi le risorse del 2027" [fonte: J4010].
- **La relazione tecnica non dà numeri sui beneficiari.** "L'onere effettivo dipenderà dal numero e dalla dimensione
  delle imprese ammesse, dall'incremento del prezzo dell'energia rispetto al periodo di riferimento..." [fonte: J4009].
- **Una fonte dice una cosa diversa.** Renewable Matter descrive l'Energy Release PMI come energia "a prezzo
  calmierato" anticipata dal GSE [fonte: J4032]. Il testo del ddl invece parla di una compensazione sul costo
  [J4007]. Vale il testo di legge.

**[deduzione] Tempi realistici.**
1. Legge in vigore all'1/1/2027.
2. Decreto MASE: 30 giorni sulla carta.
3. Notifica UE: tempi non noti, perché la base giuridica è da scegliere.
4. Poi il portale GSE.

Le prime domande vere difficilmente arrivano prima della seconda metà del 2027. Non c'è una fonte sul calendario
del GSE.

### 0.2 Gli altri aiuti della lista
- **Crediti d'imposta energia (quelli del 2022-23).** "provvedimenti straordinari ormai cessati" [fonte: J4026]. Nel ddl
  2027 (artt. 76-85 letti) non ci sono crediti d'imposta sull'energia per le PMI [fonte: J4007]. Il DL energia di
  febbraio 2026 ha dato invece uno sconto **automatico** in bolletta sugli oneri, pagato con l'IRAP del settore
  energetico (+2 punti) [fonte: J4040, J4019]. Uno sconto automatico non ha bisogno di nessun intermediario
  [deduzione].
- **Agevolazioni energivori CSEA.** Servono consumi di almeno 1 GWh/anno e settori industriali precisi. La
  dichiarazione è annuale sul portale CSEA. Le condizionalità verdi impongono una diagnosi energetica (D.Lgs. 102/2014)
  o la ISO 50001, e per le imprese nuove una "relazione peritale" [fonte: J4026]. Non sono micro o PMI tipiche: è un
  altro cliente.
- **Transizione 5.0 / iperammortamento.** La certificazione del risparmio la fa un "tecnico incaricato delle attività di
  certificazione" [fonte: J4027]. Il "tecnico certificatore deve attestare" l'interconnessione [fonte: H4025]. Riguarda
  solo i beni dell'allegato A (macchinari) [fonte: J4027].
- **Conto Termico 3.0 per le imprese.** Serve una riduzione della domanda di energia primaria "di almeno il 10%",
  certificata (APE) [fonte: J4041]. Le imprese possono fare domanda "direttamente... o tramite una ESCO" [fonte: J4042].
- **Contributo fotovoltaico fino al 40% (art. 79, 1,2 mld nel 2028-2030).** È solo per chi accede al meccanismo del
  DM 18/6/2026 [fonte: J4007].

**Serve una firma professionale che noi non possiamo dare?**
- **Sì** per Transizione 5.0 (certificatore), Conto Termico (APE e certificazione), CSEA (diagnosi e perizia)
  [J4027, J4041, J4026].
- **Per l'Energy Release PMI non si sa**: dipende dal decreto [J4007]. Il testo affida la verifica degli investimenti
  al GSE, non a un perito [J4007].

### 0.3 Il tema "PUN +117%" è vero? (fonti GME e ARERA lette)
- **GME, ottobre 2026:** PUN Index "230,82 €/MWh", contro 111,04 di ottobre 2025: "+107,9%". Settembre ≈ 207,5
  (230,82 − 23,27) [fonte: J4052].
- **ARERA:** media 2025 = 115,9 €/MWh; ottobre 2026 = 230,8; il giorno 11/11/2026 = 293,9 [fonte: J4005].
- **Il +117,5% della CGIA** confronta "da 114 a 249 euro" "dall'inizio del conflitto in Iran" [fonte: H4029], cioè
  un punto prima e un picco dopo, non due medie annue.
- **Confartigianato:** "Nei primi otto mesi del 2026 il PUN Index medio è risultato superiore del 17,4% rispetto allo
  stesso periodo del 2025" [fonte: J4017].

**[deduzione, calcolo a mano]** Media gennaio-ottobre 2026 ≈ (115,9 × 1,174 × 8 + 207,5 + 230,8) / 10 ≈ 152,7
€/MWh, cioè circa +32% sulla media 2025.

**Verdetto sul tema.** È vero che il prezzo è raddoppiato **negli ultimi mesi** (ottobre +108% su un anno prima). Non
è vero come media dell'anno 2026. Per l'Energy Release conta il prezzo **2028-2030**, che nessuno conosce oggi.

---

## 1. Chi lo vende già (avvocato del diavolo: il mercato è già occupato?)

| Chi | Cosa fa davvero (pagina letta) | Soldi / clienti | Prezzo |
|---|---|---|---|
| **TeamSystem – portale Finanza Agevolata** | Portale "dedicato ai professionisti, in particolare commercialisti", "dalla selezione dei bandi alla gestione delle pratiche, fino alla rendicontazione", controllo del de minimis, possibilità di chiamare "Esperti di Finanza Agevolata" [J4046]. Vende anche consulenza diretta sui bandi [J4020] | Gruppo grande (capitale 24 M€ [J4046]); i clienti del portale non sono dichiarati | Non pubblico |
| **BandoSubito** (Torino) | AI che monitora "oltre 300 fonti", verifica la prefattibilità e aiuta a compilare le domande; versione PRO in abbonamento per consulenti e commercialisti, versione SELF per le imprese [J4043] | Round da 450k + 1,2 M€ [J4043] ("2 milioni" secondo [J4044]); "oltre 300 professionisti" ogni giorno [J4043] | Abbonamento; i lead vanno ai consulenti affiliati [J4045] |
| **Billding** | App che controlla le bollette di famiglie e piccole imprese e avvisa quando conviene cambiare [J4035] | 530k€ dai fondatori di Satispay, Fatture in Cloud e SOStariffe; obiettivo di fatturato 1,5 M€; 35 persone; convenzione con FIPE-Confcommercio, integrazioni con Satispay e Qonto [J4035] | Gratis per il cliente: "riceve una commissione dal fornitore scelto" [J4035] |
| **Leyton, Ayming, Tinexta Innovation Hub** | Consulenza fatta da persone su crediti e bandi; Tinexta ha già analizzato la Manovra 2027 articolo per articolo [H4026] | Leyton "3000+" aziende in Italia, Tinexta "10000" clienti (giro H4) | Percentuale **non trovata** |
| **Consulenti piccoli** (incentivimpresa, reteagevolazioni) | Hanno già pagine dedicate all'"Energy Release PMI" [J4030] e agli energivori [J4026] | — | Tre modelli: fisso, a risultato, misto. Esempio: "una success fee al 6% su un contributo da 150.000 euro" [J4004] |
| **Associazioni** (Assolombarda, CNA) | Assolombarda dà "consulenza su tutte le tematiche legate alla gestione dell'energia" agli associati [J4021]. CNA ha un "Osservatorio", formazione e "convenzioni" [J4018] | — | Inclusa nella quota associativa [deduzione] |
| **Camere di commercio** | Nominate nell'art. 83 come aiuto del GSE nelle verifiche [J4007] | — | Pubblico [deduzione] |

**Startup non lette:**
- Sintropy AI (efficienza energetica per retail e alimentare, 1 M€) e Flexygrid: pagine bloccate (J4036, J4037).
- Invertix: non letta.
- Nessuna startup **dedicata all'Energy Release PMI** trovata. La misura non esiste ancora, quindi è normale
  [deduzione].

**Primo colpo dell'avvocato del diavolo.** Il canale che H4 voleva usare (i commercialisti) ha **già** un software
del suo fornitore principale (TeamSystem) e uno strumento AI con 300 professionisti (BandoSubito). Una parte di quello
che proponiamo (trovare l'aiuto e compilare la domanda) esiste già [J4046, J4043].

## 2. I clienti se lo fanno in casa?
- **Micro imprese: no.**
  - CNA: "Solo un quarto delle imprese che hanno eseguito un intervento lo ha fatto utilizzando una qualche forma di
    supporto"; "Sono le micro e piccole imprese in particolare a non beneficiare degli strumenti esistenti"; tra gli
    ostacoli le "Scarse competenze interne" [J4018].
  - Unioncamere (citata da BandoSubito): "nel 2024 solo il 5,21% delle imprese italiane ha ottenuto un contributo
    pubblico tramite bandi" [J4043, J4044].
- **Ma molti non avranno bisogno di nessuno se l'aiuto diventa automatico.** Conflavoro PMI ha chiesto in audizione un
  "contributo straordinario in bolletta... applicato dai venditori senza domanda sulla base dei dati delle fatture
  elettroniche" [J4014]. Lo sconto di febbraio 2026 sugli oneri è già automatico [J4040].
- **Il commercialista può farlo da solo.** Ha i dati di bilancio e del de minimis, e ha strumenti come TeamSystem
  [J4046]. incentivimpresa: "Per i voucher delle Camere di Commercio sotto i 10.000 euro la domanda è quasi sempre
  gestibile in autonomia" [J4004]. **[deduzione]** Un aiuto da poche centinaia di euro l'anno per una micro impresa
  rientra in questo caso.

## 3. Chi paga, chi firma, quanto vale (calcolo salvato, rifatto in due modi)
**Chi paga e chi firma.** Paga l'impresa. Firma il legale rappresentante, con SPID o CIE: "la responsabilità delle
dichiarazioni sostitutive resta del legale rappresentante" [J4004]. In caso di revoca "risponde sempre l'impresa
beneficiaria" [J4004].

**Quanto spende oggi.** Elettricità ai non domestici nel 2025: 26,25 c€/kWh in media, +24,1% sull'area euro [J4023].
Le piccole imprese pagano gli oneri per le rinnovabili a "53 euro/MWh", contro 3-5 €/MWh delle imprese con consumi
alti [J4019].

**Il calcolo** (`calcoli/J4_energy_release.py` e `.awk`):
- **Consumi ARERA 2025 "non energivori":** 64,54 TWh in bassa tensione + 58,02 TWh in media tensione = 122,56 TWh
  [J4025, tab. 3.3]. È un tetto, perché dentro ci sono anche grandi imprese e PA.
- **Se tutti ricevessero l'aiuto massimo** (25% del prezzo), a 230,82 €/MWh servirebbero 7,07 mld/anno. Il budget
  2028 (1,43 mld) ne copre il **20%**; a 115,9 €/MWh ne copre il 40%.
- **Scenario centrale** (70% del tetto è PMI, metà di loro fa domanda): **32,67 €/MWh**. Il secondo modo (somma per
  classi) dà lo stesso numero.

| Cliente tipo (scenario centrale, 2028) | Aiuto/anno | Fee 6% | Fee 10% |
|---|---|---|---|
| Micro, 10 MWh | 327 € | 20 € | 33 € |
| Piccola, 50 MWh | 1.633 € | 98 € | 163 € |
| Piccola, 200 MWh | 6.534 € | 392 € | 653 € |
| Media, 1.000 MWh | 32.670 € | 1.960 € | 3.267 € |

- **Come sono distribuite le piccole imprese.** Tra quelle che ARERA conta per classe di consumo (tutele graduali, 2025
  [J4025, tab. 3.19]), il 50,8% consuma meno di 5 MWh (media 1.792 kWh). Con 32,67 €/MWh ricevono **59 €/anno**; la
  fee del 10% vale **6 €**. Il 92,2% dei punti sta sotto i 50 MWh (classi da 0 a 50 MWh: 50,8+11,5+9,6+4,1+16,2), dove l'aiuto medio per classe resta sotto circa 1.100 €/anno
  (`J4_energy_release_awk.out`).
- **Monte fee totale.** Se tutto l'aiuto 2027-2030 (3,46 mld netti) passasse da intermediari, le fee varrebbero 208 M€
  al 6% e 346 M€ al 10%, in 4 anni e per tutti gli intermediari insieme.
- **Attenzione: non è un risparmio.** L'impresa deve spendere almeno quanto riceve in investimenti verdi [J4007]. Il
  valore vero è "l'investimento verde pagato dallo Stato" [deduzione]. Conflavoro: l'obbligo "trasforma il sostegno al
  prezzo in un cofinanziamento di investimenti che non è in grado di anticipare, con il rischio di un basso tiraggio"
  [J4014].

**Risultato del punto 3.** La versione H4 (micro imprese, percentuale dell'aiuto) **non sta in piedi per le micro**:
- 20-60 € di fee all'anno per cliente non pagano né l'acquisizione né l'assistenza;
- i numeri sono nel programma salvato e la stessa cosa esce in due modi.

Il valore c'è solo dai 50-100 MWh in su (fee di qualche centinaio fino a qualche migliaio di euro l'anno).
**[deduzione]** È proprio il motivo per cui i consulenti non servono le micro: lì non ci sono soldi.

## 4. Difendibile contro "lo rifaccio con Claude e open source"?
**Debole.** La formula è pubblica e il portale lo fa il GSE.

Cose che non si copiano in un giorno:
- **(a) I dati.** Le bollette elettroniche (XML) stanno nel cassetto fiscale gestito dal commercialista. L'accesso ai
  consumi orari passa dal Portale Consumi. Lì delegare un consulente può richiedere perfino "una procura notarile
  speciale" [J4017]. Chi risolve l'accesso ai dati per migliaia di imprese ha un vantaggio vero [deduzione].
- **(b) I 36 mesi di controlli** dopo la concessione, con revoca e interessi [J4007]. I controlli sugli aiuti "possono
  arrivare fino a dieci anni dopo" [J4004]. Uno storico di come il GSE verifica non lo ha nessuno all'inizio
  [deduzione].
- **(c) Le regole per sommare gli aiuti.** "Il cumulo... nel rispetto dei massimali applicabili, con divieto di
  doppio finanziamento" [J4007]. Per esempio Transizione 5.0 e il contributo FV per le CER: il cumulo "sembrerebbe
  preclusa" [J4027]. Queste regole cambiano spesso.
- **(d) Il canale:** commercialisti e associazioni. Però TeamSystem ce l'ha già [J4046].

Nessuno dei quattro è una barriera forte per TeamSystem o per un commercialista grande con Claude [deduzione].

## 5. Domande da investitore
- **Perché un'azienda compra noi e non il concorrente?**
  - Per una PMI da 50-1.000 MWh: perché il consulente (6% più una quota fissa [J4004]) non si muove su aiuti da 2-30
    mila euro l'anno senza la quota fissa. Noi chiediamo solo una percentuale **sull'aiuto erogato e non revocato**:
    incentivimpresa stessa consiglia "la formula a erogazione" [J4004].
  - Per il commercialista: TeamSystem e BandoSubito trovano i bandi ma non calcolano l'aiuto dalle bollette e non
    seguono il piano di reinvestimento [J4046, J4043]. **[deduzione]** Le loro pagine non lo dicono, ma "non lo dicono"
    non vuol dire "non lo fanno".
- **Cosa facciamo in più (il metodo diverso, "stile Olix").** Non vendiamo "la pratica" né "l'elenco dei bandi". Il
  flusso è questo:
  1. leggiamo una volta le fatture elettroniche dell'energia dal commercialista;
  2. calcoliamo l'aiuto;
  3. costruiamo **un solo piano di investimento** che somma Energy Release, contributo FV 40%, Conto Termico e
     iperammortamento entro i limiti di cumulo;
  4. teniamo le prove per il GSE per 36 mesi.

  Il guadagno per l'impresa è l'investimento verde coperto il più possibile da aiuti, senza rischio di revoca.
  [deduzione]
- **Perché i concorrenti non lo fanno, con prove.**
  - Per le micro non lo fanno perché lì non ci sono soldi: 6-60 €/anno di fee (calcolo sopra). È una ragione vera e
    **dice che anche noi non dobbiamo andarci**.
  - Per la fascia 50-1.000 MWh non ho trovato prove che non lo facciano. È lo stesso mercato dei consulenti
    (Leyton, Tinexta), con un costo per pratica più basso [deduzione].
- **Perché saremmo più forti?** Oggi **non** lo saremmo: nessun dato, nessun canale, nessuno storico. Il vantaggio
  possibile è solo il costo per pratica di un software rispetto alle ore di un consulente [deduzione].

## 6. Cosa va testato (il prodotto non è finito con la ricerca)
1. **Il testo finale della legge** (atteso intorno al 30/12 [J4031]). Controllare tre cose:
   - l'art. 83 resta e resta "a domanda", e non diventa uno sconto automatico in bolletta come chiede Conflavoro
     [J4014];
   - quale quadro UE viene scelto [J4010];
   - i massimali per dimensione d'impresa.

   Gratis: lettura della Gazzetta Ufficiale e poi del decreto MASE.
2. **Il parser delle bollette.** Con 20 fatture elettroniche XML vere di PMI (avute da un commercialista con il
   consenso del cliente), il consumo annuo e la zona di mercato letti dal programma devono coincidere con il conto
   fatto a mano.
3. **I limiti di cumulo.** Su 3 casi veri (FV + pompa di calore + Energy Release), il piano calcolato deve rispettare i
   limiti di cumulo. Da controllare su FAQ GSE e MIMIT.
4. **Il canale.** 5 commercialisti: (a) se hanno già TeamSystem o BandoSubito e se questi coprono la misura; (b)
   quante PMI sopra i 50 MWh hanno tra i loro clienti; (c) se rivenderebbero il servizio a percentuale. Si chiede
   solo, non si vende.
5. **L'alternativa degli installatori.** Verificare se installatori ed ESCO regalano la pratica a chi compra
   l'impianto, come già fanno le ESCO con il Conto Termico [J4042]. Se succede, il nostro prezzo è zero.

## 7. Le CER: dove si guadagna e chi incassa
- **Tariffa sull'energia condivisa per 20 anni:** "80€/MWh + (0÷40€/MWh)" sotto i 200 kW, più 4-10 €/MWh al
  centro-nord [J4038]. Si aggiunge il corrispettivo ARERA di circa 8 €/MWh (8,48 nel 2023) [J4038]. La parte variabile
  "oscilla tra 0 e 40€/MWh in funzione del prezzo dell'energia (al diminuire del prezzo di mercato... aumenta)"
  [J4038]. **[deduzione]** Con il PUN a 230 è vicina a zero.
- **Le tariffe valgono "non oltre il 31 dicembre 2027"** per i nuovi impianti [J4039].
- **Chi incassa:**
  - la CER riceve la tariffa e la divide tra i soci;
  - l'energia non condivisa "resta nella disponibilità dei produttori" ed è venduta a mercato [J4038];
  - chi investe nell'impianto (spesso un'impresa o una ESCO) prende vendita e autoconsumo;
  - nei Comuni sotto i 5.000 abitanti c'è anche il contributo PNRR del 40% [J4038, J4039].
- **Il "controllore dei pagamenti GSE" pensato da H4 vale poco.** L'energia condivisa "è determinata dal GSE, quindi
  senza nessun onere per i membri", "sulla base delle misure trasmesse automaticamente dai distributori" [J4038].
  **[deduzione]** Con una CER mediana da 12 kW (H4040), cioè circa 14 MWh prodotti l'anno, la tariffa vale meno di
  1.500 €/anno per CER. Per noi è un pezzo minore, non un prodotto.

---

## Verdetto: **regge con condizioni** (la versione "micro imprese" cade sui numeri)
- **Cade, con il calcolo in mano:** la versione H4 rivolta alle **micro** imprese pagata a percentuale. Una impresa da
  10 MWh riceve circa 327 €/anno. Metà delle piccole imprese ARERA consuma meno di 5 MWh e riceverebbe circa 59 €/anno.
  La fee vale 6-33 € [calcolo J4].
- **Regge con condizioni:** lo stesso prodotto rivolto alle **PMI da 50 a 1.000+ MWh** (aiuto di circa 1.600-33.000
  €/anno; fee di 100-3.300 €/anno), venduto da commercialisti o installatori come "piano di reinvestimento + 36 mesi di
  prove", pagato sull'aiuto erogato e non revocato. Condizioni:
  1. L'art. 83 passa nella legge **a domanda**, non come sconto automatico in bolletta [J4014, J4040].
  2. L'UE lo autorizza **per tutte le PMI** e non solo per i settori CISAF [J4010].
  3. Il test 4 trova commercialisti che lo rivendono e che non sono già coperti da TeamSystem o BandoSubito.
  4. Un consulente vero conferma la percentuale di mercato, oltre all'unico esempio del 6% [J4004].
- **Rischio calendario.** Niente fatturato prima della seconda metà del 2027 [deduzione]. La misura dura fino al 2030
  e i soldi calano: 1.430 M€ nel 2028, poi 600 e 500 [J4007].
- **Giudizio rispetto all'idea attiva.** È un mercato con soldi pubblici veri (3,53 mld [J4007]). È difendibile poco
  e dipende da un decreto e da Bruxelles. Lo segnalo come "candidato debole-medio". **Non lo chiudo**: la decisione è
  di Mirco.

## Cosa non ho potuto verificare
- Il testo finale della legge, il decreto MASE, la base UE scelta, i tempi del GSE: non esistono ancora (ricerche
  sull'iter: [J4031], [J4012]).
- Le percentuali di Leyton, Ayming e Tinexta. Ho cercato "Leyton success fee" e "success fee finanza agevolata
  percentuale", e ho tentato bsness.com e Cerved: bloccate o 404 (J4049, J4050, J4028).
- Il ruolo dei **CAF**: nessuna fonte trovata nelle ricerche fatte.
- I consorzi energia delle associazioni (CEnPI di Confartigianato): pagina bloccata (J4054).
- Il numero di PMI non energivore per classe di consumo su tutto il mercato (solo la distribuzione del servizio a tutele
  graduali [J4025]). La quota di PMI dentro i 122,56 TWh è uno scenario.
- Sintropy AI, Flexygrid, Invertix: pagine bloccate o non lette.
- La pagina pmi.it "Energy Release PMI" (J4001) e IPSOA (J4002): bloccate. Il contenuto l'ho preso dal ddl e dal
  dossier.
