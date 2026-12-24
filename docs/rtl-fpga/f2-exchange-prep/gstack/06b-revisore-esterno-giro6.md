# Revisore esterno, giro 6: preparazione della prova dello scambio su una FPGA (24/12/2026)

**NON PULITO.** Critici 0, alti 1, medi 3, bassi 1. Commit 3aa67609.

L'alto riguarda la ripetizione: dà per buona una FPGA che nel sistema vero sbaglia i conti. Nei comandi AWS non ho trovato niente che lasci macchine accese o che spenga una corsa sana.

## Che cosa ho letto e lanciato
Letti: `aws/`, `host/`, `run_tests.py`, `run_faults.py`, il workflow, piano, risultati, incarico, contratto; di `tests/` e `bench/` le parti sulla ripetizione e sull'AWS finto; dell'ISA v4 soprattutto il §5. Degli altri rapporti in `gstack/` ho visto per sbaglio solo titolo, esito e poche righe d'inizio di due (`01` e `05b`): nessun rilievo.

| Che cosa | Esito |
| --- | --- |
| `run_tests.py --quick lint platform peers` | tutto a posto, 117 s |
| circuito giusto, `replay_many` da 18 giri, programmi `dense 22 2` e `circuit 75 3`, ogni FPGA a turno | mai fermato (10 prove su 10) |
| conteggi scritti in RISULTATI (23 prove AWS, 95 difetti, 14 casi, 10 programmi) | giusti |
| prove mie sui comandi AWS, solo con l'AWS finto | rilievi 2, 4, 5 |
| circuito rotto in modi nuovi | rilievi 1 e 3 |

Non rilanciate: le prove lunghe di `aws/` (la corsa su GitHub di questo commit era ancora in coda) e i 14 modi per intero.

## 1. ALTO: la ripetizione dà per buona una FPGA che usa un lotto di stato un Vcycle prima del dovuto
**Dove:** `host/replay.c`, `send_some`: `if (p != FNXS_HOST && r->whole[p] < m->k) break;`. `host/replay.h` lo spiega così: "what an FPGA with one Vcycle in flight (V = 1) would do at best". **Non è vero.** Una FPGA vera può mandare il lotto di k appena l'ha calcolato, prima di avere ricevuto quelli di k − 1: si ferma solo alla scadenza del primo lotto che legge (ISA v4 §5.2). Quindi il lotto di k può arrivare a chi è ancora in k − 1, e chi riceve deve farlo aspettare ("Apertura", §5.2; lo dice anche §5.4). Una finta che riceve lotti dalla vera non lo fa mai, e la regola non viene provata.

**Difetto messo nel circuito:** in `core-v4/rtl/fnx4_consegna.sv`, `(d_k == 1 && s_tipo != T_STATO)` diventa `(d_k == 1)`. È già nella lista del core: `core-v4/guasti4.py` r. 136, "apre lo stato un periodo prima". Il modo 7 di `BROKEN` ("a lot before its turn is used at once") apre tutto insieme, si vede per altri motivi e nasconde questo.

**Programma:** 2 FPGA, VCPL 400, L = 4, Q = 2, fatto con `prove4.a_mano`.
- FPGA 0: al ciclo 0 aggiorna un registro, al ciclo L lo manda alla 1; legge il lotto della 1 al ciclo V − 4L.
- FPGA 1: aspetta un ingresso dell'host (scadenza 0), legge il lotto della 0 al ciclo V − 6L, lo somma, manda il totale alla 0 e all'host verso la fine.

**Il caso succede davvero.** Ordine dei lotti nella registrazione, tutte le FPGA simulate, circuito giusto, seme 2: `0→1 k=0`, `0→1 k=1`, (ingressi dell'host), `1→0 k=0`. La FPGA 0 manda k = 1 prima che la 1 abbia mandato k = 0.

| Circuito | Prova | Risultato |
| --- | --- | --- |
| giusto | tutte simulate, semi 0, 2, 4, 6, 10 | giusto |
| rotto | tutte simulate, semi 2, 6, 10 | **sbagliato già al Vcycle 0:** uscita 15846, il modello dice 8 |
| rotto | `replay_many`, 18 giri, la vera è la 1 (quella che sbaglia), semi 2, 6, 10, `every` 1, 20, 200 | **18 giri buoni su 18 in 9 prove su 9** |
| rotto | lo stesso, la vera è la 0, seme 10 | 18 su 18 in 3 prove su 3 |
| rotto | lo stesso, la vera è la 0, semi 2 e 6 | vista in 6 su 6, dopo 1-16 giri |

Con i semi 0 e 4 il circuito rotto dà il risultato giusto anche nel sistema intero. Programma e uscite: `/tmp/f2x/r6-ext/w/early.py`, `e_full_good.log`, `e_full_mut.log`, `e_mut.log`; si lancia con `V=400 python3 early.py full|replay good|mut 2 6 10`.

**Non è il limite già scritto** ("Quello che si vede dipende anche dal programma registrato", RISULTATI §5): qui il programma fa sbagliare il circuito nel sistema intero, e la ripetizione dello stesso programma non se ne accorge.

**Si può correggere.** In una copia, con `r->whole[p] + 1 < m->k`: circuito giusto 18 su 18 in 6 prove su 6; circuito rotto fermato al giro 0 in 6 su 6 (seme 10). È una prova di fattibilità, non la correzione finita: va rifatta sugli altri programmi, e vanno aggiunti questo modo a `BROKEN` e un programma così alle prove. Vanno corretti anche `replay.h` e PIANO §3 e §5.

## 2. MEDIO: `storage.sh delete` nomina un solo file da buttare, e con il sì li butta tutti
**Dove:** `aws/storage.sh`, `nothing_lost`. Si ferma alla prima sintesi (o corsa) non raccolta e dice "Se non serve: export FNX_BUTTA_SINTESI=si". Quel sì vale per tutte, anche per quelle mai nominate.

**Prova (AWS finto):** nel deposito due sintesi, `aaa` con i tempi violati e `zzz` buona, nessuna delle due ancora immagine.
1. `storage.sh delete` → "la sintesi dcp/aaa-…/aaa.Developer_CL.tar non è ancora diventata un'immagine FPGA". Di `zzz` non dice niente.
2. Con `FNX_BUTTA_SINTESI=si` → "CANCELLATO TUTTO". È sparita anche `zzz`, che rifare costa 9-20 €.

Lo stesso con due corse e `FNX_BUTTA_RISULTATI=si`: nomina la prima, cancella tutte e due (una corsa costa circa 45 €). Medio e non alto perché servono due cose non raccolte e un sì scritto a mano.
**Rimedio:** elencare tutto quello che si perde, o far scrivere il nome di ciò che si butta.

## 3. MEDIO: una FPGA vera che non guarda il CRC o la sessione passa la ripetizione, e i documenti non lo dicono
**Prova:** i due modi di `BROKEN`, programma `dense 22 2`, ogni FPGA a turno la vera, `every` 1 e 200, `replay_many` da 18 giri come nel README:
```
does not look at the CRC: seen 0 of 4
does not look at the session: seen 0 of 4
pos not checked: seen 0 of 4
```
Le prove li vedono solo perché `replay_tests.py broken` mette un guasto nelle finte (`FAULT`), cosa che `replay_many` non fa e che `peers.h` riserva alle prove ("Only for the tests"). Ma RISULTATI §5 dice che "**due** rotture del circuito non si vedono" (credito e posto nell'anello), e la tabella del §3 mette "salta il CRC" fra quelle provate. Chi legge crede che la corsa sulla FPGA vera controlli anche il CRC: non lo fa. Neanche il controllo di `pos` è provato lì, e non è scritto da nessuna parte. Nel circuito simulato il CRC è provato dal banco `peers`: per questo è medio.
**Rimedio:** dirlo nei limiti, o aggiungere a `replay_many` un giro con un messaggio sbagliato che poi si aggiusta.

## 4. MEDIO: oltre 5 GB di file piccoli si perde tutta la corsa, non "i file oltre 100 MB"
**Dove:** `aws/on_machine.sh`, `pack`. Dopo aver tolto i file grandi non ricontrolla la misura. Se l'archivio è ancora oltre 5 GB, `save_dcp.sh put` lo rifiuta ogni volta e la macchina si spegne senza salvare. Anche la copia di ogni ora ha lo stesso limite.

**Prova:** in una copia, tutti i limiti ridotti insieme (5 GB → 1 MB, 100 MB → 500 KB), programma che lascia 20 file da 100 KB:
```
FNX|ERRORE|risultati troppo grandi per S3|restano fuori 0 file, elenco in left-out.txt
FNX|ERRORE|dcp|…/results.tar.gz oltre il limite di S3 per un file solo (5 GB)
FNX|END|ok|non salvato
```
Su S3 resta solo `STARTED`. RISULTATI §5 dice invece che restano fuori solo i file oltre 100 MB. Il limite vero è scritto solo nell'intestazione di `on_machine.sh`.
**Rimedio:** togliere file dal più grande finché ci sta, o fare più archivi.

## 5. BASSO: `collect.sh` non riesce a scaricare risultati più grandi della cartella di CloudShell
`collect.sh` scarica in `$HOME`. In CloudShell è di 1 GB: "persistent storage of 1 GB for each AWS Region … located in your home directory" ([AWS](https://docs.aws.amazon.com/cloudshell/latest/userguide/limits.html)). I risultati possono arrivare a 5 GB.

**Prova** (limite sui file al posto del disco pieno, archivio più grande del limite, macchina già spenta), due lanci di fila uguali:
```
ERRORE: AWS non ha risposto a: aws s3api get-object
[Errno 27] File too large
Non è stato cambiato altro: si può rilanciare lo stesso comando.
```
Rilanciare non serve, il messaggio dà la colpa ad AWS e l'allarme della macchina già spenta resta, perché si cancella dopo i risultati. I risultati non si perdono: restano nel deposito. `FNX_FOLDER` sposterebbe la cartella, ma non è scritto da nessuna parte.
**Rimedio:** controllare prima lo spazio e dire dove scaricare; pulire gli allarmi prima dei risultati.

## Cercato e non trovato
- Lotti di una corsa vecchia usati, `da` non controllato: non visti con `dense 22 2`, ma non ho un caso in cui la FPGA vera ne farebbe un danno. Non sono rilievi.
- Troppi crediti insieme (code da 1.024): con al massimo 64 lotti e 4 copie per FPGA non si arriva al limite.
- Una corsa sana terminata, una macchina senza allarme, un doppione: nessun caso nuovo, leggendo `launch.sh` e `collect.sh`.

**Esito: NON PULITO** (0 critici, 1 alto, 3 medi, 1 basso).
