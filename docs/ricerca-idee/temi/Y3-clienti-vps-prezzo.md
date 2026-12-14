# Y3 - Clienti VPS (KVM/Proxmox), spesa in RAM, prezzo contro AMD MEXT (14/12/2026)

**Cosa vendiamo e a chi:** software per aziende che affittano server virtuali (VPS) su KVM/Proxmox, che sposta la
memoria fredda delle VM su NVMe locale o nella RAM libera di server vicini, così ogni server ospita più VM con la stessa
RAM. Prezzo: pilot fisso, poi 25% della RAM risparmiata verificata. Concorrente diretto: AMD MEXT. Ogni numero fuori da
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
| 1 | Hetzner Online | DE | "We are running KVM as a hypervisor" [Y3039] | "several thousand servers" (Hetzner su di sé) [Y3009] | non trovato (bilancio in Bundesanzeiger non scaricato) |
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
| 1.240 $ (19,4 $/GB) | "benchmark" Samsung modulo server 64 GB | estate 2026 | [W1010] |
| +13-18% / +10-15% sul trimestre | contratti server 3Q26 / DRAM convenzionale 4Q26 (TrendForce) | 2026 | [Y3023], [Y3019] |
| 2.488,00 $ (38,9 $/GB) e 2.799,99 $ (43,75 $/GB) | dettaglio Amazon, NEMIX RDIMM 4800/5600 | 14/12/2026 | [Y3017], [Y3016] |
| 890-1.200 $ | usato, ultimi 12 mesi (+310% sull'anno) | 2026 | [Y3018] |

Stima per dicembre in contratto [deduzione]: 1.240 $ x 1,10-1,15 = **1.364-1.426 $ (21,3-22,3 $/GB)**. Il prezzo
contrattuale esatto di dicembre non è pubblico (TrendForce dietro abbonamento [Y3020, Y3021]).

**Quota della RAM nel costo di un server (fonti in disaccordo):**
- ~50% nel 2023, 60-90% a metà 2026, media ~75% [RV002] (articolo di giornale, cita MEXT/Counterpoint).
- "DRAM is 50% of the cost of individual server" (slide di Smerdon/MEXT, quindi **venditore**) [Y1014].
- Creative Strategies (19/2/2026): "40-50%" del costo di un server in un paragrafo, "65-70%" in un altro della stessa
  pagina [Y3028]: contraddizione interna, segnalata.
- Gartner "59% nel 2026": solo nel riassunto della ricerca, pagina SHI **bloccata** [Y3027, Y3030]: non verificato.
- AMD: una configurazione da ~25.000 $ nove mesi prima ora quotata 35-40.000 $ [Y3029].
Intervallo usabile: **50-75%**.

**Spesa in RAM di un provider** (programma `calcoli/Y3_ram_vps_prezzo.py`, secondo modo in moduli da 64 GB
`calcoli/Y3_ram_vps_prezzo.awk`, risultati identici in `.out` e `_awk.out`).
Cosa si conta: RAM installata (server x 512 GB x $/GB) e spesa annua = quella cifra divisa per 5 anni di vita.
512 GB per server: HorizonIQ ha 9,7 TB su 19 nodi = ~511 GB per nodo [Y3047, deduzione]. Vita 5 anni: **ipotesi mia**.

| Server | RAM installata (contratto 19,4-22,3 $/GB) | Spesa/anno contratto | RAM installata (dettaglio 38,9-43,75 $/GB) | Spesa/anno dettaglio |
|---|---|---|---|---|
| 100 | 0,99-1,14 M$ | 198.000-228.000 $ | 1,99-2,24 M$ | 398.000-448.000 $ |
| 1.000 | 9,9-11,4 M$ | 1,98-2,28 M$ | 19,9-22,4 M$ | 3,98-4,48 M$ |

Segnale coerente: OVHcloud ha messo nel capex FY26 ~49,5 M€ di componenti memoria e disco per il FY27 [Y3042].

## 3. Prezzo a confronto: noi (25%) contro MEXT (3,99 $/GB/anno)

**Su quale base è il 3,99 $/GB?** Il comunicato di lancio dice solo "licensed as a subscription with an annual list price
of $3.99 / GB" [Y3001]; RV002 dice "$3.99 per GB per year" [RV002]. **Nessuna fonte letta dice se il GB è di DRAM, di
memoria estesa (flash) o di capacità totale.** mext.ai ora rimanda ad AMD, senza prezzi [Y3010]; archive.org bloccato
[Y3015]. Dopo l'acquisto AMD lo vende come licenza tramite OEM, solo su hardware AMD [Y1008, letto da Y1]. Calcolo
quindi due casi: A = per GB di DRAM del server (512 GB); B = per GB spostato su flash (= GB risparmiati).

Server 512 GB. Noi = 25% del valore della RAM non comprata (una tantum). MEXT su 5 anni.

| Risparmio | GB | Noi, contratto 21,3-22,3 $/GB | Noi, dettaglio 38,9-43,75 $/GB | MEXT caso B (5 anni) | MEXT caso A (5 anni) |
|---|---|---|---|---|---|
| 10% | 51,2 | 273-285 $ | 498-560 $ | 1.021 $ (204 $/anno) | 10.214 $ (2.043 $/anno) |
| 20% | 102,4 | 546-570 $ | 995-1.120 $ | 2.043 $ (409 $/anno) | 10.214 $ |
| 30% | 153,6 | 818-856 $ | 1.493-1.680 $ | 3.064 $ (613 $/anno) | 10.214 $ |

**Risposta: siamo più economici.** Sui 5 anni MEXT costa 1,8-4,1 volte noi (caso B) e 6-41 volte (caso A).
Eccezione: se il cliente usa MEXT meno di **1,2-1,4 anni** (prezzi contratto) o **2,4-2,7 anni** (prezzi dettaglio),
MEXT caso B costa meno di noi [calcolo D nei due programmi].
Fatto notevole [deduzione]: MEXT caso B su 5 anni = 19,95 $ per GB risparmiato, cioè **90-103% del prezzo contrattuale
della RAM**: a prezzi di contratto MEXT si mangerebbe quasi tutto il risparmio. Il caso A sopra il 10-30% di risparmio
costa più della RAM risparmiata: ha senso solo con risparmi del 50% (la configurazione che MEXT consiglia [RV002, Y1002]).

**Attenzione:** il confronto vale se il nostro 25% è calcolato sul prezzo d'acquisto della RAM. Se lo calcolassimo sul
valore di rivendita (RAM venduta come VM in più), il nostro prezzo sarebbe più alto: non l'ho calcolato.

## 4. Segnali di domanda: provider che hanno alzato i prezzi nel 2026

| Provider | Data | Aumento | Motivo dichiarato | Fonte |
|---|---|---|---|---|
| Hetzner | annuncio feb., in vigore 1/4/2026 | nuovi ed esistenti (percentuale non letta in pagina intera) | costi di esercizio e hardware "increased dramatically" | [Y3009], [W1018] |
| Hetzner | 15/6/2026 (nuovi ordini e rescale) | media +99% Germania, +158% USA, ~+78% Singapore; CPX41 USA da 38,99 a 120,49 €; CX/CAX +30-38%, CCX/CPX +107-204% | costi d'acquisto hardware | [Y3005], [Y3008] |
| OVHcloud | da settembre 2026 | server in affitto +40-59%, server gaming 2026 +87%; rinnovi su hardware 2024 aumento 3-6 volte minore | memoria pagata 6x in un anno, 9x a settembre, 12x previsto l'anno dopo (dichiarazione del CEO) | [W4011]; risultati FY26: "measured adjustments to our pricing" per RAM e storage [Y3042] |
| Leaseweb | contratti nuovi dal 1/8/2026 | media +20% (NL e DE +16%, UK +24%, USA +41%) | carenza di chip memoria e storage, IP, inflazione; costi VPS "+49% da inizio 2026" | [Y3006] |
| Scaleway | 1/6/2026 | istanze PRO2/GP1/DEV1 ~+2%; serverless +39-100% | inflazione, hardware, IP | [Y3008] (riassunto di terzi) |
| IONOS | 2026 | VPS, percentuale non indicata | costi di esercizio e sicurezza (la RAM non è nominata) | [Y3007] |
| Contabo | 2026 | percentuali non lette (blog bloccato) | titoli "RAMageddon" sul blog | [Y3003, Y3004 bloccate] |

## Scheda

- **Cosa vendiamo e a chi:** vedi in cima.
- **(1) Chi lo vende già:** AMD MEXT (ex startup, 39 dipendenti, acquisita da AMD nel 2026 [RV002]); 3,99 $/GB/anno
  prima dell'acquisto [Y3001]; ora licenza via OEM, solo AMD [Y1008]; casi dichiarati: studio di Hollywood, produttore
  di chip, azienda di videogiochi [Y3001] (**venditore**). Nessun caso VPS/hosting dichiarato nelle fonti lette.
- **(2) Se lo fanno in casa?** Non cercato in questo giro (fuori dalle 4 domande).
- **(3) Chi paga e quanto:** provider con 100-1.000 server spendono ~0,2-4,5 M$/anno in RAM (tabella sezione 2); hanno
  alzato i prezzi del 16-200% nel 2026 (sezione 4). Con risparmio del 20% e prezzi di contratto, 1.000 server valgono
  per noi ~546.000-570.000 $ una tantum [calcolo, deduzione]. Se pagano: non verificabile.
- **(4) Difendibile?** Non analizzato in questo giro.
- **Il modo diverso:** MEXT è per un solo server (DRAM + flash locale) e dopo l'acquisto è legato ad AMD [Y1008]; noi
  su KVM/Proxmox qualsiasi CPU, anche RAM di server vicini, e paghi solo se risparmi. Il prezzo regge il confronto.
- **Esito:** **candidato forte sul prezzo e sulla domanda** (deciso da Claude, da rivedere). Restano da verificare la
  tecnica (quanto risparmio reale su VPS) e la base del prezzo MEXT.

## Cosa non ho potuto verificare

- Base del prezzo MEXT (GB di DRAM o di flash); prezzo MEXT dopo l'acquisto AMD.
- Prezzo contrattuale esatto della RDIMM 64 GB a dicembre 2026 (stima 21,3-22,3 $/GB da catena di fonti).
- KVM per Contabo, DigitalOcean, Vultr, Linode, Scaleway, Leaseweb, UpCloud (pagine bloccate o senza la parola).
- Fatturato di Hetzner, netcup, Contabo, Ikoula, Squark, Webglobe, Seeweb (registri non scaricati).
- Quota RAM nel costo del server: fonti tra 50% e 75%, Gartner 59% non letto.
- Vita dei server 5 anni e 512 GB per server: ipotesi (il secondo ha un solo appoggio, HorizonIQ).
- Percentuali Hetzner di aprile e di Contabo (pagine bloccate).
