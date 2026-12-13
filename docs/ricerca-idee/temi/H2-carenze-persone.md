# Tema H2: mercati nati da una carenza di persone, dove si paga già a percentuale del recuperato (13/12/2026)

Ricercatore del tema H2. Regole: `istruzioni-giro3.md` + `istruzioni-ricercatori.md`. Escluso tutto quello già in
`temi/F-oltre-infra.md` (CVE del kernel/CRA, VMware, test COBOL, documenti CRA, fatturazione elettronica, SAP ECC, AI Act).

Etichette: [fonte: ID] = letto sulla pagina scaricata intera; "numero del venditore" = detto da chi vende, non
verificabile; [deduzione] = mio ragionamento.

## Avviso importante su come è stata fatta questa ricerca

- **WebSearch non ha funzionato**: alla prima chiamata ha risposto che il limite di 200 ricerche del turno (condiviso
  da tutti gli agenti) era già finito. Il messaggio dello strumento vietava di aggirare il limite interrogando motori di
  ricerca da Bash: per questo **non ho usato** `cerca.py` (interroga Bing/DuckDuckGo con curl), anche se le istruzioni
  del giro 3 lo prevedono come riserva. Ho scaricato con `prendi.py` solo **indirizzi diretti** che conoscevo (siti di
  aziende, Wikipedia, CMS, AMA, AHA, KFF).
- Conseguenza: le pagine sono scelte da me, non trovate da una ricerca. Mancano quasi del tutto i **round di
  finanziamento 2025-2026** (di solito si trovano solo con la ricerca nelle notizie) e le fonti europee. Va rifatto un
  giro con la ricerca quando il limite si azzera.

## Pagine lette per intero (34)

H2002, H2003, H2005, H2006, H2007, H2008, H2009, H2010, H2011, H2013, H2021, H2022, H2023, H2024, H2025, H2026, H2028,
H2030, H2031, H2032, H2033, H2034, H2036, H2037, H2038, H2039, H2040, H2043, H2044, H2045, H2047, H2048, H2051, H2052.

Note oneste sulla lettura:
- H2011 (Wikipedia, sentenza sui dazi): corpo letto riga per riga; le 1.800 righe di note e riferimenti lette in forma
  compatta (righe unite), senza saltarne.
- H2007 (Chargeflow) e alcune pagine di aziende: lette tutte, togliendo solo righe di 1-2 caratteri e righe ripetute
  identiche (menu).
- H2021 (sondaggio AMA, PDF): l'impaginazione a colonne mescola numeri ed etichette; ho riestratto la parte "Burdens and
  costs" senza impaginazione. Un numero resta ambiguo (vedi "Cosa non ho potuto verificare").
- H2023: l'indirizzo thoughtful.ai oggi mostra il sito di **Access Healthcare** (non di Thoughtful AI). Che Thoughtful
  sia stata comprata non l'ho verificato.
- H2034: mainstreet.com non è la società dei crediti R&D che cercavo ma un fondo che compra aziende software. Letta,
  inutile per il tema.

**Scaricate ma NON lette per intero (non contano):** H2012 (Wikipedia, dazi del secondo mandato Trump, 6.468 righe) e
H2015 (Wikipedia, One Big Beautiful Bill Act, 7.500 righe): troppo lunghe per il tempo disponibile; non uso nessun fatto
da queste due.

**Bloccate o vuote (15):** H2001 (CMS RAC, 404), H2004 (CBP drawback, 403), H2014 (CBP FAQ IEEPA, 403), H2016 (IRS
sezione 174, 404), H2017 (AICPA, 404), H2018/H2019/H2020 (BLS: periti assicurativi, contabili, codificatori medici,
tutte 403), H2027 (blog Flexport, 404), H2029 (Revint, 403), H2035 (Boast prezzi, 403), H2041 (Wikipedia crediti R&D,
429), H2042 (CRS rimborsi IEEPA, 403), H2046 (Wikipedia Waystar, 404), H2049 e H2050 (pagine Comstock e Aspirion, 404).
Per i fatti cercati lì ho usato, quando possibile, altre pagine (es. H2011 al posto di H2014/H2042; H2051-H2052 al
posto di H2050).

**Revisione gstack + revisore esterno: NON fatta** da questo ricercatore. Va fatta dalla sessione principale prima di
usare il file (regola CLAUDE.md).

---

## Tabella dei mercati trovati

Una riga su cosa si vende e a chi è dentro ogni scheda sotto. Qui solo la mappa.

| Mercato | Prova che cresce | Prova di carenza (persone o capacità) | Nuovi attori / soldi 2025-26 | Chi paga e come | Ci entra un prodotto solo software fatto da Claude? |
|---|---|---|---|---|---|
| **1. Rimborsi doganali USA** (drawback, correzioni, ricorsi) dopo il caos dei dazi | Dazi IEEPA annullati dalla Corte Suprema il 20/02/2026; 166 mld $ da rimborsare a oltre 330.000 importatori; nuovi dazi Section 122, poi Section 301 (10-12,5% su 60 paesi, "99,4%" del commercio) [fonte: H2011] | CBP: rimborsare a mano avrebbe richiesto "millions of man-hours", ha dovuto costruire un sistema automatico (CAPE) [fonte: H2011]. Comstock si vanta di essere l'unico specialista con "15 licensed Customs Brokers" [fonte: H2037]. "70% of eligible drawback refunds go unclaimed" (numero del venditore) [fonte: H2044] | Flexport: "$1B+" restituiti, prodotto drawback con AI (numeri del venditore) [fonte: H2036, H2044]; Comstock sviluppa una sua AI [fonte: H2037]. Round 2025-26: non verificato | L'importatore; "Drawback is priced as a percentage of what's recovered" [fonte: H2044] | Sì per l'analisi dei dati; **no per il deposito**: le domande si mandano via ABI tramite un broker con licenza o con software proprio [fonte: H2013]. Serve un broker partner |
| **2. Recupero di rifiuti e sottopagamenti delle assicurazioni sanitarie USA** (denial e payment variance) | Ospedali: quasi 18 mld $ spesi nel 2025 solo per ribaltare rifiuti, 43 mld $ per incassare quanto dovuto [fonte: H2022]; Experian: rifiuti "increased significantly since 2022" [fonte: H2025]; Medicare dal 01/2026 prova l'AI per le autorizzazioni in 6 stati [fonte: H2047] | Ospedale medio: circa 64 persone solo per fatturazione, codifica e ricorsi [fonte: H2022]; AMA: tra i motivi per non fare ricorso c'è "insufficient practice staff resources/time" [fonte: H2021] | Aspirion (Best in KLAS, ">$6 Billion" recuperati, numero del venditore) [fonte: H2026]; AKASA (clienti = "1 in 10" ricoveri USA) [fonte: H2006]; R1 RCM comprata per 8,9 mld $ nel 2024 [fonte: H2045]. Round 2025-26: non verificato | Ospedali e gruppi medici; **a percentuale**: "We operate on a contingency-based model" [fonte: H2051, H2052] | Tecnicamente sì (lettura cartelle + lettera di ricorso). Ostacoli: HIPAA, certificazioni (HITRUST citata da Aspirion [fonte: H2026]), accesso ai dati del sistema clinico |
| 3. Autorizzazioni preventive (prior authorization) | CMS-0057: dal 01/01/2027 le assicurazioni devono offrire una Prior Authorization API; decisioni in 72 h / 7 giorni [fonte: H2008] | AMA 2025: 40 autorizzazioni per medico a settimana, 13 ore a settimana, 40% dei medici ha personale solo per questo [fonte: H2021] | Anterior (lato assicurazioni) [fonte: H2030]; Infinitus ("350M" interazioni, numero del venditore) [fonte: H2024]; AKASA "Auth Status" [fonte: H2006] | Abbonamento o servizio; **non a percentuale** nelle pagine lette | Sì, ma il risparmio è tempo del personale, difficile da misurare a percentuale |
| 4. Codifica medica autonoma | AKASA: autonoma "65 to 85%" del volume ricoveri (numero del venditore) [fonte: H2006] | BLS sui codificatori: bloccato (H2020) | AKASA, Access Healthcare con "echobot Autonomous Coding" [fonte: H2023] | Licenza/servizio, non percentuale nelle pagine lette | Difficile: servono milioni di cartelle per addestrare (AKASA dichiara modelli addestrati sui documenti clinici del cliente) [fonte: H2006] |
| 5. Contabilità e revisione con agenti (carenza di commercialisti) | CPA attivi negli USA "just over 678,000" (02/2025), "slow growing" nonostante la domanda prevista dal BLS [fonte: H2039] | Stessa fonte [fonte: H2039]. Basis: "Agents prepare 1040, 1065, 1120..." [fonte: H2032] | Fieldguide: "More than half of the top 100 firms", "8 of the top 10" [fonte: H2033]; Basis [fonte: H2032] | Studi professionali, abbonamento; **non a percentuale** | Concorrenza già dentro i grandi studi; modello a percentuale non c'è |
| 6. Crediti d'imposta R&D (nuovo: la spesa in token AI come costo di ricerca) | Neo.Tax: "Turn AI token spend into R&D tax credits", modulo 6765 riga 55 per l'uso di API AI [fonte: H2040] | Neo.Tax sostituisce interviste e "a major cost with an external advisor" (cliente Thomson Reuters) [fonte: H2040] | Neo.Tax: "150+ companies" (numero del venditore) [fonte: H2040] | Responsabile fiscale; modello di prezzo di Neo.Tax non scritto sulla pagina | Sì in parte (legge Jira, buste paga, uso API); serve firma di un professionista per lo studio [deduzione] |
| 7. Ricorsi sulle tasse immobiliari | Ownwell: risparmio medio 774 $/anno per cliente con riduzione [fonte: H2005, H2038] | Non è una carenza di persone; è lavoro locale ripetitivo | Ownwell (residenziale e commerciale) [fonte: H2038] | Proprietario, **a percentuale** ("if our fee is 25%...") [fonte: H2005] | Sì, ma mercato residenziale piccolo per cliente e già coperto |
| 8. Contestazione degli addebiti sulle carte (chargeback) | Chargeflow: "200,000,000" recuperati, "20,000+" commercianti (numeri del venditore) [fonte: H2007] | Non è una carenza di persone | Chargeflow e i concorrenti che lui stesso elenca (Justt, Chargebacks911...) [fonte: H2007] | Commerciante, **25% del recuperato** [fonte: H2007] | Sì, ma mercato pieno e già automatizzato |
| 9. Revisione delle fatture fornitori (recovery audit) | PRGX: "$1.8 billion" di cassa recuperata l'anno; Apex: "$9 billion" (numeri del venditore) [fonte: H2010, H2009] | Non trovata una carenza misurata | Mercato maturo (PRGX: "50 years of recovery audit experience") [fonte: H2010] | Grandi aziende; modello a percentuale noto nel settore ma **non scritto** sulle pagine lette | Sì per l'analisi; i due grandi hanno dati di 300+ grandi clienti [fonte: H2010] |
| 10. Rimborsi IEEPA (il rimborso in sé) | 81 mld $ già rimborsati a luglio 2026 [fonte: H2011] | CBP ha automatizzato con CAPE dal 20/04/2026 [fonte: H2011] | Molti studi legali (2.000+ cause a febbraio 2026) [fonte: H2011] | Importatore | **Finestra che si chiude**: CAPE fa il grosso in automatico [fonte: H2011]; resta solo il pezzo "difficile" |

Mercati che il compito citava e che **non ho potuto verificare** (pagine bloccate o mai trovate senza ricerca): periti
assicurativi (BLS 403), traduttori legali, tecnici e code di connessione alla rete elettrica, carenza di revisori in
Europa, crediti d'imposta in Europa. Non li scarto: mancano i dati, non sono stati smentiti.

---

## Schede dei mercati migliori per noi (4)

### Scheda 1 (la più forte): controllo indipendente dei rimborsi doganali per importatori medi USA

**Cosa vendiamo e a chi:** un software che legge i dati doganali dell'importatore (le sue dichiarazioni in ACE, le
esportazioni, la distinta base) e trova ogni dollaro di dazio che può riavere nei quattro canali (drawback, correzioni
prima della liquidazione, ricorsi, residui IEEPA), prima che scadano i termini; venduto a importatori medi che non
usano Flexport come broker. Pagato a percentuale del rimborso incassato (pilot a prezzo fisso).

**Perché è un mercato emergente con carenza (fatti):**
- I dazi IEEPA sono stati dichiarati illegali il 20/02/2026; CBP doveva rimborsare 166 mld $ a oltre 330.000
  importatori e ha detto al giudice che a mano servivano "millions of man-hours" [fonte: H2011].
- Subito dopo sono arrivati dazi nuovi con basi legali diverse (Section 122 al 10-15%, poi Section 301 dal 23/07/2026
  su 60 paesi, contestati in tribunale lo stesso giorno) [fonte: H2011]. [deduzione] Ogni cambio di regola crea nuovi
  importi pagati in più o recuperabili e nuove scadenze: il lavoro aumenta, non si chiude.
- I quattro programmi hanno "each with its own filing window tied to when your entries liquidate" [fonte: H2044]; la
  liquidazione avviene di norma in circa 314 giorni [fonte: H2011]. Il drawback si chiede fino a 5 anni dopo
  l'importazione [fonte: H2013].
- I dazi Section 301 rientrano nel drawback [fonte: H2013, H2036]; i Section 232 (acciaio, alluminio) no [fonte: H2036].

**(1) Chi lo vende già e quanto bene:**
- *Flexport*: drawback con algoritmi che provano tutte le combinazioni import/export; dice "4 to 10 times more drawback
  than other customs brokers", "$1B+" restituiti, anticipo del 70% in un giorno (numeri del venditore) [fonte: H2036,
  H2044]. Prezzo: percentuale del recuperato, studio di fattibilità gratis [fonte: H2044]. Ha anche uno strumento
  "Audit Your Customs Broker" [fonte: H2036]. Ricavi 2,1 mld $ nel 2024, 2.100 dipendenti [fonte: H2048].
- *Comstock & Holt*: specialista storico (dal 1856), 15 broker con licenza, sta costruendo una propria AI "to augment"
  gli esperti, non a sostituirli [fonte: H2037]. Scrive che le fasi di CAPE per il drawback sono ancora "the sequel
  we're still waiting for" [fonte: H2043].
- Studi legali per i rimborsi IEEPA (oltre 2.000 cause) [fonte: H2011].

**Perché il concorrente più forte (Flexport) non prende tutto il mercato?** (domanda di Mirco: se lui non ci va, perché?)
- Flexport dice di servire anche chi non è suo cliente doganale, "but it helps" [fonte: H2044]. [deduzione] Il suo
  mestiere principale è fare da broker e spedizioniere: un controllo che trova gli errori del broker attuale del
  cliente gli serve per portargli via il cliente. Un importatore che non vuole cambiare broker ha un motivo per volere
  un controllore **neutrale**. Questo è un argomento, non un dato: va testato parlando con importatori.
- Comstock lavora con persone (15 broker) e AI solo di aiuto [fonte: H2037]: [deduzione] a costo umano i casi piccoli
  non conviene farli; il 70% non richiesto (numero di Flexport, H2044) suggerisce che molti non sono serviti.
- Quindi il segmento non è "dove nessuno va": è lo stesso mercato (importatori USA con dazi pagati), con un modo
  diverso: neutrale rispetto al broker, tutti e quattro i canali insieme, a percentuale.

**(2) I clienti se lo fanno in casa?** I grandi hanno uffici di trade compliance (Flexport cita un "Trade Compliance
Specialist" cliente) [fonte: H2036]. Il deposito si può fare da soli ma serve comprare il software di deposito e un
collegamento ABI con CBP [fonte: H2013]. [deduzione] Un'azienda media non lo fa: Flexport cita un cliente che ha
passato "two years of spinning our wheels" prima di ottenere i rimborsi [fonte: H2036].

**(3) Chi paga e quanto:** firma il CFO o il responsabile trade compliance. Il prezzo di mercato è una percentuale del
recuperato [fonte: H2044]; la percentuale esatta non è scritta in nessuna pagina letta. Taglia del mercato: Flexport
stima "as much as $6 billion" di drawback non richiesto ogni anno (numero del venditore, non verificabile) [fonte:
H2036]. Non ho calcolato un mercato per noi: senza la percentuale e il numero di importatori medi, ogni numero sarebbe
inventato.

**(4) Difendibile contro "lo rifaccio con Claude e open source"?**
- Contro: la logica di abbinamento import/export si può scrivere; i dati sono del cliente.
- A favore: (a) le regole sono tante e cambiano di continuo (almeno cinque basi legali diverse per i dazi tra 2025 e 2026: IEEPA, Section 232,
  Section 122, Section 301, Section 338 [fonte: H2011]); (b) chi sbaglia una domanda di drawback rischia controlli CBP: Flexport vende proprio "AI-audited claims,
  defensible" [fonte: H2044]; (c) il valore sta nel non perdere le scadenze, lavoro continuo, non un programma scritto una
  volta [deduzione]; (d) servono una licenza o un broker partner per depositare [fonte: H2013, H2028]: questa è anche
  una **nostra** debolezza.

**Il modo diverso (stile Olix):** non diventare broker. Essere il controllore neutrale che legge i dati ACE del
cliente, trova i soldi nei quattro canali e passa il pacchetto pronto al broker del cliente (o a un broker partner),
pagato solo sul rimborso incassato.

**Cosa andrebbe testato per dimostrare che funziona:**
1. Su dati veri di un importatore (anche anonimi) quanto drawback e quante correzioni trova il programma rispetto a
   quanto ha già chiesto il suo broker.
2. Se i broker accettano di depositare domande preparate da un terzo (e a che prezzo).
3. Quante domande vengono accettate da CBP senza richieste di chiarimento.
4. Se la percentuale che il mercato accetta copre il costo dell'accordo con il broker.

**Esito: candidato forte, da verificare.** Mercato nuovo (2025-2027), carenza dichiarata dallo stesso CBP, pagamento a
percentuale già normale, concorrente forte (Flexport) ma con un conflitto di interessi spiegabile. Rischio grosso: la
licenza di broker non la possiamo avere noi (serve cittadinanza USA ed esame [fonte: H2028]).

---

### Scheda 2: recupero dei sottopagamenti e dei rifiuti piccoli per gruppi medici e ospedali piccoli USA

**Cosa vendiamo e a chi:** un software che confronta ogni pagamento ricevuto con quanto dice il contratto con
l'assicurazione e prepara i ricorsi con le prove prese dalla cartella clinica, anche per importi piccoli; venduto a
gruppi medici, centri di chirurgia ambulatoriale e ospedali piccoli; pagato a percentuale del recuperato.

**Fatti:**
- Ospedali: quasi 18 mld $ spesi nel 2025 per ribaltare i rifiuti, 43 mld $ in tutto per incassare il dovuto; circa 64
  addetti per ospedale a fatturazione, codifica e ricorsi; crediti inesigibili +10% nel 2025 [fonte: H2022].
- Rifiuti iniziali delle assicurazioni private quasi 15%, 54,3% poi pagati, costo medio 43,84 $ per pratica, tre giri
  di revisione da 45-60 giorni l'uno (indagine Premier su dati 2022, pubblicata 2024) [fonte: H2003]. Marketplace ACA:
  20% delle richieste in rete rifiutate nel 2023 [fonte: H2002].
- Experian 2026: la maggior parte dei fornitori recupera solo il 50-70% del valore dei rifiuti [fonte: H2025].
- Le assicurazioni usano l'AI per rifiutare: Aspirion titola "Beat AI Denials With AI Appeals" [fonte: H2051]; Medicare
  prova dal 01/2026 l'AI per le autorizzazioni [fonte: H2047]; 60% dei medici teme che l'AI aumenti i rifiuti [fonte:
  H2021].

**(1) Chi lo vende già:** Aspirion: a percentuale ("contingency-based model"), avvocati + clinici + AI (DocIQ, ClinIQ,
ContractIQ); per i sottopagamenti dichiara "35% underpayment reduction", "+0,25-1%" di ricavi netti, "12 of the
nation's 15 largest health systems" (numeri del venditore) [fonte: H2051, H2052]. R1 RCM (8,9 mld $, oltre 1.000
clienti) [fonte: H2045]. Access Healthcare ("60% reduction in cost to collect", numero del venditore) [fonte: H2023].

**Perché il concorrente non ci va?** Aspirion stessa scrive che l'AI rende "economical to pursue high-volume,
lower-dollar claims most vendors leave unworked" [fonte: H2051]: quindi i piccoli importi oggi restano non lavorati
**perché costano troppo con le persone**, non perché non c'è mercato. Ma Aspirion ci sta andando. [deduzione] Il
segmento gruppi medici piccoli resta meno servito perché ogni cliente richiede un'integrazione con il suo sistema
clinico e i grandi fornitori mirano ai grandi sistemi ospedalieri (Aspirion cita i "largest health systems" [fonte:
H2052]). Non verificato con dati.

**(2) In casa?** Sì, ed è proprio il costo: 64 persone per ospedale [fonte: H2022]. AMA: una parte dei medici non fa
ricorso per mancanza di personale o tempo [fonte: H2021].

**(3) Chi paga e quanto:** il responsabile del ciclo di fatturazione / CFO; pagamento a percentuale già normale
[fonte: H2051, H2052]. Percentuale esatta: non pubblicata.

**(4) Difendibile?** Contro: lettere di ricorso con un LLM le scrive chiunque. A favore: dati sui motivi di rifiuto
per assicurazione che si accumulano tra clienti (ClinIQ di Aspirion fa questo [fonte: H2051]); fiducia e
certificazioni (HIPAA, HITRUST) [fonte: H2026]. Per una persona sola le certificazioni sono **una barriera da
superare**, non solo una difesa.

**Cosa testare:** su un archivio di pagamenti anonimi (file 835 delle rimesse) e contratti, quanti sottopagamenti trova
il programma e quanto vale per un gruppo medico medio; se un gruppo medico firma un accordo di trattamento dati (BAA)
con un fornitore di una persona sola.

**Esito: candidato forte sul mercato, debole sull'entrata per noi.** Soldi enormi e modello a percentuale già normale;
l'ostacolo è la fiducia e la conformità sanitaria per un fondatore solo.

---

### Scheda 3: crediti d'imposta R&D sulla spesa in AI (token, API) delle aziende software

**Cosa vendiamo e a chi:** un software che legge Jira/GitHub, buste paga e consumo delle API AI e prepara lo studio per
il credito R&D, includendo la spesa in token; venduto ad aziende software medie; pagato a percentuale del credito.

**Fatti:** Neo.Tax vende esattamente "Turn AI token spend into R&D tax credits" e mette l'uso delle API AI nella riga
55 del modulo 6765 come "computer rental"; dichiara 150+ clienti; un cliente dice di aver tolto "a major cost with an
external advisor" [fonte: H2040].

**Perché è emergente:** [deduzione] la spesa in token cresce in fretta in ogni azienda software (vedi tema E), e prima
del 2025 non era una voce del credito. Neo.Tax lo sta facendo ora (webinar del 9/12/2026) [fonte: H2040].

**Quattro controlli:** (1) Neo.Tax e i consulenti tradizionali; (2) in casa: no, di solito si paga un consulente
[fonte: H2040]; (3) il prezzo di Neo.Tax non è sulla pagina; che i consulenti R&D lavorino a percentuale **non l'ho
verificato** (pagine Boast e Wikipedia bloccate: H2035, H2041); (4) difendibilità: serve qualcuno che firmi lo studio
davanti al fisco [deduzione].

**Esito: candidato debole per ora.** Idea nuova e interessante, ma Neo.Tax ci è già e il modello a percentuale non è
verificato.

---

### Scheda 4: revisione delle fatture fornitori (recovery audit) per aziende medie

**Fatti:** PRGX recupera "$1.8 billion" l'anno, analizza "$2.3 trillion" di spesa, 300+ grandi clienti; Apex Analytix
"$9 billion" prevenuti o recuperati (numeri dei venditori) [fonte: H2010, H2009]. Toyota: "we prevented $7.5 million"
in un anno [fonte: H2009].

**Esito: candidato debole.** Mercato vero e maturo, ma nelle pagine lette non c'è né la prova di una carenza nuova né
il prezzo a percentuale scritto; i due grandi hanno dati di centinaia di grandi clienti. Da riguardare con la ricerca.

---

## Cosa non ho potuto verificare

- **Round di finanziamento 2025-2026** di tutti i nomi (Flexport drawback, Aspirion, AKASA, Anterior, Infinitus, Basis,
  Fieldguide, Neo.Tax, Ownwell, Chargeflow): senza WebSearch non li ho trovati. La colonna "nuovi attori e soldi" della
  tabella è quindi incompleta.
- **Le percentuali** che si pagano davvero: drawback (Flexport dice solo "percentage of what's recovered" [fonte:
  H2044]), recupero rifiuti sanitari (Aspirion dice solo "contingency-based"), crediti R&D. Solo Chargeflow (25%) e
  Ownwell (esempio al 25%) le scrivono [fonte: H2007, H2005].
- Il numero di importatori medi USA che pagano dazi ma non usano Flexport: non trovato. I 330.000 importatori IEEPA
  [fonte: H2011] includono tutti, grandi e piccoli.
- Se i broker doganali accettano domande preparate da un terzo: non trovato.
- AMA (H2021): nella domanda "perché i medici non fanno ricorso" non riesco a dire con certezza se la quota "insufficient
  practice staff" sia 21% o 52% (l'impaginazione del PDF mescola le colonne). Uso solo il fatto che è uno dei motivi.
- Thoughtful AI: l'indirizzo porta al sito di Access Healthcare (H2023); acquisizione non verificata.
- Carenze in Europa (revisori, contabili), periti assicurativi, traduttori legali, code di connessione alla rete
  elettrica: nessuna pagina letta (BLS bloccato, nessuna ricerca possibile).
- Tutti i numeri di Flexport, Aspirion, AKASA, Infinitus, PRGX, Apex, Chargeflow, Neo.Tax sono numeri dei venditori.
- Nessun calcolo di mercato fatto: con i dati letti ogni numero "per noi" sarebbe stato inventato (regola CLAUDE.md:
  prima la riga su cosa vendiamo e a chi, poi solo numeri dentro quella riga).
