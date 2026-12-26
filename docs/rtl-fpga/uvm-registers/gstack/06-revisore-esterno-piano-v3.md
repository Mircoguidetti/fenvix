## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** `PIANO.md` versione 3 (md5 `98828f9e`), il paragrafo 1 dell'incarico, U3/U4/U5b del piano v4, e il codice in corso (`deposit_check.py`, `guscio_comune.cpp`, `genera.py`, `list_binds.py`), copiato in `/tmp/rev-ext-v3` il 25/12 verso le 11:52. A fine lavoro `deposit_check.py` e `list_binds.py` nel repo erano uguali alla copia.
- **Eseguito:** chip piccoli scritti da me, guscio vero fatto con `genera.py --backdoor` (1 FPGA, confronto iniziale ridotto a 1.000 o 500 cicli), Verilator 5.054, `mini_uvm.sv`. Sul chip le funzioni sono quelle vere di UVM 2020.3.2.
- **NON verificato:** UVM intero, PicoRV32, Rocket, 2 FPGA, le 53 prove UVM di G3 (solo contate le righe: 53). Vettori a più dimensioni e `struct`: il convertitore ha rifiutato i miei esempi, quindi non ho provato i loro nomi.

**Risposta: no, non ancora.** C'è ancora un caso in cui un banco ha un valore sbagliato senza messaggio, e il piano dice che non può succedere. Il resto della strada regge.

## 1. ALTO: un registro che "sceglie soltanto" può portare un valore senza voce
**Dove:** `PIANO.md` §1.3: "Un registro che decide solo quale valore passa (la condizione di un `mux`) non conta: non può creare un valore nuovo". Nel codice è `feeding`: per un `mux` segue solo i due valori, non la condizione. La frase è falsa quando uno dei due valori è una costante che il chip da solo non sceglie mai.

**Controesempio (`m1.sv`):** `sel` a 3 bit, `case (sel)` con `full_case` e voci da 0 a 4. `ph` conta da 0 a 4.
```
err <= ph == 6;                                  // nel chip non succede mai
if (key == 32'hC0DE1234) sel <= err ? 3'd5 : ph; else sel <= 0;
```
`genera.py`: "128 writes, 949 cycles, 4745 words compared, **0 registers that cannot be written**; only to read: ph, sel". Quindi `err` si può scrivere. Il banco scrive `err = 1` e dà la chiave, lontano dal fronte:

| Tempo | Chip | Guscio |
| --- | --- | --- |
| 50 | scrittura, `ok=1` | scrittura, `ok=1` |
| 60 | `sel=5 y=13` | `sel=5 y=13` |
| 70 | `y=13` | **`y=55`** |

Messaggi: 0 in tutti e due. La prova a caso non lo vede per la chiave a 32 bit.

**Perché ALTO:** il valore è sbagliato e nessuno lo dice. Non è il limite scritto in fondo al piano ("differenza rara"): è la causa (b), che lì si dice coperta. Non è CRITICO perché serve un `full_case` che il convertitore tiene, un ramo che il chip non prende mai e una condizione rara. Su PicoRV32 non dovrebbe succedere: `mem_wordsize` riceve solo 0, 1 e 2 (dal rapporto `03`, non rifatto qui).

**Correzione, una delle due:**
- se fra i valori che arrivano alla scelta c'è una costante senza voce nel `case`, si contano anche le condizioni dei `mux`; se tutte le costanti hanno una voce, la regola di oggi va bene;
- oppure, dopo una scrittura, il guscio controlla a ogni ciclo che la scelta abbia una voce, e se no si ferma. Copre tutta la classe, ed è la terza volta che si torna su questa regola.

Il chip qui sopra va nei guasti del §5: "regola (b) senza le condizioni".

## 2. MEDIO: un `bind` che usa una costante interna del chip risulta "resta", ma il guscio non si costruisce
**Dove:** `PIANO.md` §2: "legge l'albero di Verilator"; resta solo chi "prende solo porte". Nell'albero le costanti (`localparam`) sono già diventate numeri, quindi lo strumento non le vede.

**Prova (`m4.sv`, `b/chk.sv`):** `bind m4 chk c(.clk(clk), .rst(rst), .y(y), .lim(LIM), .on(TOPV));`, con `LIM` e `TOPV` `localparam` del chip.
```
list_binds.py:  KEPT .../chk.sv:4 bind m4 chk c
guscio:         %Error: b/chk.sv:4:49: Found definition of 'LIM' as a GENBLOCK but expected a variable
```
Sul chip lo stesso banco si costruisce e gira. Non è silenzioso, perché la costruzione si ferma. Però l'elenco è sbagliato, e la prova 4 dell'incarico chiede che ci siano **tutte** quelle che non vanno.

**Correzione:** guardare anche il testo del `bind`: un nome che non è una porta del chip va nell'elenco con il motivo. Aggiungere questo caso alle "forme non ammesse".

## Controllato, nessun rilievo
- Un `bind` scritto dentro il file del chip: `list_binds.py` non lo elenca, ma `genera.py` si ferma con un messaggio.
- Bit scelto con un indice che può uscire (`v[ix]`, 5 bit): il guscio si fa, i 3 registri restano scrivibili. Non ho fatto girare il banco.

## Conto
CRITICO 0, ALTO 1, MEDIO 1, BASSO 0. Prove in `/tmp/rev-ext-v3/a` (`run.sh`, `sim.sh`, `tb1.sv`, `b/`), cartella temporanea.

**NON PULITO**
