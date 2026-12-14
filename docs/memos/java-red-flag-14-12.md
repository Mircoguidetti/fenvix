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
  EMR la JVM si cambia con `JAVA_HOME`; che Databricks offre solo la scelta tra JDK della sua lista; un ordine di
  grandezza di quante aziende usano Spark su Databricks e fuori.
- **NON verificato:** i ricavi veri di Azul; se su Databricks uno script di avvio possa sostituire la JVM; perché i
  ricercatori di TeraHeap non hanno fondato un'azienda (nessuna fonte lo dice: leggo solo i fatti intorno); la quota di
  RAM di Spark (non di aziende) fuori da Databricks.

## Cosa vendiamo e a chi (riga obbligatoria)

Una JVM che tiene gli oggetti Java freddi fuori dal lavoro del GC, per pagare meno RAM, a chi paga i server di Spark con
cache nell'heap **dove può scegliere la JVM** (EMR, Kubernetes, server propri o in hosting). Numeri fuori da questa riga
non si contano.

## Verdetto (mia responsabilità)

**No, il red flag non uccide l'idea. Ma è vero a metà, e restringe il cliente.**
- **Falso a metà:** "nessuno vende un modo per togliere dati Java dal GC" non è vero. Si vende dal 2010 (Terracotta
  BigMemory, poi Software AG), lo vende Hitachi, e Azul vende una JVM diversa a pagamento. Il mercato "pago per
  aggirare il GC" esiste. Quello che non esiste è il **motivo RAM**: tutti lo vendono contro le **pause**, nessuno per
  **pagare meno RAM**.
- **Spiegato dal tempo:** il motivo RAM è nato nel 2026. I contratti DRAM sono saliti del 58-63% in un solo trimestre
  (2Q26) e ancora del 13-18% nel 3Q26 [fonte: U1002, U1001]; TeraHeap è del 2023, quando la RAM costava poco, e chiedeva
  Spark modificato e un GC vecchio (Parallel) [fonte: W4002, W1]. Un campo vuoto da pochi mesi non è la stessa cosa di un
  campo vuoto da dieci anni.
- **Vero a metà:** circa metà o più delle aziende che usano Spark sta su Databricks (49-62%) [calcolo,
  `J_spark_gestito.*`], dove la JVM non si sceglie liberamente [fonte: K11]. Lì non possiamo entrare. Restano circa
  12-21 mila organizzazioni fuori (EMR, Dataproc, Cloudera e simili; conteggi con doppioni) [calcolo].

**Cosa cambia:** il cliente diventa "Spark su EMR, Kubernetes o server propri", non "Spark" in generale. La prova
successiva resta la prova TeraHeap (serve un nuovo sì di Mirko).

## (a) Quanto incassa chi vende JVM migliori, e su cosa si basa quel valore

| Chi | Incassi | Su cosa si basa il valore | Fonte |
|---|---|---|---|
| Azul | **Non pubblici.** Nel 2020 gli azionisti hanno ricevuto ~340 M$ nell'operazione Vitruvian/Lead Edge; a dicembre 2025 Thoma Bravo ne ha preso la maggioranza (cifra non pubblica). Stima di terzi 58,5 M$/anno: NON VERIFICATA | 1) **licenze**: uscita da Oracle (Ausgrid −80% di costi di licenza); 2) **costo cloud / server**: "centinaia di server in meno" (Taboola, citazione del venditore), premio "Cloud Cost Management"; 3) **latenza**: GC senza pause | K01 r.150, K02 r.65 e 139, K03, J01, J13 |
| Oracle Java SE | Non riportati a parte | licenze e supporto; audit | J08 |
| Terracotta BigMemory (2010) | 55 dipendenti nel 2011; comprata da Software AG, cifra non pubblica | **pause del GC** su cache grandi: dati "fuori dall'heap", provato "oltre 100 GB" | K04, K05 |
| Hitachi uCosminexus | Non pubblici | **pause**: "Explicit heap" fuori dal GC | J22 |

**Lettura:** il valore pagato è licenze, latenza e numero di server. **Nessuno vende "GB di RAM in meno"** su Java. È il
nostro angolo, non una prova che il mercato non esista: chi compra Azul paga già per "meno server" [venditore].

## (b) Perché nessuno ha fatto un prodotto da TeraHeap (2023-2026)

Nessuna fonte lo dice in modo diretto. I fatti che lo spiegano, verificati:
1. **Serviva cambiare Spark**, non solo la JVM: TeraHeap chiede suggerimenti dal framework e senza va peggio [fonte:
   W1030, W1-shock-ram.md].
2. **Solo Parallel GC e JDK 8/17**, mentre i clienti usano G1 (default) [fonte: W1, lettura del repository].
3. **Codice GPLv2**: la JVM va data con i sorgenti; il codice non si vende da solo [fonte: W1].
4. **La RAM costava poco fino al 2025**; lo shock è del 2026 [fonte: U1002, U1001, W1019].
5. **Le piattaforme gestite**: Databricks fa scegliere solo tra le sue JDK (17 o 21) [fonte: K11 r.54-74]; su EMR la JVM
   si cambia con `JAVA_HOME` in `spark-env` e `hadoop-env` [fonte: K06], anche su EMR Serverless [fonte: K07].
6. **Fiducia:** cambiare la JVM in produzione chiede fiducia. Ma Azul dimostra che si fa e si paga [fonte: J01, K02].

NON VERIFICATO: che i ricercatori non stiano già lavorando a un'azienda (il CV pubblico del primo autore si ferma al 2021
[fonte: K10]).

## (c) Che quota di Spark gira dove la JVM non si cambia

- **Databricks:** la JVM non si cambia (solo le JDK offerte) [fonte: K11]. NON VERIFICATO: se uno script di avvio
  possa installarne un'altra.
- **EMR, EMR Serverless:** si cambia con `JAVA_HOME` [fonte: K06, K07]. **Dataproc, Kubernetes, server propri:** NON
  VERIFICATO nei documenti, ma lì il cliente controlla l'immagine.
- **Quota** [calcolo, `J_spark_gestito.py` e `.awk`]: Databricks 49-62% delle organizzazioni contate (modo 1, con le
  liste di EMR, Dataproc e Cloudera) e 59% (modo 2, sul totale Spark di 6sense). Fuori da Databricks: 12-21 mila
  organizzazioni (modo 1) o ~14 mila (modo 2). Limiti: conteggi di aziende, non di RAM; unità diverse e doppioni.
- **Un numero affidabile sulla quota di RAM o di spesa non esiste** in pubblico (cercato nel giro Q5: niente) [fonte:
  Q5-spark-spesa.md r.94-95].

## Coerenza con quanto detto prima

- Nel memo `java-12-domande-14-12.md` ho scritto "non esiste un prodotto che tenga gli oggetti freddi fuori dal GC per
  risparmiare RAM": resta vero. Aggiungo Terracotta BigMemory tra i precedenti (fatto nuovo: K04, K05).
- L'handoff Java dice che a Mirko "un campo vuoto insospettisce": è lo stesso istinto di oggi. I dati dicono che il campo
  non è vuoto (si paga per aggirare il GC), è vuoto solo il motivo RAM, e da pochi mesi.
- Cambio rispetto al memo delle 12 domande: il cliente si restringe a chi può cambiare la JVM (fatto nuovo: K06, K07,
  K11 e il calcolo `J_spark_gestito.*`).

## Fonti lette

Per intero: K01 Wikipedia Azul; K02 profilo Azul (AI & Software Report); K03 Azul, chiusura Thoma Bravo; K04 The Register
su Software AG e Terracotta; K05 InfoQ su BigMemory; K06 AWS EMR, JVM; K07 EMR Serverless, Java 17; K10 CV del primo
autore di TeraHeap (PDF). In parte: K11 note di rilascio Databricks Runtime 18.0 (sezione JDK). Bloccate: forum
Databricks (pagina vuota), LinkedIn. Dai giri precedenti: J01, J08, J13, J22; Q5-spark-spesa.md; W1-shock-ram.md.
