# Revisione gstack `review`, giro 6, del codice di `f2-exchange-prep` (24/12/2026)

**Esito: PULITO.** 0 critici, 0 alti, 1 medio, 2 bassi. La correzione dell'alto del giro 5 funziona: un circuito che non aspetta i lotti adesso si vede in tutte le mie prove, e quello giusto non viene mai fermato. I tre rilievi riguardano che cosa dicono i documenti e un caso raro sui risultati troppo grandi.

Skill: gstack `review` 1.111.7.0, "full review" con `--all-specialists`. Base `81d57f47`, codice al commit `3aa67609`; le correzioni nuove sono in `2ee2d7d8`.

## Cosa ha verificato / cosa NON ha verificato
**Letto riga per riga:** il commit `2ee2d7d8`; `host/replay.c`, `host/peers.c`, `bench/replay_bench.cpp`, `tests/record_replay.py`, `tests/replay_tests.py`, `run_tests.py`, `aws/on_machine.sh`, `common.sh`, `collect.sh`, `save_dcp.sh`, `storage.sh`, il workflow, il README, `PIANO.md`, `RISULTATI.md` (senza i segni `@@...@@`), l'incarico, `SCAMBIO.md`, i due rapporti del giro 5. Del circuito: `fnx4_passo.sv` e, in gran parte, `fnx4_consegna.sv`, `fnxs_receive.sv`, `fnxs_send.sv`.

**Eseguito da me, in `/tmp/f2x/r6-gstack`:**

| Prova | Esito |
| --- | --- |
| `run_tests.py --quick lint platform peers` | tutto passato, 108 s, 14 casi della piattaforma |
| `run_faults.py 62 87 91-94` (tutti i difetti nuovi) | 6 visti su 6 |
| `test_aws.py`: `machine_too_much bucket_still_listed machine_archive not_ours whole_life results_are_not_lost` | 6 su 6 |
| `replay_tests.py broken`: `32 3 4`, `32 3 5`, `32 3 6`, `1 4 13` | passate |
| circuito **giusto**, 9 programmi, da 2 a 8 FPGA, 18-70 giri, anelli da 512 e 2.048 righe, con il giro del numero di corsa | mai fermato: 34 prove su 34 |
| circuito che non aspetta i lotti (rottura 3, `dense 22 2`) | visto 6 volte su 6 |
| 7 rotture mie del circuito vero | sotto |
| filtro `jq` del workflow con 299 e 300 file | `aws=no` e `aws=yes`, giusto |

**NON verificato:**
- il gruppo `replay` intero, le prove `long`, lo `sweep`, le altre 17 prove AWS e gli altri 89 difetti: non li ho rifatti;
- le corse su GitHub di questo commit: non le ho guardate;
- `tests/platform_test.c` letto solo in parte; `bench/peers_bench.cpp` e `tests/huge_pages*` solo eseguiti o compilati; `launch.sh`, `make_afi.sh`, `delete_afi.sh` non riletti, perché non sono cambiati;
- niente su AWS vero e niente su una FPGA vera.

**Passaggi della skill:** gli specialisti li ho fatti io, uno dopo l'altro, e così la prova dei casi limite: non sono pareri indipendenti. Codex non è installato (`CODEX_MODE: not_installed`); il revisore esterno è un lavoro a parte. Non ho salvato il registro della skill e non ho aggiornato gstack, che propone una versione nuova.

## I rilievi del giro 5 sono risolti?

| Rilievo | Stato | Come l'ho controllato |
| --- | --- | --- |
| 05b-1 (ALTO), FPGA che non aspetta i lotti | **risolto** | vista 6 su 6 usando `replay_many` come nel README; difetto 91 visto; il circuito giusto passa |
| 05b-2 (MEDIO), risultati oltre 5 GB tutti persi | risolto per i file grandi; con molti file piccoli si perde ancora tutto | rilievo 2 |
| 05b-3 (BASSO), deposito cancellato ancora in elenco | risolto | `bucket_still_listed`; difetto 94 visto |
| 05-1 (BASSO), push con 300 file | risolto | filtro provato con 299 e 300 |
| 05-2 (BASSO), numero della corsa GitHub | da riempire alla fine (`@@RUN@@`) | — |

## Rilievi

### 1. MEDIO: altre due rotture del circuito passano la ripetizione, ma i documenti dicono di no
**Dove:** `RISULTATI.md:81` ("Due rotture del circuito non si vedono"), `RISULTATI.md:57` e `:108`, `PIANO.md:73` ("la ripetizione deve fermarsi"); `tests/replay_tests.py:160-164`.

I documenti dicono che, delle 14 rotture, la ripetizione ne perde solo due e che il motivo è nei limiti. In realtà sono quattro. Una FPGA che **non guarda il CRC** e una che **non guarda la sessione** passano tutti i giri, e nei limiti non ci sono.

**Prova.** `replay_many` come nel README (18 giri, nessun guasto messo apposta), circuito rotto con i nomi già in `BROKEN`:

| Rottura | Programma | Giri giusti | Vista |
| --- | --- | --- | --- |
| 12, non guarda il CRC | `dense 22`, 2 FPGA | 18 su 18 | 0 su 6 |
| 12, non guarda il CRC | `dense 32`, 3 FPGA | 18 su 18 | 0 su 6 |
| 13, non guarda la sessione | `dense 22`, 2 FPGA | 18 su 18 | 0 su 6 |

La prova del progetto stampa invece `does not look at the session: seen 8 of 8`. Lì "visto" vuol dire il contrario: la prova mette un messaggio sbagliato, e conta quando la ripetizione **non** si ferma (`rounds == 3`). Quindi la prova distingue i due circuiti, ma chi usa il README no. Quella riga finirà in `results/tests.txt` e al posto di `@@BROKEN@@`.

**Perché conta.** Dopo 20 ore passate si potrebbe credere che il controllo del CRC della FPGA vera funzioni. È il controllo su cui si appoggia il contratto (`SCAMBIO.md` §4 regola 3 e §7). Non è alto: il codice non sbaglia, le prove del modulo da solo lo coprono in simulazione, e un valore sbagliato che arriva al chip simulato di solito si vede.

**Correzione consigliata:** scrivere le due rotture nei limiti, dire "quattro" e cambiare la scritta della prova (per esempio "va avanti dove quello giusto si ferma"). Meglio ancora, non provato da me: in qualche giro di prova una finta scrive prima una riga di dati sbagliata e poco dopo quella giusta. Chi guarda il CRC rilegge e va avanti; chi non lo guarda prende il valore sbagliato.

### 2. BASSO: con più di 5 GB fatti di file sotto i 100 MB si perde ancora tutto
**Dove:** `aws/on_machine.sh:23-30` e `:45`; `RISULTATI.md:82`.

Se l'archivio è troppo grande, `pack` toglie i file oltre 100 MB. Se non ce ne sono, l'archivio resta uguale, S3 lo rifiuta a ogni tentativo e la macchina si cancella con i risultati. `RISULTATI.md` dice che si perdono solo i file oltre 100 MB.

**Prova.** Il vero `on_machine.sh`, con un `tar` finto che fa sempre un archivio da 5.000.000.000 byte:
```
FNX|ERRORE|risultati troppo grandi per S3|restano fuori 0 file, elenco in left-out.txt
FNX|ERRORE|dcp|.../results.tar.gz oltre il limite di S3 per un file solo (5 GB)      (5 volte)
FNX|END|ok|non salvato
```
Sul deposito restano solo `dcp/probe` e `STARTED`: neanche `progress.txt` e i registri.

È basso perché adesso il limite è scritto nelle istruzioni per chi fa il programma (`on_machine.sh:8-9`), e il programma ancora non c'è.

**Correzione consigliata:** se anche il secondo archivio è troppo grande, salvarne uno con solo `progress.txt` e i registri. In ogni caso completare la frase in `RISULTATI.md`.

### 3. BASSO: chi trattiene i crediti e chi manda tardi sono quasi sempre lo stesso
**Dove:** `host/replay.c:300-302`; `README.md:39`, `PIANO.md` §3, `RISULTATI.md` §5.

I tre testi dicono che un partecipante trattiene i crediti e **un altro** manda tardi. I due turni però partono tutti e due da 0 e girano sugli stessi partecipanti.

**Prova.** `choose_trial` chiamata 18 volte sulle registrazioni del progetto, ogni FPGA a turno come vera:

| Registrazione | Giri in cui sono lo stesso |
| --- | --- |
| `dense 3` (3 FPGA), `dense 5` (6 FPGA), `circuit 3` (2 FPGA) | 18 su 18, con ogni FPGA |
| `circuit 1` (2 FPGA) | 9 su 18 e 18 su 18 |
| `dense 4` (8 FPGA) | da 1 a 18 su 18 |

Non ho trovato nessuna rottura che per questo sfugga. È solo una frase sbagliata, oppure una prova più debole di quella voluta.

**Correzione consigliata:** far partire `next_late` da un posto più avanti, oppure correggere le tre frasi.

## Le mie rotture del circuito
Per cercare altri casi della stessa famiglia ho rotto il circuito vero in 7 modi che non sono nell'elenco, sempre con 18 giri.

| Rottura | Vista | Nota |
| --- | --- | --- |
| non aspetta solo gli ingressi dell'host | 4 su 4 e 5 su 6 | è la famiglia dell'alto del giro 5: chiusa |
| usa un lotto di stato un ciclo prima | 0 su 4 con `dense 22`, 2 su 6 con `dense 32` | si vede con il programma che si ferma da solo: conferma il consiglio di `RISULTATI.md` §5 di usarne due |
| `coda` di una riga troppo avanti | 4 su 4 | qui la ferma l'arbitro del bus simulato |
| non ridà mai posto nell'anello | 2 su 4, al giro 11 | con più giri l'anello si riempie |
| usa lotti di una corsa vecchia | 0 su 4 e 0 su 6 | tra un giro e l'altro non resta in viaggio niente |
| accetta una testata più lunga del campanello | 0 su 4 | le finte non ne mandano |
| finisce senza aspettare i suoi invii | 0 su 4 e 0 su 6 | non ho provato che faccia danni |

Le ultime tre non sono rilievi: non ho una prova che in questi programmi il circuito rotto sbagli qualcosa.

## Passaggi degli specialisti

| Passaggio | Esito |
| --- | --- |
| Prove | rilievo 1; i difetti nuovi cadono davvero quando si toglie la correzione |
| Manutenzione e semplicità | rilievo 3 |
| Sicurezza | nessun rilievo: il workflow resta in sola lettura e senza segreti; i nomi strani dei file sono trattati come nomi |
| Prestazioni | nessun rilievo: ogni giro di prova costa pochi millisecondi |
| Dati e cancellazioni | rilievo 2; `find_bucket` salta solo un deposito che non esiste più |
| Contratto con `SCAMBIO.md` | nessun rilievo: i lotti prima della partenza sono ammessi (il circuito li tiene) |
| Stati e passaggi | nessun rilievo: chi è fermo riparte sempre, prima i crediti e poi i lotti |
| Affidabilità, casi limite, visione d'insieme | nessun rilievo oltre ai tre |
| Aspetto grafico | non serve: non ci sono pagine |
| Controllo dei cancelli (`gstack-gate-diff 81d57f47`) | letti i punti di questo lavoro: nessuna prova allentata |

**Due scale di voti.** Per la skill ogni perdita di dati è "CRITICAL", quindi lì il rilievo 2 peserebbe di più. Qui valgono i voti del progetto: il limite è scritto dove serve e il caso è raro.

## Conto

| Voto | Numero |
| --- | --- |
| CRITICO | 0 |
| ALTO | 0 |
| MEDIO | 1 |
| BASSO | 2 |

**PULITO**: zero critici e zero alti provati.
