# Prova 4: ibernazione selettiva con l'agente vivo dentro la sandbox, risultati

> **Attenzione:** la revisione esterna ha trovato che lo swap S usato qui era fatto una volta sola. Con uno swap ripetuto (seconda tornata, in fondo) la differenza di RAM quasi sparisce, e quello che resta a favore di H è la CPU e il disco. Leggere prima la sezione "Seconda tornata".

Deciso da Claude, da rivedere. Dati in `risultati/` (100 prove, nessuna fallita). Calcolo in due modi, con uscite in `risultati/analisi.txt`, `risultati/analisi2.txt` e `risultati/analisi_awk.txt`:
- `script/analisi.py`: bootstrap;
- `script/analisi2.py`: indipendente, con media pesata sul tempo, swap cache contata e test di permutazione;
- `script/analisi.awk`: controllo aritmetico.

## In breve

Dentro la sandbox ci sono tre cose:
- l'agente finto, vivo: 150 MiB di memoria, legge lo stream del modello;
- il dev server Vite;
- il language server TypeScript (tsserver).

Le due tecniche confrontate:
- **H, nostra**: congelare solo dev server e tsserver, mandarli in swap e svuotare la RAM rimasta. L'agente non si tocca.
- **S, stile ScaleOps**: swap degli stessi processi, senza congelarli.

Risultati con attesa di 60 s:

| | Normale (N) | Swap stile ScaleOps (S) | **Ibernazione selettiva (H)** |
|---|---|---|---|
| RAM della sandbox in attesa | 802 MiB | 357 MiB | **198 MiB** |
| RAM liberata rispetto a N | — | 55% | **75%** |
| Quota del contorno (dev server + tsserver) liberata | — | 70% | **95%** |
| Agente: pezzi dello stream ricevuti | 120/120 | 120/120 | **120/120** (ritardo massimo 512 ms, uguale a N) |
| Tempo per tornare pronti (mediana / max) | 0,21 / 0,23 s | 0,23 / 0,27 s | **0,24 / 0,26 s** |
| Modifica fatta durante l'attesa vista dopo | 10/10 | 20/20 | **20/20** |
| Richiesta all'anteprima a metà attesa | 15 ms | 82 ms | **28,6 s** (aspetta lo scongelamento) |

- **Regola fissata prima: H VALE.**
  - H tiene il 19,7% di N in meno di S, cioè 158 MiB per sandbox.
  - L'intervallo di confidenza al 95% va da 18,8 a 20,6%; la soglia era il 5%.
  - L'agente non perde nulla e il ritorno è uguale (+0,003 s).
  - Il metodo 2 dà 19,8%, test di permutazione p < 0,0001.
- **Perché S perde:** il dev server e tsserver, non congelati, riportano su le pagine. Dopo 60 s S è a 357 MiB, H resta a 198.
- **A 12 s la differenza è piccola**: 0,6% di N nella finestra prima delle sonde. Ma la finestra finisce a 6 s, proprio quando S riporta su le pagine. Fino allo scongelamento la differenza è 5,4% di N (calcolo del revisore).
- **Costo di H:** l'anteprima non risponde durante l'attesa. Una richiesta aspetta lo scongelamento. Nel prodotto si risolve scongelando alla prima richiesta, ma non l'ho misurato.

## Controlli fatti su ogni prova (tutte e 100 superate)

- Agente in RAM a metà attesa: VmRSS ≥ 150 MiB e swap < 1 MiB.
- Memoria dell'agente intatta alla fine: 2400 blocchi letti.
- I processi congelati sono proprio dev server, esbuild e tsserver. L'agente non è tra loro, e tutti i thread sono spostati.
- Pulizia dei cgroup figli senza errori.

## Difetti trovati e corretti prima delle prove valide

1. **Memoria non liberata davvero** (dalla revisione della prova 3).
   - Kernel 6.x non sposta più la memoria già usata da un cgroup all'altro.
   - Per questo dev server e tsserver nascono dentro un cgroup figlio, per tutte le condizioni, e alla fine dell'uscita in swap quel figlio si svuota (`force_empty`). Lo svuotamento è uguale per S e H.
2. **L'agente finto perdeva la memoria da solo.**
   - V8 raccoglieva i 150 MiB dopo circa 6 s, perché nessuno li teneva referenziati.
   - Le prime 17 prove sono scartate (`/home/user/exp3/ris7_scartata`, fuori dal repo).
   - Corretto con `globalThis.heap` più i controlli sopra.
3. Revisione del programma (prima delle prove):
   - heap vero;
   - `cgroup.procs` al posto di `tasks`;
   - RAM misurata prima delle sonde;
   - pezzi attesi;
   - timeout del freezer.

## Cosa la misura copre e cosa no

Copre:
- container Docker, cgroup v1, swap su disco virtio;
- una sandbox con agente vivo dentro, Vite e tsserver reali sul progetto vero;
- attese di 12 e 60 s;
- stream del modello simulato (un pezzo ogni 0,5 s);
- una modifica a un file e una richiesta all'anteprima a metà attesa.

Non copre:
- un agente vero (Devin, OpenHands, Cursor): l'agente qui è finto;
- attese più lunghe di 60 s: dalla prova 3 ci si aspetta che il vantaggio cresca, ma non è misurato con agente dentro;
- molte sandbox insieme sullo stesso server: niente densità misurata;
- microVM, cgroup v2, NVMe;
- scongelamento alla prima richiesta all'anteprima (non implementato);
- altri language server (Python, Go) e altri dev server: misurato solo TypeScript e Vite.

## Cosa vuol dire per il prodotto

Con l'agente dentro la sandbox (Devin, Cursor, OpenHands) non si può congelare tutta la sandbox, perché l'agente deve ricevere la risposta del modello. Fenvix congela solo il contorno, cioè dev server e language server:
- su un'attesa di un minuto libera 158 MiB per sandbox in più dello swap stile ScaleOps;
- l'agente non se ne accorge;
- il ritorno è istantaneo come con lo swap.

Insieme alla prova 3 (agente fuori: tutta la sandbox congelata, 1,6 volte le sandbox per server), la tecnica del prodotto è una sola: congelare e svuotare quello che non serve durante l'attesa, guidati dai segnali dell'agente.

## Seconda tornata dopo la revisione esterna (83 prove, attesa di 60 s)

Il revisore ha trovato quattro problemi:
1. **S faceva un'uscita in swap sola.** Dopo circa 6 s dev server e tsserver riportano su circa 200 MiB in un colpo solo (pulizia della memoria di Node), poi restano fermi. Uno swap ripetuto li rimanderebbe giù.
2. **Il ritorno usava 1,5 s di preavviso**, cioè conosceva prima la fine dell'attesa.
3. **La memoria di file dell'agente** (RssFile) scende, perché lo svuotamento toglie anche le pagine dei file condivisi.
4. Alcune frasi esageravano: "a 12 s niente", "cresce con l'attesa", "stile ScaleOps".

Prove aggiunte (dati in `risultati/seconda/`, `risultati/senza_modifica/`, `risultati/parallela/`; calcolo in `script/analisi_b.py`, uscite in `risultati/analisi_b.txt` e `risultati/analisi_senza_modifica.txt`):
- **S2**: swap ripetuto ogni 5 s, con svuotamento ogni volta (11 giri). È lo swap migliore che si possa fare senza congelare.
- **H-tardi e S-tardi**: nessun preavviso; si scongela e si rilegge quando lo stream finisce.
- **H-tardi senza modifica e S-tardi senza modifica**: come sopra, ma nessun file viene modificato durante l'attesa.
- **H-tardi-p**: rilettura in parallelo, 8 thread.

| Condizione | RAM in attesa (fino a W−1,5 s) | CPU per prova | Swap letto + scritto per prova | Ritorno mediana / p95 |
|---|---|---|---|---|
| N | 787 MiB | 1,95 s | 0 | 0,22 / 0,24 s |
| S (swap una volta) | 394 MiB | 2,46 s | 1,2 GiB | 0,23 / 0,27 s |
| **S2 (swap ogni 5 s)** | **212 MiB** | **3,50 s** | **1,8 GiB** | 0,24 / 0,26 s |
| **H (congelato), con preavviso** | **196 MiB** | **2,04 s** | **1,2 GiB** | 0,24 / 0,26 s |
| H-tardi (senza preavviso) | 196 MiB | 1,99 s | 1,2 GiB | 0,77 / 0,95 s |
| H-tardi senza modifica | 196 MiB | 1,66 s | 1,2 GiB | 0,44 / 0,55 s |
| S-tardi senza modifica | 395 MiB | 2,12 s | 1,2 GiB | 0,19 / 0,22 s |
| H-tardi-p (in parallelo, 3 prove) | 196 MiB | 1,82 s | 1,2 GiB | 0,82 / 0,88 s |

Cosa dicono:
- **Il revisore aveva ragione sulla RAM.** Contro lo swap ripetuto, H tiene solo 16 MiB in meno, cioè 2% di N. Il vantaggio di 158 MiB era contro uno swap fatto male.
- **H fa lo stesso lavoro con meno CPU e meno disco.** Per una sandbox, in un minuto di attesa, S2 spende in più:
  - 1,5 s di CPU, cioè il 2,4% di un core per ogni sandbox in attesa;
  - circa 600 MiB di letture e scritture sul disco, perché le pagine salgono e scendono di continuo.

  Calcolo, non misurato su molte sandbox: con 500 sandbox in attesa su un server sono circa 12 core e 4,6 GiB al secondo di disco (566 MiB × 500 / 60 s) solo per tenerle giù. Un disco non regge, quindi nella realtà lo swap ripetuto non arriva a quella RAM: con molte sandbox il vantaggio di H in RAM tornerebbe a crescere. Non l'ho misurato. È il motivo per cui conviene congelare.
- **Il ritorno senza preavviso è il punto debole.**
  - Senza preavviso H torna in 0,77 s di mediana, sopra la soglia di 500 ms.
  - Circa metà del ritardo viene dal file modificato durante l'attesa: tsserver lo rielabora solo allo scongelamento. Senza modifica si scende a 0,44 s di mediana e 0,55 s di p95; S senza modifica torna in 0,19 s.
  - Il resto è tsserver che riprende le sue pagine: la prima risposta dopo lo scongelamento prende circa 300 ms, contro 50 ms con S.
  - La rilettura in parallelo non aiuta (0,82 s), quindi il collo di bottiglia non è il disco.
  - Con 1,5 s di preavviso H torna in 0,24 s.
- **Agente:**
  - la memoria dell'agente resta intatta in tutte le prove (RssAnon 165 MiB uguale a N);
  - lo stream arriva sempre: 120 pezzi su 120, ritardo massimo tra 505 e 567 ms;
  - il suo lavoro sulla memoria dopo il ritorno è uguale a N (6-9 ms);
  - RssFile scende da 39 a 12 MiB con S, S2 e H. È page cache dei file condivisi con il contorno: l'agente la riprende quando serve. L'effetto sulla velocità dell'agente non è misurato oltre a questo.

Cosa vuol dire per il prodotto (deciso da Claude, da rivedere):
- Con l'agente dentro la sandbox, il valore di congelare il contorno non è "più RAM liberata". È **la stessa RAM dello swap migliore, con molto meno CPU e disco**, quindi regge quando le sandbox sono tante.
- Due cose da costruire per tornare sotto i 500 ms senza preavviso:
  - **scongelare quando lo stream del modello inizia a scrivere una chiamata a uno strumento.** Gli argomenti di una chiamata (per esempio una modifica a un file) arrivano in più di un secondo. Quanto durino davvero non l'ho verificato.
  - **non congelare finché il language server sta ancora lavorando** su una modifica appena fatta.
- Da misurare dopo: molte sandbox insieme sullo stesso server, per vedere CPU e disco di S2 contro H dal vero.
