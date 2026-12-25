# Revisore esterno, G1-G2 giro 38 (commit 8737e260)

**Verdetto: PULITO** secondo i voti del brief: 0 CRITICO e 0 ALTO provati. 3 MEDIO, 1 BASSO.
Attenzione: due MEDI sono nati in questo giro, e il primo ferma `genera.py` su forme di chip molto comuni e su un caso della prova del progetto. Con i MEDI 1 e 2 aperti non considererei chiuso il commit.

## Verificato (MISURATO, Verilator 5.054)
- Letti: diff del giro in `directives.py` e `genera.py`, tutto `directives.py`, le sezioni dei giri 35-37 di `RISULTATI.md`. Le modifiche alle prove solo in parte.
- Chip e guscio con `run_case.sh`: a1, a2, a3, b1, f1, f2, f3, f4, f6, g4, s1, `chip/macro_banco.v`; a2, b1, f1, f3, f4, f6 anche con `91d4c8fc`. File in `/tmp/rev38/ext/w`.
- Solo la parte delle direttive (`/tmp/sk36.py`): i file `chip/*.v` e `chip/*.sv` di primo livello, picorv32 (passa) e altri 12 chip piccoli.
- `fuzz_env.py`, semi 8900-8907 (3 varianti); i semi 8900-8902 anche con `91d4c8fc`.
- s1, package con `typedef class`, `/* synopsys full_case */` dentro una macro, operatore fatto da una macro, stringa con `\000`: righe uguali fra chip e guscio.

## NON verificato
- `prova_vecchio.sh`, `rifai_g12.sh`, `prova_pico.sh`, `prova_casi.sh`, `prova_lettore.py`, `fuzz_scope.py`: non lanciati. Non ho guardato l'esito di GitHub Actions.
- Il salto della misura con `--public-flat-rw` e le due `lint_off` nuove: solo letti.

## MEDIO 1 (nato in questo giro): `genera.py` si ferma se un `ifdef` cambia solo una direttiva o un commento `verilator`
Causa: `directives.py`, `prove`, `base = _tokens(self.base)` e `same = _tokens(chip) == base` (righe 952 e 965). `_squeeze`, usato prima, toglieva direttive e commenti `verilator`; `_tokens` li tiene. In un contesto dove cambia solo una direttiva il chip risulta "di testo diverso"; il guscio, che ripete bene la direttiva, giustamente non si ferma, e `prove` lo dichiara sbagliato.

Comando: `R=... bash run_case.sh a2 a2 a2.v tb_a2.sv`, con a2.v:

    `ifdef VERILATOR
    /* verilator lint_off WIDTH */
    `endif
    module a2(...); always @(posedge clk) if (rst) q <= 0; else q <= q + d; endmodule

- Chip: `q 3 / q 6 / q 9 / q 12`.
- Guscio, 8737e260: `genera a2: exit 1 ... chip and wrapper differ with -UVERILATOR: the chip has another text and the wrapper does not stop`.
- Guscio, 91d4c8fc: exit 0, `q 3 / q 6 / q 9 / q 12`.

Stesso arresto (91d4c8fc li accetta tutti nella parte delle direttive; a1 e a3 anche con `run_case.sh` su 8737e260):
- a1: `timescale` scelto con `ifdef FAST_SIM`;
- a3: `default_nettype none` dentro `ifndef NO_NT`;
- b1: `include "timescale.v"` con la guardia (`differ with TS_V defined`), confermato con `run_case.sh` su tutti e due i commit;
- b2: header con guardia e un `lint_off`; b3: `lint_off` dentro `ifdef SIM`; b4: `lint_off` dentro il modulo sotto `ifndef SYNTHESIS`.

Tocca anche le prove del progetto:
- `chip/macro_banco.v`: `genera mb: exit 1 ... differ with all but MB_CICLI`; con 91d4c8fc la parte delle direttive passa. `prova_vecchio.sh` riga 746 vuole questo guscio costruito, quindi quella prova deve fallire (dedotto dal codice, non lanciata).
- `fuzz_env.py` 8900:8902: `discard 4 genera_stop 5`, uscita 1; 5 fermate su 5 hanno questo messaggio. Con 91d4c8fc: `discard 4 genera_stop 2 same 1 stop 2`. Semi 8903:8907: `discard 5 genera_stop 10`, 5 delle 10 con questo messaggio. In 8 semi nessun guscio fatto.

Correzione provata su una copia (`/tmp/rev38/ext/tree`): per `base` e `same` togliere prima direttive e commenti con `PASSED` (uno spazio al loro posto) e poi `_tokens`; il confronto dei package resta com'è. a1, a2, a3, b1, b3, b4 e `macro_banco` tornano a passare nella parte delle direttive. Non ho rifatto le altre prove con questa copia.

## MEDIO 2 (nato in questo giro): macro costante con `__FILE__`, o con una stringa e `__LINE__`: il guscio non si costruisce mai
Causa: `directives.py`, `string`, il controllo `_value_K` (dalla riga 766). Il valore atteso è il testo misurato alla riga e nel file del chip; quello del guscio si calcola dopo `line 1 "FNX_GUSCIO_FERMO_macro_..."`, quindi `__FILE__` e `__LINE__` sono sempre diversi. Il controllo `_text_K` usa `line 1 "chip"` da tutte e due le parti e va bene.

Comando: `run_case.sh f6 f6 f6.v tb_f6.sv`, con f6.v:

    `define LOC `__FILE__, `__LINE__
    generate if (W > 8) begin : bad initial $display("%s:%0d W too large", `LOC); end endgenerate

- Chip: `q 3 / q 6 / q 9 / q 12`.
- Guscio, 8737e260: exit 1, `the wrapper does not build alone: ... Cannot find file containing module: 'FNX_GUSCIO_FERMO_macro_LOC_not_the_one_of_the_chip'`.
- Guscio, 91d4c8fc: exit 0, stesse righe del chip.

Uguale con f1 (`define WHERE `__FILE__` in un `localparam`) e f3 (`define ID {"rev", 8'd3, `__LINE__}`): 91d4c8fc dà le righe del chip.

## MEDIO 3 (c'era già in 91d4c8fc): valori diversi in silenzio con `\000` in una macro non costante
Causa: il confronto sui bit vale solo se il testo è una costante (`CONSTANT`); `{"\000A", q}` non lo è, e la stringa di controllo perde `\000`. Il limite (7) del giro 37 dice che in questi testi le stringhe si confrontano per valore, ma l'esempio (`"\101"` e `"A"`) è innocuo, e la sezione dice che nessun limite dà un valore sbagliato dopo il tempo 0. Questo caso lo smentisce.

Comando: `PRE=pre4.v run_case.sh f4 f4 f4.v tb_f4.sv`

    pre4.v:  `define MAGIC {"A", q}
    f4.v:    `ifndef MAGIC / `define MAGIC {"\000A", q} / `endif
             q <= q + d + {3'b0, ($bits(`MAGIC) == 20)};

- Chip: `q 3 / q 6 / q 9 / q 12`. Guscio: `q 4 / q 8 / q 12 / q 0`, nessun messaggio. Uguale con 91d4c8fc.
- Uguale con una macro con argomento (g4, `HDR(x) {"\000A", x}`), provata solo su 8737e260.

MEDIO e non ALTO perché servono insieme `\000` in una stringa, una parte non costante e un banco che ridefinisce la macro senza quel byte. Rimedio possibile (non provato): se il testo non è costante e una sua stringa ha `\000`, fermarsi o usare `by_owner`.

## BASSO 1 (nato in questo giro): macro vuota fra due pezzi di un operatore, in un package
`a |`EMP| b` con `define EMP` vuota (p1, p5): `_joins` guarda il primo carattere del testo della macro, che è vuoto, e la `line` va in mezzo a `||`. `genera.py` si ferma: `differ with nothing: other text in package p1p`. Nessun valore sbagliato. Con 91d4c8fc la parte delle direttive passava; non ho costruito quel guscio. Senza la macro vuota (p3) passa.
