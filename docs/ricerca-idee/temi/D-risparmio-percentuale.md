# Tema D: mercati dove il software si paga con una percentuale del risparmio (13/12/2026)

Ricercatore del tema D. Regole seguite: `istruzioni-ricercatori.md`. Pagine scaricate con `prendi.py`, lette per intero
con `sed -n` a blocchi. Etichette: [fonte: ID] = letto sulla pagina; "numero del venditore" = detto da chi vende, non
verificabile; [deduzione] = mio ragionamento.

## Pagine lette per intero (34)

D001, D002, D006, D008, D009, D010, D011, D012, D015, D016, D018, D019, D020, D021, D022, D023, D024, D025, D026, D027,
D029, D030, D031, D032, D033, D034, D036, D037, D038, D039, D040, D041, D042, D043.

Nota su D024 (Cast AI prezzi) e D038 (OVHcloud): quasi tutta la pagina è menu e liste di paesi; l'ho letta tutta, il
contenuto utile è poco.

## Pagine bloccate (9)

- D003 itprotoday (ProsperOps 72M): paywall/registrazione. Stesso fatto preso da D008.
- D004 keebo.ai/pricing: HTTP 403. Modello di prezzo di Keebo preso da D036.
- D005 blog Keebo: HTTP 403.
- D007 securityboulevard (alternative a ProsperOps): HTTP 403.
- D013 blog Babylist (agenti sui costi Snowflake): testo vuoto (1 riga).
- D014 ffnews (Archera serie B): HTTP 000, nessuna risposta. Raccolta di Archera non verificata.
- D017 G2 prezzi Keebo: HTTP 403.
- D028 Chime (bolletta AWS ridotta di 7 cifre): HTTP 403.
- D035 datanami (Keebo 15M): HTTP 403. Stesso fatto preso da D036.

---

## Quadro: chi incassa già con il "paghi solo se risparmi"

| Mercato | Chi c'è | Come si fa pagare | Fonte |
|---|---|---|---|
| Impegni cloud (Savings Plans, RI, CUD) | ProsperOps | "piccola percentuale del risparmio realizzato", misurato dalla bolletta del cloud; tassa anche il risparmio dagli impegni che il cliente aveva già ("Inherited Savings"); se il cliente lascia paga fino a 12 mesi di quota futura | D001 |
| | nOps | "percentuale del risparmio"; dice di gestire 5 miliardi $ di spesa cloud (numero del venditore) | D033, D002 |
| | Usage.ai | quota concordata del risparmio realizzato, più "Cashback" se l'impegno resta inutilizzato; tolta la soglia di 200.000 $/mese | D010 |
| | Archera | assicurazione: premio mensile per ogni impegno assicurato, non percentuale | D011 |
| | Zesty | "basato sull'uso e sul risparmio realizzato", "ROI 1:3 minimo" (numero del venditore) | D023 |
| Snowflake/Databricks | Espresso AI | 40% del risparmio al mese, oppure 36% del risparmio annuo stimato pagato in anticipo | D009 |
| | Keebo | "percentuale del risparmio calcolato" | D036 |
| | SELECT | NON a percentuale del risparmio: quota fissa sulla spesa Snowflake (4% in D016, 3% secondo D018: le due fonti non coincidono), minimo 1.499 $/mese | D015, D016, D018 |
| Contratti SaaS | Vertice | negoziatori umani + banca dati prezzi di 32.000 fornitori, "risparmio garantito" | D019 |
| Log/osservabilità | Cribl, Edge Delta, Sawmills, Observo | licenza o abbonamento; nelle pagine lette nessuno si fa pagare a percentuale del risparmio | D012, D025, D027, D031, D006 |
| | Consulenti (es. CBTW) | audit di 6 settimane sulla bolletta Datadog | D026 |

Soldi raccolti o incassati (letti sulle pagine):
- ProsperOps: 72 milioni $ (febbraio 2023), "crescita profittevole a tre cifre" (dichiarazione del CEO) [fonte: D008].
- Usage.ai: 9 milioni $ (settembre 2023), più di 300 clienti, "già profittevole" (dichiarazione) [fonte: D034].
- Keebo: 15 milioni $ (ottobre 2022) [fonte: D036].
- Cribl: più di 300 milioni $ di ARR nel 2025, circa il 50% delle Fortune 100 [fonte: D012].
- Observo AI: comprata da SentinelOne per circa 225 milioni $ (settembre 2025) [fonte: D006].
- Sawmills: 10 milioni $ di seed (febbraio 2025) [fonte: D027].
- Cast AI: "più di 2.100 aziende" (numero del venditore), prezzi non pubblici [fonte: D024].

Cose del 2026 che cambiano il mercato:
- 98% dei team FinOps gestisce spesa AI (era 31% due anni prima); 90% gestisce SaaS; 64% licenze [fonte: D037].
- Bain, 150 CFO di aziende sopra 1 miliardo $: 77% ha avuto costi AI agentica inattesi; solo 17% sa fermare un agente
  al limite di spesa; solo 9% ha la scelta del modello in base a costo e prestazioni [fonte: D022, D021].
- Impegni cloud: AWS, GCP e Azure sono arrivati allo stesso modello (impegno in $/ora); Finout scrive che "quel mercato
  è maturo". Gli impegni AI invece sono 5 prodotti diversi tra loro (Bedrock, Azure PTU, Vertex, Anthropic Priority
  Tier, OpenAI Guaranteed Capacity dal 19/05/2026) [fonte: D040].

---

## Schede delle idee

### D-1. Taglio della bolletta di osservabilità (Datadog e simili) per aziende medie, pagato a percentuale del risparmio

**Cosa vendiamo e a chi:** un agente software che riduce la bolletta Datadog (log, metriche custom, retention) di
aziende medie che spendono circa 100.000-2.000.000 $ l'anno su Datadog; paghiamo noi il rischio: pilot a prezzo fisso,
poi percentuale del calo verificato in bolletta.

**(1) Chi lo vende già e quanto bene**
- Cribl: più di 300 milioni $ di ARR, clienti grandi (circa metà delle Fortune 100), clienti da più di 500.000 $
  l'anno cresciuti di oltre il 50% [fonte: D012]. Si fa pagare come piattaforma, non a percentuale del risparmio
  (nelle pagine lette non c'è un'offerta a percentuale) [fonte: D012].
- Edge Delta: pipeline che filtra i dati prima di Datadog; caso Fama: bolletta Datadog −80% (numero del venditore)
  [fonte: D025].
- Sawmills: 10 milioni $ di seed; dice "fino al 90% dei dati di osservabilità è inutile" e "osservabilità seconda
  spesa dopo il cloud" (dichiarazioni del CEO, non verificate); dal marzo 2026 un agente "Mills" che propone le
  correzioni e le applica dopo l'approvazione [fonte: D027, D031].
- Observo AI: comprata per circa 225 milioni $ da SentinelOne, ora orientata alla sicurezza (SIEM) [fonte: D006].
- Datadog stesso offre livelli più economici (Flex Logs da 0,05 $ per milione di log al mese di archiviazione)
  [fonte: D030].
- Consulenti: CBTW, caso reale: bolletta Datadog salita del 30% in un trimestre a 360.000 $; audit di 6 settimane;
  risparmio subito 12.000 $/mese, fino a 30.000 $/mese individuati; 112.000 $/anno solo dalla retention dei log
  [fonte: D026].

**(2) I clienti se lo fanno in casa?** In parte sì, ma non regge: nel caso CBTW il cliente aveva già provato da solo
(abbassato i livelli di log, tolto cruscotti), "senza regole condivise né responsabili le modifiche sono svanite e i
costi hanno continuato a salire" [fonte: D026]. Sawmills descrive lo stesso problema: chi genera i dati (gli
sviluppatori) non è chi paga (DevOps) [fonte: D031].

**(3) Chi paga e quanto:** firma il responsabile piattaforma/SRE o il CFO/FinOps. Esempio letto: 360.000 $ di
bolletta (D026, non è chiaro se trimestrale o annua: il testo dice "jumped 30% in one quarter to $360,000"); risparmio
112.000-360.000 $/anno [fonte: D026]. [deduzione] Con il 25-30% del risparmio (lo stesso ordine di Espresso AI, 40% in
D009, e dell'esempio nOps su ProsperOps, 25%, in D002) un cliente così vale circa 30.000-100.000 $/anno.
Il numero di aziende medie con bollette Datadog di questa taglia: non l'ho verificato.

**(4) Difendibile contro "lo rifaccio con Claude e open source"?** Un cliente con Claude può scrivere i filtri da
solo. Quello che non si copia facilmente: (a) il lavoro continuo (le modifiche "svaniscono" senza un responsabile,
D026); (b) la misura del risparmio fatta da terzi sulla bolletta; (c) il rischio preso da noi (se non risparmia non
paga). Difesa debole sul lato tecnico, media sul lato "servizio continuo con rischio". [deduzione]

**Il modo diverso:** i grandi (Cribl, Edge Delta, Sawmills) mettono una pipeline nel percorso dei dati: serve
installazione, è un rischio per la produzione e si vende con licenza a grandi aziende. Noi: niente pipeline, solo le
leve che Datadog già offre (filtri di esclusione, retention, metriche custom, livelli economici come Flex Logs D030),
lette e cambiate via API; pagati solo sul calo misurato in bolletta. Segmento: aziende medie che non comprano Cribl.
Funzionerebbe perché il caso CBTW mostra che il risparmio c'è e che oggi lo si compra come consulenza a tempo
[deduzione].

**Esito: candidato forte.** Mercato validato (Cribl 300M ARR, Observo 225M, consulenti che vendono audit). Cercato con "reduce Datadog bill service charges percentage of savings" e
"Grepr log volume reduction pricing": nessuno trovato che lo venda a percentuale del risparmio alle aziende medie.
Rischio da controllare: quanta parte del risparmio Datadog permette di ottenere senza pipeline, e se i contratti
annuali Datadog (impegni minimi) bloccano il calo in bolletta. Fonti: D006, D012, D025, D026, D027, D030, D031.

---

### D-2. Instradamento delle chiamate ai modelli AI (router + cache + batch) pagato a percentuale del risparmio

**Cosa vendiamo e a chi:** un servizio che manda ogni chiamata AI al modello più economico che supera i test di
qualità del cliente, usa cache e batch, e si fa pagare una percentuale del risparmio misurato, ad aziende che spendono
in API AI (OpenAI, Anthropic, Gemini).

**(1) Chi lo vende già e quanto bene:** LiteLLM ha un "Auto Router" gratuito/open source; caso reale in produzione:
450+ utenti, 272.876 richieste, 12.249 $ risparmiati su 23.985 $ (−51,1%), salito al 60,7% dopo 4 mesi di messa a
punto [fonte: D029]. LiteLLM stesso avverte che è "un modello, non un test A/B" [fonte: D029]. Nelle pagine lette non ho
trovato nessuno che lo venda a percentuale del risparmio (non verificato in modo completo).

**(2) I clienti se lo fanno in casa?** Sì, è facile: guide pubbliche spiegano i passi (modello più piccolo, cache,
Batch API a metà prezzo) [fonte: D039], e LiteLLM è open source [fonte: D029].

**(3) Chi paga e quanto:** Bain: solo il 9% delle grandi aziende ha la scelta del modello per costo e prestazioni; 77%
ha avuto costi inattesi; 97% si aspetta più spesa nei prossimi due anni [fonte: D022]. Ma Bain dice anche che i CFO
citano i costi d'uso del modello meno di altri costi (24% contro 36% integrazione) [fonte: D022]. Spesa per azienda:
non l'ho verificata.

**(4) Difendibile?** Debole: il cliente lo rifà con LiteLLM e Claude in pochi giorni [deduzione da D029, D039]. Quello
che resta: la garanzia sulla qualità (test continui) e il rischio preso da noi.

**Il modo diverso:** non vendere il router (è gratis), vendere il risultato garantito: "se la qualità scende sotto la
soglia che fissi tu, torniamo al modello grande e non paghi". Misura del risparmio come fa LiteLLM: ri-prezzare gli
stessi token al modello di partenza [fonte: D029].

**Esito: candidato debole.** Mercato in crescita e risparmio misurabile, ma lo strumento base è gratuito e facile da
rifare. Fonti: D021, D022, D029, D039.

---

### D-3. Gestione degli impegni di capacità AI (Bedrock, Azure PTU, Vertex, OpenAI Guaranteed Capacity)

**Cosa vendiamo e a chi:** software che decide quanta capacità AI riservare, su quale fornitore e per quanto tempo, e
manda il traffico in più al pagamento a consumo; pagato a percentuale del risparmio; per aziende grandi con AI in
produzione.

**(1) Chi lo vende già:** Finout dà visibilità sugli impegni AI [fonte: D040]; nOps dice di coprire "AI" negli impegni
(non dice quali) [fonte: D033]. I gestori di impegni cloud (ProsperOps) nelle pagine lette coprono solo AWS, GCP,
Azure compute [fonte: D001]. Nessuno trovato che ottimizzi gli impegni AI a percentuale del risparmio.

**(2) In casa?** Oggi i dati di utilizzo stanno in posti diversi (CloudWatch, Azure Monitor, metriche Vertex, CSV)
[fonte: D040]. Microsoft documenta da sé come controllare l'utilizzo delle prenotazioni PTU [fonte: D032].

**(3) Chi paga e quanto:** Azure PTU: minimo circa 2.400 $/mese, fino al 70% di sconto se usato a pieno (dati riportati
da Finout) [fonte: D040]. Ma la FinOps Foundation mostra che la capacità riservata può costare di più per token
(OpenAI Scale Tier: +67% per GPT-5, +27% per GPT-4.1 anche se usata al 100%) e si compra spesso per latenza e SLA, non
per risparmio [fonte: D041].

**(4) Difendibile?** Media: le regole cambiano "ogni trimestre per due anni" (D040), quindi serve chi le segue; ma i
clienti sono pochi e grandi [deduzione].

**Il modo diverso:** unico strumento che tratta i 5 tipi di impegno AI insieme e sposta il traffico tra capacità
riservata e consumo (spillover, che oggi solo Azure fa da sé [fonte: D041]).

**Esito: candidato debole.** Spesa nuova e in crescita, nessun concorrente diretto trovato, ma il risparmio non è
sicuro (la capacità riservata non sempre costa meno, D041) e quindi il modello "percentuale del risparmio" è fragile.
Fonti: D032, D040, D041.

---

### D-4. Impegni (Savings Plans) per i cloud europei (OVHcloud e simili)

**Cosa vendiamo e a chi:** acquisto automatico dei Savings Plan di OVHcloud per aziende europee che stanno su cloud
europei, pagato a percentuale del risparmio.

**(1) Chi lo vende già:** i gestori di impegni letti coprono AWS, Azure, GCP (ProsperOps D001, nOps D033, Usage.ai
D010). Nessuno trovato per OVHcloud (non verificato in modo completo).

**(2) In casa?** Facile: il Savings Plan OVH si compra dal pannello scegliendo tipo, quantità e durata [fonte: D038].

**(3) Chi paga e quanto:** sconto OVH 15% a 12 mesi, 30% a 36 mesi, solo su istanze B3, C3, R3 e nodi Kubernetes
gestiti; il piano non si può modificare né cancellare [fonte: D038]. Quanto spendono le aziende su OVH: non l'ho
verificato.

**(4) Difendibile?** No: poche scelte (tipo, quantità, durata), il calcolo è semplice [deduzione da D038].

**Il modo diverso:** essere l'unico per i cloud europei (segmento "sovranità").

**Esito: candidato debole.** Segmento scoperto, ma sconto piccolo su pochi prodotti e decisione troppo semplice per
reggere una percentuale. Fonti: D001, D010, D033, D038.

---

### D-5. Impegni AWS/Azure/GCP (il mercato di ProsperOps, nOps, Usage.ai, Zesty, Archera)

**Cosa vendiamo e a chi:** gestione automatica di Savings Plans/RI/CUD a percentuale del risparmio.

**(1)** ProsperOps (72M $ raccolti, clienti con risparmi a vita da 1,7 a 248 milioni $, numeri del venditore D001,
D008), nOps (5 miliardi $ gestiti, D033), Usage.ai (300+ clienti nel 2023, D034), Zesty (D023), Archera (assicurazione,
D011). Si fanno concorrenza sulle condizioni: nOps "~20% in più" di risparmio (numero del venditore, D002); Usage.ai
toglie la soglia di 200.000 $ e aggiunge un rimborso (D010).
**(2)** ProsperOps stesso dedica una risposta a "perché non costruirlo in casa" [fonte: D001].
**(3)** ProsperOps consiglia almeno circa 10.000 $/mese di spesa cloud (riportato da nOps, D002).
**(4)** Il cliente non lo rifà facilmente (rischio di impegni sbagliati), ma i concorrenti sono già tanti.

**Il modo diverso:** non trovato. Finout: "il mercato degli impegni cloud è maturo" [fonte: D040].

**Esito: scartato** perché non ho trovato un vantaggio chiaro né un segmento scoperto con soldi veri (non perché ci
sono concorrenti). Il segmento più piccolo (sotto 10.000 $/mese) ha risparmi troppo piccoli per una percentuale
[deduzione]. Fonti: D001, D002, D008, D010, D011, D023, D033, D034, D040.

---

### D-6. Costi di Snowflake / Databricks / BigQuery

**Cosa vendiamo e a chi:** regolazione automatica dei warehouse a percentuale del risparmio.

**(1)** Espresso AI: 40% del risparmio, prova con rimborso, copre anche Databricks [fonte: D009]. Keebo: percentuale del
risparmio, 15M $ raccolti, solo Snowflake nel 2024 [fonte: D036]. SELECT: 200+ clienti, 10-20% di risparmio automatico
(numero del venditore), prezzo sulla spesa e non sul risparmio, ora anche Databricks e BigQuery [fonte: D015, D016,
D018]. Chaos Genius comprata da Flexera (gennaio 2026) [fonte: D018].
**(2)** Molti clienti hanno cruscotti fatti in casa (SELECT lo dice da sé) [fonte: D016].
**(3)** Esempio: spesa Snowflake 0,5-1M $/anno → 10% = 50-100k $/anno (calcolo di D018).
**(4)** Snowflake potrebbe farlo da sé o comprare (ISG) [fonte: D036].

**Il modo diverso:** non trovato; SELECT già copre BigQuery e Databricks, Espresso già Databricks.

**Esito: candidato debole.** Mercato validato e pagato a percentuale, ma affollato e con il rischio che il fornitore
lo faccia da sé. Fonti: D009, D015, D016, D018, D036.

---

### D-7. Contratti e licenze SaaS inutilizzate

**Cosa vendiamo e a chi:** riduzione della spesa SaaS (licenze non usate, rinegoziazione) a percentuale del risparmio.

**(1)** Vertice: 75 miliardi $ di spesa gestita, 250.000 contratti negoziati, risparmio tipico 20% (numeri del
venditore), negoziatori umani e banca dati di 32.000 fornitori, ora anche un agente di negoziazione "Ana" [fonte: D019].
**(2)** Le aziende spendono 5-15% della spesa netta in SaaS (dichiarazione del CEO di Vertice, 2022) [fonte: D020].
**(3)** Negoziare porta 15-34% per utente (sondaggio di Vertice, 2022) [fonte: D020].
**(4)** Il vantaggio di Vertice è la banca dati dei prezzi: una persona sola non la ha [deduzione].

**Esito: candidato debole.** Mercato validato, ma il vantaggio sta nei dati di prezzo e nei negoziatori, che non
abbiamo. Fonti: D019, D020, D037.

---

### D-8. Kubernetes e memoria Java (nota)

Non è un'idea nuova di questo tema. Nota: il CLAUDE.md aggiornato il 13/12/2026 indica come idea attiva gli agenti AI
(`fenvixd`), non più Java; questi fatti restano utili solo se l'idea Java viene ripresa.
- ScaleOps ha "Automated Java Resource Management" (dal 26/11/2025): regola heap e richieste di memoria dei pod in base a
  heap, garbage collection e OOM [fonte: D042].
- StormForge (CloudBolt): "Java Heap Optimization", dice che "oltre il 60% dei carichi Kubernetes gira sulla JVM" e
  che i team "sovradimensionano di 2-3 volte" (numeri del venditore) [fonte: D043].
- Zesty ha una voce "Java Resource Management" nel menu e si fa pagare sul risparmio realizzato [fonte: D023].
- Cast AI: più di 2.100 aziende, prezzi non pubblici [fonte: D024].

[deduzione] Dalle pagine lette (D042, D043) questi prodotti regolano la dimensione dell'heap e del pod; nessuna delle
due pagine parla di separare oggetti caldi e freddi dentro l'heap.

**Esito:** nessuna scheda nuova.

---

## Cosa non ho potuto verificare

- Le percentuali esatte di ProsperOps, nOps, Usage.ai, Keebo, Zesty: non sono pubbliche (il 25% di D002 è un esempio
  "illustrativo" di nOps). Pubblica solo Espresso AI: 40% (D009).
- Prezzo di SELECT: 4% della spesa Snowflake (D016, pagina di SELECT) contro 3% (D018, che cita un'altra pagina di
  SELECT). Fonti in contraddizione.
- Quanto incassano ProsperOps, nOps, Usage.ai, Keebo, Espresso: nessun dato di ricavi letto (solo raccolte).
- Raccolta di Archera e Keebo dopo il 2022: pagine bloccate (D014, D035).
- Numero di aziende medie con bollette Datadog da 100k-2M $/anno, e quanto si può tagliare senza pipeline (D-1).
- Se esiste già qualcuno che riduce la bolletta Datadog a percentuale del risparmio: due ricerche fatte (vedi D-1), nessuno
  trovato; non ho controllato i siti di Grepr e Chronosphere.
- Spesa aziendale su API AI e su cloud europei (OVHcloud): nessun dato letto.
- Tutti i numeri dei venditori (risparmi, clienti, spesa gestita) non sono verificabili.
