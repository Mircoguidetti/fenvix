# Revisione indipendente di `docs/rtl-fpga/multi-clock-wrapper/RISULTATI.md` (testo del commit ac167842)

Ho confrontato la pagina con il foglio (paragrafo 1, testo 1), il codice e i log. Prove mie in `/tmp/rev-res-e/x`.

## Rilievi
**1. ALTO: due orologi con periodi "non comodi" non si possono usare, e non è scritto da nessuna parte.**
- Prova: chip `two.v` (due orologi, reset asincrono), 100 MHz e 133 MHz in ps:
  `genera.py --top two --verilog two.v --clock ca=10000 --clock cb=7518 ...` → uscita 1, `Traceback ... calendario.ErroreCalendario: periodo comune 37590000 troppo grande`. Lo stesso con 100 e 48 MHz (`cb=20834`: 104170000).
- Regola nel codice: `n5-clock/fnxir2/calendario.py` righe 17, 64, 73 (periodo comune fino a 64 × 65536, tick attivi fino a 65536). `multi_clock.py` prende `ErroreFnx2`, non `ErroreCalendario`.
- È falso quindi "Se non può, si ferma con un messaggio che dice perché": esce un errore di Python. Il motivo si legge solo nell'ultima riga, senza rimedio.
- Anche sotto il tetto c'è un costo non detto. Stesso chip di 2 registri: `6@2` → VCPL 127, 1 core; `200/66` → 165, 4 core; `2000/1502` → 245, 32 core.
- Sempre per il calendario fisso, si fermano (con messaggio) due banchi normali che con il chip finiscono:
  - orologio `cb` tenuto fermo per un po': chip `END qa=79 qb=106`, guscio `an edge of cb ... did not come`;
  - `reg cb = 1` all'inizio, con due orologi: chip `END qa=79 qb=3`, guscio `every clock must start at 0`.
- `RISULTATI.md` non ne parla nei Limiti. `PIANO.md` dice che questi casi "si vedono", ma nei Limiti non ci sono, e il tetto sul periodo comune non c'è affatto.

**2. MEDIO: il limite 3 dice solo `rst_n`; manca il reset attivo alto già a 1 all'inizio, forma molto comune.**
- Prova: `hi.v` (valore di reset 10 esadecimale) con `reg rst = 1; #22 rst = 0`: chip `END q=26 n=25`; guscio fermo a 5: `the asynchronous reset rst is 1 from its declaration`. Anche in `forms.log`: `l`, `declared_1`. `PIANO.md` lo dice, la pagina no.

**3. MEDIO: riga 1, la spiegazione delle fermate è falsa per `tre.v`.**
- La pagina dice che tutte vengono da un ingresso cambiato con `=` nel fronte. Ho rilanciato i programmi di `/tmp/finC/out`: 3 delle 7 fermate di `tre` (banco 3, semi 2, 3, 4) sono `the asynchronous reset rst is 1 from its declaration, or it rises in the same instant...`, cioè il rilievo 2. Le altre 4 di `tre` e le 12 di `async_fifo` sono come scritto.

**4. MEDIO: la frase sui commit è falsa.**
- La pagina dice che solo quattro prove (1, 3, 9, ordini) sono sul commit prima. Anche `-D` (7 su 7), i banchi C++ (20 su 20) e `-Wall` (6 gusci) lo sono: esistono solo in `/tmp/finC`, ore 08:34-08:38, e `addbe0ac` è delle 09:14. In `/tmp/finD` non ci sono.
- Per `-Wall` conta: 3 dei 6 gusci hanno `--backdoor`, proprio la parte cambiata. In `/tmp/finC/wall/mix-backdoor/guscio_mix.sv` `fnx_put` è alla riga 54 e la dichiarazione di `fnx_r` alla 167; nel codice finale (`/tmp/finD/pp/mix-names`) 58 e 53.
- Rimedio: rifare `prova_wall.py` sul codice finale (è breve) e correggere la frase.

**5. MEDIO: come è stato fatto il guscio del Rocket originale non è detto.**
- Non passa da `--clock` e dal Verilog, l'unico modo che la pagina spiega. Viene dal FIRRTL con `rocket_v2.py` e `--fnx`, perché "from the Verilog alone the converter needs more than 14 GB" (`prova_outputs.py`, righe 4-5). È un limite che un cliente con un chip di quella misura incontra.
- `/tmp/finD/rocket-gen.log`, riga 10: `confronto con Verilator a ingressi a caso: NON FATTO, --senza-confronto`. La pagina non lo dice. Le prove 1 e 5 sul Rocket restano vere.

**6. MEDIO: le scritture per nome rifiutate non sono nella pagina.**
- Il foglio (prova 5) vuole queste forme "elencate una per una con il motivo". `fuzz.log`: `written while its asynchronous reset is active` su 24 chip. Si ferma anche una scrittura nello stesso istante di un fronte (`multi_clock.py`, `body()`). La prima è in `PIANO.md`, la riga 5 e i Limiti di `RISULTATI.md` tacciono.

**7. BASSO: "1,4 ms invece di 3,9" non si può rifare dal repository.**
- `prova_reading.py` non misura quel valore e `reading.log` non lo contiene. C'è solo un programma in `/tmp/rd/one.py`, senza log.

## Controllato e giusto
- Prova 1: corse e fermate dei 6 chip come in `out.log`. Prova 2: 57 righe, 0 e 18 errori, 3 semi (la parte guasta è finita durante la revisione, `DONE exit 0`).
- Prova 3: 46 forme, 13 buone e 12 fermate di N5. Prova 4: 378 uguali, 66 fermate, 316.907 istanti, 56 + 3 + 1 (somma rifatta).
- Prova 5: 1.000 cicli, 943 scritture, 640 registri, 35 memorie, 3 nomi. Prova 7: 8 su 8 e 7 su 7. Prova 8: 23 su 23, con i 5 tipi chiesti dal foglio.
- Prova 9: 17 passi, 216 casi, 73 guasti, 60 prove, 9 gusci per P0 e P1. Ordini: 16.000 = 4.455 + 11.545, 0 diverse.
- Tabella delle revisioni uguale ai fogli in `gstack/`; righe cambiate uguali a `git diff --numstat 32d3599e`; `programma.py`, `nomi.cpp` e `uvm-registers/` non toccati.
- `@SAME@` (prova 6): in corso, non giudicato. Non rifatte le prove lunghe.

Totale: 0 CRITICI, 1 ALTO, 5 MEDI, 1 BASSO.

NON PULITO
