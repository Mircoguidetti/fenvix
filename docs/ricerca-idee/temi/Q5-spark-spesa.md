# Q5 — Idea Spark: quanto spendono i clienti, quanti sono, chi paga già per la velocità (14/12/2026)

Ricercatore del tema Q5. Metodo: `istruzioni-ricercatori.md` (WebSearch per trovare, `prendi.py` per scaricare,
lettura a blocchi di tutta la pagina). Nessun commit, nessun contatto, nessuna spesa, nessun servizio acceso.
Calcoli: `calcoli/Q5_spark_valore.py` (modo 1) e `calcoli/Q5_spark_valore.awk` (modo 2, formule diverse);
uscite `calcoli/Q5_spark_valore.out` e `calcoli/Q5_spark_valore_awk.out`: **identiche** (controllato con `diff`,
59 righe su 59).

**Cosa vendiamo e a chi (una riga):** un servizio che fa girare i lavori Spark di un'azienda anche con un motore
open source più veloce (Gluten/Velox o DataFusion Comet), confronta i risultati e usa il motore veloce solo dove il
risultato è identico; lo compra chi gestisce Spark da solo (EMR su EC2/EKS, Dataproc, Kubernetes, server propri),
non chi usa Databricks. Pilot a prezzo fisso, poi il 25% delle ore macchina risparmiate. Ogni numero fuori da questa
riga non si conta (per esempio i ricavi di Databricks servono solo come confronto, non come mercato).

## Pagine

**Lette per intero (31):** Q5003, Q5004, Q5007, Q5008, Q5011, Q5012, Q5013, Q5014, Q5015, Q5017, Q5019, Q5020,
Q5021, Q5022, Q5023, Q5024, Q5026, Q5028, Q5030, Q5031, Q5032, Q5033, Q5034, Q5035, Q5038, Q5041, Q5042, Q5043,
Q5044, Q5045, Q5046.
Nota onesta: nelle pagine dei grandi siti (AWS, Onehouse, Acceldata, Databricks, 6sense, Enlyft) i menu ripetuti in
testa e in coda li ho scorsi riuniti su una riga; il testo dell'articolo l'ho letto tutto. Q5038 è la stessa pagina
di Q1038 (Comet contro Gluten) scaricata di nuovo oggi; Q5019 è la stessa discussione di Q1024.

**Lette in parte (2):** Q5002 (SF Technology su Gluten: si legge solo l'introduzione, il resto è dietro
registrazione); Q5018 (listino Azure Databricks: lette le righe 1-720 e le FAQ finali; le altre ~16.000 righe sono
tabelle di istanze con 7.767 celle di prezzo vuote "$-", caricate dal browser, e senza il nome del tipo di lavoro).

**Bloccate o vuote (13):** Q5001 Uber, prova di Quanton (406); Q5005 Teads, costi EMR (403); Q5006 Insider, Spark 3
(403); Q5016 StartupHub su Uber/Quanton (403); Q5025 Uber, aggiornamento di 2 milioni di job Spark (406); Q5027
sessione Pinterest "Saving Millions From Millions" (la pagina mostra solo la home del Summit, niente sessione); Q5029
Fabric, introduzione al Native Execution Engine (403); Q5036 issue Gluten #12232 (522); Q5037 Uber, Velox (406);
Q5039 Velox Spark Query Runner (404); Q5040 Fabric, motore nativo senza costi in più (403); Q5047 Razorpay (404);
Q5048 Lingk su Spot.io (rimanda alla home di Flexera, niente caso).
Ho provato a leggere le copie d'archivio (web.archive.org) di Uber e Teads: il sistema di permessi l'ha negato, quindi
non le ho lette.

## Prima di scrivere: cosa c'era già nei temi (grep)

`grep -i "spark|emr|dataproc|photon|gluten|comet|datapelago|velox"` su `temi/`:
- `Q1-software-di-sistema.md`, Idea A: è la scheda di questa idea. Uso le sue fonti citandole: DataPelago 47 M$
  [Q1012], DataPelago su EKS [Q1013], Photon costa più DBU [Q1024], prezzi Google Lightning [Q1025], Zhihu [Q1032],
  limiti di Gluten [Q1037], differenze di Comet [Q1022], Fabric su Gluten+Velox [Q1023], AWS Labs 1,57-1,63x [Q1038].
  Il suo calcolo A4 usava una spesa **ipotetica** di 1 M$/anno: questo tema cerca la spesa vera.
- `W1-shock-ram.md`: Databricks 7 mld $ di ricavi annualizzati e >1.000 clienti sopra 1 M$ [W4022] (rilette qui
  come Q5024, uscita del 13/8/2026); listino EMR [W4023]. Nessun dato di spesa Spark per azienda.
Nessun altro tema ha spese Spark per cliente.

---

## 1. Quanto spende in server per Spark un'azienda reale

Quasi nessuna azienda scrive la cifra in dollari. Scrivono core, nodi, job al giorno e percentuali di risparmio.
I dollari veri li danno solo i venditori (Onehouse, Acceldata) e PubMatic.

### Aziende enormi

| Azienda | Anno | Cosa dice | Fonte |
|---|---|---|---|
| Salesforce (Data 360) | 2026 | 4 milioni di applicazioni Spark al giorno, quasi 2 milioni su Kubernetes; con un nuovo modo di riempire i nodi l'uso di CPU e memoria sale ~15% e il costo di calcolo scende del 13%, "a significant impact on the annual budget" (cifra non scritta) | Q5026 |
| SF Technology (SF Express) | 2025 | Gluten+Velox dal gennaio 2024, >16.000 task Gluten, **>10.000 core CPU risparmiati**, prestazioni >50% migliori di Spark, operatori che ricadono su Spark ~4% | Q5002 (in parte) |
| Zhihu | 2026 | >10.000 job Spark al giorno; Gluten provato dal 2023, fermato per incompatibilità, ripartito nel 2026 | Q1032 (tema Q1) |
| PubMatic | 2025 | >600 job Spark su >16 PB, 1,9 trilioni di offerte al giorno; **i primi 20 job ottimizzati hanno fatto risparmiare circa 1 M$**; obiettivo -10% di tempo di calcolo nel 2025 | Q5028 |
| GoDaddy | 2024 | cluster Hadoop da 800 nodi e 2,5 PB portato su EMR; -22,75% di spesa batch nel 2022; poi EMR Serverless -62,5% di costo | Q5003 |
| Pinterest | 2025 | Spark su Kubernetes (EKS, Spark Operator) al posto di Hadoop; risparmi descritti senza cifre | Q5043 |
| Clienti Hudi di Onehouse | 2025 | "users who spend **tens of millions of dollars a year** running their pipelines" (venditore) | Q5013 |

### Aziende medie

| Azienda | Anno | Cosa dice | Fonte |
|---|---|---|---|
| Compagnia aerea USA (cliente Onehouse) | 2025 | -60% di costo contro EMR = **3,8 milioni di core-ore l'anno** risparmiate (venditore) → ~6,33 M core-ore/anno di partenza → **0,46-0,56 M$/anno** a prezzi di listino [calcolo S, P1-P2] | Q5012 |
| Fintech quotata (cliente Onehouse) | 2025 | **800.000 $/anno** risparmiati contro EMR, tempi -45% (venditore) → se il costo scende del 45% (IPOTESI), spesa ~1,78 M$/anno | Q5012 |
| Esempio Acceldata (non un cliente) | 2025 | cluster da 1.000 core = 24.000 core-ore/giorno; con Gluten 12.000-16.000; risparmio dichiarato 150-300 k$/anno → **0,63-0,78 M$/anno** di spesa a listino [calcolo S] | Q5008 |
| Servizi finanziari globali (una divisione) | 2024 | >150 server, 1 PB, ~2.000 job al mese su EMR; costi il 40% sopra la previsione; -30% al mese dopo l'ottimizzazione | Q5004 |
| Adevinta (ex eBay Classifieds) | 2022 | 3 PB, 200+ pipeline, 3.000+ applicazioni Spark, cluster di partenza 12 × m5.12xlarge; costo EMR -60% | Q5045 |
| Socure | 2025 | Spark open source su EKS (30-90 executor da 2 core) → EMR Serverless: costo -45,2% (feriali) / -57,1% (weekend) | Q5046 |
| Notion | 2026 | da EMR su EC2 a EMR su EKS, centinaia di worker; costo di calcolo Spark -60-90% (spot e riempimento nodi) | Q5011 |

Controllo incrociato del prezzo: i 150-300 k$ di Acceldata corrispondono a 0,051-0,069 $ per core-ora [calcolo X1],
vicino al prezzo di listino che uso (0,072 $/vCPU-ora solo macchina, 0,089 con la tariffa EMR [P1-P2, da Q5042]).

**Spesa tipica per segmento (calcolo S):**
- **Medio: 0,46-1,78 M$/anno** (tre casi, tutti di venditori o derivati: aerea 0,46-0,56; esempio 1.000 core
  0,63-0,78; fintech 1,78 con ipotesi).
- **Grande: 10-13 M$/anno e oltre** (Onehouse "decine di milioni" → 10 M$ come minimo; SF Tech ~20.000 core di
  partenza → 12,6 M$/anno se pagati a listino cloud, IPOTESI perché SF può avere server propri).

Segnale da tenere a mente: quasi tutti i risparmi grandi letti (GoDaddy, Adevinta, Notion, Socure, servizi
finanziari, Salesforce) **non vengono da un motore più veloce** ma da configurazione, spot, scelta delle macchine e
riempimento dei nodi. Chi ha già fatto queste cose ha una bolletta più bassa su cui calcolare il nostro 25%.

## 2. Quante aziende gestiscono Spark da sole

**Un numero affidabile non c'è.** Nessun sondaggio pubblico letto dice quale quota usa Databricks e quale gestisce
Spark da sola (cercato: nessun risultato; vedi "Cosa non ho potuto verificare"). Ricavi di EMR e Dataproc: AWS e
Google non li pubblicano (non trovati). Quello che c'è sono i conteggi dei venditori di liste commerciali, che non
sono d'accordo tra loro:

| Cosa | Numero | Fonte |
|---|---|---|
| Aziende che usano EMR | 3.525 (Enlyft, 1/12/2026); 9.660 (Sumble, da annunci di lavoro e profili); 9.713-9.813 (6sense) | Q5021, Q5023, Q5020 |
| Solo negli USA | 3.272-3.280 (TheirStack) | Q5022 |
| EMR, aziende con più di 1.000 dipendenti | 42% di 3.525 = ~1.457 (Enlyft); 38% di 9.660 = ~3.670, di cui 1.735 sopra 5.000 (Sumble) | Q5021, Q5023 |
| Dataproc | 2.648 (6sense); 190 (TheirStack) | Q5020, Q5022 |
| Cloudera (Hadoop/Spark in casa) | 8.677 domini (6sense) | Q5020 |
| Spark in generale | 33.833 domini (6sense, include chi usa Databricks) | Q5020 |
| Spark Operator su Kubernetes, utenti dichiarati | ~49 organizzazioni nella lista pubblica (Salesforce, Shell, Carrefour, MongoDB, Roblox in valutazione…) | Q5044 |
| Databricks, per confronto (escluso dal mercato) | >20.000 organizzazioni; >1.000 sopra 1 M$/anno; >100 sopra 10 M$/anno | Q5024 |

Quante di queste spendono abbastanza: **non verificato**. Solo come ordine di grandezza, se tra chi usa EMR la quota
sopra 1 M$/anno fosse la stessa di Databricks (5% = 1.000/20.000, IPOTESI non verificata), sarebbero **176-491
aziende su EMR**, 132 su Dataproc, 434 su Cloudera [calcolo N]. Ma vedi il punto 3: chi è su EMR ha già un motore
più veloce di Spark open source, quindi il mercato "sicuro" è più stretto (Spark open source su Kubernetes, su EC2 o
in casa).

## 3. Chi paga già per far andare Spark più veloce, e quanto

| Chi | Cosa vende | Quanto si paga | Fonte |
|---|---|---|---|
| **DataPelago** | plugin per Spark su EKS; 47 M$ raccolti; clienti in social media, analisi con IA, e-commerce, finanza (senza nomi); "2-10x più veloce, 50-80% di costo in meno" (venditore); prova sul cliente in 3-4 settimane; SOC 2 e ISO 27001 | listino AWS Marketplace: **contratto di 1 mese 100.000 $**, unità "vCPU-ora" (quante ore incluse non è scritto) | Q1012, Q5015, Q5014 |
| DataPelago è su Gluten | la pagina "Powered by" di Gluten elenca "DataPelago Accelerator for Spark" | — | Q5007 |
| **Onehouse (Quanton)** | motore Spark proprio, "2-3x" prezzo/prestazioni; **garantisce -50%** ai clienti Hudi che lasciano EMR; strumento gratis che stima il risparmio dai log di Spark; prova gratis di 30 giorni | prezzo non pubblico; casi: aerea -60%, fintech 800 k$/anno | Q5013, Q5017, Q5012 |
| **Acceldata (ODP)** | distribuzione Hadoop/Spark in casa con Gluten+Velox già dentro | prezzo non letto | Q5008 |
| **Databricks Photon** | motore C++ al posto di Spark | "Photon is more expensive DBU wise" (risposta accettata nel forum); su Azure: "DBU emission rate **2.9X** vs non-Photon" (scritto per le pipeline Lakeflow Classic) e "Enabling Photon will increase DBU count" | Q5019, Q5018 |
| **Google Lightning Engine** | motore veloce di Dataproc (su Gluten+Velox, Q5007) | serverless: 0,089 contro 0,06 $/DCU-ora (+48%); cluster: add-on 0,0025 $/vCPU-ora | Q1025 |
| **Microsoft Fabric NEE** | Gluten+Velox dentro Fabric | "no additional cost" **solo dal risultato di ricerca** (pagine Q5029 e Q5040 bloccate: non letto) | — |
| **AWS EMR runtime** | runtime Spark modificato da AWS, usato da EMR su EC2, EKS, Serverless | tariffa EMR 0,27 $/ora su r5d.4xlarge da 1,152 $/ora = **+23,4%** sulle macchine [P3]; AWS dichiara 4,5x più veloce e 2,8x meno costo di Spark 3.5.1 | Q5042, Q5041 |

Aziende con Gluten in produzione (pagina ufficiale): Uber ("since 2024 to reduce compute costs"), SF Express,
Meituan, Pinterest, Palantir, Oracle, Tencent, BIGO, Baidu, Netease, Alibaba, ByteDance (EMR di Volcengine),
Microsoft Fabric, Google Lightning, IBM, Kyligence, Zhihu, Acceldata, DataPelago [Q5007]; presentazioni 2025 anche
di Xiaohongshu e Xiaomi [Q5030]. Risparmio con numero letto: solo SF Technology (>10.000 core) [Q5002]. I numeri di
Uber (3,4x meno CPU, -65/-98% su tre pipeline) li ho visti **solo nei risultati di ricerca**: la pagina è bloccata.

**Il sovrapprezzo come prova che si paga la velocità** [calcolo C2-C3]: su Google serve almeno 1,48x per
risparmiare in serverless; con Photon, se il 2,9X di DBU valesse anche per i lavori Jobs (non verificato) e il DBU
fosse metà del costo come nell'esempio ufficiale Azure (VM 598 $ + DBU 600 $ [Q5018]), il costo orario sale di 1,95
volte. AWS si fa pagare il 23,4% in più sulle macchine. Quindi sì: i clienti pagano già per la velocità.

**Dato che cambia il quadro per EMR (venditore, da verificare):** AWS dichiara il suo runtime 4,5x più veloce di
Spark 3.5.1 su TPC-DS 3 TB [Q5042] e 4,5x su Iceberg [Q5041]; Gluten fa 1,63x e Comet 1,57x contro Spark open
source [Q1038/Q5038]. Le prove hanno macchine diverse, ma se entrambi i numeri sono veri **chi è già su EMR ha un
motore più veloce di Gluten** (rapporto 1,7-2,8 [calcolo C6]). Nota: la tabella di AWS stessa dà 1,76 h contro 0,51
h = 3,45x, non 4,5x come scritto nel testo [calcolo C5]: incoerenza della fonte. Socure va nella stessa direzione: è
passata da Spark open source su EKS a EMR Serverless e ha speso il 45-57% in meno [Q5046]. Onehouse scrive che EMR
7.12 "finally brings their price/performance within range of the Databricks photon engine" [Q5017, concorrente].

## 4. I risultati diversi tra motori sono un ostacolo reale?

**Sì nei progetti, documentato; racconti di aziende con dati sbagliati in produzione: non trovati.**

Prove lette (issue pubbliche):
- Comet #3881 (aprile 2026): una query con `IN` correlato più `OR` su Spark 4.0 **perde una riga** con Comet
  acceso; atteso (0,1) e (1,2), Comet dà solo (1,2) [Q5032].
- Comet #4180 (maggio 2026), scritta dal capo progetto: i test girano "almost exclusively" con la configurazione
  predefinita, quindi con impostazioni diverse (es. `timeParserPolicy=LEGACY`, date prima del 1582) "results are
  silently wrong with no warning"; elenca una lista di "correctness bombs" e dice che gli utenti cambiano queste
  impostazioni in produzione [Q5033].
- Comet #4098 (aprile 2026): su Spark 4.1 il lettore Parquet nativo "returns different rows than Spark" con uno
  schema dato dall'utente, e il filtro bloom dà risultati diversi [Q5034]. Ogni nuova versione di Spark riapre
  differenze.
- Gluten #12241 (giugno 2026): tabelle Delta con mappatura delle colonne per id: Gluten legge per nome e
  "silently produces wrong results" dopo cambi di schema; cita un'altra correzione di risultati sbagliati sui filtri
  di partizione (#10511/#12240) [Q5035].
- Gluten non supporta la modalità ANSI (predefinita in Spark 4.0): ricade su Spark; se la si forza, "the results do
  not match Spark" [Q5038]. Altri casi già nel tema Q1 [Q1022, Q1037].

Cosa fanno le aziende: GoDaddy, prima di spostare i job, controlla input, partizioni e numero di righe "to ensure
identical data processing" [Q5003]; Zhihu fa girare i job in doppio e si è fermata per incompatibilità [Q1032, parte
leggibile]; DataPelago vende il ritorno automatico a Spark stadio per stadio per togliere il rischio "tutto o
niente" [Q5015] (parla di job che falliscono, non di risultati sbagliati).

Due cose che indeboliscono il nostro vantaggio, da dire chiaramente:
- **Comet sta risolvendo da solo una parte del problema**: il "codegen dispatcher" fa girare per impostazione
  predefinita le espressioni solo in parte compatibili (regex, JSON, alcune date e array) con il codice di Spark
  stesso, "so they produce results that match Spark exactly" [Q5038].
- **Anche Spark da solo può non essere ripetibile**: nel forum Databricks un utente ha risultati instabili su Spark
  normale e stabili su Photon con un confronto tra decimali dopo un LEFT JOIN [Q5031]. Il nostro confronto deve
  distinguere "il motore veloce sbaglia" da "Spark stesso non dà sempre lo stesso risultato".

## 5. Calcolo del valore per cliente (regola del 25%)

File: `calcoli/Q5_spark_valore.py` e `.awk`, uscite identiche. Formula: risparmio = spesa × quota accelerata ×
(1 − 1/speedup); a noi il 25%. Speedup 1,57-1,63 [Q1038/Q5038]; quota accelerata 50-90% (IPOTESI, come nel tema
Q1). Righe V dell'uscita:

| Segmento (spesa/anno) | Risparmio cliente $/anno | **A noi 25% $/anno** |
|---|---|---|
| Medio basso: aerea, 0,46 M$ (EC2) | 82.777-158.621 | **20.694-39.655** |
| Medio: 1.000 core, 0,63-0,78 M$ | 114.494-270.819 | **28.623-67.705** |
| Medio alto: fintech, 1,78 M$ (IPOTESI) | 322.718-618.405 | **80.679-154.601** |
| Grande: 10 M$ (minimo Onehouse) | 1.815.287-3.478.528 | **453.822-869.632** |
| Grande: SF Tech 12,6 M$ (IPOTESI prezzo cloud) | 2.289.875-4.387.954 | **572.469-1.096.988** |

Confronto con i prezzi dei concorrenti [calcolo C1, C4]: la nostra quota vale 0,0033-0,0063 $ per vCPU-ora di
partenza, cioè **1,3-2,5 volte** l'add-on Lightning di Google (0,0025). Su Dataproc il cliente può comprare il motore
veloce da Google a meno: lì il nostro prezzo non regge. DataPelago a listino chiede 1,2 M$/anno: il nostro 25% è
molto più basso per un cliente medio.

## Esito

**Il numero regge, per il segmento "Spark open source gestito da sé" (Kubernetes, EC2, server propri).**
Il tema Q1 aveva usato 1 M$/anno come spesa ipotetica e ricavato 45-87 k$/anno a noi. La spesa media trovata nei casi
letti è 0,46-1,78 M$/anno: 1 M$ sta dentro. A noi vanno **~21-155 k$/anno per un cliente medio** (centro ~29-68 k$
con 0,63-0,78 M$) e **~0,45-1,1 M$/anno per un cliente grande**. È un buon risultato: un pilot a prezzo fisso più
anche solo 10 clienti medi fanno 0,3-0,7 M$/anno [deduzione dai numeri sopra].

**Per i clienti su EMR (EC2, EKS, Serverless) e Dataproc il numero, oggi, non regge**, per due motivi letti:
1. su EMR il punto di partenza non è Spark open source ma il runtime di AWS, che AWS dichiara 3,45-4,5x più veloce di
   Spark open source [Q5042, Q5041], più di quanto Gluten/Comet guadagnano (1,57-1,63x [Q1038]). Non è verificato
   (sono numeri del venditore e prove su macchine diverse), quindi **non chiudo il segmento EMR**: va misurato;
2. su Dataproc Google vende già il motore veloce a 0,0025 $/vCPU-ora, meno della nostra quota.
Come arrivare all'obiettivo con i numeri: (a) puntare prima su chi gira Spark open source (lista Spark Operator
[Q5044], clienti Cloudera/Hadoop in casa [Q5020], chi usa Hudi come i clienti Onehouse [Q5013]); (b) misurare gratis,
in container, Gluten e Comet contro Spark open source su TPC-DS piccolo (prova già descritta nel tema Q1); (c) per
EMR serve una prova contro il runtime EMR, che costa soldi AWS: **non autorizzata, non fatta**.

Rischi letti: Onehouse vende già "-50% garantito" con stima gratuita [Q5013]; DataPelago è costruito su Gluten
[Q5007]; Comet rende i risultati identici per impostazione predefinita su sempre più espressioni [Q5038]; chi gestisce
Spark da solo a volte passa al gestito (Socure [Q5046]).

## Cosa non ho potuto verificare

- **Spesa Spark in dollari di un'azienda reale non venditore**: nessuna pagina letta la dà (tranne PubMatic, "~1 M$
  risparmiati sui primi 20 job" [Q5028], senza spesa totale). Le spese della tabella vengono da casi di venditori
  (Onehouse, Acceldata) e da miei calcoli con prezzi di listino on-demand (gli sconti dei clienti non li conosco).
- La spesa della fintech (1,78 M$) usa l'ipotesi che il costo scenda come il tempo (-45%); quella di SF Tech (12,6 M$)
  usa il prezzo cloud, ma SF potrebbe avere server propri.
- **Quante aziende gestiscono Spark da sole**: nessun sondaggio trovato; i conteggi di EMR vanno da 3.525 a 9.813 a
  seconda del venditore di liste. La quota sopra 1 M$/anno (5%) è presa da Databricks per analogia: ipotesi.
- Ricavi di EMR e Dataproc: non pubblici (non trovati).
- Se Gluten o Comet si possono aggiungere **sopra** il runtime EMR, e quanto guadagnano contro il runtime EMR invece
  che contro Spark open source: non trovato. È il dato che decide il segmento EMR.
- Il 2,9X di DBU per Photon è scritto per le pipeline Lakeflow Classic; per Jobs Compute non l'ho verificato (le
  tabelle con 0,75 / 1,50 / 1,88 DBU per DS3 v2 nel listino Azure non dicono a quale tipo di lavoro si riferiscono).
- Fabric "nessun costo in più": solo dai risultati di ricerca (Q5029, Q5040 bloccate).
- Uber: risparmi con Gluten (3,4x meno CPU, -65/-98%), prova di Quanton e controllo in ombra dei risultati su Velox:
  visti solo nei risultati di ricerca (Q5001, Q5025, Q5037 bloccate). Pinterest "decine di milioni risparmiati":
  solo dal titolo della sessione (Q5027 vuota).
- Prezzo vero di DataPelago per vCPU-ora (il listino dice 100.000 $/mese senza la quantità) e prezzo di Onehouse.
- Un'azienda che abbia avuto **dati sbagliati in produzione** per colpa di Gluten/Comet/Photon e lo racconti: non
  trovata. Le prove sono issue dei progetti.
- La quota delle ore Spark che resta identica e più veloce (50-90%) resta un'ipotesi: va misurata nella prima prova.
