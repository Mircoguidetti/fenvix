# Tema V2 - Colli di bottiglia fisici fuori dai datacenter, aggirati col software

Data: 14/12/2026. Ricercatore: Claude (subagente). Ruolo: prima avvocato del diavolo, poi difensore.

**Aggiornata il 14/12/2026 dopo la revisione esterna** (`revisione-V-giro1.md`; risposta punto per punto in
`risposta-revisione-V-giro1.md`). Cambiano nell'idea 1: valore separato in "arriva firmando il GTO" e "dipende dal
nostro software"; hub d'esempio rifatto con i dati medi delle fonti; mercato degli studi rifatto dal fondo di 9,6 M€;
concorrenti aggiunti; esito da "candidato forte" a "debole, regge con condizioni" (dati e calcolo nella sezione (3)).
Nuovi calcoli: `calcoli/V2_correzioni.py` (`.out`), secondo modo `calcoli/V2_correzioni.awk` (`_awk.out`). Fonti
nuove o usate per la prima volta: R5001, R5007, R5008, R5011, R5013, R6001, R6004, R6005 (scaricate in altri giri o
dal revisore), V4003 e V4004 (provincia Noord-Brabant, scaricate ora).

## Pagine lette

**ID letti per intero (37):** V2002, V2003, V2004, V2005, V2007, V2008, V2009, V2010, V2011, V2012, V2013, V2014, V2016, V2017, V2018, V2019, V2020, V2021, V2022, V2023, V2024, V2025, V2027, V2028, V2029, V2030, V2031, V2032, V2033, V2034, V2035, V2036, V2037, V2038, V2039, V2040, V2042.

**Letta in gran parte (1):** V2026 (rapporto RACE2030, 1.507 righe). Ho letto il testo; alcune tabelle numeriche lunghe le ho filtrate.

**Totale:** 42 ID scaricati. 37 letti per intero, 1 letto in gran parte, 4 bloccati.

**Pagine bloccate (4):**
- V2001 evfleetworld: 403.
- V2006 fleetnews: 403.
- V2015 renewableenergyworld, intervista a Camus: 403.
- V2041 RVO stappenplan tools: 404.

Il primo tentativo su V2034 (gesetze-im-internet) è stato chiuso dal server. Ho riscaricato lo stesso testo di legge da lexetius.com.

**Nota sul metodo (dichiarata):** ho letto tutto a blocchi con `sed -n`. Su alcune pagine HTML lunghe ho prima tolto i menu e le righe vuote con `awk 'NF'`, `awk 'length>N'` o `grep -v`. Una pagina (V2029) l'ho salvata in un file temporaneo e poi letta con sed. `grep` l'ho usato solo dopo aver letto, per ritrovare i numeri esatti da mettere nei calcoli.

**Correzione dopo la revisione (rilievo V2-14, accettato):** un filtro `awk 'length>N'` toglie anche righe corte di testo, e non ho annotato su quali pagine l'ho usato. Quindi le 37 pagine sopra vanno lette come "**lette con filtri, non garantite per intero**", non come "lette per intero".

---

## Il collo trovato: l'allaccio alla rete elettrica

Gli altri colli suggeriti nell'incarico (trasformatori, porti, acqua, spazio) li tratto in fondo.

**Quanto è grande (2025-2026):**

- **Paesi Bassi**
  - A dicembre 2025, 14.000 aziende aspettano un allaccio nuovo o più grande [fonte: V2007].
  - Coda dei gestori regionali: 14.044 richieste, 9.131 MW. Altre 212 richieste sono da TenneT, per 38 GW [fonte: V2008].
  - Un piccolo allaccio richiede in media 44 settimane [fonte: V2008]. Per i grandi utenti si va da 26 a 52 settimane o più [fonte: V2029].
  - Per il potenziamento della rete Enexis indica attese di 5-10 anni [fonte: V2038].
- **Regno Unito**
  - A giugno 2025 la coda di prelievo era di 96 GW in trasmissione e 29 GW in distribuzione, +460% in 6 mesi [fonte: V2018].
  - Nei porti l'attesa arriva a 15 anni: un porto ha avuto come data il 2039 [fonte: V2031].
- **Stati Uniti**
  - La rete nega un allaccio anche se il limite verrebbe superato per una sola ora all'anno [fonte: V2003].
  - Un deposito di camion a Fresno aveva bisogno di 3,6 MW e ne aveva circa 1 MW garantito. Il potenziamento della rete era previsto per metà 2028 [fonte: V2002].
- **Germania**
  - Il contributo una tantum per allacciarsi (BKZ), nei valori 2026 citati, va da 108 a 154 €/kW. Tra il 2025 e il 2026 ci sono aumenti fino a +117 €/kW [fonte: V2013].

**L'architettura vecchia:** la rete dimensiona l'allaccio sul caso peggiore, cioè l'ora di picco più alta dell'anno, sito per sito [fonte: V2003].

**L'architettura nuova:** allacci non garantiti, a fasce orarie o di gruppo. Si dimensionano su profili misurati ogni quarto d'ora e su un carico che si può gestire.

Le regole per farlo esistono già, ma sono nuove:

- **Paesi Bassi** [fonte: V2029, V2009, V2030]:
  - diritto di trasporto completamente variabile, con tariffa circa -50%, per chi chiede capacità in un'area congestionata [fonte: V2029 r.157-167];
  - diritto tijdsduurgebonden, garantito per l'85% delle ore, **solo sulla rete di trasmissione (TenneT)** [fonte: V2029 r.173-180];
  - GTO (contratto di trasporto di gruppo), in vigore dal 01/01/2026; dal 2027 i gestori devono offrirlo;
  - cable pooling;
  - UIOLI ("usa o perdi") dal terzo trimestre 2026.
- **Germania:** §17(2b) EnWG. Il gestore *può* offrire un allaccio flessibile [fonte: V2034]. Bayernwerk lo fa con il BKZ ridotto del 70% [fonte: V2013, dato riportato da dvlp; non ho letto il listino].
- **Stati Uniti:**
  - PG&E FlexConnect: limiti orari comunicati il giorno prima [fonte: V2014];
  - la CPUC obbliga PG&E e SCE a offrire allacci flessibili [fonte: V2003].
- **Regno Unito:** allacci non garantiti, a rampa o a profilo [fonte: V2018, V2019].

**Prova che il collo è "soprattutto sulla carta":**

- Spectral ha creato una rete virtuale per un collettivo di aziende. Ha usato i generatori di riserva solo 2 volte in 2 anni. Il suo fondatore dice che le aziende sovrastimano il bisogno [fonte: V2011] (parole di un venditore).
- Il modello di RMI su circa 2.000 feeder PG&E: con 4 ore di spostamento dei carichi, il 60% dei feeder regge 10 camion elettrici in più [fonte: V2003].
- Un GTO fissa il limite collettivo "di solito" al 60-80% della somma delle capacità **contrattate** delle singole aziende, sulla base dei profili storici [fonte: V2010 r.143, numero di un venditore]. Casi reali: a Hapert le aziende cedono il 30-40% [fonte: R5011 r.302]; a Bergeijk il picco di gruppo è "nauwelijks lager" della somma dei picchi e il gruppo considera "onmogelijk" cedere il 30-35%; il 10% si discute [fonte: R5011 r.303, r.311]. Il 60-80% non è una regola generale.

---

## Idea 1 - Dossier automatico per allacci di gruppo e flessibili (GTO / energy hub)

**Cosa vendiamo e a chi:** un software che prende i dati ogni quarto d'ora di più aziende e calcola tre cose:
- il limite collettivo possibile;
- il contratto alternativo più adatto (variabile, a blocchi, CBC);
- il risparmio in kW e in euro.

Poi produce il dossier che il gestore di rete deve validare. Lo vendiamo a parchi d'impresa, gestori di hub ("hub-regisseur") e consulenti nei Paesi Bassi. In una fase successiva, in Germania (§17(2b)) e nel Regno Unito.

### Le 5 caratteristiche OLIX

1. **Collo grande: sì.**
   - 14.044 richieste per 9.131 MW in coda [fonte: V2008]; attese di 5-10 anni [fonte: V2038].
   - Circa 480 iniziative di hub, con circa 3.800 aziende; più della metà punta a un GTO [fonte: V2042].
2. **Architettura alternativa: sì, ma non è nostra.**
   - Si passa da "un allaccio garantito per ogni azienda, sul suo picco" a "un limite di gruppo sui profili reali".
   - Questa architettura l'ha creata l'ACM con il codice GTO ed è a disposizione di tutti [fonte: V2029 r.208-223]. Il limite di gruppo (groeps-GTV) lo **fissa il gestore** sommando i profili storici di 24 mesi [fonte: R5001 r.1226-1262]. Il nostro software sta sopra questa architettura: prepara dati, scenari e dossier.
3. **Vantaggio strutturale: in parte.**
   - Oggi il processo è manuale e fatto su misura, con consulenti tecnici e 10 passi [fonte: V2038].
   - Gli strumenti **esistono già** ("energiehub-scaninstrumenten en optimalisatiesoftware") ma sono "frammentati e poco collegati"; l'agenda nazionale chiede di automatizzare "scan → analisi → progetto → contratto → operazione" [fonte: V2042 r.178-188].
   - Per i contratti di limitazione di capacità in gruppo (CBC) "un contratto richiede spesso più di un anno" perché è fatto su misura [fonte: V2008 r.545-552]. **Corretto:** la frase riguarda i CBC, non il GTO.
   - Il vantaggio sta nella velocità e nel costo rispetto a un consulente. Non c'è una barriera tecnica forte (vedi punto 4).
4. **Mercato grande e già validato: in parte (piccolo per la parte software).**
   - Il pagamento c'è: lo Stato paga uno scan (contributo fisso 5.000-8.500 €) e il 70% di uno studio per un hub nuovo (25.000-42.000 €) o il 40% per un ampliamento (25.000-32.000 €) [fonte: V2039 r.77-78, r.89-90]. Fondo del giro 1/10/2026-1/5/2027: 9,6 M€ [fonte: V2039 r.34]. Programma intero 166 M€, obiettivo 500 hub nel 2030 [fonte: V2040 r.38]. La provincia Noord-Brabant ha un fondo proprio: 60.000 € per studio di fattibilità, 30 studi previsti [fonte: V4003 r.57-59; V4004 r.336-338, r.590].
   - Concorrenti: vedi (1); soldi raccolti, tutti numeri dei venditori.
   - La parte che può fare il software è **una tantum e piccola**: 2,3-4,0 M€ per giro di sussidio in tutti i Paesi Bassi (calcolo V2_correzioni, sezione (3)).
5. **Nuova economia: in parte (corretto).**
   - Il risparmio in bolletta (kW contrattuali e di picco) **arriva firmando il GTO**, non dal nostro software: il minor costo del gruppo "è la conseguenza del modo in cui si fissa il groeps-GTV" [fonte: R5001 r.5646-5653], e i kW ceduti tornano al gestore [fonte: R5011 r.301-302]. Una percentuale di quel risparmio **non è un "risparmio verificato" dovuto a noi**: il modello a percentuale qui non si applica, salvo dimostrare un groeps-GTV migliore grazie al dossier (vedi sotto, non verificato).
   - In Germania lo stesso vale per il BKZ ridotto: lo dà il gestore con l'allaccio flessibile [fonte: V2013].
   - Il modello "pilot a prezzo fisso" funziona: lo studio ha già un prezzo sovvenzionato.

### Regola severa: basta una configurazione di quello che il cliente ha già?

**Avvocato del diavolo:** sì, in parte. Il taglio del picco con una soglia fissa per *un* sito è già una configurazione:
- FENECON / OpenEMS (open source) ha una soglia statica impostata a mano [fonte: V2035];
- The Mobility House gestisce 4 caricatori sotto 250 A in un quadro da 400 A [fonte: V2005].

Un'idea "metto un limite al mio sito" quindi **non è OLIX**.

**Difensore:** il dossier di gruppo non è una configurazione, per quattro motivi.
- Mette insieme aziende diverse, con contatori e società di misura diverse. Servono deleghe per ogni EAN e più del 60% degli EAN con dati [fonte: V2038].
- Deve scegliere fra prodotti contrattuali nuovi che cambiano ogni pochi mesi (GTO+, CBC/CSC, A65, cable pooling) [fonte: V2029, V2042].
- Il gruppo ha un ruolo scritto nel codice: il groeps-GTV si fissa "in afstemming met de gemachtigde" del gruppo; il gemachtigde può opporsi al taglio dei picchi "non rappresentativi" **dimostrando** che sono essenziali, e può **documentare** i piani di crescita concreti entro 3 anni (potenza installata, piani di elettrificazione, prognosi) perché entrino nel limite [fonte: R5001 r.1273-1316]. Questo è lavoro di dati e documenti, che un software può preparare. Quanto vale in kW in più per il gruppo: non verificato.
- (Spostato all'idea 2: la frase "il gestore non sa se i patti sono rispettati e verificabili" [fonte: V2042 r.188-191] riguarda gli EMS in esercizio, non il dossier.)
- **Corretto:** avevo scritto "nessun EMS esistente produce il dossier". La fonte che citavo dice che strumenti di scan e ottimizzazione esistono già [fonte: V2042 r.178-181], e ce ne sono di concreti (vedi (1)): QuoMare Energy Hub Optimizer, Holontool, moduli Excel RVO, digital twin della provincia Brabant. Che nessuno produca **in automatico** il dossier per il gestore resta una [deduzione] non verificata. Nessuno di questi è una "configurazione" di un software che il cliente ha già: sono prodotti o servizi a parte, quindi la regola severa regge, ma lo spazio è affollato.

### (1) Chi lo vende già

Tutti i numeri qui sotto sono dei venditori.

- **Spectral**, software STELLAR: rete virtuale a Schiphol Trade Park, 2.104 MWh/anno [fonte: V2011].
- **ACC**: EMS in cloud per il GTO di Pannenweg, 14 aziende [fonte: V2010].
- **Withthegrid**: gateway Teleport in ogni sito [fonte: V2010].
- **Withthegrid**: oltre al gateway, ha raccolto **3,5 M€** (Move Energy, Rabobank, Nationaal Groenfonds); clienti dichiarati Eneco, Vattenfall, Essent [fonte: R5008].
- **Tibo Energy**: 6 M€ raccolti; più di 30 siti industriali; vende tramite installatori come Stantec [fonte: V2021].
- **QuoMare – Energy Hub Optimizer** (consulenza): modello di scenari per un collettivo (investimenti, interconnessioni, opwek, opslag, calore), fatto **su incarico di RVO e TKI Energie en Industrie**, provato su 12 aziende del porto di Amsterdam con i loro dati storici e il contratto [fonte: R6001]. È il concorrente più vicino alla fase "scan/studio" dell'idea 1.
- **Kenter Groendus**: EMS proprio, segue "zo'n 200 initiatieven", 6-7 operativi, tra cui Lage Weide (5 aziende) [fonte: R5007].
- **Alius** (consulente): ha guidato l'hub De Waterlaat di Bergeijk "van concept via ontwerp tot uitvoering en beheer" [fonte: R5013].
- **EIGEN – Energy Hub Platform** (Shared Energy Platform, ENTRNCE, Firan): piattaforma che coordina gli EMS delle aziende di un hub, "beschikbaar gesteld aan alle marktpartijen" [fonte: R6004]. Riguarda più l'idea 2 (operatività).
- **Strumenti pubblici o gratuiti**: Holontool (simulazione, gratuita, fase di ispirazione) [fonte: R6005 r.44-52; R6006]; **moduli Excel RVO** obbligatori per il sussidio: "Collectief gebruiksprofiel" (con i valori ogni quarto d'ora), "Maatregelenpakketten", "Plan van aanpak studie" [fonte: V2039 r.175-209]; digital twin con i dati di rete Enexis previsto negli studi della provincia Brabant [fonte: V4004 r.346-351].
- **Gridcog** (Londra): Serie A da 10 M$ guidata da ABB; più di 16.000 progetti modellati; Shell è cliente [fonte: V2036].
- **Eddy Grid**: 7,5 M€ raccolti; più di 500 MW gestiti [fonte: V2020]. **Corretto:** ottimizza e vende sul mercato l'energia di parchi solari, eolici e batterie [fonte: V2020 r.23]: non fa GTO, è un vicino, non un concorrente diretto.
- **Prezzi**: non pubblici, non verificati. Prezzi pubblici vicini: costo di uno studio dedotto dai limiti del sussidio, 35.714-60.000 € (hub nuovo) o 62.500-80.000 € (ampliamento) [deduzione da V2039 r.89-90]; la provincia Brabant mette 60.000 € per studio, di cui **50.000 per il processo e 10.000 per l'esperto tecnico / digital twin** [fonte: V4004 r.346-347]. Questa ripartizione è l'unico dato osservato sulla parte "tecnica" di uno studio.

### (2) I clienti se lo fanno in casa?

- Le singole aziende in genere no: il processo richiede un consulente tecnico [fonte: V2038].
- I gestori di rete fanno la validazione e i propri calcoli [fonte: V2038, V2042].
- Le aziende grandi a volte sì. Terawatt usa un EMS fatto in casa [fonte: V2003]; Lidl Paesi Bassi compra AmpEdge [fonte: V2014].
- **Rischio vero:** l'agenda nazionale propone una "toolketen" integrata e un punto unico di accesso agli strumenti, gestito dal settore pubblico e dai gestori [fonte: V2042]. Potrebbe diventare uno strumento gratuito. Potrebbe anche diventare uno standard di dati a cui collegarsi [deduzione]. **Corretto:** non è solo un rischio futuro: strumenti finanziati o gratuiti esistono già (QuoMare per RVO/TKI, Holontool, moduli RVO, EIGEN EHP; vedi (1)).
- **Rischio sul sussidio:** il sussidio EHUB **non** paga "i costi per avere inzicht nel consumo della propria azienda" né la "procesbegeleiding" [fonte: V2039 r.66-70]. Se un software di raccolta e analisi dei dati di consumo ricada in questa esclusione: non verificato.

### (3) Chi paga e quanto

Calcolo in `calcoli/V2_capacita_evitata.py`, rifatto in `V2_capacita_evitata.awk`. Le due uscite coincidono. **Corretto:** quel secondo modo **non è indipendente** (stesse formule e stessi dati, scritti con cicli). Il secondo modo vero è in `V2_correzioni.awk` (caso osservato di Bergeijk; simulazione del fondo domanda per domanda). Le righe C ed E della tabella qui sotto sono superate dalla correzione che segue.

Cosa vendiamo e a chi (riga richiesta prima dei numeri): software di dimensionamento e dossier per allacci di gruppo e flessibili, ad aziende e parchi d'impresa in coda per la rete.

| Calcolo | Cosa si conta | Risultato |
|---|---|---|
| A | Valore di 1 kW di contratto non comprato, tariffa Liander 2026 [V2028] | 70,32 €/kW/anno in media tensione 136-2000 kW; 87,72 (50-136 kW); 122,76 (>2 MW) |
| B | Sito da 1 MW che passa al diritto completamente variabile (-50%) [V2029] | 35.160 €/anno [deduzione: il -50% l'ho applicato solo alle voci in kW] |
| C | Hub **ipotetico** di 10 aziende × 500 kW, con limite al 60-80% [V2010] | 1.000-2.000 kW liberati, che valgono 70.320-140.640 €/anno (**superato**: hub non osservato, valore del GTO e non nostro) |
| D | Germania, 1 MW con BKZ 2026 di 108-154 €/kW e -70% [V2013] | da 75.600 a 107.800 € risparmiati una volta sola |
| E | Studi per hub: 480 iniziative [V2042] × (scan + studio) [V2039] | 19,5-32,9 M€ una tantum (**superato**: il fondo limita a 13,7-24 M€ di spesa per giro, parte tecnica 2,3-4,0 M€) |

**Chi paga:**
- lo studio lo pagano il collettivo di aziende e lo Stato (70% per un hub nuovo, 40% per un ampliamento) o la provincia;
- il valore ricorrente (calcolo C) lo incassano le aziende, ma **arriva firmando il GTO**, non dal nostro software (vedi sotto).

**Correzione dopo la revisione (calcolo `V2_correzioni.py`, secondo modo `V2_correzioni.awk`).**

*Cosa si conta:* (a) il valore che arriva **firmando il GTO** (minor tariffa sui kW ceduti) — non è nostro; (b) il valore che **dipende dal nostro software** — la parte tecnica di uno studio, una tantum; (c) il mercato degli studi partendo dal fondo di 9,6 M€.

Prezzo di 1 kW ceduto (Liander 2026, MS 136-2000 kW) [V2028 r.125]: **27,48 €/kW/anno** se scende solo il kWcontract; **70,32** se scende anche il picco reale del gruppo (kWmax), che a Bergeijk è "nauwelijks lager" [R5011 r.303]. Nel gruppo le componenti kW si fatturano sul profilo netto del gruppo ogni 15 minuti [R5001 r.495-502].

(a) **Valore che arriva firmando il GTO** (non nostro):

| Hub | Dati | kW ceduti | €/anno per l'hub | €/anno per azienda |
|---|---|---|---|---|
| **Medio** (7,9 aziende × 200 kW = 1.583 kW) | 3.800/480 [V2042 r.76-77]; 2,8 MW/14 allacci [R5011 r.300, r.311] | 158-633 (taglio 10-40%) | **4.351-44.536** | 550-5.626 |
| **Favorevole** (14 × 200 kW = 2.800 kW, taglio 40%) | dimensione di Bergeijk/Pannenweg [R5011; V2010 r.138]; taglio di Hapert [R5011 r.302] | 1.120 | **30.778-78.758** | 2.198-5.626 |
| Bergeijk reale (2.800 kW), secondo modo | 10% accettabile, 30-34% chiesto da Enexis [R5011 r.303, r.311] | 280-952 | 7.694-66.945 | 550-4.782 |
| Vecchio esempio della scheda (10 × 500 kW) | **non osservato** | 2.000 | 54.960-140.640 | 5.496-14.064 |

Il caso medio vale **4-45 mila €/anno per hub**, cioè 0,5-5,6 mila € per azienda: coerente con il "financieel beperkt voordeel" detto dalle aziende di Bergeijk [R5011 r.310]. Anche il caso favorevole (31-79 mila €) sta sotto il mio vecchio esempio. Tutto questo lo dà il GTO a chiunque lo firmi; l'ACM può rivedere i "vantaggi tariffari sproporzionati" e chiede una valutazione entro 2 anni [R5001 r.2022-2031].

(b) **Valore che dipende dal nostro software** (una tantum per hub):
- costo di uno studio dedotto dai limiti del sussidio: 35.714-60.000 € (hub nuovo), 62.500-80.000 € (ampliamento) [V2039 r.89-90]; se scan e studio si chiedono insieme, la scan sta dentro il tetto dello studio [V2040 r.33];
- parte tecnica, con la ripartizione osservata in Brabant (10.000 su 60.000 = 16,7%) [V4004 r.346-347]: **6.000-10.000 € per hub nuovo**, 10.400-13.300 € per ampliamento. Con un'ipotesi più larga (10-30%): 3.600-24.000 €;
- ore e mesi risparmiati sul percorso fino al GTO, e un groeps-GTV meglio documentato (picchi essenziali, piani di crescita, R5001 r.1273-1316): valore reale ma **senza un dato**; non calcolato.

(c) **Mercato degli studi dal fondo di 9,6 M€** [V2039 r.34]:
- tutto in studi per hub nuovi: 229-384 hub, spesa totale 9,6/0,7 = **13,7 M€**; tutto in ampliamenti: 300-384 hub, 9,6/0,4 = **24,0 M€**; le sole scan non bastano a usare il fondo (1.129-1.920 scan contro 480 iniziative [V2042 r.76]);
- parte tecnica (quota Brabant): **2,3-4,0 M€ per giro**, in tutti i Paesi Bassi, una tantum;
- secondo modo (simulazione domanda per domanda in ordine di arrivo, mix ipotetico 40% scan / 45% studi nuovi / 15% ampliamenti; parte tecnica = numero di studi × 10.000 €): spesa 15,3-15,4 M€, parte tecnica **2,6 M€** [V2_correzioni_awk.out].
- Il vecchio "19,5-32,9 M€" contava tutte le 480 iniziative insieme e non il limite del fondo; lo ritiro. (Il revisore contava 50.500 €/hub sommando scan e studio: con la domanda unica il tetto resta 42.000 €.)

**Cosa non torna ancora:**
- Il valore più grande, cioè "poter crescere subito invece di aspettare 5-10 anni", non ha un prezzo pubblico, e comunque lo dà il GTO.
- Quanto del costo di uno studio sia davvero sostituibile dal software: ho un solo dato osservato (Brabant, 16,7%).
- I secondi modi usano in parte gli stessi dati (tariffa Liander, limiti del sussidio): metodo diverso, dati non del tutto indipendenti.

### (4) È difendibile contro "lo rifaccio con Claude e open source"?

**Debole.** La matematica è semplice: somma di profili ogni quarto d'ora e percentili. Le difese possibili sono queste, nessuna forte:
- un formato del dossier accettato dai gestori;
- la conoscenza delle regole di ogni gestore, che "cambiano per gestore" [fonte: V2042];
- l'accesso ai dati tramite deleghe EAN;
- i clienti già acquisiti.

**[deduzione]** Il fossato sarebbe l'accettazione da parte dei gestori, non il codice.

### Prova che decide

- **Tecnica (gratis, Linux senza KVM, 4 CPU, 16 GB):**
  - prendere profili di carico ogni quarto d'ora pubblici o sintetici;
  - costruire il calcolo del limite collettivo (come lo fa il gestore: 24 mesi, picchi, piani di crescita, R5001 r.1226-1316) e compilare in automatico i moduli RVO "Collectief gebruiksprofiel" e "Maatregelenpakketten" [V2039 r.175-197];
  - misurare **quante ore** servono a mano e col software per produrre gli stessi moduli. (Corretto: non serve "riprodurre il 60-80%", che è un numero di un venditore e lo fissa il gestore.)

  Richiede circa 1-2 giorni di lavoro. Non decide niente da sola.
- **Quella che decide davvero:**
  - chiedere a 3-5 hub-regisseur o consulenti se pagherebbero un dossier automatico;
  - chiedere a un gestore (Enexis o Liander) se accetterebbe il formato.

  Costa zero euro, ma richiede di contattare persone, quindi serve il "sì" di Mirko. Io non ho contattato nessuno.

### Esito: **debole, regge con condizioni** (prima: "candidato forte"; cambiato dopo la revisione)

**Perché cambio il verdetto (dato, fonte, calcolo):**
- il valore ricorrente che usavo (70-141 mila €/anno per hub) arriva firmando il GTO, non dal software [R5001 r.5646-5653; R5011 r.301-302]; nel caso medio vale comunque 4-45 mila €/anno per hub [V2_correzioni.out];
- quello che dipende dal software è una tantum: 6-10 mila € per hub nuovo (quota tecnica osservata in Brabant, V4004 r.346-347), **2,3-4,0 M€ per giro** in tutti i Paesi Bassi (2,6 M€ col secondo modo) [V2_correzioni.out, `_awk.out`];
- strumenti e consulenti per la stessa fase esistono già, anche pagati da RVO (QuoMare, R6001) o gratuiti (Holontool, moduli RVO).

**Perché non è scartata:** la domanda è provata (480 iniziative, 8 GTO firmati e decine in arrivo, V2042 r.76-80; due fondi pubblici, V2039 e V4003); nessuna fonte dice che cade; un concorrente prova la domanda.

**Come potrebbe salire a "forte" (da verificare, nessuno di questi è un dato):**
- vendere non lo studio ma il **dossier del gemachtigde** (picchi essenziali + piani di crescita, R5001 r.1273-1316), se si dimostra che porta più kW di groeps-GTV al gruppo: solo così una percentuale di un risparmio "nostro" avrebbe senso;
- legare l'idea 1 all'idea 2 (stessi dati, abbonamento ricorrente per hub);
- uscire dai Paesi Bassi (Germania §17(2b), Regno Unito), non contati qui.

**Condizioni (prova che decide):** 3-5 hub-regisseur o consulenti che dichiarano un prezzo per il dossier automatico, e un gestore che accetta il formato.

---

## Idea 2 - Software che fa rispettare il limite di gruppo (operatività del GTO)

**Cosa vendiamo e a chi:** un software che legge i contatori delle aziende di un hub e manda comandi di riduzione per non superare il limite collettivo. Lo vendiamo ai collettivi che hanno firmato un GTO.

### Le 5 caratteristiche OLIX

1. **Collo grande: sì.** Lo stesso dell'idea 1. In più: superare il limite di gruppo può avere conseguenze gravi [fonte: V2010], e i gestori non sanno se i patti sono rispettati [fonte: V2042].
2. **Architettura alternativa: sì.** Il controllo diventa collettivo invece che per sito.
3. **Vantaggio strutturale: no.**
   - Serve hardware in ogni sito: il gateway Teleport [fonte: V2010].
   - Arriveranno requisiti minimi nazionali per gli EMS degli hub: misura in tempo reale, distacco automatico, sicurezza informatica [fonte: V2042]. Sono una forma di certificazione.
4. **Mercato validato: in parte.** I GTO firmati sono 8 da dicembre 2025, con alcune decine in arrivo [fonte: V2042]. Il primo GTO con il kit di Invest-NL è stato firmato il 9/7/2026 [fonte: V2012].
5. **Nuova economia: in parte.** Abbonamento per hub.

### Regola severa

Qui la configurazione esistente va *quasi* bene. Gli EMS dei singoli siti (OpenEMS, FENECON) sanno già tagliare a una soglia [fonte: V2035]. Manca il coordinamento fra aziende, che oggi fanno ACC e Withthegrid [fonte: V2010].

### (1)-(4)

1. **Chi lo vende già:** ACC con Withthegrid (3,5 M€ raccolti, R5008) [V2010]; Spectral [V2011]; Tibo [V2021]; Kenter Groendus (EMS collettivo, Lage Weide, R5007); EIGEN Energy Hub Platform, aperta a tutti gli operatori di mercato [R6004]. (Eddy Grid tolto: non fa GTO, V2020 r.23.)
2. **In casa:** no per le PMI.
3. **Chi paga:** il collettivo. Il prezzo non è pubblico (non verificato).
4. **Difendibilità:** bassa sul codice. La responsabilità legale di un superamento è un rischio per un fondatore solo.

**Prova che decide:** simulare l'algoritmo di controllo su profili sintetici è gratis su Linux. Ma la prova vera richiede siti reali con un gateway, quindi hardware di terzi.

### Esito: **debole**

**Motivo:** richiede integrazione sul campo in ogni sito, responsabilità per i superamenti e requisiti EMS in arrivo. Ha senso solo come seconda fase dell'idea 1, perché gli stessi dati servono a entrambe.

---

## Idea 3 - Controller per depositi di camion e bus con allaccio flessibile (USA, FlexConnect / LCMS)

**Cosa vendiamo e a chi:** un software che riceve i limiti orari del gestore e regola la ricarica di un deposito. Lo vendiamo alle flotte elettriche in California.

### Le 5 caratteristiche OLIX

1. **Collo grande: sì.**
   - WattEV ha aperto circa 2 anni prima del potenziamento della rete [fonte: V2002].
   - PepsiCo ha avuto 1,5 MW in più 18 mesi prima, risparmiando circa 1 M$ di carburante [fonte: V2003].
2. **Architettura alternativa: sì.** Limiti orari dati il giorno prima invece di un allaccio sul caso peggiore [fonte: V2014].
3. **Vantaggio strutturale: no.**
   - Serve il protocollo IEEE 2030.5 CSIP più i test di PG&E. "Pochissimi venditori hanno completato i test" [fonte: V2014, numero del venditore].
   - Serve un controller in campo: "una scatola grande come una scatola da scarpe" [fonte: V2016].
4. **Mercato grande: no, per ora.** Cosa vendiamo e a chi: un controller software per depositi FlexConnect.
   - PG&E prevede 100 MW al 2031 [fonte: V2016]. A 3,6 MW per deposito [fonte: V2002] fanno circa 28 depositi.
   - ComEd prevede circa 240 MW, cioè circa 67 depositi (calcolo F).
5. **Nuova economia: in parte.**

### Regola severa

Il carico gestito sotto un limite (ALM) è già nei prodotti di ricarica (OCPP) [fonte: V2005]. Manca la parte che riceve i limiti dinamici in modo certificato. È una barriera di certificazione, non di idea.

### (1)-(4)

1. **Chi lo vende già:**
   - Ampcontrol: 10 M$ di Serie A; più di 20 flotte (WattEV, First Bus, Revel); cliente Lidl Paesi Bassi [fonte: V2017, V2014].
   - Camus: circa 29 M$, numero visto nei risultati di ricerca; pagina bloccata, non verificato [V2015].
2. **In casa:** Terawatt sì [fonte: V2003].
3. **Chi paga:** la flotta. "Chi paga i controlli è una questione aperta" [fonte: V2003].
4. **Difendibilità:** la certificazione è un piccolo fossato, ma costa tempo e test con PG&E.

**Prova che decide:** non si può fare gratis. Servono i test di PG&E.

### Esito: **debole**

**Motivo:** mercato contato piccolo (28-67 depositi), certificazione, controller in campo, concorrente già certificato.

---

## Idea 4 - Margine termico del trasformatore del cliente (IEC 60076-7) per aggiungere carichi senza cambiare trasformatore

**Cosa vendiamo e a chi:** un software che calcola quanto carico in più regge il trasformatore privato di un'azienda o di un deposito, per aggiungere caricatori senza comprarne uno nuovo.

### Le 5 caratteristiche OLIX

1. **Collo grande: in parte.**
   - Nel 2025 mancano il 30% dei trasformatori di potenza e il 10% di quelli di distribuzione [fonte: V2004].
   - Prezzi: +77% per quelli di potenza dal 2019, fino a +95% per alcuni di distribuzione [fonte: V2025].
   - Però per quelli di distribuzione i tempi di consegna sono scesi a circa 30 settimane, contro un picco di oltre 100 nel 2023 [fonte: V2024]. Un intermediario dice "non c'è carenza", con consegna in 12-14 mesi [fonte: V2025]. Le fonti si contraddicono.
2. **Architettura alternativa: sì.**
   - Un trasformatore da 1 MVA già usato al 25-50% dal carico esistente (non EV) regge 4 caricatori da 250 kW senza invecchiamento accelerato [fonte: V2026 r.919-926, r.953-957: "existing non-EV load utilisation"]. (Verificato di nuovo dopo la revisione: il 25-50% è l'utilizzo del trasformatore.)
   - Il controllo via OCPP consegna il 92% dell'energia [fonte: V2026].
3. **Vantaggio strutturale: no.**
   - Se non si chiede di superare la potenza di targa, il costruttore "may fit bushings which are rated at 120%" [fonte: V2027 r.82]: i passanti **possono** reggere solo il 120%. (Corretto "spesso" in "possono": la fonte non dice quanto spesso.)
   - Servono sensori, con un costo di monitoraggio di 10-20 mila dollari neozelandesi (NZ$) [fonte: V2027].
   - Lo studio chiede una prova sul campo [fonte: V2026].
4. **Mercato validato: no.** Non ho trovato aziende che lo vendano ai privati con soldi e clienti. Ricerca limitata, non verificato.
5. **Nuova economia: in parte.** Si guadagnerebbe sul trasformatore non comprato.

### Regola severa

Il calcolo IEC 60076-7 è pubblico. Il vero limite spesso è l'allaccio alla rete, non il trasformatore privato [deduzione da V2003, V2008]. Aggiungere margine sul trasformatore non serve se il gestore non dà i kW.

### (1)-(4)

1. **Chi lo vende già:** non trovato.
2. **In casa:** le utility lo studiano: Essential Energy, Northpower [fonte: V2026, V2027].
3. **Chi paga:** non verificato.
4. **Difendibilità:** bassa. La norma è pubblica e c'è la responsabilità se il trasformatore si guasta.

**Prova che decide:** il modello termico si può costruire gratis su Linux. Ma serve un trasformatore vero con sensori.

### Esito: **debole**

---

## Colli scartati o assorbiti

- **Porti: scartato come collo a sé.**
  - La congestione delle navi a Rotterdam e Anversa viene da scioperi, livello basso del Reno e chiatte [fonte: V2033, venditore]. Il software di un fondatore solo non la aggira.
  - Il collo elettrico dei porti è reale. Dover ha 8 MW contro un picco potenziale di 160 MW [fonte: V2032]. Le attese arrivano a 15 anni [fonte: V2031].
  - Però serve fornitura garantita 24 ore su 24 [fonte: V2032], quindi l'allaccio flessibile è solo un ponte. La parte software ricade nell'idea 1.
- **Trasformatori come collo di rete (lato gestore): scartato per noi.** Lo risolvono i gestori comprando hardware. Il lato del cliente è l'idea 4.
- **Datacenter e allaccio flessibile (GridCARE 64 M$ [V2022], Camus [V2015]):** fuori tema, perché il tema chiede colli fuori dai datacenter.

---

## Cosa non ho potuto verificare

- **Pagine bloccate:** V2001, V2006, V2015, V2041. I numeri su Camus (circa 29 M$) e "18-36 mesi per un deposito nel Regno Unito" vengono solo dai riassunti del motore di ricerca. Non verificati.
- **Bayernwerk -70% BKZ:** riportato da dvlp [V2013]. Il listino Bayernwerk non l'ho letto.
- **Tariffe in un GTO:** ora verificato sul codice ACM: le componenti kWcontract e kWmax si applicano al profilo netto del gruppo ogni 15 minuti; il kWh resta per allaccio [fonte: R5001 r.490-502].
- **Il -50% del diritto variabile:** non ho verificato se vale su tutta la tariffa di trasporto o solo sulle voci in kW. Ho usato solo le voci in kW.
- **Dimensioni di un hub reale:** **corretto**, i dati c'erano: 7,9 aziende per iniziativa (V2042 r.76-77, una mia fonte), ~200 kW per allaccio a Bergeijk (R5011 r.300, r.311), 5 aziende a Lage Weide (R5007), 5→12 a Hapert (R5011 r.299-302), 14 a Pannenweg (V2010 r.138). R5011 non l'avevo letta (era di un altro giro). Il kW medio per azienda viene da un solo hub (Bergeijk): non verificato come media nazionale.
- **Quanti kW in più di groeps-GTV** porta un dossier del gemachtigde ben fatto (picchi essenziali, piani di crescita): nessun dato.
- **Se il software di raccolta dati ricade nei costi esclusi dal sussidio** (V2039 r.66-70): non verificato.
- **Fasce della scan in conflitto:** RVO dice ≤5 / ≥6 aziende [V2039 r.77-78], Solar Magazine ≤4 / ≥5 partner [V2040 r.32]. Vale la pagina RVO (fonte primaria), ma il conflitto resta.
- **Prezzi dei concorrenti:** non trovati, non pubblici. Spectral, ACC, Tibo, Eddy Grid, Gridcog.
- **Quota software negli studi:** un solo dato osservato: in Brabant 10.000 € su 60.000 per l'esperto tecnico / digital twin [V4004 r.346-347]. Nessun dato per gli studi EHUB.
- **Se un gestore accetterebbe un dossier automatico:** non verificato. Richiede contatti, che non ho fatto.
- **Strumento nazionale:** non so se diventerà gratuito o se sarà fatto da privati [V2042].
- **Acqua e spazio:** non studiati per mancanza di tempo. Restano aperti.
- **Magazzini frigo e pompe di calore:** non ho cercato fonti specifiche. Il collo è lo stesso allaccio e ricadrebbero nell'idea 1 [deduzione].
- **Calcolo F:** Python arrotonda (28 e 67 depositi), awk tronca (27 e 66). La differenza viene dall'arrotondamento, non da un errore.
- **Memo interni:** non li ho letti, come da istruzioni. Non so se l'idea 1 sia già nei memo.
