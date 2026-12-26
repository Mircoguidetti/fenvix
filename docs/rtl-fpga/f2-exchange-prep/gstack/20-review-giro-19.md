# Esito: PULITO — critici 0, alti 0, medi 2, bassi 2

Revisione gstack `review`, giro 19 (26/12/2026), di `git diff 34550287..HEAD` (`448f7516`) su `lab/rtl-fpga/f2-exchange-prep`, `docs/rtl-fpga/f2-exchange-prep` e il workflow. "Pulito" vuol dire zero critici e zero alti. **I due medi vanno però sistemati prima di unire:** il primo rompe una prova che oggi su `claude/agenti` passa.

## Cosa ha verificato / cosa NON ha verificato
**Verificato, eseguendo** (AWS solo finto; copie e prove in `/tmp/f2x/r19-gstack-work`):

| Prova | Esito |
| --- | --- |
| `test_aws.py pack pack_nothing_out machine_too_much machine_archive` | 4 su 4 |
| `stuck.py --check`, dopo l'unione | `ok: 11 cuts, the widths, the lists`, 3 min 9 s |
| `not_seen.txt` contro i registri del circuito dopo l'unione | tutti i nomi ci sono ancora: 566 voci più 4 non tenute |
| `not_seen.txt` contro le 10 parti `held` su GitHub (1-4 e 6-11) | i loro 5.578 bit non visti sono tutti nell'elenco |
| numeri di `RISULTATI.md` sull'elenco | tornano: 6.693 su 20.191; 2.291 mai a 1 (dai 12 log); 2.283 / 1.371 / 951 / 961 / 1.127; 11 mai scritte; 4 non tenute |
| parti `circuit` 0-18 | 290 difetti: 188 visti, 101 innocui e dichiarati, 1 `STALE`, 0 `HOLE`, 0 `UNDECLARED`. Lo `STALE` è quello tolto da `not_shown.txt` |
| testo da cambiare dei 305 difetti, dopo l'unione | c'è una volta sola in tutti |
| unione in `claude/agenti` | `9426094b`, la sua cima quando ho guardato, è già dentro HEAD: nessun conflitto |
| `small-cl`, che usa i nostri programmi | `record.py`: 27 registrazioni su 27. `code` e `host`, due FPGA ciascuno: 24 giri su 24 |
| `small-cl`, `pack.py --check` e caso `archives` di `test_payload.py`, prima e dopo | prima passano, dopo no: rilievo 1 |
| `check_paths.py`; chiavi e segreti nel diff | 0 errori; niente |

**Verificato leggendo:** il diff del codice, `on_machine.sh`, `stuck.py`, `circuit_faults.py`, il workflow, `PASSAGGIO.md`, `RISULTATI.md`, `README.md`, i cambi di `core-v4` arrivati con l'unione.

**NON verificato:**
- la parte `circuit` 19 e i tre segnaposto `@@BROKEN@@`, `@@HOLES@@`, `@@HARMLESS@@`;
- le parti `held` 0 e 5 rifatte qui: i loro log non sono nella cartella che ho ricevuto. So solo che i 1.115 bit che mancano alle altre dieci sono in linea con quelle (559 nella 1, 555 nella 11);
- `run_tests.py`, `run_faults.py` e gli `--sweep` interi: ho letto le righe salvate, non li ho rifatti;
- le altre prove di `small-cl` (`on_the_circuit.py`, `test_commands.py`, gli altri 10 casi di `test_payload.py`);
- la frase di `PASSAGGIO.md` su `[skip ci]` e i commit di merge;
- AWS vero e una FPGA vera;
- secondo modello: Codex non è installato. Non posso lanciare altri agenti: la lettura trasversale l'ho fatta io, quindi non è un parere indipendente. Non ho lanciato `gstack-skill-start` né registrato il giro con `gstack-review-log`.

## Rilievi

### 1. MEDIO: dopo l'unione una prova di `small-cl`, che oggi passa, fallisce
**Dove:** `lab/rtl-fpga/f2-exchange-prep/host/replay.h:106`; se ne accorge `lab/rtl-fpga/small-cl/tests/test_payload.py:163`.

**Prova,** stesso comando sulla cima di `claude/agenti` (`9426094b`) e su HEAD:
```
python3 aws/pack.py --check
  9426094b   small-sources.tar.xz: 39520 bytes                                       rc=0
  HEAD       DIFFERENT: small-sources.tar.xz / small-sources.tar.xz: 39536 bytes     rc=1
test_payload.py, caso archives
  9426094b   OK
  HEAD       AssertionError DIFFERENT: small-sources.tar.xz
```
L'archivio di `small-cl` contiene una copia dei nostri file `host/`. L'unica differenza è il commento di `check` in `replay.h` ("has counted its Vcycles (register 5)"), cambiato da `90b9a9aa`: è prima di `34550287`, ma su `claude/agenti` arriva con questa unione.

Cambia anche l'archivio delle registrazioni: `early` è diverso e mancano `code`, `host` e `dense 0` (84 file nell'archivio, 99 rifatti). Questo `small-cl/PASSAGGIO.md` §3 lo prevede già: "Quando chiude: … `record.py` … `pack.py`". I nostri documenti non lo dicono.

**Danno:** nessun risultato sbagliato, perché la differenza è un commento. Ma la prova diventa rossa, e `pack.py --check` è uno dei controlli che `RISULTATI-Q2.md:74` vuole verdi prima della sintesi a pagamento.
**Voto:** la regola di gstack tratta come bloccante un difetto che fa fallire una prova. Do MEDIO perché il comportamento del codice non cambia e il controllo si ferma dalla parte sicura.

**Correzione:** rimettere per ora il commento di prima in `replay.h`, che è l'unico file diverso, oppure avvisare chi segue `small-cl` di rifare `pack.py` insieme all'unione. In tutti e due i casi, scrivere in `PASSAGGIO.md` §2 che `small-cl` copia `host/` e usa `PROGRAMS`, quindi va aggiornato.

### 2. MEDIO: `RISULTATI.md` dice che il lavoro non è chiuso, `PASSAGGIO.md` dice che è finito
**Dove:** `docs/rtl-fpga/f2-exchange-prep/RISULTATI.md:3`, contro `PASSAGGIO.md:5`.

**Prova:**
```
PASSAGGIO.md:5   Il lavoro è finito (26/12/2026). Lo stato e i numeri sono in RISULTATI.md.
RISULTATI.md:3   Lavoro non ancora chiuso (25/12/2026). … mancano la prova larga su GitHub, il giro 14 e le prove intere finali.
```
La stessa `RISULTATI.md` riporta i giri 14-18 e le prove intere (27 e 214). Chi parte da `PASSAGGIO.md` viene mandato proprio a quella riga. La riga 3 non è uno dei tre segnaposto da riempire, quindi può restare così.

Stesso problema, più piccolo, in `PIANO-metodo.md:5`: dà ancora come non verificate la durata della prova e l'efficacia del metodo ("lo dirà il giro 14").

**Correzione:** riscrivere la riga 3 insieme ai segnaposto, con il giro 19, e aggiornare l'intestazione di `PIANO-metodo.md`.

### 3. BASSO: le righe stampate delle due prove più lunghe non sono nel repository, e non è scritto su quale codice sono state fatte
**Dove:** `RISULTATI.md`, paragrafo 3: "Righe stampate: `lab/rtl-fpga/f2-exchange-prep/results/`"; paragrafo 7, "Le parti 1-4 e 6-11…".

**Prova:** in `results/` ci sono solo `tests.txt` e `faults.txt` (i 115 difetti nel nostro codice). Nessuna riga dei 305 difetti del circuito, né delle parti `held`. Delle parti 0 e 5, rifatte qui, non esiste nemmeno il log su GitHub. La corsa 51805479202 è del commit `cfb1ab14` (`gh api …/runs/51805479202`), che `RISULTATI.md` e `PASSAGGIO.md` non citano. Dopo quel commit l'unione ha cambiato `fnx4_core.sv`, `fnx4_macchina.sv` e il caricatore.

**Danno:** i risultati reggono: i nomi dei registri sono gli stessi, i 305 testi ci sono ancora, `--check` passa. Ma chi ha solo il repository non può ricontrollarli.

**Correzione:** salvare in `results/` le righe finali delle 20 parti `circuit` e delle 12 `held`, e scrivere commit della corsa e perché vale dopo l'unione.

### 4. BASSO: la durata di `run_tests.py` in `PASSAGGIO.md` è di una corsa precedente
**Dove:** `PASSAGGIO.md`, paragrafo 3: "`run_tests.py` intero, 26 minuti con 4 processi".

**Prova:** `results/tests.txt` di HEAD dice `ALL PASSED in 1768 s with 4 processes`, cioè 29 minuti e mezzo. I 26 minuti sono i 1.550 s del file di prima (`3f9ab845`).

**Correzione:** scrivere "circa mezz'ora".

## Risposte alle domande
- **Una correzione porta un errore nuovo?** No, nelle correzioni di questo giro. In `on_machine.sh` l'avviso "restano fuori 0 file" non esce più e il vero avviso esce ancora (`test_machine_too_much`). In `stuck.py` il `try` tolto non serviva: i tre tagli che bloccano il circuito si vedono ancora.
- **I documenti sono veri e completi per chi parte da `PASSAGGIO.md`?** I numeri che ho rifatto sono veri. Non lo sono la riga 3 di `RISULTATI.md` e la durata; mancano le righe stampate e il legame con `small-cl`.
- **Si può unire in `claude/agenti` senza rompere niente?** Senza conflitti sì; senza rompere niente no, finché resta il rilievo 1.

## Pre-Landing Review
Pre-Landing Review: 4 issues (0 critical, 4 informational)

- [INFORMATIONAL] (10/10) `lab/rtl-fpga/f2-exchange-prep/host/replay.h:106` - la prova `archives` di `small-cl` diventa rossa
- [INFORMATIONAL] (10/10) `docs/rtl-fpga/f2-exchange-prep/RISULTATI.md:3` - stato falso, contraddice `PASSAGGIO.md:5`
- [INFORMATIONAL] (9/10) `docs/rtl-fpga/f2-exchange-prep/RISULTATI.md` §3 - righe stampate e commit mancanti
- [INFORMATIONAL] (9/10) `docs/rtl-fpga/f2-exchange-prep/PASSAGGIO.md` §3 - durata vecchia

**Gate edits:** none da correggere nei file di questa revisione, letti a mano: una riga esce da `not_shown.txt` perché quel difetto adesso si vede (la prova diventa più severa), e in `stuck.py` un errore dello strumento ora lo ferma. `gstack-gate-diff` ha letto solo 17 punti su 332, quasi tutti di altri lavori arrivati con l'unione: per quelli non dico niente.
