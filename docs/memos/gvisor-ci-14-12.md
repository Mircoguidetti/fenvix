# gVisor al posto di Firecracker nei runner CI: dà 2× job per macchina? (14/12/2026)

## Cosa ho verificato / cosa NON ho verificato

**Cosa vendiamo e a chi (una riga):** minuti di runner Linux per GitHub Actions (come Blacksmith), a organizzazioni
che oggi pagano runner. Ogni numero fuori da questa riga non conta.

**Verificato:**
- Ho controllato i memo: l'idea "gVisor come unità di base della CI" non c'è. gVisor compare in 12 memo precedenti
  (`grep -il gvisor docs/memos/*.md`), come ambiente delle sandbox degli agenti o dove installare `fenvixd`. Uno di
  questi (`nicchia-gke-aks.md`) cita dati di densità utili qui: li uso nella sezione 1b.
- Fonti nuove lette per intero e salvate in `docs/ricerca-idee/fonti/` (ID `GV001`-`GV014`). Il testo dell'articolo
  di DigitalOcean che cita Mirko (GV001) è caricato in JavaScript: l'ho estratto intero dai dati della pagina. I
  numeri dei blog di gVisor sono nei grafici: li ho salvati come immagini in `fonti/GV-img/` e letti da lì.
- Fonti già nel repository rilette per le righe citate: W4006 (taglie Blacksmith), W4009 (sicurezza), W4017
  (economia di Blacksmith), scheda `temi/W4-blacksmith.md` (prezzi dei concorrenti).
- Quota di workflow con Docker: misurata in due modi indipendenti (ricerca codice su tutto GitHub; campione di 185
  repository). Programmi e dati in `lab/gv-ci/`.
- **Prova pratica gratuita** (Mirko ha detto "avvia" al test): gVisor `release-20261207.4`, piattaforma Systrap,
  contro l'esecuzione normale, su 5 carichi, 3 giri ciascuno. Questa macchina è essa stessa una VM Firecracker
  (kernel `6.18.44-fc`), quindi "nativo" qui è proprio la situazione di un job Blacksmith. Programmi, dati e due modi
  di fare i conti in `lab/gv-ci/` (`calcoli.py` e `calcoli.awk` danno gli stessi numeri).
- Metodo: gstack `office-hours` in modo memo (premesse e alternative nella sezione 6); revisione con revisore
  esterno (sezione 9).

**NON verificato:**
- Prova su Firecracker e gVisor sullo stesso server fisico: qui non c'è `/dev/kvm` e non ho affittato niente (serve
  il sì di Mirko e soldi). Nella nostra prova gVisor gira dentro una VM: su un server fisico potrebbe costare meno
  (sezione 3, "cosa potrebbe essere sbagliato").
- I 50 workflow completi (con installazione delle dipendenze da internet): il passo è stato bloccato dal sistema di
  sicurezza della sessione. Ho fatto la prova con programmi già installati (sezione 3).
- Quanta RAM e quante vCPU hanno davvero le macchine di Blacksmith: dicono solo "32 vCPU" [W4017 r.61].
- Che i costi di Blacksmith siano quasi tutti macchine: lo deduco dal loro articolo (sezione 4), non lo dicono.
- Quota di **minuti** (non di job) che usano Docker: ho contato job e file, non minuti.

## 1. Risposta breve

**Alla domanda completa, oggi la risposta è No.** La soglia di Mirko ha tre condizioni: "almeno 2× di job
contemporanei sullo stesso hardware, senza perdere la compatibilità dei workflow scelti e senza vulnerare
l'isolamento tra tenant". Il coordinatore ha aggiunto "senza rallentare". Condizione per condizione:

| Condizione | Esito | Prova |
|---|---|---|
| 2× job contemporanei | **non dimostrato** (né sì né no) | da fermo +0,5% (punto 1); sotto carico un dato Google dà 2× pod a gVisor contro una microVM, su Chrome (sezione 1b); su job di CI nessuna fonte, e qui niente KVM |
| Compatibilità | **non piena** | Docker in gVisor solo con configurazione, iptables spento, porte con `--expose` non esposte [GV007]; 15,3% dei job e 57,8% dei repository hanno almeno un job con Docker, servizi, container o privilegi (sezione 5). Quanti falliscano davvero: non misurato |
| Isolamento | **più debole per i job con Docker** | serve `--allow-packet-socket-write` da Docker v28, "craft arbitrary network packets" [GV007]; senza Docker gVisor resta una sandbox, ma DigitalOcean indica la microVM come "best fit" per codice non fidato [GV001 r.96] |
| Senza rallentare | **No, misurato** | build 1,16-2,08× nella nostra prova; +53% nei dati Google con Systrap su VM GCE, +22% con overlay su piattaforma KVM (punto 3) |

**Quindi la soglia così com'è non è raggiunta.** Non ritiro la strada gVisor (decide Mirko, e i dati sulla densità
non bastano: CLAUDE.md, regola gravissima). Resta aperta una **domanda nuova, più stretta**: "accettando job più
lenti e Docker con configurazione, gVisor fa abbastanza job in più per macchina da dare un prezzo più basso?". La
misura la prova A (sezione 6), circa 57 € + IVA. È questa che raccomando, con il criterio della sezione 7.

1. **Il kernel fermo pesa poco: 41 MiB, lo 0,5% della RAM venduta.** 54 − 13 = 41 MiB per sandbox ferma [GV001
   r.54], su 8 GB venduti per un job da 2 vCPU [W4006 r.46] [calcolo, `calcoli.out` punto 1]. Ma è il costo da
   ferma, con una VM minima: "these numbers are specific to a minimal guest" [GV001 r.76]. Sotto carico la differenza
   di memoria può essere molto più grande (sezione 1b).
2. **La CPU è un limite (la memoria forse anche).** Nel suo esempio Blacksmith dice che 2.500 vCPU di picco
   richiedono "around 80" macchine da 32 vCPU [W4017 r.61, r.64]: 2.500/32 = 78, quindi conta circa 1 vCPU venduta
   per vCPU fisica. Quanta RAM hanno le macchine non lo dicono: se 16 job × 8 GB = 128 GB è tutta la RAM, CPU e RAM
   finiscono insieme [ipotesi]. Se il limite è la CPU, per 2× job serve 2× CPU, e gVisor non crea CPU; se il limite è
la memoria, vale la sezione 1b.
3. **gVisor costa CPU proprio sulle build.** Nella nostra prova: compilare la libreria standard di Go 2,05-2,08×,
   compilare la libreria Python 1,89-1,96×, 2.000 processi 6,5×, git clone 1,16-1,18×, calcolo puro 1,0× [misurato].
   Google stessa: build di Abseil +53% con Systrap (2023), sceso a circa +22% con l'overlay [GV003 grafico, GV005
   grafico]. DigitalOcean (la fonte di Mirko): 2.000 fork/exec 12×, git clone 4,9× [GV001 r.102].
4. **Solo se la CPU è il limite, un job più lento è meno job per macchina:** con +22% si fanno 0,82× job, con +100% 0,5×
   [calcolo, punto 4].
5. **Il "consolidamento" (mettere più job sulla stessa CPU) lo fa già Firecracker:** "Firecracker microVMs can
   oversubscribe host CPU and memory" [GV014 r.21-23]. Non è un vantaggio di gVisor.

## 1b. Dove Mirko ha un punto vero: la memoria sotto carico

- Su un singolo nodo ("on a single node"; la fonte non dice quale per gVisor e Kata), con Chrome headless, senza swap: **gVisor 80 pod, Kata (microVM) 40 pod**; con lo
  swap su SSD 160 contro 50 [G1041 r.866-875, calcolo punto 8]. È un 2× di densità di memoria a favore di gVisor,
  misurato da Google. Limiti: Kata non è Firecracker (altro VMM, agente nel guest), Chrome non è una build, e a quelle
  densità "the per-pod latency increase is driven mainly by pods competing for CPU" [G1041 r.894].
- Il motivo è nell'architettura: gVisor rende subito all'host la memoria liberata ("the Sentry releases this memory
  back to the host" [I1021 r.202-205]). Una VM tiene la memoria toccata dal guest, compresa la cache dei file del
  guest. Firecracker però ha il "free page reporting", che rende all'host le pagine libere del guest [GV015
  r.274-281]: una parte del vantaggio si chiude, la cache dei file del guest no.
- Le build della CI "frequently hoard unused physical RAM" [G1041 r.882]: la memoria sotto carico conta anche qui.
- **Anche la CPU, su quel carico, va a favore di gVisor:** con lo swap Kata arriva a "50 stable Kata microVMs before
  CPU saturation", mentre gVisor arriva a 160 pod [G1041 r.893]. Se i due nodi erano uguali [ipotesi: la fonte non lo dice], su Chrome la
  microVM ha esaurito la CPU con circa 3× meno pod. Su una build è il contrario (punto 3): la build lancia migliaia di
  processi e apre migliaia di file, Chrome fermo no.
- **Cosa non so:** quale dei due effetti vince su job di CI veri. Cercato, nessuna fonte confronta gVisor e
  Firecracker su job di CI. È la domanda della prova A (sezione 6).

## 2. La parte vera dell'idea di Mirko (prima difendo)

- **I numeri di DigitalOcean sono giusti** e li ho ritrovati nel testo: 5 / 13 / 54 MiB per sandbox ferma [GV001
  r.54]. Ma la stessa pagina dice "Firecracker microVMs are the best fit for untrusted code" e sconsiglia gVisor
  "when workloads are syscall-heavy or file-heavy" [GV001 r.94-96]. Le build sono esattamente questo.
- **gVisor è più veloce di prima.** Systrap (2023), overlay del rootfs (2023) e directfs (2023) hanno ridotto molto il
  costo: Abseil +127% con ptrace e +53% con Systrap su VM GCE [GV003 r.79 e grafico]; l'overlay ha portato il costo
  da circa 42% a circa 22% su un desktop con piattaforma KVM [GV005 r.171-172 e grafico] (misure diverse, non una catena), gRPC −12% con directfs
  [GV004 grafico]. DigitalOcean ha visto il doppio di throughput sulle sue app passando a Systrap [GV009 r.288].
- **Non serve KVM.** gVisor gira su qualsiasi Linux, anche su VM cloud normali e spot [GV001 r.58]. Questo è un
  vantaggio vero (vedi sezione 5, punto "cosa resta").
- **Il calcolo puro non costa niente** [misurato: 0,98-1,06×; GV002 "no runtime cost imposed for CPU operations"].
  Ma un job di CI non è calcolo puro: apre file e lancia processi.

Ho cercato prove contro le obiezioni del coordinatore (memoria, velocità, Docker). Le prove che ho trovato le
confermano tutte e tre, con numeri.

## 3. La prova fatta qui

`lab/gv-ci/prova_locale.sh`, dati `prova_locale.tsv`, conti `medie_prova.py` (mediana) e `medie_prova.awk` (media):

| Carico (tipico della CI) | Nativo | gVisor | Rapporto (mediana / media) |
|---|---|---|---|
| Compilare la libreria standard di Go da zero | 17,7 s | 36,7 s | 2,08× / 2,05× |
| Compilare la libreria standard di Python | 5,7 s | 11,1 s | 1,96× / 1,89× |
| git clone locale del repo fenvix (6.256 file) | 4,4 s | 5,2 s | 1,18× / 1,16× |
| 2.000 volte `/bin/true` (fork/exec) | 3,0 s | 19,9 s | 6,60× / 6,54× |
| Calcolo puro (controllo) | 2,0 s | 2,0 s | 0,98× / 1,06× |

Avvio di gVisor: 0,07-0,17 s. Dentro gVisor `uname -r` dà `4.19.0-gvisor` e `dmesg` "Starting gVisor"
(`ambiente_prova.txt`), quindi la prova girava davvero in gVisor.

**Cosa potrebbe essere sbagliato (risultato grande dopo poche misure, va sospettato):**
- gVisor girava dentro una VM Firecracker (annidato) e in modo `--rootless`. Su un server fisico Systrap potrebbe
  costare meno. Anche i numeri di Google (+53% su VM GCE, +22% su desktop con piattaforma KVM) sono un costo, non un guadagno.
- 4 vCPU, 3 giri, un solo giorno. Carichi scelti da me, non i 50 workflow veri.
- Non ho misurato la memoria in questa prova.

Questa prova misura solo il tempo, non la densità: dice che il job su gVisor è più lento, non quanti job ci stanno
su una macchina.

## 4. Il conto del vantaggio di prezzo

Regola di Mirko: un prezzo più basso che nasce da un'architettura diversa vale. Quanto potrebbe valere qui, anche
nel caso migliore (densità 2× gratis, senza rallentare)?

Blacksmith: a 10% di utilizzo 35% di margine lordo, a 20% 70%, a 35% "85%+" [W4017 r.73-76]. Il costo è quindi il
65%, 30%, 15% del prezzo. Con 2× job per macchina, tenendo lo stesso guadagno in euro per job, lo sconto massimo è **32,5%, 15%, 7,5% del
prezzo** [calcolo, punto 5]. Tenendo invece la stessa percentuale di margine, il prezzo si dimezza (−50%), ma il
guadagno in euro per job si dimezza anche lui. NON VERIFICATO che i costi siano quasi tutti macchine.

E il prezzo basso con VM complete c'è già: Ubicloud costa 0,00125 $/min per 2 vCPU, Blacksmith 0,004: **3,2× meno**,
con VM complete [W4 scheda r.70, r.94; calcolo punto 6]. Il prezzo dei runner lo decidono dove si comprano le
macchine e quanto sono piene, non il tipo di isolamento.

## 5. Docker dentro il job

- gVisor fa girare Docker (v27, v28, v29 "Supported") solo con configurazione: `--net-raw`; da Docker v28 anche
  `--allow-packet-socket-write` (che "allows sandboxed code to craft arbitrary network packets", cioè isolamento più
  debole); iptables spento; e o `/var/lib/docker` su tmpfs (consigliato, cioè le immagini in RAM) o
  `--feature containerd-snapshotter=false` [GV007]. Con iptables spento "docker run --expose= does not expose the port" [GV007].
- Quanti job ne hanno bisogno, misurato in due modi:
  - **Campione** (185 repository attivi, 5.785 job Linux, `analisi_campione.py`): 15,3% dei job usa Docker, servizi
    (`services:`), container o privilegi; **57,8% dei repository ha almeno un job così**.
  - **Tutto GitHub** (ricerca codice, `quota_ricerca_codice.tsv`): "docker" nel 12,6% dei file di workflow; nel
    campione, contato con grep, 14,4%. I due modi sono vicini.
- Quindi più di metà dei repository open source popolari del campione (non clienti paganti: ci sono anche repository
  di documentazione) ha almeno un job che su gVisor chiede configurazione speciale o la riserva
  Firecracker. Quanti di questi job falliscano davvero su gVisor **non lo so**: non li ho fatti girare (è parte della
  prova A).

**Cosa resta di vero:** gVisor non ha bisogno di KVM, quindi si può usare su VM cloud normali, anche spot. Ma i
runner su VM spot normali esistono già: RunsOn fa girare i job su istanze AWS "at spot prices" [W4029 r.38; scheda W4
r.96]. Non è una strada nuova.

## 6. Premesse e alternative (gstack office-hours, modo memo)

Premesse:
1. La densità di job per macchina decide il costo di un runner. **Vera solo in parte:** decide anche l'utilizzo
   (sezione 4).
2. Il kernel per job è il costo principale da togliere. **Da fermo no** (0,5% della RAM venduta). **Sotto carico non
   dimostrato:** un dato Google va a favore di gVisor (2× pod rispetto a Kata, sezione 1b), su Chrome e non su build.
3. gVisor è abbastanza veloce sulle build. **Falsa:** da +22% (Google) a 2× (nostra prova).

Alternative valutate:
- A) Prova su server fisico con Firecracker e gVisor affiancati (costo da chiedere a Mirko): job veri che compilano,
  misurando job completati all'ora al massimo sostenibile (sezione 7), cioè densità e velocità insieme. È l'unico modo di sapere
  se il vantaggio di memoria della sezione 1b supera il costo di CPU della sezione 3.
  Costo: server Hetzner AX42 (CPU AMD con virtualizzazione, quindi KVM) a 0,1586 €/ora più 49 € una tantum, IVA
  esclusa [W4042 r.186-192]: **circa 57 € + IVA per 48 ore** [calcolo punto 9, rifatto in `calcoli.awk`]. Serve il sì
  di Mirko (è una spesa). Durata del lavoro: [stima] 1-2 giorni.
- B) Fermare la strada gVisor ora e cercare un'altra "unità della CI diversa dalla VM". Scartata per ora: ritirare
  senza la misura della densità va contro la regola di Mirko, e la misura costa poco.
- C) Continuare a costruire su gVisor senza misurare. Scartata: costruire prima di sapere se la densità c'è.
- Variante da tenere a mente [ipotesi]: se la prova A desse più densità ma job più lenti, un'offerta "più lenta e più
  economica" ha già un mercato: Blacksmith vende "flex" a −40% per job che possono aspettare 24 ore (scheda W4 r.71).

**Raccomandazione: A.** Costa circa 57 € + IVA e risponde alla domanda che resta aperta. Serve il sì di Mirko (è una
spesa, punto 1 di "Autorizzazione").

## 7. KILL/CONTINUE

Prova A (domanda nuova della sezione 1), entro 1 settimana dal sì di Mirko, stessa macchina e stessa cache:
- **Workflow:** almeno 10 reali che compilano, di cui almeno 3 con Docker o `services:` (il 15,3% dei job del
  campione li usa, sezione 5).
- **Densità:** per ciascun runtime si aumentano i job contemporanei finché si esaurisce la RAM **o** il tempo per job
  supera un tetto fissato prima della prova (1,5× il tempo dello stesso job da solo su Firecracker). J = job
  completati all'ora al massimo sostenibile di gVisor / lo stesso per Firecracker. Così J misura densità e velocità
  insieme, non solo la velocità.
- **Compatibilità:** F = quota di workflow che falliscono su gVisor con la configurazione sicura (senza `--net-raw` e
  senza `--allow-packet-socket-write`).
- **Isolamento:** I = quota di workflow che passano solo con quei flag (isolamento più debole, GV007).
- **CONTINUE** se J ≥ 1,5, F ≤ 20% e I ≤ 20%. (Soglia di Mirko 2×: 1,5× è "vicino", da discutere con lui, regola
  "risultati vicini all'obiettivo".)
- **Da discutere con Mirko, con i numeri** se 1,2 ≤ J < 1,5, oppure J ≥ 1,5 con F o I sopra il 20%.
- **Proposta di fermare (decide Mirko)** se J < 1,2.

## 8. Le 12 domande

1. **Concorrenti e incassi:** Blacksmith, ARR "tens of millions" (CEO, ottobre 2026) [`confronto-blacksmith-proxmox-14-12.md`
   sezione 1]; Depot, Namespace, Ubicloud, RunsOn, BuildJet (scheda W4).
2. **Mercato e chi paga:** organizzazioni su GitHub Actions che pagano runner più veloci o più economici di quelli di
   GitHub.
3. **Perché il concorrente non lo fa:** nessuna fonte lo dice. Probabile [deduzione]: sulle build gVisor rallenta
   (sezione 3), e Firecracker fa già l'overcommit (GV014).
4. **Perché comprare noi:** solo se la prova A dà più job per macchina: prezzo più basso da architettura diversa
   (regola di Mirko). Oggi non dimostrato. Contro: job più lenti, Docker con configurazione.
5. **Cosa c'è di diverso:** un kernel in user space al posto di una VM per job. Il cliente vede velocità (peggiora,
   misurato) e prezzo (forse migliora, da misurare).
6. **Chi c'è nell'angolo:** nessuno vende runner CI su gVisor che io abbia trovato. Google usa gVisor per sandbox di
   app e agenti (GKE Sandbox), non per build [GV001, GV002].
7. **Costo per farlo in casa con Claude Code:** scheduler + immagine runner + gVisor + riserva Firecracker: [stima]
   settimane di lavoro, più un server. Non lo consiglio.
8. **Crescendo diventa difficile da copiare?** No: gVisor è open source e Blacksmith potrebbe aggiungerlo in poco
   tempo se convenisse.
9. **Stile Olix?** Come forma sì (architettura diversa per avere di più per euro). Come risultato non ancora: di
   più per euro non è dimostrato, e la velocità peggiora.
10. **Prova più piccola:** fatta (sezione 3), gratis, in questa macchina. Quella successiva è A (sezione 6).
11. **Coerenza:** la velocità sulle build va contro gVisor in tutte le fonti (DigitalOcean, Google, nostra misura).
    La densità va a favore in un dato Google su Chrome (G1041) e contro da ferma (GV001): è il punto aperto.
12. **Fonti lette per intero:** GV001-GV015 (GV006, articolo VEE 2020: lette per intero le sezioni su file e
    conclusioni, il resto scorso); W4017, W4006, W4009, W4029, W4042, G1041, I1021 per le righe citate.

## 9. Revisione

- Metodo: gstack `office-hours` in modo memo (sezione 6). Memo: gstack `plan-ceo-review`, HOLD SCOPE, solo
  strategia (`gvisor-ci-14-12-revisione-ceo.md`): 0 critici, 0 alti, 1 medio, 0 bassi.
- Revisore esterno (istanza nuova di Claude, solo file e domanda; Codex non è installato):
  - giro 1: 0 critici, 0 alti, 1 medio, 4 bassi; **pulito**. Medio: il 54 MiB vale solo per una VM ferma e minima
    [GV001 r.76], e G1041 mostra 2× pod per gVisor rispetto a Kata sotto carico: aggiunta la sezione 1b, cambiata la
    premessa 2 e la prova A. Bassi: controllo dei memo incompleto (12 memo precedenti citano gVisor), 6.256 file e non 4.700,
    fonte di RunsOn sbagliata, numeri senza uscita salvata (+100%, 14,4%, commento su Ubicloud) e un file spurio:
    tutti corretti (`calcoli.out`, `calcoli_awk.out`, `verifica_file.out`).
  - giro 2 (revisore nuovo): 0 critici, 0 alti, 2 medi, 3 bassi; **pulito**. Medi: (1) "il limite è la CPU" non
    segue dai dati sulla RAM: ora scritto come "la CPU è un limite, la memoria forse anche" [ipotesi]; (2) "serve la
    riserva Firecracker" non era provato (Docker in gVisor è "Supported" con configurazione): riscritto. Bassi: tmpfs
    non obbligatorio e `--allow-packet-socket-write` solo da v28; "pari margine" ambiguo (ora entrambi i significati);
    12 memo, non 13. Tutti corretti; le correzioni vanno al giro 3.
  - giro 3 (revisore nuovo): 0 critici, **1 alto**, 2 medi, 0 bassi; **non pulito**. Alto: il "No" sulla densità e lo
    scarto dell'alternativa C poggiavano sull'ipotesi "il limite è la CPU", mentre G1041 mostra gVisor 2× pod rispetto
    a Kata perché il limite era la memoria. Medi: omesso il dato "50 stable Kata microVMs before CPU saturation"
    contro 160 pod gVisor [G1041 r.893]; resto di "oggi il limite è la CPU" in 1b. Ho verificato le righe: il
    revisore ha ragione con la prova in mano. Corretto: risposta divisa ("senza rallentare": no, misurato; "2× job":
    non dimostrato), raccomandazione cambiata da B ad A, KILL/CONTINUE e domande 3, 4, 5, 9, 11 riscritte. Le
    correzioni vanno al giro 4.
  - giro 4 (revisore nuovo): 0 critici, **2 alti**, 1 medio, 2 bassi; **non pulito**. Alti: (1) mancava la condizione
    di compatibilità; (2) con una condizione già falsa ("senza rallentare") la risposta alla domanda completa è No, e la
    prova A risponde a una domanda diversa. Difesa: la soglia scritta da Mirko non contiene "senza rallentare" (l'ha
    aggiunta il coordinatore), ma contiene compatibilità e isolamento, che oggi non sono pieni: il revisore ha
    ragione. Corretto: sezione 1 con tabella delle quattro condizioni e risposta "No oggi"; prova A presentata come
    domanda nuova; KILL/CONTINUE senza buchi (J e F). Medio: buco tra 1,2× e 1,5× e clausola che non poteva fallire:
    corretto. Bassi: revisione CEO non allineata, nome "Mirko": corretti. Le correzioni vanno al giro 5.
  - giro 5 (revisore nuovo): 0 critici, **1 alto**, 2 medi, 2 bassi; **non pulito**. Alto: il protocollo della prova A
    ("stesso sovraccarico di CPU") fissava lo stesso numero di job nei due casi, quindi J misurava solo la velocità e
    avrebbe portato a "fermare" senza misurare la densità (controesempio: RAM dimezzata e 1,3× più lento = 1,54× vero,
    0,77 misurato). Medi: il criterio non controllava l'isolamento e poteva usare solo workflow senza Docker; "più di
    metà dei clienti" era in realtà "dei repository open source popolari". Bassi: piattaforme dei dati Google
    (+53% su VM GCE con Systrap, +22% su desktop con piattaforma KVM); "stesso nodo" per gVisor e Kata non è nella
    fonte. Tutto corretto (sezioni 1, 1b, 2, 3, 5, 7). **Dopo 5 giri il lavoro non è pulito: mi fermo (regola di
    CLAUDE.md) e lo dico a Mirko. Le correzioni del giro 5 non sono ancora state rilette da un revisore.**
