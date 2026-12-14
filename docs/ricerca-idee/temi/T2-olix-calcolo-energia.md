# T2 - Giro OLIX: calcolo ed energia (14/12/2026)

Ricercatore: prefisso T2. Istruzioni seguite: `istruzioni-giro-olix.md` e `istruzioni-ricercatori.md`.
Stato: **non ancora passato da gstack né dal revisore esterno**. Niente commit, nessun contatto, nessuna spesa.

## Pagine

- **Lette per intero (27):** T2001, T2002, T2003, T2004, T2005 (pagina arXiv con il riassunto), T2006, T2010, T2012,
  T2013, T2014 (PDF intero), T2016, T2018, T2019, T2020, T2021, T2022, T2023, T2025, T2026, T2027 (pagina arXiv con il
  riassunto), T2029, T2030, T2031, T2032, T2033, T2035, T2036.
  Nota onesta sul metodo: per le pagine HTML con menu lunghi (T2002, T2003, T2010, T2012, T2013, T2016, T2018, T2023,
  T2025, T2032, T2033, T2035) ho letto il testo togliendo le righe brevi (menu, sotto 25-60 caratteri), come P2, K3 e
  R3; per T2004, T2020, T2021, T2022, T2029, T2030 ho letto tutte le righe; i PDF interi.
- **Letta in parte (1):** T2008 (SemiAnalysis su AMD, circa 12.000 parole: lette introduzione, raccomandazioni e la
  parte software, righe 1-70 e 255-345; saltata la parte sull'hardware del rack Helios).
- **Scaricata e non letta (1):** T2009 (SemiAnalysis 2025 su AMD): non usata.
- **Bloccate o vuote (8):** T2007 (TweakTown, 403), T2011 (Latitude Media, 403), T2015 (GitHub resources, 403), T2017
  (Seedtable RWX, 403), T2024 (DCD Brightspeed, 403), T2028 (Intel community, pagina di login), T2034 (GitHub
  MSBuildCache, 403), T2037 (Duke, protezione anti-robot).
- **Totale scaricate:** 37. **Ricerche WebSearch:** 16.
- **Calcoli:** `calcoli/T2_calcoli.py` (uscita `T2_calcoli.py.out`) e `calcoli/T2_calcoli.awk` (uscita
  `T2_calcoli.awk.out`): stessi numeri nei due modi (il conto per token differisce dell'1% per l'arrotondamento dei
  $/Mtok pubblicati).

## Prima di cercare: cosa c'era già (non riproposto)

Letti: registro (`origin/claude/agenti`), titoli dei memo, schede R3 (A: più GPU negli stessi kW, Hammerhead; B: kW
interrompibili dei colocation), B (GPU e inferenza: schede 2 cache KV, 3 utilizzo GPU in Kubernetes, 4 subaffitto ore
GPU), C (energia: scheda 1 Emerald, 2 power capping), H1-B (test e CI), memo del 10/12 ("cache di esecuzione CPU"
smentita). Ogni idea qui sotto dice cosa ha di diverso da queste.

**Fatto di cornice (avvocato del diavolo, vale per tutto il tema):** nel 2026 la risorsa scarsa è la potenza, e per
token l'hardware **nuovo** vince di molto. Su Qwen 3.5 397B a 118 token/s per utente: B200 0,049 $ per milione di
token, RTX PRO 6000 0,35 $, "B200 86% cheaper" [fonte: T2020]; costo orario di possesso B200 1,73 $, H100 1,17 $, RTX
PRO 6000 0,68 $ [fonte: T2020, T2021]. a16z: "We are running out of watts" [fonte: T2003]. Quindi "usare hardware
vecchio o diverso al posto delle GPU scarse" non regge come idea generale: regge solo dove l'hardware è **già pagato e
già alimentato**, o dove l'hardware nuovo **non entra** (sale ad aria, siti piccoli). Attenzione: la pagina InferenceX
che ho letto porta la scritta "Unofficial Deployment ... not affiliated with or endorsed by SemiAnalysis" [fonte:
T2020]: i numeri vanno ricontrollati sul sito ufficiale.

**Altro fatto di cornice:** le GPU vecchie non sono ferme. Gli affitti salgono anche per l'A100 (+9%, il minimo del
gruppo; H200 +143% da gennaio, dati Ornn citati) [fonte: T2031]; CoreWeave ha "contracted A100 GPUs all the way out
to 2029 at full pricing" [fonte: T2030]; CoWoS "booked through 2027" [fonte: T2030]. Non esiste un mare di GPU
vecchie inutilizzate da "salvare" [deduzione].

---

## Idea T2-A: inferenza su parco misto (prefill e decode su GPU diverse, anche di fornitori diversi)

**Cosa vendiamo e a chi (una riga):** a neocloud medi e aziende che servono modelli aperti su GPU proprie o affittate
di generazioni diverse (A100, H100, L40S, RTX PRO 6000, MI300X), un programma che divide ogni richiesta (prefill su un
tipo di scheda, decode su un altro) e la fa girare sul parco che hanno già, pagato a percentuale del costo per token
risparmiato.

Vicinanza al registro: B scheda 3 (utilizzo GPU in Kubernetes) alzava l'uso della stessa GPU; R3-A (Hammerhead)
mette più GPU negli stessi kW. Qui si cambia **dove** gira ogni fase, cioè il tipo di hardware: è la versione software
di OLIX (OLIX evita l'HBM; qui si evita di usare HBM dove non serve).

### Le 5 caratteristiche OLIX

1. **Grande collo di bottiglia: sì.** Potenza, GPU, HBM, CoWoS sono scarsi [fonte: T2003, T2030]; affitti in salita
   per tutte le GPU [fonte: T2030, T2031].
2. **Architettura alternativa: sì.** Prefill e decode hanno bisogni opposti: "prefill is compute-bound, decode is
   memory-bound" [fonte: T2002]; durante il decode "an H100's 1,979 FP8 TFLOPS are almost entirely idle" [fonte:
   T2004, venditore]. Una ricerca del 6/2026 mette il prefill su schede GDDR e il decode su HBM: fino a 3,2 volte il
   goodput e 4,8 volte il goodput per dollaro [fonte: T2005, ricerca, non verificata da me].
3. **Vantaggio strutturale: in parte.** Toglie la dipendenza da un solo tipo di GPU per tutto il lavoro, ma non da
   HBM in generale (il decode la vuole).
4. **Mercato grande: sì, ma preso in alto.** Gimlet Labs: 300 M$ a 3 mld $ di valutazione, 392 M$ in tutto, clienti un
   grande cloud e un laboratorio tra i primi tre, "billions of dollars' worth of customer orders" (numero del
   venditore) [fonte: T2001]; ricavi "eight figures" a marzo 2026 [fonte: T2002].
5. **Nuova economia: in parte.** Allunga la vita economica del parco già pagato. Ma per chi deve crescere il nuovo
   vince: B200 86% più economico per token di RTX PRO 6000 [fonte: T2020]; Nvidia dichiara per Rubin un costo per token
   10 volte più basso di Blackwell (numero del venditore) [fonte: T2030].

### Regola severa: la configurazione esistente basta?

- **Per Nvidia con generazioni miste: quasi sì.** Spheron mostra un `dynamo.yaml` con pool di prefill H100 e pool di
  decode L40S, e scrive "NVIDIA Dynamo 1.0 ... explicitly supports heterogeneous worker pools" [fonte: T2004]; vLLM ha
  `NixlConnector` per il prefill separato [fonte: T2004]. È configurazione di software gratuito: qui l'idea **non è
  OLIX**.
- **Per le aziende che comprano un prodotto supportato: no.** Red Hat OpenShift AI 3.5 (3/12/2026): con acceleratori
  misti "P/D Disaggregation: Not supported", "Wide Expert Parallelism: Not supported"; la separazione P/D stessa è
  solo "Technology Preview"; per AMD MI300X solo instradamento e scarico della cache su CPU [fonte: T2029].
- **Tra fornitori diversi (Nvidia + AMD + GDDR): no.** "MemHA serving is inherently cross-vendor ... This breaks two
  assumptions ... a KV format both ends consume natively, and a shared software stack" [fonte: T2005]; un'altra ricerca
  dice che le affermazioni cross-vendor sono "design guidance", non prodotto [fonte: T2027]. Ma qui c'è Gimlet.

### (1) Chi lo vende già

- **Gimlet Labs** (sopra): divide il modello in moduli, li mette sul chip adatto, ottimizza con agenti e un
  compilatore; versione serverless e versione gestita sull'infrastruttura del cliente [fonte: T2001]; "not aimed at
  regular rank-and-file developers ... going after the big boys" [fonte: T2002]; aggiunge "several hundred megawatts"
  e un server suo [fonte: T2001].
- **Modular**: 250 M$ a 1,6 mld $ (9/2025), 380 M$ in tutto; gira su Nvidia, AMD, Apple; dichiara +20-50% su vLLM e
  SGLang (numero del venditore) [fonte: T2032].
- **Nvidia Dynamo, vLLM, llm-d**: gratuiti; llm-d è sostenuto da Red Hat, Google, IBM, CoreWeave, Nvidia (dalla
  ricerca, pagina CNCF non letta) [fonte: T2029 per il supporto].
- **AMD stessa** chiude il buco software con agenti: ROCm.ai, GEAK, Hyperloom; "testing and writing software is not
  the moat it was last year" [fonte: T2008, letta in parte]; ATOMesh fa già instradamento P/D su AMD [fonte: T2008].

### (2) I clienti se lo fanno in casa?

Sì, chi ha ingegneri: Spheron pubblica la ricetta completa da copiare [fonte: T2004]; SemiAnalysis con 2,5 ingegneri e
agenti ha portato correzioni a vLLM e SGLang per AMD in pochi giorni [fonte: T2008]. Le aziende su prodotti supportati
(OpenShift) oggi non possono, perché il fornitore non lo supporta [fonte: T2029].

### (3) Chi paga e quanto

Paga chi compra GPU-ore o GPU (responsabile della piattaforma AI); risparmio = costo per token più basso a parità di
lavoro. Calcolo `T2_calcoli.py` / `.awk` (cosa si conta: spesa annua del parco H100 × quota di risparmio × 20% a noi;
utilizzo 80% IPOTESI):

| Parco | Prezzo per GPU-ora | Risparmio 10% (ipotesi) | 25% (Spheron FAQ) | 39% (Spheron) | Nostro 20% |
|---|---|---|---|---|---|
| 32 H100 | 1,17 $ (TCO [T2021]) - 4,29 $ (neocloud [T2030]) | 26-96 k$ | 66-241 k$ | 102-375 k$ | 5-75 k$ |
| 128 H100 | idem | 105-385 k$ | 262-962 k$ | 409-1.501 k$ | 21-300 k$ |
| 512 H100 | idem | 420-1.539 k$ | 1.050-3.848 k$ | 1.637-6.003 k$ | 84-1.201 k$ |

Secondo modo (dai token, $/Mtok di Spheron 0,89 → 0,54 [fonte: T2004]): 128 GPU → 904-915 k$ l'anno, coerente con la
riga 128 GPU, 2,57-2,86 $/h, 39% (1.001 k$). Il 25-39% è **numero di un venditore di GPU**; la ricerca HMA-Serve dà di
più (4,8×) ma su modelli 4-32B [fonte: T2005].

### (4) Difendibile contro "lo rifaccio con Claude e open source"?

Poco. La parte Nvidia-Nvidia è configurazione (Dynamo). La parte difficile (KV tra fornitori, precisioni diverse,
recupero dai guasti) è esattamente quello su cui Gimlet ha 392 M$ e i clienti più grandi. Resta solo la **fascia
media che usa prodotti supportati** (OpenShift e simili), dove però Red Hat potrebbe aggiungere il supporto in una
versione successiva [deduzione].

### Prova che decide

1. Gratis, su Linux senza GPU: leggere il codice di Dynamo e di llm-d per vedere se P/D tra **generazioni diverse**
   funziona davvero (Spheron dice sì [T2004], Red Hat dice "not supported" [T2029]: fonti in contraddizione).
2. Con spesa (serve il sì): 1 H100 + 2 L40S per qualche ora (circa 5 $/h on-demand ai prezzi Spheron: 2,86 + 2 × 1,06 [T2004]): costo per token
   omogeneo contro misto sul nostro modello e traffico. Se sotto il 15% di risparmio, cade.

**Esito: candidato debole.** Mercato vero e grande, ma (a) dove è configurazione non è OLIX; (b) dove non è
configurazione c'è Gimlet con 392 M$; (c) il nuovo hardware vince per token, quindi il valore è solo sul parco già
pagato. Non lo chiudo: la fascia "aziende su prodotti supportati" è scoperta oggi [T2029].

---

## Idea T2-B: inferenza che segue la potenza (allacci flessibili ottenuti spostando l'inferenza tra siti)

**Cosa vendiamo e a chi (una riga):** a chi gestisce inferenza su più siti (neocloud medi, colocation con clienti AI),
un programma che sposta le richieste da un sito all'altro quando la rete chiede di ridurre, con misura verificabile
per il gestore della rete, così da ottenere un allaccio "flessibile" anni prima; pilot a prezzo fisso, poi percentuale
del valore dell'anticipo.

Vicinanza al registro: C scheda 1 (Emerald, "scartato come attacco diretto": servono siti da 100 MW e utility che
chiedono il controllo fisico) e R3-B (kW interrompibili dentro un colocation). **Di diverso:** qui la flessibilità non
è rallentare o spegnere, ma **spostare** l'inferenza, che è proprio il carico che "can't be slowed" [fonte: T2010].

### Le 5 caratteristiche OLIX

1. **Collo di bottiglia: sì, il più forte del tema.** "Unlike chips or servers, electricity cannot be expedited by
   spending more" [fonte: T2035]; quasi metà dei data center USA previsti nel 2026 in ritardo o cancellati [fonte:
   T2036]; in PJM gli allacci nuovi saranno interrompibili [fonte: T2013]; in Texas ogni carico da 75 MW deve avere
   uno "kill switch" [fonte: T2010].
2. **Architettura alternativa: sì.** "AI inference is highly portable across networks and can be served outside of
   grid-strained areas" [fonte: T2014]: un sito non ha più bisogno di potenza garantita 100% delle ore se il suo
   lavoro può andare altrove.
3. **Vantaggio strutturale: sì.** Toglie la dipendenza dalla potenza "ferma"; Aligned/PGE è entrato in servizio due
   anni prima con una batteria che PGE può comandare [fonte: T2010].
4. **Mercato grande e validato: sì.** Emerald (registro C), GridCARE con PGE su "hundreds of megawatts" [fonte: T2036],
   Verrus, Voltus (VPP per hyperscaler) [fonte: T2014].
5. **Nuova economia: sì in teoria.** Ricavi di mercato 10-12 mld $ per GW-anno [fonte: T2036]; oltre 1 mld $ di
   ricavi rinviati per un anno di ritardo su 100 MW [fonte: T2035].

### Regola severa

Nessuna configurazione di Kubernetes o di un bilanciatore lo fa: servono (a) instradamento tra siti con la cache KV
che non si sposta, (b) il canale con il gestore della rete e (c) la prova misurata verso di lui. E il gestore vuole di
più: Silicon Valley Power chiede "100% control of the loadside breaker ... That is non-negotiable" [fonte: T2012]; il
market monitor di PJM chiama la flessibilità "a regulatory fiction" senza obblighi vincolanti [fonte: T2010].

### (1) Chi lo vende già

Emerald AI ha già fatto la versione spaziale: "seamlessly rerouting latency-sensitive loads" da un sito limitato a uno
"halfway across the country", test Virginia → Illinois [fonte: T2012]; Nvidia ed EPRI con loro a Manassas [fonte:
T2012]. GridCARE (batterie e generazione sul posto, con PGE) [fonte: T2036, T2014]. Google lo fa in casa con utility in
Tennessee, Indiana, Michigan, Nebraska [fonte: T2014].

### (2) In casa?

I grandi sì (Google [T2014]). I medi: nessuna prova trovata. Ma molti sviluppatori evitano proprio i mercati con
interruzioni: "The curtailment terms are really influencing our siting decisions" [fonte: T2013]; e per l'inferenza
critica la tolleranza è bassa [fonte: T2013].

### (3) Chi paga e quanto

Paga lo sviluppatore o il neocloud che vuole accendere prima; firma il capo dello sviluppo. Calcolo (cosa si conta:
valore di accendere un sito N mesi prima; due fonti indipendenti, Occam [T2036] in Python, Accenture [T2035] in awk):

| Sito | 6 mesi prima (ipotesi bassa) | 24 mesi prima (caso Aligned [T2010]) |
|---|---|---|
| 5 MW | ricavi di mercato 25-30 M$; ricavi sviluppatore 4,5 M$ | 100-120 M$; 18 M$ |
| 20 MW | 100-120 M$; 18 M$ | 400-480 M$; 72 M$ |
| 100 MW | 500-600 M$; 90 M$ | 2.000-2.400 M$; 360 M$ |

Accenture dà lo stesso ordine (oltre 10 M$ per MW-anno). A noi l'1% dei ricavi dello sviluppatore (IPOTESI, nessun
prezzo pubblico di Emerald o GridCARE): 0,04-3,6 M$ per sito. Il valore c'è; **il problema è l'accesso**, non il
numero.

### (4) Difendibile?

Il software da solo sì e no: si rifà. Quello che non si copia è la fiducia del gestore di rete e l'accordo di allaccio,
che oggi passa da pilot con EPRI, Nvidia, utility [fonte: T2012]. Un fondatore solo, senza utility, non entra [deduzione,
come C scheda 1].

### Variante B2: "AI grid" sui siti piccoli già alimentati (centrali telefoniche, siti edge)

Nvidia: circa 100.000 siti di rete con "enough spare power to offer more than 100 gigawatts" (numero del venditore)
[fonte: T2023]; Akamai su oltre 4.400 siti con RTX PRO 6000; il piano di controllo lo fanno già Armada, Rafay, Spectro
Cloud [fonte: T2023]; scettici: "the graveyard of edge computing narratives" [fonte: T2025]; l'articolo sulle torri
(70% del calcolo fermo, 35-70 mld $ per i telco nel 2030) è un'opinione con numeri non verificati [fonte: T2026]. E le
RTX PRO 6000 senza NVLink perdono molto sui modelli grandi (1,72 contro 0,72 $/Mtok a 8 GPU) [fonte: T2022]. Pochi
compratori enormi (telco), piano di riferimento Nvidia già pronto: **debole**.

### Prova che decide

Gratis su Linux (4 CPU): simulare un instradatore tra 2-3 siti con eventi di riduzione di durata media 1,7 ore (Duke,
riportato dalla ricerca, PDF non letto) e misurare quanta latenza si perde. Ma la domanda che decide non è tecnica: un
gestore di rete accetta lo spostamento tra siti al posto del suo interruttore? Serve parlare con un'utility (serve il
sì; per ora vietato).

**Esito: candidato debole.** Il più "OLIX" del tema (risorsa davvero scarsa, architettura diversa, soldi enormi), ma
Emerald fa già la versione spaziale con Nvidia ed EPRI, e l'accesso alle utility è il fossato. Stesso esito di C
scheda 1, rafforzato: non è un motivo per chiudere, è un motivo per non partire da qui da soli.

---

## Idea T2-C: CI e build che non ricalcolano, senza migrare a Bazel

**Cosa vendiamo e a chi (una riga):** ad aziende con runner CI propri e build non-Bazel (C/C++, Python, Java), un
programma che osserva quali file legge ogni passo di build o di test e riusa i risultati quando gli ingressi non sono
cambiati (cache "verificata" come BuildXL), pagato a percentuale dei minuti risparmiati.

Vicinanza al registro: H1-B (selezione dei test sui runner del cliente, debole-medio). **Di diverso:** non si scelgono
i test con una stima, si riusa il risultato solo se si prova che gli ingressi sono identici.

### Le 5 caratteristiche OLIX

1. **Collo di bottiglia: no.** Il collo c'è ("the bottleneck has shifted from writing code to validating code written
   by agents" [fonte: T2019]) ma la risorsa (CPU per CI) non è scarsa per il settore; il conto è piccolo: GitHub voleva
   0,002 $/min sui runner propri, poi ha rinviato; "96 percent of its customers will see no change" [fonte: T2016].
2. **Architettura alternativa: sì.** Microsoft: la cache diventa affidabile con "runtime file access monitoring", da
   oltre 24 ore a minuti [fonte: T2033].
3. **Vantaggio strutturale: in parte** (toglie il lavoro ripetuto, non una dipendenza scarsa).
4. **Mercato validato: sì.** BuildBuddy (cache remota, unione delle esecuzioni uguali) [fonte: T2019], Namespace 42 M$
   (10/2026) [fonte: T2018], RWX Serie A (pagina bloccata, T2017), Blacksmith (registro H1).
5. **Nuova economia: no** al prezzo dei minuti (calcolo sotto).

### Regola severa

Bazel, Gradle, Nx danno la cache solo a chi riscrive la build nel loro formato [deduzione]; BuildXL fa il
monitoraggio dei file ma è uno strumento Microsoft centrato su MSBuild (MSBuildCache, pagina bloccata T2034). Quindi
la configurazione non basta per build qualsiasi. Ma il codice BuildXL è pubblico su GitHub (visto nei risultati di
ricerca; licenza non verificata): base per chi vuole rifarlo.

### (3) Chi paga e quanto

Calcolo (cosa si conta: minuti CI evitati × 0,002 $/min; base: utente che stimava 3.500 $/mese di quota, cioè 1,75 M
minuti/mese [fonte: T2016]; minuti evitabili 20-50% IPOTESI): risparmio 8.400-21.000 $/anno, a noi 1.680-4.200 $/anno.
Il valore vero è il tempo degli sviluppatori e degli agenti che aspettano, non contato.

### (4) Difendibile?

Poco: algoritmo pubblicato da Microsoft [T2033], BuildXL pubblico; ciò che resta è la fiducia di non riusare un
risultato sbagliato su molti linguaggi.

### Prova che decide

Gratis su Linux (4 CPU, 16 GB): su un progetto open source medio, rifare build e test di 50 commit storici sotto
`strace`/`fanotify` e contare quanti passi avevano ingressi identici al commit precedente. Se meno del 30% dei minuti,
cade anche come prodotto normale.

**Esito: scartato come idea OLIX** (manca la risorsa scarsa e il valore per cliente è piccolo al prezzo dei minuti);
resta un prodotto normale debole, come H1-B.

---

## Guardate e lasciate (senza scheda completa)

- **GPU consumer (GeForce) al posto di quelle da data center:** la licenza del driver Nvidia dice che il software
  GeForce "is not licensed for datacenter deployment" e vieta "commercial hosting services" [fonte: T2006]. Un blocco
  contrattuale, non tecnico: un software non lo toglie. Le schede "professionali" GDDR (RTX PRO 6000) sono permesse ma
  perdono per token sui modelli grandi [fonte: T2020, T2022].
- **Rendere usabili le GPU AMD:** lo fanno AMD stessa (ROCm.ai, GEAK, ATOMesh), Modular (380 M$) e la comunità con
  agenti [fonte: T2008, T2032]; Anthropic userà 2 GW di chip AMD [fonte: T2008]. Il buco si sta chiudendo da solo.
- **Calcolo inattivo in azienda (Mac e PC dei dipendenti, Exo):** solo risultati di ricerca, nessuna pagina letta; per
  token il nuovo hardware da data center vince [T2020]; nessun cliente pagante trovato. Non approfondita, non scartata
  con prove.
- **Spostare il calcolo nel tempo verso le ore a prezzo basso:** chi usa il cloud paga lo stesso prezzo a ogni ora,
  quindi niente risparmio [deduzione]; per chi ha GPU proprie è C scheda 2 (power capping, debole).

## Conclusione del ricercatore (avvocato del diavolo, poi difensore)

- **Contro:** in calcolo ed energia i posti "stile OLIX" sono già presi da aziende con centinaia di milioni (Gimlet
  392 M$, Modular 380 M$, Emerald oltre 220 M$ dal registro) o da Nvidia con software gratuito (Dynamo, DSX, AI Grid);
  e la fisica premia l'hardware nuovo per token [T2020].
- **Per:** due buchi veri e documentati: (1) le aziende su prodotti supportati non possono mescolare generazioni di GPU
  per P/D (Red Hat, 3/12/2026 [T2029]); (2) l'inferenza è il carico più facile da spostare tra siti [T2014] e la potenza
  è la risorsa più cara da aspettare [T2035, T2036]. Nessuno dei due è adatto a partire da soli senza accesso a
  clienti grandi.
- **Nessuna idea del tema batte il candidato memoria a livelli KVM** del registro come rapporto tra spazio libero e
  fattibilità per un fondatore solo [deduzione].

## Cosa non ho potuto verificare

- Il guadagno reale del parco misto: 25-48% è di Spheron, che vende quelle GPU [T2004]; 4,8× è una ricerca su modelli
  piccoli [T2005]. Nessuna misura mia.
- Se Dynamo supporta davvero P/D tra generazioni diverse in produzione (Spheron sì [T2004], Red Hat "not supported" nel
  suo prodotto [T2029]): fonti in contraddizione.
- I numeri InferenceX letti su una pagina che si dichiara "Unofficial Deployment" [T2020, T2021].
- Prezzi e clienti di Gimlet per la fascia media; prezzi di Emerald, GridCARE, Modular.
- I numeri di Nvidia sui telco (100 GW, 100.000 siti) e sull'articolo delle torri (70% fermo) sono dei venditori o
  di un'opinione [T2023, T2026].
- Il PDF Duke/Princeton sugli allacci flessibili (bloccato, T2037) e la cifra "3-5 anni prima" (solo nel riassunto
  della ricerca web).
- Se qualunque cliente paga una percentuale a un fondatore solo (nessun contatto, come da istruzioni).
