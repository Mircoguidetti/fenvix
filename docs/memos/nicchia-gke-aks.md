# La nicchia GKE e AKS per gli agenti: regge? (14/12/2026)

## Cosa ha verificato / cosa NON ha verificato

**Verificato:**
- 32 fonti nuove scaricate intere con `docs/ricerca-idee/strumenti/prendi.py` e salvate in `docs/ricerca-idee/fonti/`
  (ID `T1001`-`T1032`; `T1022` bloccata, HTTP 403). Più le schede già fatte: `temi/G1`, `G2`, `G3`, `J5`, `K4`, `P3`.
- Il calcolo della spesa in RAM è in `docs/ricerca-idee/calcoli/T1_spesa_ram.py`, rifatto in `T1_spesa_ram.awk`
  (stessi numeri nelle due uscite `.out`; limite: il secondo modo
usa gli stessi dati e la stessa formula scritta in un altro ordine, quindi trova errori di scrittura, non di dati).

**NON verificato:**
- Nessun cliente contattato. Le spese dei clienti non sono pubbliche: i numeri della sezione 1 sono un ordine di
  grandezza con ipotesi dichiarate, non dati.
- I numeri di Google, Microsoft e ScaleOps (densità, risparmi, tempi) sono dei venditori.
- Il prodotto di ScaleOps non è stato provato (serve un account).
- Il prezzo della RAM dei nodi GKE Standard: la pagina dei prezzi delle VM Google non ha i prezzi nel testo (T1029) e
  il vecchio listino JSON del calcolatore dà HTTP 404. Per la forchetta uso come tetto il prezzo della memoria di GKE
  Autopilot (T1030) e come base la RAM delle VM Azure (T1032).

**Cosa vendiamo e a chi:** un componente che libera la RAM delle sandbox degli agenti mentre aspettano, guidato dai
segnali dell'agente (la RAM si toglie quando aspetta e si ridà prima che serva), ad aziende che fanno girare quelle
sandbox sul proprio Kubernetes, qui su GKE (Google) e AKS (Microsoft). Ogni numero fuori da questa riga non conta.

## Risposta breve

**Verdetto: No, come è stata definita.** L'idea era: "su GKE e AKS ScaleOps non fa lo swap, quindi lì c'è spazio
libero per noi". Su GKE è falso, e su AKS è falso per le attese lunghe: lo spazio lasciato da ScaleOps è già
occupato da **Google e Microsoft**, che dentro
le loro piattaforme mettono in pausa le sandbox ferme a comando dell'applicazione (cioè con un segnale, come noi), e
Google dà in più lo swap dei nodi, che con gVisor raddoppia o triplica le sandbox per nodo [G1041] (Google stessa
però lo presenta come "a safety net for unpredictable memory spikes, not a replacement for sufficient physical
memory" [T1013 r.698-699]: è una rete di sicurezza, non un prodotto che sceglie chi è fermo, e questo è a nostro
favore). I clienti ci sono,
e grandi, ma sono i partner di Google per queste funzioni (sezione 1 e 3).

**Cosa non è provato** (e quindi non chiudo): se su GKE il nostro metodo batte lo swap già incluso di Google sulle attese
corte del modello, e se su AKS si può fare (lì i pod non hanno swap e le sandbox sono microVM). Lo dice solo una prova
su un cluster vero (spesa: serve il sì di Mirco). Su Azure anche le attese corte sono già reclamate da Microsoft: le sue sandbox gestite (Azure Container Apps, dove
Microsoft spinge gli agenti) dichiarano "sub-second restore times" dalla pausa con memoria [G3036 r.62] e il ritorno in
esecuzione "under a second" [G3037 r.65]; dato del venditore, non misurato. Su AKS vero e proprio, per le attese corte,
non ho trovato un'offerta Microsoft: lì il No viene dal fatto che non sappiamo se si può fare e che non ho trovato
clienti nominati.

Questo **non chiude l'idea degli agenti**: chiude solo "scegliere il cloud come nicchia". Quello che resta in piedi è
una nicchia per **tipo di attesa** (le attese corte del modello dentro il turno; "5-30 secondi" è una nostra
definizione di lavoro, non una misura), dove le pause dei cloud sono troppo lente. Su nessun cloud è ancora misurato: su EKS e server propri la strada tecnica è nota (ScaleOps la usa su EKS), su GKE va battuto lo swap già incluso di Google, su Azure
Microsoft dichiara già pause e riprese sotto il secondo, su AKS non è provato (sezioni 2 e 3). Si decide con la misura dell'altro thread (sezione 4).

## 1. Ci sono clienti paganti su GKE e AKS?

**Su GKE sì, con nomi.** Tutti usano GKE Agent Sandbox, il prodotto di Google:
- **Lovable** (app builder): "runs these AI-generated applications in GKE Agent Sandboxes", oltre 200.000 progetti
  nuovi al giorno [T1011]; ricavi annui oltre 400 M$, contratto pluriennale con Google che, secondo una fonte anonima di TechCrunch, vale un "fivefold increase"
dell'uso di Google Cloud [T1025 r.76].
- **LangChain**: "entire SaaS platform runs on Google Cloud Platform with GKE", scelto "for the built-in sandbox
  runtime capabilities" [T1005].
- **Mistral AI** (prove RL): "spikes of over 30,000 sandboxes on a single cluster" [J5004].
- **SeaVerse** (giochi fatti con l'AI): costi dell'infrastruttura "by up to 60%" in meno con Agent Sandbox [G2036].
- Crescita: uso di Agent Sandbox "more than sevenfold in less than four weeks" dopo il GA di maggio [T1006].

**Su AKS quasi nessun nome.** Microsoft spinge gli agenti verso le sue sandbox gestite (Azure Container Apps e
Container Instances), dove il cliente non vede i server: clienti nominati Cognite, KPMG, Templafy; "More than a
million sandboxes per day run in production across Microsoft" [T1024, G3]. Le sandbox su AKS sono appena uscite in
anteprima (17/11/2026) [T1008, T1020]. Su AKS non ho trovato un'azienda nominata con agenti in produzione.

**Ordine di grandezza della spesa in RAM** [calcolo `T1_spesa_ram`, ipotesi non verificate: 2-4 GiB per sandbox,
Mistral in media tra il 10% e il 100% del picco di un solo cluster (la stessa frase della fonte parla anche di
"hundreds of thousands of secure environments across clusters", senza dire quanti accesi insieme: il tetto può
essere più alto), Lovable 0,25-1 ore di sandbox per progetto; prezzo RAM da 0,0034
$/GiB-ora (RAM delle VM Azure, T1032) a 0,0049 $/GiB-ora (memoria dei pod GKE Autopilot, Iowa, a consumo, T1030
r.186-187)]:

| Cliente | Spesa RAM sandbox all'anno | A noi (liberiamo 30-50%, quota 25%) |
|---|---|---|
| Mistral (RL) | 0,18-5,2 M$ | 13-650 k$ |
| Lovable | 0,12-1,4 M$ | 9-180 k$ |

Quindi: clienti veri, ma la RAM delle sandbox vale per ciascuno da centinaia di migliaia a pochi milioni l'anno, e
per Mistral è piccola accanto alle GPU (3,3-3,7% del costo GPU nei dati Amazon, scheda K4).

## 2. Perché ScaleOps fa lo swap solo su AWS, e cosa permettono GKE e AKS oggi

**ScaleOps, oggi (14/12):** "Swapping idle memory starts on Amazon EKS with Karpenter" e "creates its own
swap-enabled node pool" [T1003, identico alla versione del 13/12]. La gestione dei picchi gira invece "on any
Kubernetes, including EKS, GKE, AKS" [T1003]. Nessun articolo nuovo dopo il 26/11/2026 [T1004]; nessun annuncio di
estensione trovato. Il piè di pagina del sito nomina "AWS Marketplace", "Microsoft Azure" e "Google Cloud" [T1001 r.151-153]; le
sue pagine nei marketplace di Azure e Google non si leggono (scheda G1: G1021 bloccata, G1022 solo JavaScript), quindi
che sia venduto lì è una deduzione.

**Perché solo AWS** (scheda G1, deduzione con fonti): su EKS con Karpenter un gruppo di nodi con swap si crea con
oggetti del cluster; sugli altri serve l'API del cloud e cozza con le regole del cloud. E nella prima pagina dei casi
cliente di ScaleOps 7 su 10 sono su AWS (uno con "AWS and Air-Gapped"), 1 su GCP, 1 multi-cloud, 1 senza cloud
scritto [G1025 r.81-164].

**GKE oggi:** lo swap dei nodi c'è, gestito da Google, ma solo per pod Burstable e con una regola chiave: "To resize
the memory resources of containers, you must set the container resize policy to RestartContainer" [T1013, uguale al
13/12]. Cioè: abbassare la memoria riservata di un pod che usa swap lo **riavvia**.

**AKS oggi:** si può creare un file di swap sui nodi (`swapFileSizeMB`, `failSwapOn: false`), ma tra i parametri del kubelet non c'è il comportamento di swap per i pod [T1014, G1043]: quindi i pod restano senza
swap, perché il comportamento predefinito di Kubernetes è NoSwap [T1012, deduzione]. Le sandbox su AKS sono
microVM Kata (con il modello v2 ogni pod ha 2 GiB fissi; senza modello la VM prende il limite di memoria
del pod, o 2 GiB [T1019 r.127]): la memoria sta dentro la VM. Nel blog di Kubernetes lo swap dell'host porta Kata da 40 a 50 microVM per nodo (+25%,
contro +100/200% con gVisor), ma il limite lì era la CPU: "before CPU saturation" [G1041 r.866-893]. Quanto renda lo
swap con Kata quando la CPU non è il limite non è misurato.

**Quanto ci metterebbe ScaleOps a coprire GKE e AKS.** Nessuna fonte dà tempi (scheda G1, §2f: "quando, non si sa").
La mia stima, senza calcolo, di cui mi prendo la responsabilità [stima, deciso da Claude, da rivedere]: su GKE 3-9 mesi,
perché il pezzo difficile (riconoscere chi è fermo, swap con eBPF) è già fatto su EKS e GKE ha già i nodi con swap
[T1013]; resta l'integrazione con i gruppi di nodi di Google
(scrive di chiedere permessi cloud solo per "Cloud Cost Integration and Cloud Node Integration" [G1020 r.393-394],
non dice per quali cloud; un TPM segue "EKS/GKE" [G1033], e la stessa offerta di lavoro nomina Azure tra i
partner ("Our Alliance partners (AWS, Azure, GCP, Nvidia)" [G1033 r.14]: per Azure l'interesse commerciale c'è); deve
gestire lo swap da sé come su EKS). Su AKS più lungo o mai, perché manca lo swap per i pod e le sandbox sono VM.
La parola "starts on" fa pensare che vogliano allargarsi [T1003, deduzione].

**E per noi?** Su GKE abbassare la memoria riservata di un pod acceso che usa lo swap di Google riavvia il container
[T1013 r.666-669]. Ma c'è una strada senza ridimensionare: dare ai pod un limite basso fin dalla creazione e lasciare
che lo swap assorba il resto. È quello che mostra il blog di Kubernetes su GCP: con lo swap su Local SSD le sandbox
gVisor per nodo passano da 80 a 160 o 240, [G1041 r.866-893]; in un'altra prova della stessa pagina (compilazione del kernel, non una sandbox) il limite di
memoria si dimezza da 600 a 300 MB senza rallentare [G1041 r.883].
Quindi su GKE il blocco non ferma noi, ma la stessa strada il cliente ce l'ha già inclusa in GKE, senza licenza (lo swap sta su Local SSD o sul disco di avvio [T1013]; che si paghi solo il disco è una deduzione): il nostro di più sarebbe solo
scegliere col segnale quali sandbox mandare in swap e riportarle in RAM prima che servano. Se questo valga i soldi
contro lo swap già incluso di Google non è misurato. Su AKS i pod non hanno swap [T1014] e le sandbox sono microVM:
gestire lo swap da noi, fuori dal kubelet, non è provato (serve un cluster, cioè una spesa: scheda J5, punto 5).

## 3. Il motivo vero del No: Google e Microsoft coprono già le attese lunghe, con un segnale

- **Google, GKE:** le sandbox ferme vengono salvate su disco e la memoria torna al cluster ("Pod snapshots"); il
  ripristino parte da "a Kubernetes controller or event gateway", cioè da un segnale; Google dichiara fino a 3,5 volte
  più agenti e -75% di costo per agenti a lungo fermi [T1006]. Gli snapshot dei pod sono in GA da maggio [T1016];
  un prezzo a parte per la funzione non l'ho trovato, si paga lo spazio su Cloud Storage dove stanno gli snapshot
  [T1017 r.658].
- **Microsoft, Azure** (le sandbox di Azure si pagano a consumo, per core-secondo e GiB-secondo mentre girano [G3];
  il prezzo delle estensioni per AKS non l'ho trovato): "Your application decides when execution pauses and when it resumes; the platform does not
  guess based on a quiet process" [T1007]: è la nostra idea del segnale, scritta da Microsoft. Le sandbox di Azure
Container Apps però si possono anche sospendere da sole dopo un tempo di inattività ("Suspend an idle sandbox after a
configurable timeout" [G3036 r.202]): Azure fa tutte e due le cose, le fonti non si contraddicono ma vanno lette
insieme. Mentre la sandbox è
  ferma il calcolo non si paga [T1007]. Su AKS la stessa cosa arriva con le estensioni Agent Sandbox e Pod Snapshot
  (anteprima) [T1008].
- I clienti più grandi di GKE (Lovable, LangChain, Mistral, SeaVerse) sono proprio quelli che Google cita come
  partner di Agent Sandbox [T1011, T1005, J5004, G2036]: comprare un componente esterno per la stessa cosa è
  improbabile [deduzione].

**Dove il cloud forse non arriva (e qui resta il nostro spazio):** su Google il ripristino da snapshot non è
istantaneo. Le fonti
non sono d'accordo: Google dice che il ripristino "takes milliseconds" [T1006 r.31]; InfoQ scrive "Restore is not
instant either, whatever the headline numbers suggest. gVisor's kernel comes back first, usually within a few seconds
... Its memory is still loading in the background" [T1016 r.233]. Tengo il dato di InfoQ perché spiega cosa succede alla memoria; quello di Google è del venditore. Su Azure invece
l'unico dato è di Microsoft e dice il contrario: ripresa sotto il secondo [G3036 r.62, G3037 r.65], e Microsoft scrive
che gli agenti "frequently pause while waiting for a model response" [T1007 r.53], cioè proprio l'attesa corta. Se
fosse vero, su Azure anche le attese corte sarebbero coperte; non è misurato da nessuno.
Va bene per le attese lunghe (l'utente che risponde dopo minuti), non per le attese corte del modello dentro il turno
(l'attesa del modello pesa il 15-26% del tempo acceso nelle nostre tracce, `lab/exp8-tracce/RISULTATI.md` r.22; la
durata "5-30 secondi" è una definizione di lavoro di `docs/mercato/ricerca/piattaforme.md` r.21, non una misura). Lì serve togliere e ridare
la RAM senza fermare la sandbox, con un preavviso: quello che fa il nostro metodo. Questo spazio c'è
anche su AWS contro ScaleOps: **la nicchia è il tipo di attesa, non il cloud**. Dove si può vendere davvero dipende
dalla sezione 2 e non è misurato su nessun cloud: su EKS e server propri la strada tecnica è nota (ma con le microVM,
come le Nitro Sandboxes di AWS, un programma sul nodo non vede la memoria dell'agente: scheda G3); su GKE va battuto lo
swap già incluso di Google; su AKS non è provato.

## 4. Cosa propongo

1. Non scegliere GKE/AKS come nicchia di partenza (deciso da Claude, da rivedere con Mirco): non è chiusa, ma lì il
   concorrente è il cloud stesso e il nostro vantaggio non è misurato.
2. Definire la nicchia come "attese corte del modello dentro il turno", partendo da EKS e server propri, e usare la misura in
   corso nell'altro thread (segnale dall'agente contro Linux da solo e contro un regolatore esterno) come prova che
   decide. Se il segnale non batte il regolatore esterno sulle attese corte, la nicchia non c'è nemmeno lì.
3. Nessuna ricerca nuova su questo tema.

## Fonti nuove (tutte in `docs/ricerca-idee/fonti/`)

T1001 scaleops.com/product/agentic-workload-optimization · T1002 scaleops.com/solutions/agents · T1003 blog ScaleOps
agenti (26/11/2026) · T1004 indice blog ScaleOps · T1005 ZenML, caso LangChain su GKE · T1006 IT Brief, densità GKE
Agent Sandbox · T1007 Microsoft, Azure infrastructure for agentic AI · T1008 Azure update 580916 (Agent Sandbox per
AKS) · T1009 agent-sandbox Kata su AKS · T1010 SiliconANGLE 3/12/2026 · T1011 Google, novità GKE a Next '26 ·
T1012 Kubernetes, swap behavior · T1013 GKE node memory swap · T1014 AKS custom node configuration · T1015 Azure
Catalyst (Ignite) · T1016 InfoQ, GKE Pod snapshots · T1017-T1018 GKE Pod snapshots (concetti, guida) · T1019 AKS Pod
Sandboxing · T1020 Azure update 581120 (Kata v2) · T1021, T1027 Microsoft KARS · T1022 (bloccata) · T1023 GKE
snapshot dall'interno del cluster · T1024 Microsoft, agent-first platforms · T1025 TechCrunch, Lovable e Google ·
T1026 comunicato Lovable-Google · T1028 Kubernetes, Agent Sandbox · T1029 listino VM Google (senza prezzi nel testo) · T1030 listino GKE (prezzo memoria Autopilot)
· T1031 listino Container Apps · T1032 listino Azure dall'API pubblica (4 file JSON).

## GSTACK REVIEW REPORT (plan-ceo-review, HOLD SCOPE)

Skill: gstack `plan-ceo-review` sul memo (HOLD SCOPE, deciso da Claude, da rivedere: perimetro stretto alle 3 domande,
nessuna espansione). **0A Premessa:** Mirco vuole sapere se su GKE e AKS ci sono clienti paganti che ScaleOps non
copre, per decidere dove vendere la copia "con il segnale dell'agente" della funzione di ScaleOps. Costo del non fare:
scegliere una nicchia senza sapere che il concorrente lì è il cloud stesso. **0B Cosa c'era già:** schede G1 (perché
ScaleOps solo su EKS), G2 e G3 (clienti e concorrenti), J5, K4, P3; il memo riusa quelle e aggiunge 32 fonti nuove.
**Controllo delle citazioni (righe di realtà, numeri):** 26 citazioni cercate parola per parola nelle fonti prima del
primo revisore; calcolo `T1_spesa_ram` rifatto in due modi. Sezioni 1-10 della skill: architettura, errori, sicurezza,
dati, codice, test, prestazioni, osservabilità, rilascio non si applicano a un memo di ricerca senza codice (nessun
componente nuovo); sezione 10 (traiettoria): il memo non apre ricerche nuove. Sezione 11 saltata (nessuna interfaccia).

### Revisione esterna

- **Giro 1** (revisore esterno nuovo, 46 controlli): 0 critici, 0 alti, 3 medi, 1 basso; PULITO. MEDI: "8 casi su 10
  su AWS" era 7 su 10 (corretto anche nella scheda G1); "5-30 secondi" non viene dalle tracce, è una definizione di
  lavoro; il memo diceva insieme "il blocco ferma anche noi" e "nicchia su ogni Kubernetes". BASSO: il tetto di
  Mistral era il picco di un solo cluster. Corretti.
- **Giro 2** (revisore nuovo, circa 42 controlli): 0 critici, 1 alto, 1 medio, 2 bassi; NON PULITO. ALTO: il listino
  GKE scaricato (T1030) aveva il prezzo della memoria di Autopilot, che il memo diceva illeggibile; ora è il tetto del
  calcolo (le spese salgono a 0,18-5,2 M$ e 0,12-1,4 M$). MEDIO: Google ("milliseconds") e InfoQ ("a few seconds") in
  disaccordo, ora dichiarato. BASSI: Kata 2 GiB fissi solo con il modello; marketplace di Azure e Google era una
  deduzione. Corretti.
- **Giro 3** (revisore nuovo, circa 48 controlli): 0 critici, 2 alti, 0 medi, 1 basso; NON PULITO. ALTO: "il blocco
  ferma anche noi su GKE" era smentito da G1041 (limiti bassi fin dalla creazione, senza ridimensionare). Ho cercato
  prove contrarie: non ci sono, il revisore ha ragione su GKE; resta però che quella strada è già inclusa in GKE, ed è
  questo il concorrente da battere. ALTO: il "No" chiudeva più di quanto provato; ora dice con precisione a cosa è No
  (lo spazio lasciato da ScaleOps è occupato dal cloud) e cosa non è provato. BASSO: due deduzioni non segnate.
  Corretti.
- **Giro 4** (revisore nuovo, circa 50 controlli): 0 critici, 0 alti, 4 medi, 3 bassi; PULITO. MEDI: mancava
  l'avvertenza di Google che lo swap è "a safety net" (a nostro favore, ora scritta); il +25% di Kata era limitato
  dalla CPU, non dallo swap; "di sicuro su EKS" non era misurato; la stima 3-9 mesi non diceva la sua base. BASSI:
  600→300 MB è una compilazione, non una sandbox; "fivefold" di Lovable da fonte anonima; lo swap GKE può stare anche
  sul disco di avvio. Corretti; vanno al giro 5.
- **Giro 5** (revisore nuovo, circa 58 controlli): 0 critici, 0 alti, 2 medi, 2 bassi; PULITO. MEDI: il "falso" del
  verdetto valeva anche per le attese corte su AKS, dove Microsoft non offre niente (ora limitato); G1033 nomina anche
  Azure tra i partner (aggiunto). BASSI: Azure sospende anche da sola dopo un tempo di inattività (aggiunto); il nome
  scritto in due modi: ora sempre "Mirco", come si firma il fondatore nel progetto e come nel memo
  `ricerca-prodotto-14-12.md`. In più, senza voto: "i pod restano senza swap" ora è segnato come deduzione. Vanno al
  giro 6.
- **Giro 6** (revisore nuovo, circa 46 controlli): 0 critici, 1 alto, 0 medi, 2 bassi; NON PULITO. ALTO: il memo non
  diceva che Microsoft dichiara riprese delle sandbox sotto il secondo [G3036 r.62, G3037 r.65] e che parla proprio
  delle attese del modello [T1007 r.53]: su Azure le "pause troppo lente" non avevano prove. Verificato sulle fonti:
  il revisore ha ragione; corretto (rafforza il No su Azure). BASSI: "paga solo il disco" era una deduzione (segnata);
  il secondo modo del calcolo non è indipendente nei dati (limite scritto).

**Esito:** 6 giri. Rilievi per giro (critici/alti/medi/bassi): 1) 0/0/3/1; 2) 0/1/1/2; 3) 0/2/0/1; 4) 0/0/4/3;
5) 0/0/2/2; 6) 0/1/0/2. Giri puliti: 1, 4 e 5. L'ultimo giro (6) non è pulito; le sue correzioni **non sono state
rilette** da un revisore nuovo: CLAUDE.md dice di fermarsi dopo 5 giri e di dirlo a Mirco, quindi mi fermo qui.
