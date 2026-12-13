# H4 – Mercati emergenti in Europa e in Italia (2026-2027) con vantaggio per un fondatore italiano

Ricerca del 13/12/2026, giro 3. Metodo: `istruzioni-giro3.md` + `istruzioni-ricercatori.md` (pagine scaricate intere con
`prendi.py`, lette tutte; i menu e i piè di pagina ripetuti li ho saltati, il testo degli articoli l'ho letto tutto).

## Pagine lette

**Avviso importante sul metodo.** Al primo tentativo WebSearch ha risposto che il limite di 200 ricerche per turno,
condiviso da tutti i ricercatori, era già finito. Il messaggio del sistema vieta esplicitamente di aggirare il limite
interrogando motori di ricerca da Bash: per questo **non ho usato `cerca.py`** (interroga Bing/DuckDuckGo, quindi è proprio
l'aggiramento vietato). Ho trovato le pagine in un altro modo: indirizzi ufficiali noti, home page di testate di settore
(QualEnergia, QuiFinanza, CorCom, Insurance Trade, FiscoOggi) e i link presenti dentro le pagine. Conseguenza: su alcuni
temi (assicurazione catastrofale, percentuali delle success fee, revisione delle bollette) non ho trovato fonti. Li
segno come "non trovato" e scrivo cosa ho tentato. Se Mirco vuole chiudere questi buchi, serve un nuovo turno con le
ricerche web disponibili.

**Lette per intero (28):** H4003, H4008, H4011, H4017, H4018, H4019, H4025, H4026, H4027, H4029, H4030, H4031, H4032,
H4033, H4035, H4036, H4038, H4039, H4040, H4041, H4042, H4043, H4044, H4045, H4047, H4052, H4054, H4057.

**Lette solo in parte (2):** H4034 (QualEnergia PRO: dopo due righe c'è il paywall), H4010 (Wikipedia, rendicontazione
di sostenibilità: letta solo la parte su CSRD e Omnibus).

**Scaricate ma non lette, quindi non usate (3):** H4015 (Gaia-X), H4024 (home page RSE), H4050 (Wikipedia, compensi
condizionati al risultato).

**Bloccate o vuote (17):** H4001 (GSE, CER: 403), H4002 e H4023 (MIMIT, Transizione 5.0: nessuna risposta), H4004
(Commissione UE, ViDA: 404), H4005 (Commissione UE, Omnibus: 404), H4006 (EPC, Verification of Payee: 403), H4007 (CSEA
energivori: pagina vuota di contenuto), H4009, H4012, H4013, H4014, H4049, H4053 (voci Wikipedia inesistenti: 404),
H4016 e H4056 (Wikipedia: 429, troppe richieste), H4020 e H4048 (Expense Reduction Analysts Italia: 404), H4021 (ANIA:
403), H4022 (Energy Communities Repository UE: nessuna risposta), H4028 (Tinexta: nessuna risposta), H4046 (Ayming,
bandi: pagina vuota), H4051 (Leyton UK, FAQ: 404), H4055 (Commissione UE, pagamenti istantanei: 404).

## Il contesto che cambia tutto: in Italia nel 2026 è tornata la crisi dell'energia

- La CGIA stima che nel 2026 le famiglie italiane spenderanno per luce e gas 53,8 miliardi, contro i 44 del 2025: "un
  aumento del 22,2%". "Dall'inizio del conflitto in Iran il prezzo del gas è passato da 35 a 90 euro per megawattora"; il
  prezzo all'ingrosso dell'elettricità "è salito da 114 a 249 euro per megawattora, con una crescita del 117,5%"
  [fonte: H4029]. La stessa pagina cita un'"Inflazione ottobre 2026 al 5,5%" [fonte: H4029].
- Il 14 dicembre il PUN segnato da QualEnergia era "234,78 €/MWh" [fonte: H4031]. Il tema C dava un PUN medio 2025 di
  115,9 €/MWh [C024, C025]: il prezzo si è circa raddoppiato [deduzione].
- La Manovra 2027 mette sull'energia "oltre 7,9 miliardi di euro complessivi" [fonte: H4026].
- L'UE non riduce le tasse sull'elettricità: il Consiglio ha tolto dalla bozza "ogni riferimento alla tassazione
  dell'energia" [fonte: H4038]. Gli oneri di rete pesano "per circa il 25% sulla spesa complessiva degli utenti"
  [fonte: H4030].

[deduzione] Per le PMI italiane il 2027 è l'anno in cui il costo dell'energia e i soldi pubblici per pagarla (aiuti,
crediti, contributi) diventano la voce più calda. È il "mercato con carenza" di questo giro: manca energia a buon prezzo,
mancano persone che sappiano incassare gli aiuti, e lo Stato mette miliardi nuovi.

## Tabella dei mercati trovati

Una riga su cosa vendiamo e a chi, valida per tutta la tabella: **software che fa incassare o risparmiare soldi misurabili
alle imprese italiane (PMI) sui costi dell'energia e sugli aiuti pubblici, pagato a percentuale del valore ottenuto.**

| Mercato | Prova che cresce | Prova di carenza | Chi entra (attori, soldi 2025-26) | Chi paga e quanto | Ci entra un prodotto solo software? |
|---|---|---|---|---|---|
| **1. Energy Release per le micro e PMI non energivore (nuovo, 2027-2030)** | 3,53 mld €: "1.000 milioni di euro nel 2027, 1.430 milioni nel 2028, 600 milioni nel 2029 e 500 milioni nel 2030"; aiuto fino al "50% del prezzo medio all'ingrosso" su non più del "50% del consumo annuo" [H4026]. Per gli energivori altri 2,5 mld 2028-2030 [H4026] | Le domande si fanno al GSE con obbligo di reinvestire "almeno il 100% dell'aiuto" in investimenti green entro 36 mesi, "pena la revoca con interessi" [H4026]; decreto attuativo ancora da scrivere [H4026] | Consulenti di finanza agevolata (Tinexta Innovation Hub, Leyton, Ayming) già scrivono guide sulla misura [H4026]; altri attori non verificati | L'impresa che riceve l'aiuto. Percentuale del consulente: **non trovata** | Sì in parte: il calcolo dell'aiuto e del reinvestimento si fa con le bollette; le perizie no [deduzione] |
| **2. Comunità energetiche rinnovabili (CER/CACER)** | 6.917 configurazioni a fine settembre 2026, 562 MW, circa 70.000 punti di prelievo; "nel 2025 si sono superate le 2.700 nuove iscrizioni", nel 2026 "oltre 2.500" nei primi 9 mesi; CER attive "da 25 a 904" [H4040]. Il GSE ne contava "oltre 4.800" al 31 agosto [H4039]. Facility PNRR: contributi a "38.895 soggetti per 1.031,2 milioni di euro" [H4036] | Lamentele sul GSE: "un sito farraginoso che non funziona e la lentezza delle risposte", "scarsa puntualità nei bonifici degli incentivi" [H4039]. Una Regione vuole creare la figura dell'"esperto Cer" [H4035]. Incentivi oltre il 2027 "incerti" [H4040] | Comuni, cooperative (ènostra), terzo settore, utility; i venditori di software per le CER non li ho potuti leggere | La CER (cioè i soci) con gli incentivi GSE. Quanto prende chi gestisce: **non trovato** | Sì: la ripartizione degli incentivi, il monitoraggio dell'energia condivisa e le pratiche GSE sono lavoro su dati [deduzione] |
| **3. Crediti d'imposta e bandi per le imprese (iperammortamento/Transizione 5.0, ZES, R&S, bandi)** | Transizione 5.0: "oltre 36.000 le istanze presentate in pochi mesi", investimenti oltre "9,5 miliardi" (dichiarazione riportata da Radiocor) [H4026]; dotazione "9,8 miliardi" [H4025]. ZES 2025: 3,6 mld chiesti contro 2,2 disponibili, riparto al "60,3811%" [H4026] | Regole che cambiano spesso: perizia "obbligatoria" per ogni investimento [H4025]; contenzioso sul credito R&S, risolto con una perizia tecnica su 18 progetti [H4027]; plafond "esiguo" per il credito Cloud 4.0, con rischio di "click-day" [H4026] | Leyton: "Oltre 10 miliardi di euro ottenuti per i nostri clienti", "Oltre 1000 consulenti", "3000+" aziende in Italia [H4017]. Ayming: "€ 1 + miliardi benefici generati ogni anno", "1.600 colleghi" in 14 Paesi [H4018]. Tinexta Innovation Hub: "10000" clienti, "1000" collaboratori [H4019] | L'impresa. Percentuale (success fee): **non trovata** sulle pagine lette | In parte: la scrittura della documentazione tecnica sì; la perizia asseverata la deve firmare un tecnico [H4025] |
| **4. Costo dell'energia delle PMI (offerte, contratti, bollette)** | Bollette +22,2% nel 2026 [H4029]; crescono i contratti a lungo termine legati alle rinnovabili (Estra a 11,5 c€/kWh, A2A a 10,5 c€/kWh) "anche fra famiglie, professionisti e piccole imprese" [H4042] | Scegliere è difficile: "Difficile stabilire quale delle offerte citate sia più vantaggiosa, perché questo dipende da molte variabili di consumo individuali" [H4042] | Fornitori di energia (Estra, A2A, Enel, Plenitude, Energit, ènostra) [H4042]; revisori di bollette: **non trovati** | L'impresa, con il risparmio in bolletta. Percentuale di chi rivede le bollette: **non trovata** | Sì: confronto offerte e controllo bollette sono calcoli sui dati [deduzione] |
| **5. Cloud europeo e sovranità digitale** | OVHcloud Milano: "Oltre 1.000 clienti", "oltre 5.000" con un server virtuale; istanze "quadruplicate", dati "aumentati di undici volte" nel 2026 [H4032] | Non ho trovato una carenza (di capacità o di persone) | OVHcloud (dati del venditore) [H4032] | L'azienda che migra; per il tema D gli sconti OVH sono piccoli (D-4) | Debole: il tema D ha già trovato la gestione degli impegni OVH "troppo semplice" (D-4) |
| 6. Fatturazione elettronica europea (ViDA) | Dal 1/7/2030 e-fattura obbligatoria per il B2B tra Paesi UE; armonizzazione nel 2035 [H4011] | Lontana nel tempo (2030) | Non verificato | È un obbligo, non un risparmio | Debole per noi: in Italia la e-fattura c'è già, e il guadagno non si misura come risparmio [deduzione] |
| 7. Pagamenti istantanei e frodi | Regolamento UE del 13 marzo 2024 (IPR) [H4052] | Non verificato (pagina EPC sulla verifica del beneficiario bloccata) | Banche e loro fornitori | Le banche | No: serve stare dentro una banca o un fornitore certificato [deduzione] |
| 8. CSRD/ESG | Ambito iniziale "circa 50.000" aziende; Omnibus del 26/2/2025 e rinvio di 2 anni (al 2028) per le ondate 2 e 3 [H4010, letta in parte] | Il mercato si restringe | Consulenti ESG (Leyton ESG [H4044]) | Spesa di conformità | Debole: mercato che si riduce per legge, e non è un risparmio |
| 9. Polizza catastrofale obbligatoria per le imprese | Qonto vende "coperture per danni catastrofali" attraverso un broker del gruppo Facile.it [H4057]; IVASS ha fatto una "Seconda indagine sulle polizze a copertura dei rischi catastrofali" (15/6/2026) [H4003], ma il PDF non sono riuscito a scaricarlo | **Non trovato** | Assicurazioni e broker digitali (Qonto/Expertas [H4057]) | L'impresa paga il premio | Debole: è un obbligo, il valore è la copertura e non un risparmio misurabile [deduzione] |
| 10. Carenza di personale nelle PMI | 5,93 milioni di assunzioni programmate nel 2026; "Il 44,3% delle entrate è difficile da coprire"; a novembre "oltre 200mila profili" difficili da trovare [H4054] | Sì, forte [H4054] | Non verificato | L'impresa. Leyton recupera "sgravi contributivi non ancora utilizzati" [H4045] | Solo la parte "recupero degli sgravi sul lavoro" ha un valore misurabile; la carenza in sé non si risolve con un software [deduzione] |

## Schede dei 4 mercati migliori per noi

### Scheda 1 – Energy Release per le micro e PMI: calcolo, domanda al GSE e piano di reinvestimento

**Cosa vendiamo e a chi:** a micro e piccole imprese italiane non energivore (attraverso commercialisti e associazioni di
categoria), un software che dalle bollette calcola l'aiuto Energy Release, prepara la domanda al GSE e costruisce il
piano obbligatorio di reinvestimento (fotovoltaico, accumulo, pompe di calore), cercando di sommarlo agli altri aiuti
(contributo FV fino al 40%, iperammortamento, CER). Pagato a percentuale dell'aiuto incassato.

**Perché è un mercato emergente:** la misura è nuova (Manovra 2027), vale 3,53 miliardi in 4 anni e il 2027 è il primo
anno [fonte: H4026, "1.000 milioni di euro nel 2027"]. In più c'è il contributo "fino al 40%" per il fotovoltaico fino a
1 MW (1,2 miliardi, 2028-2030) [fonte: H4026]. Il reinvestimento è obbligatorio, "pena la revoca con interessi"
[fonte: H4026]: chi sbaglia il piano perde l'aiuto. È una carenza di competenze, come per le CER [deduzione].

1. **Chi lo vende già e quanto bene:** i grandi consulenti di finanza agevolata. Tinexta Innovation Hub ha già analizzato
   la misura articolo per articolo [fonte: H4026]. Leyton dichiara "Oltre 1000 consulenti" e "3000+" aziende in Italia
   [fonte: H4017]. Sono società di consulenza fatta da persone, non prodotti software [deduzione dalle pagine H4017,
   H4018, H4019, che descrivono "consulenti", "colleghi" e "collaboratori"]. Un prodotto software dedicato all'Energy
   Release non l'ho trovato, ma senza motore di ricerca non posso dire che non esista.
2. **I clienti se lo fanno in casa?** Una micro impresa no: l'83,6% degli italiani "conosce poco o per nulla gli
   incentivi pubblici" (indagine RSE sui consumatori, non sulle imprese) [fonte: H4033]. Il commercialista potrebbe farlo
   da solo. È lui il canale più probabile, non il concorrente [deduzione].
3. **Chi paga e quanto:** paga l'impresa, con una parte dell'aiuto. Esempio [deduzione, numeri ipotetici e da
   verificare]: una PMI che consuma 200 MWh l'anno. L'aiuto massimo è il 50% del prezzo all'ingrosso (circa 115 €/MWh se
   il PUN fosse 230) sul 50% dei consumi (100 MWh), quindi circa 11.500 € l'anno. Il calcolo esatto dipende dal decreto,
   che non c'è ancora. La percentuale che chiedono oggi i consulenti **non l'ho trovata**.
4. **Difendibile contro "lo rifaccio con Claude e open source"?** Debole all'inizio: la regola è pubblica. Le cose che non
   si copiano subito sono quattro. (a) Le integrazioni: lettura automatica delle bollette (PDF e XML della fattura
   elettronica) e dei dati del contatore. (b) Il rischio: se il piano di reinvestimento è sbagliato, l'aiuto viene
   revocato con gli interessi; chi garantisce il piano ha valore. (c) La combinazione di più aiuti sullo stesso
   investimento, con regole di cumulo che cambiano. (d) Il canale dei commercialisti [deduzione].
- **Il modo diverso (stile Olix):** i consulenti vendono ore di persone alle medie imprese. Noi vendiamo un calcolo
  automatico alle micro imprese che oggi nessuno segue perché valgono poco per un consulente. Lo stesso mercato (aiuti
  pubblici all'energia), ma con un costo per pratica molto più basso [deduzione].
- **Cosa andrebbe testato:** (1) uscita del decreto MASE e via libera UE (sono condizioni della misura [H4026]); (2) con 20
  bollette vere di PMI, se il calcolo automatico coincide con quello fatto a mano; (3) se un commercialista paga o
  rivende; (4) quanto chiedono oggi i consulenti (percentuale).
- **Esito: candidato forte, ma con un rischio di calendario.** La misura dipende da un decreto e dall'UE. Fonti: H4026,
  H4029, H4033.

### Scheda 2 – Gestione delle CER: ripartizione degli incentivi, pratiche GSE, prova dei benefici

**Cosa vendiamo e a chi:** ai referenti e ai gestori delle CER (Comuni, cooperative, associazioni, imprese), un software
che segue l'energia condivisa ora per ora, controlla che il GSE paghi il giusto, prepara le pratiche (ingresso e uscita
dei soci) e calcola e documenta la ripartizione dei benefici. Pagato a percentuale dell'incentivo recuperato o
incassato.

1. **Chi lo vende già e quanto bene:** nelle pagine lette compaiono partner tecnici come la cooperativa ènostra [fonte:
   H4041] e l'iniziativa pubblica del GSE (la "Vetrina delle comunità energetiche") [fonte: H4039]. Le pagine dei
   venditori di software per le CER non sono riuscito a raggiungerle (la pagina del GSE era bloccata, H4001). Quindi
   **non so** quanti concorrenti ci sono e a che prezzo vendono.
2. **I clienti se lo fanno in casa?** Le CER sono piccole: "La potenza mediana delle Cer attive si attesta a circa 12 kW"
   [fonte: H4040]. Sono guidate da volontari e Comuni; si lamentano di "tempi troppo lunghi nell'esame delle istanze",
   "difficoltà nella modifica della composizione di una Cer" e della comprensibilità dei dati [fonte: H4039]. Non hanno
   personale tecnico. Prova indiretta: una Regione vuole creare apposta la figura dell'"esperto Cer" per il
   "monitoraggio dell'energia condivisa e degli incentivi" [fonte: H4035].
3. **Chi paga e quanto:** la CER, con gli incentivi del GSE. Esempio di ripartizione: "20% dei benefici economici a tutti
   i membri, il 30% in funzione dell'energia condivisa e il restante 50% ai produttori" [fonte: H4041]. Quanto vale in
   euro l'incentivo di una CER media: **non l'ho verificato** (la pagina con le tariffe GSE era bloccata).
   [deduzione] Con una mediana di 12 kW l'incentivo per singola CER è piccolo. Per fare soldi serve un prezzo per
   configurazione molto basso, oppure clienti che ne gestiscono molte (Comuni, utility, cooperative).
4. **Difendibile?** Medio. La parte che si copia: i calcoli delle regole GSE. Le parti che non si copiano subito: i dati
   del contatore e del GSE per ogni socio, lo storico per contestare i pagamenti sbagliati, la fiducia dei Comuni e la
   relazione con il GSE [deduzione].
- **Il modo diverso:** non un altro gestionale per le CER, ma un "controllore dei soldi" che paga solo se trova
  incentivi non pagati o in ritardo. È lo stesso modello dei recuperi a percentuale [deduzione].
- **Rischio grosso:** dal 2028 i nuovi impianti "non potranno più accedere all'attuale tariffa incentivante", salvo
  proroghe [fonte: H4041]; scadenza del decreto CACER al 31/12/2027 [fonte: H4036, H4040]. Però le CER già attive
  continuano a ricevere la tariffa per gli anni previsti (la durata esatta **non l'ho verificata**), e si prevede che la
  potenza attiva arrivi a 1,9-2,4 GW entro fine 2027 [fonte: H4040]: la base installata da gestire cresce comunque
  [deduzione].
- **Cosa andrebbe testato:** (1) con i dati di 3-5 CER vere, se ci sono differenze tra quanto dovuto e quanto pagato dal
  GSE (se non ci sono, il modello "a percentuale del recuperato" non regge); (2) la durata della tariffa (fonte GSE);
  (3) quanti software ci sono già e quanto costano.
- **Esito: candidato medio.** Mercato vero e in forte crescita, clienti senza personale, ma ogni cliente vale poco e
  dopo il 2027 c'è incertezza. Fonti: H4035, H4036, H4039, H4040, H4041.

### Scheda 3 – Documentazione tecnica per crediti d'imposta (iperammortamento/T5.0, R&S) e difesa nei controlli

**Cosa vendiamo e a chi:** alle PMI manifatturiere che investono, e ai consulenti e periti che lavorano per loro, un
software che prepara la documentazione tecnica (righe separate per ogni componente sulla piattaforma GSE, prove
dell'interconnessione, relazione R&S progetto per progetto) e la tiene pronta per un controllo. Pagato a percentuale
del credito ottenuto o difeso.

1. **Chi lo vende già:** Leyton ("Oltre 10 miliardi di euro ottenuti", "1000 consulenti") [fonte: H4017]; Ayming ("€ 1 +
   miliardi benefici generati ogni anno") [fonte: H4018]; Tinexta Innovation Hub (10.000 clienti, 1.000 collaboratori)
   [fonte: H4019]. Sono forti e conosciuti. Leyton promette "assistenza gratuita in caso di valutazione a verifiche"
   [fonte: H4047]. Hanno un portale clienti ("mo.no") [fonte: H4017], ma dalle pagine non si capisce se è un prodotto
   software.
2. **In casa?** Le grandi aziende in parte sì; le PMI no, perché le regole sono molto tecniche. Per esempio, ogni
   componente di un impianto "deve essere indicata in una riga separata"; per i software sono ammesse "solo le licenze
   capitalizzabili", mentre i SaaS sono esclusi [fonte: H4025].
3. **Chi paga e quanto:** l'impresa. Il mercato è grande (36.000 istanze, 9,5 miliardi di investimenti [H4026]). La
   percentuale: **non trovata**.
4. **Difendibile?** Il punto debole: la "perizia tecnica asseverata" resta "obbligatoria" per tutti gli investimenti
   [fonte: H4025], e la deve firmare un tecnico abilitato. Il nostro software non sostituisce la firma: deve vendere al
   perito o insieme a lui [deduzione]. Quello che non si copia: lo storico dei casi e dei controlli e le sentenze, per
   esempio la sentenza 930/2026 dice che il giudizio sul credito R&S va fatto "progetto per progetto" [fonte: H4027].
- **Il modo diverso:** i consulenti vendono la pratica; noi vendremmo la pratica già documentata per un controllo,
  costruita automaticamente dai dati della fabbrica (macchine interconnesse, log). Così costa meno e si difende meglio
  [deduzione].
- **Cosa andrebbe testato:** (1) se i periti comprerebbero lo strumento (5 interviste); (2) con 3 pratiche vere, quanto
  tempo si risparmia; (3) la percentuale che chiedono oggi i consulenti.
- **Esito: candidato medio.** Mercato enorme e validato da concorrenti grandi, ma la firma del perito e la fiducia
  verso i marchi noti sono barriere per un fondatore solo. Fonti: H4017, H4018, H4019, H4025, H4026, H4027, H4047.

### Scheda 4 – Scelta del contratto di energia e controllo delle bollette per le piccole imprese

**Cosa vendiamo e a chi:** alle piccole imprese e ai professionisti, un software che legge le bollette elettroniche,
confronta le offerte (prezzo fisso, indicizzato al PUN, contratti a lungo termine legati alle rinnovabili, CER) sui
consumi veri ora per ora e segnala gli errori. Pagato a percentuale del risparmio verificato in bolletta.

1. **Chi lo vende già:** non l'ho potuto verificare (né i siti di confronto né i revisori di bollette a percentuale
   erano raggiungibili senza motore di ricerca). Nel tema D non ci sono attori italiani di questo tipo.
2. **In casa?** Per una piccola impresa no. La fonte dice che il confronto richiede di "ricostruire la spesa complessiva
   a parità di consumi, tenendo conto anche degli orari di prelievo" [fonte: H4042].
3. **Chi paga e quanto:** l'impresa. Il valore cresce con la crisi: elettricità all'ingrosso da 114 a 249 €/MWh
   [fonte: H4029]. La percentuale dei concorrenti: **non trovata**.
4. **Difendibile?** Debole: il confronto delle offerte è facile da rifare. Le cose difendibili sono i dati orari del
   contatore e lo storico delle bollette di molti clienti [deduzione].
- **Esito: candidato debole come prodotto da solo; forte come pezzo di ingresso della Scheda 1.** Chi legge già le
  bollette per l'Energy Release ha anche i dati per il confronto delle offerte [deduzione]. Fonti: H4029, H4042.

## Scartati o deboli, con il motivo

- **ViDA / e-fattura:** l'obbligo per il B2B tra Paesi UE parte nel 2030 [H4011]; in Italia la e-fattura c'è già; è
  conformità e non un risparmio. Debole.
- **Pagamenti istantanei e frodi:** è il mercato delle banche; per entrarci serve essere dentro un fornitore
  certificato. Non adatto a un fondatore solo [deduzione]. Le pagine EPC e della Commissione erano bloccate.
- **CSRD/ESG:** l'Omnibus restringe l'obbligo e lo rinvia di 2 anni [H4010]. Il mercato si restringe. Debole.
- **Polizza catastrofale:** è un obbligo assicurativo, il valore non è un risparmio misurabile; le fonti (IVASS, ANIA)
  erano bloccate o non scaricabili. Non valutabile.
- **Cloud europeo:** cresce [H4032], ma il tema D ha già trovato la gestione degli impegni OVH troppo semplice (D-4).
  Debole, già nei memo dei temi.
- **Carenza di personale:** il problema è vero [H4054], ma con un software si recupera solo una parte: gli sgravi sul
  lavoro non usati (lo fa Leyton [H4045]). Può entrare nella Scheda 3 come parte dello stesso "recupero degli aiuti".

## Cosa non ho potuto verificare

Ho cercato solo navigando tra siti e link (WebSearch esaurito; `cerca.py` non usato perché aggira il limite, vedi in
cima). Non trovati:
- **Le percentuali (success fee)** di Leyton, Ayming e Tinexta: le loro pagine lette non le riportano (H4017, H4018,
  H4019, H4044, H4045, H4047). La pagina FAQ di Leyton UK non esiste (H4051).
- **I revisori di bollette a percentuale del recuperato in Italia:** il sito italiano di Expense Reduction Analysts dà
  404 (H4020, H4048). Nessun altro nome verificato.
- **I numeri GSE sulle tariffe CER** (euro/MWh, durata): GSE bloccato (H4001).
- **I software per le CER** e i loro prezzi: non raggiunti.
- **La polizza catastrofale:** quante imprese sono coperte, scadenze, prezzi. IVASS ha un'indagine del 15/6/2026 [H4003]
  ma il PDF non è nell'HTML della pagina; ANIA bloccata (H4021).
- **Il numero di micro e PMI che potrebbero chiedere l'Energy Release:** non cercato con fonte (servirebbe ISTAT o
  ARERA).
- **I soldi raccolti nel 2025-2026 dalle startup in questi mercati:** non trovati (Sifted e StartupItalia: 403).
- **Il testo finale della Manovra 2027:** le cifre di H4026 sono del disegno di legge, con "circa 7.000 emendamenti" ancora
  in discussione [H4026]; possono cambiare.
- La frase "nuovo Piano Transizione 5.0" di Tinexta [H4026] e la frase "Iperammortamento... sostituisce i precedenti regimi
  Transizione 4.0 e Transizione 5.0" di Leyton [H4047] sembrano descrivere la stessa misura con due nomi diversi; non l'ho
  potuto verificare sul sito del MIMIT (bloccato, H4002, H4023).
