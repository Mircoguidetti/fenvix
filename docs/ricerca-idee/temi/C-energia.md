# Tema C – Energia elettrica scarsa e cara (2026-2028): software che fa risparmiare o fa connettere prima

Ricerca del 13/12/2026. Metodo: `istruzioni-ricercatori.md`, cioè pagine scaricate intere con `prendi.py` e lette tutte.
Calcoli: `calcoli/C-calcoli.py` (ogni numero ha la fonte accanto, con un controllo fatto in un secondo modo).

## Pagine lette

**Lette per intero (44):** 004, 005 (già presenti; la 005 l'ho letta togliendo le righe corte, che erano solo menu),
C001, C002, C004, C005, C006, C007, C008, C009, C010, C011, C013, C014, C015, C019, C020, C021, C022, C024, C025, C026,
C027, C028, C029, C031, C032, C033, C035, C036, C037, C038, C040, C043, C044, C045, C046, C048, C050, C051, C053, C054,
C055, C056, C058, C059.

**Lette per intero, ma la pagina mostra solo una parte (paywall o registrazione) (4):** C016 (QualEnergia: si vede solo il
titolo e il prezzo PUN), C018 (Modo Energy: metà articolo), C023 (QualEnergia: solo le prime righe), C057 (Agenda Digitale:
solo l'introduzione).

**Totale: 48 pagine.**

**Bloccate (13):** C003, C003b, C003c (studio Duke "Rethinking Load Growth": protezione anti-bot Anubis su tutti e tre gli
indirizzi; ho usato i numeri dello studio riportati da C009 e C038), C012 (energy-storage.news, 403), C017 (Borsa Italiana,
pagina di reindirizzamento), C030 (Tom's Hardware Italia, 403), C034 (Encentive, 403), C039 (Axios, 403), C041
(Rinnovabili.it, 403), C042 (BetterFleet, 403), C047 (Latitude Media su PADO, 403), C049 (Camera dei deputati, dossier
energivori, 403), C052 (electrive, 403).

## Contesto verificato (in breve)

- Gartner: il 40% dei data center AI esistenti sarà limitato dall'energia entro il 2027; i prezzi dell'energia saliranno [005].
- Il collo di bottiglia è la **connessione alla rete**. Chi accetta di ridurre i consumi nei momenti di picco può connettersi
  prima [C002, C006]. Lo studio Duke (riportato da altri) dice: con una flessibilità del 25% per meno di 200 ore all'anno si
  liberano circa 100 GW negli Stati Uniti [C009]; con una riduzione per lo 0,25% dell'anno si liberano 76 GW [C038].
  Il PDF originale non l'ho potuto leggere (bloccato).
- Prove pratiche: in Arizona il consumo è sceso del 25% per 3 ore su 256 GPU [C009]; a Londra del 30-40% in pochi secondi
  [C004]. I carichi di addestramento e di inferenza hanno una flessibilità tra il 18% e il 55% (modello di Boston University,
  citato in C006).
- **Italia:** il PUN medio del 2025 è stato 115,9 €/MWh, contro 61,1 della Francia e 65,3 della Spagna. Le imprese pagano
  26,25 c€/kWh tutto compreso, il 24,1% sopra la media dell'area euro [C024, C025]. Le richieste di connessione dei data
  center a Terna erano 109 GW a fine settembre 2026 [C018], contro circa 66 GW a fine 2025 [C027]. La capacità davvero in
  funzione era 609 MW a fine 2025 [C018]. Per i data center flessibili oggi non c'è una corsia veloce nel Codice di rete. La
  partecipazione a interrompibilità e demand response di Terna è volontaria [C027].
- **UE:** dal 2027 arriva un'etichetta obbligatoria da A a G per i data center con almeno 500 kW di potenza IT. Tra gli
  indicatori mostrati c'è anche la "flessibilità verso la rete" [C019, C020]. Nel 2027 arriverà anche una proposta di
  standard minimi [C020]. Le "connessioni flessibili" (art. 6a della direttiva) richiedono un sistema di controllo della
  potenza certificato [C029]. Il Consiglio UE permette di passare da "chi prima arriva" a "chi prima è pronto" [C028].

---

## Scheda 1 – Flessibilità per grandi data center AI (il modello Emerald)

**Cosa vendiamo e a chi:** un software che abbassa il consumo di un data center AI quando la rete lo chiede, venduto a
operatori di grandi campus e alle società elettriche, in cambio di una connessione più veloce.

1. **Chi lo vende già e quanto bene.** Emerald AI ha raccolto 150 M$ a una valutazione di 1,05 miliardi di dollari, più di
   220 M$ in tutto [C001]. Ha fatto 5 prove su carico reale (Arizona, Illinois, Virginia, Oregon, Londra) e una prima vendita
   commerciale in California. Ha un programma di connessione con Silicon Valley Power e un sito da 96-100 MW a Manassas con
   Nvidia, Digital Realty e EPRI [C001, C006]. Gli altri attori: Nvidia stessa con DSX Flex [C038, C046], Verrus, Soma Energy
   (7 M$), Verse (54 M$), Utilidata (Series C da 100 M$), Phaidra (Series B da 50 M$) [C038]. Ci sono anche gli aggregatori
   storici: Voltus, CPower (comprata da NRG), Enel X, GridBeyond, Flexitricity (comprata da Drax) [C037].
2. **I clienti se lo fanno in casa?** Gli hyperscaler sì, in parte: Google sposta il lavoro nel tempo, Microsoft lo sposta
   tra regioni [C002]. Le prove EPRI sono fatte con Google, Oracle e Nebius [C005].
3. **Chi paga e quanto.** Pagano le società elettriche e gli operatori dei data center. Il valore è la connessione anticipata,
   ma i prezzi non sono pubblici. Portland General Electric dice che "i crediti in bolletta sono troppo piccoli". Silicon
   Valley Power vuole il "100% del controllo dell'interruttore" [C006].
4. **Difendibile?** Sì, ma per Emerald, non per noi. Servono fiducia delle società elettriche, contratti, accesso a siti da
   centinaia di MW e partner hardware.
- **Il modo diverso:** non ne ho trovato uno per una persona sola su questo segmento.
- **Esito: scartato come attacco diretto.** Il motivo non è il concorrente. Il motivo è che manca un vantaggio: per vendere
  serve l'accesso a siti da 100 MW e a società elettriche che chiedono il controllo fisico [C006]. La domanda però è provata
  [C001, C006]. Per questo i segmenti diversi sono nelle schede 2, 3 e 4.

## Scheda 2 – Risparmio energetico delle GPU (power capping) per chi possiede GPU in Europa e in Italia

**Cosa vendiamo e a chi:** un software che regola potenza e frequenze delle GPU job per job e misura i kWh risparmiati. Lo
vendiamo ad aziende, università e piccoli fornitori di GPU in cloud che hanno cluster propri e pagano la bolletta (in
Italia la più cara d'Europa).

1. **Chi lo vende già.**
   - Neuralwatt (Seattle, nato senza investitori esterni) dichiara +33% di throughput a parità di potenza, 8 GPU al posto
     di 6 nello stesso limite di potenza e consumo da fermo da 125 a 73 W. La prova su Crusoe era una demo fatta con crediti
     gratuiti, non un cliente pagante [C043, C044].
   - Niv-AI ha raccolto 12 M$ di seed e usa sensori sui rack (hardware) [C007].
   - Nvidia "power profiles": fino al 15% di energia in meno con almeno il 97% delle prestazioni, e fino al 13% di
     throughput in più in un sito con potenza limitata. Sono usciti con Blackwell B200 dentro Mission Control [C045]. Con
     DSX Max-Q, Nvidia dichiara fino al 30% di GPU in più nello stesso limite di potenza [C046].
2. **I clienti se lo fanno in casa?** Sì, ed è facile. Zeus è open source (ML.Energy) e trova da solo il limite di potenza
   migliore [C008]. Il MIT ha messo un limite al 60% su tutto il supercomputer [C010]. Il Flatiron Institute è passato da
   400 a 225 W [C010]. Risultati misurati: con un limite di 200 W l'energia scende almeno del 10% e la velocità meno del 5%.
   Sull'inferenza di LLaMA 65B, a 175 W l'energia scende del 22-24% e la velocità del 5-8% [C010].
3. **Chi paga e quanto.** Una H100 consuma circa 15.450 kWh l'anno (700 W × 1,8 di sovraccarico del server × PUE 1,4)
   [C035]. Al prezzo medio delle imprese italiane fanno circa 4.056 € l'anno. Con un risparmio del 10-15% sono 406-608 € per
   GPU all'anno, cioè 41-61 k€ l'anno per 100 GPU [calcolo `C-calcoli.py`, punto A, rifatto nel punto B con uno scarto
   dell'1,6%]. Attenzione: 26,25 c€/kWh è il prezzo medio finale. I grandi consumatori pagano meno, quindi il numero è un
   massimo [deduzione]. L'elettricità pesa circa 0,21 $/h per GPU, contro 1,69 $/h di ammortamento (a 0,12 $/kWh) [C035].
   Quindi la bolletta è circa un decimo del costo totale della GPU [deduzione]. Il valore più grande è nei siti con potenza
   limitata: più GPU nello stesso limite [C043, C045].
4. **Difendibile contro "lo rifaccio con Claude e open source"?** Poco. Zeus e `nvidia-smi -pl` sono gratis. Nvidia lo
   include nel suo stack. Restano due cose: la misura certificata dei kWh risparmiati (serve per il pagamento a percentuale)
   e la gestione di parchi di GPU misti (H100, A100, L40S, AMD), dove i profili Nvidia per Blackwell non arrivano
   [deduzione da C045].
- **Il modo diverso:** pagamento solo sul risparmio misurato in kWh (Neuralwatt invece fa pagare l'inferenza a kWh [C043]).
  Mercato: Italia ed Europa, dove 1 kWh costa 2-4 volte gli Stati Uniti. Parchi di GPU vecchie o miste.
- **Rischio (paradosso di Jevons):** il cliente spesso usa i watt risparmiati per produrre più token, non per pagare meno
  [C004]. Il risparmio in bolletta può non apparire, quindi bisogna misurare il throughput per kW.
- **Esito: candidato debole.** Il mercato è validato (soldi raccolti, prodotto Nvidia), ma è facile da rifare in casa, Nvidia
  lo regala sulle GPU nuove e il risparmio per GPU è modesto rispetto al costo della GPU.

## Scheda 3 – Flessibilità e "prova di flessibilità" per colocation medi in Europa e in Italia

**Cosa vendiamo e a chi:** un software che misura, prova ed esegue la riduzione di potenza di un colocation da 1-50 MW
(potenza delle GPU, spostamento dei job, batterie). Produce la telemetria che chiedono gestori di rete ed etichetta UE. Lo
vendiamo a colocation medi e a fornitori di GPU in cloud in Italia e nell'UE.

1. **Chi lo vende già.** PADO AI (nato da LG, 6 M$ di seed a marzo 2026) punta proprio ai colocation medi, partecipa a
   DCFlex e si espande in Asia e nel Golfo, non in Europa [C048, C050]. Emerald ha fatto la prova di Londra con National
   Grid e Nebius [C004]. In Europa partecipano a DCFlex Kraken ed ESB [C004]. Aggregatori europei: Sympower (2,7 GW gestiti,
   42 M€ di Series B) [C011], GridBeyond [C037].
2. **I clienti se lo fanno in casa?** I grandi sì (Google, Nebius nelle prove [C005]). Dei colocation medi non ho trovato
   prove.
3. **Chi paga e quanto.** Il valore è la connessione anticipata in Italia, dove 109 GW di richieste aspettano [C018]. Ma
   oggi in Italia non c'è una corsia veloce per i data center flessibili [C027]. Le connessioni flessibili italiane sono "in
   arrivo dentro il nuovo TICA" (articolo a pagamento, letto solo in parte [C023]). L'etichetta UE con l'indicatore di
   flessibilità parte nel 2027 [C019]. **Oggi nessuno paga per questo in Italia** (da quello che ho letto).
4. **Difendibile?** Per le connessioni flessibili serve un sistema di controllo della potenza certificato [C029]. È una
   barriera, e può essere un vantaggio per chi lo certifica per primo.
- **Il modo diverso:** il primo prodotto italiano costruito sulle regole italiane (TICA, Terna, ARERA), a prezzo fisso per
  il pilot e poi pagato quando la connessione arriva.
- **Esito: candidato debole, da tenere d'occhio.** Le regole italiane non sono ancora pronte, il pagamento è incerto e il
  pagamento a percentuale del risparmio si adatta male a un valore che è "tempo guadagnato".

## Scheda 4 – Frigoriferi industriali (magazzini a temperatura negativa) in Italia: spostare il freddo sulle ore che costano meno

**Cosa vendiamo e a chi:** un software che si collega al sistema di controllo già installato nei magazzini frigoriferi e
negli impianti alimentari. Raffredda di più quando l'energia costa poco ed evita i picchi di potenza, senza mai uscire dai
limiti di temperatura. Lo vendiamo agli operatori della logistica del freddo e all'industria alimentare italiana.

1. **Chi lo vende già e quanto bene.**
   - **Axiom Cloud** (USA): contratto con una delle 10 più grandi catene di supermercati USA. Si installa da remoto senza
     hardware, "100+ siti a settimana", e dichiara un ritorno di 3 volte l'abbonamento [C022].
   - **CrossnoKaye** (USA): ottimizza il magazzino Lineage di Mira Loma, dove una prova EPRI ha tagliato del 30-31% la
     potenza dei compressori senza danni al cibo [C013]. CB Insights riporta solo 150 k$ raccolti, dato non attribuito e
     probabilmente incompleto [C021].
   - **Flexality** (Brema): dichiara il 20% di risparmio medio in bolletta, diversi clienti, 1 M€ raccolto, 125 k€ dalla
     fondazione DBU. Sposta "alcune centinaia di kW fino a 5 ore" [C031, C032].
   - **Gyre Energy** (Oxford): pre-seed da 1,3 M$, -38% sui costi elettrici con misura secondo lo standard IPMVP. Usa anche
     un accumulo termico, quindi hardware [C033].
   - **Carel** (Padova) e **Danfoss** fanno supervisione e servizi da remoto per la refrigerazione dei supermercati. Danfoss
     include il demand response [C054, C055, C056].
2. **I clienti se lo fanno in casa?** Solo i giganti. Lineage l'ha fatto con dati interni e brevetti: 33 GWh e 4 M$
   risparmiati all'anno, su quasi 80 siti [C014]. Secondo uno studio tedesco, ogni sito è diverso e va tarato a parte
   [C031]. Per questo le aziende medie comprano.
3. **Chi paga e quanto.** Firma il direttore operativo o l'energy manager dell'operatore del freddo. Per Lineage l'energia è
   il secondo costo dopo il personale [C014]. In Germania il freddo consuma 92,7 TWh, l'85% elettrico [C031]. In Italia
   l'energia costa quasi il doppio di Francia e Spagna [C025]: a parità di kWh spostati, il risparmio in euro è più alto
   [deduzione]. In Italia lo stoccaggio refrigerato è più del 50% di un mercato della logistica del freddo da 7,5-8 miliardi
   di euro. Questo è il fatturato del settore, non la sua spesa per l'energia, quindi non è il nostro mercato e non lo uso
   come numero di mercato [C058, C059]. Mordor (ricerca a pagamento, numeri del venditore) elenca i possibili clienti:
   Stef Italia, Lineage Italia, Frigoscandia, Safim, NewCold, DHL, Kuehne+Nagel (campus di Mantova) e altri. Indica
   anche impianti ad ammoniaca vecchi, degli anni '80, nel Nord [C059]. Cosa ho cercato senza trovarlo: il numero di
   magazzini frigoriferi italiani e i loro MW elettrici (ricerche su web in italiano e in inglese). Neanche la variazione
   del prezzo orario pagato davvero da questi clienti: non cercata ancora, è il prossimo passo.
4. **Difendibile contro "lo rifaccio con Claude e open source"?** Abbastanza. Servono il modello termico di ogni sito, i
   collegamenti a Carel, Danfoss e ai PLC, la fiducia sulla sicurezza alimentare (serve un tasto di esclusione manuale
   [C014, C015]) e la misura del risparmio rispetto a una base di riferimento (IPMVP [C033]). Il cliente medio non ha i
   dati né le persone [C031].
- **Il modo diverso:** solo software, collegato al sistema di controllo già installato (lo stesso modello di Axiom [C022]).
  Ottimizza sul prezzo orario italiano e sui picchi di potenza, non solo sull'efficienza come fanno Carel e Danfoss [C055,
  C056]. Lo vendiamo in Italia, dove il prezzo è il più alto, ai magazzini industriali e non ai supermercati (il terreno di
  Carel e Danfoss). Pilot a prezzo fisso, poi una percentuale del risparmio misurato con IPMVP: il cliente paga solo se
  risparmia.
- **Esito: candidato forte, con tre verifiche aperte:** (a) quanti magazzini e impianti frigoriferi ci sono in Italia e
  quanto spendono; (b) quanto varia il prezzo orario che pagano davvero (contratti a PUN orario o a fasce); (c) se Carel o
  Danfoss fanno già lo spostamento sul prezzo orario nei magazzini industriali italiani. La domanda è provata da 4
  concorrenti con clienti [C013, C022, C031, C033].

## Scheda 5 – Aggregatore di demand response per gli energivori italiani (UVAM/MSD)

**Cosa vendiamo e a chi:** la partecipazione al mercato della flessibilità di Terna per industrie con carichi spostabili.

1. **Chi lo vende già:** Enel X, 4energia e molti altri; GridBeyond e Sympower in Europa [C037, C040, C011].
2. **In casa?** No: serve il ruolo di Balance Service Provider presso Terna.
3. **Quanto si paga:** nell'esempio 4energia, fino a 30.000 €/MW all'anno di capacità più fino a 400 €/MWh. Il caso da 3 MW
   valeva circa 84 k€ lordi all'anno [C040; `C-calcoli.py` punto C]. **Dato vecchio (2019-2020)**: non ho trovato i
   compensi del 2026 (le delibere ARERA trovate erano troppe e non le ho lette).
4. **Difendibile?** Il ruolo regolato, l'apparato RTU in campo (hardware) e le penali sono barriere anche per noi.
- **Esito: scartato.** Non è solo software (serve l'RTU [C040]), il ruolo di Balance Service Provider è regolato e non ho
  trovato un vantaggio chiaro. Potrebbe diventare un canale per la scheda 4 (un aggregatore come partner).

## Scheda 6 – Ricarica intelligente di flotte elettriche nei depositi

**Cosa vendiamo e a chi:** un software che gestisce la ricarica delle flotte per tagliare i picchi e la bolletta.

1. **Chi lo vende già:** The Mobility House ChargePilot: oltre 25.000 punti di ricarica, 2.700 siti, 20 paesi, picchi giù
   del 30-80%, costi energetici giù fino al 30%. Ha un controllore locale e offre un pilot gratuito in una settimana; tra i
   clienti c'è ACTV di Venezia [C053]. BetterFleet ha raccolto 15 M$ (pagina bloccata, dato dal titolo).
- **Esito: scartato.** C'è un concorrente forte con pilot gratis, ma non è questo il motivo: non ho trovato né un vantaggio
  né un segmento diverso con soldi veri. In più serve un controllore locale.

## Scheda 7 – Report EED ed etichetta UE per data center sopra i 500 kW

**Cosa vendiamo e a chi:** un software che produce in automatico i dati obbligatori (scadenza ogni 15 maggio in Italia [C027])
e la futura etichetta da A a G [C019].
- La domanda è certa: è un obbligo di legge. Il valore però è la conformità, non un risparmio. **Non si adatta** alla
  vendita a percentuale del risparmio. Non ho verificato i concorrenti (software DCIM).
- **Esito: candidato debole.** Potrebbe servire come porta d'ingresso per la scheda 3.

---

## Cosa non ho potuto verificare

- Lo studio Duke originale (bloccato): uso i numeri riportati da Nvidia [C009] e da Cleantech Group [C038].
- I numeri di Emerald (oltre 100 GW, clienti) e di Neuralwatt (+33%) sono **dichiarazioni dei venditori**.
- Quanto ha raccolto davvero CrossnoKaye (CB Insights dice 150 k$, dato "non attribuito").
- Quanti magazzini frigoriferi ci sono in Italia e quanti MW consumano: cercato su web (italiano e inglese), non trovato.
  Trovati solo il fatturato del settore e i nomi degli operatori [C058, C059]. La variazione del prezzo orario non l'ho
  ancora cercata.
- Le regole italiane sulle connessioni flessibili per i consumatori (articolo C023 a pagamento) e i compensi attuali di
  Terna per la flessibilità (ho solo l'esempio 2019-2020 [C040]).
- Se Carel o Danfoss fanno già lo spostamento sul prezzo orario nei magazzini industriali italiani.
- Il prezzo che pagano davvero i grandi consumatori italiani: 26,25 c€/kWh è la media di tutte le imprese, quindi il
  risparmio per GPU della scheda 2 è un massimo.
- Se qualcuno paga per il power capping delle GPU: Neuralwatt ha mostrato una demo con crediti, non un cliente pagante [C044].
