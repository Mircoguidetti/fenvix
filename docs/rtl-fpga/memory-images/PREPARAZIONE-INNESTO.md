# Memorie riempite da file: la preparazione dell'innesto (25/12/2026)

**Aggiornamento, stesso giorno:** gli innesti A e B sono fatti, vedi [INNESTO-A.md](INNESTO-A.md) e [INNESTO-B.md](INNESTO-B.md). Questa nota racconta com'erano le cose prima; per l'innesto C vale [PASSAGGIO.md](PASSAGGIO.md).

**In breve.** Le sette modifiche sono pronte per i file di oggi, in copia. **Nei file veri non è ancora entrato niente.** La modifica 2 (compilatore) è riscritta a mano sul compilatore con i lotti, compresa la sua versione di stamattina. Le prove che passavano anche con un innesto rotto adesso si fermano. L'innesto A aspetta una cosa sola: che i lotti del compilatore entrino nel ramo comune.

Parole usate: **innesto** è portare nei file veri una modifica già provata in copia; **ramo comune** è `claude/agenti`; **lotti** sono i gruppi di invii del compilatore; **immagine** è il contenuto iniziale di una memoria. L'incarico, con cancelli e trappole, è in `docs/rtl-fpga/lavori-lanciabili/CONTROLLO-25-12-memorie.md`.

## Cosa ha verificato / cosa NON ha verificato
**Verificato:** quello che è nelle tabelle qui sotto. L'albero di prova è il ramo comune al commit a8ba0a59 unito al compilatore al commit b2678344, con il traduttore del commit 30076969 messo solo nelle copie. Dove la prova è su un altro commit, la tabella lo dice.

**NON verificato:**
- i file che cambieranno prima dell'innesto. Il compilatore può cambiare ancora: la modifica 2 si riporta sul commit che entra davvero, e le prove si rifanno lì. Dopo b2678344 il compilatore ha cambiato una prova sola (commit 63b83e15): la modifica ci entra, le prove del compilatore non sono state rifatte lì;
- una parte delle prove dello scambio e quella dell'UVM: fatte dopo, per l'innesto A (vedi `INNESTO-A.md`);
- la modifica 7 sul traduttore di oggi: lì non entra, si riporta all'ultimo innesto;
- le tappe 4, 5 e 6 di `prefixes.py` sull'albero innestato: sono del secondo innesto;
- niente su una FPGA vera.

## Che cosa c'è di nuovo
| Che cosa | Dove |
| --- | --- |
| le sette modifiche sui file di oggi. Cinque sono uguali a prima byte per byte; la 6 cambia solo nelle righe di posizione; la 2 è riscritta | `lab/rtl-fpga/memory-images/ported/` |
| le correzioni per il programma che comanda le FPGA, da mettere insieme alla 5 e alla 6 | `ported/host-v4.patch` |
| le righe che la prova d'apertura vuole per i file nati dopo | `ported/paths.txt` |
| le prove dei rami degli altri, su macchine gratuite | `github/run.txt`, `.github/workflows/memory-images.yml` |

`patches/` non è cambiata. I comandi dell'innesto, in ordine, sono nel `README.md` di quella cartella.

**Il programma che comanda le FPGA** rifiuta un programma con immagini e dice perché. La libreria dell'host saprebbe già caricarle: per accettarle serve che le sue corse a caso le provino. È un lavoro piccolo a parte, dopo l'innesto.

## Le prove che un innesto rotto passava, e che cosa fanno ora
| Prova | Prima | Adesso |
| --- | --- | --- |
| `prefixes.py` | ricostruiva sempre l'albero vecchio, e l'innesto non lo guardava | con `--tree 3=CARTELLA` prova l'albero innestato contro quello di un attimo prima; una prova sparita conta come sbagliata |
| `same.py` | se nessun circuito arrivava ai compilatori diceva "0 diversi" | si ferma se in uno dei compilatori nessun circuito arriva in fondo |
| `prove_circuits.py` | non passava dalle strade nuove del compilatore, né dai due compilatori vecchi che la modifica 2 apre (`compila_fpga.py`, `compila_v2.py`) | 3 circuiti nuovi, 43 in tutto; ognuno passa dal compilatore di oggi, anche con i lotti, in memoria e su disco, e dai due vecchi; un compilatore che ha perso i lotti è un errore |
| `rom_values.py` | solo il compilatore di oggi | anche i due vecchi |
| `faults.py` | non conosceva gli errori di una modifica riportata a mano | 18 errori nuovi; con `--graft 3` prova i 56 dell'innesto A; dice subito se un testo da cambiare non c'è più |

**Errori messi apposta:** compilatore che si ferma sempre, in un albero solo: `same.py` trova 24 differenze su 11 circuiti. Nei due alberi insieme, il caso che prima passava: si ferma, "no circuit gets to the end".

## Risultati sull'albero preparato (modifiche 1, 2 e 3)
| Prova | Risultato |
| --- | --- |
| `prove_circuits.py`, dal ciclo 0 contro Verilator | 43 circuiti, 0 sbagliati; anche sull'albero intero vecchio |
| `rom_values.py`, 1 e 2 FPGA | 68 51 34 17, poi 1 2 3 4, in tutti e tre i compilatori |
| `stops.py --graft 3` | 61 casi, 0 errori |
| `same.py`, circuiti senza immagini, byte per byte | 273 circuiti, 0 diversi; fino in fondo 218 con il v4 a 1 FPGA, 218 a 2 FPGA, 218 con la corsia |
| `prefixes.py`, tappa 3 sull'albero innestato | 24 prove, 0 sbagliate |
| `faults.py --graft 3` | 56 errori messi apposta, 56 visti |
| `opening.py` con tutte e sette le modifiche | 303 file, 0 senza una riga; 13 prove, tutte passate |
| prove del compilatore: `prove.py` con i suoi errori messi apposta, `test_batches.py`, `coverage_check.py rules` ed `errors` | tutte passate |
| `coverage_check.py mutants` sulle righe cambiate | 90 errori messi apposta, 90 visti |

## Risultati con la 5, la 6 e le correzioni per il programma che comanda le FPGA
Sul loro ramo al commit 484d4f48.

| Prova | Risultato |
| --- | --- |
| `loader.py`, il caricatore in C contro quello in Python | uguali (prima delle correzioni 5 differenze) |
| `runs.py`, `reset.py`, `map.py`, `pico.py` | passate |
| `cl.py`, corse a caso con il circuito vero | 199 su 200. La sequenza 61 è sbagliata, **anche sul loro ramo senza niente di nostro**: "a snapshot of a dead card", cioè la copia dello stato di una scheda caduta è accettata invece di dare errore. Si rifà con `tests/cl.py --first 61 --sequences 1` |
| errore messo apposta: programma con immagini accettato | visto |

La sequenza 562 di `runs.py`, che avevamo segnalato, al commit 484d4f48 passa.

## I rami degli altri
| Prova | Risultato |
| --- | --- |
| unione delle modifiche 1-3 con orologio, UVM, traduttore, programma che comanda le FPGA e compilatore (`graft_check.sh`, prima e dopo le modifiche) | tutti si uniscono; `loader.py` e `runs.py` giusti tutte e due le volte |
| unione con il ramo comune dopo l'innesto dell'orologio (c09ba66b) e il compilatore 63b83e15 | entrano senza conflitti; cambiano 4 file che lo scambio controlla, tutti della modifica 3: dopo l'innesto si rifà `make_rtl.py`, ma solo a prove passate |
| corsia: `tests.py`, e `proofs.py` p2 p3 p5 p6 p9 | 47 prove su 47; 3.600 circuiti a caso, 0 sbagliati |
| scambio, su c09ba66b: lint, ponte, reset, porta | passate |
| scambio: tutti i 271 programmi e metà del gruppo `rest` | passati sul ramo comune di prima dell'orologio (GitHub, corsa 51734639196: `cores` 0/3 1/3 2/3, `rest` 0/2) |
| scambio intero su c09ba66b, e UVM (`g4 small`) | rifatti per l'innesto A: risultati in [INNESTO-A.md](INNESTO-A.md) |

## Il cancello A
Controllato il 25/12 alle 07:40 UTC (08:40 in Italia), ramo comune al commit c09ba66b.

| Condizione | Stato |
| --- | --- |
| K1 nel ramo comune | c'è |
| orologio (E3) innestato | c'è, commit c09ba66b |
| lotti del compilatore chiusi e nel ramo comune | **manca**: nel ramo comune ci sono solo dentro `unfinished/`, come lavoro a metà; quelli buoni sono ancora nel ramo del compilatore (ultimo commit 63b83e15) |
| nessun altro sta innestando | da chiedere al coordinatore quel giorno: "Far stare 324 core nella FPGA" innesta negli stessi file |

Quindi oggi non si innesta. Quando i lotti entrano: riportare la 2 sul commit entrato, rifare le prove del README, chiedere al coordinatore, innestare 1, 2 e 3.

## Revisione
Sei giri, tabella e rilievi in `gstack/04-review-preparazione.md`. Ultimo giro: pulito. Questa nota è stata riletta da un revisore nuovo: pulita, un numero corretto.
