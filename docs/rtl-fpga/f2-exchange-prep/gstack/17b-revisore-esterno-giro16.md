# Esito: NON PULITO — critici 0, alti 1, medi 1, bassi 1

## Cosa ha verificato / cosa NON ha verificato
Verificato (commit `cfb1ab14` contro `04081b1e`, solo con l'AWS finto dei test; copie di lavoro in `/tmp/f2x/r16-work/{new,old,fix}`):
- letti per intero `on_machine.sh`, `limits.sh`, `save_dcp.sh`, `collect.sh`, e i test `test_machine_archive` e `test_machine_too_much`;
- `test_machine_archive` (1m46s) e `test_machine_too_much` (1m21s) passano sul codice nuovo;
- con `on_machine.sh` di `04081b1e` il nuovo `test_machine_too_much` fallisce: tre volte "archivio dei risultati non riuscito", poi "END|ok|non salvato". Il test quindi vede la correzione tolta;
- il controllo della corsa non si ferma oltre i limiti: una copia di ogni ora dura al massimo 3 min (tutto) + 1,5 (senza i grandi) + 3 (invio), più pochi secondi, meno di `STALL_MIN`=20. Nelle corse provate il limite della corsa scatta entro 3 "minuti" (letto nel codice e nelle prove sotto);
- la macchina non resta accesa oltre il tetto: ogni impacchettamento riceve metà del tempo fino a `CAP_MIN - 5`, e lo spegnimento al tetto è già ordinato e non viene spostato in avanti (letto nel codice; nelle prove sotto l'ordine al tetto resta).

NON verificato: AWS vero, un f2.6xlarge vero, un payload vero (non c'è ancora). La velocità di compressione vera dipende dal testo. "Circa 5 GB in 3 minuti" chiede 28 MB/s: su questa macchina, occupata, ho misurato 15 MB/s su righe numeriche con numeri casuali e circa 147 MB/s su un file di testo del progetto ripetuto 25 volte (`mai-stretti-64core.txt`). La cifra non è quindi provata falsa. Non ho rifatto gli altri test di `test_aws.py`.

## Rilievi

### 1. ALTO — la copia di ogni ora incompleta cancella su S3 quella completa di prima (regressione di questo commit)
`aws/on_machine.sh:35` (ripiego `ways=plain`) usato anche da `:94`; affermazioni false in `on_machine.sh:7` e `RISULTATI.md:88`.

Quando i 3 minuti non bastano, `pack` non salta più la copia: lascia fuori i file più grandi e mette il resto in `partial.tar.gz`, sopra la copia buona dell'ora prima. Il file più grande è di solito la registrazione, cioè il risultato. Basta un file di testo oltre 4,9 GB non compressi: può stare sotto i 5 GB compressi, quindi nel contratto del payload. Se poi la macchina muore prima della fine, unico caso in cui la copia serve, la registrazione che era già su S3 è persa.

Prova: `test_x_grow` in `new/` e `old/` (1 minuto = 1 secondo, limite S3 1 MB, tar finto con tempo proporzionale ai byte letti). Una registrazione di 600 kB cresce a 1,6 MB, che compressa sta ancora sotto il limite. Contenuto di `partial.tar.gz` su S3:
```
NUOVO  7s : run.log, prepare.log, progress.txt, trace.bin (600000)
NUOVO  13s: run.log, left-out.txt, prepare.log, progress.txt        <- trace.bin non c'è più
            "ERRORE|risultati troppo grandi per S3 o per il tempo rimasto|restano fuori 1 file"
VECCHIO   : trace.bin (600000) resta su S3 fino alla fine
            "ERRORE|copia di ogni ora saltata: resta quella di prima"
```
La stessa prova smentisce il testo: `RISULTATI.md` dice che in quel caso la copia "si salta, e la macchina lo scrive". Qui non si salta e "saltata" non viene mai scritto. `test_machine_archive` non lo vede perché il suo tar finto è lento anche al secondo tentativo. In più `collect.sh:52` non dice che nella copia parziale mancano dei file.

Correzione proposta (provata in `fix/`: `trace.bin` resta su S3 e compare "copia di ogni ora saltata"): un terzo argomento a `pack` per la copia di ogni ora, `2) [ "${3:-}" != whole ] || return 1; ways=plain;;`, e `pack "$D/partial.tar.gz" $(($(now) + 6 * MIN_S)) whole` alla riga 94. Aggiungere un test con una registrazione che cresce. Resta da decidere lo stesso caso quando la copia è finita in tempo ma supera i 5 GB: anche lì ne parte una senza i file più grandi (era già così prima).

### 2. MEDIO — se scade il tempo del secondo tentativo ("compressed") il ripiego "plain" non parte, e si può perdere tutto
`aws/on_machine.sh:44`: `zip ... || return 1` tratta il codice 2 (tempo finito) come un guasto. Il ripiego nuovo copre solo il primo impacchettamento. Il nuovo tentativo di `finish` riparte dall'archivio intero e spreca metà del tempo rimasto.

Prova: `CAP=65 python3 test_aws.py test_x_two` in `new/` (20 file da 470 kB, compressi in tutto poco più di 1 MB, limite 1 MB):
```
TAR  9400265 byte, servono 28,0 s, fuori 0     -> finito, troppo grande per S3
TAR  7520305 byte, servono 22,4 s, fuori 4     -> tempo scaduto, return 1
TAR  9400265 byte (di nuovo tutto)             -> tempo scaduto
TAR   940455 byte, servono 2,8 s, fuori 18     -> tempo scaduto, non ne resta più
END|ok|non salvato          ON S3: []
```
Con la correzione, stessa prova: dopo il secondo tentativo parte subito "plain", "END|ok|salvato".

Perché MEDIO: serve un archivio oltre i 5 GB compressi, che il contratto chiede di evitare, e una compressione che usa quasi metà del tempo rimasto. Il difetto c'era già prima del commit. Però `RISULTATI.md:88` promette che in quel caso si perdono solo i file più grandi, e qui si perde tutto.

Correzione proposta (provata in `fix/`, dove `test_machine_too_much` passa): alla riga 44 `zip ...; case $? in 0);; 2) continue;; *) return 1;; esac`.

### 3. BASSO — il commento nuovo del workflow non è vero per `huge-pages`
`.github/workflows/f2-exchange-prep.yml:6`: "Nor does a change of this file alone" (start them). "Them" sono "huge-pages, aws, held and circuit", ma il file è nel suo stesso elenco `paths` e il lavoro `huge-pages` (riga 27) non ha `if` né `needs`: parte. Fermi restano solo gli altri tre, perché `changed` non trova corrispondenze (`grep -cE '^lab/'` sul nome del file dà 0).

Correzione proposta: "A change of this file alone starts only huge-pages."
