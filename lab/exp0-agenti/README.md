# Esperimento 0 (10-11 dicembre 2026): RAM recuperabile negli ambienti degli agenti

Copiato nel repo il 12 dicembre dalla cartella di lavoro della sessione (prima esisteva solo lì).

## Domanda

Un ambiente dove gira un agente di programmazione aspetta quasi sempre il modello. Quanta della sua RAM si può comprimere durante le attese, e quanto rallenta il lavoro?

## Come

- `script/agent.mjs`: agente **simulato**. Esegue strumenti veri (modifica + test, grep, lettura, typecheck, richieste al language server) su un progetto TypeScript, poi aspetta un tempo casuale al posto del modello. Non chiama un modello vero.
- Intorno all'agente girano un language server (`tsc`, `script/lsp_keeper.mjs`) e un test watcher (`vitest watch`), come in un ambiente reale.
- `script/run.sh`: tutto dentro un cgroup v1; memoria campionata ogni secondo (`mem.tsv`).
- `script/squeeze.py` (solo nelle prove `sq*`): imitazione del prodotto. Durante le attese spinge la memoria del cgroup in zram (lz4) e la lascia tornare quando il lavoro riprende.
- 3 prove normali (`base1-3`) e 3 compresse (`sq1-3`), circa 260 s ciascuna.
- Il progetto TypeScript usato (`repo/`, 595 MB) non è copiato qui.

## Risultati (`python3 lab/exp0-agenti/script/analyze.py lab/exp0-agenti/risultati`)

| | Normale | Compresso | Differenza |
|---|---|---|---|
| Memoria durante le attese (RAM + zram) | 566 MB | 193 MB | **−66%** |
| Tempo di lavoro (somma dei 20 turni di una prova; corretto il 12/12, prima diceva "per turno") | 8.462 ms | 9.702 ms | +14,6% |
| Durata della sessione | 261,3 s | 262,5 s | +0,5% |

Rifatto in un secondo modo (awk sui `mem.tsv` e `squeeze.tsv`): normale 566 MB, compresso 193 MB, risparmio 65,9%.

## Cosa non dimostra

- L'agente è simulato: un agente vero può usare la memoria in modo diverso.
- Sessioni brevi (circa 4 minuti) su una sola macchina.
- zram con lz4, non NVMe; nessuna previsione delle pagine (le pagine tornano solo quando servono).
- Sono programmi Node.js: anche loro hanno un garbage collector, ma durante le attese l'ambiente è fermo e il GC probabilmente non gira (non l'ho verificato). Non dice niente su un programma Java che lavora di continuo, come la NameNode.

## Misura della "pulizia" (12 dicembre 2026)

Domanda (memo `docs/memos/agenti-pulizia-runtime.md`): se all'inizio di ogni attesa si fa pulire ai programmi Node
la loro spazzatura (garbage collection) prima di comprimere, la memoria scende di almeno il 20% (da 193 a ≤154 MB)?

Come:
- `script/gc_hook.cjs` è caricato in ogni programma Node tramite `NODE_OPTIONS`; al segnale SIGUSR2 fa un GC completo
  (`full`) o solo degli oggetti giovani (`minor`) e scrive in `gchook.log` memoria e heap prima e dopo.
- `script/squeeze.py` con `CLEAN=1` manda il segnale all'inizio dell'attesa, solo ai programmi Node che hanno lavorato
  (almeno 0,3 s di CPU) dall'ultima pulizia, poi comprime come prima.
- `script/run_pulizia.sh`: 9 prove alternate (3 solo compressione `n_sq`, 3 pulizia completa `n_clf`, 3 pulizia leggera
  `n_clm`), stessi parametri dell'esperimento 0 (20 turni, attese 5-20 s, seme 7). Dati in `risultati_pulizia/`.

Risultati (`python3 -I lab/exp0-agenti/script/analyze_pulizia.py lab/exp0-agenti/risultati_pulizia`, rifatto con awk:
stessi valori):

| | Memoria durante le attese (RAM + zram) | Tempo di lavoro (20 turni) | Spazzatura tolta dal GC |
|---|---|---|---|
| Solo compressione | 188,0 MB | 13.677 ms | — |
| Pulizia completa + compressione | 190,7 MB (+1,4%) | 12.864 ms (−5,9%) | 89-97 MB in 22-23 pulizie (circa 4 MB l'una) |
| Pulizia leggera + compressione | 187,6 MB (−0,2%) | 13.014 ms (−4,8%) | 7-8 MB in 5-6 pulizie |

Le differenze sono dentro il rumore tra prove dello stesso gruppo (solo compressione: da 184 a 191 MB, da 12.515 a
15.088 ms). **La pulizia non riduce la memoria in questo ambiente.**

Perché (dai log):
- All'inizio dell'attesa nei programmi Node c'è poca spazzatura (circa 4 MB per pulizia): Node la toglie già da solo
  mentre lavora. Quasi tutta la memoria è fatta di oggetti vivi.
- La pulizia completa deve leggere tutti gli oggetti vivi: riporta dalla zram in RAM 12,6-13,1 MB per turno invece di
  6,2-10,7, poi vanno ricompressi.
- Il programma più grande dell'ambiente (il language server di TypeScript 7, circa 270 MB) è scritto in Go: non si può
  far pulire da fuori, e qui non è stato toccato.

Note:
- I tempi di lavoro di oggi (circa 13,7 s) sono più alti di quelli del 10-11 dicembre (9,7 s): la macchina è stata
  riavviata (zram ricreata). Si confrontano solo prove dello stesso giorno.
- Correzione: nella tabella in alto il tempo di lavoro è la somma dei 20 turni di una prova, non il tempo di un turno.
