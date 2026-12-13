# M3 — Perché i provider medi non si fanno in casa la memoria a livelli (DRAM+NVMe su host KVM)

Ricercatore: giro 8, prefisso M3. Data: 13/12/2026. Tema: candidato 1 di `docs/memos/ricerca-prodotto-14-12.md`. Schede di partenza: `temi/J1-memoria-livelli-kvm.md`, `temi/K2-memoria-livelli-mercato.md`.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (fonti lette per intero):** cosa dicono gli utenti e lo staff Proxmox su overcommit, swap, zram, zswap; lo stato nel kernel di pghot, DAMON tiering, swap tiers per cgroup, swap virtuale; cosa ha presentato Red Hat al KVM Forum 2026 sulla migrazione live di VM con pagine su swap (numeri dalle slide); i requisiti e le esclusioni del tiering VMware (NVMe, RAID, VM escluse); i rincari 2026 dei provider europei; i limiti tecnici (hugepage, passthrough VFIO, VM riservate, THP).
- **NON verificato:** nessuna misura pubblica mette a confronto, sulla stessa macchina, una buona configurazione gratuita (zswap/MGLRU/DAMON/memtierd) contro un prodotto commerciale (VMware, MEXT, Sangfor): non esiste, l'ho cercata (sotto). Non ho fatto prove pratiche (vietate in questo giro). Sangfor resta illeggibile (4 pagine 403 anche in questo giro). I forum LowEndTalk e WebHostingTalk sono bloccati (403): le opinioni dei piccoli hoster le ho solo da Proxmox forum, LowEndSpirit e articoli. Quanto paga un provider: non trovato.

## Fonti

- **Lette per intero (50 nuove):** M3001, M3003, M3005, M3006, M3007, M3008, M3009, M3010, M3011, M3012, M3013, M3014, M3016, M3017, M3018, M3022, M3025, M3026, M3027, M3028, M3031, M3032, M3033, M3035, M3038, M3039, M3040, M3041, M3042, M3043, M3045, M3047, M3048, M3049, M3050, M3055, M3056, M3057, M3061, M3062, M3065, M3066, M3067, M3068, M3069, M3071, M3072, M3073, M3074 (articolo intero; commenti fuori tema letti in parte), M3077.
- **Rilette per intero da giri precedenti:** K2044, K2045, K2046, K2047, J1012, J1021, J1022, J1039.
- **Totale lette per intero:** 58 (50 nuove + 8 rilette).
- **Lette solo in parte (non contate):** M3034 (OSDI'26 Blowfish, letto fino al §4.4), M3024 (fuori tema).
- **Scaricate e non lette (non contate):** M3037, M3075, M3076, M3079.
- **Bloccate:** M3002, M3021 (LowEndTalk 403), M3004, M3023, M3080 (Red Hat), M3015, M3064 (Phoronix), M3019, M3044, M3046 (PDF/pagine KVM Forum 404), M3020, M3078 (Contabo), M3029 (lore, Anubis), M3036, M3070 (Jira vuote), M3051-M3054 (Sangfor 403), M3063 (pkg.go.dev chiede login). M3030 scaricata per errore (messaggio sbagliato, non usata).
- **Ricerche usate:** circa 29 di 40.
- **Calcoli:** `calcoli/M3_in_casa.py` e `calcoli/M3_in_casa.awk` (uscite `M3_in_casa.out`, `M3_in_casa_awk.out`, identiche).

## La domanda in una riga

Cosa vendiamo e a chi: un programma per host KVM (Proxmox/OpenStack/libvirt) che sposta la memoria fredda delle VM su NVMe in modo sicuro, a provider di hosting/VPS medi. Domanda di questo giro: perché non lo fanno da soli con zswap, zram, KSM, ballooning, DAMON, MGLRU, memtierd, TPP, che sono gratis?

## Risposta breve

Perché oggi, con i pezzi gratuiti, **la cosa sicura da fare è non farlo**: la regola del mestiere è "mai overcommit di RAM", i valori di default spingono verso strade sbagliate (zram, swap su ZFS), e le cose che si rompono (migrazione live, p99, vicini rumorosi, usura NVMe) sono proprio quelle che un provider medio non sa misurare. Il kernel non ha ancora la parte "riportare su le pagine calde" per NVMe, e nessuno vende ai provider medi un pacchetto "regola + misura + garanzia" per KVM. **Ma** Red Hat ha mostrato a novembre 2026 una correzione piccola in QEMU che risolve gran parte del problema della migrazione: quel pezzo del nostro vantaggio si assottiglia.

## 1. Chi lo vende / concorrenti (avvocato del diavolo prima)

- **Concorrenza gratuita che avanza.** Red Hat (Peter Xu, KVM Forum 12/11/2026): con Linux di serie "memcg + swap + MGLRU" il tiering di una VM funziona già in regime stabile; il problema è la migrazione live. Con un 6 GB guest al 50% di memcg, la p99 passa da ~2 µs a ~30 ms e servono ~40 s per assestarsi contro ~6 s senza swap [fonte: M3043]. La sua "opzione 3" (mincore + MADV_PAGEOUT) è "small QEMU changeset, no kernel change": migrazione 32 s→13 s e p99 100 ms→30 µs (shmem), 25 s→12 s e 40 ms→400 µs (anon); con una piccola patch kernel MADV_PAGEOUT_FULL p99 ~20 µs [fonte: M3043]. Fattori: ×2,46 e ×2,08 sui tempi, ×3333 e ×100 sulla p99 [calcolo: M3_in_casa.out, righe C]. Nei lavori futuri: "Polish/Publish QEMU/kernel patches", "Any potential users beside us? Let me know.", "Dynamic tiering ratio per VM: find the right ratio for each VM" [fonte: M3043].
  - [deduzione] Quando queste patch entrano in QEMU, la migrazione non è più un nostro fossato. Resta aperto proprio il pezzo "quale rapporto per ogni VM" (il regolatore), che Red Hat elenca come lavoro futuro, non fatto.
- **Meta lo sta costruendo in casa per sé:** RFC di aprile 2026 "userfaultfd working set tracking for VM guest memory… evict to tiered or remote storage" (Kiryl Shutsemau) [fonte: M3017, M3018]. Peter Xu risponde che la sua proposta LSFMM su questo "was rejected upstream" e che lo swap tutto in userspace è "last resort" [fonte: M3018].
- **Huawei** ha pubblicato due sistemi propri: FlexSwap (userspace, batte lo swap cgroup di Linux fino al 25%, 30% sotto limite; serve un modulo kernel per la scansione EPT e un core per SPDK) [fonte: M3022]; Blowfish OSDI'26 (Huawei Cloud) [fonte: M3034, letto in parte].
- **ByteDance** al KVM Forum 2026: CoW basato su EPT e snapshot incrementali "for Agentic Sandbox Memory Oversubscription": "Memory is the dominant bottleneck for oversubscription in agentic sandboxes" [fonte: M3042]. [deduzione] I grandi se lo fanno in casa; nessuno di questi è un prodotto per provider medi.
- **Commerciali:** VMware Memory Tiering (con requisiti severi, sotto), Nutanix AHV overcommit (ma Nutanix stessa "we don't recommend memory overcommit to be used in production") [fonte: M3045], AWS EVS che eredita il tiering VMware [fonte: M3057]. Sangfor: illeggibile.
- **Kernel (stato verificato):**
  - pghot (rilevare pagine calde nella memoria lenta e promuoverle) è fermo: LWN 3/9/2026 "detecting hot pages in slow memory has proved to be more difficult"; Matthew Wilcox "I say no"; David Hildenbrand: 8 revisioni, nessun tag di revisione, "far away from being mergeable" [fonte: K2047]. Tutti i risultati di pghot v8 sono su DRAM+CXL, non NVMe [fonte: M3010]. Metadati 1 byte per pagina = 256 MiB per TiB di memoria lenta [fonte: M3010; calcolo: riga D].
  - DAMON_TIER (patch 26/3/2026) promuove/declassa solo tra nodi NUMA, quota 200 MiB/s [fonte: M3006]; SJ Park: DAMON fa già promozione/declassamento auto-regolati senza agente userspace [fonte: M3007]; le notizie DAMON 2025-2026 sono tutte su CXL (Micron, SK hynix, Meta) [fonte: M3009, M3012]. [deduzione] Per NVMe la "promozione" nel kernel resta il page fault di swap-in; il prefetch per VM non c'è (Tencent porta "Better Anon (Swap) Readahead" a LPC 2026 [fonte: M3071]).
  - Swap tiers per cgroup v8 (Google/LG) decide **dove** va lo swap di ogni cgroup/VM, non **quando** spostare: promozione/declassamento "not yet define" [fonte: K2046, M3065].
  - Swap virtuale (vswap contro xswap): LWN 8/10/2026 "neither of which has, as yet, reached readiness for merging… this one may take longer than usual" [fonte: M3074].
  - zswap per-cgroup proactive writeback: patch v2 maggio 2026 [fonte: J1021, J1022].

## 2. I clienti lo fanno in casa?

Avvocato del diavolo: sì, alcuni ci provano. Difensore: quasi nessuno lo fa bene, e la cultura dice di non farlo.

- **La regola del mestiere è "non farlo".** Proxmox forum: "Ram should not get over-committed", "hypervisor should not swap at all" [fonte: M3013]; "Proxmox does not really support memory over-commitment"; zswap "no substitute for ram… provision sufficient ram" [fonte: J1039]; staff Proxmox: lo swap su ZFS ha "unsolved issues", meglio "use enough RAM instead" [fonte: M3014].
- **Chi fa overcommit lo fa a mano e al buio.** Proxmox forum dicembre 2026: un utente chiede una metrica per prevedere il rischio di overcommit con il ballooning; la risposta: PVE uccide VM a caso con l'OOM, KSM e balloon "too slow", tenere 50% di swap NVMe in mirror [fonte: M3035]. Un hoster nel 2022 dice che i VPS vengono venduti contando su un uso medio ~50% [fonte: M3001]. Su LowEndSpirit un hoster propose un nodo 4× con swap su SSD; altri sospettano "selling swap as Ram" [fonte: M3003]. 250 VM su un mini PC con swap Optane, con dubbi sull'usura [fonte: M3040].
- **I default portano fuori strada.** Nel forum Proxmox si rimanda alla pagina wiki su zram [fonte: M3014]; Chris Down (Meta, 24/3/2026): sui server usare zswap; zram non è conteggiato al cgroup; Cloudflare a marzo 2026 ha avuto "brownout" di 20-30 minuti con zram e l'OOM non è mai scattato; Instagram con zswap: compressione 5:1, -25% scritture su disco; zswap ha un crollo quando si riempie il pool [fonte: M3025, M3026, M3027]. Il kernel cloud di Debian non aveva CONFIG_ZSWAP fino al 7.0 [fonte: M3062].
- **KSM ha un rischio sicurezza tra clienti:** "KSM makes it easier to read RAM of other guests" [fonte: M3001]; KSM e swap non funzionano con le hugepage, "Unsuitable for low latency workloads", rapporto consigliato 1,5:1 [fonte: M3055].
- **Proxmox stesso non ha tiering in calendario:** "no Proxmox release date", "realistically… a ways out" [fonte: M3016].

## 3. Cosa si rompe davvero (quanto è difficile)

- **Migrazione live:** vedi §1, numeri Red Hat [fonte: M3043]. Nutanix: in migrazione le pagine su swap vengono riportate in RAM; il bilanciatore tratta le VM in overcommit come più costose da spostare [fonte: M3045]. AWS EVS: vMotion più lento con tiering [fonte: M3057].
- **p99 e VM escluse:** VMware esclude le VM sensibili alla latenza, SEV/SGX/TDX, FT, VM ≥512 GB, nested [fonte: M3049]; Red Hat "Unsuitable for low latency workloads" [fonte: M3055].
- **Vicini rumorosi:** Meta a LPC 2026 (Shakeel Butt): il reclaim dentro lock condivisi del kernel è "cross-tenant priority inversion, and overcommit makes it worse", con dati della flotta Meta [fonte: M3072, M3073]. Problema aperto nel kernel.
- **Pezzi che non si possono spostare:** le hugepage HugeTLB non vanno in swap in Linux [fonte: M3022]; VFIO passthrough blocca tutte le pagine, "Prevents memory overcommit" [fonte: M3039, M3038]; VM riservate escluse [fonte: M3049]. Con THP la memoria recuperabile scende da 33-49% a 16-25% [fonte: M3034], cioè circa la metà [calcolo: riga E]; lo swap a livello host causa 5,0× più flush TLB [fonte: M3034].
- **Scoprire cosa è freddo costa:** "reclaiming cold memory efficiently remains an unsolved problem" (TU Dresden, 24/4/2026) [fonte: M3005]; la scansione DAMON a regioni funziona male sotto virtualizzazione [fonte: M3022]; VMware spende ~1/8 di core sugli host piccoli [fonte: K2045].
- **Usura NVMe:** VMware chiede dischi Mixed Use ≥3 DWPD, classe di endurance D (≥7300 TBW) e RAID1 (due dischi senza RAID non supportati) [fonte: M3047, M3049]; i Read Intensive hanno 7% di spazio di riserva contro 28% e code di latenza peggiori; il carico è "write-heavy, highly random" [fonte: M3048]; SSD consumer senza DRAM: picchi di 10 s [fonte: M3061].
  - Conto [calcolo: righe B]: un disco da 1 TB a 3 DWPD regge in media 34,7 MB/s di scritture; a 1 DWPD 11,6 MB/s. La velocità della configurazione d'esempio di memtierd nella documentazione NRI, 50 MB/s [fonte: K2044], se fosse continua, su un disco da 1 TB sarebbe 4,32 DWPD (oltre il limite VMware), su 3,84 TB 1,125 DWPD. [deduzione] Un provider che accende memtierd con la configurazione d'esempio su un disco RI piccolo può consumarlo; serve un regolatore che limiti la scrittura al budget del disco.

## 4. Quanto vale il nostro lavoro rispetto a una buona configurazione gratuita

- **Misure pubbliche gratuito contro commerciale: nessuna.** Ho cercato confronti zswap/DAMON/memtierd contro VMware/MEXT sulla stessa macchina: non trovati. Le più vicine: FlexSwap +25%/+30% contro lo swap cgroup di Linux [fonte: M3022]; le misure Red Hat (Linux di serie contro opzione 3) [fonte: M3043]; gli studi dei venditori VMware/Lenovo (numeri del venditore, J1008). Red Hat ha provato solo con un disco finto `scsi_debug` a 100 µs ("We lost old hardwares") [fonte: M3043]. [deduzione] Il vuoto di misure conferma che la prova T1 del memo (noi contro memtierd + kernel regolato, senza perdere p99) resta decisiva.
- **Cosa resta difendibile (difensore):** (a) il regolatore per-VM "quanto spostare e quanto scrivere" che Red Hat lascia come lavoro futuro [fonte: M3043]; (b) lo strumento di misura "cosa succede se": VMware ha dovuto costruire un "Memory Tiering Assessment Tool" [fonte: M3049] e un utente Proxmox chiede proprio una metrica di rischio [fonte: M3035]; (c) default sicuri: zswap e non zram, esclusioni automatiche (hugepage, VFIO, VM riservate), budget DWPD, uscita sicura prima della migrazione; (d) integrazione Proxmox, che non ha nulla in calendario [fonte: M3016].
- **Cosa non è più difendibile da solo:** la sola correzione della migrazione (Red Hat la pubblica gratis) e la sola regola "sposta le pagine ferme da 10 s" (memtierd la fa già, K2044). [deduzione] "Rifarlo con Claude + open source" è possibile per un provider con un ingegnere del kernel; il provider medio non ce l'ha (vedi §2).

## 5. Chi paga e quanto vale (conto)

- Costo per GB: DRAM DDR5 ~$40/GB contro NVMe ~$1/GB (40:1) [fonte: M3050]; Red Hat: DRAM ~$30-45/GB, NVMe <$1/GB [fonte: M3043]. Host 2 TB solo DRAM $81.920 contro 1 TB DRAM + 1 TB NVMe $41.984: -48,8% sul costo memoria [calcolo: riga A; WWT scrive ~$80k contro ~$41k, coerente].
- Pressione sui prezzi: Hetzner +25-37% (aprile 2026), OVH/netcup/Hetzner rincari 18-49%, Contabo assorbe i costi citando "infrastructure efficiency improvements" [fonte: M3067, M3069]; netcup a settembre 2026 alza i prezzi dei nuovi ordini per "continuing sharp rise in hardware" [fonte: M3077]; un operatore: server da $20k di cui $10k di RAM [fonte: M3068]; TrendForce: nessuna normalizzazione prima di fine 2027/2028 [fonte: M3067]. [deduzione] Il problema "RAM cara" è reale per i provider medi; quanto pagherebbero noi: non trovato (non esiste dato pubblico).

## 6. Domande da investitore (metodo Olix)

1. "Red Hat lo regala in QEMU, perché comprarlo da voi?" Risposta: Red Hat regala la migrazione, non il regolatore per-VM né la misura; da provare con T1.
2. "I provider medi vogliono davvero l'overcommit, se la regola è non farlo?" Segnali: rincari 18-49%, Contabo che punta sull'efficienza, utenti Proxmox che chiedono una metrica. Nessun provider ha detto "pagherei": non verificato.
3. "E se Proxmox lo integra?" Oggi nessuna data [fonte: M3016]; rischio reale a 2-3 anni [deduzione].
4. "Cosa succede al primo incidente (brownout, p99)?" Cloudflare con zram mostra il rischio [fonte: M3025]; serve un'uscita automatica misurata.

## 7. Cosa provare (in ordine)

1. T1 del memo: nostro regolatore contro memtierd + zswap + MGLRU regolati, stessa macchina, p99 e scritture su NVMe misurate.
2. Applicare l'opzione 3 di Red Hat (mincore + MADV_PAGEOUT) appena pubblicata e misurare la migrazione con un NVMe vero (loro hanno usato solo `scsi_debug`).
3. Misurare le scritture reali per GB spostato contro il budget DWPD (righe B).
4. Contare su un host Proxmox tipico quanta memoria è esclusa (hugepage, VFIO, THP).

## Verdetto: **regge con condizioni**

Il candidato non cade: i provider medi non se lo fanno in casa perché la regola del mestiere, i default (zram, swap su ZFS, Debian senza zswap) e i rischi non misurabili (migrazione, p99, vicini, usura) li fermano, e il kernel per NVMe non ha ancora la promozione delle pagine calde. Cambia però il memo in due punti: (1) **la migrazione live non è più un fossato**: Red Hat ha una correzione piccola in QEMU, da pubblicare; (2) il valore si sposta sul **regolatore per-VM + misura "cosa succede se" + default sicuri (DWPD, esclusioni)**, che Red Hat elenca come lavoro futuro e VMware ha dovuto costruire. Condizioni: vincere T1 senza perdere p99; un provider che accetti un NVMe MU (o il budget DWPD); Sangfor ancora da leggere.

## Cosa non ho potuto verificare

- Confronti pubblici gratuito contro commerciale: cercati (forum, LWN, KVM Forum, LPC, arXiv), non trovati.
- LowEndTalk e WebHostingTalk: 403 (M3002, M3021); quindi niente opinioni dirette da quei forum.
- Sangfor: 4 pagine 403 (M3051-M3054).
- Quando le patch Red Hat entreranno in QEMU: le slide dicono solo "Polish/Publish" (M3043).
- Prezzo che un provider medio pagherebbe: nessun dato pubblico.
- Blowfish (M3034) letto solo fino al §4.4.
