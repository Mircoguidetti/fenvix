# Z6 – Sandbox ed esecuzione per agenti AI (giro Z, secondo passaggio, 14/12/2026)

Ricercatore: istanza di Claude, prefisso Z6. Regole: `istruzioni-giroZ-nuovo-filtro.md` (nuovo filtro di Mirko),
`istruzioni-ricercatori.md`. Scheda del primo passaggio riletta: `temi/Z4-strumenti-sviluppo-agenti.md` §4. Escluso:
risparmio RAM delle sandbox (già fatto altrove: memo `concorrenti-microvm.md`, `microvm-fenvixd.md`, schede G2, K4).

**Cosa vendiamo e a chi (una riga, vale per ogni numero di mercato):** un servizio di sandbox per agenti AI (macchine
isolate dove gira il codice scritto dagli agenti), venduto a team che oggi pagano già E2B, Daytona o Modal o che se lo
fanno in casa. Ogni numero fuori da questa riga non conta.

## Pagine

**Lette per intero, nuove (45):** Z6001, Z6002, Z6003, Z6004, Z6005, Z6006, Z6007, Z6008, Z6009, Z6010, Z6012, Z6013,
Z6014, Z6015, Z6016, Z6017, Z6018, Z6019, Z6020, Z6021, Z6022, Z6024, Z6025, Z6026, Z6027, Z6028, Z6030, Z6031, Z6032,
Z6033, Z6035, Z6036, Z6038, Z6039, Z6040, Z6042, Z6043, Z6044, Z6045, Z6046, Z6047, Z6048, Z6049, Z6050, Z6052.
Nota onesta sul metodo: per molte pagine ho letto il file con un filtro che nascondeva le righe molto corte (voci di
menu, pezzi di codice spezzati parola per parola, liste di paesi); il testo vero è stato letto tutto. Z6026 (Contrary,
Browserbase) ha numeri tolti dal testo (erano dentro link): usata solo per fatti scritti per intero. Z6028 (Futurum) è
dichiarata dalla stessa pagina "written by a commercial general-purpose language model" [Z6028 r.342]: i suoi numeri li
uso solo dove li conferma un'altra fonte.

**Rilette, già salvate da altri:** G2022 (Daytona, ARR Club, per intero), G2005 (E2B 120 M$, per intero), G2008 (Modal e
Lovable, per intero), G2006 (Sacra E2B: pagina dietro login, niente contenuto utile).

**Scaricata ma non letta (non usata):** Z6034 (storia di Browserbase, 10.389 parole).

**Bloccate (6):** Z6011 (The New Stack, Perplexity, 403), Z6023 (SD Times, Coder, 403), Z6029 (Let's Data Science, Modal,
403), Z6037 (VentureBeat, Northflank, 429), Z6041 (Scaleway news, 403), Z6051 (heise, 403).

**Ricerche WebSearch usate:** 21 su 40. **Calcoli:** `calcoli/Z6_calcoli.py` → `Z6_calcoli.out`, rifatti in modo
indipendente in `calcoli/Z6_calcoli.awk` → `Z6_calcoli_awk.out` (stessi numeri).

## Risposta breve

**Il prodotto da copiare (la sandbox gestita per agenti) passa i punti 1, 2 e in buona parte il 3 del nuovo filtro.**
Fa soldi veri (E2B 120 M$ di ricavi annualizzati, dichiarati; Daytona 100 M$, proiezione; Modal oltre 100 M$ dalle sole
sandbox, dichiarato), il prodotto vero ha richiesto 2-3 anni ai leader, e chi se lo fa in casa ci mette 5-6 ingegneri
(1,2-1,6 M$ l'anno). **Nessun angolo però passa il punto 4 in pieno:** ogni angolo che ho guardato ha già dentro almeno
un nome grosso, e spesso un gigante che lo dà gratis (AWS, Microsoft, NVIDIA con Red Hat, Mistral).

**L'angolo meno coperto, debole:** sandbox installata e gestita dentro il centro dati del cliente europeo (banca,
assicurazione, PA), senza dipendere da un'azienda USA e anche staccata da internet. Dentro ci sono già Northflank
(inglese, piano di controllo installabile dal cliente), VirtusLab Visdom (polacca, per banche, piattaforma più ampia),
NVIDIA OpenShell gratis con Red Hat (in prova da BBVA e Santander), E2B (versione "private cloud" in sviluppo), Mistral
(sandbox sul suo cloud e installazione self-hosted). Che una banca europea paghi per questo pezzo da solo **non è
provato**, e c'è una prova contraria (Monzo se l'è fatto in casa in 3 settimane).

---

## 1. Il prodotto da copiare: sandbox gestita per agenti (E2B, Daytona, Modal)

**Cosa vendiamo e a chi:** macchine isolate (microVM) che un agente crea con un'API per far girare codice, pagate a
secondi, a chi costruisce agenti.

### Punto 1 – Il mercato paga (ricavi dimostrati)

- **E2B:** "reached $120M in annualized revenue at the end of October 2026, up from $16M at the end of 2025"; circa 8,5
  M$ a fine ottobre 2025 [Z6047 r.79-80]; "roughly $120 million in annualised recurring revenue in October, up 15x from
  $8 million a year earlier" [G2005 r.34]. Numero dell'azienda, non verificabile. Crescita: x14,1 in 12 mesi
  [`Z6_calcoli.out` §2]. 94 delle Fortune 100 iscritte [Z6001 r.15] (Sacra avverte: "Registrations do not establish
  paid enterprise deployments" [Z6047 r.98]). Clienti nominati: Genspark, Hugging Face, Manus, Lindy, Groq, Gumloop,
  Rogo [Z6001 r.18]; Rogo usa "10,000 to 15,000 concurrent sandboxes for agents serving financial institutions" [Z6001
  r.63]. Raccolti 21 M$ di serie A (luglio 2025) [Z6007 r.22].
- **Daytona:** 100 M$ di run-rate, "first shown as a projected run rate" [G2022 r.29]; il fondatore: "I knew it was a
  projection" [G2022 r.105]. Clienti: Meta, Cohere, Snorkel, Writer, Clay, n8n... [G2022
  r.51-52]. 91 M$ raccolti, valutazione 1 miliardo [G2022 r.47-49].
- **Modal:** "surpassing $300 million in annualized revenue" (maggio 2026) e "Sandboxes already drive more than a third
  of our revenue" [Z6027 r.99, r.153] → oltre 100 M$ dalle sandbox a maggio [`Z6_calcoli.out` §1]. A ottobre la pagina
  Futurum (scritta da un LLM) dice 300 M$ dalle sole sandbox [Z6028 r.265]; lo dice anche Dealroom citando Modal
  ("$300M run rate product just on its own") [G2005 r.38].
- Somma delle tre: circa 520 M$ di run-rate [`Z6_calcoli.out` §1; G2022 r.116 dice "on the order of $500M"].
- **Chi è fallito:** Runloop "is winding down its services", assistenza ai clienti fino al 13/11/2026 [Z6025 r.111,
  r.588]. Aveva anche "Deploy to VPC" [Z6025 r.494]. Deno Sandbox chiusa ai nuovi clienti [G2022 r.134].

### Punto 2 – Il prodotto vero richiede mesi o anni

- **E2B:** nata nel 2023 [Z6047 r.92]; "the first billion [sandbox] took about three years, while the most recent
  billion arrived in roughly a month" [G2005 r.22]. Ancora oggi mancano pezzi: SSO/SCIM incluse, "RBAC is planned"
  [Z6001 r.60]; la versione "Private cloud" (tutto dentro il cliente) è "in development" [Z6001 r.39-41; Z6047 r.180].
- **Modal:** "In 2023 ... we built Sandboxes ... It took two years for the explosion to happen" [Z6027 r.113]; "We've
  spent the last five years going very deep on technology, including building our own storage and compute layer"
  [Z6027 r.145].
- **Daytona:** il rifacimento è durato 75 giorni (primo passaggio, Z4), ma da lì ai 100 M$ sono passati 17,8 mesi e
  dalla nascita dell'azienda 37,3 mesi [`Z6_calcoli.out` §3; G2022 r.56-57, r.29]. In mezzo: 4 falle di classe "escape"
  in 24 mesi, un IDOR tra organizzazioni, e la chiusura del codice nel giugno 2026 [G2022 r.137]. Un prodotto di
  isolamento si indurisce nel tempo, a colpi di incidenti.
- **Cosa manca ai cloni gratis:** E2B Embed (Apache-2.0) è "a single-machine product; if you need to scale across
  machines ... that is BYOC" [Z6002 r.37]; Daytona open source archiviato e senza più correzioni [Z6003 r.107-108];
  OpenShell di NVIDIA è il runtime della singola sandbox, non l'orchestrazione [Z6019 r.253-256]. Quello che i clienti
  pagano è scala (Modal fino a un milione di sandbox in parallelo [Z6028 r.265], Northflank 100.000 in 24 secondi
  [Z6046 r.90]), pausa con memoria, fork, certificazioni (SOC 2 Type II richiede 6-15 mesi [Z6008 r.221]).
- **Esito punto 2: passa.**

### Punto 3 – Il cliente non se lo fa in casa (la manutenzione pesa)

Prove a favore (comprano):
- **StackAI:** "We built our own code sandbox VM, and it neither scaled well nor had all the features we needed. We
  couldn't afford the time ... for 5-6 of our platform engineers to build and maintain the infrastructure" [Z6024 r.29].
  A stipendi medi: 1,18-1,59 M$ l'anno [`Z6_calcoli.out` §4]. Con gli stessi soldi si pagano 1.600-2.200 sandbox
  sempre accese al listino E2B [`Z6_calcoli.out` §4].
- **Writer:** "built its own sandbox platform on AWS Fargate until it passed 20,000 sandboxes a day and running it
  'turned into a full-time job'" [G2022 r.110].
- **Lovable:** aveva provato in casa su AWS e Kubernetes, poi Modal: "from 15,000 lines of sandbox orchestration code
  ... to just 700 lines" [G2008 r.110, r.118] (-95,3% [`Z6_calcoli.out` §4]).
- **Ramp:** si è costruito l'agente (Inspect, 75% delle PR) ma la sandbox la compra: "Modal sandboxes" [Z6045 r.50,
  r.60].

Prove contrarie (se lo fanno, o se ne vanno):
- **Sierra** se l'è fatto in casa perché i fornitori avevano limiti ("strict limits on how much time a sandbox could
  live") e per non aggiungere "a third party vendor that handled customer data" [Z6009 r.56-62].
- **Monzo (banca):** agente e sandbox in casa, "around three weeks" per il primo prodotto, container nel proprio
  ambiente, per avere "full control" [Z6043 r.88, r.93-94].
- **Profound:** lasciato un fornitore di sandbox per AWS Lambda MicroVMs (rete interna, isolamento), cambio "in a couple
  of weeks", e ora pensa di gestirsi le sandbox da solo per i limiti di quota di AWS [Z6010 r.112, r.121, r.149].
- **Cortex** e l'azienda di Ry Walker si sono fatti le sandbox su bare metal [Z6013 r.11; Z6014 r.25].
- Lo dice anche un venditore: costruire conviene con requisiti "air-gapped or sovereign ... that no managed vendor
  supports today" o a scala enorme [Z6008 r.238-239].

**Esito punto 3: passa in parte.** Le aziende medie comprano (la manutenzione pesa: 5-6 persone, 15.000 righe); le
grandi o quelle con dati delicati se lo fanno o vanno sul loro cloud.

### Punto 4 – Angoli serviti male, con chi c'è dentro

Vedi sezioni 2-8. Riassunto: nessun angolo vuoto.

---

## 2. Angolo: sandbox nel cloud del cliente (BYOC)

**Cosa vendiamo e a chi:** sandbox che girano nell'account AWS/GCP/Azure del cliente, gestite da noi.

Chi c'è dentro, con numeri:
- **E2B BYOC** su AWS, GCP e Azure, "E2B provisions, monitors, and operates the cluster" [Z6001 r.34-38]; a febbraio era
  solo AWS [Z6003 r.48], a dicembre tre cloud [Z6002 r.18-20].
- **Northflank**: BYOC self-serve su GCP, AWS, Azure, Civo, Oracle, CoreWeave, Nebius, più cluster Kubernetes esistenti
  (BYOK) [Z6004 r.36, r.123-126]; 24,9 M$ raccolti, oltre 80.000 sviluppatori, in produzione dal 2021 [Z6038 r.70,
  r.75; Z6003 r.44]. Ricavi non pubblici.
- **Daytona**: runner nel cloud del cliente, piano di controllo suo [Z6018 r.102-104].
- **I cloud stessi**, gratis o quasi: AWS Lambda MicroVMs (22/6/2026, Firecracker, fino a 8 ore) [Z6015 r.181-183,
  r.235]; AWS Nitro Sandboxes "at no extra charge" [G2022 r.135]; Azure, Google, Vercel, Cloudflare [G2022 r.131].
  Profound è passato proprio da un fornitore di sandbox ad AWS per questo [Z6010 r.112, r.121].
- Runloop aveva "Deploy to VPC" ed è chiusa [Z6025 r.494, r.588].

**Esito: non passa.** L'angolo è pieno e i cloud lo danno dentro la bolletta che il cliente paga già.

## 3. Angolo: dentro il centro dati del cliente, anche staccato da internet (settori regolati)

**Cosa vendiamo e a chi:** sandbox installate su server o OpenShift/VMware del cliente (banche, assicurazioni, PA,
difesa), che funzionano senza internet, aggiornate e gestite da noi.

Chi c'è dentro:
- **Northflank**: "Enterprise forward-deployed control plane runs inside your infrastructure" e supporta ambienti
  "air-gapped" [Z6046 r.86, r.223]; on-prem e bare metal [Z6018 r.56-57]. Unico che lo fa con orchestrazione gestita,
  dice Northflank stesso [Z6018 r.110] (fonte di parte).
- **E2B**: "Private cloud (in development) ... Best for air-gapped, sovereign, and on-prem networks. Design partners
  welcome" [Z6001 r.39-41]. Oggi c'è E2B Embed, un nodo solo [Z6001 r.42-47].
- **Daytona**: no, il piano di controllo resta suo e il codice è chiuso [Z6018 r.104].
- **NVIDIA OpenShell** (gratis, open source) [Z6036 r.49-51], con "Leading banks — including Europe's BBVA and Santander
  — ... to explore" [Z6035 r.126-128]; oltre 100 organizzazioni, tra cui JPMorgan Chase [Z6036 r.44]. **Red Hat** lo
  porta su OpenShift ("The engineering work to productize them is underway") [Z6019 r.318-324]: Red Hat è già dentro
  le banche e la PA.
- **VirtusLab Visdom** (polacca): piattaforma per banche "self-hosted ... no vendor-operated control plane ...
  air-gapped", agenti in "isolated Kubernetes Jobs", con DORA [Z6044 r.63-64, r.72-74, r.78]. Fa molto di più della
  sandbox (review, audit, contesto).
- **Cosmonic** (USA, WebAssembly): per governo USA, "classified and disconnected environments", abbonamento annuale "per
  site of up to 250 servers" via Carahsoft [Z6020 r.391, r.404]. Non esegue Linux qualunque (sandbox WebAssembly)
  [Z6020 r.390].
- **Anthropic** sposta il lavoro sul cliente: con le sandbox self-hosted "You harden the sandbox image, control network
  egress, store and rotate the environment key, and isolate sessions from each other" [Z6040 r.70]; le guide ufficiali
  elencano 11 fornitori (AWS Lambda MicroVMs, Blaxel, Cloudflare, Daytona, E2B, Fly.io, GKE, Modal, Namespace,
  Superserve, Vercel) [Z6039 r.471-483], nessuno europeo [deduzione dai nomi; Blaxel è "Blaxel, Inc." Z6008 r.374].

Punti del filtro per questo angolo:
1. Il mercato paga: per il prodotto sì (sezione 1); **per l'angolo nessun numero**. Northflank e VirtusLab non danno
   ricavi; Cosmonic vende al governo USA (cifre non pubbliche).
2. Mesi o anni: sì, e più che nel cloud: senza internet bisogna portare aggiornamenti firmati, immagini, patch del
   kernel dentro il centro dati [Z6018 r.41-52; Z6044 r.72]. Il venditore stima 4.000 CVE del kernel in un anno
   [Z6008 r.196] (numero di SUSE citato da Blaxel).
3. In casa: **la banca tende a farselo** (Monzo [Z6043 r.93-94]); Sierra per non avere fornitori che toccano i dati
   [Z6009 r.62]. A favore del comprare: StackAI (che vende a banche, difesa, sanità) ha comprato [Z6024 r.34].
4. Angolo servito male: in parte. È servito male da E2B (in sviluppo) e da Daytona (no); è servito da Northflank (UK) e
   in arrivo da Red Hat con OpenShell gratis.

**Esito: candidato debole.** Il motivo per essere scelti sarebbe "europeo, installato da te, aggiornato da noi, con
SDK compatibile E2B" (E2B è il più usato [Z6001 r.14]), ma Northflank lo fa già e Red Hat arriva con un prodotto gratis
dentro un contratto che la banca ha già.

## 4. Angolo: sandbox gestita da un'azienda europea (fuori dal CLOUD Act)

**Cosa vendiamo e a chi:** sandbox gestita come E2B, ma con società, server e contratto tutti in UE, per aziende UE che
non vogliono un fornitore USA.

Chi c'è dentro:
- **orkestr** (Romania): beta privata dal 19/5/2026, server in Germania e Finlandia, "EU hosting ... on every plan", niente
  GPU, prezzi non pubblici, "first ten design partners" [Z6006 r.46-48, r.181-191; Z6005 r.148, r.158]. Nessun ricavo
  noto.
- **Mistral** (ricavi annuali ricorrenti oltre 400 M$ [Z6021 r.103]) ha comprato Koyeb (Parigi, 13 dipendenti) che
  vende "Koyeb Sandboxes" [Z6021 r.91; Z6048 r.16; Z6022 r.57]; la documentazione di Mistral ha già una "Mistral
  sandbox": un container Linux per sessione su Mistral Cloud, e un'installazione self-hosted [Z6049 r.437-442, r.591].
- **E2B** ha una regione UE, ma la società è USA (FoundryLabs, Delaware) e gira su Google Cloud [Z6001 r.30; Z6005
  r.156-157].
- **AWS** Lambda MicroVMs anche in Irlanda [Z6015 r.238]; AWS WorkSpaces per agenti a Francoforte e Parigi [Z6032 r.229].

Disponibilità a pagare: spesa europea per il cloud "sovrano" 6,9 G$ nel 2025, oltre il triplo al 2027 (Gartner via The
Register) [Z6052 r.102-106; `Z6_calcoli.out` §6]; le aziende pagherebbero in media il 13% in più per tecnologia
sovrana (GSMA, solo titolo, rapporto a pagamento) [Z6050 r.94]. Gartner però dice che i clienti europei spostano solo i
lavori nuovi [Z6052 r.138-139]. Nessun dato su sandbox per agenti.

**Esito: debole.** Il bisogno è scritto solo da chi vende (orkestr), e dentro c'è Mistral, che ha già i clienti
europei e i modelli. Con +13% il prezzo E2B resta 3,4 volte quello di Northflank [`Z6_calcoli.out` §6].

## 5. Angolo: Windows e macOS per agenti che usano il computer

Chi c'è dentro: **Daytona** (Windows dal 7/7/2026 per tutti i clienti [Z6030 r.14, r.29, r.43], macOS dal novembre 2026
su Mac mini [G2022 r.108]); **Microsoft** Windows 365 for Agents (anteprima, solo USA) [Z6031 r.37]; **AWS** WorkSpaces per
agenti "at no additional cost", anche in regioni UE [Z6032 r.229]; **Cua** (YC, open source, macOS su Apple Silicon)
[Z6017 r.41-42, r.64]; E2B Desktop (Linux) [Z6047 r.117]. **Esito: non passa.** Il padrone del sistema operativo
(Microsoft) e AWS sono dentro, AWS senza costi in più.

## 6. Angolo: GPU nelle sandbox

Chi c'è dentro: Modal (piattaforma GPU, oltre 1 G$ di run-rate [Z6028 r.258]), Daytona ("Linux, Windows, macOS, GPU"
[G2022 r.38]), Northflank (H100 a 2,74 $/ora [Z6046 r.96]), Koyeb/Mistral [Z6022 r.35-46]. E2B non ha GPU [G2022 r.135].
**Esito: non passa.** Servito da chi ha già le GPU; noi non abbiamo hardware.

## 7. Angolo: lavori lunghi (giorni, settimane)

Limiti: AWS Lambda MicroVMs 8 ore [Z6015 r.235], E2B Pro 24 ore e Base 1 ora [Z6003 r.128]. Un lavoro di 11 giorni
(esempio citato da Cortex [Z6013 r.37]) supera 33 volte il limite AWS [`Z6_calcoli.out` §7]. Sierra se l'è costruita in
casa anche per questo [Z6009 r.56-57]. Ma è già servito: Northflank "No forced time limits" [Z6003 r.87], Daytona
"run indefinitely" [Z6003 r.115], Fly.io Sprites persistenti [Z6046 r.122]. **Esito: non passa.**

## 8. Angolo: ambienti per l'addestramento RL dei laboratori

Daytona: RL e valutazione arrivate a "roughly half of all usage" [G2022 r.22]; Modal e Daytona servono Snorkel, Applied
Compute, Handshake [G2022 r.110; Z6027 r.125-127]. Pochi clienti molto grandi, e il traffico "can move both ways" (il
cliente se lo riprende) [G2022 r.137]. Già scartato come segmento in K4 (registro). **Esito: non passa** per un
fondatore solo.

---

## Le domande che mi sono fatto da solo

1. **Chi paga davvero, e quanto?** Le aziende che fanno agenti (Manus, Lovable, Writer, Ramp, StackAI) e i laboratori.
   Le cifre sono quelle delle aziende (E2B, Daytona, Modal): nessun bilancio. Daytona è una proiezione [G2022 r.29].
2. **Il mercato è vero o è gonfiato dai crediti gratis?** Non lo so. Sacra dice che le iscrizioni delle Fortune 100 non
   sono contratti [Z6047 r.98]. Le cifre di utilizzo (Snorkel 1 milione di sandbox) sono vere secondo i clienti
   [G2022 r.54].
3. **Se il prodotto vero richiede anni, perché Daytona l'ha rifatto in 75 giorni?** Il primo prodotto sì, ma i 100 M$
   sono arrivati dopo 18 mesi, con 30-35 persone, flotta bare metal propria e falle di sicurezza da chiudere [G2022
   r.45, r.113, r.137]. Il prodotto base si copia; scala, sicurezza e certificazioni no.
4. **Perché un cliente non usa AWS Lambda MicroVMs, gratis nel suo account?** Limiti: 8 ore, solo ARM, 5 regioni
   [Z6015 r.235-238; Z6016 r.122], niente GPU né Windows. Ma Profound l'ha scelto [Z6010 r.121]: per molti basta.
5. **Cosa costa mantenerlo per il cliente?** 5-6 ingegneri (StackAI) [Z6024 r.29], un lavoro a tempo pieno (Writer)
   [G2022 r.110], 15.000 righe di codice (Lovable) [G2008 r.118]; Blaxel (venditore) dice 470-530 k$ l'anno per 2
   persone e minimo 8 persone per la reperibilità 24 ore su 24 [Z6008 r.170, r.203]. Ma Monzo ci ha messo 3 settimane
   [Z6043 r.94]: dipende da quanta scala serve.
6. **Perché il leader non serve l'angolo "dentro il centro dati europeo"?** E2B ci sta lavorando ("in development")
   [Z6001 r.39-41]; Northflank lo fa già. Non è che non vogliono: è che non l'hanno ancora finito (E2B) o lo fanno
   (Northflank).
7. **Chi c'è già nell'angolo europeo?** orkestr (beta), Mistral/Koyeb, Northflank (UK), VirtusLab (Polonia), Red Hat con
   OpenShell. Nessuno dichiara ricavi per questo pezzo.
8. **La banca europea pagherebbe?** Non l'ho provato. Indizio contro: Monzo in casa [Z6043]. Indizio a favore: StackAI
   vende a banche e ha comprato E2B [Z6024 r.34]; BBVA e Santander guardano OpenShell [Z6035 r.126-128], che però è
   gratis.
9. **Cosa chiuderebbe l'idea?** Red Hat che mette OpenShell in OpenShift AI come funzione inclusa [Z6019 r.318-320];
   E2B che rilascia "Private cloud"; Mistral che vende sandbox self-hosted alle banche europee; i cloud che chiudono i
   loro limiti (8 ore, ARM).
10. **Il nostro modello (pilot fisso + percentuale del risparmio) funziona qui?** Solo se il cliente oggi paga persone
    per una sandbox fatta in casa: il risparmio misurabile sono quelle persone (1,2-1,6 M$ l'anno nel caso StackAI
    [`Z6_calcoli.out` §4]). Per chi già compra E2B, il risparmio sarebbe solo prezzo, e il prezzo non è un modo
    diverso (Northflank costa già un terzo [`Z6_calcoli.out` §5]).
11. **Un fondatore solo, senza hardware, può farlo?** Nell'angolo "dentro il centro dati del cliente" l'hardware è del
    cliente: sì in teoria. Ma servono certificazioni (SOC 2: 6-15 mesi, 20-150 k$ [Z6008 r.215-221]) e la fiducia di
    una banca verso un fornitore di una persona [deduzione]: è il rischio pratico più grande.
12. **È già nei memo?** Il risparmio RAM delle sandbox sì (escluso). La sandbox come prodotto è nel primo passaggio
    (Z4 §4), scartata col vecchio filtro; qui rifatta col nuovo.

## Cosa non ho potuto verificare

- I ricavi veri (da bilancio) di E2B, Daytona, Modal: sono dichiarazioni o stime. Modal Sandboxes a 300 M$ viene da una
  pagina scritta da un LLM (Z6028) e da Dealroom che cita Modal (G2005); confermato da Modal solo "più di un terzo" di
  oltre 300 M$ a maggio (Z6027).
- I ricavi di Northflank, Blaxel, Cosmonic, VirtusLab Visdom, orkestr, Cua: non pubblici.
- Se la sandbox di Mistral si installa davvero nei centri dati dei clienti (la documentazione nomina un "self-hosted
  install" [Z6049 r.591], non ho letto come si vende).
- Se Red Hat venderà OpenShell come prodotto a pagamento o incluso; quando.
- Se AWS Lambda MicroVMs è disponibile nell'AWS European Sovereign Cloud.
- Il rapporto GSMA (+13%): ho letto solo il titolo (a pagamento). Scaleway e OVHcloud: non ho trovato prove di sandbox
  per agenti (pagina Scaleway bloccata, Z6041).
- Se Blaxel è stata comprata da Baseten: la pagina di Blaxel rimanda a "app.baseten.co" e parla di "Baseten Sandboxes"
  [Z6008 r.245, r.291-293]; non ho una fonte sull'acquisto.
- Le pagine lette con filtro sulle righe corte (vedi in cima).

## Classifica delle coppie "prodotto + angolo" (nuovo filtro)

1. **Sandbox gestita (tipo E2B) installata e operata nel centro dati del cliente europeo regolato, anche senza internet
   — candidato debole.** Passa 1 (il prodotto fa soldi), 2 (anni; più lungo ancora senza internet) e 3 in parte (5-6
   ingegneri per farlo in casa); al punto 4 l'angolo è servito male da E2B e Daytona ma ci sono già Northflank,
   VirtusLab, Red Hat con OpenShell gratis, e nessuna prova che una banca paghi per questo pezzo da solo.
2. **Sandbox gestita da un'azienda europea (fuori dal CLOUD Act) — debole.** Bisogno scritto solo dal venditore
   (orkestr, in beta); dentro c'è Mistral con Koyeb; spesa "sovrana" in crescita ma senza numeri sulle sandbox.
3. **BYOC, Windows/macOS, GPU, lavori lunghi, RL — non passano.** Ognuno ha già dentro chi lo serve (E2B, Northflank,
   Daytona, Modal) e spesso un gigante che lo dà dentro la bolletta (AWS, Microsoft).

Prossimo passo possibile (serve il sì di Mirko): cercare prove che banche o assicurazioni europee paghino oggi una
sandbox per agenti installata in casa (gare, contratti, casi cliente di Northflank e VirtusLab), prima di andare avanti
con la coppia 1.
