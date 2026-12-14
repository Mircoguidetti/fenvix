# U1 – Scarsità: risorse scarse o rincarate che bloccano interi settori (giro "OLIX da zero", 14/12/2026)

Ricercatore: Claude (sessione U1). Metodo: `istruzioni-giro-olix-da-zero.md` + `istruzioni-ricercatori.md`.
Niente memo, registro o altre schede letti. Unica informazione esterna al web: il CLAUDE.md dice che esiste
un'idea attiva "Java (oggetti caldi/freddi)"; non l'ho riproposta (vedi scarsità 1).

## Fonti

**Lette per intero (28):** U1001, U1002, U1004, U1005, U1006, U1007, U1009, U1011, U1012, U1013, U1014, U1015,
U1016, U1017, U1018, U1020, U1021, U1022, U1023, U1024, U1025, U1026, U1027, U1028, U1029, U1030, U1033, U1034.
File in `docs/ricerca-idee/fonti/U10xx-*.txt`. **Non utile (1):** U1032 (Joulz, reindirizzata a una pagina
generica quasi vuota; prima contata per errore tra le lette, rilievo U1-12).

**Fonti nuove per la risposta alla revisione (14/12/2026, `fonti/U50xx-*.txt`).** Lette per intero: U5001 (ACM,
elenco misure congestione, nov. 2026), U5002 (BCG via Consultancy.nl), U5010 (presentazione KOP Waterlaat).
Lette in parte (corpo dell'articolo o capitoli trovati con `grep`, menu saltati): U5005 (Ecorys, sintesi e tab. 4.1-4.2),
U5006 (CE Delft/Merosch, par. 3.4.8, tab. 3.12, allegato batterie), U5007, U5008, U5011, U5012, U5013, U5014, U5018
(RVO, responsabilità negli hub: sintesi, tabella misure, par. 7.2.5), U5019, U5020, U5024. Scaricate e non lette:
U5003 (Staatscourant 2025-42474), U5004 (geschil Fertilife-Stedin), U5009 (CE Delft vervolg). **Bloccate:** U5015
(piani Withthegrid, 404), U5016 (rivenditore Teleport, HTTP 000), U5017 (Rabobank GTO, 403). Fonti R50xx del
revisore usate: R5001, R5006, R5007, R5008, R5011, R5012, R5013. Dati per il calcolo B: `calcoli/dati_U1_kit/`
(KIT, Zenodo 3899018, CC-BY 4.0).

**Bloccate (5):** U1003 (datacenterdynamics, HTTP 403), U1008 (rabobank GTO, 403), U1010 (insidelines PJM, HTTP 000),
U1019 (stateline permessi AI, 403), U1031 (whitepaper Kersten, 404). Gli stessi fatti li ho cercati altrove
(U1004/U1006 per Emerald, U1033/U1034 per GTO, U1013/U1014 per PJM, U1024/U1025 per i permessi).

Note sulla qualità: U1013 (Enel), U1014 (Vistra), U1017 (Withthegrid), U1012 (scritto da Synop) e U1021 (Leaseweb)
sono venditori: i loro numeri sono "numeri del venditore". U1015 è un blog a pagamento letto solo nella parte
gratuita. U1032 (Joulz) ha reindirizzato a una pagina generica: quasi vuota.

---

## Parte 1 – Le scarsità trovate (con prove 2025-2026)

Per ognuna: chi dipende solo per come è costruito oggi il suo processo, e quale architettura software toglierebbe
la dipendenza.

| # | Risorsa scarsa / rincarata | Prova | Chi dipende "per costruzione" | Architettura che toglierebbe la dipendenza |
|---|---|---|---|---|
| 1 | **Memoria DRAM/NAND per server** | DRAM convenzionale +58-63% t/t nel 2T26 (previsione) [U1002 r.126-129], DRAM server +13-18% nel 3T26, offerta RDIMM 2027 solo +15-20% [U1001 r.5, r.129]. OVHcloud: RAM pagata 6× a giugno 2026 rispetto a giugno 2025, 9× a settembre, previsione 12× a inizio 2027 [U1023 r.212]; indice giugno 2026: memoria 604, SSD 323 [U1023 r.211]; NVMe 7×, data non indicata [U1023 r.216]. Numeri di Octave Klaba, fondatore, presidente e CEO di OVHcloud dal 20/10/2025 [U5024 r.125], su X, tradotti dalla piattaforma [U1023 r.209-210]. Lead time DRAM >40 settimane [U1020]. VPS europei fino a +49% [U1021, venditore]. I CSP passano da moduli 96/128 GB a 32/64 GB [U1001]. | Ogni app che tiene tutto in RAM (heap Java, cache, DB in memoria) perché è stata scritta quando la RAM costava poco. | Tenere in RAM solo i dati caldi e spostare il resto (è l'idea Java già attiva). Esiste già il "memory tiering" di VMware VCF 9 per le VM [U1020] → per le VM è già una configurazione. |
| 2 | **Capacità di rete elettrica (connessione)** – USA | PJM: 8 anni per nuova generazione (RMI citata in U1004); Goldman: solo 50-60% dei data center previsti arriva in 2 anni [U1006]; Texas ha messo in pausa nuove connessioni grandi [U1006]. | Data center e grandi carichi che chiedono potenza "rigida" sul picco dell'anno. | Carico flessibile: scende nelle poche ore di stress (Duke: 76 GW liberi con 0,25% di ore di taglio, citato in U1004). Già occupato da Emerald AI (partner Nvidia e Digital Realty, U1004; soldi raccolti non verificati: pagina U1003 bloccata), GridCare (PGE +80 MW, U1006). |
| 3 | **Capacità di rete elettrica** – Olanda | 14.000 aziende in lista d'attesa per una connessione nuova o più grande (dic. 2025) + 8.600 per immettere [U1007]. Quasi tutti i ~3.800 parchi industriali sono in zone congestionate [U1017, venditore che cita TNO]. | Ogni azienda con un contratto di potenza individuale (GTV) dimensionato sul proprio picco. | **Contratto di gruppo (GTO)**: più aziende condividono un tetto comune e si coordinano. Obbligatorio per i gestori dal 1/1/2027 [U1009, U1034]. → Idea A. |
| 4 | **Trasformatori di potenza** | Deficit 30% (potenza) e 10% (distribuzione) nel 2025; 80% importati; domanda +116% dal 2019 [U1005]; attesa tipica 2-3 anni [U1006]. | Chiunque debba ampliare la connessione fisica. | Nessuna via software che tolga il trasformatore; il software può solo evitare di doverlo chiedere (idee A, C). |
| 5 | **Turbine a gas** | GE Vernova consegne nei primi anni 2030, arretrato >100 GW [U1006]. | Data center "off-grid". | Non software. |
| 6 | **Capacità di generazione PJM (prezzo)** | Asta 2027/28 al tetto 333,44 $/MW-giorno, 2028/29 al tetto 325 $; senza tetto 554,72 $ [U1014]; costo capacità ×5 rispetto al 2024/25 per un'azienda tipica [U1013, venditore]; mancano ~6,8 GW di riserva [U1013]. | Aziende C&I la cui bolletta capacità dipende dalla potenza nelle 5 ore di picco estive (PLC) [U1014, U1015]. | Ridurre il carico nelle 5 ore → PLC bassa. Esiste già (Enel, Voltus, avvisi 5CP gratuiti dei venditori) → Idea B. |
| 7 | **Connessioni per depositi di camion/bus elettrici** | Upgrade di rete di anni; PG&E Flex Connect ha fatto passare PepsiCo da 30 a 50 camion 18 mesi prima [U1011]. | Flotte che chiedono potenza sul caso peggiore. | Connessione flessibile + gestione ricarica → Idea C. |
| 8 | **Persone qualificate: edilizia/elettricisti** | ABC: mancano ~500.000 lavoratori edili (2024); EPRI: "vincolo vincolante" per i data center [U1006]. | Cantieri. | Non software. |
| 9 | **Persone qualificate: revisori dei permessi edilizi** | Le città perdono revisori esperti per pensionamento [U1025]; Honolulu: permessi bloccati per mesi o anni [U1025]. | Chi chiede un permesso e chi lo esamina. | Pre-controllo automatico delle domande (CivCheck: cicli di revisione da 3,4 a 1,4, 73→32,5 giorni su 19 vs 17 pratiche) [U1024] → Idea D. |
| 10 | **Persone qualificate: revisori contabili "senior" (3-5 anni)** | La carenza è nel mezzo (senior e manager), non tra i neoassunti; paga reale −3,7% 2021-24 [U1029]. | Studi di revisione. | Lavoro regolato e firmato da persone; risparmio non misurabile a percentuale. Scartata subito (vedi Parte 3). |
| 11 | **Ingegneri di rete / studi di connessione** | 2,4 TW di progetti in coda negli USA (dato Enverus) [U1026]; in Olanda i "netarchitecten" dei gestori sono sovraccarichi e i progetti di hub vengono ricalcolati più volte a mano [U1028]. | Sviluppatori di impianti, gestori di rete, hub. | Studio automatico. USA: già fatto da Pearl Street (comprata da Enverus, 2025) [U1026] → Idea F. Olanda: processo "in gran parte manuale" [U1028 r.177-191]; RVO propone una "integrale toolketen" pubblica [U1028 r.345-372] e QuoMare ha fatto per RVO un Energy Hub Optimizer [U5013 r.27] (corretto: prima scrivevo "nessuno strumento integrato") → parte dell'idea A. |
| 12 | **CPU per server** | La carenza di CPU ha rallentato l'assemblaggio di server nel 2T26 [U1001]. | Chi compra server. | Non approfondita. |

Non ho cercato prove per acqua, banda, spazio, certificazioni: non le metto in tabella (non ho dati).

---

## Parte 2 – Idee

### Idea A – "Sistema operativo del gruppo" per energiehub olandesi con contratto di gruppo (GTO)

*Sezione riscritta il 14/12/2026 dopo la revisione esterna (`revisione-U1-U3-giro1.md`); risposta punto per punto in
`risposta-revisione-U1-U3-giro1.md`.*

**Cosa vendiamo e a chi:** software di gruppo (c-EMS) che (1) da 24 mesi di dati al quarto d'ora calcola il tetto di
gruppo; (2) coordina i carichi spostabili perché il gruppo resti sotto un tetto **più basso** del suo picco naturale;
(3) usa i kW così liberati per far crescere un'azienda del gruppo o farne entrare una nuova senza chiedere capacità
nuova; (4) divide tetto e costi con regole scritte; (5) dà al gestore la prova che il tetto è rispettato. Lo vendiamo
al "groepsgemachtigde" dei parchi industriali olandesi in congestione.

**Le 5 caratteristiche OLIX**
1. **Grande collo di bottiglia – sì.** 14.000 aziende in lista d'attesa (dic. 2025) [U1007 r.113], oltre 15.000 a fine
   2025 [U5020 r.22]; in parti del Noord-Holland attese fino a 10 anni (annuncio TenneT/Liander, 19/12/2024)
   [U5019 r.41]; trasformatori in deficit [U1005].
2. **Architettura alternativa – in parte** (era "sì"). L'architettura nuova è il **contratto** di gruppo, creato
   dall'ACM e disponibile a tutti [R5001; U1034 r.101-111]; il nostro software è un c-EMS come quelli dei concorrenti.
3. **Vantaggio strutturale – in parte** (era "sì"). Il gestore: il GTO "non è una semplice via d'uscita per chi è in
   lista d'attesa", aiuta "in alcuni casi" [U1009 r.46]; la diversità che c'è già "non dà senza altro capacità in più",
   "il guadagno sta nell'uso più efficiente" della capacità comune [U1034 r.107, r.111]. Quindi la capacità per crescere
   viene dal **coordinamento**, non dalla firma. A Bergeijk il gestore chiedeva di cedere il 30-34% [R5011 r.303].
4. **Mercato grande – in parte.** ~480 iniziative con ~3.800 aziende, 8 GTO firmati a metà 2026, obiettivo 500 hub
   nel 2030 [U1028 r.76-80, r.94]; Kenter Groendus segue ~200 iniziative, 6-7 operative [R5007 r.32]. Un solo paese.
5. **Nuova economia – sì.** Un parco può far crescere un'azienda sotto il tetto comune invece di aspettare la rete o
   comprare una batteria (Liander FlexPlus: 300 kW in più chiedono una batteria da 600 kW / 2,4 MWh [U5008 r.29]).

**Regola severa (perché la configurazione esistente non basta).** "Firmare il GTO e basta" non esiste: la Netcode
(art. 7.1g) obbliga il gestore a verificare che il gruppo abbia "una metodica" per rispettare il Groeps-GTV, con
protocolli di avvio e di gestione e possibili audit [R5001 r.1165-1173]; nei contratti pilota l'EMS di gruppo deve
reagire in 10-15 secondi [U5018 r.1912, r.1977]; il gestore: serve "tecnologia, come un Community Energy Management
System" [U1009 r.42]; i gestori stessi: nei pilot riescono "i gruppi con hardware, software e sturing EMS giusti"
[R5001 r.4775-4777]. L'EMS di una singola azienda non vede i vicini. Questo non è un'impostazione di Linux/Kubernetes o
del software del cliente. **Ma** un c-EMS di gruppo lo vendono già altri (sotto): la regola severa passa contro la
"configurazione", non contro i concorrenti.
*Avvocato del diavolo:* EIGEN/Energy Hub Platform è aperta [U1030]; RVO propone di costruire una "integrale
toolketen" pubblica [U1028 r.345-372]; QuoMare ha fatto per RVO un Energy Hub Optimizer per il dimensionamento
[U5013 r.27-28]. *Difesa:* EIGEN lascia ai fornitori i moduli di "previsioni, mercato, liquidazione" [U1030 r.106];
la toolketen RVO è una proposta, non un prodotto (non verificato che esista).

**(1) Chi lo vende già** (prove di domanda, non motivi di scarto). Kenter Groendus: c-EMS fornito e gestito a Lage
Weide (5 aziende, da ~1,5 anni), ~200 iniziative seguite [R5007 r.32-34]. Tibo Energy: 6 M€ raccolti (seed 2025), EMS
su oltre 30 siti industriali, simulatore + EMS in tempo reale, "da una batteria a un EnergyHub intero" [U5014 r.90-100].
Withthegrid: 3,5 M€ (Move Energy, Rabobank, Nationaal Groenfonds), gateway Teleport, clienti Eneco, Vattenfall, Essent
[R5008 r.118-153]; Pannenweg (20 aziende) [U1017; U5012 r.25]. QuoMare (strumento di dimensionamento per RVO)
[U5013]. Alius (consulente, Bergeijk) [R5013 r.30-31; U5011 r.25]; Energy Freedom (partner a Bergeijk, ruolo non
verificato) [U5011 r.25]. **Prezzi: nessuno pubblico.** Tibo: nessun prezzo su G2 (risultato di ricerca, non
scaricato); pagina piani Withthegrid 404 [U5015]. Unico ordine di grandezza pubblico: stima CE Delft per RVO, costo
di un sistema di sturing 1-2 €/m²/anno chiesto ai fornitori [U5006 r.1412]; hub + GTO 10-20 €/MWh, con sturing
20-60 €/MWh [U5006 r.2024-2025] (costi stimati, non listini; per un hub medio 1.580 kW × 3.000 ore = 47-190 k€/anno
per la sola sturing [`U1_gto_fee_formula.out`]). Sussidi: EHUB 5-8,5 k€ per scan, fino a 42 k€ per studio
[R5006 r.32-33].

**(2) I clienti se lo fanno in casa?** I parchi sono gruppi di PMI; Pannenweg ha scelto due fornitori separati
(hardware e software) per poter cambiare EMS [U5012 r.42]. Nessun hub che si scrive il software trovato.

**(3) Chi paga e quanto – solo il valore che dipende dal nostro software.** Firma il groepsgemachtigde [U1034]. Il
risparmio "naturale" (picco di gruppo < somma dei picchi) **non** entra nella fee: lo ottiene il gruppo con il GTO e un
EMS qualsiasi [R5001 r.5646-5654]. Il fattore 1,21 **non c'è** nel codice finale [R5001 r.592, r.2020-2021,
r.5642-5677]; l'ACM rivaluterà i "vantaggi tariffari sproporzionati" entro 2 anni [R5001 r.5678-5684] (rischio
regolatorio sulla base tariffaria). Due metodi indipendenti:
- **Metodo A, formula con dati delle fonti** (`calcoli/U1_gto_fee_formula.py`, `.out`): rapporto naturale 0,826
  [U1033 r.269] o 0,95 (Bergeijk) [R5011 r.303]; il coordinamento toglie il 5,2% (atteso dai gestori con tariffe
  orarie) o il 7,1% (misurato TenneT 1a metà 2025) del picco [U5020 r.42-43]; 15,3% = obiettivo U1 (caso alto).
- **Metodo B, simulazione su profili veri** (`calcoli/U1_gto_fee_sim.py`, `.out`, `.csv`): 15 minuti, 20 aziende
  industriali tedesche (KIT, Zenodo 3899018, picco mediano 457 kW), 300 gruppi casuali di 8; coordinamento =
  carichi spostabili di 2 ore pari al 5-15% del picco (ipotesi). Rapporto naturale misurato: **0,856** annuo (p10 0,816,
  p90 0,893), **0,893** mensile: più vicino a Bergeijk "nauwelijks lager" che a 0,826.

| Hub medio delle fonti (7,9 aziende × 200 kW) | Metodo A | Metodo B |
|---|---|---|
| Risparmio naturale (NON nella fee) | 19.332 €/anno (0,826); 5.555 (0,95) | 12.882 €/anno |
| (1) Tariffa da coordinamento, €/hub/anno | 4.772-6.516 (5,2-7,1%) | 4.702 (5%) – 8.485 (10%) |
| Fee 25%, €/hub/anno | 1.193-1.629 | 1.175-2.121 |
| Fee × 500 hub, M€/anno | **0,60-0,81** | **0,59-1,06** |
| (2) kW liberati per crescere | 68-93 kW | 67-122 kW |
| Crescita al prezzo dei gestori 60 €/kW/anno [U5007 r.29], fee × 500 | 0,51-0,69 M€ | (0,50-0,92 M€, stesso prezzo) |
| Crescita al costo della batteria evitata 312-500 €/kW/anno [U5008 r.29; U5006 r.2439-2440], fee × 500 | fino a 4,2-5,8 M€ | 2,6-7,6 M€ |

Le voci (1) e (2) **non si sommano**: un kW liberato o abbassa la bolletta o fa crescere qualcuno. Con aziende da 400
kW i numeri raddoppiano (A e B: fee tariffaria 1,2-2,1 M€ su 500 hub, come il revisore). **Correzione:** i vecchi
"10,8-28 M€/anno" di U1 contavano anche il risparmio naturale e un hub di 20 × 400 kW: sulla base tariffaria sono 10-45
volte troppo alti. Il valore più grande è la **crescita** (2): vale 1,5-9 volte la tariffa per kW, ma non si legge in
fattura: per farsi pagare serve un contratto "per kW liberato", misurato come kW di aziende nuove o in crescita
ammesse sotto il tetto di gruppo [deduzione]. Il costo della batteria è lordo: non toglie il canone che Liander paga
per la metà ceduta (non pubblico) e il sussidio fino al 40% [U5008 r.34].

**(4) Difendibile contro "lo rifaccio con Claude e open source"?** Poco. Contro: EIGEN aperta [U1030]; la
"riconoscibilità" del terzo **non esiste** nel codice finale: basta una procura art. 3:60 BW, il gestore non può
chiedere altro [R5001 r.1028-1035, r.1045-1053] (era la difesa b: tolta). A favore: (a) responsabilità solidale e
senza tetto nei contratti pilota [U5018 r.44-50]; nei casi reali si copre con cooperativa + assicurazione (Rabobank,
Achmea, NN) [R5011 r.313-314], ma la fiducia nell'EMS incide su assicurabilità, premio e tetto chiesto dal gestore, e
la ripartizione della responsabilità "tra aziende e la parte EMS" è una delle misure proposte a RVO [U5018 r.246,
r.1934-1937]: l'EMS conta, ma la responsabilità non è un fossato nostro; (c) fiducia del gestore (protocolli e audit,
R5001 r.1167-1173). Ostacoli per un fondatore solo: lingua olandese, vendita a gruppi di PMI, hardware di terzi.

**Il modo diverso (stile OLIX):** il dimensionamento ha già concorrenti e sussidi (QuoMare, EHUB). Il modo diverso
possibile è farsi pagare sulla **capacità liberata** (kW di crescita ammessi sotto il tetto), che è il valore che
le aziende cercano [R5011 r.303, r.310-311; U5012 r.25; U1034 r.111], invece che sulla bolletta. Non verificato che
un gruppo accetti di pagare così.

**Prova che decide.** (1) Fatta in parte, gratis: metodo B su dati industriali tedeschi; manca il dato olandese di un
hub vero (Bergeijk: due fonti in contrasto, "nauwelijks lager" [R5011 r.303] contro "mai i picchi insieme"
[U5011 r.31]). (2) Quanto carico è davvero spostabile per 2 ore nelle PMI di un parco (la phi del metodo B): non
verificato; fonti indirette 5,2-7,1% [U5020]. (3) Se un gruppo paga per kW liberato: solo parlando con un hub (non
gratis). Il fattore 1,21 è chiuso: tolto [R5001 r.592].

**Esito: debole, regge con condizioni** (era "candidato forte"; cambio fatto con i dati sopra: fee tariffaria
0,6-1,1 M€/anno su 500 hub con due metodi). Condizioni per risalire: modello di prezzo sulla crescita (2,6-7,6 M€/anno
lordi se la batteria è l'alternativa) e prova su dati olandesi. Non è scartata: domanda provata, nessuna prova che
cada.

---

### Idea B – Taglio automatico della PLC (5 picchi estivi) per aziende in PJM

**Cosa vendiamo e a chi:** software che prevede le 5 ore di picco estive di PJM e abbassa da solo i carichi
spostabili dello stabilimento, pagato a percentuale del calo della quota capacità; a stabilimenti C&I in PJM.

**5 caratteristiche:** 1 sì (asta al tetto tre volte, riserva sotto obiettivo, U1013/U1014); 2 **no** (è
ottimizzazione sopra il contratto esistente, non un'architettura nuova); 3 in parte (abbassa una voce, non toglie la
dipendenza); 4 sì (Enel gestisce >3.000 siti in PJM, U1013; 7.017 MW di demand response nell'asta, U1013); 5 no.

**Regola severa:** gli avvisi 5CP li dà già gratis il venditore di energia (Vistra: email alle 9 con probabilità
Alta/Media/Bassa, U1014); il taglio dei carichi si configura nel BMS del cliente o con un aggregatore (Enel, Voltus,
U1013/U1014). Non trovo prove che la configurazione esistente non basti.

**(3) Chi paga e quanto** (`calcoli/U1_pjm_plc.py` e `.awk`): 325 $/MW-giorno × 365 = 118.625 $/MW-anno (uguale al
dato Enel, U1013); stabilimento con PLC 3 MW (ipotesi) e taglio 30% → ~107.000 $/anno, fee 25% ≈ 26.700 $; col dato
al dettaglio Enel (110.000 $/MW-anno) ≈ 24.750 $.

**(4) Difendibile:** poco; i dati PJM sono pubblici e i grandi aggregatori già pagano i clienti.

**Prova che decide:** previsione dei 5CP su dati pubblici PJM degli anni passati: quante ore di taglio servono per
prenderli tutti? Gratis, ma non cambia il giudizio sulla regola severa.

**Esito: candidato debole** – soldi veri e misurabili, ma non è OLIX: è uno strato di ottimizzazione e il mercato è
già servito da attori con migliaia di siti.

---

### Idea C – Controllore di "connessione flessibile" per depositi di flotte elettriche

**Cosa vendiamo e a chi:** software che fa rispettare a un deposito i limiti orari di una connessione flessibile
(PG&E Flex Connect e simili) per avere la potenza anni prima; a flotte USA/UK.

**5 caratteristiche:** 1 sì (upgrade di anni, U1011/U1012); 2 in parte (la connessione flessibile è una novità del
gestore, il software no); 3 sì per il cliente (PepsiCo 18 mesi prima, U1011); 4 sì (programmi utility da migliaia di
punti di ricarica, U1012); 5 in parte.

**Regola severa – non passa.** I software di gestione ricarica (CMS) già "gestiscono tetti di potenza del sito",
coordinano caricatori e batterie e rispondono a eventi di rete [U1012]; RMI dice che i limiti si fanno rispettare con
soluzioni "hardware o software" già in pilota da National Grid, SCE e PG&E [U1011]. Per il cliente è una
configurazione del CMS che ha già.

**Esito: scartato** (motivo: regola severa, prove U1011, U1012). Concorrenti citati: Synop (autore di U1012), Amply
(sponsor in U1012).

---

### Idea D – Pre-controllo automatico delle pratiche edilizie (carenza di revisori)

**Cosa vendiamo e a chi:** software che controlla una domanda di permesso contro le regole locali prima che arrivi al
revisore; a chi presenta molte pratiche (costruttori) o alle città.

**5 caratteristiche:** 1 sì per le città con arretrati (U1025); 2 sì (il controllo passa dalla persona alla macchina,
il revisore decide solo alla fine); 3 in parte; 4 in parte; 5 in parte.

**Fatti:** CivCheck a Honolulu: correzioni −67%, giorni 73 → 32,5, cicli 3,4 → 1,4, su 19 pratiche contro 17 (dati
della città, campione piccolo) [U1024]; tempo del revisore da 60-90 a 15-20 minuti per pratica [U1025]. Dal
1/9/2026 a Honolulu CivCheck diventa obbligatorio per le pratiche residenziali idonee (fonte: risultati di ricerca,
pagina non letta → non verificato).

**Contro per noi:** il compratore è la città (contratto, non percentuale); il risparmio per il costruttore è in giorni,
non in euro in fattura; le regole cambiano città per città; il concorrente è già scelto come obbligatorio.

**Esito: candidato debole** – il problema è vero ma il modello "percentuale del risparmio verificato" non si applica
bene.

---

### Idea E – Memoria DRAM (rimando all'idea Java esistente)

La memoria è la scarsità con le prove più forti di tutto il giro (Parte 1, riga 1). Non propongo un'idea nuova: il
CLAUDE.md dice che c'è già un'idea attiva (JVM con oggetti caldi/freddi). Dati utili per quell'idea, letti qui:
- prezzo RAM per un cloud europeo 6× in un anno, previsione 12× a inizio 2027 [U1023];
- i clienti stanno già comprando server con meno RAM (moduli da 32/64 GB invece di 96/128 GB) [U1001] e SHI consiglia
  "server con metà memoria nel 2026" [U1020] → chi usa meno RAM a parità di lavoro ha valore subito;
- **NVMe (corretto dopo la revisione):** conta il rapporto tra prezzo della RAM e prezzo del disco, non il prezzo del
  disco da solo. Con gli indici datati della stessa pagina (giugno 2026: RAM 604, SSD 323 [U1023 r.211]) la RAM è
  salita **1,87 volte più** del disco; con RAM 9× (settembre) e NVMe 7× (data non indicata, r.216) 1,29 volte
  [`calcoli/U1_ram_nvme_rapporto.out`]. Quindi spostare i dati freddi dalla RAM al disco vale **più** di prima: i dati
  **aiutano** l'idea Java. Unico caso contrario (0,86×): NVMe 7× già a giugno con RAM 6×, che contraddice l'indice SSD
  323 della riga 211 (non verificato quale dei due sia giusto). Prima scrivevo il contrario: era sbagliato;
- la "configurazione esistente" da battere: memory tiering di VMware VCF 9 per le VM [U1020] (non per l'heap Java
  dentro la VM – questo è da verificare nell'idea Java, non qui).

**Esito: non valutato come idea nuova** (già attiva altrove).

---

### Idea F – Studi di connessione automatici (coda di 2,4 TW)

Pearl Street (SUGAR, analisi fino a 200 volte più veloci, >300 GW processati) è stata comprata da Enverus nel 2025
[U1026]. I clienti sono operatori di rete e grandi sviluppatori, con modelli di rete che un fondatore solo non ha
(che siano riservati: **non verificato**). Pagamento a percentuale del risparmio: non evidente.

**Esito: debole / non approfondita** (era "scartato"; corretto dopo la revisione: un concorrente comprato prova la
domanda e non è motivo di scarto). Restano non verificati: accesso ai modelli di rete, pagamento a percentuale.

---

## Ruolo: avvocato del diavolo, poi difensore (sintesi)

- *Contro A (aggiornato):* "Il risparmio in bolletta che dipende dal software è piccolo, ci sono già 4-5 fornitori,
  EIGEN è aperta." *Difesa riuscita in parte:* il fattore 1,21 è stato tolto [R5001 r.592]; senza un EMS di gruppo il
  GTO non si firma [R5001 r.313-316, r.1165-1173; U5018 r.1912]; il valore della crescita è 1,5-9 volte quello della
  tariffa per kW [`U1_gto_fee_formula.out`, `U1_gto_fee_sim.out`]. *Difesa non riuscita:* sulla sola bolletta la
  fee vale 0,6-1,1 M€/anno su 500 hub con due metodi; la responsabilità solidale si copre con assicurazione, non con
  noi [R5011 r.313-314].
- *Contro B:* "118.625 $/MW sono tanti soldi." *Difesa non riuscita:* i soldi ci sono, ma non trovo prove che la
  configurazione esistente non basti (U1014).
- *Contro C:* "PepsiCo ha risparmiato 1 M$." *Difesa non riuscita:* il CMS esistente già fa il tetto di sito (U1012).

## Cosa non ho potuto verificare

1. (Chiuso) Il fattore 1,21 **non è** nel codice finale [R5001 r.592, r.5642-5677]. Aperto: la rivalutazione ACM
   entro 2 anni [R5001 r.5678-5684]; il testo dei protocolli di verifica (art. 7.1g, pubblicazione prevista entro
   1/7/2026 [R5001 r.318-321]) non trovato: non so se chiedono un EMS in modo esplicito.
2. Prezzi dei fornitori di c-EMS (Tibo, Withthegrid, Kenter Groendus, QuoMare, Alius): nessuno pubblico (U5015 404);
   solo la stima di costo CE Delft [U5006 r.1412, r.2024-2025]. Soldi raccolti: Tibo 6 M€ [U5014], Withthegrid
   3,5 M€ [R5008].
3. (Chiuso) Nessun "processo di riconoscimento": basta la procura art. 3:60 BW [R5001 r.1028-1035].
4. (In parte chiuso) Dataset usato: KIT, 50 aziende industriali tedesche al quarto d'ora (metodo B). Mancano dati
   olandesi di un hub vero e la quota reale di carico spostabile; Bergeijk ha due fonti in contrasto [R5011 r.303;
   U5011 r.31]; nessun hub pubblica il rapporto misurato.
5. Se in Italia o in Belgio esiste un contratto di gruppo simile (Belgio: un documento Fluvius sulla
   "complementarità energetica" è comparso nelle ricerche ma non l'ho letto).
6. Valore della capacità "sbloccata": trovati due riferimenti (60 €/kW/anno pagati dai gestori per flessibilità
   [U5007 r.29]; batteria FlexPlus 8 kWh per kW [U5008 r.29] × 312-500 €/kWh [U5006 r.2439]); non trovato il canone
   FlexPlus né un prezzo pagato da un'azienda per entrare in un gruppo. Penali per sforamento: nessun importo pubblico
   trovato; nelle zone in congestione il GTV non sale più dopo uno sforamento [U5001 r.424-432]; la probabilità di
   sforamento è giudicata "piccola" [U5018 r.31].
7. Numeri di venditori non verificabili: Enel (costo ×5, 3.000 siti), Vistra (27% capacità), Withthegrid (3.800 parchi
   quasi tutti in congestione), OVHcloud (RAM 6×/9×/12×), Leaseweb (VPS +49%).
8. Ipotesi del calcolo A (contratto = picco, fee 25%, quota spostabile 5-15%, aziende tedesche come proxy) e del
   calcolo B (PLC 3 MW, taglio 30%).
9. Le scarsità di acqua, banda, spazio e certificazioni: non cercate per mancanza di tempo.
