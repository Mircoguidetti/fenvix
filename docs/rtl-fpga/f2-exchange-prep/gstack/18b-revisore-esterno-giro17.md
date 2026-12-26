# Esito: PULITO — critici 0, alti 0, medi 1, bassi 1

Revisore esterno, `git diff cfb1ab14..HEAD` (`7fd642b3`). Copia `/tmp/f2x/r17-ext`, prove in `/tmp/f2x/r17-ext-work`. AWS solo finto.

## Cosa ha verificato / cosa NON ha verificato

**Verificato, eseguendo:**
- `test_pack`: passa (9,3 s; il commento dice 12). `test_machine_archive`, `test_machine_too_much`, `test_machine_without_s3`: passano sul codice com'è;
- 11 difetti messi in una copia di `on_machine.sh` (`mut.py`). `test_pack` ne vede 8. Gli altri tre: `tar` con codice 1 preso per errore ha già il suo difetto in `run_faults.py:100` (non rifatto); `finish` che chiama `hourly` lo vede `test_machine_too_much`; `step` che chiama `last` è passato in tutte le prove a cui l'ho dato (rilievo 2);
- le due correzioni reggono: la copia di ogni ora che non fa in tempo si abbandona; l'archivio finale passa alla misura "plain" anche se scade il secondo tentativo;
- `gzip` su dati a caso, qui, macchina occupata: 400 MB in 9,3 s, 43 MB/s;
- 26 prove e 114 difetti: contati nei file, tornano.

**Verificato, leggendo:**
- la macchina non resta accesa oltre il tetto: ogni `tar` ha un limite, l'ultimo archivio finisce entro `CAP_MIN - 5`; gli spegnimenti al tetto non sono toccati dal diff;
- il controllo della corsa si ferma al massimo circa 5 minuti e 15 secondi per `tar` (3 + 1,5 + 0,75) più 3 per S3, più pochi secondi: meno di `STALL_MIN` = 20;
- il commento del workflow: con un cambio del solo file del workflow, dei lavori di prova parte solo `huge-pages`.

**NON verificato:** AWS vero; la velocità su un f2.6xlarge; un payload vero (non c'è); la scala vera di 5 GB (prove con limiti ridotti); il giro completo delle 26 prove, `--sweep` e `run_faults.py`; `finish` e `step` con il disco pieno.

## 1. MEDIO — la copia di ogni ora più povera sostituisce ancora quella buona, quando l'archivio supera i 5 GB

**Dove:** `lab/rtl-fpga/f2-exchange-prep/aws/on_machine.sh:35` e `:39-47`, chiamata a `:95`.

`hourly` rinuncia solo quando manca il tempo. Se l'archivio intero finisce in tempo ma supera il limite, `pack` toglie i file più grandi, torna 0 e `partial.tar.gz` va sopra quella intera dell'ora prima. Il titolo del commit dice "the hourly copy is never replaced by a poorer one": in questo caso è falso. `RISULTATI.md:88` non dichiara il caso: per la copia di ogni ora parla solo dei 3 minuti.

**Prova** (`g2/`, `test_x_grow`: `on_machine.sh` senza modifiche, AWS finto, 1 minuto = 1 s, limite 1 MB; `trace.bin` cresce da 600 a 800 kB, con `b.bin` da 300 kB):
```
partial.tar.gz su S3: out out/b.bin out/prepare.log out/progress.txt out/run.log out/trace.bin
partial.tar.gz su S3: out out/b.bin out/left-out.txt out/prepare.log out/progress.txt out/run.log      <- trace.bin non c'è più
```
Stesso esito con la sola `pack()` e il `tar` vero (`grow.sh`): ora 1, 4.501.128 byte con `trace.bin`; ora 2, 1.500.628 byte senza.

**In scala vera può succedere:** a 43 MB/s, in 180 s si comprimono circa 7,7 GB di dati che non si riducono, quindi più di 5 GB; il secondo tentativo ha 90 s, circa 3,9 GB.

**Perché non è alto:** serve un payload che supera i 5 GB compressi, cosa che il contratto (righe 8-9) vieta, e la copia parziale conta solo se la macchina muore prima di salvare. Era così anche prima del commit.

**Correzione:** per `hourly`, non sostituire una copia che ha lasciato fuori meno file. La più semplice è alla riga 35: se `full` è oltre il limite e su S3 c'è già una copia di ogni ora, `return 1` (la riga "copia di ogni ora saltata" esce già). In `test_pack` cambia l'atteso di `("big","fits")` e `("big","big","fits")` per `hourly`. In alternativa, dichiararlo in `RISULTATI.md:88`.

## 2. BASSO — la prova non copre la chiamata che corregge il difetto, né "every case"

**Dove:** `lab/rtl-fpga/f2-exchange-prep/aws/tests/test_aws.py:596`, `:603-605`; `on_machine.sh:95`.

`test_pack` passa da sé `last` o `hourly` a `pack`. Nessuna delle prove provate controlla che `step` passi `hourly`. Nel `test_machine_archive` il `tar` finto è lento anche al secondo tentativo, quindi le due parole danno lo stesso esito.

**Prova:** alla riga 95 `hourly` → `last`, cioè il difetto che questo commit corregge, rimesso:
```
step_calls_last | ok test_pack / 1 tests, 0 failed
step_calls_last | ok test_machine_too_much / ok test_machine_brakes / ok test_machine_archive / 3 tests, 0 failed
```
In più il commento dice "in every case", ma con i quattro esiti del `tar` finto le strade di `last` sono 16 e la tabella ne ha 12. Mancano `(slow,-,big)`, `(big,big,fail)`, `(big,slow,big)` e `(big,slow,fail)`. Leggendo il codice finiscono tutte in `return 1`, quindi non nascondono un errore di oggi.

**Correzione:** in `test_machine_archive`, un `tar` lento solo senza `--exclude-from` per `partial`, e controllare che `partial.tar.gz` non arrivi su S3 (o resti quella intera di prima); aggiungere le 4 righe alla tabella; mettere `hourly` → `last` in `run_faults.py`.
