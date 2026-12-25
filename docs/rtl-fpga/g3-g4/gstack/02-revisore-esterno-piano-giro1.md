# Revisione esterna di PIANO-g3.md (24/12/2026)

**Verdetto: NON PULITO** - 0 CRITICO, 2 ALTO, 1 MEDIO, 0 BASSO.

## Verificato
Verilator 5.054, chip scritti da me contro un guscio scritto a mano come dice il piano (always_comb + DPI-C con i soli ingressi del gruppo e `fnx_edges_done` scritto con `<=`; motore = piccolo stub C++). Comando: `bash go.sh "+define+PROVA" OPZIONI` nella cartella della prova.
- Righe uguali: lettura al fronte; registro del banco che campiona l'uscita; ingresso cambiato al fronte con `=` e `<=`, prima e dopo `clk = 1` nello stesso istante, piu' volte nello stesso istante con `#0`; memoria letta con indirizzo in ingresso; uscita usata come clock; `wait(uscita)`; bus a catena (a[i+1] = y[i]).
- Copia dello stato (V, C, M, k, caselle, foto) sul vero `motore.cpp`: su un chip senza memorie, 300 cicli con un ciclo di prova in mezzo, 0 differenze.
- Registri scritti con `=` che entrano in un'uscita combinatoria: con il guscio del piano le righe sarebbero diverse (a/, `T_REG` e `T_CLK` con `BLK`), ma il convertitore ferma le forme che ho provato (regola Q5; a/b4.v, b5.v, b6.v). Non e' un rilievo.

## NON verificato
Il guscio vero (non esiste ancora), PicoRV32 e Rocket, ripristino con memorie RTL sul motore vero, due gusci uno dentro l'altro, porte larghe, `enum`, struct, altri simulatori, costo.

## ALTO 1 - Uscita che e' un filo diretto da un ingresso (`assign pass = start`)
Prova: d/, `bash go.sh +define+PASS --x-initial 0 --x-assign 0`. Banco: `start = v; if (pass !== v) FAIL` in un task, dopo `@(negedge clk)`.
- chip: `10 ok / 20 ok / 30 ok`; guscio: `10 FAIL pass=0 / 20 FAIL pass=1 / 30 FAIL pass=0`. Nessun messaggio. Stessa cosa in c/ (`IMM_Z1`).
- Verilator nel chip unisce porta e ingresso, quindi la lettura subito dopo `=` da' il valore nuovo; con la DPI-C da' quello vecchio. Con `-O0` o `--public-flat-rw` le righe sono uguali. Per lo standard quella lettura e' una corsa, ma il contratto e' "le stesse righe del chip".
- Logica vera (`~start`, `b & fe`, meta' registro e meta' ingresso) e' uguale: il caso e' solo il filo diretto.
Correzione minima: se nel FNX-IR `out` punta a un `in`, il guscio scrive `assign pass = start;` senza DPI-C. Provata (`+define+PASS +define+FIX`): uguale.

## ALTO 2 - Tempo 0: un fronte in piu' sulle uscite combinatorie
Prova: d/, `bash go.sh +define+RDY --x-initial 0 --x-assign 0`. Chip: `reg busy = 0; assign ready = ~busy;`. Banco: `always @(posedge ready) n = n + 1;`.
- chip: `ready rose 1 times`; guscio: `ready rose 2 times`. Nessun messaggio, e il conto resta sbagliato per tutta la corsa. Uguale con `initial busy = 0`, e con le opzioni di default.
- Anche `always @(y)` stampa una riga in piu' al tempo 0 (c/, `T0Y`, `T0Z`) e `initial $display(y)` da' 00 invece di fa (c/, `INIT`).
- Non e' sempre cosi': `w = b & 8'hfe` e `v = {q[7:4], b[3:0]}` si muovono al tempo 0 anche nel chip (`T0W`, `T0V` uguali). Quindi va misurato, non dedotto.
- Il piano elenca "tempo 0" fra le prove, ma nella soluzione non dice che cosa vale l'uscita prima del primo `always_comb`. In G1 lo fa `time_zero` (genera.py), che pero' guarda solo le uscite a registro e costanti.
Correzione minima: estendere `time_zero` alle uscite combinatorie; dove il chip non si muove al tempo 0, la variabile del guscio nasce con quel valore; se la forma non e' provata, fermarsi. Provata per `ready` (`reg r_ready = 1'b1`): uguale nelle 4 combinazioni provate (default di run_case, `initial`, `--public-flat-rw`, `-O0`). Per un'uscita che dipende da ingressi non l'ho provata.

## MEDIO 1 - `force` su un'uscita a registro cambia le uscite combinatorie, e il guscio se ne accorge tardi
Prova: b/, `bash go.sh +define+P_FORCE`. Chip: `q` registro in uscita, `n = q + a`. `force dut.q = 8'h40` fra due fronti.
- chip: `13 forced q=40 n=41`; guscio: `13 forced q=40 n=07`, e solo al fronte del tempo 15 si ferma con il messaggio. Se il banco finisce prima del fronte (`P_FIN`) non c'e' nessun messaggio.
- Il punto 5 mette l'asserzione fra un fronte e l'altro solo per le uscite combinatorie; quelle a registro restano controllate al fronte, che bastava quando non c'erano uscite combinatorie.
Correzione minima: la stessa asserzione differita anche sulle uscite a registro, quando il chip ha uscite combinatorie.
