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
