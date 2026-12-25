## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** `PIANO.md` versione 2 (md5 `0c0ae891`), il paragrafo 1 dell'incarico, U3/U4/U5b del piano v4, e il codice già scritto (`deposit_check.py`, `guscio_comune.cpp`, `genera.py`, `programma.py`, copiato in `/tmp` il 25/12 alle 11:04 circa).
- **Eseguito:** due chip piccoli scritti da me (`c1`, `c2`), guscio vero fatto con `genera.py --backdoor` e 1 FPGA, stesso banco su chip e guscio, Verilator 5.054. Sul chip le funzioni sono quelle vere di UVM 2020.3.2 (`uvm_hdl_verilator.c`).
- **NON verificato:** un banco con la libreria UVM intera (il mio chiama direttamente `uvm_hdl_read` e `uvm_hdl_deposit`); PicoRV32 e Rocket; 2 FPGA; i paragrafi 2 e 3 del piano (asserzioni, prove G3), solo letti.

**Risposta: no, non ancora.** Ci sono tre casi in cui un banco ha un valore sbagliato senza messaggio. Si correggono tutti e tre senza cambiare strada.

## 1. ALTO: la regola (b) blocca il registro del `case`, non quelli che gli danno il valore
**Dove:** `PIANO.md` §1.3 (b) e "Limiti": "le regole (a) e (b) coprono le due cause conosciute". In `deposit_check.py`, `kept_cases` guarda solo i nomi dentro `case (...)`.

**Controesempio (`c1`):** `case (sel)` con `full_case`, 2 bit e 3 voci; `if (key == 32'hC0DE1234) sel <= mode;`. Nel chip `mode` vale solo 0, 1, 2.
- `genera.py`: "448 writes, 1598 cycles, 17842 words compared, **0 registers that cannot be written**; only to read: sel". Quindi `mode` si può scrivere.
- Il banco scrive `mode = 3`, poi dà la chiave. `sel` diventa 3 in tutti e due, e nessun messaggio:

| Tempo | Chip | Guscio |
| --- | --- | --- |
| 80 | `y=13` | `y=77` |
| 90 | `y=13` | `y=88` |

È la stessa causa già conosciuta, un passo più indietro: non è la "differenza rara" dei limiti. Non è CRITICO perché serve un `full_case` che il convertitore tiene, e un registro copiato nel selettore dietro una condizione rara.

**Correzione:** dopo ogni ciclo che segue una scrittura, il guscio controlla se il selettore ha un valore senza voce, e si ferma con un messaggio. In alternativa si bloccano anche i registri il cui valore arriva al selettore. Va aggiunto ai guasti del §5, con la chiave a 32 bit come per la regola (a).

## 2. ALTO: scrittura nello stesso istante del fronte, ma prima che il clock salga
**Dove:** `PIANO.md` §1.4: "Fra due fronti si legge e si scrive", e il messaggio c'è solo "dopo il fronte". `fnxg_TOP_moment` dà 0 se il clock è ancora basso.

**Controesempio (`c1`):** `wire n = r + 1; z <= n;`, clock con periodo 10. Il banco aspetta 10 unità da un fronte (`@(posedge clk); #1; #9`) e scrive `r = 40` a 105, dove c'è il fronte. In `r` c'era 20.
```
chip:    105 write tb.dut.r 00000040 ok=1    110 z=21
guscio:  105 write tb.dut.r 00000040 ok=1    110 z=41
```
Il chip non ha ancora ricalcolato `n`. È lo stesso miscuglio che il piano ferma dopo il fronte, ma qui non c'è messaggio. Aspettare con `#` multipli del periodo è normale in un banco.

**Correzione:** ricordare l'istante della scrittura; se il fronte arriva nello stesso istante, fermarsi con un messaggio. Aggiungerlo all'elenco delle prove di errore (oggi c'è solo "prima e dopo l'`always`") e ai guasti.

**Controllato e giusto:** dopo il fronte il messaggio esce sempre, anche con il clock che passa da un'interfaccia e un `assign`, con `#0` e con `--public-flat-rw`.

## 3. ALTO: un bit o un pezzo di una parola di memoria, se la parola non è dichiarata `[N:0]`
**Dove:** `PIANO.md` §1.2 non dice da dove viene l'intervallo dei bit delle memorie. `deposit_check.py:170` scrive sempre `w - 1, 0`. Per i registri lo chiede a VPI, per le memorie no.

**Controesempio:** la parola vale `13` in tutti e due; `ok=1` sempre, nessun messaggio.

| Dichiarazione | Lettura | Chip | Guscio |
| --- | --- | --- | --- |
| `reg [0:7] m [0:3]` (`c1`) | `m[1][0]` | 0 | 1 |
| | `m[1][7]` | 1 | 0 |
| | `m[1][3:0]` | 1 | 3 |
| `reg [8:1] om [3:0]` (`c2`) | `om[1][2]` | 1 | 0 |
| | `om[1][4:1]` | 3 | 9 |

**Le prove del piano possono non vederlo:** le memorie di PicoRV32 sono `[31:0]` (`picorv32.v:203`) e l'unica memoria che ho trovato nei casi G3 è `[7:0]` (`memory_end/m.v:3`). Il Rocket non l'ho guardato. Il controllo a caso confronta parole intere, non pezzi.

**Correzione:** prendere da VPI anche l'intervallo della parola; se non è semplice, messaggio. Un chip di prova con `[0:7]` e `[8:1]`, per registri e memorie, dentro il confronto del §4.

## 4. MEDIO: un'uscita letta subito dopo la scrittura, nello stesso istante
**Dove:** `PIANO.md` §1.5, "il guscio rimette le uscite a registro". Lo fa subito; il chip lo fa all'evento dopo.

**Prova (`c2`):** il banco scrive `z = 99` e legge la porta senza aspettare: chip `z=14`, guscio `z=99`. Per `assign cnt = c`: chip `04`, guscio `77`. Un'unità dopo sono uguali. L'incarico chiede gli stessi valori "a ogni ciclo dopo la scrittura", e quelli tornano: per questo è MEDIO. Va corretto o scritto nei limiti.

## Conto
CRITICO 0, ALTO 3, MEDIO 1, BASSO 0. I file delle prove sono in `/tmp/rev-ext-v2/w` (`c1.v`, `c2.sv`, `tb1.sv`, `tb2.sv`, `tb3.sv`, `run.sh`): spariscono con il container.

**NON PULITO**
