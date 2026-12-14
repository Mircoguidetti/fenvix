# U1 – Scarsità: risorse scarse o rincarate che bloccano interi settori (giro "OLIX da zero", 14/12/2026)

Ricercatore: Claude (sessione U1). Metodo: `istruzioni-giro-olix-da-zero.md` + `istruzioni-ricercatori.md`.
Niente memo, registro o altre schede letti. Unica informazione esterna al web: il CLAUDE.md dice che esiste
un'idea attiva "Java (oggetti caldi/freddi)"; non l'ho riproposta (vedi scarsità 1).

## Fonti

**Lette per intero (29):** U1001, U1002, U1004, U1005, U1006, U1007, U1009, U1011, U1012, U1013, U1014, U1015,
U1016, U1017, U1018, U1020, U1021, U1022, U1023, U1024, U1025, U1026, U1027, U1028, U1029, U1030, U1032, U1033,
U1034. File in `docs/ricerca-idee/fonti/U10xx-*.txt`.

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
| 1 | **Memoria DRAM/NAND per server** | DRAM convenzionale +58-63% t/t nel 2T26 [U1002], DRAM server +13-18% nel 3T26, offerta RDIMM 2027 solo +15-20% [U1001, U1002]. OVHcloud: RAM pagata 6× a giugno 2026 rispetto a giugno 2025, 9× a settembre, previsione 12× a inizio 2027; NVMe 7× [U1023, numeri del CEO]. Lead time DRAM >40 settimane [U1020]. VPS europei fino a +49% [U1021, venditore]. I CSP passano da moduli 96/128 GB a 32/64 GB [U1001]. | Ogni app che tiene tutto in RAM (heap Java, cache, DB in memoria) perché è stata scritta quando la RAM costava poco. | Tenere in RAM solo i dati caldi e spostare il resto (è l'idea Java già attiva). Esiste già il "memory tiering" di VMware VCF 9 per le VM [U1020] → per le VM è già una configurazione. |
| 2 | **Capacità di rete elettrica (connessione)** – USA | PJM: 8 anni per nuova generazione (RMI citata in U1004); Goldman: solo 50-60% dei data center previsti arriva in 2 anni [U1006]; Texas ha messo in pausa nuove connessioni grandi [U1006]. | Data center e grandi carichi che chiedono potenza "rigida" sul picco dell'anno. | Carico flessibile: scende nelle poche ore di stress (Duke: 76 GW liberi con 0,25% di ore di taglio, citato in U1004). Già occupato da Emerald AI (partner Nvidia e Digital Realty, U1004; soldi raccolti non verificati: pagina U1003 bloccata), GridCare (PGE +80 MW, U1006). |
| 3 | **Capacità di rete elettrica** – Olanda | 14.000 aziende in lista d'attesa per una connessione nuova o più grande (dic. 2025) + 8.600 per immettere [U1007]. Quasi tutti i ~3.800 parchi industriali sono in zone congestionate [U1017, venditore che cita TNO]. | Ogni azienda con un contratto di potenza individuale (GTV) dimensionato sul proprio picco. | **Contratto di gruppo (GTO)**: più aziende condividono un tetto comune e si coordinano. Obbligatorio per i gestori dal 1/1/2027 [U1009, U1034]. → Idea A. |
| 4 | **Trasformatori di potenza** | Deficit 30% (potenza) e 10% (distribuzione) nel 2025; 80% importati; domanda +116% dal 2019 [U1005]; attesa tipica 2-3 anni [U1006]. | Chiunque debba ampliare la connessione fisica. | Nessuna via software che tolga il trasformatore; il software può solo evitare di doverlo chiedere (idee A, C). |
| 5 | **Turbine a gas** | GE Vernova consegne nei primi anni 2030, arretrato >100 GW [U1006]. | Data center "off-grid". | Non software. |
| 6 | **Capacità di generazione PJM (prezzo)** | Asta 2027/28 al tetto 333,44 $/MW-giorno, 2028/29 al tetto 325 $; senza tetto 554,72 $ [U1014]; costo capacità ×5 rispetto al 2024/25 per un'azienda tipica [U1013, venditore]; mancano ~6,8 GW di riserva [U1013]. | Aziende C&I la cui bolletta capacità dipende dalla potenza nelle 5 ore di picco estive (PLC) [U1014, U1015]. | Ridurre il carico nelle 5 ore → PLC bassa. Esiste già (Enel, Voltus, avvisi 5CP gratuiti dei venditori) → Idea B. |
| 7 | **Connessioni per depositi di camion/bus elettrici** | Upgrade di rete di anni; PG&E Flex Connect ha fatto passare PepsiCo da 30 a 50 camion 18 mesi prima [U1011]. | Flotte che chiedono potenza sul caso peggiore. | Connessione flessibile + gestione ricarica → Idea C. |
| 8 | **Persone qualificate: edilizia/elettricisti** | ABC: mancano ~500.000 lavoratori edili (2024); EPRI: "vincolo vincolante" per i data center [U1006]. | Cantieri. | Non software. |
| 9 | **Persone qualificate: revisori dei permessi edilizi** | Le città perdono revisori esperti per pensionamento [U1025]; Honolulu: permessi bloccati per mesi o anni [U1025]. | Chi chiede un permesso e chi lo esamina. | Pre-controllo automatico delle domande (CivCheck: cicli di revisione da 3,4 a 1,4, 73→32,5 giorni su 19 vs 17 pratiche) [U1024] → Idea D. |
| 10 | **Persone qualificate: revisori contabili "senior" (3-5 anni)** | La carenza è nel mezzo (senior e manager), non tra i neoassunti; paga reale −3,7% 2021-24 [U1029]. | Studi di revisione. | Lavoro regolato e firmato da persone; risparmio non misurabile a percentuale. Scartata subito (vedi Parte 3). |
| 11 | **Ingegneri di rete / studi di connessione** | 2,4 TW di progetti in coda negli USA (dato Enverus) [U1026]; in Olanda i "netarchitecten" dei gestori sono sovraccarichi e i progetti di hub vengono ricalcolati più volte a mano [U1028]. | Sviluppatori di impianti, gestori di rete, hub. | Studio automatico. USA: già fatto da Pearl Street (comprata da Enverus, 2025) [U1026] → Idea F. Olanda: nessuno strumento integrato [U1028] → parte dell'idea A. |
| 12 | **CPU per server** | La carenza di CPU ha rallentato l'assemblaggio di server nel 2T26 [U1001]. | Chi compra server. | Non approfondita. |

Non ho cercato prove per acqua, banda, spazio, certificazioni: non le metto in tabella (non ho dati).

---

## Parte 2 – Idee

### Idea A – "Sistema operativo del gruppo" per energiehub olandesi con contratto di gruppo (GTO)

**Cosa vendiamo e a chi:** software che (1) da 24 mesi di dati al quarto d'ora calcola il tetto di gruppo
ottenibile e il risparmio, (2) divide in modo giusto il tetto e i costi tra le aziende, (3) prova al gestore di rete
che il tetto non viene superato; lo vendiamo al "groepsgemachtigde" (il rappresentante del gruppo) dei parchi
industriali olandesi in congestione.

**Le 5 caratteristiche OLIX**
1. **Grande collo di bottiglia – sì.** 14.000 aziende in lista d'attesa [U1007]; quasi tutti i parchi in congestione
   [U1017]; trasformatori in deficit [U1005].
2. **Architettura alternativa – sì.** Non si ottimizza il contratto individuale: lo si sostituisce. "L'individuale GTV
   decade" e diventa un GTV di gruppo [U1033]; il gestore fattura le componenti di potenza sul profilo netto del gruppo
   per quarto d'ora [U1034]. Esempio legale: con tetto di gruppo 800 kW, un'azienda che aveva 500 kW può usarne 650 se
   gli altri ne usano 150 [U1034].
3. **Vantaggio strutturale – sì.** Toglie la dipendenza dalla lista d'attesa: un nuovo membro che entra dentro il tetto
   esistente "non va in lista d'attesa" [U1033]. Limite: oltre il tetto di gruppo si torna in coda [U1034].
4. **Mercato grande – in parte.** ~480 iniziative con ~3.800 aziende, solo 8 GTO firmati a metà 2026, obiettivo 500 hub
   nel 2030 [U1028]. È validato (concorrenti con clienti, sussidi 166 M€ [U1017]) ma è un solo paese. Calcolo sotto.
5. **Nuova economia – sì.** Un parco può far crescere un'azienda senza aspettare anni il potenziamento della rete
   [U1009, U1034]; oggi l'alternativa è aspettare o installare batterie/generatori [U1007].

**Regola severa (perché la configurazione esistente non basta).** L'EMS di una singola azienda può mettere un tetto
alla propria potenza, ma non vede né comanda i vicini, non sa dividere i costi e non può produrre la prova di gruppo
che il gestore chiede prima di firmare e a ogni modifica [U1034, art. 7.8-7.10 Systeemcode]. RVO scrive che il
processo "è ancora in gran parte manuale" e dipende da "un gruppo limitato di esperti", che gli strumenti sono
"frammentati" e che i gestori non sanno se gli hub rispettano i patti "in modo verificabile" [U1028]. Questo non si
risolve con un'impostazione di Linux/Kubernetes o del software del cliente.
*Avvocato del diavolo:* esiste già una piattaforma aperta (Energy Hub Platform del progetto EIGEN, messa a
disposizione di tutti i fornitori, U1030), quindi la parte "controllo in tempo reale" potrebbe essere una
configurazione di quella. *Difesa:* EIGEN stessa prevede che i fornitori aggiungano moduli proprietari di
"previsioni, mercato, liquidazione" [U1030]: proprio la parte calcolo-tetto + divisione dei costi + prova di
conformità che proponiamo. Non l'ho verificato con un utente reale.

**(1) Chi lo vende già.** Energy Hub Platform (SEP, ENTRNCE, Firan; aperta) [U1030]; Withthegrid con il gateway
Teleport (hub Pannenweg, 20 aziende) [U1017]; Lyv, Joulz, Kersten/Motus (open source) citati nei risultati di
ricerca ma pagine non lette o vuote (U1032 vuota, U1031 404) → non verificato. Prezzi: nessuno pubblico trovato.
Soldi raccolti: non trovati. Un banco di prova nazionale per gli EMS collettivi (2,7 M€) parte ad Arnhem [U1018]:
segno che la domanda c'è e che servirà superare un test.

**(2) I clienti se lo fanno in casa?** I parchi sono gruppi di PMI: non hanno ingegneri software. Pannenweg ha
scelto due fornitori separati (hardware e software) per non dipendere da uno solo [U1016]. Nessun caso di hub che si
scrive il software trovato.

**(3) Chi paga e quanto.** Firma il groepsgemachtigde per conto delle aziende [U1034]. Si conta solo il risparmio
sulle voci di potenza (kW contratto 2,29 + kW max 3,57 €/kW/mese, Liander MS 2026 [U1022]); hub di 20 aziende
[U1016] da 400 kW ciascuna (ipotesi). Programma `calcoli/U1_gto_risparmio.py`, rifatto con somma esplicita in
`U1_gto_risparmio.awk` (risultati identici, `.out` e `_awk.out`):
- costo potenza oggi: 562.560 €/anno per hub;
- se il gestore applica il fattore di correzione 1,21 proposto nel 2024 [U1033] (**non verificato** che sia nel
  codice finale): il gruppo risparmia solo se il suo picco è sotto l'82,6% della somma dei picchi; con picco di gruppo
  al 60% → 154.141 €/anno (27%), fee 25% = 38.535 €/hub/anno; al 70% → 86.072 € (15%), fee 21.518 €;
- senza correzione: al 70% → 168.768 € (30%), fee 42.192 €;
- su 500 hub (obiettivo 2030): da 10,8 a 28 M€/anno di fee nelle ipotesi centrali.
Il valore più grande (crescere senza aspettare la rete) non l'ho contato: non ha un prezzo pubblico.

**(4) Difendibile contro "lo rifaccio con Claude e open source"?** In parte. Contro: la piattaforma EIGEN è aperta
[U1030]. A favore: (a) responsabilità solidale – ogni azienda risponde per l'intero danno se il gruppo sfora, e
sforamenti ripetuti possono far sospendere o perdere il diritto di trasporto [U1034]: chi firma vuole un fornitore
che ne risponde, non uno script; (b) se il gruppo affida la gestione a un terzo, questo deve passare un "processo di
riconoscimento" [U1033, proposta 2024; nel codice finale **non verificato**]; (c) la fiducia del gestore di rete.
Ostacoli per un fondatore solo: lingua olandese, vendita a gruppi di PMI, gateway hardware di terzi da integrare.

**Il modo diverso (stile OLIX):** i concorrenti vendono il "cervello" in tempo reale; noi partiremmo dalla parte che
oggi blocca gli hub prima ancora di nascere – il dimensionamento e la divisione giusta – e ci facciamo pagare sul
risparmio che si legge nella fattura del gestore (gruppo contro somma degli individuali).

**Prova che decide.** Su dati veri al quarto d'ora di aziende diverse: il picco di gruppo, dopo un coordinamento
semplice (spostare carichi flessibili di poche ore), scende sotto il 70% della somma dei picchi? Se sì il risparmio è
≥15% anche con la correzione 1,21. Costo zero; si fa su Linux 4 CPU/16 GB con un dataset aperto di carichi di edifici
commerciali (quale dataset usare: **non verificato**, da cercare). Seconda verifica a costo zero: leggere il testo
finale di Systeemcode e Tarievencode 2026 per sapere se il fattore 1,21 è rimasto.

**Esito: candidato forte** sul problema (collo di bottiglia provato, architettura nuova imposta per legge dal 2027,
risparmio misurabile in fattura), con due rischi da chiudere: il fattore 1,21 e l'accesso al mercato olandese per un
fondatore solo.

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
- **attenzione:** anche gli NVMe sono saliti 7× [U1023]: spostare i dati freddi su disco costa più di prima (rapporto
  €/GB RAM vs NVMe non calcolato: non ho i prezzi assoluti);
- la "configurazione esistente" da battere: memory tiering di VMware VCF 9 per le VM [U1020] (non per l'heap Java
  dentro la VM – questo è da verificare nell'idea Java, non qui).

**Esito: non valutato come idea nuova** (già attiva altrove).

---

### Idea F – Studi di connessione automatici (coda di 2,4 TW)

Pearl Street (SUGAR, analisi fino a 200 volte più veloci, >300 GW processati) è stata comprata da Enverus nel 2025
[U1026]. I clienti sono operatori di rete e grandi sviluppatori, con modelli di rete che un fondatore solo non ha
(che siano riservati: **non verificato**). Pagamento a percentuale del risparmio: non evidente.

**Esito: scartato** (concorrente già comprato da una società con 7.700 clienti [U1026]; nessun vantaggio chiaro).

---

## Ruolo: avvocato del diavolo, poi difensore (sintesi)

- *Contro A:* "È solo un mercato olandese, il fattore 1,21 può mangiarsi il risparmio, EIGEN è gratis."
  *Difesa:* il calcolo mostra risparmio anche con 1,21 se il picco di gruppo è <82,6% della somma; il valore
  principale (crescere fuori dalla lista d'attesa) non è nemmeno contato; EIGEN lascia ai fornitori proprio i moduli
  che proponiamo [U1030]; la responsabilità solidale [U1034] spinge a comprare da un fornitore.
- *Contro B:* "118.625 $/MW sono tanti soldi." *Difesa non riuscita:* i soldi ci sono, ma non trovo prove che la
  configurazione esistente non basti (U1014).
- *Contro C:* "PepsiCo ha risparmiato 1 M$." *Difesa non riuscita:* il CMS esistente già fa il tetto di sito (U1012).

## Cosa non ho potuto verificare

1. Se il fattore di correzione 1,21 [U1033, proposta 2024] è nel codice finale (Systeemcode/Tarievencode 2026).
2. Prezzi, clienti e soldi raccolti dei fornitori di EMS per hub (Lyv, Joulz, Kersten/Motus, Withthegrid): pagine non
   lette, vuote o con 404.
3. Se un terzo che gestisce un GTO deve davvero passare un "processo di riconoscimento" nel codice finale.
4. Quale dataset aperto al quarto d'ora usare per la prova gratis dell'idea A.
5. Se in Italia o in Belgio esiste un contratto di gruppo simile (Belgio: un documento Fluvius sulla
   "complementarità energetica" è comparso nelle ricerche ma non l'ho letto).
6. Valore in euro della capacità "sbloccata" per un'azienda in lista d'attesa (non trovato un prezzo pubblico).
7. Numeri di venditori non verificabili: Enel (costo ×5, 3.000 siti), Vistra (27% capacità), Withthegrid (3.800 parchi
   quasi tutti in congestione), OVHcloud (RAM 6×/9×/12×), Leaseweb (VPS +49%).
8. Ipotesi del calcolo A (400 kW per azienda, contratto = picco, fee 25%) e del calcolo B (PLC 3 MW, taglio 30%).
9. Le scarsità di acqua, banda, spazio e certificazioni: non cercate per mancanza di tempo.
