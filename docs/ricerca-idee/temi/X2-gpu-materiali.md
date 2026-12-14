# X2 - GPU e calcolo, materiali critici: prodotti 2023-2026 che fanno milioni sulla scarsità (giro X)

Ricercatore: prefisso X2. Data: 14/12/2026. Istruzioni: `istruzioni-giroX.md`, `istruzioni-ricercatori.md`.
Stato: **non ancora passata da gstack né dal revisore esterno**. Le scelte sono "deciso da Claude, da rivedere".

## Cosa ho letto

- **Pagine lette per intero (64):** X2001, X2002, X2003, X2005, X2006, X2007, X2008, X2009, X2010, X2011, X2012, X2013,
  X2014, X2015, X2016, X2017, X2018, X2020, X2021, X2022, X2023, X2024, X2025, X2026, X2027, X2028, X2030, X2031, X2033,
  X2034, X2035, X2036, X2038, X2039 (PDF Barkr: lette le prime 9 pagine su ~20, le altre no), X2040, X2041, X2042,
  X2043, X2044, X2045, X2047, X2048, X2049, X2050, X2051, X2052, X2053, X2054, X2055, X2056, X2057, X2058, X2059,
  X2061, X2062, X2063, X2064, X2065, X2066, X2068, X2069, X2070, X2071, X2072.
  **Nota onesta sul metodo** (come R3, P2, K3): per le pagine HTML ho letto il testo togliendo le righe corte
  (menu, sotto 30-80 caratteri) e le righe ripetute; i PDF corti (X2056) interi. Per X2054 (Pinsent Masons, 1.135
  righe quasi tutte menu) ho letto solo le righe lunghe dell'articolo.
- **Riletture di fonti già nel repo (non contate):** B025 (SF Compute, eWeek), B028 (SF Compute 245 M$).
- **Bloccate o vuote (7):** X2004 (HPCwire, 403), X2019 (Dealroom, 403), X2029 (Messari, 429), X2032 (CB Insights,
  dati dietro login), X2037 (FF News, 9 righe vuote), X2046 (FourWeekMBA, 403), X2060 (Sifted, 403).
- **Scaricate e non lette:** X2067 (CMS su BMR: ho letto X2068 sullo stesso fatto).
- **Ricerche WebSearch usate:** 34 su 40.
- **Calcoli:** `calcoli/X2_calcoli.py` e `calcoli/X2_calcoli.awk`, uscite `.py.out` e `.awk.out`: identiche (diff vuoto).

**Cosa vendiamo e a chi (riga unica del tema):** software che fa guadagnare o risparmiare soldi a chi compra, vende,
finanzia o assicura GPU e materiali scarsi. Ogni numero fuori da questa riga non è contato (es. il capex dei
hyperscaler è contesto, non mercato).

---

## Il quadro in breve (prima delle schede)

La scarsità di GPU del 2026 ha fatto nascere tre famiglie di prodotti:

1. **Mercati e broker della capacità** (SF Compute, Compute Exchange, Shadeform, Stoa, Nodestream, Runpod, Vast.ai).
2. **Finanza delle GPU**: indici di prezzo (Silicon Data, Ornn, SemiAnalysis, NATIVX, Compute Desk), futures in borsa
   (CME, ICE, Nodal), perizie e garanzie sul valore residuo (American Compute, Barkr, Arbol, Epoka), prestiti con le
   GPU in garanzia (USD.AI).
3. **Materiali e componenti** (Scimplify, FluxCo, Applied Kinetics, Minespider, Zenode, Amplio, software DFARS).

Fatto che conta per tutto il tema: nella famiglia 2 **nessuno pubblica ricavi**. Ho trovato solo raccolte, volumi
(GMV, valore dei contratti, valore periziato) e numero di utenti. Per regola (premessa 3) i soldi raccolti non
bastano, quindi molti si fermano al passo 2 anche se passano il filtro 1.

---

## Schede, nell'ordine: filtro 1 → ricavi → angolo → disponibilità a pagare → motivo

### 1. SF Compute (mercato della capacità GPU con rivendita)

**Filtro 1: passa.** Per copiarlo servono, oltre al software (qualche settimana): (a) contratti con chi fornisce i
cluster; SF Compute ora li fa e li gestisce lei, "We build data centers, the GPU clusters inside them, & the cloud on
top" [fonte: X2071]; (b) cluster fisici con accesso BMC, collaudo LINPACK e controlli attivi
[fonte: X2001 r.~110-125]; (c) il libro di compratori e venditori, nato vendendo un cluster preso a un anno quando
"owed approximately $500,000 every 30 days" [fonte: X2001]; (d) contratti grandi: due da 122,5 M$ per 36 mesi
[fonte: X2001 r.155]. Tempo per copiarlo [stima]: anni e centinaia di milioni.
**Per un fondatore solo con budget minimo: no.** Serve capitale per gli impegni e per i depositi; SemiAnalysis scrive
che i neocloud chiedono "prepays of up to 100% of the total contract value" [fonte: X2050 r.72].

**Ricavi dimostrati: no.** Il CEO "declined to disclose revenue figures"; la piattaforma prende "roughly 10 percent
from each transaction" [fonte: B025 r.234]. C'è solo il valore dei contratti dichiarato: 245 M$ su 36 mesi, pari a
81,67 M$ l'anno di contratto [calcolo X2_calcoli; fonte: X2001 r.155]. Non è un ricavo a bilancio. **Mi fermo qui.**

### 2. Silicon Data (indici dei prezzi di noleggio GPU)

**Filtro 1: passa.** Difesa non-codice: (a) **dati**: ogni giorno "over 10,000 GPU rental records collected across
40+ independent ... cloud providers" [fonte: X2003 r.79], con un programma per chi vuole contribuire dati;
(b) **regole/fiducia**: "GPU Indices Complete Third-Party IOSCO Examination" [fonte: X2003 r.6];
(c) **contratti**: CME quoterà futures sull'indice H100 di Silicon Data [fonte: X2005 r.53; X2006]; soci Bank of
America e Citi [fonte: X2010]. Copiare la formula è facile; copiare i dati contribuiti e il contratto con la borsa
no [deduzione]. Tempo [stima]: 1-2 anni.
**Per un fondatore solo: no** per la parte borsa e IOSCO; la parte "prezzi on-demand pubblici" si raccoglie col
codice, quindi non difende.

**Ricavi dimostrati: no.** Nessun numero nelle pagine lette (X2002, X2003, X2010). **Mi fermo qui.**

### 3. Ornn (indice da transazioni, futures e copertura)

**Filtro 1: passa.** Difesa: (a) **dati** da transazioni vere, "the first compute index to be built only from
printed transactions" [fonte: X2008]; un mercato GPU (Hyperbolic) lo sostiene [fonte: X2008]; (b) **contratti**:
ICE quoterà futures sull'indice, "subject to regulatory approval" [fonte: X2005 r.41]; indice sul terminale
Bloomberg [fonte: X2005 r.47]; (c) **rete**: "Over 400 data center operators, investors, and AI companies currently
access the Ornn platform" [fonte: X2045 r.442]. Tempo [stima]: 1-2 anni.
**Per un fondatore solo: no** (servono flussi di transazioni e una borsa).

**Ricavi dimostrati: no.** Su Ramp Ornn compare al n.2 nella categoria "Wholesale GPU Capacity" (vende anche ore di
H100/H200) [fonte: X2051 r.31], quindi incassa qualcosa, ma senza numero. **Mi fermo qui.**

### 4. American Compute (perizie delle GPU in garanzia e assicurazione del valore residuo)

**Filtro 1: passa.** Difesa: (a) **dati**: "76,000+ completed resale transactions and 600,000+ secondary-market data
points" [fonte: X2047 r.122]; "reviewed over $2B of H200, B300, and GB300 deployments" [fonte: X2047 r.126];
(b) **regole**: l'assicurazione è collocata da "a licensed surplus lines broker, CA License No. 6018236" con capacità
di un assicuratore A- [fonte: X2011 r.64]. Tempo [stima]: la parte dati richiede anni di transazioni; la parte
assicurativa richiede licenza e un assicuratore.
**Per un fondatore solo: no** per l'assicurazione; per le perizie, la difesa (dati delle vendite concluse) si
accumula solo facendo perizie, e il primo giorno non c'è.

**Ricavi dimostrati: no.** Solo volumi periziati. **Mi fermo qui.**

### 5. Barkr, Arbol, Epoka (garanzie sul valore residuo delle GPU)

**Filtro 1: passano tutte e tre, ma con capitale.** Barkr: garanzia contrattuale "backed by Munich Re" e "approximately
$2 billion in collateral valuations" [fonte: X2030 r.187; X2039]; Arbol: copertura pagata su un indice, capitale
assicurativo [fonte: X2014]; Epoka: paga col proprio bilancio e rivende con magazzini propri dal 1991, "35+ years of
secondary market execution" [fonte: X2052; X2053]. Patrimonio di Epoka: 144.454 migliaia di DKK, circa 22,2 M$
[fonte: X2012 r.145; calcolo X2_calcoli].
**Per un fondatore solo: no** (serve un bilancio o un assicuratore dietro la promessa).
**Ricavi dimostrati: no** per la parte GPU. Avviso forte da X2014: "no GPU residual value claim has been paid yet",
e un caso storico (Lloyd's, leasing di computer IBM, 1977) con perdite stimate in 400 M$ [fonte: X2014 r.102 e
seguenti]. Inoltre il programma di leasing Nvidia garantisce già "at least 25%" del valore [fonte: X2054 r.708]:
un pezzo del mercato lo copre il produttore. **Mi fermo qui.**

### 6. Stoa e Nodestream (scambio di GPU usate e nuove tra operatori)

**Filtro 1: passano, con difesa debole all'inizio.** Stoa: richieste di quotazione con "Vetted dealers", "KYB and
counterparty checks, contracts, shipping, and settlement"; lo storico delle transazioni diventa il prezzo
[fonte: X2016]. Nodestream: "authorized reseller for Supermicro, HPE, Dell, Lenovo, and TD Synnex" (contratti con i
produttori) e controlli KYB/AML e sull'export [fonte: X2017 r.38].
**Per un fondatore solo:** la rete di rivenditori e lo status di rivenditore autorizzato richiedono mesi e un
bilancio [stima]; il software no.

**Ricavi dimostrati: no.** Solo volumi: Stoa "$300M+ in RFQs" nel primo mese [fonte: X2016 r.90]; Nodestream un desk
che "has closed $330 million in hardware deals" [fonte: X2017 r.37]. Sono volumi trattati, non ricavi. **Mi fermo qui.**

### 7. Compute Exchange e Shadeform (broker della capacità)

**Filtro 1: debole.** Compute Exchange: un posto unico per comprare capacità "across more than 100 providers"
[fonte: X2015 r.67], fondata da Don Wilson (DRW) con il CEO di Silicon Data. Shadeform: GPU da "23 different
providers", "only $2 million in funding", e ora gran parte dei ricavi viene dall'intermediazione di cluster grandi in
Asia [fonte: X2036 r.41-43]. La difesa è la rete di fornitori con accordi, che si costruisce in mesi [stima]; il
pannello che confronta i prezzi è solo codice.
**Ricavi dimostrati: no.** **Mi fermo qui.**

### 8. Runpod (cloud GPU per sviluppatori, senza data center propri) - nato a fine 2021, fuori di poco dalla finestra

**Filtro 1: passa.** Per copiarlo non basta il software: servono capacità GPU in piena scarsità, ottenuta con
"revenue-share partnerships with data centers" [fonte: X2070 r.93], e una base di "1.2 million developers"
[fonte: X2069 r.58]. Il codice si rifà in mesi [stima]; la capacità in un mercato dove i neocloud chiedono anticipi
fino al 100% no [fonte: X2050 r.72].
**Per un fondatore solo:** nel 2022 sì (due fondatori, senza capitale, con accordi a percentuale con i data center
[fonte: X2070]); nel 2026 no, perché la capacità libera manca [deduzione da X2050].

**Ricavi dimostrati: sì.** 325 M$ di ARR a ottobre 2026, da 120 M$ a gennaio (2,71 volte) [fonte: X2069 r.56-58;
X2070 r.73; calcolo X2_calcoli]. Numero dichiarato dall'azienda, non un bilancio.

**Angolo servito male:** team europei che devono stare fuori dalla giurisdizione USA (CLOUD Act) per dati sensibili.
Runpod è una società USA; le opzioni H100 "EU-incorporated" sono OVHcloud, Hetzner e Gcore, con "smaller GPU
catalog, no H200 or B200" [fonte: X2072 r.121 e r.~440].

**Disponibilità a pagare:** su AWS Francoforte 1.000 ore di H100 costano 12.300 $, cioè 12,30 $/h, 9,46 volte lo spot
dei neocloud a 1,30 $/h [fonte: X2072 r.422; calcolo X2_calcoli]. Chi paga 12,30 $/h per restare in un'area UE
dimostra che paga per il luogo. Non ho la quota di questi clienti.

**Motivo per essere scelti (non il prezzo):** società UE, nessuna esposizione al CLOUD Act, catalogo più ampio.
**Cosa lo chiude:** servono GPU fisiche in Europa, cioè capitale o accordi coi data center: **non fattibile per noi**.

### 9. Scimplify (materiali e chimica speciale da fonti non cinesi) - nato nel 2023

**Filtro 1: passa.** Copiarlo richiede "a network of more than 500 manufacturing facilities", scienziati propri (circa
70) e laboratori a Bengaluru e Hyderabad [fonte: X2061 r.86 e seguenti]; il software (Scinode) è una piccola parte:
2 M$ dei 25 raccolti [fonte: X2061]. Sacra: i ricavi vengono da "a chemical supply business ... rather than a
subscription fee" [fonte: X2062 r.123]. Tempo [stima]: anni.
**Per un fondatore solo: no** (chimica, fabbriche, qualifiche).

**Ricavi dimostrati: sì.** Run rate annuo di "about $200 million", triplicato in un anno; USA 60 M$ (30%); fondata
nel 2023 [fonte: X2061 r.80, r.89; X2062; calcolo X2_calcoli]. Numero dichiarato dal cofondatore a TechCrunch e
ripreso da Sacra, non un bilancio. È ricavo di vendita di prodotti, non di software.

**Angolo servito male:** "About 90% of Scimplify's manufacturing currently takes place in India" [fonte: X2061]:
i produttori europei che vogliono una seconda fonte in Europa (per CRMA o per la difesa) non sono serviti con
produzione locale. **Disponibilità a pagare:** non trovata con fonti (nessun listino). **Non fattibile per noi.**

### 10. FluxCo e Applied Kinetics (trasformatori e quadri elettrici scarsi)

**Filtro 1: passa a metà.** FluxCo compra da "more than 150 manufacturers" [fonte: X2027 r.25]; Applied Kinetics
mette insieme fabbriche partner e controllo qualità vicino al cantiere [fonte: X2021]. La vera barriera la descrive
un broker: "qualification rules, vendor lists, and internal hierarchies" di utility ed EPC [fonte: X2022 r.261]:
è una difesa di regole e rete che si guadagna in mesi o anni [stima].
**Ricavi dimostrati: no** (FluxCo 26 M$ raccolti; Applied Kinetics in YC autunno 2026, "does not disclose completed
order volumes" [fonte: X2021]). **Mi fermo qui.** Prova utile di disponibilità a pagare per il futuro: un broker
aggiunge "12% to 15% to factory cost" [fonte: X2022 r.260], cioè 120-150 mila $ su 1 M$ di fabbrica
[calcolo X2_calcoli].

### 11. Software per l'origine di magneti, tantalio e tungsteno (DFARS 252.225-7052, dal 1/1/2027)

La regola è vera e vicina: dal 1/1/2027 il contraente non può consegnare materiale "mined, refined, separated,
melted, or produced in any covered country", per i magneti NdFeB "the entire supply chain from mining"
[fonte: X2063 r.225, r.237], con obbligo di riportarla nei subcontratti di ogni livello [fonte: X2063].
"There is no government origin certificate" [fonte: X2065 r.60]; rischio False Claims Act [fonte: X2058].

**Filtro 1: per i nuovi (Certivo, LeanSupplAI) scartato.** Il prodotto è codice più dati pubblici. La difesa vera
ce l'hanno i vecchi: Assent ("Over 1,000 manufacturers" e la rete di fornitori che rispondono [fonte: X2066 r.370]) e
Z2Data (database di componenti e campagne verso i fornitori [fonte: X2064]). Nessuno dei due è nato nel 2023-2026.
**Scartato al filtro 1** per i nuovi; la versione italiana (subfornitori italiani di programmi USA) non è stata
verificata.

### 12. Tracciabilità e ricerca di componenti (Minespider, Zenode, Amplio)

- **Minespider:** integrazione con Minsur, "10 percent of the world's tin" [fonte: X2024 r.116]; è un'integrazione
  vera, ma l'azienda è del 2017 circa e non ci sono ricavi. **Mi fermo al passo 2.**
- **Zenode** (componenti alternativi) e **Amplio** (rischio di carenza dal BOM + mercato delle eccedenze): codice
  più database di componenti che altri hanno già [fonte: X2026; X2023]. **Scartati al filtro 1.**

### 13. Indice europeo dei prezzi GPU con protezione regolatoria (idea mia, controllata)

Idea: un indice registrato secondo il Regolamento UE sui benchmark (BMR) avrebbe una barriera di regole.
**Cade:** dal 1/1/2026 "non-significant benchmarks will no longer be within scope of any part of the EU BMR"
[fonte: X2068 r.472]. Un indice piccolo non ha bisogno di autorizzazione, quindi nessuna barriera.
**Scartato al filtro 1.**

---

## Classifica delle coppie che passano il filtro 1 (dalla più forte)

| # | Prodotto | Filtro 1 | Ricavi dimostrati | Fattibile per un fondatore solo con budget minimo |
|---|---|---|---|---|
| 1 | Scimplify (materiali non cinesi) | sì: 500+ fabbriche, laboratori, scienziati | sì, ~200 M$ di run rate (dichiarato) | **no** |
| 2 | Runpod (cloud GPU senza data center propri) | sì: capacità a contratto, 1,2 M di sviluppatori | sì, 325 M$ di ARR (dichiarato); nato a fine 2021 | **no** nel 2026 (manca la capacità) |
| 3 | SF Compute | sì: cluster, contratti, liquidità | no (contratti per 245 M$, ricavi non dichiarati) | no |
| 4 | Silicon Data, Ornn | sì: dati contribuiti, IOSCO, borse | no | no |
| 5 | American Compute, Barkr, Arbol, Epoka | sì: dati delle vendite, licenze, capitale | no | no |
| 6 | Stoa, Nodestream, FluxCo | sì, debole all'inizio: reti di operatori, rivenditore autorizzato, liste fornitori | no (solo volumi) | non nei primi mesi |

**Conclusione onesta:** in questo tema le difese vere sono capitale, licenze, cluster fisici, fabbriche o dati di
transazioni accumulati in anni. Nessuna delle coppie che passa il filtro 1 con ricavi dimostrati è raggiungibile da un
fondatore italiano solo con budget minimo. Non chiudo il tema: è il risultato di 34 ricerche e 64 pagine, non una
prova che non ci sia nulla. Il buco più vicino al fattibile, **non provato**, è a parte qui sotto.

## Il buco più vicino al fattibile (non provato, da rivedere)

Le perizie delle GPU in garanzia per chi finanzia in Europa: società di leasing e noleggio operativo (CHG-Meridian
[fonte: X2056], HPE Financial Services, piattaforme come PagaRent, 5 M€ di fatturato nel 2024 [fonte: X2055 r.120]).
Oggi i prestatori più rigidi accettano solo Blackwell e AMD nuovi: la lista di USD.AI esclude Hopper e A100
[fonte: X2031 r.184], e il prestito minimo è di 5 M$ (cluster da 6,25 M$) [fonte: X2031; calcolo X2_calcoli].
Quindi chi ha in Europa server H100/A100 o cluster piccoli non trova chi lo perizia e lo finanzia [deduzione].
**Contro:** la difesa (dati delle vendite concluse) il primo giorno non c'è; American Compute ne ha 76.000
[fonte: X2047]; nessun ricavo dimostrato per nessuno della categoria. Per regola resta fermo al passo 2.

## Cosa non ho potuto verificare

- I ricavi di SF Compute, Silicon Data, Ornn, American Compute, Barkr, Stoa, Compute Exchange, Shadeform, FluxCo: nessun
  numero pubblico trovato (CB Insights e FourWeekMBA bloccati).
- I numeri di Runpod e Scimplify sono dichiarati dalle aziende (comunicato stampa, intervista), non da bilanci.
- La prima pagina su Scimplify (X2059, TechBuzz) è scritta male e in parte sbagliata (lo descrive come software): ho
  usato solo TechCrunch e Sacra.
- Se i subfornitori italiani di programmi del Dipartimento della Difesa USA ricevono già la clausola DFARS 7052 nei
  loro contratti, e quanti sono.
- Se un fornitore italiano di GPU (Seeweb, Aruba, Fastweb) permetterebbe di rivendere la capacità riservata dai suoi
  clienti (nessuna pagina letta).
- Le pagine 10-20 del rapporto Barkr (X2039) non le ho lette.
- Nessun cliente contattato, come da istruzioni: la disponibilità a pagare di un cliente italiano non è verificata.
