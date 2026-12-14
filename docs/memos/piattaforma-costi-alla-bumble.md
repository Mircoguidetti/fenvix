# La piattaforma costi Kubernetes "alla Bumble": regge? (14/12/2026)

## Cosa ha verificato / cosa NON ha verificato

**Verificato:**
- 3 ricercatori (istanze di Claude) con le regole di `docs/ricerca-idee/istruzioni-ricercatori.md`: 107 pagine nuove
  lette per intero, tutte scaricate intere in `docs/ricerca-idee/fonti/` (ID `V1001`-`V1040`, `V2001`-`V2051`,
  `V3001`-`V3044`; 23 bloccate o vuote, elencate nelle schede). Dopo la revisione esterna ho aggiunto 6 pagine
  (`V4001`-`V4006`: Datadog Kubernetes Autoscaling, IBM Turbonomic, comunicato JVM di StormForge, guida al Karpenter
  per OVH, Synergy sul mercato cloud 2024), lette solo nelle righe di testo, senza i menu.
  Schede: `docs/ricerca-idee/temi/V1-gratis-nei-cloud.md`, `V2-concorrenti-pagamento.md`, `V3-mercato-costi-k8s.md`.
  Riusate le fonti dei giri G1, G3, D.
- Le frasi su cui poggia il verdetto le ho ricontrollate nelle fonti (righe citate sotto); il revisore esterno le ha
  ricontrollate di nuovo.
- Il calcolo del mercato è in `docs/ricerca-idee/calcoli/V3_mercato.py` (dal basso, contando le aziende) e in
  `V3_mercato.awk` (dall'alto, dalla spesa cloud). Rieseguiti: danno esattamente i file `.out` salvati. Limite: i due modi
  hanno in comune il risparmio (20-50%), la quota pagata al venditore (15-30%), la quota di spesa su Kubernetes (27,6%,
  CNCF [V3038], nello scenario alto) e per l'Europa i dati Synergy e Sacra [V3033, V3015]. Quindi non sono indipendenti:
  il secondo trova errori di conto, e che i massimi quasi coincidano (28,9 G$ stampato dal modo 1, 29,3 G$ dal modo 2) non è una
  conferma.

**NON verificato:**
- Nessun cliente contattato: se qualcuno pagherebbe noi non lo dice nessuna pagina.
- Ricavi dei concorrenti: nessuno li pubblica. L'unico dato vero è ScaleOps, "tens of millions" di vendite [V3008 r.80].
- Spesa Kubernetes sui cloud europei (OVH, STACKIT, IONOS, Scaleway): nessun dato trovato.
- Se OVH, STACKIT, IONOS e Scaleway vendono istanze spot: non trovato, non escluso.
- Le pagine di Scaleway e Open Telekom Cloud erano bloccate.

**Cosa vendiamo e a chi (una riga):** un software che abbassa la bolletta dei cluster Kubernetes (rightsizing di CPU e
memoria dei pod, nodi, spot, GPU), pagato con una quota del risparmio verificato, ad aziende che pagano i server dei loro
cluster. Ogni numero fuori da questa riga non conta.

## Risposta breve

**Verdetto: No, come è formulata.** Motivo principale: **non abbiamo un motivo per farsi scegliere, e non abbiamo i
mezzi che hanno usato gli altri per entrare.** Le tre ipotesi (solo agenti, europea, a quota del risparmio) sono già
coperte, una per una, da qualcuno.

Il mercato invece **c'è, è validato ed è grande** (su questo Mirko ha ragione): Cast AI vale oltre 1 G$ con 2.100 clienti
[V3006, V3016 r.82], ScaleOps oltre 800 M$ ed è passata in un anno "from a few million dollars in sales to tens of
millions" [V3008 r.80]. Anche l'Europa da sola, in quasi tutti gli scenari, vale più di quanto incassano oggi tutti i
venditori del mondo (sezione 3). Il problema non è la domanda.

Il confronto giusto è ScaleOps, che è entrata tardi (fondata nel 2022, quando Cast AI, Kubecost e Spot c'erano già) e ha
vinto lo stesso [V3007 r.77, r.86-93]. Lo ha fatto con un motivo preciso, "built specifically for production", perché le
automazioni degli altri "often operate without full context, which can lead to performance issues and even downtime,
limiting trust" [V3007 r.93-94], e con i mezzi per farlo credere: un fondatore che veniva da Run:ai, 15 M$ di Series A
e 58 M$ di Series B (novembre 2024) prima della Series C [V3007 r.77, r.97-98; V3008 r.84-86, titoli di articoli collegati]. Bumble aveva un motivo (le donne scrivono per
prime). Noi oggi non abbiamo né il motivo né quei mezzi, e il nostro modello (solo software scritto da Claude, niente
esperti pagati) rende difficile proprio la cosa che qui decide: la fiducia per toccare in automatico i cluster in
produzione.

## 1. Chi vende già ogni pezzo

| Pezzo | Gratis o incluso nei cloud | A pagamento |
|---|---|---|
| Nodi e consolidamento | AWS Karpenter (gratis) ed EKS Auto Mode (Karpenter gestito, +12% sul prezzo EC2 [V1006]); Azure NAP (Karpenter gestito); GKE autoscaler con custom compute class [V1003, V1021, V1026, V1027] | Cast AI, ScaleOps, Spot (Flexera), Kubex, Turbonomic (IBM) [V4003 r.137] |
| Spot | Karpenter usa e consolida i nodi spot [V1027 r.287-288]; GKE Spot VM e Spot Pods [V1026]; NAP di Azure con spot: pagina trovata ma non letta | Cast AI (anche previsione delle interruzioni), Spot, Zesty |
| Rightsizing CPU/RAM dei pod | Ridimensionamento senza riavvio stabile in Kubernetes 1.35 [V1001]; VPA "InPlaceOrRecreate" stabile da VPA 1.6 [V1011]; AKS Automatic con VPA acceso [V1024]; EKS Auto Mode lo applica senza costi in più, ma ancora in anteprima "subject to change" [V1012 r.21], e Auto Mode costa circa il 12% in più sul prezzo EC2 [V1006, calcolo nella scheda V1] | ScaleOps, Cast AI, PerfectScale (DoiT), StormForge (CloudBolt), Kubex, Sedai, Akamas, Datadog Kubernetes Autoscaling [V4001 r.405-427], IBM Turbonomic [V4003 r.20] |
| GPU | Condivisione (MIG, time-sharing, MPS) gratis su GKE [V1022]; KAI e HAMi open source [V1030, V1031] | Cast AI, ScaleOps |
| Agenti AI (memoria degli agenti fermi) | GKE Pod snapshots, Azure sandbox in pausa, AgentCore (memo `nicchia-gke-aks.md`) | ScaleOps, solo EKS con Karpenter [G1001] |

Cosa resta scoperto dal gratis: la cifra del risparmio verificato (EKS: "No cost or savings figures" [V1012 r.110-111]),
i freni all'automazione (rollback, cambi graduali) e la JVM [V1001, V1014, V1024]. Ma questo strato lo vendono già Cast
AI, ScaleOps, StormForge (Java) [V2, sezione 3] e Datadog, che lo dà a chi ha già il suo monitoraggio ("Track cost
savings impact over time to prove ROI", "Automate Kubernetes rightsizing with built-in guardrails" [V4001 r.423-424]).

Il gratis va letto come un **rischio**, non come metà del motivo del No: Karpenter e VPA esistono da anni e Cast AI e
ScaleOps crescono lo stesso. Quello che il gratis toglie è la parte bassa del mercato (chi ha 1-3 cluster: Cast AI stessa
scrive che lì "open-source is the correct choice" [V1037 r.133]) e la possibilità di farsi pagare per i pezzi base.

## 2. Domanda 1: un motivo per farsi scegliere

| Ipotesi | Esito | Prova |
|---|---|---|
| Solo per chi fa girare agenti | **Coperta.** ScaleOps ha già la funzione (riconosce agenti, sandbox e MCP, manda in swap gli agenti fermi); i cloud la includono per le attese lunghe | G1001, G3044; memo `nicchia-gke-aks.md` |
| Europea, dati e supporto in UE | **Coperta.** Cast AI tiene i dati UE a Francoforte [V2008 r.364-365], ha ISO 27001 e SOC 2, sviluppa a Vilnius; ScaleOps e Kubecost si installano in casa del cliente, anche su reti isolate [G1024, V2018]. Resta libero solo "azienda non americana": ci sono Akamas (Milano) e Blocks (Berlino), piccole [V2023, V2030]. Preferenza dimostrata per fornitori UE: trovata solo per il cloud stesso, non per gli strumenti di costo [V3028, V3030]; Cast AI scrive che con le giuste clausole il SaaS va bene per DORA [V3035 r.210] | V2, V3 |
| Pagata a quota del risparmio | **Coperta.** Zesty, Cast AI (15-20% sul suo blog), CloudPilot AI, Spot, nOps, Xosphere [G3008, G3031, V2015, G3026, G3028, V3023]. E il mercato va dall'altra parte: prezzo per vCPU basso e pubblico (Kubex 1 $/vCPU al mese [V2016 r.10]), che rende più difficile chiedere una quota del risparmio | V2 |

**L'unico buco trovato:** il provisioning dei nodi e lo spot gestiti sui **cloud europei** (OVH, STACKIT, IONOS): lì c'è
solo il vecchio autoscaler per gruppo di nodi [V1032, V1034, V1036]. Cast AI fuori dai grandi cloud fa rightsizing e
consolidamento dei carichi, ma non crea né sceglie i nodi [V2049 r.341-343]. Perché da solo non basta:
- non ho nessun dato su quanto spendono i clienti Kubernetes di quei cloud;
- spot su quei cloud non l'ho trovato, quindi uno dei pezzi forse non esiste;
- i leader non lo hanno chiuso finora: Cast AI va su altri cloud dal 18/2/2025 [V2039] e ancora non crea i nodi lì
  [V2049 r.343]. Questo dice che il buco è vero, ma anche che a loro non è sembrato valere il lavoro [deduzione];
- il pezzo tecnico si trova già gratis: Exoscale ha integrato Karpenter ("the first European cloud provider"
  [V1019 r.842]), per Hetzner c'è un provider open source con licenza MIT [V1018 r.446], e per OVH c'è una guida a un
  provider Karpenter che "Creates Cinder VMs in MKS" [V4005 r.100] (progetto di una persona; licenza non trovata). Per
  STACKIT e IONOS nessuna prova. Un Karpenter gratis comunque non misura il risparmio: lo strato a pagamento resterebbe.

## 3. Domanda 2: il mercato a forbice

Cosa si conta: i soldi che tutti i venditori insieme potrebbero incassare in un anno (aziende × spesa Kubernetes ×
risparmio × quota pagata). È un tetto teorico, non quello che prenderemmo noi.

| | Modo 1, dal basso (`V3_mercato.py`) | Modo 2, dall'alto (`V3_mercato.awk`) |
|---|---|---|
| A. Tutte le aziende, mondo | 0,76-25,2 G$/anno (forbice 33 volte; il programma stampa 28,9, corretto sotto) | 2,7-29,3 G$/anno |
| B. Solo Europa | 0,06-3,6 G$/anno (56 volte; il programma stampa 5,4, corretto sotto) | 0,39-3,4 G$/anno |
| C. Solo agenti sul proprio Kubernetes | 0,0004-0,2 G$/anno (489 volte) | 0,009-0,06 G$/anno |

Ipotesi principali (tutte nel programma, con fonte):
- aziende con Kubernetes nel mondo 96.784-189.468 (venditori di dati [V3019, V3021]); in Europa 24.629 su 66.917 con un
  continente noto, cioè il 37% [V3020 r.586]; nello scenario alto il programma usa 96.784 × 36,8% = 35.616 aziende
  europee (`V3_mercato.py` r.102);
- clienti utili solo chi spende almeno 50.000 $ al mese di cloud (ipotesi di Claude): 9.124-39.121 nel mondo, 2.322-7.354
  in Europa;
- spesa per azienda europea = media mondiale × k, con k = 0,33-1,0 (`V3_mercato.py` r.41-43);
- spreco misurato: CPU usata 8%, memoria 20% (Cast AI, venditore [V3005 r.45]); 83% del costo dei container in risorse
  ferme (Datadog, solo AWS [V3002 r.70]); risparmio ottenibile 20-50%; quota pagata al venditore 15-30% [V3023, G3031,
  G3028].

Due correzioni dopo la revisione: (1) nello scenario alto del modo 1 la spesa Kubernetes (192 G$) supera il tetto che lo
stesso programma stampa (600 G$ × 28% = 168 G$); con il tetto il massimo di A scende a circa 25 G$ (168 × 50% × 30%). Lo stesso vale per B: 36,2 G$ di spesa contro un
tetto europeo di 23,96 G$ (86,8 G$ di cloud in Europa nel 2025, calcolo nell'awk da V3033, × 27,6%), quindi il massimo di B scende a circa 3,6 G$
(forbice circa 56 volte).
(2) C sta tra 130 e 1.900 volte sotto A nel modo 1 (con il massimo di A corretto), tra 285 e 470 volte nel modo 2.
(3) Il revisore esterno (giro 5) ha trovato che la spesa cloud mondiale usata (600 G$, Sacra [V3015]) non ha la stessa
definizione di quella europea (70 G$, Synergy [V3033]): con la stessa definizione di Synergy il mondo nel 2024 vale
330 G$ [V4006 r.11-14]. Rifatto così, A scende a circa 1,5-16 G$ nel modo 2 e a circa 14 G$ al massimo nel modo 1, e il
minimo di B sale a circa 0,11 G$. Non ho rifatto i programmi: i numeri della tabella vanno letti con questa correzione.
Il verdetto non cambia, e l'Europa conta di più, non di meno.

Confronto con quanto si incassa oggi: tutti i venditori insieme circa 0,1-0,3 G$ l'anno (stima del ricercatore con
multipli scelti da lui, `V3_mercato.awk` r.26-31; l'unico ricavo dichiarato è ScaleOps, "tens of millions" [V3008 r.80]).
Quindi **l'Europa (B) da sola vale più di quanto si incassa oggi nel mondo in quasi tutti gli scenari** (non nel
minimo del modo 1, 64 M$): c'è spazio. È piccola solo la
variante C (agenti), cioè l'ipotesi "solo per agenti" toglie mercato invece di darne.

## 4. Domanda 3: difendibilità e tempi

- **Un ingegnere cloud lo fa in casa?** Per i pezzi base sì, e lo hanno fatto in pubblico: Slack -12% sul calcolo EKS
  con un solo NodePool su oltre 200 cluster [V1004 r.210-211], AutoScout24 quasi -50% sul conto EC2 del cluster
  [V1015 r.50], Grafana -50% di capacità ferma [V1016 r.100], Yelp +25% di efficienza [V1017 r.114]. Con VPA in place e
  Karpenter gratis, il rightsizing base si accende in giorni [stima, non misurata].
- **Quanto si copiano tra loro:** le novità di Kubernetes le adottano tutti quasi insieme (il ridimensionamento senza riavvio,
  Kubernetes 1.33: Cast AI il 15/5/2025, ScaleOps l'11/6/2025, 27 giorni dopo) [V2035 r.112-116, V2044 r.72]; Java invece è andata piano: StormForge l'ha lanciata il 12/11/2024
  [V4004 r.66-72], ScaleOps il 26/11/2025 [D042 r.72], circa un anno dopo. Nelle pagine lette non risultano ancora copiati i pezzi tecnici difficili (migrazione dal vivo dei container di Cast AI, swap degli
  agenti di ScaleOps) [V2034, G1]. Ma copiarsi non ha impedito a nessuno di crescere: qui si vince con fiducia e
  vendita, non con una funzione.
- **Quanto ci vuole a una prima versione vendibile** [stima, deciso da Claude, da rivedere; non calcolata]: rightsizing
  con misura del risparmio sopra VPA e Karpenter, 2-3 mesi; con nodi e spot su un cloud europeo, 4-6 mesi. Il tempo non è
  il problema. Il problema è che il cliente la confronta con Cast AI, ScaleOps, Datadog e Turbonomic, che hanno anni di
  produzione e migliaia di clienti, e deve darle il permesso di cambiare da sola i suoi cluster in produzione.

## 5. Verdetto

**No.** Motivo principale: nessuno dei tre motivi per farsi scegliere è libero, e noi non abbiamo i mezzi con cui
ScaleOps è entrata tardi (un motivo preciso, la fiducia in produzione, decine di milioni per costruirla). L'unico buco
(nodi e spot sui cloud europei) è vero, ma non ha soldi dimostrati e il pezzo tecnico esiste già gratis per Exoscale,
Hetzner e, in una prima versione, OVH.

Cosa farebbe cambiare il verdetto: aziende su OVH, STACKIT o IONOS con spesa Kubernetes grande che dicono che pagherebbero
per nodi e spot gestiti. Non si trova con altre ricerche: lo direbbero solo dei colloqui con clienti (per esempio 5), che
sono un passo nuovo e verso terzi, quindi servirebbe il sì di Mirko. La decisione di chiudere o tenere l'idea resta a
Mirko.

## Fonti

Elenco completo con URL in testa a ogni file di `docs/ricerca-idee/fonti/` (`V1*`, `V2*`, `V3*`, `V4*`) e nelle tre
schede V1, V2, V3.

## GSTACK REVIEW REPORT

Skill: gstack `plan-ceo-review`, modo HOLD SCOPE (scelto dagli argomenti del passo: perimetro stretto alle 4 domande,
nessuna espansione; deciso da Claude, da rivedere). Nessun design doc, nessun TODOS.md nel repo. Step 0: premessa =
decidere se costruire la piattaforma; costo del non fare: un'altra ricerca senza verdetto. Righe di realtà: premesse
del memo controllate sulle fonti (circa 35 citazioni, tutte con riga); numeri rifatti dai programmi; nessuna decisione
vincolante sul ramo che il memo contraddica. Sezioni 1-10 (architettura, errori, sicurezza, dati, codice, test,
prestazioni, osservabilità, rilascio, traiettoria): non si applicano a un memo di ricerca senza codice; sezione 10: il
memo non apre lavori nuovi e lascia a Mirko la decisione. Sezione 11 saltata (nessuna interfaccia).

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 1 | CLEAR | mode: HOLD_SCOPE, 0 critical gaps |
| Outside Review | voce esterna della skill (Codex non installato; ripiego: istanza di Claude, tipo Plan) | Independent 2nd opinion | 1 | completed (native fallback) | 8 rilievi (1 alto, 4 medi, 3 bassi); tutti integrati |
| Eng Review | `/plan-eng-review` | Architecture & tests | 0 | — | non applicabile (nessun codice) |

- **OUTSIDE COVERAGE:** Codex non installato; voce esterna fatta da un'altra istanza di Claude (ripiego della skill), più
  il revisore esterno richiesto da CLAUDE.md (istanze nuove, solo file e domanda). Nessuna copertura da un altro modello.
- **Revisore esterno (CLAUDE.md), 6 giri:**
  - giro 1: 0 critici, 0 alti, 4 medi, 3 bassi; pulito;
  - giro 2: 0 critici, 0 alti, 3 medi, 1 basso; pulito;
  - giro 3: 0 critici, 1 alto, 1 medio, 2 bassi; NON pulito. L'alto: "il buco europeo si copia in poche settimane"
    non era provato; tolto e sostituito con i fatti (Cast AI non lo ha fatto in 22 mesi; Karpenter per OVH esiste già);
  - giro 4: 0 critici, 0 alti, 1 medio, 4 bassi; pulito;
  - giro 5: 0 critici, 0 alti, 1 medio, 1 basso; pulito. Il medio (spesa cloud mondiale con una definizione diversa) è
    scritto nella sezione 3 con i numeri rifatti a mano, senza rifare i programmi;
  - giro 6 (rilettura delle correzioni del giro 5): 0 critici, 0 alti, 0 medi, 1 basso; pulito. Il basso (intestazione
    che contava 5 pagine invece di 6) è corretto dopo l'ultimo giro e non è stato riletto da un revisore.
- **VERDICT:** CEO CLEARED. Ultimo giro del revisore esterno: pulito.

NO UNRESOLVED DECISIONS
