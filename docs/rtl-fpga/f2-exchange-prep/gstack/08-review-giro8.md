# Esito: PULITO. 0 critici, 0 alti, 1 medio, 2 bassi

Revisione gstack `review`, giro 8, del codice di `f2-exchange-prep` (24/12/2026). "Full review" con `--all-specialists`. Base `81d57f47`, codice al commit `bb16bfb3`; le correzioni nuove sono la differenza da `cec2de21`.
I due alti della skill e l'alto del revisore esterno del giro 7 sono risolti. Una FPGA giusta non viene mai fermata nell'uso descritto, anche con un computer lento o che si addormenta. I tre rilievi hanno correzioni di poche righe.

## Cosa ha verificato / cosa NON ha verificato
**Letto:** tutta la differenza `cec2de21..bb16bfb3` nelle due cartelle e nel workflow; `host/replay.{c,h}`, `host/peers.{c,h}`, `host/mixed_platform.c`, `fnxs_host.h`, l'arbitro (`memory.h`), `collect.sh`, `storage.sh`, `common.sh`, `run_faults.py`, `circuit_faults.py`, `replay_tests.py`; `SCAMBIO.md`, `ISA-v4.md` §5, `QUOTA-AWS.md`, `PIANO.md`, `RISULTATI.md`, `README.md`, i due rapporti del giro 7.

**Eseguito da me, in `/tmp/f2x/r8-gstack`:**

| Prova | Esito |
| --- | --- |
| `run_tests.py --quick lint platform peers` | tutto passato, 65 s |
| `test_aws.py folder_too_small results_are_not_lost` | 2 su 2 |
| `run_faults.py 95 96 102 103 104` | 5 difetti visti su 5 |
| `circuit_faults.py` su 8 rotture, arbitro zitto | 7 viste; 1 innocua anche con tutte le FPGA simulate ("apre gli ingressi un periodo dopo"); nessun buco |
| circuito **giusto** su un computer lento e addormentato (sotto) | mai fermato, 105 prove su 105 |
| posizioni che fanno il giro dei 24 bit, 2, 5 e 8 FPGA, 40 giri | 40 su 40 ogni volta |
| spento e riacceso con la stessa `struct replay` | rilievo 3 |
| `collect.sh` con `FNX_FOLDER`, `FNX_PRESI`, `FNX_RISCARICA` combinati | rilievi 1 e 2 |
| conteggi nei documenti: 207 rotture, 16 modi, 105 difetti, 25 prove AWS; numeri dei difetti `aws` nel workflow (37-82, 93-98) | giusti |

**NON verificato:**
- le altre 199 rotture del circuito: girano su GitHub (corsa 51680709575) e quando ho guardato erano finite, verdi, 3 parti su 14 (3, 5, 6). **I segnaposto `@@BROKEN@@` e `@@HOLES@@` vanno riempiti solo con quel risultato:** se esce un buco, questo "pulito" non lo copre;
- il gruppo `replay` intero, le prove `long`, lo `sweep`, le altre 23 prove AWS, gli altri 100 difetti;
- `launch.sh`, `make_afi.sh`, `delete_afi.sh`, `save_dcp.sh`: non riletti, non sono cambiati da `cec2de21`;
- niente su AWS vero e niente su una FPGA vera.

**Passaggi della skill:** gli specialisti e la prova dei casi limite li ho fatti io, uno dopo l'altro: non sono pareri indipendenti. Codex non è installato. Non ho scritto il registro della skill. Il codice non l'ho toccato: le correzioni sono solo consigliate (deciso da Claude, da rivedere).

## I rilievi del giro 7 sono risolti?

| Rilievo | Stato | Prova eseguita |
| --- | --- | --- |
| 07-1 (ALTO), non aspetta il lotto di fermata | **risolto** | `dense 4 8`: vista 14 volte su 16 (prima 0 su 16); `dense 32 3`: 4 su 6 |
| 07-2 (ALTO), aspetta lotti che non deve | **risolto** | vista in tutti e 5 i programmi; `dense 4 8` 16 su 16 |
| 07b-1 (ALTO), copre i campanelli degli altri | **risolto** | con l'arbitro zitto, vista 36 volte su 36, dalla ripetizione: "the real FPGA has written over a bell that is not its own" |
| 07b-2 (MEDIO), segna "scaricati" file che spariscono | risolto la prima volta; resta un caso | prova nuova e difetto 96 visto; rilievo 1 |
| 07-3 (BASSO), workflow che non parte | risolto | `bench/**` e `record_replay.py` ora sono in `paths` |
| 07-4 (BASSO), il file già scaricato occupa il suo posto | risolto | `folder_too_small`, ultima parte |
| 07-5 e 07-6 (BASSI), documenti | risolti | `README.md`, `RISULTATI.md` §5, `PIANO.md` §3 dicono "ogni numero a turno" e "di solito un altro" |

## Una FPGA giusta può essere fermata?
**`last_moment`:** no. Le finte aspettano solo i lotti di k della vera, e per mandarli la vera non ha bisogno dei lotti di k degli altri (ISA v4 §5.2, §5.4). La regola guarda l'ordine, non il tempo: un computer lento non la cambia.
**`bells_untouched`, `rings_untouched`:** no, se la `struct replay` è aperta dopo l'accensione, come nel README. Il valore atteso cambia solo nello stesso programma che lo controlla, e `fnxs_turn_on` azzera tutto prima.
**Prova:** copia del banco in cui il computer, a caso, si ferma fino a 30 ms simulati, e un giro del programma dura da 1 a 2.000 cicli. Il limite "non si muove niente" è 60 ms: il README ne usa 5.000, il banco 5. Programmi `early 0 2`, `dense 32 3`, `22 2`, `2 3`, `4 8`, `26 8`, `14 6`, `11 3`, ogni FPGA a turno, 19-20 giri: 105 prove, 0 fermate.
Con il limite da 5 ms del banco le stesse pause fermano anche il circuito giusto ("nothing moves"): è il limite corto del banco, non quello del README.

## Rilievi

### 1. MEDIO: `collect.sh` promette che i risultati sono protetti, ma `storage.sh delete` li cancella
**Dove:** `aws/collect.sh:30` e `:54-56`.
Una corsa già segnata si può riscaricare con `FNX_RISCARICA`. Se si usa anche `FNX_FOLDER` (risultati oltre 1 GB), il comando dice "Fino ad allora per storage.sh delete non sono stati scaricati". Non è vero: il segno `COLLECTED` di prima è ancora sul deposito.

**Prova** (`t_collect.py`, AWS finto, passi 5 e 6):
```
collect.sh (FNX_FOLDER, FNX_RISCARICA)  -> exit 1
   ... Fino ad allora per storage.sh delete non sono stati scaricati.        COLLECTED sul deposito: True
storage.sh delete                       -> exit 0
   deposito cancellato: fnx-afi-85d35nbwpirw      == CANCELLATO TUTTO
```
Chi riscarica di solito ha perso la prima copia: se la sessione finisce prima di "Download file" e poi si cancella il deposito, si perdono circa 45 € di corsa. **Non è più alto** perché la corsa era già stata segnata una volta e servono altri tre passi.
**Correzione:** quando `FNX_RISCARICA` è questa corsa, togliere `COLLECTED` dal deposito (`s3api delete-object`) prima di scaricare. Una riga nella prova `folder_too_small`.

### 2. BASSO: nella stessa finestra `FNX_RISCARICA` non riscarica niente, se `FNX_PRESI` è ancora impostata
**Dove:** `aws/collect.sh:32`. Il comando dice di fare `export FNX_PRESI=<corsa>`, e poi, per riavere i file, `export FNX_RISCARICA=<corsa>`. La prima resta impostata e vince.

**Prova** (passo 4, dopo aver tolto la cartella):
```
collect.sh (FNX_FOLDER, FNX_PRESI, FNX_RISCARICA)  -> exit 0
== risultati 20261224-225412-18d8: segnati come presi, perché lo dici tu (FNX_PRESI)
file there: False
```
Non si perde niente: in una finestra nuova funziona. **Correzione:** saltare il ramo `FNX_PRESI` quando `FNX_RISCARICA` è la stessa corsa, oppure scrivere `unset FNX_PRESI` nel messaggio.

### 3. BASSO: una FPGA giusta viene fermata se lo scambio si spegne e si riaccende senza riaprire la ripetizione
**Dove:** `host/replay.c:263`, `host/replay.h` (`rung`). `rung` ricorda quali campanelli hanno già suonato e si azzera solo in `replay_open`. `fnxs_turn_on` rimette i campanelli a 0, e il controllo li prende per coperti.

**Prova** (caso aggiunto a una copia di `platform_test.c`: 18 giri, `fnxs_turn_off`, `fnxs_turn_on`, altri 18 giri):
```
bb16bfb3:  first: 18 rounds of 18
           after off and on: 0 rounds of 18, error: ... the real FPGA has written over a bell that is not its own: for FPGA 0, place 2, 0x0000000000000000
cec2de21:  after off and on: 18 rounds of 18
```
È un errore nuovo di questo giro. Il README apre la ripetizione dopo l'accensione, quindi l'uso descritto è a posto; `replay.h` però non dice che va riaperta, e il programma delle 20 ore è ancora da scrivere.
**Correzione:** azzerare `rung` quando cambia `host->session`, oppure scriverlo in `replay.h` accanto a `replay_open`.

## Passaggi degli specialisti

| Passaggio | Esito |
| --- | --- |
| Prove | i 4 difetti nuovi (96, 102, 103, 104) che ho rilanciato cadono davvero |
| Stati e passaggi | rilievo 3; `COLLECTED` nei rilievi 1 e 2 |
| Contratto (`SCAMBIO.md`, ISA v4 §5) | `last_moment` e il valore atteso dei campanelli sono giusti, anche al giro dei 24 bit |
| Affidabilità, casi limite, visione d'insieme | computer lento: nessun rilievo |
| Dati e cancellazioni | rilievo 1 |
| Sicurezza | nessun rilievo: workflow in sola lettura, senza segreti |
| Prestazioni, manutenzione, semplicità | nessun rilievo |
| Aspetto grafico | non serve: non ci sono pagine |
| Controllo dei cancelli (`gstack-gate-diff 81d57f47`) | un allentamento: in `circuit_faults.py` una rottura non vista da un programma ora è "MISSED" e fa fallire la prova solo se non la vede nessuno. È dichiarato in `RISULTATI.md` §3 e §5 e resta stampato: accettato |

**Due scale di voti.** Per la skill ogni errore di comportamento provato è "CRITICAL", quindi `gstack-review-precision gate` ne conta 3. Qui valgono i voti del progetto.

File delle prove: `/tmp/f2x/r8-gstack` (`cf-r7.log`, `cf-more.log`, `right-busy.log`, `right.py`, `t_collect.py`, `collect.log`, `onoff.log`, `rf.log`, `quick.log`).
