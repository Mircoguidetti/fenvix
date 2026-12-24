# Revisore esterno, giro 39 (G1-G2) - commit 9b24bfa4, confronto con 8737e260

**Verdetto: PULITO** secondo i voti del brief: 0 CRITICO, 0 ALTO provati; 2 MEDIO, 3 BASSO.
Attenzione: il MEDIO 1 è un valore sbagliato **in silenzio**, nato in questo giro (8737e260 si fermava). Il voto è al limite con ALTO: vedi il motivo sotto.

## Verificato
- Letto tutto il diff di directives.py e le parti toccate di fuzz_env.py; prova_lettore.py solo nel diff.
- Casi fatti girare (chip e guscio, stesso banco), file in /tmp/rev39/ext/a, log in /tmp/rev39/ext/r:
  - `ifdef` che cambia solo `timescale`, `unconnected_drive`, `default_nettype`, `timing_off`, `lint_off`, `translate_off`;
  - commenti prima e dopo un package, anche con `-Wall`; `timing_off` dopo `endpackage` (m1: righe uguali);
  - macro con stringhe di 14 KB (b1: righe uguali) e 58 KB (b4: genera.py va, banco non fatto girare).
- `translate_off`: Verilator 5.054 lo ignora (V3PreProc.cpp, `comment`), quindi toglierlo dal confronto è giusto.
- `unconnected_drive`, `default_nettype`, ritardi `#` e `timing_off` in un `ifdef`: il controllo di directives.py ora li lascia passare (8737e260 no), ma nei casi provati (u1, n1, t1, g1, t4, g2) il convertitore ferma genera.py: nessun valore sbagliato.
- fuzz_env.py semi 9100-9107 (3 varianti): 7 same, 7 stop, 1 genera_stop (convertitore), 9 discard; nessun WRONG, WRONG_BUILD, GENERA_ERROR o PROOF_STOP.
- fuzz_scope.py semi 9600-9602: nessuna riga WRONG o errore senza nome FNX_GUSCIO nel riassunto.

## NON verificato
- prova_vecchio, rifai_g12, prova_pico, prova_lettore, prova_casi: non lanciati. I 15 casi di round38 li ho letti, non rifatti.
- La correzione proposta al punto 1 non è provata.

## Rilievi

### 1. MEDIO (al limite con ALTO) - valore sbagliato in silenzio: `timescale` in un `ifdef` e una costante di tempo nel chip
**Nato in questo giro.** 8737e260 ferma genera.py ("chip and wrapper differ with TIMESCALE_V defined").

Chip `h1.sv`, con un normale header con guardia (`timescale.v`: `ifndef TIMESCALE_V / define / timescale 1ns/1ps / endif`):

    `include "timescale.v"
    package h1_pkg;  localparam int unsigned DEBOUNCE = 20us;  endpackage
    module h1(...);  ... else if (cnt == h1_pkg::DEBOUNCE[15:0]) begin cnt <= 0; tick <= ~tick; end else cnt <= cnt + 1000;

File del banco prima del chip (`pre_ps.v`): `include "timescale.v"`, poi `timescale 1ps/1ps` e `module glbl; endmodule`.

Comando: `cd /tmp/rev39/ext/a; PRE=pre_ps.v R=/tmp/rev39/ext/r bash .../run_case.sh h1q h1 h1.sv tb_h1.sv`

| chip | guscio |
| --- | --- |
| 9000 tick 0 | 9000 tick 0 |
| 18000 tick 0 | 18000 tick 0 |
| 27000 tick 0 | **6000 tick 1** |
| 36000 tick 0 | **15000 tick 1** |
| 45000 tick 0 | **3000 tick 0** |

Uscita 0 per tutti e due, nessun messaggio. Uguale con `timescale 1us/1ns` nel file prima (`pre_h1.v`).
Senza package e con `+define+` (`t3.sv`: `ifdef FASTSIM timescale 1us/1ns else 1ns/1ps`, `localparam integer K = 3us`; `VLX=+define+FASTSIM`):
chip `q 0 6 6 17 17 33`, guscio `q 0 3003 3003 6011 6011 9024`. Anche qui 8737e260 ferma genera.py.

Causa: directives.py, `prove`, `same = _chip_text(chip) == base` (`_chip_text`, riga 347 circa). Il testo si confronta senza direttive, e
`order_of(chip) != order_of(got)` confronta chip e guscio nello **stesso** contesto, mai con il chip di base. Un `timescale` diverso da quello con cui si è
convertito il chip non lo vede nessuno, ma il valore di `20us` dipende dall'unità. È il rovescio della correzione `timescale_guard_alone`.

Perché MEDIO: servono due cose insieme, un tempo assoluto usato come intero nella logica (raro in RTL) e un'unità diversa. I rapporti fra tempi
(`100ns / 2.5ns`, h2 con `1ns/1ns` prima) danno lo stesso valore. Chi giudica plausibile questa forma di chip deve leggerlo come ALTO, e il giro come NON PULITO.
Va corretto o scritto: oggi RISULTATI.md (limite 7 del giro 37) dice che le virgolette spostate sono "l'unico caso conosciuto di valore sbagliato in silenzio", e non è più vero.
Proposta: se il testo del chip ha un numero con un'unità di tempo (`s ms us ns ps fs`), confrontare anche `order_of(chip)` con quello di base, e fermarsi se è diverso.

### 2. MEDIO - con `-Wall` il guscio non si costruisce, senza un nome FNX_GUSCIO, se il chip ha commenti `lint_off`/`lint_on` intorno al package
(a) **Nato in questo giro** (commento dopo `endpackage`). Chip `wa.sv`: `// verilator lint_off DECLFILENAME`, `// verilator lint_off PROCASSINIT`, package,
`// verilator lint_on DECLFILENAME`, modulo. Costruito con `verilator -Wall --binary --top-module tb` (gli avvisi fermano, come nel caso `wall_package`):
- chip: si costruisce, `q=0b q=12 q=19 q=20`
- guscio: `%Warning-DECLFILENAME: guscio_wa.sv:27:8: Filename 'guscio_wa' does not match MODULE name: 'wa'`, `%Error: Exiting due to 1 warning(s)`
- 8737e260: genera.py si ferma ("package wa_pkg: it does not begin and end with its own pieces").

Causa: il commento dopo `endpackage` sta nello stesso pezzo e ora si copia nel guscio (`build`, confronto di `whole`, e `piece`), dove il `lint_on` spegne il `lint_off DECLFILENAME` che genera.py scrive in testa.

(b) **C'era già in 8737e260.** Chip `wb.sv`: `// verilator lint_off WIDTHTRUNC` prima del package, che ha `localparam logic [3:0] V = 8'd8;`.
- chip: si costruisce, `q=0b q=12 q=19 q=20`
- guscio (tutti e due i commit): `%Warning-WIDTHTRUNC: wb.sv:5:26: Operator VAR 'V' expects 4 bits ...`, `%Error: Exiting due to 1 warning(s)`

Causa: il commento prima del package sta in un pezzo che non si copia. Mai valori sbagliati, ma il contratto vuole un nome FNX_GUSCIO.
Proposta: `lint_save` + lint spenti + `lint_restore` intorno a ogni package copiato, e non copiare i commenti dopo `endpackage`.

### 3. BASSO - fermata senza motivo: la parola `` `timescale `` in una stringa del chip
**Nato in questo giro.** Chip `s1.v`: `initial if (W != 4) $display("s1: set the `timescale of the bench");`
- 9b24bfa4: `genera.py: chip directives: chip and wrapper differ with nothing (form not proven)`; il chip dà `q 3 6 9 12 15 2`
- 8737e260: genera.py va, chip e guscio danno tutti e due `q 3 6 9 12 15 2`

Causa: `prove`, `` if '`timescale' in _chip_text(chip): return 'no chip' ``: `_chip_text` tiene le stringhe, quindi ogni contesto diventa "no chip".

### 4. BASSO - fermata senza motivo: una macro costante con una stringa e un bit x o z
**C'era già.** `x1.v`: `` `define T1 {"A", 4'b1x0z} ``, usata in `$bits(`T1)`. Il chip gira (`q 15 14 13 12`); genera.py si ferma, in tutti e due i commit, con il
messaggio `FNX_GUSCIO_FERMO_macro_T1_not_the_one_of_the_chip` sul guscio appena scritto. Causa probabile, non isolata: il confronto con `!=` in `compared`, che con x e z non dà 0 (servirebbe `!==`).

### 5. BASSO - due file di prova finiti nel commit
`lab/rtl-fpga/g1-g2/a.v` (`` x `FZ_B ``) e `b.v`, aggiunti da 9b24bfa4: sembrano resti di una prova a mano di fuzz_env.py.
