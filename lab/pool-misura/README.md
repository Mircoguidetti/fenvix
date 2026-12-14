# Pool di memoria: misure vere su GitHub Actions

Idea provata: il server dell'host sposta la memoria "fredda" delle VM fuori dalla RAM (su NVMe o nella RAM di un
altro server), così ogni server ospita più VM. Qui si misura il meccanismo, gratis, sui runner di GitHub Actions.
Non ci sono numeri di mercato in questo file.

Tutti i numeri sotto vengono da `analisi_py.out` (Python, `analisi.py`) e sono rifatti in un secondo modo
indipendente da `analisi_awk.out` (awk + sort, `analisi.awk` lanciato da `analisi_awk.sh`). I due file sono uguali
(controllato con `diff`). I dati grezzi sono in `risultati/`.

## Dove e con cosa

- Macchina: runner `ubuntu-latest` di GitHub (Ubuntu 26.04, kernel 7.0.0-1020-azure), 2 CPU, 7,9 GB RAM, /dev/kvm,
  disco NVMe virtuale Azure (~170-200 µs a 4K). CPU diversa da runner a runner (AMD EPYC 7763 / 9V45 / 9V74,
  Intel Xeon 8370C / 6973P-C: righe `CPU:` in `risultati/*/sistema.txt` e `risultati/giro*/*/sistema.txt`).
  Per questo ogni prova confronta solo con la propria misura a riposo, sullo stesso runner.
- Workflow: `.github/workflows/pool-misura.yml` (gira al push del proprio file, solo su questo ramo). 4 giri usati:
  - giro 1 (A + B, 9 job): A riuscita; B con difetti (cache del disco dell'host contata nel cgroup, controllo
    della porta Redis sbagliato): dati tenuti in `risultati/giro1/`, NON usati nelle tabelle.
  - giro 2 (10 job): B con `cache=none`, misure da 60 s, livelli ogni 5%, 8 s di assestamento dopo ogni livello.
  - giro 3 (6 job): come il giro 2, con VM (1 vCPU) sulla CPU 0 e memtier sulla CPU 1, riscaldamento 120 s,
    controllo deriva finale.
  - giro 4 (6 job): come il giro 3, ma 60 s di assestamento col carico acceso dopo ogni cambio di livello
    (stato stabile invece del transitorio) e livelli ogni 10%. **È la misura principale per la tabella C.**
- Backend di swap (`comune.sh`):
  - `disco`: file di swap sul disco del runner.
  - `nbd`: dispositivo nbd servito da `nbd-server` (processo utente) via TCP su 127.0.0.1, dati in tmpfs (RAM).
  - `nvmetcp`: NVMe/TCP su 127.0.0.1, target nel kernel (nvmet) sopra un disco in RAM (brd). È il modello più vicino
    a "RAM di un altro server" via NVMe-oF.
  - `ram`: /dev/ram0 (brd), disco in RAM locale: costo minimo del solo software di swap (solo prova A).
  - `zswap`: zswap acceso (compressore lzo, pool max 20% della RAM) + swap su disco. Configurazione Linux esistente.
  - `damon`: il kernel del runner NON ha DAMON (`# CONFIG_DAMON is not set` in
    `risultati/giro2/B_redis_damon/sistema.txt`), quindi DAMON_RECLAIM non si può provare qui. Ripiego misurato:
    `memory.reclaim` proattivo a ritmo fisso (ogni 2 s, 2-64 MB/s) con swap su disco (`prova_b.sh`, backend
    `reclaimritmo` nel CSV).
- Il TCP su 127.0.0.1 NON include il filo di rete. Per la rete si somma un valore da fonte già nel repo: ntprof
  (NSDI'25), lettura 4K NVMe/TCP a iodepth 1, tratto di rete "S3-S5" = 14,3 µs
  (`docs/ricerca-idee/fonti/RR5001-ntprof-nsdi25.txt` righe 568-571).

## A. Latenza di un page fault "maggiore" (pagina in swap)

Come (`faultlat.c`, `prova_a.sh`): processo in un cgroup v2, 1 GB di memoria anonima (pagine da 4 KB, niente pagine
enormi; ogni pagina 2048 byte casuali + 2048 zeri, comprimibile ~2:1), spinto tutto in swap con `memory.reclaim`,
poi letto 1 byte da 20.000 pagine a caso (ognuna una volta sola), tempo misurato per pagina. `page-cluster=0`
(niente lettura anticipata), zswap spento salvo la riga zswap. Controllo: fault maggiori contati da `getrusage`
19.126-19.994 su 20.000 (`risultati/A/uscita.txt`).

Numeri da `analisi_py.out` sezione "== A" (dati grezzi `risultati/A/fault_*.csv`):

| backend | mediana µs | p99 µs | + rete 14,3 µs (ntprof) |
|---|---|---|---|
| pagina già in RAM (controllo) | 0,28 | - | - |
| disco del runner | 201,9 (ripetuto: 191,4) | 612,9 (ripetuto: 277,7) | - |
| nbd, TCP 127.0.0.1, server utente, dati in tmpfs | 40,3 | 54,2 | 54,6 |
| NVMe/TCP 127.0.0.1, target nel kernel, dati in RAM | 9,9 | 17,0 | 24,2 |
| disco in RAM locale (brd) | 2,4 | 4,3 | - |
| zswap (dati ~2:1) | 5,7 | 8,1 | - |

Lettura: con un target nel kernel, "RAM di un altro server" costa ~24 µs a pagina (10 misurati + 14 di rete da
fonte), cioè ~8 volte meno del disco del runner (~200 µs). nbd con server in spazio utente costa 4 volte di più
di NVMe/TCP nel kernel. zswap (già in Linux) è il più veloce ma la RAM liberata è solo metà: per 1 GB spostato il
pool compresso occupa 0,58 GB (`zswap.current=579932613` in `risultati/A/uscita.txt`).

## B. Rallentamento di Redis e memcached in una VM mentre l'host sposta la sua memoria

Come (`prova_b.sh`): VM QEMU/KVM (Ubuntu 24.04 cloud image, 3 GB, rete tap+vhost), con dentro Redis 7.0 oppure
memcached; il processo qemu sta nel cgroup `/sys/fs/cgroup/poolvm` dell'host. Dati: 1,6 milioni di chiavi da
1000 byte (`--random-data`), caricate con 100 connessioni intercalate (così le chiavi calde sono sparse nelle pagine).
Carico: memtier_benchmark 2.6.2 dall'host, 1 SET ogni 10 GET, chiavi con distribuzione gaussiana (centro del
campo, dev. std. = 1/6 del campo, predefinito di memtier), 2 thread x 8 connessioni, 60 s per misura.
Si abbassa `memory.high` del cgroup: 100% (3 volte), poi 95/90/.../30% (giri 2-3) o 90/80/.../30% (giro 4)
della memoria misurata a regime. Per ogni passo: ops/s, latenza p50 e p99, swap e zswap del cgroup, fault maggiori.

Definizioni (uguali in `analisi.py` e `analisi.awk`):
- quota spostata = 1 - (anon + zswap) del cgroup / (anon + zswap) a riposo (media delle 3 misure "base").
  Conta la RAM davvero liberata (il pool compresso di zswap resta in RAM e quindi conta come non liberato).
- rallentamento = 1 - ops/s / ops/s a riposo. p99 relativo = p99 / p99 a riposo.
- rumore a riposo = (max - min) / media delle 3 misure base.

Tabella per passo completa: sezione "== B" di `analisi_py.out`.

## C. Risultato chiave: quota di memoria spostata entro un rallentamento dato

Regola: quota massima tra i passi in cui il rallentamento (o l'aumento di p99) resta entro la soglia, fermandosi al
primo passo che la supera (sezione "== C" di `analisi_py.out`).

Valori del **giro 4** (stato stabile, 60 s di assestamento), quota spostata in % della memoria della VM
(2,77-2,86 GB a riposo). Tra parentesi: giro 3 / giro 2 (8 s di assestamento, quindi con il transitorio).

| carico | backend | rumore a riposo | quota con rall. ≤1% | ≤5% | ≤10% | p99 ≤10% | quota max misurata |
|---|---|---|---|---|---|---|---|
| Redis | disco | 1,9% | 0 (0 / 0) | 41,8 (0 / 0) | 41,8 (0 / 0) | 12,3 | 70,5 |
| Redis | NVMe/TCP (RAM remota) | 3,2% | 0 (0 / 22,7) | 0 (14,2 / 66,5) | 26,2 (23,1 / 75,8) | 0 | 71,1 |
| Redis | zswap + disco | 0,8% | 0 (0 / -) | 42,3 (0 / -) | 42,3 (55,9 / -) | 0 | 76,2 |
| Redis | nbd (RAM remota, server utente) | (giro 2) 2,6% | 0 | 14,0 | 33,2 | 33,2 | 70,9 |
| memcached | disco | 11,8% | 0 (0 / 0) | 32,1 (21,4 / 13,5) | 61,7 (30,5 / 25,3) | 61,7 | 72,3 |
| memcached | NVMe/TCP (RAM remota) | 6,7% | 0 (0 / 0) | 0 (17,8 / 0) | 23,4 (17,8 / 15,8) | 23,4 | 71,2 |
| memcached | zswap + disco | 4,4% | 0 (0 / 0) | 22,1 (16,1 / 14,7) | 22,1 (16,1 / 14,7) | 22,1 | 83,3 |
| memcached | nbd (RAM remota, server utente) | (giro 2) 1,3% | 0 | 0 | 30,3 | 0 | 70,8 |

Come leggere:
- La soglia ≤1% non si raggiunge mai: il rumore a riposo è 0,8-11,8%, quindi l'1% non si può misurare qui.
- I passi non sono monotoni: subito dopo un abbassamento di `memory.high` il kernel butta fuori anche pagine
  calde e il passo successivo paga il ritorno (es. memcached zswap giro 4: 39,1% spostato -> 18,3% più lento con
  3378 fault/s, poi 44,3% -> 1,2% con 51 fault/s; righe `giro4/B_memcached_zswap,6` e `,7` della sezione B).
  La regola "fermati al primo passo oltre soglia" quindi è severa.
- Stato stabile più pulito: le righe `finale` (dopo tutti i passi si toglie il limite, `memory.high=max`, 120 s di
  carico, poi 2 misure). La memoria fredda resta fuori da sola perché nessuno la tocca: quota spostata e
  rallentamento (giro 4, sezione B di `analisi_py.out`):
  Redis disco 62,2% / 2,2% e 1,8%; Redis NVMe/TCP 56,4% / 7,9% e 5,6%; Redis zswap 60,5% / 4,7% e 3,7%;
  memcached disco 63,8% / -7,1% e 1,5%; memcached NVMe/TCP 65,6% / 8,8% e 3,4%; memcached zswap 73,4% / 3,1% e 3,5%.
  Cioè: in questi carichi il 56-73% della memoria della VM resta fuori dalla RAM con un rallentamento dello
  stesso ordine del rumore (0,8-11,8%). Attenzione: questa memoria comprende anche pagine che la VM ha toccato
  all'avvio e non usa più (cache del sistema ospite, memoria libera già toccata), non solo i dati di Redis/memcached.
- Sopra il ~60% spostato tutti i backend rallentano molto (giro 4, livello 30%: 9,5-51,3% più lenti, 933-2816 fault/s).

## Regola severa: la configurazione Linux esistente fa già lo stesso?

Risposta: **sì, in questo banco di prova la configurazione Linux esistente ottiene da sola la stessa quota allo
stesso rallentamento.** Dati:
- `memory.high` + swap sul disco del runner (tutto già in Linux) sposta 41,8% (Redis) e 32,1% (memcached) entro il
  5%, e nelle righe `finale` 62-64% con 2% o meno (giro 4). Il backend "RAM remota" NVMe/TCP, 8 volte più veloce a
  fault (tabella A), non fa meglio: 0% entro il 5% e 56-66% nelle righe `finale` con 3-9% (rumore dei suoi runner 3,2-6,7%).
- Perché: a regime i fault sono pochi. Esempio Redis disco giro 4, 41,7% spostato: 0-49 fault/s; a ~200 µs l'uno
  sono al massimo ~10 ms di attesa al secondo, cioè ≤1% del tempo (calcolo: 49 x 0,0002 s = 0,0098 s). Il backend
  veloce conta solo dove i fault sono migliaia al secondo, cioè oltre il ~60% spostato, dove tutti superano il 10%.
- zswap (già in Linux) sta allo stesso livello: Redis 42,3% entro il 5% (giro 4).
- DAMON_RECLAIM non è nel kernel del runner (`# CONFIG_DAMON is not set`): non provato. Il ripiego "reclaim
  proattivo a ritmo fisso" (giro 2, solo Redis) è peggiore di `memory.high`: già al ritmo più basso, 2 MB/s, sposta
  38,5% ma rallenta 13,9%; a 8 MB/s 81,3% e 56,4% (righe `giro2/B_redis_damon`). Il dato memcached di questo ripiego
  è andato perso (vedi Limiti).

Cosa NON dicono questi dati: non dicono niente su server veri con NVMe veri, reti vere, carichi veri e molte VM
insieme; non misurano chi decide quanto togliere a ogni VM (qui il limite lo fissa lo script). Dicono che il
meccanismo di base (swap della memoria della VM dall'host) esiste già in Linux e funziona anche su un disco lento,
e che in questi carichi la RAM remota non ha dato un vantaggio misurabile entro il 10% di rallentamento.

## Limiti (tutti rendono il risultato prudente, salvo dove scritto)

- Disco virtuale Azure lento (~200 µs a 4K): un NVMe vero da server sta a ~70-100 µs (non misurato qui).
- 2 CPU per host, VM, client memtier, swap e server nbd: la contesa di CPU aggiunge rumore (colonna rumore).
  Con rumore del 1-3% la soglia "≤1%" non è distinguibile dal rumore.
- VM dentro una VM Azure (virtualizzazione annidata): i fault della VM costano di più che su un server vero.
- 127.0.0.1 non è una rete: per nbd e nvmetcp si somma 14,3 µs (ntprof) solo nella tabella A; nella prova B il
  filo di rete NON c'è (rende B ottimista per nbd/nvmetcp di circa 14 µs per fault).
- Carichi sintetici (memtier, gaussiana); dati casuali (poco comprimibili: svantaggia zswap rispetto a dati veri).
- Un solo runner per prova; i giri 2, 3 e 4 sono ripetizioni su runner diversi: si guardino tutti.
- MySQL/sysbench: non fatto (tempo).
- Due job del giro 2 (redis zswap, memcached ritmo fisso) hanno perso i dati al salvataggio (corsa tra `git add` e la
  scrittura finale di qemu.log: "cannot pull with rebase: You have unstaged changes" nel log del job).

## Rifare l'analisi

    cd lab/pool-misura
    python3 analisi.py > analisi_py.out
    sh analisi_awk.sh > analisi_awk.out
    diff analisi_py.out analisi_awk.out    # nessuna differenza

Minuti di Actions usati (stima dai tempi dei job): giro 1 ~1 h 40 min, giro 2 ~4 h, giro 3 ~3 h, giro 4 ~3 h 20 min
(job in parallelo; i tempi esatti sono nei check-run dei commit 31a933e, d0bdde0, ef8c6ce, 1645885).

## Verifica del Claude principale (14-12-2026)

- `python3 -I analisi.py` e `sh analisi_awk.sh` rifatti: uscite uguali tra loro e uguali a quelle salvate.
- Terzo modo, scritto senza leggere `analisi.py`/`analisi.awk`: `verifica_indipendente.awk` (comando in testa al file).
  Dà per il giro 4 gli stessi numeri della tabella C (≤5%, ≤10%, rumore, righe `finale`).
- Nota su NVMe/TCP: nel giro 4 rallenta del 6-10% anche con pochi fault (Redis livello 80%: 310 fault, -8,6%),
  perché il target nvmet gira sullo stesso host di 2 CPU della VM. Su due server veri il target sta sull'altro server:
  qui NVMe/TCP è svantaggiato. Anche togliendo questo svantaggio, a regime i fault sono pochi e il disco fa già
  ~42% entro il 5%: il vantaggio misurato della RAM remota sulla configurazione gratuita resta 0.
- Δ nel modello unico (`docs/ricerca-idee/calcoli/Y_modello_unico.py`): per la parte "RAM di altri server" Δ = 0 GB,
  quindi valore 0. Il tetto 1.399-26.988 $/anno per 100 server vale solo se il cliente oggi NON usa già swap +
  `memory.high` sulle VM (da misurare nel pilot: è la "configurazione gratuita del cliente" della definizione).
  Quanti provider lo usano già: non l'ho verificato.
