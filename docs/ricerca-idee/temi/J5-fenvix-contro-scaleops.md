# J5 — Fenvix contro ScaleOps nello stesso mercato: c'è un "modo diverso" che vale soldi? (13/12/2026 sera)

Ricercatore J5, giro 4 (`istruzioni-giro4.md`). Ruolo: prima avvocato del diavolo, poi difensore.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (pagine lette, con ID):** limiti delle Nitro Sandboxes su EKS (documentazione AWS e due guide AWS
  Builder); blog ScaleOps sugli agenti riletto per intero (nessuna novità dopo il 26/11, nessun annuncio nuovo trovato);
  Agent Substrate (Google, DoiT, Google Open Source), agent-sandbox (ricetta swap su GKE, roadmap), OpenKruise Agents;
  RL agentico e GPU ferme (Google, SemiAnalysis, NVIDIA ProRL); prezzi H200; Baseten-Blaxel; AKS Pod Sandboxing.
- **Calcolo:** `calcoli/J5_latenza_rl.py` (due metodi: per ora e per rollout) e `calcoli/J5_latenza_rl.awk`
  (terzo conto scritto da capo, stessi numeri del metodo per rollout); uscite `.out`.
- **NON verificato:** quanto rallenta davvero ScaleOps (nessun dato pubblico; uso la configurazione "Ambar-unaware",
  la più vicina al suo metodo, come stand-in [deduzione da G4]); quante sandbox per GPU hanno i laboratori grandi
  (trovato solo un esempio pubblico); se una piattaforma comprerebbe da fuori (si sa solo parlandoci: serve il sì di
  Mirco); il valore in dollari del rallentamento per gli agenti interattivi (cercato, nessuna fonte; BLS bloccata).
- **Revisione:** questo file NON è passato da gstack `review` né dal revisore esterno. Sono un sotto-agente senza
  strumento per lanciare un'altra istanza di Claude. Non è finito finché la sessione principale non fa il giro.

## Pagine

**Lette per intero (26):** J5001, J5002, J5003, J5004, J5006 (tutto il testo gratuito; la parte TCO è a pagamento),
J5008, J5009, J5010, J5011, J5012, J5013, J5014, J5015, J5016, J5018, J5020, J5021, J5022, J5023; più riletti per intero
dai file già salvati: G1001 (blog ScaleOps agenti), G3034 (AWS Nitro), G2033 (guida Nitro), G2021 (Cursor self-hosted),
G2019 (Cursor cloud agents), G3007 (EKS sandbox per sessione), G3004 (GKE -75%).
**Letti in parte (dichiarato):** J5007 (ProRL, NVIDIA: abstract, indice, §4.4 e tabella 3, conclusione), J5019 (Blowfish,
OSDI 26: abstract e introduzione; ricerca generica su VM, fuori dal cuore), J5024 (Alibaba ACK: solo le parti su
ibernazione, con grep), G4001 (Ambar: §3.1 e risultati §latenza, righe 700-720 e 1485-1580).
**Bloccate (2):** J5005 The New Stack/Nebius (403; stesso tema in J5004 e J5006), J5017 BLS (403; nessun sostituto,
quindi il valore in dollari dell'attesa dello sviluppatore resta non calcolato).
**Ricerche web usate:** 11 di 40.

## Cosa vendiamo e a chi (riga obbligatoria)

`fenvixd`: programma sul nodo che libera la RAM delle sandbox degli agenti mentre aspettano (modello o utente), guidato
dai segnali dell'agente; venduto a chi fa girare o ospita quelle sandbox. Numeri di GPU e token entrano **solo** per
misurare il costo del rallentamento che il recupero della RAM provoca (sezione 2), non come mercato.

---

## 0. "Rileggi quella pagina": il blog di ScaleOps

Riletto per intero oggi (G1001, scaricato 19:16 UTC). **Niente di nuovo** rispetto ai memo: swap "starts on Amazon
EKS with Karpenter", serve eBPF, "creates its own swap-enabled node pool", "no changes to code, images or SDKs",
nessuna parola su microVM, Kata, gVisor, segnali dal modello. Una ricerca sulle novità di ScaleOps (GKE, AKS, dicembre)
non ha dato pagine nuove di ScaleOps.

---

## 1. Chi ha i soldi, chi ScaleOps NON può servire oggi, e perché

| Cliente con soldi | Quanto (fonte) | ScaleOps lo serve? | Perché no (tipo di motivo) | Noi lo superiamo? |
|---|---|---|---|---|
| **Piattaforme pure** (Modal, E2B, Daytona) | ~0,5 mld $/anno di run rate [G2022]; Modal sandbox "$300M run rate" [G2005]; E2B ~120 M$ ARR [G2005] | **No** | **Tecnico:** ScaleOps è un operatore Kubernetes ("Self-hosted by design, deployable anywhere you run Kubernetes" [G1001]); Modal "we don't build on Kubernetes" [G2009], Daytona ha scheduler suo su bare metal [G2022]. **Commerciale:** vende ai team piattaforma Kubernetes [G1]. | Tecnicamente sì sui container (fenvixd lavora sui cgroup, non su Kubernetes). **Ma** queste aziende costruiscono in casa: vedi domanda 3. Il motivo vero per cui ScaleOps non ci va non è che manchino i soldi, è che lì non c'è un compratore di componenti [deduzione]. |
| **App builder** (Lovable, Replit) | Lovable 500 M$ ARR, "around a million sandboxes a day" [G2045, G2044] | No | Lovable gira su Modal [G2008]: la RAM la paga e gestisce Modal. | No: il cliente vero sarebbe Modal (riga sopra). |
| **Agenti di codice ospitati** (Cursor, OpenAI) | non pubblico | No | Fanno in casa: Cursor "Methods to efficiently hibernate and resume agent VMs between messages" [G2019]. | No, stesso motivo. |
| **Aziende con agenti sul proprio Kubernetes, EKS+Karpenter** (Cursor self-hosted: Brex, Notion, Money Forward [G2021]) | non pubblico | **Sì** | — | Terreno di ScaleOps: vedi domanda 2. |
| **Le stesse, su GKE o AKS** | non pubblico | **Non oggi** | **Tecnico, temporaneo:** su GKE ridimensionare la memoria richiede riavvio, su AKS niente swap per i pod [G1, G1037, G1043]. "starts on" dice che si allargherà [G1001]. | Anche noi abbiamo lo stesso ostacolo per abbassare la memoria riservata (piano v1, P3) [deduzione]. **Vantaggio di tempo, non di struttura.** |
| **Pod in Nitro Sandboxes su EKS** (spinte da AWS per gli agenti) | gratis, si paga EC2 [J5001-J5003, G3034] | No | **Tecnico, strutturale e uguale per tutti:** "The Nitro Sandbox's CPU and memory are allocated at boot and cannot be changed" [J5001]; memoria da un pool riservato all'avvio dell'istanza [J5002]; niente "snapshot and restore, pause and resume, or live migration" [J5002]; "an idle agent keeps paying for its resources" [J5003]. | **No, nemmeno noi.** La RAM della sandbox non torna al nodo: liberarla dentro la VM non fa entrare un pod in più. **Su Nitro non c'è un mercato per il recupero della RAM**, per nessuno. Questo corregge la "possibile buca" di G2 (sezione finale). |
| **Laboratori RL** (Mistral su GKE Agent Sandbox: "spikes of over 30,000 sandboxes on a single cluster" [J5004]; RL e valutazioni "roughly half" dell'uso di Daytona [G2022]) | i soldi sono nelle GPU (sezione 2) | Su EKS sì; su GKE (Mistral) no, per ora | Tecnico temporaneo (GKE) | Sì sul piano tecnico, ma il calcolo della sezione 2 dice che **lì la RAM vale poco**. |

**Sintesi della domanda 1 [deduzione dalle righe sopra]:** i posti dove ScaleOps non arriva per motivi **strutturali**
sono due: (a) le piattaforme fuori da Kubernetes, dove ci sono i soldi ma il compratore costruisce in casa; (b) Nitro,
dove non arriva nessuno perché AWS ha fissato la memoria. I posti dove non arriva per motivi **temporanei** (GKE, AKS)
sono reali ma vanno trattati come mesi di vantaggio, non come difesa.

---

## 2. Dove ScaleOps può servirli: perché comprare noi? Quanto vale il rallentamento?

**Cosa facciamo in più che si può misurare.** Un solo dato pubblico confronta "recupero dal comportamento" (vicino a
ScaleOps) e "recupero guidato dai segnali": Ambar [G4001]. Sui tempi end-to-end del compito (chiamate al modello
comprese): "Ambar-unaware increases it by 16% and 13%"; Ambar "by only 5.5% in SWE-agent and 3.3% in DABStep"; P99
"+6.3%" contro "+24%" di TMO+TPP. Sulla densità solo +3/+14% (G4). **Il numero non è nostro:** la nostra prova 6 giro 1
(S 28 contro K 19) è superata e il giro 2 è fermo per decisione di Mirko [`lab/exp9-densita-vera/RISULTATI.md`]; contro
una configurazione "tipo ScaleOps" il prototipo attuale non è mai stato misurato [`docs/memos/scaleops-cosa-fa-in-piu.md`].

**Quanto vale il rallentamento: dove è soldi (RL).**
- Fatto: nell'RL sincrono "training cannot proceed until the slowest sandbox in the batch is ready" e le GPU "sit
  idle" [J5004]; Google stessa preferisce spendere CPU per non sprecare GPU: "Accelerator idle time is the expensive
  resource" [J5004].
- Fatto, misura NVIDIA: rendere le azioni shell più lente (0,42 → 0,78 s) porta l'uso delle GPU da 78% a 68% e il
  throughput da 0,37 a 0,29 istanze/s, cioè **-21,6%** [J5007, tabella 3]. Il rallentamento della sandbox è GPU persa.
- Fatto: "generator production rate = the number of concurrent rollouts / end-to-end latency"; concorrenza limitata
  dalla cache KV [J5006]; esempio pubblico con sandbox Modal: 72 GPU (48 trainer + 24 generator) e 256-360 rollout
  concorrenti, cioè **3,6-5 sandbox per GPU** [J5006]. H200 a 3,99-10,85 $/GPU-ora [J5011].
- **Calcolo** (`J5_latenza_rl.py`, rifatto in `.awk`; ipotesi: 2-4 GiB per sandbox, attesa del modello 72-81%
  [G4001], RAM recuperata 60-90% dell'attesa, corsa limitata dalla generazione):
  - la RAM delle sandbox vale **0,3-10,7%** del costo orario della corsa (prezzi Fargate o Modal);
  - recupero ideale (zero rallentamento): risparmia **1-25 $/ora** su 290-790 $/ora;
  - recupero "tipo ScaleOps" (+13/16%): **costa 12-124 $/ora in più** di quanto fa risparmiare, in tutti i casi;
  - recupero "con segnali" (+3,3/5,5%): tra **-16 e +42 $/ora** (negativo = conviene): conviene solo con GPU economiche, RAM cara (Modal) e
    molte sandbox per GPU;
  - pareggio per i segnali (SWE, 4 GiB): servono 3-14 sandbox per GPU con RAM a prezzo Modal, 17-78 con RAM a prezzo
    Fargate. Per "tipo ScaleOps": 9-42 (Modal), 49-226 (Fargate).
- **Lettura [deduzione dal calcolo]:** nei laboratori RL il "modo diverso" (meno rallentamento) **vale più di quanto
  vale la RAM stessa**, ma proprio per questo il recupero della RAM, anche fatto bene, vale poco o è in perdita a
  3,6-5 sandbox per GPU. Questo segmento regge solo se i laboratori veri hanno molte più sandbox per GPU (DSec ne ha
  380.000 contemporanee [G4012], ma il numero di GPU non è pubblico). **Limite del calcolo:** con RL asincrono e
  sovracampionamento (si scarta il 60% dei rollout [J5006]) parte del rallentamento non diventa tempo di corsa;
  il calcolo è quindi il caso peggiore per il recupero.

**Quanto vale il rallentamento negli agenti interattivi e di codice.** Non trovato in dollari. Fatto qualitativo:
Google scrive che con le attese "you will either degrade your user experience with latency, or bankrupt your project
with over-provisioned VMs" [G3004]. Per gli agenti in background (Cursor self-hosted crea PR da Slack [G2021]) il
rallentamento del 10% pesa poco [deduzione]: lì il pezzo "tipo ScaleOps" basta.

**Perché un'azienda su EKS dovrebbe comprare noi e non ScaleOps (risposta onesta):**
1. Oggi **non abbiamo un numero nostro** che lo dica. L'unico numero (Ambar) è di un articolo.
2. ScaleOps vende una piattaforma intera; chi lo ha già ha la funzione agenti compresa (G1: Platform Fee 4.167 $/mese
   più 9 $/unità [G1023]); noi venderemmo un pezzo solo.
3. Il pezzo "segnali dal modello" si copia: TideSand è Apache 2.0 e si attiva cambiando l'indirizzo del modello [G4029,
   G4002]. ScaleOps vede già con eBPF a chi parla ogni agente [G1001] e potrebbe riconoscere l'attesa del modello dal
   traffico verso l'API [deduzione, non verificato]. Il preavviso di Ambar (inizio della chiamata a strumento decodificato
   dal server di inferenza [G4001]) invece richiede accesso allo stream del modello, che un operatore Kubernetes non ha
   [deduzione].
4. Il punto dove saremmo più forti: **attese corte dentro il turno** (il modello pensa per secondi tra due strumenti).
   Le alternative gratuite non ci arrivano: Substrate sospende "When the turn finishes" e riprende in "under 500
   milliseconds" [J5021]; "doesn't currently detect idleness on its own. Suspension is triggered by an explicit API
   call" [J5020]; OpenKruise mette in pausa dopo minuti di inattività rilevata da una sonda ("thresholdDuration: 10m")
   [J5022]; l'auto-sospensione di agent-sandbox è solo "Planned" [J5023]. Nelle tracce TraceLab le attese del modello
   sono il 15-26% del tempo acceso della sandbox [`lab/exp8-tracce/RISULTATI.md`]. **Che questo spazio valga soldi non
   è misurato** (prova 3 sotto).

---

## 3. Le piattaforme (E2B, Modal, Daytona) se lo fanno in casa: comprerebbero mai?

**Prove che lo fanno in casa:**
- E2B: free page hinting, memory shrink, "memory oversubscription", codice open source [`docs/memos/concorrenti-microvm.md`, G3040].
- Blaxel (ora Baseten): "suspend and resume in 25 milliseconds" [J5015]. Unikraft: "100K+ instances on a single server",
  scale-to-zero in "< 10 milliseconds" [J5014]. Koyeb: Light Sleep con eBPF [G3039]. Cursor: ibernazione delle VM tra
  un messaggio e l'altro [G2019]. Daytona: codice privato da giugno 2026 [`docs/memos/clienti-con-nomi.md`].
- Gratis per tutti: Agent Substrate 1.0 donato alla CNCF, "10x higher density", su qualsiasi Kubernetes [J5008, J5021];
  swap su SSD locale con benchmark (da 512 a 768 pod, +50%) [J5010].

**Prove su come "comprano" (nessuna di componenti):**
- Comprano **aziende intere**: Baseten ha comprato Blaxel ("Blaxel will keep running its product, and Baseten will build
  new products on its technology" [J5016]); Koyeb si è unita a Mistral [G3039]. Lovable ha scelto Modal invece di
  costruire su AWS e Kubernetes [G2008]: compra la piattaforma, non un pezzo.
- Nuovi runtime open source con un servizio gestito (BoxLite, round "multi-million" non dichiarato [J5013]).
- Non ho trovato nessun caso di una piattaforma di sandbox che compra un demone di memoria da un terzo [cercato: 2
  ricerche; "non trovato" non vuol dire "non esiste"].

**Risposta [deduzione]:** dalle prove, una piattaforma pura **non** comprerebbe `fenvixd` come prodotto; potrebbe comprare
una squadra o una tecnologia già provata nella sua produzione. Per noi (un fondatore, niente squadra) questo vuol dire:
le piattaforme non sono il primo cliente. Il dato che può smentirmi è solo una conversazione (serve il sì di Mirko).

---

## 4. Segmenti nuovi dove ScaleOps non va per motivi strutturali: ci sono soldi?

| Segmento | ScaleOps | Perché | Soldi per il recupero RAM? | Esito per noi |
|---|---|---|---|---|
| **AWS Nitro Sandboxes su EKS** | no | memoria fissata all'avvio, niente resize, pausa, snapshot [J5001, J5002] | **No per nessuno**: la RAM idle resta pagata e non si può restituire [J5003] | **Cade come segmento** (prova: J5001 riga "In-place resource resize", J5002 "no snapshot and restore, pause and resume") |
| **GKE Agent Sandbox (gVisor)** | swap no (GKE), "Rightsizes ... gVisor" [G1020] | GKE: resize solo con riavvio [G1037] | Sì, ma Google regala swap (+100% gVisor [G3041]), pod snapshot, Substrate [J5008] | Debole: concorrente gratuito fortissimo; resta lo spazio delle attese corte dentro il turno (sez. 2.4) |
| **Kata** | non dichiarato | memoria dentro la VM; lo swap dell'host rende +25% [G1041] | Sì in teoria; AWS chiama Kata su EKS "the legacy path" [J5003]; AKS Pod Sandboxing ora alloca la memoria pigramente ma non la restituisce [J5018] | Da provare (strada B dentro la VM; serve KVM: spesa, sì di Mirko) |
| **Cursor self-hosted** | sì se EKS+Karpenter | — | non pubblico; ogni agente "its own dedicated machine with no sharing" [G2021] | Terreno ScaleOps; i segnali esistono nel protocollo (il worker riceve le chiamate a strumento [G2021]) ma il worker è di Cursor [deduzione] |
| **Prove RL dei laboratori** | su GKE no | tecnico temporaneo | Pochi: RAM 0,3-10,7% del costo orario (sez. 2) | Debole, salvo molte sandbox per GPU |

---

## 5. Verdetto onesto

**Regge con condizioni (debole). Non "cade":** non ho la misura che servirebbe per dirlo (nostro rallentamento contro
uno "tipo ScaleOps" sullo stesso banco).

Cosa dicono le prove:
1. Il "modo diverso" con prove pubbliche è uno solo: **recuperare la RAM senza rallentare** (segnali del modello, Ambar:
   +5,5% invece di +16%). Sulla densità aggiunge poco (+3/+14%).
2. Dove il rallentamento è soldi misurabili (RL: GPU ferme [J5004, J5007]) la RAM è una parte piccola del conto, quindi
   anche un recupero fatto bene vale poco o niente a 3,6-5 sandbox per GPU (calcolo, sez. 2).
3. Dove la RAM è la parte grande del conto (piattaforme, app builder) i compratori costruiscono in casa o comprano
   aziende intere (sez. 3).
4. Dove ScaleOps non arriva per struttura, o non arriva nessuno (Nitro), o arrivano gratis Google e l'open source
   (GKE, Substrate, OpenKruise).
5. Spazio rimasto, da provare: **le attese corte dentro il turno** (15-26% del tempo acceso), che le pause gratuite non
   coprono (Substrate sospende a fine turno e riprende in 500 ms) e che lo swap "dal comportamento" copre con più
   rallentamento. Venduto come strato di decisione sopra gli strumenti gratuiti (swap, Substrate, pod snapshot), su
   qualsiasi Kubernetes [deduzione]. Rischio: agent-sandbox ha "Auto Suspend/Resume" in piano [J5023], Google può
   aggiungerlo.

**Condizioni perché regga:** (a) una nostra misura mostra, sullo stesso banco, rallentamento p50/p99 molto più basso di
una versione "tipo ScaleOps" a parità di sandbox per nodo; (b) le attese corte dentro il turno portano almeno ~15-25%
di sandbox in più oltre la pausa a fine turno; (c) almeno un cliente con sandbox su GKE/AKS/server propri dice che il
rallentamento gli costa (solo parlandoci).

**Cosa va testato, nell'ordine (gratis prima):**
1. **Prova 6 giro 2** (già pianificata, ferma per decisione di Mirko): S contro swap del kernel sullo stesso banco.
   Gratis, questa macchina. Serve il sì a ripartire.
2. **Aggiungere una condizione "tipo ScaleOps"** (recupero dal comportamento: swap quando il cgroup è fermo da N secondi,
   ritorno reattivo, nessun segnale) e misurare p50/p99 contro S alla stessa densità. È la nostra versione di "16% contro
   5,5%". Gratis; lavoro nuovo (caso 5: serve il sì).
3. **Calcolo sulle tracce TraceLab** (`lab/exp8-tracce`): quanta RAM-tempo sta in attese del modello dentro il turno,
   divise per durata (sotto 0,5 s, 0,5-5 s, sopra 5 s), cioè quanto una pausa a fine turno da 500 ms lascia sul tavolo.
   Gratis.
4. **Ricerca:** rapporto sandbox/GPU nei laboratori veri (DSec, Mistral, Prime Intellect). Se resta sotto ~10, il
   segmento RL si toglie. Gratis.
5. **GKE/AKS:** verificare che un demone sul nodo possa cambiare lo swap e la memoria di un pod senza riavvio. Serve un
   cluster (spesa, sì di Mirko).
6. **Parlare con 3 candidati** (Daytona, Upstash, Beam da `clienti-con-nomi.md`, più un cliente Cursor self-hosted):
   serve il sì di Mirko.

---

## Correzioni ai file esistenti

1. **G2 ("Un buco possibile ... VM Nitro su EKS")**: su Nitro la memoria è fissata all'avvio e non si restituisce
   [J5001, J5002]; non è un buco per noi, non è un mercato per il recupero della RAM per nessuno.
2. **`concorrenti-microvm.md` punto 4/5** ("su Nitro ... la RAM potrebbe non essere il limite [non verificato]"): AWS
   scrive il contrario: "Memory limits are typically the binding constraint" [J5001]. Ma il punto non aiuta nessuno,
   perché quella memoria non si può recuperare.
3. **`v1-difesa-tempi.md` e `concorrenti-microvm.md`** su Substrate: oggi la sospensione non parte da sola, serve una
   chiamata esplicita [J5020]; Substrate su GKE è per uso non di produzione, produzione su allowlist [J5008].

## Cosa non ho potuto verificare

- Rallentamento reale di ScaleOps (documentazione dietro login [G1]); uso Ambar-unaware come stand-in.
- Sandbox per GPU nei laboratori grandi; numero di GPU di Mistral e DeepSeek non pubblico.
- Valore in dollari del rallentamento per gli sviluppatori (BLS bloccata, J5017; nessun'altra fonte cercata).
- Se un demone sul nodo può gestire lo swap per pod su GKE senza riavvio (serve un cluster).
- Se le piattaforme comprerebbero (nessuno contattato).
- Pagine lette in parte: J5007, J5019, J5024, G4001 (sezioni indicate in cima).
