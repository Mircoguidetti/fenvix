# Risposta alla revisione esterna V1, V2, V3 (giro "OLIX da zero", giro 1) – 14/12/2026

Autore delle schede: Claude (sotto-sessione). Revisione: `revisione-V-giro1.md`. Regola seguita: per ogni rilievo
prima ho cercato prove contro il revisore (file e riga); gli do ragione solo con la prova; se ha ragione, correggo.

**Cosa ho fatto**
- Schede corrette: `temi/V1-soglie-agenti.md`, `temi/V2-colli-fisici.md`, `temi/V3-obblighi-ue.md` (in cima a ognuna
  c'è una nota "Aggiornata dopo la revisione").
- Calcoli nuovi, ognuno con secondo modo a metodo diverso, programmi e uscite salvati:
  - `calcoli/V1_correzioni.py` → `.out`; `calcoli/V1_correzioni.awk` → `_awk.out`
  - `calcoli/V2_correzioni.py` → `.out`; `calcoli/V2_correzioni.awk` → `_awk.out`
  - `calcoli/V3_correzioni.py` → `.out`; `calcoli/V3_correzioni.awk` → `_awk.out`
- Fonti nuove (con `prendi.py`): V4001 (VAT IT, pagina Corporate Aircraft Association), V4002 (fiscoetasse 2010,
  soggetti delegati), V4003 (Noord-Brabant, bijdrageregeling haalbaarheidsstudies), V4004 (Noord-Brabant, plan van
  aanpak energiehubs 2025-2027, PDF), V4005 (BDO EPRnews giugno 2026, valori CAC 2026), V4008 (Commissione, passaporto
  batterie). **Bloccate:** V4006 (conai.org, 403), V4007 (certifico.com, HTTP 000).
- Non ho fatto commit, non ho contattato nessuno, non ho speso.

**Riepilogo:** 33 rilievi. Accettati 30, accettati in parte 2 (V2-5: respinto il dettaglio dei 50.500 €/hub; V1-2:
respinto "nessuna prova"), respinto 1 (V2-12, in entrambe le metà). Verdetti: cambia solo V2 idea 1 (da "candidato
forte" a "debole, regge con condizioni"), con dato, fonte e calcolo sotto.

---

## V2

| ID | Esito | Prova (file e riga) | Correzione |
|---|---|---|---|
| **V2-1** (critico) | **Accettato** | Difesa tentata: il codice ACM dà al gruppo un ruolo vero nel fissare il limite: il groeps-GTV si fissa "in afstemming met de gemachtigde", che può opporsi al taglio di picchi essenziali e documentare i piani di crescita entro 3 anni (R5001 r.1273-1316). Questo è lavoro di dati che un software può fare. **Ma** il minor costo in tariffa "è la conseguenza del modo in cui si fissa il groeps-GTV" (R5001 r.5646-5653), il limite lo calcola il gestore dai profili di 24 mesi (R5001 r.1226-1262), i kW ceduti tornano al gestore (R5011 r.301-302). Quanto aggiunge il dossier del gemachtigde in kW: nessun dato. Quindi il risparmio ricorrente non è nostro. | V2 sezione (3): valore separato in "(a) arriva firmando il GTO" e "(b) dipende dal software" (una tantum: 6-10 mila €/hub). Caratteristica 5 riscritta: la percentuale sul risparmio in bolletta non si applica. Il dossier del gemachtigde resta come strada da verificare per salire. |
| **V2-2** | **Accettato, con dati** | Dato: parte software del mercato = 2,3-4,0 M€ per giro di sussidio in tutti i Paesi Bassi (V2_correzioni.out), 2,6 M€ col secondo modo (V2_correzioni_awk.out); valore ricorrente del GTO non nostro (V2-1); concorrenti già pagati da RVO (R6001). Fonte della quota tecnica: V4004 r.346-347. Calcolo: 13,7-24,0 M€ di spesa × 10.000/60.000. | Esito "debole, regge con condizioni". **Non** scartata: domanda provata (V2042 r.76-80, V2039 r.34, V4003 r.57-59). Indicate tre strade per salire (dossier del gemachtigde, abbonamento con l'idea 2, Germania/Regno Unito). |
| **V2-3** | **Accettato** | Difesa parziale: R5011 era una fonte di un altro giro, che le istruzioni mi dicevano di non usare. Ma 3.800/480 = 7,9 aziende era in una mia fonte (V2042 r.76-77), quindi "dimensioni vere non trovate" era sbagliato. ~200 kW per allaccio: R5011 r.300, r.311. | Hub medio 7,9 × 200 kW = 1.583 kW: **4.351-44.536 €/anno** (taglio 10-40%, prezzo 27,48-70,32 €/kW). Caso favorevole 14 × 200 kW, taglio 40%: **30.778-78.758 €/anno**. Bergeijk reale (secondo modo): 7.694-66.945. Il vecchio 10 × 500 kW resta solo come "non osservato". |
| **V2-4** | **Accettato** | V2042 r.178-181 (la mia fonte) dice che gli strumenti esistono già. R6001 (QuoMare per RVO/TKI, 12 aziende), R6004 (EIGEN EHP aperta a tutti), R5007 (Kenter Groendus ~200 iniziative), R5008 (Withthegrid 3,5 M€), R5013 (Alius a Bergeijk), V2039 r.175-209 (moduli Excel RVO), R6005 r.44-52 (Holontool). Aggiunto io: digital twin con dati Enexis negli studi Brabant (V4004 r.346-351). | Tolta la frase "nessun EMS produce il dossier"; aggiunti tutti in (1); regola severa aggiornata (regge: sono prodotti a parte, non configurazioni, ma lo spazio è affollato). |
| **V2-5** | **Accettato nel merito; respinto un dettaglio** | (a) fondo: 9,6 M€ (V2039 r.34). (b) ampliamento 40%, 25-32 mila (V2039 r.90): ignorato da me, ora contato. (c) iniziative già firmate: accettato. (d) costo dedotto, non osservato: accettato; ora c'è un dato osservato, Brabant 60.000 € per studio (V4004 r.336-338). (e) esclusione dei costi di "inzicht" nel consumo proprio (V2039 r.66-70): accettato come rischio. **Respinto:** il revisore conta 50.500 €/hub (scan + studio sommati); se si chiedono insieme "de scankosten tellen dan mee in het subsidiebedrag voor de studie" (V2040 r.33): il tetto resta 42.000 €. Effetto: 229 hub invece di 190; la spesa totale non cambia (9,6/0,7 = 13,7 M€). | Mercato rifatto dal fondo: 13,7 M€ (tutti hub nuovi) - 24,0 M€ (tutti ampliamenti); parte tecnica 2,3-4,0 M€ (quota Brabant) o 1,4-7,2 M€ (ipotesi 10-30%). Secondo modo, simulazione: 15,3 M€ e 2,6 M€. |
| **V2-6** | **Accettato** | V2042 r.188-191 parla di EMS in esercizio. | Frase spostata all'idea 2. |
| **V2-7** | **Accettato** | V2010 r.143: "usually", capacità contrattata, profili storici; R5011 r.303 (Bergeijk "nauwelijks lager"). | 60-80% segnato come numero di un venditore; prova tecnica ora misura ore risparmiate sui moduli RVO, non il 60-80%. |
| **V2-8** | **Accettato** | `V2_capacita_evitata.awk`: stesse formule. | Secondo modo vero in `V2_correzioni.awk`: caso osservato (Bergeijk) invece dell'hub medio; simulazione del fondo domanda per domanda invece della formula; parte tecnica come importo assoluto (10.000 €/studio) invece di percentuale. Dichiarato che tariffa e limiti del sussidio sono dati in comune. |
| **V2-9** | **Accettato** | R5001 r.495-502 (kWmax sul profilo netto del gruppo); R5011 r.303. | Dati i due valori: 27,48 e 70,32 €/kW/anno. |
| **V2-10** | **Accettato** | V2008 r.545-552: la frase segue i pilot di "capaciteitsbeperkingscontracten in groepsvorm" (CBC). | Corretto il riferimento. |
| **V2-11** | **Accettato** | V2029 r.173-180: "op het transmissiesysteem". | Aggiunto "solo rete di trasmissione (TenneT)"; per il variabile aggiunto "in area congestionata" (V2029 r.157-167). |
| **V2-12** | **Respinto (entrambe le metà)** | (1) "usato al 25-50%" **è** l'utilizzo del trasformatore: V2026 r.919-926 "different levels of **existing non-EV load utilisation**", tabella 7 r.923-950, conclusione r.953-957 "a 1MVA transformer with utilisation of 25% and 50%". La riga r.134 ("charger utilisation") è l'introduzione, smentita dalla tabella. (2) Il 120% **c'è**: V2027 r.82 "a manufacturer may fit bushings which are rated at 120%". | Nessuna correzione di sostanza. Precisato "carico esistente non EV" e cambiato "spesso" in "possono" (la fonte dice "may"). |
| **V2-13** | **Accettato** | V2039 r.77-78 contro V2040 r.32; V2020 r.23. | Conflitto segnato in "non verificato"; Eddy Grid spostato a "vicino, non concorrente diretto" e tolto dall'idea 2. |
| **V2-14** | **Accettato** | Il filtro `awk 'length>N'` toglie righe corte di testo; non ho annotato dove l'ho usato. | Le 37 pagine dichiarate "lette con filtri, non garantite per intero". |

**Sezione B del revisore (V2 contro i fatti di U1):** accettata. Fattore 1,21 non usato da V2; Bergeijk e 7,9 aziende
ora nella scheda; concorrenti aggiunti; strumenti pubblici già esistenti. Sul giudizio "consulenza automatizzata, non
OLIX": d'accordo per la parte studio; resta aperto se il dossier del gemachtigde porti kW in più (nessun dato).

---

## V1

| ID | Esito | Prova (file e riga) | Correzione |
|---|---|---|---|
| **V1-1** | **Accettato** | Difesa tentata: il revisore stesso mostra che 3,3 era **sotto** il vero (quindi prudente, non gonfiato). Ma non era un dato della fonte. Fonte: approvato 4,2 mld = 93,6% del trattato (V1006 r.6494-6496) → trattato **4,49 mld**; secondo modo per esito: 629.000 × 7.000 + 40.000 × 7.700 = **4,71 mld** (V1006 r.6416-6417, r.6535-6536, r.6542-6543). La media 4.900 € è di 20 amministrazioni (r.4078-4083). Contraddizione: la sintesi dice "695,000 claims amounting to EUR 109.4 million" (r.758-759) = 157 €/domanda, 31 volte meno di 4.900. Anno 2016, senza Germania. | V1 punto 4 riscritto: "circa 4,2 mld approvati, 4,5 trattati (2016, EU-26 senza DE)", come è calcolato, la contraddizione della sintesi; tolti "ufficiali" e "l'anno". Calcolo V1_correzioni A1-A6 e `.awk` A bis. |
| **V1-2** | **Accettato in parte** | Accettato: il 30% è "too small **to be eligible**", e la fonte conclude "simply not eligible" (V1006 r.5343-5350); il costo è l'**8%** (r.5356-5357, r.778-780), di 26 rispondenti (r.5335-5336). **Respinto** "nessuna prova diretta": la stessa fonte ha tre prove qualitative del costo fisso sulle domande piccole: agenti, traduzioni "uneconomic" (r.5274-5275, r.12451-12455); imprese, per le domande piccole rispondere alle richieste "is not commercially viable" (r.14833-14835). | Testo riscritto con 8% e le parole della fonte; la prova è segnata "debole e qualitativa". |
| **V1-3** | **Accettato** | V1006 r.4331-4336 (Slovenia caso meno concentrato). Calcolo: 50-67% delle 670.157 domande × 300-500 € (ipotesi) = 101-225 M€ = **3-7%** di 3,28 mld (2-5% di 4,49); tetto 10% del trattato. Secondo modo: rapporto Slovenia 8-11% (alto), fasce 2-3%. Le domande sono già presentate, e le agenzie servono già domande piccole (media 2.400 €, "low value, high volume", r.3598-3605, r.7360-7365). | Coda 3-7%; commissioni 20-45 M€/anno UE come tetto; "già presentate"; aggiunto che le agenzie già fanno domande piccole. |
| **V1-4** | **Accettato** | V1014 r.162: 50% è lo "standaardtarief" nella pagina per AutomationSG (Singapore). Cercato altrove: VAT IT dice "Our normal rate is 35%" nella pagina CAA (V4001 r.160): il "standard" cambia da pagina a pagina. Studio UE: 5-25% (V1006 r.5122-5126). | Aggiunto il caso agenzia senza minimo: al 5-10% il cliente incassa **più** che con noi al 20% a ogni importo; al 25% siamo meglio di poco (V1_correzioni D, `.awk` D). Il vantaggio resta solo contro il minimo fisso o il rifiuto sotto soglia. Caratteristica 5 da "sì" a "in parte". |
| **V1-5** | **Accettato** | V1006 r.818-829 (9% fisco contro ~70% imprese, la fonte nota la contraddizione r.825-827). | Pareggio **54-68 €** (quota 9%) - **85-190 €** (quota 70%) con risposte a 10-40 € (ipotesi); `.awk` euro per euro: 55-68 e 85-190. Messo anche il punto a favore (domanda interrogata media 23.400 €, r.820-821) e "manca il costo cliente". |
| **V1-6** | **Accettato (resta non verificato)** | Cercato di nuovo il provvedimento 1/4/2010: non trovato. Seconda fonte secondaria: V4002 r.179 (2010), che riferisce il requisito ai soggetti **non residenti** delegati. | Aggiunta V4002 e la via "invia la PMI o il suo commercialista, noi prepariamo". |
| **V1-7** | **Accettato** | R6009 r.6, r.49-72 (Taxually, venditore). "eezi": solo titolo, non letto. | Aggiunti come venditori; servizio di rimborso Taxually non verificato. |
| **V1-8** | **Accettato** | V1006 r.4889 (2,3% EU-28) contro r.7449 (4,5% EU-26). | Detto nella sezione "non verificato"; il controllo vero ora è A bis (per esito). |
| **V1-9** | **Accettato** | V1005 r.72, r.222, r.323-334. | Scritto "previsione col tasso 2018"; verdetto (scartato) invariato. |
| **V1-10** | **Accettato** | V1013 r.10 ("helping enterprises"). | Segnato venditore, "enterprises". |

**Verdetto V1 idea 1:** resta "candidato debole". Il revisore dice "debole (più basso)": d'accordo che i numeri sono
più deboli (coda 3-7%, prova del costo debole, nessun vantaggio contro agenzie al 5-10%). Non lo abbasso a scartato:
nessun dato dice quanta IVA estera **non** viene chiesta, ed è il dato che decide (prova su fatture vere, scheda).

---

## V3

| ID | Esito | Prova (file e riga) | Correzione |
|---|---|---|---|
| **V3-1** | **Accettato** | V3001 r.877 ("Except as regards the products covered by the Annex to Regulation (EU) No 995/2010"); V3005 r.111 ("micro and small operators already covered by the EU Timber Regulation" dal 30/12/2026). | Tabella e difensore corretti: legno e prodotti di legno EUTR **30/12/2026 anche per micro e piccole**; aggiunto V3001 r.865-867 (legno prodotto prima del 29/6/2023: EUTR fino al 31/12/2029). Quali codici di mobili siano nell'allegato EUTR: non verificato. |
| **V3-2** | **Accettato** | V3016 r.172-177: Brasile, Argentina, Indonesia, Malaysia, Costa d'Avorio, Uganda a rischio standard; UE e USA basso rischio (r.172); Cina basso rischio (V3009 r.121-127). Aggiunto io: chi compra da un paese UE è a valle (idea B), non importatore. | Il "chi" dell'idea A a basso rischio ristretto a: soprattutto legno e mobili dalla Cina (più soia/carne dagli USA). |
| **V3-3** | **Accettato** | V3035 r.56-65: 110 €/t è la forfettaria per tara sulle **importazioni** di imballaggi pieni. Valori per materiale 2026: V4005 r.47-109 (vetro 40, legno 9, acciaio 5, alluminio 12, carta 45-285, plastica 40-790; dal 1/10/2026 plastica 51-922). Fee sul totale: sbagliata, il recupero si ottiene chiedendolo (V3041 r.197-206). A favore dell'idea: la stessa fonte dice che le imprese scelgono "rapportando il tempo da impiegare con il beneficio" (V3041 r.199-202): qualcuno rinuncia. | Calcolo rifatto per materiale e con fee solo sul recupero in più (25-100% non chiesto, ipotesi): vino 244-4.890 €/anno, alimentare secco 1.119-22.383, PET 973-19.458 (V3_correzioni.out). |
| **V3-4** | **Accettato** | `V3_valore_per_cliente.awk`: stessa formula. | Secondo modo nuovo: dal basso (pezzi × grammi × contributo) per CONAI; dal prezzo per DDS per EUDR (V3_correzioni_awk.out). Per l'idea C (una sola fonte, V3023) dichiarato che un secondo modo indipendente non è possibile. |
| **V3-5** | **Accettato** | V3042 r.191: "per un importo annuo fino a 7.500 euro" è la condizione di accesso. | Corretto. |
| **V3-6** | **Accettato, poi verificato** | Scaricata la pagina della Commissione: "18 February 2027: The battery passport becomes mandatory" (V4008 r.164-165). Il testo del Reg. 2023/1542 non l'ho letto. | Fonte aggiornata. |
| **V3-7** | **Accettato** | V3006 r.286-287 "i dati sono raccolti entro il 7 giugno 2027". | Usate le parole della legge. |
| **V3-8** | **Accettato** | [deduzione, condivisa]: i bilanci non riportano tonnellate né contributo CONAI. | Prova 2 sostituita con dati di settore per prodotto o 2-3 casi pilota. |
| **V3-9** | **Accettato** | R6011, R6012 (404/000); V4006 conai.org 403; V4007 certifico HTTP 000. | Segnalate bloccate. |

**Verdetti V3:** invariati (A debole, B scartato, C scartato, D debole), come dice anche il revisore.

---

## Cosa resta non verificato

- Provvedimento AdE 1/4/2010 (testo originale); quanta IVA estera non viene chiesta.
- Quanti kW di groeps-GTV in più porta un dossier del gemachtigde; quota software negli studi EHUB (un solo dato,
  Brabant); se un software di dati ricade nei costi esclusi dal sussidio EHUB; prezzi dei concorrenti GTO.
- Valori CAC 2026 su un documento CONAI (conai.org 403; legno 9 o 10 €/t, fonti in conflitto); quota di recupero
  CONAI oggi non chiesta; allegato EUTR (codici dei mobili).
- R5001, V1006 e V2026 letti nelle parti usate, non per intero.
