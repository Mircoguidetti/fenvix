# gstack/63: review della prova mirata, giro 4 (22-23/12/2026)

Skill gstack `review`, modalità "full review" con `--all-specialists`, eseguita a mano da un'altra istanza di Claude
(gstack non è installato: letti `/tmp/gstack/review/SKILL.md`, `checklist.md`, le sezioni `full-workflow`,
`review-army`, `edge-case-audit`, `plan-completion`, `shared-code-reuse` e i 12 specialisti; i comandi `gstack-*` non
esistono su questa macchina, quindi niente log, niente `gstack-review-precision gate`, niente Codex; gli specialisti
li ho applicati io nello stesso passaggio, non come sotto-agenti separati: non ho uno strumento per lanciarli).
Oggetto: la patch `docs/rtl-fpga/n5-clock/correzione-prova-mirata.patch` (non nel ramo), la prova mirata
(`lab/rtl-fpga/n5-clock/fuzz/`, `prova-divisore/controesempi/pm_*`), `docs/rtl-fpga/n5-clock/PROVA-MIRATA.md`, e le
modifiche `bd73b10c..681740b6`.

PR type: mixed (Python del convertitore, script, documenti).

## Cosa ha verificato / cosa NON ha verificato

Verificato (MISURATO, comandi qui sotto):
- La patch si applica all'albero del ramo (HEAD 681740b6, `git archive`) e dà gli stessi 3 file di `/tmp/pm/fix`
  (`cmp`: identici). I file del convertitore non cambiano fra 7065644b e HEAD (`git diff --stat` vuoto), quindi i
  risultati salvati con 7065644b valgono per HEAD.
- Domanda (1): **sì**, con la correzione applicata ci sono design che il convertitore accetta e che danno un valore
  diverso da Verilator: 3 forme (rilievi C1, C2, C3). C1 è nuova, portata dalla patch (il ramo la ferma); C2 e C3
  sono anche nel ramo.
- Domanda (2): **sì**, 2 gruppi di design giusti che il ramo accetta uguali a Verilator e che la correzione ferma, non
  scritti nel documento (rilievi M1, M2).
- Domanda (3): i numeri di PROVA-MIRATA.md tornano tutti con gli esiti salvati (ricontati in un secondo modo, contando
  il campo `esito` di ogni `esiti/pm_*.jsonl.xz`): mem 673/327/0, firmem 168/32/0, vicine 290/710/0 (vecchio 1
  DIVERSO, caso 315), bersaglio 56/244/0 (vecchio 2, casi 85 e 209), bersaglio2 37/163/0, fix_b2 80/120, fix3_b2
  80/120, fix3_mem 132/68, fix3_vic 66/134, 1900 = 1000+300+300+100+200; tabella 3.3 uguale a
  `controesempi/risultato_prova_mirata.txt`; 24 casi a mano = 7 + 15 + 2. `test_converti2.py` con la patch: 68 su 68
  (rifatto qui). Una frase non torna (rilievo B1).
- Forme provate a mano con la correzione e trovate giuste (fermate o uguali a Verilator): `\0` in un commento
  (circt-verilog si ferma), `` `__LINE__ `` dentro macro anche su due righe (0 differenze), `` `__FILE__ `` (0
  differenze), scrittura di una memoria piccola attraverso macro `` `A `` e `` `B(0) `` (fermata: registri non
  attribuiti), memoria scritta da un task (fermata dal controllo dei task), memoria scritta in `always @(clka) if
  (clka)` (non diventa `seq.firmem`, si ferma), nome con `$` scritto solo con una costante (fermato), nome con escape
  `\k.y ` scritto solo con una costante senza un altro registro `k.y` (fermato).

NON verificato:
- Le corse a caso: non le ho rifatte (ho ricontato solo gli esiti salvati).
- PicoRV32, test della fase 1, prove N5, Q5, U5 con la patch: non rifatti (solo `test_converti2.py`).
- Se C3 vale anche per le memorie divise in registri (`memorie_tolte` usa la stessa `_varianti`): è lo stesso
  codice, ma non l'ho provato con un design.
- Un `\r` dentro `/* */` in un file incluso con il nome da una macro (già scritto come non verificato nel documento):
  ho ragionato che per le memorie divise non basta a spostare un registro da un array all'altro (ogni array deve
  avere il suo numero esatto di registri), ma non l'ho provato.
- Le forme `ifdef VERILATOR` che danno ai due strumenti codice diverso: danno un valore diverso (provato,
  `t5_ifdef_verilator.v`: interprete 0x98, Verilator 0x97), ma è un limite già scritto in `RISULTATI-n5.md` righe 78-80
  ("lì Verilator e circt-verilog simulano chip diversi anche senza il convertitore"): non lo conto come rilievo.

## Come ho confrontato con Verilator

Alberi: `/tmp/r63/ramo` (`git archive HEAD lab/rtl-fpga`) e `/tmp/r63/ramofix` (lo stesso + `git apply` della
patch). Programma `/tmp/r63/bin/corri.sh ALBERO caso top reset clock` = `misura_prova_mirata.sh` (stesso
`prova2.prepara` + `prova2.corsa`, semi 3 e 5, modi v2 e v0, 200 tick attivi), con due aggiunte: `source
ambiente.sh` e, quando il banco pieno non sa leggere lo stato (nomi con escape o con `$`: `ValueError` in
`verilator.py:154`) o con `SOLO_USCITE=1`, il confronto delle sole uscite con la stessa copia 0 di Verilator
(`banco2.confronta_uscite` sul modello `so0`; il testo "senza --public-flat-rw" nel messaggio è quello della
funzione, il modello è `so0`).

## Rilievi

### C1 — CRITICO (nuovo, portato dalla patch): nome con escape che contiene un punto, uguale al nome di una variabile di un blocco generate

`converti.py` (patch, `stato_senza_iniziale`): `nome = n.get("name", "?")`. Per un identificatore con escape `\g.k `
Verilator scrive `name` = `g.k` (prima la patch usava `origName` = `g__02ek`). Un blocco generate `g` con una
variabile `k` ha nel MLIR il registro `g.k`. `registri_diversi_da_zero` cerca `g.k` fra i registri del modulo, lo
trova (è quello del blocco generate) e non controlla che il registro `\g.k ` è stato sostituito da circt-verilog con
la costante 6.

File `t3_escaped_dot.v` (in fondo). MLIR dopo i passi del convertitore: un solo registro, `%g.k = seq.firreg ...
preset 0`, e `%c6_i4 = hw.constant 6`.

```
ramo:     FERMATO: ... registro senza valore iniziale tolto da circt-verilog: q.g__02ek (e,2:13,2:17) ...
ramofix:  seme 3 v2: (solo uscite, banco pieno fallito: ValueError) DIFFERENZA: tick attivo 0 (tick base 0):
          uscita o0 diversa: interprete 0x6, verilator 0x0      (uguale per seme 3 v0, seme 5 v2, seme 5 v0)
```

Il convertitore con la correzione accetta (`prova2.prepara` non solleva `ErroreConversione`) e l'uscita è diversa da
Verilator al primo tick. Il ramo lo ferma: la patch ha tolto una fermata giusta. È la stessa classe di
`pm_nome_codificato.v` (giro 3), al contrario: un nome che coincide con il nome che circt-verilog dà a un'altra
variabile.

### C2 — CRITICO (anche nel ramo): blocco generate con nome `f_0` accanto a un generate a ciclo `f`

`_contesto` scrive il prefisso del blocco a ciclo `f[0]` come `f_0.` (come circt-verilog). Un blocco con nome `f_0`
dà lo stesso prefisso. In `t4_gen_f0.v` `f[0].k` è scritto solo con 6 (circt-verilog lo toglie) e `f_0.k` è un
registro vero: nel MLIR c'è solo `%f_0.k = seq.firreg ... preset 0` e `hw.constant 6`. Il controllo cerca `f_0.k`,
trova quello di `f_0` e accetta.

```
ramo e ramofix, prova2.corsa (banco pieno): DIFFERENZA: copertura dei nomi sotto il 100% (H5): mancano in Verilator ['f_0.k']
ramo e ramofix, SOLO_USCITE=1:              DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa:
                                            interprete 0x6, verilator 0x0   (4 corse su 4, tutti e due gli alberi)
```

Il convertitore accetta; il valore dell'uscita è diverso. Il banco pieno lo segnala solo perché non sa confrontare i
nomi dei blocchi generate (limite già scritto in RISULTATI-n5.md), non perché il convertitore si ferma.

### C3 — CRITICO (anche nel ramo): modulo dell'utente chiamato come una copia con parametri di un altro modulo

`_varianti(modulo, moduli_hw, moduli_verilog)` attribuisce a un modulo Verilog `s` ogni hw.module `s(_N)*` che non
è il nome di un modulo Verilog. Con un modulo dell'utente chiamato `s_0`, circt-verilog chiama `s_0` la seconda copia
di `s` (parametro N=3) e `s_0_1` il modulo dell'utente (MISURATO, `/tmp/r63/bin/hw.sh`):

```
hw.module private @s_0_1(...)   %k = seq.firreg %x clock %clka : i4     <- modulo s_0 dell'utente
hw.module private @s(...)       %k = seq.firreg %0 clock %clka : i4     <- s con N=2
hw.module private @s_0(...)     %c5_i4 = hw.constant 5 : i4            <- s con N=3: k sostituito da 5
```

Per `s` il convertitore controlla `s` e `s_0_1` (dove `k` c'è) e salta `s_0`, la copia dove `k` è stato tolto. Il
modulo `s_0` dell'utente ha `k` con valore iniziale, quindi non ha candidati e non controlla nulla. File
`t17_varianti_nome.v` (in fondo).

```
ramo e ramofix, prova2.corsa (banco pieno, 4 corse su 4):
  DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x50, verilator 0x0
```

Con `reg [3:0] k;` (senza valore iniziale) in `s_0` il convertitore si ferma (`t16_varianti_nome.v`), quindi la
forma che passa è proprio quella con il valore iniziale. La stessa `_varianti` è usata da `memorie_tolte` (non
provato con una memoria).

### M1 — MEDIO (domanda 2): senza `ambiente.sh` la correzione ferma ogni design

`righe_contate_diverse` (patch) lancia `circt-verilog -E` con `subprocess.run` senza l'ambiente di `_esegui`, che
aggiunge da solo `LD_LIBRARY_PATH` (`converti.py` righe 36-43). Senza `source ambiente.sh`:

```
ramo:     pm_elemento_intero_e_pezzo.v: seme 3 v2: 0 differenze (x4)
ramofix:  FERMATO: circt-verilog -E fallito, il fine riga non si può controllare: .../circt-verilog: error while
          loading shared libraries: libz3.so.4: cannot open shared object file
```

È una fermata con un messaggio (non un valore sbagliato), ma ferma ogni design che il ramo accetta, per chi chiama
il convertitore senza quell'ambiente (il ramo non ne ha bisogno). Il documento non lo dice. Correzione: usare
`_esegui` (o lo stesso `env`) anche per `-E`.

### M2 — MEDIO (domanda 2): memorie divise in registri in copie con indici o bit più basso diversi

La patch confronta fra le copie del modulo anche `indici` e `bit_basso`; se cambiano, `elementi = None` e la memoria
si ferma anche nel modo di prima (un registro per elemento), che non usa né indici né bit. Due design giusti, tutti
gli elementi scritti con dati:

- `t10_indici_param.v`: `reg [3:0] sm [B:B+1]`, copie con B=0 e B=2;
- `t11_bitbasso_param.v`: `reg [B+3:B] sm [0:1]`, copie con B=0 e B=1.

```
ramo:     0 differenze (4 corse su 4, tutti e due)
ramofix:  FERMATO: ... memoria senza valore iniziale che circt-verilog non tiene come memoria: s.sm ...
```

PROVA-MIRATA.md (sezione "Fermate di troppo", 3.2, 4) non elenca questa fermata nuova e dice "nessun altro esito
cambia" (vero per le corse a caso, che non generano questa forma). Correzione: confrontare indici e bit solo per il
modo nuovo (attribuzione dal testo), o scriverlo nel documento.

### B1 — BASSO (domanda 3): portata del cambio `origName` -> `name` scritta stretta

PROVA-MIRATA.md, "NON verificato": "Le parti aggiunte dopo cambiano solo i design con ... nomi `__V…` o con `__`".
Il cambio a `name` cambia anche i nomi con `$` e con escape: `t7_dollaro.v` (`reg [3:0] k$x`, scritto con dati) nel
ramo si ferma (`q.k__024x`, nome codificato), con la correzione passa con 0 differenze (solo uscite). È una fermata
di troppo tolta, non un errore, ma il documento dice che quella parte non tocca altri nomi, ed è proprio la zona di
C1.

## Specialisti e controlli della skill

- Pass 1 (SQL, race, LLM, shell injection, enum, gate integrity): nessun rilievo. `subprocess.run` con lista di
  argomenti, nessuna `shell=True`. Gate: nessun test tolto o allentato nella patch.
- Enum/valori nuovi: `nomi_doppi` (chiave nuova della sonda) è letta con `.get(..., ())`: va bene anche con sonde
  vecchie.
- Testing: mancano casi di prova per C1, C2, C3, M2 (i file qui sotto possono diventare casi `pm_*`).
- Maintainability/simplification: niente da segnalare oltre M1 (stessa chiamata a circt-verilog scritta in due modi).
- Performance, security, data-migration, api-contract, state-machines: non pertinenti (nessuna rete, dati, API o
  macchina a stati nel diff); nessun rilievo.
- Edge-case audit (inline): le forme provate sono nella sezione "Verificato"; i rilievi C1-C3 vengono da lì.
- Revisore esterno della skill (Codex): non installato; il revisore esterno è un'altra istanza, fuori da questo file.

## Esito

**Non pulito**: 3 CRITICI (C1 portato dalla patch; C2 e C3 anche nel ramo), 2 MEDI, 1 BASSO.

## File di prova (in `/tmp/r63/casi`, qui copiati)

`t3_escaped_dot.v` (C1), top `q`, clock `clka=2`, senza reset; nota: dopo `\g.k` c'è uno spazio (fa parte del nome
con escape).
```
module q(input clka, input we, input [7:0] a, output [7:0] o0, output [7:0] o1);
  reg [3:0] \g.k ;
  always @(posedge clka) if (we) \g.k  <= 4'd6;
  if (1) begin : g
    reg [3:0] k = 4'd0;
    always @(posedge clka) k <= a[3:0];
  end
  assign o0 = {g.k, \g.k };
  assign o1 = a;
endmodule
```

`t4_gen_f0.v` (C2), top `q`, clock `clka=2`:
```
module q(input clka, input we, input [7:0] a, output [7:0] o0, output [7:0] o1);
  for (genvar i = 0; i < 1; i = i + 1) begin : f
    reg [3:0] k;
    always @(posedge clka) if (we) k <= 4'd6;
  end
  if (1) begin : f_0
    reg [3:0] k = 4'd0;
    always @(posedge clka) k <= a[3:0];
  end
  assign o0 = {f_0.k, f[0].k};
  assign o1 = a;
endmodule
```

`t17_varianti_nome.v` (C3), top `t`, clock `clka=2`:
```
module t(input clka, input we, input [7:0] a, output [7:0] o0, output [7:0] o1);
  wire [3:0] y0, y1, y2;
  s #(.N(2)) u0(.clka(clka), .we(we), .x(a[3:0]), .y(y0));
  s #(.N(3)) u1(.clka(clka), .we(we), .x(a[7:4]), .y(y1));
  s_0 u2(.clka(clka), .x(a[3:0]), .y(y2));
  assign o0 = {y1, y0};
  assign o1 = {4'd0, y2};
endmodule
module s_0(input clka, input [3:0] x, output [3:0] y);
  reg [3:0] k = 4'd0;
  always @(posedge clka) k <= x;
  assign y = k;
endmodule
module s #(parameter N = 3)(input clka, input we, input [3:0] x, output [3:0] y);
  reg [3:0] k;
  always @(posedge clka) if (we) k <= (N > 2) ? 4'd5 : x;
  assign y = k;
endmodule
```

`t10_indici_param.v` (M2), top `t`, clock `clka=2`:
```
module t(input clka, input we, input [7:0] a, output [7:0] o0, output [7:0] o1);
  wire [3:0] y0, y1;
  s #(.B(0)) u0(.clka(clka), .we(we), .x(a[3:0]), .y(y0));
  s #(.B(2)) u1(.clka(clka), .we(we), .x(a[7:4]), .y(y1));
  assign o0 = {y1, y0};
  assign o1 = a;
endmodule
module s #(parameter B = 0)(input clka, input we, input [3:0] x, output [3:0] y);
  reg [3:0] sm [B:B+1];
  always @(posedge clka) if (we) begin sm[B] <= x; sm[B+1] <= x + 4'd1; end
  assign y = sm[B] ^ sm[B+1];
endmodule
```

`t11_bitbasso_param.v` (M2): come `t10`, con `s #(.B(1)) u1`, `reg [B+3:B] sm [0:1]`, scritture
`sm[0] <= x; sm[1] <= x + 4'd1;` e `assign y = sm[0] ^ sm[1];`.

`t7_dollaro.v` (B1), top `q`, clock `clka=2`:
```
module q(input clka, input we, input [7:0] a, output [7:0] o0, output [7:0] o1);
  reg [3:0] k$x;
  always @(posedge clka) if (we) k$x <= a[3:0];
  assign o0 = {4'd0, k$x};
  assign o1 = a;
endmodule
```

Comando: `bash /tmp/r63/bin/corri.sh /tmp/r63/<ramo|ramofix> <file> <top> - clka=2` (con `SOLO_USCITE=1` per le
sole uscite); per M1 lo stesso senza la riga `source ambiente.sh`.
