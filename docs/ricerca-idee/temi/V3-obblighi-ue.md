# V3 – Obblighi nuovi UE/Italia 2026-2028 (giro "OLIX da zero", 14/12/2026)

Ricercatore: Claude (sotto-agente). Metodo: `istruzioni-ricercatori.md` + `istruzioni-giro-olix-da-zero.md`.
Non ho letto memo, registro o altre schede.

**Aggiornata il 14/12/2026 dopo la revisione esterna** (`revisione-V-giro1.md`; risposta punto per punto in
`risposta-revisione-V-giro1.md`). Cambiano: scadenza EUDR per legno e mobili (30/12/2026 anche per micro e piccole),
paesi a rischio nell'idea A, contributi CONAI usati nell'idea D (per materiale 2026, non il forfait import), fee solo
sul recupero in più. Nuovi calcoli: `calcoli/V3_correzioni.py` (`.out`), secondo modo `calcoli/V3_correzioni.awk`
(`_awk.out`). Fonti nuove: V4005 (BDO EPRnews giugno 2026, valori CAC), V4008 (Commissione, passaporto batterie).
Bloccate ora: V4006 (conai.org, 403), V4007 (certifico, HTTP 000).

**Aggiornata di nuovo il 14/12/2026 dopo la revisione giro 2** (`revisione-V-giro2.md`; risposta in
`risposta-revisione-V-giro2.md`). Cambiano: idea D rifatta con i valori della plastica **in vigore dal 1/10/2026**
(304 e 856 €/t); secondo modo riconciliato per tonnellata; idea A con la **condizione** della DD semplificata per la
Cina (tutte le materie prime da aree a basso rischio) e due fonti nuove sul legno russo nelle filiere cinesi (RK005,
RK006, secondarie). Calcoli aggiornati: `calcoli/V3_correzioni.py` (`.out`), `V3_correzioni.awk` (`_awk.out`).

## Fonti

**Lette per intero (27):** V3001, V3002, V3003, V3005, V3009, V3011, V3012, V3013, V3014, V3015, V3016, V3017,
V3018, V3019, V3020, V3021, V3025, V3026, V3027, V3028, V3029, V3032, V3035, V3039, V3040, V3041, V3042.
(V3042 è contata, ma la parte utile è di 30 righe: il resto è menu del sito.)

**Lette in parte (2):**
- V3006 (D.Lgs. 96/2026, Gazzetta Ufficiale): letti per intero gli articoli 1-17; **non** lette le note redazionali in coda (testi di altre leggi riportati).
- V3023 (valutazione d'impatto della Commissione sulla trasparenza retributiva, 75.000 parole): letti solo i passaggi sui costi, trovati con una ricerca nel testo. **Questo non rispetta il metodo**, e lo dichiaro.

**Scaricate ma non lette:** V3007 (analisi CNDCEC del D.Lgs. 96/2026), V3031 (venditore Tracextech).

**Bloccate o vuote (11):** V3004 (HSF, 403), V3008 (relazione COM(2026)191, HTTP 000), V3010 (IISD, 403), V3022 (REFIT, 403), V3024, V3033, V3036, V3037, V3038 (tutte conai.org, 403), V3030 (SCA, HTTP 000), V3034 (Ipsoa, "Page expired").

Legenda: [fonte: ID] = fatto letto sulla pagina. "(venditore)" = numero di un venditore, non verificabile. [deduzione] = ragionamento mio. "non verificato" = non ho trovato una fonte leggibile.

---

## 0. Mappa degli obblighi (le domande del punto di partenza)

| Obbligo | Data certa sul testo legale | Aziende colpite | Note per noi |
|---|---|---|---|
| **EUDR** (deforestazione) | Si applica dal **30/12/2026**. Per micro e piccole imprese costituite entro il 31/12/2024 si applica dal **30/06/2027**, ma solo per i prodotti che non erano già coperti dall'EUTR [fonte: V3001 r.877, art. 38 nuovo]: per **legno e prodotti di legno dell'allegato EUTR** anche le micro e piccole partono il **30/12/2026** [fonte: V3005 r.111]. L'EUTR è abrogato dal 30/12/2026, ma resta fino al 31/12/2029 per il legno prodotto prima del 29/6/2023 [fonte: V3001 r.865-867]. I prodotti aggiunti nel luglio 2026 entrano dal 30/12/2027 [fonte: V3005] | Numero UE e Italia **non verificato**: la relazione della Commissione era bloccata (V3008). Importazioni italiane interessate, per esempio: caffè dal Brasile 928 M€ (32% del totale), olio di palma dall'Indonesia 772 M€ (38%), soia dal Brasile 750 M€ (38%), legno: Cina e Brasile "appaiati", 1,15 mld€ e 14% del totale (secondo me insieme, non ciascuno: lettura mia). Vedi nota¹ [fonte: V3016] | Per operatori a valle e commercianti resta solo "raccogliere e conservare" i numeri di riferimento delle dichiarazioni (DDS), più i dati di fornitori e clienti, per 5 anni [fonte: V3001 art. 5; V3032] |
| **Trasparenza retributiva** (dir. 2023/970 → D.Lgs. 96/2026) | Il decreto è in vigore dal 7/6/2026. Per chi ha ≥150 dipendenti "i dati sono **raccolti** entro il 7 giugno 2027" (parole della legge; io avevo scritto "primo report") (≥250: ogni anno; 150-249: ogni 3 anni); entro il 7/6/2031 per chi ne ha 100-149 [fonte: V3006 art. 9 c. 8-9] | Numero di datori italiani con ≥150 dipendenti: non verificato | Il decreto ministeriale sulla raccolta dei dati, "anche attraverso le informazioni in possesso di INPS, INAIL, INL", andava adottato entro 90 giorni [fonte: V3006 art. 9 c. 4]. Se è stato adottato: **non verificato** |
| **ViDA / fattura elettronica UE** | Comunicazione digitale delle operazioni e fattura elettronica obbligatoria per le operazioni tra paesi UE dal **1/7/2030**. Chi aveva già un sistema nazionale al 1/1/2024 (l'Italia ha lo SdI) deve allinearlo per le operazioni interne **entro il 1/1/2035** [fonte: V3003 art. 6 c. 5] | Tutte le imprese con partita IVA che vendono ad altri paesi UE | **Fuori dalla finestra 2026-2028.** In Italia la fattura elettronica B2B passa già dallo SdI [deduzione] → scartato per V3 |
| **Rendicontazione di sostenibilità (CSRD) dopo l'Omnibus** | Dir. (UE) 2026/470, in Gazzetta UE il 26/2/2026, in vigore dal 18/3/2026, da recepire entro il 19/3/2027 [fonte: V3027] | Solo imprese con **>1.000 dipendenti e >450 M€** di fatturato. C'è un "tetto sulla catena del valore": le imprese sotto i 1.000 dipendenti possono rifiutarsi di dare ai clienti più dati di quelli del VSME [fonte: V3026, V3027] | Il mercato si è ristretto molto. La raccolta dati dai fornitori piccoli è limitata per legge → scartato per V3 |
| **Imballaggi (PPWR, Reg. 2025/40)** | Si applica dal **12/8/2026** [fonte: V3020]. Dichiarazione di conformità e documentazione tecnica per ogni tipo di imballaggio; etichettatura dal 2028; riciclabilità e contenuto riciclato dal 2030 [fonte: V3021, studio legale] | Chiunque immetta imballaggi. In Italia ~650.000 imprese aderiscono al CONAI [fonte: V3039]. Il dato preciso 651.713 al 31/12/2024 viene solo da un estratto di ricerca: conai.org bloccato | Vedi idea D |
| **Passaporto digitale delle batterie / ESPR** | Batterie: passaporto obbligatorio dal **18/2/2027** per le categorie di batterie interessate [fonte: V4008 r.164-165, pagina della Commissione scaricata dopo la revisione; V3040 r.172-173 (Assolombarda) parla della "prima scadenza attuativa" del registro DPP]. Il testo del Reg. 2023/1542 (art. 77) non l'ho letto. Tessile: atto delegato previsto nel **Q4 2027** [fonte: V3019, data nell'estratto di ricerca] → obbligo probabilmente dopo il 2028 [deduzione] | L'obbligo è di chi immette la **batteria finita**, non di chi fornisce celle o moduli [fonte: V3018] | Nicchia (batterie per auto elettriche, mezzi leggeri, accumulo domestico, uso industriale). Venditori già presenti, es. osapiens [fonte: V3013] |
| **AI Act** per chi usa l'AI | Obblighi per i sistemi ad alto rischio dell'allegato III rinviati al **2/12/2027**; allegato I al 2/8/2028 (AI Omnibus, in Gazzetta UE il 24/7/2026) [fonte: V3028] | Chi usa sistemi ad alto rischio (personale, credito…) | Per chi usa l'AI l'obbligo di "alfabetizzazione" è stato ammorbidito [fonte: V3028]. Non c'è un processo costoso di raccolta dati → scartato per V3 |
| **NIS2 Italia** (D.Lgs. 138/2024) | Misure di sicurezza di base: 18 mesi dalla comunicazione di inserimento (≈ ottobre 2026 per chi è stato inserito nel 2025; nel 2027 per chi è stato inserito nel 2026). Registrazione ogni anno dal 1/1 al 28/2 [fonte: V3025] | Oltre 20.000 soggetti [fonte: V3025, citato in un riquadro editoriale] | Mercato della cybersicurezza affollato. Non è un problema di "raccolta dati dai fornitori" [deduzione] → non approfondito |

¹ Questi numeri sono quote delle importazioni italiane per prodotto nel 2024. Non dicono quanto si spende per mettersi in regola.

**Quanto spendono oggi (fonti non dei venditori):** l'unico numero ufficiale trovato è quello della Commissione per la trasparenza retributiva: il report costa **379-890 € per datore di lavoro**; la valutazione congiunta (solo se c'è un divario ≥5%) costa 1.180-2.266 € [fonte: V3023]. Per l'EUDR ho solo prezzi di venditori: TradeAware Professional costa 3.990 €/anno [fonte: V3012, venditore].

---

## Idea A – EUDR: dichiarazioni di dovuta diligenza (DDS) costruite dai documenti che il fornitore manda già, senza portale fornitori, per PMI che importano da paesi a basso rischio

**Cosa vendiamo e a chi:** a una PMI italiana che importa legno, mobili, caffè, cacao o gomma: un software che legge i documenti che arrivano già (fattura, packing list, file con le coordinate dei terreni, certificati) e da lì prepara e invia la DDS tramite l'API ufficiale UE.

**Correzione dopo la revisione (paesi a rischio):** il segmento "basso rischio" è più stretto di come lo scrivevo. Dai dati sull'import italiano 2024 [fonte: V3016 r.172-177]: caffè (Brasile 32%, Uganda), soia (Brasile 38%, Argentina 25%), palma (Indonesia 38%, Malaysia 18%) e cacao della Costa d'Avorio vengono da paesi a **rischio standard**. A basso rischio sono tutti i paesi UE e gli Stati Uniti [V3016 r.172] e la Cina [V3009 r.121-127]. **Corretto (giro 2):** la DD semplificata per merci cinesi vale solo se "tutte le materie prime provengano esclusivamente da aree classificate a basso rischio" e senza "miscelazione con legno di origine ignota o proveniente da Paesi ad alto rischio" [fonte: V3009 r.129-131]. Due fonti secondarie dicono che la Cina importa molto legno e non ne traccia l'origine nelle segherie: la Russia fornisce il 29,6% del legno importato dalla Cina [fonte: RK005 r.352, Forest Trends, notizia]; nel primo trimestre 2024 il 70% del legname segato importato dalla Cina veniva da Russia e Bielorussia [fonte: RK006 r.222, Wood Central, notizia]. Quanti mobili cinesi sono fatti solo con legno di aree a basso rischio: **non verificato** (nessun dato trovato); che Russia e Bielorussia siano "ad alto rischio" nella classificazione UE: **non l'ho verificato** sul regolamento di esecuzione. Il segmento si stringe ancora, ma non ho un numero che lo azzeri. Ma chi compra da un paese UE non è il primo a immettere il prodotto sul mercato: è a valle, ed è l'idea B [deduzione da V3001 art. 5]. Quindi il "chi" dell'idea A a basso rischio è soprattutto: **PMI che importano legno e mobili dalla Cina** (e soia o carne dagli Stati Uniti, quote più piccole). Anche dal paese a basso rischio servono le informazioni complete, geolocalizzazione compresa [fonte: V3009 r.130-132].

**Avvocato del diavolo prima.**

**5 caratteristiche OLIX:**
1. Collo di bottiglia: **in parte**. Oggi il lavoro è: scrivere a ogni fornitore per avere coordinate e documenti, raccoglierli in un foglio Excel, convertire le coordinate, poi ribattere tutto a mano su TRACES [fonte: V3012, FAQ LiveEO, venditore]. Il questionario standard di GS1 Italy ha 29 pagine e 12 "domande red flag" [fonte: V3011]. Però la risorsa scarsa è il tempo delle persone, non una risorsa di un intero settore.
2. Architettura alternativa: **in parte**. Oggi i concorrenti usano un portale in cui il fornitore deve entrare e compilare [fonte: V3012, V3015]. Noi faremmo zero onboarding del fornitore e lettura automatica dei documenti. Però l'invio via API lo fanno già IntegrityNext e LiveEO [fonte: V3015, V3012].
3. Vantaggio strutturale: **no** [deduzione]. La dipendenza dal fornitore resta: se le coordinate dei terreni non ci sono nei documenti, nessun software le inventa.
4. Mercato grande e validato: **sì**. osapiens è valutata oltre 1,1 miliardi di dollari [fonte: V3014]; in totale ha raccolto ~247 M$ (147 + 100) [deduzione dai dati di V3014]. Clienti italiani dichiarati, es. Procaffè [fonte: V3013, venditore]. Prezzo PMI 3.990 €/anno [fonte: V3012].
5. Nuova economia: **no** [deduzione].

**Regola severa:** il gestionale del cliente non basta. La DDS richiede geolocalizzazione in formato GeoJSON (con poligoni sopra i 4 ettari), codici HS e quantità [fonte: V3032]. Questi dati non stanno nell'ERP. Ma il software che lo fa esiste già: non è "configurazione", è un mercato con concorrenti.

**(1) Chi lo vende già:**
- osapiens: Serie C da 100 M$, oltre 1,1 mld$ di valutazione, ~500 dipendenti [fonte: V3014]; copre EUDR, PPWR, DPP, CSRD con un'unica base dati [fonte: V3013].
- LiveEO TradeAware: piano gratuito per chi "consuma" numeri di riferimento DDS; Professional a 3.990 €/anno con 5 fornitori e 50 DDS; ogni fornitore in più 15 €/mese [fonte: V3012].
- IntegrityNext EUDR Starter: prezzo fisso annuo, fino a 50 fornitori, invio DDS via API [fonte: V3015].

**(2) I clienti se lo fanno in casa?** Oggi sì, a mano (email + Excel + TRACES) [fonte: V3012]. Esiste un'API ufficiale gratuita in SOAP, con versioni V3 e V4 [fonte: V3029]. Un grande fornitore come SCA pubblica una propria specifica API per i numeri di riferimento (titolo visto nella ricerca; il file era bloccato, V3030).

**(3) Chi paga e quanto:** firma l'ufficio acquisti o compliance. Calcolo in `calcoli/V3_valore_per_cliente.py`, rifatto con `.awk`. Ipotesi mie: 50 DDS/anno, 1-3 ore per DDS, 35 €/ora → **1.750-5.250 €/anno di lavoro manuale**. Il 30% sono **525-1.575 €/anno** per cliente. È meno dei 3.990 € che il mercato paga già per un abbonamento [fonte: V3012]. Le ore per DDS sono una **mia ipotesi, non verificata**. Secondo modo (dal prezzo, non dalle ore, `V3_correzioni.awk`): il mercato paga 3.990/50 = 79,8 € per DDS nel piano Professional; con 10-160 DDS/anno sono 800-12.800 €/anno, ma il prezzo non cresce in modo lineare (piano a soglie): è solo un tetto indicativo. **Nota:** il vecchio secondo modo `.awk` non era indipendente (stessa formula, dati in un file).

**(4) Difendibile contro "lo rifaccio con Claude e open source"?** Poco. L'API UE è pubblica e documentata [fonte: V3029, V3032], e la lettura di documenti con un LLM è facile da copiare [deduzione].

**Il difensore:** la scadenza è dura e vicina: il 30/12/2026 per le medie e grandi imprese **e anche per le micro e piccole che trattano legno e prodotti di legno dell'allegato EUTR** (cioè proprio il segmento legno/mobili di questa idea); il 30/6/2027 solo per le micro e piccole che trattano gli altri prodotti [fonte: V3001 r.877; V3005 r.111]. **Corretto:** avevo scritto "il 30/6/2027 per le piccole" senza questa eccezione. Per la scheda, scritta il 14/12/2026, la scadenza legno è tra 16 giorni: chi non è pronto ha fretta, ma chi ha già scelto un fornitore (LiveEO, osapiens, IntegrityNext) probabilmente l'ha già fatto [deduzione]. Quali codici di mobili siano nell'allegato EUTR: non verificato sull'allegato. Dal paese a basso rischio basta la dovuta diligenza semplificata (niente valutazione e mitigazione del rischio) [fonte: V3009 r.124-127, V3011], **ma solo se tutte le materie prime vengono da aree a basso rischio e senza miscelazione** [V3009 r.129-131]: per quelle filiere il lavoro è proprio trascrivere documenti, e lì un LLM toglie quasi tutto il lavoro manuale [deduzione]. Un segmento senza portale, per chi importa legno o mobili dalla Cina con pochi fornitori, è plausibile.

**Prova che decide:** prendere 20 set di documenti reali o di esempio (fattura + packing list + GeoJSON) e misurare quanti campi della DDS si riempiono in automatico e quanti minuti servono a una persona per controllarli. Il confronto è con l'ambiente di prova UE (acceptance) [fonte: V3029]. Costo: 0 €, si fa su una macchina Linux da 4 CPU / 16 GB. Serve però una credenziale di test TRACES: non verificato che si ottenga senza essere un'azienda.

**Esito: candidato debole** (invariato). La domanda è vera e vicina, ma il vantaggio è sottile, il valore per cliente è basso (sotto i 4.000 €/anno), il segmento a basso rischio è stretto (soprattutto legno e mobili dalla Cina, e solo per le filiere senza legno importato da aree non a basso rischio: quota non verificata) e ci sono concorrenti finanziati con piani gratuiti. Non è OLIX.

---

## Idea B – EUDR "raccogli e conserva" per commercianti e operatori a valle italiani, leggendo le fatture SdI

**Cosa vendiamo e a chi:** a chi rivende o trasforma in Italia prodotti EUDR: lettura automatica, dalle fatture elettroniche XML (SdI) e dai DDT, dei numeri di riferimento DDS; verifica con l'API UE; archivio per 5 anni.

**5 caratteristiche OLIX:**
1. Collo di bottiglia: **no**. L'obbligo per chi sta a valle è stato ridotto a raccogliere e conservare nome, indirizzo, email, numeri DDS dei fornitori e dati dei clienti per 5 anni [fonte: V3001 art. 5 c. 3-4; V3032].
2. Architettura: **in parte**. I dati di fornitori e clienti sono già nella fattura elettronica [deduzione]. GS1 elenca come canali per trasmettere i numeri DDS: EDI DESADV, ORDRSP, GDSN, EPCIS, PDF o carta. **Non cita la fattura elettronica** [fonte: V3011]. Non ho trovato nessuna regola su quale campo della FatturaPA usare (non verificato).
3. Vantaggio strutturale: no. 4. Mercato: in parte. 5. Nuova economia: no.

**Regola severa: NON regge.** Basta un campo nel gestionale o nel software di fatturazione che il cliente ha già (fornitore e cliente sono già nella fattura; il numero DDS va in un campo libero) [deduzione]. LiveEO offre gratis il "consumo" dei numeri DDS [fonte: V3012]. L'API UE di verifica dei numeri è gratuita [fonte: V3029].

**(1)** LiveEO (gratis per questo uso), osapiens, IntegrityNext [fonte: V3012, V3013, V3015]. **(2)** Sì: è un campo in più nell'ERP [deduzione]. **(3)** Il valore è vicino a zero: i dati obbligatori sono quasi tutti già archiviati [deduzione]. **(4)** No.

**Esito: scartato.** Motivo: viola la regola severa, perché è una configurazione del software di fatturazione che il cliente usa già. L'obbligo, inoltre, è stato ridotto dal Reg. 2025/2650 [fonte: V3001].

---

## Idea C – Report sul divario retributivo (Italia, ≥150 dipendenti, entro il 7/6/2027)

**Cosa vendiamo e a chi:** alle aziende italiane con ≥150 dipendenti: il calcolo dei 7 indicatori dell'art. 9 e la preparazione della valutazione congiunta.

**5 caratteristiche OLIX:** collo di bottiglia **no**; architettura **no**; vantaggio **no**; mercato **in parte** (l'obbligo è certo [fonte: V3006]); nuova economia **no**.

**Regola severa: NON regge.** Gli indicatori (divario medio e mediano, quartili, componenti variabili) [fonte: V3006 art. 9 c. 1] si calcolano dai dati delle buste paga che il software paghe ha già [deduzione]. Inoltre il decreto prevede che il ministero raccolga i dati "anche attraverso le informazioni in possesso di INPS" [fonte: V3006 art. 9 c. 4]: lo Stato potrebbe fare il calcolo da solo. Applicare un CCNL firmato dai sindacati più rappresentativi è "presunzione di conformità" [fonte: V3006 art. 4 c. 1]: questo riduce il lavoro di "valutazione del lavoro di pari valore" [deduzione].

**(3) Chi paga e quanto:** costo stimato dalla Commissione: 379-890 € per datore di lavoro; valutazione congiunta 1.180-2.266 € [fonte: V3023]. Calcolo (`V3_valore_per_cliente.py` + `.awk`): fee al 30% = **114-947 €/anno per cliente**.

**Il difensore:** la stima della Commissione è del 2021 e non conta il rischio di causa. Il decreto rimanda al Codice pari opportunità per le tutele [fonte: V3006 art. 12-13]. Ma un risparmio "verificato" su un rischio di causa non si misura [deduzione].

**Esito: scartato.** Il valore per cliente è troppo basso (numero ufficiale della Commissione, non mio). È una funzione del software paghe. E c'è il rischio che i dati li calcoli lo Stato da INPS (il decreto ministeriale non l'ho trovato: non verificato).

---

## Idea D – Dati imballaggio per SKU (obbligo PPWR) usati per recuperare il contributo CONAI sugli imballaggi esportati

**Cosa vendiamo e a chi:** a chi in Italia usa o importa imballaggi ed esporta merce imballata. Costruiamo la distinta imballaggi per prodotto (peso e materiale), che serve comunque per la documentazione tecnica PPWR. Da lì calcoliamo e prepariamo l'esenzione o il rimborso CONAI per la quota esportata. Pagamento: percentuale del contributo recuperato.

**5 caratteristiche OLIX:**
1. Collo di bottiglia: **in parte**. Dal 12/8/2026 chi immette imballaggi deve avere dichiarazione di conformità e documentazione tecnica (composizione dei materiali, sostanze, prove) per ogni tipo di imballaggio, aggiornata a ogni modifica [fonte: V3021, studio legale]. I dati però stanno presso i fornitori: osapiens racconta il caso di un cliente con prodotti fatti in Cina, che per il PPWR "conta come produttore, ma i dati dell'imballaggio li ha il fornitore" [fonte: V3013, venditore].
2. Architettura alternativa: **in parte**. Oggi il CONAI si dichiara a parte e il PPWR si documenta a parte (questionari ai fornitori). Noi useremmo un solo dato per prodotto che serve a due cose: conformità PPWR e contributo. In più leggeremmo dalle fatture SdI di acquisto il contributo CONAI già pagato. Questo è da verificare: che il contributo compaia nelle fatture lo deduco dal meccanismo del modello 6.5, dove il fornitore calcola il contributo "da indicare in fattura" [fonte: V3041].
3. Vantaggio strutturale: **no** [deduzione]: il contributo resta.
4. Mercato grande e validato: **in parte**. ~650.000 imprese aderiscono al CONAI [fonte: V3039]. Le procedure per l'export esistono, sono **facoltative** e si usano solo su richiesta [fonte: V3041]:
   - esenzione preventiva ("plafond", modello 6.5): basata sulla quota export per materiale, oppure sul rapporto export/fatturato preso dalla dichiarazione IVA [fonte: V3042];
   - rimborso a consuntivo (modello 6.6);
   - compensazione import/export (modello 6.10) [fonte: V3041, V3042];
   - rimborso per chi ha dichiarato il contributo con le procedure semplificate all'import: **possono chiederlo le aziende che hanno dichiarato fino a 7.500 €/anno** con quelle procedure (è un tetto di accesso, non un tetto del rimborso; corretto dopo la revisione) [fonte: V3042 r.191]; che la soglia sia stata alzata nel 2025 l'ho visto solo in un estratto di ricerca: non verificato.
   - La stessa fonte che spiega le procedure dice che il CONAI lascia "libertà di valutazione, spesso legata a logiche di convenienza rapportando il tempo da impiegare con il beneficio spettante" [fonte: V3041 r.199-202]: indica che alcune imprese rinunciano perché la pratica costa più di quanto rende. È una frase, non un numero.

   **Non ho trovato nessun software o servizio specializzato** nel recupero (una ricerca, nessun risultato): nicchia vuota oppure mercato troppo piccolo? Non verificato.
5. Nuova economia: **no** [deduzione].

**Regola severa:** il gestionale sa le vendite estere, ma di solito non ha peso e materiale degli imballaggi per prodotto [deduzione, non verificato]. Il plafond "a valore" (export/fatturato preso dalla dichiarazione IVA) [fonte: V3042] è invece quasi una configurazione: chi vuole il caso semplice lo fa da solo con il commercialista. **Il nostro spazio esiste solo se il calcolo per peso e materiale rende più di quello a valore**, o dove serve la documentazione PPWR comunque [deduzione].

**(1) Chi lo vende già:** per il PPWR osapiens [fonte: V3013] e IntegrityNext [fonte: V3015, guida PPWR]. Per il recupero CONAI: nessun nome trovato. Le associazioni di categoria hanno convenzioni con il CONAI [fonte: V3040].

**(2) I clienti se lo fanno in casa?** Le procedure sono online sul portale CONAI [estratto di ricerca, non letto]. Le grandi aziende probabilmente lo fanno già [deduzione]. Quante PMI esportatrici **non** chiedono il rimborso: **non verificato. È il dato che decide.**

**(3) Chi paga e quanto (corretto dopo la revisione):**

Il vecchio calcolo usava 110 €/t, che è la procedura **forfettaria "per tara" per chi importa imballaggi pieni** [fonte: V3035 r.56-65], non il contributo che paga chi compra imballaggi in Italia. E applicava la fee al recupero **totale**, mentre il recupero si ottiene già chiedendolo (procedure facoltative, V3041 r.197-206): la fee vale solo sul recupero **in più**, cioè su quello che il cliente oggi non chiede.

Nuovo calcolo (`calcoli/V3_correzioni.py`) con i contributi 2026 **per materiale** [fonte: V4005, BDO EPRnews giugno 2026, r.47-109; conai.org bloccato]: vetro 40 €/t, legno 9, acciaio 5, alluminio 12, carta 45 (fascia 1; fino a 285), plastica B1.2 **304** e B2.2 **856** €/t, **in vigore dal 1/10/2026** (colonna "Dal 1/10/2026" della tabella plastica, V4005 r.81-82, r.97, r.103; fino al 30/9/2026: 228 e 724). **Corretto (giro 2):** prima usavo i valori fino al 30/9/2026; la scheda è del 14/12/2026. Il contributo medio dipende molto dal materiale (composizioni ipotetiche):

| Esportatore (ipotesi) | Contributo medio (prima → ora) | 200-500 t, export 30-60%: recuperabile | Fee 30% sul recupero in più (25% non chiesto → 100% non chiesto) |
|---|---|---|---|
| vino in bottiglia (85% vetro, 2% film) | 54 → **57** €/t (+5%) | 3.418-17.091 €/anno | 256-5.127 €/anno |
| alimentare secco (70% cartone, 30% film) | 249 → **288** €/t (+16%) | 17.298-86.490 €/anno | 1.297-25.947 €/anno |
| bevande in PET | 216 → **280** €/t (+29%) | 16.788-83.940 €/anno | 1.259-25.182 €/anno |

Secondo modo (dal basso: pezzi × grammi × contributo, `V3_correzioni.awk`, valori dal 1/10/2026): vino 1,5 M bottiglie → contributo 30.375 €/anno, recuperabile 18.225, fee 1.367-5.468 €; pasta 20 M confezioni → 120.720 €/anno, recuperabile 48.288, fee 3.622-14.486 € [`V3_correzioni_awk.out`]. **Riconciliato per tonnellata (G2-V3-3):** il vino dal basso vale 40,5 €/t (90% vetro, 10% cartone, **nessun film**), il `.py` 57 €/t perché ipotizza il 2% di film (2% × 856 = 17 €/t); la pasta dal basso vale 232 €/t (23% film), il "secco" del `.py` 288 €/t (30% film). La differenza viene **solo** dalla composizione ipotizzata, non dal metodo. Il conto dal basso dice che il 2% di film per il vino è probabilmente alto: per il vino il valore vero sta verso i 40 €/t. Pezzi, grammi, tonnellate, quote export e quota "non chiesta" sono **ipotesi mie**. Il risparmio si verifica bene: è il rimborso o l'esenzione che il CONAI approva [deduzione].

Rispetto a prima: per chi esporta vetro (vino) il valore crolla (sotto 5.000 €/anno); per chi usa molta plastica flessibile resta simile; e tutto dipende dalla quota oggi non chiesta, che **non conosco**.

**(4) Difendibile contro "lo rifaccio con Claude"?** Poco sul calcolo. Di più sulla parte "dati imballaggio per prodotto, presi dai documenti dei fornitori", che serve comunque per il PPWR, e sulla fiducia (chi firma la richiesta al CONAI si prende la responsabilità nei controlli a campione [fonte: V3041]) [deduzione].

**Prova che decide (gratis, Linux 4 CPU / 16 GB):**
1. Leggere per intero la Guida CONAI 2026, capitolo export (conai.org bloccato; anche federlegnoarredo 404 e certifico HTTP 000: R6011, R6012, V4007), per avere soglie e valori esatti.
2. **Corretto:** i bilanci non contengono tonnellate di imballaggi né contributo CONAI [deduzione], quindi non misurano quello che serve. Meglio: dati di settore (imballaggio per prodotto: es. peso della bottiglia o della confezione, pubblici sulle schede tecniche) oppure 2-3 casi pilota con fatture di acquisto imballaggi.
3. Trovare un dato pubblico su quanto contributo viene rimborsato ogni anno per l'export (relazione CONAI) e confrontarlo con il potenziale. Se il rimborsato è già vicino al potenziale → scartato.

**Esito: candidato debole, il più interessante del tema V3** (invariato). Il risparmio è in euro veri e verificabili, e non ho trovato concorrenti specializzati. Manca però il dato chiave (quanto recupero è "lasciato sul tavolo"), il valore cambia molto col materiale (basso per vetro, carta, legno, acciaio) e la parte più semplice è una configurazione con il commercialista. Non è OLIX.

---

## Giudizio d'insieme sul tema V3 (avvocato del diavolo, poi difensore)

- **Contro:** quasi tutti gli obblighi 2026-2028 sono stati **alleggeriti o rinviati** nel 2025-2026:
  - EUDR: niente più DDS per chi sta a valle [fonte: V3001];
  - CSRD: solo >1.000 dipendenti e >450 M€ [fonte: V3027];
  - AI Act: rinviato al 2/12/2027 [fonte: V3028];
  - ViDA: arriva nel 2030 [fonte: V3003].

  Dove l'obbligo resta, il costo per azienda stimato dalla Commissione è piccolo (trasparenza: 379-890 € [fonte: V3023]). I mercati con soldi veri (EUDR) sono già occupati da aziende finanziate (osapiens, unicorno [fonte: V3014]). Nessuna idea del tema ha le caratteristiche OLIX 1, 3 e 5.
- **A favore:** l'architettura "**i dati di conformità viaggiano nei documenti che esistono già** (fattura SdI, DDT, documenti del fornitore) invece che in questionari e portali" è un modo diverso vero. L'Italia è il paese UE dove questo è più facile, perché la fattura B2B è elettronica e strutturata [deduzione]. Ma il valore per singolo obbligo è basso. Potrebbe reggere solo come piattaforma che serve più obblighi insieme (EUDR + PPWR + CONAI), e questo è proprio il modello di osapiens [fonte: V3013].

## Cosa non ho potuto verificare

- Numero di imprese italiane e UE colpite dall'EUDR e quanto spendono oggi: la relazione della Commissione COM(2026)191 era bloccata (V3008), come IISD (V3010).
- Se il decreto ministeriale dell'art. 9 c. 4 del D.Lgs. 96/2026 (raccolta dati anche da INPS) è stato adottato e come funziona.
- Numero di datori italiani con ≥150 dipendenti.
- Dati CONAI ufficiali (651.713 imprese al 31/12/2024; 1.034 M€ di contributo dichiarato nel 2024; rimborsi per export): tutti visti solo negli estratti di ricerca, perché conai.org risponde 403.
- Valori 2026 del contributo per materiale: ora presi da BDO (V4005), una fonte secondaria; non verificati su un documento CONAI (403). Un estratto di ricerca dà il legno a 10 €/t dal 1/1/2026, BDO a 9 €/t: conflitto non risolto. (Le date in BDO **non** sono incoerenti: "Dal 1/7/2026" a r.45 è l'intestazione della prima tabella, vetro-alluminio; la tabella plastica ha la colonna "Dal 1/10/2026", r.81-82.)
- Quota di mobili cinesi fatti solo con legno di aree a basso rischio (condizione della DD semplificata, V3009 r.129-131): nessun dato.
- Quali codici dei mobili sono nell'allegato EUTR (quindi con scadenza EUDR 30/12/2026 anche per le piccole): allegato non letto.
- Soglia 2025-2026 del rimborso modello 6.6 bis.
- Se il contributo CONAI compare in modo strutturato nella fattura XML SdI.
- Se esiste un campo standard per il numero DDS EUDR nella FatturaPA (nessuna fonte trovata).
- Le ore di lavoro per DDS e le tonnellate di imballaggio per cliente usate nei calcoli: **sono ipotesi mie**.
- Passaporto batterie 18/2/2027: confermato sulla pagina della Commissione (V4008 r.164-165), non sul testo del regolamento. Tessile: data non verificata.
- I calcoli `V3_valore_per_cliente` (.py e .awk) usano la stessa formula: il secondo modo non era indipendente. Il secondo modo nuovo (`V3_correzioni.awk`) usa un metodo diverso (dal basso, per pezzi; dal prezzo per DDS) ma gli stessi contributi per materiale. Per l'idea C (trasparenza) c'è una sola fonte di costo (V3023): nessun secondo modo indipendente possibile, lo dichiaro. **Giro 2:** per i contributi CONAI per materiale c'è una sola fonte leggibile (BDO, V4005; conai.org 403): il secondo modo dell'idea D cambia procedimento (pezzi × grammi) e composizione, non la fonte dei contributi; per tonnellata i due modi ora sono riconciliati (vedi idea D).
