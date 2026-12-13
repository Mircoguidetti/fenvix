# R3 - Candidati sfuggiti, quarta passata: scarsità nuove del 2026-2027 (giro 13)

Ricercatore: prefisso R3. Data: 13/12/2026 (notte). Istruzioni: `istruzioni-giro13.md`, `istruzioni-ricercatori.md`,
`istruzioni-giro4.md`. Stato: **non ancora passata da gstack né dal revisore esterno** (lo fa la sessione principale).

## Cosa ha verificato / cosa NON ha verificato

- **Pagine lette per intero (32):** R3001 (white paper OCP, PDF intero), R3002, R3003, R3004, R3005 (pagina arXiv con
  il riassunto), R3006, R3007, R3008, R3009, R3010, R3011, R3012, R3013, R3015, R3017, R3019, R3021, R3024, R3025,
  R3026, R3027, R3028, R3030, R3032, R3033, R3035, R3037, R3039 (sondaggio Uptime 2026, PDF intero), R3040, R3043,
  R3045 (articolo Meta 150 MW, HTML intero), R3046.
  Nota onesta sul metodo: per le pagine HTML con menu lunghi (R3003, R3010, R3011, R3012, R3027, R3033, R3037, R3045)
  ho letto il testo togliendo le righe brevi (menu, sotto 25-100 caratteri), come P2 e K3; i PDF li ho letti interi.
  Per R3011 (caso Lambda) il testo utile è nelle righe 628-698, il resto è menu del sito Nvidia.
- **Lette in parte (2):** R3016 (Bloomberg Law, muro a pagamento dopo il primo paragrafo), R3047 (articolo AMD RAPID:
  lette introduzione, metodo e risultati, saltate le appendici).
- **Bloccate o vuote (13):** R3014 (Axios, 403), R3018 (CBRE, 403), R3020 (CBRE, 403), R3022 (FourWeekMBA, 403),
  R3023 (FourWeekMBA, 403), R3029 (yespress, 403), R3031 (citybiz, 403), R3034 (TechSpot, 403), R3036 (Quartz, 403),
  R3038 (DCD white paper colocation, 403), R3041 (DCD, 403), R3042 (Mission Critical, pagina vuota), R3044 (Uptime, 403).
- **Riletture di fonti già nel repo (non contate):** C035 (costo orario H100), B032 (noleggio H100 a 1 anno), Q3033
  (TrendForce NAND 2027).
- **Ricerche WebSearch usate:** 15 su 40.
- **Calcoli:** `calcoli/R3_kw_gpu.py` e `calcoli/R3_kw_gpu.awk`, uscite `R3_kw_gpu.py.out` e `R3_kw_gpu.awk.out`:
  stessi numeri nei due modi.
- **NON verificato:**
  - quanto guadagno di capacità dà il controllo dinamico della potenza su **Hopper (H100/H200), A100 e AMD MI300X**:
    le misure pubbliche sono su B200 (Lambda, con il software Nvidia), GB200 (Meta) e su un solo nodo H100 (OCP);
  - quante sono le neocloud e le aziende con flotte Hopper in sale limitate dalla potenza (cercato, nessun conteggio);
  - se i colocation venderebbero kW "interrompibili" e a che sconto (nessun listino pubblico trovato);
  - prezzi e clienti di Hammerhead (nessun cliente nominato, nessun prezzo);
  - se un cliente paga una percentuale a un fondatore solo (nessun contatto, come da istruzioni).

## Prima di cercare: cosa c'era già (non riproposto)

- Utilizzo delle GPU in Kubernetes in cloud (B scheda 3, debole), power capping per risparmiare kWh in bolletta
  (C scheda 2, debole: 406-608 €/GPU/anno), flessibilità verso la rete per grandi campus (C scheda 1, Emerald),
  colocation e "prova di flessibilità" in Italia (C scheda 3), filiera dei data center e trasformatori (K3 n.10: "No"),
  acqua, trasformatori, tecnici (M5 riga I, non approfondito), cache KV su SSD (B scheda 2), memoria DRAM (candidato 1).
- **Fatto nuovo che cambia il conto rispetto a C scheda 2:** la stessa tecnica (limitare la potenza delle GPU) nel
  2026 non vale più per i kWh risparmiati ma per i **kW di capacità**, che sono la cosa scarsa: vacancy dei colocation
  USA all'1,2%, Northern Virginia allo 0,3%, prezzi saliti del 17% in cinque anni dopo 15 anni di discesa [fonte: R3017,
  "only 1.2% sits empty. Vacancy in Northern Virginia ... hit 0.3% in early 2026"]; rinnovi +70% dal 2020 [fonte: R3040,
  "up 70% on average since 2020"]. Il registro non aveva nessun candidato "più calcolo nei kW che hai già".

## Panoramica delle scarsità guardate (avvocato del diavolo, poi difensore)

**Cosa vendiamo e a chi (riga unica per i due candidati scelti):** software che mette più server dentro la potenza
elettrica già contrattata e non usata, venduto a chi paga quei kW (neocloud e aziende in colocation, candidato A) o a
chi li possiede (colocation, candidato B). Ogni numero fuori da questa riga non è contato.

| Scarsità 2026-2027 | Prova della scarsità | Chi la paga | Software a percentuale che la riduce? | Esito |
|---|---|---|---|---|
| **kW di potenza nei data center (rete, trasformatori)** | 7 GW di capacità USA 2026 rinviati o cancellati per mancanza di potenza [R3017]; 30-50% dei data center del 2026 in ritardo o cancellati, "you can't just buy your way out of a shortage of transformers" [R3026] | chi affitta kW in colocation (107-480 $/kW/mese [R3017]) e chi li costruisce (11,5-12 M$/MW [R3017]) | Hammerhead sì ("performance-based revenue model" [R3028]); Nvidia DSX MaxLPS solo su Blackwell e successivi [R3007] | **scelto: candidati A e B** |
| **GPU (utilizzo di quelle già comprate)** | noleggio H100 +38% nel 2026, A100 +20% [R3026]; CoreWeave ha contratti A100 fino al 2029 [R3027] | neocloud, laboratori | nella parte "potenza" coincide con A; nella parte Kubernetes è B scheda 3 (Cast AI, ScaleOps) | dentro A; il resto già in registro |
| **CPU dei server** (nuova) | rapporto CPU:GPU da 1:8 a 1:4, verso 1:1 con gli agenti; prezzi server +10-20% da marzo [R3033]; tempi di consegna fino a un anno su alcune linee [R3035] | chi compra server per agenti e inferenza | il ridimensionamento delle richieste CPU lo vendono già ScaleOps, Cast AI (B scheda 3, G1); per le sandbox è il tema di `fenvixd` | **più debole**: nessun metodo diverso trovato; la scarsità pesa sui produttori, non c'è un risparmio misurabile nuovo |
| **SSD/NAND** | rincari 2026 confermati (Q3) | hosting, cloud | compressione e deduplica sono dentro gli storage commerciali | **più debole**: TrendForce prevede prezzi NAND in calo dal 1° trimestre 2027 e "broader downward cycle" dal 2° [fonte: Q3033]; ma il CEO di Phison dice scarsità fino al 2030 [fonte: R3050]: fonti in contraddizione |
| **Dischi rigidi (HDD)** (nuova) | Western Digital "pretty much sold out for calendar '26", accordi per 2027 e 2028 [R3048]; "no meaningful open production remains for discretionary buyers" [R3048] | aziende medie e storage aziendale (Omdia ha ridotto la previsione [R3048]) | tiering e deduplica sono funzioni dei prodotti di storage esistenti [deduzione] | **più debole**: il valore è "trovare dischi", non un risparmio da dividere; nessun metodo diverso trovato |
| **Acqua di raffreddamento** | il 53% degli operatori ora misura l'acqua [R3039] | data center in zone aride | Nvidia spinge il raffreddamento a 45°C che "can also help reduce operational water use" [R3009]; Phaidra (C scheda 1) | **più debole**: lavoro su impianti fisici; acqua poco cara rispetto ai kW [deduzione]; M5 aveva le fonti bloccate |
| **Personale tecnico raro** | 53% degli operatori fatica ad assumere, elettricisti +13 punti dal 2023 [R3039] | operatori di data center | il 16% permetterebbe all'AI di cambiare configurazioni di impianti elettrici e meccanici [R3039] | **più debole**: la carenza è di mani in sala; il software non la sostituisce (stesso esito di H2) |
| **Indirizzi IPv4** | "increasingly scarce and typically priced at a premium" [R3019] | hosting, colocation | mercati di rivendita esistenti da anni (non letti in questo giro) | **più debole**: scarsità vecchia, non del 2026-2027 |

---

## Candidato A: più GPU negli stessi kW, per flotte Hopper, A100 e AMD che Nvidia non copre

**Cosa vendiamo e a chi (una riga):** a neocloud, aziende e laboratori che affittano kW in colocation (o hanno sale
proprie piene) con GPU H100/H200/A100/AMD MI300X, un programma che regola ogni pochi secondi il limite di potenza di
ogni GPU e server (tramite BMC/Redfish, `nvidia-smi`, `amd-smi`) per tenere la somma sotto i kW contrattati con i
margini degli interruttori, così che nella stessa potenza entrino più server; pilot a prezzo fisso, poi una
percentuale dei kW non affittati (o delle GPU in più messe a reddito), misurati sui contatori del colocation.

**Perché ora.** La potenza è il collo di bottiglia: Meta scrive che la fornitura elettrica "has overtaken the supply of
AI accelerators as the primary limiting factor" [fonte: R3045]; "A one-gigawatt factory will never become a
two-gigawatt factory" (Huang) [fonte: R3006]. Le GPU vecchie restano in servizio perché sono già alimentate: "An H100
that's already racked, powered, cooled ... is worth more than a Blackwell part that lands in twelve months and waits on
an interconnection queue" [fonte: R3026]; le sale ad aria non reggono i rack Blackwell senza rifarle [fonte: R3027].
Hopper è la base installata: 460.904 GPU H100/H200/GH200 contate in funzione contro 100.128 GB200/GB300 al 1/7/2026
[fonte: R3024, "Hopper is the live installed base"].

### 1. Chi lo vende già

- **Nvidia DSX MaxLPS / Dynamic Power Software (DPS)**: "DPS uses power measurements to identify unused allocation and
  adjust GPU power limits across managed groups"; limiti "applied through each server's BMC ... over Redfish, updating
  them on a loop of seconds" [fonte: R3007]. Supporto: "Blackwell HGX platforms (B200 and B300), NVL72 platforms (GB200
  and GB300), Vera Rubin NVL72, and NVIDIA HGX Rubin NVL8" [fonte: R3007]: **Hopper, A100 e AMD non ci sono**.
  DPS è "currently in Developer Preview" [fonte: R3008]. Prezzo: nessuno pubblicato (le risorse sono "NVOnline ...
  partner access" [fonte: R3007]). Risultato dichiarato da Lambda su B200: "19 nodes instead of 16 within the same power
  budget, increasing cluster-wide token throughput by 24%" [fonte: R3011]. Per i chip AMD The Register scrive che
  "bit barn builders will likely need to look to alternative datacenter management systems" [fonte: R3010].
- **Hammerhead AI** (10 M$ di seed, Buoyant Ventures, SE Ventures di Schneider) [fonte: R3013]: piattaforma ORCA con
  agenti RL su GPU, rack, raffreddamento e batterie; "primary focus" su colocation e data center aziendali; "a
  performance-based revenue model, taking a share of the additional value" [fonte: R3028]. Tre dimostrazioni, nessun
  cliente nominato [fonte: R3028]; dichiara "around 30%" in più [fonte: R3028] e 20-50 M$ per MW sbloccato (numero del
  venditore) [fonte: R3013]. **È lo stesso modello di prezzo nostro: concorrente diretto.**
- **Niv-AI** (12 M$ di seed): sensori sui rack, prodotto operativo in "a handful of U.S. data centers in the next six
  to eight months" [fonte: R3015]: parte da hardware.
- **Emerald AI** (flessibilità verso la rete, C scheda 1): un'altra cosa (ridurre su richiesta dell'utility) [fonte: R3006].
- **Ricerca, non prodotti:** AMD RAPID (potenza diversa tra GPU di prefill e decode, su MI300X, costruito su vLLM)
  [fonte: R3047, letta in parte]; la presentazione AMD a MODSIM 2026 parla di ricerca, nessun prodotto di gestione
  della potenza del data center [fonte: R3046]. Il white paper OCP del 23/11/2026 è una bozza "for community review",
  "not a normative specification" [fonte: R3001].

**Perché Nvidia non lo fa su Hopper** (regola di Mirko, con prova): non perché manchino i soldi (Hopper si noleggia a
prezzi in salita [R3026]), ma perché Nvidia vende la generazione nuova: per Meta "to maximize compute capacity within
a datacenter's power budget, it is often best to choose the latest accelerators ... GB200 delivers twice the
performance per watt" [fonte: R3045], e The Register lo chiama "another walled garden that ensures its customers
continue buying its equipment" [fonte: R3010]. Il motivo del buco è commerciale [deduzione dalle due fonti].

### 2. I clienti se lo fanno in casa?

- **I grandi sì.** Meta ha il suo sistema (Dimmer): abbassa la potenza delle GPU quando un quadro arriva al 97% del
  limite, media su 7 secondi, e "each host system is designed to automatically revert to a predefined, globally safe
  power limit" se perde il controllo [fonte: R3045]; dichiara circa il 10% di throughput in più con le GPU all'80% del
  TDP e un altro 2% dopo la messa in servizio [fonte: R3045]. Fluidstack ha un suo "Demand Management system" con 40
  MW di picco installati su 30 MW [fonte: R3002]. Google, Microsoft e Facebook lo fanno dal 2016-2021 (Dynamo, Flex,
  POLCA, oversubscription del 25% e oltre) [fonte: R3001 tab.4].
- **Un limite statico è gratis** (`nvidia-smi -pl`, Zeus, già in C scheda 2), e da solo dà già una parte: con il limite
  statico Meta prende il 10% sui 12% totali [fonte: R3045].
- **I medi no, con indizi:** Lambda, una delle neocloud più grandi, non l'aveva in casa e ha usato Nvidia [fonte: R3011];
  il colocation non vede l'utilizzo dei server dei clienti (lo raccoglie solo il 22%) [fonte: R3039]; la parte difficile
  è la sicurezza: "If telemetry is wrong or control reacts too slowly, protective breakers may trip" [fonte: R3002].

### 3. Chi paga, chi firma, quanto vale

- Paga chi affitta i kW; firma il responsabile del cloud o dell'infrastruttura (in Lambda il "President, Cloud Services"
  [fonte: R3011]). I kW in colocation si pagano a impegno e "power overages ... often incur significant additional
  charges" [fonte: R3019].
- Calcolo `calcoli/R3_kw_gpu.py` (rifatto in awk, stessi numeri), cliente tipo 1.000 kW IT con server H100 da 10,2 kW
  di targa [fonte: R3001] = 98 server, 784 GPU:

| Scenario | Guadagno di capacità | Modo 1: kW non affittati | Modo 2: margine delle GPU in più | Nostro 20% |
|---|---|---|---|---|
| basso | 10% (Meta, GB200 [R3045]) | 128.400 $/anno (107 $/kW/mese, Montreal [R3017]) | 9 server, 227.059 $/anno (noleggio 2,35 $/h [B032]) | 25.680-45.412 $ |
| medio | 19% (Lambda, B200 [R3011]) | 446.880 $/anno (196 $/kW/mese [R3019]) | 18 server, 1.110.067 $/anno (3,00 $/h [R3025]) | 89.376-222.013 $ |
| alto | 26,6% (tracce di inferenza [R3001]) | 1.532.160 $/anno (480 $/kW/mese, Singapore [R3017]) | 26 server, 2.026.153 $/anno (3,29 $/h [R3021]) | 306.432-405.231 $ |

  Ipotesi dichiarate: margine = noleggio − (1,69 $/h di ammortamento + 0,21 $/h di elettricità) [fonte: C035];
  utilizzo 80% (ipotesi); quota 20% (ipotesi). Il modo 2 conta anche il ricavo delle GPU nuove da comprare: è un tetto.
  Il modo 1 è il risparmio verificabile (kW che il cliente non affitta).
- **Confronto onesto con C scheda 2:** per GPU di base il modo 1 vale 164-1.954 $/anno (calcolo R3), lo stesso ordine
  dei 406-608 €/GPU/anno di bolletta di C scheda 2 nel caso medio. Il salto vero c'è solo nei mercati dove i kW costano
  di più o dove i kW **non si trovano** (vacancy 0,3-1% [R3017, R3040]): lì il valore è il modo 2 (GPU che altrimenti
  non entrano) [deduzione].

### 4. Difendibile contro "lo rifaccio con Claude e open source"?

- **Contro:** il limite statico è un comando; la formula di Meta è pubblicata con i numeri (97%, 7 secondi, ritorno al
  limite sicuro) [fonte: R3045]; il white paper OCP è CC BY-SA con script riproducibili [fonte: R3001]. Un'azienda
  con un buon ingegnere può copiarlo [deduzione].
- **Cosa non si copia in fretta:** (a) il rischio: un errore fa saltare un interruttore, e la potenza è la prima causa
  dei blackout gravi (56% [fonte: R3039]); chi vende si prende la responsabilità con un ritorno automatico al limite
  sicuro e prove documentate; (b) le curve misurate per ogni modello di GPU e carico (OCP mostra che lo stesso limite
  costa dal 2% al 41% secondo il carico [fonte: R3001 tab.12]); (c) la misura per la fattura, che deve venire dai
  contatori del colocation e non dagli alimentatori, che sovrastimano (Meta usa il 70° percentile [fonte: R3045]).

### 5. Domande da investitore e "stile Olix"

- *Perché noi e non Nvidia?* Nvidia copre solo Blackwell e successivi [R3007]; noi la flotta che c'è già (Hopper è
  4,6 volte la base GB in funzione [R3024]) e AMD.
- *Perché noi e non Hammerhead?* Hammerhead orchestra tutto il sito (raffreddamento, batterie, generatori, carichi)
  con RL [R3028]: vendita lunga, integrazione con gli impianti, e il 16% degli operatori accetta che un'AI cambi
  configurazioni di impianti [R3039]. Noi tocchiamo solo i server del cliente (limiti di potenza delle GPU), nessun
  impianto: si installa come un agente, si vende all'inquilino e non al padrone di casa [deduzione]. **Non provato** che
  il segmento lo voglia.
- *Metodo diverso:* non "risparmia energia" (C scheda 2, debole) ma "più server nei kW che paghi già"; misurato sui
  contatori del colocation; per le GPU di generazione precedente, dove il produttore non arriva. Stesso schema del
  candidato 1 del memo ("più VM nella RAM che hai") applicato alla potenza.

### 6. Cosa va testato

1. Gratis, su carta: rifare il calcolo OCP con le tracce pubbliche del white paper (script CC BY-SA) per H100 [R3001].
2. Con una macchina (spesa, serve il sì di Mirko): 2-4 server H100 a noleggio per qualche ora, limite statico contro
   dinamico, misura di token/s e potenza: quanti server in più a parità di picco e di p99.
3. Prova del ritorno sicuro: togliere la telemetria e verificare il ritorno al limite sicuro in meno di 7 secondi.
4. Domande a 3-5 neocloud con flotte Hopper (serve il sì: scrivere a terzi): pagano a kW evitato o a GPU in più?

### 7. Verdetto: **regge con condizioni**

Condizioni: (a) su Hopper/AMD il guadagno misurato deve essere almeno vicino al 10% di Meta senza peggiorare il p99;
(b) clienti che pagano kW a impegno in mercati pieni (Virginia, Singapore, Europa del nord); (c) differenziarsi da
Hammerhead stando solo sul lato server; (d) arrivare prima che Nvidia estenda DPS a Hopper (nessuna fonte dice che lo
farà; nessuna dice di no).

---

## Candidato B: kW "interrompibili" per i colocation, sulla potenza affittata e non usata

**Cosa vendiamo e a chi (una riga):** a un colocation con sale piene di contratti ma consumi bassi, un programma che
misura il margine reale per quadro elettrico e permette di vendere una parte di quel margine come kW "interrompibili"
a inquilini AI o batch che accettano un limite di potenza automatico sui loro server; pilot a prezzo fisso, poi una
percentuale del ricavo nuovo.

**Perché ora.** "data centers typically use less than 60% of their leased capacity"; in Northern Virginia circa 1.200
MW usati su 2.000 allocati; "800 megawatts in Virginia not used ever" [fonte: R3037]. Uptime: si perde il 10% o più
della capacità UPS per potenza "stranded" [fonte: R3003]; "the pressure to make the most of ... the contracted power in
colocation sites is escalating" [fonte: R3039].

### 1. Chi lo vende già

- **Hammerhead**: colocation come "primary focus", a percentuale del valore [fonte: R3028]. È il concorrente.
- **DCIM** (Nlyte, Schneider, Sunbird, Vertiv): mostrano "what is available, what is committed, and what remains
  sellable" e la fatturazione a consumo [fonte: R3043], venduti come piattaforma; nessuna pagina letta parla di
  rivendere kW già impegnati con un limite automatico sui server.
- **Cato Digital** (Dean Nelson): un colocation che lo fa già come modello commerciale, "standby passengers where they
  get a discount" [fonte: R3037]. Prova che il modello esiste; "few data center providers offering any alternatives"
  [fonte: R3037].
- Il white paper DCD "How colocation providers find and reclaim stranded power capacity" (Modius) è bloccato [R3038].

### 2. In casa?

I colocation hanno già i dati dei quadri (DCIM) ma non vedono i server degli inquilini (solo il 22% raccoglie
l'utilizzo [fonte: R3039]). Il freno non è tecnico ma contrattuale: "No tenant wants to give their extra capacity up,
and no operator, in part because they get paid based on that figure, wants to stand up and tell customers that they
can't have it" [fonte: R3037]. Nessun post di ingegneria di un colocation che lo faccia in casa trovato (Cato a parte).

### 3. Chi paga e quanto

Paga il colocation (ricavo nuovo su kW già costruiti); firma il direttore commerciale o il CEO [deduzione]. Calcolo
`calcoli/R3_kw_gpu.py` (rifatto in awk), colocation da 10.000 kW affittati e usati al 60% [R3037]:

| Scenario | kW rivenduti (quota del margine, ipotesi) | Modo 1: ricavo nuovo (sconto 50%, ipotesi) | Modo 2: costruzione evitata (11,5-12 M$/MW [R3017], 15-25 anni [R3025]) | Nostro 20% |
|---|---|---|---|---|
| basso | 1.000 (25%) | 642.000 $/anno | 460.000 $/anno | 92.000-128.400 $ |
| medio | 1.500 (37,5%) | 1.764.000 $/anno | 881.250 $/anno | 176.250-352.800 $ |
| alto | 2.000 (50%) | 5.760.000 $/anno | 1.600.000 $/anno | 320.000-1.152.000 $ |

I due modi non coincidono nel caso alto (il modo 1 usa il prezzo di Singapore); nei casi basso e medio stanno entro un
fattore 2. Lo sconto e la quota rivendibile sono ipotesi: nessun listino pubblico trovato.

### 4. Difendibile?

Più di A [deduzione]: serve un controllo che garantisca all'inquilino "fermo" i suoi kW anche quando quello
interrompibile consuma, entro le curve degli interruttori (un quadro regge il 10% in più per circa 17 minuti ma salta
in 60 secondi al 15% [fonte: R3045]); il contratto tipo tra colocation e inquilino interrompibile; la misura accettata
da entrambi. Un colocation con Claude può scrivere il controllo; il rischio di un errore su clienti paganti lo frena
(trust del 16% [R3039]).

### 5. Investitore e "stile Olix"

- *Perché noi e non Hammerhead?* Hammerhead orchestra impianti e carichi; noi vendiamo un prodotto commerciale stretto:
  "classe di kW interrompibile" con limite automatico solo sui server di chi la compra, senza toccare gli impianti
  [deduzione]. *Perché noi e non i DCIM?* I DCIM dicono cosa è vendibile; noi rendiamo vendibile quello che è già
  venduto e non usato.
- *Metodo diverso:* lo stesso del candidato 1 del memo ("RAM garantita + parte elastica") applicato ai kW: una linea
  dichiarata e scontata, non un overbooking nascosto (netcup rifiutava l'overbooking nascosto, O2).

### 6. Cosa testare

1. Gratis: modello con le curve degli interruttori pubblicate da Meta [R3045] e le tracce OCP [R3001]: quanti kW
   interrompibili stanno sopra un inquilino fermo al 60% senza superare il quadro.
2. Domande a 2-3 colocation medi in Europa (serve il sì): venderebbero una classe interrompibile? A che sconto?
3. Leggere il white paper Modius (bloccato) da un'altra fonte.

### 7. Verdetto: **regge con condizioni (più incerto di A)**

Condizioni: un colocation accetta di vendere kW già impegnati (oggi "chicken-and-egg" [R3037]); i contratti degli
inquilini fermi lo permettono; il limite sui server dell'inquilino interrompibile è accettato da lui. Non lo chiudo:
la domanda c'è (Cato, Hammerhead, Uptime), manca la prova che un colocation medio lo compri.

---

## Confronto e fatti nuovi per il memo `ricerca-prodotto-14-12.md`

- **Nuovo candidato (A)**, vicino a quello che sappiamo fare (agente sul server, controllo con ritorno sicuro, misura):
  "più GPU nei kW che hai già", per la flotta Hopper/A100/AMD che Nvidia DSX MaxLPS non copre [R3007]. Concorrente
  diretto con lo stesso prezzo a percentuale: Hammerhead [R3028]. A noi 26-306 k$ l'anno per MW (modo 1).
- **Stesso schema del candidato 1** (memoria): risorsa scarsa già pagata, venduta di più con una parte elastica
  dichiarata. Se Mirko sceglie il candidato 1, A e B sono un secondo prodotto con lo stesso motore (agente + regolatore
  + misura) [deduzione].
- **Fatto nuovo per il candidato 1:** la scarsità di CPU (rapporto CPU:GPU verso 1:1 con gli agenti [R3033]) e il
  "sold out" degli HDD fino al 2027-2028 [R3048] allungano la finestra della scarsità dei server; per la NAND le fonti
  si contraddicono (calo dal 2027 per TrendForce [Q3033], scarsità fino al 2030 per Phison [R3050]).

## Cosa non ho potuto verificare

- Guadagno misurato su Hopper e AMD con controllo dinamico (solo B200, GB200 e un nodo H100 singolo).
- Numero di neocloud e di colocation medi nel segmento; prezzi e clienti di Hammerhead; prezzo di DPS.
- Sconto di mercato per un kW interrompibile; white paper Modius (bloccato).
- Tutti i numeri di Hammerhead (30%, 20-50 M$/MW), Lambda (+24%) e Nvidia (+40%) sono numeri dei venditori.
