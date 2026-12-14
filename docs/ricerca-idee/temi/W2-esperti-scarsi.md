# W2 - Esperti scarsi che bloccano un settore (giro "OLIX da zero", 14/12/2026) - versione 3

Ricercatore: Claude (sotto-agente). Metodo: `istruzioni-giro-olix-da-zero.md` + `istruzioni-ricercatori.md`.
Non ho letto memo, registro o altre schede. Non ho fatto commit, non ho contattato nessuno, non ho speso.
**Versione 2 (14/12/2026):** corretta dopo `revisione-W2-giro1.md`. Le risposte ai rilievi, una per una, sono in
`risposta-revisione-W2-giro1.md`. La versione 1 è nella storia di git (questo file prima delle modifiche).
**Versione 3 (14/12/2026):** corretta dopo `revisione-W2-giro2.md` (6 medi, 8 bassi). Risposte una per una in
`risposta-revisione-W2-giro2.md`. Calcoli nuovi: `calcoli/W2_giro2.py` / `.awk` (uscite `.out`, `_awk.out`).

## Fonti

**Giro 1 - lette per intero (28):** W2001, W2002, W2003, W2005, W2006, W2007, W2008, W2009, W2011, W2012, W2013,
W2015, W2016, W2017, W2018, W2019, W2020, W2021, W2022, W2023, W2025, W2026, W2028, W2029, W2031, W2032, W2033, W2034.
In parte dietro abbonamento (1): W2014. Bloccate (6): W2004 (429), W2010 e W2010b (404), W2024 (403), W2027 (vuota),
W2030 (404).

**Fonti del revisore usate qui (RA, scaricate dal revisore, righe ricontrollate da me):** RA001, RA002, RA003, RA004,
RA005, RA006, RA007, RA008, RA009, RA013, RA017, RA018.

**Giro 2 (risposta alla revisione) - lette per intero (14):** W3001 (Fatto 10/12, testo a frammenti per il paywall
ma leggibile), W3005 (Comune di Napoli, DD 117/2024), W3008 (QN 10/12), W3009 (Fatto 11/12), W3010 (Fatto 13/12),
W3011 (Ingenio 13/12), W3012 (ANSA 13/12), W3013 (Carlino Bologna 8/12), W3015 (Comune di Bologna, presentazione
"Relazione Tecnica Integrata: principali ricadute sull'attività ordinaria", con statistiche 2013-2019), W3016 (Blumatica, prezzo), W3017 (brochure piattaforma SUE 2026), W3022 (Immodoc),
W3027 (Ordine architetti Bologna - verbale con la Soprintendenza), W3032 (TEF-Health/Karolinska, servizio MDR).
**Lette nelle parti che riguardano il tema (8):** W3003 (Smart Ingegnere, r.100-200), W3004 (LavoriPubblici, bozza
119-bis, r.320-420), W3006 (Ediltecnico, r.337-501), W3018 (EconomyUp su Normo.ai), W3019 e W3020 (determine di
Battifollo e Longi: premesse e importi), W3023 (CRIF RES, r.20-160), W3026 (OMI Rapporto residenziale 2026, 9.708
righe: lette r.174-360, r.4480-4720, r.4790-4910; nel giro 3 anche r.4895-4935, r.5735-5762). In parte anche W3031 (Charité, solo tariffe orarie).
**Giro 3 (risposta alla revisione giro 2) - fonti RP, lette nelle parti indicate:** RP001 (ItaliaOggi, indagine
"Valore Geometra 2026" della Cassa geometri), RP003 (Rete Professioni Tecniche Piemonte, vademecum RRE 2025,
r.10-110, r.636-646, r.890-995), RP004 (stesso vademecum, edizione 2024, non letto oltre il titolo), RP006 (Carlino,
notaio, 2023), RP007 (studio Pagliai, costi RTI), RP011 (Ingenio, AGCM-notai: non riguarda la RTI), RP012 (protocollo
notai-geometri di Palermo, 22/12/2018), RP013 (Stanford CodeX: Cementum.AI), RP015 (edilizia.com, RTI: FAQ), RP016
(Sole 24 Ore: protocollo nazionale Notariato-Geometri), RP019 e RP020 (architetto di Como, prezzi), RP021
(edilizia.com, accesso agli atti), RP022 (Brescia, DD 1683/2026), RP023 (Ordine architetti Milano), RP024 (DL 264/1987,
termini del condono 1985), RP026 (BusinessOnline, fascicolo digitale nel DDL edilizia). Fonti del revisore usate: RJ001,
RJ002, RJ003, RJ004, RJ010, RJ011, RJ012, RJ014. **Bloccate o non utili:** RP002 (rassegna CNI: proposte al MIT, non
sul tema), RP005 (000), RP008 (libro CNG, non letto), RP009 (Regulor, ancora 000: proxy 502), RP010 (Camera 403),
RP014 (idealista 403), RP017 (perizia di tribunale, non utile), RP018 (rivista Ingegneri Bologna, non sul tema),
RP025 (000).

**Bloccate o senza il dato (10):** W3002 (Edilportale 403), W3007 (ItaliaOggi: solo titolo e sommario, paywall),
W3014 (Firenze 2020, HTTP 000), W3021 (Corsico, HTTP 000), W3024 (Telecertificati: prezzi non nel testo), W3025
(Casaverificata: nessun prezzo nel testo), W3028 (statistica MiC, HTTP 000), W3029 (memoria Camera, 403), W3030
(Johner AI TD review, ancora 404), W3033 (MilanoFinanza, 403).
Nota sul metodo: come nel giro 1, per le pagine HTML ho letto le righe di testo togliendo quelle molto corte
(menu, pulsanti). Per i PDF lunghi ho letto solo le sezioni indicate sopra.

Totale ID: 35 (giro 1) + 33 (W3001-W3033) = 68. Calcoli: `docs/ricerca-idee/calcoli/W2_mdr_v2.*`,
`W2_edilizia_v2.*`, `W2_fv_v2.*` (Python = metodo 1; awk = metodo 2 con **altra fonte o altro procedimento**;
uscite `.out` e `_awk.out`). I file del giro 1 (`W2_mdr.*`, `W2_edilizia.*`, `W2_fv.*`, `W2_rete.*`) restano come
storia: i loro file awk ripetevano la stessa formula e non erano un secondo modo indipendente.

## Il quadro in breve

In tutti e quattro i settori studiati la parte lenta è la stessa: **una persona esperta legge documenti e li
confronta con regole scritte**, e gran parte del ritardo viene da **pratiche incomplete o mal ordinate** che tornano
indietro più volte. Le prove:
- dispositivi medici: "le cause più comuni di ritardo sono pratiche incomplete e fascicoli mal strutturati"
  [fonte: W2009]; il 92% degli organismi notificati vede i fabbricanti rinviare la consegna del fascicolo [fonte: W2005];
- permessi edilizi USA: a Denver solo il 37% delle domande passa al primo giro [fonte: W2006];
- edilizia Italia: la Regione Siciliana indica tra le cause dei ritardi, oltre alla carenza di personale, la "carenza
  documentale" delle istanze [fonte: RA018 r.70]; la Soprintendenza di Bologna segnala "la qualità spesso inadeguata
  delle pratiche" che porta a "lunghi tempi di verifica" e richieste di integrazione [fonte: W3027];
- connessioni elettriche UE: "dati di scarsa qualità caricano il personale di verifiche" [fonte: W2018].

In nessun caso la legge permette di togliere la firma dell'esperto. Il modello che funziona già sul mercato è
**l'agente prepara e controlla, l'esperto abilitato firma e risponde** (GreenLite: "il livello di responsabilità è
sempre umano" [fonte: W2028]; AWS: "gli agenti propongono, i vostri ingegneri confermano" [fonte: W2002]).
Onestà sulla regola OLIX: in tutte le idee di questo tema il prodotto è **uno strumento che rende più veloce
l'esperto**, non toglie una dipendenza strutturale. Le caratteristiche 2 e 3 restano deboli ovunque.

---

## Idea A - Pre-verifica del fascicolo tecnico MDR/IVDR prima dell'organismo notificato

**Cosa vendiamo e a chi:** un agente che controlla il fascicolo tecnico di un dispositivo medico (classe IIa e
superiori) come lo controllerebbe l'organismo notificato (NB), voce per voce, prima della consegna. Lo vendiamo ai
fabbricanti PMI europei. Il fabbricante firma il fascicolo, l'NB decide.

### Chi deve firmare (dalla norma)
- Le decisioni le prende l'NB con personale autorizzato. Le sezioni 4.3, 4.4, 4.7 e 4.8 dell'allegato VII "non
  possono essere subappaltate" [fonte: W2025]. **L'NB non si può sostituire.**
- L'NB non può pubblicizzare che la sua valutazione è "più rapida o più facile" [fonte: W2025]: la velocità la può
  comprare solo il fabbricante.
- Dal lato del fabbricante, la checklist GSPR "deve essere approvata dalla persona responsabile (data, firma)"
  [fonte: W2009].

### Le 5 caratteristiche OLIX
1. **Collo di bottiglia - in parte.** Fine 2025: 31.101 domande presentate da sempre (nuove **e modifiche**,
   W2005 r.337), 6.060 certificati QMS e 3.199 di prodotto rilasciati per la prima volta; personale NB 4.897 FTE
   (+0,2% in 6 mesi) [fonte: W2005]. Ma il 92% degli NB dice che sono i fabbricanti a rinviare la consegna
   [fonte: W2005]: il collo è a metà tra NB ed esperti regolatori dei fabbricanti (90% PMI su 13.619 clienti).
2. **Architettura alternativa - in parte.** Il fascicolo arriva "verificato come lo verificherebbe l'NB", con ogni
   requisito collegato alla prova esatta (BSI chiede riferimenti "precisi" [fonte: W2009]). Non è nuova (sotto).
3. **Vantaggio strutturale - in parte.** Toglie lavoro ai consulenti regolatori senior, non toglie l'NB.
4. **Mercato grande - sì.** Spesa dei fabbricanti per la sola valutazione del fascicolo nuovo:
   **circa 24-193 milioni €/anno** nei 12 mesi dopo le scadenze del Reg. 2023/607 (ottobre 2024 - ottobre 2025),
   contato con tre serie della stessa indagine che stanno entro il 26% (sotto). Concorrenti con
   soldi veri: Flinn, 20 milioni di dollari di "ulteriore finanziamento" (febbraio 2026) [fonte: W2017 r.90].
5. **Nuova economia - in parte.** I giri extra dell'NB si pagano a ore (Eurofins "+ resubmissions" a 255-285 €/ora
   [fonte: W2031]): il valore di un giro evitato si legge sulla fattura dell'NB.

### Regola severa
Non è una configurazione di Linux/Kubernetes. Il rischio vero: il cliente può fare molto con un modello generico e
buoni prompt; Johner consegna i prompt al cliente [fonte: W2016]. La parte "prompt" non è difendibile.

### (1) Chi lo vende già
- Johner Institut: **esperimento una tantum** del fondatore durante la pausa di Natale ("manda il tuo fascicolo, lo
  controllo con i miei prompt"), 4.900 € [fonte: W2016 r.443-479]. **Non è il prezzo di un prodotto.** La pagina del
  prodotto "AI TD review" (pacchetti 9.000/20.000/40.000 € secondo il motore di ricerca) è ancora **bloccata**
  (W2010, W3030: HTTP 404): prezzi non verificati.
- TEF-Health (Karolinska, servizio pubblico UE): analisi dei requisiti MDR, revisione della documentazione per la
  marcatura CE; esempio di progetto da 200 ore a **23.000 € prezzo pieno indicativo**, scontabile fino al 100%
  (nell'esempio: 2.300 €, sconto 90%) [fonte: W3032 r.64-79, r.118-119]. È un servizio completo, non solo la
  pre-verifica, ed è pubblico e sovvenzionato: per una PMI è anche un **concorrente quasi gratuito**.
- Flinn (Vienna): 20 milioni di dollari, HV Capital, BHI, Cherry, Speedinvest [fonte: W2017]. Clienti e prezzi non letti.
- Gli NB stessi: BSI pubblica la guida di 50 pagine con la checklist di completezza [fonte: W2009].

### (2) I clienti se lo fanno in casa?
In parte: checklist BSI pubblica [fonte: W2009]; Johner consegna i prompt [fonte: W2016]. [deduzione]

### (3) Chi paga e quanto (calcolo `W2_mdr_v2.py` e `W2_mdr_v2.awk`)
Cosa si conta (la stessa cosa nei due modi): valutazioni di conformità **nuove** all'anno presso gli NB e la spesa dei
fabbricanti per la sola valutazione del fascicolo (listini 7.140-45.600 €, W2031, W2032).
- **Metodo 1 (Python), serie delle domande presentate** (comprendono le domande di modifica, W2005 r.337): 8.462 nel
  2024; 4.840 nel 2025 (da S#13 a S#18, 10 mesi, annualizzato, perché S#19 è abbassato da un cambio di conteggio).
  Spesa: 60-386 M€ (2024), **35-221 M€ (2025)**.
- **Metodo 2 (awk), serie dei certificati rilasciati per la prima volta** (QMS + prodotto, W2005 r.474-511): 2.618
  nel 2024; 4.520 nel 2025 (annualizzato). Spesa: 19-119 M€ (2024), **32-206 M€ (2025)**.
- Confronto: nel 2025 i due modi coincidono (rapporto 1,07), nel 2024 no (3,2). **Correzione (revisione giro 2,
  R5):** 2024 e 2025 non sono anni normali. Il Reg. UE 2023/607 dava i tempi lunghi solo a chi depositava la domanda
  MDR entro il 26/5/2024 e firmava l'accordo scritto con l'NB entro il 26/9/2024 (RJ014 r.410; la data del 26/5
  solo dal motore di ricerca). I dati lo mostrano: domande +5.793 da febbraio a giugno 2024 in 4 mesi
  (`W2_giro2_awk.out`). Per questo il 2024 (60-386 M€) è gonfiato e va tolto.
- **Finestra pulita (calcolo `W2_giro2.py` / `.awk`; l'awk legge i numeri direttamente dal file W2005):** i 12 mesi
  da S#12 (31/10/2024) a S#18 (31/10/2025), tutti dopo le due scadenze. Domande 3.351, accordi scritti 3.697,
  certificati nuovi 4.230 (QMS 3.054 + prodotto 1.176): **tre serie entro il 26%**. Spesa al listino:
  **24-193 M€/anno**. Limiti: le domande comprendono le modifiche e c'è un cambio di conteggio in S#13 (le
  abbassa); i certificati comprendono l'uscita dell'arretrato delle domande del 2024 (la transizione finisce nel
  2027/2028, RJ014 r.404). Spesa a regime dopo il 2028: **non stimata**.
- Mercato della pre-verifica (finestra pulita): 16-21 M€/anno **al prezzo dell'esperimento Johner** (non prezzo di
  mercato); 77-97 M€/anno al prezzo pieno TEF (23.000 €), **8-10 M€/anno al prezzo ridotto TEF** dell'esempio
  (2.300 €). Prezzo di un prodotto di sola pre-verifica: **non verificato**.
- Un giro di domande NB evitato vale 2.550-16.250 € per fascicolo (10-40 ore: **ipotesi**).
- Il "metodo 2" del giro 1 (4.897 FTE × 40% × tariffa = 0,8-1,3 miliardi) **non è una misura del mercato**: il 40% è
  un'ipotesi senza fonte e implica 648 ore NB per domanda contro 18-179 del listino. Resta solo come tetto teorico.

### (4) Difendibile contro "lo rifaccio con Claude e open source"?
Debole sulla parte tecnica. Difendibile solo con: (a) un archivio di domande reali degli NB per tipo di dispositivo
(la "libreria di commenti" che GreenLite indica come vantaggio [fonte: W2001]); (b) il pagamento a risultato.
[deduzione]

### Rischio regolatorio
La proposta di riforma MDR del 16/12/2025: toglie la validità di 5 anni dei certificati (al suo posto revisioni
periodiche in base al rischio), introduce tempi massimi per gli NB, un "dialogo strutturato" NB-fabbricante,
requisiti più proporzionati per le "tecnologie consolidate", e cambia alcune regole di classificazione "con la
possibilità di classi di rischio più basse per alcuni dispositivi, incluso il software" [fonte: W2033 r.61-73;
W2034 r.144]. Le fonti **non** dicono "meno ruolo NB per IIa/IIb" (la versione 1 lo diceva: errore corretto).
Se le revisioni periodiche sostituiscono i rinnovi, meno valutazioni ripetute [deduzione]. Non so se è approvata.

### Prova che decide
3-5 fascicoli già valutati da un fabbricante disposto (con le domande vere dell'NB). L'agente lavora sul fascicolo
**prima** delle risposte; si conta quante domande dell'NB avrebbe trovato. Soglia utile [deduzione]: almeno metà.
Costo: token. Macchina Linux 4 CPU/16 GB. Senza un fabbricante non si fa: i fascicoli non sono pubblici.

### Esito: **candidato debole** - mercato vero (24-193 M€/anno di valutazioni nuove, contato con tre serie) e valore
misurabile sulla fattura NB, ma vantaggio poco difendibile, concorrenti in campo, prezzo di prodotto non verificato.

---

## Idea B - Pratiche edilizie in Italia (riformulata in due idee: B-progettisti e B-comuni)

### Perché la versione 1 non reggeva (dati nuovi)
- **I permessi di costruire sono circa l'1% dei titoli.** Bologna 2017-2025: 77.470 titoli, di cui CILA 50.905
  (65,7%), SCIA 25.847 (33,4%), permessi di costruire 718 (**0,93%**) [fonte: W3013 r.100]. Secondo modo, tabella
  annuale 2015-2019 dello stesso Comune: permessi tra 0,65% e 1,33% di CILA+SCIA+PdC [fonte: W3015; calcolo
  `W2_edilizia_v2_awk.out`]. Firenze 2020: 133 permessi su circa 9.800 pratiche (1,4%) - **solo dal motore di
  ricerca**, pagina bloccata (W3014). Dato nazionale per tipo di titolo: **non trovato** (ISTAT conta solo i titoli
  per nuove costruzioni e ampliamenti). Un campione di due città del Centro-Nord non è l'Italia: **non verificato**
  fuori da Bologna.
- Con CILA e SCIA il Comune non fa attendere: si parte subito (RA004 r.201-208; RA002 r.203). Il silenzio-assenso
  sul permesso (art. 20 c.8) vale per tutti i vincoli solo con assensi già acquisiti (RA001 r.555-560). Quindi
  "con la domanda completa il tempo del Comune smette di bloccare" riguardava circa l'1% delle pratiche.
- Per i condoni il silenzio-assenso dell'art. 20 c.8 non c'entra (sanatorie "giuridicamente inconfigurabili",
  W2026 r.187), e le bozze lo prevedono "in deroga ai requisiti sostanziali" (W3006 r.417).

### Dove sta il collo di bottiglia vero (prove)
1. **Lo stato legittimo e l'archivio del Comune.** Bologna 2018: **15.919 accessi agli atti** contro **7.159 titoli**
   (CILA 4.526 + SCIA 2.538 + PdC 95): **2,2 accessi per titolo** [fonte: W3015 r.81, r.90-111; `W2_giro2.out`]. (La
   versione 2 usava 12.785, che è il totale di tutte le pratiche online, comprese agibilità, depositi sismici, pareri:
   errore corretto. La somma delle righe fa 12.897, non 12.785.) La fonte è una presentazione del Comune sulle
   **ricadute della RTI** sul suo lavoro: i tempi dell'accesso agli atti sono arrivati a 90 giorni, oltre i termini
   di legge, "nel periodo immediatamente successivo a settembre 2017" (cioè dopo la regola dei notai, RJ003), e
   sono scesi a 10-15 giorni dopo la digitalizzazione dell'archivio (958.266 pratiche) [fonte: W3015 r.48-80].
   **È una prova che la RTI crea lavoro vero sull'archivio.** Dato nazionale, fonte diversa: i geometri dichiarano
   1,29 milioni di pratiche l'anno, di cui il 53% (circa 686.000) con difficoltà nella ricostruzione dello stato
   legittimo e 132.000 bloccate (indagine della Cassa geometri su quasi 13.000 iscritti, RP001 r.140, r.169;
   **numeri di parte**, metodo non letto; controllo dei conti in `W2_giro2.out` e `_awk.out`). CRIF RES: per la RTI
   "almeno 40 giorni, considerando i tempi medi di attesa per ottenere l'accesso agli atti" [fonte: W3023 r.147].
   Immodoc: "l'accesso agli atti è la parte più lenta di tutto il lavoro" [fonte: W3022 r.225, venditore].
2. **Gli enti del vincolo (Soprintendenza, paesaggio).** Bologna: autorizzazioni paesaggistiche da 0,7 a 7,2 per ogni
   permesso di costruire (2015-2019) [fonte: W3015; calcolo awk]: il passaggio dal vincolo è più frequente del
   permesso **in 4 anni su 5** (nel 2019, dati fino a settembre, 55 contro 76). Soprintendenza di Bologna (agosto 2025): carenza di organico; "qualità spesso inadeguata delle pratiche"
   → "lunghi tempi di verifica e la necessità di richiedere integrazioni"; elenco di errori di base (modulistica,
   analisi storica, precedenti negli archivi della Soprintendenza, procedura sbagliata); "qualora le integrazioni
   risultassero non esaustive, il progetto sarà respinto" [fonte: W3027]. Carenza di 6.000 persone al Ministero della
   Cultura: solo dal motore di ricerca (W2024, W3029 bloccate). Tempi medi nazionali delle Soprintendenze: **non
   trovati**.
3. **I controlli del Comune su CILA/SCIA.** Napoli: "notevoli carichi di lavoro" e carenza di personale portano il
   controllo a campione delle CILA dal 10% al 5%, "con il rischio concreto ... di una gestione esclusivamente
   formale" [fonte: W3005]. Qui il collo è del Comune, ma non blocca il cittadino.
4. **Arretrati sui permessi**, che restano nonostante il silenzio-assenso: Lazio 4.009 → 2.423 con gli esperti PNRR
   (RA017 r.1716); cause: personale e "carenza documentale" (RA018 r.70).
5. Richieste di integrazione: quante e quanto pesano in Italia, **nessun dato numerico trovato**; solo testimonianze
   (W3027, RA018).

### Stato del condono al 14/12/2026 (prove)
- **Non è legge.** Il 10/12 l'emendamento del governo non è entrato nel primo pacchetto (W3001; W3008 r.41). Il
  13/12 la maggioranza ha trovato l'accordo sulla riformulazione, con il via libera del ministro della Cultura; "il
  prossimo passaggio è parlamentare": diventerà un emendamento dei relatori; la commissione Bilancio riprende martedì
  15/12; l'arrivo in Aula il 18/12 è "difficile" [fonte: W3012 r.238-240; W3011 r.89-91]. Poi serve il Senato.
- Ultima versione nota (bozza ANSA del 12/12 + accordo del 13/12): riattivazione delle domande entro il
  31/12/2027; il Comune ha 12 mesi per le pratiche semplici e 24 per quelle con verifiche sismiche o vincoli; deve
  chiedere il parere entro 10 mesi; la Soprintendenza ha "12 mesi effettivi"; se il Comune ritarda **restituisce il
  contributo straordinario con gli interessi** e i funzionari rischiano un danno erariale di almeno tre volte la somma
  [fonte: W3011 r.118, r.175; W3010; W3012 r.239].
- Silenzio-assenso "anche in deroga ai requisiti sostanziali"; escluso per oblazione o contributo non versati,
  istanze "inconfigurabili" (richiedente non individuato, mancano gli elementi minimi dell'opera, fuori termine),
  inedificabilità assoluta (testo del 10/12, W3006 r.417-425). Sui vincoli le fonti si contraddicono: "niente
  assenso tacito" per i vincoli idrogeologici (W3001 r.188; W3008 r.49-51); per ItaliaOggi anche per quelli
  paesistici preesistenti (W3007, solo sommario), per il Fatto invece il silenzio sui vincoli paesaggistici "non
  arretra" (W3001 r.196). Testo definitivo: **non disponibile**.
- Costi per il cittadino: diritto di istruttoria 1.000-2.000 € a pratica, "destinato per metà ai Comuni" (bozze,
  W3003 r.122-124, non verificato nel testo); contributo straordinario sull'oblazione rivalutata (W3006 r.436-448).
- Volumi: 4,26 M (Sogeea 2019, W2021 r.53) o circa 3 M (Sole 24 Ore, "incerti", W2021 r.55). Molto concentrati:
  Bologna ha **zero** pendenze sui tre condoni [fonte: W3013 r.85]; Torre del Greco circa 10.000 (W2021).
- Una bozza (W3006 r.467) toglie l'obbligo di verificare i titoli pregressi per lo stato legittimo; per QN (W3008
  r.58) parte delle modifiche al Testo unico è uscita. **Rischio per B-progettisti**: se passa, meno lavoro di
  ricostruzione dello stato legittimo. Testo finale non noto.

### Calcolo condoni (`W2_edilizia_v2.py` e `.awk`)
Ore per pratica 2-8 = **ipotesi** (nessuna fonte). "Tutte riattivate" = **ipotesi** (nessun dato): il programma dà
anche il valore per ogni 10% riattivato. Un quarto vincolate: dato di un giornale (W3001 r.224).
- **Finestre contate tutte dallo stesso inizio** (1/1/2027, entrata in vigore della legge di bilancio: ipotesi)
  fino all'ultima scadenza di ogni bozza (`W2_giro2.py`; l'awk conta i mesi dalle date): bozza del 9/12 (semplici
  entro 31/10/2027, vincolate entro 30/4/2028): 4.100-23.200 persone a tempo pieno; bozza MIT (tutte entro il
  31/12/2028): 1.900-10.700; **accordo del 13/12 (domande nel 2027, +12 mesi semplici, +24 complesse): 1.700-9.800
  persone** se tutte riattivate (170-980 per ogni 10%). (La versione 2 contava le prime due bozze dalla scadenza
  delle domande: 6.600-37.300 e 2.250-12.800.)
- Secondo modo (awk, senza ipotesi sulle ore): velocità storica osservata a Bologna sul condono 1985 (56.000 domande,
  90% chiuse entro il 1998, W3013 r.85). Le domande si potevano presentare fino al 31/3/1986 senza maggiorazione e
  fino al 30/6/1987 con maggiorazione (DL 264/1987 art. 1, RP024 r.20-25): da 11,5 a 13 anni di lavoro, cioè
  3.877-4.383 domande l'anno. Con l'accordo del 13/12 servono 1,0-1,4 milioni di pratiche l'anno = **228-366
  volte** quella velocità (`W2_giro2.out`). I due modi non danno la stessa unità (persone contro "uffici come
  Bologna"), ma dicono la stessa cosa: a mano non si fa, molte domande passeranno per silenzio.

---

### Idea B-progettisti - Ricostruzione dello stato legittimo e pre-controllo della pratica

**Cosa vendiamo e a chi:** un agente che legge i fascicoli dell'archivio comunale (licenze, condoni, CILA/SCIA
passate, anche scansioni vecchie), li confronta con la planimetria catastale e il rilievo del tecnico, elenca le
difformità e le tolleranze, e prepara il controllo della nuova pratica (completezza, vincoli, modulistica della
Soprintendenza). Lo vendiamo a **tecnici e reti di tecnici che fanno verifiche di conformità e pratiche** (es. reti
come Immodoc o CRIF RES). Firma la RTI il tecnico; la dichiarazione di conformità urbanistica nell'atto è del
venditore e il tecnico non può sostituirla (RJ002 r.32-38). Il tecnico assevera solo le **tolleranze costruttive**,
con una dichiarazione allegata all'atto di trasferimento, quando ci sono (art. 34-bis c.3 DPR 380, dal DL 76/2020,
citato in RP003 r.892-899 e RP007; testo di legge non scaricato da me).

**La RTI è obbligatoria? (prove)**
- **Per legge no.** L'atto deve indicare gli estremi del titolo edilizio, a pena di nullità (art. 46 DPR 380, RJ004
  r.203); per le Sezioni Unite 8230/2019 il contratto è valido anche se la costruzione è difforme, se il titolo
  indicato esiste ed è di quell'immobile (RJ001 r.290, r.301-302). La legge chiede la dichiarazione catastale del
  venditore (RJ003 r.23-28). Ordine Ingegneri di Bologna: "Non esiste ... alcun obbligo normativo di redazione della
  RTI" (RJ002 r.30-31); Rete Professioni Tecniche del Piemonte: "non vi è alcuna obbligatorietà", con richiamo a una
  nota dell'Antitrust del 2019 (RP003 r.45-47, nota non letta).
- **Come prassi dei notai sì, in alcuni territori.** Bologna: il Consiglio Notarile ha deciso che dal 1/9/2017 "tutti
  gli atti" di trasferimento "dovranno essere preceduti" da una relazione tecnica (RJ003 r.43-45); il Comune di
  Bologna ne misura le ricadute sull'archivio (W3015). Forlì-Cesena: RTI usata dal 2017, protocollo aggiornato nel
  2026, ma per il Notariato "la decisione finale spetta alle parti" (RJ011 r.211, r.233). Un notaio sul Carlino
  (2023): il protocollo del 2017 "prevede la richiesta, da parte del Notaio" della RTI (RP006 r.82; città non
  indicata). Toscana: un solo studio tecnico di Firenze ("i notai si rifiutano di procedere", RJ012 r.64-67) e la
  frase del venditore CRIF RES (W3023 r.67-72); **protocollo toscano non trovato**.
- **Altrove: protocolli che la raccomandano, non la chiedono per tutti gli atti.** Piemonte: vademecum della Rete
  delle Professioni Tecniche (2024, 2025) sulla "relazione di regolarità edilizia" per le compravendite, discusso con
  il Comitato Notarile del Piemonte (RP003 r.10-110). Palermo: protocollo notai-geometri del 22/12/2018 che "favorisce"
  una "Due Diligence Tecnica" (RP012). Nazionale: protocollo Consiglio Nazionale del Notariato - Geometri per una
  "perizia tecnica facoltativa" (RP016). edilizia.com: in Emilia-Romagna "non esiste una regola generale che la renda
  obbligatoria per ogni compravendita dell'intera Regione" (RP015 r.428-429).
- Conclusione: **prassi provata nella provincia di Bologna; probabile ma non provata nel resto dell'Emilia-Romagna e
  in Toscana; raccomandata, non richiesta, in Piemonte e a Palermo.**

**Chi paga oggi e quanto (prove):**
- RTI con accesso agli atti, prezzi delle **reti**: CRIF RES 450 € + 200 € di accesso agli atti = **650 € + IVA** (i 450 €
  da soli sono la "Relazione di conformità", che "differisce dalla RTI", W3023 r.44-45, r.62-66, r.82-86); Immodoc
  99 + 391 = **490 € IVA inclusa** (circa 402 € netti), accesso agli atti compreso [fonte: W3022 r.38-39, r.238],
  oltre 100 tecnici in rete [fonte: W3022 r.215]. Esclusi i diritti del Comune.
- Prezzi di **studi singoli** (altra fonte): un architetto di Como, "verifica completa" con documenti dal Comune,
  confronto col catasto e sopralluogo, 690 € + 4% di cassa = **717,60 €**, senza IVA (regime forfettario), diritti
  del Comune a parte (RP019; un solo professionista, modulo online); studio di Firenze **800-2.000 €** (RJ012 r.132);
  edilizia.com: "alcune centinaia di euro", oltre 1.000 se complessa (RP015 r.394).
- Chi paga: a Bologna chi ha i diritti sull'immobile, cioè il venditore (RJ003 r.124-125); a Firenze ed Empoli il
  venditore, a Pisa e Prato l'acquirente (RJ012 r.137).
- Compravendite 2025: Emilia-Romagna 68.348, Toscana 51.566, Italia 766.757 [fonte: W3026 r.311, r.4537, r.4548];
  provincia di Bologna 15.817 (comune 6.089 + resto 9.728, W3026 r.4903, r.5759; secondo modo con l'altra tabella:
  6.089 + 2.780 + 6.949 = 15.818).
- **Calcolo (`W2_giro2.py`, `.awk`).** È la spesa per il **servizio** del tecnico (il lavoro su cui userebbe il nostro
  agente), **non** per un software:
  - **pavimento provato** (provincia di Bologna, dove i notai la chiedono per tutti gli atti): **6,4-10,3 M€/anno**
    ai prezzi delle reti IVA esclusa; 11,4-31,6 M€ ai prezzi degli studi singoli;
  - **tetto Emilia-Romagna + Toscana** (se tutte le compravendite la facessero; quota reale **non verificata**):
    **48-78 M€/anno** ai prezzi delle reti IVA esclusa; 86-240 M€ ai prezzi degli studi singoli (secondo modo,
    altra fonte di prezzi: le reti sono la parte bassa);
  - fuori da queste regioni: tetto 345-690 M€ della versione 2 **tolto** (usava 450 €, prezzo di un altro prodotto,
    e 900 €, fascia "uffici fino a 600 mq").
- Il numero "2,0 milioni di accessi agli atti in Italia" della versione 2 è **tolto**: estendeva all'Italia il
  rapporto di Bologna, dove l'accesso agli atti è spinto dalla regola dei notai. Al suo posto il dato nazionale dei
  geometri (sopra): circa 686.000 pratiche l'anno con difficoltà sullo stato legittimo (numero di parte).
- Software per pratiche che i progettisti comprano: Blumatica "Pratiche Edilizie", modulo modelli unificati **99 € +
  IVA** [fonte: W3016]; Normo.ai (TeamSystem): **1,3 M€ di fatturato 2025 con quasi 1.500 contratti** (tutte le
  professioni, non solo edilizia) [fonte: W3018 r.91], cioè circa 870 € a contratto l'anno [deduzione].

**Le 5 caratteristiche OLIX:**
1. **Collo di bottiglia - in parte.** Archivio e accesso agli atti (W3015, W3023, W3022), Soprintendenza (W3027).
   Ma una parte è il tempo del Comune, che il prodotto non accorcia.
2. **Architettura alternativa - no.** È uno strumento che rende più veloce il tecnico: l'accesso agli atti resta.
3. **Vantaggio strutturale - in parte, non provato.** Toglie ore di lavoro esperto (lettura di carte vecchie e
   confronto); non toglie la dipendenza dall'archivio del Comune.
4. **Mercato grande - in parte, provato in Italia per il servizio.** Il servizio si paga già: 6-10 M€/anno provati
   nella provincia di Bologna (prassi dei notai per tutti gli atti); tetto 48-78 M€/anno in Emilia-Romagna e
   Toscana (quota reale non verificata). Non c'è prova che si paghi un **software AI** per questo.
5. **Nuova economia - in parte.** Si misura bene: ore del tecnico per RTI, difformità trovate, integrazioni evitate.

**Regola severa:** le piattaforme SUE dei Comuni hanno già checklist e "verifiche automatiche con motore di regole
urbanistiche" sulle pratiche nuove [fonte: W3017]; Normo.AI legge già i documenti allegati e cita le norme
[fonte: W2023 r.204-205]. Quello che **non ho visto** in nessun prodotto letto: confrontare i titoli storici
scansionati con catasto e rilievo per dire "conforme / difforme / tollerato" (**non verificato** che manchi davvero;
nessuno dei prodotti l'ho provato). Se TeamSystem lo aggiunge a Normo.AI, la regola severa colpisce.
**Concorrenti italiani da verificare (revisione giro 2, R6):** **Regulor** - il titolo del sito nel motore di ricerca è
"Il software per studi tecnici: pratiche edilizie, cantieri e AI per geometri, architetti e ingegneri"; secondo il
motore di ricerca ha un "Fascicolo Digitale dell'Immobile" in cui "carichi il PDF, l'AI estrae tipo, numero, data ed
ente e ricostruisce la timeline". La pagina è **bloccata** (RJ008, RJ008b, RP009: proxy 502): cosa fa davvero e quanto
costa **non verificato**. Si avvicina alla parte "leggere i titoli"; se fa anche il confronto con catasto e rilievo
non lo so. **Immodoc** annuncia un "Fascicolo Digitale" ("COMING SOON", W3022 r.223-225): è un cliente previsto che
potrebbe farselo da solo. **Cementum.AI** (Torino, fondata nel 2026): "converte le norme urbanistiche ed edilizie in
dati strutturati per controlli automatici di conformità" (Stanford CodeX, RP013 r.23, r.29-32; scheda di un elenco,
non il sito): tocca la parte "pre-controllo della pratica", non la lettura dei titoli storici. Un concorrente prova
che qualcuno crede alla domanda: non chiude l'idea, ma la scritta "nessuno lo fa" non regge più.

**Come si misura il risultato per farsi pagare a risultato:** ore del tecnico per RTI prima/dopo (cronometrate su
pratiche reali); numero di difformità trovate dall'agente e confermate dal tecnico; per le pratiche con vincolo,
richieste di integrazione della Soprintendenza prima/dopo. Pagamento: prezzo fisso per verifica nel pilot, poi
percentuale delle ore risparmiate.

**Prova che decide:** (0) gratis, subito, se Mirko dice sì: provare Regulor (registrazione o demo) e vedere se
confronta i titoli con catasto e rilievo. (1) gratis: cercare dati pubblici di altri Comuni (numero di accessi agli
atti e di titoli) per capire se Bologna è tipica; nel giro 3 ho cercato Milano, Torino, Firenze, Roma, Brescia e non ho
trovato numeri annui (RP021-RP023). (2) con un partner: 10 RTI già fatte da un
tecnico, con i documenti dell'archivio e il rilievo; l'agente rifà il confronto; si contano difformità trovate e ore.
Costo: token. Macchina Linux 4 CPU/16 GB. I fascicoli non sono pubblici (dati personali): senza un tecnico non si fa.

**Esito: candidato debole, il più promettente del tema** - è l'unica variante con una spesa italiana provata: la RTI
(400-650 € IVA esclusa dalle reti, 718-2.000 € dagli studi singoli) che i notai di Bologna chiedono per tutti gli
atti dal 2017 (6-10 M€/anno provati; tetto 48-78 M€ in Emilia-Romagna e Toscana, quota non verificata). La RTI non è
obbligatoria per legge. Manca la prova che si paghi un software; c'è almeno un concorrente da verificare (Regulor);
il vantaggio OLIX è debole.

---

### Idea B-comuni - Triage delle domande di condono riattivate (solo se la legge passa)

**Cosa vendiamo e a chi:** un agente che legge ogni domanda riattivata e la classifica: incompleta o
"inconfigurabile", oblazione non pagata, vincolo che richiede parere (da chiedere entro 10 mesi), rischio sismico o
idrogeologico; prepara la bozza di istruttoria e l'elenco delle domande da esaminare prima che scatti il silenzio.
Lo vendiamo ai **Comuni con molte pendenze** (Campania e Sud: W2021, W3003 r.139). Firma il funzionario.

**Chi paga e quanto:** il Comune. Fonti possibili: metà del diritto di istruttoria (1.000-2.000 € a pratica, bozze,
W3003 r.122-124, **non legge**); fondo di 100 M€/anno chiesto dall'opposizione (proposta, RA006 r.86-88; "poco più di
70 euro a pratica", W3004 r.350-351). Oggi un piccolo Comune spende 3.600-4.100 € + IVA per adeguare il software SUE,
pagati con un contributo PNRR forfettario di 5.898,31 € [fonte: W3019 r.236-246; W3020 r.191, r.212]. Affidamento
diretto possibile sotto 140.000 € [fonte: W3019 r.206-208]. Prezzo di software di istruttoria comprato da un Comune:
**non trovato** (Firenze 420.686,50 € solo dal motore di ricerca, RA019-RA021 bloccate).

**Come si misura il risultato:** domande con richiesta di parere trasmessa entro 10 mesi (se no il Comune restituisce
il contributo e i funzionari rischiano il danno erariale, W3012 r.239); domande decise prima del silenzio; ore per
domanda. Pagamento a pratica istruita entro i termini.

**Le 5 caratteristiche OLIX:** 1 sì (milioni di pratiche, uffici senza personale: W2021, W3004); 2 in parte; 3 in
parte; 4 **non provato** (nessun Comune paga oggi); 5 in parte (fondi legati alla pratica, se la legge passa).
**Regola severa:** le piattaforme SUE hanno già sanatorie e condoni nel flusso [fonte: W3017]; nessuna dichiara di
leggere i fascicoli di carta degli anni '80 (non verificato).

**Prova che decide:** prima di tutto, il testo approvato della legge di bilancio (entro il 31/12/2026): se il condono
non passa, B-comuni cade da sola. Se passa: 50 fascicoli di un Comune (non pubblici) e confronto con l'esito del
funzionario. Costo: token.

**Esito: candidato debole, condizionato alla legge** - bisogno enorme, ma cliente pubblico, fondi incerti, nessuna
prova di pagamento, e il silenzio "in deroga ai requisiti" toglie al cittadino il motivo di comprare.

### Concorrenti e prove dagli USA (per tutte e due le B)
- GreenLite: 49,5 M$ (Insight Partners) [fonte: W2001]; "quasi cento clienti Fortune 500" (**numero del
  venditore**, W2001 r.38); **prezzo per progetto** "in base a perimetro, giurisdizioni e livello di servizio";
  il calcolatore dei "ricavi recuperati" usa valori "illustrativi" [fonte: W2028 r.176, r.199-200]: è un argomento
  di vendita, **non un pagamento a percentuale**. Nessun esempio letto di pagamento a risultato.
- "Quasi un quarto degli stati USA ha **portato avanti** proposte di legge" sul Private Plan Review (W2001 r.34:
  "advanced", non per forza approvate).
- Honolulu (CivCheck): cicli da 3,4 a 1,4, giorni da 73 a 32,5; numeri dati **insieme** da funzionari della città e
  da CivCheck, solo case uni-bifamiliari, con il cambio di tutta la piattaforma (HNL Build) nello stesso periodo, e
  7,7 contro 23,5 correzioni è chi usa CivCheck contro chi no [fonte: W2006 r.76-85]: l'effetto del solo pre-controllo
  non è isolato. Dati più indipendenti: Seattle (pilota della città: -50% giorni di accettazione, -35% cicli, ma non
  adottato) e la mediana Civil Beat (-40% di attesa) [fonte: W2006 r.79-80, r.89-91]; Louisville: test con "50% o più" di
  rinvii evitabili in meno (portavoce del sindaco, fase di test) [fonte: W2006 r.70]. Denver: 4,6 M$ in 5 anni
  [fonte: W2006].
- Italia: Normo.AI/TeamSystem (W2023, W3018); piattaforme SUE (W3017); reti di verifiche (W3022, W3023); **Regulor**
  (AI che legge i titoli e ricostruisce la storia dell'immobile, solo dal motore di ricerca: pagina bloccata) e
  **Cementum.AI** (Torino 2026, controlli automatici di conformità alle norme urbanistiche, RP013): **da verificare**.
  "EdilIA" (RA009) è un pesce d'aprile, non un concorrente.

---

## Idea C - Studi di connessione alla rete elettrica

**Cosa vendiamo e a chi:** un agente che prepara i dati, lancia e rilancia gli studi di connessione col software del
gestore, per sviluppatori e gestori di rete. Firma l'ingegnere del gestore.

### Le 5 caratteristiche OLIX
1. **Collo di bottiglia - sì.** "Molte DSO hanno carenza di personale tecnico qualificato" [fonte: W2018]; 830 GW in
   coda in 8 paesi, oltre 11.000 richieste l'anno per DSO [fonte: W2019]; Italia 341 GW, 6.097 pratiche [fonte: W2014].
2. **Architettura alternativa - sì, ma la fanno già altri.**
3. **Vantaggio strutturale - in parte.** "L'AI non è la soluzione magica" [fonte: W2015].
4. **Mercato grande - sì.** Ma con giganti.
5. **Nuova economia - in parte.** Penali FERC: 60 giorni di ritardo = 60.000-150.000 $ [fonte: W2008; `W2_rete.py`].

### Regola severa
**Colpisce**: AWS lavora "nell'ambiente che già usate" [fonte: W2002]; Piq "sta sopra il software esistente" [fonte: W2003].

### (1)-(4)
AWS con Duke Energy, Google/Tapestry con PJM, Piq 5 M$, ThinkLabs (bloccata) [fonti: W2002, W2015, W2003, W2004].
In casa: e-distribuzione 56% e 65%, E.ON, Energienetze Steiermark [fonte: W2018]. In Italia il blocco principale
sarebbe la "saturazione virtuale" da richieste speculative: **non verificato** (solo dal motore di ricerca, W2014 è
dietro abbonamento). Non difendibile contro AWS/Google [deduzione].

### Esito: **candidato debole (quasi scartato)** - bisogno vero, coperto da gestori in casa e grandi cloud; regola
severa non soddisfatta. La ragione italiana (saturazione virtuale) è **non verificata**.

---

## Idea D - Farmacovigilanza: lavorazione dei casi di reazione avversa

**Cosa vendiamo e a chi:** agente che lavora i casi (ICSR) dall'arrivo all'invio, per aziende farmaceutiche
**medie**. Firma la persona qualificata / il medico della sicurezza (norma non letta).

- Collo di bottiglia: oltre 2,5 milioni di casi l'anno solo in FAERS; "**fino a** otto ore" a caso a mano (massimo,
  numero del venditore Capgemini) [fonte: W2029 r.90]; Graph AI: "da **oltre tre ore**" a meno di 10 minuti
  [fonte: W2011 r.35]; scadenza 15 giorni per i casi gravi [fonte: W2029].
- Già fatto: Graph AI, 13,3 M$ (Insight Partners), -66% costi (venditore) [fonte: W2011]; Capgemini lo vende come
  servizio [fonte: W2029].
- Calcolo (`W2_fv_v2.py` / `.awk`, due venditori diversi): risparmio **per caso** tra 2,8 ore (Graph AI, minimo) e
  7,5 ore (Capgemini, massimo); a 30-60 €/ora (**ipotesi**) = 85-450 € a caso. **Ipotesi in più:** le fonti parlano
  di tempo di lavorazione del caso ("turnaround", W2029 r.88-91; W2011 r.35), non per forza di ore di lavoro della
  persona; il calcolo le tratta come uguali, quindi il risparmio in € può essere più basso. Il totale "300-1.200 M€" della
  versione 1 contava tutti i casi FAERS di tutte le aziende, anche le grandi: **tolto** perché fuori dalla riga "a
  chi". Quanti casi lavorano le aziende medie: **non trovato**, mercato non calcolato.
- Regola severa: in parte colpita (Graph AI e Capgemini inseriscono l'AI nel processo esistente).
- Prova: i casi reali non sono pubblici; non si fa gratis.

### Esito: **candidato debole** - mercato pagato ma affollato; vendita a farmaceutiche con validazione GxP, difficile
per un fondatore solo [deduzione]; dimensione per le aziende medie non misurata.

---

## Altri settori della lista, guardati poco
- **Manutenzione aeronautica:** carenza di meccanici certificati, lavoro fisico [fonte: W2012]. Non adatto.
- **Verificatori impianti, auditor ISO, periti, traduttori giurati, controllo qualità:** non studiati.

## Classifica finale (versione 2)
1. **B-progettisti - stato legittimo e pre-controllo pratica: debole, il più promettente** (unica spesa italiana
   provata: la RTI che i notai di Bologna chiedono per tutti gli atti, 6-10 M€/anno nella provincia; tetto 48-78
   M€/anno in Emilia-Romagna e Toscana, quota non verificata; la RTI non è obbligatoria per legge; manca la prova sul
   software; Regulor da verificare).
2. **A - fascicolo MDR: debole** (24-193 M€/anno di valutazioni nuove nei 12 mesi dopo le scadenze del Reg.
   2023/607, tre serie entro il 26%; spesa a regime dopo il 2028 non stimata).
3. **B-comuni - triage condoni: debole, condizionato** alla legge di bilancio (non approvata al 14/12/2026).
4. **D - farmacovigilanza: debole.**
5. **C - studi di rete: debole, quasi scartato.**
Nessuna idea è scartata: non ho prove che siano sbagliate. La versione 1 metteva B "candidato forte": i dati nuovi
(permessi circa 1% dei titoli a Bologna; nessun pagamento italiano per la pre-istruttoria; condono non legge) non lo
reggono.

## Cosa non ho potuto verificare
- Quota nazionale di CILA / SCIA / permessi: solo Bologna (W3013, W3015); Firenze bloccata (W3014).
- Tempi medi delle Soprintendenze e numero di pareri l'anno: non trovati (W3028, W3029 bloccate).
- Quante richieste di integrazione ci sono in Italia: solo testimonianze (W3027, RA018).
- Testo definitivo del condono: al 14/12/2026 c'è solo un accordo politico; le versioni si contraddicono sui vincoli.
- Se la modifica all'art. 9-bis (stato legittimo) resta nel testo finale.
- Quota di compravendite con RTI fuori dalla provincia di Bologna; protocollo dei notai in Toscana e "accordo
  regionale" in Emilia-Romagna (RJ003 r.52): non trovati. La frase "sempre richiesta" è di un venditore (W3023).
- Regulor e Cementum.AI: cosa fanno davvero e quanto costano (Regulor bloccata, RP009; Cementum solo da un elenco).
- Delega per il "fascicolo digitale" degli edifici (DDL Codice dell'edilizia, RP026; memoria alla Camera RP010
  bloccata): se e quando diventa legge, e se lo stato legittimo verrà estratto in automatico. Se succede, **rischio**
  per B-progettisti (meno ricostruzioni a mano) ma anche **occasione** (qualcuno deve riempire il fascicolo degli
  edifici esistenti).
- Indagine dei geometri (RP001): metodo e campione non letti; è una parte interessata.
- Spesa MDR a regime dopo la fine della transizione (2027/2028): non stimata.
- Prezzo di un software di pre-istruttoria per Comuni o progettisti in Italia; prezzo di Normo.AI.
- Prezzi dei pacchetti Johner "AI TD review" (W2010, W3030 bloccate).
- Se la riforma MDR del 16/12/2025 è approvata.
- Ore reali per un giro di domande NB, per una pratica di condono, per una RTI: nei calcoli sono **ipotesi**.
- Numeri dei venditori (GreenLite, AWS, Piq, Graph AI, Capgemini, Johner, CRIF RES, Immodoc): non verificabili.
- Chi deve firmare in farmacovigilanza: norma non letta.
- Se Normo.AI controlla una pratica intera o confronta titoli storici: non l'ho provato.
- Lettura del grafico W2005 (serie dei certificati): ricostruita dall'ordine dei valori nel testo estratto e
  controllata con le note del grafico; un valore fuori posto (1.829) l'ho attribuito a S#3.
