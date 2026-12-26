# Esito: PULITO — critici 0, alti 0, medi 0, bassi 2

Revisione gstack `review`, giro 18 (25/12/2026), di `git diff 7fd642b3..HEAD` (`34550287`) su `lab`, `.github` e `RISULTATI.md`. I rilievi del giro 17 sono risolti tutti e l'errore di `stuck.py` su GitHub è corretto. Restano due frasi non vere.

## Cosa ha verificato / cosa NON ha verificato
**Verificato, eseguendo** (AWS solo finto; prove e copie in `/tmp/f2x/r18-gstack-work`):

| Prova | Esito |
| --- | --- |
| `test_aws.py pack machine_archive machine_too_much results_are_not_lost` | 4 su 4 |
| `run_faults.py 93 94 115` | 3 visti su 3; il 115 (`hourly` → `last`) lo vede `test_machine_archive` |
| testo da cambiare dei 115 difetti | in ognuno c'è una volta sola |
| difetti che usano le prove AWS (37-82, 93-100, 115) | tutti coperti dalle parti del workflow |
| `grow.sh`: `zip` e `pack` veri, `tar` vero, `trace.bin` da 900 e poi 1.200 kB, limite 1 MB | la copia di ogni ora si salta, e su S3 resta quella con `trace.bin`; l'ultimo archivio parte senza il file e lo scrive in `left-out.txt` |
| banco di prima (tolta la riga `strict = false`) con `r.s_ready` e `b.s_ready` a 0 | rifatto l'errore di GitHub: `cycle 5: bus \| ... RREADY or BREADY low`, nel costruttore |
| banco di adesso, stessi bit | visti tutti e due dalla ripetizione; il circuito giusto fa 6 giri su 6 |
| `stuck.py --check` | `ok: 11 cuts, the widths, the lists`, 2 min 39 s a macchina occupata |

**Verificato leggendo:** tutto il diff, `on_machine.sh`, i rami di `collect.sh` che scaricano i risultati, `replay_bench.cpp`, `stuck.py`, `Replay` e `library` di `record_replay.py`, il workflow.

**NON verificato:**
- le altre 22 prove AWS, gli `--sweep`, gli altri 112 difetti: non eseguiti. Quindi "26 prove, 0 fallite" e "115 visti" non li ho rifatti interi;
- la lista intera di `stuck.py` (12 parti), `circuit_faults.py`, il workflow su GitHub;
- AWS vero, la velocità su una f2.6xlarge, la scala vera di 5 GB;
- i segnaposto `@@` e `not_seen.txt`, che non c'è ancora;
- secondo modello: Codex non è installato. Non posso lanciare altri agenti: la lettura trasversale l'ho fatta io, quindi non è un parere indipendente.

## I rilievi a cui risponde

| Rilievo del giro 17 | Adesso |
| --- | --- |
| medio (tutti e due i revisori): la copia di ogni ora oltre i 5 GB cancella quella migliore | risolto: `on_machine.sh:39`, provato con `grow.sh` e `test_pack` |
| basso: senza `DONE`, "ci sono TUTTI" con file rimasti fuori | risolto: messaggio cambiato e avviso, provato. La copia parziale adesso ha tutto o non c'è, quindi lì l'avviso non serve |
| basso: intestazione di `on_machine.sh` | risolto |
| basso: "every case" erano 12 su 16 | risolto: la tabella ha le 16 combinazioni |
| basso: nessuna prova sulla chiamata con `hourly` | risolto: `test_machine_archive` e difetto 115 |
| GitHub: `stuck.py` finiva con un errore nel costruttore di `Replay` | risolto da `replay_bench.cpp:48` |

## Rilievi

### 1. BASSO: i tre tagli nuovi non fermano il circuito "prima che la ripetizione cominci", e il ramo nuovo in `stuck.py` non serve
**Dove:** `lab/rtl-fpga/f2-exchange-prep/tests/stuck.py:307` ("the last three stop the circuit before the replay begins"), `:121-126`; titolo del commit `34550287`.

**Prova** (`dbg.py`, programma `early`, codice di adesso): il costruttore finisce bene per tutti e tre, e si fermano dentro `many`:
```
r.s_ready              MANY round 0, replay: nothing moves: FPGA 1 waits for 1 of 1 lots of Vcycle 2
b.s_ready              MANY round 0, replay: nothing moves: FPGA 1 waits for 1 of 1 lots of Vcycle 4
{h_ack,b_ack,a_ack} 2  MANY round 0, load: see the board | cycle 4164: host port: no answer
```
I primi due si fermano a ripetizione iniziata. Il terzo si ferma al caricamento del primo giro, e così faceva anche con il banco di prima (`dbg_old.py`, stessa riga). A fermare i primi due al ciclo 5 era l'arbitro del bus, non il circuito.

Il ramo `if 'host port: no answer' in str(e): return True` non può scattare. Quel messaggio nasce solo in `port()`, che chiamano `load`, `start` e `check` (`replay_bench.cpp:114-138`), mai il costruttore, `r_recording` o `r_image`.

**Danno:** nessun risultato sbagliato, perché ogni altro errore viene rilanciato. Il commento però spiega male che cosa si prova.

**Correzione:** togliere il `try` attorno a `rr.Replay(...)` e scrivere, per esempio: "the first two of the last three broke a rule of the bus at the first cycle, which only the referee sees; with the third the cores cannot be loaded".

### 2. BASSO: `results/tests.txt` è di un codice più vecchio di quello che `RISULTATI.md` descrive
**Dove:** `lab/rtl-fpga/f2-exchange-prep/results/tests.txt:11`; `RISULTATI.md`, paragrafo 3: "Righe stampate: `…/results/`" e "26 prove, 0 fallite".

**Prova:**
```
tests.txt:11   the AWS commands and the brakes on the fake AWS: 25 tests, 0 failed
prove in test_aws.py:   cfb1ab14 25    7fd642b3 26    HEAD 26
```
Il file entra con `34550287`, ma viene da una corsa fatta prima di `test_pack`: la prova sulla correzione di questo commit non c'è dentro. `RISULTATI.md:3` dice che mancano le prove intere finali, ma non che il file salvato è di un codice precedente.

**Correzione:** rifare `run_tests.py` sul codice finale prima di chiudere, oppure scrivere accanto al link di quale commit sono le righe.

## Risposte alle domande
- **Ogni rilievo è risolto?** Sì.
- **Una correzione porta un errore nuovo?** Non ne ho trovati. Un programma sempre oltre i 5 GB non ha più nessuna copia di ogni ora: è dichiarato in `RISULTATI.md` e nell'intestazione di `on_machine.sh`.
- **Commenti e `RISULTATI.md` sono veri?** Sì, tranne le frasi dei rilievi 1 e 2.

## Pre-Landing Review
Pre-Landing Review: 2 issues (0 critical, 2 informational). `gstack-review-precision gate` non serviva: nessun critico.

- [INFORMATIONAL] (9/10) `lab/rtl-fpga/f2-exchange-prep/tests/stuck.py:307` - commento falso, ramo che non può scattare
- [INFORMATIONAL] (9/10) `lab/rtl-fpga/f2-exchange-prep/results/tests.txt:11` - righe di un codice precedente

**Gate edits:** none da correggere. `gstack-gate-diff 7fd642b3` elenca 7 punti, tutti giustificati: in `test_pack` i due casi `big` di ogni ora passano da 1 a 0 perché è la regola nuova; il testo atteso di `collect.sh` segue il messaggio nuovo; il resto aggiunge controlli. L'arbitro del bus spento dal primo ciclo in `stuck.py` lo era già subito dopo il costruttore.
