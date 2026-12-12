# Prova 1: risultati (nostro metodo R contro stile ScaleOps S)

Dati: `risultati/` (120 prove, 0 fallite). Calcolo: `script/analisi.py` → `risultati/analisi.out`; secondo metodo indipendente `script/analisi.awk` → `risultati/analisi_awk.out` (stessi numeri); rilascio alla macchina `script/rilascio.py` → `risultati/rilascio.out`.
Banco: app Lovable vera (Cripry/p-5833), dev server Vite + esbuild in un container Docker (cgroup v1), attesa del modello 12 s, macchina con 4 CPU e 16 GB, disco virtuale.

## Cosa la misura copre e cosa no

| Dubbio | Coperto? | Dove controllarlo |
|---|---|---|
| RAM contata a livello di container (cgroup), non solo dei processi | Sì, ogni 100 ms: `memory.usage_in_bytes`, cache dei file, swap del cgroup | colonne 1-3 e 6 dei campioni nei JSON |
| Cache dei file (page cache) | Sì: misurata a parte, esclusa dal numero principale, svuotata prima di ogni prova. In S disco l'abbassamento del limite ne butta circa metà (da circa 130 a 54-56 MiB in media) | colonna "con cache" in `analisi.out` |
| "Quando chiudo un programma la RAM non torna subito" | Sì. In R lo spegnimento dura 0,02 s (massimo 0,043); la memoria anonima del container è 0 per tutta l'attesa; la RAM libera della macchina (MemFree) sale di 318-335 MiB in media già al primo campione (0,1 s) e di circa 390 MiB a 6-8,5 s. Il campionamento è ogni 0,1 s, quindi più in fretta di così non si vede. Non coperti: programmi più grandi o che non si chiudono con SIGTERM (qui mai successo; lo script ha un ripiego dopo 3 s) | `rilascio.out`, `spento_s` nei JSON |
| La RAM torna davvero alla macchina, e quanto in fretta | Sì: `MemAvailable` e `MemFree` della macchina ogni 100 ms | `rilascio.out` |
| RAM usata dalla zram (fuori dal cgroup) | Sì, sommata | colonna 4 dei campioni |
| Swap cache (pagine scritte su disco ma ancora in RAM) | Sì: è esclusa solo la parte che nessun processo usa (corretto dopo la revisione esterna dei risultati) | colonna 8 dei campioni |
| Tempo di riaccensione e anteprima | Sì: ricarica completa in un browser vero per R, file serviti per S e N | `pronto_s`, `ricarica_s` nei JSON |
| CPU e scritture di swap | Sì | `analisi.out` |
| Ripetizioni | 20 per le condizioni delle regole, 10 per le altre, ordine casuale, 0 fallite | `esegui.log` |
| Secondo calcolo indipendente | Sì, in awk, stessi numeri | `analisi_awk.out` |
| MicroVM (Firecracker, E2B) | No: lì la RAM liberata non torna all'host senza balloon o virtio-mem | da misurare a parte |
| Altre app e agenti di codice (language server, test, build) | No: una sola app Vite | da misurare a parte |
| Il prodotto vero di ScaleOps | No: imitazione con lo stesso meccanismo descritto da loro | — |
| Macchina sotto pressione di memoria (molti container) | No: macchina scarica | da misurare a parte |
| Attese diverse da 12 s | No. L'attesa mediana pubblicata (AWS) è 2,7 s: su attese corte R libera molto meno, e 3 s di preavviso non ci sono | da misurare a parte |
| Sapere prima quando finisce l'attesa | R ne ha bisogno, S no. Senza preavviso: S max 0,16 s, R max 2,58 s | `analisi.out` |
| Stato dell'anteprima dopo la ricarica (campi compilati, pagina aperta) | No: R lo perde, non misurato | — |
| Browser in rete invece che sulla stessa macchina | No: per R la ricarica in rete costerebbe di più | — |
| CPU contesa (molte sandbox che si risvegliano insieme) | No: R usa 5,5 s di CPU per risveglio contro 2,3-2,8 di S | `analisi.out` |
| Più attese di seguito | No: ogni prova è un solo ciclo | — |
| S si accorge dell'attesa all'istante | Sì, per costruzione: è il caso migliore per S | PIANO.md |
| cgroup v1 contro v2 | No: il banco è v1; lo swap in Kubernetes usa v2 (non verificato qui) | — |
| Picco di RAM quando molte sandbox si risvegliano insieme | No: si misura la media dell'attesa | — |
| Spazio di swap occupato durante l'attesa | Registrato (colonna 3) ma non riportato | JSON |
| Letture e scritture su disco di Vite quando riparte | No | — |
| Quanti container in più entrano in una macchina | No: è il beneficio finale, si deduce dalla RAM ma non è misurato | — |

## Numeri (provato)

| Condizione | Prove | RAM durante l'attesa (MiB) | RAM liberata rispetto a N | Tempo per tornare pronti, mediana / max (s) | CPU (s) | Swap (MiB per risveglio) |
|---|---|---|---|---|---|---|
| N, niente | 10 | 354 | 0% | 0,09 / 0,10 | 1,4 | 0 |
| S zram lz4 | 20 | 181 | 49% | 0,09 / 0,11 | 2,8 | 684 |
| S zram lzo-rle | 20 | 177 | 50% | 0,09 / 0,11 | 2,8 | 680 |
| S disco, con rilettura | 20 | 80 | 77% | 0,10 / 0,12 | 2,3 | 599 |
| S disco, senza rilettura | 10 | 56 | 84% | 0,13 / 0,16 | 2,0 | 398 |
| R, riaccende 1,5 s prima | 20 | 25 | 93% | 0,90 / 1,29 | 5,5 | 0 |
| R, riaccende 3 s prima (esplorativo) | 10 | 44 | 88% | 0,22 / 0,24 | 6,3 | 0 |
| R, riaccende a fine attesa | 10 | 16 | 96% | 2,45 / 2,58 | 6,4 | 0 |

RAM = memoria del container senza cache dei file e senza la swap cache che nessun processo usa, più la RAM della zram (quelle cache si liberano gratis, quindi toglierle è a favore di S). Nella prima versione toglievo tutta la swap cache, anche le pagine tornate in uso: il revisore esterno l'ha trovato e S disco passava da 22 a 80 MiB. I verdetti non cambiano. Tempo per R = ricarica completa della pagina in un browser vero; per N e S = tutti i file serviti (la scheda resta viva). Scelta più severa per R.

## Verdetto con le regole fissate prima di misurare

- R (1,5 s) contro S zram: libera il 43-44% di N in più (soglia 37%: superata), ma è più lento di 1,18 s al massimo (ammesso 0,5). **Non vince.**
- R (1,5 s) contro S disco: libera il 15,5% di N in più (55 MiB), evita circa 600 MiB di scritture e letture di swap per risveglio, ma è più lento di 1,18 s. **Non vince.**

## Cosa vuol dire

1. Sulla RAM, R batte la versione di ScaleOps con swap compresso in memoria (zram): libera quasi il doppio (93% contro 49-50%).
2. Contro ScaleOps con swap su disco, R libera un po' di più (93% contro 77%). Il piano prevedeva parità: la differenza viene soprattutto da pagine anonime (in molte prove circa 40 MiB, in alcune quasi niente) che restano o tornano in RAM durante l'attesa (in R i processi non ci sono più), più la rilettura finale di S.
3. Il punto debole di R è il ritorno: Vite riacceso deve rifare il lavoro, e 1,5 s di preavviso non bastano (0,9 s di ritardo in mediana). Con 3 s di preavviso (esplorativo, 10 prove, non nelle regole) il ritardo scende a 0,22 s e R libera ancora l'88%: rispetto a S zram lzo-rle sarebbe +37,7% di N (soglia 37%, al limite) e +0,13 s. Ma l'attesa mediana pubblicata è 2,7 s: con 3 s di preavviso, metà delle volte R non spegnerebbe mai. Non verificato che gli agenti annuncino lo strumento così presto.
   Anche misurando il tempo alla pari (se pure S dovesse ricaricare la pagina: S 0,20-0,22 s contro R 0,90 s in mediana) R resta più lento di circa 0,7 s: il verdetto non dipende da come misuro il tempo.
4. R costa più CPU (5,5 s contro 2,3-2,8 per risveglio) e fa ricaricare la pagina dell'anteprima.
5. A favore di R: niente swap, quindi niente disco consumato né dati della sandbox scritti su disco.

## La RAM torna davvero alla macchina? (domanda di Mirco)

Sì, nei container Linux. Misura `MemAvailable` della macchina (`rilascio.out`, aumento tra l'inizio dell'attesa e 6-8,5 s):
- R: +393 MiB, l'80% torna in 0,2 s.
- S disco: +292 MiB in 0,4 s.
- S zram: +246-250 MiB in 0,8 s.
- N: +40 MiB, che è deriva della macchina e del dev server (il suo t80 di 6,4 s è rumore).

Togliendo la deriva di N: R circa +353, S disco circa +252, S zram circa +206-210 MiB.

Sul computer di Mirco (macOS o Windows) la memoria di un programma chiuso resta spesso come cache o compressa e il sistema la mostra come "usata": è un altro sistema, non questo banco.

## Limiti (dichiarati)

- Una sola app (Vite). Mancano le sandbox degli agenti di codice con language server, test e build.
- Vale per sandbox in container (Docker/cgroup). Nelle microVM (Firecracker, E2B) la RAM liberata dentro la VM non torna all'host senza balloon o virtio-mem: va misurato a parte.
- S imita ScaleOps con `process_madvise` e limite del cgroup: il loro codice non è pubblico, quindi è un'imitazione, non il prodotto.
- Disco virtuale della macchina di prova; su un disco più lento S disco sarebbe più lento a tornare.
- In molte prove S circa 40 MiB anonimi restano in RAM o ci tornano durante l'attesa (il dev server fermo li ritocca); in alcune quasi niente. È un costo vero di S, già dentro i numeri.
- Previsioni del piano: S zram 90-120 MiB → la zram da sola è 96-105 MiB (giusto), il totale 177-181 include pagine tornate in RAM, memoria del kernel e rilettura finale.
