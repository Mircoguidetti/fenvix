# Risposta alla revisione W2 - giro 1 (14/12/2026)

Autore della scheda: Claude (sotto-agente). Risponde a `revisione-W2-giro1.md`.
Scheda corretta: `temi/W2-esperti-scarsi.md` (versione 2). Calcoli nuovi: `calcoli/W2_mdr_v2.*`,
`calcoli/W2_edilizia_v2.*`, `calcoli/W2_fv_v2.*` (Python = metodo 1, awk = metodo 2 con altra fonte o altro
procedimento; uscite `.out` / `_awk.out`). Fonti nuove: W3001-W3033 (elenco, letture e bloccate in cima alla scheda).
Nessun commit.

Metodo seguito per ogni rilievo: **prima** ho cercato prove che il rilievo fosse sbagliato (codice, fonti già
scaricate, fonti nuove). Ho dato ragione solo con la prova in mano. Riepilogo: **17 rilievi, 16 accettati, 1 accettato
in parte** (B5). Nessun rilievo respinto: le difese che ho trovato riducono la portata di B1, B2 e B3 ma non li
smontano. Nessuna idea scartata.

---

## Idea B (pratiche edilizie)

### B1 (alta) - "Il vantaggio lo dà già la legge, non il prodotto" - **ACCETTATO**
- **Difesa tentata.** (a) La completezza conta davvero: due sentenze del Consiglio di Stato del 2026 negano il
  silenzio-assenso per un elemento mancante (asseverazione energetica; relazione sulle rinnovabili) [W2026 r.193-194].
  (b) Gli arretrati sui permessi esistono nonostante il silenzio (RA017 r.1716). Quindi la "domanda completa" ha un
  valore.
- **Perché la difesa non basta (prova nuova).** I permessi di costruire sono circa l'1% dei titoli: Bologna 2017-2025
  718 permessi su 77.470 titoli = **0,93%** [W3013 r.100; `W2_edilizia_v2.out`]; secondo modo, tabella annuale
  2015-2019 dello stesso Comune: 0,65-1,33% [W3015; `W2_edilizia_v2_awk.out`]. Per CILA e SCIA non si aspetta il
  Comune (RA004 r.201-208; RA002 r.203). Quindi la frase "con la domanda completa il tempo dell'istruttore smette di
  bloccare" valeva per circa l'1% delle pratiche, e lo strumento giuridico esiste già.
- **Correzione.** Nella scheda: caratteristiche 2 e 3 riscritte; B separata in B-progettisti (caratteristica 2 = "no",
  3 = "in parte, non provato") e B-comuni. Il valore del prodotto spostato dove sono le prove del collo di
  bottiglia: archivio e stato legittimo (Bologna 15.919 accessi agli atti contro 12.785 titoli nel 2018, W3015),
  Soprintendenza (W3027), controlli del Comune (W3005).

### B2 (alta) - "Per i condoni il silenzio scatta anche su domande incomplete" - **ACCETTATO**
- **Difesa tentata.** Il testo del 10/12 esclude dal silenzio le istanze "inconfigurabili" (richiedente non
  individuato, mancano gli elementi minimi dell'opera, fuori termine) e quelle con oblazione o contributo non pagati
  [W3006 r.417-425]: al cittadino serve comunque un dossier minimo.
- **Perché non basta.** Lo stesso testo dice che il silenzio opera "anche in deroga ai requisiti sostanziali"
  [W3006 r.417]; Smart Ingegnere: "anche su domande incomplete" [W3003 r.132]. Il dossier minimo (copia della domanda,
  ricevute, contributo) è poco lavoro: non regge un prodotto. Il silenzio dell'art. 20 c.8 non vale per le sanatorie
  (W2026 r.187): il rilievo è giusto anche su questo.
- **Correzione.** B divisa in due idee con "cosa vendiamo e a chi", chi paga, misura del risultato e prova che decide
  (scheda, sezioni B-progettisti e B-comuni). Il cliente del condono è il Comune; il valore misurabile è nuovo e
  verificato: se il Comune non chiede il parere entro 10 mesi **restituisce il contributo con gli interessi** e i
  funzionari rischiano un danno erariale di almeno tre volte [W3012 r.239; W3010; W3011 r.175].

### B3 (alta) - "'Candidato forte' senza un dato che qualcuno in Italia paghi" - **ACCETTATO**
- **Difesa tentata (e in parte riuscita).** Ho cercato pagamenti italiani e li ho trovati, ma per un servizio vicino,
  non per la pre-istruttoria:
  - verifiche di conformità prima del rogito: CRIF RES 450 € + IVA (+200 € con accesso agli atti) [W3023 r.44-45,
    r.85-86]; Immodoc 490 € [W3022 r.238]; per CRIF RES in Emilia-Romagna e Toscana la RTI "viene sempre richiesta
    dal notaio" [W3023 r.67-72, frase del venditore]; 119.914 compravendite in quelle due regioni nel 2025
    [W3026 r.4537, r.4548] → **54-78 M€/anno già spesi** [`W2_edilizia_v2.out`];
  - Normo.ai: 1,3 M€ di fatturato 2025, quasi 1.500 contratti [W3018 r.91] (tutte le professioni);
  - piccoli Comuni: 3.600-4.100 € + IVA per adeguare il SUE, con fondi PNRR [W3019 r.236-246; W3020 r.212].
- **Perché resta giusto.** Nessuna prova che qualcuno paghi un **software** di pre-istruttoria o di ricostruzione
  dello stato legittimo; per i Comuni nessun budget per l'istruttoria; il condono non è legge.
- **Correzione.** Esito B cambiato: **B-progettisti "debole, il più promettente del tema"** (spesa italiana provata per
  il servizio), **B-comuni "debole, condizionato alla legge"**. Non "forte". Dati, fonte e calcolo sono sopra.

### B4 (media) - "GreenLite non si fa pagare a risultato" - **ACCETTATO**
- **Difesa tentata.** GreenLite ha un calcolatore dei ricavi recuperati [W2028 r.170-187]: misura il risultato.
- **Perché non basta.** Il prezzo è "per progetto, in base a perimetro, giurisdizioni e livello di servizio"
  [W2028 r.199]; i valori del calcolatore sono "illustrativi" [W2028 r.176]. È un argomento di vendita.
- **Correzione.** Scheda: "nessun esempio letto di pagamento a percentuale"; caratteristica 5 di B a "in parte".

### B5 (media) - "Honolulu non è misurato da un ente pubblico" - **ACCETTATO IN PARTE**
- **Difesa (riuscita in parte).** I numeri non vengono solo dal venditore: "both officials from the city and county
  of Honolulu and CivCheck told Stateline" [W2006 r.85]. La città li sottoscrive.
- **Dove il revisore ha ragione.** Non è una misura indipendente; solo case uni-bifamiliari [W2006 r.84]; cambio di
  piattaforma HNL Build nello stesso periodo [r.76-79]; 7,7 contro 23,5 è utenti contro non utenti [r.85].
- **Correzione.** Scheda: "numeri dati insieme da città e venditore, effetto del pre-controllo non isolato"; aggiunti
  Seattle (-50% giorni di accettazione, -35% cicli, pilota della città non adottato, r.89-91), mediana Civil Beat
  (-40%, r.79-80), Louisville ("50% o più" di rinvii evitabili in meno, in test, r.70).

### B6 (media) - "Calcolo condoni appeso a una bozza; awk non indipendente" - **ACCETTATO**
- **Difesa tentata.** Nessuna: l'awk del giro 1 ripeteva la formula (W2_edilizia.awk r.5-8).
- **Correzione.** `W2_edilizia_v2.py`: calcolo per ogni bozza, compresa quella dell'accordo del 13/12 (riattivazione
  per tutto il 2027, 12/24 mesi; W3011 r.118, W3010): **1.700-9.800 persone** se tutte riattivate; il programma dà
  anche il valore per ogni 10% riattivato e dice "tutte riattivate = ipotesi". `W2_edilizia_v2.awk`: secondo modo
  senza ore ipotizzate, dalla velocità storica osservata a Bologna (condono 1985: 3.877 domande l'anno, W3013 r.85):
  servono **258-366 volte** quella velocità. Unità diverse (persone / "uffici come Bologna"), stesso verdetto: a mano
  non si fa.

### B7 (media) - "Normo.AI analizza già documenti allegati" - **ACCETTATO**
- **Difesa tentata.** Normo.AI non dichiara di controllare una pratica intera.
- **Perché non basta.** "Allega i documenti da analizzare. Normo.AI studia il caso e prepara un elaborato" [W2023
  r.204-205]; legge anche "checklist e archivi proprietari" [r.220]. In più le piattaforme SUE dei Comuni dichiarano
  "verifiche automatiche con motore di regole urbanistiche" [W3017].
- **Correzione.** Regola severa riscritta: cosa servirebbe che non ho visto (confronto titoli storici scansionati /
  catasto / rilievo con esito "conforme, difforme, tollerato"), segnato **non verificato**.

### B8 (bassa) - Dettagli - **ACCETTATO**
- c.8 vale per tutti i vincoli (RA001 r.558): corretto nella sezione "Perché la versione 1 non reggeva".
- "3 milioni": ora attribuito al Sole 24 Ore, "incerti" (W2021 r.55).
- "Quasi cento Fortune 500": segnato numero del venditore (W2001 r.38).
- "Un quarto degli stati": ora "ha portato avanti proposte" ("advanced", W2001 r.34).
- DDL paesaggio: la frase è stata tolta dalla scheda (non regge più nessun punto).

### B9 (media) - "La prova che decide non decide chi paga" - **ACCETTATO**
- **Correzione.** Fatta subito la prova gratuita sulla domanda indicata dal revisore: peso dei permessi (circa 1% a
  Bologna, W3013 e W3015) e accessi agli atti (W3015). Nuove prove che decidono, per ciascuna B: B-progettisti, prima
  dati pubblici di altri Comuni (con il "sì" di Mirko), poi 10 RTI reali con un tecnico; B-comuni, prima il testo
  approvato della legge di bilancio (entro il 31/12/2026). Dati pubblici per tipo di titolo a livello nazionale: **non
  trovati** (ISTAT conta solo nuove costruzioni e ampliamenti).

### Domande del revisore sull'idea B (punto 2 della revisione): risposte con le prove nuove
- **(a) Peso di permessi e sanatorie.** Permessi circa 1% dei titoli a Bologna (sopra). Sanatorie: a Bologna 19.697
  pratiche di sanatoria 2017-2025, "a dominare sono le Cila" [W3013 r.100]; il rapporto con i 77.470 titoli non è
  chiaro dalla fonte (forse sono contate dentro). Dato nazionale: **non trovato**.
- **(b) Collo di bottiglia del progettista.** Archivio/accesso agli atti (W3015, W3023 r.147, W3022 r.225);
  Soprintendenza (W3027: personale, qualità delle pratiche, integrazioni, rigetto se non esaustive); autorizzazioni
  paesaggistiche più frequenti dei permessi a Bologna (0,7-7,2 per permesso, W3015). Tempi medi nazionali delle
  Soprintendenze e numero di integrazioni: **non trovati** (W3028, W3029 bloccate). Conferenze di servizi: nessun dato
  trovato.
- **(c) Chi paga e quanto.** Servizi di verifica 450-900 € (W3022, W3023); software pratiche 99 € + IVA (W3016);
  Normo.ai circa 870 € a contratto l'anno [deduzione da W3018 r.91]; piccoli Comuni 3.600-4.100 € + IVA per il SUE
  (W3019, W3020). Prezzo di Normo.AI per l'edilizia: **non trovato**. Firenze 420.686,50 €: ancora non verificato.
- **(d) Condono a oggi.** Non è legge. Accordo di maggioranza del 13/12 su una riformulazione che diventerà un
  emendamento dei relatori; commissione Bilancio dal 15/12; poi Aula e Senato (W3012 r.238-240; W3011 r.89-91).
  Dettagli e contraddizioni sui vincoli nella scheda.

---

## Idea A (fascicolo MDR)

### A1 (media) - "I due metodi non contano la stessa cosa" - **ACCETTATO**
- **Difesa tentata.** La versione 1 lo ammetteva già (r.106-108). Ma ammetterlo non rispetta la regola "rifatto in
  un secondo modo indipendente".
- **Correzione.** Secondo modo nuovo, con un'altra serie della stessa fonte: **certificati rilasciati per la prima
  volta** (QMS + prodotto, W2005 r.474-511) invece delle domande. Risultato 2025: metodo 1 (domande) 35-221 M€,
  metodo 2 (certificati) 32-206 M€, rapporto **1,07** [`W2_mdr_v2.out`, `W2_mdr_v2_awk.out`]. Nel 2024 il rapporto è
  3,2 (domande con modifiche e pratiche aperte): scritto. Il calcolo 0,8-1,3 miliardi ora è solo "tetto teorico,
  ipotesi 40% senza fonte" (implica 648 ore NB per domanda contro 18-179 del listino).
- Nota onesta: la lettura del grafico dei certificati l'ho ricostruita dall'ordine dei valori nel testo del PDF e
  controllata con le note (asterischi in S#4 e S#19, aumento S#1-S#3); un valore (1.829) l'ho attribuito a S#3.

### A2 (media) - "'Domande nuove' comprende le modifiche" - **ACCETTATO**
- **Difesa tentata.** Nessuna: W2005 r.337 dice "applications lodged for changes of existing MDR certificates".
- **Correzione.** Scheda: "domande presentate (nuove + modifiche)"; il dato più solido ora viene dai certificati nuovi.

### A3 (media) - "Johner 4.900 € non è un prezzo di mercato" - **ACCETTATO**
- **Difesa tentata.** Ho riprovato la pagina del prodotto Johner "AI TD review": ancora HTTP 404 (W3030). Ho cercato
  un altro prezzo pubblico: TEF-Health/Karolinska, progetto di 200 ore a 23.000 € prezzo pieno indicativo [W3032
  r.118-119], ma è un servizio completo, non la sola pre-verifica.
- **Correzione.** Scheda: "esperimento una tantum di un consulente (pausa di Natale)" [W2016 r.443-479]; mercato a
  quel prezzo segnato "non prezzo di mercato"; aggiunto il prezzo TEF con la sua etichetta; prezzo di un prodotto di
  sola pre-verifica **non verificato**.

### A4 (bassa) - Flinn "Series A" e riforma "IIa/IIb" - **ACCETTATO**
- Flinn: la fonte dice "additional funding" [W2017 r.90]. Corretto.
- Riforma: le fonti dicono validità di 5 anni tolta, tempi massimi NB, dialogo strutturato, tecnologie consolidate,
  "classi più basse per alcuni dispositivi, incluso il software" [W2033 r.61-73; W2034 r.144]. "IIa/IIb" tolto.

---

## Idea C (studi di rete)

### C1 (bassa) - "'Saturazione virtuale' usata come conclusione" - **ACCETTATO**
- **Difesa tentata.** W2014 è dietro abbonamento: si legge solo il primo paragrafo; non ho altra fonte letta.
- **Correzione.** Nell'esito della scheda: "la ragione italiana (saturazione virtuale) è non verificata".

---

## Idea D (farmacovigilanza)

### D1 (media) - "'4-8 ore' non è nella fonte" - **ACCETTATO**
- **Difesa tentata.** Nessuna: W2029 r.90 dice "up to eight hours"; W2011 r.35 dice "more than three hours".
- **Correzione.** Scheda: "fino a 8 ore (Capgemini, massimo, venditore); oltre 3 ore (Graph AI)". Calcolo nuovo per
  caso con due venditori diversi: 2,8-7,5 ore risparmiate, 85-450 € a caso a 30-60 €/ora (ipotesi)
  [`W2_fv_v2.out`, `W2_fv_v2_awk.out`].

### D2 (media) - "Il numero di mercato è fuori dalla riga 'a chi'" - **ACCETTATO**
- **Difesa tentata.** Ho cercato quanti casi lavorano le aziende medie: non trovato.
- **Correzione.** Il totale 300-1.200 M€ (tutti i casi FAERS, tutte le aziende) è **tolto** dalla scheda, come chiede
  CLAUDE.md. Resta il valore per caso; il mercato delle aziende medie è "non calcolato".

---

## Generale

### G1 (media) - "Gli awk non sono un secondo modo indipendente" - **ACCETTATO**
- **Difesa tentata.** Nessuna: W2_mdr.awk, W2_edilizia.awk e W2_fv.awk ripetono le formule del Python.
- **Correzione.** Nuovi file `_v2`: MDR awk usa un'altra serie (certificati, non domande); edilizia awk usa altre
  fonti e un altro procedimento (tabella annuale Bologna 2015-2019; velocità storica del condono; accessi agli atti
  per compravendita); FV awk usa un altro venditore (Graph AI invece di Capgemini). I file del giro 1 restano come
  storia; la scheda dice che non erano indipendenti. `W2_rete.*` non rifatto: i numeri di C sono letture dirette
  delle fonti (controlli 55-60 del revisore: tutti OK), nessuna stima da verificare.

---

## Controlli del revisore che non erano rilievi
- #39 "EdilIA" (RA009) è un pesce d'aprile: segnato nella scheda come "non è un concorrente".
- #43 e #50-#53: coperti da A2, A3, A4.
- #61: coperto da D1.

## Cosa resta da fare (serve il "sì" di Mirko, un passo alla volta)
1. Dati pubblici di altri Comuni su accessi agli atti e titoli (per capire se Bologna è tipica).
2. Dopo il 31/12/2026: leggere il testo approvato della legge di bilancio sul condono (decide B-comuni).
3. Per B-progettisti e A: le prove con un partner (tecnico o fabbricante) richiedono contatti: da autorizzare.
