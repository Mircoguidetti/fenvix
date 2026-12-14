## Gruppo 04-memo-c

Sintesi. Il gruppo è fatto di 13 memo di `docs/memos/` scritti il 13 e 14/12/2026. Raccontano due giorni di ricerca
"a tappeto" fatta da Claude (con ricercatori-istanze di Claude e revisori esterni, sempre istanze di Claude perché Codex
non è installato), per trovare un prodotto da costruire, accanto all'idea attiva del ramo `claude/agenti` (fenvixd,
liberare RAM delle sandbox degli agenti).
- 13/12: `prova-b-in-locale.md` (la prova B su cgroup v2 non si fa su questa macchina: microVM Firecracker senza KVM,
  `memory` su cgroup v1) e `microvm-fenvixd.md` (10 su 14 piattaforme di sandbox sono su microVM; liberare RAM lì si
  può ma il prototipo va rifatto).
- 13-14/12: `ricerca-prodotto-14-12.md` (13 giri, 50 ricercatori, 2.933 file di fonti): classifica 1) memoria a livelli
  DRAM+NVMe per host KVM di hosting provider (il più forte), 2) manutenzione kernel per il Cyber Resilience Act,
  3) Fenvix contro ScaleOps (debole). Nuovo: "più GPU negli stessi kW".
- 14/12: verdetti "No" su nicchia GKE/AKS per gli agenti (il concorrente è il cloud stesso) e sulla piattaforma costi
  Kubernetes "alla Bumble" (nessun motivo per farsi scegliere, mercato però grande).
- 14/12: idea Java (JVM con oggetti freddi fuori dal GC): "va avanti con l'angolo cambiato" (Spark con cache nell'heap;
  NameNode solo banco di prova, vale 1.900-6.500 $/anno); il "red flag nessuno lo vende" non uccide l'idea, ma Azul
  diventa concorrente diretto. Prova TeraHeap ferma in attesa del sì di Mirco.
- 14/12: gVisor nei runner CI: alla domanda "2× job senza rallentare" oggi No (build 1,16-2,08× più lente, misurato);
  densità non dimostrata; raccomandata prova A da circa 57 € + IVA (serve sì di Mirko). Dopo 5 giri revisione non pulita.
- 14/12: copie di prodotti USA con angolo italiano: 4 coppie passano deboli; raccomandate NIS2 tipo Vanta ed esoneri
  INPS. Mercati emergenti 2027: nessuna coppia passa; la più vicina è la codifica SDO (ICD-10-IM/CIPI dal 1/1/2027).
- 14/12: DDR4 riusata con CXL: già fatta da Penguin Solutions e Sims (ricerca fermata da Mirco a metà).
Filo comune: ogni memo dichiara cosa è verificato/non verificato, nessun cliente contattato, tutte le prove che
decidono aspettano il "sì" di Mirko; nessuna idea viene ritirata (decide Mirko). Il nome è scritto a volte "Mirko", a
volte "Mirco" (alcuni memo scelgono "Mirco" dicendo che si firma così).

---

### `docs/memos/gvisor-ci-14-12-revisione-ceo.md` (102 righe) — LETTO TUTTO
- Cosa contiene: revisione gstack `plan-ceo-review` (HOLD SCOPE, solo strategia) del memo `gvisor-ci-14-12.md`. Step 0
  (premessa, cosa esiste, stato a 12 mesi, alternative A/B/C, piano ore se Mirko dice sì alla prova A), tabella di
  11 premesse con file:riga (10 verificate, P11 "costi di Blacksmith quasi tutti macchine" non verificata), righe
  REALITY, sezioni 1-10, tre passaggi (dopo i giri 3 e 4 del revisore esterno).
- Decisioni con data (14/12/2026): modo HOLD SCOPE e approvazioni "deciso da Claude, da rivedere"; spesa della prova A
  e ritiro della strada gVisor restano a Mirko; esito "Pronto per Mirko", raccomandazione A (dopo il giro 3 del
  revisore). Terzo passaggio: risposta alla domanda completa "No oggi"; criterio J < 1,2 / 1,2-1,5 / ≥ 1,5.
- Numeri: 13 / 54 MiB per sandbox ferma (RIPORTATO, GV001); 8 GB per job da 2 vCPU (DICHIARATO, Blacksmith W4006);
  2.500 vCPU → circa 80 macchine da 32 (DICHIARATO, W4017); margini 35/70/85% a 10/20/35% di utilizzo (DICHIARATO);
  gVisor 80 pod contro Kata 40 (RIPORTATO, G1041); prova A circa 57 € + IVA (STIMATO); soglia 1,5× contro 2× di Mirko.
  Rilievi propri: 0/0/1/0, poi 0/0/0/1, poi 0/0/0/0.
- Domande aperte: P11 non verificata; densità reale gVisor vs Firecracker su job CI (prova A); soglia 1,5× "vicina, da
  discutere" con Mirko.
- Collegamenti: `gvisor-ci-14-12.md`, `nicchia-gke-aks.md`, fonti GV001, GV007, GV014, GV015, W4006, W4017, G1041,
  I1021, `lab/gv-ci/` (ambiente_prova.txt, calcoli_awk.out, prova_locale.tsv, analisi_campione.tsv,
  quota_ricerca_codice.tsv, verifica_file.sh).

### `docs/memos/gvisor-ci-14-12.md` (269 righe) — LETTO TUTTO
- Cosa contiene: risposta all'idea di Mirko "gVisor al posto di Firecracker nei runner CI dà 2× job per macchina?".
  Riga di vendita: minuti di runner Linux per GitHub Actions (come Blacksmith). Prova pratica gratuita (Mirko ha detto
  "avvia") con gVisor release-20261207.4 Systrap su 5 carichi × 3 giri; quota di workflow con Docker misurata in due
  modi; conto del vantaggio di prezzo; Docker dentro gVisor; premesse/alternative; KILL/CONTINUE; 12 domande; 5 giri di
  revisore esterno.
- Decisioni con data (14/12/2026): risposta alla domanda completa "No oggi" (4 condizioni: 2× job non dimostrato;
  compatibilità non piena; isolamento più debole per job con Docker; "senza rallentare" No, misurato). Claude non
  ritira la strada gVisor (decide Mirko). Raccomandazione A (prova su server Hetzner AX42, 48 ore) — cambiata da B ad A
  dopo il giro 3 del revisore. Alternative B (fermare) e C (costruire senza misurare) scartate. KILL/CONTINUE: CONTINUE
  se J ≥ 1,5, F ≤ 20%, I ≤ 20%; da discutere se 1,2 ≤ J < 1,5; proposta di fermare (decide Mirko) se J < 1,2; entro
  1 settimana dal sì. Dopo 5 giri il lavoro non è pulito: Claude si ferma e lo dice a Mirko; le correzioni del giro 5
  non sono rilette.
- Numeri: overhead kernel fermo 41 MiB = 0,5% della RAM venduta (STIMATO da GV001 e W4006); prova locale (MISURATO):
  Go stdlib 17,7→36,7 s (2,08×/2,05×), Python stdlib 5,7→11,1 s (1,96×/1,89×), git clone 6.256 file 4,4→5,2 s
  (1,18×/1,16×), 2.000 `/bin/true` 3,0→19,9 s (6,60×/6,54×), calcolo puro 0,98×/1,06×; avvio gVisor 0,07-0,17 s.
  Google Abseil +127% ptrace, +53% Systrap su VM GCE, circa +22% con overlay su piattaforma KVM (RIPORTATO); gRPC −12%
  con directfs (RIPORTATO); DigitalOcean 2.000 fork/exec 12×, git clone 4,9× (RIPORTATO); throughput 2× DigitalOcean con
  Systrap (RIPORTATO). G1041: gVisor 80 pod vs Kata 40 senza swap, 160 vs 50 con swap su SSD (RIPORTATO). Docker:
  15,3% dei job e 57,8% dei repository (campione 185 repository, 5.785 job; MISURATO); "docker" nel 12,6% dei file
  workflow su tutto GitHub e 14,4% nel campione (MISURATO). Job più lento +22% → 0,82× job, +100% → 0,5× (STIMATO).
  Sconto massimo con 2× job a pari guadagno: 32,5%/15%/7,5% del prezzo (STIMATO). Ubicloud 0,00125 $/min vs
  Blacksmith 0,004 $/min per 2 vCPU = 3,2× (DICHIARATO). Hetzner AX42 0,1586 €/ora + 49 € una tantum → circa 57 € + IVA
  per 48 ore (STIMATO). Blacksmith flex −40% (DICHIARATO). ARR Blacksmith "tens of millions" (DICHIARATO, CEO ott. 2026).
  Revisione: giro 1 0/0/1/4, giro 2 0/0/2/3, giro 3 0/1/2/0, giro 4 0/2/1/2, giro 5 0/1/2/2.
- Domande aperte: densità vera gVisor vs Firecracker su job CI su server fisico (prova A); quanti workflow con Docker
  falliscono su gVisor; RAM e vCPU vere delle macchine Blacksmith; costi Blacksmith quasi tutti macchine; quota in
  minuti (non job) che usa Docker; i 50 workflow completi bloccati dal sistema di sicurezza della sessione.
- Collegamenti: `gvisor-ci-14-12-revisione-ceo.md`, `nicchia-gke-aks.md`, `confronto-blacksmith-proxmox-14-12.md`,
  scheda `temi/W4-blacksmith.md`, fonti GV001-GV015, W4006, W4009, W4017, W4029, W4042, G1041, I1021; `lab/gv-ci/`
  (prova_locale.sh, prova_locale.tsv, medie_prova.py/.awk, calcoli.py/.awk, analisi_campione.py, calcoli.out,
  verifica_file.out).

### `docs/memos/java-12-domande-14-12.md` (287 righe) — LETTO TUTTO
- Cosa contiene: l'idea Java (fenvix-java: OpenJDK modificata che tiene gli oggetti freddi fuori dal lavoro del GC, così
  Linux li comprime o li sposta su NVMe) alle 12 domande, con gstack `/office-hours` (lavoro autonomo autorizzato da
  Mirko con "avvia") e 5 giri di revisore esterno. Solo ricerca, niente esperimenti. Concorrenti (Azul, Oracle,
  OpenJDK, rightsizing K8s, MEXT/VMware/TMO, Hitachi uCosminexus, ricerca TeraHeap/Clove/FlexHeap), mercato, prova
  più piccola, coerenza con il passato.
- Decisioni con data (14/12/2026, Claude, "mia responsabilità"): verdetto "Va avanti, ma con l'angolo cambiato": NameNode
  non è un mercato ma solo banco di prova; angolo giusto Spark con cache nell'heap su server propri/hosting (cache Java
  tipo Ehcache vengono dopo). Prova successiva: prova TeraHeap del giro W1 a 0 €, serve sì di Mirko. Nota: il CLAUDE.md
  del ramo `claude/agenti` dice "Idea attiva: agenti AI"; il memo non cambia l'idea attiva (decide Mirko). Registro notte
  14/12: Mirko ha detto "Java non serve", la prova TeraHeap resta ferma.
- Numeri: NameNode LinkedIn 380 GB di heap per 1,1 miliardi di oggetti; cluster 3 volumi, 1,6 miliardi di oggetti
  (RIPORTATO, J15). Valore RAM liberabile su tutte le NameNode (12 nodi, caso generoso) 6-22 mila $/anno, nostra quota
  1.900-6.500 $/anno; anche raddoppiando la quota fredda sotto 13 mila $ (12.981 e 8.703) (STIMATO, `J_namenode_valore.*`).
  Modo 1: ~2,8 TB × 21,3% = 596 GB; modo 2: 55,8 B × 8,1 miliardi = 421 GiB (STIMATO; 55,8 B MISURATO in exp2b).
  TeraHeap 1,3-4,6× meno DRAM, +21-48% più veloce di G1 a pari DRAM, fino a 73% più veloce di Spark con cache su disco
  (RIPORTATO, W4002). Spark (MISURATO, `lab/exp3-spark`): off-heap −45% RAM su RDD (−43% DataFrame) ma query 2,1-2,4×
  più lente e ~2,8× CPU; nostro −24% RDD, −10% DataFrame (stima/calcolo); SoftMaxHeapSize −25% RSS senza rallentare
  (0,094 s vs 0,103 s); prodotto + SoftMax −48% (STIMATO); 23,7-26,3% RSS liberabile con RDD letti al 10%. Azul 58,5 M$
  /anno (stima GetLatka, non verificata); Ausgrid licenze −80% (DICHIARATO). Oracle listino −94% sotto 3.000 dipendenti
  (RIPORTATO). Compact Object Headers −22% heap SPECjbb (RIPORTATO). G1 restituzione a tempo −15-45% (RIPORTATO). RAM
  45-48% del prezzo istanza cloud (STIMATO, W1). Per 1 TB di RAM executor: on-prem 3,4-22,1 mila $ una tantum, cloud
  2,5-17,7 mila $/anno, nostra quota 30% 0,8-5,3 mila $/anno (STIMATO, riduzione DRAM ipotesi 17-50%). OVH +28-87%,
  Hetzner AX102 +149% (RIPORTATO, "prima" da aggregatore). MEXT 3,99 $/GB/anno (una fonte, non verificato). Databricks
  7 mld $ ricavi annualizzati, >1.000 clienti sopra 1 M$ (DICHIARATO). JEP 546 in JDK 28, uscita 9/3/2027. Tempo
  prototipo 3-6 mesi, produzione 12+ mesi (STIMATO, non verificato). Revisione: 0/1/4/3, 0/0/5/4, 0/0/2/1, 0/0/1/2,
  0/0/0/2; ultimo pulito.
- Domande aperte: ricavi di Azul; prezzo MEXT; quanta parte dei job Spark tiene oggetti nell'heap; tempo/costo per
  costruire la JVM; se un cliente paga; se TeraHeap con metà DRAM batte G1 (prova proposta); che il prodotto non
  rallenti; nessuna misura pubblica della quota fredda di una NameNode.
- Collegamenti: `idee-stile-olix.md`, `confronto-java-pagine.md` (ramo memo-e-laboratorio), `W1-shock-ram.md` (ramo
  `claude/festive-planck-nqs3n9`), `lab/exp1-pageout/RISULTATI.md`, `lab/exp2b-namenode-20/`, `lab/exp3-spark/README.md`,
  calcoli `J_namenode_valore.*`, `W1_risparmio_A_v2.*`, fonti J01-J23, W4002, W1032, W1049, W4022, W4023, W4010,
  W1027, W1029, W1019, U1001, RB001, RB003, RB004, D042, D043.

### `docs/memos/java-red-flag-14-12.md` (166 righe) — LETTO TUTTO
- Cosa contiene: seguito del memo java-12-domande: "nessuno lo vende" è un red flag? Passo autorizzato da Mirko
  ("avvia", 14/12 15:59), solo verifiche su carta, non la prova TeraHeap. (a) incassi di chi vende JVM migliori,
  (b) perché nessuno ha fatto un prodotto da TeraHeap, (c) quota di Spark dove la JVM non si cambia; 4 giri di revisore.
- Decisioni con data (14/12/2026, Claude): "No, il red flag non uccide l'idea": il bisogno (meno RAM su Java) si vende
  già (Azul Prime, Terracotta, Hitachi, ScaleOps/CloudBolt), è vuoto solo il metodo. Azul diventa concorrente diretto da
  battere sui GB; la prova TeraHeap deve confrontarsi anche con Azul Prime; resta ferma fino a un nuovo sì di Mirko.
  Riga di vendita ristretta a chi "può scegliere la JVM" (EMR, Kubernetes, server propri/hosting).
- Numeri: Azul Prime "−20% e oltre di costo cloud" (DICHIARATO, K02); con ActiveViam "−50% di costo" (DICHIARATO, J01);
  azionisti Azul ~340 M$ nel 2020 (RIPORTATO, K01); Thoma Bravo maggioranza dic. 2025 (RIPORTATO); stima 58,5 M$/anno
  non verificata; Terracotta 55 dipendenti nel 2011, "oltre 100 GB" (RIPORTATO). OVH DDR5 "sei volte" (DICHIARATO);
  TrendForce +58-63% 2Q26, +13-18% 3Q26 (RIPORTATO, previsioni). Quota Databricks tra le aziende con Spark: modo 1
  49-62%, modo 2 62-77% (STIMATO, `J_spark_gestito.py/.awk`); fuori Databricks 12-21 mila organizzazioni (modo 1) o
  ~18 mila domini (modo 2). Shock DDR5 da settembre 2025 (RIPORTATO, W4008). Revisione: 0/2/1/1, 0/1/3/3, 0/0/2/3,
  0/0/0/0.
- Domande aperte: ricavi veri di Azul; se una JVM modificata funziona in container Databricks o immagine EMR Serverless;
  quanto riduce Azul su carichi con molti oggetti freddi; quota Databricks su serverless/ML/Graviton; perché i
  ricercatori TeraHeap non hanno fondato un'azienda; quota di RAM (non di aziende) fuori da Databricks.
- Collegamenti: `java-12-domande-14-12.md`, `idee-stile-olix.md` (r.304), `Q5-spark-spesa.md`, `W1-shock-ram.md`, calcoli
  `J_spark_gestito.*`, fonti K01-K16, J01, J08, J13, J22, W4002, W4008, W1030, W1019, U1001, U1002, D042, D043.

### `docs/memos/mercati-emergenti-2027-14-12.md` (152 righe) — LETTO TUTTO
- Cosa contiene: giro X: prodotti da copiare nei mercati emergenti e nelle scarsità del 2027, 4 ricercatori su energia
  data center (X1), GPU/materiali (X2), sicurezza/compliance AI (X3), persone/salute/finanza (X4); 177 pagine lette.
  Analisi della coppia "codifica automatica dei ricoveri (Solventum, AKASA) → SDO in ICD-10-IM e CIPI per case di cura
  private"; tabella delle altre coppie; KILL/CONTINUE; 5 giri di revisore.
- Decisioni con data (14/12/2026): "Nessuna coppia passa tutti e cinque i passi ed è fattibile per un fondatore solo";
  la più vicina è la codifica SDO, tenuta come "la più vicina", non "passa". KILL/CONTINUE proposto: si continua se
  entro il 31/1/2027 si trovano un prezzo pagato ≥ 10.000 €/anno per struttura e una difesa che esista prima dei dati;
  prima serve la decisione di Mirko sul passo 2 (accettare un modello nato prima del 2023). È fuori dall'idea attiva.
  Correzioni del giro 5 non rilette.
- Numeri: 567 strutture private accreditate (RIPORTATO, X4048); Solventum HIS 1.360 M$ nel 2025 (RIPORTATO, X4056);
  ricodifica SDO 5-60 minuti (RIPORTATO); abbattimenti controlli esterni ~19.000 €/anno per casa di cura media, 11 M€
  per tutte le 567, ~59.000 € con riqualificazioni interne (STIMATO, `X0_sdo_perdita`, privati 28% dei ricoveri 2022);
  parte legata alla codifica 27,8% o 36,7% dei controlli → 5.000-7.000 €/anno per casa di cura (STIMATO); 331-2.980
  ore/anno di codifica a 5-45 min per SDO (STIMATO). Vecchio calcolo X4 al 31,7% dei posti letto: 67.284 € (superato).
  UIG comprata da Vertiv 1,45 mld $, EBITDA atteso ~111,5 M$; Scimplify ~200 M$ run rate (DICHIARATO); Runpod 325 M$
  ARR (DICHIARATO); Knox 2-5 M$ costo FedRAMP; iProov 28,3 M£ (RIPORTATO); OpenEvidence ~300 M$ (stima Sacra); Reserv
  100 M$ ARR (DICHIARATO); 596 servizi AgID 2020; Delve >500 clienti in due anni; Yottar pre-seed 1 M$. Revisione:
  0/1/0/2, 0/0/1/2, 0/0/1/2, 0/0/1/1, 0/0/1/1.
- Domande aperte: quanto pagano oggi le case di cura per la codifica; se l'assistente SDO è dispositivo medico (MDR);
  rappresentatività Emilia-Romagna; prezzo di CodeFinder; prova di disponibilità a pagare; difesa prima dei dati.
- Collegamenti: `docs/ricerca-idee/istruzioni-giroX.md`, `istruzioni-ricercatori.md`, schede `temi/X1-X4`, calcoli
  `X1_calcoli.*`, `X2_calcoli.*`, `X3_calcoli.*`, `X4_codifica_sdo.*`, `X0_sdo_perdita.*`; fonti X1xxx-X4xxx, X5001.

### `docs/memos/microvm-fenvixd.md` (222 righe) — LETTO TUTTO
- Cosa contiene: data 13/12/2026. Quante piattaforme di sandbox usano microVM e se `fenvixd` può liberare la RAM lì.
  Passo chiesto da Mirko il 13/12 ("Sì" alla proposta 0 di `rischio-ai-rifare-software.md`). Tabella di 14 piattaforme
  (fonte Upstash, di parte); tre strade (A dall'esterno sulla memoria della VM, B da dentro con balloon/free page
  reporting, C pausa/snapshot guidata dai segnali); ostacoli; revisione gstack `review` + 2 giri revisore esterno.
- Decisioni con data (13/12/2026): "non è una chiusura"; rischio "probabile" (da 1 a 3 su 7 piattaforme medie usano
  container); raccomandazione (deciso da Claude, da rivedere): ricerca gratis subito su sandbox in Kubernetes
  (container, gVisor o Kata), poi prova della strada A su una microVM vera (serve KVM e un sì). La scelta di a chi
  vendere è di Mirko. Correzioni del 2° giro non rilette.
- Numeri: 10 su 14 su VM, 2 gVisor/misti, 2 container (RIPORTATO, Upstash); segmento medio: 2 container, 4 VM, Render
  ignoto; Tide −34-45% memoria; AgentZip fino a 8,7×; DSec −21,2% (DICHIARATO dagli autori); virtio-mem 2 GiB in quasi
  2,5 s, Squeezy 127 ms (RIPORTATO da terzi); zram 49-50% liberato nella prova 1 (MISURATO); pause piattaforme Blaxel
  ~15 s, Fly ~30 s, AWS ≥60 s, DigitalOcean 5 min (DICHIARATO); preavviso 9,5 s mediana dopo messaggio utente, 1,2 s dopo
  risultato di strumento, 31% dei casi ≥ 1,5 s (MISURATO, exp8-tracce); E2B pausa ~4 s per GiB, ripresa ~1 s
  (DICHIARATO); "28 contro 19" della prova 6 giro 1 (superato).
- Domande aperte: strada A su microVM vera; hugepage di E2B oggi; swap sull'host; tipi di memoria; sandbox su Kubernetes
  sono container, gVisor o Kata; elenco aziende con sandbox proprie in container; proposta E2B #3823 non valutata con i
  conti; strada C senza conti; sicurezza della rilettura via `/proc/<pid>/mem`.
- Collegamenti: `fenvixd-v1-piano.md`, `agenti-mercato.md`, `agenti-dopo-prova1.md`, `rischio-ai-rifare-software.md`,
  `docs/mercato/ricerca/piattaforme.md`, `ricerca_opensource.md`, `lab/exp9-densita-vera/` (RISULTATI.md,
  script/fenvixd.py), `lab/exp8-tracce/RISULTATI.md`; URL Upstash, Daytona, Firecracker, E2B, PandaStack, dev.to, Fly,
  arXiv 2409.13327.

### `docs/memos/nicchia-gke-aks.md` (233 righe) — LETTO TUTTO
- Cosa contiene: la nicchia GKE e AKS per gli agenti regge? (cioè dove ScaleOps non fa lo swap). 32 fonti nuove
  T1001-T1032; clienti GKE nominati (Lovable, LangChain, Mistral, SeaVerse), AKS quasi nessuno; cosa permettono GKE e
  AKS; Google e Microsoft coprono le attese lunghe con pause guidate da segnale. Revisione plan-ceo-review + 6 giri.
- Decisioni con data (14/12/2026): verdetto "No, come è stata definita" (lo spazio lasciato da ScaleOps è già occupato
  da Google e Microsoft); non chiude l'idea agenti, chiude solo "scegliere il cloud come nicchia". Proposte (deciso da
  Claude, da rivedere): non scegliere GKE/AKS; nicchia = "attese corte del modello dentro il turno", partendo da EKS e
  server propri, decisa dalla misura dell'altro thread; nessuna ricerca nuova. Il nome scelto "Mirco". Ultimo giro (6)
  non pulito, correzioni non rilette (fermo dopo 5 giri).
- Numeri: Lovable >200.000 progetti/giorno, ricavi >400 M$, "fivefold" uso Google Cloud (RIPORTATO, fonte anonima);
  Mistral >30.000 sandbox su un cluster (DICHIARATO); SeaVerse −60% costi (DICHIARATO); Agent Sandbox ×7 in meno di
  4 settimane (DICHIARATO); Microsoft >1 milione sandbox/giorno (DICHIARATO). Spesa RAM sandbox/anno (STIMATO,
  `T1_spesa_ram`, prezzo 0,0034-0,0049 $/GiB-ora): Mistral 0,18-5,2 M$ (a noi 13-650 k$), Lovable 0,12-1,4 M$ (a noi
  9-180 k$); RAM 3,3-3,7% del costo GPU (RIPORTATO, Amazon). ScaleOps casi cliente 7 su 10 su AWS (RIPORTATO). Kata 2 GiB
  fissi per pod con modello v2; Kata 40→50 microVM con swap (+25%), gVisor 80→160/240 (RIPORTATO, G1041); limite
  600→300 MB nella compilazione (RIPORTATO). Google pod snapshots 3,5× agenti, −75% costo (DICHIARATO). Attese del
  modello 15-26% del tempo acceso (MISURATO, exp8); "5-30 secondi" definizione di lavoro. Stima ScaleOps su GKE 3-9 mesi
  (STIMATO). Revisione: 0/0/3/1, 0/1/1/2, 0/2/0/1, 0/0/4/3, 0/0/2/2, 0/1/0/2.
- Domande aperte: se il nostro metodo batte lo swap incluso di Google sulle attese corte; se su AKS si può fare; ripresa
  sotto il secondo dichiarata da Microsoft non misurata; disaccordo Google ("milliseconds") vs InfoQ ("a few seconds");
  prezzo RAM nodi GKE Standard; ScaleOps nei marketplace di Azure/Google.
- Collegamenti: `ricerca-prodotto-14-12.md`, `lab/exp8-tracce/RISULTATI.md`, `docs/mercato/ricerca/piattaforme.md`,
  `docs/ricerca-idee/strumenti/prendi.py`, schede `temi/G1`, `G2`, `G3`, `J5`, `K4`, `P3`, calcolo `T1_spesa_ram.py/.awk`,
  fonti T1001-T1032, G1020-G1043, G2036, G3036, G3037, J5004.

### `docs/memos/piattaforma-costi-alla-bumble.md` (194 righe) — LETTO TUTTO
- Cosa contiene: la piattaforma costi Kubernetes "alla Bumble" (rightsizing, nodi, spot, GPU, pagata a quota del
  risparmio) regge? 3 ricercatori, 107 pagine + 6 aggiunte (V1001-V4006); chi vende ogni pezzo (gratis nei cloud e a
  pagamento); tre ipotesi di motivo (solo agenti, europea, a quota del risparmio); mercato a forbice in due modi;
  difendibilità; revisione plan-ceo-review + 6 giri esterni.
- Decisioni con data (14/12/2026): verdetto "No, come è formulata": non abbiamo un motivo per farsi scegliere né i mezzi
  (fiducia, capitale) con cui ScaleOps è entrata tardi; il mercato però c'è ed è grande ("su questo Mirko ha ragione").
  Unico buco: nodi e spot gestiti sui cloud europei (OVH, STACKIT, IONOS). Cambierebbe con colloqui con ~5 clienti
  (serve sì di Mirko). Decisione di chiudere o tenere resta a Mirko. Tempi prima versione (deciso da Claude, da
  rivedere): 2-3 mesi rightsizing, 4-6 mesi con nodi e spot europei.
- Numeri: Cast AI >1 G$ di valutazione, 2.100 clienti; ScaleOps >800 M$, da "a few million" a "tens of millions"
  (DICHIARATO/RIPORTATO); ScaleOps Series A 15 M$, Series B 58 M$ (RIPORTATO). EKS Auto Mode +12% sul prezzo EC2
  (STIMATO dalla scheda V1). Kubex 1 $/vCPU/mese (DICHIARATO). Mercato (STIMATO, `V3_mercato.py/.awk`, non
  indipendenti): A mondo 0,76-25,2 G$ (modo 1, programma stampa 28,9) / 2,7-29,3 G$ (modo 2); B Europa 0,06-3,6 G$ /
  0,39-3,4 G$; C solo agenti 0,0004-0,2 / 0,009-0,06 G$; correzione giro 5 (spesa cloud mondiale 330 G$ Synergy invece
  di 600 G$ Sacra): A circa 1,5-16 G$ (modo 2), max ~14 G$ (modo 1), minimo B ~0,11 G$ (programmi non rifatti). Aziende
  con Kubernetes 96.784-189.468 nel mondo, Europa 37% (RIPORTATO da venditori di dati); clienti utili ≥ 50.000 $/mese
  cloud 9.124-39.121 mondo, 2.322-7.354 Europa (STIMATO, ipotesi di Claude); CPU usata 8%, memoria 20% (DICHIARATO, Cast
  AI); 83% costo container in risorse ferme (DICHIARATO, Datadog); risparmio 20-50%, quota 15-30%; incasso attuale di
  tutti i venditori 0,1-0,3 G$/anno (STIMATO). Casi pubblici: Slack −12%, AutoScout24 quasi −50%, Grafana −50%, Yelp
  +25% (RIPORTATO). Cast AI vs ScaleOps in-place resize: 27 giorni; Java StormForge 12/11/2024 vs ScaleOps 26/11/2025.
  Revisione esterna 6 giri: 0/0/4/3, 0/0/3/1, 0/1/1/2, 0/0/1/4, 0/0/1/1, 0/0/0/1.
- Domande aperte: se qualcuno pagherebbe noi; ricavi concorrenti; spesa Kubernetes sui cloud europei; spot su OVH,
  STACKIT, IONOS, Scaleway; pagine Scaleway e Open Telekom Cloud bloccate.
- Collegamenti: `nicchia-gke-aks.md`, `docs/ricerca-idee/istruzioni-ricercatori.md`, schede `temi/V1-gratis-nei-cloud.md`,
  `V2-concorrenti-pagamento.md`, `V3-mercato-costi-k8s.md`, calcoli `V3_mercato.py/.awk`, fonti V1001-V4006, G1001,
  G1024, G3008, G3026, G3028, G3031, G3044, D042.

### `docs/memos/prodotti-usa-angolo-italia-14-12-revisione-ceo.md` (80 righe) — LETTO TUTTO
- Cosa contiene: revisione gstack `plan-ceo-review` (HOLD SCOPE, solo strategia) del memo
  `prodotti-usa-angolo-italia-14-12.md`: premessa, riuso, righe di realtà, stato desiderato, domande nascoste, mappa
  degli errori possibili (Formalize, TeamSystem, esoneri non recuperabili, poche strutture sanitarie scoperte, cliente
  che non paga a percentuale), sezioni 1-10.
- Decisioni con data (14/12/2026): modo HOLD SCOPE "deciso da Claude, da rivedere"; correzioni accolte (Vanta 400 M$ è
  Sacra, non CEO; Drata 160 M$ stima Sacra; il memo dice che non cambia l'idea attiva; colonna "Prezzo a %"; rischio
  Vanta che localizza l'Italia). STATUS: DONE_WITH_CONCERNS (nessun cliente sentito).
- Numeri: 38 coppie viste, 4 passano il filtro, 2 raccomandate (STIMATO, etichetta mia); `unverified=0` sulle cifre.
- Domande aperte: che un cliente paghi noi; Formalize raccoglie prove in automatico?; TeamSystem fa controllo su tutti i
  dipendenti?; quanto dell'esonero non usato è recuperabile; quante strutture sanitarie scoperte.
- Collegamenti: `prodotti-usa-angolo-italia-14-12.md`, `istruzioni-ricercatori.md`, `strumenti/prendi.py`,
  `registro.md`, schede UE2, UE4-UE7, CLAUDE.md.

### `docs/memos/prodotti-usa-angolo-italia-14-12.md` (210 righe) — LETTO TUTTO
- Cosa contiene: richiesta di Mirko (14/12, 13:20) "copia un prodotto che fa milioni e trova un angolo che serve male".
  Giri 15-16 (schede UE1-UE7); dalle 14:16 il filtro di Mirko cambia (mesi/anni per il prodotto vero, manutenzione come
  difesa). 4 coppie che passano, rivalutazione di tutte le 38 coppie, rapporto con gli altri memo, raccomandazione,
  KILL/CONTINUE, 6 giri di revisione.
- Decisioni con data (14/12/2026): quattro coppie passano, nessuna forte sul punto 4. Classifica e raccomandazione
  (deciso da Claude, da rivedere): approfondire 1 (Vanta → NIS2 italiano) e 2 (MainStreet/Gusto → esoneri INPS non
  usati); ogni prova serve il sì di Mirko. KILL/CONTINUE entro 15/01/2027: coppia 1 continua se ≥ 40% delle misure ACN
  si prova in automatico e Formalize non lo fa; coppia 2 se su uno studio vero il non usato vale ≥ 1.000 € per 100
  dipendenti. Nove coppie "da approfondire" (non scartate). Non cambia l'idea attiva (agenti). Nota: prefissi rinominati
  da Z1-Z7 a UE1-UE7.
- Numeri: Vanta 400 M$ ARR e >20.000 clienti (RIPORTATO da Sacra); Drata 100 M$ (DICHIARATO 2025), 160 M$ (stima Sacra);
  Formalize >8.000 clienti, 50 M€ raccolti; Complaion >900 clienti (DICHIARATO); software NIS2 5-40 k€/anno, consulenza
  25-120 k€ (DICHIARATO); ~21.800 soggetti NIS; ACN 5-6 cambi in 18 mesi (MISURATO contando gli atti, etichetta mia); 87/116
  misure ACN. MainStreet 20% del recuperato, >15 M$ nel 2021 (RIPORTATO); 1,6 milioni certificazioni WOTC 2024; 20
  agevolazioni INPS, 19 atti in 30 mesi (15 date); Bonus donne 7.874 assunzioni vs 35.700 previste; esoneri a requisiti
  3,8 mld € 2025 (RIPORTATO); valore per noi 10-50 M€/anno, 380-1.900 €/consulente (STIMATO, UE7). FSE: 469 applicativi
  di 281 fornitori; 33 versioni dal 2022, 10 nel 2026; 94 riconvalidati su 476; Sicilia ~157,7 M€/anno; 43 connettori di
  38 fornitori, ~5 vicini (RIPORTATO/calcolo). EvenUp 150 M$ ricavi a contratto, >2.000 studi (DICHIARATO); compagnie
  pagano 7,0 mld €/anno; 10-20% agli assistenti; Docsy 72 €/mese; Lexroom >20.000 studi, 23 M€ ARR; SafeBase 250 M$;
  UE2-3: 859 fornitori, 1.968 schede, 1.391 scadono nel 2028. Revisione: 0/1/1/3, 0/0/0/2, 0/0/0/3, 0/0/0/0, 0/0/1/1,
  0/0/0/2.
- Domande aperte: nessun cliente sentito; prezzi concorrenti italiani; Formalize automatico?; strutture sanitarie
  scoperte per regione; recupero reale dell'esonero; tempo di costruzione; Zucchetti/Inaz; 9 coppie da approfondire.
- Collegamenti: `prodotti-usa-angolo-italia-14-12-revisione-ceo.md`, `mercati-emergenti-2027-14-12.md`,
  `copia-prodotto-angolo-14-12.md`, schede `temi/UE1-UE7` (UE4-vanta-nis2-italia, UE5-evenup-danni-italia,
  UE6-fse-strutture-private, UE7-esoneri-contributivi), calcoli UE1-UE7 (`UE6-mercato-riconvalide.awk`,
  `UE6-mercato_awk.out`), CLAUDE.md.

### `docs/memos/prova-b-in-locale.md` (100 righe) — LETTO TUTTO
- Cosa contiene: verifica del 13/12/2026 alla domanda di Mirko "perché per il prototipo hai bisogno di AWS, non puoi farlo
  girare sulla tua macchina?". Controlli sulla macchina (microVM Firecracker, kernel 6.18.44, 4 CPU, 16 GB, tetto 14,3 GB,
  niente /dev/kvm, `memory` su cgroup v1, v2 in `/sys/fs/cgroup/unified` solo con hugetlb, Docker senza demone, QEMU
  assente); cosa si può e non si può fare; proposta; revisione gstack `review` --all-specialists + 2 giri esterni.
- Decisioni con data (13/12/2026): prova B completa qui No; `cgroup.freeze` v2 probabilmente Sì (aggiornamento 13/12:
  provato, Sì, `lab/exp13-freeze-v2`); `memory.reclaim` su v2 e kind/k3s con swap No; QEMU TCG solo per byte, non tempi.
  Claude ammette di aver fatto un `mount -t cgroup2` e uno `swapon` senza sì: "d'ora in poi niente mount o swapon senza
  il sì". Proposta in 3 passi. Il calcolo exp11 consiglia Hetzner, non AWS. Obiezione "Mirco scritto male" respinta.
- Numeri: tetto sessione 14,3 GB decimali (13,35 GiB) (MISURATO); swap file di prova 64 MB; Docker client 29.9.3; AWS
  1,6-1,8 volte Hetzner (STIMATO, exp11); Hetzner CCX23 24,28 € a settimana con IVA (RIPORTATO da exp11); GitHub Actions
  privati 2 CPU / 7 GB (ricordo, non verificato); mezza giornata per freeze, 1-2 giorni per QEMU/GitHub (STIMATO).
- Domande aperte: computer di Mirco (sistema, RAM); GitHub Actions con cgroup v2 e swap; tempi di k3s in TCG; da quale
  versione kubelet non parte su v1; numero che conta (sandbox sotto soglia p99 su v2) richiede macchina vera.
- Collegamenti: `lab/exp11-costo-macchina/` (README.md, risultato.txt), `lab/exp13-freeze-v2/RISULTATI.md`,
  `lab/exp9-densita-vera/` (prova 6), KEP 2400, `cgroup-v2.rst`.

### `docs/memos/ram-ddr4-cxl-14-12.md` (30 righe) — LETTO TUTTO
- Cosa contiene: controllo "chi lo fa già" sull'idea DDR4 dismessa, testata/certificata dal nostro software, montata su
  schede CXL e venduta come RAM a chi non è hyperscaler. Ricerca fermata da Mirco a metà; nessuna revisione esterna,
  nessun calcolo. In fondo candidate "nuove" solo annotate (TurboQuant, TransMLA, DFloat11/ECF8, MoE su RAM CPU,
  Tensormesh).
- Decisioni con data (14/12/2026): Mirco ha fermato la ricerca a metà. Esito: il prodotto descritto è già venduto da
  Penguin Solutions e fatto su scala da Sims; "non è una conclusione sull'intero tema RAM"; nessun verdetto di mercato.
- Numeri: Penguin SMART CXL-8F2W-D4 presentata il 12/11/2026, 8 DDR4 RDIMM, CXL 2.0 (DICHIARATO); Sims "10,000 memory
  modules every day" (DICHIARATO); Marvell Structera X 3406 fino a 9 TB, campioni Q1 2027 (DICHIARATO); Meta Vistara
  "across millions of servers" (RIPORTATO, Tom's Hardware); Tensormesh 20 M$ (RIPORTATO).
- Domande aperte: prezzi DDR4 usata/DDR5 (pagine `ebay_*.txt`, `trendforce_4q26.txt` scaricate ma non lette); costo
  scheda; clienti medi; candidate nuove non approfondite.
- Collegamenti: `docs/ricerca-idee/fonti/cxl-ddr4-14-12/` (penguin2.txt, pcvenus_penguin.txt, sims1.txt,
  marvell_toms.txt, marvell_hwb.txt, ebay_*.txt, trendforce_4q26.txt), `M2-concorrenti-memoria.md`.

### `docs/memos/ricerca-prodotto-14-12.md` (732 righe) — LETTO TUTTO
- Cosa contiene: risultato della ricerca di un prodotto (13/12 sera, aggiornato nella notte, giri 8-13; 13 giri con 50
  ricercatori). Sezione 1 consolidata con ordine dei candidati; sezione 2 memoria a livelli DRAM+NVMe per host KVM
  (concorrenti VMware, AMD/MEXT, Red Hat, Sangfor; perché MEXT/Proxmox non lo fanno; chi paga; difendibilità; primi
  clienti giro 13; kernel tarato giro 11; rischio Red Hat giro 10; prezzi giro 12); sezione 3 backport kernel per CRA;
  sezione 4 Fenvix contro ScaleOps; sezione 5 tabella degli altri candidati (CBAM, batterie, F-gas, CONAI, recupero
  fatture SdI, dazi, GPU negli stessi kW, kW interrompibili, Olanda, cadute); sezione 6 prove in ordine; molti report
  gstack plan-ceo-review e revisioni esterne per ogni giro.
- Decisioni con data (13-14/12/2026, Claude, ordini "deciso da Claude, da rivedere"): nessun candidato "da costruire
  domani"; ordine 1) memoria a livelli per host KVM (più forte, "regge con condizioni"), 2) CRA (regge con condizioni,
  più piccolo; passaggio dal triage al backport è decisione di Mirko), 3) Fenvix vs ScaleOps (più debole; segmento RL
  "cade"). Giro 13: "più GPU negli stessi kW" possibile secondo prodotto. CBAM scende a debole (giro 9); recupero
  fatture debole come servizio a percentuale (giro 12). Quattro idee "cadute con prove" (agenti vocali a percentuale,
  rimborsi dazi USA, Fenvix nei rollout RL, aiuti energia micro imprese) — decisione a Mirco. Decisioni per Mirco: quale
  candidato, sì alla prova 1 (spesa), prove 2 e 6, prezzi del pilot. Telemetria gstack lasciata spenta (Claude).
- Numeri (principali):
  - Candidato 1: RAM 61% del costo di un server Infomaniak (DICHIARATO); kernel tarato 1,25-1,59× densità (RIPORTATO,
    Amazon DAOS 25%/37,1% con perdita 0,6-2%/13,66%, Meta TMO 20-32%) contro 2× VMware (DICHIARATO); Azure Coach fino a
    ~26% VM in più (simulazione, RIPORTATO); CPU limite nel 69% dei casi Azure (RIPORTATO); pilot 10 host 3 mesi
    431-5.825 €, poi 25% del valore = 172-2.330 € per host/anno (STIMATO, Q3); mercato UE27 35.700-134.000 host KVM e
    250-380 provider medi (STIMATO, R2, O2); 87 provider UE27 su 423 partner Virtualizor (RIPORTATO); prova 1 circa
    40-185 $/settimana (RIPORTATO, phoenixNAP); J1: ~15.700 $ per host da 1 TB (10.500 con mirror), 31.000-70.000 $ per
    2 TB, può diventare negativo (STIMATO); R1: 3.000-5.000 € di ricavo in più per host (3.067-4.954 py, 3.019-4.888 awk),
    770-1.240 € a noi, ~1 M€ con 1.000 host (STIMATO); M1: 172-3.773 € per host (STIMATO); MEXT 3,99 $/GB/anno prima di
    AMD, ~18% della DRAM evitata (DICHIARATO/STIMATO), ≥ 64 GB e ≥ 8 vCPU; Hostinger 64 GB DDR5 da 300-400 € a >3.000 €,
    30 settimane; OVH DDR5 6×, opzioni RAM +68-652%, CEO prevede 12× nel 2027; Hetzner +99% (DICHIARATO); Hetzner Helsinki
    −15%, Contabo −5-11%; memtierd 50 MB/s → 4,32 scritture complete/giorno su 1 TB vs 3 VMware (STIMATO); TMO ~1 MB/s;
    NVMe Mixed Use +0,2%/+14,3% per TB; sconti piani elastici 13,3% (AWS, Azure), 31% (GCP); Proxmox correzione
    migrazione 11-22 mesi (5 nel caso rapido) (STIMATO, O1_tempi); quota fredda 32% Google, 35% Meta (RIPORTATO); swap
    Linux tetto ~4 GB/s; MGLRU TPC-H 700-2.000 s.
  - Candidato 2: CRA segnalazioni dall'11/9/2026, applicazione 11/12/2027, supporto ≥ 5 anni, multe fino a 15 M€ o 2,5%
    (RIPORTATO, testo legale); ore merge 136-2.816 h/anno per ramo (STIMATO, ipotesi); pilot 3.600-10.800 €, poi 3,6-13,5
    k€ per ramo/anno, 33 k€ con 5 clienti, 132 k€ con 20 (STIMATO, R1); 18.000-40.000 € per BSP/anno, 1.600-9.700 BSP UE,
    200-1.200 Italia, tetto 30-390 M€/anno (STIMATO, K5); Timesys 75.000 $ per 3 schede, in casa 90.000 $ (DICHIARATO,
    2020); CIP 100.000-220.000 $ Gold/Platinum, 20.000 $ per scheda Silver, 9.242 € sotto 100 dipendenti (DICHIARATO);
    freelance mediana 90 €/h; Exein Analyzer 50.000 $/anno, >170 M€ raccolti; Microsoft agenti backport 50-80%; PortGPT
    62%, MigGPT 74%, Kroah-Hartman 2/3 su 60 patch (RIPORTATO); Root/Aikido 70-100 M$ (stima stampa); NXP 6.12.49 con 72
    stable di arretrato, 6.6 112, 6.1.55 139; 11.097 CVE in 12 mesi, 8.097 toccano il BSP, 810-2.430 dopo filtro, 22-65
    senza correzione stable (MISURATO/STIMATO, O3); 6.12 con 61 release in un anno, 1,3% commit in aree NXP; 6.659 patch
    NXP su 4.14.98; LF: 41% conformi entro dic. 2027, 51% aspetta a monte (RIPORTATO); 61% imprese faticano ad assumere.
  - Candidato 3: ScaleOps 4.167 $/mese per unità + 9 $ per eccedenza (DICHIARATO); RL: RAM 3,3-3,7% costo GPU
    (RIPORTATO); Ambar +3/+14% densità, +5,5% vs +16% rallentamento (RIPORTATO); attese modello 15-26% (MISURATO);
    Substrate ripresa ~500 ms, Blaxel pausa ~5 s e ripresa ~25 ms, E2B ~17 s per 4 GiB (STIMATO da 4 s/GiB + 1 s), Fly
    Sprites pausa ~30 s, ripresa 100-500 ms (DICHIARATO).
  - Altri: CBAM Italia 23,02 Mt nel 2025; barre turche 121,52 €/t default, 88-105 €/t risparmiati; 39 software, 9 con
    prezzo 0-2.990 €/anno; a noi 16-21 k€ invece di 79-105 k€ per cliente da 5.000 t (STIMATO); batterie 628 tra 100 kWh
    e 1 MWh per 102 MWh, Enel >85%, commissioni 3-10%, a noi 650-3.240 €/MW/anno, seconda asta MACSE 11.382 €/MWh-anno;
    F-gas Matelex −28% ricariche su 109 supermercati, Axiom >12 M$, HFC −49,5% nel 2027, 17.440 supermercati + 946
    ipermercati, a noi 52-737 €/negozio (basso) e 589-2.227 € (alto), 81 k€/anno per catena di 300 negozi; CONAI 0,8-8 k€
    per PMI; recupero fatture: Texas recuperato 0,00038% (205.475 $ su 54 mld $), errore 0,05%, a noi 0,005-6 k€ per
    cliente mediano in 2 anni; dazi UE 90% preferenze usate, ~31 k€ una volta + 10 k€/anno; GPU: Hopper 460.904 vs
    100.128 GB200/GB300, colocation USA libera 1,2%, Hammerhead 10 M$, a noi 26-306 k$/anno per MW (STIMATO, R3); inquilini
    < 60% dei kW affittati; Olanda 14.000 aziende in attesa, ~35.000 €/anno per sito da 1 MW; micro imprese ~327 €/anno.
  - Conteggi fonti: 2.933 file, 601 non-200 (596 vuoti/bloccati + 5 registri git); ~2.010 pagine lette per intero
    (dichiarato dai ricercatori). Revisioni: memo base 0/1/1/2, 0/0/1/5, 0/0/0/6, 0/0/0/3, 0/0/0/0; giro 8 0/1/2/6,
    0/0/1/4, 0/0/1/5, 0/0/0/3, 0/0/0/1; giro 9 0/0/4/3, 0/0/1/0, 0/0/0/0; giro 10 0/0/1/5, 0/0/1/2, 0/0/0/0; giro 11
    0/0/1/4, 0/0/1/3, 0/0/0/4, 0/0/0/2; giro 12 0/0/2/5, 0/0/1/2, 0/0/0/1, 0/0/1/1, 0/0/0/2; giro 13 0/0/2/1, 0/0/0/1,
    0/0/0/0; sezione 1 consolidata 0/0/2/2, 0/0/1/0, 0/0/0/1, 0/0/0/0.
- Domande aperte: nessun prodotto provato; nessun cliente contattato; prova 1 (nostro controllo vs memtierd e kernel
  tarato, VM in più a pari p99, serve KVM e spesa); prova 2 (backport con agenti su casi pubblici, spesa API); prova 3
  (RAM-tempo nelle attese corte, gratis, non serve sì); prova 4 (tipo ScaleOps vs segnali); prova 5 (domande a 3-5
  provider, serve sì); prova 6 (stable 6.12.121 su NXP lf-6.12.49, gratis, serve sì); se la CPU dell'host regge le VM
  in più; pagine Sangfor bloccate; arrivare prima di Red Hat; ore vere di un merge; EPA vs Italia sul rilevamento
  indiretto F-gas; fonti NAND in contraddizione (TrendForce vs Phison).
- Collegamenti: `docs/ricerca-idee/registro.md`, `strumenti/prendi.py`, schede `temi/A-memoria.md`, `J1`, `K2`, `M1-M5`,
  `N1-N3`, `O1-O3`, `P1-P3`, `Q1-Q3`, `R1-R3`, `F-oltre-infra.md`, `I5-cra-vex.md`, `K5-cra-mercato.md`, `G1-G4`, `I1`,
  `J5`, `K4`, `K3`, `L1`, `I2`, `K1`, `I3`, `I4`, `J2`, `J3`, `J4`; calcoli `R1_vm_in_piu.*`, `M1_ricavo_host.*`,
  `J1_valore_gb.out`, `O1_tempi`, `O2_provider_medi`, `O3_cve_date.meta`, `Q3_prezzi`, `R1_cra_stable`, `R1_cra_prezzi`,
  `R2_host_kvm`, `R3_kw_gpu`, `M3_in_casa.py`; `lab/exp8-tracce/RISULTATI.md`.

---

Conteggio: 13 file LEGGI letti per intero su 13; 0 file DATI catalogati su 0; non letti: nessuno.
