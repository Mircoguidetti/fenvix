# gstack review (full, --all-specialists): T7, compilatore per F FPGA

- Skill: gstack `review` 1.111.7.0, "full review" con `--all-specialists`, 16/12/2026 (log
  `e652075b-fdcd-4341-81bf-77dd55215543`). Diff `63b8170^..cd00aaa` e seguenti: `lab/rtl-fpga/fase2/compilatore/`
  (nuovi `anticipa.py`, `dividi_fpga.py`, `compila_fpga.py`; `calendario.py` e `compila.py` con `xinvio`/`XSEND`;
  prove `test_anticipa.py`, `test_compila_fpga.py`, `test_guasti_fpga.py`), `modello/prova_rocket_cpp.py`,
  `prova_pico_cpp.py`, `test/test_compilati.py` (`--F`, `--fpga`), `analisi/misura_fra_fpga.py`,
  `risultati/fra-fpga.txt`, `FRA-FPGA.md` §7.
- Specialisti in due agenti: A (checklist, testing, testing-reliability, reliability, state-machines, targeted,
  security), B (checklist, maintainability, performance, api-contract, simplification, cross-cutting, data-migration,
  più il piano contro il codice). Codex non installato: revisore esterno = istanza nuova di Claude (solo file e domanda).
- Il codice è finito molto prima della fascia della stima (circa 1 h contro la stima di §5): per la regola del
  progetto la revisione è "da capo" e chiede anche cosa manca rispetto al piano.
- Approvazioni dentro la skill: *deciso da Claude, da rivedere*; nessuna rientra nei casi 1-5.

## Giro 1
A: **PULITO** (2 MEDI, 2 BASSI). B: **PULITO** (1 MEDIO, 5 BASSI, 2 note). Revisore esterno: **PULITO** (1 BASSO).

| # | Fonte | Voto | Rilievo | Azione |
|---|---|---|---|---|
| 1 | A | MEDIO | `senza_iperarchi` passava comunque da KaHyPar (le uscite creavano reti): la guardia non era provata | il circuito della prova non ha uscite sui registri; `info['divisione']` dice quale strada ha diviso e la prova chiede `guardia`; guasto nuovo "guardia senza iperarchi tolta": preso |
| 2 | A | MEDIO | alfa arrotondato da `max(1, round(w))`: alfa = 0,25 diventava 1 | pesi degli iperarchi x 4 (`SCALA`) prima di arrotondare |
| 3 | B | MEDIO | prova 5 incompleta (64 core, alfa 0,25 e 4, picco di memoria) mentre §7 diceva "fatto" | `--alfa` in `misura_fra_fpga.py`; misure alfa 0,25 / 1 / 4 sui Rocket piccolo e grande e picchi in `risultati/fra-fpga.txt` e §7; il 64 core finiva la memoria (sopra 6 GB): ora si tiene solo il VCPL di ogni k e il k scelto si ricompila; corsa del 64 core in §7 |
| 4 | A ed esterno | BASSO | un ingresso del chip chiamato `x:...` dava KeyError | errore chiaro all'inizio di `compila_fpga` |
| 5 | A | BASSO | `test_anticipa --fase1` scritto nel testo ma mancante | aggiunto (35 casi, uguali) |
| 6 | B | BASSO | il picco di 2.760 MiB in cima al piano era del prototipo con numpy | scritto in cima al piano |
| 7 | B | BASSO | un oggetto `DivisioneFpga` passato come `divisione` era ignorato | accettato (sul FNX-IR con tutte le letture anticipate, scritto nel testo) |
| 8 | B | BASSO | km1 della voce B senza alfa | `alfa` passato anche a `dividi_fpga(..., fissa=...)` |
| 9 | B | BASSO | lista `info` inutile in `dividi_fpga` | tolta |
| 10 | B | BASSO | commento con `test_guasti_anticipa.py` | corretto in `test_guasti_fpga.py` |
| 11 | B | nota | ricerca O(R²) del padrone in `compila_fpga` | tolta |
| 12 | B | nota | la FPGA 0 riceve tutti gli ingressi del chip | scritto in §7, non cambiato (come nel piano) |
| 13 | Claude | - | intestazione del piano superata ("solo F = 1", "NON verificato VCPL") e casi della fase 1 solo a F = 2, 4 | intestazione aggiornata; F = 8 aggiunto (102 compilazioni uguali, 3 non stanno) |

Prove dopo le correzioni (MISURATO): `test_compila_fpga.py 300 --fase1` uguale (300 circuiti, 102 casi della fase 1);
`test_anticipa.py 1500 --fase1` 0 differenze, Rocket piccolo 2.000 cicli uguale; `test_guasti_fpga.py` 21 su 21.

## Giro 2 (sulle correzioni del giro 1, diff `cd00aaa..0b86091`)
A: **PULITO** (1 MEDIO, 2 BASSI). B: **PULITO** (1 MEDIO, 2 BASSI). Revisore esterno nuovo: **PULITO** (1 MEDIO, 1
BASSO). Rifatti da loro: tutte le prove (uguali), le misure alfa, la tabella di §7 col codice nuovo; A con 4 semi di
KaHyPar per alfa; l'esterno con 3.000 + 2.000 + 1.500 circuiti in più (generatore più duro, 33-64 bit) e la corsa del
grande a F = 8: 0 differenze.

| # | Fonte | Voto | Rilievo | Azione |
|---|---|---|---|---|
| 1 | A e B | MEDIO | la correzione della memoria era scritta come la soluzione del 64 core: pesa il 10-13% (A: piccolo 116 -> 101 MiB, grande 269 -> 241) e il 64 core supera ancora 6 GB | §7 riscritto con i numeri di A; la corsa del 64 core è finita (44 min, picco 5.999 MiB) ed è scritta con i suoi numeri; memoria e VCPL della FPGA 7 passano a T6 |
| 2 | esterno | MEDIO | i numeri del grande a F = 8 in §7 erano del codice prima dei pesi x 4 (ora VCPL 2.174, copie 11.296, 3.291 parole) | tabella corretta; corsa lunga rifatta col codice nuovo (26.000 cicli uguali, programma giusto) in `risultati/fra-fpga.txt` |
| 3 | A, B, esterno | BASSO | picchi "66" e "142-154 MiB": nel file sono 63-66 e 142-151 (154 veniva da una corsa non tenuta) | corretti |
| 4 | B | BASSO | controllo `x:` in `pezzo` ormai morto | tolto |
| 5 | A | BASSO | rami nuovi senza prova (`x:` e DivisioneFpga data) | prova `rami_della_chiamata` e 2 guasti nuovi: presi (23 su 23) |

Prove dopo le correzioni (MISURATO): `test_compila_fpga.py 300 --fase1` uguale (102 casi della fase 1);
`test_guasti_fpga.py` 23 su 23.

## Giro 3 (sulle correzioni del giro 2, diff `0b86091..ba2e0e1`)
A: **PULITO** (1 BASSO). B: **PULITO** (1 MEDIO, 1 BASSO). Revisore esterno nuovo: **PULITO** (0 rilievi). Rifatti da
loro: prove (23 guasti su 23), tutta la tabella di §7 col codice di oggi (uguale), coerenza dei numeri del 64 core.

| # | Fonte | Voto | Rilievo | Azione |
|---|---|---|---|---|
| 1 | B | MEDIO | §3 chiede il 64 core anche a F = 4 e un tentativo a F = 2; non fatti e tolti dal "NON verificato" | rimessi nel "NON verificato" e in §7, passano a T6 |
| 2 | A | BASSO | la corsa del 64 core è partita col `compila_fpga.py` di `0b86091` (sha 8e95cc2c), non con lo sha scritto sopra | scritto nel file dei risultati (cambia solo il controllo `x:` morto) |
| 3 | B | BASSO | "gli ultimi guasti": la guardia è a metà lista ed è presa perché KaHyPar cade | testo corretto |
