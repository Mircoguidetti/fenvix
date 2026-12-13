# Tema B: scarsità di GPU e costo dell'inferenza (2026-2027)

Ricerca del 13/12/2026. Metodo: `istruzioni-ricercatori.md` (pagina intera scaricata con `prendi.py`, letta tutta).

## Pagine lette per intero (30)

B002-techradar-5pct, B003-hackernoon-waste, B005-tensormesh-siliconangle, B006-lmcache-paper, B007-castai-press,
B008-castai-gpu-blog, B010-runai-tomshw, B011-scaleops-tc, B012-scaleops-sacra, B014-baseten-sacra,
B015-fireworks-seriesd, B016-fireworks-sacra, B017-automatit-aws, B018-vb-survey-crypto, B019-vb-survey-magica,
B021-litellm-raise, B022-sapiom-semafor, B023-dell-idle, B024-prosperops-pricing-nops, B025-sfcompute-eweek,
B026-dynamo-1, B027-dynamo-kv, B028-sfcompute-245m, B029-computerworld-token, B030-h100-rent-crypto,
B032-semianalysis-shortage, B034-claude-caching-article, B037-iconiq-softwareseni, B038-prosperops-llms,
B040-nvidia-2000-explainx.

Nota di lettura: per le pagine lunghe la parte finale era solo menu, moduli (elenco di paesi/città) o avvisi legali
(Sacra); li ho scorsi ma non contengono fatti.

## Pagine bloccate (10)

- B001-vb-gpu-idle (VentureBeat, HTTP 429) → stesso fatto letto in B018 e B019.
- B004-tensormesh-bw (BusinessWire, 403) → stesso fatto letto in B005.
- B009-vb-fomo-gpu (VentureBeat, 429) → nessun sostituto cercato (stesso tema di B018/B019).
- B013-baseten-3b (americanbazaar, 403) → round da 3 mld non letto; Sacra (B014) riporta 30 mld di valutazione.
- B020-nvidia-2000-tweaktown, B036-nvidia-2000-notebookcheck, B039-nvidia-2000-lds (403) → fatto letto in B040.
- B031-saastr-23pct e B033-iconiq-saastr (403) → dato ICONIQ letto in B037 (fonte secondaria che cita il rapporto).
- B035-akamai-state-inference (PDF, 403).

## Il quadro (fatti letti)

- **Peso dell'inferenza sui conti:** secondo il rapporto ICONIQ di gennaio 2026 (citato da B037, il rapporto
  originale non l'ho potuto aprire) l'inferenza vale in media il **23% dei ricavi** delle aziende AI B2B in fase di
  crescita; margine lordo medio 52% [B037].
- **Nvidia vuole far pagare il software per GPU:** Huang a GTC Berlino (22/10/2026) ha detto "circa 2.000 $ per GPU
  all'anno" come esempio; nessun listino pubblicato; AI Enterprise è a 4.500 $/GPU/anno di listino; Crusoe ha alzato
  l'H100 on-demand a 4,50 $/h dal 1/12/2026 [B040].

- **Utilizzo medio delle GPU è basso, e lo dicono in tanti (con metodi diversi):**
  - Cast AI (venditore di ottimizzazione): GPU al **5%** di utilizzo medio su "decine di migliaia" di cluster
    Kubernetes non ottimizzati; il caso migliore 49% su H200; meno del 2% delle GPU gira su Spot [B007, B008, B002].
    Numero del venditore, dati non pubblici.
  - Sondaggio VentureBeat (VB Pulse, lug-set 2026): 172 su 218 (79%) aziende con AI in produzione dicono che le loro
    GPU lavorano il 50% del tempo o meno; 31% ≤25%; solo il 10% ha un ROI rivisto dalla finanza [B018, B019].
    B019 avverte: conta rispondenti autoselezionati, non GPU né dollari.
  - Del 90% di chi ha GPU poco usate e vuole cambiare piattaforma, la scelta va verso cloud o fornitori di modelli
    (API), solo l'8% verso cluster propri [B019]. **Cioè: la spesa si sposta verso le bollette a token.**
  - ClearML (sondaggio grandi aziende): 44% assegna le GPU a mano o non ha strategia; 53% dice che il problema n.1 è
    il controllo dei costi [B003].
  - Dell: cluster di H100 al "30-qualcosa %" durante i job, perché aspettano i dati [B023] (blog di un venditore di storage).
- **Scarsità e prezzi in salita:** H100 a 1 anno da 1,70 $/h (ott. 2025) a 2,35 $/h (mar. 2026), +~40%; capacità
  on-demand esaurita; chi ha cluster li subaffitta [B032, B030]. AWS ha alzato del 15% le H200 Capacity Block a
  gennaio 2026 [B002, B007].
- **Chi vende inferenza cresce molto:** Fireworks >1 mld $ di ricavi annui (lug. 2026), margine lordo ~50% stimato,
  obiettivo 60% "facendo passare più richieste sullo stesso hardware" [B015, B016]. Baseten 600 M$ annui stimati
  (mar. 2026), valutazione 30 mld (Sacra) [B014]. Per loro l'utilizzo delle GPU è il margine.

---

## Scheda 1: ridurre la bolletta a token delle aziende che usano modelli via API

**Cosa vendiamo e a chi:** un servizio software che riduce la bolletta mensile verso OpenAI/Anthropic/Google di
startup e aziende medie con bollette da decine di migliaia a milioni di $ al mese, pagato con una percentuale del
risparmio misurato sulla fattura.

**(1) Chi lo vende già e quanto bene**
- Sapiom (San Francisco): ha ridotto la spesa token di Polsia da **1,2 M$ a circa 100 k$ al mese** con una serie di
  valutazioni (eval) e passaggio a modelli più economici; "qualche migliaio di clienti"; seed 15 M$ (Accel), Serie A
  da 35 M$ in corso; serve modelli aperti dai propri server e fa pagare il calcolo, non una percentuale [B022].
  Numeri del fondatore, non verificabili.
- OpenRouter: 25 bilioni di token a settimana, Auto Router; "80 concorrenti attivi nel routing" secondo un tracker
  citato da Semafor [B022].
- LiteLLM: gateway open source usato da "oltre il 50% delle Fortune 500" (loro dichiarazione), Serie A 24,7 M$ a
  dicembre 2026; vuole passare "da tracciare la spesa a ridurla attivamente" (routing automatico, eval) [B021].
- Amazon e Microsoft hanno già il routing nei loro servizi (Bedrock, Azure) [B022].

**(2) I clienti se lo fanno in casa?** Sì, in parte: DevRev costruisce uno strato di memoria per spendere meno
token, NetBrain manda al modello solo le informazioni chiave, ManpowerGroup ha migliorato i prompt [B029]. AWS dice
che il lavoro tocca agli "ingegneri distaccati" (FDE) [B029]. Semafor: "le grandi aziende possono farlo da sole o
pagare consulenti costosi; startup e PMI no" [B022].

**(3) Chi paga e quanto:** firma il CTO/fondatore. La leva è grande e già prevista dal listino: la lettura dalla
cache dei prompt costa il **10%** del prezzo normale dei token in ingresso (scrittura +25%); Anthropic indica fino
a -90% di costo per prompt lunghi ripetuti [B034]. Una bolletta da 1,2 M$/mese esiste [B022]; un'azienda ha avuto
una bolletta inattesa da 500 M$ [B029] (solo citata nell'articolo). Ordine di grandezza: l'inferenza è ~23% dei
ricavi delle aziende AI B2B (ICONIQ via B037), quindi un'azienda con 5 M$ di ricavi AI spende ~1,15 M$/anno
(esempio di B037). Quante aziende stanno sopra una certa bolletta: nessuna fonte pubblica trovata.

**(4) Difendibile contro "lo rifaccio con Claude e open source"?** Debole sul codice: LiteLLM è gratis, le tecniche
(cache, modello più piccolo, prompt più corti) sono note. Cosa non si copia facilmente: (a) il **banco di prova**
che rigioca il traffico vero del cliente e dimostra che la qualità non scende prima di cambiare qualcosa; (b) il
rischio preso da noi (si paga solo se la fattura scende); (c) il tempo dell'ingegnere che il cliente non ha.

**Il modo diverso (stile Olix):** i concorrenti vendono un router o un gateway (abbonamento, o margine sul calcolo
come Sapiom). Noi vendiamo **solo il risparmio**: misuriamo la fattura di 1 mese, applichiamo modifiche verificate
con eval sul loro traffico (struttura dei prompt per la cache, modello più piccolo dove la qualità regge, contesto
tagliato), e prendiamo una percentuale della differenza sulla fattura, come ProsperOps fa da anni con gli sconti
cloud ("Savings Share", esempio 25% del risparmio; minimo consigliato ~10 k$/mese secondo nOps [B024],
~100 k$/mese secondo ProsperOps stessa [B038]; >4,2 mld $ di risparmi generati, dato loro [B038]). Il risparmio è
misurabile sulla fattura del fornitore: si adatta al nostro modello di vendita meglio di tutti gli altri candidati.

**Esito: candidato forte** (domanda provata da Sapiom/LiteLLM/OpenRouter con soldi veri; modello "% del risparmio"
già accettato dal mercato con ProsperOps; costruibile solo software). Punto debole da verificare: quanto resta
difendibile quando i fornitori di modelli e i gateway fanno lo stesso gratis.

---

## Scheda 2: cache KV su CPU/SSD per chi fa girare modelli aperti sulle proprie GPU

**Cosa vendiamo e a chi:** software che sposta la cache KV di vLLM/SGLang su RAM e disco per servire più richieste
con le stesse GPU, ad aziende che ospitano modelli aperti su GPU proprie o affittate.

**(1) Chi lo vende già:** Tensormesh (dagli autori di LMCache): 24,5 M$ raccolti, soci Nvidia, AMD, CoreWeave;
vende "Tensormesh Inference" (API serverless, GPU dedicate o riservate) con cruscotto che traduce i colpi in cache
in dollari; "alcuni clienti oltre il 70% di colpi in cache" [B005]. LMCache open source: fino a 15x di throughput
con vLLM; Company G 50% di colpi in cache in produzione, Company F dall'85% al 45% se si taglia il contesto [B006].
NVIDIA Dynamo 1.0 con KVBM installabile via pip, gratis, in produzione da Baseten, CoreWeave, Together, ByteDance…
[B026, B027]. Venditori di storage (VAST, WEKA, Dell, NetApp, DDN, HPE, IBM) usano la cache KV per vendere
storage: Dell dichiara 0,82 s di tempo al primo token contro 11,8 s di vLLM senza scaricamento [B023, B026].

**(2) I clienti se lo fanno in casa?** Sì: LMCache è usato "solo con le immagini Docker ufficiali" da molti, e i
partner industriali hanno scritto loro stessi 8 backend [B006]. Fornitori come Fireworks e Together hanno la loro
cache interna [B006].

**(3) Chi paga e quanto:** chi ospita modelli aperti in proprio. Fireworks/Baseten lo fanno già al loro interno.
Quanto spende il resto del mercato per questo: nessuna fonte pubblica trovata (cercato nelle pagine di Tensormesh, Dynamo, Dell).

**(4) Difendibile?** No: il cuore è open source e Nvidia lo regala; servono GPU vere per provarlo (costo che non
possiamo sostenere senza autorizzazione).

**Il modo diverso:** un "audit dei colpi in cache" che misura sui log del cliente quanta parte dei prompt si
ripete e quanti $ di GPU si risparmierebbero, poi installa LMCache/KVBM e prende una percentuale. È un servizio di
installazione di software gratuito.

**Esito: candidato debole.** Mercato vero (Tensormesh, Nvidia, storage), ma nessun vantaggio chiaro: il software è
gratis e i concorrenti sono gli autori stessi.

---

## Scheda 3: condividere e dimensionare le GPU nei cluster Kubernetes

**Cosa vendiamo e a chi:** software che alza l'utilizzo delle GPU (spegnimento dei nodi inattivi, MIG,
time-slicing, Spot) per aziende con GPU su Kubernetes in cloud.

**(1) Chi lo vende già:** Cast AI (unicorno da gennaio 2026; clienti BMW, Cisco, FICO, HuggingFace, Swisscom) con
time-slicing gestito, MIG automatico, Spot per GPU, attribuzione del costo per contenitore [B007, B008]. ScaleOps:
130 M$ a 800 M$ di valutazione, modulo GPU da novembre 2025, "50-70% di spesa GPU in meno" dichiarato, prezzi
500-2.000+ $/mese più contratti enterprise; clienti Adobe, Wiz, DocuSign, Salesforce [B011, B012]. Run:ai comprato
da Nvidia (~700 M$ riportati) e reso open source [B010]. Kubecost, Spot, StormForge, Densify, Turbonomic [B012].

**(2) I clienti se lo fanno in casa?** Sì: Automat-it (partner AWS) ha messo 54 modelli su una GPU con il plugin
Nvidia standard, costo per telecamera da 353 $ a 27,81 $ al mese, "manutenzione minima" [B017]. Cast AI pubblica
le configurazioni YAML da copiare [B008].

**(3) Chi paga e quanto:** team di piattaforma; un H100 inattivo costa ~4.954 $/mese su AWS secondo Cast AI [B008]
(loro calcolo). Spesa totale del segmento: nessuna fonte pubblica trovata.

**(4) Difendibile?** Poco: tecniche documentate, plugin gratuiti, concorrenti molto finanziati.

**Il modo diverso:** pagamento solo a percentuale del risparmio (Cast AI è a consumo, ScaleOps ad abbonamento
[B012]). Unica differenza trovata; non basta da sola.

**Esito: candidato debole.** Domanda provata e grande; manca un vantaggio chiaro o un segmento scoperto.
Segmento possibile, non cercato in questa ricerca: GPU fuori da Kubernetes (cluster on-prem, Slurm, università).

---

## Scheda 4: subaffittare le ore inattive di GPU già pagate

**Cosa vendiamo e a chi:** software che trova le ore in cui le GPU a contratto di un'azienda sono ferme e le
rivende (o le presta ad altri team), ad aziende con contratti GPU da 1-3 anni.

**(1) Chi lo vende già:** SF Compute: mercato dove chi ha contratti rivende la capacità inutilizzata, prende ~10%
per transazione, gestisce >100 M$ di hardware, Serie A 40 M$ a 300 M$ di valutazione [B025]; accordo da 245 M$ a
ottobre 2026 [B028]. SemiAnalysis racconta di chi "subaffitta il cluster come un appartamento durante il Gran Premio
di Monaco" [B032].

**(2) In casa?** Non ho trovato prove.

**(3) Chi paga:** startup AI con contratti a 12-36 mesi e domanda variabile [B025]. Prezzi in salita del ~40% [B032]
rendono le ore ferme più rivendibili.

**(4) Difendibile?** Il valore è la liquidità del mercato e i contratti, non il software.

**Il modo diverso:** non trovato. Servono controparti, contratti e rischio di credito, non solo codice.

**Esito: scartato** perché non è "solo software" (serve un mercato con soldi e contratti), non perché c'è SF Compute.
Fonti: B025, B028, B032.

---

## Scheda 5: gestione automatica degli impegni di spesa GPU (stile ProsperOps)

**Cosa vendiamo e a chi:** software che compra e ribilancia prenotazioni GPU (Capacity Blocks, Savings Plans) per
pagare meno, con una percentuale del risparmio.

**(1)** ProsperOps lo fa per il calcolo generico (AWS, Azure, GCP) con "Savings Share"; nOps a ore [B024].
ProsperOps gestisce >7 mld $/anno di spesa cloud, è di Flexera, ideale sopra ~100 k$/mese di calcolo; nella sua
pagina per gli agenti AI non parla di GPU, se non come "liberare budget per le GPU" [B038]. Quindi le GPU non
sembrano il loro bersaglio (dedotto dalla pagina, non confermato da loro).

**(3)** Con la scarsità, i fornitori dettano le condizioni (anticipi più alti, contratti più lunghi) [B032]: il
problema del cliente oggi è **trovare** capacità, non lo sconto.

**Esito: candidato debole**, da ricontrollare solo se i prezzi GPU scendono di nuovo.

---

## Scheda 6: diventare un fornitore di inferenza (tipo Baseten, Fireworks, Together)

**Esito: scartato.** Richiede comprare o affittare GPU con capitale, margine lordo ~50% [B016]; i concorrenti hanno
miliardi [B014, B016]. Non è costruibile come solo software da una persona. Non scartato per i concorrenti: è fuori
dai vincoli (niente hardware).

---

## Cosa non ho potuto verificare (e cosa ho cercato)

- La tariffa Nvidia da 2.000 $/GPU/anno: esiste solo come frase detta a voce; Nvidia non ha pubblicato listino [B040].
- Il 23% di ICONIQ: letto solo in una fonte secondaria (B037); il rapporto originale e SaaStr erano bloccati.
- Il 5% di Cast AI e il 50-70% di ScaleOps: numeri dei venditori, dati non pubblici.
- I numeri di Sapiom (1,2 M$ → 100 k$, "qualche migliaio di clienti"): parola del fondatore.
- Quante aziende hanno bollette token sopra 10-100 k$/mese: cercato (rapporti ICONIQ, SaaStr, gateway), nessun
  dato pubblico trovato.
- Se i fornitori di modelli o i gateway renderanno gratis le ottimizzazioni della Scheda 1 (rischio principale):
  è un evento futuro, si può solo seguire.
- Nessuna misura fatta da me: niente test (servirebbero GPU o chiavi API, cioè spese), nessun calcolo nuovo; i numeri
  sono quelli delle fonti. Revisione gstack e revisore esterno: **non fatti in questa ricerca** (li fa la sessione
  principale secondo CLAUDE.md).

Nota a margine utile all'idea attiva: Nvidia lega il suo software agenti (OpenShell, Sentry su BlueField-4) alle
sandbox degli agenti, con Anthropic che lo integra in Claude Managed Agents [B040].
