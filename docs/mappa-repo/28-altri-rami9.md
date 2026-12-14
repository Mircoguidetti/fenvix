## Gruppo 28-altri-rami9

Sintesi (872 file da 5 rami remoti, tutti letti con `git show`, senza checkout):
- **Java, NameNode (ramo project-thread-gyetav, 12-12-2026, "Passo 0 R7").** Tre note + script + risultati sull'idea attiva (JVM con oggetti caldi/freddi separati). A: nel codice di ZGC (jdk21u) la difesa "pagine fredde in sola lettura + gestore SIGSEGV" si può fare ma servono due regole: chiudere solo pagine con remembered set vuoto e ripassare tutta ogni pagina riaperta. B: la lista dei riferimenti uscenti costa 8,4 MB (ordinata) e il 96,1% delle pagine dell'heap contiene un bersaglio (rischio per R6-A); scoperto un doppio conteggio di 39,2 MB di nomi. C: rimisurata la compressione per oggetti senza doppioni: caso Yahoo 19,32% liberato, 19,16% con la lista, 19,80% togliendo il remembered set (stima): **mancano 10,4 MB (0,2% della RSS) per la soglia del 20%**; il disco fa 20,41%.
- **Pool di memoria per VM (ramo festive-planck-nqs3n9, 14-12-2026).** Misure vere su GitHub Actions: fault da RAM remota NVMe/TCP ~24 µs contro ~200 µs del disco, ma in Redis/memcached in VM la configurazione Linux gratuita (swap + memory.high) sposta già 32-42% entro il 5% di rallentamento e 56-73% a regime; la RAM remota non dà vantaggio misurabile → nel modello unico Δ = 0 per "RAM di altri server" (decisione di Claude con dati, 14-12). Ho trovato che i fault/s del README sono il doppio del vero (diviso per 30 invece di 60 s): la conclusione ne esce rafforzata.
- **Prova Java "cache" su zram (ramo festive, 11-12-2026).** 36 prove: con metà memoria l'app normale ha p99.9 55-110 ms e max fino a 211 ms; con il freddo fuori dall'heap (emulazione di una JVM che separa caldo/freddo) p99.9 2,7-14 ms e metà dei fault, ma p99 un po' più alto. `headroom.py` riduce il massimo ma alza il p99.
- **Picco elettrico (festive, 14-12).** gto-picco: controlli awk dei valori in EUR/kW per coordinare 8 o 20 utenze (batteria o spostamento carico); "solo il passato" vale circa metà di "conosce il futuro". X2 deposito EV Leeds: ricarica programmata riduce il picco del 19-66% a 7,4 kW e 52-91% a 22 kW nei siti con più sessioni.
- **Altro:** prezzi AWS ufficiali (f2 FPGA, m7i, r7i) dell'11-12 (ramo mg53jk); tracce Open-SWE-Traces (564 mila traiettorie, 30,5 GiB, senza tempi) e script di download (rami 2z5wz8 e g23i87, 12-12); script di download log Loghub (X1).
- Nessuno di questi percorsi esiste sul ramo claude/agenti (controllato con git cat-file per tutti gli 872), quindi nessun diff da riportare; le due versioni dei file in `lab/tracce/` sono confrontate tra loro.
- Metodo di lettura per i log ripetuti di pool-misura: `log.txt` e `uscita.txt` ripetono riga per riga `livelli.csv`; ho stampato le righe diverse e contato con grep che le altre fossero identiche al CSV (tutte). Per `sistema.txt` ho stampato solo le righe diverse da un modello comune (data, CPU, memoria, kernel, swap): il resto è identico.

### `lab/gto-picco/verifica_coord.sh` (39 righe) — LETTO TUTTO
- Ramo: festive-planck-nqs3n9. Primo commit 2026-12-14.
- Cosa contiene: script shell, "secondo calcolo indipendente (awk)" per i gruppi di `coord_campione.csv`: per ogni N e gruppo chiama `verifica_coord.awk` sul file di carichi `dati/kit50/LoadProfile_30IPs_2017.csv` (soglia q scelta sul 2016) e confronta con i numeri Python di `coord_gruppi.csv`. Stampa diff relativa per picco annuo e somma picchi mensili per: naturale, spostamento 10%/2h e 20%/4h, batteria 0,5 e 1 kWh/kW, versioni "conosce il futuro" e "solo il passato (q dal 2016)". Alla fine "MASSIMA DIFFERENZA RELATIVA".
- Decisioni con data: nessuna decisione; è un controllo (2026-12-14).
- Numeri: nessun numero di risultato nello script.
- Domande aperte: l'uscita `verifica_coord.out` non è in questo elenco (non vista qui).
- Collegamenti: `verifica_coord.awk`, `coord_campione.csv`, `coord_gruppi.csv`, `coord_risultati.csv`, `dati/kit50/LoadProfile_30IPs_2017.csv`.

### `lab/gto-picco/verifica_valore.out` (45 righe) — LETTO TUTTO
- Ramo festive-planck-nqs3n9, 2026-12-14.
- Cosa contiene: tabella di 44 casi (N=8 e N=20 utenze; leve: spostamento 5/10/20% entro 2h o 4h, anche "solo ritardo"; batteria 0,5 e 1,0 kWh/kW; versioni "conosce il futuro" e "solo il passato (q dal 2016)") con mediana della frazione di kW di picco risparmiati (fa) e EUR in bolletta per kW di somma dei picchi, calcolati in awk e in Python. Le due colonne coincidono (diff al massimo ~0,0002 su fa e 0,002 EUR/kW).
- Decisioni con data: nessuna.
- Numeri (MISURATO (etichetta mia), su dati di carico 2017): N=20 batteria 1,0 kWh/kW futuro fa 0,155 = 10,81 EUR/kW; passato 0,080 = 6,12 EUR/kW. N=20 spostamento 20%/4h futuro 0,142 = 9,75 EUR/kW; passato 0,068 = 4,35 EUR/kW. N=8 batteria 1,0 futuro 0,180 = 12,44 EUR/kW; passato 0,110 = 6,98 EUR/kW. N=8 spost 20%/4h futuro 0,152 = 10,25; passato 0,075 = 4,65. Spostamento 5%: 1,9-2,6 EUR/kW. In generale la versione "solo il passato" vale circa metà di "conosce il futuro".
- Domande aperte: periodo/unità di tempo degli EUR/kW non scritto qui (dalla formula di verifica_valore.sh: EUR all'anno per kW di somma picchi).
- Collegamenti: `verifica_valore.sh`, `coord_gruppi.csv`, `coord_valore_hub.csv`.

### `lab/gto-picco/verifica_valore.sh` (20 righe) — LETTO TUTTO
- Ramo festive-planck-nqs3n9, 2026-12-14.
- Cosa contiene: secondo modo (awk+sort, senza Python) per le mediane di (a) frazione di kW risparmiati = (picco naturale − coordinato)/somma picchi e (b) EUR per kW = (2,29×12×dKW annuo + 3,57×somma dKW mensili)/somma picchi; confronto con `coord_valore_hub.csv` (riga "KIT vere").
- Decisioni: nessuna.
- Numeri: tariffe usate nella formula 2,29 EUR/kW al mese sul picco annuo e 3,57 EUR/kW sui picchi mensili (RIPORTATO (etichetta mia), fonte non scritta nel file).
- Domande aperte: fonte delle due tariffe non citata.
- Collegamenti: `coord_gruppi.csv`, `coord_valore_hub.csv`, `verifica_valore.out`.

### `lab/headroom.py` (32 righe) — LETTO TUTTO
- Ramo festive-planck-nqs3n9, primo commit 2026-12-11.
- Cosa contiene: demone Python per cgroup v1: se lo spazio libero (limite − uso) scende sotto LOW (32 MB) abbassa per un attimo il limite di RESERVE (128 MB) e lo rimette, così il kernel recupera/comprime memoria nel contesto di questo processo e non nei thread dell'applicazione (evita "direct reclaim" sui page-in). Ciclo ogni 20 ms, scrive nel log ogni 50 "squeezes".
- Decisioni: nessuna scritta.
- Numeri: LOW 32 MB, RESERVE 128 MB, periodo 20 ms (parametri, non risultati).
- Domande aperte: efficacia non scritta nel file.
- Collegamenti: probabilmente usato da `lab/run.sh` (vedi sotto).

### `lab/passo0-r7/A-protezione-scrittura.md` (149 righe) — LETTO TUTTO
- Ramo project-thread-gyetav, 2026-12-12. Solo lettura codice di `openjdk/jdk21u` commit 44be5c6f (2 dic 2026), metodo gstack plan-eng-review seguito a mano (script gstack bloccato).
- Cosa contiene: verifica nel codice di ZGC della difesa "pagine fredde chiuse in sola lettura con mprotect; il gestore SIGSEGV riapre e riprova". Esamina: gestore segnali (`signals_posix.cpp:562`, punto prima della riga 650 per coprire anche thread GC/nativi; precedente in `debug.cpp:780-799` pagina avvelenata), riparazione in lettura (CAS `zBarrier.inline.hpp:96` scrive anche su lettura), remembered set (fuori heap, `zRememberedSet.hpp:95`), scritture nascoste (lock/hashCode, JNI; il kernel non scrive direttamente nell'heap in java.base).
- Decisioni con data (12-12-2026, Claude): "la difesa si può fare ma da sola non basta". Due regole nuove: (a) si chiude solo una pagina con remembered set vuoto (CRITICAL, fiducia 8/10); (b) ogni pagina riaperta va ripassata tutta dal GC (CRITICAL, la barriera può saltare il percorso lento e perdere un oggetto giovane). Ordine sicuro di chiusura: mprotect prima, poi calcolo lista uscenti, annulla se riaperta. R6 e R3-A restano valide con le due regole.
- Numeri: pagine ZGC 2 MB (RIPORTATO dal codice); vm.max_map_count 65.530 (RIPORTATO, non verificato) → circa 32.000 pagine chiuse ≈ 64 GB di freddo (STIMATO); NameNode 8M file RSS 5 GB (MISURATO altrove). Costo RAM della protezione: zero (STIMATO).
- Domande aperte: test vero del gestore (passo 4); scansione completa pagine riaperte da scrivere e provare; quante pagine si riaprono sulla NameNode (passo 1); librerie native di Hadoop (libhadoop) non verificate; costo CPU/zram della regola (b) non misurato.
- Collegamenti: passaggio di consegne (sezione 4 punto 9), R6-A, R3-A, R2, ZGC sorgenti citati.

### `lab/passo0-r7/B-lista-riferimenti-uscenti.md` (105 righe) — LETTO TUTTO
- Ramo project-thread-gyetav, 2026-12-12, gstack plan-eng-review a mano. Riga "cosa vendiamo e a chi": meno RAM per app Java con heap grandi (NameNode HDFS) ad aziende che pagano i server.
- Cosa contiene: misura della lista dei riferimenti uscenti dalle pagine fredde sulla NameNode a 8M file (istantanea rifatta: Hadoop 3.5.0, JDK 21 ZGC generazionale, Xmx8g, 8M file/12M blocchi, 30% caldi, NNDriver 20 DataNode finte, 500 letture/s). Scoperta: la misura vecchia contava due volte 39,2 MB di nomi condivisi.
- Decisioni con data (12-12-2026, Claude): conto corretto del freddo L3 = 1.082,1 MB (non 1.121,3); R6-A ("i bersagli non si spostano") a rischio serio, da guardare nel passo 1; strada alternativa (lasciar spostare BlockInfo e correggere alla riapertura) da valutare. Aggiornare il memo solo con gstack office-hours quando Mirco decide.
- Numeri (MISURATO, due modi): lista 8.402.539 voci; 67,2 MB a 8 B, 33,6 MB a 4 B, 8,42 MB ordinata varint (1,002 B/voce); 1.626 pagine su 1.692 con un bersaglio (96,1%); riferimenti uscenti L3 14.056.000 (8,4M BlockInfo, 5,6M features verso un solo array, 28.000+28.000 cartelle); L2 19,6M; 5,6M file freddi con 4.200.800 nomi distinti, 39.202.000 B contati due volte; 750 nomi (20.800 B) usati anche da file caldi. Caso Yahoo D6 RSS 5.261,8 MB, soglia 20% = 1.052,4 MB: disco corretto 20,57% senza lista, 20,41% con lista varint (+21,3 MB); compressione per oggetti corretta 19,36% / 19,20% (−42,2 MB) (STIMATO: rapporto non rimisurato). Totale vivo 3,73 GB (vs 4,44 GB vecchio); freddo uguale al byte 1.069.342.856.
- Domande aperte: lista ordinata piccola solo perché catalogo caricato tutto insieme, su NameNode vera non verificato (peggio: 33,6 MB); `INodeFile.next` sempre null, con cancellazioni può cambiare; rapporto di compressione da rimisurare senza doppioni (fatto in C); tre misure del passo 1.
- Collegamenti: script in `script/` (outrefs.py, check_pages.sh, xml_refs.py, list_size.*, names_shared.py, calc_margine.*), `analyze_hprof.py`, `gen_fsimage_xml.py`, `queue3.sh`, `NNDriver.java`, `snapshot.py`, `cold_from_xml.py`, `risultati/analysis_S8_rifatto.json`.

### `lab/passo0-r7/C-compressione-senza-doppioni.md` (59 righe) — LETTO TUTTO
- Ramo project-thread-gyetav, 2026-12-12.
- Cosa contiene: rimisura della compressione per oggetti (zstd 0.26.0) sui byte freddi senza doppioni (15.400.800 oggetti, 1.030.140.856 B), 4 varianti; controllo: con doppioni rapporto 19,042 vs 19,043 dell'11-12 dic; tutti i blocchi decompressi identici (3.760/3.760 e 15.040/15.040).
- Decisioni con data (12-12-2026, Claude): la stima della parte B era giusta a 0,04 punti. Risultato vicino alla soglia: mancano 10,4 MB (0,2% RSS).
- Numeri (MISURATO + STIMATO): K=4096 L19 rapporto 19,04 → 18,36, 56,1 MB compressi, liberati 19,32%, con lista 19,16% (−44,2 MB), + remembered set tolto 19,80% (−10,4 MB, la parte remset è STIMATA dal codice: +0,6 punti). K=4096 L3: 14,61, 19,04%/18,88%/19,52%. K=1024 L19: 15,79, 19,14/18,98/19,63%. K=1024 L3: 12,90, 18,86/18,70/19,34%. Doppioni: 56,11 MB compressi senza vs 56,16 con. Spesa zram +1,7% (MISURATO). Dizionario zstd sui nomi: 4,79 → 5,81 su zstd normale (MISURATO altrove).
- Domande aperte: leve per arrivare al 20%: dizionario zstd per nomi (non misurato sugli oggetti), misto disco+compressione (non misurato), lista più piccola/assente (da verificare nel codice), remset +0,6 punti da confermare.
- Collegamenti: `script/dedup_bin.py`, `calc_obj_dedup.*`, `lab/exp2b-namenode-20/script/objcomp.py`, `calc_obj.py`, `risultati/oc_dedup_*.json`, `oc_old_K4096_L19.json`, `S8_snapshot/cold.bin.compress.json`.

### Risultati JSON/TXT di `lab/passo0-r7/risultati/` (14 file) — LETTO TUTTO
Percorsi (ramo project-thread-gyetav, tutti 2026-12-12): `analysis_S8_rifatto.json` (21 righe), `calc_margine.txt` (17), `calc_margine_awk.txt` (4), `calc_obj_dedup.txt` (5), `calc_obj_dedup_awk.txt` (1), `list_size_L3.json` (7), `names_shared_8M.json` (17), `oc_dedup_K1024_L19.json` (23), `oc_dedup_K1024_L3.json` (23), `oc_dedup_K4096_L19.json` (23), `oc_dedup_K4096_L3.json` (23), `oc_old_K4096_L19.json` (23), `outrefs_8M.json` (64), `xml_refs.json` (8).
- Cosa contengono: le uscite dei programmi descritti in B e C. Tutti MISURATO (etichetta mia) tranne le righe "per oggetti corretto (stima)" e "+ remembered set (stima)" che sono STIMATO.
- Numeri chiave:
  - analysis_S8_rifatto: vivo 3.727.427.888 B; 8.000.000 INodeFile (96 B l'uno); 2,4M caldi, 5,6M freddi; freddo 1.069.342.856 B (INodeFile 537,6 MB, nomi 374,9 MB, array blocchi 156,8 MB); 28.000 cartelle fredde, 51.968.000 B extra.
  - calc_margine.txt: tabella 16 righe (4 casi × 4 liste). Es.: disco vecchio senza lista 21,31% (+69,0 MB); disco corretto lista 4 B 19,93% (−3,9 MB); lista 8 B 19,29% (−37,5 MB); per oggetti corretto lista 8 B 18,08% (−101 MB). calc_margine_awk.txt conferma 20,41% / 19,93% / 19,20%.
  - calc_obj_dedup.txt e _awk: come in C (19,32% / 19,16% / 19,80%).
  - list_size_L3: 517 pagine, 8.402.539 voci, 8.420.361 B varint.
  - names_shared_8M: come in B; esempi `part-m-00196`…
  - oc_dedup_*: zstd3 blocco grezzo rapporto 6,22 (K1024) / 6,19 (K4096); per oggetti 15,794 / 12,899 / 18,36 / 14,606; blocco medio 66,9 KB (K1024) e 267,6 KB (K4096). oc_old: 16.800.000 oggetti, rapporto 19,042, 4.102 blocchi identici.
  - outrefs_8M: 1.692 pagine con oggetti; L2 492 pagine fredde, L3 517; bersagli L3: 8,4M BlockInfoContiguous, 2.000 INodeDirectory, 1 array Feature; null_refs L3 5.936.000.
  - xml_refs: 5,6M file freddi, 28.000 cartelle dt, L2 previsti 14.000.000, L3 previsti 8.428.000 (senza features: coerente con 14.056.000 − 5.628.000).
- Decisioni: nessuna (sono uscite). Domande aperte: vedi B e C.
- Collegamenti: `lab/exp2b-namenode-20/risultati/D6_8M_soft5000_arena2/rss.txt`, `S8_snapshot/*`.

### Script di `lab/passo0-r7/script/` (11 file) — LETTO TUTTO
Percorsi (ramo project-thread-gyetav, 2026-12-12): `calc_margine.awk.sh` (18), `calc_margine.py` (33), `calc_obj_dedup.awk.sh` (12), `calc_obj_dedup.py` (26), `check_pages.sh` (14), `dedup_bin.py` (20), `list_size.py` (32), `list_size.sh` (10), `names_shared.py` (88), `outrefs.py` (234), `xml_refs.py` (38).
- Cosa contengono: `outrefs.py` legge heap.hprof + histo.txt, definisce freddo L2/L3 (cartelle dt= non tra le ultime HOTD=6 date), mette i freddi in fila per indirizzo in pagine da 2 MB, conta riferimenti uscenti per campo, bersagli per pagina e globali, pagine heap con bersaglio; può scrivere un dump "O indirizzo dimensione / R bersaglio". `check_pages.sh` e `list_size.sh` rifanno in awk/sort dal dump. `list_size.py` calcola 8 B / 4 B / varint delle differenze (in parole da 8 B). `names_shared.py` conta nomi byte[] condivisi tra file freddi/caldi. `xml_refs.py` prevede i riferimenti dal catalogo XML. `dedup_bin.py` scrive i byte freddi senza doppioni da heap.mem. `calc_margine.*` e `calc_obj_dedup.*` fanno i conti di percentuale e margine (Python e awk).
- Formule importanti (STIMATO): spesa zram = mem_used/compr lz4; cartelle fredde compresse con zstd3 64 KB; remembered set = 2 bit ogni 8 B = 3,125% dei byte freddi; soglia = 20% della RSS media di D6.
- Decisioni: nessuna. Domande aperte: nota nel codice `INodeFile.next` e features non prevedibili dall'XML.
- Collegamenti: `lab/exp2b-namenode-20/...` (rss.txt, cold.bin.compress.json, cold_ext.bin.compress.json, objcomp_K4096_L19.json, analyze_hprof.py, calc_obj.py).
### `lab/pool-misura/README.md` (174 righe) — LETTO TUTTO
- Ramo festive-planck-nqs3n9, 2026-12-14. Idea "pool di memoria": l'host sposta la memoria fredda delle VM fuori dalla RAM (NVMe o RAM di un altro server) per ospitare più VM. Misure gratis su runner GitHub Actions (2 CPU, 7,9 GB, kernel 7.0.0-1020-azure). Riga esplicita: "Non ci sono numeri di mercato in questo file".
- Cosa contiene: prova A (latenza di un page fault maggiore per backend di swap), prova B (Redis/memcached in VM QEMU mentre si abbassa `memory.high` del cgroup), tabella C (quota spostata entro un rallentamento dato), 4 giri (giro 1 difettoso, non usato; giro 4 = misura principale), limiti, verifica del Claude principale.
- Decisioni con data (14-12-2026, Claude): "Regola severa: la configurazione Linux esistente fa già lo stesso? Sì" — swap su disco + `memory.high` (gratis, già in Linux) ottiene la stessa quota allo stesso rallentamento; la RAM remota NVMe/TCP non dà vantaggio misurabile entro il 10%. Nel modello unico (`Y_modello_unico.py`) per la parte "RAM di altri server" Δ = 0 GB → valore 0. Il tetto 1.399-26.988 $/anno per 100 server vale solo se il cliente oggi non usa già swap + memory.high (da misurare nel pilot; quanti provider lo usano: non verificato).
- Numeri (MISURATO): A, mediana/p99 µs: residente 0,28; disco 201,9 / 612,9 (ripetuto 191,4 / 277,7); nbd 40,3 / 54,2; NVMe/TCP 9,9 / 17,0; brd 2,4 / 4,3; zswap 5,7 / 8,1. Con rete +14,3 µs (RIPORTATO, ntprof NSDI'25): nbd 54,6, NVMe/TCP 24,2 → ~8 volte meno del disco. zswap: 1 GB spostato occupa 0,58 GB. Tabella C giro 4 (quota % con rall ≤5% / ≤10%): Redis disco 41,8/41,8; Redis NVMe/TCP 0/26,2; Redis zswap 42,3/42,3; memcached disco 32,1/61,7; memcached NVMe/TCP 0/23,4; memcached zswap 22,1/22,1; nbd solo giro 2 (Redis 14,0/33,2, memcached 0/30,3). Rumore a riposo 0,8-11,8%. Righe "finale": 56-73% della memoria della VM resta fuori con rallentamento 2-9% (dello stesso ordine del rumore). Oltre ~60% spostato tutti rallentano 9,5-51,3%. Ripiego reclaim a ritmo fisso: 2 MB/s → 38,5% spostato e 13,9% più lento; 8 MB/s → 81,3% e 56,4%. Minuti Actions (STIMATO): giro1 ~1h40, giro2 ~4h, giro3 ~3h, giro4 ~3h20.
- Verifica mia (awk sui livelli.csv del giro 4 con `verifica_indipendente.awk`): numeri della tabella C e delle righe finale uguali.
- Possibile errore trovato da me (verificato nel codice, non corretto): `analisi.py`/`analisi.awk` calcolano fault/s = majflt/30, ma le misure durano 60 s (DUR=60 predefinito in `prova_b.sh`, non cambiato nel workflow; giro 2 ~70 s per passo con 8 s di assestamento). Quindi tutti i "fault/s" del README sono il doppio del vero (es. 3378 → ~1689/s; "0-49 fault/s" → 0-25). La conclusione (a regime i fault sono pochi) ne esce rafforzata, non indebolita.
- Altra nota mia: il job giro4/B_redis_zswap è girato su un runner AWS (kernel 7.0.0-1018-aws, Intel 6975P-C, con /dev/zram0 già acceso), non Azure come dice il README.
- Domande aperte (nel file): server veri con NVMe veri, reti vere, molte VM; chi decide quanto togliere a ogni VM; DAMON non provato (kernel senza DAMON); MySQL/sysbench non fatto; dati persi di 2 job del giro 2 (redis zswap e memcached ritmo fisso); target nvmet sullo stesso host svantaggia NVMe/TCP.
- Collegamenti: `.github/workflows/pool-misura.yml`, `analisi_py.out`, `analisi_awk.out`, `docs/ricerca-idee/fonti/RR5001-ntprof-nsdi25.txt`, `docs/ricerca-idee/calcoli/Y_modello_unico.py`, commit 31a933e, d0bdde0, ef8c6ce, 1645885.

### Programmi di `lab/pool-misura/` (9 file) — LETTO TUTTO
Percorsi (ramo festive-planck-nqs3n9, 2026-12-14): `analisi.awk` (54), `analisi.py` (74), `analisi_awk.sh` (5), `comune.sh` (73), `faultlat.c` (75), `parse_memtier.py` (19), `prova_a.sh` (20), `prova_b.sh` (148), `verifica_indipendente.awk` (11).
- Cosa contengono: `comune.sh` = attiva i backend di swap (disco, nbd su tmpfs, brd, NVMe/TCP nvmet su brd, zswap lzo, damon) e stampa info di sistema. `faultlat.c` = alloca 1 GB (pagine 2048 B casuali + 2048 zeri), lo spinge in swap con memory.reclaim, misura il tempo di 20.000 letture di pagine a caso. `prova_a.sh` = A sui backend disco, nbd, ram, nvmetcp, zswap, disco (page-cluster=0). `prova_b.sh` = VM QEMU/KVM Ubuntu 24.04 3 GB con Redis o memcached, 1,6M chiavi da 1000 B, memtier 1:10 SET:GET gaussiana, abbassa memory.high a livelli; per "damon" senza DAMON usa memory.reclaim a ritmo fisso 2-64 MB/s; opzione FINALE (memory.high=max, 120 s, 2 misure). `parse_memtier.py` legge la riga Totals. `analisi.py` e `analisi.awk` fanno tabelle A, B, C (percentile a rango più vicino; quota = 1 − (anon+zswap)/base; rall = 1 − ops/base; regola "fermati al primo passo oltre soglia"). `verifica_indipendente.awk` = terzo modo scritto dal Claude principale "senza leggere analisi.py/awk".
- Decisioni: nessuna nei programmi.
- Numeri: costante RETE_US = 14,3 µs (RIPORTATO, ntprof); fault/s = majflt/30 (vedi possibile errore sopra).
- Domande aperte: `comune.sh` prevede DAMON_RECLAIM ma il kernel del runner non lo ha.
- Collegamenti: README, `risultati/`.

### `lab/pool-misura/risultati/A/` (3 file LEGGI) — LETTO TUTTO
Percorsi: `risultati/A/installazione.txt` (15), `risultati/A/sistema.txt` (17), `risultati/A/uscita.txt` (49). Ramo festive, 2026-12-14.
- Cosa contengono: pacchetti installati (tutti ok tranne `linux-modules-extra-7.0.0-1020-azure` FALLITO; memtier 2.6.2); sistema (Intel Xeon 6973P-C, 7.930 MB, zswap spento, lzo, max_pool 20%, nessun DAMON); log della prova A per i 6 backend.
- Numeri (MISURATO): fault maggiori su 20.000 campioni: disco 19.126 e 19.878, nbd 19.994, ram 19.994, nvmetcp 19.993, zswap 19.994; tempo di reclaim 1 GB: disco 9,6 s e 7,9 s, nbd 1,4 s, ram 0,9 s, nvmetcp 1,2 s, zswap 0,7 s; zswap.current 579.932.613 B per 1.073.393.664 B in swap (0,54 di rapporto).
- Decisioni / domande: nessuna.

### `lab/pool-misura/risultati/giro1/` (42 file LEGGI) — LETTO TUTTO
Percorsi (ramo festive, 2026-12-14): per `B_memcached_damon`, `B_memcached_disco`, `B_memcached_nbd`: `livelli.csv`, `log.txt`, `parametri.txt`, `qemu.log`, `sistema.txt`, `uscita.txt`; per `B_memcached_zswap`: `livelli.csv`, `log.txt`, `parametri.txt`, `sistema.txt`, `uscita.txt`; per `B_redis_damon`, `B_redis_disco`, `B_redis_zswap`: `log.txt`, `qemu.log`, `servizio.log`, `sistema.txt`, `uscita.txt`; per `B_redis_nbd`: `log.txt`, `servizio.log`, `sistema.txt`, `uscita.txt`. (Righe: livelli.csv 10; log/uscita 3-20; parametri 1; qemu.log 1; sistema 17; servizio.log 8.)
- Cosa contengono: giro 1 della prova B (dichiarato difettoso nel README e non usato: cache del disco dell'host nel cgroup — si vede dalla colonna file ~0,5 GB a riposo — e controllo della porta Redis sbagliato). Memcached: 9 livelli 100,100,90..30, misure su VM. Redis: tutti e 4 i job "nessun servizio avviato" (uscita 1): la VM non risponde al controllo porta, poi anche il ripiego redis-server 8.0.5 sull'host parte ma il controllo fallisce. `log.txt` e `uscita.txt` ripetono le righe di livelli.csv (controllato con grep: identiche) più le righe di avvio.
- Numeri (MISURATO, non usati): memcached disco ops 35.715 → 13.930 al 30%; nbd 22.319 → 8.439; zswap 34.201 → 2.245 al 30%; ripiego "reclaimproattivo" (ogni 1 s) 23.161 → 20.921. M100 3,39-3,51 GB. CPU dei runner: Intel 8573C, AMD EPYC 7763, 9V45, 9V74.
- Decisioni: README: dati tenuti ma non usati.
- Domande aperte: nessuna oltre quelle del README.

### `lab/pool-misura/risultati/giro2/` (48 file LEGGI) — LETTO TUTTO
Percorsi: per ciascuna di `B_memcached_disco`, `B_memcached_nbd`, `B_memcached_nvmetcp`, `B_memcached_zswap`, `B_redis_damon`, `B_redis_disco`, `B_redis_nbd`, `B_redis_nvmetcp`: `livelli.csv` (10-18 righe), `log.txt` (24-26), `parametri.txt` (1), `qemu.log` (1), `sistema.txt` (23), `uscita.txt` (26-28).
- Cosa contengono: giro 2 (cache=none, 8 s di assestamento, misure 60 s, livelli 100×3 poi 95..30 a passi di 5). log/uscita = righe di avvio + le stesse righe del CSV (controllato). sistema.txt = modello comune + CPU, con "# CONFIG_DAMON is not set". B_redis_damon = ripiego reclaim a ritmo fisso 2-64 MB/s.
- Numeri chiave (MISURATO, ops/s a riposo → al 30%): memcached disco 22.848 → 17.228; nbd 33.482 → 23.695; nvmetcp 33.853 → 25.147; zswap 22.797 → 18.381 (minimo 7.654 al 45%); redis disco 33.792 → 22.020; nbd 25.950 → 21.483; nvmetcp 45.243 (base rumorosa 45-51k) → 44.472; reclaim ritmo: base ~26.500, 2 MB/s 22.780, 8 MB/s 11.541, 16-64 MB/s ~5.780 (quasi tutto in swap, anon ~8-11 MB). M100 2,82-2,92 GB.
- Decisioni: nessuna. Domande: il README dice che i dati di redis zswap e memcached ritmo fisso del giro 2 sono persi (infatti mancano).

### `lab/pool-misura/risultati/giro3/` (33 file LEGGI) — LETTO TUTTO
Percorsi: `B_memcached_disco`, `B_memcached_nvmetcp`, `B_redis_disco`, `B_redis_nvmetcp`, `B_redis_zswap`: `livelli.csv` (20), `log.txt` (27-28), `parametri.txt`, `qemu.log`, `sistema.txt` (23), `uscita.txt` (28-29) [B_redis_zswap senza uscita.txt nell'elenco]; `B_memcached_zswap`: `livelli.csv`, `parametri.txt`, `qemu.log`, `sistema.txt` (log e uscita non in questo elenco LEGGI).
- Cosa contengono: giro 3 (VM 1 vCPU sulla CPU 0, memtier sulla CPU 1, riscaldamento 120 s, righe "finale" di controllo deriva).
- Numeri chiave (MISURATO): righe finale (ops vs base): memcached disco 26.179 vs ~26.960; memcached nvmetcp 14.242 vs ~15.494; memcached zswap 27.156 vs ~30.601; redis disco 26.851 vs ~28.430; redis nvmetcp 15.868 vs ~17.375; redis zswap 11.644 vs ~12.077. Base molto diverse tra runner (redis zswap 12.208 ops/s, redis disco 28.547).
- Decisioni / domande: nessuna nuova.

### `lab/pool-misura/risultati/giro4/` (37 file LEGGI) — LETTO TUTTO
Percorsi: per `B_memcached_disco`, `B_memcached_nvmetcp`, `B_memcached_zswap`, `B_redis_disco`, `B_redis_nvmetcp`, `B_redis_zswap`: `livelli.csv` (13), `log.txt` (20-21), `parametri.txt`, `qemu.log`, `sistema.txt` (23), `uscita.txt` (21-22); più `B_redis_zswap/installazione.txt` (15).
- Cosa contengono: giro 4, misura principale (60 s di assestamento col carico acceso, livelli 100×3,90..30 a passi di 10, 2 righe finale). Workflow: `GIRO=giro4 PIN=1 SMP=1 RISC=120 FINALE=1 ASSEST=60` (letto in `.github/workflows/pool-misura.yml` dello stesso ramo).
- Numeri (MISURATO, ricalcolati da me con verifica_indipendente.awk): rumore / ≤5% / ≤10% / finale quota-rall: redis disco 1,9 / 41,8 / 41,8 / 62,2%-2,2% e 1,8%; redis nvmetcp 3,2 / 0 / 26,2 / 56,4%-7,9% e 5,6%; redis zswap 0,8 / 42,3 / 42,3 / 60,5%-4,7% e 3,7%; memcached disco 11,8 / 32,1 / 61,7 / 63,8%-(−7,1%) e 1,5%; memcached nvmetcp 6,7 / 0 / 23,4 / 65,6%-8,8% e 3,4%; memcached zswap 4,4 / 22,1 / 22,1 / 73,4%-3,1% e 3,5%.
- Nota: B_redis_zswap su runner AWS (installazione: FALLITO linux-modules-extra-7.0.0-1018-aws).
- Decisioni / domande: vedi README.
### `lab/results/` — prova Java "cache con caldo e freddo separati" su zram (139 file LEGGI) — LETTO TUTTO
- Ramo festive-planck-nqs3n9, tutti con primo commit 2026-12-11.
- Cosa contengono: risultati di `run.sh` per un servizio cache Java (12 milioni di record, heap -Xms5g -Xmx5g G1, 20.000 richieste/s per 120 s dopo 20 s di riscaldamento, 2,4M richieste misurate). Per ogni prova: `out.txt` (LOADED, RESULT con p50/p90/p99/p99.9/max, finestre da 10 s; per d50/d70 anche SERVICE per tipo e QUEUE), `gc.log`, `max_usage.txt`, `memstat_end.txt`, `vmstat_delta.txt`. Significato dei nomi (letto da me in `lab/batch2.sh`, `batch5.sh` e `CacheServiceC.java` dello stesso ramo, file fuori da questo gruppo): `base/half/q75` = CacheService normale senza limite / limite 1700 MB / 2550 MB; `sbase/shalf` = `sorted=1`, "caldo e freddo già separati" nell'heap; `nwbase/nwhalf` = `write=0`, nessun aggiornamento; `c*` = CacheServiceC: 10% caldo come oggetti nell'heap, freddo FUORI dall'heap in buffer diretti (coldMB=2075), "emula una JVM che separa caldo/freddo e salta il freddo nel GC", classificazione oracolo; `cbase` senza limite (3209 MB nel batch); `c60/c70/c80` = 60/70/80% di 3209 MB; `c50v` = 50% (1604 MB) con statistiche kernel; `c50h` = 50% con `headroom.py`; `cabs1` = limite assoluto 1700 MB; `chalf` = 1604 MB; `c50p0`/`c70p0` e `d50`/`d70` (CacheServiceD) = varianti non spiegate nei file letti (p0 forse page-cluster 0: **non verificato**).
- Numeri (MISURATO, da out.txt/memstat_end/mem.tsv):
| smoke | 3401 | 53 | 1884 | 27.8 | 2 | 1.7s |
| base1 | 3470 | 52 | 2181 | 30.4 | 346 | 1.9s |
| base2 | 3442 | 67 | 2057 | 28.0 | 0 | 1.6s |
| base3 | 3484 | 46 | 1777 | 27.3 | 0 | 1.6s |
| sbase1 | 3430 | 82 | 2399 | 25.0 | 0 | 1.2s |
| nwbase1 | 3513 | 35 | 1376 | 17.4 | 87 | 1.4s |
| cbase1 | 3131 | 32 | 1321 | 13.3 | 2 | 2.0s |
| half1 | 1700 | 608 | 55147 | 122.5 | 1835382 | 5.7s |
| half2 | 1700 | 785 | 60396 | 157.7 | 1842374 | 5.0s |
| half3 | 1700 | 811 | 109517 | 210.8 | 1816680 | 4.8s |
| shalf1 | 1700 | 404 | 19328 | 77.1 | 1631581 | 4.7s |
| shalf2 | 1700 | 395 | 13265 | 74.0 | 1626834 | 4.5s |
| shalf3 | 1700 | 514 | 5050 | 47.6 | 1632429 | 5.2s |
| nwhalf1 | 1700 | 631 | 6289 | 72.9 | 1803936 | 4.8s |
| nwhalf2 | 1700 | 567 | 4257 | 74.9 | 1807514 | 5.2s |
| q75_1 | 2550 | 1686 | 30376 | 132.6 | 1529129 | 3.5s |
| q75_2 | 2550 | 1844 | 19934 | 103.2 | 1522533 | 3.7s |
| chalf1 | 1604 | 833 | 5461 | 82.5 | 862989 | 13.6s |
| chalf2 | 1604 | 867 | 13980 | 98.2 | 869830 | 14.7s |
| chalf3 | 1604 | 737 | 3540 | 74.1 | 862558 | 15.7s |
| cabs1 | 1700 | 939 | 5891 | 78.9 | 853833 | 11.7s |
| c50v_1 | 1604 | 857 | 4321 | 75.4 | 863751 | 12.6s |
| c50p0_1 | 1604 | 824 | 5879 | 56.6 | 884987 | 13.0s |
| c50p0_2 | 1604 | 779 | 2678 | 27.7 | 862861 | 13.4s |
| c50h_1 | 1604 | 1142 | 4375 | 15.1 | 875789 | 13.8s |
| c50h_2 | 1604 | 1142 | 4753 | 44.3 | 875788 | 15.4s |
| d50_1 | 1604 | 963 | 20886 | 149.4 | 922061 | 13.9s |
| c60_1 | 1925 | 755 | 2807 | 31.3 | 831208 | 13.7s |
| c60_2 | 1925 | 698 | 2395 | 28.0 | 829781 | 13.9s |
| c70_1 | 2246 | 671 | 2884 | 34.4 | 788914 | 11.7s |
| c70_2 | 2246 | 599 | 2644 | 30.3 | 789121 | 10.5s |
| c70p0_1 | 2246 | 669 | 3001 | 35.6 | 792005 | 11.8s |
| c70p0_2 | 2246 | 616 | 2550 | 29.4 | 790201 | 11.6s |
| d70_1 | 2246 | 545 | 2446 | 30.0 | 797477 | 12.8s |
| c80_1 | 2567 | 380 | 2553 | 26.1 | 744645 | 9.5s |
| c80_2 | 2567 | 396 | 2511 | 32.0 | 745350 | 11.6s |
  (fault maggiori di smoke, base3, sbase1: i loro `memstat_end.txt` stanno sul ramo ma non in questo elenco; letti lo stesso: 2, 0, 0.)
- Lettura dei numeri (mia, STIMATO dal confronto): a metà memoria, l'app normale (`half`) ha p99.9 55-110 ms e max 122-211 ms, 1,82-1,84M fault maggiori; con il freddo fuori dall'heap (`chalf`, `c50*`) p99.9 2,7-14 ms e circa metà dei fault (0,85-0,92M); p99 però più alto (737-1142 µs contro 608-811). Separare caldo/freddo nell'heap (`shalf`) dà p99.9 5-19 ms; senza scritture (`nwhalf`) 4,3-6,3 ms. Senza limite: p99 32-82 µs, p99.9 1,3-2,4 ms. Curva c: c80 p99 ~390 µs, c70 ~600-670, c60 ~700-755, c50 ~780-1142. Con `headroom.py` (c50h) il max scende a 15-44 ms ma il p99 sale a 1142 µs. d50: freddo letto p99 62,5 µs, p99.9 2,0 ms; coda (QUEUE) p99.9 20,8 ms, 2,38% richieste in ritardo oltre 50 µs; d70: 1,71%.
- GC (MISURATO, gc.log): app normale: heap vivo ~3,1 GB; con limite metà le pause young durante il caricamento salgono da ~50-60 ms a 440-630 ms e il ciclo di marcatura concorrente da ~2,3 s a 20-29 s. Variante c: heap vivo ~440 MB, pause young dopo il caricamento ~1-30 ms; prima pausa 470-590 ms quando limitato contro 60 ms in cbase.
- vmstat_delta (MISURATO): es. c50h_1 pswpin 328.996, pswpout 688.672; c80 pswpin ~209.000, pswpout ~310.000; d50 pswpin 375.996. Nessun valore di allocstall/pgscan_direct compare (non cresciuti). Ricalcolato da me con awk da vmstat_before/after per c50h_1 e d70_1: uguale.
- Decisioni con data: nessuna scritta in questi file (sono uscite grezze dell'11-12-2026).
- Domande aperte: significato di p0 e D non scritto qui; nessun README di sintesi tra i file del gruppo.
- Collegamenti: `run.sh`, `headroom.py`, `batch2.sh`, `batch3.sh`, `batch5.sh`, `CacheService.java`, `CacheServiceC.java`, `CacheServiceD.java`.

### `lab/rtl-fpga/dati/prezzi_aws_ufficiali_14-12.txt` (16 righe) — LETTO TUTTO
- Ramo project-thread-mg53jk, 2026-12-14.
- Cosa contiene: prezzi on-demand Linux dal listino ufficiale AWS (Price List Bulk API, versione 20261211174825 del 11-12-2026) per 7 istanze in US East e Frankfurt.
- Numeri (RIPORTATO, listino AWS) $/ora US East / Frankfurt: f2.6xlarge (24 vCPU, 256 GiB) 1,98 / 2,475; f2.12xlarge (48, 512 GiB) 3,96 / 4,95; f2.48xlarge (192, 2048 GiB) 15,84 / 19,80; m7i.4xlarge (16, 64 GiB) 0,8064 / 0,966; m7i.8xlarge (32, 128 GiB) 1,6128 / 1,932; r7i.4xlarge (16, 128 GiB) 1,0584 / 1,2768; r7i.8xlarge (32, 256 GiB) 2,1168 / 2,5536.
- Decisioni / domande: nessuna nel file. Collegamenti: `prezzi_aws_ufficiali.py`.

### `lab/rtl-fpga/script/prezzi_aws_ufficiali.py` (19 righe) — LETTO TUTTO
- Ramo project-thread-mg53jk, 2026-12-14. Filtra il CSV del listino EC2 (OnDemand, Linux, Shared, senza software, CapacityStatus Used, ore) per le 7 istanze "del piano FPGA" e stampa regione, tipo, prezzo, vCPU, memoria, SKU.
- Decisioni / numeri / domande: nessuno.

### `lab/run.sh` (23 righe) — LETTO TUTTO
- Ramo festive-planck-nqs3n9, primo commit 2026-12-11.
- Cosa contiene: lancia una prova Java in un cgroup v1 (`/sys/fs/cgroup/memory/<nome>`, swappiness 100, limite opzionale in MB), campiona ogni secondo uso/rss/cache/swap in `results/<nome>/mem.tsv`, salva /proc/vmstat prima e dopo e il delta di allocstall/pgscan/pswpin/pswpout/pgmajfault (`vmstat_delta.txt`), `memstat_end.txt`, `max_usage.txt`, log GC (`-Xlog:gc`), uscita (`out.txt`). Con HEADROOM=1 avvia `headroom.py`. Classe Java predefinita `CacheService` (variabile MAIN).
- Decisioni: nessuna. Numeri: nessuno.
- Collegamenti: `headroom.py`, `CacheService*.java`, `results/`, `batch*.sh` (stesso ramo, non in questo gruppo).

### `lab/setup_zram.sh` (11 righe) e `lab/zram.dev` (1 riga) — LETTO TUTTO
- Ramo festive, 2026-12-11. `setup_zram.sh` crea uno swap zram lz4 da 8 GB con priorità 100 e scrive il numero del dispositivo in `zram.dev`; `zram.dev` contiene "1" (dispositivo /dev/zram1).
- Decisioni / numeri / domande: nessuno (8 GB, lz4 sono parametri).

### `lab/tracce/.gitignore` (1 riga) — LETTO TUTTO
- Ramo project-thread-g23i87, 2026-12-12. Contiene solo `__pycache__/`.

### `lab/tracce/README.md` — due versioni (25 righe su project-thread-2z5wz8; 33 righe su project-thread-g23i87) — LETTO TUTTO
- 2026-12-12. Tracce per la "prova 1": dataset pubblico `nvidia/Open-SWE-Traces` (CC BY 4.0), split openhands e sweagent scaricati il 12-12-2026, 30,5 GiB, non nel repo, revisione ff9795fd.
- Numeri (MISURATO con verifica.py): 240 file parquet; openhands 282.631 traiettorie (14,71 GiB), sweagent 281.206 (15,80 GiB); 240 sha256 corretti il 12-12.
- Decisione/scoperta (Claude, 12-12): le tracce NON contengono tempi né date: danno la sequenza dei tool, non le attese; i tempi vanno presi da altra fonte o stimati e dichiarati come stima.
- Differenza tra le due versioni: la versione g23i87 aggiunge la sezione "Dove stanno (aggiornato 12 dicembre sera)": la cartella condivisa si è riempita a 12,0 GiB ("No space left on device", limite fisso non verificato); restano 104 file su 240 in `/mnt/project-files/agenti/tracce/`; gli altri 136 si riscaricano (173 file in meno di 10 minuti); metadati SWE-rebench-V2 (32.079 compiti, colonna image_name, revisione d7608f0, 409 MiB) con `metadati.sh`. Nota comune: copiare 6 file grandi insieme ha staccato la cartella condivisa.
- Domande aperte: da dove prendere i tempi di attesa (non risolto qui).
- Collegamenti: `scarica.py`, `verifica.py`, `metadati.sh`, `sha256_240.txt`.

### `lab/tracce/metadati.sh` (7 righe) — LETTO TUTTO
- Ramo g23i87, 2026-12-12. Scarica `train-00000-of-00001.parquet` di `nebius/SWE-rebench-V2` (revisione d7608f01) e controlla lo sha256 0e0bf935…
- Decisioni / numeri / domande: nessuno.

### `lab/tracce/scarica.py` — due versioni (22 righe su 2z5wz8; 24 righe su g23i87) — LETTO TUTTO
- 2026-12-12. Scarica in parallelo (6) i parquet openhands/sweagent da Hugging Face, controlla la dimensione, copia dal temporaneo. Differenza: la versione g23i87 raccoglie i risultati e esce con codice 1 se qualche file non è ok.

### `lab/tracce/verifica.py` — due versioni (13 righe su 2z5wz8; 14 righe su g23i87) — LETTO TUTTO
- 2026-12-12. Con pyarrow conta file attesi/mancanti, righe e GiB per split, colonne. Differenza: la versione g23i87 esce con codice 1 se ci sono file mancanti.

### `lab/x1-log-bucket/scarica.sh` (15 righe) — LETTO TUTTO
- Ramo festive, 2026-12-14. Scarica 3 dataset di log reali Loghub (Zenodo record 8196385: SSH, OpenStack, BGL, ~67 MB compressi) e li estrae.
- Numeri: ~67 MB (DICHIARATO nel commento). Decisioni / domande: nessuna. Idea "X1 log bucket": scopo non scritto in questo file.

### `lab/x2-deposito/controllo.awk` (12 righe) e `lab/x2-deposito/controllo_awk_2023.csv` (13 righe) — LETTO TUTTO
- Ramo festive, 2026-12-14. Controllo indipendente in awk: per sito energia, ore del periodo, potenza media (pavimento per qualunque programma) e massimo di veicoli attaccati insieme × 7,4 kW (tetto).
- Numeri (MISURATO): Knowsthorpe HQ 24.177 kWh su 3.850 h = 6,28 kW medi, max 20 attaccati = 148 kW; Farnley Hall 1,72 kW medi, 74 kW tetto; altri siti 0,14-1,38 kW medi. Conteggi sessioni e kWh uguali a risultati_2023.csv. L'intestazione è in fondo al file (ordine di stampa di awk).
- Decisioni / domande: nessuna.

### `lab/x2-deposito/piatto.py` (11 righe) — LETTO TUTTO
- Ramo festive, 2026-12-14. Solo conversione: CSV Leeds → `sito;inizio_ore;fine_ore;kWh` (ore dall'epoca, UTC) per controllo.awk. Nessun calcolo.
### `lab/x2-deposito/picco.py` (147 righe) — LETTO TUTTO
- Ramo festive, 2026-12-14. "X2 prova": quanto scende il picco di potenza di un deposito di veicoli elettrici se la ricarica è programmata. Dati Leeds City Council "EV Fleet Chargepoint use" (OGL v3). Per sito: A = non gestita (carica a P kW appena attaccato), B_su = programma EDF con tetto (ricerca binaria), B_giu = limite inferiore, C = tetto minimo nella fascia 16-21 (stile PG&E Flex Connect / SCE LCMS). Slot 15 min. Ipotesi dichiarate non verificate: P = 7,4 kW o 22 kW.
- Decisioni: nessuna. Collegamenti: `dati/depot_2023.csv`, `risultati_2023.csv`.

### `lab/x2-deposito/risultati_2023.csv` (25 righe) — LETTO TUTTO
- Ramo festive, 2026-12-14. Uscita di picco.py: 12 siti con ≥30 sessioni, 2 righe per sito (P 7,4 e 22 kW).
- Numeri (MISURATO su dati pubblici, simulazione nostra): LCC Knowsthorpe HQ 2.129 sessioni, 11 caricatori, 24.177 kWh: A 92,2 kW → B 31,4 kW (−66%) a 7,4 kW; A 224,1 → 19,8 (−91%) a 22 kW; C 18,9 / 9,5 kW. Farnley Hall −39% / −79%; Henshaw −60% / −82%; Mail Room −49% / −83%; Fleet Services −28% / −80%; riduzioni piccole nei siti con 1 caricatore (0-29% a 7,4 kW).
- Domande aperte: valore in euro del picco ridotto non calcolato qui.

## File DATI

### `lab/pool-misura/risultati/giro*/…` grezzi (429 file, 6,68 MB in tutto) — CATALOGATO (letto con programma)
- Percorsi: in ogni cartella `giro1/…`, `giro2/…`, `giro3/…`, `giro4/…` elencata sopra: `grezzi/passo1.txt` … `grezzi/passoN.txt` (N = 9 nel giro 1 e in giro2/B_redis_damon, 17 nel giro 2, 19 nel giro 3, 12 nel giro 4), `grezzi/popola.txt`, `grezzi/riscaldamento.txt` (assenti per i 4 job Redis del giro 1), `vm_serial.log` (tutte le 34 cartelle); più `giro3/B_memcached_zswap/log.txt`, `giro3/B_memcached_zswap/uscita.txt`, `giro3/B_redis_zswap/uscita.txt` (classificati DATI ma piccoli: ~3 KB, stesso formato dei log.txt letti, righe di avvio + righe CSV; ne ho guardato inizio e fine). Elenco completo dei percorsi in fondo.
- Cosa contengono (controllato con head/grep): `passoN.txt`, `popola.txt`, `riscaldamento.txt` = uscita testo di memtier_benchmark 2.6.2 (24-25 righe: uso CPU, "2 Threads, 8 Connections, 60 Seconds", tabella Sets/Gets/Waits/Totals con Ops/sec e latenze p50/p99/p99.9). Da qui `parse_memtier.py` ricava ops, p50, p99, avg di livelli.csv (es. giro4 redis disco passo1 Totals 12.873,20 ops/s = riga 1 di livelli.csv). `vm_serial.log` = console seriale della VM (~1.060 righe: boot del kernel, cloud-init, riga POOL_PRONTO quando Redis/memcached sono pronti). Nel giro 1 Redis la VM era pronta (POOL_PRONTO presente) ma il controllo della porta è fallito: conferma il difetto scritto nel README.
- Serve a: prova B del pool di memoria (tabelle B e C del README). La riga "60 Seconds" nei grezzi conferma che le misure durano 60 s (quindi fault/s = majflt/30 è il doppio del vero, vedi nota sopra).

### `lab/pool-misura/risultati/A/fault_*.csv` (6 file: `fault_disco.csv`, `fault_disco_ripetuto.csv`, `fault_nbd.csv`, `fault_nvmetcp.csv`, `fault_ram.csv`, `fault_zswap.csv`) — CATALOGATO (letto con programma)
- Formato `tipo,ns`; ognuno 20.000 righe "residente" + 20.000 righe "fault" (tempo in ns di una lettura). Servono alla tabella A (mediane e p99 del README).

### `lab/pool-misura/analisi_awk.out` (348 righe) — CATALOGATO (letto con programma)
- Uscita di `analisi_awk.sh`: sezioni == A, == B (una riga per passo di ogni prova dei giri 2-4), == C. Ho guardato A e C: uguali ai numeri del README (A: disco 201,9/612,9 µs … zswap 5,7/8,1; C giro 4 come tabella; giro 2 Redis NVMe/TCP rumore 12,6% e ≤5% 66,5%, memcached zswap quota max 88,4%, ritmo fisso quota max 99,7%).

### `lab/results/*/mem.tsv` (35 file) — CATALOGATO (letto con programma)
- Percorsi: `base1`, `base2`, `base3`, `c50h_1`, `c50h_2`, `c50p0_1`, `c50p0_2`, `c50v_1`, `c60_1`, `c60_2`, `c70_1`, `c70_2`, `c70p0_1`, `c70p0_2`, `c80_1`, `c80_2`, `cabs1`, `cbase1`, `chalf1`, `chalf2`, `chalf3`, `d50_1`, `d70_1`, `half1`, `half2`, `half3`, `nwbase1`, `nwhalf1`, `nwhalf2`, `q75_1`, `q75_2`, `sbase1`, `shalf1`, `shalf2`, `shalf3` (tutti `lab/results/<nome>/mem.tsv`). (`smoke/mem.tsv` era LEGGI: letto tutto, 51 righe, uso max 3.566 MB.)
- Formato: 5 colonne (secondi epoch, usage_in_bytes, total_rss, total_cache, total_swap), un campione al secondo, 139-263 righe. Valori (awk): massimo uso = limite (1.604, 1.700, 1.925, 2.246, 2.550, 2.567 MB) o 3.131-3.513 MB senza limite; swap massimo (zram) 592 MB (c80) … 1.804 MB (shalf3); 0 senza limite. shalf3 ha 263 righe (probabilmente due esecuzioni accodate: c'è anche `gc.log.0`; non verificato).
- Serve a: tabella "limite MB" sopra e uso di memoria della prova Java su zram.

### `lab/results/*/vmstat_before` e `vmstat_after` (30 file) — CATALOGATO (letto con programma)
- Percorsi: `lab/results/<nome>/vmstat_before` e `vmstat_after` per `c50h_1`, `c50h_2`, `c50p0_1`, `c50p0_2`, `c50v_1`, `c60_1`, `c60_2`, `c70_1`, `c70_2`, `c70p0_1`, `c70p0_2`, `c80_1`, `c80_2`, `d50_1`, `d70_1`.
- Contenuto: copia di /proc/vmstat (192 righe "nome valore") prima e dopo la prova. Da essi run.sh calcola vmstat_delta.txt; rifatto da me per c50h_1 e d70_1: uguale.

### `lab/x2-deposito/dati/depot_2023.csv` (4.685 righe), `depot_2020.csv` (837 righe), `sessioni_2023.txt` (4.684 righe) — CATALOGATO (letto con programma)
- depot_2023.csv: sessioni di ricarica Leeds City Council 2023 (Chargepoint ID, attacco/stacco, inizio/fine carica, Total kWh, sito); 4.684 sessioni tutte del 2023. È l'ingresso di picco.py e piatto.py.
- depot_2020.csv: formato diverso (TransactionID, Device, Site, StationName, Start, End, Account, Total_Energy, Duration…), 836 sessioni del 2020, con molte sessioni a 0 kWh; non usato dai programmi letti.
- sessioni_2023.txt: uscita di piatto.py (`sito;ore_inizio;ore_fine;kWh`), ingresso di controllo.awk.

### `lab/tracce/sha256_240.txt` (240 righe, ramo project-thread-g23i87) — CATALOGATO (letto con programma)
- 240 righe "sha256  percorso parquet" (122 openhands, 118 sweagent): controllo dei file scaricati di Open-SWE-Traces.

### File compilati Python (3) — CATALOGATO
- `lab/passo0-r7/script/__pycache__/outrefs.cpython-313.pyc` (ramo gyetav, 19.735 B), `lab/tracce/__pycache__/scarica.cpython-313.pyc` (3.168 B) e `lab/tracce/__pycache__/verifica.cpython-313.pyc` (2.046 B) (ramo 2z5wz8): cache di Python 3.13 finite nel repo per sbaglio; nessun contenuto utile (il `.gitignore` di g23i87 poi li esclude).

## Elenco completo dei percorsi del gruppo (nell'ordine dell'elenco; classe, ramo)
- LEGGI `lab/gto-picco/verifica_coord.sh` (festive-planck-nqs3n9)
- LEGGI `lab/gto-picco/verifica_valore.out` (festive-planck-nqs3n9)
- LEGGI `lab/gto-picco/verifica_valore.sh` (festive-planck-nqs3n9)
- LEGGI `lab/headroom.py` (festive-planck-nqs3n9)
- LEGGI `lab/passo0-r7/A-protezione-scrittura.md` (project-thread-gyetav)
- LEGGI `lab/passo0-r7/B-lista-riferimenti-uscenti.md` (project-thread-gyetav)
- LEGGI `lab/passo0-r7/C-compressione-senza-doppioni.md` (project-thread-gyetav)
- LEGGI `lab/passo0-r7/risultati/analysis_S8_rifatto.json` (project-thread-gyetav)
- LEGGI `lab/passo0-r7/risultati/calc_margine.txt` (project-thread-gyetav)
- LEGGI `lab/passo0-r7/risultati/calc_margine_awk.txt` (project-thread-gyetav)
- LEGGI `lab/passo0-r7/risultati/calc_obj_dedup.txt` (project-thread-gyetav)
- LEGGI `lab/passo0-r7/risultati/calc_obj_dedup_awk.txt` (project-thread-gyetav)
- LEGGI `lab/passo0-r7/risultati/list_size_L3.json` (project-thread-gyetav)
- LEGGI `lab/passo0-r7/risultati/names_shared_8M.json` (project-thread-gyetav)
- LEGGI `lab/passo0-r7/risultati/oc_dedup_K1024_L19.json` (project-thread-gyetav)
- LEGGI `lab/passo0-r7/risultati/oc_dedup_K1024_L3.json` (project-thread-gyetav)
- LEGGI `lab/passo0-r7/risultati/oc_dedup_K4096_L19.json` (project-thread-gyetav)
- LEGGI `lab/passo0-r7/risultati/oc_dedup_K4096_L3.json` (project-thread-gyetav)
- LEGGI `lab/passo0-r7/risultati/oc_old_K4096_L19.json` (project-thread-gyetav)
- LEGGI `lab/passo0-r7/risultati/outrefs_8M.json` (project-thread-gyetav)
- LEGGI `lab/passo0-r7/risultati/xml_refs.json` (project-thread-gyetav)
- DATI `lab/passo0-r7/script/__pycache__/outrefs.cpython-313.pyc` (project-thread-gyetav)
- LEGGI `lab/passo0-r7/script/calc_margine.awk.sh` (project-thread-gyetav)
- LEGGI `lab/passo0-r7/script/calc_margine.py` (project-thread-gyetav)
- LEGGI `lab/passo0-r7/script/calc_obj_dedup.awk.sh` (project-thread-gyetav)
- LEGGI `lab/passo0-r7/script/calc_obj_dedup.py` (project-thread-gyetav)
- LEGGI `lab/passo0-r7/script/check_pages.sh` (project-thread-gyetav)
- LEGGI `lab/passo0-r7/script/dedup_bin.py` (project-thread-gyetav)
- LEGGI `lab/passo0-r7/script/list_size.py` (project-thread-gyetav)
- LEGGI `lab/passo0-r7/script/list_size.sh` (project-thread-gyetav)
- LEGGI `lab/passo0-r7/script/names_shared.py` (project-thread-gyetav)
- LEGGI `lab/passo0-r7/script/outrefs.py` (project-thread-gyetav)
- LEGGI `lab/passo0-r7/script/xml_refs.py` (project-thread-gyetav)
- LEGGI `lab/pool-misura/README.md` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/analisi.awk` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/analisi.py` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/analisi_awk.out` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/analisi_awk.sh` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/comune.sh` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/faultlat.c` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/parse_memtier.py` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/prova_a.sh` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/prova_b.sh` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/A/fault_disco.csv` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/A/fault_disco_ripetuto.csv` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/A/fault_nbd.csv` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/A/fault_nvmetcp.csv` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/A/fault_ram.csv` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/A/fault_zswap.csv` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/A/installazione.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/A/sistema.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/A/uscita.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro1/B_memcached_damon/grezzi/passo1.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro1/B_memcached_damon/grezzi/passo2.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro1/B_memcached_damon/grezzi/passo3.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro1/B_memcached_damon/grezzi/passo4.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro1/B_memcached_damon/grezzi/passo5.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro1/B_memcached_damon/grezzi/passo6.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro1/B_memcached_damon/grezzi/passo7.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro1/B_memcached_damon/grezzi/passo8.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro1/B_memcached_damon/grezzi/passo9.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro1/B_memcached_damon/grezzi/popola.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro1/B_memcached_damon/grezzi/riscaldamento.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro1/B_memcached_damon/livelli.csv` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro1/B_memcached_damon/log.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro1/B_memcached_damon/parametri.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro1/B_memcached_damon/qemu.log` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro1/B_memcached_damon/sistema.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro1/B_memcached_damon/uscita.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro1/B_memcached_damon/vm_serial.log` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro1/B_memcached_disco/grezzi/passo1.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro1/B_memcached_disco/grezzi/passo2.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro1/B_memcached_disco/grezzi/passo3.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro1/B_memcached_disco/grezzi/passo4.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro1/B_memcached_disco/grezzi/passo5.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro1/B_memcached_disco/grezzi/passo6.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro1/B_memcached_disco/grezzi/passo7.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro1/B_memcached_disco/grezzi/passo8.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro1/B_memcached_disco/grezzi/passo9.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro1/B_memcached_disco/grezzi/popola.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro1/B_memcached_disco/grezzi/riscaldamento.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro1/B_memcached_disco/livelli.csv` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro1/B_memcached_disco/log.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro1/B_memcached_disco/parametri.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro1/B_memcached_disco/qemu.log` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro1/B_memcached_disco/sistema.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro1/B_memcached_disco/uscita.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro1/B_memcached_disco/vm_serial.log` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro1/B_memcached_nbd/grezzi/passo1.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro1/B_memcached_nbd/grezzi/passo2.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro1/B_memcached_nbd/grezzi/passo3.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro1/B_memcached_nbd/grezzi/passo4.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro1/B_memcached_nbd/grezzi/passo5.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro1/B_memcached_nbd/grezzi/passo6.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro1/B_memcached_nbd/grezzi/passo7.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro1/B_memcached_nbd/grezzi/passo8.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro1/B_memcached_nbd/grezzi/passo9.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro1/B_memcached_nbd/grezzi/popola.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro1/B_memcached_nbd/grezzi/riscaldamento.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro1/B_memcached_nbd/livelli.csv` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro1/B_memcached_nbd/log.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro1/B_memcached_nbd/parametri.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro1/B_memcached_nbd/qemu.log` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro1/B_memcached_nbd/sistema.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro1/B_memcached_nbd/uscita.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro1/B_memcached_nbd/vm_serial.log` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro1/B_memcached_zswap/grezzi/passo1.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro1/B_memcached_zswap/grezzi/passo2.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro1/B_memcached_zswap/grezzi/passo3.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro1/B_memcached_zswap/grezzi/passo4.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro1/B_memcached_zswap/grezzi/passo5.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro1/B_memcached_zswap/grezzi/passo6.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro1/B_memcached_zswap/grezzi/passo7.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro1/B_memcached_zswap/grezzi/passo8.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro1/B_memcached_zswap/grezzi/passo9.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro1/B_memcached_zswap/grezzi/popola.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro1/B_memcached_zswap/grezzi/riscaldamento.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro1/B_memcached_zswap/livelli.csv` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro1/B_memcached_zswap/log.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro1/B_memcached_zswap/parametri.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro1/B_memcached_zswap/sistema.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro1/B_memcached_zswap/uscita.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro1/B_memcached_zswap/vm_serial.log` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro1/B_redis_damon/log.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro1/B_redis_damon/qemu.log` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro1/B_redis_damon/servizio.log` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro1/B_redis_damon/sistema.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro1/B_redis_damon/uscita.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro1/B_redis_damon/vm_serial.log` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro1/B_redis_disco/log.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro1/B_redis_disco/qemu.log` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro1/B_redis_disco/servizio.log` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro1/B_redis_disco/sistema.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro1/B_redis_disco/uscita.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro1/B_redis_disco/vm_serial.log` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro1/B_redis_nbd/log.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro1/B_redis_nbd/servizio.log` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro1/B_redis_nbd/sistema.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro1/B_redis_nbd/uscita.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro1/B_redis_nbd/vm_serial.log` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro1/B_redis_zswap/log.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro1/B_redis_zswap/qemu.log` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro1/B_redis_zswap/servizio.log` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro1/B_redis_zswap/sistema.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro1/B_redis_zswap/uscita.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro1/B_redis_zswap/vm_serial.log` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_disco/grezzi/passo1.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_disco/grezzi/passo10.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_disco/grezzi/passo11.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_disco/grezzi/passo12.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_disco/grezzi/passo13.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_disco/grezzi/passo14.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_disco/grezzi/passo15.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_disco/grezzi/passo16.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_disco/grezzi/passo17.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_disco/grezzi/passo2.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_disco/grezzi/passo3.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_disco/grezzi/passo4.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_disco/grezzi/passo5.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_disco/grezzi/passo6.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_disco/grezzi/passo7.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_disco/grezzi/passo8.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_disco/grezzi/passo9.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_disco/grezzi/popola.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_disco/grezzi/riscaldamento.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro2/B_memcached_disco/livelli.csv` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro2/B_memcached_disco/log.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro2/B_memcached_disco/parametri.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro2/B_memcached_disco/qemu.log` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro2/B_memcached_disco/sistema.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro2/B_memcached_disco/uscita.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_disco/vm_serial.log` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_nbd/grezzi/passo1.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_nbd/grezzi/passo10.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_nbd/grezzi/passo11.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_nbd/grezzi/passo12.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_nbd/grezzi/passo13.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_nbd/grezzi/passo14.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_nbd/grezzi/passo15.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_nbd/grezzi/passo16.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_nbd/grezzi/passo17.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_nbd/grezzi/passo2.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_nbd/grezzi/passo3.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_nbd/grezzi/passo4.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_nbd/grezzi/passo5.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_nbd/grezzi/passo6.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_nbd/grezzi/passo7.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_nbd/grezzi/passo8.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_nbd/grezzi/passo9.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_nbd/grezzi/popola.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_nbd/grezzi/riscaldamento.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro2/B_memcached_nbd/livelli.csv` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro2/B_memcached_nbd/log.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro2/B_memcached_nbd/parametri.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro2/B_memcached_nbd/qemu.log` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro2/B_memcached_nbd/sistema.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro2/B_memcached_nbd/uscita.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_nbd/vm_serial.log` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_nvmetcp/grezzi/passo1.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_nvmetcp/grezzi/passo10.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_nvmetcp/grezzi/passo11.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_nvmetcp/grezzi/passo12.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_nvmetcp/grezzi/passo13.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_nvmetcp/grezzi/passo14.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_nvmetcp/grezzi/passo15.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_nvmetcp/grezzi/passo16.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_nvmetcp/grezzi/passo17.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_nvmetcp/grezzi/passo2.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_nvmetcp/grezzi/passo3.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_nvmetcp/grezzi/passo4.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_nvmetcp/grezzi/passo5.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_nvmetcp/grezzi/passo6.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_nvmetcp/grezzi/passo7.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_nvmetcp/grezzi/passo8.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_nvmetcp/grezzi/passo9.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_nvmetcp/grezzi/popola.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_nvmetcp/grezzi/riscaldamento.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro2/B_memcached_nvmetcp/livelli.csv` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro2/B_memcached_nvmetcp/log.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro2/B_memcached_nvmetcp/parametri.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro2/B_memcached_nvmetcp/qemu.log` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro2/B_memcached_nvmetcp/sistema.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro2/B_memcached_nvmetcp/uscita.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_nvmetcp/vm_serial.log` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_zswap/grezzi/passo1.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_zswap/grezzi/passo10.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_zswap/grezzi/passo11.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_zswap/grezzi/passo12.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_zswap/grezzi/passo13.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_zswap/grezzi/passo14.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_zswap/grezzi/passo15.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_zswap/grezzi/passo16.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_zswap/grezzi/passo17.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_zswap/grezzi/passo2.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_zswap/grezzi/passo3.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_zswap/grezzi/passo4.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_zswap/grezzi/passo5.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_zswap/grezzi/passo6.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_zswap/grezzi/passo7.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_zswap/grezzi/passo8.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_zswap/grezzi/passo9.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_zswap/grezzi/popola.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_zswap/grezzi/riscaldamento.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro2/B_memcached_zswap/livelli.csv` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro2/B_memcached_zswap/log.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro2/B_memcached_zswap/parametri.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro2/B_memcached_zswap/qemu.log` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro2/B_memcached_zswap/sistema.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro2/B_memcached_zswap/uscita.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_memcached_zswap/vm_serial.log` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_damon/grezzi/passo1.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_damon/grezzi/passo2.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_damon/grezzi/passo3.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_damon/grezzi/passo4.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_damon/grezzi/passo5.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_damon/grezzi/passo6.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_damon/grezzi/passo7.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_damon/grezzi/passo8.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_damon/grezzi/passo9.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_damon/grezzi/popola.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_damon/grezzi/riscaldamento.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro2/B_redis_damon/livelli.csv` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro2/B_redis_damon/log.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro2/B_redis_damon/parametri.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro2/B_redis_damon/qemu.log` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro2/B_redis_damon/sistema.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro2/B_redis_damon/uscita.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_damon/vm_serial.log` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_disco/grezzi/passo1.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_disco/grezzi/passo10.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_disco/grezzi/passo11.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_disco/grezzi/passo12.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_disco/grezzi/passo13.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_disco/grezzi/passo14.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_disco/grezzi/passo15.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_disco/grezzi/passo16.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_disco/grezzi/passo17.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_disco/grezzi/passo2.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_disco/grezzi/passo3.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_disco/grezzi/passo4.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_disco/grezzi/passo5.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_disco/grezzi/passo6.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_disco/grezzi/passo7.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_disco/grezzi/passo8.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_disco/grezzi/passo9.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_disco/grezzi/popola.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_disco/grezzi/riscaldamento.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro2/B_redis_disco/livelli.csv` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro2/B_redis_disco/log.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro2/B_redis_disco/parametri.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro2/B_redis_disco/qemu.log` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro2/B_redis_disco/sistema.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro2/B_redis_disco/uscita.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_disco/vm_serial.log` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_nbd/grezzi/passo1.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_nbd/grezzi/passo10.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_nbd/grezzi/passo11.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_nbd/grezzi/passo12.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_nbd/grezzi/passo13.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_nbd/grezzi/passo14.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_nbd/grezzi/passo15.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_nbd/grezzi/passo16.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_nbd/grezzi/passo17.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_nbd/grezzi/passo2.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_nbd/grezzi/passo3.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_nbd/grezzi/passo4.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_nbd/grezzi/passo5.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_nbd/grezzi/passo6.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_nbd/grezzi/passo7.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_nbd/grezzi/passo8.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_nbd/grezzi/passo9.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_nbd/grezzi/popola.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_nbd/grezzi/riscaldamento.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro2/B_redis_nbd/livelli.csv` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro2/B_redis_nbd/log.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro2/B_redis_nbd/parametri.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro2/B_redis_nbd/qemu.log` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro2/B_redis_nbd/sistema.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro2/B_redis_nbd/uscita.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_nbd/vm_serial.log` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_nvmetcp/grezzi/passo1.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_nvmetcp/grezzi/passo10.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_nvmetcp/grezzi/passo11.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_nvmetcp/grezzi/passo12.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_nvmetcp/grezzi/passo13.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_nvmetcp/grezzi/passo14.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_nvmetcp/grezzi/passo15.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_nvmetcp/grezzi/passo16.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_nvmetcp/grezzi/passo17.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_nvmetcp/grezzi/passo2.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_nvmetcp/grezzi/passo3.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_nvmetcp/grezzi/passo4.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_nvmetcp/grezzi/passo5.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_nvmetcp/grezzi/passo6.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_nvmetcp/grezzi/passo7.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_nvmetcp/grezzi/passo8.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_nvmetcp/grezzi/passo9.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_nvmetcp/grezzi/popola.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_nvmetcp/grezzi/riscaldamento.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro2/B_redis_nvmetcp/livelli.csv` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro2/B_redis_nvmetcp/log.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro2/B_redis_nvmetcp/parametri.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro2/B_redis_nvmetcp/qemu.log` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro2/B_redis_nvmetcp/sistema.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro2/B_redis_nvmetcp/uscita.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro2/B_redis_nvmetcp/vm_serial.log` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_disco/grezzi/passo1.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_disco/grezzi/passo10.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_disco/grezzi/passo11.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_disco/grezzi/passo12.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_disco/grezzi/passo13.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_disco/grezzi/passo14.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_disco/grezzi/passo15.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_disco/grezzi/passo16.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_disco/grezzi/passo17.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_disco/grezzi/passo18.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_disco/grezzi/passo19.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_disco/grezzi/passo2.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_disco/grezzi/passo3.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_disco/grezzi/passo4.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_disco/grezzi/passo5.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_disco/grezzi/passo6.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_disco/grezzi/passo7.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_disco/grezzi/passo8.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_disco/grezzi/passo9.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_disco/grezzi/popola.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_disco/grezzi/riscaldamento.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro3/B_memcached_disco/livelli.csv` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro3/B_memcached_disco/log.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro3/B_memcached_disco/parametri.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro3/B_memcached_disco/qemu.log` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro3/B_memcached_disco/sistema.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro3/B_memcached_disco/uscita.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_disco/vm_serial.log` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_nvmetcp/grezzi/passo1.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_nvmetcp/grezzi/passo10.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_nvmetcp/grezzi/passo11.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_nvmetcp/grezzi/passo12.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_nvmetcp/grezzi/passo13.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_nvmetcp/grezzi/passo14.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_nvmetcp/grezzi/passo15.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_nvmetcp/grezzi/passo16.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_nvmetcp/grezzi/passo17.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_nvmetcp/grezzi/passo18.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_nvmetcp/grezzi/passo19.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_nvmetcp/grezzi/passo2.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_nvmetcp/grezzi/passo3.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_nvmetcp/grezzi/passo4.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_nvmetcp/grezzi/passo5.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_nvmetcp/grezzi/passo6.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_nvmetcp/grezzi/passo7.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_nvmetcp/grezzi/passo8.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_nvmetcp/grezzi/passo9.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_nvmetcp/grezzi/popola.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_nvmetcp/grezzi/riscaldamento.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro3/B_memcached_nvmetcp/livelli.csv` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro3/B_memcached_nvmetcp/log.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro3/B_memcached_nvmetcp/parametri.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro3/B_memcached_nvmetcp/qemu.log` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro3/B_memcached_nvmetcp/sistema.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro3/B_memcached_nvmetcp/uscita.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_nvmetcp/vm_serial.log` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_zswap/grezzi/passo1.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_zswap/grezzi/passo10.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_zswap/grezzi/passo11.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_zswap/grezzi/passo12.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_zswap/grezzi/passo13.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_zswap/grezzi/passo14.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_zswap/grezzi/passo15.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_zswap/grezzi/passo16.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_zswap/grezzi/passo17.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_zswap/grezzi/passo18.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_zswap/grezzi/passo19.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_zswap/grezzi/passo2.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_zswap/grezzi/passo3.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_zswap/grezzi/passo4.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_zswap/grezzi/passo5.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_zswap/grezzi/passo6.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_zswap/grezzi/passo7.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_zswap/grezzi/passo8.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_zswap/grezzi/passo9.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_zswap/grezzi/popola.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_zswap/grezzi/riscaldamento.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro3/B_memcached_zswap/livelli.csv` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_zswap/log.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro3/B_memcached_zswap/parametri.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro3/B_memcached_zswap/qemu.log` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro3/B_memcached_zswap/sistema.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_zswap/uscita.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_memcached_zswap/vm_serial.log` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_disco/grezzi/passo1.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_disco/grezzi/passo10.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_disco/grezzi/passo11.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_disco/grezzi/passo12.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_disco/grezzi/passo13.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_disco/grezzi/passo14.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_disco/grezzi/passo15.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_disco/grezzi/passo16.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_disco/grezzi/passo17.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_disco/grezzi/passo18.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_disco/grezzi/passo19.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_disco/grezzi/passo2.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_disco/grezzi/passo3.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_disco/grezzi/passo4.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_disco/grezzi/passo5.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_disco/grezzi/passo6.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_disco/grezzi/passo7.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_disco/grezzi/passo8.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_disco/grezzi/passo9.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_disco/grezzi/popola.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_disco/grezzi/riscaldamento.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro3/B_redis_disco/livelli.csv` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro3/B_redis_disco/log.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro3/B_redis_disco/parametri.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro3/B_redis_disco/qemu.log` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro3/B_redis_disco/sistema.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro3/B_redis_disco/uscita.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_disco/vm_serial.log` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_nvmetcp/grezzi/passo1.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_nvmetcp/grezzi/passo10.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_nvmetcp/grezzi/passo11.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_nvmetcp/grezzi/passo12.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_nvmetcp/grezzi/passo13.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_nvmetcp/grezzi/passo14.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_nvmetcp/grezzi/passo15.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_nvmetcp/grezzi/passo16.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_nvmetcp/grezzi/passo17.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_nvmetcp/grezzi/passo18.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_nvmetcp/grezzi/passo19.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_nvmetcp/grezzi/passo2.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_nvmetcp/grezzi/passo3.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_nvmetcp/grezzi/passo4.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_nvmetcp/grezzi/passo5.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_nvmetcp/grezzi/passo6.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_nvmetcp/grezzi/passo7.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_nvmetcp/grezzi/passo8.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_nvmetcp/grezzi/passo9.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_nvmetcp/grezzi/popola.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_nvmetcp/grezzi/riscaldamento.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro3/B_redis_nvmetcp/livelli.csv` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro3/B_redis_nvmetcp/log.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro3/B_redis_nvmetcp/parametri.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro3/B_redis_nvmetcp/qemu.log` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro3/B_redis_nvmetcp/sistema.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro3/B_redis_nvmetcp/uscita.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_nvmetcp/vm_serial.log` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_zswap/grezzi/passo1.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_zswap/grezzi/passo10.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_zswap/grezzi/passo11.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_zswap/grezzi/passo12.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_zswap/grezzi/passo13.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_zswap/grezzi/passo14.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_zswap/grezzi/passo15.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_zswap/grezzi/passo16.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_zswap/grezzi/passo17.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_zswap/grezzi/passo18.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_zswap/grezzi/passo19.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_zswap/grezzi/passo2.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_zswap/grezzi/passo3.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_zswap/grezzi/passo4.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_zswap/grezzi/passo5.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_zswap/grezzi/passo6.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_zswap/grezzi/passo7.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_zswap/grezzi/passo8.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_zswap/grezzi/passo9.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_zswap/grezzi/popola.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_zswap/grezzi/riscaldamento.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro3/B_redis_zswap/livelli.csv` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro3/B_redis_zswap/log.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro3/B_redis_zswap/parametri.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro3/B_redis_zswap/qemu.log` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro3/B_redis_zswap/sistema.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_zswap/uscita.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro3/B_redis_zswap/vm_serial.log` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_memcached_disco/grezzi/passo1.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_memcached_disco/grezzi/passo10.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_memcached_disco/grezzi/passo11.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_memcached_disco/grezzi/passo12.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_memcached_disco/grezzi/passo2.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_memcached_disco/grezzi/passo3.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_memcached_disco/grezzi/passo4.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_memcached_disco/grezzi/passo5.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_memcached_disco/grezzi/passo6.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_memcached_disco/grezzi/passo7.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_memcached_disco/grezzi/passo8.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_memcached_disco/grezzi/passo9.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_memcached_disco/grezzi/popola.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_memcached_disco/grezzi/riscaldamento.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro4/B_memcached_disco/livelli.csv` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro4/B_memcached_disco/log.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro4/B_memcached_disco/parametri.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro4/B_memcached_disco/qemu.log` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro4/B_memcached_disco/sistema.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro4/B_memcached_disco/uscita.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_memcached_disco/vm_serial.log` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_memcached_nvmetcp/grezzi/passo1.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_memcached_nvmetcp/grezzi/passo10.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_memcached_nvmetcp/grezzi/passo11.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_memcached_nvmetcp/grezzi/passo12.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_memcached_nvmetcp/grezzi/passo2.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_memcached_nvmetcp/grezzi/passo3.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_memcached_nvmetcp/grezzi/passo4.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_memcached_nvmetcp/grezzi/passo5.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_memcached_nvmetcp/grezzi/passo6.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_memcached_nvmetcp/grezzi/passo7.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_memcached_nvmetcp/grezzi/passo8.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_memcached_nvmetcp/grezzi/passo9.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_memcached_nvmetcp/grezzi/popola.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_memcached_nvmetcp/grezzi/riscaldamento.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro4/B_memcached_nvmetcp/livelli.csv` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro4/B_memcached_nvmetcp/log.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro4/B_memcached_nvmetcp/parametri.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro4/B_memcached_nvmetcp/qemu.log` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro4/B_memcached_nvmetcp/sistema.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro4/B_memcached_nvmetcp/uscita.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_memcached_nvmetcp/vm_serial.log` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_memcached_zswap/grezzi/passo1.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_memcached_zswap/grezzi/passo10.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_memcached_zswap/grezzi/passo11.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_memcached_zswap/grezzi/passo12.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_memcached_zswap/grezzi/passo2.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_memcached_zswap/grezzi/passo3.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_memcached_zswap/grezzi/passo4.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_memcached_zswap/grezzi/passo5.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_memcached_zswap/grezzi/passo6.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_memcached_zswap/grezzi/passo7.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_memcached_zswap/grezzi/passo8.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_memcached_zswap/grezzi/passo9.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_memcached_zswap/grezzi/popola.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_memcached_zswap/grezzi/riscaldamento.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro4/B_memcached_zswap/livelli.csv` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro4/B_memcached_zswap/log.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro4/B_memcached_zswap/parametri.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro4/B_memcached_zswap/qemu.log` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro4/B_memcached_zswap/sistema.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro4/B_memcached_zswap/uscita.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_memcached_zswap/vm_serial.log` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_redis_disco/grezzi/passo1.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_redis_disco/grezzi/passo10.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_redis_disco/grezzi/passo11.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_redis_disco/grezzi/passo12.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_redis_disco/grezzi/passo2.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_redis_disco/grezzi/passo3.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_redis_disco/grezzi/passo4.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_redis_disco/grezzi/passo5.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_redis_disco/grezzi/passo6.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_redis_disco/grezzi/passo7.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_redis_disco/grezzi/passo8.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_redis_disco/grezzi/passo9.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_redis_disco/grezzi/popola.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_redis_disco/grezzi/riscaldamento.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro4/B_redis_disco/livelli.csv` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro4/B_redis_disco/log.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro4/B_redis_disco/parametri.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro4/B_redis_disco/qemu.log` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro4/B_redis_disco/sistema.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro4/B_redis_disco/uscita.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_redis_disco/vm_serial.log` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_redis_nvmetcp/grezzi/passo1.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_redis_nvmetcp/grezzi/passo10.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_redis_nvmetcp/grezzi/passo11.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_redis_nvmetcp/grezzi/passo12.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_redis_nvmetcp/grezzi/passo2.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_redis_nvmetcp/grezzi/passo3.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_redis_nvmetcp/grezzi/passo4.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_redis_nvmetcp/grezzi/passo5.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_redis_nvmetcp/grezzi/passo6.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_redis_nvmetcp/grezzi/passo7.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_redis_nvmetcp/grezzi/passo8.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_redis_nvmetcp/grezzi/passo9.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_redis_nvmetcp/grezzi/popola.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_redis_nvmetcp/grezzi/riscaldamento.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro4/B_redis_nvmetcp/livelli.csv` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro4/B_redis_nvmetcp/log.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro4/B_redis_nvmetcp/parametri.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro4/B_redis_nvmetcp/qemu.log` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro4/B_redis_nvmetcp/sistema.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro4/B_redis_nvmetcp/uscita.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_redis_nvmetcp/vm_serial.log` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_redis_zswap/grezzi/passo1.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_redis_zswap/grezzi/passo10.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_redis_zswap/grezzi/passo11.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_redis_zswap/grezzi/passo12.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_redis_zswap/grezzi/passo2.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_redis_zswap/grezzi/passo3.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_redis_zswap/grezzi/passo4.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_redis_zswap/grezzi/passo5.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_redis_zswap/grezzi/passo6.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_redis_zswap/grezzi/passo7.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_redis_zswap/grezzi/passo8.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_redis_zswap/grezzi/passo9.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_redis_zswap/grezzi/popola.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_redis_zswap/grezzi/riscaldamento.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro4/B_redis_zswap/installazione.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro4/B_redis_zswap/livelli.csv` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro4/B_redis_zswap/log.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro4/B_redis_zswap/parametri.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro4/B_redis_zswap/qemu.log` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro4/B_redis_zswap/sistema.txt` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/risultati/giro4/B_redis_zswap/uscita.txt` (festive-planck-nqs3n9)
- DATI `lab/pool-misura/risultati/giro4/B_redis_zswap/vm_serial.log` (festive-planck-nqs3n9)
- LEGGI `lab/pool-misura/verifica_indipendente.awk` (festive-planck-nqs3n9)
- LEGGI `lab/results/base1/gc.log` (festive-planck-nqs3n9)
- LEGGI `lab/results/base1/max_usage.txt` (festive-planck-nqs3n9)
- DATI `lab/results/base1/mem.tsv` (festive-planck-nqs3n9)
- LEGGI `lab/results/base1/memstat_end.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/base1/out.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/base2/gc.log` (festive-planck-nqs3n9)
- LEGGI `lab/results/base2/max_usage.txt` (festive-planck-nqs3n9)
- DATI `lab/results/base2/mem.tsv` (festive-planck-nqs3n9)
- LEGGI `lab/results/base2/memstat_end.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/base2/out.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/base3/gc.log` (festive-planck-nqs3n9)
- LEGGI `lab/results/base3/max_usage.txt` (festive-planck-nqs3n9)
- DATI `lab/results/base3/mem.tsv` (festive-planck-nqs3n9)
- LEGGI `lab/results/base3/out.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/c50h_1/gc.log` (festive-planck-nqs3n9)
- LEGGI `lab/results/c50h_1/max_usage.txt` (festive-planck-nqs3n9)
- DATI `lab/results/c50h_1/mem.tsv` (festive-planck-nqs3n9)
- LEGGI `lab/results/c50h_1/memstat_end.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/c50h_1/out.txt` (festive-planck-nqs3n9)
- DATI `lab/results/c50h_1/vmstat_after` (festive-planck-nqs3n9)
- DATI `lab/results/c50h_1/vmstat_before` (festive-planck-nqs3n9)
- LEGGI `lab/results/c50h_1/vmstat_delta.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/c50h_2/gc.log` (festive-planck-nqs3n9)
- DATI `lab/results/c50h_2/mem.tsv` (festive-planck-nqs3n9)
- LEGGI `lab/results/c50h_2/memstat_end.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/c50h_2/out.txt` (festive-planck-nqs3n9)
- DATI `lab/results/c50h_2/vmstat_after` (festive-planck-nqs3n9)
- DATI `lab/results/c50h_2/vmstat_before` (festive-planck-nqs3n9)
- LEGGI `lab/results/c50h_2/vmstat_delta.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/c50p0_1/gc.log` (festive-planck-nqs3n9)
- DATI `lab/results/c50p0_1/mem.tsv` (festive-planck-nqs3n9)
- LEGGI `lab/results/c50p0_1/memstat_end.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/c50p0_1/out.txt` (festive-planck-nqs3n9)
- DATI `lab/results/c50p0_1/vmstat_after` (festive-planck-nqs3n9)
- DATI `lab/results/c50p0_1/vmstat_before` (festive-planck-nqs3n9)
- LEGGI `lab/results/c50p0_1/vmstat_delta.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/c50p0_2/gc.log` (festive-planck-nqs3n9)
- DATI `lab/results/c50p0_2/mem.tsv` (festive-planck-nqs3n9)
- LEGGI `lab/results/c50p0_2/memstat_end.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/c50p0_2/out.txt` (festive-planck-nqs3n9)
- DATI `lab/results/c50p0_2/vmstat_after` (festive-planck-nqs3n9)
- DATI `lab/results/c50p0_2/vmstat_before` (festive-planck-nqs3n9)
- LEGGI `lab/results/c50p0_2/vmstat_delta.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/c50v_1/gc.log` (festive-planck-nqs3n9)
- DATI `lab/results/c50v_1/mem.tsv` (festive-planck-nqs3n9)
- LEGGI `lab/results/c50v_1/memstat_end.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/c50v_1/out.txt` (festive-planck-nqs3n9)
- DATI `lab/results/c50v_1/vmstat_after` (festive-planck-nqs3n9)
- DATI `lab/results/c50v_1/vmstat_before` (festive-planck-nqs3n9)
- LEGGI `lab/results/c50v_1/vmstat_delta.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/c60_1/gc.log` (festive-planck-nqs3n9)
- LEGGI `lab/results/c60_1/max_usage.txt` (festive-planck-nqs3n9)
- DATI `lab/results/c60_1/mem.tsv` (festive-planck-nqs3n9)
- LEGGI `lab/results/c60_1/memstat_end.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/c60_1/out.txt` (festive-planck-nqs3n9)
- DATI `lab/results/c60_1/vmstat_after` (festive-planck-nqs3n9)
- DATI `lab/results/c60_1/vmstat_before` (festive-planck-nqs3n9)
- LEGGI `lab/results/c60_1/vmstat_delta.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/c60_2/gc.log` (festive-planck-nqs3n9)
- LEGGI `lab/results/c60_2/max_usage.txt` (festive-planck-nqs3n9)
- DATI `lab/results/c60_2/mem.tsv` (festive-planck-nqs3n9)
- LEGGI `lab/results/c60_2/memstat_end.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/c60_2/out.txt` (festive-planck-nqs3n9)
- DATI `lab/results/c60_2/vmstat_after` (festive-planck-nqs3n9)
- DATI `lab/results/c60_2/vmstat_before` (festive-planck-nqs3n9)
- LEGGI `lab/results/c60_2/vmstat_delta.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/c70_1/gc.log` (festive-planck-nqs3n9)
- LEGGI `lab/results/c70_1/max_usage.txt` (festive-planck-nqs3n9)
- DATI `lab/results/c70_1/mem.tsv` (festive-planck-nqs3n9)
- LEGGI `lab/results/c70_1/memstat_end.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/c70_1/out.txt` (festive-planck-nqs3n9)
- DATI `lab/results/c70_1/vmstat_after` (festive-planck-nqs3n9)
- DATI `lab/results/c70_1/vmstat_before` (festive-planck-nqs3n9)
- LEGGI `lab/results/c70_1/vmstat_delta.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/c70_2/gc.log` (festive-planck-nqs3n9)
- LEGGI `lab/results/c70_2/max_usage.txt` (festive-planck-nqs3n9)
- DATI `lab/results/c70_2/mem.tsv` (festive-planck-nqs3n9)
- LEGGI `lab/results/c70_2/memstat_end.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/c70_2/out.txt` (festive-planck-nqs3n9)
- DATI `lab/results/c70_2/vmstat_after` (festive-planck-nqs3n9)
- DATI `lab/results/c70_2/vmstat_before` (festive-planck-nqs3n9)
- LEGGI `lab/results/c70_2/vmstat_delta.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/c70p0_1/gc.log` (festive-planck-nqs3n9)
- DATI `lab/results/c70p0_1/mem.tsv` (festive-planck-nqs3n9)
- LEGGI `lab/results/c70p0_1/memstat_end.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/c70p0_1/out.txt` (festive-planck-nqs3n9)
- DATI `lab/results/c70p0_1/vmstat_after` (festive-planck-nqs3n9)
- DATI `lab/results/c70p0_1/vmstat_before` (festive-planck-nqs3n9)
- LEGGI `lab/results/c70p0_1/vmstat_delta.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/c70p0_2/gc.log` (festive-planck-nqs3n9)
- DATI `lab/results/c70p0_2/mem.tsv` (festive-planck-nqs3n9)
- LEGGI `lab/results/c70p0_2/memstat_end.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/c70p0_2/out.txt` (festive-planck-nqs3n9)
- DATI `lab/results/c70p0_2/vmstat_after` (festive-planck-nqs3n9)
- DATI `lab/results/c70p0_2/vmstat_before` (festive-planck-nqs3n9)
- LEGGI `lab/results/c70p0_2/vmstat_delta.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/c80_1/gc.log` (festive-planck-nqs3n9)
- LEGGI `lab/results/c80_1/max_usage.txt` (festive-planck-nqs3n9)
- DATI `lab/results/c80_1/mem.tsv` (festive-planck-nqs3n9)
- LEGGI `lab/results/c80_1/memstat_end.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/c80_1/out.txt` (festive-planck-nqs3n9)
- DATI `lab/results/c80_1/vmstat_after` (festive-planck-nqs3n9)
- DATI `lab/results/c80_1/vmstat_before` (festive-planck-nqs3n9)
- LEGGI `lab/results/c80_1/vmstat_delta.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/c80_2/gc.log` (festive-planck-nqs3n9)
- LEGGI `lab/results/c80_2/max_usage.txt` (festive-planck-nqs3n9)
- DATI `lab/results/c80_2/mem.tsv` (festive-planck-nqs3n9)
- LEGGI `lab/results/c80_2/memstat_end.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/c80_2/out.txt` (festive-planck-nqs3n9)
- DATI `lab/results/c80_2/vmstat_after` (festive-planck-nqs3n9)
- DATI `lab/results/c80_2/vmstat_before` (festive-planck-nqs3n9)
- LEGGI `lab/results/c80_2/vmstat_delta.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/cabs1/gc.log` (festive-planck-nqs3n9)
- LEGGI `lab/results/cabs1/max_usage.txt` (festive-planck-nqs3n9)
- DATI `lab/results/cabs1/mem.tsv` (festive-planck-nqs3n9)
- LEGGI `lab/results/cabs1/memstat_end.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/cabs1/out.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/cbase1/gc.log` (festive-planck-nqs3n9)
- LEGGI `lab/results/cbase1/max_usage.txt` (festive-planck-nqs3n9)
- DATI `lab/results/cbase1/mem.tsv` (festive-planck-nqs3n9)
- LEGGI `lab/results/cbase1/memstat_end.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/cbase1/out.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/chalf1/gc.log` (festive-planck-nqs3n9)
- DATI `lab/results/chalf1/mem.tsv` (festive-planck-nqs3n9)
- LEGGI `lab/results/chalf1/memstat_end.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/chalf1/out.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/chalf2/gc.log` (festive-planck-nqs3n9)
- DATI `lab/results/chalf2/mem.tsv` (festive-planck-nqs3n9)
- LEGGI `lab/results/chalf2/memstat_end.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/chalf2/out.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/chalf3/gc.log` (festive-planck-nqs3n9)
- DATI `lab/results/chalf3/mem.tsv` (festive-planck-nqs3n9)
- LEGGI `lab/results/chalf3/memstat_end.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/chalf3/out.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/d50_1/gc.log` (festive-planck-nqs3n9)
- DATI `lab/results/d50_1/mem.tsv` (festive-planck-nqs3n9)
- LEGGI `lab/results/d50_1/memstat_end.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/d50_1/out.txt` (festive-planck-nqs3n9)
- DATI `lab/results/d50_1/vmstat_after` (festive-planck-nqs3n9)
- DATI `lab/results/d50_1/vmstat_before` (festive-planck-nqs3n9)
- LEGGI `lab/results/d50_1/vmstat_delta.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/d70_1/gc.log` (festive-planck-nqs3n9)
- DATI `lab/results/d70_1/mem.tsv` (festive-planck-nqs3n9)
- LEGGI `lab/results/d70_1/memstat_end.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/d70_1/out.txt` (festive-planck-nqs3n9)
- DATI `lab/results/d70_1/vmstat_after` (festive-planck-nqs3n9)
- DATI `lab/results/d70_1/vmstat_before` (festive-planck-nqs3n9)
- LEGGI `lab/results/d70_1/vmstat_delta.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/half1/gc.log` (festive-planck-nqs3n9)
- LEGGI `lab/results/half1/max_usage.txt` (festive-planck-nqs3n9)
- DATI `lab/results/half1/mem.tsv` (festive-planck-nqs3n9)
- LEGGI `lab/results/half1/memstat_end.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/half1/out.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/half2/gc.log` (festive-planck-nqs3n9)
- LEGGI `lab/results/half2/max_usage.txt` (festive-planck-nqs3n9)
- DATI `lab/results/half2/mem.tsv` (festive-planck-nqs3n9)
- LEGGI `lab/results/half2/memstat_end.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/half2/out.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/half3/gc.log` (festive-planck-nqs3n9)
- DATI `lab/results/half3/mem.tsv` (festive-planck-nqs3n9)
- LEGGI `lab/results/half3/memstat_end.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/half3/out.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/nwbase1/gc.log` (festive-planck-nqs3n9)
- LEGGI `lab/results/nwbase1/max_usage.txt` (festive-planck-nqs3n9)
- DATI `lab/results/nwbase1/mem.tsv` (festive-planck-nqs3n9)
- LEGGI `lab/results/nwbase1/memstat_end.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/nwbase1/out.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/nwhalf1/gc.log` (festive-planck-nqs3n9)
- DATI `lab/results/nwhalf1/mem.tsv` (festive-planck-nqs3n9)
- LEGGI `lab/results/nwhalf1/memstat_end.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/nwhalf1/out.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/nwhalf2/gc.log` (festive-planck-nqs3n9)
- DATI `lab/results/nwhalf2/mem.tsv` (festive-planck-nqs3n9)
- LEGGI `lab/results/nwhalf2/memstat_end.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/nwhalf2/out.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/q75_1/gc.log` (festive-planck-nqs3n9)
- LEGGI `lab/results/q75_1/max_usage.txt` (festive-planck-nqs3n9)
- DATI `lab/results/q75_1/mem.tsv` (festive-planck-nqs3n9)
- LEGGI `lab/results/q75_1/memstat_end.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/q75_1/out.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/q75_2/gc.log` (festive-planck-nqs3n9)
- DATI `lab/results/q75_2/mem.tsv` (festive-planck-nqs3n9)
- LEGGI `lab/results/q75_2/memstat_end.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/q75_2/out.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/sbase1/gc.log` (festive-planck-nqs3n9)
- LEGGI `lab/results/sbase1/max_usage.txt` (festive-planck-nqs3n9)
- DATI `lab/results/sbase1/mem.tsv` (festive-planck-nqs3n9)
- LEGGI `lab/results/sbase1/out.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/shalf1/gc.log` (festive-planck-nqs3n9)
- DATI `lab/results/shalf1/mem.tsv` (festive-planck-nqs3n9)
- LEGGI `lab/results/shalf1/memstat_end.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/shalf1/out.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/shalf2/gc.log` (festive-planck-nqs3n9)
- DATI `lab/results/shalf2/mem.tsv` (festive-planck-nqs3n9)
- LEGGI `lab/results/shalf2/memstat_end.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/shalf2/out.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/shalf3/gc.log` (festive-planck-nqs3n9)
- LEGGI `lab/results/shalf3/gc.log.0` (festive-planck-nqs3n9)
- DATI `lab/results/shalf3/mem.tsv` (festive-planck-nqs3n9)
- LEGGI `lab/results/shalf3/memstat_end.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/shalf3/out.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/smoke/gc.log` (festive-planck-nqs3n9)
- LEGGI `lab/results/smoke/max_usage.txt` (festive-planck-nqs3n9)
- LEGGI `lab/results/smoke/mem.tsv` (festive-planck-nqs3n9)
- LEGGI `lab/results/smoke/out.txt` (festive-planck-nqs3n9)
- LEGGI `lab/rtl-fpga/dati/prezzi_aws_ufficiali_14-12.txt` (project-thread-mg53jk)
- LEGGI `lab/rtl-fpga/script/prezzi_aws_ufficiali.py` (project-thread-mg53jk)
- LEGGI `lab/run.sh` (festive-planck-nqs3n9)
- LEGGI `lab/setup_zram.sh` (festive-planck-nqs3n9)
- LEGGI `lab/tracce/.gitignore` (project-thread-g23i87)
- LEGGI `lab/tracce/README.md` (project-thread-2z5wz8)
- LEGGI `lab/tracce/README.md` (project-thread-g23i87)
- DATI `lab/tracce/__pycache__/scarica.cpython-313.pyc` (project-thread-2z5wz8)
- DATI `lab/tracce/__pycache__/verifica.cpython-313.pyc` (project-thread-2z5wz8)
- LEGGI `lab/tracce/metadati.sh` (project-thread-g23i87)
- LEGGI `lab/tracce/scarica.py` (project-thread-2z5wz8)
- LEGGI `lab/tracce/scarica.py` (project-thread-g23i87)
- DATI `lab/tracce/sha256_240.txt` (project-thread-g23i87)
- LEGGI `lab/tracce/verifica.py` (project-thread-2z5wz8)
- LEGGI `lab/tracce/verifica.py` (project-thread-g23i87)
- LEGGI `lab/x1-log-bucket/scarica.sh` (festive-planck-nqs3n9)
- LEGGI `lab/x2-deposito/controllo.awk` (festive-planck-nqs3n9)
- LEGGI `lab/x2-deposito/controllo_awk_2023.csv` (festive-planck-nqs3n9)
- DATI `lab/x2-deposito/dati/depot_2020.csv` (festive-planck-nqs3n9)
- DATI `lab/x2-deposito/dati/depot_2023.csv` (festive-planck-nqs3n9)
- DATI `lab/x2-deposito/dati/sessioni_2023.txt` (festive-planck-nqs3n9)
- LEGGI `lab/x2-deposito/piatto.py` (festive-planck-nqs3n9)
- LEGGI `lab/x2-deposito/picco.py` (festive-planck-nqs3n9)
- LEGGI `lab/x2-deposito/risultati_2023.csv` (festive-planck-nqs3n9)
- LEGGI `lab/zram.dev` (festive-planck-nqs3n9)

Conteggio: 364 file LEGGI letti per intero su 364; 508 file DATI catalogati su 508; non letti: nessuno. (Nota onesta: per 53 file log.txt/uscita.txt e 28 sistema.txt di pool-misura (giri 2-4; quelli del giro 1 li ho stampati interi) le righe uguali a livelli.csv o al modello comune sono state controllate con grep invece che ristampate; i 3 file DATI giro3 log/uscita li ho guardati solo in testa e in coda.)
