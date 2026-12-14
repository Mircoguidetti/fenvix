# Revisione esterna Y - giro 1 (Y1, Y2, Y3)

Data: 14/12/2026. Revisore esterno (hosting VPS, KVM/Proxmox, memoria Linux, mercato server). Non ho scritto le schede.
Non ho modificato le schede e non ho fatto commit.

**Cosa vendiamo e a chi (riga del mercato):** software sugli host KVM/Proxmox di un provider VPS che sposta la memoria
fredda delle VM su NVMe locale o nella RAM libera di server vicini; lo compra il provider che paga i server. Prezzo:
pilot fisso, poi 25% della RAM risparmiata. Numeri fuori da questa riga non contano.

**Cosa ho fatto:**
- Riletto le righe citate nelle fonti Y1/Y2/Y3/RV (con `grep -n` e `sed -n`).
- Rilanciato tutti i calcoli: `Y1_prezzi_mext.py` e `.awk`, `Y2_valore_c1.py` (con `python3 -I`) e `.awk`,
  `Y3_ram_vps_prezzo.py` e `.awk`. Le uscite sono **identiche** a quelle salvate (`diff` vuoto, 6 su 6).
- `Y2_ram_ferma.*`: non rilanciato (i dati grezzi non ci sono più); ho controllato la logica e gli indici delle
  colonne rispetto agli schemi.
- Calcolo nuovo del revisore, fatto in due modi: `calcoli/RVY_modelli_prezzo.py` (formule) e
  `calcoli/RVY_modelli_prezzo.awk` (somme mese per mese). Uscite `RVY_modelli_prezzo.out` e `_awk.out`: uguali,
  tranne l'arrotondamento al mese dell'awk.
- Cambio euro/dollaro: **non verificato**. Ho usato una scansione da 1,05 a 1,20.

**Fonti nuove (prefisso RW):**
- RW002 (BuySellRam, MEXT): letta, niente sul prezzo.
- RW004 (RCRTech, acquisto MEXT): letta.
- RW005 (kernel, DAMON design): letta la parte sulle azioni.
- RW006 (forum Proxmox, kernel 6.8): letto il primo messaggio.
- RW001 (slide FMS 2025 di Smerdon): HTTP 000, timeout.
- RW003 (arXiv 2601.05047): non pertinente, parla di prezzi storici della DRAM.

---

## 1. Controlli (36)

Legenda: OK = confermato; ERR = errore; DEB = vero ma più debole di come è scritto.

| # | Scheda, riga | Cosa dice | Controllo nella fonte | Esito |
|---|---|---|---|---|
| 1 | Y1 r.52-53 | Requisiti CPU solo EPYC 7003+ e Threadripper 5000+, flag avx e constant_tsc | Y1001 r.125-128 | OK |
| 2 | Y1 r.54-55 | Contraddizione con "any processor" | Y1001 r.111-112 | OK, segnalata bene |
| 3 | Y1 r.51, r.56 | "Oggi solo AMD" | Y1008 r.145: "**will be** exclusive to AMD hardware" (futuro) | DEB: è un annuncio più un requisito scritto. Non è provato che il binario si rifiuti su Intel (Y1 r.62 lo dice) |
| 4 | Y1 r.68 | "deployed at the guest operating system level and not at the hypervisor level" | Y1001 r.213-214 | OK come citazione; vedi rilievo A2 sul significato per KVM |
| 5 | Y1 r.70-72 | 8+ core, 64 GB+, NVMe dedicato, niente swap, Secure Boot spento | Y1001 r.123-133, r.192, r.197 | OK |
| 6 | Y1 r.73-75 | Debian/Proxmox fuori dal supportato | Y1001 r.161-178 (c'è Ubuntu 24.04, kernel 6.8.0-31) e r.149-151 ("many similar combinations run without modification"); RV001 r.403 cita Debian; RW006 r.63: il kernel 6.8 di Proxmox VE 8 "is based on the upcoming Ubuntu 24.04 Noble" | ERR/DEB: il kernel di Proxmox è della stessa famiglia del kernel supportato |
| 7 | Y1 r.85 | Titolo: "Sì: due core per ogni installazione" | RV001 r.399 dice 2 core; Y1001 r.243 dice "single CPU core" per il motore AI; Y1008 r.135 dice "one core per VM" | DEB: il titolo dice 2, il testo dice 1-2 |
| 8 | Y1 r.86 | Citazione FAQ sui due core | RV001 r.399 | OK |
| 9 | Y1 r.94 | 3,99 $/GB/anno prima dell'acquisto | RV002 r.83; Y1018 r.31, r.58; Y3001 r.100 | OK |
| 10 | Y1 r.96-99 | Slide SDC: 7,50-7,62 $/GB-anno, base non nota | Y1014 r.328-342. Il ricavo MEXT è **uno solo per riga**, uguale per 50/50 e per 25/75. Quindi nel 2025 la base non dipendeva dalla quota su flash | DEB: indizio non usato (rilievo A5) |
| 11 | Y1 r.100-104 | Vendita tramite OEM, fase 1 e fase 2 | Y1008 r.147: in fase 2 "aims to **begin** selling licenses" | OK nel testo. Ma Y1 r.230 e Y3 r.141 lo usano come se la licenza fosse già in vendita (rilievo A7) |
| 12 | Y1 r.105-106 | 58 TB, 601 k$ contro 3,3 M$, 82% | Y1016 r.203-204; 601.000/58.000 = 10,36 $/GB, 3,3 M/58.000 = 56,9 $/GB | OK |
| 13 | Y1 r.110 | 145 sistemi, 5 M$ | Y1008 r.117 | OK (numero del venditore) |
| 14 | Y1 r.121 | Nessun requisito di rete | RV001 r.401 | OK |
| 15 | Y1 r.124-126 | Il gruppo viene da TidalScale; Waldspurger | RV002 r.60-63; Y1014 r.438-449 | OK |
| 16 | Y1 r.152-153 | Manopole cgroup: `memory.reclaim`, `swappiness` | Y1032 r.1116-1138 | OK |
| 17 | Y1 r.154 | DAMON_RECLAIM cita la virtualizzazione con overcommit | Y1028 r.95 | OK |
| 18 | Y1 r.156 | memtierd sposta tra nodi NUMA o manda in swap | Y1031 r.10-15. Il README dice anche "swapping data out **and back into RAM**" | DEB: memtierd ha già il comando per riportare in RAM |
| 19 | Y1 r.158 | Swap Tiers non verrà fuso, frase di Weiner | Y1035 r.81-83 (citata dentro una risposta) | OK |
| 20 | Y1 r.167-169 | "La configurazione non dà prefetch" | RW005 r.711-719: l'azione DAMOS `willneed` chiama `madvise(MADV_WILLNEED)` su una zona. Su memoria anonima andata in swap questo la riporta in RAM (comportamento del kernel, da `mm/madvise.c`; non riletto qui). In più c'è il readahead dello swap al page fault | ERR in parte: c'è un prefetch grezzo. Manca il prefetch **predittivo** (rilievo A3) |
| 21 | Y1 r.171 | Nessun livello di swap per VM | Y1035 | OK |
| 22 | Y1 r.172 | Nessun livello "RAM di un altro host" su rete normale | Nessun prodotto, è vero. Ma con la sola configurazione si può usare come swap ad alta priorità un ramdisk di un altro host esportato con NVMe/TCP (deduzione mia, non provata; noto il rischio di stallo dello swap su disco di rete) | DEB |
| 23 | Y2 r.48-56 e uscite | Numeri Google e Alibaba | `Y2_ram_ferma.out`: 49,3%, 22,9%, 53,8%, 9,3% | OK, coincidono |
| 24 | Y2 calcoli, colonne | Indici delle colonne | Google: task_events c[10] = memory request; task_usage c[6] = canonical, c[8] = unmapped page cache; machine_events c[5] = memory. Alibaba: meta c[7] = mem_size; usage c[4] = mem_util; machine c[3]. Nell'awk sono tutti spostati di +1 per il prefisso | OK |
| 25 | Y2 r.59-65 | Scarto tra python e awk su Google (ultima o prima request) | Spiegazione coerente col codice (`req[...] =` sovrascrive; nell'awk `!(k in req)`) | OK |
| 26 | Y2 r.63-65 | Reiss: "about 50% of the memory allocation", "does not exceed about 50%" | Y2008 r.572-573, r.698-704 | OK |
| 27 | Y2 r.70 | "In tutte e due le tracce l'uso include la page cache [Y2008]" | Y2008 parla solo di Google (r.561). Y2003 e Y2004 non dicono nulla sulla cache di Alibaba | ERR (rilievo M4) |
| 28 | Y2 r.122-137 | Valore 10.438-61.487 €/anno (python) e 9.704-61.457 (awk) | Rilanciati: identici. 0,9×51.200×0,32/0,68×17,97×0,25 = 97.419 | OK come aritmetica |
| 29 | Y2 r.134 | Scarto python/awk fino al 7%, per i passi da 4 GB | 2.323 contro 2.160 = −7,0% | OK |
| 30 | Y2 r.92, r.105 | VPS a coda 1: 119/89/38 µs | Y2018 r.344, r.370, r.396 | Numeri OK. Ma 38 µs con p99,9 a 0,561 ms fa pensare alla cache dell'host, non all'NVMe (rilievo M5) |
| 31 | Y3 r.94-95 e uscite | Spesa RAM per 100 e 1.000 server | Rilanciati python e awk: identici | OK |
| 32 | Y3 r.111-117 | Tabella noi contro MEXT A/B, 1,8-4,1x, 6-41x, pareggio in 1,2-1,4 anni e 2,4-2,7 anni | `Y3_ram_vps_prezzo.out` sezioni B, C e D | OK come aritmetica. 41x usa il prezzo di luglio, che non è in tabella (basso) |
| 33 | Y3 r.75 | Dicembre = 1.240 × 1,10-1,15 | W1010 r.71: il riferimento a 1.240 $ è "around the same time" del COMPUTEX 2026 (giugno). Y3023 r.73: +13-18% nel 3Q26. Y3019 r.126: +10-15% nel 4Q26 | ERR: manca il passo del 3Q26 (rilievo M1) |
| 34 | Y3 r.90 | 512 GB per server da HorizonIQ | Y3047 r.302, r.308: 9,7 TB è la RAM **delle VM spostate**, non la RAM installata nei 19 nodi (cluster HA con Ceph, r.301) | ERR (rilievo M2) |
| 35 | Y3 r.130-132 | Aumenti di prezzo di Hetzner, OVH, Leaseweb | Y3005 r.78: +99% in Germania, +158% negli USA, CPX41 da 38,99 a 120,49 €. CX/CAX +30-38% e CCX/CPX +107-204% sono solo in Y3008 r.77-80 (fonte di terzi). Y3009 r.177-179: dal 1/4, nuovi ed esistenti. W4011 r.104-111: OVH OK. Y3006 r.74, r.92-110: Leaseweb | Hetzner e OVH OK. Leaseweb: vedi rilievo B1 |
| 36 | Y3 r.101-104 | "Nessuna fonte dice su quale GB si paga" | Y3001 r.100, RV002 r.83: vero alla lettera. Indizi non usati: Y1001 r.316-322 (parametro `mextMemory` in GB o % della DRAM); RW004 r.65 ("per GB per year of **managed memory**", terzi); Y1014 r.328-342 (vedi #10) | DEB (rilievo A5) |

---

## 2. Rilievi

### CRITICI

**C1. Y2 e Y3 usano due prezzi diversi per "il 25%", e la conclusione su MEXT dipende da quale si sceglie.**
- Dove: Y2 r.113-115 e `Y2_valore_c1.py` r.5 (25% del listino annuo, che si ripete ogni anno); Y3 r.107 e r.115 (25%
  del prezzo d'acquisto della RAM, una volta sola); Y3 r.122-123 (ammette di non aver fatto il caso Y2).
- Calcolo (`RVY_modelli_prezzo.*`, sezione 1): col modello Y2 paghiamo 0,25 × 17,97 = 4,49 €/GB/anno, cioè
  4,72-5,39 $/GB/anno. È **1,18-1,35 volte MEXT caso B** (3,99). Su 5 anni fa 23,6-27,0 $/GB, più del prezzo
  contrattuale della RAM stessa (21,3-26,3 $/GB).
- Quindi "siamo più economici" (Y3 r.115) vale solo col modello Y3. Col modello Y3, invece, il valore di Y2 per 100
  server scende di 4,4-4,6 volte (sezione 2): da 10.438-61.487 €/anno a circa **2.250-13.900 €/anno**.
- Correzione: scegliere un solo modello di prezzo e rifare Y2 sez. 3 e Y3 sez. 3 con quello. Esempio: un modello
  "per GB e per anno" sotto 3,99 $ (il modello Y3 equivale a circa 1,0-1,1 $/GB/anno su 5 anni). Va scritto in tutte
  e due le schede.

### ALTI

**A1. Il valore di Y2 conta come nostro anche il risparmio che si ottiene gratis con la configurazione.**
- Dove: Y2 r.116-117 e r.122-137.
- Il caso centrale prende K dalle quote di Google (zswap, cioè memoria compressa) e di Meta (TMO = Senpai + zswap/SSD).
  Sono proprio gli strumenti che Y1 r.161-164 classifica come "configurazione, non prodotto".
- Il nostro valore è solo **l'aumento** di K (a parità di rallentamento) dato dal prefetch e dalla misura, più
  l'eventuale livello remoto. Non è misurato da nessuna parte.
- Correzione: chiamare il numero di Y2 "valore del tiering intero (tetto)" e non "a noi". Aggiungere una riga:
  "valore incrementale rispetto a zswap/DAMON = da misurare nel pilot".

**A2. "MEXT gira solo nella VM" non vuol dire che non possa girare sull'host KVM.**
- Dove: Y1 r.67-75, r.212, r.218; Y3 r.148.
- Su KVM l'hypervisor è un Linux, e le VM sono processi QEMU. Un host Proxmox su EPYC, con un NVMe libero e senza
  swap, rispetta i requisiti "bare metal" di Y1001 r.123-133.
- Il kernel di Proxmox VE 8 è basato sul kernel di Ubuntu 24.04 [RW006 r.63], cioè la stessa riga della tabella
  supportata [Y1001 r.176]. La guida stessa dice che altre combinazioni "run without modification" [r.149-151].
- Se funzionasse, cadrebbero le righe "Dove gira", "Costo CPU" (2 core per host, non per VM) e "Sistema" della
  tabella Y1 r.210-220.
- Non verificato in nessuna direzione (il pacchetto non è pubblico).
- Correzione: scrivere "non supportato sull'host secondo la guida; se funzioni sull'host KVM non si sa", e
  abbassare quelle tre righe da "prova" a "regola di supporto, che AMD può cambiare".

**A3. "La configurazione non dà prefetch" è troppo forte.**
- Dove: Y1 r.167-170 e r.204-205.
- Il kernel ha già un prefetch grezzo:
  - DAMOS `willneed` riporta in RAM zone intere secondo il loro schema di accesso [RW005 r.711-719];
  - memtierd ha il comando per riportare i dati in RAM [Y1031 r.14-15];
  - il readahead dello swap porta in RAM le pagine vicine al page fault.
- Quello che manca davvero è il prefetch **predittivo** (sequenze apprese, come MEXT).
- Correzione: sostituire "prefetch" con "prefetch predittivo per pagina". Aggiungere DAMOS `willneed` alla tabella
  Y1 r.148-159 come base gratuita da battere nella misura.

**A4. Y3 dichiara "candidato forte" senza aver fatto i punti (2) e (4), e va contro Y1.**
- Dove: Y3 r.143, r.147, r.150.
- Y1 r.230 dà "debole-medio" e Y1 r.161-164 dice che la base è configurazione. Y3 non lo riprende.
- Il "forte sul prezzo" dipende da C1.
- Correzione: allineare l'esito a quello di Y1 ("debole-medio, non scartato") finché C1 e A1 non sono risolti.

**A5. La base del prezzo MEXT non è "del tutto ignota": ci sono indizi nei due sensi, e nessuno li usa.**
- Dove: Y1 r.97-99 e r.244; Y3 r.101-105.
- Verso il caso B (GB su flash):
  - il prodotto si configura in "GB di MEXT Memory" (`mextMemory`, di default 20% della DRAM) [Y1001 r.316-322];
  - RCRTech scrive "per GB per year of managed memory" [RW004 r.65] (fonte di terzi, ambigua).
- Verso il caso A o C (memoria totale): nelle slide 2025 il ricavo è lo stesso per 50/50 e per 25/75 [Y1014
  r.328-342].
- Con questi dati la base resta non verificata.
- Correzione: citare questi indizi. Il caso A favorisce noi in ogni scenario; il caso B dipende da C1.

### MEDI

**M1. Il prezzo contrattuale di dicembre è sottostimato.**
- Dove: Y3 r.75.
- 1.240 $ è un prezzo di giugno [W1010 r.71]. Mancano il 3Q26 (+13-18% [Y3023 r.73]) e poi il 4Q26 (+10-15%).
- Risultato: 1.541-1.683 $, cioè **24,1-26,3 $/GB** e non 21,3-22,3.
- Effetto (`RVY_modelli_prezzo.*`, sezione 3): pareggio con MEXT B in 1,5-1,65 anni (non 1,2-1,4); MEXT B su 5 anni
  costa 3,0-3,3 volte noi.
- La direzione del confronto non cambia. Correzione: rifare la tabella di Y3 r.109-113.

**M2. I 512 GB per server non hanno appoggio.**
- Dove: Y3 r.90 e r.160.
- 9,7 TB sono la RAM delle VM spostate, non la RAM degli host [Y3047 r.302, r.308]. In un cluster HA serve RAM di
  scorta per il failover, quindi la RAM installata è probabilmente più alta [deduzione].
- Correzione: dire "ipotesi senza fonte" e mostrare il risultato anche con 256 e 768 GB.

**M3. La "spesa in RAM" è il valore di rimpiazzo a prezzi di oggi, non la spesa vera.**
- Dove: Y3 r.87-95, r.144-146.
- Server comprati nel 2023-2025 hanno pagato la RAM 3,5-5 volte meno [RV002 r.44].
- Il risparmio "una tantum" si incassa solo quando il provider compra server nuovi o si espande.
- Correzione: dirlo; contare solo la crescita annua e i rinnovi.

**M4. Page cache di Alibaba: la fonte citata non lo dice.**
- Dove: Y2 r.70. Y2008 parla di Google; Y2003 e Y2004 non nominano la cache.
- Correzione: "per Alibaba non si sa".

**M5. Il disco "più veloce" dei VPS misurati probabilmente non è l'NVMe.**
- Dove: Y2 r.92, r.102-106.
- Il VPS C legge in media a 38 µs, con p99,9 a 0,56 ms. Sotto la latenza tipica di un NVMe TLC (70-90 µs, Y2 r.86,
  r.90) vuol dire che risponde probabilmente la cache dell'host [deduzione].
- Correzione: togliere C dalla "conferma in media" (resta 89-119 µs).

**M6. Y2 e S3 non sono d'accordo su Alibaba.**
- Y2 r.55: memoria libera mediana per server 9,3%.
- S3 r.70: "Alibaba almeno 30% sempre libera" [S3002, S3003].
- Correzione: spiegare se sono tracce diverse (2017 contro 2018) o misure diverse.

**M7. Il limite "non usata" non è la grandezza che conta su KVM.**
- Dove: Y2 r.117-120.
- La RAM che l'ospite non ha mai toccato non occupa RAM dell'host: si recupera già con overcommit, ballooning e KSM.
  Il prodotto guadagna sulla RAM **usata ma fredda**, che Y2 r.71-72 dice di non poter stimare.
- Usare 22,9% come tetto di K è quindi una scelta arbitraria (Y2 r.78 lo ammette in parte).
- Correzione: presentarlo come scenario, non come "limite".

**M8. Leaseweb letto male.**
- Dove: Y3 r.132.
- "+49% da inizio 2026" si riferisce ai **prezzi** VPS, "by as much as" (fino a), non ai costi [Y3006 r.73-74].
- Manca il Giappone +7% [Y3006 r.104].
- Y3 r.146 "16-200%" esclude Giappone (7%) e Scaleway (2%, Y3 r.133).
- Correzione: "2-200%, mediana intorno a +20-40%". Questo numero è da calcolare.

**M9. "Mercato validato" è troppo.**
- Dove: Y1 r.230, Y3 r.141.
- AMD ha comprato MEXT, ma le licenze non sono ancora in vendita (fase 2, Y1008 r.147), e 145 sistemi è un numero
  del venditore.
- RCRTech [RW004 r.81] indica come primo mercato naturale le "second-tier clouds", cioè il nostro segmento: è un
  rischio, non un'esclusione.
- Correzione: "interesse validato da un acquisto; clienti paganti non pubblici; il nostro segmento è nel radar della
  stampa".

### BASSI

- **B1.** Y1 r.85: il titolo dice "due core"; il testo dice "1 o 2". Correggere il titolo in "1-2 core per
  installazione".
- **B2.** Y3 r.119-120: "ha senso solo con risparmi del 50%" è falso a prezzi di contratto. A 50%: valore della RAM
  risparmiata = 256 × 21,31 = 5.455 $, MEXT A su 5 anni = 10.214 $, cioè 1,87 volte. Togliere la frase o rifarla.
- **B3.** Y3 r.115: "41 volte" usa il prezzo di luglio, che non è nella tabella. Scrivere "6-36 volte" coi prezzi
  della tabella, o aggiungere la colonna.
- **B4.** Y2 r.5: "21 file letti", ma 3 sono ripresi da S3 senza rileggerli. Scrivere "18 letti + 3 ripresi".
- **B5.** Y3 r.33: Hetzner "several thousand servers" è testo standard del comunicato [Y3009 r.201]. Va segnato come
  dichiarazione di Hetzner su di sé (lo è già, ma conviene non usarlo come misura).

---

## 3. Verdetto per scheda

- **Y1: NON PULITO.**
  - Quattro alti: A2, A3, A5, e M9 che pesa sull'esito.
  - La parte su MEXT è letta bene alla lettera (controlli 1-2, 4-5, 8-9, 12-17, 19, 21).
  - Il vantaggio contro MEXT è più fragile di come appare in tabella: dipende da regole di supporto, non da limiti
    tecnici provati. L'esito "debole-medio, non scartato" resta ragionevole.
- **Y2: NON PULITO.**
  - I calcoli si rifanno identici e la lettura delle tracce è corretta.
  - Ma il valore "a noi" (C1, A1) usa un modello di prezzo diverso da Y3 e conta come nostro anche il risparmio della
    configurazione gratuita. Il tetto del 22,9% è di una grandezza diversa da quella che conta (M7).
- **Y3: NON PULITO.**
  - Calcoli riproducibili, ma "siamo più economici" vale solo col modello una tantum (C1).
  - Manca il passo del 3Q26 nel prezzo (M1), i 512 GB non hanno appoggio (M2), e l'esito "forte" va contro Y1 (A4).

**Sull'idea:** **non si chiude.**
- Nessun rilievo dimostra che l'idea non funziona. Dimostrano che **tre numeri decisivi non sono ancora fissati**:
  1. il modello di prezzo (C1);
  2. il guadagno rispetto a zswap/DAMON/memtierd gratuiti (A1, A3);
  3. se MEXT possa girare sull'host KVM (A2).
- Anche nel caso peggiore che ho calcolato (modello una tantum, K = 4,8%), restano circa 2.250 €/anno per 100 server.
  È basso, ma non è zero. Il centro (K 7-19%) è circa 3.400-10.900 €/anno.
- Per arrivare ai numeri di S3 serve la misura sul cliente (pilot), già proposta in Y1 r.234-236.
  **Serve il "sì" di Mirko.**

**Stato complessivo: NON PULITO** (1 critico, 5 alti, 9 medi, 5 bassi).
