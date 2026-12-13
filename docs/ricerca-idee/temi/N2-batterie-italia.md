# N2 - Batterie di accumulo in Italia (BESS, MACSE, MSD): software per i proprietari (giro 9)

Ricercatore: prefisso N2. Data: 13/12/2026 (notte). Stato: **non ancora passata da gstack né dal revisore esterno** (lo fa la sessione principale).
Ruolo: avvocato del diavolo, poi difensore (istruzioni-giro4.md). Scheda di partenza: `temi/M5-candidati-sfuggiti.md`, riga E (fonti M5009, M5011, M5012, rilette per intero).

## Cosa ha verificato / cosa NON ha verificato

- **Pagine lette per intero (43 nuove):** N2001, N2002, N2004, N2005, N2006, N2010, N2011, N2012, N2014, N2015, N2016, N2019, N2020, N2021, N2022, N2023, N2025, N2026, N2027, N2028, N2029, N2030, N2031, N2032, N2033, N2034, N2037, N2038, N2039, N2040, N2042, N2045, N2046, N2047, N2049, N2051, N2052, N2054, N2057, N2059, N2060, N2062, N2063.
  - Attenzione: le pagine Modo Energy (N2019, N2020, N2027, N2028, N2030, N2033, N2034, N2037) hanno una parte gratuita e poi un muro "Sign up": ho letto per intero la parte che il sito mostra, il resto non è leggibile senza registrazione (non mi sono registrato).
- **Rilette per intero (fonti del giro 8):** M5009, M5011, M5012. Totale lette per intero: 46.
- **Lette in parte:** N2003 e N2053 (QualEnergia PRO, solo titolo e attacco, poi muro a pagamento); N2013 (Vademecum GME 2026, lette solo le pp. 25-30 su MI e MSD); N2055 (blog di un venditore C&I, letto fino alla sezione 8: **poco affidabile**, contiene errori verificabili, per esempio MACSE "per 8 anni" e un parco MACSE "al Nord", mentre i contratti sono di 15 anni [M5011] e il Nord è fuori dal perimetro [N2037]).
- **Bloccate (10):** N2007, N2008, N2009 (energy-storage.news, 403), N2017 (Bird & Bird, 403), N2018 (404), N2024 (Milano Finanza, 403), N2044 (404), N2048 (Rabobank, 403), N2058 (DNV, 403), N2061 (Modo su Notion, pagina vuota). M5010 era già bloccata al giro 8.
- **Scaricate e non lette (non usate):** N2035 (ARERA 8/2026, fuori tema), N2036 (ARERA 460/2026, FER X), N2041 (Libro bianco ANIE, 42.000 parole), N2043 (ARERA DCO 343/2025), N2050 (audizione Plenitude), N2056.
- **Ricerche WebSearch usate:** 25 su 40.
- **Calcoli:** `calcoli/N2_bess_valore.py` e `calcoli/N2_bess_valore.awk`, uscite `N2_bess_valore.py.out` e `N2_bess_valore.awk.out`: le due versioni danno gli stessi numeri.
- **NON verificato** (dettaglio in fondo): i requisiti del contratto BSP con Terna (garanzie, taglia minima UVAZ); quanto migliora davvero un ottimizzatore rispetto a un altro in Italia (le percentuali del calcolo sono **ipotesi**); le condizioni d'uso commerciale dei dati pubblici GME; se qualche proprietario pagherebbe.

**Cosa vendiamo e a chi (una riga):** un software che migliora quanto guadagna una batteria sui mercati elettrici italiani (MGP, MI, MSD/MB, aFRR), venduto al proprietario della batteria (produttore indipendente, fondo, azienda con accumulo), con pilot a prezzo fisso e poi una percentuale del ricavo in più misurato. Ogni numero fuori da questa riga (batterie di casa, MACSE gestite da Terna, fabbriche di celle) non si conta.

---

## Fatti di partenza nuovi rispetto al giro 8

- La seconda asta MACSE (24/11/2026) ha assegnato 16 GWh a **11.382 €/MWh-anno**, il 12% sotto la prima (12.959) [fonte: N2032, "prezzo medio ponderato di aggiudicazione pari a 11.382 €/MWh-anno"]. Il dato "circa 13 k€/MWh/anno" della scheda M5 riguarda solo la prima asta.
- **Le batterie MACSE non hanno bisogno di un ottimizzatore per il mercato**: "Terna-dispatched - the system operator controls the charge/discharge schedule" e "a large share of the market revenue earned by the tolled capacity is returned" [fonte: M5012]; Terna vende la capacità come contratti di time-shifting e incassa "l'80% dei ricavi dai servizi ancillari" [fonte: N2004]. Quindi i 26 GWh MACSE (10 + 16) sono **fuori** dal nostro mercato [deduzione].
- Concentrazione: "Enel controls over 85% of operational capacity" [fonte: N2027]; nella seconda asta MACSE "Enel took 69% and A2A 16%" [fonte: N2030].

---

## 1. Chi lo vende già, cosa fa, soldi, clienti, prezzo

**Ottimizzatori per batterie grandi in Italia** (elenco Modo del 24/9/2026 [fonte: M5009] più quelli trovati in più):

| Chi | Cosa fa davvero (pagina letta) | Soldi / dimensione | Modello di prezzo |
|---|---|---|---|
| Arbelos (Octopus Energy) | ottimizzazione batterie, "Live in Italy since May 2026" [M5009] | gruppo Octopus | non pubblico |
| Axpo | tolling e ottimizzazione, "207 MW / 830 MWh Zelestra project" [M5009] | utility | tolling |
| Centrica Energy | "In Italy, Centrica Energy does not yet offer optimisation services to BESS owners. It currently offers revenue-certainty structures only" [M5009]; in Europa "more than 500 MW optimised, externally audited" [N2010] | utility | tolling, tolling parziale, swap finanziari [N2010] |
| EGO Energy (Shell) | "BESS management and optimisation contracts based on a combination of fixed price tolling and profit sharing" [M5009] | Shell | tolling fisso + quota del profitto |
| enspired | "1 GW live in a cross-market setup", 12 paesi tra cui l'Italia [M5009, N2021]; round di finanziamento da 25 M€ (serie B 2024) [N2005] | 25 M€ (serie B) | merchant con ripartizione 90:10; floor 80:20; floor con tetto 85:15 (esempi) [N2005] |
| Entrix | "more than 70 battery systems across Europe" [M5009]; ufficio a Milano, country manager italiano [N2039]; con Nadara "aim to sign contracts for more than 3 GW of BESS capacity in Italy by 2029", più "500 MW of Entrix battery storage due to start operating in Italy from 2027" [N2038] | non letto | "commercial terms are agreed case by case", non pubblici [N2038] |
| Tesla Autobidder | ottimizzazione "turnkey", con "revenue guarantee" [M5009] | Tesla | garanzia di ricavo minimo |
| Optimize Energy | country manager in Italia intervistato da Argus su MACSE e CM [N2047] | non letto | non letto |
| Sympower | route-to-market per batterie grandi [N2006] | non letto | quota del ricavo; quota legata alla prestazione; floor; tolling; **abbonamento software** [N2006] |
| Suena (Amburgo) | "Energy Trading Autopilot", trading automatico di batterie [N2040] | 3 M€ seed, 8 M€ serie A (settembre 2025) [N2040, N2023] | non letto |
| Volue | software e dati venduti a chi fa trading in casa: "day-ahead bidding, continuous intraday trading, ancillary-services participation" [N2022] | gruppo quotato (non letto) | licenza software (prezzo non pubblico) |

**Il prezzo di mercato:** "the optimiser typically receives only 3–10% of revenues" nei modelli a quota del ricavo [fonte: N2006]; esempio enspired merchant "90:10" [fonte: N2005]; floor illustrativo "€100,000 per megawatt per year" con il resto diviso 50/50 [fonte: N2006]. Esiste anche il modello a canone ("SaaS Subscription... in this less common model ... pays the optimiser a fixed fee") [fonte: N2006].

**Batterie piccole e medie (C&I) e aggregatori UVAM/UVAZ:**
- 4energia (gruppo Be Power): aggregatore UVAM con apparato in campo e "condivisione marginalità % tra 4energia e cliente", fisso + variabile; esempio "fino a 30.000 €/MW/anno" per le aste di capacità (**dato 2019-2020**) [fonte: N2042]. Era già nella scheda C (C040).
- Energy SpA (produttore italiano di batterie C&I): in Belgio collega le batterie dei clienti al suo cloud "per il trading di energia e servizi di bilanciamento"; in Italia "questi servizi saranno disponibili a breve" (marzo 2025) [fonte: N2026].
- Higeco More: vende l'EMS per C&I e utility; accetta "external setpoints from Trader/SCADA via standard protocols (Modbus, IEC, OPCUA)" [fonte: N2057]: fa il controllo, non il trading.
- Sonnen (batterie di casa con VPP): insolvente in Germania il 22/10/2026 [fonte: N2052]; per l'Italia QualEnergia titola "verso la liquidazione le attività italiane" (testo a pagamento) [fonte: N2053, solo titolo].

**Chi misura le prestazioni (vicino all'idea "più furba" del punto 5):**
- Modo Energy: indice "ME vBESS IT" e un'analisi di "22 operating batteries totalling 1.6 GW, using unit-level trading results published by GME" [fonte: N2028]. Vende abbonamenti e licenze di indici; la pagina "Index Licensing for Optimization Offtake Agreements" esiste ma è vuota per me (N2061).
- enspired: prestazioni del portafoglio con "independent limited assurance report" di KPMG Austria, solo in Germania [fonte: N2059].
- Accure (analisi tecnica): "19% of projects experience reduced returns due to technical issues and unplanned downtime" [fonte: N2060].

**Avvocato del diavolo:** il mercato delle batterie grandi è pieno di ottimizzatori con bilancio grosso (utility, Shell, Octopus, Tesla, Citadel in Germania [N2021]) che offrono **garanzie** (floor, tolling) che un software senza capitale non può dare. **Difensore:** un concorrente forte prova la domanda; e nel C&I italiano l'ottimizzatore manca proprio (punto 2).

## 2. I clienti se lo fanno in casa?

- **Enel sì, e per MACSE non serve nessuno.** Enel ha oltre l'85% delle batterie grandi in esercizio [N2027]; le batterie MACSE le muove Terna [M5012, N2004]. Che Enel e A2A usino i propri desk di trading per le batterie non MACSE è una [deduzione]: non ho trovato una pagina che lo dica.
- **I produttori indipendenti comprano fuori.** Esempi: Zelestra con Axpo [M5009]; Entrix con Nadara offre un solo canale "from registration with Terna, through commissioning and trading" [N2038]. Il motivo scritto: "Nadara provides the financial guarantees needed for trading and the dispatch infrastructure" [N2038]; e la finanziabilità: tolling e floor servono "to secure debt financing" [N2010].
- **Chi prova a farselo in casa** (casi raccolti da Baringa, riportati da enspired, che ha interesse a dirlo): "A client spent nine months technically finetuning its optimization platform"; "An IPP considered acquiring optimization technology ... but ultimately decided to focus on its own portfolio"; "An energy company found acquiring an established trading-as-a-service provider more economical than self-building" [fonte: N2011]. Numero del venditore: la piattaforma enspired vale "seven years and around €48 million of work", rifarla "approximately three years"; usando gli LLM "the reduction of overall effort and work amounted to only 10%" [fonte: N2011].
- Il modello "software al proprietario che fa trading da sé" esiste ma è raro: "less common", "Requires large-scale projects to justify in-house optimisation capabilities" [fonte: N2006]; Volue vende proprio questo [N2022].
- **C&I italiano: nessuno lo fa, né in casa né fuori.** Higeco More: "manca una figura chiave che all'estero è già comune: l'ottimizzatore ... il gestore operativo post-installazione" [fonte: N2025]; "Persino i BSP in Italia esitano a entrare in questo mercato perché temono che la complessità riduca i margini"; in Italia la regolazione è più complessa che nel Regno Unito o in Germania "di due ordini di grandezza" (Anie Rinnovabili) [fonte: N2025]; "all'imprenditore ... non troverebbe un operatore in grado di gestirgliele [aFRR e mFRR] facilmente sul mercato locale" (Wattkraft) [fonte: N2025].

**Perché i proprietari non lo fanno in casa (risposta alla domanda):** accesso al mercato e garanzie (operatore GME, BRP/BSP con Terna) [N2012, N2038]; servono contratti con floor o tolling per avere il debito, e li dà solo chi ha bilancio [N2005, N2010]; regole italiane cambiate di continuo (TIDE dal 2025, aFRR per le UVAZ dal 15/10/2026, MARI dal 25/11/2026) [N2015]; per il C&I la taglia è troppo piccola per un desk di trading [deduzione].

## 3. Chi paga, chi firma, quanto spende, quanto vale

**Quante batterie e quanti proprietari (fine 2025, dati Terna elaborati da ANIE) [fonte: N2001]:**

| Segmento ANIE | Sistemi | MW | MWh |
|---|---|---|---|
| Casa (≤ 20 kWh) | 817.123 | 4.579 | 8.906 |
| C&I (20 kWh - 1 MWh) | 67.216 | 894 | 2.004 |
| Utility (1-10 MWh) | 32 | 136 | 148 |
| Utility grande (> 10 MWh) | 33 | 1.753 | 6.863 |
| **Totale** | **884.404** | **7.362** | **17.920** |

- Il C&I ANIE è fatto di batterie piccole: media **29,8 kWh** per sistema [calcolo N2_bess_valore]. I sistemi tra 100 kWh e 1 MWh sono solo **628** (102 MWh in tutto); quelli sopra 100 kWh sono 693 [fonte: N2001, fasce di capacità; calcolo N2_bess_valore, rifatto in awk per sottrazione].
- A giugno 2026: circa 942.000 sistemi, 7.961 MW, 19,3 GWh; il C&I "now exceeds 2.2 GWh" e nel primo trimestre 2026 ha connesso 91 MWh contro 54 dell'anno prima [fonte: N2023]. Ember dà 19 GWh su 919.000 installazioni, con le grandi a 7 GWh [fonte: N2004]: le fonti sono coerenti. (La stessa N2023 scrive "12.5 GW across nearly 2,850 operational installations" sopra 1 MW: non torna con ANIE né con Ember, quindi non lo uso.)
- Batterie grandi: 1,9 GW e 7,3 GWh a fine 2025, Enel oltre l'85% [N2027]. Nel mercato reale gen-ago 2026 Modo conta **22 batterie per 1,6 GW** [N2028]. **Proprietari diversi da Enel oggi: poche decine al massimo** [deduzione da N2027, N2028, N2001].
- Il futuro fuori da MACSE: alla seconda asta sono rimasti senza contratto circa **27 GWh** offerti [N2030, N2031]; questi progetti "can seek revenue in the merchant market, pursue tolling agreements or rely on Italy's capacity market" [N2031]; al Sud "demand for tolls far exceeds supply" e "offtakers are filtering on track record" [N2051]. Nidec: "molti operatori hanno deciso di sviluppare i progetti a mercato, indipendentemente dalle aste" [N2025]. Nomi di proprietari e sviluppatori visti: Enel, A2A, ZE Energy, BW ESS, Greenvolt, Whysol, NatPower, Eni Plenitude [M5011]; Erry, Field, ACL, Five-E, ContourGlobal [N2031, ricerca]; Zelestra [M5009]; Nadara [N2038]; Aer Soléir e Altea Green Power [N2026].

**Chi firma:** il proprietario della batteria (asset manager o direttore finanziario dell'IPP o del fondo); il contratto con l'ottimizzatore entra nel finanziamento (le banche guardano floor e tolling) [N2005, N2059].

**Quanto spende oggi:** la commissione dell'ottimizzatore, 3-10% del ricavo [N2006]. Ricavi italiani: indice Modo H1 2026 da **95.500 €/MW/anno** (Centro-Nord) a **149.000** (Sardegna) [N2019]; flotta reale gen-ago 2026: media **108.000**, Nord 81.000, Sardegna 141.000; il bilanciamento MB vale 55.000 in Sardegna e 6.000 al Nord [N2028]. Con 108.000 €/MW la commissione è **3.240-10.800 €/MW/anno** [calcolo N2_bess_valore].

**Quanto vale il ricavo in più per MW (due modi, `calcoli/N2_bess_valore.*`):**
- *Modo A, percentuale del ricavo:* con un miglioramento u = 2%, 5%, 10% [**ipotesi**]: 2.160 / 5.400 / 10.800 €/MW/anno sulla media 108.000; da 1.910 a 14.900 sull'intervallo dell'indice.
- *Modo B, punti di capture sullo spread a 4 ore:* lo spread TB4 del Nord vale 110.000 €/MW/anno [N2019]; 2, 5, 10 punti in più [**ipotesi**] valgono 2.200 / 5.500 / 11.000 €/MW/anno; il 5-10% in più sul bilanciamento vale 300-600 al Nord e 2.750-5.500 in Sardegna.
- I due modi danno lo stesso ordine di grandezza: **circa 2.000-11.000 €/MW/anno di ricavo in più**.
- Che lo scarto tra ottimizzatori esista lo dicono i dati australiani: capture rate medio 45% nel secondo trimestre 2026, da 18% (South Australia) a 59% (Queensland), e "Optimisation quality, state-of-charge management and availability mattered more than commercial structure" [fonte: N2033]. In Italia non ho trovato lo stesso confronto per ottimizzatore.

**Quanto resta a noi:** con il 30% del ricavo in più [**ipotesi**]: **650-3.240 €/MW/anno**. Il solo ottimizzatore che prende il 3-10% del totale incassa **3.240-10.800**: il modello "percentuale del ricavo in più" rende da 1 a circa 17 volte meno che fare l'ottimizzatore (3.240/3.240 nel caso migliore, 10.800/648 nel peggiore) [calcolo N2_bess_valore, punto 3].

**Quanto vale il mercato (monte commissioni annue, `calcoli/N2_bess_valore.*` punto 4):**
- Batterie grandi non Enel oggi (al massimo 0,28 GW): 0,9-3,1 M€/anno di commissioni in tutta Italia.
- Se arrivano i 3 GW che Entrix punta a firmare al 2029 [N2038]: 9,7-32,4 M€/anno; se si costruissero tutti i 27 GWh esclusi da MACSE (6,75 GW a 4 ore, tetto non realistico): 21,9-72,9 M€/anno.
- **C&I oggi:** tutte le batterie tra 100 kWh e 1 MWh insieme (102 MWh), con 250 cicli, rendimento 85% e lo spread a 7 ore del 2025 di circa 48 €/MWh [N2004], fanno al massimo **circa 1,04 M€/anno lordi di arbitraggio in tutta Italia**; il 30% di un miglioramento del 10% vale circa 31.000 €/anno **per tutto il paese** [calcolo N2_bess_valore]. Il C&I italiano **oggi non è un mercato** per questo prodotto.

## 4. Difendibile contro "lo rifaccio con Claude e open source"?

- **Il codice no.** L'ottimizzazione di base (programmazione lineare sui prezzi a 15 minuti) è nota e i dati di prezzo sono pubblici [deduzione]. enspired sostiene il contrario (98% di complessità "invisible to clients", 3 anni per rifarla) [N2011], ma è un numero del venditore che ha interesse a dirlo.
- **Cosa non si copia in fretta:** (a) il registro di prestazioni certificato (enspired usa KPMG [N2059]; i compratori di tolling "filter on track record" [N2051]); (b) la registrazione GME, BRP e BSP con le garanzie [N2012, N2038]; (c) il bilancio per dare floor e tolling [N2005, N2006, N2021]; (d) i dati di molti impianti.
- **Noi non abbiamo nessuna di queste quattro cose.** Per (b) esiste la strada del partner registrato (modello Entrix + Nadara [N2038]); per (a) e (c) no.

**Servono licenze o garanzie per un software che non fa trading in proprio? No, se è il cliente (o il suo BSP) a stare sul mercato:**
- Per entrare nel mercato GME servono requisiti "di capacità" (competenza nei sistemi telematici) e "di onorabilità" (nessuna condanna per aggiotaggio, frode informatica, ecc.), un corrispettivo di accesso e uno annuo [fonte: N2012]. Le garanzie (fideiussione o deposito) servono solo per le posizioni "che determinano esposizione a debito"; "Per la partecipazione al MSD non devono essere presentate garanzie al GME, poiché su tale mercato il ruolo di controparte è svolto da Terna" [fonte: N2012, N2014].
- L'operatore può indicare "uno o più soggetti da Te incaricati a presentare le offerte, in nome e per conto Tuo" [fonte: N2012]: il software può presentare offerte con l'utenza del cliente.
- Sul MSD offrono solo i BSP, per unità abilitate [fonte: N2012, N2013 p. 29]. Il TIDE separa BSP e BRP dal 2025; dal 15/10/2026 le unità aggregate UVAZ possono dare anche aFRR tramite PICASSO, "una scelta dei BSP" [fonte: N2015].
- REMIT II: chi fa trading algoritmico deve notificarlo; per chi è registrato in Italia la notifica va fatta direttamente all'autorità nazionale (ARERA); gli algoritmi di terzi ("Stand-alone vendor algorithms by third parties") rientrano nell'obbligo, ma l'obbligo è del **market participant**, non di chi vende il software; chi invia ordini tramite SaaS non fornisce "direct electronic access" [fonte: N2046].
- Batterie nei siti con il servizio di interrompibilità: dal 10/11/2026 le batterie "non asservite" devono rispettare regole precise durante gli eventi (niente aumento del prelievo; immissione costante per almeno 15 minuti) e mandare i dati a Terna [fonte: N2016]. È un vincolo che il software deve conoscere, non una licenza.
- **Non verificato:** i requisiti del contratto BSP con Terna (eventuali garanzie e taglia minima delle UVAZ): non ho trovato e letto il regolamento di Terna.

## 5. Domande da investitore: perché noi, cosa c'è di diverso e più furbo

**Perché un proprietario comprerebbe noi e non Entrix o enspired?** Come ottimizzatore puro, oggi **non c'è un motivo trovato**: loro hanno track record, garanzie e partner BSP; i compratori filtrano proprio sul track record [N2051]. Non scappo dal mercato: cerco un modo diverso **nello stesso mercato** dove ci sono i soldi (le batterie grandi merchant).

**Il modo diverso più furbo che ho trovato: il "revisore" indipendente fatto con i dati pubblici del GME.**
- Fatto chiave: il GME pubblica, dopo 7 giorni, le offerte di MGP, MI, MSD, MB, aFRR e mFRR con il **codice dell'unità** (UNIT_REFERENCE_NO), il **nome dell'operatore** (OPERATORE), prezzo e quantità accettati, in XML [fonte: N2063, "GME shall maintain information relative to demand bids and supply offers confidential for a period of seven days"]. Modo usa già questi dati per le 22 batterie [N2028].
- Prodotto: per **ogni** batteria italiana calcoliamo ogni settimana quanto ha guadagnato davvero e quanto avrebbe potuto guadagnare con gli stessi vincoli (potenza, durata, stato di carica) e gli stessi prezzi; mostriamo al proprietario e alla banca dove perde soldi (MGP, MI, bilanciamento, ore ferme). Pilot fisso; poi una percentuale del ricavo in più **dopo** che il proprietario ha rinegoziato o cambiato ottimizzatore [deduzione: idea, non provata].
- Perché può funzionare: il prezzo "a prestazione" è in crescita ("In this increasingly more popular model, the optimiser's share of revenue depends on their performance"; "the rate is dynamic and ideally benchmarked live") [fonte: N2006] e chi lo usa ha bisogno di un misuratore neutrale; i numeri degli ottimizzatori non sono neutrali: "the backtests look too good to be accurate and cannot be validated", e i dati di trading "can be manipulated" (enspired, che per questo usa KPMG) [fonte: N2059]; Modo scrive che i fattori di un sito sono "largely outside of the optimiser's control", quindi "site revenues don't give an accurate picture of which optimiser is 'the best'" [fonte: N2062], quindi serve un confronto "a parità di vincoli", non una classifica. Possiamo arrivare dal proprietario **con il suo numero già in mano**, senza chiedergli accesso [deduzione].
- Perché non lo fa già Modo: Modo vende abbonamenti, indici e licenze, non un conto per singolo impianto pagato a risultato [fonte: M5009, N2028; deduzione]. **Rischio vero:** Modo ha già i dati e i clienti e può farlo quando vuole.
- **Avvocato del diavolo:** oggi le batterie grandi non Enel sono poche decine [punto 3]; il valore per MW a noi è piccolo (650-3.240 €/MW/anno); un "revisore" è un servizio da pochi clienti finché i 3-6 GW merchant non sono costruiti (2027-2029) [N2038, N2030].

**Seconda strada (più soldi, più difficile):** ottimizzatore solo software con un BSP/BRP partner che dà le garanzie (lo schema Entrix + Nadara [N2038]), per i progetti rimasti senza MACSE al Sud che non trovano tolling [N2051]. Prezzo: quota del ricavo al 3-10% [N2006]. Cosa manca: track record e capitale per i floor.

**Terza strada (oggi troppo piccola):** il "cervello" per le batterie C&I, venduto tramite chi installa l'EMS (Higeco accetta setpoint esterni [N2057]) e un BSP, con autoconsumo + prezzo orario + UVAZ/aFRR dal 15/10/2026 [N2015]. Domanda provata dalle parole degli operatori [N2025], ma tutto il C&I sopra 100 kWh vale circa 1 M€/anno di arbitraggio lordo in Italia [calcolo]. Da riguardare se il C&I cresce verso il 15-20% di abbinamento al fotovoltaico che Energy SpA prevede (oggi "pochi punti percentuali") [fonte: N2029].

## 6. Cosa va testato (gratis dove possibile)

1. **Prova sui dati pubblici GME (gratis, ma è lavoro nuovo: serve il sì di Mirco).** Scaricare l'XML "Public Domain" 2026 per MGP, MI, MSD, MB, aFRR [N2063]; trovare le unità batteria; ricostruire il ricavo di ognuna; controllare che la media torni con Modo (108.000 €/MW/anno nazionale, 81.000 Nord, 141.000 Sardegna [N2028]); poi calcolare il ricavo "a parità di vincoli" e la distribuzione dello scarto. **Soglia per andare avanti** [proposta]: uno scarto medio di almeno il 5% del ricavo su più batterie.
2. **Leggere le condizioni d'uso del sito GME** (la pagina di download chiede di accettare clausole sull'uso dei dati [N2063]): un servizio commerciale basato su quei dati deve essere permesso.
3. **Backtest di un ottimizzatore semplice** (MGP + MI a 15 minuti) contro l'indice Modo di una zona: dice se "rifarlo con Claude" arriva vicino ai professionisti.
4. **Domande a 3-5 proprietari indipendenti** (serve il sì di Mirco: è scrivere a terzi): pagherebbero un conto "a parità di vincoli" e una percentuale dopo il cambio di ottimizzatore?
5. **Leggere il regolamento BSP/UVAZ di Terna** per sapere se un partner BSP per il C&I è facile da trovare.

## 7. Verdetto

**Candidato debole: regge solo con condizioni strette.** Non "cade": il mercato è validato (ci sono molti ottimizzatori elencati per l'Italia [M5009], non tutti attivi come ottimizzatori in Italia (Centrica offre solo strutture di ricavo certo, M5009 r.115); la commissione del 3-10% è un dato generale di Sympower, non il prezzo di ognuno [N2006 r.161]) e il problema "quanto perde la mia batteria" ha dati pubblici per misurarlo [N2063]. Ma, con le prove raccolte:
- le batterie MACSE (26 GWh) le muove Terna e non comprano ottimizzazione [M5012, N2004];
- le batterie grandi in esercizio sono per oltre l'85% di Enel [N2027];
- il C&I tra 100 kWh e 1 MWh sono 628 sistemi (693 sopra 100 kWh) e circa 1 M€/anno di arbitraggio lordo in tutta Italia [N2001, calcolo];
- il modello "percentuale del ricavo in più" rende da 1 a circa 17 volte meno del semplice fare l'ottimizzatore [calcolo];
- gli ottimizzatori vincono con track record, garanzie e bilancio, che noi non abbiamo [N2051, N2038, N2005].

**Condizioni per farlo reggere:** (1) la prova 1 mostra uno scarto di almeno il 5% su più batterie; (2) i progetti merchant esclusi da MACSE si costruiscono davvero (almeno 3 GW al 2029); (3) un proprietario accetta un pilot fisso; (4) l'uso commerciale dei dati GME è permesso. La decisione su questo candidato resta a Mirko.

---

## Cosa non ho potuto verificare

- **Il miglioramento reale tra ottimizzatori in Italia:** le percentuali u (2-10%) e i punti di capture (2-10) del calcolo sono ipotesi; l'unico confronto per ottimizzatore trovato è australiano [N2033, N2034]. L'analisi Modo sulle 22 batterie italiane è dietro registrazione [N2028].
- **Requisiti BSP con Terna** (contratto, garanzie, taglia minima UVAZ): non trovati in pagine leggibili.
- **Condizioni d'uso dei dati pubblici GME** per un servizio commerciale: la pagina le richiama ma non le ho lette [N2063].
- **Prezzi di Entrix, Arbelos, Axpo, Optimize Energy, Suena, Volue:** non pubblici.
- **Se Enel e A2A ottimizzano in casa le batterie non MACSE:** deduzione, nessuna pagina letta lo dice.
- **Quanti proprietari indipendenti ci sono oggi** (numero esatto): ho solo "22 batterie, 1,6 GW" [N2028] e la quota Enel [N2027].
- **Le pagine di energy-storage.news** (contratti di tolling in Italia, scelta dell'ottimizzatore) erano bloccate (N2007-N2009); anche Rabobank (N2048) e DNV (N2058).
- **Il dato "UVAM 8-20 k€/MW/anno" e "EMS 2-8 k€/MWh/anno"** viene da un blog di un venditore con errori verificabili (N2055): non l'ho usato nei calcoli.
- **Le parole degli operatori nella tavola rotonda SolareB2B** (N2025) sono opinioni di venditori di hardware, non dati.
- **Se qualche proprietario pagherebbe**: lo dice solo una conversazione (serve il sì di Mirko).
