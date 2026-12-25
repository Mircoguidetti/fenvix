# G4, quarto giro: gstack `review` completa, tutti gli specialisti (commit 22069f0a, diff da 386db497)

PR type: mixed (Python, SystemVerilog, script, documenti)

## Verdetto: PULITO. 0 CRITICO, 0 ALTO, 2 MEDIO, 2 BASSO
**Il risultato di G4 regge.** I due MEDI sono nella prova a caso di G3 (`fuzz_comb.py`), non nei 3 chip:
- **M1:** la classe `race` nuova non può mai scattare, per un errore di unità di tempo. Oggi quindi non nasconde niente, ma segna `WRONG` anche una corsa vera con il guscio giusto.
- **M2:** appena si corregge M1, `race` nasconde un guscio sbagliato. **M1 e M2 vanno corretti insieme:** correggere solo M1 crea un ALTO.

## Cosa ha verificato / cosa NON ha verificato
**Verificato, con comandi eseguiti da me:**
- **Corse di r4:** `chip`, `chip_sync` e `wrapper` hanno lo stesso sha256 (piccolo `ae686408…`, grande `9f4b42f3…`). `piccolo.txt` e `grande.txt` sono uguali alle uscite delle corse. `pico.txt` è `prova_pico.txt` più P0 e P1.
- **Rocket piccolo:** ho rilanciato i programmi già costruiti del chip e del guscio. Stesso `ae686408…`.
- **Vettore del banco:** ha tutte le uscite. Piccolo 37 su 37 (288 bit), grande 63 su 63 (488 bit).
- **Bit fissi:** maschere decodificate, 71 e 126. Il bit 5 di `mmio_ar_bits_addr` ora cambia.
- **Errori apposta:** l'errore `input` del grande cambia solo la seconda impronta (0 righe nella prima, 23.816 nella seconda).
- **Altri numeri:** 75 e 371 `assert`; 111 su 10.346 e 1.139 su 28.422 operazioni; 223 su 293 e 273 su 375 bit d'ingresso; tempi di `genera.py` di r4, circa 6 e 11 minuti (dagli orari dei file).
- **P0:** rifatto sul guscio piccolo, 0 errori e 0 funzioni sconosciute. Con un `$c` messo apposta dà `NOT STANDARD`.
- **`prova_fnx.sh`:** exit 0, 7 righe `ok`. `effects()` provata su 17 chip piccoli.
- **`verilator_zero_delay.sv`:** eseguito con 4 opzioni e in 2 varianti.
- **Classi di `fuzz_comb.py`:** 5 semi con il guscio giusto (193, 334, 522, 20, 22: solo `same`, `order`, una fermata voluta e uno scarto); un errore nuovo messo nel guscio; 4 semi vecchi rifatti senza `#0`.

**NON verificato:**
- `prova_g4.sh` per intero su una copia, e il guscio grande rieseguito (letti i file).
- P1 rifatto (lette le uscite) e il guscio di PicoRV32 rifatto. La sua corsa (02:50-03:03) è di prima delle ultime modifiche a `genera.py`, che nel diff toccano solo `--fnx`/`--rapporto` ed `effects()`.
- I 440 semi su GitHub Actions: la corsa risulta ancora in coda.
- Un simulatore diverso da Verilator; i 14 GB e i 300-650 MB del limite 1 di G4.
- Il comando di gstack che controlla il contratto della skill: non lanciato.

## Rilievi

### M1. MEDIO: la classe `race` non può mai scattare, e `prova_classi.py` non se ne accorge
**File:** `lab/rtl-fpga/g1-g2/fuzz_comb.py`, `late_clock` (`` '`timescale 1ns/1ps\n' ``) e `explained` (`last_values(late) == last_values(wrap)`).

**Causa:** il banco stampa l'istante con `%0t`. Con `timescale 1ns/1ps` `%0t` scrive in picosecondi, quindi 5 diventa 5000. Il commento "$time rounds to 1 ns" vale per `$time`, non per come `%0t` lo stampa. `last_values` confronta anche l'istante, quindi non è mai uguale.

**Prova 1, Verilator da solo:** `#5 $display("%0t %0d", $time, $time)` con quel `timescale` stampa `5000 5`.

**Prova 2, guscio giusto e corsa vera** (seme 203 v1 senza `#0`, `race/go3.py`):
```
committed late_clock == good wrapper: False ; same values, instants x1000: True ; with the unit corrected: True
```
Questo caso oggi esce `unstable`, perché un'altra opzione di Verilator dà le stesse righe. Una corsa vera che nessuna opzione spiega esce `WRONG`.

**Prova 3, i file dell'autore:** `/tmp/g3/fw/classes193v0/run-late0.log` comincia con `1000 change`; il chip comincia con `1 change`.

**Effetto:**
- La prova può uscire con 1 su un guscio giusto, anche nei 440 semi in coda.
- `prova_classi.py` passa a vuoto per `race`: chiede solo `WRONG`, e `race` non esce mai. Non controlla che una corsa vera venga riconosciuta.
- La frase del giro 3 in RISULTATI-g4.md ("una differenza è spiegata solo se il chip, con il clock un istante dopo, dà proprio i valori del guscio") oggi non descrive quello che succede.

**Correzione più piccola:** `initial $timeformat(-9, 0, "", 0);` nel banco di `late_clock` (provato: funziona). In `prova_classi.py`, aggiungere un caso che **deve** uscire `race`.

### M2. MEDIO, diventa ALTO se si corregge solo M1: `race` non guarda le righe `edge` e `clock`
**File:** `lab/rtl-fpga/g1-g2/fuzz_comb.py`, `last_values` (tiene solo le righe `change`) ed `explained`.

**Prova:** ho messo nel guscio un errore verosimile, i registri aggiornati al fronte con `=` invece di `<=`. Chi legge un'uscita al fronte vede il valore nuovo invece del vecchio. Nel seme 22 v1:
```
chip:    5 edge 2a44784e 0000000000000001 1 00 1
guscio:  5 edge 2a44784e 0000000000000001 0 00 1
```
Classi (`race/go2.py`); con il guscio giusto tutti e due i casi sono `same`:

| Caso | Codice di adesso | Con M1 corretto |
|---|---|---|
| seme 22 v1, 2 righe `edge` sbagliate su 42 | `WRONG` | **`race`: nascosto** |
| seme 193 v0, 9 su 54 | `WRONG` | **`race`: nascosto** |

I valori alla fine di ogni istante sono giusti, quindi il confronto passa. `prova_classi.py` non può vederlo: mette solo bit sbagliati nei fili delle uscite, che restano sbagliati fino alla fine dell'istante.

**Correzione più piccola:** per `race`, chiedere anche che ogni riga `edge` del guscio sia, nello stesso istante, una di quelle del chip o del chip con il clock in ritardo. Provata sui file (`edge.py`):
```
good 203v1    righe che nessuno dei due dà: 0 di 6
defect 22v1   2 di 42
defect 193v0  9 di 54
```
Poi aggiungere questo errore a `prova_classi.py`. Le righe `clock` (conteggio dei fronti di un'uscita) hanno lo stesso buco: vanno confrontate, oppure scritte come limite.

### B1. BASSO: `effects()` non vede `$printtimescale` né un `cover` con un'azione
**File:** `lab/rtl-fpga/g1-g2/genera.py`, `EFFECTS` e il commento sopra; RISULTATI-g4.md, limite 7 ("i `cover` no: non cambiano le righe").

**Prova** (`eff.py`, poi Verilator):
- `$printtimescale;` dà `effects []`, ma il chip stampa `Time scale of four is 1ps / 1ps`.
- `cover(x==3) $display("hit");` dà `effects []`. Il chip non stampa niente senza opzioni, ma stampa `hit` con `--coverage-user`.

I Rocket sono contati giusti.

**Correzione:** aggiungere il nodo di `$printtimescale`, contare i `cover` che hanno un'azione, e correggere la frase.

### B2. BASSO: `prova_classi.py` non è in nessuna corsa automatica e il suo risultato non è scritto
**Prova:** `grep prova_classi` in `docs` e `lab` trova solo il file stesso e la riga del giro 3 in RISULTATI-g4.md. Non è in `rifai_g12.sh`, in `github/jobs.txt` né nella tabella di RISULTATI-g3.md.

**Correzione:** una riga in `rifai_g12.sh` e una nella tabella di G3, dopo M1 e M2.

## Risposte alle domande
1. **La prova è abbastanza forte?** Sì. Uscite tutte presenti e larghe giuste, file vecchi cancellati, codici d'uscita, numero di righe e valore del programma controllati. Quello che non vede è scritto nel limite 6.
2. **P0 e P1 sono quelli del piano?** Sì. `FNX_OTHER_SIMULATOR` e il modulo in cima sono scritti, con quello che si perde.
3. **Numeri di RISULTATI-g4.md:** veri quelli controllati. Fanno eccezione la frase sui `cover` (B1) e quella sul metodo del giro 3 (M1).
4. **Correzioni del giro 3:**

| Rilievo | Stato |
|---|---|
| ALTO, `race` nasconde un guscio sbagliato | non nasconde più, ma solo perché non scatta mai: M1 e M2 |
| `order` senza valore finale | corretto |
| Ingressi contati a porte intere | corretto; `prova_ingressi.py` è giusto (corsa 2k+1 a 0, 2k+2 a 1) e i risultati sono raccontati come sono |
| `burst` | corretto: INCR, FIXED e WRAP, con WRAP solo a 2 o 4 parole e indirizzo allineato |
| `$writememh`, DPI, rapporto vuoto | corretto, anche per una DPI in un package o fuori dai moduli; resta B1 |
| 371 `assert`, tempi, bit 5 dell'indirizzo | corretti |
| `gen/` rifatto senza motivo | corretto: ora l'elenco dei file viene da Python |

5. **Classi e `#0`:**
   - Nel codice di adesso non ho trovato un difetto nascosto in `order`, `unstable` o `race`. Il difetto che `prova_classi.py` non può vedere è quello di M2.
   - **Il motivo per togliere `#0` è vero.** Il chip da solo dà `STALE` in 4 istanti su 4, anche con `-fno-gate` e `-fno-dfg`. È giusto con `--public-flat-rw`, senza `#0`, e con `<=` dopo `#0`. Il limite 8 lo racconta com'è.
   - I limiti 1 e 2 sono coerenti con i casi visti. La riga della prova a caso è vera: `jobs.txt` ha 11 gruppi da 40 semi, cioè 440, e la corsa è in coda.
6. **Consegne:** vere. In `g3-g4/CONSEGNA.md`, punto 4, "15 minuti" è il caso peggiore: RISULTATI-g4.md dice fra 11 e 15.

## Liste di gstack
- **Gate edits:** `fuzz_comb.py` cambia che cosa conta come `WRONG`. Oggi è più severo per sbaglio (M1); corretto a metà sarebbe più largo (M2). Togliere `#0` dai banchi è giustificato da una misura rifatta qui.
- **Testing, reliability, cross-cutting:** M1, M2. **Maintainability:** B1, B2.
- **Security, performance, simplification, targeted:** niente di provato.
- **Non applicabili:** API, migrazioni, design, macchine a stati, SQL, LLM.
- **Edge-case audit:** fatto da me, in linea. Nessun altro agente, nessuna modifica al codice.

Prove in `/tmp/rev55/gstack`: `mut.py`, `m-none.txt` e `m-blocking.txt`, `race/go2.py`, `race/go3.py`, `edge.py`, `eff.py`, `zd/`, `rr/`, `fnx/`.
