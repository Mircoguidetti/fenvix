# Revisione esterna, commit 0f798f6d

## Esito: NON PULITO (1 ALTO provato, 0 CRITICI)

## 1. ALTO — un reset asincrono dato e tolto nello stesso istante: il guscio dà valori sbagliati fino alla fine, senza fermarsi

**Che cosa succede.** Il banco mette `rst_n` a 0 e, nello stesso istante di simulazione ma un passo interno dopo, lo rimette a 1.
- Il chip in Verilator si sveglia sul fronte, ma legge `rst_n` quando è già tornato a 1. Prende quindi il ramo `else`: `q <= q + d`.
- Il guscio nel blocco `always @(negedge rst_n)` scrive il valore di reset senza guardare quanto vale `rst_n` (`multi_clock.py`, `body()`).
- Il motore non vede niente.
- Il controllo "changes twice" non scatta: i due cambi arrivano come uno solo, con il valore già uguale all'ultimo campione.

**Come capita.** Con un banco scritto in modo normale: `#50 rst_n = 0; @(negedge clk) rst_n = 1;`. Capita quando i 50 ns finiscono proprio su una discesa del clock e il banco scrive prima che il clock scenda. Il banco ha una corsa, ma in Verilator il chip dà sempre lo stesso risultato, e il guscio un altro.

**La dichiarazione è falsa in questo caso.** PIANO.md dice: "un reset che torna al valore dell'ultimo campione senza un passo in mezzo è un impulso: si ferma".

**Chip** (`/tmp/rev-ext-3/chL.v`):

    module chL(input clk, input rst_n, input [7:0] d, input we, output reg [7:0] q, output [7:0] y, output reg [7:0] s);
      always @(posedge clk or negedge rst_n) if (!rst_n) q <= 8'h5a; else if (we) q <= q + d;
      always @(posedge clk) s <= s + q;
      assign y = rst_n ? s : q ^ s;
    endmodule

**Banco** (`b3/g_wait.sv`): `always #5 clk=~clk;`, dati con `<=` su `posedge clk`, e

    initial begin rst_n=0; repeat (2) @(negedge clk); rst_n=1; #50 rst_n=0; @(negedge clk) rst_n=1; end

**Comandi** (confronto a caso acceso, 2000 cicli, nessuna differenza trovata da genera.py):

    source /home/claude/strumenti/ambiente.sh; cd /tmp/rev-ext-3
    /home/claude/strumenti/venv/bin/python -I runc.py tb3.py b3 g_wait
    diff b3/g_wait.rc/watch.log b3/g_wait.rw/watch.log

**Uscita** (colonne: tempo clk rst_n d we q y s):

    g_wait: rc=0 instants 31/31 at 70: chip 0 1 15 1 ab 76 76, wrapper 0 1 15 1 5a 76 76
    chip    75  1 1 18 1 c0 21 21      guscio  75  1 1 18 1 ab 0c 0c
    chip    145 1 1 2d 1 a7 c2 c2      guscio  145 1 1 2d 1 92 1a 1a

La differenza resta fino alla fine. Il programma del guscio esce con 0, senza messaggi.

**Anche con due orologi** (`chB.v`, `--clock ca=2 --clock cb=6@1`, `tb4.py` banco `g_two2`): `at 160: chip ... 49 f1 82 69, wrapper ... 09 e1 82 20`, rc=0. Questa prova l'ho fatta solo con `--senza-confronto`.

**Casi vicini che vanno bene:** con `#0` fra i due cambi si ferma ("changes twice"); con `<=` i valori sono uguali; se l'istante è un fronte che legge il reset si ferma ("changes with `=`").

**Correzione provata su una copia** (`b5/chL`): all'inizio del blocco del fronte del reset, fermarsi se il reset non è più attivo (`if (rst_n !== 1'b0) $fatal(...)`; per l'attivo alto `!== 1'b1`). Il caso qui sopra si ferma al tempo 70. Quattro banchi giusti (`g_edge2`, `inv4`, `prog`, `delay_in`) restano uguali.

## Che cosa ho provato senza trovare altro
- **Convertitore.** Circa 160 chip piccoli scritti apposta: reset parziali, con abilitazione, in `case`, in generate, in funzioni e task, struct, enum, latch, valori da parametro, variabili con `=`, array, memorie con uno o due orologi, valori iniziali, `iff`, liste senza fronte. Ogni forma o si ferma, o nel confronto corto (300-600 tick) è uguale. Fanno eccezione 8 chip convertiti in `f3`, di cui ho letto solo l'inizio del testo FNX-IR. Gli ultimi 15 chip di `chips2.py` non sono stati provati (tempo finito).
- **Banchi.** 58 fra un orologio e due: `initial clk=1`, fronte al tempo 0, `clk <= ~clk`, clocking block, reset da sincronizzatore, reset e clock negati con un filo, clock fermato, ritardi `<= #n`, ingressi che dipendono dalle uscite, orologio diviso. A parte il rilievo 1, uguali oppure fermi con un messaggio che corrisponde a un limite dichiarato. In due banchi (`twodiv`, `twodivb`) il calendario era sbagliato da me e la fermata è giusta.
- **Chip a un orologio.** Un chip con memoria, con e senza `--backdoor`: tutti i file generati sono identici a quelli di `/home/claude/base2` (`diff -rq` vuoto).

## Che cosa NON ho provato
- Banchi con `main` in C++; lettura e scrittura per nome in simulazione (con `--backdoor` ho solo confrontato i file generati); più istanze dello stesso guscio; corse lunghe.
- Quasi tutti i banchi, tranne quelli di `tb3.py`, usano gusci fatti con `--senza-confronto`.

NON PULITO
