# Esito: PULITO — critici 0, alti 0, medi 0, bassi 6

Revisore esterno, `git diff cfb1ab14..HEAD` (`34550287`). Copia `/tmp/f2x/r18-ext`, prove in `/tmp/f2x/r18-ext-work`. AWS solo finto.

## Cosa ha verificato / cosa NON ha verificato

**Verificato, eseguendo:**
- `stuck.py --check`: `ok: 11 cuts, the widths, the lists`, rc 0 (compilato da zero);
- la correzione `strict = false` serve: tolta, i due bit `s_ready` di `exchange_skid` fanno finire lo strumento (`cycle 5: bus | RREADY or BREADY low`); con la correzione danno "seen";
- **il costruttore, `r_recording` e `r_image` non danno più errori per colpa del circuito**: 547 registri scritti, tenuti a 0 uno alla volta con tutti i loro bit, programma `early` 0: 0 errori;
- 185 domande su un bit solo (dei file che vengono prima nell'elenco) e 72 dei 107 registri di `exchange_*`, `fnxs_exchange` e `fnx4_macchina` tenuti interi: per i 72 ho letto un motivo di arresto per ogni tipo, e viene dal circuito; delle prime 185 (70 viste) ho letto un solo motivo, le altre 69 le ho solo contate come arresti di `r_many`. Due dei 72 registri fanno cadere il simulatore (rilievo 3);
- `test_aws.py pack results_are_not_lost machine_too_much`: 3 su 3. `run_faults.py 115`: visto, da `test_machine_archive`;
- `pack` vero con `tar` vero e una registrazione che cresce oltre il limite: la copia di ogni ora si salta (rc 1) e quella buona non si tocca. Il rilievo medio del giro 17 è risolto;
- 26 prove e 115 difetti: contati nei file, tornano.

**Verificato, leggendo:**
- la macchina non resta accesa oltre il tetto: ogni `tar` ha un limite, l'archivio finale finisce entro `CAP_MIN - 5`, e i due freni di `launch.sh:27-28` non sono toccati dal diff;
- una copia di ogni ora non prende mai il posto dell'archivio finale: hanno nomi diversi su S3;
- `r_image` copia solo dei dati, `r_recording` legge solo il file: nessuno dei due usa il circuito. Gli errori rimasti nel costruttore (`mkdtemp`, `config`, registrazione rovinata) sono nostri, e fermano lo strumento con un errore, come è giusto.

**NON verificato:** AWS vero; la scala vera di 5 GB; le altre 22 prove AWS (`test_machine_archive` è girata solo dentro `run_faults.py`), gli `--sweep` e gli altri 114 difetti; la lista intera di `stuck.py` e il workflow su GitHub; gli altri 35 registri della shell; tutti i 23 programmi diversi da `early` 0, tranne nei tagli noti di `--check`; i segnaposto `@@`.

## 1. BASSO — il ramo nuovo di `stuck.py` non serve mai, e il suo commento è falso

**Dove:** `lab/rtl-fpga/f2-exchange-prep/tests/stuck.py:121-126`.

Il costruttore di `Replay` non usa la porta dell'host: i core si caricano in `load`, chiamata da `r_many`. Quindi "host port: no answer" non può uscire da lì. Il bit `{h_ack,b_ack,a_ack}` 2, che questo ramo sembra voler coprire, è già "seen" per la strada di `r_many`.

**Prova** (`three.py`): tolte le due righe `if ... return True`:
```
exchange_skid.sv r.s_ready 0 [True]
exchange_skid.sv b.s_ready 0 [True]
fnx4_macchina.sv {h_ack,b_ack,a_ack} 2 [True]
```
Il motivo vero: `MANY round 0 (run 65527), load: see the board | cycle 4164: host port: no answer`.

**Correzione:** togliere il `try`. Un errore del costruttore è sempre nostro, e il codice lo dice da solo.

## 2. BASSO — un errore del computer in `p.start()` diventa "seen"; e ogni domanda lascia file aperti

**Dove:** `tests/stuck.py:128-132`; `bench/replay_bench.cpp:63-70`.

`except rr.Difference: return True` prende anche gli errori di `mx_open` che non sono del circuito (file non aperto, blocco non preso). In più `~RealCores` non chiude i file di `m`: ne restano 4 a domanda con 2 FPGA, 10 con 8.

**Prova:** il circuito giusto, nessun bit tenuto, 12 domande con `ulimit -n 30`:
```
not seen ×6, poi seen ×6
```

**Perché è basso:** `search` manda al massimo 25 domande a un worker, cioè circa 250 file, e il limite solito è 1.024. Oggi non succede.

**Correzione:** in `~RealCores`, se `open`, chiudere i file come fa `crash()`. In `stopped`, dopo un "seen" preso da `p.start()`, accettare solo i motivi del circuito, oppure rifare la domanda senza bit tenuti e fermarsi se anche quella dà "seen".

## 3. BASSO — un indirizzo di lettura sbagliato fa cadere il simulatore, e il bit finisce tra i "not seen"

**Dove:** `scambio-pcim/bench/memory.h:128` (`memcpy(..., &m[l.second.addr - base], ...)`), `tests/stuck.py:161`.

Il commento di `ask` dice "a circuit that ends the simulation itself". Qui non è il circuito a finire: è la memoria finta che, senza arbitro, legge fuori dal suo spazio.

**Prova** (`one.py`): `fnxs_exchange.sv ring_read[][63:32]` bit 6, programma `early` 0:
```
6 tool: [None]
worker rc -11
```
Lo strumento non si ferma, ma per un bit solo `None` vale "not seen". L'errore va dalla parte prudente: la lista è più lunga del vero. Era così anche prima di questo diff.

**Correzione:** in `memory.h`, una lettura fuori dalla memoria dà 0xEE, come una lettura rotta. Allora risponde la ripetizione. In alternativa, scrivere nel commento che il caso comprende questo.

## 4. BASSO — con file lasciati fuori, `collect.sh` non dice che la copia di ogni ora può averli

**Dove:** `aws/collect.sh:36-41`; `RISULTATI.md:88` ("si perdono con la macchina").

Adesso la copia di ogni ora ha sempre tutto. Se la corsa supera i 5 GB solo dopo, su S3 resta una copia intera dell'ora prima, con dentro il file che l'archivio finale lascia fuori. `collect.sh` scarica solo l'archivio finale, segna tutto come preso, e da lì in poi `storage.sh delete` non ha più motivo di rifiutarsi (questo l'ho solo letto nelle prove).

**Prova** (`packs.sh`, `pack` e `tar` veri, limite 1 MB):
```
ora 1  rc=0            out/run.log out/trace.bin
ora 2  rc=1 (saltata)
fine   rc=0            out/run.log out/left-out.txt      <- trace.bin non c'è
```
In `part.py` (AWS finto, `partial.tar.gz` presente, 1 file fuori) `collect.sh` avvisa del file mancante, non nomina la copia di ogni ora e scrive `COLLECTED`.

**Perché è basso:** serve un payload oltre i 5 GB compressi, che il contratto vieta, e la copia è più vecchia.

**Correzione:** quando `left_out` non è 0 e `partial.tar.gz` c'è, scaricare anche quello, o almeno dirlo.

## 5. BASSO — "restano fuori 0 file", e senza `DONE` l'avviso è falso

**Dove:** `aws/on_machine.sh:45-48`; `aws/collect.sh:48`.

Se il primo `tar` scade ma i file, senza comprimerli, stanno sotto il limite, l'elenco è vuoto. `left-out.txt` entra lo stesso nell'archivio, e `collect.sh` guarda solo se c'è.

**Prova** (`packs.sh`, primo `tar` lento, un file di 4 byte):
```
ERRORE|risultati troppo grandi per S3 o per il tempo rimasto|restano fuori 0 file, i più grandi: elenco in left-out.txt
rc=0 left_out=0
collect.sh senza DONE: ATTENZIONE: alcuni file troppo grandi NON sono stati salvati
```
Non si perde niente: è sbagliato il messaggio. Serve un primo `tar` molto più lento del secondo.

**Correzione:** copiare `left-out.txt` in `out/`, e dare il messaggio, solo se non è vuoto (`[ -s ... ]`).

## 6. BASSO — `results/tests.txt` è di una versione precedente

**Dove:** `lab/rtl-fpga/f2-exchange-prep/results/tests.txt:10`, contro `docs/rtl-fpga/f2-exchange-prep/RISULTATI.md:60`, che dà quella cartella come fonte delle righe stampate.

**Prova:** il file, aggiunto in questo diff, dice `25 tests, 0 failed`; `RISULTATI.md` dice 26; `grep -c "^def test_" aws/tests/test_aws.py` dà 26. Quindi la corsa salvata non comprende tutte le prove di adesso. `PASSAGGIO.md:85` chiede la corsa intera sul codice finale.

**Correzione:** rifare `run_tests.py` intero sul commit finale, o togliere il file fino ad allora.

## Risposte alle domande
- **(a)** Non ho trovato risultati persi che ci sarebbero stati, tranne quelli già dichiarati e il caso del rilievo 4. Una copia buona non viene più sostituita da una più povera. La macchina non passa il tetto. I commenti sono veri; per i messaggi, rilievo 5.
- **(b)** Lo strumento non si ferma più a metà nei casi provati. Può dire "seen" per un motivo non del circuito solo se il computer è senza file liberi (rilievo 2), cosa che oggi non succede.

## Che cosa è stato fatto dopo
- Corretti: 1 (la parte che non serviva è tolta), 5 (niente avviso quando non resta fuori niente, con una prova), 6 (le righe si rifanno sul codice finale).
- 2, non corretto: ogni processo fa al massimo 25 domande, circa 250 file aperti, e il limite di Linux è 1.024.
- 3, non corretto: `scambio-pcim/bench/memory.h` da qui si può solo leggere, e l'errore è dalla parte prudente (il bit finisce fra i "non visti").
- 4, non corretto: vuole risultati oltre i 5 GB, che la regola del programma vieta. La copia di ogni ora resta comunque nel deposito finché non si cancella.
