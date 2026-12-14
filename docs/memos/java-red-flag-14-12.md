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
  (container personalizzati) ma non su serverless, sul runtime ML e su Graviton; che su EMR Serverless si può usare una
  JDK propria in un'immagine personalizzata, con vincoli; che Azul vende già "meno memoria" e "−20% di costo cloud" su Java; un ordine di grandezza
  di quante aziende usano Spark su Databricks e fuori.
- **NON verificato:** i ricavi veri di Azul; se una JVM modificata funzioni davvero dentro un container di Databricks o
  un'immagine di EMR Serverless; se Azul riduca la memoria anche con meccanismi non documentati (verificati: codice più
  veloce [K02 r.56] e heap elastico [memo olix]); la quota di Databricks su serverless, ML o Graviton; perché i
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
- **Perché il metodo è vuoto:** TeraHeap (2023) chiedeva Spark modificato ed è GPL (il GC Parallel invece non blocca Spark batch, vedi (b)2) [fonte:
  W4002, W1]; e il valore in $ di un GB risparmiato è salito nel 2026 (OVH: DDR5 "sei volte" un anno prima [fonte:
  W4008]; previsioni TrendForce di +58-63% nel 2Q26 e +13-18% nel 3Q26 sui contratti [fonte: U1002, U1001]).
- **Il rischio vero che il red flag segnala:** Azul è un concorrente **diretto** nella testa del cliente ("ho già una
  JVM che riduce memoria e costi"). Dobbiamo battere Azul sui GB, non solo il GC normale. NON VERIFICATO: quanto riduce
  Azul sui carichi con molti oggetti freddi.
- **Le piattaforme gestite chiudono la porta solo in parte:** su EMR su EC2 la JVM si cambia con `JAVA_HOME` [fonte: K06]; su
  Databricks il cliente mette la JDK nella sua immagine con i container personalizzati [fonte: K12 r.72, 83]; ma **non** su
  Databricks serverless [fonte: K15 r.106-107], sul runtime ML e sulle istanze Graviton [fonte: K12 r.30, 36], e solo su
  calcolo dedicato (in beta anche su calcolo standard) con il servizio abilitato dall'amministratore
  [fonte: K12 r.2-25, r.11]; su EMR Serverless AWS permette
  "le tue versioni di JDK" in un'immagine personalizzata, ma vieta di cambiare `JAVA_HOME` e avverte che toccare i
  binari dell'immagine può far fallire i job [fonte: K16 r.26, 347-357]. NON VERIFICATO in pratica che una JVM
  modificata funzioni lì dentro.

**Cosa cambia:** Azul entra come concorrente diretto da battere sui numeri; la prova TeraHeap deve confrontarsi anche
con Azul Prime (le versioni Stream sono gratuite per la valutazione [fonte: memo `idee-stile-olix.md` r.304, ramo memo-e-laboratorio]). La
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
2. **Solo Parallel GC e JDK 8/17** [fonte: W1, lettura del repository]. Per Spark batch questo **non** blocca (cambiare GC
   è un flag e a pari DRAM TeraHeap batte G1 del 21-48% [fonte: W1 r.253-255, W4002]); blocca solo i servizi a bassa
   latenza.
3. **Codice GPLv2**: la JVM va data con i sorgenti; il codice non si vende da solo [fonte: W1].
4. **La RAM costava poco fino all'estate 2025**: la carenza di DDR5 parte da settembre 2025 [fonte: W4008 r.1352] e i
   rincari forti sono del 2026 [fonte: U1002, U1001, W1019].
5. **Le piattaforme gestite** rendono più difficile, e a volte impossibile, cambiare la JVM: Databricks la fa mettere nell'immagine del container
   personalizzato, ma non su serverless, ML e Graviton [fonte: K12, K15]; su EMR su EC2 si cambia con `JAVA_HOME`
   [fonte: K06].
6. **Fiducia:** cambiare la JVM in produzione chiede fiducia. Ma Azul dimostra che si fa e si paga [fonte: J01, K02].

NON VERIFICATO: che i ricercatori non stiano già lavorando a un'azienda (il CV pubblico del primo autore si ferma al 2021
[fonte: K10]).

## (c) Che quota di Spark gira dove la JVM non si cambia

- **Databricks:** con i container personalizzati la JDK la mette il cliente [fonte: K12 r.72, 83], su calcolo dedicato
  (in beta anche su standard) e con il servizio abilitato [fonte: K12 r.2-25, r.11]. **Non si cambia** su serverless [fonte: K15 r.106-107], sul
  runtime ML e su Graviton [fonte: K12 r.30, 36]: lì si sceglie solo tra le JDK di Databricks (17 o 21) [fonte: K11].
  NON VERIFICATO: che una JVM modificata funzioni nei container e quanta parte di Databricks sia serverless, ML o
  Graviton.
- **EMR su EC2:** si cambia con `JAVA_HOME` [fonte: K06]. **EMR Serverless:** JDK propria ammessa in un'immagine
  personalizzata, senza cambiare `JAVA_HOME` e con il rischio dichiarato se si toccano i binari [fonte: K16]. **Dataproc, Kubernetes, server propri:** NON
  VERIFICATO nei documenti, ma lì il cliente controlla l'immagine.
- **Quota di Databricks** [calcolo, `J_spark_gestito.py` e `.awk`]: modo 1 (numero dichiarato da Databricks + liste di
  EMR, Dataproc, Cloudera) 49-62%; modo 2 (nessun ingresso in comune: solo la classifica "Big Data Analytics" di 6sense, Databricks contro Hadoop e
  Spark SQL) 62-77%. Fuori da Databricks: 12-21 mila organizzazioni (modo 1) o ~18 mila domini (modo 2). Limiti: aziende, non RAM; doppioni.
- **Quindi:** la JVM non si cambia su Databricks serverless, ML e Graviton (quota non nota); è difficile sul resto di
  Databricks (container su calcolo dedicato, in beta su standard). Databricks pesa il 49-77% delle aziende contate (modo 1:
  utenti di Spark gestito; modo 2: domini di Databricks, Hadoop e Spark SQL). Il cliente facile è
  fuori da Databricks: 12-21 mila organizzazioni su EMR, Dataproc e Cloudera (le sole contate); Kubernetes e server propri
  in più, non contati.
- **Un numero affidabile sulla quota di RAM o di spesa non esiste** in pubblico (cercato nel giro Q5: niente) [fonte:
  Q5-spark-spesa.md r.94-95].

## Coerenza con quanto detto prima

- Nel memo `java-12-domande-14-12.md` ho scritto "non esiste un prodotto che tenga gli oggetti freddi fuori dal GC per
  risparmiare RAM": resta vero per il **metodo**. Ma lì Azul era scritto come "non fa la nostra cosa"; ora è un
  concorrente diretto sul **bisogno** (fatto nuovo: K02 r.49, J01 r.68). Aggiungo Terracotta BigMemory (K04, K05).
- L'handoff Java dice che a Mirko "un campo vuoto insospettisce": è lo stesso istinto di oggi. I dati dicono che il campo
  non è vuoto (si paga per aggirare il GC e per avere meno memoria su Java): è vuoto solo il nostro metodo.
- Il cliente facile si restringe a chi sta fuori da Databricks; dentro Databricks solo i container su calcolo dedicato (in beta
  su standard)
  (fatti nuovi: K12, K15, K16).

## Fonti lette

Per intero: K01 Wikipedia Azul; K02 profilo Azul (AI & Software Report); K03 Azul, chiusura Thoma Bravo; K04 The Register
su Software AG e Terracotta; K05 InfoQ su BigMemory; K06 AWS EMR, JVM; K07 EMR Serverless, Java 17; K10 CV del primo
autore di TeraHeap (PDF); K12 Databricks, container personalizzati (trovata dal revisore); K13, K14 6sense, Databricks e
Azure Databricks; K15 Databricks, limiti del serverless; K16 AWS, immagini personalizzate di EMR Serverless (K15 e K16
trovate dal revisore del giro 2). In parte: K11 note di rilascio Databricks Runtime 18.0 (sezione JDK). Bloccate: forum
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

**Giro 2 — NON PULITO: 0 critici, 1 alto, 3 medi, 3 bassi.** Calcoli rilanciati: identici.
- ALTO, "in senso stretto nessuna" smentito dai limiti dei container (ML, Graviton, solo calcolo dedicato) e dal
  serverless: **accettato** dopo aver scaricato K15 (r.106-107) e riletto K12 (r.30, 36). Sezione (c) riscritta. Il
  verdetto non cambia.
- MEDIO, EMR Serverless "NON VERIFICATO" ma verificabile: **accettato**, letto K16 (JDK propria ammessa, con vincoli).
- MEDIO, (b)2 contro la conclusione di W1: **accettato** (W1 r.253-255); ridimensionato ai servizi a bassa latenza.
- MEDIO, secondo modo con tre ingressi in comune: **accettato**; il modo 2 ora non ha ingressi in comune (classifica
  6sense "Big Data Analytics", K13): 62-77%.
- BASSI (commento del .py, meccanismo di Azul, data dello shock: settembre 2025 [W4008 r.1352]): corretti.

**Giro 3 — PULITO: 0 critici, 0 alti, 2 medi, 3 bassi.** Calcoli rilanciati: identici; modo 2 indipendente. Correzioni:
- MEDIO, frase vecchia in "Coerenza" ("è vuoto solo il motivo RAM"): ora "è vuoto solo il nostro metodo".
- MEDIO, "solo su calcolo dedicato": aggiunta la beta su calcolo standard (K12 r.11).
- BASSI: verdetto allineato a (b)2 sul GC Parallel; piattaforme contate dal calcolo scritte con precisione; rimando al
  memo olix corretto (r.304).

**Giro 4 — PULITO: 0 critici, 0 alti, 0 medi, 0 bassi.** Calcoli rilanciati: identici; correzioni del giro 3 giuste e
coerenti.

**Riepilogo:** 4 giri; rilievi per giro (critici/alti/medi/bassi): 0/2/1/1, 0/1/3/3, 0/0/2/3, 0/0/0/0. Ultimo giro:
pulito senza rilievi.
