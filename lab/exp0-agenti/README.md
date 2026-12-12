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
- Il progetto TypeScript usato (`repo/`, 595 MB) non è copiato qui: è date-fns 4.4.0
  (`https://github.com/date-fns/date-fns.git`, commit `a9739fb3e5384a810e90d7376446f6d84ecc5029`), con le dipendenze
  installate (pnpm); il language server è TypeScript 7.0.2 (`tsc --lsp`, scritto in Go).
- Preparare la zram (da rifare dopo ogni riavvio della macchina), da root:
  `D=$(cat /sys/class/zram-control/hot_add); echo lz4 > /sys/block/zram$D/comp_algorithm; echo 4G > /sys/block/zram$D/disksize; mkswap /dev/zram$D; swapon -p 100 /dev/zram$D; echo $D > lab/exp0-agenti/zram.dev`
  (`run.sh` legge il numero del dispositivo da `zram.dev` nella cartella dell'esperimento).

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
- `script/run_pulizia.sh` (fatto con `script/agent_v1.mjs`, `script/lsp_keeper_v1.mjs` e `script/squeeze_pulizia.py`; per rifarlo uguale rimettere quelle versioni al posto di `agent.mjs`, `lsp_keeper.mjs` e `squeeze.py`): 9 prove alternate (3 solo compressione `n_sq`, 3 pulizia completa `n_clf`, 3 pulizia leggera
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

## Misura del "ricalcolo" (12 dicembre 2026)

Idea (memo `docs/memos/agenti-ricalcolo.md`): invece di conservare la memoria dei programmi che si possono ricostruire
dai file su disco (language server e test watcher), comprimendola come fanno i concorrenti, si spengono durante l'attesa
del modello e si riaccendono quando il modello annuncia un tool che li usa. Si paga con CPU, che sui server degli agenti
è quasi tutta ferma (Ambar, arXiv 2611.35212: "more than 90% of CPU cores remain idle").

Come:
- `script/agent.mjs` (nuova versione; la vecchia è `script/agent_v1.mjs`, usata dall'esperimento 0 e dalla misura della
  pulizia): sceglie il tool del turno successivo prima dell'attesa e scrive l'evento `soon` 1,5 s prima della fine
  dell'attesa (`SOON_LEAD_MS`). Sta al posto del segnale che arriva leggendo la risposta del modello mentre viene scritta.
  **Il valore di 1,5 s è un'ipotesi, non misurata su un modello vero.**
- `script/lsp_keeper.mjs` (nuova versione; la vecchia è `script/lsp_keeper_v1.mjs`): il language server si può spegnere
  (`stop`) e riaccendere (`start`); alla riaccensione apre subito un file (`LSP_WARM_FILE`) per caricare il progetto.
  Se l'agente lo chiama da spento, si riaccende da solo.
- `script/squeeze.py` con `RECOMPUTE=1`: quando l'agente aspetta e i programmi sono quieti, spegne language server e
  watcher, poi comprime il resto come prima. All'evento `soon` riaccende solo quello che serve al tool annunciato
  (`lsp` → language server, `edit+test` → watcher). Con `WATCH_STANDALONE=1` il watcher riparte senza rifare tutti i
  test (`vitest watch --standalone`). `SOON_WAKE=1` toglie il limite di memoria all'evento `soon` (usato in tutte le
  prove compresse, per confrontare alla pari).
- `script/run.sh` misura anche la CPU di tutta la sandbox (cgroup cpuacct, `cpu.txt`).
- Due giri da 9 prove alternate (3 per tipo), stessi parametri dell'esperimento 0 (20 turni, attese 5-20 s, seme 7):
  `script/run_ricalcolo.sh` (versione 1: language server riacceso freddo, watcher che rifà tutti i test) e
  `script/run_ricalcolo2.sh` (versione 2: language server scaldato, watcher `--standalone`). Dati in `risultati_ricalcolo/`.

Risultati (`GRUPPI="r2_base r2_sq r2_rc" python3 -I lab/exp0-agenti/script/analyze_ricalcolo.py lab/exp0-agenti/risultati_ricalcolo`,
senza `GRUPPI` per la versione 1; memoria, lavoro e CPU rifatti con `script/verifica_awk.sh`: stessi valori. La colonna
"Risposta language server" viene solo da `analyze_ricalcolo.py`, senza secondo modo):

| | Memoria durante le attese (RAM + zram) | Lavoro (20 turni) | CPU della sandbox | Risposta language server (mediana) |
|---|---|---|---|---|
| Nessun prodotto (v2) | 377,6 MB | 12.529 ms | 44,5 s | 5 ms |
| Solo compressione (v2) | 181,3 MB (−52,0%) | 12.070 ms (−3,7%) | 44,9 s (+1,0%) | 27 ms |
| **Ricalcolo + compressione (v2)** | **81,2 MB (−78,5%)** | 12.502 ms (−0,2%) | 60,4 s (+35,7%) | 2 ms |
| Nessun prodotto (v1, suo giro) | 384,7 MB | 12.276 ms | 43,3 s | 6 ms |
| Solo compressione (v1) | 180,9 MB (−53,0%) | 12.748 ms (+3,8%) | 46,8 s (+8,1%) | 28 ms |
| Ricalcolo + compressione (v1) | 120,7 MB (−68,6%) | 12.924 ms (+5,3%) | 106,8 s (+146,8%) | 569 ms |

Le percentuali di ogni giro sono rispetto al "nessun prodotto" dello stesso giro.

- Versione 2 rispetto alla sola compressione: **−55,2% di memoria** nelle attese (v1: −33,3%).
- Il tempo di lavoro non cambia oltre il rumore tra prove dello stesso gruppo (nessun prodotto: da 11.837 a 12.891 ms).
- Il costo è CPU: +15,9 s in una prova di circa 260 s (60,4 − 44,5), cioè in media circa 0,06 core in più.

Controlli fatti perché il risultato è grande:
- Le risposte del language server sono abbinate alla loro richiesta (`lsp.log`: `want` → `response` con id successivo
  allo scaldamento): 1-2 ms sono veri.
- Nessun programma è morto per errore: in `lsp.log` le uscite (`server exit null`) seguono tutte uno `stopped` voluto.

Cosa **non** dimostra (da fare, sono mesi di lavoro):
- L'ambiente l'abbiamo costruito noi: agente simulato, progetto piccolo (date-fns), e i programmi da spegnere li abbiamo
  scelti noi. In sandbox vere la parte ricostruibile può essere molto più piccola: Ambar misura che nei container "the
  task's own processes hold only 2.5–6% of the memory" e il resto è ambiente (40-46%), harness dell'agente (28%),
  piattaforma (24-27%).
- Ricostruire costa poco perché il progetto è piccolo (language server inizializzato in circa 0,5 s secondo `lsp.log`,
  prima risposta a freddo in circa 0,6 s nelle prove senza prodotto, watcher `--standalone` in circa 0,9 s). Su un monorepo grande può costare molto di più.
- Il confronto è con la compressione semplice, non con la versione migliore dei concorrenti (previsione delle pagine di
  Ambar, codec di AgentZip), né con lo spegnimento a timer dei language server già usato da strumenti come aft.
- Nelle prove senza prodotto la prima richiesta al language server lo trova freddo (circa 600 ms), perché nessuno lo
  scalda all'avvio: il confronto sui tempi di risposta ci favorisce.
- L'annuncio del tool 1,5 s prima è un'ipotesi.
- L'annuncio è sempre giusto: l'agente simulato sceglie il tool prima dell'attesa, quindi la previsione è esatta per
  costruzione. Con un modello vero può sbagliare.
- La riaccensione "di emergenza" (programma chiamato mentre è spento) non è mai scattata: riaccensioni all'annuncio 9 per
  prova in v2 e 8 in v1, all'inizio del tool 0 in ogni prova. Non è provata.
- Il tempo di lavoro non contiene l'attesa del language server: il tool `lsp` dell'agente manda la richiesta e non
  aspetta la risposta. Il tempo di risposta è misurato a parte (colonna "Risposta language server"), su sole 3 richieste
  per prova.
- La versione 2 cambia due cose insieme (language server scaldato e watcher `--standalone`): il guadagno non si può
  dividere tra le due.

Attenzione ai confronti tra giorni diversi:
- La "memoria durante le attese" è `memory.usage` del cgroup, che comprende la cache dei file. Nell'esperimento 0 del
  10-11 dicembre la cache dei file pesava circa 164 MB nelle attese (`risultati/base1/mem.tsv`); nelle prove del 12
  dicembre circa 1 MB (`risultati_ricalcolo/r2_base1/mem.tsv`). Per questo "nessun prodotto" vale 566 MB allora e
  378-385 MB oggi. Il motivo non è verificato: ipotesi, la cache viene addebitata al primo cgroup che legge i file, e il
  12 dicembre i file erano già stati letti dalle prove di controllo. **Si confrontano solo prove dello stesso giro.**
- Unità: in tutti gli script di questo esperimento "MB" vuol dire MiB (divisione per 1048576).

## Come rifare le misure da zero

Serve una macchina Linux con root, cgroup **v1** con i controller `memory` e `cpuacct` montati in `/sys/fs/cgroup/`, e
il modulo zram. Usati il 12 dicembre: kernel 6.18.44, 4 CPU, 15 GB di RAM, Node 22.23.5, Python 3.13.18, pnpm 9.15.0.

1. Progetto di prova in `lab/exp0-agenti/repo/` (non nel repo, 595 MB con le dipendenze):
   `git clone https://github.com/date-fns/date-fns.git lab/exp0-agenti/repo`,
   `git -C lab/exp0-agenti/repo checkout a9739fb3e5384a810e90d7376446f6d84ecc5029`, poi `pnpm install` nella cartella.
   date-fns a quel commit dipende già da TypeScript 7.0.2 (il language server `tsc --lsp`) e da vitest 5.0.1.
   Il comando `pnpm install` è ricostruito, non copiato dalla sessione che ha preparato il progetto [non verificato].
2. `npm install` in `lab/exp0-agenti/script/` (installa `typescript`, usato dall'agente simulato).
3. zram come scritto sopra in "Come" (da rifare dopo ogni riavvio).
4. Prima del giro, una prova di controllo corta che legga tutti i file del progetto (per esempio
   `MODE=squeeze bash lab/exp0-agenti/script/run.sh controllo 3 6 8`), così la cache dei file non viene addebitata alla
   prima prova vera (vedi "Attenzione ai confronti"). Versioni non bloccate: `script/package.json` chiede
   `typescript ^5.9.3` senza lockfile; TypeScript 7.0.2 e vitest 5.0.1 vengono da date-fns al commit indicato
   [non verificato su una macchina pulita].
5. Un giro: `bash lab/exp0-agenti/script/run_ricalcolo2.sh` (circa 43 minuti). Le prove finiscono in
   `lab/exp0-agenti/runs/`; per l'analisi copiarle in una cartella e passarla ad `analyze_ricalcolo.py`.
6. Controllo in un secondo modo: `bash lab/exp0-agenti/script/verifica_awk.sh`.
