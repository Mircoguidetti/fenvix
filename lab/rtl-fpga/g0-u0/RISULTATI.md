# G0 e U0: un banco UVM che tocca il chip a ogni ciclo, con il chip dietro il guscio (21/12/2026)

Compito: `PIANO-v4.md` fase 5, righe G0 e U0, anticipate su richiesta di Mirco del 21/12/2026. Scopo: mettere una
misura al posto della stima "con un banco UVM la velocità su lr10 scende a 1,4-2,1×" (`PIANO-v4.md` r. 391,
`testbench-clienti/velocita.py`). Macchina: questo contenitore (4 core, 15 GB). Costo: 0 €.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO):** un banco UVM scritto da noi per PicoRV32 (agente con driver reattivo e monitor,
  transazione per ogni accesso, porta di analisi, scoreboard), che legge e scrive le porte del chip a ogni ciclo,
  gira con Verilator 5.054 e UVM 2017-1.0 e con UVM 2020.3.1, con il chip in Verilator e con il chip dietro un guscio
  fatto a mano davanti al modello C++ del motore. In tutte e quattro le combinazioni: 621.533 cicli, testo `"ok\n"`,
  valore di fine 3331305460 (uguali alla fase 1), `UVM_ERROR 0`, e la stessa impronta di tutti i bit delle uscite letti
  dal banco a ogni ciclo (`68aff4b0567ced7e`).
- **Verificato (MISURATO):** il costo del banco UVM per ciclo su questa macchina: **9,0-10,0 µs** con UVM 2017 e
  **11,5-12,4 µs** con UVM 2020 (due modi indipendenti, 5 ripetizioni, scarto fra le ripetizioni sotto il 2,5%).
- **Verificato (MISURATO):** il guscio rotto apposta (uscite in ritardo di un ciclo) viene preso: il firmware non
  finisce, 4 `UVM_ERROR`. Senza questa prova l'uguaglianza non direbbe nulla.
- **Verificato (MISURATO), U0:** l'esempio Antmicro gira con UVM 2017 e 2020; con un registro (`reg_dut.v`) fra driver
  e monitor, il registro in Verilator e il registro dietro il guscio danno gli stessi confronti, uguali uno per uno.
- **STIMATO, non misurato:** la velocità su lr10. Il costo del banco è misurato, ma su un banco piccolo (un agente,
  una porta di memoria). T_VER (Verilator multithread su lr10) è RIPORTATO da Parendi, T_NOI (motore su FPGA) è il
  traguardo STIMATO del piano, il viaggio host-FPGA RT è STIMATO. Il banco UVM di un SoC grande ha più agenti: quanto
  costa per ciclo **non l'ho misurato**.
- **NON verificato:** banchi UVM pubblici di altri (U5); uscite combinatorie dietro il guscio (G3); valori X (il guscio
  passa al motore solo 0 e 1); chip con più clock; Verilator multithread per il banco; FPGA vera.

## Risposta in breve

**Sì, la strada regge con UVM, e il numero è migliore della stima.** Con il banco UVM che tocca il chip a ogni ciclo
(il caso peggiore del piano) il banco misurato costa 9-12,4 µs per ciclo, cioè il **7,7-10,3%** del tempo di Verilator
su lr10, non il 20-50% supposto. Con quel banco la velocità su lr10 contro il miglior Verilator multithread è
**2,0-2,6×** (STIMATO col costo del banco MISURATO), invece di 1,4-2,1×.

Il punto debole è uno solo e va detto: il banco è piccolo. Il conto si ribalta solo se il banco di un cliente costa
2,2-3 volte questo (quota 20%: si torna a 1,85-2,14×) o 9-12 volte (quota 50%: 1,40-1,50×). La misura che chiude il
dubbio è la stessa misura su banchi UVM pubblici più grandi (U5 del piano) o, prima, con N copie dell'agente (sotto,
"Prossimo passo").

## Versioni usate (tutte prese così come sono)

| Cosa | Da dove | Commit o versione |
|---|---|---|
| Verilator 5.054 | `lab/rtl-fpga/installa.sh` (da sorgente, hash controllato) | `bbb60a40` |
| UVM 2017-1.0 | copia nel sorgente di Verilator 5.054, `test_regress/t/uvm/uvm_pkg_all_v2017_1_0_nodpi.svh` | quella di `bbb60a40` |
| UVM 2020.3.1 | github.com/accellera-official/uvm-core | `78c06547` |
| Esempio Antmicro | github.com/antmicro/verilator-uvm-example | `e2c9b49a` |
| PicoRV32 | `installa.sh` | `ef203c2b` |
| Motore | `fase2/modello/motore.cpp`, compilato con lo stesso comando di `veloce.py` (`-O2`), usato da fuori | ramo `claude/agenti` al 21/12 |
| slang (P0) | `pyslang==9.1.0`, `--only-binary :all:`, in `/home/claude/venv-slang` | 9.1.0 |

Nessun file del motore, del compilatore o dell'interprete è stato cambiato: il guscio chiama l'interfaccia C del
modello (`fnxm_carica`, `fnxm_scrivi_v`, `fnxm_vcycle`, `fnxm_leggi_v`), la stessa di `veloce.py`.

## Come è fatto

- `guscio/prepara_pico.py`: firmware della fase 1, `picorv32.v` → FNX-IR → programma del motore (8 core, VCPL 587) →
  `pico.fnxm`, e la mappa porte → posti del motore (`mappa_pico.h`).
- `guscio/guscio_pico.sv` e `guscio_pico.cpp`: modulo con **lo stesso nome e le stesse porte di `picorv32`**. A ogni
  fronte di salita passa gli ingressi al motore, fa un Vcycle e mette sulle porte il valore dei registri dopo il fronte.
  Il banco non sa se c'è il chip o il guscio: cambia solo la lista dei file (`costruisci.sh`).
  Scorciatoia di G0, scritta nel file: vale solo per uscite che sono registri (in PicoRV32 lo sono tutte quelle che il
  banco usa); le uscite combinatorie (`mem_la_*`, `pcpi_*`, `eoi`, `trace_*`) restano a 0. Il caso generale è G3.
- `uvm-pico/`: il banco UVM (`pico_pkg.sv`, `pico_if.sv`, `tb.sv`), con lo stesso comportamento di
  `fase1/banco/banco_pico.py`, e un banco semplice senza UVM (`tb_base.sv`) con la stessa memoria e la stessa impronta.
- `guscio/solo_motore.cpp`: il motore con il guscio C ma senza Verilator, per sapere quanto costa il motore da solo.
- `misura.sh`: tempo di orologio di ogni variante, una alla volta, niente altro in esecuzione; `analisi.py` e, in un
  secondo modo, `analisi.awk` (mediane invece delle medie, frequenze in kHz).
- `rifai.sh CARTELLA_NUOVA`: tutto da zero (scarica, prepara, costruisce, prove rotte, misure, analisi, U0, P0, P1).

## G0: risultati (MISURATO, `risultati/misure.csv`, `risultati/analisi.txt`, `risultati/analisi_awk.txt`)

Tempo per ciclo di PicoRV32, media di 5 corse (tutte OK, 621.533 cicli ciascuna), un thread:

| Variante | Chip | Banco | µs/ciclo | min-max |
|---|---|---|---|---|
| `rtl-base` | Verilator | semplice, senza UVM | 0,645 | 0,634-0,664 |
| `rtl-uvm17` | Verilator | UVM 2017 | 9,633 | 9,580-9,694 |
| `rtl-uvm20` | Verilator | UVM 2020 | 12,124 | 12,070-12,212 |
| `solo` | modello C++ del motore | in C, senza Verilator | 36,876 | 36,766-37,029 |
| `gus-base` | guscio + modello C++ | semplice | 37,905 | 37,858-37,963 |
| `gus-uvm17` | guscio + modello C++ | UVM 2017 | 47,860 | 47,738-48,009 |
| `gus-uvm20` | guscio + modello C++ | UVM 2020 | 50,301 | 50,089-50,599 |

Conti (stessi numeri in Python con le medie e in awk con le mediane, differenze sotto 0,05 µs):

| Cosa | Come | UVM 2017 | UVM 2020 |
|---|---|---|---|
| costo del banco UVM per ciclo, modo 1 | `rtl-uvm` − `rtl-base` | 8,99 µs | 11,48 µs |
| costo del banco UVM per ciclo, modo 2 | `gus-uvm` − `gus-base` | 9,96 µs | 12,40 µs |
| costo del guscio in Verilator (tetto alto) | `gus-base` − `solo` | 1,03 µs | 1,03 µs |

Il modo 2 dà circa 1 µs in più del modo 1: il banco UVM costa un po' di più quando il chip è dietro il guscio (non ho
cercato il motivo; i due modi restano entro l'11%).

Cosa vuol dire la riga `solo` (36,9 µs per ciclo): è il **modello software** del motore, che simula il motore ciclo
per ciclo sulla CPU; è 57 volte più lento di Verilator su PicoRV32 ed è atteso, perché il prodotto è il motore su FPGA,
non il modello. Qui serve solo a provare il guscio e a togliere il costo del motore per differenza.

### La velocità su lr10, rifatta col costo del banco misurato (STIMATO)

Stessa formula di `testbench-clienti/velocita.py`: velocità = (T_VER + B) / (T_NOI + B + RT), con il banco a ogni
ciclo; T_VER = 107,87 µs (RIPORTATO, Parendi), T_NOI = 35,97 µs (STIMATO, traguardo 3×), RT = viaggio host-FPGA
(STIMATO). "Con G": aggiunto anche il costo del guscio in Verilator sul lato nostro.

| Banco | Quota del banco nel tempo di Verilator | RT 0 | RT 2 µs | RT 10 µs | Con G, RT 0 / 2 / 10 |
|---|---|---|---|---|---|
| UVM 2017, modo 1 (8,99 µs) | 7,7% | 2,60 | 2,49 | 2,13 | 2,54 / 2,44 / 2,09 |
| UVM 2017, modo 2 (9,96 µs) | 8,4% | 2,57 | 2,46 | 2,11 | 2,51 / 2,41 / 2,07 |
| UVM 2020, modo 1 (11,48 µs) | 9,6% | 2,52 | 2,41 | 2,08 | 2,46 / 2,36 / 2,04 |
| UVM 2020, modo 2 (12,40 µs) | 10,3% | 2,49 | 2,39 | 2,06 | 2,43 / 2,34 / 2,02 |
| stima di prima, quota 20% (26,97 µs) | 20% | 2,14 | 2,08 | 1,85 | - |
| stima di prima, quota 50% (107,87 µs) | 50% | 1,50 | 1,48 | 1,40 | - |

**Con il banco misurato: 2,02-2,60× (STIMATO), contro 1,40-2,14× della stima di prima.** Con RT fino a 2 µs si sta a
2,34-2,60×. Il 3× senza banco resta il traguardo; con questo banco a ogni ciclo si perde il 13-33%.

**Come si arriva più vicino al 3× con UVM** (già nel piano, non nuovo): il giro "corri da solo per N cicli o finché un
segnale cambia" (fase 3 e 4, C6). Questo banco tocca il chip a ogni ciclo, ma fa un accesso alla memoria ogni 4 cicli
(153.693 accessi in 621.533 cicli, MISURATO): un banco che aspetta fra due accessi lascia correre il motore.

### Prove che il confronto prende un errore (MISURATO)

| Prova | Esito atteso | Esito |
|---|---|---|
| `rotto-base`: guscio con le uscite in ritardo di un ciclo, banco semplice | errore | `G0 base: ERRORE: nessun trap in 1000000 cicli` |
| `rotto-uvm17`: stesso guscio, banco UVM | errore | 4 `UVM_ERROR` (nessun trap, testo `""`, fine 0, cicli 0), impronta `7b7be821e2cf026e` |

## U0: esempio Antmicro (MISURATO, `risultati/u0.txt`)

**Cosa non si sapeva:** l'esempio Antmicro **non ha un chip**: il driver scrive un filo e i due monitor rileggono lo
stesso filo. Per metterlo "dietro il guscio" ho messo un registro (`u0/reg_dut.v`) fra driver e monitor
(`u0/tb_reg.sv`: unica differenza con `tb.sv` dell'esempio, due istanze dell'interfaccia e il monitor di ogni agente
sulla sua). Driver, monitor, sequenza e scoreboard dell'esempio sono presi così come sono.

| Variante | UVM | Esito | Confronti dello scoreboard |
|---|---|---|---|
| `orig-17`: esempio originale | 2017 | `UVM_ERROR 0`, `UVM_FATAL 0` | 9 uguali, 0 diversi |
| `orig-20`: esempio originale | 2020 | `UVM_ERROR 0`, `UVM_FATAL 0` | 10 uguali, 0 diversi (come il 18-19/12, `mercato/uvm/RISULTATI-UVM.md`) |
| `rtl-17` / `gus-17`: registro in Verilator / dietro il guscio | 2017 | `UVM_ERROR 0` | 9 e 9, stessa lista di lunghezze di `orig-17` |
| `rtl-20` / `gus-20` | 2020 | `UVM_ERROR 0` | 10 e 10, stessa lista fra loro (`diff` vuoto) |
| `rotto-17`, `rotto-20`: guscio con l'uscita sempre a 0 | 2017, 2020 | uscita 1 | la corsa si ferma: `Null pointer dereferenced` in `sig_scoreboard.svh:24` |

Due cose trovate nell'esempio, non nostre:
- **Con UVM 2017 l'esempio fa 9 confronti, non 10**, anche tutto in Verilator senza il nostro chip: l'ultima
  transazione non arriva allo scoreboard prima della fine della fase. Uguale con e senza guscio. Non ho cercato la
  causa dentro UVM.
- **Lo scoreboard dell'esempio non conta le transazioni:** confronta `size()`, che in UVM è la capienza della coda (0
  per una coda senza limite, `uvm-core/src/tlm1/uvm_tlm_fifos.svh` r. 93-95), non `used()` (r. 102-104). Per questo
  il guscio rotto non dà un `UVM_ERROR` ma un puntatore nullo: la prova fallisce lo stesso (uscita 1), ma in modo brutto.
  La prova seria del guscio è quella di G0 (impronta di ogni bit letto, a ogni ciclo).

## P0, P1 e U5c parte 1 (accanto a G0, come dice l'ordine del piano)

- **P0 (MISURATO, `risultati/p0_slang.txt`):** slang su `guscio_pico.sv` e `guscio_reg.sv`: 0 errori, 0 funzioni di
  sistema sconosciute; solo avvisi di conversione di segno (`logic[31:0]` → `int` nelle chiamate DPI).
- **P1 (MISURATO, `risultati/p1_nm.txt`):** `nm -D --undefined-only` sulla libreria del guscio di PicoRV32: 0 simboli di
  Verilator (restano la libreria C++ e le 7 funzioni `fnxm_*` del motore). Controllo negativo: una libreria che chiama
  `Verilated::threadContextp()->time()` ne ha 5. Il controllo distingue i due casi.
- **U5c parte 1:** l'ultimo tag di Verilator oggi è ancora v5.054 (`git ls-remote --tags`, 21/12): per la regola del
  piano non si rifà.

## Stima contro tempo vero (regola "molto prima = codice da rivedere")

Stima: 11-15 h di lavoro (STIMATO, primo messaggio del thread). Tempo vero dal sì di Mirco (11:55 UTC) al codice e
alle misure finite (12:48 UTC): circa 53 minuti (MISURATO dagli orari). È **molto prima** della stima, come per la fase
1 (`REGISTRO-GSTACK.md` r. 21). Quindi, per regola, il codice si rivede da capo: revisione gstack (`review`) e revisore
esterno sul codice e su questa relazione, con la domanda "cosa manca?", prima di dirlo finito (rapporti in
`docs/rtl-fpga/g0-u0/gstack/`).

## Cosa cambia nel piano (proposta, non applicata: `PIANO-v4.md` non è un file di questo lavoro)

- r. 391 e la tabella di `testbench-clienti/STIMA.md` §2: accanto a "1,4-2,1× (UVM)" va il numero misurato
  "2,0-2,6× con un banco UVM a un agente, costo del banco MISURATO 9-12,4 µs per ciclo (G0)".
- G0 e U0 della fase 5: fatte, con questi file. G1-G4 restano: G0 è a mano e vale per uscite che sono registri.

## Prossimo passo (proposta)

Il dubbio che resta è la dimensione del banco. Misura a 0 €, 1-2 h (STIMATO): lo stesso banco con 1, 2, 4 e 8 agenti
uguali (ognuno con il suo monitor, la sua coda e il suo scoreboard), per vedere come cresce il costo per ciclo e a
quanti agenti si arriva alla quota del 20%. Poi U5 (banchi UVM pubblici che girano in Verilator) dà il numero su banchi
scritti da altri.
