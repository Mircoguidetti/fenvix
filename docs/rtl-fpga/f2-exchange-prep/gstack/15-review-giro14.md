# Esito: NON PULITO — critici 0, alti 1, medi 1, bassi 3

Revisione gstack `review`, giro 14 (25/12/2026), di `git diff f3597de0..HEAD` (`3c715969`). Il circuito e lo strumento nuovo (`stuck.py`) hanno retto alle prove fatte. L'alto è nei comandi AWS: il limite di 5 minuti messo all'archivio fa perdere risultati che prima si salvavano.

## Cosa ha verificato / cosa NON ha verificato
**Verificato, eseguendo** (cartella di lavoro `/tmp/f2x/r14/gstack-build`, nessun AWS vero):

| Prova | Esito |
| --- | --- |
| `on_machine.sh` di prima e di adesso, con 6, 10 e 20 GB di risultati, tempi e misure ridotti 60 volte | rilievo 1 |
| velocità vera di `tar -czf` qui (macchina carica) | testo 20,7-22,8 MB/s, ridotto 2,8 volte; dati a caso 41,9 MB/s |
| `test_aws.py` machine_archive, machine_brakes, machine_too_much, results_are_not_lost, limits | 5 su 5 (non vedono il rilievo 1) |
| `stuck.py --check`, con 2 processi invece di 4 | `ok: 8 cuts, the widths, the lists`, 3 min 26 s |
| ogni `<=` dei 14 file del circuito che lo strumento non prende | 13 righe, tutte con solo confronti o cicli `for`; le assegnazioni sulle stesse righe risultano prese. Nessun registro scritto con `=` |
| difetto nuovo "agenda: 12 bits" | visto da `code` (2 su 4), non da `l-long` (0 su 4) |
| `stuck.py --programs 1 --part 0/12` | 585 registri, 20.826 bit, 1.736 nella parte 0; fermato da me dopo la preparazione |
| conteggi | 305 difetti (179 + 107 + 19), 24 programmi, 18 modi, 114 difetti nostri, 25 prove AWS: giusti. "28 programmi": rilievo 5 |
| costi | 45,36 / 48,00 / 50,84 €, come nel documento |
| passo `look` del workflow, con un `gh` finto e 7 casi | rilievo 2; senza risposta di GitHub fa partire tutto, bene |

**Verificato leggendo:** tutto il diff, `on_machine.sh`, `limits.sh`, `circuit_faults.py`, `record_replay.py`, parte di `replay.c`, i rapporti 13, 13b e 14 del metodo.

**NON verificato:**
- la prova larga, `not_seen.txt` intero, i segnaposto `@@`: si fanno dopo;
- se una parte di `held` sta nei 340 minuti: non l'ho misurato;
- i 6 nomi nuovi di `not_shown.txt`: letti, non provati;
- `run_faults.py`, gli `--sweep`, `far`, `long`, `--sizes` e il resto del gruppo `replay`: non eseguiti;
- la velocità di compressione su una f2.6xlarge: il numero è di questa macchina;
- secondo modello: Codex non è installato. Non posso lanciare altri agenti: la revisione trasversale l'ho fatta io, quindi non è un parere indipendente.

**Limite già dichiarato, non è un rilievo:** nei registri scritti un pezzo alla volta (`x[]`) il guasto è messo in tutti i pezzi insieme.

## Rilievi

### 1. ALTO: se comprimere i risultati richiede più di 5 minuti, non si salva niente e la macchina si spegne
**Dove:** `lab/rtl-fpga/f2-exchange-prep/aws/on_machine.sh:26`, `:34`, `:47`; per la copia ogni ora `:84`. Introdotto da questo diff: prima `tar` non aveva limite.

**Che cosa succede:** `timeout` ferma `tar` a 5 minuti e `pack` risponde errore. `finish` riprova per un'ora sempre con lo stesso limite, quindi fallisce sempre. Poi la macchina si spegne e il disco si cancella. Il passaggio che lascia fuori i file più grandi non parte mai, perché viene dopo il primo `tar` intero.

**Prova.** Programma `t/pack_probe.py`: usa le funzioni di `test_aws.py`, con un minuto = 1 s e il limite di S3 = 5 GB / 60. Il testo è come un registro di corsa.

| Testo lasciato dalla corsa | Prima (`f3597de0`) | Adesso |
| --- | --- | --- |
| 6 GB | non provato | salvato |
| 10 GB (circa 3,6 GB compressi, dentro la regola dei 5 GB) | `END\|ok\|salvato` | `END\|ok\|non salvato` |
| 20 GB | salvato, 8 file restano fuori con il loro nome | `END\|ok\|non salvato` |

Con 10 e 20 GB adesso su S3 resta solo `STARTED`:
```
FNX|ERRORE|archivio dei risultati non riuscito
FNX|ERRORE|risultati non salvati, riprovo      (e così fino alla fine)
FNX|END|ok|non salvato
```
**Conto:** a 20,7-22,8 MB/s, in 300 s si comprimono 6-7 GB di testo, cioè circa 2,5 GB di archivio. La copia ogni ora ha 180 s, circa 4 GB di testo: oltre, manca anche quella, e nessuna riga lo dice.

**Documenti resi falsi:** `on_machine.sh:8-9` e `RISULTATI.md` §5 ("Se è più grande, i file più grandi restano fuori finché il resto ci sta").

**Perché non è critico:** serve una corsa con molti dati, e il programma delle 20 ore non c'è ancora. Ma si perderebbe una corsa da 45 €.

**Correzione:** per l'archivio finale usare il tempo che resta prima del tetto: `pack "$D/results.tar.gz" $(((CAP_MIN - 5) * MIN_S - $(now)))`. Provata su una copia con 20 GB: `salvato`, 8 file fuori. Il limite di 3 minuti alla copia ogni ora va bene, ma deve scrivere una riga quando la copia salta. Aggiungere a `test_machine_archive` un `tar` finale lento.

### 2. MEDIO: `[only held …]` salta le prove di quel push, e nessun push dopo le recupera
**Dove:** `.github/workflows/f2-exchange-prep.yml`, passo `look` (`aws=no circuit=no held=yes`) e commento in testa.

**Prova** (il passo eseguito con un `gh` finto; file cambiati: `aws/on_machine.sh` e `bench/replay_bench.cpp`):
```
messaggio "x"                       -> aws=yes circuit=yes held=yes
messaggio "x [only held 0 1 2]"     -> aws=no  circuit=no  held=yes  parts=[0, 1, 2]
push dopo, solo tests/not_seen.txt  -> aws=no  circuit=no
```
Ogni push guarda solo i propri file. Quindi la modifica ad `aws/` non passa mai dalle prove AWS su GitHub, e il segno finale è verde. Il commento dice solo che restano per dopo le altre parti di `held`. Le prove AWS si possono lanciare anche qui con `run_tests.py`: per questo è medio.

**Correzione:** se nel push ci sono file che chiedono `aws` o `circuit`, `[only held …]` deve fermarsi con un errore; oppure deve ridurre solo le parti di `held`. In più, scrivere nel commento che va usato solo in un push che non cambia altro.

### 3. BASSO: "never more than 4 machines" non è vero
**Dove:** `.github/workflows/f2-exchange-prep.yml`, commento in testa.
**Prova,** letta dal file: `huge-pages` non ha `needs` e può girare insieme ad `aws`, che ha `max-parallel: 4`. Fanno 5 macchine, e con `[machines 2]` 3. Manca anche `concurrency`, quindi due corse si sommano. È già successo con la versione di prima: le corse 51716233814 e 51716235597, partite a un secondo l'una dall'altra, hanno avuto fino a 15 macchine insieme.
**Correzione:** aggiungere `concurrency: {group: f2-exchange-prep, cancel-in-progress: false}` e `huge-pages` fra i `needs` di `aws` (con `!cancelled()`), oppure correggere il commento.

### 4. BASSO: `stuck.py --part` dice "is right" anche se l'elenco ha righe vecchie
**Dove:** `lab/rtl-fpga/f2-exchange-prep/tests/stuck.py:268-273`; `PIANO.md` prova 8 ("la prova fallisce se l'elenco cambia").
**Prova** (`t/stale.py`, risposte del simulatore sostituite: `x` ha 4 bit, `y` ne ha 2, tutti visti). L'elenco dice `a.sv x: 9-12` e `a.sv y: never written`, tutte e due false:
```
part 0/2 ... not_seen.txt is right for this part   exit 0
part 1/2 ... not_seen.txt is right for this part   exit 0
```
Succede con un registro diventato più stretto, o che prima non era mai scritto. L'errore allunga l'elenco, non lo accorcia, e `--merge` confronta le righe intere, quindi lo vede.
**Correzione:** nella parte 0 segnalare anche i bit oltre la larghezza, e i `never written` o `not held` che non lo sono più.

### 5. BASSO: due numeri sbagliati
- `RISULTATI.md` §3 dice "28 programmi". Le prove `matrix` di `run_tests.py` sono 27, tutte diverse, ed erano 27 anche prima. Il programma aggiunto (`dense 0 2`) è in `circuit_faults.py`; fra le `matrix` c'era già.
- `stuck.py:7` scrive `--programs 23`: i programmi sono 24.

**Correzione:** 27, e 24.

## Pre-Landing Review
5 rilievi: 1 bloccante per gstack (il numero 1, confermato da `gstack-review-precision gate --read-only`), 4 no.

**Gate edits:** none. `gstack-gate-diff f3597de0` ha letto 17 pezzi su 17.
- `[skip ci]` nel commit `90b9a9aa`: lo dice il titolo, è lavoro a metà.
- `moved.py` tolto da GitHub: sostituito da `stuck.py`, come scritto nel piano.
- `not_shown.txt`: 6 nomi aggiunti e 3 tolti. Il motivo è scritto; lo può confermare solo la prova larga.
