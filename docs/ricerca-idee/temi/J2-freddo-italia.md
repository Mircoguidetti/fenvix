# J2: freddo industriale in Italia (candidato C): regge o cade?

Ricercatore J2, 13/12/2026 sera. Metodo: `istruzioni-giro4.md` + `istruzioni-ricercatori.md`. Le pagine sono
scaricate intere con `prendi.py` e lette con `sed`/`awk`; menu, cookie e "articoli correlati" sono saltati. Ruolo:
prima avvocato del diavolo, poi difensore. Schede di partenza: `temi/C-energia.md` (Scheda 4) e
`temi/H4-europa-italia.md`, rilette tutte con le loro fonti.

**Cosa vendiamo e a chi (una riga):** software che si collega al supervisore del freddo già installato nei magazzini
frigoriferi industriali italiani. Abbassa la bolletta elettrica spostando il freddo nelle ore economiche, tagliando i
picchi ed eliminando gli sprechi, senza uscire dai limiti di temperatura. Lo comprano i gestori dei magazzini (logistica
del freddo conto terzi e aziende alimentari con magazzino proprio). Prezzo: pilot fisso, poi una percentuale del
risparmio verificato.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:**
  - Prezzi orari del mercato del giorno prima, zona Nord, 2025 e 2026. Sono scaricati da energy-charts (CC BY 4.0) in
    `calcoli/J2_dati/`.
  - Fasce F1/F2/F3 e loro calendario.
  - Struttura delle offerte a fasce e di quelle orarie [J2003, J2004, J2008, J2009, J2011].
  - Tariffa di potenza in media tensione [J2020].
  - Consumi tipici dei magazzini frigoriferi (ICE-E) [J2018, J2019].
  - Capacità italiana secondo GCCA [J2016].
  - Protocolli del supervisore Carel boss [J2021, J2058].
  - Prodotti dei concorrenti, come li descrivono le loro pagine [J2001, J2034, J2043, J2044, J2046, J2059].
  - Responsabilità del depositante (art. 1787 c.c.) [J2031].
- **Calcolo:** `calcoli/J2_valore_freddo.py`, uscita in `calcoli/J2_valore_freddo.out`.
  - Due modi indipendenti: A (accoppiare le ore care con quelle economiche) e B (programmazione dinamica in ordine di
    tempo).
  - Mercato contato in due modi: energia totale × risparmio per kWh, e numero di siti × valore per sito.
- **NON verificato:**
  - Quante aziende in media tensione pagano a prezzo orario e quante a fasce o a prezzo fisso. ARERA non lo pubblica
    nei rapporti che ho letto [J2010, J2051 in parte, J2063 in parte]: ho cercato "quota clienti industriali prezzo
    orario PUN".
  - Il numero di magazzini frigoriferi in Italia: ISTAT e ATECO danno la categoria ma non il conteggio [J2048].
  - I risparmi del 20-38% dichiarati dai concorrenti: sono dichiarazioni dei venditori.
  - Le pagine di Emerson/Dixell (XWEB) ed Eliwell: J2052 è bloccata.
  - Il premio dell'assicurazione per responsabilità professionale tecnologica (E&O).
  - La taglia minima per entrare in UVAM o nella modulazione Terna di oggi.
- **Revisione:** questo lavoro **NON** è passato dalla skill gstack `review` né dal revisore esterno. Da sotto-agente
  non ho lo strumento per lanciarli. Non è finito finché la sessione principale non lo fa.

**Ricerche usate:** 33 su 40.

**Lette per intero (40):** J2001, J2002, J2003, J2004, J2008, J2009, J2010, J2011, J2012, J2014, J2016, J2018, J2019,
J2020, J2021, J2022, J2023, J2024, J2026, J2027, J2028, J2031, J2032, J2034, J2036, J2039, J2040, J2042, J2043, J2044,
J2046, J2047, J2048, J2049, J2050, J2053, J2056, J2057, J2058, J2059.
Rilette dai giri prima: C013, C014, C015, C021, C022, C031, C032, C033, C054, C055, C056, C058, C059, più la scheda
H4.

**Lette in parte (4):**
- J2035 (pv-magazine Encentive: solo la parte fuori dal paywall);
- J2051 (ARERA monitoraggio retail 2025: sommario, cap. 3.A.4 e 3.A.5 sulle quote MT, scelte di prezzo fisso o
  variabile, sospensioni);
- J2054 (articolo UniBS: testo in gran parte illeggibile per codifica dei caratteri);
- J2063 (memoria ARERA 360/2026: prime pagine e ricerca di "orari/fasce", senza risultati utili).

**Scaricate e non lette:** J2006 (LIUC, magazzini verdi), J2015 (newsletter GME di gennaio 2026), J2041 (GCCA Cold
Facts 2026: solo scorsa, non usata).

**Bloccate o vuote (16):** J2005 (404), J2007 (rimanda a Wood Mackenzie), J2013 (403), J2017, J2025 (403), J2029,
J2030, J2033, J2037 (403), J2038 (403), J2045 (vuota), J2052, J2055, J2060 (403), J2061 (403), J2062 (403).

---

## 0. I numeri di base

**Quanti magazzini e quanto consumano.**
- GCCA conta in Italia 6,15 milioni di m³ di magazzini frigoriferi, contro 3,8 nel 2016. Sono 0,144 m³ per abitante
  urbano e risultano tutti conto terzi. La Germania ne ha 14,18, la Spagna 23 [J2016].
- In Europa i m³ sono 60-70 milioni (stima ICE-E) [J2016, J2018].
- Il numero di siti non esiste in nessuna fonte trovata. ATECO ha la categoria "magazzinaggio e deposito refrigerato"
  ma non dà conteggi [J2048].
- Il dato GCCA conta solo i magazzini conto terzi; quelli delle aziende alimentari (magazzini propri) non ci sono
  [deduzione da J2016]. Per questo uso anche un'ipotesi × 3, dichiarata come ipotesi.
- Consumi (ICE-E, 329 magazzini rilevati):
  - consumo specifico da 4 a 250 kWh/m³/anno per i refrigerati e da 6 a 240 per i surgelati [J2018];
  - medie: refrigerati 55,8, surgelati 69,4, misti 65,1 [J2019];
  - la refrigerazione è il 60-70% dell'elettricità del sito [J2018].
- Il valore della catena del freddo italiana è circa 7,2 miliardi di € [J2047] (7,5-8 secondo C058).
- "L'energia arriva a pesare fino al 40% dei costi operativi" (Assologistica, 13/05/2026) [J2047].

**Prezzo orario o fasce.**
- Le offerte a fasce esistono e sono comuni in bassa tensione. Il prezzo è la media mensile del PUN per fascia F1/F2/F3
  più uno spread (Enel Flex [J2003, J2011], Axpo Allegato B [J2008]).
- Esistono anche offerte orarie:
  - Sorgenia "Borsa più", indicizzata al "PUN INDEX GME Orario" [J2009];
  - Axpo: "le tariffe dinamiche orarie ... sono diventate quartorarie" [J2004].
- La scheda Axpo J2008 si contraddice: l'Allegato B parla di media mensile per fascia, la scheda sintetica di PUN orario
  o quartorario.
- Per la media tensione ARERA scrive che la scelta dei clienti si basa "sull'offerta del minore prezzo" [J2010,
  J2051]. Non pubblica la quota di contratti orari.
- **Il prezzo all'ingrosso** è orario, e quartorario dal 2025 [J2051 riga 3091]. Il PUN unico sta per essere superato
  dai prezzi zonali [J2049].

## 1. Avvocato del diavolo: le prove che lo fanno cadere

**D1. Lo spostamento puro vale poco in Italia.** Dati del calcolo `J2_valore_freddo.out`:
- Magazzino tipo: surgelati da 50.000 m³, 2,60 GWh/anno (regressione ICE-E [J2018]).
- Compressori pari al 65% del consumo: 193 kW medi. Spostabile il 30%: 58 kW.

| | 2025 | 2026 (346 giorni) |
|---|---|---|
| prezzo medio Nord | 115,9 €/MWh | 167,2 €/MWh |
| scarto medio 5 ore care - 5 economiche | 53,0 | 74,9 |
| spesa materia energia del sito | 300.869 € | 411.513 € |
| risparmio, contratto **orario**, 5 h, perdita 5% (A / B) | 5.121 / 5.928 € | 6.843 / 7.794 € |
| in % della materia energia | 2,0% | 1,9% |
| risparmio, contratto **a fasce** (stesso caso) | 1.355 € | 1.701 € |
| caso spinto (tutti i compressori fermi 5 h) orario / fasce | 19.759 / 4.517 € | 25.981 / 5.668 € |

- A e B sono due modi indipendenti.
  - A: un ciclo al giorno; accoppia le H ore più care con le H più economiche e ignora l'ordine delle ore.
  - B: programmazione dinamica ora per ora con un "serbatoio di freddo", come il prodotto vero.
- I due modi danno numeri vicini: con scarti fino al 35% secondo H (A più basso per H corti perché fa un solo ciclo al giorno) (vedi `.out`).
- **Con un contratto a fasce il valore crolla** a circa un quarto di quello orario (1,4-1,7 mila €/anno). Il motivo:
  la differenza F1-F3 è solo 14-19 €/MWh nelle medie mensili [`.out`].
- Rischio in più: se il preraffreddamento alza il picco mensile di 58 kW, la quota potenza MTA3 costa 1.639 €/anno in
  più [J2020]. Da sola mangia quasi tutto il valore di un contratto a fasce.

**D2. Il mercato italiano del solo spostamento è piccolo.**
- Con 6,15 milioni di m³: 0,43 TWh e 71 M€ di materia energia. Il risparmio da spostamento vale 1,4 M€/anno; la nostra
  quota al 30% è 0,4 M€.
- Con l'ipotesi × 3: 1,28 TWh, 214 M€, risparmio 4,1 M€, nostra quota 1,2 M€.
- Secondo modo (numero di siti × 8.222 € per sito): 1,0 M€ e 3,0 M€.
- La differenza tra i due modi viene dal consumo specifico: il sito tipo ha 51,9 kWh/m³, la media ICE-E 69,4 [`.out`].
- **Su questo la regola di Mirco è chiara: dove non ci sono soldi l'idea cade. Per lo spostamento puro in Italia i
  soldi non ci sono.**

**D3. Un concorrente che ha fatto proprio questo ha cambiato strada.** Flexality (Germania, 15 persone, -20% sui
magazzini frigoriferi) scrive nelle sue slide del 06/2026:
- "die Idee funktioniert. Aber sie entfaltet ihre größte Wirkung erst im Zusammenspiel mit weiteren Flexibilitäten"
  ("l'idea funziona, ma dà il massimo solo insieme ad altre flessibilità");
- è passata a orchestrare tutto il sito: batterie, cogenerazione, fotovoltaico, colonnine [J2034].
- Il suo sito ora chiede almeno 2 GWh e almeno 2 impianti comandabili [J2046].

**D4. I grandi lo fanno in casa.**
- Lineage, il più grande operatore al mondo, ha costruito il suo sistema in casa, con brevetti: circa 80 siti, 33 GWh
  e 4 M$ risparmiati [C014].

**D5. I produttori di controllori sono già dentro.**
- Danfoss:
  - Alsense supporta controllori di altre marche [C056] e ha la funzione "domanda e risposta" [C056];
  - è integrato con Enersponse per la risposta automatica alla domanda nei supermercati USA [J2023];
  - vende "energy arbitrage / precooling" dei congelatori [J2024].
- Carel:
  - ha "Site Performance Optimisation" per i negozi, ma servono controllori Carel [C055];
  - boss si sincronizza con RED optimise [J2021].
- Oggi entrambi puntano ai negozi (retail), non ai magazzini industriali italiani: non ho trovato prove del contrario.
  Hanno però già il canale e il software.

**D6. Responsabilità pesante.**
- L'art. 1787 c.c. dice che il magazzino generale risponde della conservazione delle merci. Non si libera provando di
  essere stato diligente, ma solo con il caso fortuito, la natura delle merci o i difetti dell'imballaggio. Le clausole
  di esonero possono essere inefficaci [J2031].
- Se la merce si rovina per colpa del nostro software, il magazzino si rivale su di noi [deduzione].
- Le richieste di danni per errori di progetto che hanno rovinato merce esistono, con polizze E&O: un esempio è un
  generatore di riserva progettato male [J2032].

**D7. Più concorrenti del previsto, tutti con soldi.**
- Axiom Cloud: 7,4 M$ di Serie A. Clienti Grocery Outlet, Sprouts, HelloFresh, Whole Foods [J2001], poi SpartanNash,
  Wakefern, Winn-Dixie, Lineage [J2044].
- CrossnoKaye: piattaforma ATLAS con hardware di controllo proprio. Cerca operatori con 10 o più siti; cita Americold;
  dichiara -21% su 12 siti [J2043].
- Flexality: socio Contigo Energie [J2036], round dell'autunno 2024 [J2042].
- Encentive (flexOn): 2,7 M€ nell'ultimo round, 15 persone. Clienti Wernsing e Ornua, che "usano i magazzini
  frigoriferi come accumulo dinamico"; dichiara circa -20% [J2059]. Altro cliente: Peter Bade [J2035].
- SnoFox: 5,7 M$ in tutto, 10 siti [J2002].
- Gyre: 1,3 M$, ma con accumulo termico hardware [C033].

## 2. Difensore: le prove che lo tengono in piedi

**P1. In Italia non c'è nessuno, e si vede perché.**
- CrossnoKaye e Axiom lavorano solo negli USA. Le loro pagine parlano di demand charge USA e del normativa USA sui
  refrigeranti (AIM Act) [J2043, J2044].
- Flexality lavora solo in Germania e cita il contributo tedesco BAFA EEW [J2046].
- Encentive è tedesca [J2059].
- Il perché, con le prove:
  1. sono società piccole (15 persone) che crescono nel paese d'origine [J2034, J2059];
  2. i loro numeri migliori vengono da voci che in Italia pesano poco o in modo diverso (demand charge USA [J2043]);
  3. il mercato italiano del solo spostamento è piccolo (D2).
- Il punto 3 vale contro di noi: sullo spostamento puro non vengono perché non ci sono soldi. Su efficienza + picchi
  + flessibilità il motivo è solo "non ancora", e questo non posso provarlo [deduzione].

**P2. La domanda esiste ed è dichiarata.**
- Assologistica chiede accesso agli strumenti per gli energivori e il riconoscimento di infrastruttura strategica.
  Ha nominato un delegato per la catena del freddo (Luca Quaresima, NewCold) [J2047].
- Le PMI faticano a ripagare gli investimenti e mancano tecnici del freddo [J2047].
- ICCEE: le PMI della catena del freddo "non hanno ancora esperti di energia dedicati" [J2039, J2053].

**P3. Gli sprechi sono grandi e misurati.**
- Le verifiche ICE-E (28 audit, 9 in Italia) hanno trovato risparmi fino al 72% [J2018], tra l'8 e il 72% [J2019].
- Il 54% delle misure si ripaga in meno di un anno [J2019].
- Chi fa manutenzione "è pagato per far funzionare il magazzino, non per risparmiare energia" [J2018]: l'incentivo è
  sbagliato, e il nostro prezzo a percentuale lo corregge.
- In Sud Europa contano i rapporti personali e manca una consulenza indipendente [J2018].
- In Sud Europa sono più numerosi i magazzini indipendenti: circa il 40% della capacità europea è in mano a
  indipendenti, di più al Sud [J2028].

**P4. Con efficienza, picchi e flessibilità il valore per cliente diventa reale.** Pila del valore per il sito tipo
(2026, su base annua, materia energia 434.110 €) [`.out`]:

| efficienza aggiunta | spostamento | totale/anno | nostra quota 30% |
|---|---|---|---|
| 5% | 8.222 € | 29.928 € | 8.978 € |
| 10% | 8.222 € | 51.633 € | 15.490 € |
| 20% (dichiarato da Flexality/CrossnoKaye) | 8.222 € | 95.044 € | 28.513 € |

- In più ci sono i servizi di flessibilità a Terna, come tetti lordi prima della quota dell'aggregatore:
  - modulazione dei prelievi, base d'asta 2026 di 46.000 €/MW/anno [J2049]: 2.659 €/anno con 58 kW, 8.863 € con
    193 kW;
  - asta di capacità UVAM "fino a 30.000 €/MW/anno" (dato 2019-20) [J2050]: 1.734-5.780 €/anno.
- Gli aggregatori italiani (4energia) esistono già. Servono un apparato di telecontrollo (RTU), misure ogni 4 secondi e
  modulazioni di almeno 3 ore [J2050]. Non facciamo l'aggregatore: ci appoggiamo a uno.
- Mercato con efficienza: 7,1-14,3 M€/anno di risparmi sulla base GCCA (nostra quota 2,1-4,3 M€). Con l'ipotesi × 3:
  21,4-42,8 M€ (nostra quota 6,4-12,8 M€) [`.out`].
- Il 10-20% è un'ipotesi che si appoggia a dichiarazioni dei venditori (Flexality -20% [C031], CrossnoKaye -21%
  [J2043], Encentive circa -20% [J2059]) e alle verifiche ICE-E [J2019]. Va provato nel pilot.

**P5. I sistemi installati si lasciano comandare da fuori.**
- Carel boss è client Modbus TCP/RTU. Ha moduli aggiuntivi per BACnet client/server, Modbus server, SNMP, MQTT, Azure
  e XML, e per una "logica personalizzata del cliente" [J2021].
- boss è usato nei "logistics centres" e offre connessione remota [J2058].
- Danfoss dichiara "protocolli aperti" e assistenza remota [J2024].
- Axiom si integra senza hardware nuovo con Emerson/Copeland, Danfoss e RDM e si installa in meno di un giorno
  [J2001, J2044].
- Flexality usa un gateway locale [C031, C032].
- Prova contraria: CrossnoKaye installa un suo hardware di controllo ai bordi [J2043]. Sui grandi impianti ad
  ammoniaca, spesso degli anni '80 [C013, C059], potrebbe servire.

**P6. Il nostro prezzo è già validato da un concorrente.**
- Flexality: costo di avvio una tantum, poi pagamento "a successo" sui risparmi verificati rispetto a un riferimento
  [J2046]. È esattamente il nostro modello: un cliente lo accetta.
- Axiom dice di restituire circa 3 volte l'abbonamento [C022].

**P7. Il prezzo orario sta arrivando comunque.**
- Il prezzo all'ingrosso è quartorario dal 2025 [J2051].
- Il PUN unico va verso i prezzi zonali [J2049].
- Le offerte orarie e quartorarie esistono già [J2004, J2009].
- Con prezzi negativi e più volatili, lo spostamento vale di più [J2049, J2056] [deduzione].

## 3. Risposte alle 7 domande

**1. Chi lo vende già.**

| concorrente | cosa fa (pagina letta) | soldi | clienti | prezzo | dove |
|---|---|---|---|---|---|
| CrossnoKaye | ATLAS/AURA, EnergyAI: spostamento, tariffe, risposta alla domanda, con hardware proprio [J2043] | non trovato | Americold, Certified Industrial Partners (-21% su 12 siti) | non pubblico | USA |
| Axiom Cloud | "Virtual Battery" sui controlli esistenti, installazione in meno di 1 giorno [J2001, J2044] | 7,4 M$ Serie A | Sprouts, Whole Foods, Lineage, Wakefern... | abbonamento, circa 3× di ritorno [C022] | USA |
| Flexality | flessibilità e poi tutto il sito, gateway, quartorario [J2034, J2046] | round 2024, 125 k€ DBU [J2042] | ECOCOOL, Polat | avvio + successo sui risparmi verificati | Germania |
| Encentive | flexOn, magazzini frigoriferi come accumulo [J2059] | 2,7 M€ ultimo round | Wernsing, Ornua, Peter Bade | non pubblico | Germania |
| SnoFox | ottimizzazione del freddo [J2002] | 5,7 M$ | 10 siti | non pubblico | USA |
| Gyre | accumulo termico hardware [C033] | 1,3 M$ | non trovato | IPMVP | USA |
| Danfoss | Alsense, risposta alla domanda, precooling nei negozi [C056, J2023, J2024] | grande gruppo | catene di negozi (aktiv & irma) | non pubblico | globale, negozi |
| Carel | boss + Site Performance Optimisation, solo controllori Carel [C055, J2021] | grande gruppo | negozi; efficienza in una pasticceria con inverter [J2057] | prova gratis su pochi negozi | globale, negozi |
| Flexitricity FlexGO | flessibilità per magazzini frigoriferi nel Regno Unito [J2026] | non trovato | non trovato | non trovato | Regno Unito |

Emerson/Dixell ed Eliwell non sono verificati (pagine bloccate). Che XWEB sia un supervisore con accesso remoto
risulta solo dai titoli dei risultati di ricerca: è una debole indicazione, non una pagina letta.

**2. Se lo fanno in casa.**
- Sì i giganti: Lineage, con brevetti [C014].
- In Italia il settore è fatto di PMI senza esperti di energia [J2039, J2053] e con pochi tecnici [J2047]. Non ho
  trovato progetti open source per il precooling dei magazzini frigoriferi; le ricerche hanno dato solo tesi
  universitarie, senza codice. Il rischio del "fai da te" è basso per i medi e alto per i grandi
  (NewCold, Lineage) [deduzione].

**3. Chi paga, chi firma, quanto.**
- Paga il gestore del magazzino; firma il titolare o il direttore operativo nelle PMI e il responsabile energia o
  acquisti nei gruppi [deduzione, J2018 sulle decisioni nelle PMI].
- Spesa: un sito da 2,6 GWh spende circa 434 k€/anno di sola materia energia nel 2026, più le voci della bolletta
  (distribuzione, oneri, quota potenza [J2020]).
- Valore: 8,2 k€/anno di solo spostamento con contratto orario, 1,7 k€ con contratto a fasce. Con l'efficienza al
  10-20% sale a 52-95 k€ (P4).
- Calcolo: `calcoli/J2_valore_freddo.py` → `.out`, in due modi (A/B; energia × €/kWh contro siti × €/sito).

**4. È difendibile contro "lo rifaccio con Claude e open source"?**
- Sull'algoritmo **no**: il mio programma B è una programmazione dinamica di poche righe.
- Non si copiano:
  - la fiducia per mettere le mani sul freddo di merce che vale milioni;
  - la misura del risparmio che il cliente accetta in fattura (linea di base stile IPMVP, come Gyre [C033] e
    Flexality [J2046]);
  - i collegamenti già provati con ogni supervisore (Carel, Danfoss, Dixell, PLC);
  - l'accordo con un aggregatore per Terna;
  - lo storico di molti impianti per tarare i modelli.
- È una difesa debole ma reale, come per Axiom e Flexality [deduzione].

**5. Domande da investitore.**
- *Perché noi e non il concorrente?*
  - In Italia oggi non c'è un concorrente specializzato (P1).
  - Danfoss e Carel vendono soprattutto ai negozi, e Carel solo con i suoi controllori [C055].
  - Noi siamo indipendenti dalla marca e paghiamo noi il rischio: il cliente paga solo sul risparmio verificato.
- *Cosa facciamo in più?* Uniamo efficienza, picchi, spostamento e flessibilità Terna. È la lezione di Flexality
  [J2034].
- *Il metodo diverso ("stile Olix")*: niente hardware nuovo e niente prove sul posto [deduzione, da provare].
  - Il modello termico di ogni cella si ricava dai dati che il supervisore registra già: temperature, stati dei
    compressori, sbrinamenti.
  - Il risparmio si misura sulle curve quartorarie del contatore del distributore.
  - Il cliente vede prima, su un anno dei suoi dati, quanto avrebbe risparmiato con contratto orario e con contratto
    a fasce. Solo dopo decide se cambiare contratto.
  - Axiom e Flexality installano software o gateway e misurano dopo; noi mostriamo il risultato sui dati passati
    prima di toccare l'impianto.
- *Perché saremmo più forti?* Solo per il mercato italiano (lingua, fasce, UVAM, art. 1787) e per il prezzo legato al
  risultato. Sul resto non lo saremmo.

**6. Cosa va testato (gratis dove possibile).**
1. Su dati pubblici, già fatto: valore dello spostamento con contratto orario e a fasce (questo calcolo).
2. Simulatore di una cella surgelati, con i parametri di letteratura e la massa termica della merce: provare che
   5 ore di fermo restano dentro ±1 °C. EPRI/Lineage misurò -30% per 17-19 ore senza danni [C013, C014].
3. Lettore Modbus/BACnet scritto da Claude e provato contro un simulatore Modbus gratuito: provare la sola lettura e
   poi la scrittura del setpoint con limiti rigidi.
4. Con il primo cliente in pilot fisso:
   - un mese in sola lettura;
   - calcolo sul suo storico (efficienza + spostamento);
   - un mese di comando con l'arresto di sicurezza locale (il controllore esistente mantiene allarmi e limiti);
   - misura sulle curve del contatore.
5. Contratto con tetto di responsabilità, preventivo di una polizza E&O tecnologica, sondaggio di un aggregatore UVAM.
   Ognuno di questi passi richiede il sì di Mirko: sono contatti con terzi e spese.

**7. Verdetto: REGGE CON CONDIZIONI.**
- **Lo spostamento puro cade in Italia, con prove:**
  - vale circa il 2% della materia energia (circa 8 k€/anno per un sito da 2,6 GWh);
  - con contratto a fasce scende a 1,4-1,7 k€, che una sola salita del picco mensile (1,6 k€) cancella;
  - in tutta Italia vale 1-4 M€/anno di risparmio.
- **Regge come prodotto unico per il magazzino frigorifero:** efficienza, picchi, spostamento e flessibilità Terna
  tramite aggregatore, con le condizioni sotto. Stesso mercato e stesso cliente; si cambia il metodo, non il mercato.
  - C1. Il valore deve venire soprattutto dall'efficienza (5-20%). Va dimostrata nel pilot: oggi è solo dichiarata dai
    venditori.
  - C2. Clienti con contratto orario, o disposti a passarci dopo la simulazione. Altrimenti si vende solo efficienza e
    taglio dei picchi.
  - C3. Nella stessa riga di mercato vanno contati anche i magazzini delle aziende alimentari (GCCA conta solo il conto
    terzi). Il mercato italiano resta piccolo: 2-13 M€/anno di nostra quota al 100% di diffusione. Per crescere serve
    lo stesso prodotto in Spagna (23 M m³ [J2016]), cioè lo stesso mercato in un altro paese.
  - C4. Limiti di temperatura rigidi, arresto locale, tetto contrattuale e polizza E&O prima di comandare un impianto
    (art. 1787 [J2031]).
  - C5. Tenere d'occhio Danfoss: ha già Alsense con risposta alla domanda e controllori di altre marche.

## Cosa non ho potuto verificare
- Quanti clienti in media tensione hanno un contratto orario. Ho cercato nei rapporti ARERA 2023 e 2025 [J2010,
  J2051] e nella memoria 360/2026 [J2063]: il dato non c'è.
- Il numero di magazzini frigoriferi in Italia e quelli delle aziende alimentari: GCCA dà solo i m³ del conto terzi
  [J2016]; ATECO non dà conteggi [J2048]; ENEA è bloccata (J2029).
- I risparmi del 20-38% dei concorrenti: sono dichiarazioni dei venditori [C031, C033, J2043, J2059].
- Prezzi e clienti di CrossnoKaye, Encentive e SnoFox: non pubblici.
- Emerson/Dixell XWEB ed Eliwell: pagine bloccate (J2052). L'accesso Modbus si ricava solo dai titoli dei documenti.
- I PLC dei grandi impianti ad ammoniaca: se si possono comandare da fuori non l'ho trovato in pagine lette.
- Le regole di oggi per entrare nella modulazione Terna e in UVAM (taglia minima, aggregatore). Il dato UVAM
  (30 k€/MW) è del 2019-20 [J2050].
- Il premio di una polizza E&O per software che comanda il freddo.
- Le ESCO italiane specializzate nel freddo: la ricerca ha dato solo ICCEE, tesi universitarie e documenti svizzeri,
  nessuna ESCO con pagina letta.
