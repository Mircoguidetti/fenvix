# Prova 4: ibernazione selettiva con l'agente vivo dentro la sandbox, risultati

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
- **A 12 s non c'è differenza** (0,6% di N): in così poco tempo le pagine non fanno in tempo a risalire. Il vantaggio cresce con l'attesa.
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
