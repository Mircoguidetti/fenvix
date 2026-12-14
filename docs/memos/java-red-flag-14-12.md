# Idea Java: "nessuno lo vende" è un red flag? — 14/12/2026

Seguito del memo `docs/memos/java-12-domande-14-12.md`, stessa sessione gstack `/office-hours` (modalità Startup), poi
revisore esterno (istanza di Claude con contesto nuovo; Codex non è installato). Passo autorizzato da Mirko ("avvia",
14/12 15:59): solo verifiche su carta, **non** la prova TeraHeap. Esito della revisione in fondo.

Etichette: **[misurato]**, **[calcolo]**, **[codice]**, **[fonte]**, **[venditore]**, **NON VERIFICATO** (all'inizio).
Fonti nuove: `docs/ricerca-idee/fonti/java-red-flag/K*.txt`; calcoli: `docs/ricerca-idee/calcoli/J_spark_gestito.*`.
Fonti `Q5…` e `W…`: ramo `claude/festive-planck-nqs3n9`, `docs/ricerca-idee/`.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato:** che prodotti per tenere dati Java fuori dal GC si vendono da anni (Terracotta BigMemory dal 2010,
  Hitachi, Azul per le pause); che Azul non pubblica i ricavi ma è stata valutata in due operazioni (2020 e 2025); che su
  EMR su EC2 la JVM si cambia con `JAVA_HOME`; che su Databricks il cliente può mettere la JDK nella sua immagine
  (container personalizzati); che Azul vende già "meno memoria" e "−20% di costo cloud" su Java; un ordine di grandezza
  di quante aziende usano Spark su Databricks e fuori.
- **NON verificato:** i ricavi veri di Azul; se una JVM modificata funzioni davvero dentro un container di Databricks o
  un'immagine di EMR Serverless; con quale meccanismo Azul riduce la memoria; perché i
  ricercatori di TeraHeap non hanno fondato un'azienda (nessuna fonte lo dice: leggo solo i fatti intorno); la quota di
  RAM di Spark (non di aziende) fuori da Databricks.

## Cosa vendiamo e a chi (riga obbligatoria)

Una JVM che tiene gli oggetti Java freddi fuori dal lavoro del GC, per pagare meno RAM, a chi paga i server di Spark con
cache nell'heap **dove può scegliere la JVM** (EMR, Kubernetes, server propri o in hosting). Numeri fuori da questa riga
non si contano.

## Verdetto (mia responsabilità)

**No, il red flag non uccide l'idea, perché i dati dicono che il campo non è vuoto: è vuoto solo il nostro metodo.**
- **Il bisogno si vende già, anche per la RAM.** Azul vende Prime con "memoria ridotta" e "−20% e oltre di costo cloud"
  [venditore, K02 r.49, 56] e, con ActiveViam, "−50% di costo" su istanze a memoria grande [venditore, J01 r.68];
  Terracotta vendeva dal 2010 dati Java fuori dal GC anche per "consolidare i server" [fonte: K05 r.45]; Hitachi lo
  vende contro le pause [fonte: J22]; ScaleOps e CloudBolt vendono "ottimizzazione della memoria JVM" su Kubernetes
  [fonte: D042, D043]. Quindi chi compra esiste e paga: il red flag "nessuno lo vende" è falso per il bisogno.
- **È vuoto il metodo:** nessuno vende "oggetti vivi freddi spostati fuori dalla RAM". Azul riduce la memoria con codice
  più veloce e con l'heap elastico che restituisce la memoria vuota [fonte: memo `idee-stile-olix.md`, "Concorrenza";
  NON VERIFICATO: altri meccanismi di Azul non documentati]. È il caso Bumble/Tinder: stesso bisogno, modo diverso.
- **Perché il metodo è vuoto:** TeraHeap (2023) chiedeva Spark modificato e un GC vecchio (Parallel) ed è GPL [fonte:
  W4002, W1]; e il valore in $ di un GB risparmiato è salito nel 2026 (OVH: DDR5 "sei volte" un anno prima [fonte:
  W4008]; previsioni TrendForce di +58-63% nel 2Q26 e +13-18% nel 3Q26 sui contratti [fonte: U1002, U1001]).
- **Il rischio vero che il red flag segnala:** Azul è un concorrente **diretto** nella testa del cliente ("ho già una
  JVM che riduce memoria e costi"). Dobbiamo battere Azul sui GB, non solo il GC normale. NON VERIFICATO: quanto riduce
  Azul sui carichi con molti oggetti freddi.
- **Le piattaforme gestite non chiudono la porta:** su EMR su EC2 la JVM si cambia con `JAVA_HOME` [fonte: K06]; su
  Databricks il cliente mette la JDK nella sua immagine con i container personalizzati [fonte: K12 r.72, 83]; su EMR
  Serverless `JAVA_HOME` punta alla JDK già nell'immagine di AWS [fonte: K07] (un'immagine personalizzata: NON
  VERIFICATO). NON VERIFICATO in pratica che una JVM modificata funzioni lì dentro.

**Cosa cambia:** Azul entra come concorrente diretto da battere sui numeri; la prova TeraHeap deve confrontarsi anche
con Azul Prime (le versioni Stream sono gratuite per la valutazione [fonte: memo `idee-stile-olix.md`, "Fonti"]). La
prova resta ferma fino a un nuovo sì di Mirko.

## (a) Quanto incassa chi vende JVM migliori, e su cosa si basa quel valore

| Chi | Incassi | Su cosa si basa il valore | Fonte |
|---|---|---|---|
| Azul | **Non pubblici.** Nel 2020 gli azionisti hanno ricevuto ~340 M$ nell'operazione Vitruvian/Lead Edge; a dicembre 2025 Thoma Bravo ne ha preso la maggioranza (cifra non pubblica). Stima di terzi 58,5 M$/anno: NON VERIFICATA | 1) **licenze**: uscita da Oracle (Ausgrid −80% di costi di licenza); 2) **costo cloud / server**: "centinaia di server in meno" (Taboola, citazione del venditore), premio "Cloud Cost Management"; 3) **latenza**: GC senza pause | K01 r.150, K02 r.65 e 139, K03, J01, J13 |
| Oracle Java SE | Non riportati a parte | licenze e supporto; audit | J08 |
| Terracotta BigMemory (2010) | 55 dipendenti nel 2011; comprata da Software AG, cifra non pubblica | **pause del GC** su cache grandi: dati "fuori dall'heap", provato "oltre 100 GB" | K04, K05 |
| Hitachi uCosminexus | Non pubblici | **pause**: "Explicit heap" fuori dal GC | J22 |

**Lettura:** il valore pagato è licenze, latenza, numero di server **e memoria**: Azul Prime dichiara "memoria ridotta"
e "−20% e oltre di costo cloud" [venditore, K02 r.49]. Il bisogno "meno RAM su Java" quindi si vende già. Non si vende il
nostro metodo (oggetti freddi fuori dalla RAM).

## (b) Perché nessuno ha fatto un prodotto da TeraHeap (2023-2026)

Nessuna fonte lo dice in modo diretto. I fatti che lo spiegano, verificati:
1. **Serviva cambiare Spark**, non solo la JVM: TeraHeap chiede suggerimenti dal framework e senza va peggio [fonte:
   W1030, W1-shock-ram.md].
2. **Solo Parallel GC e JDK 8/17**, mentre i clienti usano G1 (default) [fonte: W1, lettura del repository].
3. **Codice GPLv2**: la JVM va data con i sorgenti; il codice non si vende da solo [fonte: W1].
4. **La RAM costava poco fino al 2025**; lo shock è del 2026 [fonte: U1002, U1001, W1019].
5. **Le piattaforme gestite** rendono più difficile, non impossibile, cambiare la JVM: Databricks la fa mettere
   nell'immagine del container personalizzato [fonte: K12]; su EMR su EC2 si cambia con `JAVA_HOME` [fonte: K06].
6. **Fiducia:** cambiare la JVM in produzione chiede fiducia. Ma Azul dimostra che si fa e si paga [fonte: J01, K02].

NON VERIFICATO: che i ricercatori non stiano già lavorando a un'azienda (il CV pubblico del primo autore si ferma al 2021
[fonte: K10]).

## (c) Che quota di Spark gira dove la JVM non si cambia

- **Databricks:** la JDK sta nell'immagine; con i container personalizzati la mette il cliente [fonte: K12 r.72, 83].
  Nelle immagini standard si sceglie tra JDK 17 e 21 [fonte: K11 r.54-74]. NON VERIFICATO: che una JVM modificata
  funzioni lì e che Databricks la supporti.
- **EMR su EC2:** si cambia con `JAVA_HOME` [fonte: K06]. **EMR Serverless:** `JAVA_HOME` punta alla JDK dell'immagine
  di AWS [fonte: K07]; con un'immagine personalizzata: NON VERIFICATO. **Dataproc, Kubernetes, server propri:** NON
  VERIFICATO nei documenti, ma lì il cliente controlla l'immagine.
- **Quota di Databricks** [calcolo, `J_spark_gestito.py` e `.awk`]: modo 1 (numero dichiarato da Databricks + liste di
  EMR, Dataproc, Cloudera) 49-62%; modo 2 (solo domini contati da 6sense, numeratore e denominatore della stessa fonte)
  59-74%. Fuori da Databricks: 12-21 mila organizzazioni. Limiti: aziende, non RAM; doppioni.
- **Quindi:** dal 50% al 75% delle aziende Spark è su Databricks, dove entrare è **più difficile** (container
  personalizzati) ma non escluso. La risposta alla domanda "quanta parte di Spark gira dove la JVM non si cambia" è: in
  senso stretto **nessuna di quelle viste**; in pratica la parte difficile è il 50-75%.
- **Un numero affidabile sulla quota di RAM o di spesa non esiste** in pubblico (cercato nel giro Q5: niente) [fonte:
  Q5-spark-spesa.md r.94-95].

## Coerenza con quanto detto prima

- Nel memo `java-12-domande-14-12.md` ho scritto "non esiste un prodotto che tenga gli oggetti freddi fuori dal GC per
  risparmiare RAM": resta vero per il **metodo**. Ma lì Azul era scritto come "non fa la nostra cosa"; ora è un
  concorrente diretto sul **bisogno** (fatto nuovo: K02 r.49, J01 r.68). Aggiungo Terracotta BigMemory (K04, K05).
- L'handoff Java dice che a Mirko "un campo vuoto insospettisce": è lo stesso istinto di oggi. I dati dicono che il campo
  non è vuoto (si paga per aggirare il GC), è vuoto solo il motivo RAM, e da pochi mesi.
- Il cliente non si restringe: anche Databricks resta possibile, ma più difficile (fatto nuovo: K12).

## Fonti lette

Per intero: K01 Wikipedia Azul; K02 profilo Azul (AI & Software Report); K03 Azul, chiusura Thoma Bravo; K04 The Register
su Software AG e Terracotta; K05 InfoQ su BigMemory; K06 AWS EMR, JVM; K07 EMR Serverless, Java 17; K10 CV del primo
autore di TeraHeap (PDF); K12 Databricks, container personalizzati (trovata dal revisore); K13, K14 6sense, Databricks e
Azure Databricks. In parte: K11 note di rilascio Databricks Runtime 18.0 (sezione JDK). Bloccate: forum
Databricks (pagina vuota), LinkedIn. Dai giri precedenti: J01, J08, J13, J22; Q5-spark-spesa.md; W1-shock-ram.md.

## Revisione esterna (seconda opinione di gstack office-hours: istanza di Claude, solo file e domanda)

**Giro 1 — NON PULITO: 0 critici, 2 alti, 1 medio, 1 basso.** Calcoli rilanciati: identici.
- ALTO, "su Databricks la JVM non si cambia" non era nella fonte: **accettato** dopo aver scaricato la pagina dei
  container personalizzati (K12 r.72, 83: la JDK la mette il cliente). Sezione (c) e verdetto riscritti.
- ALTO, "nessuno vende per la RAM" smentito da Azul (K02 r.49 "reduced memory", J01 r.68) e da Terracotta (K05 r.45):
  **accettato** dopo aver riletto le righe. Ho difeso il punto che resta vero: nessuno vende il **metodo** (oggetti
  freddi fuori dalla RAM). Il verdetto non cambia ("non uccide"), ma per un motivo diverso: il bisogno è già pagato, e
  Azul diventa un concorrente diretto.
- MEDIO, secondo modo con lo stesso numeratore: **accettato**; il modo 2 ora usa solo domini contati da 6sense (K13).
- BASSO, aumenti DRAM scritti come avvenuti: ora scritti come previsioni TrendForce.
