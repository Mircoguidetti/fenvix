# Revisione esterna 5 — guscio con reset asincrono e più orologi (commit 587a988f)

**Esito: PULITO** — zero rilievi CRITICO o ALTO provati; zero MEDIO e BASSO provati.

## Come ho provato
Ogni prova: lo stesso banco costruito due volte in Verilator, una con il chip e una con il guscio di `genera.py`.
Confronto delle porte a ogni istante in cui qualcosa cambia e dei registri letti per nome (chip: nome gerarchico; guscio: `fnxg_hdl`)
sul fronte, dopo `#0`, dopo le `<=`, dopo `#1`, sul fronte del reset. Quando il guscio si ferma, confronto fino alla fermata.
File: `chips/`, `t1.py`…`t10.py`, `cmp.py`, `gen.sh`; risultati grezzi in `b/`.

### 1. Chip scritti per far perdere qualcosa al convertitore (38 chip piccoli, condizioni rare: indirizzo a 32 bit)
- Si fermano con un messaggio: array scritto da task o funzione, reset parziale, polarità sbagliata, `if (!rst_n || clr)`, `if (hit) ... else if (!rst_n)`,
  scrittura dopo il reset (`if (hit) q <= ..`), blocco senza `if` sul reset, tre fronti, `rst` fatto con logica, `~rst_n` su una porta,
  sincronizzatore di reset e divisore di clock dentro il chip, `<= #1`, latch, clock come dato, valore costante, registro senza reset nel blocco del reset.
- Fermate di stili comuni e corretti: `if (!rst_n || clr)`, `<= #1`, sincronizzatore di reset interno, divisore interno, registro senza reset nello stesso blocco, `m[i] <= d` su un vettore packed.
  Vengono dal convertitore, che la richiesta dà come fisso (contratto, par. 4, o messaggio suo): non le conto come rilievi.
- Accettati e confrontati, con la condizione rara data 1 volta su 3: `c_both`, `c_last`, `c_init`, `c_sync2`, `c_tern`: 3 semi ciascuno, circa 2.900 istanti a corsa, 0 differenze.
- Accettati ma solo generati, NON confrontati con un banco mio: `a_block`, `a_arrstruct`, `a_fsm`, `a_rstout`.

### 2. Banchi SystemVerilog (generatore con il confronto a caso acceso, `--backdoor`, tranne `fifo22`)
- `one` (contatore, FSM piccola, shift register, reset a V diverso da 0): clocking block con driver in una classe e interface virtuale,
  agente di reset a tempi a caso, sincronizzatore di reset nel banco, `program`, tutto negli `initial`, clock che parte da 1, senza reset iniziale, ingressi che rispondono alle uscite.
- `fifo` (FIFO a due clock con Gray, sotto-modulo con parametri, enum, fronte di discesa, due reset di verso opposto), clock 4 e 6@1:
  reset a caso, reset con `<=`, un solo reset con due sincronizzatori, clocking block. Poi i due clock uguali (`assign rclk = wclk`, o due generatori).
- `wide` (registri di 100 e 33 bit, `[0:99]`, signed, un registro con i due reset): due istanze nello stesso banco con reset diversi.
- Dodici forme al tempo 0 su `wide`: 3 uguali fino alla fine, 9 fermate con messaggio, uguali fino alla fermata. Le fermate stanno nei limiti dichiarati.
- Risultato: porte e letture per nome uguali, con una eccezione che non è del guscio (sotto).

### 3. Banchi C++
`one` e `fifo`: stile cocotb (fronte in un `eval`, scritture in un altro allo stesso tempo), senza mai avanzare il tempo, ingressi cambiati fra i fronti, ingressi nell'`eval` della discesa non usata.
14 corse su 16 uguali a ogni `eval` fino alla fine; 2 (`fifo`, stile 2) fermate, uguali fino lì: quel banco può dare un reset più corto della distanza fra due fronti usati (non ho stampato il testo della fermata).

### 4. Chip a un orologio
Un solo chip (`old1`): `.sv` e `.cpp` identici a quelli di `/home/claude/base2`, a parte il nome della cartella.

## Osservazione, non un rilievo: una differenza che viene da Verilator
Banco `f_clkblk` (`t2.py`; `v_noin` in `t6.py`): due clocking block, uno con `output #3`. Seme 3, tempo 241: porta `full` = 0 nel chip e 1 nel guscio; il chip arriva a 1 a 250.
- I registri sono uguali nei due (`wp`=4, `s1.q`=0) e con quei valori il sorgente dà `full`=1: il valore vecchio è quello del chip.
- Lo stesso banco (`v_noin`, seme 1) con `-O0`, o con `--public-flat-rw`: chip e guscio uguali a ogni istante (`t9.py flags`). Il valore del chip dipende dalle opzioni di Verilator.
- In quella corsa la sola porta diversa è `full` (71 istanti su 1.658).
- Perché non lo conto: il guscio dà il valore del sorgente. Resta vero che, con le opzioni normali, un banco che legge `full` 1 ns dopo il fronte vede due valori diversi.
  Conviene scriverlo fra i limiti. Non ho cercato la causa dentro Verilator, né se un'uscita del guscio può restare vecchia allo stesso modo.

## NON provato
- `-D`, `--fnx` con un testo v2, scritture per nome, `--threads` (la prova era partita ma il confronto delle letture aveva un errore mio: solo le porte, uguali su 3 corse con `--threads 2`).
- Banco UVM vero e cocotb vero (solo lo stile); più di due clock; chip grandi. Le prove del repo non le ho rilanciate.

**PULITO**
