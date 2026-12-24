# Revisore esterno, risultati finali, giro 2 (24/12/2026)

Ho ricevuto solo i file e la domanda. Copia di lavoro: `/tmp/review-e5/repo`, commit `940e037d`. Niente è stato cambiato nel repository, a parte questo file.

## Cosa ha verificato / cosa NON ha verificato
**Verificato, eseguendo:**
- i cambi del §3 su circuito, `fai_ponte.py`, `sorgenti.txt`, `fai_aws.py` (con i file rifatti), `lint_f2.sh`, `make_rtl.py` e `sources.txt`;
- dopo i cambi: `fai_ponte.py`, `fai_aws.py --controlla`, `test_aws_finto.sh`, `lint_f2.sh`, la lista di `guasti4.py` (solo se i testi ci sono), `core_alone.py` sui programmi `quarters`;
- i numeri del §1, contro `/tmp/runs/` e `results/space.txt`.

**Verificato, leggendo:**
- la sequenza per l'host, contro `SCAMBIO.md` §4 regola 7 e `rtl/fnx4_cl.sv`;
- `prova_mappa` di `test_cl.py`, contro `CL.md` e `fnx_cl_mappa.h`: questi due file non li ho cambiati;
- gli script pubblici di AWS al commit fissato: `encrypt.tcl` copia anche i `.svh`, quindi `fnxs_crc.svh` arriva alla sintesi;
- la tabella del §4, contro i rapporti in `gstack/`.

**NON verificato:**
- `rapporti.tcl`, `prova_rapporti.py` fino in fondo e `test_macchina.sh`: su questa macchina manca `tclsh` 8.6;
- `stima_yosys.py` e `tempi_yosys.py` dopo i cambi, e le prove lunghe: non le ho rifatte;
- `@PAIR@`, `@FAULTS@`, `@FINAL@`: corse non finite. In `/tmp/runs/run3.txt` i 12 guasti del gruppo `core` risultano non provati (il banco non partiva): l'esito buono deve venire dalla corsa 5;
- Vivado e la shell vera.

## Rilievi

### 1. MEDIO: fatto il riporto come dice il §3, una parte delle prove di qui prova la copia vecchia e dice "giusto"
**Dove:** `RISULTATI.md` §3, riga "`cl-v4-exchange/make_rtl.py`, `sources.txt`"; `bench/core_alone.py:30,87`; `bench/bridge.py:15,48`; `run_faults.py:110,121`; `make_rtl.py:174` (`cl_files`).

Il §3 dice di far puntare `sources.txt` ai file veri e di svuotare `GENERATED`. Non dice che cosa fare della cartella `rtl/` e dei banchi, che la leggono per nome.

**Prova.** Fatti i cambi, ho messo un errore nel core **vero**, `core-v4/rtl/fnx4_core.sv` (`mem_quarto <= m_wa[1:0]`, cioè il guasto 168 della lista), e ho rifatto le impronte con `make_rtl.py`:
```
make_rtl.py --check                              ok
core_alone.py model --only quarters              20 programs, 0 wrong          <- legge cl-v4-exchange/rtl/
XCL_RTL=.../core-v4/rtl  (stesso comando)        1 programs, 1 wrong (1 because the circuit differs)
```
Le altre conseguenze:
- `core_alone.py pair` si ferma: `AssertionError: registers of the core: {'mem_riga', 'mem_quarto', 'mem_oltre', 'mem_q'}`;
- `cl_files('/tmp/faulty-copy')` non restituisce nessun file della copia (0 su 18): i guasti in macchina, ponte e top non entrano più nel circuito intero;
- `bridge.py` cerca i testi di oggi in `prove_ponte.py` e `macchina_finta.sv`, che il §3 dice di cambiare (questo l'ho solo letto).

**Perché non è alto:** `pair` si ferma e si vede, `prove4.py` prova ancora il core vero, e i programmi sulla CL intera leggono i file veri.

**Cura:** nella stessa riga del §3 aggiungere: si toglie `rtl/`; `core_alone.py`, `bridge.py`, `cl_files` e `run_faults.py` prendono i file veri; `pair` e `space.py` tengono una copia del core di oggi come confronto.

### 2. BASSO: `lint_f2.sh` si ferma anche con `fnxs_crc.svh` nell'elenco
**Dove:** `RISULTATI.md` §3, righe `sorgenti.txt` e `lint_f2.sh`; `core-v4-shell/lint_f2.sh:14`.

**Prova.** Con l'elenco del §3 e il top nuovo:
```
%Error: .../scambio-pcim/rtl/fnxs_send.sv:59:12: Cannot find include file: 'fnxs_crc.svh'
```
Con `-I scambio-pcim/rtl` in più passa, con 0 avvisi. In più il nome del top è scritto a mano anche qui (`$F2/fnx_cl_f2.sv`): se resta, senza il filtro il lint si ferma con `PINMISSING` su `tx_v` e gli altri fili. Si ferma sempre, quindi non dà una risposta sbagliata.

**Cura:** aggiungere alla riga di `lint_f2.sh`: la cartella `scambio-pcim/rtl` fra gli `-I`, e il top che punta alla copia v4.

### 3. BASSO: la sequenza per l'host non dice che i passi 2 e 3 valgono per ogni FPGA
**Dove:** `RISULTATI.md` §3, "Il `rst` dei core", punti 2 e 3; `SCAMBIO.md` §4, regola 7.2: "`rst` a **tutti** i core".

"Tutte le FPGA" è scritto solo al punto 1. Il registro 0x30 azzera solo i core della sua FPGA.

**Controesempio:** 2 FPGA, `rst` solo alla prima. Nella seconda restano in coda le righe vecchie, e dopo l'accensione partono. È il caso "senza `rst`" del §1, dove 16 casi su 16 falliscono.

**Cura:** "in ogni FPGA" ai punti 2 e 3.

### 4. BASSO: `run_tests.py` può ancora dire "ALL PASSED" senza aver provato niente
**Dove:** `run_tests.py`, `programs()` e il controllo `len(OUT) == 1`.

**Prova:**
```
$ run_tests.py --processes 1 circuits:2
ok    circuits: 0 programs, 1 skipped (they do not compile for these sizes), 0 wrong, 0 cycles, 0 lots with the host
ALL PASSED, part 0/1: circuits:2        rc 0
```
Il controllo guarda se c'è una riga, non se un programma è partito. I numeri del §1 non ne risentono: le corse vere hanno 271 programmi fatti e 29 saltati.

**Cura:** un gruppo con 0 programmi fatti è `WRONG`.

## Che cosa ho provato senza trovare errori
- **271 programmi:** le tre parti di `run3.txt` danno 93 + 89 + 89 = 271 fatti, 29 saltati, 13.818.842 cicli, 31.026 lotti. Tornano anche i 24 semi di 0x30, i 4 di `port`, i 32 + 32 casi di `full` e `held`, i 16 su 16 senza `rst`.
- **Core da solo:** `model.txt` e `random.txt` danno 2.042 programmi, 0 sbagliati, 240 coppie. "Riga intera a caso": 20 su 20 sbagliati.
- **Spazio:** 5 e 2, 21 e 0, 13 e 1 sono in `space.txt`; 12,5 − 5 = 7,5 per core, cioè 480 con 64 core.
- **Il riporto:** `fai_ponte.py` con l'elenco `BRIDGE` dà un ponte identico, byte per byte, a `rtl/fnx4_cl.sv`. `fai_aws.py` rifà i 7 file (21 file della corsa) e `test_aws_finto.sh` dice OK. In `guasti4.py` manca solo il testo già scritto nel §3.
- **Top vecchio con il ponte nuovo:** il lint senza il filtro si ferma, come dice il §3.
- **Ordine per l'host:** spento, `fermo`, `rst`, 1 ms, anelli azzerati, sessione nuova, accensione, caricamento. È quello della regola 7. Il bit 4 si accende solo con 0x30 a 1 o mentre ci si scrive 1, e si spegne scrivendo 0x10: come è scritto.
- **"Visto" senza circuito:** in `run_faults.py` un banco che non parte finisce in "UNSEEN" (è successo davvero ai 12 guasti `core` di `run3.txt`), e le stesse prove devono passare sul circuito senza guasti. Non ho trovato controesempi.
- **Tabella del §4:** uguale ai rapporti, giro per giro.

Voti: CRITICO 0, ALTO 0, MEDIO 1, BASSO 3.

PULITO
