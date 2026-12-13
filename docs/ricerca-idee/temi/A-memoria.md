# Tema A — Scarsità di DRAM 2026-2028: software che fa risparmiare RAM ai server delle aziende

Ricerca del 13/12/2026. Escluso dal tema: la RAM delle sandbox degli agenti AI (già studiata).

## Pagine lette

**Lette per intero (38):**
- Fonti già presenti, rilette: 001-sk-hynix-2027, 002-idc-memoria, 003-deloitte-memoria, 006-micron-2028 (4).
- Nuove (34): A001-ovh-87, A002-hetzner-200, A003-aws-gpu-20, A004-leaseweb-prezzi, A005-amd-mext, A007-tom-mext,
  A009-reg-mext-meta, A010-mext-brief, A011-mext-prodotto, A012-ieee-kove, A013-nutanix-memflation, A015-lenovo-isc,
  A016-castai-2026, A017-vcf-tiering-risparmi, A018-vreview-tiering, A019-linux-vs-vmware-tiering,
  A021-nutanix-next2026, A023-valkey-lean, A024-amd-memoria-server, A025-redis-blog-ram, A027-azul-fy26,
  A029-meta-tmo, A032-shi-memoria, A033-k8s-node-swap, A035-webhosting-cheapvps, A036-ovh-pricing-2026,
  A037-nand-mext, A038-siliconangle-mext-2025 (in realtà parla di Majestic Labs, hardware: non utile),
  A042-tom-amd-share, A043-azure-feb2027, A044-intel-cxl-tier-hw, A045-nutanix-ahv-new, A046-amd-right-size, A047-sth-ai-memory (pagina 1 di 3 dell'articolo).
- Nota: in A007, A015, A033 e A042 la parte oltre l'articolo è menù, elenco di altri post e commenti dei lettori;
  l'ho scorsa, ma i fatti citati vengono solo dal corpo dell'articolo.

**Bloccate (13):** A006-phoronix-mext (403), A008-redhat-kove (403), A014-sifted-startup (403),
A020-phoronix-qemu-tiering (403), A022-redis-ram-cost (404), A026-azul-state-java-2026 (403),
A028-cw-java-budget (403 Cloudflare), A030-contabo-ramageddon (403), A031-hostingadvice-ram (403),
A034-memverge-yespress (403), A039-fierce-kove (403), A040-tpu-amd-share (403), A041-hh-amd-share (403).
Per A040/A041 ho usato A042 (stesso dato Mercury Research). Per Kove ho usato A012. Per MemVerge non ho trovato
un'altra fonte leggibile (cercato "MemVerge 2026": escono solo pagine su MemMachine, memoria per agenti AI).

## Il quadro (fatti letti)

- **Chi paga di più adesso sono le aziende che comprano server oggi, non chi li ha già.** Hetzner: i nuovi prezzi
  valgono per i server nuovi e per i "rescale"; i clienti esistenti sono esclusi e "fanno bene a non toccare le
  macchine" [A002]. OVH: chi ha già i server paga un aumento "da 3 a 6 volte più basso" di chi ordina [A001].
  [deduzione] Ogni GB di RAM che il cliente non deve comprare o noleggiare nuovo vale il prezzo di oggi, non quello
  di ieri.
- **Prezzi:** OVH paga la RAM 6 volte di più in un anno (giugno 2026), 9 volte a settembre, 12 volte previsto nel
  2027; aumenti ai clienti fino all'87% [A001]. Hetzner +30-37% ad aprile, poi a giugno +99% in media in Germania e
  +158% negli USA [A002]. Sei grandi provider europei hanno alzato i prezzi nel 2026, fino al 49% [A035]. Azure
  +8-17% su VM e storage in 7 regioni (Dublino 17%) dal 1/2/2027, citando i prezzi dei componenti [A043]. AWS
  +15% a gennaio e +20% a luglio sui Capacity Blocks GPU [A003]. Una configurazione server da circa 25.000 $ ora è
  quotata 35-40.000 $ (AMD) [A024]. La DRAM può essere il 30-70% del costo di un host (Virtualization Review) [A018];
  per VMware il 78,9% di un host da 1 TB e l'89,6% di un host da 2 TB, a prezzi listino di ottobre 2026 [A017].
- **Disponibilità, non solo prezzo:** tempi di consegna della DRAM oltre 40 settimane per ordini grandi [A032];
  preventivi delle RDIMM validi 48-72 ore [A018]; Dell: i clienti passano "dal discorso sul costo" a "devo avere i
  componenti" [A013]. Micron ha già impegnato più del 75% della produzione 2027 [006].
- **Quanto spreco c'è:** Counterpoint: le aziende sprecano spesso il 30-50% della memoria [006]. Cast AI, misura su
  decine di migliaia di cluster Kubernetes: memoria usata al 20%, sovra-allocazione della memoria al 79% [A016].
  Meta: in media il 35% della memoria non è toccato da 5 minuti (dal 19% al 62% secondo l'applicazione) [A029].

## Idee di prodotto

### 1. Memoria a livelli (DRAM + NVMe) per KVM/Proxmox/OpenStack — per hosting provider, MSP e chi è uscito da VMware

**Cosa vendiamo e a chi:** un componente software che sposta le pagine fredde delle VM dalla DRAM a un NVMe e le
riporta su prima che servano, per chi gestisce host KVM (Proxmox, OpenStack, piattaforme di hosting VPS); pagato
come percentuale della DRAM che non deve comprare.

**(1) Chi lo vende già e quanto bene**
- VMware vSphere 9 / VCF 9 "Advanced Memory Tiering": è incluso nella licenza VCF/VVF, nessun costo a parte;
  rapporto 1:1 DRAM:NVMe di default; trasparente per le VM; DRS, HA e vMotion funzionano [A018]. Non supportato per
  carichi sensibili alla latenza, vGPU, Fault Tolerance, large pages; serve NVMe enterprise ≥3 DWPD [A018].
  Risparmi stimati da VMware su 6 parchi reali: 26,6-45,9% del costo d'acquisto dell'host, 16.600-95.000 $ per host
  [A017]. SS&C: spesa per la memoria -50-65% (dato riportato da VMware) [A018]. Numeri del venditore, non verificabili.
- Linux/KVM: **non c'è ancora un prodotto.** Red Hat ha presentato al KVM Forum 2026 lavori su QEMU per rendere il
  tiering compatibile con la migrazione live; "nessuna strada ha ancora vinto", "realisticamente manca parecchio";
  nessuna data per Proxmox [A019]. Swap su NVMe "non è la stessa cosa" del tiering gestito [A019].
- Nutanix: nel comunicato di .NEXT 2026 (aprile) non c'è il tiering della memoria; la risposta alla scarsità è
  "usa l'hardware che hai" e più hardware supportato [A021]. Nelle novità di AHV (NCI 7.5, dicembre 2025) nemmeno
  [A045]. Ho cercato un annuncio successivo di tiering della memoria su AHV e non l'ho trovato (ricerca web del
  13/12/2026: escono solo pagine del 2022 sullo storage tiering).
- AMD MEXT: vedi idea 2 (esclusivo per CPU AMD) [A009].

**(2) I clienti se lo fanno in casa?**
- Sì, ma solo i giganti: Meta TMO in produzione dal 2021, risparmia il 20-32% della memoria su milioni di server; i
  pezzi del kernel (PSI, memory.reclaim) sono già in Linux; Senpai è l'agente in user space [A029]. [deduzione] I mattoni
  sono open source, ma Meta ha scelto a mano il backend per ogni applicazione e scrive che automatizzarlo è lavoro
  futuro [A029].
- Un hosting provider o un MSP può mettere swap su NVMe da solo (lo fanno gli smanettoni [A019]), ma con le VM il
  problema è la migrazione live, che legge tutte le pagine e riporta in RAM quelle su NVMe [A019].

**(3) Chi paga e quanto**
- Hosting provider europei: margini schiacciati, devono ordinare i componenti 12 mesi prima [A035]; Contabo ha scelto
  di non alzare i prezzi e di assorbire i costi [A035]. Firma il CTO/fondatore del provider; il costo è la RAM dei
  nuovi host (6-12 volte quella del 2025 per OVH [A001]).
- Aziende con parco VMware che pensano di uscire: per molti la feature del tiering è "una delle ragioni" per cui
  Broadcom giustifica gli aumenti; se arriva gratis su Linux "sarebbe difficile da vendere" per VMware [A019].
  Aumenti di rinnovo del software di virtualizzazione fino al 1.200% [A004].
- [deduzione] Il risparmio si misura facile: GB di DRAM in meno nell'ordine del server, a prezzo di preventivo.
  Esempio VMware: host 1 TB tutto DRAM 55.878 $ contro 512 GB + 512 GB NVMe 33.792 $ [A018].

**(4) Difendibile contro "lo rifaccio con Claude e open source"?**
- Cosa serve per rifarlo: agente stile Senpai + zswap/swap NVMe + integrazione con QEMU per la migrazione live +
  una regola per scegliere quali VM e quanto spostare + monitoraggio della latenza. Tutto open source a pezzi.
- Cosa non si copia facilmente: la fiducia di mettere in produzione su host con clienti paganti; dati misurati su
  molti carichi; la gestione dei casi brutti (migrazione, NVMe usurati, crittografia delle pagine su disco, che
  VMware fa con AES-XTS [A018]). Rischio vero: Red Hat/QEMU lo porta upstream e Proxmox lo eredita [A019].
  [deduzione] La finestra è 2027-2028, cioè proprio gli anni peggiori della scarsità [001][006].

**Il modo diverso (stile Olix):** VMware lo vende dentro un pacchetto costoso; noi lo portiamo dove VMware non c'è
(Proxmox/KVM/hosting), senza licenza, pagati solo sulla DRAM non comprata e misurata sul preventivo.

**Esito: candidato forte.** Mercato validato (VMware lo usa come argomento di vendita [A019], SHI lo consiglia ai
clienti [A032]), buco chiaro su KVM [A019], chi paga ha un dolore immediato [A001][A002][A035]. Da verificare:
quanto costa davvero far funzionare la migrazione live, e se Proxmox/Red Hat lo rilasciano nel 2027.

### 2. "MEXT per tutti": tiering DRAM→NVMe per server Linux e VM cloud su qualunque CPU (Intel, ARM, cloud)

**Cosa vendiamo e a chi:** un agente Linux che fa usare meno DRAM a carichi grandi (analisi dati, database, EDA,
rendering) su server Intel e su istanze cloud con NVMe locale, per aziende che comprano o noleggiano server con
molta RAM; pagato in percentuale della RAM non comprata o del taglio dell'istanza.

**(1) Chi lo vende già e quanto bene**
- AMD MEXT (comprata da AMD il 15/6/2026 [A005]): pagine fredde su NVMe, modelli AI che riportano le pagine in DRAM
  prima che servano; driver kernel, installazione in meno di 5 minuti, 2 core di CPU, serve un NVMe dedicato e swap
  disattivato [A010][A011]. Risultati AMD: Synopsys PrimeTime con metà DRAM al ~95% delle prestazioni (al 25% di
  DRAM, 80%); Spark al 99% con metà DRAM [A009]; nel brief ~87% di prestazioni con 50% del costo DRAM [A010]. 145
  sistemi installati, 5 milioni $ di DRAM evitata (stima dell'ex CEO) [A009]. Numeri del venditore.
- **Dopo l'acquisizione MEXT è esclusivo per hardware AMD e venduto come licenza tramite gli OEM** [A009]. Prima
  dell'acquisizione MEXT diceva di funzionare su x86 standard e su AWS e GCP [A037].
- Intel ha ancora il 66,8% delle unità di CPU server vendute nel Q1 2026 (AMD 33,2%), dati Mercury Research [A042].
  [deduzione] Circa due server nuovi su tre, e ancora di più tra quelli già installati, restano senza MEXT.
- Kove:SDM: mette in comune la memoria di più server e la assegna dinamicamente; clienti citati: Swift (60x più
  veloce su un modello), Red Hat è partner (-54% di energia misurata con Supermicro) [A012]. È un altro approccio
  (memoria in rete, serve hardware dedicato) e prezzi non pubblici (cercati, non trovati). Pagina Red Hat su Kove bloccata [A008].
- MemVerge: secondo NAND Research è un concorrente con "più penetrazione nelle aziende" e legato a CXL [A037]; dai
  titoli dei risultati di ricerca sembra spostato su "memoria per agenti AI" (MemMachine); la pagina che lo
  descrive è bloccata [A034] e non ho trovato altre pagine leggibili sul suo prodotto di memoria per server nel 2026.

**(2) I clienti se lo fanno in casa?** Zswap e il tiering del kernel ci sono gratis e "riducono il divario" [A037];
Meta lo fa da sé [A029]. [deduzione] Un'azienda senza un team kernel deve rifare quello che Meta ha fatto con un suo team (PSI, Senpai,
nuovo algoritmo di swap) [A029].

**(3) Chi paga e quanto:** chi compra server con molta RAM: per AMD le configurazioni "ottimali" vanno da 128 GB a
2,3 TB per server secondo il carico [A024]; il risparmio è più alto sugli host con più memoria [A017]. In cloud il
risparmio si vede sulla bolletta (istanza più piccola) e i prezzi salgono (Azure +8-17% in Europa da febbraio 2027
[A043]). MEXT dichiarava 1,4x di throughput EDA "sulle stesse istanze cloud" [A011].

**(4) Difendibile?** Come idea 1: i pezzi sono open source; il valore è far funzionare la predizione senza rovinare
le prestazioni e dimostrarlo con misure. AMD mostra che la predizione intelligente conta più del semplice swap
[A009]. Risposta di Intel trovata: "Flat Memory Mode" sugli Xeon 6, tiering in hardware tra DRAM e memoria CXL (che è
ancora DRAM, su schede CXL), throughput entro l'1-3% della sola DRAM su MongoDB [A044]. Non usa flash e richiede
hardware CXL: non è un concorrente diretto di un tiering verso NVMe [deduzione]. Ho cercato un software Intel
"flash come DRAM" e non l'ho trovato.

**Il modo diverso:** MEXT è legato a AMD e venduto con la licenza dell'OEM al momento dell'acquisto; noi su qualunque
CPU e su server già installati o in cloud, pagati solo sul risparmio misurato.

**Esito: candidato forte**, ma tecnicamente più difficile dell'idea 1 (la predizione è il cuore di MEXT, che ci ha
lavorato tre anni [A037]). Si può unire all'idea 1: stesso motore, due canali (hypervisor KVM e Linux bare metal/cloud).

### 3. Misura della RAM vera prima di comprare i server ("non comprare RAM che non userai")

**Cosa vendiamo e a chi:** uno strumento che misura per qualche settimana la memoria davvero usata (pagine calde e
fredde) sul parco esistente e produce la configurazione di RAM per l'ordine dei nuovi server; pagato in percentuale
della RAM tolta dal preventivo.

- **(1)** VMware lo fa tramite l'account team per i suoi clienti [A017]; AMD offre RAM View insieme a MEXT [A009],
  tabelle di dimensionamento [A024] e una pagina "Right Size Your Memory" che dice "audit your environment" [A046].
  Cercando uno strumento neutrale a pagamento (ricerca web del 13/12/2026) ho trovato solo materiale AMD e guide.
- **(2)** Sì, e con l'AI è facile: ServeTheHome l'ha fatto da sé con gli strumenti di monitoraggio esistenti più un
  agente AI; scrive che per una flotta con buon monitoraggio è "relativamente banale" e che gli agenti AI
  "democratizzano" l'analisi; ha scoperto di aver sovra-allocato circa il 25% della memoria [A047]. Altri consigli
  pubblici: "comprate server con metà memoria nel 2026 e aggiungete nel 2027" [A032], "ottimizzate prima di
  comprare" [006].
- **(3)** Chi firma l'ordine dei server; il valore è la RAM tolta, a prezzi 2026 [A017][A024].
- **(4)** Debole: è un'analisi una tantum che un cliente rifà con Claude e i suoi dati di monitoraggio [A047].
- **Modo diverso:** neutrale rispetto a VMware/AMD, legato al risultato sul preventivo.
- **Esito: candidato debole** da solo; utile come porta d'ingresso (pilot a prezzo fisso) per le idee 1 e 2.

### 4. Rightsizing della memoria su Kubernetes con swap su NVMe

**Cosa vendiamo e a chi:** abbassare le richieste di memoria dei pod e usare lo swap NVMe (GA da Kubernetes 1.34)
per mettere più pod per nodo, per aziende con cluster grandi; pagato sul risparmio dei nodi.

- **(1)** Cast AI (memoria al 20% di uso, sovra-allocazione 79% [A016]), ScaleOps (già nei memo), Azul+Cast AI per
  Java [A027]. Mercato validato e affollato.
- **(2)** Lo swap è una riga di configurazione del kubelet (LimitedSwap); Google lo mostra con densità fino a 3x, ma
  sui sandbox degli agenti (esclusi dal tema) e su build CI (-50% di RAM) [A033].
- **(3)** Chi paga il cloud/i nodi; risparmio misurabile.
- **(4)** Concorrenti forti con dati e integrazioni; lo swap è gratis.
- **Modo diverso possibile:** nessuno dei rightsizer letti parla di usare lo swap NVMe per tagliare la memoria
  richiesta [A016]; ma non ho verificato i prodotti di ScaleOps/Cast AI su questo.
- **Esito: candidato debole.** Non scartato: il segmento esiste e paga; manca un vantaggio chiaro da solo. Può
  diventare un modulo dell'idea 2.

### 5. Database in memoria (Redis/Valkey) su RAM + SSD

**Cosa vendiamo e a chi:** far tenere a Valkey/Redis open source i dati freddi su SSD, per aziende con cache grandi.

- **(1)** Redis Flex: RAM + SSD in un solo database, RAM dal 10% al 50%, "fino all'80% in meno per GB", solo Redis
  commerciale [A025]. Valkey (Percona) punta su strutture più compatte: Valkey 8.0 fino al 20% più efficiente della
  7.2, scelta delle strutture dati fino al 50% [A023]. Dragonfly: ho visto solo i risultati di ricerca (raccolta di 21 milioni $ nel 2023 secondo i titoli), nessuna pagina letta.
- **(2)** I consigli di Percona sono tutti fai-da-te (aggiornare, eviction, TTL) [A023].
- **(3)** Chi paga Redis Enterprise o ElastiCache; valori non trovati.
- **(4)** Debole: Redis ha già il prodotto. [deduzione] Un tiering trasparente sotto il processo (idea 2) vedrebbe
  Valkey come un qualsiasi programma; MEXT elenca "Database & Analytics" tra i carichi [A010], ma nessuna pagina
  letta mostra misure su Valkey/Redis: va provato con un test.
- **Esito: candidato debole** come prodotto a sé; meglio come caso d'uso dell'idea 2.

### 6. JVM / heap Java

Idea già studiata nel progetto (l'idea attiva oggi, da CLAUDE.md, è quella degli agenti). Fatti nuovi letti: Azul cresce (Finanza +43%, Telco +241% di nuove prenotazioni FY26),
ha preso un investimento di maggioranza da Thoma Bravo, collabora con Cast AI per i carichi Java ("fino all'80%") e
con ActiveViam per scalare istanze con molta memoria (-50% di costi cloud) [A027]. Numeri del venditore. Non
rivalutata qui.

### 7. Memoria in rete / CXL (Kove, Panmnesia, Majestic Labs)

**Esito: scartato per noi**, non per il mercato: richiede hardware (switch CXL, server di memoria, chip) [A012][A038],
fuori dal vincolo "solo software costruito da Claude".

## Riassunto dei candidati

| # | Idea | Esito | Motivo principale |
|---|---|---|---|
| 1 | Tiering DRAM→NVMe per KVM/Proxmox/hosting | candidato forte | VMware lo vende, Linux non l'ha ancora [A018][A019]; hosting con margini schiacciati [A035] |
| 2 | Tiering stile MEXT su Intel/cloud | candidato forte | MEXT ora solo AMD [A009]; Intel 66,8% delle unità [A042] |
| 3 | Misura RAM prima dell'acquisto | debole | rifacibile con strumenti gratuiti; buona porta d'ingresso |
| 4 | Rightsizing Kubernetes + swap | debole | mercato affollato [A016] |
| 5 | Redis/Valkey su SSD | debole | Redis Flex esiste [A025] |
| 6 | JVM | già studiata nel progetto, non rivalutata | [A027] |
| 7 | CXL / memoria in rete | scartato | serve hardware |

## Cosa non ho potuto verificare

- Tutti i risparmi dei venditori (VMware 26-46% [A017], MEXT 95-99% di prestazioni [A009], Redis Flex -80% [A025],
  Kove [A012], Cast AI [A016]): sono numeri loro.
- Se Proxmox, Red Hat o Nutanix rilasciano il tiering della memoria nel 2027: è un fatto futuro. Oggi A019 dice
  "manca parecchio"; per Nutanix nessun annuncio trovato [A021][A045]; pagina Phoronix bloccata [A020].
- Se Intel prepara un software "flash come DRAM": cercato, non trovato; Intel punta su CXL in hardware [A044].
- Lo stato attuale di MemVerge (pagina bloccata [A034]) e i prezzi di Kove.
- Il prezzo della licenza MEXT (non pubblico [A009][A011]).
- Se gli hosting provider pagherebbero una percentuale del risparmio: non verificabile senza parlarci.
- La parte installata (non solo vendita) dei server Intel: [A042] riguarda le unità vendute nel trimestre.
- Se la migrazione live con pagine su NVMe è risolvibile in tempi brevi da una persona sola: rischio tecnico da
  verificare con codice e test.
