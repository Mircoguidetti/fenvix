# Esperimento 3: spegnere i programmi ricostruibili libera più RAM dello swap "stile ScaleOps"?

Prova 1 del memo `docs/memos/agenti-mercato.md`, nella forma decisa con Mirco il 12/12/2026 ("Facciamo questa misura").
Scelte segnate (DC) = "deciso da Claude, da rivedere".

## Domanda
Nella sandbox di un app builder, durante l'attesa del modello, quanto fa meglio il nostro metodo (spegnere il dev
server e riaccenderlo) rispetto a quello che vende ScaleOps dal 26/11/2026 (spostare in swap la memoria della sandbox
ferma e riportarla indietro al risveglio)?

ScaleOps, dalla sua pagina [ricontrollata il 12/12]: "Whenever a workload goes idle, ScaleOps moves the memory pages it
isn't using to swap on the same node, which frees the RAM. ScaleOps then lowers the workload's memory request [...]
When the workload wakes up, ScaleOps immediately brings its memory back into RAM before work resumes".

## Attenzione scritta prima di misurare
Con uno swap su disco anche ScaleOps libera quasi tutta la RAM durante l'attesa. La differenza può stare altrove:
1. nella RAM che resta occupata (se lo swap è compresso in RAM, zram, la copia compressa resta in RAM);
2. nel tempo per tornare pronti al risveglio (riportare indietro le pagine contro riaccendere il dev server);
3. nello spazio di swap e nella lettura/scrittura su disco a ogni attesa.
Quindi si misurano tutte e tre, non solo la RAM. Il risultato può essere che ScaleOps fa uguale o meglio: si scrive.

## Sandbox
App vera fatta con Lovable (Cripry/p-5833, la stessa dell'esperimento 2, branch `claude/project-thread-q3seng`), in un
container `node:20` usa e getta, `npm run dev` (Vite + esbuild), come in Open Lovable. Più altre 2 app delle 7 trovate
nell'esperimento 2, se si installano (DC). Memoria del container misurata con il cgroup v1 della macchina.

## Le tre condizioni (alternate, 3 ripetizioni ciascuna per app)
- **N, nessun prodotto**: la sandbox resta così durante l'attesa.
- **S, stile ScaleOps (caso ideale per loro)**: all'inizio dell'attesa tutta la memoria anonima del container va in
  swap (limite del cgroup abbassato al minimo per un istante, poi rimesso). Al risveglio le pagine tornano quando
  servono. Due varianti di swap: **S-disco** (file di swap su disco) e **S-zram** (swap compresso in RAM).
  Supponiamo che ScaleOps si accorga dell'attesa subito: è il caso migliore per loro.
- **R, nostro metodo**: all'inizio dell'attesa si spegne il dev server (npm, vite, esbuild); il resto va in swap come
  in S. Al risveglio si riaccende il dev server. Due varianti di riaccensione: alla fine dell'attesa, e 1,5 s prima
  (annuncio del tool, ipotesi del memo).

## Misure (per ogni attesa)
1. **RAM occupata durante l'attesa**: memoria anonima del container (`total_rss` + `total_mapped_file` da
   `memory.stat`) e, per S-zram, la RAM usata dalla zram (`mm_stat` della zram, `mem_used_total`). Cache dei file a parte.
2. **Swap usato** e byte scritti/letti su disco (`/proc/vmstat` pswpin/pswpout, `/sys/block/*/stat`).
3. **Tempo per tornare pronti**: dal risveglio a quando l'anteprima risponde con la pagina e i suoi file (HTML +
   `main` + componenti), come nello script `verifica_tempi.sh` dell'esperimento 1.
4. CPU spesa (cgroup `cpuacct.usage`).
Attese provate: 3 s (mediana AWS 2,7 s, arXiv 2611.26480), 12 s, 30 s (DC).

## Numeri da produrre
Per app e condizione: RAM media nell'attesa, swap, tempo per tornare pronti, CPU. Il numero di Mirco è: **RAM liberata
in più da R rispetto a S** (MiB e % della RAM della sandbox), **con il costo in tempo** al risveglio.
Soglia del memo: almeno il 37% in più, senza peggiorare il tempo per tornare pronti oltre 0,5 s rispetto a S (DC).

## Controlli
- `drop_caches` prima di ogni prova; prove alternate N, S, R; porta libera e dev server davvero spento (come esp. 1).
- Programma Python per i conti + secondo modo in awk sui campioni grezzi.
- Revisione gstack (plan-eng-review con revisore esterno) di questo piano prima di partire; `/review` degli script;
  revisione esterna dei risultati prima di mostrarli.

## Cosa non dirà
- Solo app builder con Vite. Non dice niente sulle sandbox senza dev server (benchmark SWE: lì quasi nulla da spegnere,
  esperimento 2).
- ScaleOps vero non è provato: è imitato dalla sua descrizione pubblica. Non sappiamo quanto velocemente si accorge
  dell'attesa né che swap usa.
- Macchina diversa da un nodo Kubernetes in produzione.

## Revisione (plan-eng-review di gstack + revisore esterno, 12/12/2026) e piano corretto
Il revisore ha dato FINDINGS (15 punti). Il più importante, verificato sui dati dell'esperimento 2
(`risultati/app/Cripry_p-5833.proc.tsv`): nella sandbox dell'app builder il dev server (npm + sh + vite + esbuild) è
circa 365 MiB di 367 MiB di PSS. Quindi, dopo averlo spento, "il resto" da mettere in swap è circa 1 MiB, e:
- contro **S-disco** la RAM liberata è quasi uguale per costruzione: la differenza sta nel tempo per tornare pronti,
  nei byte di swap scritti e letti, nella CPU, e nella ricarica dell'anteprima (che R causa, S no: esperimento 1);
- contro **S-zram** la differenza di RAM è quella che la zram tiene compressa: dipende dal rapporto di compressione.
Correzioni applicate (DC):
1. **Previsioni scritte prima** (sotto). Regole di decisione separate per confronto (sotto).
2. **S con richiamo anticipato** ("brings its memory back into RAM before work resumes"): al risveglio si rileggono
   tutte le pagine finite in swap (individuate con `/proc/pid/pagemap`, lette da `/proc/pid/mem`), e il tempo conta.
   Variante "lenta" (S-disco-pigro) tenuta come confronto. Stesso anticipo di 1,5 s per S e per R.
3. Uscita in swap con `process_madvise(MADV_PAGEOUT)` sulle sole aree anonime dei processi del container, al posto
   del limite del cgroup abbassato: non butta la cache dei file e non rischia OOM (punto 4 del revisore).
4. CPU contata su tutta la macchina (`/proc/stat`), non solo nel cgroup (punto 5).
5. RAM = memoria anonima del cgroup (`total_rss`) + RAM della zram (`mem_used_total`), cache dei file a parte;
   media pesata nel tempo, campioni ogni 100 ms (punto 8).
6. Prontezza = tutti i file che il browser chiede per aprire l'anteprima (lista presa con Playwright da una visita a
   caldo), scaricati in parallelo; p50 e p95 (punto 7).
7. 10 ripetizioni per condizione, ordine casuale con seme fisso (punto 11). Cache dei file calda come caso principale (punto 12).
8. Algoritmi della zram disponibili qui: lzo-rle e lz4 (zstd non c'è in questo kernel: limite dichiarato).
9. zswap spento (verificato: `N`); THP `madvise`; MGLRU assente in questo kernel.
Limiti dichiarati: il disco di questa macchina virtuale è probabilmente in cache sull'host, quindi lo swap su disco qui
è più veloce che in produzione: favorisce ScaleOps (punto 6). "Abbassare la richiesta" di ScaleOps conta per quanti
pod entrano in un nodo: qui non si misura (punto 13).

Condizioni finali (attesa 12 s): N, S-zram-lz4, S-zram-lzo-rle, S-disco, S-disco-pigro, R-anticipato (riaccensione
1,5 s prima della fine), R-tardi (riaccensione a fine attesa).

## Previsioni (scritte prima di misurare)
- N: circa 300 MiB di memoria anonima.
- S-disco e R: pochi MiB durante l'attesa (R sale negli ultimi 1,5 s per la riaccensione).
- S-zram: circa 1/3 di N (rapporto di compressione 2,5-3,5), cioè circa 90-120 MiB.
- Tempo per tornare pronti: S-disco con richiamo sotto 1 s; R probabilmente più lento, perché Vite deve ritrasformare
  tutti i file dell'app.

## Regole di decisione (fissate prima di misurare)
- **Contro S-zram (il confronto del memo, "compressione"):** R vince sulla RAM se la RAM media nell'attesa è più bassa
  di almeno il 37% della RAM di N (stessa soglia del memo), **e** il tempo per tornare pronti (p95) non è peggiore di
  oltre 0,5 s.
- **Contro S-disco:** la RAM è pari per costruzione; R vince solo se torna pronto prima (p95) **o** se evita molti
  byte di swap per attesa a parità di tempo. Altrimenti vince S-disco.

## Correzioni dopo le prove di funzionamento e la revisione del programma (gstack /review + revisore esterno)

Scritte prima delle prove vere. Deciso da Claude, da rivedere.

1. Swap su disco: le pagine scritte restavano in RAM come swap cache (SwapCached 412 MiB, MemAvailable fermo). Come ScaleOps abbassa la memoria del container, S abbassa il limite del cgroup dopo l'uscita in swap (`stringi`). In più la misura principale toglie la swap cache, che il kernel butta senza costo: è a favore di S.
2. Misura principale della RAM: memoria del cgroup − cache dei file − swap cache + RAM della zram. Prima di ogni prova si svuota la cache (`drop_caches`). La RAM con la cache resta come riferimento.
3. Uscita in swap: se process_madvise fa solo una parte di un blocco, si rifà area per area. Si salva la memoria anonima prima e dopo (smaps_rollup); l'analisi segnala se a S restano più di 32 MiB anonimi.
4. Tempo per tornare pronti, sempre dalla fine dell'attesa. R fa perdere a Vite il collegamento col browser e la scheda ricarica: per R il tempo è la ricarica completa in un browser vero (Playwright, app disegnata in #root). Per N e S la scheda resta viva: il tempo è quello per servire tutti i file dell'anteprima. È la scelta più severa per R.
5. "Riaccendere pre-scaldato", come nel memo: R riaccende e chiede subito tutti i file, così Vite li prepara prima.
6. 20 ripetizioni per le 4 condizioni delle regole (S-zram-lz4, S-zram-lzo-rle, S-disco, R-anticipato), 10 per le altre. Per il tempo si usa il massimo (più severo del p95, che con 20 prove è il 19° valore).
7. R-anticipato3 (riaccensione 3 s prima) è aggiunto dopo le prove di funzionamento: è esplorativo e non entra nelle regole. Serve a vedere quanto preavviso servirebbe.
8. Regola contro S-disco, fissata ora con numeri: R vince se ha RAM non più alta di 5% di N, tempo massimo non peggiore di 0,5 s, e evita almeno 100 MiB di swap per risveglio.
9. Prove fallite: riprovate fino a 3 volte, contate per condizione e mostrate nell'analisi.
10. Limiti dichiarati: una sola app (Lovable, Vite); disco virtuale /dev/vda; il `docker exec` (circa 0,1 s) entra nel tempo di R; le pagine anonime dentro mappe di file scrivibili (.data di node, pochi MiB) restano a carico di S.
