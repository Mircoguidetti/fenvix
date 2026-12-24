# Revisore esterno, giro 5: preparazione della prova dello scambio su una FPGA (24/12/2026)

**NON PULITO.** Critici 0, alti 1, medi 1, bassi 1.

## Che cosa ho letto e lanciato
Letti: tutti i file di `lab/rtl-fpga/f2-exchange-prep/` (di `bench/peers_bench.cpp`, `tests/platform_test.c` e della prova sulle pagine grandi ho usato solo l'esito o il nome, non li ho letti riga per riga), `PIANO.md`, `RISULTATI.md`, il file di GitHub Actions, l'incarico, `SCAMBIO.md`, `fnxs_host.h`, le parti del core v4 sui crediti e sugli arrivi, i comandi della sintesi (`core-v4-shell/aws`, `fase3/aws`) dove `RISULTATI.md` §4 dice che cosa aggiungere, le guide AWS del kit. Non ho letto gli altri rapporti di `gstack/`.

Lanciati, su una copia in `/tmp`, sempre con l'AWS finto:

| Che cosa | Esito |
| --- | --- |
| `run_tests.py --quick lint platform` | tutto a posto, 14 casi su 14 |
| `run_tests.py --quick replay` | 5 su 5 |
| `test_aws.py`, 8 prove: `whole_life not_ours afi_again launch_and_collect results_are_not_lost collect_leaves_a_live_run collect_does_not_know machine_without_s3` | 8 su 8 |
| elenco dei difetti | 91, il testo da cambiare c'è una volta sola in tutti; i numeri 37-82 di GitHub sono proprio quelli dei comandi AWS |
| ripetizione con altri 4 core o moduli sbagliati apposta, chiamata come nel README (9 giri, nessuno lento) | 2 visti sempre, 1 mai visto (rilievo 1), 1 senza effetto in questi programmi (vedi in fondo) |
| tre prove mie sui comandi AWS | rilievi 2 e 3 |

**Non verificato da me:** gruppo `peers`, le prove lunghe, i 91 difetti uno per uno, le corse su GitHub citate per numero, i numeri `@@...@@`.

## Rilievi

### 1. ALTO: la ripetizione dà per buona una FPGA che non aspetta i lotti degli altri
**Dove:** `host/replay.c:205-225` (`send_some`) e `:331-355` (`replay_many`); `README.md` (esempio); `RISULTATI.md` §5.

Aspettare i lotti è la regola di base: se il lotto che serve al ciclo j non è arrivato, la FPGA va in pausa (`docs/rtl-fpga/isa-v4/`, §5.2-5.3). `replay_many` non fa mai tardare nessuno: le finte e l'host mandano appena possono. Chi non aspetta trova quasi sempre il lotto già lì.

**Prova.** Come fa già la prova `credits`, ho cambiato una riga in una copia del core vero: in `fnx4_passo.sv`, `lib_attesa`, `(pronti[lv] != 0)` diventa `1'b1`. Quel core non aspetta più nessun lotto. Programmi `dense 3` (3 FPGA) e `dense 22` (2 FPGA), ogni FPGA a turno, `every` 1 e 200, 9 giri, nessuno lento:

| Core | Giri giusti |
| --- | --- |
| non aspetta i lotti | **9 su 9 in 10 prove su 10: mai visto** |
| usa un credito in più (`<` diventa `<=`) | visto al giro 0 in 10 su 10 |
| ridà un credito doppio | visto al giro 0 in 10 su 10 |

Che quel core sia davvero sbagliato si vede rallentando l'host (`slow[8] = 400`, `every` 20): il core giusto fa 9 giri su 9, quello cambiato si ferma al giro 0 con lo stato sbagliato in 4 casi su 5. Per esempio `state at 0x11: machine 8e22, model 37e6`. In una macchina da 8 FPGA vere gli altri possono arrivare tardi: l'errore può uscire lì, dopo una prova passata.

È lo stesso tipo di difetto già trovato per i crediti: con le finte veloci non si vede. Nessuna prova del gruppo `replay` ha un core che non aspetta. La prova "finta lenta" (`tests/replay_tests.py:116-119`) controlla solo che il core giusto non venga fermato, e i due documenti non dicono questo limite. Sulla FPGA vera i ritardi sono altri e potrebbe anche vedersi, ma solo per caso.

**Correzione consigliata:** in ogni giro dei primi 9, e poi ogni tanto, un partecipante a turno smette di **mandare lotti** a metà corsa finché non si muove più niente per `REPLAY_KEEP_US`, ma continua a ridare i crediti. L'ho provata in una copia (un partecipante fermo al ciclo 10, circa 5 righe):

| Core | Con la correzione |
| --- | --- |
| giusto | 9 giri su 9 in 5 prove su 5: non viene fermato |
| non aspetta i lotti | visto in 5 prove su 5 (al giro 8, quando tocca all'host) |

Servono anche una prova con il core cambiato, un difetto in `run_faults.py` e una riga nei due documenti.

### 2. MEDIO: risultati oltre 5 GB si perdono tutti, e chi scrive il programma non lo sa
**Dove:** `aws/on_machine.sh:4-8` e `:20-39`; `aws/save_dcp.sh:68`.

Le istruzioni per il programma della corsa dicono: "everything it leaves in $FNX_OUT goes to S3 [...] however the run ends". Ma `save_dcp.sh put` rifiuta un file da 5.000.000.000 byte in su. Vale anche per la copia di ogni ora. `finish` riprova lo stesso archivio per `HOLD_MIN` minuti, poi spegne la macchina, che si cancella con il disco.

**Prova:** il vero `on_machine.sh` con un `tar` finto che crea un archivio da 5.000.000.000 byte:
```
FNX|run|2s|ok
FNX|ERRORE|dcp|.../results.tar.gz oltre il limite di S3 per un file solo (5 GB)
FNX|ERRORE|risultati non salvati, riprovo      (e così fino alla fine)
FNX|END|ok|non salvato
shutdown -h +10 f2 exchange: done
```
Sul deposito restano solo `dcp/probe` e `STARTED`: di 20 ore pagate non resta niente. Non è alto perché il programma non c'è ancora e di solito i risultati sono piccoli.

**Correzione consigliata:** se l'archivio è troppo grande, salvarlo a pezzi (`split`), o almeno salvare subito a parte `progress.txt`, `lines.log` e la coda dei log. Scrivere il limite nelle istruzioni del programma (righe 4-8) e fermare la corsa presto se `$FNX_OUT` cresce troppo.

### 3. BASSO: `storage.sh delete` può finire con un errore quando ha cancellato tutto
**Dove:** `aws/common.sh:41-42` (`find_bucket`), chiamata da `aws/storage.sh:99`; `aws/tests/fake_aws.py:111`.

AWS dice che un deposito appena cancellato può comparire ancora per un po' nell'elenco: "You might temporarily see your bucket in the console, or in a response to a ListBuckets API request" (https://repost.aws/knowledge-center/s3-listing-deleted-bucket). `find_bucket` lo trova nell'elenco, chiede che cosa contiene, riceve `NoSuchBucket` e si ferma. L'AWS finto toglie il deposito dall'elenco subito, quindi non lo mostra.

**Prova:** AWS finto cambiato perché il deposito cancellato resti in un elenco solo:
```
deposito cancellato: fnx-afi-...
ruolo e profilo cancellati: fnx-afi-writer
== controllo finale, riletto da AWS
ERRORE: aws s3api list-objects-v2: ... (NoSuchBucket) ...
```
Codice di uscita 1, ma nell'account non resta niente. Rilanciando finisce bene. Il messaggio però non dice di rilanciare.

**Correzione consigliata:** in `find_bucket`, un deposito che risponde `NoSuchBucket` si salta (`ask ... || continue` al posto di `must`), con una prova.

## Controllato e a posto
- **Spesa e cancellazioni** (la terminazione senza allarme solo letta nel codice, il resto anche eseguito): senza `FNX_SPENDO=si` non parte niente; senza l'allarme la macchina viene terminata; una corsa viva da 10 ore non viene toccata se la console o S3 tacciono; depositi, ruoli e profili di altri non vengono toccati.
- **Costo:** rifatto a mano, 20 ore = 40,357 $ = 45,36 €.
- **Limite dell'allarme (24 ore con periodi sotto l'ora) e "encrypted design checkpoint":** riletti nelle pagine di AWS, sono come scritto.
- **Cifratura nel kit:** `encrypt.tcl` r. 38 cifra `.v .sv .vh .inc` e non `.svh`, come scritto. Le righe da aggiungere alla sintesi (§4) hanno i nomi giusti: etichetta `fnx`, cartella `$CL`.
- **Numeri dei documenti:** 21 prove AWS, 91 difetti, 14 casi, 10 programmi e 53 prove sui crediti tornano con il codice.

**Nota, non è un rilievo:** con un modulo che non guarda il posto libero nell'anello (`fnxs_send.sv`, `t_used` sempre 0) la ripetizione fa 9 giri su 9 in 10 prove su 10. Non ho provato che in questi programmi l'anello si riempia, quindi non lo conto come errore.

## Conteggio

| Critici | Alti | Medi | Bassi |
| --- | --- | --- | --- |
| 0 | 1 | 1 | 1 |

**Verdetto: NON PULITO.**
