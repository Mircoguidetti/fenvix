# Revisione del pezzo 1 di E2 con `review`, giro 2 (24/12/2026)

**Critici 0 / alti 0 / medi 1 / bassi 2. PULITO.**
L'alto del giro 1 è risolto davvero: la prova nuova `held` controlla anche i valori delle righe fermate. Resta a metà un rilievo del revisore esterno: se non si compila il **modello** in C++, i guasti contano ancora come "visti".

Skill: gstack `review`, tutta, con tutti gli specialisti (`--all-specialists`), fatta a mano, senza altri agenti. Diff: `2c761d25..90876ba9`, letto in una copia in `/tmp/review-g2`. Percorsi sotto `lab/rtl-fpga/cl-v4-exchange/`.

## Cosa ha verificato / cosa NON ha verificato
**Verificato eseguendo** (Verilator 5.054):
- `run_tests.py`: `lint`, `port` interi; `bridge --quick`; `full:0`, `held:0`, `mirror:0`, `circuits:0`, `dense:0`; tutti e 8 i `no rst` solo con il compilatore rotto (M1);
- i 16 casi `full no rst`, con il messaggio di ognuno;
- i guasti 1, 18, 25, 42, 49, 66, 136, 137, 154-157 della lista, e 6 miei;
- quali file degli altri aprono le prove (`strace` su `bridge`, `mirror`, `circuits`, `dense`).

**Verificato leggendo:** tutto il diff; `run_tests.py`, `run_faults.py`, `cl_cores.py`, `cl_patches.py`, `reset_bench.cpp`, `bridge.py`, `lint.sh`, `make_rtl.py`, il workflow.

**NON verificato:** le serie intere (271 programmi, 32 `full`, 32 `held`, 158 guasti, `reset` e `bridge` lunghi), che girano altrove. Quindi non so se la lista dei guasti oggi finisce tutta giusta, né se i tempi stanno nei 180 minuti di GitHub.

## Sezioni e specialisti
- **Passi 1-3** (diff, chi chiama, casi limite, controlli allentati): fatti.
- **Passo 4, `specialists/cross-cutting.md`** (l'unico che c'è): fatto da me. Danno che non si annulla: nessuno trovato.
- **`gate-integrity.md`:** PL-1 e PL-2 (verde senza aver provato niente) danno M1. **Gate edits:** due punti letti, nessuno ingiustificato. La frase "più di 512 righe" della prova 4 è cambiata, ma la prova adesso chiede di più; `crowded:2` e `full:10` sono usciti da `PROGRAMS`, sostituiti da `held:0` e `held:8`.
- **Non si applicano:** passo 5 (correzioni: qui si rivede soltanto), registro e script di gstack, secondo modello (è un lavoro a parte), dati di utenti, permessi, pagamenti, database, modelli di linguaggio.

## I rilievi del giro 1, uno per uno

| Rilievo | Risolto? | Prova |
| --- | --- | --- |
| A1 ALTO, `tx_pronto` e `cr_pronto` a 1 | **Sì** | i 6 guasti: `6 faults as they should be of 6` (dettagli sotto) |
| M1 MEDIO, 12 casi `full` senza attesa vera | **Sì** | `v_fill` pretende 200 cicli di attesa in ogni FPGA, altrimenti la prova fallisce. Con `tx_pronto` a 1 si ferma proprio lì: `the machine never waits: 129 cycles` |
| B1, verde con zero programmi | **Sì** | con `cores.one` che salta sempre: `WRONG circuits 0: skipped, and it should not`. I 29 semi di `SKIPPED` sono quelli giusti: ricalcolati, insieme uguale |
| B2 ed esterno 4, `--check` e impronte | **A metà** | `--check` adesso parte per primo dappertutto (`exchange_platform.c` cambiato: `run_tests.py port` e `run_faults.py 1` si fermano, rc 1). L'elenco dei file non è completo: B1 qui sotto |
| B3, `--save` in una copia pulita | **Sì** | `run_tests.py --save mirror:0` in un clone: `results/tests.txt` scritto. In `run_faults.py` la stessa riga, letta |
| B4, quattro fili OCL | **Sì** | `bresp` visto (`OCL: bresp diverso da OKAY`), `rresp` visto (`fnxh_apri: 1`); `bready` e `rready` a 1 (156, 157) non cambiano niente: `every test passes`, come dichiarato in `SAME` |
| B5 ed esterno 3, "senza `rst`" per il motivo giusto | **Sì** | 16 casi su 16: `OLD TRAFFIC: 1-4 messages after the turn-on`, tutti messaggi vecchi contati, nessuno per un errore diverso |
| Esterno 1 MEDIO, circuito che non compila = "visto" | **A metà** | per il circuito sì: errore di sintassi nel ponte, `bridge` e `reset` dicono `it does not build`. Per il modello in C++ no: M1 qui sotto |
| Esterno 2, 0x30 e i registri del ponte | **Sì** per quelli chiesti | visti 0x0C (136), 0x10 e 0x14 (137) e, provati da me, 0x18 e 0x20/0x24. Restano i bit 0-3 di 0x08: B2 qui sotto |

**A1 in dettaglio.** Avevo due dubbi e li ho provati.
- *Il guasto si vede solo per colpa del controllo dei 200 cicli?* No. Con la soglia abbassata a 1, `held:0` fallisce lo stesso: `machine stuck`.
- *`held` controlla i valori o solo che arrivi qualcosa?* I valori. Guasto mio nel top: un bit sbagliato solo nella riga che ha aspettato.

| Prova | Esito con quel guasto |
| --- | --- |
| `mirror:0`, `crowded:0`, `full:0` | passano |
| `held:0` | `Vcycle 4, output ('o0_0', 1680): machine 39286, model 39287` |
| `held:8` | `Vcycle 5, output ('o0_0', 1024): machine 52344, model 52345` |

## Rilievi nuovi

| # | Voto | Dove | In breve |
| --- | --- | --- | --- |
| M1 | **MEDIO** | `bench/cl_cores.py:39-44, 274-286`; `run_faults.py:102-105` | se il modello in C++ non si compila, 36 guasti su 36 "visti" e `no rst` verde |
| B1 | BASSO | `sources.txt`; `PIANO.md` §1 | almeno 15 file degli altri usati dalle prove senza impronta |
| B2 | BASSO | `bench/reset_bench.cpp:108`; `run_faults.py`, gruppo `reset` | se 0x30 spegne gli errori 0-3 di 0x08, nessuna delle prove rifatte se ne accorge |

### M1. MEDIO: senza il modello, tutto risulta "visto"
`NOT_BUILT` si riempie solo in `library()`, cioè per il circuito. Prima però si compila il modello (`core-v4/modello/motore4.py`, `libreria()`), e quell'errore è un `CalledProcessError` qualsiasi. `run_faults.py` lo scarta solo se g++ scrive `error:`; se g++ viene ucciso (memoria finita) non scrive niente. Ogni guasto usa una cartella nuova, quindi ricompila il modello ogni volta.

**Prova:** un `g++` finto che si uccide solo quando compila `motore4.cpp`.
```
$ run_faults.py --processes 1 large sizes
seen   105 large, fnx_cl_f2.sv, another default: large 0: CalledProcessError: Command '['g++', ...
36 faults as they should be of 36, part 0/1, 15 s
$ run_tests.py "no rst"
ok    fault, no rst: 8 times seen, 0 not
ALL PASSED, part 0/1: no rst, 1 s
```
Nessun circuito è stato costruito. `no rst` resta verde anche quando g++ scrive `fatal error:` (provato).

- **Quanto pesa:** oggi niente, il compilatore funziona. Ma la frase in testa a `run_faults.py` ("A copy that no longer builds does not count as seen") non è ancora vera del tutto.
- **Rimedio:** in `cl_cores.one`, prima di tutto, chiamare `real_cores.motore4.libreria()` e mettere un suo errore in `NOT_BUILT`. In più, come chiedeva il revisore esterno, `run_faults.py` lanci le stesse prove sulla copia senza guasti: devono passare. Questo secondo passo manca.

### B1. BASSO: l'elenco delle impronte non è completo
`PIANO.md` §1 dice "l'impronta (sha256) di ogni file preso dagli altri". Con `strace`, le prove aprono anche questi, che in `sources.txt` non ci sono:
- `docs/rtl-fpga/isa-v4/isa-v4.csv` (le istruzioni), `docs/rtl-fpga/contratti/isa.csv`, `docs/rtl-fpga/contratti/CL.md`;
- `fase3/banco/`: `banco.cpp`, `banco_cl.cpp`, `genera.py`;
- `fase3/modello/`: `esporta.py`, `isa.py`, `modello_rif.py`, `motore.cpp`, `veloce.py`, `test/test_modello.py`;
- `fase3/rtl/`: `fnx.vlt`, `fnx_cl.sv`, `fnx_core.sv`.

**Prova:** in una copia ho cambiato `isa-v4.csv`, `banco_cl.cpp` e `motore.cpp`; `make_rtl.py --check` dice `as they should be`, rc 0.
**Rimedio:** aggiungerli come `bench`, oppure scrivere nel piano quali restano fuori.

### B2. BASSO: 0x30 potrebbe spegnere gli errori del ponte e nessuno lo vede
Il circuito è giusto. Il guasto, in `rtl/fnx4_cl.sv:161`: `err <= rst_core ? ((err & 5'h10 & ~err_spegni) | err_set) : ((err & ~err_spegni) | err_set);`
```
(False, 'every test passes')      prove: reset, mirror:0, commands:0, commands:1
```
Il banco del reset legge 0x08 ma guarda solo il bit 4. Conta perché l'host perderebbe un errore della CL proprio mentre rimette a posto la macchina, e il piano dice che 0x30 non tocca il ponte.
**Rimedio:** nel banco ricordare i bit 0-3 letti accesi: devono restare accesi finché non si scrive 0x08 o arriva il reset della shell. Aggiungere il guasto alla lista.

## Controllato e giusto
- I conti scritti in `cl_cores.py` tornano: con le macchine legate 3 × 339 righe più 3 contatori = 1.020, meno 381 nell'anello = 639, meno 508 = 131.
- "With fewer lanes the collection needs more steps than it has" è vero: con CN = 2 il caricatore rifiuta il programma, `raccolta di 5425 passi`.
- `check` non è più un gruppo a parte, ma gira sempre; `run.txt` è aggiornato e nessun documento usa il nome vecchio.
- Le correzioni non toccano `rtl/`: il circuito è quello del giro 1.

Pre-Landing Review: 3 issues (0 critical, 3 informational).

PULITO
