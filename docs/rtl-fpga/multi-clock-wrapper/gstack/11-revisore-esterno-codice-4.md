# Revisione esterna indipendente, commit a151cbd5 (guscio con reset asincrono e più orologi)

**Esito: PULITO** (zero errori CRITICI o ALTI provati). Un rilievo MEDIO provato.

## Rilievo 1 - MEDIO: dopo 2^32 fronti un banco giusto viene fermato con un messaggio falso
- **Chip:** `v/one.v` (un orologio, `rst` attivo alto con valore 7, diverso dal valore iniziale).
- **Banco:** `w3/wrJUMP.sv`: `initial begin rst=1; #22 rst=0; ...`, la forma che il piano dichiara giusta. Al tempo 123 il contatore `dut.fnx_edges` viene portato a 0xfffffffe, per non aspettare 4,3 miliardi di fronti.
- **Comando:** `python -I r5.py` (funzione `wrap`; nell'ultima versione del file la lista in fondo chiama solo `dual`, va rimessa `wrap`).
- **Uscita senza il salto:** `END q=01 p=08`, 22 Vcycle.
- **Uscita con il salto:** `[145] %Fatal: guscio_one.sv:183 ... the asynchronous reset rst is 1 from its declaration, or it is given and taken away before the first active edge of the clocks`. È falso: il reset era giusto e finito da tempo.
- **Causa:** `fnx_edges` è un `int unsigned`. Quando torna a 0, `if (fnx_edges == 0)` in `fnx_active` (multi_clock.py, `body`) lo prende per il primo fronte. `fnx_a_K` vale ancora 1, `rst` vale 0, e il guscio si ferma. I contatori in C++ (`following`) il giro lo gestiscono; questo no.
- **Quando succede:** misurati 2 milioni di fronti in 4,9 s di CPU, quindi circa 3 ore di corsa. Colpisce i chip con un reset attivo alto il cui valore è diverso da quello iniziale.
- **Perché non è ALTO:** si ferma con un messaggio, non dà mai un valore sbagliato. Il guscio a un orologio di prima non ha questo problema (usa il contatore solo per confrontarlo con `fnx_edges_done`).
- **Limite della prova:** il giro del contatore è forzato dal banco, non l'ho raggiunto con una corsa intera.
- **Correzione possibile:** un bit "primo tick fatto" al posto di `fnx_edges == 0`.

## Cosa ho provato senza trovare differenze
- **14 chip con forme a rischio per il convertitore** (reset dentro un enable, polarità sbagliata, due reset nello stesso blocco, registro senza reset nello stesso blocco, reset verso un dato, reset scritto dopo, vettori packed, struct, case sul reset): 2 passano e sono uguali, 11 si fermano con un messaggio, 1 (`a1`) era un mio errore di scrittura; corretto, si ferma con un messaggio.
- **Banchi a caso con lettura e scrittura per nome** (con il confronto a caso di genera.py acceso): FIFO a due orologi con memoria condivisa (`b2`), registri da 70 e 65 bit con due reset e due versi del fronte (`b4`): uguali.
- **19 banchi SystemVerilog** (`r3.py`), con le uscite lette anche dentro l'istante, ai fronti di orologi e reset: sincronizzatore del reset, reset e orologi via `assign`, clocking block, ingressi che dipendono dalle uscite, orologio invertito o fermato nel banco, due istanze, orologio diviso con `=`, orologi con fronti insieme. Uguali fino alla fine o fino alla fermata.
- **Banco C++** (`main.cpp`): 3 orologi, 3 reset, memoria condivisa, dati da 100 bit, con e senza tempo, ingressi nello stesso eval di un fronte, letture e scritture per nome: 64 corse, uguali fino alla fine o alla fermata. Molte si fermano presto per impulsi di reset, limite dichiarato.
- **Due istanze nello stesso banco con accesso per nome** (una dentro un `generate`, orologi diversi): 7990 righe uguali, 70 scritture rifiutate durante il reset, come dichiarato.
- **Chip a un orologio** con `--backdoor` contro il generatore di prima: cartella identica, un solo chip provato.

## Fermate viste e dichiarate (non sono rilievi)
- `assign rst = ~rst_n` con `rst_n` a 0 dalla dichiarazione e un valore di reset diverso da quello iniziale: si ferma (contratto §5, reset a 1 senza un fronte visto).
- `initial rst = 1; assign rst_n = ~rst`: si ferma perché `rst_n` scende prima del primo fronte (fermata tenuta, dichiarata nel piano).

## Cosa NON ho verificato
- Il flusso UVM vero (`uvm_hdl_*` di UVM): ho usato la funzione che ci sta sotto, `fnxg_hdl`.
- I chip da FIRRTL/`--fnx` v2, `--threads`, la cella `EICG_wrapper` (il mio chip si ferma nel convertitore), `-D`.
- I primi 14 chip, i 19 banchi e le due istanze usano gusci fatti con `--senza-confronto`.
- Il rilievo riguarda il testo del guscio e non dipende da quel confronto: le stesse righe ci sono in `w4/g/guscio_tri3.sv`, generato con il confronto acceso.

## Conclusione
**PULITO**: zero critici, zero alti, un medio.
