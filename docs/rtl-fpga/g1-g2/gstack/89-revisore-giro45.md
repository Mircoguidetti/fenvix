# Revisore esterno, giro 45 (HEAD 647f7147 contro c2c8a622, solo lab/rtl-fpga/g1-g2)

PR type: mixed (Python, script e casi di prova, documenti).

## Verdetto: PULITO (0 CRITICO, 0 ALTO, 0 MEDIO, 0 BASSO provati)

Pre-Landing Review: No issues found.

## Risposte
1. **directives.py: no, le righe cambiate non rompono il contratto, e non ho trovato una forma che resti aperta.** In Verilator 5.054 ho letto tutti gli usi di `timingOn()` (`V3Width.cpp`, `V3AssertPre.cpp`, `verilog.y`):
   in un package cambiano il comportamento solo i ritardi `#`, i controlli `@`, `wait` e `fork` (con `wait fork` e `disable fork`). Le chiamate a `semaphore`, `mailbox` e `process` cambiano solo negli avvisi. La ricerca nuova li copre tutti.
2. **Protezioni: nessuna persa.** Le due fermate vecchie ("an `ifdef on a macro call", "defined with itself") non esistono già più in `directives.py` di c2c8a622: le attese erano vecchie. I tre chip ora si confrontano, senza e con la macro definita.
   Il caso con `--accetta-rapporto` confronta ancora le righe; la fermata senza quell'opzione resta provata da `package_unique` (round40).

## Verificato (eseguito)
- **Il difetto c'era ed è chiuso.** f1 con c2c8a622: chip `10 q 11 r 1 / 20 q 18 r 2 / 30 q 25 r 3`, guscio `r 0 / r 1 / r 2`. Con HEAD `genera.py` si ferma.
- **`prova_casi.sh`, 9 righe su 9 come attese:** `timing_off_fork`, `timing_off_fork_in_class`, `timing_off_escaped_name`, `timing_off_no_waits`, `empty_macro_in_operator`, `ifdef_on_macro_call`, `ifdef_on_indirect_call_defined`, `macro_defined_with_itself`, `macro_defined_with_itself_defined`.
- **Fermate con la parte del preprocessore (`/tmp/sk36.py`), tutte giuste:** commento `tag 5" disk` prima di `timing_off` (a1: Verilator toglie la virgoletta), `package automatic` (a5), nomi `\a\"b` e `\c""` con una stringa che finisce in `\\` (a7), `#` che esce da una macro (a8),
  `mailbox #(int)` (a9, il limite già scritto), `` `verilator_config `` nel chip (a6: si ferma con un altro messaggio, "declarations outside the modules").
- **`timing_off` acceso solo dal banco con `-DNODLY`:** chip `5 q 0, 15 q 18, 25 q 25, 35 q 32`; il guscio non si costruisce, con un nome FNX_GUSCIO. Provato con l'`ifdef dentro una macro (a2), una macro definita in due modi (a3), un `ifdef semplice (a4).
- **Ritardo nel modulo con `timing_off`** (t1, `q <= #3 d`) e **`fork` nel modulo** (t2): `genera.py` si ferma nel convertitore.
- **I chip spostati, con banchi diversi da quelli delle tabelle:** `moi` con `-DMOI_A=3` e il banco che usa la macro: righe uguali (`10 q 3 3`, `20 q 10 3`, `30 q 17 3`, con `def`). `fn` dopo un file che definisce `USE_FAST`: il guscio non si costruisce (`FNX_GUSCIO_FERMO_la_macro_USE_FAST_e_definita...`).
- **Prove a caso:** `fuzz_env.py` semi 16900:16902 (3 varianti): same 1, stop 2, genera_stop 2, scartati 4, nessun WRONG. `fuzz_scope.py` semi 16950:16951: solo both, stop, chip_no e 2 `other_order` (ordine di partenza, limite scritto).
- **Conti e resti:** le tabelle hanno 157 righe, come scritto in RISULTATI.md; `prova_vecchio.sh` passa `bash -n` e non ha più riferimenti ai tre chip tolti.
- **Lista gstack.** Gate Integrity: i tre controlli tolti sono sostituiti da confronti più forti; `--accetta-rapporto` è motivato in RISULTATI.md ("Giro 44") e lascia nel guscio di p1 una sola riga ATTENZIONE, quella del `full_case`. Le altre categorie non danno rilievi.

## NON verificato
- `ifdef_on_indirect_call` senza `-D`, e le altre 6 righe `timing_*` (già nelle tabelle).
- `prova_vecchio.sh`, `rifai_g12.sh`, `prova_pico.sh` e GitHub Actions: non eseguiti, come chiede il brief.
- `semaphore` e `process` in un package con `timing_off` ma senza `#`, `@`, `wait`, `fork` (b1, b2): la fermata di `timing_off` non scatta, e il convertitore si ferma dopo con un suo errore. Quindi non c'è un guscio da confrontare; che non cambino valori l'ho letto nel codice di Verilator, non misurato.
- `timing_off` dato da un file `.vlt` del banco che nomina il file del chip: non provato, e questo giro non lo tocca.

## Rilievi
Nessuno.
