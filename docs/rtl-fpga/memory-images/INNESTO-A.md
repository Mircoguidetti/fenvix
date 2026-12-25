# Memorie riempite da file: l'innesto A (25/12/2026)

**In breve.** Le modifiche 1, 2 e 3 sono nei file veri: lettori del circuito, compilatore e modelli delle fasi 2 e 3 sanno partire con una memoria già piena. Chi non usa memorie riempite da file non vede nessuna differenza. **Un circuito Verilog con `$readmemh` però si ferma ancora:** il traduttore apre per ultimo, con l'innesto C.

Parole usate: **innesto** è portare nei file veri una modifica già provata in copia; **ramo comune** è `claude/agenti`; **immagine** è il contenuto iniziale di una memoria; **impronta** è un codice che cambia se il file cambia. Regole e prove da fare: `docs/rtl-fpga/lavori-lanciabili/CONTROLLO-25-12-memorie.md`, paragrafo 1.

## Cosa ha verificato / cosa NON ha verificato
**Verificato:** quello che è nella tabella, sul ramo comune al commit 73e28dc2 (lotti del compilatore chiusi, orologio innestato) con le tre modifiche sopra. Prima del push il ramo comune era andato avanti (940e6d6e, solo documenti e piccoli programmi di `lavori-lanciabili`): `prove_circuits.py`, `same.py` e l'unione con i rami in corso sono state rifatte lì, con lo stesso risultato; `faults.py` e il Rocket piccolo no. Una parte dello scambio (corsa 51746072490) è girata sul commit c09ba66b: i file dello scambio, del core, dei modelli e la modifica 3 sono gli stessi. Dove serve partire dal Verilog, in due copie c'era il traduttore del commit 30076969, e in quella innestata la modifica 7: nel commit dell'innesto non ci sono.

**NON verificato:**
- le prove del circuito con gli errori messi apposta (`run_faults.py`, `guasti4.py`): il Verilog non è cambiato, e i programmi di prova dello scambio danno lo stesso esito con i modelli nuovi;
- P4 della corsia (`mutations.py`, 1.277 errori messi apposta nel compilatore della corsia) non è stata rifatta: quel codice non è cambiato. Va rifatta con l'innesto B, che cambia i file della corsia. P6 sul Rocket intero non è stata fatta;
- chip grandi con immagini: tempo e memoria del compilatore non misurati;
- niente su una FPGA vera.

## Le prove
| # | Prova | Risultato |
| --- | --- | --- |
| 0 | `prove_circuits.py`, dal ciclo 0 contro Verilator | 43 circuiti, 0 sbagliati |
| 0 | errori messi apposta (`faults.py --graft 3`), compresi i tre chiesti: solo la prima immagine, valore tagliato a 8 bit, fermata con parole larghe | 56 su 56 visti |
| 1 | `rom_values.py` 1 e 2 FPGA; `stops.py --graft 3`; `prefixes.py` tappa 3 | valori giusti; 61 casi, 0 errori; 24 prove, 0 sbagliate |
| 1 | compilatore: `prove.py`, `test_batches.py`, `coverage_check.py rules` ed `errors` | tutte passate |
| 1 | errori messi apposta sulle righe nuove del compilatore (`changed_mutants.py`) | 97 errori nuovi su 1.700: 7 già spiegati in `mutants.txt`, 90 provati, 0 sfuggiti |
| 1 | corsia (`lane-compiler/README.md`): `tests.py`, P1, P2, P3, P5, P6, P9, PicoRV32 intero per P1, P5, P6, P7 e P8, Rocket intero per P1, P5, P7 e P8 | `tests.py` 47 su 47, rifatta sul commit pronto; le altre tutte passate |
| 1 | scambio (`run_tests.py`) | tutti i gruppi passati, 0 programmi sbagliati: parte su GitHub (corse 51746072490 e 51762038394), parte nel container |
| 2 | `same.py`, circuiti senza immagini, byte per byte, contro il ramo comune di un attimo prima | 273 circuiti, 0 diversi; fino in fondo 218 con il v4 a 1 FPGA, 218 a 2 FPGA, 218 con la corsia |
| 3 | impronte rifatte dopo le prove: `cl-v4-exchange/sources.txt` (4 file) e `lane-compiler/sources.txt` | con un file cambiato dopo, il controllo e `run_tests.py` si fermano |
| 4 | rami in corso uniti in copia: traduttore 0e81a854, programma che comanda le FPGA cf7e81b5, "Unseen faults" f5272212, meno Block RAM 646dfc06, memorie grandi c13db8e5, preparazione dello scambio nella Fase 2 f3597de0 | si uniscono tutti; `loader.py` e `runs.py` giusti prima e dopo |
| 4 | `g4/prova_g4.sh` sul Rocket piccolo | passa: 0 cicli diversi dal chip; i tre errori messi apposta sono visti. Fatto nel container: su GitHub (corsa 51762038394) Maven ha rifiutato lo scaricamento, errore 429 |
| 5 | gstack `review` e revisori esterni | `gstack/05-review-innesto-A.md`, ultimo giro pulito |

## Che cosa cambia per chi lavora nel ramo comune
- `fnxir 100` e `102`, `isa` 101 e 102: contratti in `FNX-IR.md` §6, `FNX-IR-v2.md` e `ISA.md` §8.1. Chi non le conosce si ferma: serve `images=True`.
- `mutants.txt`: 3 righe nuove e 4 cambiate; `rules_batches.txt`: 1 riga cambiata. Chi rifà il controllo di quei file parte da qui.
- L'UVM, la corsia, il core v4 e l'host si fermano davanti a un'immagine fino all'innesto B.

## Dopo
L'innesto B è fatto: [INNESTO-B.md](INNESTO-B.md). L'innesto C è in [PASSAGGIO.md](PASSAGGIO.md), scritto per chi ha solo il repository.
