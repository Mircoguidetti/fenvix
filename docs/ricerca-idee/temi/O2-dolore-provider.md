# O2 — Candidato 1 (memoria a livelli per host KVM, venduta a hosting provider): il dolore della RAM nel 2026 detto dai provider, i pannelli, Sangfor, quanti provider medi

Ricerca del 13/12/2026 notte, giro 10. Prefisso ID: O2. Ruolo: avvocato del diavolo, poi difensore.
Lette prima: `istruzioni-giro10.md`, `istruzioni-ricercatori.md`, `istruzioni-giro4.md`, memo
`docs/memos/ricerca-prodotto-14-12.md`, schede `temi/M1-hosting-chi-compra.md`, `temi/K2-memoria-livelli-mercato.md`,
`registro.md` (righe del candidato 1), parti su Sangfor di `temi/M2` e `temi/M3`.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (pagine lette):** annunci di rincaro 2026 con date e cifre di Hetzner (4 comunicati ufficiali), OVHcloud
  (2 pagine ufficiali + dichiarazioni del CEO Klaba riportate da The Register), netcup (CEO nel forum ufficiale + pagina
  ufficiale), IONOS (pagina ufficiale), Leaseweb (2 pagine ufficiali), Contabo (registro prezzi di terzi), Scaleway e
  Hostinger (solo da articolo di terzi); **Sangfor memory tiering letto per la prima volta** (stampa italiana con
  dichiarazioni del presales manager Sangfor Italia, distributore cinese con dati IDC, rivenditore, stampa tedesca);
  pannelli (SolusVM, Virtualizor, Virtuozzo, Proxmox, VirtFusion da terzi); sondaggio WebPros/CloudLinux su 446
  provider; conteggio dei provider medi UE27 in due modi (Eurostat e PeeringDB), con programma e uscite.
- **NON verificato:** prezzi 2026 di Aruba, Register, Seeweb, Vultr, Akamai/Linode, DigitalOcean dai loro siti (non
  trovati prima che finissero le ricerche; vedi sotto); il testo ufficiale di Scaleway (403) e del blog Contabo (403);
  quanti provider usano ciascun pannello (nessuno lo pubblica: ho solo numeri dei venditori); MSP europei (nessuna fonte
  letta); le pagine ufficiali Sangfor (ancora 403: ho letto solo fonti di terzi, che riportano parole di Sangfor).
- **Ricerche:** 9 ricerche web usate; poi il tetto condiviso della sessione si è esaurito ("web search budget is used
  up"): ho continuato solo con indirizzi noti e link dentro le pagine lette, come chiedono le istruzioni.
- **Revisione:** questo file NON è ancora passato da gstack né dal revisore esterno (lo fa la sessione principale).

## Pagine

**Lette per intero (40):** O2003-ovh-pricing-2026, O2005-ovh-pricing-evolution, O2006-365i-surging,
O2007-leaseweb-prices, O2008-webhostingtoday-cheapvps, O2009-heise-hetzner-apr, O2010-leaseweb-vps,
O2011-reg-hetzner-50, O2012-ovh-dedicated-h2, O2013-reg-ovh-87, O2015-hetzner-statement, O2017-devto-hetzner-doubled,
O2018-pricingsaas-contabo-q2, O2019-pricingsaas-contabo-w31, O2020-hetzner-setupfees, O2026-datamanager-sangfor,
O2030-bitmat-sangfor, O2031-jsa-china-hci, O2032-sangforhub-hci, O2034-smartbuilding-sangfor-de,
O2037-webpros-trends-2026 (PDF, 1.513 righe), O2041-bobcares-virtfusion, O2047-netcup-priceadj, O2049-ionos-priceadj-2026,
O2050-cloudlinux-scaling-2026, O2052-reg-aws-memory, O2053-netcup-forum-rampocalypse, O2054-heise-hetzner-200,
O2060-whtoday-akamai, O2062-solusvm-home, O2063-virtualizor-home, O2064-virtuozzo-hosting, O2066-hetzner-helsinki
(indice della sala stampa), O2067-proxmox-press, O2070-hetzner-helsinki-15, O2071-hetzner-standardization,
O2072-proxmox-ve-9-3, O2073-proxmox-24-7, O2074-do-persecond, O2076-hetzner-cloud.

Metodo: nelle pagine commerciali e di giornali ho tolto le righe molto corte (menù) prima di leggere; dove i numeri stavano
in righe corte (tabelle OVH O2012, Leaseweb O2010, webhosting.today O2008, Hetzner O2076) sono tornato al file intero.

**Doppioni, non contati:** O2004 (= O2005), O2036 (= O2026, stesso testo di LineaEDP), O2057 (= O2011).
**Lette in parte (non contate):** O2051 (limiti Hostinger: lette le versioni v1-v3), O2077 (VPS OVH: solo righe di
prezzo), O2069 (statistiche OpenStack: caricate via script, pagina vuota).
**Bloccate, vuote o sbagliate (30; corretto dopo la revisione):** O2001, O2002, O2058 (blog Contabo, 403); O2014 (LowEndTalk 403); O2016 (DCD 403);
O2021-O2025 (Sangfor: brochure 2025 e 2026, PR in tedesco, blog in tailandese, pagina download, tutte 403);
O2027 (01net 403); O2028 (techfromthenet 403); O2029 (CIPS, nessuna risposta); O2033 (429); O2035 (403); O2038 (404);
O2039 (403); O2040 (BuiltWith, contenuto compresso illeggibile); O2042, O2061, O2068 (VirtFusion: pagine vuote senza
script); O2043 (Trustpilot 403); O2045 (404); O2046 (docs Hetzner 404); O2048 (Scaleway 403); O2055, O2056, O2059
(403); O2065 (netcup eos 404); O2075 (BusinessWire 403). O2044 (elenco pannelli di un piccolo hosting) scaricata e non
letta.

**Dati scaricati per il calcolo (non pagine):** `calcoli/O2_dati/` — Eurostat SBS (API pubblica) e PeeringDB (API
pubblica): `eurostat_sbs_J631_2022.json`, `..._2023.json`, `peeringdb_net_all.json`, `peeringdb_org_country.json`.

## Cosa vendiamo e a chi (una riga)

Un componente software per host KVM che tiene in RAM solo le pagine calde delle VM e manda le fredde su NVMe, venduto a
hosting provider e MSP che vendono VPS, pagato con una quota del ricavo delle VM in più vendute sulla stessa RAM. Ogni
numero fuori da questa riga è buttato (esempio: i rincari dei server dedicati contano solo come prova del prezzo della
RAM, non come mercato).

---

## Fatti nuovi in breve (cosa cambia rispetto al memo)

1. **Sangfor letto finalmente (da fonti di terzi).** Modulo proprietario nel kernel Linux; promozione **sincrona** al
   momento dell'accesso a una pagina che non è in RAM ("in caso di DRAM Miss, viene attivata una promozione sincrona
   prima di restituire i dati alla CPU"); al massimo **1:1** ("512GB di DRAM combinati con un disco NVMe possono fornire
   fino a 1TB di RAM logica"); si sceglie **VM per VM**; consigliato solo per carichi poco sensibili alla latenza
   ("web server, API gateway, VDI 2D"), non per database [fonte: O2026, O2030]. Venduto **100% tramite canale** a
   aziende e PMI, dentro la sua piattaforma HCI [fonte: O2030]. Caso dichiarato: 384 GB fisici → 768 GB effettivi,
   1 milione di RMB risparmiati [fonte: O2031, distributore che cita casi Sangfor]. Un rivenditore scrive "Sangfor and
   VMware are the only two vendors offering this capability" [fonte: O2032]. **Non c'è prefetch dichiarato** e non è
   venduto ai provider di VPS: sta nello stesso posto di VMware (piattaforma intera per aziende).
2. **Il dolore 2026 è documentato dai provider stessi, con cifre** (tabella sotto): Hetzner tre rincari (1/4: +30-37% e
   fino a +50%; 29/4: costi di attivazione; 15/6: in media +99% in Germania e +158% negli USA sui nuovi ordini e sui
   "rescale"); OVH: DDR5 "six times as much as it did a year ago", opzioni RAM +68% fino a +652% per i nuovi ordini,
   Klaba: memoria 6x a giugno, 9x a settembre, 12x previsto nel 2027; netcup: fornitori che hanno violato contratti
   firmati chiedendo un sovrapprezzo "a tre cifre", "o niente server nuovi per 1-2 anni o alzare i prezzi".
3. **Fatto contrario (avvocato del diavolo):** il **10/11/2026 Hetzner abbassa del 15% i prezzi cloud a Helsinki** perché
   ha "secured lower purchase prices for a large number of servers than originally anticipated", e scrive che il collo
   di bottiglia in Germania sono **le connessioni alla rete elettrica**, non la RAM [fonte: O2070]. Contabo ha **tagliato**
   i prezzi VPS del 5-11% a fine luglio 2026 [fonte: O2019]. Il dolore c'è ma non è uguale per tutti né fermo nel tempo.
4. **netcup ha valutato apertamente di alzare l'overbooking e l'ha rifiutato:** "We also briefly considered simply
   increasing our overbooking ratios, keeping prices the same ... That's not our strategy" [fonte: O2053]. Prova doppia:
   i provider **hanno** fattori di overbooking (la leva esiste ed è nota), ma la considerano "qualità annacquata" se fatta
   alla cieca. Il nostro prodotto deve presentarsi come l'opposto: più VM **misurando** che nessuna rallenti.
5. **Nessun piano "RAM burst/elastica" annunciato nel 2026** nelle pagine lette (Hetzner, OVH, netcup, Contabo, IONOS,
   Leaseweb, DigitalOcean): DigitalOcean ha introdotto la fatturazione al secondo, non la RAM elastica [fonte: O2074].
   L'unico venditore di software per hosting che scrive qualcosa di simile è Virtuozzo ("Use RAM only when needed to
   reduce idle capacity", senza dettagli) [fonte: O2064].
6. **Quanti provider medi in UE27: circa 250-380** (dove i due metodi si sovrappongono), forbice larga 240-720
   [calcolo O2_provider_medi, due modi, sotto].

---

## Domanda specifica 1: prove pubbliche del dolore della RAM nel 2026, dai provider

| Data | Provider | Cosa | Fonte |
|---|---|---|---|
| 19/2/2026 (in vigore 1/4) | Hetzner | Prezzi su prodotti esistenti e nuovi: "The costs to operate our infrastructure and to buy new hardware have both increased dramatically"; nessuna eccezione per i contratti lunghi (a differenza del 2022) | [O2015][O2009] |
| 24/2/2026 | Hetzner (stampa) | "many by over 30 percent and some by as high as 50 percent"; un cliente: "I haven't been able to scale my servers for a long time due to a lack of capacity" | [O2011] |
| 29/4/2026 | Hetzner | Nuovo aumento dei costi di attivazione: "prices for key hardware components such as RAM and NVMe SSDs have continued to rise" | [O2020] |
| 27/5 → 15/6/2026 | Hetzner | Tutti i dedicati e i piani cloud, nuovi ordini e "rescales"; fine delle configurazioni RAM personalizzate; server "Ltd" con componenti comprati a prezzo minore | [O2071] |
| 15/6/2026 | Hetzner (stampa) | In media +99% in Germania, +158% USA, +78% Singapore; CPX41 USA da 38,99 a 120,49 €; i clienti esistenti "well advised not to touch their existing machines" | [O2054] |
| 13/12/2026 | Hetzner | Linea cloud "Cost-Optimized" (CX) ancora "Currently not available" sul sito | [O2076] |
| 10/11/2026 | Hetzner | **Prezzi -15% a Helsinki** per nuovi ordini: comprati server a prezzo più basso del previsto; il limite in Germania è la rete elettrica | [O2070] |
| 1/4/2026 | OVHcloud | Cloud 2026-2028 +9-11% in media, servizi prima del 2025 +2-6%; "providers must place orders up to 12 months in advance, without knowing the final price"; RAM +250-300% a fine 2026 rispetto a settembre 2025 | [O2005] |
| 1/4/2026 | OVHcloud VPS | VPS-1 da 4,49 a 6,49 €; VPS-3 da 13,99 a 19,99 €; VPS-6 da 48,99 a 72,99 € (+43-49%) | [O2008, terzi] |
| 1/7 e 11/8/2026 | OVHcloud dedicati | "DDR5 RAM now costs six times as much as it did a year ago"; opzioni RAM per nuovi ordini +68% fino a +652%; es. 32→128 GB su ADVANCE-1: da 58 a 134 €/mese; chi ha già la RAM installata paga un aumento "three to six times lower" | [O2012] |
| 11/8/2026 | OVHcloud, CEO Octave Klaba | Memoria pagata 6x nell'anno a giugno 2026, 9x a settembre, 12x previsto nel 2027; NVMe 7x; nuovi server fino a +87%; "the real risk is not being able to fulfill your orders"; normalità sperata nel 2029 | [O2013] |
| 18/3/2026 | netcup, CEO Alexander Windbichler | Ordini 2026 fissati a ottobre 2025, poi i fornitori chiedono un sovrapprezzo "triple-digit percentage" o danno i server ad altri; "Either be unable to offer you any new servers for the next one to two years, or adjust prices"; +18,51% sui contratti esistenti dal 1/5; ha scartato l'aumento dell'overbooking | [O2053] |
| 19/3 e 1/5/2026 | netcup | +24,33% nuovi ordini, +18,51% esistenti; VPS 500 G12 da 4,09 a 4,85 € | [O2008, terzi] |
| settembre 2026 | netcup | Secondo rincaro per i nuovi ordini (Root Server, VPS x86 e ARM, VPS Lite, Managed) e riordino dei piani | [O2047] |
| 2026 | IONOS | Rincaro comunicato solo per e-mail con PDF; motivazione: qualità e investimenti in AI, nessuna cifra pubblica | [O2049][O2008] |
| 1/6/2026 | Scaleway (da terzi) | Istanze +2-11%, STARDUST1-S +300%, memoria serverless +100%, citando la "ongoing hardware crisis" su RAM e dischi | [O2008]; pagina ufficiale bloccata (O2048) |
| 1/8/2026 | Leaseweb | VPS +49% dall'inizio 2026 nel mercato; VPS 1 da 3,99 a 4,99 € (NL, DE), VPS 6 da 65,99 a 69,99 € | [O2010][O2007] |
| Q2 → Q3 2026 | Contabo | Cloud VPS 10 da 3,60 a 4,40 €, Storage VPS 20 tolto dal listino (giugno); poi **tagli del 5-11%** su tutti i VPS (27/7) | [O2018][O2019] |
| aprile 2025 → 2026 | Hostinger | Riduzione dei limiti dei piani condivisi a prezzo invariato (spazio 200→50 GB) — riguarda l'hosting condiviso, non la RAM | [O2008][O2051, in parte] |
| 30/4/2026 | AWS (Jassy) | La scarsità di memoria spinge le aziende verso il cloud; Gartner: un server on-prem "costs 4x what it did a year ago" | [O2052] |

Non trovati (ricerche finite): Aruba, Register, Seeweb, Vultr, Akamai/Linode, DigitalOcean, MSP europei. Per gli USA una
pagina di terzi dice che Vultr, DigitalOcean e Akamai **non** hanno annunciato aumenti generali [fonte: O2008].
Sondaggio WebPros/CloudLinux (446 provider, ottobre-dicembre 2025, quindi prima del picco): i costi in salita sono la
seconda minaccia ai profitti (28%), il 30% indica margini bassi sui VPS [fonte: O2037].

## Domanda specifica 2: pannelli (dove un prodotto deve integrarsi)

| Pannello / piattaforma | Numero pubblicato (del venditore) | Fonte |
|---|---|---|
| Proxmox VE | "over 2.6 million servers" (25/11/2026; 2,3 milioni il 2/9/2026), 60.000+ aziende con abbonamento, 3.600 partner | [O2072][O2073] |
| SolusVM (WebPros) | "1,000+ clusters", "64,000+ production deployments", licenza da 10 $/mese; KVM e OpenVZ | [O2062] |
| Virtuozzo | "100,000+ businesses through a global network of 1,000+ partners" (tutti i prodotti, non solo hosting) | [O2064] |
| Virtualizor (Softaculous) | nessun numero nel testo; supporta KVM, Xen, OpenVZ, LXC, Proxmox; importa da SolusVM e Proxmox | [O2063] |
| VirtFusion | sito non leggibile senza script; da terzi: solo KVM, abbonamenti 120-1.100 € per socket l'anno, moduli WHMCS, Blesta | [O2041] |
| OpenStack | statistiche del sondaggio non leggibili (pagina via script) | O2069 |

- [deduzione] Nessuno pubblica quanti **provider** usano ciascun pannello; i numeri sono in unità diverse (server,
  cluster, installazioni, aziende) e non si sommano. Quello che conta per il prodotto: **tutti girano su KVM/QEMU sotto**
  (SolusVM, VirtFusion, Virtualizor, Proxmox), quindi un agente che lavora sull'host a livello di processo QEMU/cgroup si
  integra **sotto** il pannello e non dentro; il pannello serve solo per vendere la linea nuova (piano "RAM elastica")
  e per la fatturazione (WHMCS/Blesta [O2041][O2062][O2063]).
- Proxmox VE 9.3 (25/11/2026) non ha memoria a livelli: novità su SAN, snapshot, SDN; QEMU 11.1, kernel 7.0 [fonte:
  O2072]. Il buco su Proxmox resta (coerente con M3).

## Domanda specifica 3: qualcuno ha annunciato piani con RAM "burst" o elastica nel 2026?

- **No, nelle pagine lette.** I provider hanno risposto con: prezzi più alti, tolto i piani più piccoli dal listino
  (Hetzner CX "Currently not available" [O2076]; Contabo Storage VPS 20 tolto [O2018]), fine delle configurazioni di RAM
  su misura (Hetzner [O2071]), ARM al posto di x86 (Hetzner CAX con l'aumento minore [O2017]), fatturazione al secondo
  (DigitalOcean [O2074]).
- netcup ha **scartato** l'aumento dell'overbooking come scelta commerciale [O2053]. [deduzione] Questo è il punto di
  attacco: un provider che non vuole "annacquare" di nascosto potrebbe accettare una linea **dichiarata** e misurata
  (modello Azure Coach/netcup VPS già in M1), non un overbooking nascosto.
- Sangfor fa la scelta per VM [O2030] e il modello Azure "parte garantita + parte in più" [M1042] restano gli unici
  schemi "elastici" trovati; nessuno venduto come prodotto a provider VPS.

## Domanda specifica 4: Sangfor (da altre fonti)

Tutte le pagine sangfor.com restano 403 (anche brochure PDF 2025 e 2026, lingue diverse: O2021-O2025). Fonti lette:

- **Come funziona** [fonte: O2026, comunicato del 13/4/2026 ripreso da Data Manager e LineaEDP]: due livelli (DRAM e
  NVMe), "modulo proprietario integrato nel kernel Linux"; identifica l'"Actual Working Set"; declassa le pagine inattive,
  "le pagine calde vengono promosse nuovamente in DRAM al momento dell'accesso"; "promozione sincrona" al DRAM miss;
  rispetta NUMA; massimo 1:1 rispetto alla RAM fisica; osservabilità delle migrazioni. Simone Protano (Sangfor Italia):
  adatto a sviluppo e test, ufficio, file sharing, web server, API gateway, VDI 2D; "Non è invece consigliata per
  sistemi critici ... database core, sistemi di trading".
- **Come si vende** [fonte: O2030, intervista BitMAT]: "dall'inizio del 2026 ... prezzi ... anche cinque volte superiori";
  "con 256 GB di RAM e il Memory Tiering posso arrivare a farne vedere 512 GB"; si sceglie quali VM; "in alcuni
  progetti, parliamo di decine di migliaia di euro di risparmio"; "Molte trattative avevano infatti subito rallentamenti
  perché i budget ... erano diventati completamente disallineati"; "La nostra strategia è 100% canale". Clienti: aziende,
  PMI, chi esce da VMware.
- **Numeri Sangfor** [fonte: O2034, O2031]: 28.000+ clienti di virtualizzazione, 12.000+ migrati da VMware; in Germania
  7 persone, 20+ partner, 3 distributori; Cina: primo nel mercato HCI con circa il 19,2% (dato IDC Q1 2026 riportato dal
  distributore; le cifre in RMB del distributore non sono coerenti tra loro: 6,5 mld RMB di Sangfor contro 3,4 mld del
  mercato intero, quindi le uso solo come ordine di grandezza).
- **Dichiarazioni di rivenditori:** "double or triple effective memory capacity, cut memory expansion costs by up to 90%"
  e "Sangfor and VMware are the only two vendors offering this capability" [fonte: O2032] (in contrasto con il 1:1
  dichiarato da Sangfor Italia: vale il dato del venditore stesso).
- [deduzione] Per il candidato 1 Sangfor **non** è un concorrente diretto sui provider di VPS: si compra solo cambiando
  piattaforma (HCI Sangfor), via canale enterprise; non dichiara prefetch; rapporto massimo 1:1. È però la prova più
  chiara che **il metodo si vende nel 2026 grazie alla crisi della RAM** e che la promozione sincrona (senza prefetch)
  basta per carichi web: questo riduce il valore del nostro "prefetch" come difesa, perché il mercato compra anche senza.

## Domanda specifica 5: quanti provider medi esistono in Europa (due modi)

Riga di mercato: provider con sede UE27 che vendono VPS/cloud su host KVM propri, nella fascia media (decine-centinaia di
host; esclusi i giganti con 250+ addetti e i rivenditori senza host).

Programmi: `calcoli/O2_peeringdb_estrai.py` (estrazione), `calcoli/O2_provider_medi.py` → `O2_provider_medi.out`;
rifatto in awk `calcoli/O2_provider_medi.awk` → `O2_provider_medi_awk.out` (stessi risultati).

- **Modo A (Eurostat SBS 2023, NACE J63.1, UE27):** imprese con 20-49 addetti 1.663, 50-249 addetti 969 (≥250: 244;
  10-19: 2.871). N = 2.632 × h × v × f, con h = quota di J63.1 che fa hosting di infrastruttura 0,25-0,50 (IPOTESI:
  J63.1 comprende anche elaborazione dati e portali), v = 0,61 vendono VPS [O2037], f = 0,60-0,90 con host propri
  (IPOTESI). **Risultato: 241-722.** Con anche 10-19 addetti: 504-1.511.
- **Modo B (PeeringDB, reti registrate, UE27):** 318 organizzazioni con parole di hosting nel nome o nel sito; precisione
  misurata a mano su 50 a caso 0,94 (47/50, file `O2_dati/peeringdb_campione_precisione.tsv`); richiamo misurato su 23
  provider noti con paese UE27 0,39 (9/23, `O2_dati/richiamo_esito.tsv`); 38,4% delle organizzazioni PeeringDB senza
  paese (IPOTESI: distribuite come le altre) → circa 1.241 organizzazioni di hosting; × 0,61 con VPS [O2037] × 0,33-0,50
  con più di 50 server (0,33 = 16% + 17% del sondaggio [O2037]; 0,50 IPOTESI perché chi ha una rete propria è più grande)
  → **250-379.**
- **Lettura:** i due modi, indipendenti, si sovrappongono a **circa 250-380 provider medi in UE27** (senza Regno Unito,
  Svizzera, Norvegia). [deduzione] Con il ricavo per host di M1 (a noi 170-3.800 €/anno per host da 512 GB) e, per
  ipotesi, 20-200 host per provider medio, il mercato raggiungibile dei provider medi UE sarebbe dell'ordine di 1-290 M€
  l'anno a noi: forbice troppo larga per decidere; il numero di host per provider resta il dato mancante (nessuno lo
  pubblica, M1).
- Limiti dichiarati: J63.1 non separa l'hosting dall'elaborazione dati; il richiamo è misurato su 23 nomi scelti da me
  (i provider noti sono più grandi della media: il richiamo vero può essere diverso); la quota del sondaggio WebPros
  viene da rispondenti volontari.

Calcolo in più (`calcoli/O2_prezzo_ram.py` e `.awk`, uscite identiche): la RAM venduta come opzione sui dedicati OVH
passa da 0,60-1,15 a 1,40-2,60 €/GB-mese (+126-131%) [O2012]; il VPS-1 OVH da 1,12 a 1,62 €/GB-mese (+45%) [O2008;
4 GB da M1002]; su un host da 512 GB con il 25-35% di pagine fredde, il ricavo lordo delle VM in più al prezzo nuovo OVH
VPS sale da 1.724-2.414 a 2.492-3.489 €/anno. [deduzione] Il rincaro alza il valore di ogni GB liberato.

---

## Domande 1-7 del giro 4 (per questo tema)

### 1. Chi lo vende già
- VMware (VCF), AMD MEXT, Red Hat in arrivo: già in M2. **Nuovo: Sangfor descritto** [O2026][O2030]: modulo kernel
  proprietario, promozione sincrona, 1:1, per VM, solo dentro HCI Sangfor, canale enterprise. Prezzo non pubblico.
- Virtuozzo dichiara "Use RAM only when needed" senza dettagli [O2064]: da verificare (non letto il prodotto).
- Nessun pannello per VPS (SolusVM, Virtualizor, VirtFusion) dichiara memoria a livelli [O2062][O2063][O2041].
- Proxmox 9.3: nessuna memoria a livelli [O2072].

### 2. I clienti se lo fanno in casa?
- netcup scrive di avere fattori di overbooking e di non volerli alzare [O2053]: la leva "in casa" esiste (balloon,
  overbooking), ma il CEO la considera un peggioramento di qualità. Nessun provider letto descrive un livello NVMe proprio.
- I provider rispondono alla crisi con prezzi, listini più corti, ARM, server "Ltd" con componenti più economici
  [O2071][O2017]: [deduzione] cioè lavorano sull'acquisto, non sul riuso della RAM installata.

### 3. Chi paga, chi firma, quanto
- Chi parla della crisi è il **CEO** (Klaba per OVH [O2013], Windbichler per netcup [O2053]); il 58% dei rispondenti al
  sondaggio WebPros sono proprietari o C-level [O2037]. [deduzione] La vendita va al CEO/fondatore.
- Il valore per GB liberato sale con i rincari (calcolo sopra); i provider medi UE nella fascia giusta sono circa 250-380
  (calcolo sopra).
- Contro: il dolore non è uguale per tutti: Contabo taglia i prezzi [O2019], Hetzner abbassa a Helsinki perché ha
  comprato meglio del previsto e ora il suo limite è l'energia [O2070].

### 4. Difendibile contro "lo rifaccio con Claude e open source"?
- Sangfor mostra che una promozione **sincrona** basta per vendere a carichi web [O2026]: il "prefetch" non è
  obbligatorio per avere clienti, quindi non è una difesa forte. [deduzione] Restano come difese: integrazione sotto i
  pannelli VPS esistenti (SolusVM, VirtFusion, Virtualizor, Proxmox) senza cambiare piattaforma; la misura per VM che
  permette una linea "elastica" dichiarata; la sicurezza sul consumo dei dischi.

### 5. Domande da investitore
- **Perché noi e non Sangfor?** Sangfor obbliga a cambiare piattaforma e vende via canale enterprise [O2030][O2034]; i
  provider VPS sono su KVM con pannelli propri [O2062][O2063][O2041]. Noi ci installiamo sotto.
- **Perché ora?** I provider dicono pubblicamente che non riescono a comprare RAM a prezzi sostenibili e che il problema
  dura fino al 2028 [O2013][O2005][O2053]. Ma il segnale di Hetzner a Helsinki [O2070] dice che la finestra può
  restringersi per chi compra meglio.
- **Metodo diverso (stile Olix):** non "overbooking nascosto" (che netcup rifiuta [O2053]) ma una **linea dichiarata
  "RAM elastica"** più economica, misurata per VM, sopra il pannello che il provider ha già.

### 6. Cosa va testato
- Le prove 1 e 5 del memo restano. In più: (a) confronto con una promozione sincrona tipo Sangfor (pagina caricata solo
  al primo accesso) sullo stesso banco, per sapere quanto vale il prefetch sopra quello; (b) nella prova 5 (sì di
  Mirko) chiedere ai provider se una linea "RAM elastica" dichiarata è diversa, per loro, dall'"overbooking" che netcup
  rifiuta; (c) verificare quanti host ha un provider medio (il dato che manca per dimensionare il mercato).

### 7. Verdetto: **regge con condizioni**
Non cade: il dolore 2026 è dichiarato dai CEO dei provider con cifre (memoria 6-12x per OVH, sovrapprezzi a tre cifre
per netcup, Hetzner che non vende la linea più economica) [O2013][O2053][O2076]; un concorrente (Sangfor) vende lo stesso
metodo proprio grazie alla crisi [O2030], il che prova la domanda; i provider medi UE nella fascia giusta sono qualche
centinaio [calcolo O2]. Condizioni nuove: (1) presentarsi come linea dichiarata e misurata, non come overbooking (netcup
lo rifiuta [O2053]); (2) il prefetch non basta come difesa (Sangfor vende senza [O2026]): la difesa è stare sotto i
pannelli VPS esistenti; (3) la finestra può chiudersi per i provider che comprano meglio o il cui limite diventa
l'energia (Hetzner Helsinki [O2070], Contabo [O2019]): partire da chi oggi ha i listini più colpiti (OVH VPS, netcup,
Leaseweb, Scaleway).

## Cosa non ho potuto verificare

- Prezzi 2026 di Aruba, Register, Seeweb, Vultr, Akamai/Linode, DigitalOcean; MSP europei: ricerche finite prima.
- Testo ufficiale Scaleway e Contabo (403): ho solo fonti di terzi.
- Pagine ufficiali Sangfor (403): le parole di Sangfor le ho da stampa e rivenditori; prezzo non pubblico.
- Quanti provider usa ciascun pannello: nessuno lo pubblica; i numeri sono dei venditori e in unità diverse.
- Il numero di host per provider medio (serve per passare da "provider" a "euro").
- Le cifre webhosting.today (OVH VPS, netcup VPS 500) sono di un sito di terzi; quella di netcup (4,09 €) non coincide
  con gli 8,26 € letti in M1 (probabile durata del contratto diversa: non verificato).
