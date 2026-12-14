# T3: ricerca libera "stile OLIX" fuori da memoria e calcolo/energia (14/12/2026)

Ricercatore del tema T3. Metodo: `istruzioni-giro-olix.md` e `istruzioni-ricercatori.md` (WebSearch per trovare,
`prendi.py` per scaricare, lettura con `sed -n`). Nessun commit, nessun contatto, nessuna spesa.

**Aggiornata il 14/12/2026 dopo la revisione esterna** (`revisione-T-giro1.md`; risposta punto per punto in
`risposta-revisione-T-giro1.md`). Le parti cambiate sono segnate "(dopo revisione)".
**Corretta ancora dopo il giro 2** (`revisione-T-giro2.md`; risposta in `risposta-revisione-T-giro2.md`): parti segnate
"(giro 2)". Calcoli nuovi o rifatti: `calcoli/T3_snowflake_configurato.py` e `.awk` (motore al secondo, result cache
non garantito), `calcoli/T3_pentest.py` e `.awk` (idea 5).
**Corretta dopo il giro 3** (`revisione-T-giro3.md`; risposta in `risposta-revisione-T-giro3.md`): parti segnate
"(giro 3)". `calcoli/T3_pentest.py` riscritto nei testi (numeri uguali).

## Pagine

**Lette per intero (27), contate a parte come chiede il revisore (dopo revisione):**
- tutte le righe (21): T3001, T3004, T3005, T3006, T3007, T3008, T3010, T3011, T3012, T3014, T3015, T3019, T3020,
  T3022, T3024, T3025, T3026, T3027, T3029, T3033, T3036;
- con filtro sulle righe corte, poi **rilette per intero dopo la revisione** con le righe corte riunite alle frasi,
  perché reggono un verdetto (2): T3018 (Sentinel), T3034 (Oracle Java); T3017 (Iceberg): ricontrollata solo la riga
  usata (627) e il contesto;
- solo con filtro sulle righe corte (3): T3030, T3031, T3035.
**Aggiunte dopo la revisione, lette per intero:** T4002 (Snowflake, result cache), R2005 (Snowflake, interactive
warehouse; scaricata dal revisore, riletta da me con le righe unite), R2004 (note di rilascio: solo la data).

**Bloccate (9):** T3002 Greybeam su ghost.org (403), T3003 VentureBeat su Espresso AI (429), T3009 prezzi Keebo
(403), T3013 Greybeam su f4.fund (403), T3016 blog Oracle prezzi PMI di Java (403), T3021 comunicato XBOW 120 M$
(403), T3023 prezzi dei pentest UE/UK (403), T3028 prezzi Keebo su G2 (403), T3032 risultati Snowflake su ppc.land
(403).

**Note di onestà sul metodo:**
- Per le pagine lunghe (T3017, T3018, T3030, T3031, T3034, T3035) ho letto tutto il testo ma con un filtro che
  nasconde le righe molto corte (menu, pulsanti, date dell'indice). Una frase importante di poche parole potrebbe
  essermi sfuggita.
- T3030 doveva essere un articolo di Licenseware su Oracle Java; il sito ha restituito la home page. Ho letto
  quella e la uso solo per cosa vende Licenseware.
- Alcuni fatti vengono solo dal riassunto di WebSearch e non da una pagina letta: li segno **[solo ricerca, pagina
  non letta]**. Non valgono come prova piena.

## Metodo al contrario: startup 2024-2026 con soldi veri e architettura alternativa

| Startup | Soldi | Cosa toglie | Fonte |
|---|---|---|---|
| WarpStream (Kafka senza dischi) | 20 M$, comprata da Confluent a settembre 2024 | dischi locali e traffico tra zone del cloud: S3 fa da disco e da rete | T3001 |
| Vega (sicurezza) | 65 M$, valutata 400 M$ (settembre 2025) | il magazzino centrale del SIEM: analizza i log dove stanno | T3005 |
| HeroDevs (software a fine vita) | 125 M$ da PSG (luglio 2025), oltre 800 aziende clienti | l'obbligo di migrare: tiene in vita versioni vecchie con patch | T3004, T3014 |
| Moderne (migrazioni del codice) | 30 M$ Serie B (febbraio 2025), circa 50 M$ in tutto | il lavoro manuale delle migrazioni, fatto da consulenti | T3011 |
| Greybeam (Snowflake) | seed nel 2025, cifra non trovata | il warehouse Snowflake per le query di lettura: le esegue su DuckDB | T3012 |
| Espresso AI (Snowflake) | 11 M$ seed (maggio 2024) | spreco di calcolo Snowflake (prima SQL, poi instradamento) | [solo ricerca, pagina non letta: T3003 bloccata] |
| Tigris (archiviazione) | 25 M$ Serie A (ottobre 2025) | i costi di uscita dei dati (egress) dei grandi cloud | T3019 |
| Horizon3 (test di intrusione) | 100 M$ (2025), poi 250 M$ a 2 mld $ di valutazione (agosto 2026) | il campione annuale del 5% (giro 3: per il venditore il pentest umano "won't disappear", si aggiunge) | T3022 riga 89 |
| XBOW (test di intrusione) | 75 M$ Serie B, 117 M$ in tutto; poi 120 M$ Serie C nel 2026 | il pentester umano | T3026; Serie C [solo ricerca, T3021 bloccata] |
| Realm, DataBahn, Axoflow (dati di sicurezza) | 15, 17, 7 M$ (2025) | volume di dati mandato al SIEM (filtro prima) | [solo ricerca, pagine non lette] |

Per ognuna ho cercato un mercato più piccolo e vicino, fattibile in solo software da un fondatore solo. Le schede
sotto sono le cinque idee che ne escono. Le altre sono nella tabella "Guardate e scartate subito".

---

## Idea 1: spostare le query delle dashboard da Snowflake a DuckDB

**Cosa vendiamo e a chi:** un instradatore che manda le query di sola lettura (dashboard, analisi interne,
dashboard date ai clienti) da Snowflake a DuckDB, ad aziende che spendono 50-300 k$ l'anno di Snowflake; pilot a
prezzo fisso, poi il 25% dei crediti Snowflake risparmiati, misurati dal contatore di Snowflake stesso.

Vicina a un'idea già studiata? In parte alla "bolletta Datadog" (I4): anche lì si taglia la bolletta di un servizio
dati a percentuale. Diverso: qui non si riduce il volume, si sposta il lavoro su un altro motore (cambio di
architettura). (dopo revisione, controllando le schede del registro sul ramo `origin/claude/agenti`) È vicina anche a
**D-6** ("costi di Snowflake/Databricks/BigQuery", regolazione dei warehouse a percentuale, "debole": Espresso AI 40%
del risparmio, Keebo, SELECT) e a **K3-B** ("strato tra gli agenti e il magazzino dati", "medio-debole", che già
proponeva di rispondere alle query piccole "da una copia locale (DuckDB)"). Non l'avevo scritto. Di nuovo qui: le
query delle **dashboard** (non degli agenti) spostate su un altro motore (non la regolazione del warehouse), la regola
severa con le leve di configurazione di Snowflake, e il calcolo su un cliente già configurato.

### Le 5 caratteristiche OLIX

1. **Grande collo di bottiglia: sì.** Snowflake fa pagare almeno 60 secondi ogni volta che un warehouse riparte,
   anche per una query di 50 millisecondi [fonte: T3027]. Le dashboard fanno molte query piccole e costringono a
   tenere il warehouse acceso: un X-Small sempre acceso costa 720 crediti al mese, 2.160 $ a 3 $ per credito
   [fonte: T3025, venditore MotherDuck]. Il fondatore di Greybeam dice che Snowflake è la prima o seconda voce di
   spesa di quasi tutti quelli con cui ha parlato [fonte: T3012, venditore].
2. **Architettura alternativa: sì.** Gli strumenti concorrenti spengono il warehouse quando non serve, cioè
   ottimizzano dentro Snowflake; Greybeam invece scarica i dati come Parquet nel bucket del cliente ed esegue le
   query su DuckDB [fonte: T3012]. Il tetto del risparmio diventa il 100% di quelle query, non il "pavimento" di
   Snowflake [fonte: T3012].
3. **Vantaggio strutturale: sì.** Toglie la dipendenza dal warehouse per tutta una classe di query. Una macchina
   DuckDB da 8 vCPU a "flat $0.75/hr" è un'**ipotesi del blogger**, non un listino [fonte: T3036].
4. **Mercato grande: sì.** Snowflake ha 15.129 clienti e prevede 6,23 mld $ di ricavi prodotto nell'anno fiscale
   2027 [fonte: T3033]. Concorrenti che vendono già: Greybeam, Keebo (si fa pagare per credito risparmiato, e nel
   piano più alto ha lo "Smart Query Routing") [fonte: T3029], MotherDuck [fonte: T3025], Espresso AI [solo
   ricerca]. Un progetto open source fa la stessa cosa in piccolo (UniverSQL) [fonte: T3008].
5. **Nuova economia: in parte.** Per chi vende dati come prodotto (dashboard ai propri clienti) Snowflake è costo
   del venduto: è il cliente migliore secondo Greybeam [fonte: T3012]. Con DuckDB servire migliaia di utenti di
   dashboard costa molto meno. Non ho una prova che renda possibile un'economia prima impossibile; rende più
   economica una esistente.

### Regola severa: perché una configurazione non basta

- Il minimo di 60 secondi a ogni ripresa è nel modo di fatturare di Snowflake, non si cambia da configurazione
  [fonte: T3027]. Mettere AUTO_SUSPEND sotto 60 secondi peggiora, perché il minimo riparte [fonte: T3025].
- Le tabelle native Snowflake non si leggono da fuori Snowflake: bisogna copiarle (Iceberg o Parquet) [fonte:
  T3008]. Snowflake permette a motori esterni di leggere solo le tabelle Iceberg, dal 6/2/2026 [fonte: T3017].
- **Contro (avvocato del diavolo):** la configurazione da sola non basta, ma un cliente bravo può farlo da sé: tabelle
  Iceberg + catalogo Horizon + DuckDB [fonte: T3017]. Okta ha spostato su DuckDB in AWS Lambda il **pre-trattamento dei
  dati** (pipeline), non le dashboard [fonte: T3024]: prova che i clienti spostano lavoro da Snowflake a DuckDB da soli,
  non che lo facciano per le dashboard. MotherDuck cita un team che ha tagliato del 79% la spesa BI con uno strato
  DuckDB fatto in casa [fonte: T3025, che rimanda a un post Reddit non letto].
- **(dopo revisione) Tre leve di configurazione che avevo ignorato, e quanto tolgono:**
  1. **Result cache:** "No warehouse starts. That's free compute. It's especially effective for BI dashboards"
     [fonte: T3025 riga 52]. Vale solo per query **identiche** su dati **non cambiati** (basta un alias o una
     minuscola diversa, o il riordino delle micro-partizioni, per perderlo) ed è **acceso di default** [fonte: T4002].
     Quindi è già dentro la bolletta di oggi: non toglie risparmio "nuovo", ma toglie le dashboard che ricaricano
     sempre la stessa vista su dati caricati di rado.
  2. **Configurazione base** (AUTO_SUSPEND 60 s, taglia giusta): "can often reduce spend by 20-40%" (venditore
     MotherDuck) [fonte: T3025 riga 45]. Questa parte del risparmio non è nostra per la regola severa.
  3. **Interactive warehouse** (disponibili dall'11/12/2025 [fonte: R2004]): fatti per "real-time dashboards,
     data-powered APIs" e alta concorrenza [fonte: R2005 righe 81-88]; (giro 2) "low cost per query" la pagina lo scrive
     per un altro caso d'uso, "Alerting and selective agentic AI workloads" [fonte: R2005 righe 89-90], non per le
     dashboard. Leggono anche le tabelle normali senza copiarle [fonte: R2005 riga 725]. Limiti letti: minimo fatturato
     **1 ora** a ogni ripresa, AUTO_SUSPEND minimo 1 ora, query oltre 5 secondi rimandate a un warehouse normale
     [fonte: R2005 righe 237, 385, 745]. (giro 2) Tolto il "limite di 100 tabelle": vale solo per il riscaldamento della
     cache, "You can query any table without attaching it" [fonte: R2005 riga 499]. Prezzo **non verificato** (R2006
     bloccata). Con il minimo di 1 ora sono peggio per le dashboard usate poco; per le dashboard
     date ai clienti 24/7, cioè proprio il caso dove resta un risparmio (calcolo sotto), sono la risposta di Snowflake
     stessa. Rischio alto, non misurato.
  Conclusione: la regola severa passa **solo** per le query non ripetute (filtri diversi per utente), su dati che
  cambiano spesso, con carico continuo, e solo se gli interactive warehouse non costano meno di DuckDB (non verificato).

### (1) Chi lo vende già

- **Greybeam:** due fondatori, prodotto attuale da febbraio 2025 dopo 6-7 cambi di rotta; solo query di lettura;
  basta cambiare la stringa di connessione in Looker/Tableau/Metabase; risparmio medio dichiarato 86%, 71-95%
  [fonte: T3012, venditore]. Un primo cliente nominato per settore (analisi dati sulla cannabis). Prezzo non trovato.
- **Keebo:** piano Silver a 0 $/mese più pagamento per credito risparmiato; Gold 1.000 $/mese più pagamento per
  credito risparmiato; instradamento delle query solo nel piano Diamond [fonte: T3029]. "1 $ a Keebo ogni 3-4 $
  risparmiati" [solo ricerca, T3009 bloccata].
- **Espresso AI:** 11 M$ nel 2024, poi uno "scheduler" che instrada le query tra warehouse [solo ricerca].
- **MotherDuck:** propone di spostare le dashboard su MotherDuck (servizio a pagamento per secondo) [fonte: T3025].
- **UniverSQL:** proxy open source che esegue su DuckDB le query sulle tabelle Iceberg; non legge le tabelle native
  [fonte: T3008]. Un ingegnere ha scritto in open source lo stimatore (quante query si possono spostare) [fonte:
  T3036].

### (2) I clienti se lo fanno in casa?

Sì, quelli grandi e bravi: Okta [fonte: T3024]; il caso Reddit citato da MotherDuck [fonte: T3025]. Il pezzo
difficile non è l'instradamento ma tenere aggiornata la copia dei dati fuori da Snowflake ("lo strato di
sincronizzazione è dove sta il vero lavoro") [fonte: T3036].

### (3) Chi paga e quanto

Chi firma: il CTO se l'azienda vende dati come prodotto; il responsabile dei dati se le dashboard sono interne
[fonte: T3012]. Spesa tipica: 50-100 k$/anno; aziende mature circa 300 k$; grandi 1-25 M$ [fonte: T3012,
dichiarazione del venditore].

(dopo revisione) Il primo calcolo (`calcoli/T3_snowflake_bi.py`, `.awk`) partiva da un cliente **non configurato**
(720 ore "sempre acceso", che T3025 riga 112 chiama lo scenario mal gestito). Lo lascio sotto per confronto, ma il
conto che vale per la regola severa è il nuovo `calcoli/T3_snowflake_configurato.py` (formule, uscita `.out`) rifatto
in modo indipendente da `calcoli/T3_snowflake_configurato.awk` (simulazione evento per evento della fatturazione,
uscita `T3_snowflake_configurato_awk.out`). Il confronto tra i due ha trovato un errore nella mia formula (dati
caricati 1 volta al giorno: 0,2 invece di 0,6 crediti al mese), corretto.

**Cliente già configurato** (AUTO_SUSPEND 60 s, X-Small, result cache acceso; sincronizzazione verso DuckDB non
contata, quindi i numeri sono un **tetto**). (giro 2) L'esito dipende da **due ipotesi**, che ora stampo tutte e due:
(1) come si paga il motore DuckDB: macchina sempre accesa a 0,75 $/h (ipotesi di un blogger [T3036]) oppure **al
secondo**, 0,25 $/CU-ora con 1-4 CU, come nell'esempio della fonte stessa [T3025 righe 113-119, venditore MotherDuck];
(2) quanto il result cache serve davvero i refresh su dati invariati (rho): Snowflake scrive che le condizioni "does not
guarantee" il riuso [T4002]; prima supponevo rho = 100%, ipotesi **favorevole a Snowflake**.

| Scenario (a noi 25%, $ l'anno) | Macchina sempre accesa, rho 100% | Motore al secondo, rho 100% | Motore al secondo, rho 50% | Motore al secondo, rho 0% |
|---|---|---|---|---|
| Interna, dati ogni 5 min (esempio T3025) | 0-132 | **282-510** | = | = |
| Interna, dati ogni ora | 0 | 0-26 | 120-268 | 282-510 |
| Interna, dati 1 volta al giorno | 0 | 0 | 107-249 | 282-510 |
| Esterna 24/7, 0,2 query/min | 0 | **801-1.238** | - | - |
| Esterna 24/7, 1 query/min | 1.213-2.630 | 2.689-4.214 | - | - |
| Esterna 24/7, 5 query/min | 2.679-4.829 | 3.579-6.269 | - | - |
| Esterna 24/7, 20 query/min | 4.140-7.020 | 2.880-7.920 | - | - |

(per dashboard; la simulazione awk dà gli stessi numeri entro il 4% (giro 3, rilievo B6: righe con rho 0,5, 120 contro
125 $, 268 contro 276, 107 contro 111; le altre entro l'1%)). Quindi "risparmio zero sulle dashboard interne"
**non era un risultato, era l'effetto dell'ipotesi della macchina sempre accesa**: con il motore al secondo è 282-510 $
a noi l'anno per dashboard. Restano numeri piccoli. Sulle dashboard esterne gli interactive warehouse possono togliere
anche questo (prezzo non verificato).
- Metodo A' (dall'alto, togliendo prima il 20-40% della configurazione): cliente da 100 k$ **1.944-8.075 $ l'anno**
  (prima 3.240-10.094); da 300 k$ 5.832-24.225 $. Il "risparmio per query 80-95%" è già netto del motore solo se il
  motore si paga al secondo (T3025 riga 119: "over 95%"); (giro 2) con la macchina sempre accesa (6.480 $ l'anno) va
  tolta: cliente da 100 k$ 324-6.455 $ a noi. Servono **almeno 124-514 clienti da 100 k$** per 1 M$ l'anno (ipotesi:
  motore al secondo, sincronizzazione non contata); con la macchina sempre accesa 155-3.086. È un **minimo**, non una
  stima.

Conti di prima (cliente non configurato), solo per confronto:
- **Metodo A (dall'alto):** spesa × quota BI (30-50%, mia ipotesi) × quota instradabile (54% misurato su un account
  di prova, 80-90% dichiarato da Greybeam [fonte: T3036]) × risparmio per query (80-95%). Cliente da 100 k$:
  **a noi 3.240-10.094 $/anno**. Cliente da 300 k$: 9.720-30.281 $/anno.
- **Metodo B (dal basso):** 1-4 warehouse X-Small tenuti accesi per le dashboard 176 o 720 ore al mese, a 2-3 $ per
  credito, meno una macchina DuckDB sempre accesa (6.480 $/anno): **a noi 0-24.300 $/anno**. Se il warehouse è
  acceso solo in orario d'ufficio e ce n'è uno solo, il risparmio è zero: la macchina DuckDB costa di più.
- I due metodi si sovrappongono (3-10 k$ dentro 0-24 k$). Servirebbero circa 100-300 clienti da 100 k$ per fare
  1 M$ l'anno; con il cliente già configurato almeno 124-514 (sopra, minimo sotto ipotesi).
- Tetto mondiale (tutti i clienti Snowflake): 0,20-0,63 mld $ l'anno per chi incassa il 25%; con il secondo modo
  (clienti × spesa tipica) 25-153 M$. Non è il nostro mercato, è il tetto.
- Il costo della sincronizzazione dei dati (copiare le tabelle fuori da Snowflake consuma crediti) **non è nel
  calcolo**: abbassa il risparmio. Non l'ho misurato.

### (4) Difendibile contro "lo rifaccio con Claude e open source"?

Poco. DuckDB, sqlglot e UniverSQL sono gratis [fonte: T3008, T3036]. Cosa non si copia in un giorno: la garanzia che
la query su DuckDB dia esattamente lo stesso risultato di Snowflake (dialetti SQL diversi), la sincronizzazione
affidabile, la misura del risparmio accettata dal cliente. (dopo revisione) Le regole di accesso di Snowflake
(mascheramento, righe nascoste) stanno nelle tabelle Snowflake [fonte: R2005 riga 697 le elenca come proprietà della
tabella]; che una copia in Parquet letta da DuckDB **non** le porti con sé è una mia [deduzione], non letta in una
pagina. Per banche e sanità **può** essere un ostacolo: non lo uso più come "blocco".

### Il mercato più piccolo e vicino (per un fondatore solo)

Aziende SaaS europee che danno dashboard ai propri clienti con dati su Snowflake (Snowflake = costo del venduto).
Non ho trovato quante sono. In alternativa la stessa idea su BigQuery o Databricks: non studiata.

### Prova che decide

1. **Gratis, sulla macchina Linux da 4 CPU e 16 GB:** generare TPC-H con DuckDB, prendere un insieme di query in
   dialetto Snowflake in stile dashboard, tradurle con sqlglot e misurare (a) quante si traducono, (b) quante danno
   lo stesso risultato della versione scritta a mano per DuckDB, (c) i tempi. Obiettivo: oltre l'80% tradotte e
   identiche. Costo zero, nessuna registrazione.
2. **Serve il sì di Mirko e un account Snowflake di prova (registrazione):** misurare crediti prima e dopo su una
   dashboard vera, includendo il costo della copia dei dati. È la misura che decide se il 25% regge.

**Esito: candidato debole, più debole dopo la revisione.** Architettura alternativa vera, risparmio misurabile dal
contatore del cliente, pagamento a risparmio già accettato dal mercato (Keebo, letto da un aggregatore, T3029, non
dal sito). Contro: almeno quattro concorrenti, pezzi open source, i clienti bravi lo fanno da sé; per un cliente già
configurato il risparmio è piccolo sulle dashboard interne (giro 3, rilievo B8: tolto "zero", che era l'effetto
dell'ipotesi della macchina sempre accesa) e resta più alto sulle dashboard date ai clienti con carico continuo, che è
proprio il caso per cui Snowflake vende gli interactive warehouse (prezzo non verificato).
(giro 2) Con il motore al secondo [T3025] il risparmio sulle dashboard interne è 282-510 $ a noi l'anno per dashboard, e di più se il result cache non riusa (non è garantito,
T4002); servono **almeno** 124-514 clienti da 100 k$ per 1 M$/anno (minimo sotto ipotesi); costo di sincronizzazione
non misurato. "Il migliore del tema": lo tolgo come
giudizio; dopo il ricalcolo non è chiaramente sopra le idee 4 e 5 (vedi sintesi).

---

## Idea 2: log di sicurezza fuori dal SIEM caro, interrogati dove stanno

**Cosa vendiamo e a chi:** spostare i log di sicurezza voluminosi (firewall, proxy, flussi di rete) fuori dal SIEM
in uno spazio economico e interrogarli lì, per aziende medie europee con Microsoft Sentinel; pilot fisso, poi
percentuale della bolletta SIEM evitata.

### Le 5 caratteristiche OLIX

1. **Collo di bottiglia: sì.** Il SIEM obbliga a convogliare tutto in un deposito centrale, costoso e lento con i
   volumi di oggi [fonte: T3005, tesi di Vega].
2. **Architettura alternativa: sì** per Vega: analisi "federata" dove stanno i dati, senza deposito centrale
   [fonte: T3005].
3. **Vantaggio strutturale: sì** in teoria (niente ingestione).
4. **Mercato grande: sì.** Vega 65 M$ a 400 M$ di valutazione, clienti Fortune 500 e banche non nominati [fonte:
   T3005]; filtri prima del SIEM: Realm, DataBahn, Axoflow [solo ricerca].
5. **Nuova economia: in parte** (tenere anni di log a basso costo).

### Regola severa: qui la configurazione basta (per Sentinel)

Microsoft vende già lo stesso cambio come impostazione di Sentinel: il "data lake tier" (generalmente disponibile)
riceve i log voluminosi a prezzo basso ("NetFlow logs, TLS/SSL certificate logs, firewall logs and proxy logs are
best suited for data lake tier"), la conservazione arriva a 12 anni, e dal 1/4/2026 si possono interrogare dati che
restano in Fabric, ADLS e Databricks ("federation") [fonte: T3018, riletta per intero dopo la revisione]. Esempio di un
dipendente Microsoft: 10 GB al giorno costano 1.520,40 $/mese nel livello analisi e 202,20 $/mese nel lake **senza
il costo delle query** (257,20 $ con un esempio di costo delle query) [fonte: T3020]; le query sul lake si pagano a
parte [fonte: T3018]. Il cliente lo
fa cambiando il livello della tabella: è configurazione. Per Splunk non ho verificato se esiste lo stesso.

(1) Chi lo vende: Vega, Microsoft stesso, i filtri citati. (2) In casa: sì, con le impostazioni di Microsoft
[fonte: T3018]. (3) Chi paga: il responsabile sicurezza; risparmio dell'ordine di 1.300 $/mese ogni 10 GB/giorno
spostati [fonte: T3020], ma lo regala Microsoft. Calcolo non fatto: non serve, la regola severa la fa cadere.
(4) Difendibile: no.

**Prova che decide:** per Splunk, leggere la documentazione di "Federated Search for Amazon S3" e i prezzi (gratis).

**Esito: scartato per i clienti Sentinel** (regola severa: è un'impostazione di Microsoft, con prova). Splunk non
verificato: resta aperto ma non è un'idea OLIX per noi (Vega ha 65 M$ e 60 persone [fonte: T3005]).

---

## Idea 3: uscire da Oracle Java (licenza per dipendente)

**Cosa vendiamo e a chi:** trovare e sostituire ogni Java di Oracle con OpenJDK gratuito, con prova per l'audit, ad
aziende da 1.000 a 50.000 dipendenti; pilot fisso, poi percentuale del canone Oracle evitato.

Vicina a un'idea già studiata? È Java, ma diversa dalla JVM con oggetti caldi/freddi: qui il costo è la licenza,
non la RAM.

### Le 5 caratteristiche OLIX

1. **Collo di bottiglia: in parte.** È un costo, non una risorsa scarsa. Dal 2023 Oracle fa pagare tutti i
   dipendenti e i collaboratori, non chi usa Java: 28.000 dipendenti × 6,75 $ × 12 = 2.268.000 $/anno, esempio
   stampato sul listino [fonte: T3015]. Il 90% degli sviluppatori Java è preoccupato del prezzo; un quinto ha già
   avuto un audit (sondaggio di Azul, venditore) [fonte: T3006].
2. **Architettura alternativa: no.** È lo stesso Java di un altro fornitore.
3. **Vantaggio strutturale: sì.** Toglie tutta la dipendenza da Oracle.
4. **Mercato grande: sì.** L'81% ha migrato, sta migrando o pensa di migrare almeno in parte [fonte: T3006].
5. **Nuova economia: no.**

### Regola severa: qui la configurazione basta

Per le applicazioni server la migrazione è "installa il nuovo OpenJDK, aggiorna JAVA_HOME, riavvia"; il 99% funziona
al primo tentativo; i casi difficili sono solo vecchie tecnologie desktop (applet, Web Start, JavaFX su JDK 8 o
prima) [fonte: T3034, venditore Azul; uguale in T3035, venditore BellSoft]. Il pezzo vero di lavoro è l'inventario,
che vendono già Azul, Flexera, Snow [fonte: T3034] e Licenseware con piano gratuito [fonte: T3030].

(1) Chi lo vende: Azul, BellSoft (aiutano a migrare se compri il loro supporto) [fonte: T3034, T3035], Licenseware
[fonte: T3030], consulenti come Redress [solo ricerca]. (2) In casa: sì, è il caso facile. (3) Chi paga e quanto:
calcolo in `calcoli/T3_oracle_java.py` e controllo awk (`T3_oracle_java.out`, `T3_oracle_java_awk.out`). (dopo
revisione) Lo script awk mancava: (giro 2) l'ho **ricostruito** dopo (`calcoli/T3_oracle_java.awk`, scritto alle 02:02, mentre
`T3_oracle_java_awk.out` è delle 01:40): rilanciato, l'uscita coincide con quella salvata.
È un controllo dell'aritmetica e della lettura del listino, più l'esempio stampato da Oracle (28.000 → 2.268.000 $):
per Oracle Java l'unico ingresso pubblico letto è il listino stesso, quindi un metodo con ingressi diversi non c'è. Cosa conto:
canone annuo da listino per numero di dipendenti e 25% del primo anno evitato. 3.000 dipendenti: 378.000 $/anno
(a noi 94.500 $); 10.000: 990.000 $ (247.500 $); 28.000: 2.268.000 $ (567.000 $). Sotto 3.000 dipendenti esiste un
listino per le PMI più basso che non ho potuto leggere (T3016 bloccata), quindi quei casi sono gonfiati.
(4) Difendibile: no; Azul e BellSoft lo fanno con 20 anni di esperienza e Licenseware ha il piano gratuito.

**Prova che decide:** nessuna tecnica; servirebbe sapere quante aziende hanno ancora Oracle Java dopo tre anni di
fuga (non trovato).

**Esito: scartato come idea OLIX** (non è un'architettura alternativa e la sostituzione è configurazione, con
prova). I soldi sono veri ma il lavoro è un servizio di inventario già venduto da molti.

---

## Idea 4: migrare con agenti invece di pagare il supporto a vita del software a fine vita

**Cosa vendiamo e a chi:** migrare con agenti le applicazioni ferme su framework a fine vita (AngularJS, Vue 2,
versioni vecchie di Spring) ad aziende che oggi pagano patch di sicurezza a vita (HeroDevs); pilot fisso su una
applicazione, poi percentuale del canone di supporto evitato.

Vicina a un'idea già studiata? Sì, al backport del kernel per il CRA: HeroDevs fa per i framework web quello che CIP
fa per i kernel (tiene in vita il vecchio). Diverso: noi proporremmo di togliere il vecchio, non di mantenerlo.

### Le 5 caratteristiche OLIX

1. **Collo di bottiglia: in parte.** Le migrazioni restano ferme perché costano tempo di ingegneri [fonte: T3004];
   HeroDevs ha oltre 800 aziende clienti, "quasi un terzo delle Fortune 100" [fonte: T3014, venditore].
2. **Architettura alternativa: in parte.** HeroDevs vende la toppa permanente; l'alternativa è eliminare la
   dipendenza con una migrazione fatta da agenti. Ma "migrare" non è un'architettura nuova.
3. **Vantaggio strutturale: sì** (dopo la migrazione il canone sparisce).
4. **Mercato grande: sì.** HeroDevs 125 M$ [fonte: T3004]; Moderne 30 M$, il cliente più piccolo ha 6 sviluppatori
   [fonte: T3011].
5. **Nuova economia: in parte.**

### Regola severa

Una migrazione di framework non è una configurazione: passa.

(1) Chi lo vende: Moderne (OpenRewrite, open source, più piattaforma a pagamento) [fonte: T3011]; GitHub Copilot
upgrade assistant e AWS Q Code Transformation usano OpenRewrite [fonte: T3011]; HeroDevs (l'opposto: restare)
[fonte: T3014]. (2) In casa: sì, con OpenRewrite gratis e con gli strumenti di GitHub e AWS [fonte: T3011]; con
Claude Code un team lo fa da sé. (3) Chi paga e quanto: i prezzi di HeroDevs non sono pubblici ("Get a Custom
Quote") [fonte: T3014], quindi **non ho potuto calcolare il risparmio**: calcolo non fatto, lo dichiaro.
(4) Difendibile: poco; concorrono gratis GitHub e AWS.

**Prova che decide:** prendere un'applicazione AngularJS open source, migrarla con Claude e misurare ore e test
che passano (gratis sulla macchina Linux). Poi trovare almeno un prezzo pubblico del supporto a vita.

**Esito: candidato debole.** Domanda vera, ma concorrenti gratuiti dei grandi e nessun prezzo per misurare il
risparmio.

---

## Idea 5: test di intrusione continui fatti da agenti, per aziende medie europee

**Cosa vendiamo e a chi:** test di intrusione (pentest) continui fatti da agenti, per aziende medie europee che lo
devono fare per NIS2 o DORA; pilot fisso, poi (giro 3, rilievo M3) **prezzo del servizio** come Horizon3. Prima
scrivevo "al posto dei giorni-uomo di un pentester" e "percentuale della spesa di pentest evitata": la fonte che uso
dice il contrario (sotto), quindi tolto. Questo **non rispetta** il vincolo del progetto "poi percentuale del risparmio
verificato": è un motivo in più di debolezza per noi.

Vicina a un'idea già studiata? Poco: K3 era "provare le patch su una copia del server", non attaccare.

### Le 5 caratteristiche OLIX

1. **Collo di bottiglia: sì, in parte provato.** Il pentest umano campiona circa il 5% dell'infrastruttura una volta
   l'anno [fonte: T3022, dichiarazione di Horizon3]. Tariffe UE di 1.000-2.000 € al giorno per consulente [solo
   ricerca, T3023 bloccata].
2. **Architettura alternativa: sì, ma si aggiunge, non sostituisce.** (giro 3, rilievo M3, frase intera) "The real
   competition isn't other software vendors; it's the existing model, according to Hartley. Most companies hire human
   security firms to run annual tests and those won't disappear, he continued. What's shifting is what clients demand
   after signing up: Instead of sampling 5% of infrastructure once yearly, they now want to scan everything monthly or
   weekly" [fonte: T3022 riga 89]. Per il venditore stesso il test automatico **si aggiunge** al pentest umano annuale;
   prima citavo solo la prima frase. Se NIS2 o DORA chiedano test fatti da persone: non l'ho verificato. XBOW è stato il primo sistema autonomo al primo posto della classifica USA di HackerOne [fonte: T3026].
3. **Vantaggio strutturale: sì** (toglie la dipendenza da persone scarse).
4. **Mercato grande: sì.** Horizon3 vicino a 100 M$ di ricavi ricorrenti l'anno prima ("last year" [T3022 riga 85], giro 3, B9), circa 7.200-7.300 clienti, 250 M$ a 2 mld $
   di valutazione [fonte: T3022]; XBOW 117 M$ raccolti fino alla Serie B [fonte: T3026].
5. **Nuova economia: sì.** Prova continua di tutto invece del campione annuale [fonte: T3022].

### Regola severa

Non è una configurazione: passa.

(1) Chi lo vende: Horizon3, XBOW, e altri. (2) In casa: non ho cercato prove. (3) Chi paga: il responsabile della
sicurezza. (giro 2) **Calcolo fatto** con l'unico ingresso pubblico letto (`calcoli/T3_pentest.py`, controllo
aritmetico in `T3_pentest.awk`, non indipendente: un solo ingresso). Si conta: quanto paga in media un cliente per il
sostituto automatico. Horizon3 "approached $100 million in annual recurring revenue last year" [fonte: T3022 riga 85]
con "roughly 7,200 to 7,300 customers" [fonte: T3022 riga 95] (numeri del venditore): **13.699-13.889 $ per cliente
l'anno**; (giro 3, rilievo B9) la fonte dice +120% "last year" e che "expects to accelerate growth this year" [T3022
riga 85]: se il venditore ha ragione la crescita di quest'anno è **almeno** +120%, quindi **almeno circa 30.556 $** per
cliente a fine 2026 (con i clienti fermi a 7.200, ipotesi). Limiti: ARR dell'anno prima contro clienti di oggi; media
tirata in alto dai clienti grandi (da piccole imprese tramite fornitori gestiti a Fortune 10). Per noi: se facciamo
pagare come Horizon3, servono **33-73 clienti** per 1 M$ l'anno (al massimo 33 se il prezzo medio è salito a 30.556 $).
(giro 3, rilievo M3) Il "Modo 2" di prima (25% di una spesa evitata pari al prezzo di Horizon3, 131-292 clienti) **non ha
base**: per la fonte la spesa per il pentest umano "won't disappear" [T3022 riga 89], quindi la spesa evitata può essere
vicina a zero. Resta solo il "Modo 1", che è un prezzo, non una percentuale del risparmio. Le tariffe dei
pentest umani in Europa restano non lette (T3023 bloccata). (4) Difendibile: no per
noi. Il "mercato più piccolo" è già preso: Horizon3 vende anche a fornitori di servizi gestiti per piccole imprese e
ha aperto ad Amsterdam a giugno 2026 [fonte: T3022].

**Avvocato del diavolo (decisivo):** un fondatore solo, senza esperti, che lancia attacchi sui sistemi dei clienti
si prende un rischio legale e di danno che non posso verificare io con un test. Horizon3 dice di aver speso circa
100 M$ in ricerca per rendere gli attacchi prevedibili e controllabili [fonte: T3022].

**Esito: candidato debole per noi, più debole dopo il giro 3.** Idea OLIX vera e soldi veri, ma il segmento piccolo è
già servito e il rischio non è adatto ai nostri vincoli. (giro 3) Motivo in più: per il venditore stesso il test
automatico non toglie il pentest umano [T3022 riga 89], quindi il pagamento a percentuale del risparmio (vincolo del
progetto) non ha base; resta solo un prezzo di servizio (33-73 clienti per 1 M$, come Horizon3).

---

## Guardate e scartate subito

| Idea vicina | Perché cade (prova) |
|---|---|
| Kafka senza dischi per chi non usa WarpStream | Il 2/3/2026 la comunità Apache Kafka ha approvato KIP-1150 (argomenti "diskless"): diventerà una funzione di Kafka, cioè configurazione; Aiven non voleva fare "il settimo progetto compatibile con Kafka", quindi ce ne sono già almeno sei [fonte: T3010]; WarpStream comprata [fonte: T3001] |
| Togliere i costi di uscita dei dati (egress) | (dopo revisione) **Non verificato, da approfondire.** Tigris lo fa con data center propri (Virginia, Chicago, San Jose) [fonte: T3019]; ma non ho provato che una via **solo software** (per esempio scegliere o combinare servizi senza costi di uscita) sia impossibile: lo scarto era troppo rapido |
| Strumento per uscire da VMware | Il 90% dei clienti VMware valuta alternative, ma il sondaggio è pagato da Rimini Street [fonte: T3007]; Proxmox ha già un importatore integrato da ESXi, con importazione "live" [fonte: T3031]: è funzione del software che il cliente usa |
| Filtri prima del SIEM (Realm, DataBahn, Axoflow) | (dopo revisione) **Non verificato, da approfondire.** Le aziende e i loro soldi vengono solo dal riassunto della ricerca, nessuna pagina letta. Vicina alla bolletta Datadog (I4) del registro; l'idea che sia "solo ottimizzazione, non OLIX" è una mia deduzione senza prove |

## Avvocato del diavolo, poi difensore (sintesi)

- **Contro tutto il tema:** nel software "puro" le startup OLIX ben finanziate (WarpStream, Vega, Horizon3, XBOW)
  hanno squadre da 13 a 60 persone e decine di milioni; i pezzi che un fondatore solo può fare da sé (DuckDB,
  OpenRewrite, OpenJDK) sono gratis anche per i clienti.
- **A difesa dell'idea 1:** (a) l'architettura cambia davvero, (c) il risparmio si misura con il contatore del
  cliente, (d) il pagamento a risparmio è già accettato (Keebo). (b) (dopo revisione) "La configurazione di Snowflake
  non basta" vale **solo** per le query non ripetute con carico continuo: il result cache, la configurazione base e
  gli interactive warehouse coprono il resto, con prove [T3025, T4002, R2005]. Un concorrente prova la domanda, non è
  motivo di scarto.
- (dopo revisione) Nessun verdetto cambia di categoria: idea 1 debole (più debole), idea 2 scartata per Sentinel
  (regge, T3018 riletta per intero), idea 3 scartata come OLIX (regge, T3034 riletta per intero), idee 4 e 5 deboli.
  Due scarti rapidi tornano a "da approfondire": egress (Tigris) e filtri prima del SIEM.

## Cosa non ho potuto verificare

- Prezzi di Greybeam, Espresso AI, HeroDevs, Horizon3, XBOW, Vega: non pubblici o pagine bloccate.
- Il rapporto "1 $ a Keebo ogni 3-4 $ risparmiati": solo dal riassunto della ricerca (pagina Keebo bloccata).
- La quota della spesa Snowflake che va in query di dashboard (ho usato 30-50% come ipotesi) e il costo di
  sincronizzare i dati fuori da Snowflake: nessuna fonte.
- Quante aziende europee usano Snowflake per dashboard date ai clienti: non trovato.
- Se Snowflake vieta o scoraggia questi instradatori nei contratti, o sta per cambiare il minimo di 60 secondi: non
  verificato.
- Che i controlli di accesso di Snowflake non valgano in DuckDB: mia deduzione, non letta.
- Il prezzo degli interactive warehouse di Snowflake (R2006 bloccata; "0,6 crediti/ora" solo da un riassunto).
- Se i clienti con crediti prepagati (contratti annuali) vedono il risparmio in cassa prima del rinnovo.
- Una via solo software per i costi di uscita dei dati; soldi e clienti dei filtri prima del SIEM.
- Keebo: prezzi letti da un aggregatore (T3029), non dal sito (T3009 bloccata).
- Il listino Oracle Java per le PMI sotto 3.000 dipendenti (pagina bloccata) e quante aziende hanno ancora Oracle
  Java nel 2026.
- Se Splunk offre già come impostazione l'interrogazione dei log fuori dal SIEM.
- Tariffe dei pentest in Europa (pagina bloccata); data esatta della Serie C di XBOW (la pagina del blog XBOW porta
  la data 20/3/2026 per un round che le altre fonti danno a giugno 2025).
- Lo stato dei sotto-progetti KIP-1163 e KIP-1164 di Kafka dopo agosto 2026.
- (giro 2) Quanto spesso Snowflake riusa davvero il result cache sulle dashboard (rho): nessuna fonte, solo "does not
  guarantee" [T4002]. Il prezzo al secondo del motore DuckDB è quello di MotherDuck (venditore e concorrente) [T3025].
- (giro 2) Ricavi medi per cliente di Horizon3: ARR e numero di clienti sono del venditore e di anni diversi [T3022];
  la mediana non è nota.
- (giro 3) Se NIS2 o DORA chiedono test di intrusione fatti da persone; se qualche cliente riduce davvero i giorni di
  pentest umano dopo il test automatico (la sola fonte letta, il venditore, dice di no [T3022 riga 89]).
