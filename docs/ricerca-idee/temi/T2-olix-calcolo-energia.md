# T2 - Giro OLIX: calcolo ed energia (14/12/2026)

Ricercatore: prefisso T2. Istruzioni seguite: `istruzioni-giro-olix.md` e `istruzioni-ricercatori.md`.
Stato: **passato dal revisore esterno** (`revisione-T-giro1.md`) e corretto il 14/12/2026; risposta punto per punto
in `risposta-revisione-T-giro1.md`. Le parti cambiate sono segnate "(dopo revisione)". Non ancora passato da gstack.
**Corretto ancora dopo il giro 2** (`revisione-T-giro2.md`; risposta in `risposta-revisione-T-giro2.md`): parti segnate
"(giro 2)".
**Corretto dopo il giro 3** (`revisione-T-giro3.md`; risposta in `risposta-revisione-T-giro3.md`): parti segnate
"(giro 3)".
Niente commit, nessun contatto, nessuna spesa.

## Pagine

- (dopo revisione, contate a parte come chiede il revisore)
  - **Lette per intero, tutte le righe (15):** T2001, T2004, T2005 (pagina arXiv con il riassunto), T2006, T2014 (PDF
    intero), T2019, T2020, T2021, T2022, T2026, T2027 (pagina arXiv con il riassunto), T2029, T2030, T2031, T2036.
    Più, dopo la revisione: T4005 (listino runner GitHub), T4007 (InferenceX B200 contro H100).
  - **Lette con filtro sulle righe corte, poi rilette per intero dopo la revisione** (righe corte riunite alle frasi,
    perché reggono un verdetto) **(4):** T2010, T2012, T2013, T2033.
  - **Lette solo con filtro sulle righe corte (8):** T2002, T2003, T2016, T2018, T2023, T2025, T2032, T2035. I fatti
    presi da queste sono stati ricontrollati dal revisore nel contesto (controlli 50-85 del giro 1; (giro 2) non "tutti
    OK": i controlli 59, 69, 79 del giro 1 avevano trovato errori, poi corretti; T2016 righe 105 e 137, usate dopo il
    giro 1, le ha controllate il revisore del giro 2: OK).
- **Letta in parte (1):** T2008 (SemiAnalysis su AMD, circa 12.000 parole: lette introduzione, raccomandazioni e la
  parte software, righe 1-70 e 255-345; saltata la parte sull'hardware del rack Helios).
- **Scaricata e non letta (1):** T2009 (SemiAnalysis 2025 su AMD): non usata.
- **Bloccate o vuote (8):** T2007 (TweakTown, 403), T2011 (Latitude Media, 403), T2015 (GitHub resources, 403), T2017
  (Seedtable RWX, 403), T2024 (DCD Brightspeed, 403), T2028 (Intel community, pagina di login), T2034 (GitHub
  MSBuildCache, 403), T2037 (Duke, protezione anti-robot).
- **Totale scaricate:** 37. **Ricerche WebSearch:** 16.
- **Calcoli:** `calcoli/T2_calcoli.py` (uscita `T2_calcoli.py.out`) e `calcoli/T2_calcoli.awk` (uscita
  `T2_calcoli.awk.out`). (dopo revisione) Nostra quota portata al **25%** come in T1 e T3. (giro 2) Cosa è davvero
  indipendente: **solo idea B** (Occam in Python, Accenture in awk: fonti diverse). **Non indipendenti, dichiarato:**
  idea A "spesa × quota" (controllo aritmetico); idea A "parco già pagato" (l'awk mese per mese usa lo **stesso
  modello** della formula: è un controllo dell'integrazione nel tempo, non un secondo modo; un metodo indipendente
  richiederebbe una misura del guadagno del mix k che nelle fonti non c'è, e con g ≤ k il valore non dipende da k);
  idea C (stessa formula). Il "conto per token" di idea A **non è una conferma**: usa lo stesso 39% di Spheron.

## Prima di cercare: cosa c'era già (non riproposto)

Letti: registro (`origin/claude/agenti`), titoli dei memo, schede R3 (A: più GPU negli stessi kW, Hammerhead; B: kW
interrompibili dei colocation), B (GPU e inferenza: schede 2 cache KV, 3 utilizzo GPU in Kubernetes, 4 subaffitto ore
GPU), C (energia: scheda 1 Emerald, 2 power capping), H1-B (test e CI), memo del 10/12 ("cache di esecuzione CPU"
smentita). Ogni idea qui sotto dice cosa ha di diverso da queste.

**Fatto di cornice (avvocato del diavolo, vale per tutto il tema):** nel 2026 la risorsa scarsa è la potenza, e per
token l'hardware **nuovo** vince di molto. (dopo revisione: prima citavo B200 contro RTX PRO 6000, che è HBM contro
GDDR della stessa generazione, non nuovo contro vecchio) **Nuovo contro vecchio, stessa traccia agentica fp8, stessa
pagina:** su Qwen 3.5 397B la B200 costa 0,013 $ per milione di token contro 0,054 dell'H100 a 71 token/s per utente,
0,014 contro 0,091 a 123, 0,022 contro 0,13 a 176: l'H100 costa **4,2-6,3 volte** di più per token, come scrive la
pagina ("4.2×", "6.3×", "83% lower") [fonte: T4007 righe 51-53]; (giro 2) prima scrivevo 6,5, che viene solo dai prezzi
arrotondati. Vale per **un modello grande** (Qwen 3.5 397B MoE): per i modelli piccoli non verificato.
**HBM contro GDDR, stessa generazione:** B200 0,049 $ contro RTX PRO 6000 0,35 $, "B200 86% cheaper", traccia 8k/1k
[fonte: T2020]. Costo orario di possesso B200 1,73 $, H100 1,17 $, RTX PRO 6000 0,68 $ [fonte: T2020, T2021]. a16z: "We are running out of watts" [fonte: T2003]. Quindi "usare hardware
vecchio o diverso al posto delle GPU scarse" non regge come idea generale: regge solo dove l'hardware è **già pagato e
già alimentato**, o dove l'hardware nuovo **non entra** (sale ad aria, siti piccoli). Attenzione: le pagine InferenceX
che ho letto portano la scritta "Unofficial Deployment ... not affiliated with or endorsed by SemiAnalysis" [fonte:
T2020, T4007]: i numeri vanno ricontrollati sul sito ufficiale.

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
   vince: l'H100 costa 4,2-6,3 volte la B200 per token sulla stessa traccia, su un modello grande [fonte: T4007] (e la B200 è l'86% più
economica della RTX PRO 6000 GDDR [fonte: T2020]); Nvidia dichiara per Rubin un costo per token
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
  assumptions ... a KV format both ends consume natively, and a shared software stack" [fonte: T2005]. (dopo revisione:
  prima avevo letto T2027 al contrario) Un'altra ricerca apre con "Heterogeneous prefill-decode (PD) inference is now
  in production" e chiama "design guidance" solo le **proprie** conclusioni [fonte: T2027]: il P/D eterogeneo è già in
  produzione presso qualcuno. E qui c'è Gimlet.

### (1) Chi lo vende già

- **Gimlet Labs** (sopra): divide il modello in moduli, li mette sul chip adatto, ottimizza con agenti e un
  compilatore; versione serverless e versione gestita sull'infrastruttura del cliente [fonte: T2001]; "not aimed at
  regular rank-and-file developers ... going after the big boys" [fonte: T2002]; aggiunge "several hundred megawatts"
  e un server suo [fonte: T2001].
- **Modular**: 250 M$ a 1,6 mld $ (9/2025), 380 M$ in tutto; gira su Nvidia, AMD, Apple; dichiara +20-50% su vLLM e
  SGLang (numero del venditore) [fonte: T2032].
- **Nvidia Dynamo, vLLM, llm-d**: gratuiti; Red Hat supporta llm-d nel suo prodotto [fonte: T2029]; l'elenco degli
  altri sostenitori (Google, IBM, CoreWeave, Nvidia) è [solo ricerca, pagina CNCF non letta] e non regge nessun verdetto.
- **AMD stessa** chiude il buco software con agenti: ROCm.ai, GEAK, Hyperloom; "testing and writing software is not
  the moat it was last year" [fonte: T2008, letta in parte]; ATOMesh fa già instradamento P/D su AMD [fonte: T2008].

### (2) I clienti se lo fanno in casa?

Sì, chi ha ingegneri: Spheron pubblica la ricetta completa da copiare [fonte: T2004]; SemiAnalysis con 2,5 ingegneri e
agenti ha portato correzioni a vLLM e SGLang per AMD in pochi giorni [fonte: T2008]. Le aziende su prodotti supportati
(OpenShift) oggi non possono, perché il fornitore non lo supporta [fonte: T2029].
**Obiezione (dopo revisione), che indebolisce proprio il segmento rimasto:** chi compra OpenShift AI paga per avere un
supporto. Un componente di un fondatore solo che fa ciò che Red Hat dichiara "Not supported" [fonte: T2029] toglie a
quel cliente il motivo per cui ha comprato [deduzione]. Prova contraria cercata: nessuna fonte su clienti OpenShift che
installano componenti non supportati per il P/D. Quindi il "segmento scoperto" è scoperto anche per noi.

### (3) Chi paga e quanto

Paga chi compra GPU-ore o GPU (responsabile della piattaforma AI); risparmio = costo per token più basso a parità di
lavoro. Calcolo `T2_calcoli.py` / `.awk` (cosa si conta: spesa annua del parco H100 × quota di risparmio × 25% a noi;
utilizzo 80% IPOTESI). **Attenzione (dopo revisione):** il 25% e il 39% vengono da una tabella che Spheron stessa
chiama "representative. Actual results vary" [fonte: T2004 riga 300], e il carico dichiarato (1.000 richieste/ora ×
512 token in uscita, circa 142 token/s) non spiega i 3.200-4.800 token/s riportati [fonte: T2004 riga 273]: sono
**numeri illustrativi di un venditore di GPU, non misure**.

| Parco | Prezzo per GPU-ora | Risparmio 10% (ipotesi) | 25% (Spheron FAQ, illustrativo) | 39% (Spheron, illustrativo) | Nostro 25% |
|---|---|---|---|---|---|
| 32 H100 | 1,17 $ (TCO [T2021]) - 4,29 $ (neocloud [T2030]) | 26-96 k$ | 66-241 k$ | 102-375 k$ | 7-94 k$ |
| 128 H100 | idem | 105-385 k$ | 262-962 k$ | 409-1.501 k$ | 26-375 k$ |
| 512 H100 | idem | 420-1.539 k$ | 1.050-3.848 k$ | 1.637-6.003 k$ | 105-1.501 k$ |

Questa tabella conta "spesa × %": vale per chi **compra o affitta ore** in più. **Sul parco già pagato** (dopo
revisione) il risparmio vero è solo l'acquisto o l'affitto di H100 **in più** che il mix evita, e solo se la domanda
cresce. Formula (Python, 128 H100, guadagno di capacità k = 10-64%, crescita della domanda g, ipotesi): con g = 0 il
valore è **0**; con g = 20% 105-210 k$ l'anno al prezzo H100 di possesso, 257-513 k$ in affitto; con g = 50% fino a
525 k$. Simulazione mese per mese per 3 anni (awk): g = 20% → 97-356 k$; g = 50% → 103-534 k$. (giro 2) L'awk **non è
un metodo indipendente**: stesso modello, controlla solo l'integrazione nel tempo.
(giro 2) **Regola unica per le GPU proprie** (la stessa di T1-A e T1-B): a domanda ferma il valore è 0; se la domanda
cresce vale la capacità **nuova** evitata, al prezzo di quella che si comprerebbe davvero. Chi cresce compra B200
[deduzione: nessuna fonte lo dice; (giro 3, rilievo B5) CoWoS "booked through 2027" [T2030] vuol dire che chi cresce può
non trovarle e ricomprare H100: caso stampato in `T1_T2_regola_unica.out`, 105-534 k$ con g = 20-50% e k = 10-64%], che per token
costa 4,2-6,3 volte meno dell'H100 [T4007]. Ricalcolo (`T2_calcoli.py`, `.awk`):
- g = 20%, k ≥ 20%: **33-50 k$ l'anno, a noi 8-12,5 k$** (prima 105-210 k$ e 26-52 k$); k = 10%: 17-25 k$;
- g = 50%, k = 64%: 83-125 k$, a noi 21-31 k$. Il controllo mese per mese (awk), su tutti i casi con g > 0, dà
  15-127 k$ (a noi 4-32 k$).
Il valore sul parco già pagato scende di 4-6 volte. Il rapporto 4,2-6,3 è misurato su un solo modello grande.
(giro 3, rilievi M2 e B3) La regola ora è **una sola formula** per T1-A, T1-B e T2-A (`T1_T2_regola_unica.py`, `.awk`):
capacità nuova evitata min(g, k) × N, più l'energia delle H100 che restano libere e si spengono, N − N(1+g)/(1+k)
(**tetto**: consumo al TDP 350-700 W [T5005 riga 376], 9,52-14,27 c/kWh [T5006]). Per T2-A cambia solo la domanda
ferma, che prima mettevo a 0 senza fonte ("il mix non spegne H100"): con k = 10-64% si spengono 11-49 H100 su 128,
**3,2-42,9 k$ l'anno, a noi 0,8-10,7 k$** (k = 25%: 25 H100, a noi 1,8-5,5 k$). Con g = 20%: k = 25% 34,8-54,4 k$ (a
noi 8,7-13,6 k$), k = 64% 43,2-79,7 k$ (a noi 10,8-19,9 k$). Il percorso mese per mese su 3 anni (awk) dà lo stesso
ordine (g = 20%: 15,6-105,1 k$).
Il "conto con i token" ($/Mtok di Spheron 0,89 → 0,54 [fonte: T2004]) dà 915 k$ a 128 GPU, ma usa lo stesso 39%:
non è una conferma. La ricerca HMA-Serve dà di più (4,8×) ma su modelli 4-32B [fonte: T2005].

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

**Esito: candidato debole (più debole dopo revisione).** Mercato vero e grande, ma (a) dove è configurazione non è
OLIX; (b) dove non è configurazione c'è Gimlet con 392 M$; (c) il nuovo hardware vince per token di 4-6 volte
[T4007], quindi il valore è solo sul parco già pagato, e lì è zero se la domanda non cresce e (giro 2) 33-50 k$
l'anno per 128 H100 se cresce del 20% (capacità nuova al costo per token B200), a noi 8-12,5 k$; (giro 3) a domanda
ferma non è zero ma l'energia delle H100 spente, a noi 0,8-10,7 k$ l'anno (tetto); (d) i numeri di
risparmio sono illustrativi (Spheron); (e) il segmento "aziende su prodotti supportati" [T2029] compra proprio il
supporto che un fondatore solo non dà. Non lo chiudo: nessuna prova che il segmento non esista.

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
   T2036]; PJM "is moving toward" (si sta orientando a) collegare solo data center nuovi che accettano di essere
   interrotti [fonte: T2013] (un titolo nella stessa pagina T2012, riga 257, non letto come articolo, dice che il
   12/10/2026 la FERC ha respinto gran parte del piano di PJM; (giro 2) la riga 258 aggiunge che il piano "appears to be
   discriminatory": questo **indebolisce** la prova "PJM collegherà solo carichi interrompibili"); in Texas ogni carico
   da 75 MW deve avere
   uno "kill switch" [fonte: T2010].
2. **Architettura alternativa: sì.** "AI inference is highly portable across networks and can be served outside of
   grid-strained areas" [fonte: T2014]: un sito non ha più bisogno di potenza garantita 100% delle ore se il suo
   lavoro può andare altrove.
3. **Vantaggio strutturale: sì in teoria.** Toglie la dipendenza dalla potenza "ferma". (dopo revisione) L'esempio
   Aligned/PGE (due anni prima) è stato ottenuto **con una batteria da 31 MW** che PGE comanda [fonte: T2010], non
   spostando il calcolo: è un caso "con hardware", non una prova del nostro prodotto. Gli sviluppatori accettano
   interruzioni "in exchange for faster power" [fonte: T2013].
4. **Mercato grande e validato: sì.** Emerald (registro C), GridCARE con PGE su "hundreds of megawatts" [fonte: T2036],
   Verrus, Voltus (VPP per hyperscaler) [fonte: T2014].
5. **Nuova economia: sì in teoria.** Ricavi di mercato 10-12 mld $ per GW-anno, cioè 0,7-0,9 mld $ per GW-mese con
   utilizzo 80-90% [fonte: T2036]; oltre 1 mld $ di ricavi rinviati per un anno di ritardo su 100 MW [fonte: T2035].
   Sono ricavi lordi, non margine, e (giro 2) **rinviati, non persi** ("defers" [T2036 riga 21]): il valore vero
   dell'anticipo è il valore nel tempo di quei ricavi, molto più piccolo (non calcolato: margine e costo del denaro
   dello sviluppatore non trovati).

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
**ricavi lordi** che si incassano prima accendendo un sito N mesi prima, non margine, e (giro 2) rinviati, non persi:
la tabella è un tetto molto alto del valore dell'anticipo; due fonti indipendenti, Occam
[T2036] in Python, Accenture [T2035] in awk). (dopo revisione) Applicato l'utilizzo 80-90% di Occam (0,7-0,9 mld $
per GW-mese): i ricavi di mercato scendono del 10-20%.

| Sito | 6 mesi prima (ipotesi bassa) | 24 mesi prima (solo caso **con batteria**, Aligned [T2010]) |
|---|---|---|
| 5 MW | ricavi di mercato 21-27 M$; ricavi sviluppatore 4,5 M$ | 84-108 M$; 18 M$ |
| 20 MW | 84-108 M$; 18 M$ | 336-432 M$; 72 M$ |
| 100 MW | 420-540 M$; 90 M$ | 1.680-2.160 M$; 360 M$ |

Accenture dà lo stesso ordine (oltre 10 M$ per MW-anno di ricavi). A noi l'1% dei ricavi dello sviluppatore (IPOTESI,
nessun prezzo pubblico di Emerald o GridCARE): 0,04-0,9 M$ per sito a 6 mesi; 3,6 M$ solo nel caso con batteria. Il
margine dello sviluppatore non lo conosco (non trovato). Il valore c'è; **il problema è l'accesso**, non il numero.

### (4) Difendibile?

Il software da solo sì e no: si rifà. Quello che non si copia è la fiducia del gestore di rete e l'accordo di allaccio,
che oggi passa da pilot con EPRI, Nvidia, utility [fonte: T2012]. Un fondatore solo, senza utility, non entra [deduzione,
come C scheda 1].

### Variante B2: "AI grid" sui siti piccoli già alimentati (centrali telefoniche, siti edge)

Nvidia: circa 100.000 siti di rete con "enough spare power to offer more than 100 gigawatts" (numero del venditore)
[fonte: T2023]; Akamai su oltre 4.400 siti con RTX PRO 6000; il piano di controllo lo fanno già Armada, Rafay, Spectro
Cloud [fonte: T2023]; scettici: "the graveyard of edge computing narratives" [fonte: T2025]; l'articolo sulle torri
(70% del calcolo fermo, 35-70 mld $ per i telco nel 2030) è un'opinione con numeri non verificati [fonte: T2026]. E le
RTX PRO 6000 senza NVLink perdono molto sui modelli grandi (8 RTX PRO 6000 a 1,72 $/Mtok contro 8 **H200** a
0,72 $/Mtok e 8 H100 a 0,76 $/Mtok) [fonte: T2022, righe 119 e 175]. Pochi
compratori enormi (telco), piano di riferimento Nvidia già pronto: **debole**.

### Prova che decide

Gratis su Linux (4 CPU): simulare un instradatore tra 2-3 siti con eventi di riduzione di 1-3 ore [ipotesi; la cifra
"1,7 ore" del PDF Duke era solo nel riassunto della ricerca, PDF bloccato T2037: tolta] e misurare quanta latenza si
perde. Ma la domanda che decide non è tecnica: un
gestore di rete accetta lo spostamento tra siti al posto del suo interruttore? Serve parlare con un'utility (serve il
sì; per ora vietato).

**Esito: candidato debole.** Il più "OLIX" del tema (risorsa davvero scarsa, architettura diversa, soldi enormi), ma
Emerald fa già la versione spaziale con Nvidia ed EPRI, l'accesso alle utility è il fossato, e (dopo revisione) l'unico
caso di "due anni prima" è stato fatto con una batteria, non con il software. Stesso esito di C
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
   by agents" [fonte: T2019]) ma la risorsa (CPU per CI) non è scarsa per il settore: non ho trovato prove di carenza di
   CPU per la CI. (dopo revisione) La tassa di 0,002 $/min sui runner propri è stata rinviata [fonte: T2016]: non è il
   costo vero di un minuto, che è la macchina (vedi calcolo).
2. **Architettura alternativa: sì.** Microsoft: la cache diventa affidabile con "runtime file access monitoring", da
   oltre 24 ore a minuti [fonte: T2033].
3. **Vantaggio strutturale: in parte** (toglie il lavoro ripetuto, non una dipendenza scarsa).
4. **Mercato validato: sì.** BuildBuddy (cache remota, unione delle esecuzioni uguali) [fonte: T2019], Namespace 42 M$
   (10/2026) [fonte: T2018], RWX Serie A (pagina bloccata, T2017), Blacksmith (registro H1).
5. **Nuova economia: no** al prezzo dei minuti (calcolo sotto).

### Regola severa

Bazel, Gradle, Nx danno la cache solo a chi riscrive la build nel loro formato [deduzione]; BuildXL fa il
monitoraggio dei file ma è uno strumento Microsoft centrato su MSBuild (MSBuildCache, pagina bloccata T2034). Quindi
la configurazione non basta per build qualsiasi. Ma il codice BuildXL è pubblico su GitHub ("You can check out
BuildXL on GitHub" [fonte: T2033 riga 82], letto dopo la revisione; la pagina GitHub stessa è bloccata, T4006;
licenza non verificata): base per chi vuole rifarlo.

### (1) Chi lo vende già (aggiunta dopo revisione, con le fonti già lette)

BuildBuddy (cache remota, unione delle esecuzioni uguali) [fonte: T2019]; Namespace, 42 M$ (10/2026) [fonte: T2018];
RWX Serie A (pagina bloccata, T2017); Blacksmith (registro H1). Prezzi per cliente: non letti.

### (2) I clienti se lo fanno in casa?

Chi usa Bazel, Gradle o Nx ha già la cache [deduzione]; Microsoft ha BuildXL e lo pubblica su GitHub [fonte: T2033].
Prove di aziende non-Bazel che rifanno da sé la cache verificata: non cercate.

### (3) Chi paga e quanto

(dopo revisione) Calcolo rifatto: prima valutavo ogni minuto alla **tassa** di 0,002 $/min, che GitHub ha (giro 2)
**rinviato** ("We're postponing" [T2016 riga 105]; "only that it's postponing" [riga 110]).
Cosa si conta ora: minuti evitati × prezzo di un minuto di **macchina**. Prezzo: listino GitHub dei runner ospitati
Linux: 1 core 0,002, 2 core 0,006, 4 core 0,012, 8 core 0,022 $/min [fonte: T4005]; per un runner proprio è un **tetto**
(la propria macchina costa meno: quanto, non verificato), e (giro 2) **vale zero se le macchine proprie restano accese
comunque**: stessa regola delle GPU proprie (T1-A, T1-B, T2-A). Minuti: 1,75 M al mese (utente che stimava 3.500 $/mese alla
tassa [fonte: T2016]); evitabili 20-50% IPOTESI. Risultato: da 8.400 $ (1 core, 20%) a 231.000 $ l'anno (8 core, 50%),
a noi (25%) **2.100-57.750 $ l'anno**. Il secondo modo in awk usa la stessa formula (dichiarato: non indipendente).
Il tempo degli sviluppatori e degli agenti che aspettano non è contato.

### (4) Difendibile?

Poco: algoritmo pubblicato da Microsoft [T2033], BuildXL pubblico; ciò che resta è la fiducia di non riusare un
risultato sbagliato su molti linguaggi.

### Prova che decide

Gratis su Linux (4 CPU, 16 GB): su un progetto open source medio, rifare build e test di 50 commit storici sotto
`strace`/`fanotify` e contare quanti passi avevano ingressi identici al commit precedente. Se meno del 30% dei minuti,
cade anche come prodotto normale.

**Esito: scartato come idea OLIX** (manca la risorsa scarsa: questo regge). (dopo revisione) Tolto "il valore per
cliente è piccolo": al prezzo della macchina può arrivare a decine di migliaia di dollari a noi per un cliente grande
(tetto, non misurato; zero per runner propri sempre accesi). Resta un prodotto normale debole, come H1-B.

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
- **Spostare il calcolo nel tempo verso le ore a prezzo basso:** (dopo revisione) **non verificato, da
  approfondire.** Prima l'avevo lasciata con una sola deduzione ("il cloud costa uguale a ogni ora"), che non regge per
  i prezzi spot, che cambiano nel tempo; non ho letto fonti su quanto cambiano i prezzi spot delle GPU nell'arco del
  giorno. Per chi ha GPU proprie è vicina a C scheda 2 del registro (power capping, debole).

## Conclusione del ricercatore (avvocato del diavolo, poi difensore)

- **Contro:** in calcolo ed energia i posti "stile OLIX" sono già presi da aziende con centinaia di milioni (Gimlet
  392 M$, Modular 380 M$, Emerald oltre 220 M$ dal registro) o da Nvidia con software gratuito (Dynamo, DSX, AI Grid);
  e la fisica premia l'hardware nuovo per token [T4007, T2020].
- **Per:** due buchi veri e documentati: (1) le aziende su prodotti supportati non possono mescolare generazioni di GPU
  per P/D (Red Hat, 3/12/2026 [T2029]); (2) l'inferenza è il carico più facile da spostare tra siti [T2014] e la potenza
  è la risorsa più cara da aspettare [T2035, T2036]. Nessuno dei due è adatto a partire da soli senza accesso a
  clienti grandi.
- **Nessuna idea del tema batte il candidato memoria a livelli KVM** del registro come rapporto tra spazio libero e
  fattibilità per un fondatore solo [deduzione].
- (giro 3) Nessun verdetto cambia di categoria. A: la regola delle GPU proprie è la stessa formula di T1 (min(g, k) più
  energia, tetto); a domanda ferma vale ora 0,8-10,7 k$ a noi invece di 0; "chi cresce compra B200" segnato come
  deduzione.
- (giro 2) Nessun verdetto cambia di categoria. A più debole nei numeri (parco già pagato: 33-50 k$ invece di
  105-210 k$ con +20% di domanda); B: ricavi rinviati, non persi, e il titolo FERC indebolisce la prova PJM; C: zero
  per i runner propri sempre accesi.
- (dopo revisione) Nessun verdetto cambia di categoria: A, B, B2 deboli; C scartata come OLIX. A e B più deboli nei
  motivi (numeri Spheron illustrativi, obiezione sul supporto, valore zero senza crescita; anticipo con batteria);
  C ha un valore per cliente più alto di quanto scritto. "Spostare il calcolo nel tempo" passa a "da approfondire".

## Cosa non ho potuto verificare

- Il guadagno reale del parco misto: 25-48% è di Spheron, che vende quelle GPU e lo chiama "representative" [T2004];
  4,8× è una ricerca su modelli piccoli [T2005]. Nessuna misura mia.
- Quanto costa un minuto di runner proprio (il listino GitHub [T4005] è un tetto); la licenza di BuildXL.
- Se i clienti OpenShift accetterebbero un componente non supportato da Red Hat.
- Il margine degli sviluppatori di data center (contati solo i ricavi).
- Come variano nel giorno i prezzi spot delle GPU (idea "spostare nel tempo").
- Se Dynamo supporta davvero P/D tra generazioni diverse in produzione (Spheron sì [T2004], Red Hat "not supported" nel
  suo prodotto [T2029]): fonti in contraddizione.
- I numeri InferenceX letti su una pagina che si dichiara "Unofficial Deployment" [T2020, T2021].
- Prezzi e clienti di Gimlet per la fascia media; prezzi di Emerald, GridCARE, Modular.
- I numeri di Nvidia sui telco (100 GW, 100.000 siti) e sull'articolo delle torri (70% fermo) sono dei venditori o
  di un'opinione [T2023, T2026].
- Il PDF Duke/Princeton sugli allacci flessibili (bloccato, T2037) e la cifra "3-5 anni prima" (solo nel riassunto
  della ricerca web).
- Se qualunque cliente paga una percentuale a un fondatore solo (nessun contatto, come da istruzioni).
