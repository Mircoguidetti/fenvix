# 58 — Revisore esterno della prova mirata (22/12/2026)

Revisore esterno indipendente (un'altra istanza di Claude), che ha ricevuto solo i file e la domanda: "la prova copre
davvero i due punti chiesti, con conti giusti? E il convertitore con la patch può accettare una forma che dà un valore
diverso da Verilator senza fermarsi?". Nessun file del repo è stato cambiato tranne questo rapporto; prove e copie in
`/tmp/r58`. Al massimo 2 processi alla volta.

## Cosa ha verificato / cosa NON ha verificato

Verificato (con comandi eseguiti, risultati qui sotto):
- Letti `prova_mirata.py`, `analisi_mirata.py`, `conta_firmem.py`, `fuzz_n5.py`, `prova2.py`, `misura_prova_mirata.sh`,
  i 7 file `pm_*.v`, la bozza `PROVA-MIRATA.md` e la patch `/tmp/pm/correzione.patch` (albero `/tmp/pm/fix` copiato in
  `/tmp/r58/fix`; `converti2.py` e `forme_negedge.py` dell'albero sono uguali a HEAD 7065644b, `converti.py` è HEAD più
  la patch; l'albero "vecchio" in `/tmp/pm/vecchio` è uguale a c4d21662 per i tre file).
- Rifatti i conti di `analisi_mirata.py` sulle corse già finite in `/tmp/pm` (nuovo_mem, nuovo_vic, vecchio_vic,
  fix_vic, fix_mem, nuovo_ber, vecchio_ber, fix_ber) e contati a parte, con un programma mio, gli esiti delle forme V2
  e B2 (elemento scritto a pezzi) per motivo di fermata.
- Controllato che le espressioni di `conta_firmem.py` trovino davvero una `seq.firmem` (pm_mem_scritta_solo_costante:
  1 firmem) e un registro-array (caso mem 0 del seme 1: 1 registro-array) nel testo di `mlir_da_verilog`.
- Cercato forme che la patch accetta con un valore diverso da Verilator: macro che scrive un elemento (la posizione
  di circt-verilog cade alla colonna 0: non conta, si ferma), elemento scritto da due blocchi (fermato da S3), e due
  corse a caso mie con l'albero corretto (`/tmp/r58/r58_pezzi.py`, famiglie `r58` seme 7, 119 casi, e `r58b` seme 11,
  100 casi): 131 accettati, 0 diversi; ma solo 6 di questi passano davvero per la strada nuova della patch (registri a
  pezzi: casi r58 34, 94, 96 e r58b 5, 37, 62; HEAD li ferma tutti e 6).
- Varianti vicine della forma D6 con `` `line `` (p_r55_d6_ifdef_line, p_c56_2): rilievo 1.

NON verificato:
- Non ho rifatto le corse da 1000 casi né `conta_firmem.py` su tutti i casi accettati (macchina carica, limite di 2
  processi): i numeri delle corse sono quelli di `/tmp/pm/*/esiti.jsonl`, ricontati, non rigenerati.
- La bozza `PROVA-MIRATA.md` ha ancora i segnaposto `@@RIASSUNTO@@`, `@@PUNTO1@@`, `@@PUNTO2@@`, `@@CORREZIONE@@`:
  non ho potuto controllare i conti che ci andranno, solo quelli che si ricavano dalle corse.
- Non ho trovato un controesempio per la parte nuova di `converti.py` (registri a pezzi attribuiti dal testo): questo
  non prova che non esista; la strada nuova è stata confrontata con Verilator solo su 6 casi a caso miei e 3 a mano.
- Non ho provato se un `` `line `` costruito senza la parola `` `line `` nel testo (incollando token con le macro)
  sia accettato da circt-verilog e Verilator.

## Rilievi

### Rilievo 1 — CRITICO: la regola "`line ferma ogni discesa o reset attivo basso" si aggira; valore diverso da Verilator in silenzio

`forme_negedge.py` (in HEAD 7065644b e nell'albero con la patch) cerca la direttiva con
`re.search(r"(?m)^[ \t]*`line\b", ...)`: solo `` `line `` all'inizio della riga. Basta un commento prima sulla stessa
riga, o una macro che contiene la direttiva, e la regola non scatta: è la forma corretta p_r55_d6_ifdef_line /
p_c56_2 con una variante vicina, e dà di nuovo il valore sbagliato. (`_posizioni_sicure` della patch cerca invece
`` `line `` in tutto il testo, quindi la parte memorie della patch non ha questo buco.)

File 1, `/tmp/r58/r58_d6_commento_prima_di_line.v` (p_r55_d6_ifdef_line con `/**/ ` prima di ogni `` `line ``):

```verilog
module s(input clk, input rst_n, input [3:0] x, output [3:0] o);
/**/ `line 13 "@SELF@" 0
  reg [3:0] k = 4'd0;
/**/ `line 5 "@SELF@" 0
  always @(posedge clk or negedge rst_n) if (!rst_n) k <= 4'd0; else k <= x;
  assign o = k;
endmodule
module q(input clk, input rst_n, input [3:0] x, output [3:0] o0, output [3:0] o1);
  wire rst = ~rst_n;
`ifdef VERILATOR
  reg [3:0] k = 4'd0;
`else
  reg [3:0] k = 4'd0;
`endif
  always @(posedge clk or posedge rst) if (rst) k <= 4'd5; else k <= k + x;
  s u(.clk(clk), .rst_n(rst_n), .x(x), .o(o1));
  assign o0 = k;
endmodule
```

File 2, `/tmp/r58/r58_c56_2_commento_prima_di_line.v` (p_c56_2 con `/**/ ` prima di ogni `` `line ``):

```verilog
module q(input clk, input rst_n, input [3:0] x, output [3:0] o0, output [3:0] o1);
  wire rst = ~rst_n;
`ifndef VERILATOR
/**/ `line 17 "@SELF@" 0
`endif
`ifdef VERILATOR
/**/ `line 90 "@SELF@" 0
`endif
  reg [3:0] k = 4'd0;
/**/ `line 11 "@SELF@" 0
  always @(posedge clk or posedge rst) if (rst) k <= 4'd5; else k <= k + x;
  a u(.clk(clk), .rst_n(rst_n), .x(x), .o(o1));
  assign o0 = k;
endmodule
//
//
//
//
//
module a(input clk, input rst_n, input [3:0] x, output [3:0] o);
  reg [3:0] k = 4'd0;
  always @(posedge clk or negedge rst_n) if (!rst_n) k <= 4'd0; else k <= x;
  assign o = k;
endmodule
```

File 3, `/tmp/r58/r58_d6_line_in_macro.v` (stessa forma, direttiva dentro una macro: niente commenti):

```verilog
`define LA `line 13 "@SELF@" 0
`define LB `line 5 "@SELF@" 0
module s(input clk, input rst_n, input [3:0] x, output [3:0] o);
`LA
  reg [3:0] k = 4'd0;
`LB
  always @(posedge clk or negedge rst_n) if (!rst_n) k <= 4'd0; else k <= x;
  assign o = k;
endmodule
module q(input clk, input rst_n, input [3:0] x, output [3:0] o0, output [3:0] o1);
  wire rst = ~rst_n;
`ifdef VERILATOR
  reg [3:0] k = 4'd0;
`else
  reg [3:0] k = 4'd0;
`endif
  always @(posedge clk or posedge rst) if (rst) k <= 4'd5; else k <= k + x;
  s u(.clk(clk), .rst_n(rst_n), .x(x), .o(o1));
  assign o0 = k;
endmodule
```

Comando: `/tmp/r58/prova.sh ALBERO FILE q rst_n clk=2` (stesso schema di `misura_pianoC.sh`: `@SELF@` sostituito con il
percorso del file, `prova2.prepara` con `--clock clk=2`, poi `prova2.corsa` nei modi v2 e v0, semi 1, 3, 5, 200 tick
attivi, reset `rst_n`). Risultati:

```
== p_r55_d6_ifdef_line originale, albero con la patch
FERMATO: ErroreConversione registro u/k: discesa o reset attivo basso in un design con la direttiva `line (q.v): ...
== File 1, albero con la patch (/tmp/r58/fix)
ACCETTATO
  seme 1 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x0, verilator 0x5
  seme 1 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x0, verilator 0x5
  seme 3 modo v2: DIFFERENZA: ... interprete 0x0, verilator 0x5      (uguale per seme 3 v0, seme 5 v2, seme 5 v0)
== File 1, HEAD (/home/user/fenvix, convertitore di oggi)
ACCETTATO
  seme 1 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x0, verilator 0x5
  ... (tutti e 6: DIFFERENZA)
== File 2, albero con la patch
ACCETTATO
  seme 1 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x0, verilator 0x5
  ... (tutti e 6: DIFFERENZA)
== File 3, albero con la patch
ACCETTATO
  seme 1 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x0, verilator 0x5
  ... (tutti e 6: DIFFERENZA)
```

Perché la prova mirata non lo vede: i generatori V3 e B3 di `prova_mirata.py` scrivono `` `line `` sempre da sola
all'inizio di una riga, e con il convertitore vecchio c4d21662 nessun caso V3 (1000 casi) o B3 (300 casi) è risultato
DIVERSO (vecchio_vic: l'unico DIVERSO è V1 caso 315; vecchio_ber: i 2 DIVERSI sono B1 casi 85 e 209): la famiglia della
forma 3 non ha mai mostrato di trovare l'errore originale, e le sue varianti vicine non sono generate.
Correzione possibile (non provata da me): in `forme_negedge.py` cercare `` `line `` in tutto il testo come fa
`_posizioni_sicure` della patch (anche dentro macro e commenti), e in più nelle definizioni `-D`.

### Rilievo 2 — MEDIO: per la forma 2 (elemento scritto a pezzi) la parte a caso non fa arrivare al confronto con Verilator nessun caso, con nessun convertitore

Mirco ha chiesto anche "che i casi giusti vicini continuino a passare". Nelle famiglie V2 (`vicine`) e B2 (`bersaglio`)
nessun caso è accettato, con nessuno dei tre convertitori; con la patch i casi giusti si fermano su un'altra cosa,
`hw.bitcast` (J2), che viene da `wire [..] tutti = {sm[0], sm[1], ...};` (posizione riga 4, colonna 22-23, la
concatenazione). Conti (programma in questo rapporto, sugli `esiti.jsonl` di `/tmp/pm`):

| corsa | forma | accettati | fermati "memoria" | fermati `hw.bitcast` | altro |
|---|---|---|---|---|---|
| nuovo_vic (HEAD) | V2, 360 casi | 0 | 246 | 112 | 2 |
| fix_vic (patch) | V2, 360 casi | 0 | 198 | 160 | 2 |
| nuovo_ber (HEAD) | B2, 109 casi | 0 | 96 | 13 | 0 |
| fix_ber (patch) | B2, 109 casi | 0 | 27 | 82 | 0 |

Nei 18 casi V2 di fix_vic con tutti gli elementi scritti con dati (interi o a pezzi), 18 su 18 si fermano su
`hw.bitcast`. Il confronto caso per caso di `analisi_mirata.py --confronta` dà "0 cambiano esito" fra HEAD e patch in
vicine (1000), mem (300) e bersaglio (300): nella parte a caso della prova la strada nuova della patch non è mai
confrontata con Verilator. Le sole prove che i casi giusti vicini della forma 2 passano sono i 3 file a mano
(`pm_elemento_a_pezzi_dati`, `pm_elemento_intero_e_pezzo`, `pm_elemento_a_pezzi_bit_da_1`) e, da parte mia, 6 casi a
caso (sotto). Un conto come "V2: fermato 360" letto come "la forma 2 si ferma bene e i vicini giusti passano" sarebbe
sbagliato. Correzione possibile: in V2 e B2 leggere gli elementi uno per uno (`assign o0 = {sm[1], sm[0]};` come nei
`pm_*`, che con la patch passano) e contare a parte i casi che arrivano al confronto.

Controprova mia sulla strada nuova (albero con la patch, generatore `/tmp/r58/r58_pezzi.py`, uscite senza `wire tutti`):
- `python3 -I r58_pezzi.py r58 300 7 2 /tmp/r58/corsa_r58` fermata a 119 casi: accettato_uguale 68, fermato 51,
  DIVERSO 0; con registri a pezzi (strada nuova) 3 accettati (casi 34, 94, 96), tutti fermati da HEAD.
- `python3 -I r58_pezzi.py r58b 100 11 2 /tmp/r58/corsa_r58b`: accettato_uguale 63, fermato 37, DIVERSO 0; con
  registri a pezzi 3 accettati (casi 5, 37, 62), tutti fermati da HEAD.
- In tutto 6 casi della strada nuova, 0 differenze: nessun controesempio, ma pochi casi (circt-verilog tiene quasi
  sempre l'array come registro-array con queste uscite).

### Cose controllate e trovate giuste (non sono rilievi)

- `conta_firmem.py` rigenera lo stesso testo di `fuzz_n5.un_caso` (stesso `random.Random(seme * 1000003 + k)` e
  stessa sequenza di chiamate del generatore) e le sue espressioni trovano `seq.firmem` senza contare
  `seq.firmem.read_port`.
- `analisi_mirata.py`: i totali per famiglia tornano con quelli stampati da `fuzz_n5.main` (nuovo_mem 673 + 327,
  nuovo_vic 290 + 710, vecchio_vic 1 + 318 + 681, fix_vic 290 + 710, fix_mem 204 + 96, ber/fber 56 + 244, vber 2 + 64
  + 234).
- I 7 file `pm_*.v`: risultati con la patch come attesi (3 a pezzi con dati passano, 2 con pezzo costante o elemento
  mai scritto si fermano, 2 memorie intere passano), `/tmp/pm/fix_mirata.txt`.
- Patch, parte memorie: `_posizioni_sicure` cerca `` `line `` e `` `include `` in tutto il testo; una scrittura fatta
  da una macro ha la posizione alla colonna 0 (`"q.v":4:0`) e non si attribuisce, quindi l'array si ferma (provato con
  `/tmp/r58/casi/m1.v`); doppioni e buchi nella copertura dei bit fermano; elementi `[alto:basso]` con alto < basso o
  tipi non base tornano alla regola di prima.

## Verdetto

**Non pulito.** Rilievi provati: 1 CRITICO (rilievo 1: la regola `` `line `` di D6 si aggira con un commento o una
macro e il convertitore, con e senza la patch, accetta la forma p_r55_d6_ifdef_line / p_c56_2 dando 0x0 dove
Verilator dà 0x5), 0 ALTI, 1 MEDIO (rilievo 2: la parte a caso non prova che i vicini giusti della forma 2 passano, né
confronta con Verilator la strada nuova della patch), 0 BASSI. Per la parte nuova di `converti.py` (registri a pezzi)
non ho trovato un controesempio.
