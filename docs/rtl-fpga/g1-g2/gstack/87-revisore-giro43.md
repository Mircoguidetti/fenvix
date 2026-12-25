# Revisore esterno, giro 43 (de423fe9 contro 74edd21c, solo lab/rtl-fpga/g1-g2)

PR type: mixed (Python, script bash, documenti).

## Verdetto: PULITO (0 CRITICO, 0 ALTO provati; 2 MEDIO, 2 BASSO)

Attenzione: la correzione del giro 42 **non è completa**, e il guscio dà ancora valori diversi in silenzio.
- Il MEDIO 1 è la stessa classe di errore: `timing_off` in un file `` `include ``. È nato nel giro 41 ed è rimasto aperto.
- Il MEDIO 2 è una **regressione di questo giro**.
- Il voto è un mio giudizio: MEDIO come nei giri 41 e 42, perché servono insieme un `timing_off` del chip e un task del suo package che aspetta, chiamato dal banco. I valori sbagliati sono provati.

## Verificato (eseguito)
- Letto tutto il diff di `directives.py` e `prova_casi.sh`. `comment_state` e `_counts` confrontati con `V3ParseImp.cpp`, `V3FileLine.h`, `V3PreProc.cpp`, `verilog.l`.
- 5 chip miei (i1-i5), chip e guscio con lo stesso banco: **tutti e 5 diversi in silenzio** con de423fe9 (`genera.py` esce 0, il guscio si costruisce). i1-i4 rifatti anche con 74edd21c e cf0acf4f.
- `_counts`: 14 forme di commento lette contro `commentCleanup` e il ramo `public_flat_rw` di `V3PreProc.cpp`. Nessun errore.
- Lo stato riparte a ogni file della riga di comando: giusto (`lexFile`, r. 499, `warnResetDefault`). Che `lint_save`/`lint_restore` salvino anche il tempo: giusto (`warnStateFrom` copia tutto l'insieme, con `I_TIMING`).
- `prova_casi.sh`: 3 casi nuovi su 3 come attesi (`timing_off_other_file`, `timing_on_restored`, `public_with_text_in_ifdef`). La forma `a.v+b.v` funziona. 145 righe nelle tabelle: numero giusto.
- `fuzz_env.py` semi 14900:14902, 3 varianti: 4 discard, 5 stop, quindi nessun confronto di righe. `fuzz_scope.py` semi 14950:14951: nessun difetto. Nel codice di `fuzz_env.py` non c'è nessun `timing_off`, quindi non può trovare questi errori.
- Lista gstack: nessuna prova tolta o allentata nel diff. Le altre categorie non danno rilievi.

## NON verificato
- `timing_off_restored` e le altre righe delle tabelle: non eseguite qui.
- i5 con 74edd21c e cf0acf4f: non eseguito.
- `rifai_g12.sh`, `prova_vecchio.sh`, `prova_pico.sh`, GitHub Actions: non rifatti, come chiede il brief.
- `_counts`: non ho lanciato `verilator -E` sulle 14 forme, ho letto il sorgente.
- L'effetto degli stessi errori sugli avvisi (`lint_off` in un header) con `-Wall`: non provato.
- Le correzioni proposte: non provate.

## Rilievi

Comando per tutti (da /tmp/rev43/ext/w; `go.sh` chiama `run_case.sh` del worktree): `VLX=-I. bash go.sh NOME "FILE" [43|42|41]`.
Il package con il task è sempre: `package X_pkg; localparam logic [7:0] V = 8'd8; task automatic settle(); #3; endtask endpackage`.
Il banco è sempre: `repeat(4) begin @(posedge clk); X_pkg::settle(); $display("%0t q %0d", $time, q); d = d+7; end`.
Due soli risultati possibili. **CON** ritardo: `8 q 11, 18 q 18, 28 q 25, 38 q 32`. **SENZA**: `5 q 0, 15 q 18, 25 q 25, 35 q 32`.

| caso | chip | guscio de423fe9 | guscio 74edd21c | guscio cf0acf4f |
| --- | --- | --- | --- | --- |
| i1, `timing_off` in un header | CON | **SENZA** | **SENZA** | CON |
| i5, `timing_on` in un header | SENZA | **CON** | non eseguito | non eseguito |
| i4, header dentro il package | CON | **SENZA** | **SENZA** | **SENZA** |
| i2, `lint_save` dentro il package | CON | **SENZA** | CON | CON |
| i3, `lint_save` in un altro file | CON | **SENZA** | **SENZA** | CON |

### 1. MEDIO, lasciato aperto: alla fine di un `` `include `` Verilator rimette lo stato del file che include, il guscio no (i1, i5, i4)
File: `directives.py`, `comment_state` (r. 749-762).

Causa: `V3ParseImp::lexPpline` (`V3ParseImp.cpp` r. 159-185). All'uscita da un `` `include `` (`` `line N "file" 2 ``) fa `lexFileline(new FileLine{upFl})`, con il commento "Restore warning state to upper file". Avvisi e tempo tornano quelli di prima dell'`` `include ``. `comment_state` legge il testo senza i `` `line ``, quindi per lui un commento dell'header vale anche dopo.

**i1:**

    // i1_cells.svh
    // verilator timing_off
    package i1_cells; localparam int N = 1; endpackage
    // i1.sv
    `include "i1_cells.svh"
    package i1_pkg; ... task automatic settle(); #3; endtask endpackage
    module i1(...); always @(posedge clk) q <= d + i1_pkg::V; endmodule

Nel guscio, r. 21, davanti a `i1_pkg` c'è `/* verilator lint_save */ /* verilator timing_off */`, che nel chip lì non vale.

**i5, il verso opposto:** `i5.sv` comincia con `// verilator timing_off`, poi include un header che ha `timing_off` in cima e `timing_on` in fondo.

**i4, vecchio (c'era già in cf0acf4f):** l'`` `include `` con `timing_off` è **dentro** il package, prima del task. Il guscio copia il testo dell'header al suo posto e `timing_off` resta acceso fino a `endpackage`. Qui `comment_state` non c'entra: serve rimettere lo stato dopo il testo copiato dell'header.

**Correzione:** seguire lo stato anche per `` `include `` (una pila: entrata = copia, uscita = stato di prima). Il lettore sa già dove comincia e finisce ogni header (`x.nodes`, o i `` `line N "f" 1/2 `` di `verilator -E` senza `-P`). Casi da aggiungere: i1, i5, i4.

### 2. MEDIO, NUOVO in questo giro: `lint_save` dentro un package e `lint_restore` dopo `endpackage` (i2)
File: `directives.py`, `piece`, r. 744.

    /* verilator timing_off */
    package i2_cells; /* verilator lint_save */ /* verilator lint_off WIDTH */ localparam int N = 1; endpackage
    /* verilator lint_restore */
    /* verilator timing_on */
    package i2_pkg; ... task automatic settle(); #3; endtask endpackage

Causa: r. 737-739 tolgono i `lint_*` del chip dopo `endpackage`. Il `lint_restore` del guscio toglie quindi il `lint_save` **del package**, e non il suo. Lo stato che torna è quello messo dal guscio all'inizio del package, cioè `timing_off`. Il package dopo non riceve nessun `timing_on`, perché `comment_state` scrive solo ciò che è spento.
In 74edd21c il guscio scriveva `timing_on` dopo il suo `lint_restore`, e questo caso era giusto. Il giro 42 ha tolto quel `timing_on`.

**Correzione minima:** `comment_state` scrive sempre lo stato del tempo, `timing_off` **o** `timing_on`. Così il package non dipende da quello che è rimasto prima.

### 3. BASSO, lasciato aperto: la pila di `lint_save` in Verilator è una sola per tutti i file (i3)
File: `directives.py`, r. 753 (`saved = []` per ogni file).

Causa: `m_lexLintState` è un membro di `V3ParseImp`, e `V3Global.cpp` r. 88 crea un solo `V3Parse` per tutti i file. `lexFile` azzera lo stato ma non la pila. Un `lint_save` senza `lint_restore` nel primo file (`i3_a.sv`) si chiude quindi con il `lint_restore` del secondo (`i3.sv`). Il guscio ignora quel `lint_restore`.
BASSO perché un `lint_save` aperto in un file e chiuso in un altro è quasi sempre un errore di chi scrive il chip. I valori sono però diversi in silenzio.
**Correzione:** azzerare `off` a ogni file ma tenere `saved`, oppure scriverlo fra i limiti.

### 4. BASSO: il testo di RISULTATI.md e del commento dice più di quello che il codice fa
`RISULTATI.md`, "Giro 42": "Ora avvisi e ritardi si seguono insieme, file per file". Il commento di `comment_state`: "As in Verilator each file starts again, and lint_save and lint_restore keep both". Con i1, i2 e i3 non è vero. Da correggere insieme al codice, o da scrivere come limite.

## Consiglio sul metodo
È il terzo giro di fila sullo stesso punto (41, 42, 43). Più di un altro giro uguale serve una prova automatica: chip a caso con `timing_off/on`, `lint_save/restore`, header e più file, e un package che aspetta. Si confronta lo stato davanti a ogni package con quello di Verilator. In alternativa `genera.py` si può fermare quando un package con ritardi o attese sta in un chip che ha un `timing_off`: è la via più semplice, ma ferma anche i casi che oggi sono giusti.
