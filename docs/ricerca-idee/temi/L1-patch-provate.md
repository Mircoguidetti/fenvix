# L1 — Attacco al candidato K3-A ("patch provate su una copia con traffico vero") — 13/12/2026 sera

**Letti per intero (25 nuovi):** L1001 (Rimo3 Patch360), L1003 (Rimo3 contro concorrenti), L1004 (Speedscale, Spring Boot),
L1005 (Speedscale home e prezzi), L1008 (CyDeploy, CB Insights), L1009 (CyDeploy, ZoomInfo), L1010 (Rimo3 per CIO),
L1011 (Speedscale $9M), L1013 (Microsoft Test Base), L1016 (Juriba), L1018 (IDC/Canonical 6 ore), L1020 (KPMG, test
con dati veri e DORA), L1023 (DATPROF DORA), L1025 (RackN Mythos), L1027 (Tanium+ServiceNow 2026), L1029 (Action1,
"freni"), L1032 (Keploy), L1033 (GoReplay prezzi), L1034 (Zerto test failover, manuale), L1035 (Harness verifica),
L1037 (HyperTest), L1038 (Harness, banca e Mythos), L1039 (Speedscale fintech), L1040 (Speedscale clienti), L1041 (Rimo3 CBI).
**Riletti per intero dalla scheda K3:** K3036 (Reclaim), K3043 (CyDeploy), K3055 (BofA), K3072 (TechTarget 600 CVE).
**Letti in parte:** L1030 (RTS DORA 2024/1774: articoli 8, 15, 16 e 17, non i 19.000 parole intere).
**Totale letti per intero: 29** (25 nuovi + 4 K3).
**Bloccate:** L1002 (Rimo3, 404), L1006 e K3044 (pagina Zerto "patch testing", errore HTTP/2), L1007 (Zerto, 403),
L1012 e L1014 (GitHub Keploy/Diffy, 403), L1021 (Redgate, 404), L1026 (Protiviti, 403), L1028 e L1031 (Action1, 403),
L1036 (Zerto test-dev, errore). Scaricate ma **non lette** (tempo finito): L1015, L1017, L1019, L1022, L1024.
**Ricerche WebSearch usate:** 22 su 35. Calcolo: `calcoli/L1_ore_patch.py`.

**Cosa vendiamo e a chi (una riga, dalla scheda K3-A):** a banche e loro fornitori, un programma che per ogni patch
copia i server toccati, installa la patch sulla copia, ci fa passare il traffico vero registrato, confronta i risultati
e solo se è uguale installa a ondate con ritorno indietro; pilot fisso, poi percentuale delle ore di test risparmiate.

---

## 1. Chi lo vende già (concorrenti che K3 non aveva visto)

| Chi | Cosa fa davvero (pagina letta) | Su cosa | Soldi / prezzo |
|---|---|---|---|
| **Speedscale** | Registra il traffico di produzione, "captured once with sensitive fields masked", lo ripete contro ogni modifica, confronta le risposte e dà "a ready or not ready call" [fonte: L1005]. Caso d'uso letto: aggiornamento di Spring Boot = patch di librerie, "record production traffic on your current Spring Boot version, replay it against the upgraded build" [fonte: L1004]. Le dipendenze esterne sono finte, servite dalle registrazioni ("HTTP, gRPC, Postgres, MySQL, and Redis, served from recordings") [fonte: L1005]. Opzione "bring your own cloud": "No data is reported back to Speedscale" [fonte: L1005]. | App su **Kubernetes**, modifiche del codice e delle librerie; clienti letti: IHG, Navitaire, Cimpress, Nylas, Underdog; **nessuna banca** tra i clienti elencati [fonte: L1040] | $9M pre-seed+seed (2023) [fonte: L1011]; "$0.01 per MB ingested, or $0.01 per GB RAM with BYOC"; piano gestito "per service plus usage" [fonte: L1005] |
| **Keploy** | Open source Apache 2.0, "captures real API calls — along with their database queries and downstream dependencies — and converts them into deterministic regression tests", 17.000+ stelle [fonte: L1032] | Sviluppatori, codice | $1,3M seed 2022; Pro $24/utente/mese [fonte: L1032] |
| **GoReplay** | Cattura e ripete traffico HTTP; versione open source gratis | HTTP | PRO $2.950/anno [fonte: L1033] |
| **HyperTest** | "auto-generating integration tests using the client's network traffic" [fonte: L1037] | API | $1,5M seed [fonte: L1037] |
| **Rimo3 Patch360** | Prova le patch delle **app Windows** "against your specific custom environment" con "patented intelligent smoke testing" (avvia l'app e controlla che funzioni) [fonte: L1001, L1010] | **Desktop/VDI Windows**, consegna a Intune | Soldi raccolti: non trovati (CBI senza cifra) [fonte: L1041] |
| **Juriba App Readiness** | "smoke tests in virtual environments" su app Windows prima del rilascio, integra vCenter e Azure [fonte: L1016] | Desktop Windows | Non trovati |
| **Microsoft Test Base** | Provava le app contro le patch mensili di Windows, anche 3 settimane prima del Patch Tuesday; **chiuso il 31/05/2024** [fonte: L1013] | App Windows | Era di Microsoft |
| **CyDeploy** | "creates a virtual image of a system and applies the security updates to that image, then operates as a functional tester" [fonte: L1008]; script di test scritti da sysadmin dopo registrazione dello schermo [fonte: K3043] | Server "Tier 1" [fonte: K3043] | **$1,3M** in un round, marzo 2023 [fonte: L1009] |
| **Harness** (CD + "AI Verification") | Rilascio canary in produzione, confronto con le metriche di prima, "automatic rollback"; approva da sola la richiesta di cambio in ServiceNow per le patch standard [fonte: L1035, L1038] | Microservizi, codice proprio | Non letto il prezzo |
| **Tanium + ServiceNow** | Patch "autonome" di sistema operativo e terze parti, eseguite "through approved change processes without manual intervention" [fonte: L1027] | Endpoint e server | Grandi aziende |
| **Action1 / Ivanti / Autopatch** | Anelli di rilascio con criteri per andare avanti o fermarsi [fonte: L1029] | Endpoint | Action1 gratis fino a 200 endpoint [fonte: L1029] |
| **Zerto** | Il manuale letto descrive il "test failover": copie delle VM nel sito di ripristino su volumi di prova, mentre la produzione resta protetta [fonte: L1034]. La pagina "patch testing" resta **bloccata**: non so se ci aggiunge traffico o confronti. | VM VMware/Hyper-V | — |

**Risposta (1): qualcuno prova già le patch sul vero, su copie, con traffico registrato?**
- **Sì, per il codice e le librerie su Kubernetes:** Speedscale fa esattamente "registra produzione → ripeti sulla
  versione aggiornata → confronta → pronto/non pronto", con dati mascherati [fonte: L1004, L1005]. Keploy, GoReplay,
  HyperTest fanno pezzi dello stesso [fonte: L1032, L1033, L1037]. Questo toglie la "novità" del metodo.
- **Sì, per le app desktop Windows, ma senza traffico:** Rimo3 e Juriba provano su VM con smoke test [fonte: L1001, L1016].
- **Per server Linux/Windows di banca (VM, patch di sistema operativo, middleware, software di fornitori) con traffico
  registrato: non ho trovato nessuno** in 22 ricerche e 29 pagine. CyDeploy è il più vicino ma usa script scritti da
  persone, non traffico, e ha raccolto $1,3M [fonte: K3043, L1009]. Zerto fa la copia ma (dalle pagine lette) non il
  traffico né il confronto [fonte: L1034].

## 2. Perché le banche non lo fanno già (e perché i concorrenti non ci vanno)

1. **Dati personali nel traffico registrato — ostacolo scritto nella legge.** RTS DORA 2024/1774, art. 16(5):
   "non-production environments only store anonymised, pseudonymised, or randomised production data"; eccezione 16(6):
   solo "for specific testing occasions, for limited periods of time, and following the approval" [fonte: L1030].
   KPMG: per GDPR (sentenza C-77/21) copiare dati veri nei test è "Weiterverarbeitung" e va giustificato; il lavoro di
   anonimizzazione tocca "über hundert Anwendungen" e "mehr als eine Million Felder" [fonte: L1020]. **Conseguenza:**
   il traffico vero registrato, messo su una copia, è un ambiente non di produzione con dati veri → va mascherato
   (come fa Speedscale [fonte: L1005]) o la copia deve stare **dentro** il perimetro di produzione con la stessa
   protezione [deduzione]. Non uccide l'idea, ma è lavoro pesante e la ragione principale per cui non è già ovvio.
2. **Il mercato sceglie un'altra strada: provare in produzione a piccoli passi.** Action1: "no lab can reproduce every
   combination ... a better approach is to make controlled production deployment part of the validation process"
   [fonte: L1029]. La banca del caso Harness usa canary + rollback automatico in produzione, non copie [fonte: L1038].
   DORA permette i test in produzione solo come eccezione approvata (art. 8) [fonte: L1030], ma il rilascio a ondate di
   una modifica approvata è normale cambio, non "test" [deduzione].
3. **I sistemi esterni.** Una copia che ripete traffico vero chiamerebbe pagamenti, SWIFT, fornitori: bisogna fingere
   le risposte. Speedscale lo fa servendo le dipendenze dalle registrazioni, ma avverte che "Mocked TLS responses do
   not validate negotiation with the actual provider" e che la prova copre "only the captured inputs" [fonte: L1004].
4. **Perché Speedscale non va sulle patch di server di banca?** Non trovato scritto. Prove indirette: i suoi clienti
   sono retail, viaggi, SaaS [fonte: L1040]; il prodotto chiede Kubernetes, agent Java, riavvio dei pod [fonte: L1004];
   ha raccolto solo $9M [fonte: L1011]. [deduzione] Il "record & replay" come strumento per sviluppatori è un mercato
   piccolo (Keploy $1,3M, HyperTest $1,5M, GoReplay $2.950/anno): **questo è un segnale contro**: chi fa la tecnica
   da anni non ha trovato tanti soldi. Il nostro argomento deve essere che i soldi sono sul **lato patch di sicurezza
   in banca dopo Mythos** (BofA +1.000 contractor [fonte: K3055]), non sul lato "test per sviluppatori".

## 3. Chi firma e quanto costa oggi

- **Numero pubblico più forte trovato:** una banca con "over 1,000 microservices": patch e aggiornamenti costavano
  "five days of effort per service, every two weeks"; dopo l'automazione "Half a million hours of manual toil have been
  eradicated", tempo da 5 giorni a "under two hours" [fonte: L1038, numeri del venditore Harness]. Calcolo
  (`calcoli/L1_ore_patch.py`, due modi identici): 5 × 8 × 1.000 × 26 = **1.040.000 ore/anno** prima; 500.000 ore =
  48% (non è chiaro se le 500.000 ore sono per anno o in totale). A 60-100 €/h [ipotesi] = 30-50 M€; il 20% = 6-10 M€.
  Ordine di grandezza enorme, ma **quella banca l'ha già risolto con Harness**, e con microservizi in Kubernetes.
- IDC/Canonical: "Seven in 10 organizations spend over 6 hours per week on patching" (500 aziende >250 dipendenti)
  [fonte: L1018]: numero piccolo per azienda media.
- BofA: 3.000 persone + 1.000 contractor sulle patch [fonte: K3055].
- **Chi firma:** nel caso Harness il "platform engineering team" e i CIO [fonte: L1038]; DORA art. 17 vuole che chi
  approva sia indipendente da chi fa la modifica e che ci siano procedure di ritorno indietro [fonte: L1030] → il
  responsabile del cambio IT/CIO, con il rischio ICT che controlla [deduzione].
- **Quanto spende una banca media per testare le patch dei server:** ancora **non trovato** come cifra pubblica.

## 4. Difendibile contro "lo rifaccio con Claude e open source"?

**Debole sulla tecnica pura:** Keploy (open source, eBPF, registra anche le query del database) e GoReplay danno già
cattura e ripetizione gratis [fonte: L1032, L1033]; Zerto/VMware danno la copia. Una banca con Claude può incollarli.
**Cosa non si copia facilmente** [deduzione]: (a) mascheramento del traffico conforme a DORA 16(5) con la traccia per
l'audit; (b) confronto "rumoroso" (orari, ID casuali) tarato per protocolli di banca (ISO 8583, ISO 20022, MQ), non solo
HTTP; (c) finte dei sistemi esterni di banca; (d) l'archivio condiviso "quale patch ha rotto cosa" tra clienti.
Nessuno di questi è provato: sono ipotesi da testare.

## 5. Domande da investitore

- **Perché noi e non Speedscale?** Speedscale è per il codice su Kubernetes [fonte: L1004]. Noi per le patch di
  sistemi che **non** si possono provare in canary: server di VM con stato, software di fornitori (core banking,
  middleware), dove la banca non ha il codice [deduzione]. **Perché noi e non Harness/Tanium?** Loro provano in
  produzione e tornano indietro dopo il danno [fonte: L1035, L1038]; per i sistemi dove un errore anche su una parte
  dei clienti non è accettabile, la prova va fatta prima [deduzione].
- **Metodo diverso (stile Olix):** non "testare più in fretta" ma **sostituire la firma umana del CAB con una prova
  registrata**: la banca di Harness auto-approva solo le patch "with a healthy deployment history" [fonte: L1038]; noi
  daremmo quella storia anche alla prima installazione, con la prova sul traffico vero come allegato della richiesta di
  cambio DORA art. 17 [deduzione].
- **Rischio che l'investitore vedrà:** la tecnica esiste da anni e ha raccolto poco (sopra); serve accesso profondo.

## 6. Cosa va testato (gratis, prima di parlare con un cliente)

1. Con Keploy/GoReplay (open source) su 2-3 pile (web + Postgres), ripetere 10-20 aggiornamenti reali che hanno rotto
   qualcosa: quante rotture trovate, quanti falsi allarmi, tempo per patch.
2. Una patch di **sistema operativo** (non di libreria) su una copia di VM: il traffico ripetuto la scopre? Qui
   Speedscale non arriva: è il punto da dimostrare.
3. Mascheramento: quanto del traffico di un'app tipo si può mascherare senza rompere il confronto.
4. Costo della copia in RAM (riuso dei risultati Fenvix sulla memoria condivisa tra copie).

## 7. Verdetto: **regge con condizioni**

Non cade: per server di banca con patch di sistema e software di fornitori non ho trovato chi prova con traffico
registrato; la spesa c'è (BofA [fonte: K3055]; banca Harness ~1 M ore/anno [fonte: L1038, calcolo]); DORA chiede
test e ritorno indietro per ogni cambio [fonte: L1030]. **Condizioni:**
1. **Il metodo non è nuovo** (Speedscale, Keploy): il valore deve stare nel segmento (patch di sistemi senza codice,
   in VM, in banca) e nel mascheramento conforme DORA, non nella "ripetizione del traffico".
2. **Dati personali:** senza mascheramento affidabile o copia dentro il perimetro di produzione, la banca non può
   usarlo (RTS 16(5)) [fonte: L1030, L1020].
3. **Va battuto il canary in produzione** (Harness, Action1): bisogna mostrare su quali sistemi il canary non basta.
4. **Segnale contro da chiarire:** il record & replay ha raccolto poco in 6 anni ($1,3-9M). Va capito se è perché il
   lato sviluppatori paga poco (e il lato patch di banca è diverso) o perché la tecnica dà troppi falsi allarmi.

## Cosa non ho potuto verificare

- Cosa fa davvero la pagina Zerto "patch testing" (bloccata due volte); soldi di Rimo3 e Juriba; se Speedscale ha
  clienti banca (non elencati) e perché non va sulle patch di sistema (nessuna fonte lo dice).
- Gremlin, Delphix (L1022 scaricata, non letta), Autopatch (L1019 scaricata, non letta), VMware/Nutanix sandbox,
  LaunchDarkly: non letti per tempo.
- Se le 500.000 ore della banca Harness sono per anno o totali; il costo orario è un'ipotesi.
- Costo del test delle patch in una banca media: nessuna cifra pubblica trovata.
