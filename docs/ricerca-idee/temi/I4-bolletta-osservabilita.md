# I4 – Candidato D-1: tagliare la bolletta Datadog (e simili) via API, pagati a percentuale del calo (13/12/2026 sera)

Ricercatore del giro 4, prefisso I4. Regole seguite: `istruzioni-giro4.md` + `istruzioni-ricercatori.md`.
Etichette: [fonte: ID] = letto sulla pagina; "numero del venditore" = detto da chi vende, non verificabile;
[deduzione] = mio ragionamento. Ricerche WebSearch usate: 22 su 40.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (pagine lette):** concorrenti e acquisizioni (Grepr, Chronosphere, Tero, Cribl, OllyGarden,
  ControlTheory, Sawmills, Edge Delta, Mezmo, Vantage, Redress, consulenti); spesa tipica in Datadog (Vendr);
  numero di clienti Datadog per fascia; condizioni di fatturazione Datadog sull'impegno minimo dei log; strumenti
  gratuiti di Datadog e Grafana; casi reali di taglio senza pipeline.
- **NON verificato:** nomi e permessi esatti delle API Datadog (non ho letto la documentazione delle API, solo le
  pagine di fatturazione e i blog); New Relic, Splunk, Elastic (nessuna pagina letta: il verdetto vale solo per
  Datadog e, in negativo, per Grafana Cloud); se un cliente medio paga davvero a percentuale per un taglio d'uso
  (nessuna offerta trovata, nessun cliente sentito); la condizione d'impegno minimo l'ho letta solo per i log
  indicizzati, non per host, APM e metriche.

## Pagine lette

**Lette per intero (40):** I4001, I4002, I4003, I4004, I4005, I4006, I4007, I4008, I4009, I4011, I4013, I4014,
I4015, I4016, I4017, I4019, I4020, I4023, I4024, I4025, I4026, I4027, I4029, I4030, I4031, I4034, I4035, I4036,
I4037 (è solo l'anteprima di 2 righe dell'articolo, non l'articolo), I4038, I4039, I4041, I4042, I4045, I4046,
I4047, I4048, I4049, I4050, I4051.

**Lette in parte (5), lo dichiaro:** I4021, I4022, I4028 (documentazione Datadog: ho letto tutta la parte di
contenuto, ho saltato le circa 2.900 righe di menu di navigazione in cima); I4010 (comunicato Q3 2026: letto il
testo e i primi prospetti, non tutte le tabelle di cassa); I4052 (trascrizione della call Q4 2025: cercata con
`grep` su "customers", "cost", "optimiz" e letti i paragrafi trovati, non tutta).

**Rilette dal giro precedente (scheda D-1):** D006, D012, D025, D026, D027, D030, D031.

**Bloccate (7):** I4012 (f4.fund, Tero: 403), I4018 (vmblog, Cribl compra Tero: 403; stesso fatto da I4024 e
I4025), I4032 (dev.to, caso −60%: 404; restano 2 righe di anteprima in I4037), I4033 (The New Stack, bolletta da
65 M$: 403; stesso fatto in I4046), I4040 (PyPI datadog-radar: pagina di controllo anti-bot), I4043 (Medium,
"Datadog costava più dei server": 403), I4044 (G2 Sawmills: 403; prezzi di Sawmills non trovati).

**Totale pagine nuove scaricate:** 52 (45 lette, 7 bloccate).

---

## Cosa vendiamo e a chi (una riga)

Un software che, collegato alle API di Datadog di un'azienda che spende 100.000-2.000.000 $ l'anno su Datadog, trova
e applica (con approvazione) i tagli d'uso (filtri di esclusione dei log, retention, indici, Flex Logs, tag delle
metriche custom, filtri di campionamento delle tracce, host inattivi), senza pipeline nel percorso dei dati, pagato
con una quota del risparmio misurato.

---

## 1. Chi lo vende già (avvocato del diavolo per primo)

| Chi | Cosa fa davvero (pagina letta) | Soldi / clienti | Prezzo e modello |
|---|---|---|---|
| **Datadog stesso** | Metrics without Limits: indicizza solo i tag usati, "senza modifiche all'Agent o al codice"; "Configure and Remove Tags" toglie in un colpo le combinazioni non usate (caso: da oltre 900.000 a poco più di 100.000 metriche indicizzate); clienti "spesso fino al 70%" in meno di metriche custom [fonte: I4029, I4030]. Costi Datadog giornalieri per voce, con `pricing_category` committed/on-demand, "senza costi aggiuntivi" [fonte: I4028]. Flex Logs [fonte: D030]. Il TAM e il CSM di Datadog hanno aiutato Zendesk a tagliare [fonte: I4005]. | Flex Logs "vicino a 100 M$ di ARR" [fonte: I4052] | gratis dentro Datadog |
| **Grafana Cloud** | Adaptive Metrics/Logs/Traces/Profiles: trova e toglie la telemetria poco usata; dal 13/08/2026 mostra il risparmio nella fattura [fonte: I4050, I4051] | – | incluso anche nel piano gratuito [fonte: I4050] |
| **Vantage** | Raccomandazione "metriche Datadog non usate" (nessuna query in 30 giorni o nessun cruscotto/monitor); "fino al 40%" della voce metriche in 30 giorni (numero del venditore); il suo agente FinOps apre pull request [fonte: I4026] | – | "nessun costo aggiuntivo", dentro l'abbonamento Vantage [fonte: I4026] |
| **Tero** (creatore di Vector) | Esattamente il nostro modo diverso: "connessione in sola lettura", "niente da installare, nessun cambio alla pipeline", trova lo spreco (40-60%, numero del venditore) e lo toglie con policy reversibili [fonte: I4016, I4017] | 2,6 M$ di seed, gennaio 2026 [fonte: I4019]; **comprata da Cribl il 10/11/2026** [fonte: I4024, I4025] | "quota annua fissa, non a volume", "fatta per ripagarsi con il risparmio provato", prezzo dopo un'analisi in sola lettura [fonte: I4015] |
| **Cribl** | Pipeline; ora con il team Tero guida "osservabilità" [fonte: I4024] | più di 300 M$ di ARR [fonte: D012] | licenza/piattaforma [fonte: D012] |
| **Chronosphere** | Piattaforma + pipeline che "filtra il rumore e riduce i volumi del 30% o più" [fonte: I4003] | comprata da Palo Alto Networks per 3,35 miliardi $, ARR oltre 160 M$ (settembre 2025), chiusa il 29/01/2026 [fonte: I4003, I4004] | bundle PANW atteso [fonte: I4008] |
| **Grepr** | Pipeline tra raccoglitori e Datadog: "riduce il volume dei log del 90%" (numero del venditore); casi FOSSA, Envoy, CustomInk [fonte: I4001] | 9 M$ (gennaio 2025, a16z e boldstart) [fonte: I4048, I4049] | gratis fino a 4 TB/mese di log; poi a consumo o contratto annuo [fonte: I4002] |
| **Sawmills** | Pipeline OTel + agente "Mills" che propone e applica le correzioni [fonte: D027, D031] | 10 M$ seed [fonte: D027] | prezzo non trovato (G2 bloccato) |
| **OllyGarden** (Berlino) | Agente che legge il codice OpenTelemetry e apre pull request; "fino all'85%" in meno di log (non verificato) [fonte: I4020] | 5,6 M$ in tutto; **tra gli investitori c'è Datadog** [fonte: I4020] | non letto |
| **ControlTheory** | Piattaforma di "controllabilità": picchi, cardinalità, filtri [fonte: I4023] | 5 M$ seed (aprile 2025) [fonte: I4023] | non letto |
| **Edge Delta, Mezmo, Observo** | Edge Delta e Mezmo si sono spostati su "AI SRE" [fonte: I4047, I4045]; Observo comprata da SentinelOne [fonte: D006] | – | Edge Delta: crediti, da 20 $/mese [fonte: I4047] |
| **Consulenti** | CBTW: audit di 6 settimane [fonte: D026]; Ksolves: −45% con config in Terraform [fonte: I4038]; Critical Cloud: servizio mensile gestito sul marketplace AWS [fonte: I4036] | – | a progetto o mensile; nessuno a percentuale |
| **Redress** | Negozia i contratti Datadog. **25% del risparmio, "niente risparmio, niente compenso"** [fonte: I4031] | "più di 500 negoziazioni l'anno" (numero del venditore) | 25% del risparmio sul prezzo; **escluso il taglio d'uso: "togliere perimetro non conta come risparmio"** [fonte: I4031] |

**Cosa ne esce [deduzione]:**
- "Solo API, niente pipeline" **non è più un modo diverso**: lo fanno gratis Datadog (metriche) e Grafana (tutto),
  lo fa Vantage dentro il suo abbonamento, e Tero l'ha fatto come prodotto ed è stata comprata da Cribl.
- La **percentuale del risparmio** sulle bollette Datadog **esiste ed è accettata dai clienti**, ma solo per il
  prezzo (Redress). Sull'**uso** non ho trovato nessuno a percentuale: è l'unico pezzo libero.

## 2. I clienti se lo fanno in casa?

Sì, spesso, e con buoni risultati:
- Zendesk, da sola con il TAM Datadog, in un anno ha "appiattito" i costi; un servizio è sceso di volume di 4 volte
  [fonte: I4005].
- Appunite: metriche custom dimezzate "in pochi minuti dal browser", circa 12.000 $/anno; bolletta −40% in tutto
  [fonte: I4039].
- Un FinOps engineer: metriche indicizzate da 900.000 a 100.000 con un pulsante di Datadog [fonte: I4030].
- Script pubblici per trovare le metriche non usate via API (gist su GitHub) [fonte: I4041].
- Contro: il caso CBTW dice che i tentativi interni "svaniscono" senza un responsabile [fonte: D026]; Zendesk dice
  che filtri e quote "alla nostra scala non bastavano" [fonte: I4005]; il fondatore di Tero descrive il responsabile
  dell'osservabilità come "la polizia dei costi" a tempo pieno [fonte: I4013]. Il bisogno di un "responsabile
  continuo" è reale, ma Datadog risponde dicendo che il fai-da-te è "una piccola minoranza" e succede soprattutto
  "per ragioni culturali" [fonte: I4052].

## 3. Chi paga, quanto spende, quanto vale

**Spesa (fonti):**
- Mediana pagata a Datadog: **154.090 $/anno** su 1.156 acquisti (fascia 21.775-722.517 $) [fonte: I4009].
- Clienti Datadog con ARR ≥ 100.000 $: **circa 4.860** al 30/09/2026 [fonte: I4010]; questi fanno circa il 90%
  dell'ARR [fonte: I4052]; 32.700 clienti in tutto a fine 2025 [fonte: I4052]; 603 con ARR ≥ 1 M$ a fine 2025
  (dato riportato da Redress, non letto da Datadog) [fonte: I4031].
- Le aziende medie spendono "comunemente 50.000-150.000 $ l'anno" (stima di terzi citata da TekStream) [fonte: I4046].
- Firma: responsabile piattaforma/SRE o VP Engineering; la finanza spinge [fonte: I4005, I4038, I4046].

**Quanto si taglia senza pipeline (casi reali):** Ksolves −45% (filtri, tag, campionamento APM; una parte dei tag
tolta nell'Agent) [fonte: I4038]; Appunite −40% [fonte: I4039]; caso Hashnode 38k → 15k $/mese, −61% (solo
anteprima letta) [fonte: I4037]; CBTW 12.000 $/mese, cioè −10% o −40% a seconda che i 360.000 $ fossero trimestrali
o annui [fonte: D026]. Limite: i filtri di esclusione **non** tolgono il costo d'ingestione ("pagavamo comunque
l'ingestione" [fonte: I4005]), ma l'ingestione dei log è circa 1/17 del costo d'indicizzazione [fonte: I4006].

**Calcolo** (programma `calcoli/I4_bolletta.py`, risultato in `calcoli/I4_bolletta.out`; rifatto in modo
indipendente con `calcoli/I4_bolletta.awk` → `I4_bolletta_awk.out`, stessi numeri):
- Metodo 1, casi reali: taglio da 10% a 61%, mediana 40%.
- Metodo 2, per voce della bolletta (composizione in parte IPOTESI, scritta nel programma): taglio 28,4%.
- Con la quota di Redress (25% del risparmio):
  - cliente mediano (154.090 $): risparmio 43.744 $/anno → **noi circa 10.900 $/anno**;
  - cliente da 500.000 $: circa 35.500 $/anno; cliente da 722.517 $: circa 51.300 $/anno.
- Tetto teorico, solo Datadog, se tutti i 4.860 clienti ≥ 100k comprassero: circa 53 M$/anno di quote [deduzione].
  Il mercato ha soldi (Cribl oltre 300 M$ ARR, Chronosphere 3,35 miliardi $) ma la **quota per cliente è piccola**.

**Impegno minimo (domanda specifica):** per i log indicizzati Datadog scrive: "se sei sotto l'impegno, la bolletta
resta uguale; se lo superi, il consumo extra si paga con un premio del 50%" [fonte: I4022]. Quindi:
- cliente **sopra** l'impegno (in sforamento): ogni taglio si vede subito in bolletta, e vale 1,5 volte;
- cliente **sotto** l'impegno: il taglio **non si vede in bolletta fino al rinnovo**; nel primo anno, in media,
  metà del risparmio (calcolo: circa 5.500 $ per il cliente mediano) [deduzione, ipotesi di rinnovo uniforme];
- i contratti sono di solito annuali, spesso pluriennali per i più grandi [fonte: I4009]; esiste anche un piano
  ibrido con minimo mensile [fonte: I4031]. Redress e OpenObserve dicono tutti e due: tagliare l'uso **prima** di
  fissare l'impegno al rinnovo, se no si "blocca lo spreco per un anno" [fonte: I4031, I4006].

## 4. Difendibile contro "lo rifaccio con Claude e open source"?

Debole sul lato tecnico [deduzione da fonti]:
- le leve sono pulsanti e API di Datadog (I4029, I4030), con script pubblici (I4041) e guide passo passo (I4006,
  I4042); Datadog ha un server MCP usato da "migliaia di clienti" [fonte: I4052], quindi un ingegnere con Claude ci
  arriva;
- quello che resta e non si copia con un fine settimana: (a) il rischio preso da noi (paghi solo sul risparmio);
  (b) un registro del risparmio per singola modifica, riconciliato con i costi giornalieri di Datadog (I4028), che
  il CFO accetta come terzo; (c) la sorveglianza continua che impedisce alle modifiche di "svanire" (D026);
  (d) il controllo di sicurezza prima di ogni taglio (il pattern è usato in un monitor, un cruscotto, una query
  degli ultimi 90 giorni?). Nessuno di questi è un fossato forte: (b)-(d) li ha già Tero dentro Cribl.

## 5. Domande da investitore

- **Perché un'azienda compra noi e non il concorrente?** Onestamente, oggi la risposta è debole. Contro Datadog e
  Grafana: costano zero, ma il lavoro di decidere cosa tagliare resta al cliente (D026, I4013). Contro Vantage: chi
  non ha Vantage deve comprare una piattaforma FinOps intera. Contro Tero/Cribl: vendono a quota fissa annua e ora
  dentro Cribl, verso grandi aziende (D012: metà delle Fortune 100). Contro i consulenti: loro chiedono soldi prima.
  Contro Redress: loro tagliano solo il prezzo e **escludono** il taglio d'uso.
- **Cosa facciamo in più (il metodo diverso "stile Olix"):** non vendere il taglio, vendere il **rinnovo**:
  partire 5-6 mesi prima della scadenza del contratto Datadog (la finestra che Redress stessa indica per "pulire i
  log" [fonte: I4031]), tagliare l'uso con le leve via API, e farsi pagare il 25% del risparmio misurato voce per
  voce (unità tolte × prezzo del contratto, lette dai costi giornalieri e dall'uso stimato di Datadog [fonte:
  I4028, I4005]), per 12 mesi. Il calo si vede davvero perché il nuovo impegno si firma più basso. È vicino al
  modello di ProsperOps nel cloud (percentuale del risparmio realizzato; chi lascia paga fino a 12 mesi di quota
  futura [fonte: D001, come riportato nella scheda D]) applicato al pezzo che Redress lascia fuori.
- **Perché i concorrenti non vendono a percentuale? (con prove)** Non per mancanza di soldi: Redress prende il 25%
  proprio sulle bollette Datadog [fonte: I4031] e il mercato vale centinaia di milioni (D012, I4004). Le ragioni
  lette: (1) il risparmio da uso è "una tantum" e poi decresce, mentre le aziende finanziate vogliono ARR ricorrente:
  Tero scrive "abbonamento annuo prevedibile, non un altro contatore" [fonte: I4015] [deduzione sul perché];
  (2) misurare il risparmio quando la bolletta cresce con l'uso è conteso (i ricavi di Datadog crescono del 35%
  l'anno [fonte: I4010], spinti anche dalla crescita d'uso dei clienti esistenti [fonte: I4052]): Redress risolve usando come base "l'offerta scritta del fornitore" ed esclude apposta i cambi
  di perimetro [fonte: I4031]; (3) sotto l'impegno il calo non arriva in bolletta fino al rinnovo [fonte: I4022].
  (2) e (3) sono superabili con il metodo "per voce" e con il lavoro sul rinnovo; (1) è un limite vero del modello.
- **Perché saremmo più forti?** Non lo saremmo sul software. Lo saremmo solo se l'offerta "zero rischio, pagato sul
  rinnovo" convince le aziende sotto la soglia di Cribl/Chronosphere. Non verificato: nessun cliente sentito.

## 6. Cosa va testato (il prodotto non è finito con la ricerca)

1. **Gratis, su questa macchina:** leggere la documentazione delle API Datadog (indici dei log e filtri di
   esclusione, configurazione dei tag delle metriche, filtri di retention delle tracce, uso stimato, costi
   giornalieri) e confermare che ogni leva della tabella si legge e si cambia via API. Oggi non verificato.
2. **Gratis (prova di 14 giorni di Datadog, serve il sì di Mirko perché è creare un account):** un carico finto
   con log rumorosi e metriche ad alta cardinalità; misurare quanto toglie il nostro programma **oltre** ai pulsanti
   gratuiti di Datadog (Metrics without Limits, Configure and Remove Tags). Se non aggiunge niente, l'idea cade.
3. **Misura del risparmio:** il registro per voce (unità tolte × prezzo) deve tornare con i costi giornalieri di
   Datadog (I4028) entro una soglia da fissare (es. ±10%).
4. **Sicurezza del taglio:** in un incidente simulato, i log esclusi devono essere recuperabili (archivio +
   reidratazione) e nessun monitor deve perdere i dati.
5. **Mercato (serve il sì di Mirko, è scrivere a terzi):** 5-10 aziende a 3-6 mesi dal rinnovo Datadog: pagherebbero
   il 25% sul taglio d'uso? Questo è il dato che manca di più.

## 7. Verdetto: **regge con condizioni** (candidato debole)

Non "cade": i soldi ci sono e la percentuale sulle bollette Datadog è già accettata (Redress, I4031); il taglio
senza pipeline porta 28-45% nei casi letti (I4038, I4039, calcolo). Ma **la forma di D-1 così com'era non regge**:
"solo API, niente pipeline" è già gratis da Datadog e Grafana, incluso in Vantage, ed è stato il prodotto di Tero,
ora di Cribl.

Condizioni perché regga:
1. Solo Datadog (Grafana Cloud no: ha Adaptive Telemetry gratis [fonte: I4050]; New Relic, Splunk, Elastic non
   verificati).
2. Vendere sul **rinnovo**: clienti a 3-6 mesi dalla scadenza o già in sforamento; se no il calo non arriva in
   bolletta (I4022).
3. Misura per voce concordata nel contratto (unità × prezzo di contratto, 12 mesi), non "bolletta prima/dopo".
4. La prova 2 del punto 6 deve mostrare un risparmio **in più** rispetto ai pulsanti gratuiti di Datadog.
5. Accettare che l'incasso per cliente è piccolo (circa 11.000 $/anno il cliente mediano, 35.000 $ uno da 500.000 $):
   servono decine di clienti, e la vendita a responsabili SRE con chiavi in scrittura su Datadog è lenta
   [deduzione, ciclo di vendita non verificato].

## Cosa non ho potuto verificare

- Prezzi di Sawmills (G2 bloccato) e di ControlTheory, OllyGarden (non letti).
- New Relic, Splunk, Elastic: nessuna fonte letta in questo giro.
- Se il premio del 50% sopra l'impegno vale anche per host, APM e metriche (letto solo per i log).
- Il caso "−60%" (I4037): letta solo l'anteprima; la pagina completa (I4032) è sparita (404).
- Il numero 603 clienti ≥ 1 M$ viene da Redress, non da un documento Datadog.
- La mediana Vendr riguarda tutti gli acquisti Datadog trattati da Vendr, non solo i clienti ≥ 100k.
- Quante aziende sono a 3-6 mesi dal rinnovo in un dato momento: nessun dato.
- Se qualcuno vende già il taglio d'uso Datadog a percentuale: 2 ricerche mirate (giro D) + 2 in questo giro
  ("no savings no fee", "outcome-based pricing"): trovato solo Redress, che lo esclude.
