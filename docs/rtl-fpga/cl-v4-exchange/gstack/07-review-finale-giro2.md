# Revisione finale di E2, giro 2, con `review` (24/12/2026)

**Critici 0 / alti 0 / medi 2 / bassi 1. PULITO.**
I rilievi del giro 1 sono risolti, tranne due corretti solo in parte: sono M1 e M2 qui sotto. Il circuito non è cambiato. `run_faults.py` adesso rifiuta un banco che non parte. I due medi sono nella lista dei cambi (§3): non pesano oggi, ma vanno corretti **prima** di fare il riporto.

Skill: gstack `review`, tutta, con `--all-specialists`, fatta a mano, senza altri agenti. Diff: `126a10d9..940e037d`. Copie di lavoro in `/tmp/review-g5`.

## Cosa ha verificato / cosa NON ha verificato
**Verificato eseguendo** (Verilator 5.054):
- `run_faults.py` sui guasti 127, 145, 169 e 172 (tutti visti, per il motivo giusto) e con il modello che non può partire (rifiutato);
- le regole `PROOF` contro le 162 righe "seen" di `/tmp/runs/run3.txt`;
- i quattro comandi che prima davano "passato" con zero prove;
- il §3 seguito in una copia: core, ponte, macchina, top v4, `sorgenti.txt`, `fai_ponte.py`, `fai_aws.py`, `make_rtl.py`, `sources.txt`. Poi `lint_f2.sh`, `test_aws_finto.sh` e le prove di qui.

**Verificato leggendo:** `RISULTATI.md`, `SCAMBIO.md` §4 regola 7, `rtl/fnx4_cl.sv`, `fnx_host.c`, `rapporti.tcl`, `prova_rapporti.py`, `stima_yosys.py`, i comandi AWS e gli script del kit di AWS.

**NON verificato:**
- le corse in corso (@PAIR@ @FAULTS@ @FINAL@), `results/tests.txt` e `results/faults.txt`, che non ci sono ancora;
- gli altri guasti del core. Il 163 non era finito quando ho fermato la mia prova, dopo 7 minuti in tutto, con la macchina occupata;
- `rapporti.tcl` e `test_macchina.sh` eseguiti: qui il programma Tcl manca. `prova_rapporti.py` e `stima_yosys.py` li ho solo letti;
- che cosa farebbe Vivado;
- le modifiche a `CL.md` e a `fnx_cl_mappa.h`: lette, non applicate.

## Sezioni e specialisti
- Passi 1, 3 e 4 (`cross-cutting.md`): fatti. Danno che non si annulla: nessuno nel codice. Il rischio di pagare la sintesi del circuito sbagliato adesso è scritto nel §3.
- `gate-integrity.md`: i controlli cambiati sono tutti più severi. **Gate edits:** none.
- Non si applicano: passo 5 (qui si rivede soltanto), registro e script di gstack, secondo modello (il revisore esterno è a parte), dati di utenti, permessi, database, modelli di linguaggio.

## I rilievi del giro 1
| Rilievo | Risolto? | Prova |
| --- | --- | --- |
| 06 M1 e 06b 3, file che mancano nel §3 | **In parte** | le righe ci sono. Restano due buchi: M2 |
| 06 M2 e 06b 2, le prove di qui si fermano dopo il riporto | **In parte** | la riga c'è, ma seguita alla lettera dà un "tutto passato" falso: M1 |
| 06 M3 e 06b 8, `rapporti.tcl` | **Sì** | il §3 nomina `pezzo`, `per_pezzi` e la classe da decidere |
| 06 M4 e 06b 1 (**ALTO**), top vecchio nei comandi AWS | **Sì** | con `F2` cambiato, `lancia.sh` ha il top v4 e i file dello scambio; `test_aws_finto.sh`: `OK` |
| 06 M5 e 06b 5, guadagno | **Sì** | 12,5 − 5 = 7,5 per core, × 64 = 480 |
| 06 B1, `fnxs_crc.svh` nell'elenco | **In parte** | scritto, ma a `lint_f2.sh` non basta: M2 |
| 06 B2 e 06b 4, bit 4 | **Sì** | la sequenza non gira più all'infinito. Resta un dettaglio: B1 |
| 06 B3, percorso più lungo | **Sì** | 7,05 contro 7,01: meno dell'1 % |
| 06b 6, banco che non parte = guasto "visto" | **Sì** | stesso comando di allora: `UNSEEN 162 ... the test does not start`, `0 faults as they should be of 1` |
| 06b 7, "passato" con zero prove | **Sì** | tutti e quattro i comandi danno rc 1 |

## `run_faults.py`: le regole reggono?
- **Contro le 162 righe:** 156 vanno bene, 4 sono i guasti che non cambiano niente, 2 no (127 e 145), perché in quella corsa il testo era tagliato. Rifatti adesso: **visti tutti e due**, per il motivo giusto.
- **Un banco che non è partito può contare come visto?** Non ho trovato un caso. Se un errore è uguale con e senza guasto, lo ferma la copia senza guasti, che adesso c'è in ogni parte.
- **Un guasto vero può essere rifiutato?** Nelle 162 righe, nessuno. Se succedesse uscirebbe `UNSEEN` e la corsa fallirebbe: si vede.

## Rilievi nuovi

### M1. MEDIO: fatto il riporto come dice il §3, cinque gruppi di prove guardano una copia vecchia e dicono "tutto passato"
`RISULTATI.md:80`. La riga dice: `sources.txt` ai file veri, impronte rifatte, `GENERATED` vuoto. Non dice che cosa fare di `cl-v4-exchange/rtl/`. Ma `bench/bridge.py:15` e `bench/core_alone.py:30` leggono i file da lì, non da `sources.txt`. Con `GENERATED` vuoto nessuno confronta più quella copia con i file veri.

**Prova,** fatto il riporto in una copia: ho tolto dal ponte **vero** le due righe che accendono il bit 4, e rifatto le impronte.
```
$ run_tests.py --quick reset lint full:0
ok    register 0x30 and bit 4 of 0x08: 31963 resets of the cores, 7249 with something lost ..., all seen
ok    lint ...        ok    full: 1 programs ... 0 wrong
ALL PASSED
```
Anche con 0x30 che non fa niente nel ponte vero, `reset` passa. Se gli si dà quel file, lo vede: `ERROR at cycle 121: 0x30 is 1, the reset of the machine 0`.

Altri due effetti, che però si vedono:
- i guasti messi in quella copia non arrivano alle prove che leggono `sources.txt`: `UNSEEN 145 ... every test passes`;
- `pair` si ferma (`AssertionError: registers of the core`), perché il "core di oggi" è diventato quello nuovo.

- **Quanto pesa:** il giorno del riporto le copie sono uguali, quindi il risultato è giusto. Diventa falso al primo cambio fatto dopo nel ponte o nel core. Per questo è medio e non alto.
- **Rimedio:** nella riga 80 aggiungere: "si cancella `cl-v4-exchange/rtl/`; `bridge.py`, `core_alone.py`, `cl_files` e `run_faults.py` devono prendere i quattro file dai posti veri; `pair` si toglie, o tiene una copia ferma del core di prima".

### M2. MEDIO: `lint_f2.sh` e i guasti del ponte si fermano anche seguendo la lista
**a) `lint_f2.sh`** (`RISULTATI.md:65` e `85`). La riga 65 fa capire che con `fnxs_crc.svh` nell'elenco funziona. **Prova,** con il file nell'elenco:
```
%Error: .../fnxs_receive.sv:48:12: Cannot find include file: 'fnxs_crc.svh'
```
Manca la cartella `scambio-pcim/rtl` fra quelle in cui cercare (`-I`). In più il top di oggi è scritto a mano anche qui (`lint_f2.sh:14`), come in `fai_aws.py`: aggiunta la cartella e tolto il filtro, escono 22 avvisi `PINMISSING`. Con `-I` e il top v4 passa, 0 avvisi.

**b) `prove_ponte.py --guasti`** (`RISULTATI.md:82`). Usa un guasto di `fase3/banco/test_guasti_cl.py:56` il cui testo nel ponte nuovo non c'è più. `bridge.py` non lo cambia. **Prova:**
```
AssertionError: guasto non applicabile: «aw_a == OCL_ERRORI) err_spegni = w_d[3:0];» c'è 0 volte
```
Il programma si ferma lì. Gli altri 57 testi ci sono.

- **Quanto pesa:** si vede subito, niente risposte sbagliate. Ma il §3 dice che bastano quei cambi.
- **Rimedio:** riga 85: "togliere il filtro, aggiungere `-I` di `scambio-pcim/rtl`, puntare al top v4". Riga 82: "il guasto «errori: si spengono tutti» va riscritto con `w_d[4:0]`".

### B1. BASSO: sequenza per l'host, il punto 3 cancella senza leggere e lascia accesi gli altri bit
`RISULTATI.md:96` e `98`. L'ordine è giusto secondo la regola 7. Due dettagli:
- **Il controllo del punto 5 non scatta mai.** Il bit 4 si accende solo con 0x30 a 1, o mentre ci si scrive 1 (`rtl/fnx4_cl.sv:336-337`). Dal punto 2 in poi 0x30 è 0. Una richiesta persa si vede quindi solo **prima** del punto 3, che la cancella senza guardarla. Non fa danni, perché dopo si ricarica tutto.
- **I bit 0-3 restano.** Il `rst` dei core non li spegne. Se un programma di prima ne ha lasciato uno acceso, il caricamento torna sempre `FNXH_ECL` (`fnx_host.c:104` e `109`: `if (err) return FNXH_ECL`).
- **Rimedio:** punto 3: "leggere 0x08 e annotarlo, poi scrivere 0x1F e rileggere 0". Punto 5: "se 0x08 non è 0, il caricamento non vale: si riparte dal punto 1".

## Controllato e giusto
- `model` e `random`: 2.042 programmi, 0 sbagliati, 240 coppie di quarti (`/tmp/runs/model.txt`, `random.txt`).
- `fai_ponte.py` con l'elenco `BRIDGE` dà un ponte uguale, byte per byte.
- `fnxs_crc.svh` arriva anche a Vivado: `encrypt.tcl` del kit copia i `.svh` accanto agli altri file. Che Vivado lo trovi lì non l'ho provato.
- Il testo da cambiare di `stima_yosys.py` in `fnx4_per_cl.sv` c'è ancora. Nei guasti del core manca solo quello già scritto nel §3.
- La tabella del §4 per il giro 1 dei risultati è uguale ai due rapporti.

Pre-Landing Review: 3 issues (0 critical, 3 informational). Gate edits: none.

PULITO
