# Codice, rilettura delle correzioni del giro 2: revisore nuovo con la skill gstack `review` (28/12/2026)

# Codice, giro 3: ultime correzioni (`round2..34ac3d05`), skill gstack `review` e lettura da revisore nuovo

**CRITICO 0, ALTO 0, MEDIO 0, BASSO 3. Verdetto: PULITO** (zero critici e zero alti provati).
Pre-Landing Review: 3 issues (0 critical, 3 informational), tutti `open` (sola lettura). Gate edits: none: `same5.py` è nuovo e nessun controllo esistente è stato allentato.

## Rilievi provati

### 1. BASSO: `same5.py:72` dà RIGHT anche se cambia l'esito di un rifiuto su `isa`, non solo il testo
- L'intestazione dice "only the text that refuses an `isa` may be another". La condizione però chiede solo che nessuno dei due sia `good`: `wrong` contro `unsuitable` passa.
- Prova: in una copia, `runtime-host/src/program.c`, il rifiuto "isa %u: 4 is needed..." da `INVALID` (wrong) a `FNXRT_EUNSUITABLE`. `same5.py OLD --programs 200`: "7 refusals with another text on `isa`", **RIGHT**, uscita 0. Lo stesso cambio su un rifiuto diverso (la tabella LUT) dà WRONG.
- Effetto: oggi nessuno. Nei 7 casi che ho aperto l'esito è `wrong` prima e dopo, e nel codice è `INVALID` in tutte e due le versioni. Rimedio: chiedere anche `x[3] == y[3]`.

### 2. BASSO: "stesso ordine" è controllato dentro ogni FPGA, non fra le FPGA
- `loader.ours(order=...)` tiene una lista per FPGA; quale FPGA è scritta prima non è registrato. `RISULTATI.md:5` e `:24` e l'intestazione di `same5.py` dicono "stesso ordine" senza questo limite.
- Prova: in una copia, `host-v4/src/backend.c:72`, ciclo delle FPGA al contrario (`for (f = p->F; f-- > 0;)`). `same5.py --programs 200`: 34.002.752 parole "in the same order", **RIGHT**.
- Effetto: la frase resta vera, perché `backend.c` non è toccato da `base..HEAD`. Rimedio: scrivere "nello stesso ordine in ogni FPGA".

### 3. BASSO: i numeri di `same5.py` in `RISULTATI.md:24` non si possono rifare da quello che è scritto
- "7.200 programmi, 2.033 caricati (1.692 con la corsia), 104,8 milioni di parole" coincide con `same5.log`, ma né il documento né il registro dicono il comando. Il comando del README e la riga `same` di `memories.sh` usano i valori di partenza, 400 circuiti, cioè 4.800 programmi.
- Prova: 60 circuiti danno 720 programmi, 200 ne danno 2.400, 600 ne danno 7.200. Con `--programs 600`: `--first 0` dà 2.002 caricati e 97,3 milioni; `1000` dà 1.951 e 99,0; `10000` dà 1.943 e 102,0. Nessuno è quello del documento. Tutti RIGHT.
- Effetto: la conclusione è confermata, i numeri esatti no. Rimedio: scrivere `--programs` e `--first`.

## `same5.py`: fallisce davvero?
Errori messi da me in una copia, libreria ricompilata ogni volta:

| Errore | Esito |
| --- | --- |
| nessuno | RIGHT |
| ordine: controllo prima del programma | WRONG |
| una parola: lunghezza di un posto della corsia | WRONG |
| un bit di un registro, solo sull'FPGA 7 | WRONG |
| una parola scritta due volte | WRONG |
| testo di un avviso; testo di un rifiuto; esito di un rifiuto non su `isa` | WRONG, WRONG, WRONG |
| programmi buoni rifiutati con un testo che contiene "isa " | WRONG |
| esito del rifiuto su `isa` | **RIGHT** (rilievo 1) |
| FPGA caricate al contrario | **RIGHT** (rilievo 2) |

Le due librerie sono davvero diverse: i sorgenti di `scratch/old` sono quelli di `base`, i testi su `isa` cambiano. Se un processo muore, o non ci sono programmi, dà WRONG (visto).

## Frasi e numeri cambiati
- **Tornano:** 70,6 + 104,8 = 175,4 milioni; 2.132 caricati; 14 + 27 = 41 testi; 341 + 1.692 = 2.033; 34 cambi sulle righe toccate e 29 fissi (ricontati), 61 visti, 1 fermato dal tempo (`state.c:447`, non toccata), 1 che non cambia niente; i due testi "isa 5"; le tre righe superate negli altri documenti; giro 2 con 8 bassi (3 e 5).
- **`--lie`:** cambia le parole date a `fnxrt_image`, come dice ora la riga 5.
- **README, dove siamo meno severi:** rifatto. `format`, `lsb`, `start`, `end`, `sha256` mancanti o strani, e una chiave sconosciuta: Python rifiuta, il C carica. Nota, non un rilievo: un `path` che non è un testo è rifiutato anche dal C, quindi "legge le parole e basta" è un poco largo; il README non mette `path` nell'elenco.
- **Rapporti 05 e 06:** uguali agli originali, più titolo e paragrafo finale.

## Workflow e `memories.sh`
- Un gruppo solo senza `cancel-in-progress`: un secondo avvio aspetta il primo. `part` aspetta `tools`, `max-parallel: 4`: al più 4 macchine, anche fra due avvii. È letto, non provato su GitHub.
- Solo il ramo `claude/project-thread-08j99f` e solo se cambia `memories.txt`; `contents: read`, nessun segreto, `persist-credentials: false`, `ubuntu-24.04`.
- `memories.sh`: `bash -n` giusto. I passi di `same` rifatti a mano (`build_tree.py --at cb017864 --base`, compilazione, `same.py`, `same5.py`): RIGHT e RIGHT. Con `set -e` un errore di `same.py` ferma prima di `same5.py`, quindi non si nasconde. La riga `same` con `same5.py` non è ancora girata su GitHub.

## Non fatto
- Nessuna prova lunga rifatta (letti i registri). `memories.sh same` non lanciato intero: usa 4 processi, il mio limite era 3.
- gstack: niente `skill-start`, `review-log`, telemetria. `gstack-review-precision gate` non serve con zero critici. Passaggio cross-cutting e secondo modello non avviati: niente in queste correzioni fa un danno che non si annulla.

## Che cosa si è fatto dei rilievi
Tutti e tre corretti: `same5.py` vuole lo stesso esito anche per i rifiuti di `isa`, "in ogni FPGA" è scritto, i comandi sono nella tabella. Prova: il guasto del rilievo 1, che prima passava, ora dà WRONG.
