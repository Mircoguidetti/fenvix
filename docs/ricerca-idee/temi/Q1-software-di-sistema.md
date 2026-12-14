# Q1 — Software di sistema e infrastruttura: prodotti che anche con Claude richiedono 5-6 mesi (14/12/2026)

Ricercatore del tema Q1 (giro Q). Metodo: `istruzioni-ricercatori.md` e `istruzioni-giro-Q.md` (WebSearch per
trovare, `prendi.py` per scaricare, lettura a blocchi di tutta la pagina). Nessun commit, nessun contatto, nessuna
spesa. Calcoli: `calcoli/Q1_calcoli.py` (primo modo) e `calcoli/Q1_calcoli.awk` (secondo modo, formule scritte
diversamente); uscite in `calcoli/Q1_calcoli.out` e `calcoli/Q1_calcoli_awk.out` (coincidono).

## Pagine

**Lette per intero (29):** Q1001, Q1003, Q1005, Q1006, Q1007, Q1008, Q1009, Q1010, Q1011, Q1012, Q1013, Q1014,
Q1015, Q1016 (sentenza intera, 1.750 righe), Q1017, Q1018, Q1019, Q1022, Q1023, Q1024, Q1025, Q1026, Q1027, Q1028,
Q1029, Q1031, Q1037, Q1038, Q1039.
Nota onesta: per le pagine dei grandi siti (AWS, Google, Databricks, SAS) le parti di menu ripetute in testa e in coda
le ho scorse riunendo le righe; il testo dell'articolo l'ho letto tutto. In Q1025 (prezzi Google) e Q1007 (Corios)
l'ultimo pezzo del menu a piè di pagina l'ho visto solo in parte: non contiene testo dell'articolo.

**Lette in parte (1):** Q1032 (Zhihu su Gluten): si legge solo l'introduzione, il resto è dietro registrazione.

**Bloccate o vuote (10):** Q1002 comunicato Mechanical Orchard su Business Wire (403); Q1004 Uber su Gluten (406);
Q1020 Mathematica, migrazione SAS con agenti (403); Q1021 Altair su CSO Irlanda (rimanda a una pagina Siemens generica,
nessun contenuto sul caso); Q1030 Snowflake, SnowConvert gratis (403); Q1033 e Q1035 Uber, Velox (406); Q1034 e Q1036
limiti di Gluten, pagina nuova (404; letta al suo posto la versione d'archivio Q1037).

## Prima di cercare: cosa c'è già nei nostri file (non riproposto)

Grep su `docs/memos/`, `docs/ricerca-idee/temi/` e sul registro (`origin/claude/agenti:docs/ricerca-idee/registro.md`):
- Oracle/SQL Server → PostgreSQL con banco di equivalenza: già in `U3-olix-dipendenze-care.md`, Idea D (debole).
- Query delle dashboard da Snowflake a DuckDB, regolazione dei warehouse (Keebo, Espresso AI): `T3`, Idea 1; registro D-6.
- Migrare framework a fine vita con agenti (HeroDevs, Moderne): `T3`, Idea 4.
- Cache della CI senza Bazel: `T2`, Idea T2-C. GPU AMD/CUDA: `T2` (scartata). JVM caldo/freddo: idea Java attiva.
- Kafka su object storage, Redis su SSD, memoria Kubernetes, SAP HANA: `U3` e `W1`.
Non trovati nei file: mainframe/COBOL, SAS, Spark nativo (Gluten/Comet/Velox), Informatica, Granulate/ottimizzazione
del runtime, Teradata. Sono questi i temi delle schede sotto.

## Il filo comune trovato (in breve)

In tutte le migrazioni e gli acceleratori letti, **scrivere il codice nuovo è diventato quasi gratis** (AWS regala
l'agente per i mainframe [fonte: Q1008]; Alchemist arriva al 100% di conversione con un LLM [fonte: Q1027]; Devin
fa SAS→PySpark [fonte: Q1028]; Gluten si accende con una riga di configurazione [fonte: Q1003]). **Il pezzo caro è
dimostrare che il risultato è identico.** T1A: "the true bottleneck has shifted to business validation", che consuma
"60–70% of the overall migration timeline" [fonte: Q1027]. Comet elenca percorsi nativi che "silently return values
that differ from Spark" [fonte: Q1022]. Questo è esattamente il motivo "correttezza difficile + coda lunga" che il giro
Q chiede. Le idee forti sono quelle dove la prova di equivalenza **si può costruire gratis da noi** (Spark: sì; SAS:
in parte; mainframe e Informatica: no, serve il sistema originale che non è gratis).

---

## Idea A — Spark più veloce, solo sui job dove si dimostra che il risultato è identico

**Cosa vendiamo e a chi (una riga):** alle aziende che pagano macchine per Spark gestito da loro (EMR su EC2/EKS,
Kubernetes, server propri), un servizio che fa girare ogni job anche con il motore nativo (Gluten/Velox o Comet) in
ombra, confronta i risultati, accende il motore nativo **solo** sui job identici e più veloci, e ricontrolla a ogni
aggiornamento; pilot a prezzo fisso, poi percentuale delle ore macchina risparmiate.

### (1) Chi lo vende già e quanto bene
- **DataPelago**: 47 M$ (ottobre 2024; Eclipse, Qualcomm Ventures e altri) [fonte: Q1012]. Plugin per Spark su EKS;
  dichiara in produzione 2-10x più veloce e 50-80% di costo in meno, prova sul cliente in 3-4 settimane, ricade su Spark
  normale quando non può accelerare, SOC 2 e ISO 27001 [fonte: Q1013, numeri del venditore]. Prezzo: non letto.
- **Databricks Photon**: motore riscritto in C++; costa più DBU all'ora, il risparmio c'è solo se il job finisce
  abbastanza prima; un utente si lamenta che con Photon la bolletta è salita [fonte: Q1024].
- **Google Lightning Engine** (Spark gestito): "fino a 4,9x" (venditore); in serverless il calcolo premium costa
  0,089 $/DCU-ora contro 0,06 (+48%); sui cluster l'add-on costa 0,0025 $/vCPU-ora dal 1/6/2026 [fonte: Q1025].
  Calcolo: serve almeno 1,483x per risparmiare in serverless [`Q1_calcoli.out`, A2].
- **Microsoft Fabric Native Execution Engine**: costruito su Gluten + Velox, si accende con un interruttore; elenca
  differenze di risultato (arrotondamento di `round()`, cast decimal→float, ordine di `collect_list`) risolte solo
  nel runtime nuovo; non supporta la modalità ANSI né lo streaming [fonte: Q1023].
- **Open source**: Apache Gluten (progetto Apache di primo livello, "15+" utenti in produzione tra cui Microsoft,
  Google, IBM, Uber, ByteDance; versione 1.8.0 del 9/12/2026) [fonte: Q1003]; Apache DataFusion Comet [fonte: Q1022].
  Misura indipendente di AWS Labs su TPC-DS 3 TB: Gluten 1,63x, Comet 1,57x più veloci di Spark [fonte: Q1038;
  pagina scritta dalla comunità di Comet, che si dichiara "likely biased"].
- **Segnale contrario**: Intel ha chiuso Granulate (ottimizzazione automatica del runtime, comprata per 650 M$ nel
  2022) dopo non aver trovato un compratore [fonte: Q1011]. Granulate ottimizzava il runtime in generale, non Spark
  con prova di equivalenza; ma mostra che "ottimizzazione del runtime a percentuale" non è un mercato facile.

### (2) I clienti se lo fanno in casa?
Sì, i grandi: Uber, ByteDance, Tencent ecc. usano Gluten [fonte: Q1003]. Ma ci mettono anni: Zhihu (>10.000 job Spark
al giorno) ha provato Gluten nel 2023 con "serious shuffle-stability problems", ha ripreso nel primo trimestre 2025 sui
job più pesanti, si è **fermata** per "many compatibility issues" ed è ripartita nel primo trimestre 2026 [fonte: Q1032,
parte leggibile]. Il loro metodo è proprio il nostro prodotto fatto a mano: job originale e job Gluten in parallelo,
promozione solo se i risultati coincidono e il risparmio supera il 10% [fonte: risultato di ricerca su Q1032; la parte
dell'articolo con questo passaggio è dietro registrazione, quindi **non l'ho letta**]. Aziende medie che lo fanno in
casa: non trovate.

### (3) Chi paga e quanto
Firma il responsabile della piattaforma dati o FinOps [deduzione]. Spesa Spark per cliente: **non verificata** (nessuna
fonte letta). Calcolo con spesa ipotetica di 1 M$/anno [`Q1_calcoli.out`, A4]: se il 50-90% delle ore è accelerabile
senza differenze (IPOTESI) e l'accelerazione è quella misurata da AWS Labs (1,57-1,63x [Q1038]), il risparmio è
**181.529-347.853 $/anno**, a noi (25%, IPOTESI) **45.382-86.963 $/anno**. Senza la quota accelerabile vera il numero
non regge: va misurata nella prima prova.

### (4) Difendibile contro "lo rifaccio con Claude e open source"?
Il rischio principale: **accendere Gluten è una configurazione** ("a single Spark configuration change" [Q1003]).
Perché non basta: le differenze silenziose esistono e sono documentate. Gluten: con la modalità case-sensitive "user may
get incorrect result"; regex RE2 contro Java (`\s` non prende `\v`); JSON con apici singoli "incorrect result"; NaN non
supportato; date Parquet scritte con il vecchio calendario lette diverse [fonte: Q1037]. Comet: casi in cui torna
`NULL` dove Spark legge un valore, overflow nelle finestre `RANGE`, e un errore di cache per cui su Azure "reading from
a second container ... can be served by the first container's store instance and return its data" [fonte: Q1022].
Chi accende il motore su tutto senza controllo rischia numeri sbagliati in silenzio; chi non lo accende perde il 36-39%
di calcolo [`Q1_calcoli.out`, A1]. Cosa non si copia in fretta: il catalogo delle differenze per tipo di job, il
confronto dei risultati a scala di TB che distingue rumore (ordine, virgola mobile) da errore, l'esecuzione in ombra
senza effetti collaterali sulle scritture, e le correzioni ai motori per alzare la quota accelerata.

### Il modo diverso (stile Olix)
DataPelago vende un motore suo e chiede fiducia; i cloud vendono il motore solo dentro la loro piattaforma (Fabric,
Dataproc, Databricks). Noi: **nessun motore nostro**, usiamo quelli open source, e vendiamo la **prova** job per job più
la gestione degli aggiornamenti, pagati solo sulle ore macchina risparmiate e misurate (prima/dopo sullo stesso job).
Segmento: Spark autogestito, dove non c'è un interruttore del cloud.

### (5) Perché 5-6 mesi con Claude
- La coda lunga è scritta nei documenti: ogni versione di Spark (3.4, 3.5, 4.0, 4.1, 4.2) ha pagine separate di
  differenze per aggregati, array, date, mappe, stringhe, cast, JSON [fonte: Q1022]. Ogni caso va riprodotto e
  riconosciuto dal confronto.
- Comet usa "more than 24,000" test di Spark per la compatibilità e ancora documenta differenze [fonte: Q1038]: la
  correttezza qui si dimostra con mesi di prove, non con codice.
- Un'azienda con più di 10.000 job al giorno e ingegneri dedicati ci ha messo dal 2023 al 2026, con una pausa per
  incompatibilità [Q1032].
- Perché un cliente con Claude Code non lo rifà in 2-3 settimane: in 2-3 settimane si scrive il confronto ingenuo
  (doppia esecuzione + diff); non si scopre la coda di casi veri, che emerge solo facendo girare molti job reali per
  mesi [deduzione, sostenuta da Q1032].

### (6) Prima prova gratis
Su una macchina Linux o su GitHub Actions: Spark 3.5 + bundle Gluten (Q1003 indica il JAR e la configurazione) e Comet;
dati TPC-DS generati in piccolo; ogni query eseguita con e senza motore nativo; confronto automatico dei risultati;
poi query costruite apposta con i casi noti di Q1022 e Q1037 (regex con `\v`, NaN, JSON con apici singoli, stringhe
non UTF-8) per vedere se il confronto li trova tutti. Durata stimata: 1-2 settimane [deduzione]. Memoria e tempo di
esecuzione su GitHub Actions: non verificati.

**Esito: candidato forte** (per il segmento Spark autogestito). Mercato pagato (DataPelago 47 M$ [Q1012]; Google e
Databricks fanno pagare l'accelerazione [Q1025, Q1024]); motivo dei 5-6 mesi scritto nei documenti dei progetti
[Q1022, Q1037]; prova gratis possibile. Rischi: AWS che aggiunge un motore nativo a EMR (non verificato); concorrente
diretto DataPelago; il prezzo dei cloud per l'add-on è basso (0,0025 $/vCPU-ora [Q1025]), quindi la nostra percentuale
regge solo dove l'add-on non c'è.

---

## Idea B — Uscire da SAS con prova automatica che i numeri sono gli stessi

**Cosa vendiamo e a chi (una riga):** a banche, assicurazioni, sanità e enti pubblici che pagano licenze SAS, la
conversione dei programmi SAS in Python/PySpark/SQL **con un banco che confronta valore per valore** i risultati dei due
mondi; pilot a prezzo fisso, poi percentuale delle licenze SAS disdette.

### (1) Chi lo vende già e quanto bene
- **Corios** (AWS Marketplace): scanner, traduttore SAS→Python/PySpark/SQL, "Validator" per il collaudo; prezzi
  pubblici: Enterprise **750.000 $/anno** illimitato, oppure **300 $ per carico convertito l'anno** [fonte: Q1007].
  L'Enterprise conviene sopra 2.500 carichi l'anno [`Q1_calcoli.out`, B1].
- **T1A / Alchemist** (partner Databricks, ex partner Platinum SAS): analisi gratuita; su 30 flussi SAS EG: 10 perfetti,
  9 convertiti con differenze nei dati, 5 parziali, 6 con problemi [fonte: Q1027]. Il 67% dei flussi non era perfetto
  al primo colpo [`Q1_calcoli.out`, B3; nota: la tabella di T1A scrive 15% e 22% per parziali e problemi, mentre 5/30
  e 6/30 fanno 17% e 20%]. Clienti: assicurazioni sanitarie in Benelux (1.600 job ETL), USA, Giappone, PacificSource
  ("savings on SAS licenses") [fonte: Q1027].
- **Datafold**: migrazioni a **prezzo fisso** con data garantita e "each table is compared with the legacy system,
  value by value"; SAS è tra le sorgenti [fonte: Q1029]. È il concorrente più vicino al nostro modo diverso.
- **Altair SLC** (ora Siemens): fa girare il linguaggio SAS senza SAS; ricorda che serve una licenza SAS "if and until
  all SAS language components have been rewritten" [fonte: Q1005].
- **Devin** (Cognition): caso d'uso SAS→PySpark per "eliminate expensive SAS licensing fees" [fonte: Q1028].

### (2) I clienti se lo fanno in casa?
Sì, con lentezza. INSEE (Francia, 1.500 statistici in R): decisione nel 2022 di usare solo linguaggi open source dal
2026 "motivated by the increase in licensing costs", riscrittura del codice restante "thanks to ChatGPT for helping us understand SAS", server SAS
spenti il 24/12/2025 [fonte: Q1018; slide presentate a un seminario Istat]. Statistics Denmark: un gruppo di 14 persone
è passato a R dal 1/1/2026, ma il codice SAS esistente che funziona **continua a girare** [fonte: Q1019]. Quindi le
licenze restano finché l'ultimo programma non è riscritto (stesso punto di Altair [Q1005]).

### (3) Chi paga e quanto
SAS dichiara "more than $3 billion in annual sales", più di 2.700 clienti nei servizi finanziari e più di 1.600 enti
pubblici [fonte: Q1026]: è il tetto della spesa (include soluzioni, non solo il linguaggio). Spesa SAS per singolo
cliente: **non verificata** (l'unico prezzo letto, 265,50 $ per licenza universitaria [fonte: Q1017], è fuori dal
nostro segmento e non si conta). Che qualcuno paghi per uscire è provato dai prezzi di Corios [Q1007] e dai clienti
di T1A [Q1027].

### (4) Difendibile contro "lo rifaccio con Claude e open source"?
La conversione no (Alchemist, Devin, Claude la fanno). La prova sì, in parte: le differenze numeriche tra SAS e Python
"cannot always be ignored" e PROC COMPARE di SAS è più robusto dei pacchetti Python [fonte: Q1006]; T1A dice che la
validazione è il "rabbit hole" e il 60-70% dei tempi [Q1027]. Cosa non si copia in fretta: un catalogo del
comportamento SAS (valori mancanti, ciclo implicito del DATA step, RETAIN, BY con FIRST./LAST., MERGE, formati, uscite
delle PROC) verificato caso per caso. **Rischio legale chiarito dalle fonti:** il linguaggio SAS e le sue funzionalità
non sono protetti dal diritto d'autore (Corte d'appello federale USA 2023, e prima la Corte di giustizia UE: "neither
the functionality of a computer program nor the format of data files is copyright protectable") [fonte: Q1016]. Ma
nella causa in North Carolina una giuria ha trovato World Programming responsabile di "fraudulent inducement" e di
pratiche sleali (UDTPA), con danni per 79.129.905 $ dopo la triplicazione; SAS aveva anche fatto causa per violazione
della licenza [fonte: Q1016]. Quale licenza SAS fosse in gioco la sentenza letta non lo dice (non l'ho verificato).
Quindi: **non si usa mai una licenza SAS che vieta lo studio del prodotto**; il riferimento
viene dalla documentazione pubblica e dal SAS del cliente durante il pilot [deduzione; condizioni di licenza dei
clienti non verificate].

### Il modo diverso (stile Olix)
Corios e T1A vendono progetti e licenze; Datafold vende a prezzo fisso. Nessuno di quelli letti si fa pagare **sulla
licenza SAS disdetta**. Noi: banco di equivalenza automatico + conversione con Claude, pagati quando il cliente spegne
un modulo SAS. Il risparmio è una riga di contratto (licenza non rinnovata), quindi misurabile.

### (5) Perché 5-6 mesi con Claude
Coda lunga di semantica: DATA step, macro, formati, centinaia di PROC con algoritmi numerici da far coincidere entro
una tolleranza; flussi SAS EG e DI con metadati [Q1027]. Il ciclo è lento perché non abbiamo SAS: ogni caso va
ricostruito dalla documentazione o fatto girare dal cliente. Un cliente con Claude Code converte in 2-3 settimane, ma
poi si ferma alla validazione, che è il 60-70% del tempo [Q1027]; INSEE ci ha messo dal 2022 al 2025 [Q1018].

### (6) Prima prova gratis
Programmi SAS di esempio pubblici con l'uscita stampata nella documentazione (se ci sono per tutte le PROC: **non
verificato**), convertiti con Claude in Python; banco che confronta le tabelle; misura della percentuale identica e dei
tipi di differenza. 2-3 settimane [deduzione]. Limite: senza SAS non si generano casi nuovi; il riferimento completo
arriva solo nel pilot.

**Esito: candidato forte, sotto A.** Soldi veri (SAS >3 mld $ [Q1026]; Corios 750.000 $/anno [Q1007]); motivo dei 5-6
mesi provato dai migratori stessi [Q1027]; base legale verificata [Q1016]. Più debole di A perché la prova gratis è
parziale (niente SAS da noi) e perché Datafold fa già "parità provata" a prezzo fisso [Q1029].

---

## Idea C — Mainframe: COBOL/CICS fuori dal mainframe con prova bit per bit

**Cosa vendiamo e a chi (una riga):** a banche e assicurazioni con mainframe IBM, la riscrittura dei programmi batch
COBOL in Java/altro con prova che ogni uscita è identica, pagati sulla riduzione dei MIPS/MSU fatturati.

(1) **Chi lo vende:** AWS Transform per mainframe è **gratis** [fonte: Q1008]; trasforma ogni regola in requisito
tracciato alla riga di sorgente, poi costruisce con agenti a scelta tra cui Claude Code, e "Prove that no business logic
was lost" con test per requisito [fonte: Q1009]. Mechanical Orchard: 50 M$ Serie B guidata da GV, 74 M$ in totale,
circa 90 persone (anche in Italia), "continuous proof that the migration is working" [fonte: Q1001]; il lancio del
prodotto Imogen (Q1002) è bloccato. LzLabs (mainframe software su Linux) ha perso in Inghilterra contro IBM nel 2025
per aver studiato il software IBM violando la licenza [fonte: Q1015].
(2) **In casa:** con AWS gratis e i partner, sì [Q1008, Q1009].
(3) **Chi paga e quanto:** dato IBM del 2013 (venditore di parte): un cliente finanziario europeo pagava 2.540 $/MIPS
l'anno di software prima e 1.536 dopo; su 8.900 MIPS fanno 13,7 M$/anno, di cui 9,1 M$ di MLC IBM [fonte: Q1031;
`Q1_calcoli.out`, C1-C2]. La MLC si paga sul picco della media mobile di 4 ore [fonte: Q1010]. Dati recenti: non trovati.
(4) **Difendibile?** Poco: lo stesso IBM documenta progetti di uscita falliti o raddoppiati nei tempi ("real customer
migrations that completed took double the original projected period") [fonte: Q1031, IBM è di parte]; la fiducia per
un fondatore solo è il collo vero [deduzione].
**Il modo diverso:** pagamento sui MIPS spenti invece che a progetto. **(5) 5-6 mesi:** sì, e anche di più (decimali
impaccati COMP-3, EBCDIC, REDEFINES, OCCURS DEPENDING ON, CICS, VSAM: tutto elencato in CardDemo [fonte: Q1039]).
**(6) Prova gratis:** **no**. CardDemo (Apache 2.0) richiede un "Mainframe environment with CICS, VSAM, and JCL
support" per girare [fonte: Q1039]: senza mainframe non c'è l'uscita di riferimento; GnuCOBOL non è il compilatore IBM.

**Esito: candidato debole.** Soldi grandi e motivo dei 5-6 mesi vero, ma il pezzo difficile (prova) lo regala AWS
[Q1008, Q1009], la prova gratis da noi non si può fare, e serve una fiducia che un fondatore solo non ha.

### Variante C2 — Abbassare la bolletta MLC senza migrare (spostare i job dal picco, riscrivere i punti caldi)
BMC spiega che spostare di 30 minuti i job al picco abbassa il picco R4HA e quindi la bolletta [fonte: Q1010]; IBM
stessa indica compilatori nuovi e motori zIIP come leve [fonte: Q1031]. Con l'ipotesi di proporzionalità, l'1% di MLC
sul cliente IBM vale 91.116 $/anno [`Q1_calcoli.out`, C3]. **Esito: candidato debole**: niente prova gratis (serve z/OS),
concorrenti IBM e BMC dentro il mainframe, e il motivo dei 5-6 mesi non è la correttezza ma l'accesso.

---

## Idea D — Informatica PowerCenter a fine supporto → pipeline aperte con riconciliazione

**Cosa vendiamo e a chi:** ai clienti PowerCenter, la conversione dei flussi in Spark/dbt con prova di parità, pagata
sulla licenza Informatica disdetta.
(1) Il supporto standard di PowerCenter 10.5 è finito il 31/3/2026; esteso fino al 31/3/2027, poi "sustaining" fino al
2029; Salesforce ha comprato Informatica per 8 mld $ (novembre 2025); concorrenti: DataVolve di Tarento (AST, parità
prima del passaggio), IDMC della stessa Informatica [fonte: Q1014]; Datafold con Informatica tra le sorgenti [fonte:
Q1029]. (2) In casa: con questi fornitori, sì. (3) Spesa per cliente: non letta. (4) La conversione con regex "preserves
syntax, not meaning" [fonte: Q1014, venditore]: la prova è di nuovo il valore. (5) 5-6 mesi: semantica delle
trasformazioni Informatica. (6) Prova gratis: **no**, PowerCenter non è gratis, niente riferimento.
**Esito: candidato debole** (scadenza vera e soldi veri, ma niente prova gratis e molti concorrenti con la stessa
promessa).

---

## Idea E — Migrazione dei data warehouse (Teradata, Netezza, Oracle → Snowflake/Databricks/BigQuery)

Snowflake dà SnowConvert gratis (pagina bloccata, Q1030: **solo dai risultati di ricerca, non letto**); Datafold fa
migrazioni a prezzo fisso con parità valore per valore da Teradata, Netezza, Oracle, SQL Server, Hadoop e altri
[fonte: Q1029]; Google elenca "Data Analytics Migration Services" "free-to-use" [fonte: Q1025, menu del sito]. In più
la parte OLTP è già in U3-D. **Esito: scartato**: i venditori di destinazione regalano lo strumento e Datafold vende
già la prova a prezzo fisso; nessun segmento diverso trovato.

## Idea F — Ottimizzazione automatica del runtime/compilatore (PGO, stile Granulate)

Granulate ottimizzava il runtime per ridurre CPU e costo cloud; Intel l'ha chiusa nel 2024 dopo averla comprata per
650 M$, senza trovare compratori [fonte: Q1011]. Il motivo dei 5-6 mesi qui non è la correttezza (le ottimizzazioni dei
compilatori conservano la semantica per costruzione) [deduzione]. Pagine sui prodotti PGO/BOLT: non lette.
**Esito: candidato debole, non approfondito.**

---

## Classifica dei miei candidati

1. **A — Spark nativo acceso solo dove il risultato è provato identico** (forte): unico con tutti e cinque i criteri e
   prova gratis completa; il motivo dei 5-6 mesi è scritto nei documenti di Gluten e Comet [Q1022, Q1037].
2. **B — Uscire da SAS con banco di equivalenza, pagati sulla licenza disdetta** (forte, sotto A): soldi grandi e
   validazione = 60-70% dei tempi [Q1027]; prova gratis solo parziale e Datafold vicino [Q1029].
3. **C — Mainframe COBOL con prova bit per bit** (debole): soldi enormi ma AWS regala strumento e verifica
   [Q1008, Q1009]; niente prova gratis [Q1039].
4. D Informatica (debole), C2 bolletta MLC (debole), F runtime/PGO (debole, non approfondito), E data warehouse
   (scartato).

## Cosa non ho potuto verificare

- Spesa Spark per cliente medio e quota dei job accelerabili senza differenze: tutto il calcolo A4 è su ipotesi.
- Se AWS EMR offre già un motore nativo tipo Gluten (non cercato a fondo); prezzo di DataPelago (non letto).
- Uber su Gluten/Velox (Q1004, Q1033, Q1035 bloccate); il passaggio di Zhihu sul metodo a doppia esecuzione (dietro
  registrazione, Q1032).
- Spesa SAS per singolo cliente; se la documentazione SAS pubblica contiene le uscite per tutti gli esempi; se le
  licenze SAS dei clienti permettono di usare il loro SAS come riferimento nel pilot.
- Mechanical Orchard: totale raccolto oltre 74 M$ ("over $84m" solo da un risultato di ricerca; comunicato Q1002
  bloccato). SnowConvert gratis: solo da ricerca (Q1030 bloccata).
- Dati di costo del mainframe recenti: l'unico letto è IBM del 2013 [Q1031], di parte.
- Tutti i numeri di prestazione dei venditori (DataPelago 2-10x, Google 4,9x, Gluten 3,3x) sono dichiarazioni non
  verificate; l'unica misura indipendente letta è AWS Labs riportata da Comet [Q1038], che si dichiara di parte.
