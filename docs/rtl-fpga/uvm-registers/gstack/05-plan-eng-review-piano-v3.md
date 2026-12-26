## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** `PIANO.md` versione 3 (md5 `98828f9e`), il paragrafo 1 e il testo dell'incarico, i rapporti 03 e 04, il codice già scritto (copia in `/tmp/rev-gstack-v3/lab`, sorgenti di `g1-g2` uguali a quelli del repo). Nove circuiti piccoli dati a `genera.py --backdoor`; quattro anche fatti girare con lo stesso banco su chip e guscio, con le funzioni vere di UVM sul chip.
- **NON verificato:** i numeri su PicoRV32 del piano, Rocket, una libreria UVM intera, le prove U5b, 2 FPGA (letto il codice, non rifatto). Per tre circuiti e per `k` ho usato `--senza-confronto`: la prova delle scritture gira lo stesso. Nessuna ricerca in rete, nessun revisore esterno lanciato da qui.
- Skill `plan-eng-review` seguita a mano, senza preambolo, telemetria e domande. Scelte prese con la raccomandazione: **deciso da Claude, da rivedere**.

## Rilievi

### 1. ALTO, architettura (fiducia 10/10): "la condizione di un `mux` non conta" è falso
- **Piano, riga 17:** "Un registro che decide solo quale valore passa (la condizione di un `mux`) non conta: non può creare un valore nuovo." Nel codice: `feeding`, `elif op == 'mux' and value: todo += [(y, True) for y in arguments[1:]]`.
- **Perché è falso:** la condizione può essere proprio quella che tiene fuori il valore senza voce.
- **Prova (`ok.v`):** `mode` conta 0..3; `m1 <= mode; good <= mode != 3; if (key == 32'hC0DE1234 && good) sel <= m1;` e `(* full_case *) case (sel)` ha le voci 0, 1, 2 (la 2 dà 55). Nel chip `sel` non vale mai 3. `genera.py`: 128 scritture, 0 registri fermati, in sola lettura `mode`, `m1`, `sel`; **`good` si può scrivere**. Il banco scrive `good = 1` quando `m1 = 3`, poi dà la chiave:

| Tempo | Chip | Guscio | Messaggi |
| --- | --- | --- | --- |
| 90 | `sel=3 q=11` | `sel=3 q=55` | 0 |
| 100 | `sel=3 q=11` | `sel=3 q=55` | 0 |

- **Correzione:** le condizioni si saltano solo se tutti i valori che arrivano al registro della scelta sono costanti con una voce, o il registro stesso. Se no, contano anche loro. PicoRV32 non cambia: `mem_wordsize` riceve solo 0, 1 e 2 (`picorv32.v:1493, 1861-1863, 1886-1888`). Questo chip va nei guasti del paragrafo 5.

### 2. ALTO, architettura e codice (fiducia 10/10): le voci del `case` possono essere registri, e nessuno le guarda
- **Piano, riga 17:** conta solo "il registro che sceglie un `case`". `deposit_check.py:105` legge solo `exprp` (la scelta), mai le voci.
- **Prova (`items.v`):** `case (sel) ka: v = d; kb: v = 8'h55; endcase` con `full_case`; `ka` e `kb` sono registri, sempre diversi tra loro. `q <= key == 32'hC0DE1234 ? v : 0`. `genera.py`: 192 scritture, 0 registri fermati, in sola lettura solo `sel`. Il banco scrive `ka` e `kb` diversi da `sel`, poi dà la chiave: chip `q=11`, guscio `q=55`, 0 messaggi, per tre cicli.
- **Correzione:** i registri nelle voci valgono come quelli della scelta, con tutto quello che li riempie. Se una voce non è una costante o un registro, non si scrive niente. Anche questo chip va nei guasti.
- Finché 1 e 2 sono aperti, la frase dei limiti "le regole (a) e (b) coprono le due cause conosciute" non è vera.

### 3. MEDIO, asserzioni (fiducia 9/10): un `bind` che usa una costante interna del chip risulta KEPT, ma non si costruisce
- **Prova:** `localparam TOP = 9` nel chip e `bind pc chk #(.LIM(TOP)) c1(.clk(clk), .v(y));`. `list_binds.py` scrive `KEPT ... bind pc chk__L9 c1`, senza motivo. Con il guscio, Verilator: `%Error: lb/tbb.sv:5:20: Found definition of 'TOP' as a GENBLOCK but expected a variable`.
- L'albero ha già il 9 al posto del nome, quindi il controllo non lo vede. Non è silenzioso, per questo è MEDIO; ma la prova 4 dell'incarico vuole nell'elenco **tutte** quelle che non vanno.
- **Correzione:** guardare i nomi nel testo del `bind`, oppure costruire la copia del banco con il guscio prima di scrivere KEPT.

## I rilievi della versione 2
| Rilievo | Stato |
| --- | --- |
| 03-1, 04-2: scrittura nell'istante del fronte | **risolto**, provato: `r` scritto e clock alzato nello stesso istante, il guscio si ferma con il messaggio |
| 03-2, 04-1: chi riempie il registro della scelta | **a metà**: `mode` ora è in sola lettura (provato con `c1`), restano i rilievi 1 e 2 |
| 03-3: nome cercato senza modulo | **risolto**, provato con lo stesso circuito: `u.pre` in sola lettura |
| 03-4: nomi doppi | **risolto**: `a` è nell'elenco, e c'è due volte nei casi G3 |
| 04-3: intervallo della parola di memoria | **risolto** per `[0:7]`, provato: bit 0, 7 e `[0:3]` uguali al chip; `[3:0]` ora dà un messaggio (il chip lo legge). `[8:1]` non rifatto |
| 04-4: uscita nello stesso istante | **scritto nei limiti** |

## Sezioni della skill
- **Ambito:** va bene, non si riduce; tutte le 9 prove di chiusura hanno un posto nel piano. **Fuori:** scrittura delle memorie, FPGA vera. **Già esistente e riusato:** `nomi.cpp`, `confronto_casuale.py`, funzioni di UVM.
- **Architettura:** 1, 2. **Codice:** 2, 3. **Prove:** mancano i tre circuiti dei rilievi. **Velocità:** nessun rilievo provato.
- **Percorso:** `banco -> uvm_hdl_* -> nome -> si può scrivere? [1, 2] -> momento -> motore e copie -> uscite`; `banco -> list_binds [3] -> guscio`.
- **Guasti silenziosi senza prova né messaggio:** due, 1 e 2. **Lavoro in parallelo:** no, un solo gruppo di file.
- **Controllato e a posto:** `unique case` senza tutte le voci e la divisione fermano `genera.py`; una scrittura fuori da una memoria di 3 parole dà gli stessi valori del chip; i nomi interni del guscio cominciano per `fnx_`, quindi non si confondono con i registri del chip.
- **Da fare:** T1 rilievo 1, T2 rilievo 2 (prima di chiudere), T3 rilievo 3. Prove in `/tmp/rev-gstack-v3` (`gen.sh`, `run.sh`), cartella temporanea.

## Conto
CRITICO 0, ALTO 2, MEDIO 1, BASSO 0.

**NON PULITO**
