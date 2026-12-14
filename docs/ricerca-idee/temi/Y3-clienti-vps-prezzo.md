# Y3 - Clienti VPS (KVM/Proxmox), spesa in RAM, prezzo contro AMD MEXT (14/12/2026)

**Cosa vendiamo e a chi:** software per aziende che affittano server virtuali (VPS) su KVM/Proxmox, che sposta la
memoria fredda delle VM su NVMe locale o nella RAM libera di server vicini, così ogni server ospita più VM con la stessa
RAM. Prezzo: pilot fisso, poi 25% del risparmio verificato (definizione unica in sezione 3: acquisto di RAM evitato
per anno, solo sulla parte in più rispetto alla configurazione gratuita). Concorrente diretto: AMD MEXT. Ogni numero fuori da
questa riga (RAM dei PC, server AI/GPU, hyperscaler) non è contato.

## Fonti

**Lette (prefisso Y3), 44 file (61 scaricati in tutto, 16 bloccati, Y3024 scaricata ma non letta):** Y3001 (comunicato lancio MEXT), Y3005 (heise Hetzner giugno), Y3006 (Leaseweb), Y3007
(IONOS aiuto prezzi VPS), Y3008 (webhosting.today Contabo 500k), Y3009 (Hetzner comunicato aprile), Y3010 (mext.ai, ora
rimanda alla pagina AMD), Y3016-Y3017 (prezzi Amazon RDIMM 64 GB), Y3018 (amcompute usato), Y3019 (TrendForce 4Q26),
Y3020-Y3021 (TrendForce bollettini, solo sommario), Y3023 (TrendForce 3Q26), Y3024 (non letta: RAM per PC, fuori tema),
Y3026 (Counterpoint via GamesBeat), Y3028 (Creative Strategies), Y3029 (blog AMD), Y3031-Y3034 (Proxmox: Ikoula,
Webglobe, EdgeUno, indice storie), Y3035 (netcup), Y3036 (Hostinger VPS), Y3037 (Hetzner FAQ server), Y3039 (Hetzner FAQ
tecnica), Y3041 (DigitalOcean ricavi), Y3042 (OVHcloud FY26), Y3043 (forum DigitalOcean, risposta non caricata), Y3044
(glossario DigitalOcean, senza la voce), Y3045-Y3047 (Proxmox: Squark, X2com, HorizonIQ), Y3049 (UpCloud, non nomina
KVM), Y3051 (RackNerd), Y3052 (OVHcloud VPS KVM), Y3053 (Contabo aiuto), Y3055 (IONOS FY2025), Y3056 (Hostinger KVM),
Y3058-Y3061 (OpenStack marketplace: Infomaniak, OVH, elenco, VEXXHOST), Y3064-Y3065 (Seeweb).
**Riletti da altri temi:** RV002, Y1002, Y1014 (parti sul costo), W1010, W1018, W4011.
Nota di metodo: per le pagine lunghe ho letto il testo togliendo le righe di menu molto corte (`awk 'length>N'`); i
punti citati li ho riletti nel contesto.

**Bloccate:** Y3002 (Raptor, 403), Y3003-Y3004 (blog Contabo, 403), Y3015 (archive.org, connessione chiusa), Y3022 e
Y3025 (Counterpoint, 403), Y3027 e Y3030 (SHI/Gartner, 403), Y3038 (Linode, 403), Y3040 (BusinessWire DigitalOcean,
403), Y3048 e Y3057 (Contabo, 403), Y3050 (Scaleway, 403), Y3054 (Vultr, 403), Y3062-Y3063 (OpenStack Cleura/NETWAYS,
404). Le pagine mext.ai/pricing e /faq rimandano alla stessa pagina AMD di Y3010 (copie cancellate).

## 1. Provider VPS/hosting con KVM o Proxmox (prova letta)

| # | Provider | Paese | Prova KVM/Proxmox | Dimensione pubblica | Fatturato pubblico |
|---|---|---|---|---|---|
| 1 | Hetzner Online | DE | "We are running KVM as a hypervisor" [Y3039] | "several thousand servers" (testo standard del comunicato, Hetzner su di sé [Y3009 r.201]: non usato come misura) | non trovato (bilancio in Bundesanzeiger non scaricato) |
| 2 | OVHcloud | FR | VPS KVM [Y3052]; Public Cloud OpenStack, hypervisor KVM [Y3059] | 250 MW connessi, 140 MW in uso [Y3042] | FY26 (a fine agosto 2026) 1.145,1 M€; Private Cloud 690,4; Public Cloud 255,1 [Y3042] |
| 3 | netcup | DE | "KVM-based root server" [Y3035] | non trovato | non trovato |
| 4 | Hostinger | LT | piani VPS "KVM 1/2/4/8" [Y3036]; pagina di aiuto sul KVM [Y3056] | non trovato | non trovato |
| 5 | Ikoula | FR | VPS migrati da Hyper-V a Proxmox VE, "most of their VPS business" [Y3031] | 52 dipendenti, 2 data center [Y3031] | non trovato |
| 6 | Webglobe | SK | da VMware a Proxmox VE, anche "customer virtual servers" [Y3032] | "several dozen clusters" [Y3034] | non trovato |
| 7 | Squark | FR | da VMware a Proxmox VE (KVM+LXC) [Y3045] | "thousands of VMs"; per zona 2.000 core e 30 TB di RAM; 15 dipendenti [Y3045] | non trovato |
| 8 | HorizonIQ | US | da VMware a Proxmox VE, 19 nodi [Y3047] | 300+ VM, 760 vCPU, 9,7 TB RAM [Y3047] | non trovato; licenze VMware >500.000 $/anno, Proxmox ~15.000 $ [Y3047] |
| 9 | EdgeUno | America Latina/EMEA | Proxmox VE in 25 sedi [Y3033] | >2.000 VPS [Y3033] | non trovato |
| 10 | X2com | NL | da VMware a Proxmox VE, ~300 VM [Y3046] (è un operatore telecom/ICT, non un puro VPS) | ~30 dipendenti, 500 rivenditori [Y3046] | non trovato |
| 11 | Seeweb (gruppo DHH) | IT | "Proxmox VPC", hypervisor Proxmox VE [Y3064]; partner Gold Proxmox [Y3034] | non trovato | non cercato (DHH è quotata) |
| 12 | Infomaniak | CH | OpenStack, hypervisor KVM [Y3058] | non trovato | non trovato |
| 13 | VEXXHOST | CA | OpenStack, hypervisor KVM; Montreal, Santa Clara, Amsterdam [Y3061] | non trovato | non trovato |
| 14 | RackNerd | US | "KVM VPS", 12 città [Y3051] | non trovato | non trovato |
| 15 | Contabo | DE | **KVM non verificato** (pagine Contabo bloccate); il centro aiuto parla solo di Proxmox/XenServer sui dedicati [Y3053] | 500.000 VPS, 275.000+ clienti, ~300 dipendenti [Y3008] | non trovato |

**Con KVM non verificato da me (pagine bloccate o senza la parola):** DigitalOcean (ricavi 2025 901 M$, previsione 2026
~1,1 mld $ [Y3041]; prova KVM non letta), IONOS (ricavi 2025 1.316,9 M€, 6,63 M clienti [Y3055]; quota VPS non
separata), Leaseweb (17.500 clienti [Y3006]), Scaleway, Vultr, Linode/Akamai, UpCloud [Y3049 non nomina KVM].

Quindi: **14 con prova letta + Contabo** (grande, ma senza prova KVM letta). Il requisito "15 con prova" è raggiunto
solo contando Contabo: lo dichiaro.

Fatturato: pubblico solo per i quotati (OVHcloud, IONOS, DigitalOcean). Per i piccoli/medi (Ikoula, Squark, netcup,
Hetzner) bisognerebbe scaricare i bilanci dai registri (Bundesanzeiger, Pappers/Infogreffe): **non fatto**.

**Dato utile per il prezzo [deduzione]:** HorizonIQ pagava >500.000 $/anno di licenze VMware per 19 nodi (~26.000 $ per
nodo all'anno) e ora ~15.000 $ in tutto [Y3047]. Mostra che i provider pagano il software di virtualizzazione, ma che
appena possono scappano da licenze care: un prezzo "a percentuale del risparmio" è coerente con questo comportamento.

## 2. Quanto spendono in RAM

**Prezzo DDR5 RDIMM 64 GB (dicembre 2026):**

| Prezzo | Tipo | Data | Fonte |
|---|---|---|---|
| 450 $ -> oltre 900 $ | contratto (Counterpoint) 4Q25 -> 1Q26 | feb. 2026 | [Y3026] |
| 1.240 $ (19,4 $/GB) | "benchmark" Samsung modulo server 64 GB | giugno 2026 ("around the same time" del COMPUTEX) | [W1010 r.71] |
| +13-18% / +10-15% sul trimestre | contratti server 3Q26 / DRAM convenzionale 4Q26 (TrendForce) | 2026 | [Y3023], [Y3019] |
| 2.488,00 $ (38,9 $/GB) e 2.799,99 $ (43,75 $/GB) | dettaglio Amazon, NEMIX RDIMM 4800/5600 | 14/12/2026 | [Y3017], [Y3016] |
| 890-1.200 $ | usato, ultimi 12 mesi (+310% sull'anno) | 2026 | [Y3018] |

Stima per dicembre in contratto [deduzione] (corretta dopo la revisione Y giro 1, M1): 1.240 $ è il riferimento
"around the same time" del COMPUTEX 2026, cioè giugno [W1010 r.71]; dopo vengono il 3Q26 (+13-18% [Y3023 r.73]) e il
4Q26 (+10-15% [Y3019 r.126]). Quindi 1.240 × 1,13-1,18 × 1,10-1,15 = **1.541-1.683 $ (24,1-26,3 $/GB)**
[`calcoli/Y_modello_unico.py` sezione 1 e `.awk`, uscite uguali]. Il prezzo contrattuale esatto di dicembre non è
pubblico (TrendForce dietro abbonamento [Y3020, Y3021]). Un provider con 100+ server compra a contratto o da
distributore, non al dettaglio Amazon: i prezzi al dettaglio restano solo come riferimento.

**Quota della RAM nel costo di un server (fonti in disaccordo):**
- ~50% nel 2023, 60-90% a metà 2026, media ~75% [RV002] (articolo di giornale, cita MEXT/Counterpoint).
- "DRAM is 50% of the cost of individual server" (slide di Smerdon/MEXT, quindi **venditore**) [Y1014].
- Creative Strategies (19/2/2026): "40-50%" del costo di un server in un paragrafo, "65-70%" in un altro della stessa
  pagina [Y3028]: contraddizione interna, segnalata.
- Gartner "59% nel 2026": solo nel riassunto della ricerca, pagina SHI **bloccata** [Y3027, Y3030]: non verificato.
- AMD: una configurazione da ~25.000 $ nove mesi prima ora quotata 35-40.000 $ [Y3029].
Intervallo usabile: **50-75%**.

**Spesa in RAM di un provider** (programma `calcoli/Y_modello_unico.py` sezione 4; secondo modo `.awk`, uscite uguali).
Cosa si conta: RAM installata (server × R × $/GB) al prezzo contrattuale di dicembre, e la stessa cifra / 5 anni.
- **R = RAM per server: intervallo 256-768 GB, nessuna fonte dà il valore tipico** (revisione, M2). Appoggi: Hetzner
  AX162 (EPYC 48 core) si vende con 128 GB "up to 512 GB" [Y2020 r.177, r.198]; HorizonIQ ha 9,7 TB di RAM **delle VM**
  su 19 nodi in cluster HA [Y3047 r.301-308], quindi ≥ ~511 GB installati per nodo (in HA serve scorta per il
  failover) [deduzione]; Squark ha 2.000 core e 30 TB di RAM per zona [Y3045 r.297], cioè 15 GB per core, coerente con
  l'intervallo per nodi da qualche decina di core [deduzione]. Il vecchio "512 GB da HorizonIQ" leggeva come RAM installata la RAM
  delle VM: corretto.
- **È un valore di rimpiazzo, non la spesa vera** (revisione, M3, accettato): server comprati nel 2023-2025 hanno
  pagato la RAM 3,5-5 volte meno [RV002 r.44]. Il risparmio si incassa quando il provider compra server nuovi o
  rinnova. Per questo il modello di prezzo unico divide per 5 anni: in regime ogni anno si rinnova 1/5 del parco.

| Server | RAM installata (24,1-26,3 $/GB, R 256-768 GB) | Acquisto RAM per anno in regime (/5) |
|---|---|---|
| 100 | 0,62-2,02 M$ | 123.000-404.000 $ |
| 1.000 | 6,2-20,2 M$ | 1,23-4,04 M$ |

Segnale coerente: OVHcloud ha messo nel capex FY26 ~49,5 M€ di componenti memoria e disco per il FY27 [Y3042].

## 3. Prezzo a confronto: noi contro MEXT (3,99 $/GB/anno), col modello di prezzo unico

(Riscritta dopo la revisione Y giro 1, rilievi C1, M1, B2, B3. La versione precedente confrontava un nostro 25% una
tantum con MEXT su 5 anni, e Y2 usava un altro modello: superata.)

**Su quale base è il 3,99 $/GB?** Il comunicato di lancio dice solo "licensed as a subscription with an annual list price
of $3.99 / GB" [Y3001]; RV002 dice "$3.99 per GB per year" [RV002]. **Nessuna fonte letta dice se il GB è di DRAM, di
memoria estesa (flash) o di capacità totale.** Indizi nei due sensi in Y1 sezione 1d (Y1001 r.316-322, RW004 r.65
verso B; Y1014 r.328-342 verso A): la base resta **non verificata**. mext.ai ora rimanda ad AMD, senza prezzi [Y3010];
archive.org bloccato [Y3015]; una ricerca del 14/12/2026 non trova un prezzo dopo l'acquisto. Due casi: A = per GB di
DRAM del server (R GB); B = per GB spostato su flash (= GB liberati).

**Modello di prezzo unico (uguale in Y1, Y2, Y3):** risparmio verificato all'anno = GB liberati in più rispetto alla
configurazione gratuita × prezzo d'acquisto contrattuale / 5 anni; a noi 25%, dopo un pilot a prezzo fisso. Con
24,1-26,3 $/GB: **noi = 1,20-1,32 $ per GB liberato per anno**. Tutti e due i prezzi sono quindi "per anno": il
confronto non dipende più da quanti anni il cliente tiene il prodotto.

Un server da 512 GB, $/anno (programma `calcoli/Y_modello_unico.py` sezione 2; per 256 e 768 GB tutto scala):

| Risparmio | GB liberati | Noi | MEXT caso B | MEXT caso A |
|---|---|---|---|---|
| 10% | 51,2 | 62-67 $ | 204 $ | 2.043 $ |
| 20% | 102,4 | 123-135 $ | 409 $ | 2.043 $ |
| 30% | 153,6 | 185-202 $ | 613 $ | 2.043 $ |
| 50% | 256 | 308-337 $ | 1.021 $ | 2.043 $ |

**Risposta: con un solo modello di prezzo siamo più economici in tutti e due i casi.** Per GB liberato MEXT costa
**3,0-3,3 volte** noi nel caso B e **6,1-33 volte** nel caso A (dal 50% al 10% di risparmio). Il rapporto non dipende
dalla RAM per server. Questo vale per il listino MEXT di prima dell'acquisto; il prezzo AMD di oggi non è pubblico.
Nota (B2, corretta): MEXT caso A su 5 anni costa 1,5-1,7 volte il valore della RAM liberata anche al 50% di risparmio
(la configurazione che MEXT consiglia [RV002, Y1002]); al 10% costa 7,6-8,3 volte.
Il valore che il cliente tiene: col nostro modello il 75% del risparmio; con MEXT caso B il risparmio annuo per GB
(4,8-5,3 $) meno 3,99 $, cioè solo il 17-24% [`Y_modello_unico.py` sezione 6 e `.awk`, uscite uguali].

## 4. Segnali di domanda: provider che hanno alzato i prezzi nel 2026

| Provider | Data | Aumento | Motivo dichiarato | Fonte |
|---|---|---|---|---|
| Hetzner | annuncio feb., in vigore 1/4/2026 | nuovi ed esistenti (percentuale non letta in pagina intera) | costi di esercizio e hardware "increased dramatically" | [Y3009], [W1018] |
| Hetzner | 15/6/2026 (nuovi ordini e rescale) | media +99% Germania, +158% USA, ~+78% Singapore; CPX41 USA da 38,99 a 120,49 €; CX/CAX +30-38%, CCX/CPX +107-204% | costi d'acquisto hardware | [Y3005], [Y3008] |
| OVHcloud | da settembre 2026 | server in affitto +40-59%, server gaming 2026 +87%; rinnovi su hardware 2024 aumento 3-6 volte minore | memoria pagata 6x in un anno, 9x a settembre, 12x previsto l'anno dopo (dichiarazione del CEO) | [W4011]; risultati FY26: "measured adjustments to our pricing" per RAM e storage [Y3042] |
| Leaseweb | contratti nuovi dal 1/8/2026 | media +20% (NL, DE e CA +16%, UK +24%, USA +41%, Giappone +7%); i **prezzi** VPS sono saliti "by as much as 49% since early 2026" (fino a, non media; sono prezzi, non costi) | carenza di chip memoria e storage, IP, inflazione | [Y3006 r.73-104] (corretto dopo la revisione, M8) |
| Scaleway | 1/6/2026 | istanze PRO2/GP1/DEV1 ~+2%; serverless +39-100% | inflazione, hardware, IP | [Y3008] (riassunto di terzi) |
| IONOS | 2026 | VPS, percentuale non indicata | costi di esercizio e sicurezza (la RAM non è nominata) | [Y3007] |
| Contabo | 2026 | percentuali non lette (blog bloccato) | titoli "RAMageddon" sul blog | [Y3003, Y3004 bloccate] |

**Forbice degli aumenti 2026 (solo server, VPS e istanze; esclusi serverless, DNS e rete, fuori dalla nostra riga):**
14 voci da Hetzner, OVH, Leaseweb (per paese) e Scaleway; **da +2% a +204%, mediana dei punti medi circa +37%**
(quartili +16% e +87%) [`calcoli/Y_modello_unico.py` sezione 5 e `.awk`, uscite uguali]. Il "Total 20%" e il "fino a
49%" di Leaseweb non sono contati per non contare due volte. Hetzner CX/CAX e CCX/CPX vengono da una fonte di terzi
[Y3008]. Le voci non pesano per numero di clienti: la mediana dice "di solito decine di punti", non una media di
mercato.

## Scheda

- **Cosa vendiamo e a chi:** vedi in cima.
- **(1) Chi lo vende già:** AMD MEXT (ex startup, 39 dipendenti, acquisita da AMD nel 2026 [RV002]); 3,99 $/GB/anno
  prima dell'acquisto [Y3001]; ora licenza via OEM, solo AMD [Y1008]; casi dichiarati: studio di Hollywood, produttore
  di chip, azienda di videogiochi [Y3001] (**venditore**). Nessun caso VPS/hosting dichiarato nelle fonti lette.
- **(2) Se lo fanno in casa?** Non cercato in questo giro (fuori dalle 4 domande).
- **(3) Chi paga e quanto:** provider con 100-1.000 server comprano in regime ~0,12-4,0 M$/anno di RAM a prezzi di
  dicembre (sezione 2, valore di rimpiazzo); hanno alzato i prezzi del 2-204% nel 2026, mediana ~37% (sezione 4). Col
  modello di prezzo unico il **tetto** per 100 server è circa 1.400-27.000 $/anno (Y2 sezione 3, tiering intero);
  il nostro è la parte in più rispetto alla configurazione gratuita (Δ rispetto alla configurazione gratuita: vedi
  lab/pool-misura/README.md). Se pagano: non verificabile.
- **(4) Difendibile?** Non analizzato in questo giro.
- **Il modo diverso:** MEXT è per un solo server (DRAM + flash locale), supportato solo nella VM ospite (regola di
  supporto, non limite tecnico provato: Y1 1b) e annunciato solo AMD [Y1008]; noi su KVM/Proxmox qualsiasi CPU, anche
  RAM di server vicini, e paghi solo sul risparmio in più rispetto alla configurazione gratuita. Il prezzo regge il
  confronto col modello unico: MEXT costa 3,0-3,3 volte noi (caso B) e 6,1-33 volte (caso A) per GB liberato.
- **Esito (allineato a Y1 dopo la revisione, A4):** il **prezzo** resta favorevole a noi, ora con un solo modello e
  nei due casi MEXT; la **domanda** ha un segnale (aumenti di prezzo 2026) ma nessun cliente pagante verificato.
  Esito dell'idea: **candidato debole-medio, NON scartato**, come Y1 (deciso da Claude, da rivedere). Non è "forte"
  perché i punti (2) e (4) non sono analizzati qui e il guadagno in più rispetto a zswap/DAMON/Senpai gratuiti non è
  ancora misurato (lab/pool-misura).

## Cosa non ho potuto verificare

- Base del prezzo MEXT (GB di DRAM o di flash); prezzo MEXT dopo l'acquisto AMD.
- Prezzo contrattuale esatto della RDIMM 64 GB a dicembre 2026 (stima 24,1-26,3 $/GB da catena di fonti).
- KVM per Contabo, DigitalOcean, Vultr, Linode, Scaleway, Leaseweb, UpCloud (pagine bloccate o senza la parola).
- Fatturato di Hetzner, netcup, Contabo, Ikoula, Squark, Webglobe, Seeweb (registri non scaricati).
- Quota RAM nel costo del server: fonti tra 50% e 75%, Gartner 59% non letto.
- Vita dei server 5 anni: ipotesi. RAM per server: intervallo 256-768 GB, nessuna fonte dà il valore tipico.
- Percentuali Hetzner di aprile e di Contabo (pagine bloccate).
